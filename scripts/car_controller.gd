extends CharacterBody3D
class_name DrivingCar

@export var acceleration := 20.0
@export var braking := 32.0
@export var max_speed := 38.0
@export var reverse_speed := 9.0
@export var steering_speed := 1.55
@export var grip := 6.0

var speed := 0.0
var gas_pressed := false
var brake_pressed := false
var left_pressed := false
var right_pressed := false
var visual_root: Node3D
var wheel_nodes: Array[MeshInstance3D] = []
var front_wheels: Array[MeshInstance3D] = []
var visual_steer := 0.0

func _ready() -> void:
	_build_vehicle()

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

	if forward_input > 0.0:
		speed = move_toward(speed, max_speed * forward_input, acceleration * delta)
	elif forward_input < 0.0:
		if speed > 0.8:
			speed = move_toward(speed, 0.0, braking * delta)
		else:
			speed = move_toward(speed, -reverse_speed * abs(forward_input), acceleration * 0.55 * delta)
	else:
		speed = move_toward(speed, 0.0, 4.5 * delta)

	var steer_factor: float = clampf(abs(speed) / 8.0, 0.12, 1.0)
	if abs(speed) > 0.15:
		rotate_y(steer_input * steering_speed * steer_factor * delta * sign(speed))

	var forward := -global_transform.basis.z
	var traction: float = grip * delta * clampf(abs(speed) / 7.0, 0.25, 1.5)
	velocity.x = move_toward(velocity.x, forward.x * speed, traction)
	velocity.z = move_toward(velocity.z, forward.z * speed, traction)
	velocity.y -= 22.0 * delta
	move_and_slide()
	if is_on_floor():
		velocity.y = 0.0
	visual_steer = move_toward(visual_steer, steer_input, delta * 5.0)
	visual_root.rotation.z = lerp(visual_root.rotation.z, -visual_steer * 0.055, 1.0 - exp(-5.0 * delta))
	for wheel in wheel_nodes:
		wheel.rotate_x(-speed * delta / 0.38)
	for wheel in front_wheels:
		wheel.rotation.y = -visual_steer * 0.32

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

func set_control(action: String, pressed: bool) -> void:
	match action:
		"accelerate": gas_pressed = pressed
		"brake": brake_pressed = pressed
		"steer_left": left_pressed = pressed
		"steer_right": right_pressed = pressed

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
