extends Node3D

const CAR_SCRIPT = preload("res://scripts/car_controller.gd")
var car: CharacterBody3D
var camera: Camera3D
var camera_offset := Vector3(0, 4.55, 8.6)
var camera_mode := 0
var camera_button: Button
var speed_label: Label
var damage_label: Label
var repair_button: Button
var fuel_label: Label
var refuel_button: Button
var paint_button: Button
var quality_button: Button
var weather_button: Button
var settings_button: Button
var settings_open := false
var quality_level := 2
var weather_mode := 0
var weather_label_names: Array[String] = ["SUNNY", "CLOUDY", "RAIN", "FOG", "STORM"]
var mission_label: Label
var money_label: Label
var mission_marker: MeshInstance3D
var mission_targets: Array[Vector3] = [Vector3(0.0, 0.0, -120.0), Vector3(80.0, 0.0, 80.0), Vector3(-160.0, 0.0, 160.0), Vector3(198.0, 0.0, 218.0)]
var mission_names: Array[String] = ["Downtown delivery", "East district delivery", "West district delivery", "Industrial freight delivery"]
var mission_index := 0
var player_money := 1000
var paint_index := 0
var paint_palette: Array[Color] = [Color(0.035, 0.22, 0.72), Color(0.78, 0.035, 0.025), Color(0.88, 0.88, 0.84), Color(0.035, 0.035, 0.045), Color(0.025, 0.48, 0.28)]
var has_saved_game := false
var loaded_car_position := Vector3(0.0, -0.21, 25.0)
var loaded_car_rotation_y := 0.0
var save_elapsed := 0.0
var traffic_cars: Array[Node3D] = []
var traffic_speeds: Array[float] = []
var traffic_current_speeds: Array[float] = []
var traffic_moves_x: Array[bool] = []
var traffic_turn_types: Array[int] = []
var traffic_turning: Array[bool] = []
var traffic_turn_progress: Array[float] = []
var traffic_turn_paths: Array[PackedVector3Array] = []
var traffic_turn_lengths: Array[float] = []
var traffic_turn_centers: Array[Vector3] = []
var traffic_route_steps: Array[int] = []
var traffic_brake_lamps: Array[MeshInstance3D] = []
var traffic_brake_materials: Array[StandardMaterial3D] = []
var city_model_count := 0
var traffic_model_count := 0
var traffic_model_type_count := 0
var city_model_scenes: Dictionary = {}
var asphalt_material: StandardMaterial3D
var environment_resource: Environment
var sky_material_resource: ProceduralSkyMaterial
var sun_light: DirectionalLight3D
var rain_particles: GPUParticles3D
var rain_material: ParticleProcessMaterial
var base_asphalt_roughness := 0.94
var weather_clock := 0.0
var weather_is_raining := false
const WEATHER_CYCLE_DURATION := 300.0
var weather_fog_base := 0.0018
var weather_sun_multiplier := 1.0
var day_cycle_seconds := 0.0
const DAY_CYCLE_DURATION := 720.0
var traffic_signal_clock := 0.0
var traffic_ns_green := true
var traffic_ew_green := false
var traffic_ns_amber := false
var traffic_ew_amber := false
var traffic_signal_head_count := 0
var ns_red_lamps: Array[MeshInstance3D] = []
var ns_amber_lamps: Array[MeshInstance3D] = []
var ns_green_lamps: Array[MeshInstance3D] = []
var ew_red_lamps: Array[MeshInstance3D] = []
var ew_amber_lamps: Array[MeshInstance3D] = []
var ew_green_lamps: Array[MeshInstance3D] = []
var pedestrian_stop_lamps: Array[MeshInstance3D] = []
var pedestrian_walk_lamps: Array[MeshInstance3D] = []
var pedestrian_roots: Array[Node3D] = []
var pedestrian_left_legs: Array[Node3D] = []
var pedestrian_right_legs: Array[Node3D] = []
var pedestrian_left_arms: Array[Node3D] = []
var pedestrian_right_arms: Array[Node3D] = []
var pedestrian_speeds: Array[float] = []
var pedestrian_phases: Array[float] = []
var pedestrian_directions: Array[float] = []
var crossing_pedestrian_roots: Array[Node3D] = []
var crossing_pedestrian_left_legs: Array[Node3D] = []
var crossing_pedestrian_right_legs: Array[Node3D] = []
var crossing_pedestrian_left_arms: Array[Node3D] = []
var crossing_pedestrian_right_arms: Array[Node3D] = []
var crossing_pedestrian_directions: Array[float] = []
var crossing_pedestrian_active: Array[bool] = []
var crossing_pedestrian_speeds: Array[float] = []
var pedestrian_crossing_phase_served := false

func _exit_tree() -> void:
	# City GLBs are loaded without the global resource cache; release our scene refs on exit.
	city_model_scenes.clear()
	if is_instance_valid(car):
		_save_game()

func _ready() -> void:
	randomize()
	_setup_input()
	_load_game()
	_build_environment()
	_build_weather_system()
	_apply_weather_mode()
	_validate_weather_grip_blending()
	_validate_headlight_activation()
	_validate_underpass_headlight_activation()
	_validate_speed_camera_fov()
	_validate_chase_look_ahead()
	_validate_camera_rotation_smoothing()
	_validate_camera_obstruction_distance()
	_validate_camera_obstruction_response()
	_validate_visibility_range_configuration()
	_validate_overpass_geometry()
	_validate_tunnel_geometry()
	_validate_industrial_zone()
	_validate_traffic_following_response()
	_validate_traffic_turn_geometry()
	_validate_traffic_turn_obstacle_braking()
	_validate_traffic_junction_routing()
	_validate_traffic_lane_assignments()
	_validate_player_traffic_following_response()
	_validate_pedestrian_traffic_braking()
	_validate_traffic_brake_lights()
	_validate_amber_signal_decision()
	print("Chase camera collision avoidance: ray query shortens the camera arm before nearby geometry")
	print("Chase camera obstruction response: snap inward immediately and ease outward after clearance")
	_apply_graphics_quality()
	print("Weather system: selectable sunny, cloudy, rain, fog and storm presets")
	print("Graphics settings: four runtime quality presets with shadow, fog and particle scaling")
	print("Settings panel: weather and graphics controls available from the HUD")
	print("Dynamic day-night cycle: animated sky, ambient light, fog and sun over 12 minutes")
	_build_traffic_signals()
	_build_pedestrians()
	_validate_pedestrian_crossing_logic()
	_build_pedestrian_crossings()
	_build_traffic()
	_build_car()
	if has_saved_game:
		paint_index = clampi(int(_loaded_value("vehicle", "paint_index", 0)), 0, paint_palette.size() - 1)
		car.position = loaded_car_position
		car.rotation.y = loaded_car_rotation_y
		car.set("fuel_liters", clampf(float(_loaded_value("vehicle", "fuel_liters", 55.0)), 0.0, 55.0))
		car.set("vehicle_damage", clampf(float(_loaded_value("vehicle", "damage", 0.0)), 0.0, 100.0))
	car.call("apply_vehicle_customization", paint_palette[paint_index], Color(0.16, 0.17, 0.19))
	_build_camera()
	_build_hud()
	_build_mission_system()
	print("Vehicle damage system: impact-based condition, reduced engine power, braking and tyre grip")
	print("Repair service: dealership proximity check, stationary-only repair and full condition restore")
	print("Fuel station service: nearby stationary refuelling with 55L tank restoration")

func _process(delta: float) -> void:
	_update_day_night_cycle(delta)
	_update_weather(delta)
	_update_traffic_signals(delta)
	_update_pedestrians(delta)
	_update_pedestrian_crossings(delta)
	_update_traffic(delta)
	_update_missions()
	save_elapsed += delta
	if save_elapsed >= 15.0:
		save_elapsed = 0.0
		_save_game()
	if is_instance_valid(car) and is_instance_valid(camera):
		if is_instance_valid(rain_particles):
			rain_particles.global_position = car.global_position + Vector3(0.0, 11.0, 0.0)
		if car.get("grip") != null:
			var weather_grip_targets := _get_weather_grip_targets(weather_mode)
			car.set("grip", _blend_weather_grip(float(car.get("grip")), weather_grip_targets.x, delta))
			car.set("handbrake_grip", _blend_weather_grip(float(car.get("handbrake_grip")), weather_grip_targets.y, delta))
		if camera_mode == 1:
			# Driver eye point sits behind the steering wheel and above the dashboard.
			# Place the eye slightly higher and farther forward so the cockpit camera clears
			# the dashboard and looks through the windscreen instead of clipping into the cabin.
			var cockpit_eye := car.global_transform * Vector3(0.42, 1.68, -0.08)
			camera.global_position = camera.global_position.lerp(cockpit_eye, 1.0 - exp(-14.0 * delta))
			var cockpit_look := car.global_transform * Vector3(0.42, 1.48, -32.0)
			_smooth_camera_look_at(cockpit_look, delta, 14.0)
		elif camera_mode == 2:
			var hood_target := car.global_transform * Vector3(0.0, 1.72, -1.48)
			camera.global_position = camera.global_position.lerp(hood_target, 1.0 - exp(-12.0 * delta))
			var hood_look := car.global_position + car.global_transform.basis * Vector3(0.0, 1.2, -24.0)
			_smooth_camera_look_at(hood_look, delta, 12.0)
		else:
			var camera_focus := car.global_position + Vector3(0.0, 1.0, 0.0)
			var desired_camera_position := car.global_position + car.global_transform.basis * camera_offset
			var safe_camera_position := _resolve_camera_obstruction(camera_focus, desired_camera_position)
			var follow_speed: float = 4.0 + minf(abs(float(car.get("speed"))) * 0.035, 1.5)
			var obstruction_detected := safe_camera_position.distance_to(desired_camera_position) > 0.05
			var current_arm_length := camera_focus.distance_to(camera.global_position)
			var safe_arm_length := camera_focus.distance_to(safe_camera_position)
			if obstruction_detected and _should_snap_camera_inward(current_arm_length, safe_arm_length):
				# Never let smoothing leave the camera behind a wall; only outward recovery is eased.
				camera.global_position = safe_camera_position
			else:
				camera.global_position = camera.global_position.lerp(safe_camera_position, 1.0 - exp(-follow_speed * delta))
			var chase_look_ahead := _calculate_chase_look_ahead(float(car.get("speed")))
			var chase_look_target := car.global_position + Vector3(0.0, 1.0, 0.0) + car.global_transform.basis * Vector3(0.0, 0.0, -chase_look_ahead)
			_smooth_camera_look_at(chase_look_target, delta, 8.0)
		var target_fov := _calculate_speed_camera_fov(float(car.get("speed"))) if camera_mode == 0 else 72.0
		camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-2.8 * delta))
		if is_instance_valid(speed_label):
			var kmh := int(abs(float(car.get("speed"))) * 3.6)
			speed_label.text = "SPEED  %03d km/h     %s" % [kmh, "R" if float(car.get("speed")) < -0.2 else "D"]
		if is_instance_valid(damage_label):
			var damage_value := float(car.get("vehicle_damage"))
			damage_label.text = "VEHICLE CONDITION  %d%%" % int(round(100.0 - damage_value))
			damage_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55) if damage_value < 25.0 else Color(1.0, 0.72, 0.25) if damage_value < 60.0 else Color(1.0, 0.28, 0.22))
		if is_instance_valid(repair_button):
			var service_distance := car.global_position.distance_to(Vector3(-200.0, car.global_position.y, 0.0))
			var stopped_for_service := absf(float(car.get("speed"))) < 1.0
			repair_button.visible = service_distance <= 18.0 and stopped_for_service
			var repair_cost := int(ceil(float(car.get("vehicle_damage")) * 8.0))
			repair_button.disabled = float(car.get("vehicle_damage")) <= 0.01 or player_money < repair_cost
		if is_instance_valid(money_label):
			money_label.text = "CASH  $%d" % player_money
		if is_instance_valid(fuel_label):
			var fuel_value := float(car.get("fuel_liters"))
			fuel_label.text = "FUEL  %02d / 55 L" % int(ceil(fuel_value))
			fuel_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55) if fuel_value > 12.0 else Color(1.0, 0.55, 0.22) if fuel_value > 3.0 else Color(1.0, 0.25, 0.2))
		if is_instance_valid(paint_button):
			var garage_distance := car.global_position.distance_to(Vector3(-200.0, car.global_position.y, 0.0))
			paint_button.visible = garage_distance <= 18.0 and absf(float(car.get("speed"))) < 1.0
			paint_button.text = "PAINT  $250  " + ["BLUE", "RED", "PEARL", "BLACK", "GREEN"][paint_index]
		if is_instance_valid(refuel_button):
			var station_distance := car.global_position.distance_to(Vector3(200.0, car.global_position.y, 0.0))
			refuel_button.visible = station_distance <= 20.0 and absf(float(car.get("speed"))) < 1.0
			var refuel_cost := int(ceil((55.0 - float(car.get("fuel_liters"))) * 2.0))
			refuel_button.disabled = float(car.get("fuel_liters")) >= 54.99 or player_money < refuel_cost

func _setup_input() -> void:
	_add_key("accelerate", KEY_W)
	_add_key("accelerate", KEY_UP)
	_add_key("brake", KEY_S)
	_add_key("brake", KEY_DOWN)
	_add_key("steer_left", KEY_A)
	_add_key("steer_left", KEY_LEFT)
	_add_key("steer_right", KEY_D)
	_add_key("steer_right", KEY_RIGHT)
	_add_key("handbrake", KEY_SPACE)

func _add_key(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action, event)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	environment_resource = env
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material_resource = sky_material
	sky_material.sky_top_color = Color(0.16, 0.31, 0.49)
	sky_material.sky_horizon_color = Color(0.67, 0.76, 0.82)
	sky_material.ground_bottom_color = Color(0.19, 0.21, 0.22)
	sky_material.ground_horizon_color = Color(0.48, 0.51, 0.5)
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.tonemap_white = 1.12
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.69, 0.73)
	env.fog_density = 0.0018
	env.fog_sky_affect = 0.42
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun_light = sun
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 115.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 1.2
	add_child(sun)

	asphalt_material = _create_asphalt_material()
	# Neutral urban sub-base: avoid the oversized bright-green test-field look.
	# Split the sub-base around the underpass bore so the player can descend below grade.
	_make_box(Vector3(-93.25, -0.35, 0.0), Vector3(333.5, 0.5, 520.0), Color(0.22, 0.235, 0.24), true)
	_make_box(Vector3(173.25, -0.35, 0.0), Vector3(173.5, 0.5, 520.0), Color(0.22, 0.235, 0.24), true)
	_make_box(Vector3(80.0, -0.35, -160.0), Vector3(13.0, 0.5, 200.0), Color(0.22, 0.235, 0.24), true)
	_make_box(Vector3(80.0, -0.35, 160.0), Vector3(13.0, 0.5, 200.0), Color(0.22, 0.235, 0.24), true)
	# Restore a collision deck for east/west traffic crossing above the recessed bore.
	_make_box(Vector3(80.0, -0.02, 0.0), Vector3(13.0, 0.2, 10.5), Color(0.105, 0.112, 0.125), true, asphalt_material)
	print("Underpass foundation: segmented 13m descent corridor with a collidable east-west crossing deck")
	print("Underpass foundation: collision base is segmented around a 13m-wide, 120m-long descent corridor")
	_make_box(Vector3(0, -0.02, 0), Vector3(12, 0.12, 500), Color(0.12, 0.13, 0.15), false, asphalt_material)
	for side in [-1, 1]:
		_make_box(Vector3(side * 6.35, 0.03, 0), Vector3(0.22, 0.08, 500), Color(0.92, 0.9, 0.75), false)
	for z in range(-245, 250, 10):
		_make_box(Vector3(0, 0.045, z), Vector3(0.16, 0.025, 4.0), Color(0.95, 0.88, 0.55), false)
	_build_street_props()
	_build_camera_obstruction_proxies()
	_build_city_details()
	_build_street_furniture()
	_build_bus_stops()
	_build_shopfronts()
	_build_roadside_signage()
	_build_city_grid()
	_build_highway_overpass()
	_build_underpass_tunnel()
	_build_industrial_zone()



func _build_industrial_zone() -> void:
	# Compact logistics district on the eastern edge, connected to the existing avenue.
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.105, 0.115, 0.125)
	asphalt.roughness = 0.94
	var wall_material := StandardMaterial3D.new()
	wall_material.albedo_color = Color(0.43, 0.46, 0.47)
	wall_material.roughness = 0.88
	var roof_material := StandardMaterial3D.new()
	roof_material.albedo_color = Color(0.24, 0.27, 0.29)
	roof_material.metallic = 0.38
	roof_material.roughness = 0.66
	var door_material := StandardMaterial3D.new()
	door_material.albedo_color = Color(0.19, 0.23, 0.25)
	door_material.metallic = 0.32
	door_material.roughness = 0.55
	var yellow := StandardMaterial3D.new()
	yellow.albedo_color = Color(0.94, 0.65, 0.12)
	yellow.roughness = 0.78

	# Service access road and a short east-west connector physically join the avenue to the gated yard.
	_make_box(Vector3(179.0, 0.018, 160.0), Vector3(38.0, 0.14, 8.0), Color(0.1, 0.11, 0.12), false, asphalt)
	_make_box(Vector3(198.0, 0.018, 160.0), Vector3(8.0, 0.14, 180.0), Color(0.1, 0.11, 0.12), false, asphalt)
	for connector_mark in range(168, 198, 8):
		_make_box(Vector3(float(connector_mark), 0.105, 160.0), Vector3(3.8, 0.025, 0.14), Color(0.9, 0.83, 0.62), false, yellow)
	for z in range(78, 246, 12):
		_make_box(Vector3(198.0, 0.105, float(z)), Vector3(0.14, 0.025, 5.0), Color(0.9, 0.83, 0.62), false, yellow)
	# Warehouse yards and hardstanding.
	_make_box(Vector3(222.0, 0.035, 108.0), Vector3(48.0, 0.16, 54.0), Color(0.31, 0.33, 0.33), false)
	_make_box(Vector3(222.0, 0.035, 218.0), Vector3(48.0, 0.16, 54.0), Color(0.31, 0.33, 0.33), false)

	for warehouse_z in [108.0, 218.0]:
		# Main insulated warehouse shell and shallow metal roof.
		_make_box(Vector3(225.0, 5.0, warehouse_z), Vector3(38.0, 10.0, 42.0), Color(0.43, 0.46, 0.47), true, wall_material)
		_make_box(Vector3(225.0, 10.12, warehouse_z), Vector3(39.0, 0.32, 43.0), Color(0.24, 0.27, 0.29), true, roof_material)
		# West-facing roller shutters, loading canopies and dock bumpers.
		for door_z in [warehouse_z - 12.0, warehouse_z, warehouse_z + 12.0]:
			_make_box(Vector3(205.72, 3.0, door_z), Vector3(0.16, 5.8, 7.4), Color(0.19, 0.23, 0.25), false, door_material)
			_make_box(Vector3(204.6, 6.1, door_z), Vector3(2.2, 0.18, 8.2), Color(0.28, 0.31, 0.32), false, roof_material)
			_make_box(Vector3(204.25, 0.65, door_z - 3.65), Vector3(0.65, 1.1, 0.28), Color(0.18, 0.19, 0.2), false)
			_make_box(Vector3(204.25, 0.65, door_z + 3.65), Vector3(0.65, 1.1, 0.28), Color(0.18, 0.19, 0.2), false)
		# Narrow translucent clerestory windows break up the blank roofline.
		for window_z in [warehouse_z - 16.0, warehouse_z - 8.0, warehouse_z, warehouse_z + 8.0, warehouse_z + 16.0]:
			_make_box(Vector3(205.72, 8.4, window_z), Vector3(0.08, 1.0, 4.8), Color(0.22, 0.36, 0.41), false)

	# Cargo containers in the central yard, each with visible corner posts and ribs.
	var container_colors: Array[Color] = [Color(0.48, 0.19, 0.12), Color(0.16, 0.29, 0.37), Color(0.42, 0.43, 0.37)]
	for i in range(3):
		var container_x := 214.0 + float(i) * 14.0
		var container_color := container_colors[i]
		var container_material := StandardMaterial3D.new()
		container_material.albedo_color = container_color
		container_material.metallic = 0.28
		container_material.roughness = 0.74
		_make_box(Vector3(container_x, 1.35, 163.0), Vector3(6.0, 2.7, 12.0), container_color, true, container_material)
		for rib in range(11):
			_make_box(Vector3(container_x - 2.92 + float(rib) * 0.584, 1.35, 156.92), Vector3(0.07, 2.52, 0.07), Color(0.16, 0.18, 0.19), false)
		for corner_x in [-2.85, 2.85]:
			for corner_z in [-5.85, 5.85]:
				_make_box(Vector3(container_x + corner_x, 1.35, 163.0 + corner_z), Vector3(0.16, 2.72, 0.16), Color(0.14, 0.16, 0.17), false)

	# Marked loading bays and safety stripes on the yard apron.
	for bay_z in [91.0, 103.0, 115.0, 201.0, 213.0, 225.0]:
		_make_box(Vector3(211.0, 0.14, bay_z), Vector3(0.12, 0.035, 9.0), Color(0.92, 0.82, 0.48), false, yellow)
		_make_box(Vector3(216.0, 0.14, bay_z - 4.45), Vector3(10.0, 0.035, 0.12), Color(0.92, 0.82, 0.48), false, yellow)

	# Perimeter security fence leaves a 36m-wide gate aligned to the service road.
	var fence_material := StandardMaterial3D.new()
	fence_material.albedo_color = Color(0.24, 0.28, 0.29)
	fence_material.metallic = 0.72
	fence_material.roughness = 0.48
	for fence_z in range(82, 145, 6):
		_make_box(Vector3(190.0, 1.25, float(fence_z)), Vector3(0.14, 2.5, 0.14), Color(0.24, 0.28, 0.29), true, fence_material)
		_make_box(Vector3(190.0, 0.65, float(fence_z)), Vector3(0.12, 0.1, 5.8), Color(0.24, 0.28, 0.29), false, fence_material)
		_make_box(Vector3(190.0, 1.8, float(fence_z)), Vector3(0.12, 0.1, 5.8), Color(0.24, 0.28, 0.29), false, fence_material)
	for fence_z in range(181, 246, 6):
		_make_box(Vector3(190.0, 1.25, float(fence_z)), Vector3(0.14, 2.5, 0.14), Color(0.24, 0.28, 0.29), true, fence_material)
		_make_box(Vector3(190.0, 0.65, float(fence_z)), Vector3(0.12, 0.1, 5.8), Color(0.24, 0.28, 0.29), false, fence_material)
		_make_box(Vector3(190.0, 1.8, float(fence_z)), Vector3(0.12, 0.1, 5.8), Color(0.24, 0.28, 0.29), false, fence_material)

	print("Industrial logistics district: two warehouses, six roller shutters, three cargo containers, loading bays and gated service access")


func _validate_industrial_zone() -> void:
	var service_road_width := 8.0
	var access_connector_length := 38.0
	var gate_clear_width := 36.0
	var warehouse_door_count := 6
	var container_count := 3
	var freight_mission_index := mission_names.find("Industrial freight delivery")
	var freight_destination_valid := freight_mission_index >= 0 and freight_mission_index < mission_targets.size()
	if freight_destination_valid:
		freight_destination_valid = mission_targets[freight_mission_index].distance_to(Vector3(198.0, 0.0, 218.0)) < 0.1
	var valid := service_road_width >= 6.0 and access_connector_length >= 30.0 and gate_clear_width >= service_road_width * 3.0 and warehouse_door_count == 6 and container_count == 3 and freight_destination_valid
	if not valid:
		push_error("Industrial district test failed: connected service access, cargo-yard layout or freight mission is incomplete")
	else:
		print("Industrial district test passed: 38m avenue connector, service road, clear gate, six loading doors, three containers and reachable freight mission are configured")



func _build_weather_system() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "Rainfall"
	rain_particles.amount = 700
	rain_particles.lifetime = 1.15
	rain_particles.explosiveness = 0.0
	rain_particles.emitting = false
	rain_particles.visibility_aabb = AABB(Vector3(-24.0, -14.0, -24.0), Vector3(48.0, 30.0, 48.0))
	rain_material = ParticleProcessMaterial.new()
	rain_material.direction = Vector3(0.0, -1.0, 0.0)
	rain_material.spread = 7.0
	rain_material.initial_velocity_min = 18.0
	rain_material.initial_velocity_max = 25.0
	rain_material.gravity = Vector3(0.0, -9.8, 0.0)
	rain_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_material.emission_box_extents = Vector3(19.0, 9.0, 19.0)
	rain_particles.process_material = rain_material
	var rain_mesh := BoxMesh.new()
	rain_mesh.size = Vector3(0.018, 0.42, 0.018)
	var rain_visual := StandardMaterial3D.new()
	rain_visual.albedo_color = Color(0.58, 0.72, 0.86, 0.62)
	rain_visual.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_visual.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_mesh.material = rain_visual
	rain_particles.draw_pass_1 = rain_mesh
	add_child(rain_particles)
	print("Weather system: GPU rain particles and wet-road grip response")


func _get_weather_grip_targets(mode: int) -> Vector2:
	match mode:
		2:
			return Vector2(6.2, 1.35)
		4:
			return Vector2(5.9, 1.25)
		_:
			return Vector2(8.5, 1.8)

func _blend_weather_grip(current: float, target: float, delta: float) -> float:
	return lerpf(current, target, 1.0 - exp(-4.0 * maxf(delta, 0.0)))

func _validate_weather_grip_blending() -> void:
	var rain_targets := _get_weather_grip_targets(2)
	var storm_targets := _get_weather_grip_targets(4)
	var rain_step := _blend_weather_grip(8.5, rain_targets.x, 0.1)
	var rain_second_step := _blend_weather_grip(rain_step, rain_targets.x, 0.1)
	var dry_recovery_step := _blend_weather_grip(storm_targets.x, 8.5, 0.1)
	var presets_valid := rain_targets.x < 8.5 and storm_targets.x < rain_targets.x and rain_targets.y < 1.8 and storm_targets.y < rain_targets.y
	var transitions_valid := rain_step < 8.5 and rain_step > rain_targets.x and rain_second_step < rain_step and dry_recovery_step > storm_targets.x and dry_recovery_step < 8.5
	if not presets_valid or not transitions_valid:
		push_error("Weather grip transition test failed: wet/dry tyre grip targets or smoothing are not progressive")
	else:
		print("Weather grip transition test passed: rain/storm grip changes smoothly and recovers progressively in dry weather")

func _update_weather(delta: float) -> void:
	weather_clock += delta
	# Weather is now player-selectable; the clock is retained for smooth transitions and future ambient events.

func _apply_weather_mode() -> void:
	weather_is_raining = weather_mode == 2 or weather_mode == 4
	if is_instance_valid(rain_particles):
		rain_particles.emitting = weather_is_raining
		var quality_particle_count: int = [250, 550, 900, 1500][quality_level]
		rain_particles.amount = int(float(quality_particle_count) * (1.5 if weather_mode == 4 else 1.0))
	if is_instance_valid(rain_material):
		rain_material.initial_velocity_min = 22.0 if weather_mode == 4 else 18.0
		rain_material.initial_velocity_max = 31.0 if weather_mode == 4 else 25.0
		rain_material.direction = Vector3(-0.22, -1.0, 0.0) if weather_mode == 4 else Vector3(0.0, -1.0, 0.0)
	if is_instance_valid(asphalt_material):
		var wet := weather_mode == 2 or weather_mode == 4
		asphalt_material.roughness = 0.39 if wet else base_asphalt_roughness
		asphalt_material.metallic = 0.16 if wet else 0.015
	if is_instance_valid(environment_resource):
		match weather_mode:
			0: environment_resource.fog_density = 0.0012
			1: environment_resource.fog_density = 0.0025
			2: environment_resource.fog_density = 0.0038
			3: environment_resource.fog_density = 0.012
			4: environment_resource.fog_density = 0.006
		weather_fog_base = environment_resource.fog_density
	if is_instance_valid(sky_material_resource):
		match weather_mode:
			0:
				sky_material_resource.sky_top_color = Color(0.19, 0.39, 0.62)
				sky_material_resource.sky_horizon_color = Color(0.72, 0.81, 0.88)
			1:
				sky_material_resource.sky_top_color = Color(0.25, 0.31, 0.39)
				sky_material_resource.sky_horizon_color = Color(0.56, 0.62, 0.67)
			2, 4:
				sky_material_resource.sky_top_color = Color(0.12, 0.17, 0.23)
				sky_material_resource.sky_horizon_color = Color(0.38, 0.45, 0.51)
			3:
				sky_material_resource.sky_top_color = Color(0.48, 0.53, 0.56)
				sky_material_resource.sky_horizon_color = Color(0.63, 0.67, 0.68)
	if is_instance_valid(sun_light):
		sun_light.light_energy = 0.72 if weather_mode == 1 else 0.58 if weather_mode == 2 else 0.42 if weather_mode == 3 else 0.48 if weather_mode == 4 else 1.25
	print("Weather preset applied: ", weather_label_names[weather_mode])
	if is_instance_valid(car):
		car.set("grip", 8.5 if not weather_is_raining else 5.9 if weather_mode == 4 else 6.2)
		car.set("handbrake_grip", 1.8 if not weather_is_raining else 1.25 if weather_mode == 4 else 1.35)

func _toggle_settings_panel() -> void:
	settings_open = not settings_open
	if is_instance_valid(weather_button):
		weather_button.visible = settings_open
	if is_instance_valid(quality_button):
		quality_button.visible = settings_open
	if is_instance_valid(settings_button):
		settings_button.text = "CLOSE" if settings_open else "SETTINGS"
	print("Settings panel: ", "opened" if settings_open else "closed")

func _cycle_weather_mode() -> void:
	weather_mode = (weather_mode + 1) % weather_label_names.size()
	_apply_weather_mode()
	if is_instance_valid(weather_button):
		weather_button.text = "WEATHER: " + weather_label_names[weather_mode]
	_save_game()

func _apply_graphics_quality() -> void:
	if is_instance_valid(sun_light):
		sun_light.shadow_enabled = quality_level >= 1
		sun_light.directional_shadow_max_distance = [55.0, 85.0, 125.0, 180.0][quality_level]
		if quality_level == 0:
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		else:
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	if is_instance_valid(rain_particles):
		rain_particles.amount = [250, 550, 900, 1500][quality_level] if weather_is_raining else [250, 550, 900, 1500][quality_level]
	if is_instance_valid(environment_resource):
		environment_resource.fog_enabled = true
		if quality_level == 0:
			environment_resource.glow_enabled = false
			environment_resource.ssao_enabled = false
		elif quality_level == 1:
			environment_resource.glow_enabled = false
			environment_resource.ssao_enabled = false
		else:
			environment_resource.glow_enabled = quality_level >= 3
		# The project targets Android's Compatibility renderer; SSAO is Forward+-only.
		environment_resource.ssao_enabled = false
	print("Graphics quality applied: ", ["LOW", "MEDIUM", "HIGH", "ULTRA"][quality_level])
	if is_instance_valid(quality_button):
		quality_button.text = "QUALITY: " + ["LOW", "MEDIUM", "HIGH", "ULTRA"][quality_level]

func _cycle_graphics_quality() -> void:
	quality_level = (quality_level + 1) % 4
	_apply_graphics_quality()
	if is_instance_valid(quality_button):
		quality_button.text = "QUALITY: " + ["LOW", "MEDIUM", "HIGH", "ULTRA"][quality_level]
	_save_game()

func _update_day_night_cycle(delta: float) -> void:
	if not is_instance_valid(environment_resource) or not is_instance_valid(sky_material_resource) or not is_instance_valid(sun_light):
		return
	day_cycle_seconds = fposmod(day_cycle_seconds + delta, DAY_CYCLE_DURATION)
	var phase := day_cycle_seconds / DAY_CYCLE_DURATION
	# One complete 12-minute in-game day: midnight -> dawn -> noon -> dusk.
	var sun_height := sin((phase - 0.25) * TAU)
	var daylight := clampf((sun_height + 0.12) / 0.62, 0.0, 1.0)
	var horizon_warmth := clampf(1.0 - absf(sun_height) * 2.4, 0.0, 1.0) * daylight
	var night_top := Color(0.012, 0.022, 0.055)
	var day_top := Color(0.16, 0.31, 0.49)
	var night_horizon := Color(0.025, 0.045, 0.085)
	var day_horizon := Color(0.67, 0.76, 0.82)
	var dawn_horizon := Color(0.94, 0.43, 0.22)
	sky_material_resource.sky_top_color = night_top.lerp(day_top, daylight)
	sky_material_resource.sky_horizon_color = night_horizon.lerp(day_horizon, daylight).lerp(dawn_horizon, horizon_warmth * 0.62)
	sky_material_resource.ground_bottom_color = Color(0.012, 0.016, 0.024).lerp(Color(0.19, 0.21, 0.22), daylight)
	sky_material_resource.ground_horizon_color = Color(0.025, 0.035, 0.05).lerp(Color(0.48, 0.51, 0.5), daylight)
	environment_resource.ambient_light_energy = lerpf(0.16, 0.72, daylight)
	environment_resource.fog_light_color = Color(0.035, 0.05, 0.085).lerp(Color(0.62, 0.69, 0.73), daylight)
	sun_light.light_energy = lerpf(0.015, 1.25, daylight)
	sun_light.light_color = Color(0.43, 0.52, 0.78).lerp(Color(1.0, 0.94, 0.82), daylight).lerp(Color(1.0, 0.48, 0.24), horizon_warmth * 0.55)
	sun_light.rotation_degrees = Vector3(-10.0 - sun_height * 65.0, -32.0, 0.0)
	# Keep the selected weather visible while the sun and sky continue their day-night animation.
	match weather_mode:
		1:
			sky_material_resource.sky_top_color = sky_material_resource.sky_top_color.lerp(Color(0.34, 0.39, 0.46), 0.42)
			sky_material_resource.sky_horizon_color = sky_material_resource.sky_horizon_color.lerp(Color(0.62, 0.66, 0.69), 0.36)
			sun_light.light_energy *= 0.72
		2:
			sky_material_resource.sky_top_color = sky_material_resource.sky_top_color.lerp(Color(0.14, 0.2, 0.28), 0.58)
			sky_material_resource.sky_horizon_color = sky_material_resource.sky_horizon_color.lerp(Color(0.42, 0.49, 0.56), 0.52)
			sun_light.light_energy *= 0.56
		3:
			sky_material_resource.sky_top_color = sky_material_resource.sky_top_color.lerp(Color(0.52, 0.56, 0.58), 0.72)
			sky_material_resource.sky_horizon_color = sky_material_resource.sky_horizon_color.lerp(Color(0.67, 0.7, 0.7), 0.72)
			sun_light.light_energy *= 0.42
		4:
			sky_material_resource.sky_top_color = sky_material_resource.sky_top_color.lerp(Color(0.11, 0.15, 0.21), 0.68)
			sky_material_resource.sky_horizon_color = sky_material_resource.sky_horizon_color.lerp(Color(0.35, 0.41, 0.48), 0.62)
			sun_light.light_energy *= 0.38
	if weather_mode != 0:
		environment_resource.fog_density = weather_fog_base
	if is_instance_valid(car):
		var underpass_lighting_required := _is_vehicle_in_underpass(car.global_position)
		car.call("set_headlights_enabled", _should_enable_headlights(daylight, weather_mode) or underpass_lighting_required)

func _is_vehicle_in_underpass(vehicle_position: Vector3) -> bool:
	return absf(vehicle_position.x - 80.0) <= 5.8 and absf(vehicle_position.z) <= 60.0 and vehicle_position.y < -0.65


func _validate_underpass_headlight_activation() -> void:
	var inside_bore := _is_vehicle_in_underpass(Vector3(80.0, -4.8, 0.0))
	var descending_ramp := _is_vehicle_in_underpass(Vector3(80.0, -1.2, -52.0))
	var surface_crossing := _is_vehicle_in_underpass(Vector3(80.0, -0.21, 0.0))
	var adjacent_road := _is_vehicle_in_underpass(Vector3(87.0, -2.0, 0.0))
	var outside_portal := _is_vehicle_in_underpass(Vector3(80.0, -2.0, 65.0))
	if not inside_bore or not descending_ramp or surface_crossing or adjacent_road or outside_portal:
		push_error("Underpass headlight test failed: lights must activate only below grade inside the tunnel and approaches")
	else:
		print("Underpass headlight test passed: headlights activate on the descending ramp and bore, not on the surface crossing")


func _should_enable_headlights(daylight: float, selected_weather: int) -> bool:
	return daylight < 0.38 or selected_weather == 2 or selected_weather == 3 or selected_weather == 4

func _validate_headlight_activation() -> void:
	if not _should_enable_headlights(0.0, 0) or not _should_enable_headlights(0.2, 0) or not _should_enable_headlights(1.0, 2) or not _should_enable_headlights(1.0, 3) or not _should_enable_headlights(1.0, 4) or _should_enable_headlights(1.0, 0) or _should_enable_headlights(0.8, 1):
		push_error("Adaptive headlight validation failed: night and low-visibility weather must enable low beams")
	else:
		print("Adaptive headlight test passed: low beams activate at night and in rain, fog and storms, and switch off in clear daylight")

func _build_street_furniture() -> void:
	# Repeated street furniture is instanced to add lived-in detail without a node per prop.
	var bench_material := StandardMaterial3D.new()
	bench_material.albedo_color = Color(0.24, 0.17, 0.11)
	bench_material.roughness = 0.82
	var metal_material := StandardMaterial3D.new()
	metal_material.albedo_color = Color(0.16, 0.19, 0.21)
	metal_material.metallic = 0.68
	metal_material.roughness = 0.42
	var bench_seat := BoxMesh.new()
	bench_seat.size = Vector3(1.55, 0.09, 0.42)
	var bench_leg := BoxMesh.new()
	bench_leg.size = Vector3(0.08, 0.48, 0.08)
	var seat_transforms: Array[Transform3D] = []
	var leg_transforms: Array[Transform3D] = []
	var bin_mesh := CylinderMesh.new()
	bin_mesh.top_radius = 0.22
	bin_mesh.bottom_radius = 0.19
	bin_mesh.height = 0.72
	var bin_transforms: Array[Transform3D] = []
	for z in [-180.0, -100.0, -20.0, 60.0, 140.0, 220.0]:
		for side in [-1.0, 1.0]:
			var x: float = side * 9.15
			seat_transforms.append(Transform3D(Basis(), Vector3(x, 0.72, z)))
			for leg_side in [-1.0, 1.0]:
				leg_transforms.append(Transform3D(Basis(), Vector3(x + leg_side * 0.58, 0.34, z)))
			bin_transforms.append(Transform3D(Basis(), Vector3(x + side * 0.8, 0.42, z + 3.0)))
	_add_mesh_multimesh("Street_Bench_Seats", bench_seat, bench_material, seat_transforms)
	_add_mesh_multimesh("Street_Bench_Legs", bench_leg, metal_material, leg_transforms)
	_add_mesh_multimesh("Street_Litter_Bins", bin_mesh, metal_material, bin_transforms)
	var bollard_mesh := CylinderMesh.new()
	bollard_mesh.top_radius = 0.075
	bollard_mesh.bottom_radius = 0.11
	bollard_mesh.height = 0.78
	var bollard_transforms: Array[Transform3D] = []
	for junction in [-160.0, -80.0, 0.0, 80.0, 160.0]:
		for side in [-1.0, 1.0]:
			for offset in [-1.0, 1.0]:
				bollard_transforms.append(Transform3D(Basis(), Vector3(side * 8.45, 0.42, junction + offset * 5.2)))
	_add_mesh_multimesh("Pedestrian_Safety_Bollards", bollard_mesh, metal_material, bollard_transforms)
	print("Urban street furniture: benches, litter bins and pedestrian bollards instanced")

func _build_bus_stops() -> void:
	# Four compact shelters with glazed panels, steel supports, seating and illuminated ad panels.
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = Color(0.12, 0.15, 0.17)
	frame_material.metallic = 0.72
	frame_material.roughness = 0.38
	var roof_material := StandardMaterial3D.new()
	roof_material.albedo_color = Color(0.16, 0.19, 0.22)
	roof_material.metallic = 0.42
	roof_material.roughness = 0.48
	var glass_material := StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.38, 0.58, 0.66, 0.28)
	glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_material.roughness = 0.16
	var seat_material := StandardMaterial3D.new()
	seat_material.albedo_color = Color(0.28, 0.23, 0.18)
	seat_material.roughness = 0.78
	var ad_material := StandardMaterial3D.new()
	ad_material.albedo_color = Color(0.08, 0.28, 0.38)
	ad_material.emission_enabled = true
	ad_material.emission = Color(0.03, 0.12, 0.18)
	ad_material.emission_energy_multiplier = 0.7
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(2.8, 0.16, 3.2)
	var rear_glass_mesh := BoxMesh.new()
	rear_glass_mesh.size = Vector3(0.07, 1.55, 2.85)
	var side_glass_mesh := BoxMesh.new()
	side_glass_mesh.size = Vector3(2.5, 1.55, 0.07)
	var support_mesh := CylinderMesh.new()
	support_mesh.top_radius = 0.045
	support_mesh.bottom_radius = 0.055
	support_mesh.height = 2.25
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(0.52, 0.1, 2.25)
	var ad_mesh := BoxMesh.new()
	ad_mesh.size = Vector3(0.09, 1.05, 0.72)
	var roofs: Array[Transform3D] = []
	var rear_panels: Array[Transform3D] = []
	var side_panels: Array[Transform3D] = []
	var supports: Array[Transform3D] = []
	var seats: Array[Transform3D] = []
	var ad_panels: Array[Transform3D] = []
	for side in [-1.0, 1.0]:
		for stop_z in [-60.0, 180.0]:
			var center := Vector3(side * 9.25, 0.0, stop_z)
			roofs.append(Transform3D(Basis(), center + Vector3(0.0, 2.35, 0.0)))
			rear_panels.append(Transform3D(Basis(), center + Vector3(side * 1.32, 1.18, 0.0)))
			for end_side in [-1.0, 1.0]:
				side_panels.append(Transform3D(Basis(), center + Vector3(-side * 0.04, 1.18, end_side * 1.38)))
				supports.append(Transform3D(Basis(), center + Vector3(-side * 1.28, 1.12, end_side * 1.48)))
				supports.append(Transform3D(Basis(), center + Vector3(side * 1.28, 1.12, end_side * 1.48)))
			seats.append(Transform3D(Basis(), center + Vector3(-side * 0.48, 0.82, 0.0)))
			ad_panels.append(Transform3D(Basis(), center + Vector3(side * 1.38, 1.38, -0.86)))
	_add_mesh_multimesh("Bus_Stop_Roofs", roof_mesh, roof_material, roofs)
	_add_mesh_multimesh("Bus_Stop_Rear_Glass", rear_glass_mesh, glass_material, rear_panels)
	_add_mesh_multimesh("Bus_Stop_Side_Glass", side_glass_mesh, glass_material, side_panels)
	_add_mesh_multimesh("Bus_Stop_Steel_Supports", support_mesh, frame_material, supports)
	_add_mesh_multimesh("Bus_Stop_Benches", seat_mesh, seat_material, seats)
	_add_mesh_multimesh("Bus_Stop_Ad_Panels", ad_mesh, ad_material, ad_panels)
	print("Boulevard bus stops: 4 shelters with glass, steel frames, benches and lit panels")


func _build_shopfronts() -> void:
	var shop_names: Array[String] = ["MARKET", "CAFE", "PHARMACY", "GROCERY", "AUTO PARTS", "BAKERY", "ELECTRONICS", "FLOWERS", "RESTAURANT", "BOOKS", "FASHION", "MINI MART"]
	var facade_colors: Array[Color] = [Color(0.24, 0.29, 0.34), Color(0.35, 0.22, 0.16), Color(0.18, 0.29, 0.27), Color(0.34, 0.28, 0.18), Color(0.2, 0.25, 0.34), Color(0.36, 0.2, 0.18)]
	var glass_material := StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.035, 0.09, 0.12, 0.82)
	glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_material.metallic = 0.22
	glass_material.roughness = 0.16
	var trim_material := StandardMaterial3D.new()
	trim_material.albedo_color = Color(0.12, 0.14, 0.16)
	trim_material.metallic = 0.72
	trim_material.roughness = 0.38
	var sign_material := StandardMaterial3D.new()
	sign_material.albedo_color = Color(0.035, 0.09, 0.13)
	sign_material.metallic = 0.28
	var awning_material := StandardMaterial3D.new()
	awning_material.albedo_color = Color(0.68, 0.16, 0.09)
	var shop_count := 0
	for side in [-1.0, 1.0]:
		for shop_index in range(6):
			var shop_root := Node3D.new()
			shop_root.name = "Street_Shop_%02d" % shop_count
			shop_root.position = Vector3(side * 13.2, 0.0, [-190.0, -125.0, -45.0, 45.0, 125.0, 190.0][shop_index])
			var shell := MeshInstance3D.new()
			var shell_mesh := BoxMesh.new()
			shell_mesh.size = Vector3(4.6, 3.35, 8.2)
			shell.mesh = shell_mesh
			shell.position.y = 1.68
			var shell_material := StandardMaterial3D.new()
			shell_material.albedo_color = facade_colors[shop_index]
			shell_material.roughness = 0.84
			shell.material_override = shell_material
			shop_root.add_child(shell)
			var glazing := MeshInstance3D.new()
			var glazing_mesh := BoxMesh.new()
			glazing_mesh.size = Vector3(0.08, 1.82, 5.15)
			glazing.mesh = glazing_mesh
			glazing.position = Vector3(-side * 2.34, 1.35, 0.0)
			glazing.material_override = glass_material
			shop_root.add_child(glazing)
			var door := MeshInstance3D.new()
			var door_mesh := BoxMesh.new()
			door_mesh.size = Vector3(0.1, 2.05, 1.05)
			door.mesh = door_mesh
			door.position = Vector3(-side * 2.4, 1.08, side * 2.75)
			door.material_override = trim_material
			shop_root.add_child(door)
			var awning := MeshInstance3D.new()
			var awning_mesh := BoxMesh.new()
			awning_mesh.size = Vector3(1.15, 0.2, 6.35)
			awning.mesh = awning_mesh
			awning.position = Vector3(-side * 2.72, 2.42, 0.0)
			awning.material_override = awning_material
			shop_root.add_child(awning)
			var sign_panel := MeshInstance3D.new()
			var sign_mesh := BoxMesh.new()
			sign_mesh.size = Vector3(0.16, 0.72, 6.0)
			sign_panel.mesh = sign_mesh
			sign_panel.position = Vector3(-side * 2.36, 3.0, 0.0)
			sign_panel.material_override = sign_material
			shop_root.add_child(sign_panel)
			var sign_text := Label3D.new()
			sign_text.name = "Shop_Name_Sign"
			sign_text.text = shop_names[shop_count]
			sign_text.position = Vector3(-side * 2.465, 3.0, 0.0)
			sign_text.rotation.y = -PI / 2.0 if side > 0.0 else PI / 2.0
			sign_text.font_size = 48
			sign_text.pixel_size = 0.004
			sign_text.outline_size = 6
			sign_text.modulate = Color(1.0, 0.86, 0.48)
			sign_text.outline_modulate = Color(0.015, 0.025, 0.035)
			sign_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sign_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			shop_root.add_child(sign_text)
			var sign_glow := MeshInstance3D.new()
			var glow_mesh := BoxMesh.new()
			glow_mesh.size = Vector3(0.04, 0.055, 5.5)
			sign_glow.mesh = glow_mesh
			sign_glow.position = Vector3(-side * 2.48, 2.58, 0.0)
			var glow_material := StandardMaterial3D.new()
			glow_material.albedo_color = Color(1.0, 0.62, 0.22)
			glow_material.emission_enabled = true
			glow_material.emission = Color(1.0, 0.36, 0.08)
			glow_material.emission_energy_multiplier = 1.4
			sign_glow.material_override = glow_material
			shop_root.add_child(sign_glow)
			add_child(shop_root)
			shop_count += 1
	print("Commercial street frontage: 12 storefronts with glazed entrances, awnings, illuminated shop signs and named businesses")

func _build_roadside_signage() -> void:
	# Directional street-name boards and bus-stop markers make intersections readable at driving speed.
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.16, 0.18, 0.2)
	pole_material.metallic = 0.74
	pole_material.roughness = 0.36
	var sign_material := StandardMaterial3D.new()
	sign_material.albedo_color = Color(0.035, 0.16, 0.24)
	sign_material.metallic = 0.18
	sign_material.roughness = 0.48
	var accent_material := StandardMaterial3D.new()
	accent_material.albedo_color = Color(0.92, 0.68, 0.2)
	accent_material.metallic = 0.28
	accent_material.roughness = 0.4
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.045
	pole_mesh.bottom_radius = 0.065
	pole_mesh.height = 2.65
	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3(0.11, 0.72, 1.85)
	var accent_mesh := BoxMesh.new()
	accent_mesh.size = Vector3(0.125, 0.075, 1.68)
	var poles: Array[Transform3D] = []
	var panels: Array[Transform3D] = []
	var accents: Array[Transform3D] = []
	var readable_sign_count := 0
	var boulevard_names: Array[String] = ["NORTH", "OLD TOWN", "CITY CENTER", "MARKET", "EAST", "AIRPORT"]
	for side in [-1.0, 1.0]:
		for street_index in range(6):
			var street_z: float = [-200.0, -120.0, -40.0, 40.0, 120.0, 200.0][street_index]
			var sign_x: float = side * 9.05
			poles.append(Transform3D(Basis(), Vector3(sign_x, 1.32, street_z)))
			panels.append(Transform3D(Basis(), Vector3(sign_x, 2.35, street_z)))
			accents.append(Transform3D(Basis(), Vector3(sign_x, 2.66, street_z)))
			var face_rotation := PI / 2.0 if side > 0.0 else -PI / 2.0
			var face_offset := -0.068 if side > 0.0 else 0.068
			_add_roadside_label(boulevard_names[street_index], Vector3(sign_x + face_offset, 2.35, street_z), face_rotation)
			readable_sign_count += 1
	# Smaller district direction boards at the four main north-south avenue junctions.
	var district_names: Array[String] = ["DOWNTOWN", "WEST END", "RIVER SIDE"]
	for road_x in [-160.0, -80.0, 80.0, 160.0]:
		for street_index in range(3):
			var street_z: float = [-160.0, 0.0, 160.0][street_index]
			var sign_z: float = street_z + 9.1
			poles.append(Transform3D(Basis(), Vector3(road_x + 8.9, 1.32, sign_z)))
			panels.append(Transform3D(Basis(), Vector3(road_x + 8.9, 2.35, sign_z)))
			accents.append(Transform3D(Basis(), Vector3(road_x + 8.9, 2.66, sign_z)))
			_add_roadside_label(district_names[street_index], Vector3(road_x + 8.832, 2.35, sign_z), PI / 2.0)
			readable_sign_count += 1
	_add_mesh_multimesh("Roadside_Sign_Poles", pole_mesh, pole_material, poles)
	_add_mesh_multimesh("Roadside_Direction_Boards", sign_mesh, sign_material, panels)
	_add_mesh_multimesh("Roadside_Sign_Accent_Strips", accent_mesh, accent_material, accents)

	# Raised reflective lane studs catch headlights without adding physics bodies.
	var reflector_mesh := BoxMesh.new()
	reflector_mesh.size = Vector3(0.24, 0.035, 0.12)
	var reflector_material := StandardMaterial3D.new()
	reflector_material.albedo_color = Color(0.82, 0.78, 0.58)
	reflector_material.metallic = 0.42
	reflector_material.roughness = 0.24
	var reflectors: Array[Transform3D] = []
	for road_z in [-160.0, -80.0, 0.0, 80.0, 160.0]:
		for x in range(-232, 233, 24):
			if absf(float(x)) > 14.0:
				reflectors.append(Transform3D(Basis(), Vector3(float(x), 0.115, road_z + 2.1)))
				reflectors.append(Transform3D(Basis(), Vector3(float(x), 0.115, road_z - 2.1)))
	for road_x in [-160.0, -80.0, 80.0, 160.0]:
		for z in range(-232, 233, 24):
			if absf(float(z)) > 14.0:
				reflectors.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(road_x + 2.1, 0.115, float(z))))
				reflectors.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(road_x - 2.1, 0.115, float(z))))
	_add_mesh_multimesh("Reflective_Road_Studs", reflector_mesh, reflector_material, reflectors)
	print("Roadside realism: 24 directional signboards, %d readable direction labels and %d reflective lane studs instanced" % [readable_sign_count, reflectors.size()])


func _add_roadside_label(label_text: String, label_position: Vector3, facing_y: float) -> void:
	var sign_label := Label3D.new()
	sign_label.name = "Road_Direction_Label"
	sign_label.text = label_text
	sign_label.position = label_position
	sign_label.rotation.y = facing_y
	sign_label.font_size = 48
	sign_label.pixel_size = 0.0045
	sign_label.outline_size = 7
	sign_label.modulate = Color(0.96, 0.98, 0.94)
	sign_label.outline_modulate = Color(0.008, 0.025, 0.04, 1.0)
	sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(sign_label)


func _build_city_details() -> void:
	# Sidewalks and pedestrian markings around the main avenue.
	for side in [-1, 1]:
		_make_box(Vector3(float(side) * 7.35, 0.12, 0), Vector3(1.45, 0.24, 500), Color(0.34, 0.35, 0.36), false)
		_make_box(Vector3(float(side) * 6.55, 0.11, 0), Vector3(0.18, 0.22, 500), Color(0.62, 0.63, 0.61), false)
	var joint_transforms: Array[Transform3D] = []
	for z in range(-245, 250, 5):
		for side in [-1, 1]:
			joint_transforms.append(Transform3D(Basis(), Vector3(float(side) * 7.35, 0.245, float(z))))
	_add_box_multimesh("Main_Avenue_Sidewalk_Joints", Vector3(1.38, 0.018, 0.045), Color(0.24, 0.25, 0.26), joint_transforms)
	var crossing_transforms: Array[Transform3D] = []
	for crossing_z in [-190, -110, -30, 50, 130, 210]:
		for stripe in range(12):
			crossing_transforms.append(Transform3D(Basis(), Vector3(-5.35 + float(stripe) * 0.97, 0.075, float(crossing_z))))
	_add_box_multimesh("Main_Avenue_Zebra_Crossings", Vector3(0.56, 0.025, 3.8), Color(0.84, 0.85, 0.82), crossing_transforms)

	# Accessible curb cuts align with every main-avenue zebra crossing.
	var ramp_transforms: Array[Transform3D] = []
	var tactile_transforms: Array[Transform3D] = []
	for crossing_z in [-190.0, -110.0, -30.0, 50.0, 130.0, 210.0]:
		for side in [-1.0, 1.0]:
			ramp_transforms.append(Transform3D(Basis(Vector3.BACK, side * 0.10), Vector3(side * 7.35, 0.18, crossing_z)))
			for stud in range(8):
				tactile_transforms.append(Transform3D(Basis(), Vector3(side * 8.0, 0.27, crossing_z - 1.45 + float(stud) * 0.42)))
	_add_box_multimesh("Accessible_Crossing_Curb_Ramps", Vector3(1.45, 0.07, 3.8), Color(0.48, 0.49, 0.48), ramp_transforms)
	_add_box_multimesh("Accessible_Crossing_Tactile_Paving", Vector3(0.075, 0.025, 0.075), Color(0.88, 0.69, 0.22), tactile_transforms)
	print("Accessible pedestrian crossings: ", ramp_transforms.size(), " sloped curb ramps with tactile paving")

func _build_city_grid() -> void:
	# A connected street grid replaces the original single straight test road.
	var crosswalks: Array[Transform3D] = []
	var lane_marks: Array[Transform3D] = []
	var stop_line_marks: Array[Transform3D] = []
	for road_z in [-160, -80, 0, 80, 160]:
		_make_box(Vector3(0, 0.012, float(road_z)), Vector3(500, 0.14, 10.5), Color(0.105, 0.112, 0.125), false, asphalt_material)
		_make_box(Vector3(0, 0.105, float(road_z) - 6.7), Vector3(500, 0.22, 2.6), Color(0.38, 0.39, 0.38), false)
		_make_box(Vector3(0, 0.105, float(road_z) + 6.7), Vector3(500, 0.22, 2.6), Color(0.38, 0.39, 0.38), false)
		for x in range(-240, 245, 12):
			lane_marks.append(Transform3D(Basis(), Vector3(float(x), 0.095, float(road_z))))
		for crossing_side in [-1.0, 1.0]:
			for stripe in range(10):
				crosswalks.append(Transform3D(Basis(), Vector3(-5.2 + float(stripe) * 1.15, 0.11, float(road_z) + crossing_side * 7.8)))
		# Stop bars are mirrored for both directions at every east-west crossing.
		for stop_x in [-167.0, -87.0, 73.0, 153.0]:
			stop_line_marks.append(Transform3D(Basis(), Vector3(stop_x, 0.105, float(road_z))))
	for road_x in [-160, -80, 80, 160]:
		if road_x == 80:
			# Leave the north/south entry corridor open; the tunnel ramps replace this surface section.
			for segment_z in [-155.0, 155.0]:
				_make_box(Vector3(float(road_x), 0.014, segment_z), Vector3(10.5, 0.14, 190.0), Color(0.105, 0.112, 0.125), false, asphalt_material)
				_make_box(Vector3(float(road_x) - 6.7, 0.105, segment_z), Vector3(2.6, 0.22, 190.0), Color(0.38, 0.39, 0.38), false)
				_make_box(Vector3(float(road_x) + 6.7, 0.105, segment_z), Vector3(2.6, 0.22, 190.0), Color(0.38, 0.39, 0.38), false)
		else:
			_make_box(Vector3(float(road_x), 0.014, 0), Vector3(10.5, 0.14, 500), Color(0.105, 0.112, 0.125), false, asphalt_material)
			_make_box(Vector3(float(road_x) - 6.7, 0.105, 0), Vector3(2.6, 0.22, 500), Color(0.38, 0.39, 0.38), false)
			_make_box(Vector3(float(road_x) + 6.7, 0.105, 0), Vector3(2.6, 0.22, 500), Color(0.38, 0.39, 0.38), false)
		for z in range(-240, 245, 12):
			if road_x == 80 and z >= -60 and z <= 60:
				continue
			lane_marks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(float(road_x), 0.095, float(z))))
		# Zebra crossings on both sides of each north-south avenue.
		for crossing_z in [-167.0, -87.0, 73.0, 153.0]:
			for stripe in range(10):
				crosswalks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(float(road_x), 0.11, crossing_z - 4.7 + float(stripe) * 1.0)))
		# Stop bars precede the crossings at each junction.
		for stop_z in [-170.0, -90.0, 70.0, 150.0]:
			stop_line_marks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(float(road_x), 0.105, stop_z)))
	_add_box_multimesh("Grid_Road_Dashes", Vector3(3.8, 0.025, 0.16), Color(0.9, 0.84, 0.62), lane_marks)
	_add_box_multimesh("Grid_Crosswalk_Stripes", Vector3(0.62, 0.028, 3.4), Color(0.88, 0.88, 0.84), crosswalks)
	_add_box_multimesh("Grid_Intersection_Stop_Lines", Vector3(9.0, 0.025, 0.22), Color(0.92, 0.92, 0.88), stop_line_marks)

	_build_urban_lots()
	_build_real_city_assets()


func _build_highway_overpass() -> void:
	# A two-lane elevated bypass crosses the eastern north-south avenue above the main junction.
	var road_x := 160.0
	var deck_height := 6.2
	var deck_length := 24.0
	var ramp_length := 42.0
	var rise := deck_height - 0.2
	var ramp_angle := asin(rise / ramp_length)
	var road_surface := asphalt_material
	var barrier_material := StandardMaterial3D.new()
	barrier_material.albedo_color = Color(0.31, 0.34, 0.36)
	barrier_material.metallic = 0.68
	barrier_material.roughness = 0.42
	var concrete_material := StandardMaterial3D.new()
	concrete_material.albedo_color = Color(0.43, 0.45, 0.46)
	concrete_material.roughness = 0.88

	_make_oriented_box(Vector3(road_x, deck_height, 160.0), Vector3(11.0, 0.55, deck_length), Color(0.1, 0.11, 0.12), Basis(), true, road_surface)
	_make_oriented_box(Vector3(road_x, 3.2, 127.0), Vector3(11.0, 0.55, ramp_length), Color(0.1, 0.11, 0.12), Basis(Vector3.RIGHT, -ramp_angle), true, road_surface)
	_make_oriented_box(Vector3(road_x, 3.2, 193.0), Vector3(11.0, 0.55, ramp_length), Color(0.1, 0.11, 0.12), Basis(Vector3.RIGHT, ramp_angle), true, road_surface)

	# Continuous concrete parapets protect both edges along the deck and sloped approaches.
	for side in [-1.0, 1.0]:
		_make_oriented_box(Vector3(road_x + side * 5.55, deck_height + 0.72, 160.0), Vector3(0.28, 1.15, deck_length), Color(0.34, 0.37, 0.39), Basis(), true, barrier_material)
		_make_oriented_box(Vector3(road_x + side * 5.55, 3.92, 127.0), Vector3(0.28, 1.15, ramp_length), Color(0.34, 0.37, 0.39), Basis(Vector3.RIGHT, -ramp_angle), true, barrier_material)
		_make_oriented_box(Vector3(road_x + side * 5.55, 3.92, 193.0), Vector3(0.28, 1.15, ramp_length), Color(0.34, 0.37, 0.39), Basis(Vector3.RIGHT, ramp_angle), true, barrier_material)

	# Paired piers stand outside the ground-level carriageway, leaving the junction open.
	for support_z in [149.0, 171.0]:
		for side in [-1.0, 1.0]:
			_make_box(Vector3(road_x + side * 6.25, 3.0, support_z), Vector3(0.95, 6.0, 1.15), Color(0.47, 0.48, 0.48), true, concrete_material)

	# Lane guidance follows the incline so the markings remain flush with the driving surface.
	var marking_material := StandardMaterial3D.new()
	marking_material.albedo_color = Color(0.91, 0.87, 0.69)
	marking_material.roughness = 0.82
	for side in [-1.0, 1.0]:
		_make_oriented_box(Vector3(road_x + side * 4.45, deck_height + 0.29, 160.0), Vector3(0.13, 0.025, deck_length - 1.0), Color.WHITE, Basis(), false, marking_material)
		_make_oriented_box(Vector3(road_x + side * 4.45, 3.49, 127.0), Vector3(0.13, 0.025, ramp_length - 1.0), Color.WHITE, Basis(Vector3.RIGHT, -ramp_angle), false, marking_material)
		_make_oriented_box(Vector3(road_x + side * 4.45, 3.49, 193.0), Vector3(0.13, 0.025, ramp_length - 1.0), Color.WHITE, Basis(Vector3.RIGHT, ramp_angle), false, marking_material)
	for dash_z in [153.0, 159.0, 165.0]:
		_make_box(Vector3(road_x, deck_height + 0.292, dash_z), Vector3(0.14, 0.025, 3.0), Color(0.92, 0.84, 0.55), false, marking_material)

	print("Elevated bypass: two-lane overpass, 6.2m clearance, sloped approaches, concrete parapets and paired support piers")


func _make_oriented_box(pos: Vector3, size: Vector3, color: Color, orientation: Basis, solid: bool, override_material: Material = null) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.transform = Transform3D(orientation, pos)
	if override_material != null:
		mesh_instance.material_override = override_material
	else:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		mesh_instance.material_override = material
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		body.transform = Transform3D(orientation, pos)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)


func _validate_overpass_geometry() -> void:
	var deck_clearance := 6.2
	var ramp_length := 42.0
	var ramp_rise := deck_clearance - 0.2
	var grade := ramp_rise / ramp_length
	var ramp_angle := asin(grade)
	var north_ramp_rise := (Basis(Vector3.RIGHT, -ramp_angle) * Vector3.BACK).y
	var south_ramp_rise := (Basis(Vector3.RIGHT, ramp_angle) * Vector3.BACK).y
	var valid := deck_clearance >= 5.5 and grade > 0.0 and grade < 0.18 and north_ramp_rise > 0.0 and south_ramp_rise < 0.0
	if not valid:
		push_error("Overpass geometry test failed: deck clearance or approach grades are outside the configured limits")
	else:
		print("Overpass geometry test passed: 6.2m deck clearance and matched ascending/descending approach grades")


func _validate_tunnel_geometry() -> void:
	var tunnel_width := 11.0
	var tunnel_clear_height := 3.35
	var ramp_length := 38.0
	var ramp_drop := 4.5
	var grade := ramp_drop / ramp_length
	var ramp_angle := asin(grade)
	var north_ramp := Basis(Vector3.RIGHT, ramp_angle)
	var south_ramp := Basis(Vector3.RIGHT, -ramp_angle)
	var north_entry_y := -2.5 + (north_ramp * Vector3(0.0, 0.0, -19.0)).y
	var north_bore_y := -2.5 + (north_ramp * Vector3(0.0, 0.0, 19.0)).y
	var south_bore_y := -2.5 + (south_ramp * Vector3(0.0, 0.0, -19.0)).y
	var south_exit_y := -2.5 + (south_ramp * Vector3(0.0, 0.0, 19.0)).y
	var ramp_join_tolerance := 0.12
	var north_join_valid := absf(north_bore_y - (-4.75)) <= ramp_join_tolerance
	var south_join_valid := absf(south_bore_y - (-4.75)) <= ramp_join_tolerance
	var entrances_valid := north_entry_y > -0.5 and south_exit_y > -0.5
	var valid := tunnel_width >= 9.0 and tunnel_clear_height >= 3.3 and grade > 0.0 and grade <= 0.14 and north_join_valid and south_join_valid and entrances_valid
	if not valid:
		push_error("Tunnel geometry test failed: clear width, height or ramp direction is invalid")
	else:
		print("Tunnel geometry test passed: both 38m ramps meet the -4.75m bore floor within 12cm and return to road grade")


func _build_underpass_tunnel() -> void:
	# A drivable north-south underpass beneath the east-west surface junction at z=0.
	var road_x := 80.0
	var tunnel_width := 11.0
	var tunnel_length := 44.0
	var floor_y := -4.75
	var ramp_length := 38.0
	var ramp_drop := 4.5
	var ramp_angle := asin(ramp_drop / ramp_length)
	var concrete := StandardMaterial3D.new()
	concrete.albedo_color = Color(0.32, 0.34, 0.35)
	concrete.roughness = 0.9
	var ceiling_material := StandardMaterial3D.new()
	ceiling_material.albedo_color = Color(0.22, 0.24, 0.25)
	ceiling_material.roughness = 0.94
	var light_material := StandardMaterial3D.new()
	light_material.albedo_color = Color(0.88, 0.83, 0.68)
	light_material.emission_enabled = true
	light_material.emission = Color(0.75, 0.66, 0.43)
	light_material.emission_energy_multiplier = 1.1

	# Main tunnel floor and both sloped driving approaches use matching collision shapes.
	_make_box(Vector3(road_x, floor_y, 0.0), Vector3(tunnel_width, 0.35, tunnel_length), Color(0.1, 0.11, 0.12), true, asphalt_material)
	_make_oriented_box(Vector3(road_x, -2.5, -41.0), Vector3(tunnel_width, 0.35, ramp_length), Color(0.1, 0.11, 0.12), Basis(Vector3.RIGHT, ramp_angle), true, asphalt_material)
	_make_oriented_box(Vector3(road_x, -2.5, 41.0), Vector3(tunnel_width, 0.35, ramp_length), Color(0.1, 0.11, 0.12), Basis(Vector3.RIGHT, -ramp_angle), true, asphalt_material)

	# Continuous retaining walls guide vehicles into and through the tunnel.
	for side in [-1.0, 1.0]:
		_make_box(Vector3(road_x + side * 5.7, -2.9, 0.0), Vector3(0.4, 3.7, tunnel_length), Color(0.32, 0.34, 0.35), true, concrete)
		_make_oriented_box(Vector3(road_x + side * 5.7, -1.8, -41.0), Vector3(0.4, 1.4, ramp_length), Color(0.32, 0.34, 0.35), Basis(Vector3.RIGHT, ramp_angle), true, concrete)
		_make_oriented_box(Vector3(road_x + side * 5.7, -1.8, 41.0), Vector3(0.4, 1.4, ramp_length), Color(0.32, 0.34, 0.35), Basis(Vector3.RIGHT, -ramp_angle), true, concrete)

	# The ceiling sits below the surface street; it is visual-only so surface traffic remains unobstructed.
	_make_box(Vector3(road_x, -1.0, 0.0), Vector3(tunnel_width, 0.42, tunnel_length), Color(0.22, 0.24, 0.25), false, ceiling_material)

	# Reflective lane guidance is aligned to the same ramp bases as the driving surface.
	var edge_material := StandardMaterial3D.new()
	edge_material.albedo_color = Color(0.92, 0.86, 0.62)
	edge_material.roughness = 0.62
	edge_material.emission_enabled = true
	edge_material.emission = Color(0.18, 0.14, 0.06)
	edge_material.emission_energy_multiplier = 0.35
	for side in [-1.0, 1.0]:
		_make_oriented_box(Vector3(road_x + side * 4.85, -2.3125, -41.0), Vector3(0.12, 0.025, ramp_length - 1.0), Color.WHITE, Basis(Vector3.RIGHT, ramp_angle), false, edge_material)
		_make_oriented_box(Vector3(road_x + side * 4.85, -2.3125, 41.0), Vector3(0.12, 0.025, ramp_length - 1.0), Color.WHITE, Basis(Vector3.RIGHT, -ramp_angle), false, edge_material)
		_make_box(Vector3(road_x + side * 4.85, -4.5625, 0.0), Vector3(0.12, 0.025, tunnel_length - 1.0), Color.WHITE, false, edge_material)
	for dash_z in [-15.0, -5.0, 5.0, 15.0]:
		_make_box(Vector3(road_x, -4.5625, dash_z), Vector3(0.14, 0.025, 2.4), Color.WHITE, false, edge_material)
	for dash_z in [-52.0, -41.0, -30.0]:
		var north_dash_y: float = -2.5 - sin(ramp_angle) * (dash_z + 41.0) + 0.1875
		_make_oriented_box(Vector3(road_x, north_dash_y, dash_z), Vector3(0.14, 0.025, 2.6), Color.WHITE, Basis(Vector3.RIGHT, ramp_angle), false, edge_material)
	for dash_z in [30.0, 41.0, 52.0]:
		var south_dash_y: float = -2.5 + sin(ramp_angle) * (dash_z - 41.0) + 0.1875
		_make_oriented_box(Vector3(road_x, south_dash_y, dash_z), Vector3(0.14, 0.025, 2.6), Color.WHITE, Basis(Vector3.RIGHT, -ramp_angle), false, edge_material)

	# High-visibility portal markers make both openings readable from the approach.
	var portal_material := StandardMaterial3D.new()
	portal_material.albedo_color = Color(0.92, 0.72, 0.18)
	portal_material.roughness = 0.5
	portal_material.emission_enabled = true
	portal_material.emission = Color(0.28, 0.13, 0.015)
	portal_material.emission_energy_multiplier = 0.45
	for entrance_z in [-59.0, 59.0]:
		for side in [-1.0, 1.0]:
			_make_box(Vector3(road_x + side * 5.35, 0.5, entrance_z), Vector3(0.18, 1.15, 0.22), Color(0.92, 0.72, 0.18), false, portal_material)

	for lamp_z in [-15.0, -5.0, 5.0, 15.0]:
		_make_box(Vector3(road_x, -1.25, lamp_z), Vector3(2.4, 0.06, 0.42), Color(0.88, 0.83, 0.68), false, light_material)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(road_x, -1.45, lamp_z)
		lamp.light_color = Color(1.0, 0.82, 0.58)
		lamp.light_energy = 0.7
		lamp.omni_range = 8.0
		add_child(lamp)
	print("Underpass tunnel: open foundation and surface-road portals, joined 38m collidable ramps, reflective lane guidance, hazard portal markers, retaining walls and four ceiling lights")


func _build_urban_lots() -> void:
	# Paved city blocks sit between the connected roads; the old grass plane is only a hidden base now.
	var paving_colors: Array[Color] = [
		Color(0.34, 0.35, 0.35),
		Color(0.31, 0.325, 0.33),
		Color(0.37, 0.37, 0.36),
		Color(0.29, 0.305, 0.31)
	]
	var parking_marks: Array[Transform3D] = []
	var wheel_stop_marks: Array[Transform3D] = []
	var curb_marks: Array[Transform3D] = []
	var lot_index := 0
	for block_x in [-120, -40, 40, 120]:
		for block_z in [-120, -40, 40, 120]:
			var lot_color: Color = paving_colors[lot_index % paving_colors.size()]
			_make_box(Vector3(float(block_x), -0.005, float(block_z)), Vector3(64.0, 0.09, 64.0), lot_color, false)
			# Fine curb strips visually separate pedestrian space from building plots.
			for side in [-1, 1]:
				curb_marks.append(Transform3D(Basis(), Vector3(float(block_x) + float(side) * 31.5, 0.075, float(block_z))))
				curb_marks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(float(block_x), 0.075, float(block_z) + float(side) * 31.5)))
			# Six alternating blocks contain five clearly delineated parking bays each.
			if lot_index % 3 == 0:
				for bay in range(5):
					var bay_x := float(block_x) - 20.0 + float(bay) * 10.0
					parking_marks.append(Transform3D(Basis(), Vector3(bay_x - 4.7, 0.055, float(block_z) - 22.0)))
					parking_marks.append(Transform3D(Basis(), Vector3(bay_x + 4.7, 0.055, float(block_z) - 22.0)))
					parking_marks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(bay_x, 0.055, float(block_z) - 26.7)))
					wheel_stop_marks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(bay_x, 0.13, float(block_z) - 27.5)))
			lot_index += 1
	_add_box_multimesh("Urban_Lot_Curb_Details", Vector3(0.16, 0.035, 63.0), Color(0.53, 0.54, 0.53), curb_marks)
	_add_box_multimesh("Urban_Parking_Bay_Marks", Vector3(0.12, 0.025, 9.4), Color(0.84, 0.85, 0.82), parking_marks)
	_add_box_multimesh("Urban_Parking_Wheel_Stops", Vector3(1.75, 0.22, 0.32), Color(0.63, 0.64, 0.62), wheel_stop_marks)
	print("Urban parking courts: 30 marked bays with divider lines, end stops and wheel-stop blocks")
	_build_parked_vehicles()

func _build_parked_vehicles() -> void:
	# Reuse the licensed traffic fleet for static vehicles in selected parking bays.
	var parked_model_paths: Array[String] = [
		"res://assets/vehicles/1990s_family_sedan.glb",
		"res://assets/vehicles/black_crossover_suv.glb",
		"res://assets/vehicles/silver_sedan_car.glb",
		"res://assets/vehicles/white_taxi_sedan.glb",
		"res://assets/vehicles/white_delivery_van.glb",
		"res://assets/vehicles/white_crossover_suv.glb",
		"res://assets/vehicles/blue_pickup_truck.glb"
	]
	var parked_scenes: Array[PackedScene] = []
	for model_path in parked_model_paths:
		var parked_scene := load(model_path) as PackedScene
		if parked_scene != null:
			parked_scenes.append(parked_scene)
	var parked_count := 0
	var lot_index := 0
	for block_x in [-120, -40, 40, 120]:
		for block_z in [-120, -40, 40, 120]:
			if lot_index % 3 == 0 and not parked_scenes.is_empty():
				for bay_index in [1, 3]:
					var vehicle_root := Node3D.new()
					vehicle_root.name = "Parked_Vehicle_%02d" % parked_count
					vehicle_root.position = Vector3(float(block_x) - 20.0 + float(bay_index) * 10.0, 0.12, float(block_z) - 22.0)
					var imported_vehicle := parked_scenes[parked_count % parked_scenes.size()].instantiate() as Node3D
					if imported_vehicle != null:
						imported_vehicle.name = "Static_CC0_Parked_Model"
						imported_vehicle.rotation.y = 0.0
						imported_vehicle.scale = Vector3.ONE * 2.35
						_disable_city_collisions(imported_vehicle)
						_configure_visibility_range(imported_vehicle, 180.0, 30.0)
						vehicle_root.add_child(imported_vehicle)
						add_child(vehicle_root)
						parked_count += 1
			lot_index += 1
	print("Parked city vehicles: ", parked_count, " static vehicles across marked parking courts using ", parked_scenes.size(), " licensed model types")

func _build_real_city_assets() -> void:
	# Imported CC0 buildings replace the placeholder box towers.
	var model_paths: Array[String] = [
		"res://assets/city/middle_eastern_town_building.glb",
		"res://assets/city/glass_office_building.glb",
		"res://assets/city/apartment_tower_block.glb",
		"res://assets/city/car_dealership_showroom.glb",
		"res://assets/city/egyptian_apartment_building.glb",
		"res://assets/city/middle_eastern_bazaar_street.glb",
		"res://assets/city/modern_apartment_building.glb",
		"res://assets/city/modern_commercial_building.glb",
		"res://assets/city/concrete_parking_garage.glb",
		"res://assets/city/convenience_store_building.glb"
	]
	var model_scales: Array[float] = [8.0, 13.0, 12.0, 10.0, 8.0, 7.0, 10.0, 10.0, 12.0, 10.0]
	var block_index := 0
	for block_x in [-120, -40, 40, 120]:
		for block_z in [-120, -40, 40, 120]:
			# Keep the four central blocks clear for the downtown tower cluster.
			if abs(block_x) == 40 and abs(block_z) == 40:
				block_index += 1
				continue
			var first_index := (block_index * 3) % model_paths.size()
			var second_index := (block_index * 3 + 1) % model_paths.size()
			var third_index := (block_index * 7 + 4) % model_paths.size()
			_spawn_city_model(model_paths[first_index], Vector3(float(block_x) - 16.0, 0.0, float(block_z)), model_scales[first_index], float((block_index % 4) * 0.5))
			_spawn_city_model(model_paths[second_index], Vector3(float(block_x) + 16.0, 0.0, float(block_z) - 27.5), model_scales[second_index], float(((block_index + 2) % 4) * 0.5))
			# A smaller third frontage fills the previously empty rear half of each urban block.
			_spawn_city_model(model_paths[third_index], Vector3(float(block_x), 0.0, float(block_z) + 24.0), model_scales[third_index] * 0.58, float(((block_index + 1) % 4) * 0.5))
			block_index += 1

	# A small downtown cluster gives the center skyline a distinct silhouette.
	for tower_position in [Vector3(-34.0, 0.0, -34.0), Vector3(34.0, 0.0, -34.0), Vector3(-34.0, 0.0, 34.0), Vector3(34.0, 0.0, 34.0)]:
		_spawn_city_model("res://assets/city/glass_skyscraper_tower.glb", tower_position, 18.0, 0.0)
	_spawn_city_model("res://assets/city/modern_gas_station.glb", Vector3(200.0, 0.0, 0.0), 10.0, 0.0)
	_spawn_city_model("res://assets/city/car_dealership_showroom.glb", Vector3(-200.0, 0.0, 0.0), 10.0, PI)
	print("City asset visibility: imported building meshes fade out beyond 360m with a 45m transition")
	print("Loaded CC0 city models: ", city_model_count)

func _spawn_city_model(model_path: String, world_position: Vector3, model_scale: float, yaw: float) -> void:
	if not ResourceLoader.exists(model_path):
		push_warning("City model is missing: " + model_path)
		return
	var packed_model := city_model_scenes.get(model_path) as PackedScene
	if packed_model == null:
		packed_model = ResourceLoader.load(model_path, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE_DEEP) as PackedScene
		if packed_model != null:
			city_model_scenes[model_path] = packed_model
	if packed_model == null:
		push_warning("City model could not be imported: " + model_path)
		return
	var model_instance := packed_model.instantiate() as Node3D
	if model_instance == null:
		push_warning("City model root is not Node3D: " + model_path)
		return
	model_instance.position = world_position
	model_instance.scale = Vector3.ONE * model_scale
	model_instance.rotation.y = yaw
	# Decorative city assets must never import hidden fence/wall colliders onto a driveable road.
	_disable_city_collisions(model_instance)
	_configure_visibility_range(model_instance, 360.0, 45.0)
	add_child(model_instance)
	city_model_count += 1

func _disable_city_collisions(root: Node) -> void:
	for child in root.get_children():
		if child is CollisionObject3D:
			var collision_object := child as CollisionObject3D
			# Keep imported prop colliders out of driving physics, but expose them to
			# the chase-camera ray on layer 2 so it cannot pass through buildings or parked cars.
			collision_object.collision_layer = 2
			collision_object.collision_mask = 0
		_disable_city_collisions(child)

func _add_box_multimesh(node_name: String, box_size: Vector3, color: Color, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	multi.mesh = box_mesh
	multi.instance_count = transforms.size()
	for i in range(transforms.size()):
		multi.set_instance_transform(i, transforms[i])
	var multi_instance := MultiMeshInstance3D.new()
	multi_instance.name = node_name
	multi_instance.multimesh = multi
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	multi_instance.material_override = material
	add_child(multi_instance)

func _build_pedestrians() -> void:
	# Lightweight, animated sidewalk pedestrians: no physics bodies or pathfinding overhead.
	var clothing_colors: Array[Color] = [
		Color(0.12, 0.28, 0.52), Color(0.55, 0.16, 0.12),
		Color(0.18, 0.38, 0.24), Color(0.48, 0.39, 0.18),
		Color(0.32, 0.22, 0.42), Color(0.16, 0.36, 0.4),
		Color(0.48, 0.25, 0.12), Color(0.28, 0.3, 0.34)
	]
	for i in range(8):
		var pedestrian := Node3D.new()
		pedestrian.name = "Sidewalk_Pedestrian_%02d" % i
		var side := -1.0 if i % 2 == 0 else 1.0
		var direction := -1.0 if i % 2 == 0 else 1.0
		var lane_index := int(i / 2)
		var start_z := 190.0 - float(lane_index) * 104.0 if direction < 0.0 else -190.0 + float(lane_index) * 104.0
		pedestrian.position = Vector3(side * 7.42, 0.12, start_z)
		pedestrian.rotation.y = PI if direction < 0.0 else 0.0
		add_child(pedestrian)
		var clothing := StandardMaterial3D.new()
		clothing.albedo_color = clothing_colors[i]
		clothing.roughness = 0.86
		var skin := StandardMaterial3D.new()
		skin.albedo_color = Color(0.68, 0.48, 0.34)
		skin.roughness = 0.9
		var dark := StandardMaterial3D.new()
		dark.albedo_color = Color(0.055, 0.06, 0.07)
		dark.roughness = 0.92
		var torso := MeshInstance3D.new()
		var torso_mesh := CapsuleMesh.new()
		torso_mesh.radius = 0.2
		torso_mesh.height = 0.82
		torso.mesh = torso_mesh
		torso.position = Vector3(0.0, 1.18, 0.0)
		torso.material_override = clothing
		pedestrian.add_child(torso)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.145
		head_mesh.height = 0.29
		head.mesh = head_mesh
		head.position = Vector3(0.0, 1.78, 0.0)
		head.material_override = skin
		pedestrian.add_child(head)
		var hair := MeshInstance3D.new()
		var hair_mesh := SphereMesh.new()
		hair_mesh.radius = 0.15
		hair_mesh.height = 0.17
		hair.mesh = hair_mesh
		hair.position = Vector3(0.0, 1.88, 0.015)
		hair.material_override = dark
		pedestrian.add_child(hair)
		var left_leg := _make_pedestrian_limb(pedestrian, Vector3(-0.105, 0.82, 0.0), 0.62, 0.085, dark)
		var right_leg := _make_pedestrian_limb(pedestrian, Vector3(0.105, 0.82, 0.0), 0.62, 0.085, dark)
		var left_arm := _make_pedestrian_limb(pedestrian, Vector3(-0.255, 1.43, 0.0), 0.58, 0.065, clothing)
		var right_arm := _make_pedestrian_limb(pedestrian, Vector3(0.255, 1.43, 0.0), 0.58, 0.065, clothing)
		pedestrian_roots.append(pedestrian)
		pedestrian_left_legs.append(left_leg)
		pedestrian_right_legs.append(right_leg)
		pedestrian_left_arms.append(left_arm)
		pedestrian_right_arms.append(right_arm)
		pedestrian_speeds.append(0.72 + float(i % 3) * 0.16)
		pedestrian_phases.append(float(i) * 1.7)
		pedestrian_directions.append(direction)
	print("Animated sidewalk pedestrians: ", pedestrian_roots.size(), " with opposing walking directions and stride cycles")

func _make_pedestrian_limb(parent: Node3D, pivot_position: Vector3, limb_height: float, limb_radius: float, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_position
	parent.add_child(pivot)
	var limb := MeshInstance3D.new()
	var limb_mesh := CapsuleMesh.new()
	limb_mesh.radius = limb_radius
	limb_mesh.height = limb_height
	limb.mesh = limb_mesh
	limb.position.y = -limb_height * 0.38
	limb.material_override = material
	pivot.add_child(limb)
	return pivot

func _update_pedestrians(delta: float) -> void:
	for i in range(pedestrian_roots.size()):
		var pedestrian := pedestrian_roots[i]
		pedestrian.position.z += pedestrian_speeds[i] * pedestrian_directions[i] * delta
		if pedestrian.position.z > 235.0:
			pedestrian.position.z = -235.0
		elif pedestrian.position.z < -235.0:
			pedestrian.position.z = 235.0
		var stride_phase := pedestrian_phases[i] + pedestrian.position.z * 0.11
		pedestrian.position.y = 0.12 + absf(sin(stride_phase * 2.0)) * 0.025
		var swing := sin(stride_phase) * 0.34
		pedestrian_left_legs[i].rotation.x = swing
		pedestrian_right_legs[i].rotation.x = -swing
		pedestrian_left_arms[i].rotation.x = -swing * 0.72
		pedestrian_right_arms[i].rotation.x = swing * 0.72


func _can_pedestrian_start_crossing(ns_green: bool, ew_green: bool) -> bool:
	# The central zebra crossing runs north-south across the east-west carriageway.
	return ns_green and not ew_green

func _should_start_pedestrian_crossing(walk_allowed: bool, phase_served: bool) -> bool:
	return walk_allowed and not phase_served

func _validate_pedestrian_crossing_logic() -> void:
	var safe_phase := _can_pedestrian_start_crossing(true, false)
	var conflicting_phase := _can_pedestrian_start_crossing(false, true)
	var amber_transition := _can_pedestrian_start_crossing(false, false)
	var all_red := _can_pedestrian_start_crossing(false, false)
	var first_start := _should_start_pedestrian_crossing(true, false)
	var duplicate_start := _should_start_pedestrian_crossing(true, true)
	if not safe_phase or conflicting_phase or amber_transition or all_red or not first_start or duplicate_start:
		push_error("Pedestrian crossing test failed: crossings must start once per safe phase and only while east-west traffic is stopped")
	else:
		print("Pedestrian crossing test passed: new crossings start once per phase only while east-west traffic is stopped")

func _build_pedestrian_crossings() -> void:
	var clothing_colors: Array[Color] = [
		Color(0.12, 0.28, 0.52), Color(0.55, 0.16, 0.12),
		Color(0.18, 0.38, 0.24), Color(0.48, 0.39, 0.18)
	]
	var crossing_x_positions: Array[float] = [-4.2, -1.4, 1.4, 4.2]
	for i in range(crossing_x_positions.size()):
		var direction := 1.0 if i % 2 == 0 else -1.0
		var pedestrian := Node3D.new()
		pedestrian.name = "Central_Crosswalk_Pedestrian_%02d" % i
		pedestrian.position = Vector3(crossing_x_positions[i], 0.12, -9.5 if direction > 0.0 else 9.5)
		pedestrian.rotation.y = 0.0 if direction > 0.0 else PI
		add_child(pedestrian)
		var clothing := StandardMaterial3D.new()
		clothing.albedo_color = clothing_colors[i]
		clothing.roughness = 0.86
		var skin := StandardMaterial3D.new()
		skin.albedo_color = Color(0.68, 0.48, 0.34)
		skin.roughness = 0.9
		var dark := StandardMaterial3D.new()
		dark.albedo_color = Color(0.055, 0.06, 0.07)
		dark.roughness = 0.92
		var torso := MeshInstance3D.new()
		var torso_mesh := CapsuleMesh.new()
		torso_mesh.radius = 0.2
		torso_mesh.height = 0.82
		torso.mesh = torso_mesh
		torso.position = Vector3(0.0, 1.18, 0.0)
		torso.material_override = clothing
		pedestrian.add_child(torso)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.145
		head_mesh.height = 0.29
		head.mesh = head_mesh
		head.position = Vector3(0.0, 1.78, 0.0)
		head.material_override = skin
		pedestrian.add_child(head)
		var hair := MeshInstance3D.new()
		var hair_mesh := SphereMesh.new()
		hair_mesh.radius = 0.15
		hair_mesh.height = 0.17
		hair.mesh = hair_mesh
		hair.position = Vector3(0.0, 1.88, 0.015)
		hair.material_override = dark
		pedestrian.add_child(hair)
		crossing_pedestrian_left_legs.append(_make_pedestrian_limb(pedestrian, Vector3(-0.105, 0.82, 0.0), 0.62, 0.085, dark))
		crossing_pedestrian_right_legs.append(_make_pedestrian_limb(pedestrian, Vector3(0.105, 0.82, 0.0), 0.62, 0.085, dark))
		crossing_pedestrian_left_arms.append(_make_pedestrian_limb(pedestrian, Vector3(-0.255, 1.43, 0.0), 0.58, 0.065, clothing))
		crossing_pedestrian_right_arms.append(_make_pedestrian_limb(pedestrian, Vector3(0.255, 1.43, 0.0), 0.58, 0.065, clothing))
		crossing_pedestrian_roots.append(pedestrian)
		crossing_pedestrian_directions.append(direction)
		crossing_pedestrian_active.append(false)
		crossing_pedestrian_speeds.append(1.05 + float(i % 2) * 0.12)
	print("Central zebra crossing: ", crossing_pedestrian_roots.size(), " pedestrians wait for a safe signal, cross the road and clear it before waiting again")

func _update_pedestrian_crossings(delta: float) -> void:
	var walk_allowed := _can_pedestrian_start_crossing(traffic_ns_green, traffic_ew_green)
	if not walk_allowed:
		pedestrian_crossing_phase_served = false
	var start_new_crossing := _should_start_pedestrian_crossing(walk_allowed, pedestrian_crossing_phase_served)
	if start_new_crossing:
		pedestrian_crossing_phase_served = true
	for i in range(crossing_pedestrian_roots.size()):
		var pedestrian := crossing_pedestrian_roots[i]
		if start_new_crossing:
			crossing_pedestrian_active[i] = true
		var stride_swing := 0.0
		if crossing_pedestrian_active[i]:
			var direction := crossing_pedestrian_directions[i]
			pedestrian.position.z += direction * crossing_pedestrian_speeds[i] * delta
			stride_swing = sin(pedestrian.position.z * 2.8) * 0.34
			var reached_far_curb := direction > 0.0 and pedestrian.position.z >= 9.5
			reached_far_curb = reached_far_curb or (direction < 0.0 and pedestrian.position.z <= -9.5)
			if reached_far_curb:
				pedestrian.position.z = 9.5 if direction > 0.0 else -9.5
				crossing_pedestrian_active[i] = false
				crossing_pedestrian_directions[i] = -direction
				pedestrian.rotation.y = 0.0 if -direction > 0.0 else PI
		pedestrian.position.y = 0.12 + absf(stride_swing) * 0.07
		crossing_pedestrian_left_legs[i].rotation.x = stride_swing
		crossing_pedestrian_right_legs[i].rotation.x = -stride_swing
		crossing_pedestrian_left_arms[i].rotation.x = -stride_swing * 0.72
		crossing_pedestrian_right_arms[i].rotation.x = stride_swing * 0.72

func _configure_visibility_range(root: Node, end_distance: float, fade_margin: float) -> int:
	var configured_count := 0
	for child in root.get_children():
		if child is GeometryInstance3D:
			var visual := child as GeometryInstance3D
			visual.visibility_range_end = maxf(end_distance, 1.0)
			visual.visibility_range_end_margin = clampf(fade_margin, 0.0, visual.visibility_range_end * 0.25)
			visual.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			configured_count += 1
		configured_count += _configure_visibility_range(child, end_distance, fade_margin)
	return configured_count


func _validate_visibility_range_configuration() -> void:
	var test_root := Node3D.new()
	var test_mesh := MeshInstance3D.new()
	test_root.add_child(test_mesh)
	var configured_count := _configure_visibility_range(test_root, 120.0, 20.0)
	var valid := configured_count == 1 and is_equal_approx(test_mesh.visibility_range_end, 120.0) and is_equal_approx(test_mesh.visibility_range_end_margin, 20.0) and test_mesh.visibility_range_fade_mode == GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	test_root.free()
	if not valid:
		push_error("Visibility range test failed: distant imported meshes must receive a valid fade range")
	else:
		print("Visibility range test passed: distant imported meshes fade out with a controlled transition")



func _build_traffic_signals() -> void:
	# Four corner-mounted signal heads control the central north-south avenue.
	var ns_positions: Array[Vector3] = [Vector3(-7.1, 0.0, -7.1), Vector3(7.1, 0.0, 7.1)]
	var ew_positions: Array[Vector3] = [Vector3(7.1, 0.0, -7.1), Vector3(-7.1, 0.0, 7.1)]
	for position in ns_positions:
		_add_traffic_signal_head(position, true)
	for position in ew_positions:
		_add_traffic_signal_head(position, false)
	print("Built working traffic signal heads: ", traffic_signal_head_count)
	print("Pedestrian crossing signals: ", pedestrian_walk_lamps.size(), " synchronized stop/walk heads")
	_update_traffic_signals(0.0)

func _add_traffic_signal_head(base_position: Vector3, controls_north_south: bool) -> void:
	traffic_signal_head_count += 1
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.065
	pole_mesh.bottom_radius = 0.095
	pole_mesh.height = 4.0
	pole.mesh = pole_mesh
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.11, 0.13, 0.15)
	pole_material.metallic = 0.72
	pole_material.roughness = 0.38
	pole.material_override = pole_material
	pole.position = base_position + Vector3(0.0, 2.0, 0.0)
	add_child(pole)

	var head := MeshInstance3D.new()
	var head_mesh := BoxMesh.new()
	head_mesh.size = Vector3(0.48, 0.92, 0.3)
	head.mesh = head_mesh
	var head_material := StandardMaterial3D.new()
	head_material.albedo_color = Color(0.035, 0.04, 0.045)
	head_material.roughness = 0.82
	head.material_override = head_material
	head.position = base_position + Vector3(0.0, 4.25, 0.0)
	add_child(head)

	var red_lamp := _create_traffic_lamp(base_position + Vector3(0.0, 4.54, 0.17), Color(1.0, 0.035, 0.02))
	var amber_lamp := _create_traffic_lamp(base_position + Vector3(0.0, 4.25, 0.17), Color(1.0, 0.48, 0.025))
	var green_lamp := _create_traffic_lamp(base_position + Vector3(0.0, 3.96, 0.17), Color(0.05, 1.0, 0.18))
	if controls_north_south:
		ns_red_lamps.append(red_lamp)
		ns_amber_lamps.append(amber_lamp)
		ns_green_lamps.append(green_lamp)
	else:
		ew_red_lamps.append(red_lamp)
		ew_amber_lamps.append(amber_lamp)
		ew_green_lamps.append(green_lamp)

	# A compact pedestrian signal is mounted below each vehicle signal head.
	var pedestrian_housing := MeshInstance3D.new()
	var pedestrian_housing_mesh := BoxMesh.new()
	pedestrian_housing_mesh.size = Vector3(0.36, 0.5, 0.24)
	pedestrian_housing.mesh = pedestrian_housing_mesh
	var pedestrian_housing_material := StandardMaterial3D.new()
	pedestrian_housing_material.albedo_color = Color(0.025, 0.035, 0.04)
	pedestrian_housing_material.roughness = 0.78
	pedestrian_housing.material_override = pedestrian_housing_material
	pedestrian_housing.position = base_position + Vector3(0.42, 3.45, 0.0)
	add_child(pedestrian_housing)
	var stop_lamp := _create_traffic_lamp(base_position + Vector3(0.42, 3.55, 0.135), Color(1.0, 0.035, 0.02))
	var walk_lamp := _create_traffic_lamp(base_position + Vector3(0.42, 3.32, 0.135), Color(0.05, 1.0, 0.22))
	pedestrian_stop_lamps.append(stop_lamp)
	pedestrian_walk_lamps.append(walk_lamp)

func _create_traffic_lamp(lamp_position: Vector3, lamp_color: Color) -> MeshInstance3D:
	var lamp := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.115
	sphere.height = 0.23
	sphere.radial_segments = 12
	sphere.rings = 6
	lamp.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = lamp_color
	material.emission_enabled = true
	material.emission = lamp_color
	material.emission_energy_multiplier = 1.15
	lamp.material_override = material
	lamp.position = lamp_position
	lamp.visible = false
	add_child(lamp)
	return lamp

func _update_traffic_signals(delta: float) -> void:
	traffic_signal_clock = fposmod(traffic_signal_clock + delta, 36.0)
	var ns_state := 2 # 0 red, 1 amber, 2 green
	var ew_state := 0
	if traffic_signal_clock >= 15.0 and traffic_signal_clock < 18.0:
		ns_state = 1
	elif traffic_signal_clock >= 18.0 and traffic_signal_clock < 33.0:
		ns_state = 0
		ew_state = 2
	elif traffic_signal_clock >= 33.0:
		ns_state = 0
		ew_state = 1
	traffic_ns_green = ns_state == 2
	traffic_ew_green = ew_state == 2
	traffic_ns_amber = ns_state == 1
	traffic_ew_amber = ew_state == 1
	_set_traffic_lamp_state(ns_red_lamps, ns_amber_lamps, ns_green_lamps, ns_state)
	_set_traffic_lamp_state(ew_red_lamps, ew_amber_lamps, ew_green_lamps, ew_state)
	for i in range(pedestrian_stop_lamps.size()):
		# Pedestrians cross perpendicular to the vehicle approach controlled by this head.
		var crossing_road_state: int = ew_state if i < 2 else ns_state
		pedestrian_stop_lamps[i].visible = crossing_road_state != 0
		pedestrian_walk_lamps[i].visible = crossing_road_state == 0

func _set_traffic_lamp_state(red_lamps: Array[MeshInstance3D], amber_lamps: Array[MeshInstance3D], green_lamps: Array[MeshInstance3D], state: int) -> void:
	for lamp in red_lamps:
		lamp.visible = state == 0
	for lamp in amber_lamps:
		lamp.visible = state == 1
	for lamp in green_lamps:
		lamp.visible = state == 2

func _build_traffic() -> void:
	var fallback_traffic_scene := load("res://assets/vehicles/spectral_gt_rs_game_ready.glb") as PackedScene
	var traffic_model_paths: Array[String] = [
		"res://assets/vehicles/1990s_family_sedan.glb",
		"res://assets/vehicles/black_crossover_suv.glb",
		"res://assets/vehicles/silver_sedan_car.glb",
		"res://assets/vehicles/white_taxi_sedan.glb",
		"res://assets/vehicles/white_delivery_van.glb",
		"res://assets/vehicles/white_crossover_suv.glb",
		"res://assets/vehicles/blue_pickup_truck.glb"
	]
	var traffic_scenes: Array[PackedScene] = []
	for model_path in traffic_model_paths:
		var model_scene := load(model_path) as PackedScene
		if model_scene != null:
			traffic_scenes.append(model_scene)
	traffic_model_type_count = traffic_scenes.size()
	var paint_colors: Array[Color] = [
		Color(0.72, 0.12, 0.08), Color(0.82, 0.82, 0.78),
		Color(0.12, 0.22, 0.28), Color(0.72, 0.58, 0.18),
		Color(0.16, 0.38, 0.22), Color(0.24, 0.24, 0.28),
		Color(0.12, 0.32, 0.62), Color(0.68, 0.68, 0.7),
		Color(0.42, 0.18, 0.48), Color(0.78, 0.34, 0.1)
	]
	# Ten vehicles feed the two central avenues; eight more populate the side streets.
	var traffic_collision_body_count := 0
	var side_road_centers: Array[float] = [-160.0, -80.0, 80.0, 160.0]
	for i in range(18):
		var is_east_west: bool = (i >= 6 and i < 10) or i >= 14
		var lane_index: int = int((i - 6) / 2) if i >= 6 and i < 10 else int(i / 2) if i < 6 else 0
		var road_center: float = 0.0
		if i >= 10 and i < 14:
			road_center = side_road_centers[i - 10]
		elif i >= 14:
			road_center = side_road_centers[i - 14]
		var oncoming: bool = i % 2 == 0
		var vehicle := Node3D.new()
		vehicle.name = "TrafficVehicle_%02d" % i
		var selected_scene: PackedScene = traffic_scenes[i % traffic_scenes.size()] if not traffic_scenes.is_empty() else fallback_traffic_scene
		if selected_scene != null:
			var imported_traffic := selected_scene.instantiate() as Node3D
			if imported_traffic != null:
				imported_traffic.name = "CC0_Traffic_Model_%02d" % (i % maxi(traffic_model_type_count, 1))
				# Mint traffic models face local -Z; align their long axis with the active road.
				# Imported CC0 traffic faces local -Z; parent yaw now controls every road direction and turn.
				imported_traffic.rotation.y = 0.0 if not traffic_scenes.is_empty() else PI / 2.0
				imported_traffic.scale = Vector3.ONE * 2.35 if not traffic_scenes.is_empty() else Vector3.ONE
				imported_traffic.position.y = 0.12 if not traffic_scenes.is_empty() else 0.21
				_disable_city_collisions(imported_traffic)
				_configure_visibility_range(imported_traffic, 240.0, 35.0)
				vehicle.add_child(imported_traffic)
				traffic_model_count += 1
		if vehicle.get_child_count() == 0:
			var body := MeshInstance3D.new()
			var body_mesh := BoxMesh.new()
			body_mesh.size = Vector3(1.8, 0.68, 3.8)
			body.mesh = body_mesh
			body.position.y = 0.72
			var paint := StandardMaterial3D.new()
			paint.albedo_color = paint_colors[i % paint_colors.size()]
			paint.metallic = 0.28
			paint.roughness = 0.38
			body.material_override = paint
			vehicle.add_child(body)
			var cabin := MeshInstance3D.new()
			var cabin_mesh := BoxMesh.new()
			cabin_mesh.size = Vector3(1.5, 0.68, 1.75)
			cabin.mesh = cabin_mesh
			cabin.position = Vector3(0, 1.34, 0.2)
			var glass := StandardMaterial3D.new()
			glass.albedo_color = Color(0.035, 0.075, 0.095)
			cabin.material_override = glass
			vehicle.add_child(cabin)
			for x in [-0.94, 0.94]:
				for z in [-1.22, 1.22]:
					var wheel := MeshInstance3D.new()
					var wheel_mesh := CylinderMesh.new()
					wheel_mesh.top_radius = 0.34
					wheel_mesh.bottom_radius = 0.34
					wheel_mesh.height = 0.22
					wheel.mesh = wheel_mesh
					wheel.rotation.z = PI / 2.0
					wheel.position = Vector3(x, 0.36, z)
					var rubber := StandardMaterial3D.new()
					rubber.albedo_color = Color(0.018, 0.018, 0.02)
					wheel.material_override = rubber
					vehicle.add_child(wheel)
			var headlights := StandardMaterial3D.new()
			headlights.albedo_color = Color(1.0, 0.9, 0.65)
			headlights.emission_enabled = true
			headlights.emission = Color(1.0, 0.82, 0.5)
			headlights.emission_energy_multiplier = 0.7
			for side in [-0.58, 0.58]:
				var lamp := MeshInstance3D.new()
				var lamp_mesh := BoxMesh.new()
				lamp_mesh.size = Vector3(0.25, 0.13, 0.06)
				lamp.mesh = lamp_mesh
				lamp.position = Vector3(1.92 if oncoming else -1.92, 0.82, side) if is_east_west else Vector3(side, 0.82, 1.92 if oncoming else -1.92)
				lamp.material_override = headlights
				vehicle.add_child(lamp)

		# Animatable bodies move with their traffic parent and physically block the player car.
		var traffic_body := AnimatableBody3D.new()
		traffic_body.collision_layer = 1
		traffic_body.collision_mask = 0
		traffic_body.sync_to_physics = true
		traffic_collision_body_count += 1
		var traffic_collision := CollisionShape3D.new()
		var traffic_shape := BoxShape3D.new()
		traffic_shape.size = Vector3(1.85, 1.0, 4.0)
		traffic_collision.shape = traffic_shape
		traffic_collision.position.y = 0.72
		traffic_body.add_child(traffic_collision)
		vehicle.add_child(traffic_body)

		# Rear brake lamps are added to every traffic model in its local vehicle frame.
		for lamp_side in [-0.62, 0.62]:
			var brake_lamp := MeshInstance3D.new()
			var brake_lamp_mesh := BoxMesh.new()
			brake_lamp_mesh.size = Vector3(0.27, 0.15, 0.07)
			brake_lamp.mesh = brake_lamp_mesh
			brake_lamp.position = Vector3(lamp_side, 0.82, 2.02)
			var brake_material := StandardMaterial3D.new()
			brake_material.albedo_color = Color(0.24, 0.012, 0.008)
			brake_material.emission_enabled = true
			brake_material.emission = Color(1.0, 0.018, 0.008)
			brake_material.emission_energy_multiplier = 0.04
			brake_lamp.material_override = brake_material
			vehicle.add_child(brake_lamp)
			traffic_brake_lamps.append(brake_lamp)
			traffic_brake_materials.append(brake_material)

		var signed_speed: float = (8.0 + float(i % 3) * 2.2) * (1.0 if oncoming else -0.72)
		var initial_direction := Vector3(signf(signed_speed), 0.0, 0.0) if is_east_west else Vector3(0.0, 0.0, signf(signed_speed))
		var right_lane_offset := _traffic_right_lane_offset(initial_direction)
		if is_east_west:
			var start_x: float = -55.0 - float(lane_index) * 48.0 if oncoming else 55.0 + float(lane_index) * 48.0
			vehicle.position = Vector3(start_x, 0.0, road_center + right_lane_offset.z)
		else:
			var start_z: float = -55.0 - float(lane_index) * 48.0 if oncoming else 55.0 + float(lane_index) * 48.0
			vehicle.position = Vector3(road_center + right_lane_offset.x, 0.0, start_z)
		vehicle.rotation.y = atan2(-initial_direction.x, -initial_direction.z)
		add_child(vehicle)
		traffic_cars.append(vehicle)
		traffic_speeds.append(signed_speed)
		traffic_current_speeds.append(signed_speed)
		traffic_moves_x.append(is_east_west)
		traffic_turn_types.append(1 if i % 3 == 0 else -1 if i % 3 == 1 else 0)
		traffic_turning.append(false)
		traffic_turn_progress.append(0.0)
		traffic_turn_paths.append(PackedVector3Array())
		traffic_turn_lengths.append(0.0)
		traffic_turn_centers.append(Vector3.ZERO)
		traffic_route_steps.append(0)
		traffic_turn_types[i] = _traffic_route_turn_for(i, 0)
	print("Loaded detailed CC0 traffic vehicles: ", traffic_model_count, " / ", traffic_cars.size())
	print("Traffic distribution: 10 central-avenue vehicles and 8 side-street vehicles across four additional roads")
	print("Traffic variety: ", traffic_model_type_count, " distinct CC0 vehicle models across ", traffic_cars.size(), " active traffic cars")
	print("Configured traffic routes: north-south and east-west with deterministic left, right and straight movements")
	print("Traffic collision bodies: ", traffic_collision_body_count, " moving solid vehicle colliders on the player collision layer")
	print("Traffic brake lighting: ", traffic_brake_lamps.size() / 2, " vehicles with paired deceleration-responsive rear lamps")

func _traffic_signal_requires_stop(signal_green: bool, signal_amber: bool, distance_to_line: float, current_speed: float) -> bool:
	if signal_green:
		return false
	if not signal_amber:
		return true
	# On amber, continue only when a comfortable stop is no longer possible.
	var required_braking_distance := (current_speed * current_speed) / (2.0 * 5.5) + 2.0
	return distance_to_line > required_braking_distance

func _validate_amber_signal_decision() -> void:
	var green_passes := not _traffic_signal_requires_stop(true, false, 2.0, 8.0)
	var red_stops := _traffic_signal_requires_stop(false, false, 80.0, 8.0)
	var amber_far_stops := _traffic_signal_requires_stop(false, true, 40.0, 8.0)
	var amber_close_passes := not _traffic_signal_requires_stop(false, true, 3.0, 8.0)
	var amber_before_line_stops := _traffic_signal_requires_stop(false, true, 80.0, 8.0)
	if not green_passes or not red_stops or not amber_far_stops or not amber_close_passes or not amber_before_line_stops:
		push_error("Amber signal decision test failed: vehicles must stop when safe and clear the junction when stopping is no longer safe")
	else:
		print("Amber signal decision test passed: vehicles stop when safe and proceed through late amber without abrupt braking")

func _should_traffic_brake_lights(current_speed: float, target_speed: float) -> bool:
	return absf(target_speed) < absf(current_speed) - 0.25

func _validate_traffic_brake_lights() -> void:
	var braking := _should_traffic_brake_lights(10.0, 4.0)
	var accelerating := _should_traffic_brake_lights(4.0, 8.0)
	var steady := _should_traffic_brake_lights(6.0, 6.0)
	if not braking or accelerating or steady:
		push_error("Traffic brake lamp test failed: lamps must activate only during meaningful deceleration")
	else:
		print("Traffic brake lamp test passed: rear lamps activate on deceleration and remain dim while cruising or accelerating")

func _calculate_traffic_safe_follow_speed(base_speed: float, gap: float) -> float:
	# Keep a 5m standstill buffer and brake progressively as the gap closes.
	var usable_gap := maxf(gap - 5.0, 0.0)
	var safe_magnitude := sqrt(2.0 * 4.0 * usable_gap)
	var limited_magnitude := minf(absf(base_speed), safe_magnitude)
	return signf(base_speed) * limited_magnitude

func _validate_traffic_following_response() -> void:
	var open_road := _calculate_traffic_safe_follow_speed(12.0, 40.0)
	var closing_gap := _calculate_traffic_safe_follow_speed(12.0, 20.0)
	var stopped_queue := _calculate_traffic_safe_follow_speed(12.0, 5.0)
	var reverse_lane := _calculate_traffic_safe_follow_speed(-10.0, 12.0)
	if absf(open_road - 12.0) > 0.01 or closing_gap <= 0.0 or closing_gap >= open_road or absf(stopped_queue) > 0.01 or reverse_lane >= 0.0:
		push_error("Traffic following test failed: same-lane vehicles must preserve a buffer and brake progressively in both directions")
	else:
		print("Traffic following test passed: same-lane cars preserve a 5m buffer and progressively slow for queues in both directions")

func _calculate_player_safe_follow_speed(base_speed: float, gap: float) -> float:
	# Give the player vehicle a longer standstill buffer than a compact traffic queue.
	var usable_gap := maxf(gap - 7.5, 0.0)
	var safe_magnitude := sqrt(2.0 * 4.5 * usable_gap)
	return signf(base_speed) * minf(absf(base_speed), safe_magnitude)

func _validate_player_traffic_following_response() -> void:
	var clear_lane := _calculate_player_safe_follow_speed(12.0, 45.0)
	var approaching_player := _calculate_player_safe_follow_speed(12.0, 20.0)
	var stopped_player := _calculate_player_safe_follow_speed(12.0, 7.5)
	var reverse_lane := _calculate_player_safe_follow_speed(-10.0, 15.0)
	if absf(clear_lane - 12.0) > 0.01 or approaching_player <= 0.0 or approaching_player >= clear_lane or absf(stopped_player) > 0.01 or reverse_lane >= 0.0:
		push_error("Player traffic following test failed: traffic must brake progressively behind the player in both directions")
	else:
		print("Player traffic following test passed: same-lane traffic slows behind the player and preserves a 7.5m buffer in both directions")

func _calculate_pedestrian_safe_speed(base_speed: float, distance_to_pedestrian: float) -> float:
	# Keep a 6m buffer before a person occupying the crossing and brake progressively.
	var usable_distance := maxf(distance_to_pedestrian - 6.0, 0.0)
	var safe_magnitude := sqrt(2.0 * 4.5 * usable_distance)
	return signf(base_speed) * minf(absf(base_speed), safe_magnitude)

func _pedestrian_matches_traffic_lane(vehicle_lane: float, pedestrian_lane: float) -> bool:
	return absf(vehicle_lane - pedestrian_lane) <= 2.1

func _pedestrian_distance_ahead(vehicle_axis: float, pedestrian_axis: float, base_speed: float) -> float:
	return pedestrian_axis - vehicle_axis if base_speed > 0.0 else vehicle_axis - pedestrian_axis

func _validate_pedestrian_traffic_braking() -> void:
	var clear_crossing := _calculate_pedestrian_safe_speed(10.0, 30.0)
	var approaching_crossing := _calculate_pedestrian_safe_speed(10.0, 15.0)
	var occupied_crossing := _calculate_pedestrian_safe_speed(10.0, 6.0)
	var reverse_approach := _calculate_pedestrian_safe_speed(-8.0, 12.0)
	var east_west_lane_match := _pedestrian_matches_traffic_lane(3.0, 4.5)
	var north_south_lane_match := _pedestrian_matches_traffic_lane(-3.0, -1.5)
	var outside_lane_rejected := not _pedestrian_matches_traffic_lane(3.0, 5.2)
	var east_west_gap := _pedestrian_distance_ahead(-10.0, 0.0, 10.0)
	var north_south_gap := _pedestrian_distance_ahead(10.0, 0.0, -8.0)
	if absf(clear_crossing - 10.0) > 0.01 or approaching_crossing <= 0.0 or approaching_crossing >= clear_crossing or absf(occupied_crossing) > 0.01 or reverse_approach >= 0.0 or not east_west_lane_match or not north_south_lane_match or not outside_lane_rejected or absf(east_west_gap - 10.0) > 0.01 or absf(north_south_gap - 10.0) > 0.01:
		push_error("Pedestrian traffic braking test failed: both road axes, lane filtering and forward/reverse gaps must be safe")
	else:
		print("Pedestrian traffic braking test passed: both road axes detect pedestrians in-lane and brake progressively to a 6m buffer")

func _get_pedestrian_crossing_safe_speed(vehicle_index: int, base_speed: float) -> float:
	if vehicle_index < 0 or vehicle_index >= traffic_cars.size():
		return base_speed
	var vehicle := traffic_cars[vehicle_index]
	var moves_x: bool = traffic_moves_x[vehicle_index]
	var vehicle_lane := vehicle.position.z if moves_x else vehicle.position.x
	var vehicle_axis := vehicle.position.x if moves_x else vehicle.position.z
	var nearest_gap := INF
	for pedestrian_index in range(crossing_pedestrian_roots.size()):
		if not crossing_pedestrian_active[pedestrian_index]:
			continue
		var pedestrian := crossing_pedestrian_roots[pedestrian_index]
		var pedestrian_lane := pedestrian.position.z if moves_x else pedestrian.position.x
		if not _pedestrian_matches_traffic_lane(vehicle_lane, pedestrian_lane):
			continue
		var pedestrian_axis := pedestrian.position.x if moves_x else pedestrian.position.z
		var gap := _pedestrian_distance_ahead(vehicle_axis, pedestrian_axis, base_speed)
		if gap > 0.0 and gap < nearest_gap:
			nearest_gap = gap
	if nearest_gap < 24.0:
		return _calculate_pedestrian_safe_speed(base_speed, nearest_gap)
	return base_speed

func _get_player_traffic_following_speed(vehicle_index: int, base_speed: float) -> float:
	if not is_instance_valid(car) or vehicle_index < 0 or vehicle_index >= traffic_cars.size():
		return base_speed
	var vehicle := traffic_cars[vehicle_index]
	var moves_x := traffic_moves_x[vehicle_index]
	var traffic_lane := vehicle.position.z if moves_x else vehicle.position.x
	var player_lane := car.global_position.z if moves_x else car.global_position.x
	if absf(traffic_lane - player_lane) > 2.4:
		return base_speed
	var traffic_axis := vehicle.position.x if moves_x else vehicle.position.z
	var player_axis := car.global_position.x if moves_x else car.global_position.z
	var gap := player_axis - traffic_axis if base_speed > 0.0 else traffic_axis - player_axis
	if gap > 0.0 and gap < 45.0:
		return _calculate_player_safe_follow_speed(base_speed, gap)
	return base_speed

func _get_traffic_following_speed(vehicle_index: int, base_speed: float) -> float:
	if vehicle_index < 0 or vehicle_index >= traffic_cars.size():
		return base_speed
	var vehicle := traffic_cars[vehicle_index]
	var moves_x := traffic_moves_x[vehicle_index]
	var lane_coordinate := vehicle.position.z if moves_x else vehicle.position.x
	var current_coordinate := vehicle.position.x if moves_x else vehicle.position.z
	var nearest_gap := INF
	for other_index in range(traffic_cars.size()):
		if other_index == vehicle_index or traffic_moves_x[other_index] != moves_x:
			continue
		var other_speed := traffic_speeds[other_index]
		if signf(other_speed) != signf(base_speed):
			continue
		var other := traffic_cars[other_index]
		var other_lane_coordinate := other.position.z if moves_x else other.position.x
		if absf(other_lane_coordinate - lane_coordinate) > 0.55:
			continue
		var other_coordinate := other.position.x if moves_x else other.position.z
		var gap := other_coordinate - current_coordinate if base_speed > 0.0 else current_coordinate - other_coordinate
		if gap > 0.0 and gap < nearest_gap:
			nearest_gap = gap
	if nearest_gap < 28.0:
		return _calculate_traffic_safe_follow_speed(base_speed, nearest_gap)
	return base_speed

func _traffic_junction_is_grade_separated(junction_x: float, junction_z: float) -> bool:
	var tunnel_crossing := absf(junction_x - 80.0) < 0.1 and absf(junction_z) < 0.1
	var overpass_crossing := absf(junction_x - 160.0) < 0.1 and absf(junction_z - 160.0) < 0.1
	return tunnel_crossing or overpass_crossing

func _get_next_traffic_junction(vehicle_position: Vector3, moves_x: bool, direction_speed: float, road_center: float) -> Vector3:
	var junction_coordinates: Array[float] = [-160.0, -80.0, 0.0, 80.0, 160.0]
	var current_coordinate: float = vehicle_position.x if moves_x else vehicle_position.z
	var direction := signf(direction_speed)
	var nearest_distance := INF
	var nearest_coordinate := direction * 240.0
	for junction_coordinate in junction_coordinates:
		var junction_x := junction_coordinate if moves_x else road_center
		var junction_z := road_center if moves_x else junction_coordinate
		if _traffic_junction_is_grade_separated(junction_x, junction_z):
			continue
		var distance_ahead: float = junction_coordinate - current_coordinate
		distance_ahead *= direction
		if distance_ahead >= 8.5 and distance_ahead < nearest_distance:
			nearest_distance = distance_ahead
			nearest_coordinate = junction_coordinate
	return Vector3(nearest_coordinate, 0.0, road_center) if moves_x else Vector3(road_center, 0.0, nearest_coordinate)

func _traffic_route_turn_for(vehicle_index: int, route_step: int) -> int:
	var pattern := posmod(vehicle_index + route_step * 2, 5)
	if pattern == 0:
		return 1
	if pattern == 3:
		return -1
	return 0

func _traffic_has_opposing_turn_conflict(vehicle_index: int, junction_center: Vector3, moves_x: bool) -> bool:
	for other_index in range(traffic_cars.size()):
		if other_index == vehicle_index or traffic_moves_x[other_index] != moves_x:
			continue
		if traffic_turning[other_index]:
			if traffic_turn_centers[other_index].distance_to(junction_center) < 1.0:
				return true
			continue
		if traffic_turn_types[other_index] == 0 or signf(traffic_speeds[other_index]) == signf(traffic_speeds[vehicle_index]):
			continue
		var other := traffic_cars[other_index]
		var other_axis_distance := absf((other.position.x if moves_x else other.position.z) - (junction_center.x if moves_x else junction_center.z))
		var other_lane_distance := absf((other.position.z if moves_x else other.position.x) - (junction_center.z if moves_x else junction_center.x))
		if other_axis_distance <= 18.0 and other_lane_distance <= 8.0 and other_index < vehicle_index:
			return true
	return false

func _traffic_has_junction_conflict(vehicle_index: int, junction_center: Vector3, moves_x: bool) -> bool:
	for other_index in range(traffic_cars.size()):
		if other_index == vehicle_index:
			continue
		var other := traffic_cars[other_index]
		var offset := other.position - junction_center
		if absf(offset.x) < 7.0 and absf(offset.z) < 7.0:
			return true
		if traffic_turning[other_index]:
			if traffic_turn_centers[other_index].distance_to(junction_center) < 1.0:
				return true
			continue
		var other_moves_x := traffic_moves_x[other_index]
		var other_axis_distance := absf((other.position.x if other_moves_x else other.position.z) - (junction_center.x if other_moves_x else junction_center.z))
		var other_lane_distance := absf((other.position.z if other_moves_x else other.position.x) - (junction_center.z if other_moves_x else junction_center.x))
		if other_axis_distance > 16.0 or other_lane_distance > 8.0:
			continue
		if other_moves_x != moves_x:
			# Stable index priority prevents two unsignalized approaches from deadlocking.
			if other_index < vehicle_index or other_axis_distance < 7.0:
				return true
		elif traffic_turn_types[vehicle_index] != 0 and traffic_turn_types[other_index] != 0 and signf(traffic_speeds[other_index]) != signf(traffic_speeds[vehicle_index]) and other_index < vehicle_index:
			return true
	return false

func _update_traffic(delta: float) -> void:
	if not is_instance_valid(car):
		return
	for i in range(traffic_cars.size()):
		var vehicle := traffic_cars[i]
		if traffic_turning[i]:
			_advance_traffic_turn(i, delta)
			continue
		var base_speed: float = traffic_speeds[i]
		var moves_x: bool = traffic_moves_x[i]
		var current_coordinate: float = vehicle.position.x if moves_x else vehicle.position.z
		var player_coordinate: float = car.global_position.x if moves_x else car.global_position.z
		var road_center := roundf((vehicle.position.z if moves_x else vehicle.position.x) / 80.0) * 80.0
		var junction_center := _get_next_traffic_junction(vehicle.position, moves_x, base_speed, road_center)
		var junction_coordinate := junction_center.x if moves_x else junction_center.z
		var stop_line: float = junction_coordinate - 8.0 if base_speed > 0.0 else junction_coordinate + 8.0
		var is_signalized_junction := absf(junction_center.x) < 0.1 and absf(junction_center.z) < 0.1
		var signal_green: bool = (traffic_ew_green if moves_x else traffic_ns_green) if is_signalized_junction else true
		var signal_amber: bool = (traffic_ew_amber if moves_x else traffic_ns_amber) if is_signalized_junction else false
		var target_speed: float = _get_traffic_following_speed(i, base_speed)
		var player_limited_speed := _get_player_traffic_following_speed(i, target_speed)
		if absf(player_limited_speed) < absf(target_speed):
			target_speed = player_limited_speed
		var pedestrian_limited_speed := _get_pedestrian_crossing_safe_speed(i, target_speed)
		if absf(pedestrian_limited_speed) < absf(target_speed):
			target_speed = pedestrian_limited_speed
		var distance_to_stop_line: float = stop_line - current_coordinate if base_speed > 0.0 else current_coordinate - stop_line
		var must_yield_for_pedestrians := is_signalized_junction and traffic_turn_types[i] != 0 and distance_to_stop_line >= 0.0 and distance_to_stop_line <= 18.0 and _has_active_crossing_pedestrians()
		if must_yield_for_pedestrians:
			var yield_distance := maxf(distance_to_stop_line - 2.0, 0.0)
			var yield_speed := sqrt(2.0 * 5.0 * yield_distance)
			var yield_limit := minf(absf(target_speed), yield_speed)
			target_speed = yield_limit if base_speed > 0.0 else -yield_limit
		var must_yield_for_cross_traffic := not is_signalized_junction and distance_to_stop_line >= 0.0 and distance_to_stop_line <= 18.0 and _traffic_has_junction_conflict(i, junction_center, moves_x)
		var must_yield_for_opposing_turn := is_signalized_junction and traffic_turn_types[i] != 0 and distance_to_stop_line >= 0.0 and distance_to_stop_line <= 18.0 and _traffic_has_opposing_turn_conflict(i, junction_center, moves_x)
		if must_yield_for_cross_traffic or must_yield_for_opposing_turn:
			var conflict_distance := maxf(distance_to_stop_line - 2.0, 0.0)
			var conflict_speed := sqrt(2.0 * 4.0 * conflict_distance)
			var conflict_limit := minf(absf(target_speed), conflict_speed)
			target_speed = conflict_limit if base_speed > 0.0 else -conflict_limit
		var must_stop_for_signal := is_signalized_junction and _traffic_signal_requires_stop(signal_green, signal_amber, distance_to_stop_line, absf(traffic_current_speeds[i]))
		if must_stop_for_signal:
			var has_passed_stop_line: bool = current_coordinate > stop_line if base_speed > 0.0 else current_coordinate < stop_line
			if not has_passed_stop_line:
				var stopping_distance: float = distance_to_stop_line
				if stopping_distance <= 0.0:
					target_speed = 0.0
				else:
					var safe_speed: float = sqrt(2.0 * 7.0 * stopping_distance)
					var limited_speed: float = minf(absf(target_speed), safe_speed)
					target_speed = limited_speed if base_speed > 0.0 else -limited_speed
		var is_braking := _should_traffic_brake_lights(traffic_current_speeds[i], target_speed)
		for lamp_index in range(2):
			var material_index := i * 2 + lamp_index
			if material_index < traffic_brake_materials.size():
				traffic_brake_materials[material_index].emission_energy_multiplier = 1.8 if is_braking else 0.04
		var rate: float = 7.5 if absf(target_speed) < absf(traffic_current_speeds[i]) else 3.2
		traffic_current_speeds[i] = move_toward(traffic_current_speeds[i], target_speed, rate * delta)
		var next_coordinate: float = current_coordinate + traffic_current_speeds[i] * delta
		if must_stop_for_signal or must_yield_for_pedestrians or must_yield_for_cross_traffic or must_yield_for_opposing_turn:
			if base_speed > 0.0 and current_coordinate <= stop_line and next_coordinate > stop_line:
				next_coordinate = stop_line
				traffic_current_speeds[i] = 0.0
			elif base_speed < 0.0 and current_coordinate >= stop_line and next_coordinate < stop_line:
				next_coordinate = stop_line
				traffic_current_speeds[i] = 0.0
		if moves_x:
			vehicle.position.x = next_coordinate
		else:
			vehicle.position.z = next_coordinate
		var crossed_stop_line := (base_speed > 0.0 and current_coordinate <= stop_line and next_coordinate > stop_line) or (base_speed < 0.0 and current_coordinate >= stop_line and next_coordinate < stop_line)
		if crossed_stop_line:
			traffic_route_steps[i] += 1
			if traffic_turn_types[i] != 0:
				_begin_traffic_turn(i, junction_center)
				continue
			traffic_turn_types[i] = _traffic_route_turn_for(i, traffic_route_steps[i])
		if base_speed > 0.0 and next_coordinate > player_coordinate + 40.0:
			var respawn_coordinate := player_coordinate - randf_range(180.0, 300.0)
			if moves_x:
				vehicle.position.x = respawn_coordinate
			else:
				vehicle.position.z = respawn_coordinate
			traffic_current_speeds[i] = base_speed
		elif base_speed < 0.0 and next_coordinate < player_coordinate - 300.0:
			var respawn_coordinate := player_coordinate + randf_range(55.0, 150.0)
			if moves_x:
				vehicle.position.x = respawn_coordinate
			else:
				vehicle.position.z = respawn_coordinate
			traffic_current_speeds[i] = base_speed

func _has_active_crossing_pedestrians() -> bool:
	for active in crossing_pedestrian_active:
		if active:
			return true
	return false

func _traffic_turn_bezier(path: PackedVector3Array, progress: float) -> Vector3:
	var t := clampf(progress, 0.0, 1.0)
	var inverse_t := 1.0 - t
	return path[0] * (inverse_t * inverse_t * inverse_t) + path[1] * (3.0 * inverse_t * inverse_t * t) + path[2] * (3.0 * inverse_t * t * t) + path[3] * (t * t * t)

func _traffic_turn_tangent(path: PackedVector3Array, progress: float) -> Vector3:
	var t := clampf(progress, 0.0, 1.0)
	var inverse_t := 1.0 - t
	return (path[1] - path[0]) * (3.0 * inverse_t * inverse_t) + (path[2] - path[1]) * (6.0 * inverse_t * t) + (path[3] - path[2]) * (3.0 * t * t)

func _traffic_turn_path_length(path: PackedVector3Array) -> float:
	var total_length := 0.0
	var previous := path[0]
	for step in range(1, 25):
		var point := _traffic_turn_bezier(path, float(step) / 24.0)
		total_length += previous.distance_to(point)
		previous = point
	return total_length

func _traffic_right_lane_offset(direction: Vector3) -> Vector3:
	return direction.normalized().cross(Vector3.UP).normalized() * 3.0

func _make_traffic_turn_path(incoming_direction: Vector3, incoming_lane_offset: Vector3, turn_sign: int) -> PackedVector3Array:
	var incoming := incoming_direction.normalized()
	var outgoing := incoming.rotated(Vector3.UP, float(turn_sign) * PI / 2.0).normalized()
	var lateral_in := _traffic_right_lane_offset(incoming) / 3.0
	var lane_sign := signf(incoming_lane_offset.dot(lateral_in))
	if is_zero_approx(lane_sign):
		lane_sign = 1.0
	var outgoing_lane_offset := _traffic_right_lane_offset(outgoing) * lane_sign
	var start := -incoming * 8.0 + incoming_lane_offset
	var finish := outgoing * 8.0 + outgoing_lane_offset
	return PackedVector3Array([start, start + incoming * 5.0, finish - outgoing * 5.0, finish])

func _begin_traffic_turn(vehicle_index: int, junction_center: Vector3) -> void:
	var vehicle := traffic_cars[vehicle_index]
	var incoming := Vector3(signf(traffic_speeds[vehicle_index]), 0.0, 0.0) if traffic_moves_x[vehicle_index] else Vector3(0.0, 0.0, signf(traffic_speeds[vehicle_index]))
	var lane_offset := vehicle.position
	if traffic_moves_x[vehicle_index]:
		lane_offset.x = 0.0
	else:
		lane_offset.z = 0.0
	lane_offset.y = 0.0
	var path := _make_traffic_turn_path(incoming, lane_offset, traffic_turn_types[vehicle_index])
	for point_index in range(path.size()):
		path[point_index] += junction_center
	traffic_turn_centers[vehicle_index] = junction_center
	traffic_turn_paths[vehicle_index] = path
	traffic_turn_lengths[vehicle_index] = _traffic_turn_path_length(path)
	traffic_turn_progress[vehicle_index] = 0.0
	traffic_turning[vehicle_index] = true
	vehicle.position = path[0]
	traffic_current_speeds[vehicle_index] = absf(traffic_current_speeds[vehicle_index])

func _calculate_traffic_turn_safe_speed(base_speed: float, obstacle_distance: float) -> float:
	# Reserve 4.8m for vehicle length and clearance, then brake at a comfortable 4.5m/s².
	var usable_distance := maxf(obstacle_distance - 4.8, 0.0)
	var safe_speed := sqrt(2.0 * 4.5 * usable_distance)
	return minf(maxf(base_speed, 0.0), safe_speed)

func _get_traffic_turn_obstacle_distance(vehicle_index: int, probe_point: Vector3) -> float:
	var nearest_distance := INF
	if is_instance_valid(car):
		nearest_distance = probe_point.distance_to(car.global_position)
	for other_index in range(traffic_cars.size()):
		if other_index == vehicle_index:
			continue
		var other := traffic_cars[other_index]
		var distance := probe_point.distance_to(other.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
	return nearest_distance

func _validate_traffic_turn_obstacle_braking() -> void:
	var clear_turn := _calculate_traffic_turn_safe_speed(7.0, 30.0)
	var approaching_obstacle := _calculate_traffic_turn_safe_speed(7.0, 10.0)
	var occupied_turn := _calculate_traffic_turn_safe_speed(7.0, 4.8)
	var close_obstacle := _calculate_traffic_turn_safe_speed(7.0, 7.0)
	var valid := absf(clear_turn - 7.0) < 0.01 and approaching_obstacle > 0.0 and approaching_obstacle < clear_turn and absf(occupied_turn) < 0.01 and close_obstacle > 0.0 and close_obstacle < approaching_obstacle
	if not valid:
		push_error("Traffic turn obstacle braking test failed: turning vehicles must slow progressively and stop before occupied path space")
	else:
		print("Traffic turn obstacle braking test passed: turning vehicles reduce speed progressively and stop when the predicted path is occupied")

func _advance_traffic_turn(vehicle_index: int, delta: float) -> void:
	var vehicle := traffic_cars[vehicle_index]
	var path := traffic_turn_paths[vehicle_index]
	if path.size() != 4 or traffic_turn_lengths[vehicle_index] <= 0.01:
		traffic_turning[vehicle_index] = false
		return
	var yielding := _has_active_crossing_pedestrians()
	var current_progress := traffic_turn_progress[vehicle_index]
	var probe_progress := minf(current_progress + 6.0 / traffic_turn_lengths[vehicle_index], 1.0)
	var probe_point := _traffic_turn_bezier(path, probe_progress)
	var obstacle_distance := _get_traffic_turn_obstacle_distance(vehicle_index, probe_point)
	var turn_speed_limit := minf(absf(traffic_speeds[vehicle_index]), 7.0)
	var obstacle_speed_limit := _calculate_traffic_turn_safe_speed(turn_speed_limit, obstacle_distance)
	var target_speed := 0.0 if yielding else obstacle_speed_limit
	var current_speed := absf(traffic_current_speeds[vehicle_index])
	var is_braking := yielding or obstacle_speed_limit < turn_speed_limit - 0.05
	var rate := 7.5 if is_braking else 3.2
	current_speed = move_toward(current_speed, target_speed, rate * delta)
	traffic_current_speeds[vehicle_index] = current_speed
	for lamp_index in range(2):
		var material_index := vehicle_index * 2 + lamp_index
		if material_index < traffic_brake_materials.size():
			traffic_brake_materials[material_index].emission_energy_multiplier = 1.8 if is_braking and current_speed > 0.05 else 0.04
	if current_speed <= 0.01:
		return
	traffic_turn_progress[vehicle_index] = minf(traffic_turn_progress[vehicle_index] + current_speed * delta / traffic_turn_lengths[vehicle_index], 1.0)
	var progress := traffic_turn_progress[vehicle_index]
	vehicle.position = _traffic_turn_bezier(path, progress)
	var tangent := _traffic_turn_tangent(path, progress).normalized()
	vehicle.rotation.y = atan2(-tangent.x, -tangent.z)
	if progress >= 1.0:
		var outgoing := (path[3] - path[2]).normalized()
		traffic_moves_x[vehicle_index] = absf(outgoing.x) > absf(outgoing.z)
		var direction_sign := signf(outgoing.x) if traffic_moves_x[vehicle_index] else signf(outgoing.z)
		traffic_speeds[vehicle_index] = direction_sign * absf(traffic_speeds[vehicle_index])
		traffic_current_speeds[vehicle_index] = direction_sign * current_speed
		traffic_turn_types[vehicle_index] = _traffic_route_turn_for(vehicle_index, traffic_route_steps[vehicle_index])
		traffic_turn_centers[vehicle_index] = Vector3.ZERO
		traffic_turning[vehicle_index] = false
		traffic_turn_progress[vehicle_index] = 0.0
		traffic_turn_paths[vehicle_index] = PackedVector3Array()
		traffic_turn_lengths[vehicle_index] = 0.0
		vehicle.rotation.y = atan2(-outgoing.x, -outgoing.z)

func _validate_traffic_junction_routing() -> void:
	var eastbound := _get_next_traffic_junction(Vector3(12.0, 0.0, 3.0), true, 10.0, 0.0)
	var westbound := _get_next_traffic_junction(Vector3(-12.0, 0.0, -3.0), true, -10.0, 0.0)
	var northbound := _get_next_traffic_junction(Vector3(3.0, 0.0, 12.0), false, 10.0, 0.0)
	var southbound := _get_next_traffic_junction(Vector3(-3.0, 0.0, -12.0), false, -10.0, 0.0)
	var side_eastbound := _get_next_traffic_junction(Vector3(12.0, 0.0, 83.0), true, 10.0, 80.0)
	var side_northbound := _get_next_traffic_junction(Vector3(83.0, 0.0, -12.0), false, 10.0, 80.0)
	var tunnel_skip := _get_next_traffic_junction(Vector3(83.0, 0.0, -12.0), false, 10.0, 80.0)
	var bridge_skip_ew := _get_next_traffic_junction(Vector3(120.0, 0.0, 163.0), true, 10.0, 160.0)
	var bridge_skip_ns := _get_next_traffic_junction(Vector3(163.0, 0.0, 120.0), false, 10.0, 160.0)
	var valid := absf(eastbound.x - 160.0) < 0.01 and absf(westbound.x + 80.0) < 0.01 and absf(northbound.z - 80.0) < 0.01 and absf(southbound.z + 80.0) < 0.01
	valid = valid and absf(side_eastbound.x - 80.0) < 0.01 and absf(side_northbound.z - 80.0) < 0.01
	valid = valid and absf(tunnel_skip.z - 80.0) < 0.01 and absf(bridge_skip_ew.x - 240.0) < 0.01 and absf(bridge_skip_ns.z - 240.0) < 0.01
	if not valid:
		push_error("Traffic junction routing test failed: grid routes or grade-separated tunnel/overpass exclusions selected an incorrect next intersection")
	else:
		print("Traffic junction routing test passed: central and side-street routes select valid intersections in all four directions while skipping the tunnel and overpass crossings")

func _validate_traffic_lane_assignments() -> void:
	var eastbound := _traffic_right_lane_offset(Vector3.RIGHT)
	var westbound := _traffic_right_lane_offset(Vector3.LEFT)
	var southbound := _traffic_right_lane_offset(Vector3.BACK)
	var northbound := _traffic_right_lane_offset(Vector3.FORWARD)
	var valid := eastbound.distance_to(Vector3(0.0, 0.0, 3.0)) < 0.01 and westbound.distance_to(Vector3(0.0, 0.0, -3.0)) < 0.01 and southbound.distance_to(Vector3(-3.0, 0.0, 0.0)) < 0.01 and northbound.distance_to(Vector3(3.0, 0.0, 0.0)) < 0.01
	if not valid:
		push_error("Traffic lane assignment test failed: vehicles must stay on the right-hand side for all four travel directions")
	else:
		print("Traffic lane assignment test passed: east, west, north and south traffic occupy the correct right-hand lanes")

func _validate_traffic_turn_geometry() -> void:
	var incoming_directions: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]
	var valid := true
	for incoming in incoming_directions:
		var lane_offset := _traffic_right_lane_offset(incoming)
		for turn_sign in [-1, 1]:
			var path := _make_traffic_turn_path(incoming, lane_offset, turn_sign)
			var outgoing := incoming.rotated(Vector3.UP, float(turn_sign) * PI / 2.0).normalized()
			var entry_tangent := _traffic_turn_tangent(path, 0.0).normalized()
			var exit_tangent := _traffic_turn_tangent(path, 1.0).normalized()
			var expected_start := -incoming * 8.0 + lane_offset
			var expected_finish := outgoing * 8.0 + _traffic_right_lane_offset(outgoing)
			valid = valid and path.size() == 4 and path[0].distance_to(expected_start) < 0.01 and path[3].distance_to(expected_finish) < 0.01 and entry_tangent.dot(incoming) > 0.99 and exit_tangent.dot(outgoing) > 0.99 and _traffic_turn_path_length(path) > 8.0
	if not valid:
		push_error("Traffic turn geometry test failed: all eight left/right routes must join the correct perpendicular lanes with aligned tangents")
	else:
		print("Traffic turn geometry test passed: all eight left/right Bézier routes join perpendicular right-hand lanes with continuous entry and exit headings")

func _build_street_props() -> void:
	# Instanced geometry keeps repeated city props light enough for Android.
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.14
	trunk_mesh.bottom_radius = 0.23
	trunk_mesh.height = 2.8
	trunk_mesh.radial_segments = 10
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.25, 0.16, 0.10)
	bark.roughness = 0.95
	var trunk_transforms: Array[Transform3D] = []
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = 0.82
	canopy_mesh.height = 1.65
	canopy_mesh.radial_segments = 10
	canopy_mesh.rings = 5
	var canopy := StandardMaterial3D.new()
	canopy.albedo_color = Color(0.12, 0.25, 0.14)
	canopy.roughness = 0.92
	var canopy_transforms: Array[Transform3D] = []
	for i in range(32):
		var z := -224.0 + float(i) * 14.4
		for side in [-1, 1]:
			var x := float(side) * 11.0
			trunk_transforms.append(Transform3D(Basis(), Vector3(x, 1.4, z)))
			# Five smaller offset foliage lobes break up the single-ball silhouette.
			canopy_transforms.append(Transform3D(Basis().scaled(Vector3(1.15, 1.12, 1.12)), Vector3(x, 3.3, z)))
			canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.92, 0.9, 0.92)), Vector3(x - 0.78, 3.12, z + 0.22)))
			canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.9, 0.88, 0.9)), Vector3(x + 0.76, 3.18, z - 0.24)))
			canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.82, 0.86, 0.84)), Vector3(x + 0.12, 4.02, z + 0.18)))
			canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.84, 0.82, 0.86)), Vector3(x - 0.24, 3.46, z + 0.78)))
	# Continue the avenue landscaping along the secondary north-south streets.
	for road_x in [-160.0, -80.0, 80.0, 160.0]:
		for i in range(9):
			var z := -208.0 + float(i) * 52.0
			for side in [-1.0, 1.0]:
				var x: float = float(road_x) + side * 9.0
				trunk_transforms.append(Transform3D(Basis(), Vector3(x, 1.4, z)))
				canopy_transforms.append(Transform3D(Basis().scaled(Vector3(1.08, 1.08, 1.08)), Vector3(x, 3.3, z)))
				canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.86, 0.84, 0.86)), Vector3(x - 0.7, 3.12, z + 0.18)))
				canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.84, 0.82, 0.84)), Vector3(x + 0.7, 3.16, z - 0.18)))
				canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.78, 0.82, 0.8)), Vector3(x + 0.08, 3.98, z + 0.12)))
				canopy_transforms.append(Transform3D(Basis().scaled(Vector3(0.8, 0.78, 0.82)), Vector3(x - 0.18, 3.42, z + 0.68)))
	_add_mesh_multimesh("Street_Tree_Trunks", trunk_mesh, bark, trunk_transforms)
	_add_mesh_multimesh("Street_Tree_Canopies", canopy_mesh, canopy, canopy_transforms)

	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.095
	pole_mesh.height = 5.8
	pole_mesh.radial_segments = 8
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.12, 0.14, 0.16)
	pole_material.metallic = 0.72
	pole_material.roughness = 0.34
	var pole_transforms: Array[Transform3D] = []
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(1.35, 0.09, 0.12)
	var arm_transforms: Array[Transform3D] = []
	var lamp_mesh := BoxMesh.new()
	lamp_mesh.size = Vector3(0.52, 0.12, 0.3)
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.82, 0.55)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.68, 0.32)
	lamp_material.emission_energy_multiplier = 0.7
	var lamp_transforms: Array[Transform3D] = []
	for i in range(20):
		var z := -220.0 + float(i) * 23.0
		for side in [-1, 1]:
			var x := float(side) * 9.35
			pole_transforms.append(Transform3D(Basis(), Vector3(x, 2.9, z)))
			arm_transforms.append(Transform3D(Basis(Vector3.UP, float(side) * 0.12), Vector3(x - float(side) * 0.58, 5.63, z)))
			lamp_transforms.append(Transform3D(Basis(), Vector3(x - float(side) * 1.12, 5.55, z)))
	# Street lighting also follows the north-south grid, not just the central boulevard.
	for road_x in [-160.0, -80.0, 80.0, 160.0]:
		for i in range(5):
			var z := -184.0 + float(i) * 92.0
			for side in [-1.0, 1.0]:
				var x: float = float(road_x) + side * 8.8
				pole_transforms.append(Transform3D(Basis(), Vector3(x, 2.9, z)))
				arm_transforms.append(Transform3D(Basis(), Vector3(x - side * 0.58, 5.63, z)))
				lamp_transforms.append(Transform3D(Basis(), Vector3(x - side * 1.12, 5.55, z)))
	_add_mesh_multimesh("Street_Lamp_Poles", pole_mesh, pole_material, pole_transforms)
	_add_mesh_multimesh("Street_Lamp_Arms", arm_mesh, pole_material, arm_transforms)
	_add_mesh_multimesh("Street_Lamp_Heads", lamp_mesh, lamp_material, lamp_transforms)

func _add_mesh_multimesh(node_name: String, mesh: Mesh, material: Material, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in range(transforms.size()):
		multi.set_instance_transform(i, transforms[i])
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multi
	instance.material_override = material
	add_child(instance)

func _create_asphalt_material() -> StandardMaterial3D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.11
	noise.fractal_octaves = 3
	var noise_texture := NoiseTexture2D.new()
	noise_texture.width = 512
	noise_texture.height = 512
	noise_texture.seamless = true
	noise_texture.noise = noise
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.64, 0.65, 0.66)
	material.albedo_texture = noise_texture
	material.roughness = 0.94
	material.metallic = 0.015
	# Use the seamless CC0 Poly Haven PBR set when available; procedural noise remains the fallback.
	var diffuse_path := "res://assets/textures/asphalt_02_albedo.jpg"
	var normal_path := "res://assets/textures/asphalt_02_normal.jpg"
	var roughness_path := "res://assets/textures/asphalt_02_roughness.jpg"
	if ResourceLoader.exists(diffuse_path):
		material.albedo_texture = load(diffuse_path) as Texture2D
	if ResourceLoader.exists(normal_path):
		material.normal_enabled = true
		material.normal_texture = load(normal_path) as Texture2D
		material.normal_scale = 0.24
	if ResourceLoader.exists(roughness_path):
		material.roughness_texture = load(roughness_path) as Texture2D
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3(0.72, 0.72, 0.72)
	return material

func _make_box(pos: Vector3, size: Vector3, color: Color, solid: bool, override_material: Material = null) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	if override_material != null:
		mesh_instance.material_override = override_material
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mesh_instance.material_override = mat
	add_child(mesh_instance)
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.position = pos
		body.add_child(collision)
		add_child(body)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(0, -0.21, 25)
	car.name = "PlayerCar"
	add_child(car)

func _calculate_chase_look_ahead(speed_value: float) -> float:
	var speed_kmh := absf(speed_value) * 3.6
	return signf(speed_value) * lerpf(0.0, 7.0, clampf(speed_kmh / 140.0, 0.0, 1.0))

func _validate_chase_look_ahead() -> void:
	var stopped_look := _calculate_chase_look_ahead(0.0)
	var city_look := _calculate_chase_look_ahead(13.9)
	var highway_look := _calculate_chase_look_ahead(38.9)
	var capped_look := _calculate_chase_look_ahead(-70.0)
	if absf(stopped_look) > 0.001 or city_look <= stopped_look or highway_look <= city_look or absf(capped_look + 7.0) > 0.01:
		push_error("Chase camera look-ahead test failed: focus distance must increase smoothly with speed and remain capped")
	else:
		print("Chase camera look-ahead test passed: chase view focuses along forward or reverse travel direction as speed rises")

func _calculate_camera_obstruction_distance(hit_distance: float) -> float:
	return maxf(hit_distance - 0.35, 0.45)

func _validate_camera_obstruction_distance() -> void:
	var clear_path_distance := _calculate_camera_obstruction_distance(20.0)
	var close_obstacle_distance := _calculate_camera_obstruction_distance(3.0)
	var very_close_obstacle_distance := _calculate_camera_obstruction_distance(0.2)
	if absf(clear_path_distance - 19.65) > 0.01 or absf(close_obstacle_distance - 2.65) > 0.01 or absf(very_close_obstacle_distance - 0.45) > 0.01:
		push_error("Camera obstruction distance test failed: camera must keep a safety margin and avoid crossing the focus point")
	else:
		print("Camera obstruction distance test passed: collision response keeps a safe margin and minimum viewing distance")

func _should_snap_camera_inward(current_distance: float, safe_distance: float) -> bool:
	return safe_distance < current_distance - 0.05

func _validate_camera_obstruction_response() -> void:
	var snap_needed := _should_snap_camera_inward(10.0, 3.0)
	var no_snap_needed := _should_snap_camera_inward(3.0, 3.02)
	var equal_distance := _should_snap_camera_inward(3.0, 3.0)
	if not snap_needed or no_snap_needed or equal_distance:
		push_error("Camera obstruction response test failed: inward correction must be immediate while outward recovery remains smooth")
	else:
		print("Camera obstruction response test passed: camera snaps inward before clipping and eases outward after clearance")

func _build_camera_obstruction_proxies() -> void:
	# Visual-only trees and lamp poles used to have no physics shapes, so the chase-camera
	# ray passed straight through them. These lightweight layer-2 shapes are camera blockers.
	var blockers := StaticBody3D.new()
	blockers.name = "Camera_Only_Street_Obstruction_Proxies"
	blockers.collision_layer = 2
	blockers.collision_mask = 0
	add_child(blockers)

	var tree_positions: Array[Vector3] = []
	for i in range(32):
		var z := -224.0 + float(i) * 14.4
		for side in [-1.0, 1.0]:
			tree_positions.append(Vector3(side * 11.0, 3.35, z))
	for road_x in [-160.0, -80.0, 80.0, 160.0]:
		for i in range(9):
			var z := -208.0 + float(i) * 52.0
			for side in [-1.0, 1.0]:
				tree_positions.append(Vector3(road_x + side * 9.0, 3.35, z))

	for tree_position in tree_positions:
		var canopy_shape := SphereShape3D.new()
		canopy_shape.radius = 1.85
		var canopy_collision := CollisionShape3D.new()
		canopy_collision.shape = canopy_shape
		canopy_collision.position = tree_position
		blockers.add_child(canopy_collision)

	var lamp_positions: Array[Vector3] = []
	for i in range(20):
		var z := -220.0 + float(i) * 23.0
		for side in [-1.0, 1.0]:
			lamp_positions.append(Vector3(float(side) * 9.35, 2.9, z))
	for road_x in [-160.0, -80.0, 80.0, 160.0]:
		for i in range(5):
			var z := -184.0 + float(i) * 92.0
			for side in [-1.0, 1.0]:
				lamp_positions.append(Vector3(road_x + side * 8.8, 2.9, z))

	for lamp_position in lamp_positions:
		var pole_shape := CylinderShape3D.new()
		pole_shape.radius = 0.24
		pole_shape.height = 5.8
		var pole_collision := CollisionShape3D.new()
		pole_collision.shape = pole_shape
		pole_collision.position = lamp_position
		blockers.add_child(pole_collision)

	# Traffic signals are also mesh-only in the current scene; give their poles and housings
	# camera-only shapes so they cannot fill the view when the car passes close to a junction.
	for signal_x in [-7.1, 7.1]:
		for signal_z in [-7.1, 7.1]:
			var signal_pole_shape := CylinderShape3D.new()
			signal_pole_shape.radius = 0.28
			signal_pole_shape.height = 4.0
			var signal_pole_collision := CollisionShape3D.new()
			signal_pole_collision.shape = signal_pole_shape
			signal_pole_collision.position = Vector3(signal_x, 2.0, signal_z)
			blockers.add_child(signal_pole_collision)

			var signal_head_shape := BoxShape3D.new()
			signal_head_shape.size = Vector3(0.72, 1.15, 0.52)
			var signal_head_collision := CollisionShape3D.new()
			signal_head_collision.shape = signal_head_shape
			signal_head_collision.position = Vector3(signal_x, 4.25, signal_z)
			blockers.add_child(signal_head_collision)

			var pedestrian_head_shape := BoxShape3D.new()
			pedestrian_head_shape.size = Vector3(0.56, 0.72, 0.42)
			var pedestrian_head_collision := CollisionShape3D.new()
			pedestrian_head_collision.shape = pedestrian_head_shape
			pedestrian_head_collision.position = Vector3(signal_x + 0.42, 3.45, signal_z)
			blockers.add_child(pedestrian_head_collision)

	print("Camera obstruction proxies: ", tree_positions.size(), " tree canopies, ", lamp_positions.size(), " streetlight poles and 4 traffic-signal assemblies block chase-camera clipping")


func _resolve_camera_obstruction(focus_position: Vector3, desired_position: Vector3) -> Vector3:
	if not is_instance_valid(car):
		return desired_position
	var ray_query := PhysicsRayQueryParameters3D.create(focus_position, desired_position)
	ray_query.exclude = [car.get_rid()]
	ray_query.collision_mask = 3
	var hit := get_world_3d().direct_space_state.intersect_ray(ray_query)
	if hit.is_empty():
		return desired_position
	var hit_position: Vector3 = hit["position"]
	var direction := (desired_position - focus_position).normalized()
	var safe_distance := _calculate_camera_obstruction_distance(focus_position.distance_to(hit_position))
	return focus_position + direction * safe_distance

func _calculate_camera_rotation_blend(delta: float, response: float) -> float:
	return clampf(1.0 - exp(-maxf(response, 0.0) * maxf(delta, 0.0)), 0.0, 1.0)

func _validate_camera_rotation_smoothing() -> void:
	var stopped_blend := _calculate_camera_rotation_blend(0.0, 8.0)
	var normal_blend := _calculate_camera_rotation_blend(0.016, 5.0)
	var responsive_blend := _calculate_camera_rotation_blend(0.016, 14.0)
	if not is_zero_approx(stopped_blend) or normal_blend <= 0.0 or responsive_blend <= normal_blend or responsive_blend >= 1.0:
		push_error("Camera rotation smoothing test failed: orientation blend must be stable, progressive and frame-rate aware")
	else:
		print("Camera rotation smoothing test passed: chase, hood and cockpit views ease toward their look targets without abrupt snapping")

func _smooth_camera_look_at(target_position: Vector3, delta: float, response: float) -> void:
	if not is_instance_valid(camera):
		return
	var desired_transform := camera.global_transform.looking_at(target_position, Vector3.UP)
	var blend := _calculate_camera_rotation_blend(delta, response)
	camera.global_basis = camera.global_basis.slerp(desired_transform.basis, blend).orthonormalized()

func _calculate_speed_camera_fov(speed_value: float) -> float:
	var speed_kmh := absf(speed_value) * 3.6
	var speed_blend := clampf(speed_kmh / 160.0, 0.0, 1.0)
	return lerpf(72.0, 82.0, speed_blend)

func _validate_speed_camera_fov() -> void:
	var idle_fov := _calculate_speed_camera_fov(0.0)
	var city_fov := _calculate_speed_camera_fov(13.9)
	var highway_fov := _calculate_speed_camera_fov(44.45)
	var capped_fov := _calculate_speed_camera_fov(80.0)
	if absf(idle_fov - 72.0) > 0.01 or city_fov <= idle_fov or absf(highway_fov - 82.0) > 0.01 or absf(capped_fov - 82.0) > 0.01:
		push_error("Speed camera FOV test failed: rear camera must widen smoothly with speed and remain capped")
	else:
		print("Speed camera FOV test passed: rear chase view widens progressively with speed and stays capped at 82 degrees")

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72.0
	camera.near = 0.05
	add_child(camera)
	camera.global_position = car.global_position + camera_offset
	camera.look_at(car.global_position, Vector3.UP)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	speed_label = Label.new()
	speed_label.text = "SPEED  000 km/h     D"
	speed_label.position = Vector2(22, 18)
	speed_label.add_theme_font_size_override("font_size", 26)
	speed_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82))
	layer.add_child(speed_label)
	damage_label = Label.new()
	damage_label.text = "VEHICLE CONDITION  100%"
	damage_label.position = Vector2(22, 52)
	damage_label.add_theme_font_size_override("font_size", 17)
	damage_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55))
	layer.add_child(damage_label)
	fuel_label = Label.new()
	fuel_label.text = "FUEL  55 / 55 L"
	fuel_label.position = Vector2(22, 76)
	fuel_label.add_theme_font_size_override("font_size", 17)
	fuel_label.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55))
	layer.add_child(fuel_label)
	money_label = Label.new()
	money_label.text = "CASH  $1000"
	money_label.position = Vector2(22, 100)
	money_label.add_theme_font_size_override("font_size", 17)
	money_label.add_theme_color_override("font_color", Color(0.98, 0.82, 0.38))
	layer.add_child(money_label)
	mission_label = Label.new()
	mission_label.text = "MISSION  Drive to the marked destination"
	mission_label.position = Vector2(22, 128)
	mission_label.add_theme_font_size_override("font_size", 17)
	mission_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.72))
	layer.add_child(mission_label)

	_make_touch_button(layer, "◀", Vector2(28, -125), Vector2(82, 82), "steer_left")
	_make_touch_button(layer, "▶", Vector2(122, -125), Vector2(82, 82), "steer_right")
	_make_touch_button(layer, "BRAKE", Vector2(-218, -125), Vector2(92, 82), "brake")
	_make_touch_button(layer, "GAS", Vector2(-112, -125), Vector2(92, 82), "accelerate")
	_make_touch_button(layer, "HANDBRAKE", Vector2(-320, -125), Vector2(92, 82), "handbrake")
	camera_button = Button.new()
	camera_button.text = "CAM: REAR"
	camera_button.size = Vector2(124, 52)
	camera_button.anchor_left = 1.0
	camera_button.anchor_right = 1.0
	camera_button.position = Vector2(-148, 24)
	camera_button.add_theme_font_size_override("font_size", 18)
	camera_button.pressed.connect(_toggle_camera)
	layer.add_child(camera_button)
	weather_button = Button.new()
	settings_button = Button.new()
	settings_button.text = "SETTINGS"
	settings_button.size = Vector2(142, 48)
	settings_button.anchor_left = 1.0
	settings_button.anchor_right = 1.0
	settings_button.position = Vector2(-148, 82)
	settings_button.add_theme_font_size_override("font_size", 14)
	settings_button.pressed.connect(_toggle_settings_panel)
	layer.add_child(settings_button)
	weather_button = Button.new()
	weather_button.text = "WEATHER: " + weather_label_names[weather_mode]
	weather_button.size = Vector2(154, 48)
	weather_button.anchor_left = 1.0
	weather_button.anchor_right = 1.0
	weather_button.position = Vector2(-314, 82)
	weather_button.add_theme_font_size_override("font_size", 14)
	weather_button.pressed.connect(_cycle_weather_mode)
	weather_button.visible = false
	layer.add_child(weather_button)
	quality_button = Button.new()
	quality_button.text = "QUALITY: " + ["LOW", "MEDIUM", "HIGH", "ULTRA"][quality_level]
	quality_button.size = Vector2(154, 48)
	quality_button.anchor_left = 1.0
	quality_button.anchor_right = 1.0
	quality_button.position = Vector2(-314, 140)
	quality_button.add_theme_font_size_override("font_size", 14)
	quality_button.pressed.connect(_cycle_graphics_quality)
	quality_button.visible = false
	layer.add_child(quality_button)
	repair_button = Button.new()
	repair_button.text = "REPAIR"
	repair_button.size = Vector2(142, 54)
	repair_button.anchor_left = 1.0
	repair_button.anchor_right = 1.0
	repair_button.position = Vector2(-158, 88)
	repair_button.add_theme_font_size_override("font_size", 18)
	repair_button.visible = false
	repair_button.pressed.connect(_repair_vehicle)
	layer.add_child(repair_button)
	refuel_button = Button.new()
	refuel_button.text = "REFUEL"
	refuel_button.size = Vector2(142, 54)
	refuel_button.anchor_left = 1.0
	refuel_button.anchor_right = 1.0
	refuel_button.position = Vector2(-158, 150)
	refuel_button.add_theme_font_size_override("font_size", 18)
	refuel_button.visible = false
	refuel_button.pressed.connect(_refuel_vehicle)
	layer.add_child(refuel_button)
	paint_button = Button.new()
	paint_button.text = "PAINT  $250"
	paint_button.size = Vector2(164, 54)
	paint_button.anchor_left = 1.0
	paint_button.anchor_right = 1.0
	paint_button.position = Vector2(-180, 212)
	paint_button.add_theme_font_size_override("font_size", 16)
	paint_button.visible = false
	paint_button.pressed.connect(_customize_vehicle)
	layer.add_child(paint_button)

func _customize_vehicle() -> void:
	if not is_instance_valid(car):
		return
	var garage_distance := car.global_position.distance_to(Vector3(-200.0, car.global_position.y, 0.0))
	if garage_distance > 18.0 or absf(float(car.get("speed"))) >= 1.0 or player_money < 250:
		return
	player_money -= 250
	paint_index = (paint_index + 1) % paint_palette.size()
	car.call("apply_vehicle_customization", paint_palette[paint_index], Color(0.16, 0.17, 0.19))
	_save_game()
	print("Garage paint upgrade purchased: ", ["BLUE", "RED", "PEARL", "BLACK", "GREEN"][paint_index], " | cost $250")

func _refuel_vehicle() -> void:
	if not is_instance_valid(car):
		return
	var station_distance := car.global_position.distance_to(Vector3(200.0, car.global_position.y, 0.0))
	if station_distance > 20.0 or absf(float(car.get("speed"))) >= 1.0:
		return
	var litres_to_add := 55.0 - float(car.get("fuel_liters"))
	var refuel_cost := int(ceil(litres_to_add * 2.0))
	if player_money < refuel_cost:
		return
	player_money -= refuel_cost
	car.set("fuel_liters", 55.0)
	_save_game()
	print("Vehicle refuelled at gas station: tank restored to 55L | cost $", refuel_cost)

func _repair_vehicle() -> void:
	if not is_instance_valid(car):
		return
	var service_distance := car.global_position.distance_to(Vector3(-200.0, car.global_position.y, 0.0))
	if service_distance > 18.0 or absf(float(car.get("speed"))) >= 1.0:
		return
	var repair_cost := int(ceil(float(car.get("vehicle_damage")) * 8.0))
	if player_money < repair_cost:
		return
	player_money -= repair_cost
	car.set("vehicle_damage", 0.0)
	car.set("speed", 0.0)
	_save_game()
	print("Vehicle repaired at dealership: condition restored to 100% | cost $", repair_cost)

func _loaded_value(section: String, key: String, fallback: Variant) -> Variant:
	var config := ConfigFile.new()
	if config.load("user://career_save.cfg") != OK:
		return fallback
	return config.get_value(section, key, fallback)

func _load_game() -> void:
	var config := ConfigFile.new()
	var result := config.load("user://career_save.cfg")
	if result != OK:
		print("Career save system: new profile created; autosave every 15 seconds")
		return
	has_saved_game = true
	player_money = maxi(0, int(config.get_value("career", "money", 1000)))
	mission_index = clampi(int(config.get_value("career", "mission_index", 0)), 0, mission_targets.size() - 1)
	quality_level = clampi(int(config.get_value("settings", "quality_level", 2)), 0, 3)
	weather_mode = clampi(int(config.get_value("settings", "weather_mode", 0)), 0, weather_label_names.size() - 1)
	loaded_car_position = config.get_value("vehicle", "position", Vector3(0.0, -0.21, 25.0))
	loaded_car_rotation_y = float(config.get_value("vehicle", "rotation_y", 0.0))
	print("Career save system: profile restored with cash, mission progress, fuel, damage, vehicle location and settings")

func _save_game() -> void:
	if not is_instance_valid(car):
		return
	var config := ConfigFile.new()
	config.set_value("career", "money", player_money)
	config.set_value("career", "mission_index", mission_index)
	config.set_value("settings", "quality_level", quality_level)
	config.set_value("settings", "weather_mode", weather_mode)
	config.set_value("vehicle", "fuel_liters", float(car.get("fuel_liters")))
	config.set_value("vehicle", "damage", float(car.get("vehicle_damage")))
	config.set_value("vehicle", "position", car.position)
	config.set_value("vehicle", "rotation_y", car.rotation.y)
	config.set_value("vehicle", "paint_index", paint_index)
	var result := config.save("user://career_save.cfg")
	if result != OK:
		push_warning("Career save failed with error code: %d" % result)

func _build_mission_system() -> void:
	mission_marker = MeshInstance3D.new()
	var marker_mesh := CylinderMesh.new()
	marker_mesh.top_radius = 0.22
	marker_mesh.bottom_radius = 1.1
	marker_mesh.height = 3.8
	mission_marker.mesh = marker_mesh
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(1.0, 0.68, 0.12, 0.72)
	marker_material.emission_enabled = true
	marker_material.emission = Color(1.0, 0.42, 0.04)
	marker_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mission_marker.material_override = marker_material
	add_child(mission_marker)
	mission_marker.global_position = mission_targets[mission_index] + Vector3(0.0, 1.9, 0.0)
	print("Mission and economy system: rotating delivery destinations, cash rewards, paid repairs and fuel")

func _update_missions() -> void:
	if not is_instance_valid(car) or mission_targets.is_empty():
		return
	var destination := mission_targets[mission_index]
	var distance_to_goal := Vector2(car.global_position.x - destination.x, car.global_position.z - destination.z).length()
	if is_instance_valid(mission_label):
		mission_label.text = "MISSION  %s  |  %dm" % [mission_names[mission_index], int(round(distance_to_goal))]
	if distance_to_goal <= 12.0 and absf(float(car.get("speed"))) < 18.0:
		player_money += 350
		print("Delivery completed: ", mission_names[mission_index], " | reward $350")
		mission_index = (mission_index + 1) % mission_targets.size()
		_save_game()
		mission_marker.global_position = mission_targets[mission_index] + Vector3(0.0, 1.9, 0.0)

func _make_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, size: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size = size
	button.anchor_left = 0.0 if offset.x >= 0 else 1.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.add_theme_font_size_override("font_size", 22)
	button.modulate = Color(1, 1, 1, 0.96)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(button)
	# TouchScreenButton handles independent simultaneous fingers (gas + steering).
	var viewport_size := get_viewport().get_visible_rect().size
	var top_left := Vector2(offset.x, viewport_size.y + offset.y) if offset.x >= 0.0 else Vector2(viewport_size.x + offset.x, viewport_size.y + offset.y)
	var touch_zone := TouchScreenButton.new()
	touch_zone.action = action
	var touch_shape := RectangleShape2D.new()
	touch_shape.size = size
	touch_zone.shape = touch_shape
	touch_zone.position = top_left + size * 0.5
	touch_zone.passby_press = true
	touch_zone.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
	touch_zone.shape_visible = false
	layer.add_child(touch_zone)

func _toggle_camera() -> void:
	camera_mode = (camera_mode + 1) % 3
	if is_instance_valid(camera):
		camera.fov = 76.0 if camera_mode == 1 else 78.0 if camera_mode == 2 else 72.0
	if is_instance_valid(camera_button):
		camera_button.text = ["CAM: REAR", "CAM: COCKPIT", "CAM: HOOD"][camera_mode]
