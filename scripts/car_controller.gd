extends CharacterBody3D
class_name DrivingCar

@export var acceleration := 22.0
@export var braking := 34.0
@export var max_speed := 34.0
@export var reverse_speed := 10.0
@export var steering_speed := 1.65
@export var grip := 5.5

var throttle := 0.0
var steer := 0.0
var speed := 0.0
var visual_root: Node3D

func _ready() -> void:
	_build_vehicle()

func _physics_process(delta: float) -> void:
	var forward_input := Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
	var steer_input := Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right")
	if abs(throttle) > 0.01:
		forward_input = throttle
	if abs(steer) > 0.01:
		steer_input = steer

	if forward_input > 0.0:
		speed = move_toward(speed, max_speed * forward_input, acceleration * delta)
	elif forward_input < 0.0:
		if speed > 1.0:
			speed = move_toward(speed, 0.0, braking * delta)
		else:
			speed = move_toward(speed, -reverse_speed * abs(forward_input), acceleration * 0.65 * delta)
	else:
		speed = move_toward(speed, 0.0, 5.0 * delta)

	var steer_factor := clamp(abs(speed) / 7.0, 0.18, 1.0)
	rotate_y(steer_input * steering_speed * steer_factor * delta * sign(speed if abs(speed) > 0.2 else 1.0))

	var forward := -global_transform.basis.z
	velocity.x = move_toward(velocity.x, forward.x * speed, grip * delta * max(abs(speed) / 8.0, 0.4))
	velocity.z = move_toward(velocity.z, forward.z * speed, grip * delta * max(abs(speed) / 8.0, 0.4))
	velocity.y -= 22.0 * delta
	move_and_slide()
	if is_on_floor():
		velocity.y = 0.0

func _build_vehicle() -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.85, 1.0, 4.0)
	collider.shape = shape
	collider.position.y = 0.75
	add_child(collider)

	visual_root = Node3D.new()
	add_child(visual_root)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.9, 0.65, 4.0)
	body.mesh = body_mesh
	body.position.y = 0.85
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.08, 0.28, 0.78)
	paint.metallic = 0.55
	paint.roughness = 0.28
	body.material_override = paint
	visual_root.add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.72, 1.8)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.48, 0.25)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.055, 0.12, 0.17, 0.82)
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
			rubber.albedo_color = Color(0.025, 0.025, 0.03)
			wheel.material_override = rubber
			visual_root.add_child(wheel)

func set_control(action: String, pressed: bool) -> void:
	match action:
		"accelerate": throttle = 1.0 if pressed else 0.0
		"brake": throttle = -1.0 if pressed else 0.0
		"steer_left": steer = 1.0 if pressed else 0.0
		"steer_right": steer = -1.0 if pressed else 0.0
