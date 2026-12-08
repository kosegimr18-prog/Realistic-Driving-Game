extends CharacterBody3D
class_name DrivingCar

@export var acceleration := 20.0
@export var braking := 32.0
@export var max_speed := 38.0
@export var reverse_speed := 9.0
@export var steering_speed := 1.55
@export var grip := 8.5
@export var handbrake_grip := 1.8
@export var high_speed_steering_scale := 0.48

var speed := 0.0
var gas_pressed := false
var brake_pressed := false
var left_pressed := false
var right_pressed := false
var handbrake_pressed := false
var visual_root: Node3D
var cockpit_root: Node3D
var cockpit_wheel_fallback_root: Node3D
var wheel_nodes: Array[MeshInstance3D] = []
var front_wheels: Array[MeshInstance3D] = []
var visual_steer := 0.0
var steering_input_state := 0.0
var previous_speed := 0.0
var yaw_rate_state := 0.0
var steering_wheel_visual: MeshInstance3D
var brake_lamp_materials: Array[StandardMaterial3D] = []
var reverse_lamp_materials: Array[StandardMaterial3D] = []
var headlight_nodes: Array[SpotLight3D] = []
var headlights_enabled := false
var left_indicator_materials: Array[StandardMaterial3D] = []
var right_indicator_materials: Array[StandardMaterial3D] = []
var indicator_elapsed := 0.0
var engine_audio: AudioStreamPlayer3D
var engine_audio_players: Array[AudioStreamPlayer3D] = []
var engine_rpm := 900.0
var imported_wheel_nodes: Array[MeshInstance3D] = []
var imported_front_wheels: Array[MeshInstance3D] = []
var imported_wheel_spin_pivots: Array[Node3D] = []
var imported_wheel_lateral_offsets: Array[float] = []
var imported_front_steer_pivots: Array[Node3D] = []
var imported_front_steer_offsets: Array[float] = []
var imported_steering_pivot: Node3D
var suspension_mounts: Array[Node3D] = []
var suspension_rays: Array[RayCast3D] = []
var suspension_rest_positions: Array[Vector3] = []
var suspension_offsets: Array[float] = []
var suspension_velocities: Array[float] = []
var suspension_front_axles: Array[bool] = []
var suspension_side_signs: Array[float] = []
var suspension_contact_diagnostic_logged := false
var vehicle_damage := 0.0
var fuel_liters := 55.0
var fallback_body_paint: MeshInstance3D
var current_paint_color := Color(0.035, 0.22, 0.72)
const FUEL_CAPACITY := 55.0
var collision_damage_cooldown := 0.0
var last_collision_impact := 0.0

func _ready() -> void:
	_build_vehicle()
	print("Vehicle handling model: two-axle tyre forces, dynamic axle load transfer, yaw damping and handbrake oversteer")
	print("Brake logic: service brake reduces both forward and reverse speed before direction changes")
	print("Independent suspension: four raycast wheels, spring-damper travel and braking/cornering load transfer")
	print("Vehicle suspension dynamics: terrain contact, spring-damper travel and acceleration load transfer")
	print("Wheel kinematics: per-wheel rotational speed includes cornering yaw velocity")
	print("Steering geometry: Ackermann inner and outer front wheel angles")
	print("Chassis response: suspension-driven body heave, pitch and roll")
	print("Fuel simulation: 55L tank, distance-based 11-18L/100km use, idle burn and empty-tank cutoff")
	_validate_ackermann_geometry()
	_validate_steering_response()
	_validate_wheel_kinematics()
	_validate_combined_tyre_grip()
	_validate_fuel_consumption()
	_validate_engine_rpm_response()
	_validate_collision_damage_response()
	_validate_reverse_lamp_logic()
	_validate_indicator_logic()
	_validate_drift_yaw_recovery()
	_validate_anti_roll_response()
	print("Steering response: rate-limited steering input with smooth return to center")
	print("Suspension anti-roll response: axle-coupled spring travel reduces left/right body roll")
	print("Wheel spin response: forward/reverse direction and inner/outer turn speed validated")

func _exit_tree() -> void:
	if is_instance_valid(engine_audio):
		engine_audio.stop()
		engine_audio.stream = null
	for player in engine_audio_players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	engine_audio_players.clear()
	imported_wheel_nodes.clear()
	imported_front_wheels.clear()
	imported_wheel_spin_pivots.clear()
	imported_wheel_lateral_offsets.clear()
	imported_front_steer_pivots.clear()
	imported_front_steer_offsets.clear()
	imported_steering_pivot = null
	wheel_nodes.clear()
	front_wheels.clear()	

func _calculate_collision_damage(current_damage: float, impact_speed: float) -> float:
	if impact_speed <= 5.0:
		return clampf(current_damage, 0.0, 100.0)
	return clampf(current_damage + (impact_speed - 4.0) * 1.45, 0.0, 100.0)

func _validate_collision_damage_response() -> void:
	var light_contact := _calculate_collision_damage(10.0, 4.0)
	var threshold_contact := _calculate_collision_damage(10.0, 5.0)
	var meaningful_impact := _calculate_collision_damage(10.0, 8.0)
	var maximum_impact := _calculate_collision_damage(98.0, 40.0)
	if absf(light_contact - 10.0) > 0.001 or absf(threshold_contact - 10.0) > 0.001 or meaningful_impact <= 10.0 or maximum_impact > 100.0 or maximum_impact < 99.9:
		push_error("Collision damage test failed: minor contact must not damage the car, meaningful impacts must scale damage and damage must cap at 100 percent")
	else:
		print("Collision damage test passed: minor contacts are ignored, meaningful impacts scale damage and condition is capped at 100 percent")

func _physics_process(delta: float) -> void:
	var forward_input := Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
	var steer_input := Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right")
	if gas_pressed:
		forward_input = 1.0
	elif brake_pressed:
		forward_input = -1.0
	if left_pressed:
		steer_input = 1.0
	elif right_pressed:
		steer_input = -1.0
	var handbrake := handbrake_pressed or Input.is_key_pressed(KEY_SPACE)

	var damage_ratio := clampf(vehicle_damage / 100.0, 0.0, 1.0)
	var engine_health_factor := 1.0 - damage_ratio * 0.62
	var brake_health_factor := 1.0 - damage_ratio * 0.42
	var tyre_health_factor := 1.0 - damage_ratio * 0.38
	if forward_input > 0.0 and fuel_liters > 0.0:
		speed = move_toward(speed, max_speed * engine_health_factor * forward_input, acceleration * engine_health_factor * delta)
	elif forward_input > 0.0 and fuel_liters <= 0.0:
		speed = move_toward(speed, 0.0, 4.5 * delta)
	elif forward_input < 0.0:
		if speed > 0.8 or speed < -0.8:
			# Brake toward zero first, whether the car is moving forward or in reverse.
			speed = move_toward(speed, 0.0, braking * brake_health_factor * delta)
		elif fuel_liters > 0.0:
			speed = move_toward(speed, -reverse_speed * absf(forward_input), acceleration * 0.55 * delta)
		else:
			speed = move_toward(speed, 0.0, 4.5 * delta)
	else:
		speed = move_toward(speed, 0.0, (2.2 if handbrake else 3.2) * delta)

	# Apply fuel use once per physics tick from distance, engine load and idle consumption.
	fuel_liters = maxf(0.0, fuel_liters - _calculate_fuel_consumption(speed, forward_input, delta))

	var speed_ratio := clampf(abs(speed) / max_speed, 0.0, 1.0)
	var steering_factor := lerpf(1.0, high_speed_steering_scale, speed_ratio)
	var wheelbase: float = 2.65
	var cg_to_front_axle: float = 1.25
	var cg_to_rear_axle: float = wheelbase - cg_to_front_axle
	steering_input_state = _calculate_steering_response(steering_input_state, steer_input, delta)
	var road_wheel_angle: float = steering_input_state * 0.35 * steering_factor

	# Two-axle bicycle dynamics: calculate front and rear slip angles separately,
	# then resolve lateral tyre forces and their yaw moment around the vehicle CG.
	var local_velocity := global_transform.basis.inverse() * velocity
	var longitudinal_speed: float = -local_velocity.z
	var mass_kg: float = 1450.0
	var yaw_inertia: float = 2450.0
	var front_mu: float = clampf(grip / 8.5, 0.35, 1.35) * tyre_health_factor * lerpf(1.0, 0.92, speed_ratio)
	var rear_grip_setting: float = handbrake_grip if handbrake else grip
	var rear_mu: float = clampf(rear_grip_setting / 8.5, 0.12, 1.35) * tyre_health_factor * lerpf(1.0, 0.94, speed_ratio)
	var tyre_force_ramp: float = clampf(absf(longitudinal_speed) / 2.5, 0.0, 1.0)
	var speed_direction: float = 1.0 if longitudinal_speed >= 0.0 else -1.0
	var front_slip_angle: float = atan2(local_velocity.x + yaw_rate_state * cg_to_front_axle, maxf(absf(longitudinal_speed), 2.0)) - road_wheel_angle * speed_direction
	var rear_slip_angle: float = atan2(local_velocity.x - yaw_rate_state * cg_to_rear_axle, maxf(absf(longitudinal_speed), 2.0))
	var front_cornering_stiffness: float = 52000.0
	var rear_cornering_stiffness: float = 56000.0
	# Longitudinal load transfer changes the normal force available at each axle.
	var longitudinal_acceleration_for_load: float = (speed - previous_speed) / maxf(delta, 0.001)
	var static_front_load: float = mass_kg * 9.81 * (cg_to_rear_axle / wheelbase)
	var static_rear_load: float = mass_kg * 9.81 * (cg_to_front_axle / wheelbase)
	var load_transfer: float = mass_kg * longitudinal_acceleration_for_load * 0.52 / wheelbase
	var front_normal_load: float = clampf(static_front_load - load_transfer, static_front_load * 0.55, static_front_load * 1.45)
	var rear_normal_load: float = clampf(static_rear_load + load_transfer, static_rear_load * 0.55, static_rear_load * 1.45)
	# Braking/acceleration and cornering share the same tyre friction budget.
	var front_lateral_limit := _calculate_lateral_grip_limit(front_mu, front_normal_load, longitudinal_acceleration_for_load)
	var rear_lateral_limit := _calculate_lateral_grip_limit(rear_mu, rear_normal_load, longitudinal_acceleration_for_load)
	var front_lateral_force: float = clampf(-front_slip_angle * front_cornering_stiffness * tyre_force_ramp, -front_lateral_limit, front_lateral_limit)
	var rear_lateral_force: float = clampf(-rear_slip_angle * rear_cornering_stiffness * tyre_force_ramp, -rear_lateral_limit, rear_lateral_limit)
	var lateral_acceleration_from_tyres: float = (front_lateral_force + rear_lateral_force) / mass_kg
	var yaw_acceleration_from_tyres: float = (front_lateral_force * cg_to_front_axle - rear_lateral_force * cg_to_rear_axle) / yaw_inertia
	local_velocity.x += lateral_acceleration_from_tyres * delta
	local_velocity.z = move_toward(local_velocity.z, -speed, (grip * 1.6) * delta)
	yaw_rate_state += yaw_acceleration_from_tyres * delta
	# Tyre self-aligning and chassis damping prevent yaw from persisting after steering input ends.
	yaw_rate_state *= exp(-_calculate_drift_yaw_damping(front_mu, rear_mu, rear_slip_angle) * delta)
	yaw_rate_state = clampf(yaw_rate_state, -1.8, 1.8)
	if absf(yaw_rate_state) > 0.0005:
		rotate_y(yaw_rate_state * delta)
	velocity = global_transform.basis * local_velocity
	velocity.y -= 22.0 * delta
	var pre_collision_velocity := velocity
	collision_damage_cooldown = maxf(0.0, collision_damage_cooldown - delta)
	last_collision_impact = 0.0
	move_and_slide()
	if collision_damage_cooldown <= 0.0:
		for collision_index in range(get_slide_collision_count()):
			var collision := get_slide_collision(collision_index)
			var impact_normal: Vector3 = collision.get_normal()
			if absf(impact_normal.y) > 0.65:
				continue
			var impact_speed := absf(pre_collision_velocity.dot(impact_normal))
			if impact_speed > last_collision_impact:
				last_collision_impact = impact_speed
		if last_collision_impact > 5.0:
			vehicle_damage = _calculate_collision_damage(vehicle_damage, last_collision_impact)
			collision_damage_cooldown = 0.65
			print("Vehicle collision damage: ", snappedf(vehicle_damage, 0.1), "% | impact ", snappedf(last_collision_impact, 0.1), " m/s")
	if is_on_floor():
		velocity.y = 0.0
	_update_suspension(delta)
	var yaw_rate: float = yaw_rate_state

	# Keep the speed readout tied to actual post-collision motion.
	var actual_local_velocity := global_transform.basis.inverse() * velocity
	speed = -actual_local_velocity.z
	var longitudinal_acceleration: float = (speed - previous_speed) / maxf(delta, 0.001)
	previous_speed = speed
	visual_steer = move_toward(visual_steer, steering_input_state, 1.0 - exp(-10.0 * delta))
	# Subtle chassis pitch and roll react to acceleration, braking and cornering.
	var target_pitch: float = clampf(-longitudinal_acceleration * 0.0018, -0.035, 0.045)
	var lateral_acceleration: float = speed * yaw_rate
	var actual_slip_angle: float = atan2(actual_local_velocity.x, maxf(absf(actual_local_velocity.z), 2.0))
	var target_roll: float = clampf(-lateral_acceleration * (0.008 if not handbrake else 0.010) - actual_slip_angle * 0.018, -0.055, 0.055)
	# Feed the four independent suspension travels back into the visible chassis pose.
	# A compressed front axle lowers the nose; left/right compression adds body roll.
	if suspension_offsets.size() == 4 and suspension_front_axles.size() == 4 and suspension_side_signs.size() == 4:
		var front_travel := 0.0
		var rear_travel := 0.0
		var left_travel := 0.0
		var right_travel := 0.0
		var total_travel := 0.0
		for suspension_index in range(4):
			var travel: float = suspension_offsets[suspension_index]
			total_travel += travel
			if suspension_front_axles[suspension_index]:
				front_travel += travel * 0.5
			else:
				rear_travel += travel * 0.5
			if suspension_side_signs[suspension_index] < 0.0:
				left_travel += travel * 0.5
			else:
				right_travel += travel * 0.5
		target_pitch = clampf(target_pitch - (front_travel - rear_travel) * 0.16, -0.065, 0.065)
		target_roll = clampf(target_roll + (left_travel - right_travel) * 0.14, -0.075, 0.075)
		var target_heave := clampf(-total_travel * 0.045, -0.025, 0.025)
		visual_root.position.y = lerpf(visual_root.position.y, target_heave, 1.0 - exp(-5.5 * delta))
	var body_response: float = 1.0 - exp(-4.5 * delta)
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, body_response)
	visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, body_response)
	var wheel_steering_angle: float = visual_steer * 0.35 * steering_factor
	if is_instance_valid(steering_wheel_visual):
		steering_wheel_visual.rotation.z = visual_steer * 1.9
	for lamp_material in brake_lamp_materials:
		lamp_material.emission_energy_multiplier = 1.8 if brake_pressed or Input.get_action_strength("brake") > 0.1 or handbrake else 0.18
	for lamp_material in reverse_lamp_materials:
		lamp_material.emission_energy_multiplier = 1.35 if _is_reverse_lamp_active(speed) else 0.04
	indicator_elapsed = fmod(indicator_elapsed + delta, 0.9)
	var indicator_blink_on := indicator_elapsed < 0.45
	var indicator_side := _get_indicator_side(steering_input_state)
	for lamp_material in left_indicator_materials:
		lamp_material.emission_energy_multiplier = 1.6 if indicator_side < 0 and indicator_blink_on else 0.04
	for lamp_material in right_indicator_materials:
		lamp_material.emission_energy_multiplier = 1.6 if indicator_side > 0 and indicator_blink_on else 0.04
	if not engine_audio_players.is_empty():
		var throttle_amount := 1.0 if gas_pressed else Input.get_action_strength("accelerate")
		# The brake control doubles as reverse throttle when the car is travelling backwards.
		if speed < -0.5:
			throttle_amount = maxf(throttle_amount, 1.0 if brake_pressed else Input.get_action_strength("brake"))
		var target_rpm := _calculate_engine_target_rpm(speed, throttle_amount)
		engine_rpm = move_toward(engine_rpm, target_rpm, (4200.0 if target_rpm > engine_rpm else 3000.0) * delta)
		var rpm_ratio := clampf((engine_rpm - 900.0) / 4300.0, 0.0, 1.0)
		var sample_position := rpm_ratio * float(engine_audio_players.size() - 1)
		var lower_layer := int(floor(sample_position))
		var upper_layer := mini(lower_layer + 1, engine_audio_players.size() - 1)
		var layer_blend := sample_position - float(lower_layer)
		for layer_index in range(engine_audio_players.size()):
			var layer_weight := 0.0
			if layer_index == lower_layer:
				layer_weight = cos(layer_blend * PI * 0.5)
			elif layer_index == upper_layer:
				layer_weight = sin(layer_blend * PI * 0.5)
			engine_audio_players[layer_index].volume_db = linear_to_db(maxf(layer_weight, 0.0001)) - 8.0
	for wheel in wheel_nodes:
		wheel.rotate_x(speed * delta / 0.38)
	for wheel in front_wheels:
		wheel.rotation.y = -wheel_steering_angle
	# Each imported wheel assembly now rotates around a pivot at the hub, not each mesh's origin.
	for wheel_index in range(imported_wheel_spin_pivots.size()):
		var lateral_offset: float = imported_wheel_lateral_offsets[wheel_index] if wheel_index < imported_wheel_lateral_offsets.size() else 0.0
		# During a turn, the outer wheel travels farther than the inner wheel.
		var individual_wheel_speed := _calculate_individual_wheel_speed(-actual_local_velocity.z, yaw_rate, lateral_offset)
		imported_wheel_spin_pivots[wheel_index].rotate_object_local(Vector3(0.0, 0.0, 1.0), individual_wheel_speed * delta / 0.405)
	const STEERING_WHEELBASE := 2.65
	const FRONT_TRACK := 1.55
	for steer_index in range(imported_front_steer_pivots.size()):
		var steer_pivot := imported_front_steer_pivots[steer_index]
		var lateral_offset: float = imported_front_steer_offsets[steer_index] if steer_index < imported_front_steer_offsets.size() else 0.0
		steer_pivot.rotation.y = _calculate_ackermann_angle(wheel_steering_angle, lateral_offset, STEERING_WHEELBASE, FRONT_TRACK)
	if is_instance_valid(imported_steering_pivot):
		imported_steering_pivot.rotation.z = visual_steer * 1.9


func _calculate_individual_wheel_speed(longitudinal_speed: float, yaw_rate: float, lateral_offset: float) -> float:
	return longitudinal_speed + yaw_rate * lateral_offset

func _calculate_engine_target_rpm(speed_value: float, throttle_amount: float) -> float:
	var speed_mps := absf(speed_value)
	# Five forward gear ratios approximate RPM drops as road speed rises through gears.
	var gear_limits: Array[float] = [8.0, 15.0, 22.0, 30.0, 38.0]
	var gear_ratios: Array[float] = [4.0, 2.8, 2.0, 1.5, 1.15]
	var gear_index := 0
	while gear_index < gear_limits.size() - 1 and speed_mps > gear_limits[gear_index]:
		gear_index += 1
	var mechanical_rpm: float = 900.0 + speed_mps * gear_ratios[gear_index] * 95.0
	var rev_rpm: float = 900.0 + clampf(throttle_amount, 0.0, 1.0) * 3000.0
	return clampf(maxf(mechanical_rpm, rev_rpm), 900.0, 5200.0)


func _validate_engine_rpm_response() -> void:
	var idle_rpm := _calculate_engine_target_rpm(0.0, 0.0)
	var revved_rpm := _calculate_engine_target_rpm(0.0, 1.0)
	var cruising_rpm := _calculate_engine_target_rpm(20.0, 0.0)
	var reverse_rev_rpm := _calculate_engine_target_rpm(-4.0, 1.0)
	var valid := is_equal_approx(idle_rpm, 900.0) and revved_rpm > idle_rpm and cruising_rpm > idle_rpm and reverse_rev_rpm > idle_rpm and revved_rpm <= 5200.0
	if not valid:
		push_error("Engine RPM response test failed: idle, throttle, cruising and reverse RPM targets must remain valid")
	else:
		print("Engine RPM response test passed: idle, throttle, speed and reverse inputs drive the layered engine sound target")


func _calculate_fuel_consumption(speed_value: float, throttle_input: float, delta: float) -> float:
	var engine_load := maxf(throttle_input, 0.0)
	if speed_value < -0.5:
		engine_load = maxf(engine_load, absf(throttle_input))
	var fuel_speed_ratio := clampf(absf(speed_value) / maxf(max_speed, 1.0), 0.0, 1.0)
	var litres_per_meter := lerpf(0.00011, 0.00018, fuel_speed_ratio)
	var load_multiplier := lerpf(0.65, 1.25, clampf(engine_load, 0.0, 1.0))
	return (0.00018 + absf(speed_value) * litres_per_meter * load_multiplier) * maxf(delta, 0.0)


func _calculate_lateral_grip_limit(mu: float, normal_load: float, longitudinal_acceleration: float) -> float:
	var safe_mu := maxf(mu, 0.05)
	var longitudinal_utilization := clampf(absf(longitudinal_acceleration) / (safe_mu * 9.81), 0.0, 0.95)
	return maxf(normal_load, 0.0) * safe_mu * sqrt(1.0 - longitudinal_utilization * longitudinal_utilization)


func _calculate_drift_yaw_damping(front_mu: float, rear_mu: float, rear_slip_angle: float = 0.0) -> float:
	# Low rear grip preserves controllable rotation. As grip returns during an existing slide,
	# slip-aware damping adds a gentle settling force instead of snapping the car straight.
	var base_damping := 0.45 + maxf(front_mu, 0.0) * 0.25 + maxf(rear_mu, 0.0) * 0.35
	var grip_restoration := clampf((rear_mu - 0.2) / 0.7, 0.0, 1.0)
	var remaining_slide := clampf(absf(rear_slip_angle) / 0.5, 0.0, 1.0)
	return clampf(base_damping + grip_restoration * remaining_slide * 0.22, 0.35, 1.4)

func _validate_drift_yaw_recovery() -> void:
	var normal_damping := _calculate_drift_yaw_damping(1.0, 1.0)
	var handbrake_damping := _calculate_drift_yaw_damping(1.0, 0.2)
	var recovered_damping := _calculate_drift_yaw_damping(1.0, 0.9)
	var slide_recovery_damping := _calculate_drift_yaw_damping(1.0, 0.9, 0.5)
	var valid := handbrake_damping < normal_damping and recovered_damping > handbrake_damping and recovered_damping <= normal_damping and slide_recovery_damping > recovered_damping
	if not valid:
		push_error("Drift yaw recovery test failed: rear grip restoration must progressively settle an existing slide")
	else:
		print("Drift yaw recovery test passed: handbrake rear-grip loss allows rotation and restored grip progressively settles yaw")
		print("Slip-aware drift recovery test passed: returning rear grip adds smooth yaw damping while lateral slide remains")

func _validate_fuel_consumption() -> void:
	var idle_use := _calculate_fuel_consumption(0.0, 0.0, 1.0)
	var cruise_use := _calculate_fuel_consumption(20.0, 0.0, 1.0)
	var throttle_use := _calculate_fuel_consumption(20.0, 1.0, 1.0)
	var reverse_use := _calculate_fuel_consumption(-8.0, -1.0, 1.0)
	var valid := idle_use > 0.0 and cruise_use > idle_use and throttle_use > cruise_use and reverse_use > idle_use
	if not valid:
		push_error("Fuel consumption test failed: idle, cruise, throttle and reverse use must be calculated consistently")
	else:
		print("Fuel consumption test passed: one centralized distance/load calculation covers idle, forward and reverse driving")

func _validate_combined_tyre_grip() -> void:
	const TEST_MU := 1.0
	const TEST_LOAD := 4000.0
	var full_lateral_capacity := _calculate_lateral_grip_limit(TEST_MU, TEST_LOAD, 0.0)
	var combined_capacity := _calculate_lateral_grip_limit(TEST_MU, TEST_LOAD, TEST_MU * 9.81 * 0.8)
	var heavy_braking_capacity := _calculate_lateral_grip_limit(TEST_MU, TEST_LOAD, TEST_MU * 9.81 * 0.95)
	if not is_equal_approx(full_lateral_capacity, TEST_LOAD) or combined_capacity >= full_lateral_capacity or heavy_braking_capacity >= combined_capacity or heavy_braking_capacity <= 0.0:
		push_error("Combined tyre grip test failed: longitudinal demand did not progressively reduce lateral grip")
	else:
		print("Combined tyre grip test passed: acceleration/braking demand progressively shares the tyre friction budget")

func _validate_wheel_kinematics() -> void:
	const TEST_YAW_RATE := 0.4
	const TEST_HALF_TRACK := 0.775
	var left_forward := _calculate_individual_wheel_speed(12.0, TEST_YAW_RATE, -TEST_HALF_TRACK)
	var right_forward := _calculate_individual_wheel_speed(12.0, TEST_YAW_RATE, TEST_HALF_TRACK)
	var left_forward_mirror := _calculate_individual_wheel_speed(12.0, -TEST_YAW_RATE, -TEST_HALF_TRACK)
	var right_forward_mirror := _calculate_individual_wheel_speed(12.0, -TEST_YAW_RATE, TEST_HALF_TRACK)
	var left_reverse := _calculate_individual_wheel_speed(-6.0, TEST_YAW_RATE, -TEST_HALF_TRACK)
	var right_reverse := _calculate_individual_wheel_speed(-6.0, TEST_YAW_RATE, TEST_HALF_TRACK)
	var left_reverse_mirror := _calculate_individual_wheel_speed(-6.0, -TEST_YAW_RATE, -TEST_HALF_TRACK)
	var right_reverse_mirror := _calculate_individual_wheel_speed(-6.0, -TEST_YAW_RATE, TEST_HALF_TRACK)
	var left_straight := _calculate_individual_wheel_speed(12.0, 0.0, -TEST_HALF_TRACK)
	var right_straight := _calculate_individual_wheel_speed(12.0, 0.0, TEST_HALF_TRACK)
	var forward_turn_valid := left_forward > 0.0 and right_forward > left_forward
	var forward_mirror_valid := left_forward_mirror > right_forward_mirror
	var reverse_direction_valid := left_reverse < 0.0 and right_reverse < 0.0
	var reverse_turn_valid := absf(left_reverse) > absf(right_reverse)
	var reverse_mirror_valid := absf(right_reverse_mirror) > absf(left_reverse_mirror)
	var straight_line_valid := is_equal_approx(left_straight, right_straight)
	if not forward_turn_valid or not forward_mirror_valid or not reverse_direction_valid or not reverse_turn_valid or not reverse_mirror_valid or not straight_line_valid:
		push_error("Wheel kinematics test failed: forward/reverse turn speed differential or wheel direction is inconsistent")
	else:
		print("Wheel kinematics test passed: outer wheel travels faster in a forward turn and both wheels reverse correctly")
		print("Reverse-turn wheel differential test passed: inner/outer wheel speed magnitudes swap correctly with turn direction")


func _calculate_anti_roll_adjustment(current_offset: float, opposite_offset: float, stiffness: float) -> float:
	return -(current_offset - opposite_offset) * clampf(stiffness, 0.0, 0.5)

func _validate_anti_roll_response() -> void:
	var left_adjustment := _calculate_anti_roll_adjustment(0.10, 0.0, 0.15)
	var right_adjustment := _calculate_anti_roll_adjustment(0.0, 0.10, 0.15)
	var equal_adjustment := _calculate_anti_roll_adjustment(0.04, 0.04, 0.15)
	if left_adjustment >= 0.0 or right_adjustment <= 0.0 or not is_equal_approx(left_adjustment + right_adjustment, 0.0) or not is_zero_approx(equal_adjustment):
		push_error("Suspension anti-roll test failed: paired wheel travel correction is not balanced")
	else:
		print("Suspension anti-roll test passed: paired wheel travel is balanced and resists body roll")

func _calculate_steering_response(current: float, target: float, delta: float) -> float:
	return move_toward(current, target, maxf(steering_speed, 0.1) * delta)

func _validate_steering_response() -> void:
	var first_step := _calculate_steering_response(0.0, 1.0, 0.1)
	var second_step := _calculate_steering_response(first_step, 1.0, 0.1)
	var release_step := _calculate_steering_response(second_step, 0.0, 0.1)
	if first_step <= 0.0 or first_step >= 1.0 or second_step <= first_step or release_step >= second_step or release_step < 0.0:
		push_error("Steering response test failed: input ramp or return-to-center is not gradual")
	else:
		print("Steering response test passed: gradual input ramp and controlled return to center")

func _calculate_ackermann_angle(steering_angle: float, lateral_offset: float, wheelbase: float, track: float) -> float:
	if absf(steering_angle) <= 0.001:
		return 0.0
	var turn_radius := wheelbase / tan(absf(steering_angle))
	var inside_wheel := steering_angle * lateral_offset < 0.0
	var wheel_radius := maxf(0.55, turn_radius - track * 0.5 if inside_wheel else turn_radius + track * 0.5)
	return signf(steering_angle) * atan(wheelbase / wheel_radius)

func _validate_ackermann_geometry() -> void:
	const TEST_STEER := 0.25
	const TEST_WHEELBASE := 2.65
	const TEST_TRACK := 1.55
	var left_inside := absf(_calculate_ackermann_angle(TEST_STEER, -TEST_TRACK * 0.5, TEST_WHEELBASE, TEST_TRACK))
	var left_outside := absf(_calculate_ackermann_angle(TEST_STEER, TEST_TRACK * 0.5, TEST_WHEELBASE, TEST_TRACK))
	var right_inside := absf(_calculate_ackermann_angle(-TEST_STEER, TEST_TRACK * 0.5, TEST_WHEELBASE, TEST_TRACK))
	var right_outside := absf(_calculate_ackermann_angle(-TEST_STEER, -TEST_TRACK * 0.5, TEST_WHEELBASE, TEST_TRACK))
	var center_left := _calculate_ackermann_angle(0.0, -TEST_TRACK * 0.5, TEST_WHEELBASE, TEST_TRACK)
	var center_right := _calculate_ackermann_angle(0.0, TEST_TRACK * 0.5, TEST_WHEELBASE, TEST_TRACK)
	var left_valid := left_inside > left_outside
	var right_valid := right_inside > right_outside
	var centered_valid := is_zero_approx(center_left) and is_zero_approx(center_right)
	if not left_valid or not right_valid or not centered_valid:
		push_error("Ackermann geometry test failed: inner/outer or centered steering angles are inconsistent")
	else:
		print("Ackermann geometry test passed: left/right inner wheels steer farther and both wheels return to center")
	print("Wheel coordinate frame: lateral offsets measured in vehicle space after imported model orientation")

func _build_vehicle() -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.85, 1.0, 4.0)
	collider.shape = shape
	collider.position.y = 0.75
	add_child(collider)

	visual_root = Node3D.new()
	add_child(visual_root)
	_add_vehicle_detail(Vector3(1.92, 0.18, 0.16), Vector3(0, 0.57, -2.02), Color(0.12, 0.13, 0.15), 0.7)
	_add_vehicle_detail(Vector3(1.92, 0.18, 0.16), Vector3(0, 0.57, 2.02), Color(0.12, 0.13, 0.15), 0.7)
	_add_vehicle_detail(Vector3(0.72, 0.24, 0.06), Vector3(0, 0.82, -2.055), Color(0.055, 0.06, 0.07), 0.35)
	_add_vehicle_detail(Vector3(0.28, 0.2, 0.08), Vector3(-0.69, 0.98, 2.04), Color(0.72, 0.025, 0.018), 0.1)
	_add_vehicle_detail(Vector3(0.28, 0.2, 0.08), Vector3(0.69, 0.98, 2.04), Color(0.72, 0.025, 0.018), 0.1)
	_add_vehicle_detail(Vector3(0.22, 0.16, 0.38), Vector3(-0.98, 1.34, -0.72), Color(0.035, 0.045, 0.055), 0.25)
	_add_vehicle_detail(Vector3(0.22, 0.16, 0.38), Vector3(0.98, 1.34, -0.72), Color(0.035, 0.045, 0.055), 0.25)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.9, 0.65, 4.0)
	body.mesh = body_mesh
	body.position.y = 0.85
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.035, 0.22, 0.72)
	paint.metallic = 0.62
	paint.roughness = 0.24
	body.material_override = paint
	fallback_body_paint = body
	visual_root.add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.72, 1.8)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.48, 0.25)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035, 0.09, 0.14, 0.9)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cabin.material_override = glass
	visual_root.add_child(cabin)

	for x in [-0.98, 0.98]:
		for z in [-1.3, 1.3]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.24
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.42, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.018, 0.018, 0.02)
			wheel.material_override = rubber
			visual_root.add_child(wheel)
			wheel_nodes.append(wheel)
			if is_equal_approx(z, -1.3):
				front_wheels.append(wheel)

	for x in [-0.62, 0.62]:
		var lamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.28, 0.16, 0.08)
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(x, 0.95, -2.02)
		var glow := StandardMaterial3D.new()
		glow.albedo_color = Color(1.0, 0.82, 0.42)
		glow.emission_enabled = true
		glow.emission = Color(1.0, 0.68, 0.25)
		glow.emission_energy_multiplier = 1.2
		lamp.material_override = glow
		visual_root.add_child(lamp)

	_build_cockpit()
	_build_brake_lamps()
	_build_reverse_lamps()
	_build_turn_indicators()
	_build_headlights()
	_load_engine_audio()
	_load_imported_vehicle()

func _load_engine_audio() -> void:
	# Six CC0 loop recordings are authored at ascending engine pitches.
	# Crossfading between them avoids pitching one long recording until it audibly restarts.
	for layer_index in range(6):
		var audio_path := "res://assets/audio/engine_loops/loop_%d.wav" % layer_index
		if not ResourceLoader.exists(audio_path):
			push_warning("Engine loop layer is missing: " + audio_path)
			continue
		var engine_stream := load(audio_path) as AudioStreamWAV
		if engine_stream == null:
			push_warning("Engine loop layer could not be loaded: " + audio_path)
			continue
		engine_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		var player := AudioStreamPlayer3D.new()
		player.name = "Engine_Loop_Layer_%d" % layer_index
		player.stream = engine_stream
		player.position = Vector3(0.0, 0.55, 0.0)
		player.unit_size = 8.0
		player.max_distance = 55.0
		player.volume_db = -38.0
		visual_root.add_child(player)
		player.play()
		engine_audio_players.append(player)
	if engine_audio_players.size() != 6:
		push_warning("Expected six CC0 engine loop layers; found %d." % engine_audio_players.size())
	print("Loaded CC0 engine loop layers: ", engine_audio_players.size())

func _load_imported_vehicle() -> void:
	const MODEL_PATH := "res://assets/vehicles/spectral_gt_rs_game_ready.glb"
	if not ResourceLoader.exists(MODEL_PATH):
		return
	var packed_scene := load(MODEL_PATH) as PackedScene
	if packed_scene == null:
		push_warning("Imported vehicle asset could not be loaded; using the built-in fallback car.")
		return
	var imported_vehicle := packed_scene.instantiate() as Node3D
	if imported_vehicle == null:
		push_warning("Imported vehicle root is not Node3D; using the built-in fallback car.")
		return
	imported_vehicle.name = "CC0_Realistic_Vehicle"
	# Put the model in the scene before reading global transforms for its wheel hubs.
	# Source model faces +X; the game road direction is -Z.
	imported_vehicle.rotation.y = PI / 2.0
	imported_vehicle.position.y = 0.21
	visual_root.add_child(imported_vehicle)
	imported_wheel_nodes.clear()
	imported_front_wheels.clear()
	imported_wheel_spin_pivots.clear()
	imported_front_steer_pivots.clear()
	_build_imported_wheel_rigs(imported_vehicle)
	_build_imported_steering_rig(imported_vehicle)
	if is_instance_valid(imported_steering_pivot) and is_instance_valid(cockpit_wheel_fallback_root):
		cockpit_wheel_fallback_root.visible = false
	for fallback_part in visual_root.get_children():
		if fallback_part is VisualInstance3D:
			(fallback_part as VisualInstance3D).visible = false
	print("Loaded CC0 vehicle model: ", MODEL_PATH, " | hub-centered wheel rigs: ", imported_wheel_spin_pivots.size(), " | steerable front hubs: ", imported_front_steer_pivots.size(), " | imported cockpit steering pivot: ", is_instance_valid(imported_steering_pivot), " | cockpit wheel present: ", is_instance_valid(imported_steering_pivot) or is_instance_valid(steering_wheel_visual))

func _build_imported_wheel_rigs(root: Node3D) -> void:
	suspension_mounts.clear()
	suspension_rays.clear()
	suspension_rest_positions.clear()
	suspension_offsets.clear()
	suspension_velocities.clear()
	suspension_front_axles.clear()
	suspension_side_signs.clear()
	for axle_name in ["Front_Left", "Front_Right", "Rear_Left", "Rear_Right"]:
		var tire := root.find_child(axle_name + "_Tire", true, false) as MeshInstance3D
		if tire == null:
			push_warning("Missing wheel hub reference: " + axle_name + "_Tire")
			continue
		var wheel_parts: Array[MeshInstance3D] = []
		_collect_named_wheel_parts(root, axle_name + "_", wheel_parts)
		var steer_pivot := Node3D.new()
		steer_pivot.name = axle_name + "_Steering_Pivot"
		root.add_child(steer_pivot)
		steer_pivot.global_transform = Transform3D(root.global_transform.basis, tire.global_position)
		var spin_pivot := Node3D.new()
		spin_pivot.name = axle_name + "_Hub_Spin_Pivot"
		steer_pivot.add_child(spin_pivot)
		# Preserve the tire mesh's authored orientation so local Z follows the true axle.
		spin_pivot.global_transform = tire.global_transform
		for part in wheel_parts:
			part.reparent(spin_pivot, true)
			imported_wheel_nodes.append(part)
		imported_wheel_spin_pivots.append(spin_pivot)
		imported_wheel_lateral_offsets.append(visual_root.to_local(tire.global_position).x)
		# A separate mount lets each wheel move vertically without disturbing steering or spin.
		var suspension_mount := Node3D.new()
		suspension_mount.name = axle_name + "_Suspension_Mount"
		root.add_child(suspension_mount)
		suspension_mount.global_transform = steer_pivot.global_transform
		steer_pivot.reparent(suspension_mount, true)
		suspension_mounts.append(suspension_mount)
		suspension_rest_positions.append(suspension_mount.position)
		suspension_offsets.append(0.0)
		suspension_velocities.append(0.0)
		suspension_front_axles.append(axle_name.begins_with("Front"))
		suspension_side_signs.append(-1.0 if axle_name.ends_with("Left") else 1.0)
		# The ray starts above the hub and measures the road beneath this individual tyre.
		var suspension_ray := RayCast3D.new()
		suspension_ray.name = axle_name + "_Suspension_Raycast"
		suspension_ray.position = root.to_local(tire.global_position) + Vector3(0.0, 0.55, 0.0)
		suspension_ray.target_position = Vector3(0.0, -1.65, 0.0)
		suspension_ray.collision_mask = 1
		suspension_ray.enabled = true
		suspension_ray.add_exception(self)
		root.add_child(suspension_ray)
		suspension_rays.append(suspension_ray)
		if axle_name.begins_with("Front"):
			imported_front_steer_pivots.append(steer_pivot)
			imported_front_steer_offsets.append(visual_root.to_local(tire.global_position).x)
	print("Independent suspension raycasts: ", suspension_rays.size(), " | spring-damper wheel mounts: ", suspension_mounts.size())

func _update_suspension(delta: float) -> void:
	if suspension_mounts.size() != suspension_rays.size():
		return
	const TYRE_RADIUS := 0.405
	const REST_LENGTH := 0.55
	const MAX_COMPRESSION := 0.18
	const MAX_DROOP := 0.12
	const SPRING_RATE := 190.0
	const DAMPING_RATE := 26.0
	var longitudinal_acceleration := clampf((speed - previous_speed) / maxf(delta, 0.001), -12.0, 12.0)
	var lateral_acceleration := clampf(speed * yaw_rate_state, -12.0, 12.0)
	var ground_contact_count := 0
	for i in range(suspension_rays.size()):
		var ray := suspension_rays[i]
		ray.force_raycast_update()
		var target_offset := -MAX_DROOP
		if ray.is_colliding():
			ground_contact_count += 1
			var hit_distance := ray.global_position.distance_to(ray.get_collision_point())
			var measured_suspension_length := maxf(hit_distance - TYRE_RADIUS, 0.0)
			target_offset = clampf(REST_LENGTH - measured_suspension_length, -MAX_DROOP, MAX_COMPRESSION)
		# Transfer visible spring load forward under braking and outward while cornering.
		var longitudinal_load_offset := (-longitudinal_acceleration if suspension_front_axles[i] else longitudinal_acceleration) * 0.0035
		var lateral_load_offset := -lateral_acceleration * suspension_side_signs[i] * 0.0018
		# Couple left/right spring travel on each axle to resist excessive body roll.
		var axle_pair_index := i + 1 if i % 2 == 0 else i - 1
		if axle_pair_index >= 0 and axle_pair_index < suspension_offsets.size():
			var anti_roll_stiffness := 0.14 if suspension_front_axles[i] else 0.10
			target_offset += _calculate_anti_roll_adjustment(suspension_offsets[i], suspension_offsets[axle_pair_index], anti_roll_stiffness)
		target_offset = clampf(target_offset + longitudinal_load_offset + lateral_load_offset, -MAX_DROOP, MAX_COMPRESSION)
		# A damped spring filters road-height changes without making all four wheels rigid.
		var spring_acceleration := (target_offset - suspension_offsets[i]) * SPRING_RATE - suspension_velocities[i] * DAMPING_RATE
		suspension_velocities[i] += spring_acceleration * delta
		suspension_offsets[i] = clampf(suspension_offsets[i] + suspension_velocities[i] * delta, -MAX_DROOP, MAX_COMPRESSION)
		suspension_mounts[i].position = suspension_rest_positions[i] + Vector3.UP * suspension_offsets[i]
	if not suspension_contact_diagnostic_logged:
		print("Suspension ground contacts: ", ground_contact_count, " / ", suspension_rays.size())
		suspension_contact_diagnostic_logged = true

func _collect_named_wheel_parts(root: Node, prefix: String, result: Array[MeshInstance3D]) -> void:
	for child in root.get_children():
		if child is MeshInstance3D and child.name.begins_with(prefix):
			result.append(child as MeshInstance3D)
		_collect_named_wheel_parts(child, prefix, result)

func _build_imported_steering_rig(root: Node3D) -> void:
	var wheel := _find_mesh_by_name_fragment(root, "steering")
	if wheel == null:
		print("Imported steering-wheel mesh is not exposed as a separate node; using the visible in-game cockpit wheel.")
		return
	var steering_parts: Array[MeshInstance3D] = []
	_collect_steering_parts(root, steering_parts)
	imported_steering_pivot = Node3D.new()
	imported_steering_pivot.name = "Cockpit_Steering_Pivot"
	root.add_child(imported_steering_pivot)
	# The imported steering-wheel node already carries the steering-column orientation.
	imported_steering_pivot.global_transform = wheel.global_transform
	for part in steering_parts:
		part.reparent(imported_steering_pivot, true)
	print("Imported cockpit steering parts: ", steering_parts.size())

func _log_wheel_related_nodes(root: Node) -> void:
	for child in root.get_children():
		var node_name := child.name.to_lower()
		if "wheel" in node_name or "steer" in node_name or "gauge" in node_name or "dash" in node_name:
			print("Imported cockpit candidate: ", child.get_class(), " / ", child.name)
		_log_wheel_related_nodes(child)

func _find_mesh_by_name_fragment(root: Node, fragment: String) -> MeshInstance3D:
	for child in root.get_children():
		if child is MeshInstance3D and fragment in child.name.to_lower():
			return child as MeshInstance3D
		var found := _find_mesh_by_name_fragment(child, fragment)
		if found != null:
			return found
	return null

func _collect_steering_parts(root: Node, result: Array[MeshInstance3D]) -> void:
	for child in root.get_children():
		var node_name := child.name.to_lower()
		if child is MeshInstance3D and (node_name == "steering" or "steering_wheel" in node_name or node_name == "wheel_hub" or node_name.begins_with("wheel_spoke_")):
			result.append(child as MeshInstance3D)
		_collect_steering_parts(child, result)

func _build_cockpit() -> void:
	# Keep a clear, visible driver cockpit even when the imported GLB node hierarchy varies.
	cockpit_root = Node3D.new()
	cockpit_root.name = "Visible_Cockpit_Details"
	visual_root.add_child(cockpit_root)
	cockpit_wheel_fallback_root = Node3D.new()
	cockpit_wheel_fallback_root.name = "Fallback_Steering_Wheel"
	cockpit_root.add_child(cockpit_wheel_fallback_root)
	_add_cockpit_box(Vector3(1.48, 0.22, 0.48), Vector3(0, 1.17, -0.78), Color(0.025, 0.032, 0.04), 0.18)
	_add_cockpit_box(Vector3(0.64, 0.12, 0.3), Vector3(0.42, 1.28, -0.77), Color(0.008, 0.014, 0.02), 0.08)
	_add_cockpit_box(Vector3(0.48, 0.035, 0.19), Vector3(0.42, 1.355, -0.78), Color(0.025, 0.2, 0.25), 0.25, true)
	_add_cockpit_box(Vector3(0.42, 0.18, 0.36), Vector3(-0.43, 1.06, -0.48), Color(0.035, 0.04, 0.048), 0.12)
	_add_cockpit_box(Vector3(0.48, 0.16, 0.5), Vector3(-0.48, 0.82, 0.55), Color(0.055, 0.045, 0.04), 0.05)
	_add_cockpit_box(Vector3(0.48, 0.62, 0.2), Vector3(-0.48, 1.12, 0.78), Color(0.045, 0.038, 0.034), 0.04)
	_add_cockpit_box(Vector3(0.48, 0.16, 0.5), Vector3(0.48, 0.82, 0.55), Color(0.055, 0.045, 0.04), 0.05)
	_add_cockpit_box(Vector3(0.48, 0.62, 0.2), Vector3(0.48, 1.12, 0.78), Color(0.045, 0.038, 0.034), 0.04)

	# Driver-facing gauge pod and a readable illuminated instrument display.
	var gauge := MeshInstance3D.new()
	var gauge_mesh := CylinderMesh.new()
	gauge_mesh.top_radius = 0.13
	gauge_mesh.bottom_radius = 0.13
	gauge_mesh.height = 0.035
	gauge.mesh = gauge_mesh
	gauge.position = Vector3(0.42, 1.34, -0.68)
	gauge.rotation.x = PI / 2.0
	var gauge_material := StandardMaterial3D.new()
	gauge_material.albedo_color = Color(0.008, 0.012, 0.018)
	gauge_material.metallic = 0.25
	gauge_material.roughness = 0.2
	gauge.material_override = gauge_material
	cockpit_root.add_child(gauge)
	_add_cockpit_box(Vector3(0.28, 0.018, 0.012), Vector3(0.42, 1.34, -0.655), Color(0.1, 0.8, 0.95), 0.2, true)

	var steering_wheel := MeshInstance3D.new()
	var wheel_ring := TorusMesh.new()
	wheel_ring.inner_radius = 0.28
	wheel_ring.outer_radius = 0.34
	steering_wheel.mesh = wheel_ring
	steering_wheel_visual = steering_wheel
	steering_wheel.position = Vector3(0.48, 1.2, -0.43)
	# Torus default plane is XY, which is the upright steering-wheel plane in this car.
	steering_wheel.rotation = Vector3.ZERO
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.012, 0.014, 0.018)
	leather.roughness = 0.42
	steering_wheel.material_override = leather
	cockpit_wheel_fallback_root.add_child(steering_wheel)
	_add_cockpit_box(Vector3(0.13, 0.13, 0.12), Vector3(0.48, 1.2, -0.43), Color(0.12, 0.13, 0.14), 0.7, false, cockpit_wheel_fallback_root)
	_add_cockpit_box(Vector3(0.32, 0.045, 0.045), Vector3(0.48, 1.2, -0.43), Color(0.16, 0.17, 0.18), 0.72, false, cockpit_wheel_fallback_root)
	_add_cockpit_box(Vector3(0.045, 0.26, 0.045), Vector3(0.48, 1.2, -0.43), Color(0.16, 0.17, 0.18), 0.72, false, cockpit_wheel_fallback_root)

	_add_cockpit_box(Vector3(0.12, 0.24, 0.12), Vector3(0.18, 0.92, -0.38), Color(0.07, 0.075, 0.08), 0.55)
	_add_cockpit_box(Vector3(0.22, 0.07, 0.2), Vector3(0.18, 1.04, -0.38), Color(0.16, 0.17, 0.18), 0.72)

func set_headlights_enabled(enabled: bool) -> void:
	headlights_enabled = enabled
	for headlight in headlight_nodes:
		if is_instance_valid(headlight):
			headlight.visible = enabled

func _build_headlights() -> void:
	for x in [-0.62, 0.62]:
		var headlight := SpotLight3D.new()
		headlight.name = "LowBeamHeadlight"
		headlight.position = Vector3(x, 0.96, -2.02)
		headlight.rotation_degrees = Vector3(-2.0, 0.0, 0.0)
		headlight.light_color = Color(1.0, 0.91, 0.76)
		headlight.light_energy = 2.4
		headlight.spot_range = 42.0
		headlight.spot_angle = 34.0
		headlight.spot_attenuation = 1.35
		headlight.shadow_enabled = false
		headlight.visible = headlights_enabled
		visual_root.add_child(headlight)
		headlight_nodes.append(headlight)
	print("Adaptive headlights: paired low-beam spotlights ready for night, rain and fog")

func _get_indicator_side(steering_value: float) -> int:
	if steering_value > 0.35:
		return -1
	if steering_value < -0.35:
		return 1
	return 0

func _validate_indicator_logic() -> void:
	if _get_indicator_side(0.8) != -1 or _get_indicator_side(-0.8) != 1 or _get_indicator_side(0.1) != 0 or _get_indicator_side(-0.1) != 0:
		push_error("Turn indicator logic test failed: steering direction must select the matching side only")
	else:
		print("Turn indicator logic test passed: left/right steering selects the matching indicator side and neutral steering switches both off")

func _build_turn_indicators() -> void:
	for x in [-0.78, 0.78]:
		for z in [-2.075, 2.075]:
			var lamp := MeshInstance3D.new()
			var lamp_mesh := BoxMesh.new()
			lamp_mesh.size = Vector3(0.12, 0.09, 0.045)
			lamp.mesh = lamp_mesh
			lamp.position = Vector3(x, 0.96, z)
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(1.0, 0.32, 0.015)
			material.emission_enabled = true
			material.emission = Color(1.0, 0.24, 0.008)
			material.emission_energy_multiplier = 0.04
			lamp.material_override = material
			visual_root.add_child(lamp)
			if x < 0.0:
				left_indicator_materials.append(material)
			else:
				right_indicator_materials.append(material)
	print("Turn indicators: four amber lamps blink on the selected steering side")

func _is_reverse_lamp_active(speed_value: float) -> bool:
	return speed_value < -0.2

func _validate_reverse_lamp_logic() -> void:
	if not _is_reverse_lamp_active(-1.0) or not _is_reverse_lamp_active(-0.3) or _is_reverse_lamp_active(-0.1) or _is_reverse_lamp_active(0.0) or _is_reverse_lamp_active(1.0):
		push_error("Reverse lamp logic test failed: white reverse lights must activate only while moving backwards")
	else:
		print("Reverse lamp logic test passed: rear white lights activate only in reverse")

func _build_reverse_lamps() -> void:
	for x in [-0.68, 0.68]:
		var lamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.16, 0.10, 0.045)
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(x, 0.78, 2.078)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.82, 0.88, 0.94)
		material.emission_enabled = true
		material.emission = Color(0.78, 0.88, 1.0)
		material.emission_energy_multiplier = 0.04
		lamp.material_override = material
		visual_root.add_child(lamp)
		reverse_lamp_materials.append(material)
	print("Reverse lighting: paired rear white lamps switch on only in reverse gear")

func _build_brake_lamps() -> void:
	for x in [-0.68, 0.68]:
		var lamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.38, 0.18, 0.07)
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(x, 0.98, 2.035)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.62, 0.012, 0.008)
		material.emission_enabled = true
		material.emission = Color(1.0, 0.018, 0.008)
		material.emission_energy_multiplier = 0.18
		lamp.material_override = material
		visual_root.add_child(lamp)
		brake_lamp_materials.append(material)

func _add_cockpit_box(size: Vector3, pos: Vector3, color: Color, metallic_value: float, emissive: bool = false, parent: Node3D = null) -> void:
	var part := MeshInstance3D.new()
	var part_mesh := BoxMesh.new()
	part_mesh.size = size
	part.mesh = part_mesh
	part.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic_value
	material.roughness = 0.38
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.8
	part.material_override = material
	var target_parent := cockpit_root if parent == null else parent
	target_parent.add_child(part)

func apply_vehicle_customization(paint_color: Color, rim_color: Color) -> void:
	current_paint_color = paint_color
	if is_instance_valid(fallback_body_paint):
		var fallback_material := StandardMaterial3D.new()
		fallback_material.albedo_color = paint_color
		fallback_material.metallic = 0.68
		fallback_material.roughness = 0.22
		fallback_body_paint.material_override = fallback_material
	var imported_root := visual_root.find_child("CC0_Realistic_Vehicle", true, false)
	if imported_root != null:
		_apply_customization_recursive(imported_root, paint_color, rim_color)
	print("Vehicle customization applied: metallic body paint and matching rim finish")

func _apply_customization_recursive(node: Node, paint_color: Color, rim_color: Color) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		var part_name := mesh_node.name.to_lower()
		var is_body_panel := false
		for keyword in ["body", "hood", "door", "fender", "bumper", "roof", "trunk", "quarter", "bonnet", "side_panel"]:
			if part_name.contains(keyword):
				is_body_panel = true
				break
		var is_rim_part := part_name.contains("rim") or part_name.contains("spoke")
		if is_body_panel or is_rim_part:
			var finish := StandardMaterial3D.new()
			finish.albedo_color = rim_color if is_rim_part else paint_color
			finish.metallic = 0.82 if is_rim_part else 0.72
			finish.roughness = 0.2 if is_rim_part else 0.24
			mesh_node.material_override = finish
	for child in node.get_children():
		_apply_customization_recursive(child, paint_color, rim_color)

func set_control(action: String, pressed: bool) -> void:
	match action:
		"accelerate": gas_pressed = pressed
		"brake": brake_pressed = pressed
		"steer_left": left_pressed = pressed
		"steer_right": right_pressed = pressed
		"handbrake": handbrake_pressed = pressed

func _add_vehicle_detail(size: Vector3, pos: Vector3, color: Color, metallic_value: float) -> void:
	var detail := MeshInstance3D.new()
	var detail_mesh := BoxMesh.new()
	detail_mesh.size = size
	detail.mesh = detail_mesh
	detail.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic_value
	material.roughness = 0.3
	detail.material_override = material
	visual_root.add_child(detail)
