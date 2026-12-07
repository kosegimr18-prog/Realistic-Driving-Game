extends Node3D

const CAR_SCRIPT = preload("res://scripts/car_controller.gd")
var car: CharacterBody3D
var camera: Camera3D
var camera_offset := Vector3(0, 5.2, 10.5)
var speed_label: Label

func _ready() -> void:
	_setup_input()
	_build_environment()
	_build_car()
	_build_camera()
	_build_hud()

func _process(delta: float) -> void:
	if is_instance_valid(car) and is_instance_valid(camera):
		var target := car.global_position + car.global_transform.basis * camera_offset
		var follow_speed: float = 4.0 + minf(abs(float(car.get("speed"))) * 0.035, 1.5)
		camera.global_position = camera.global_position.lerp(target, 1.0 - exp(-follow_speed * delta))
		if is_instance_valid(speed_label):
			var kmh := int(abs(float(car.get("speed"))) * 3.6)
			speed_label.text = "SPEED  %03d km/h     %s" % [kmh, "R" if float(car.get("speed")) < -0.2 else "D"]
		camera.look_at(car.global_position + Vector3(0, 1.0, 0), Vector3.UP)

func _setup_input() -> void:
	_add_key("accelerate", KEY_W)
	_add_key("accelerate", KEY_UP)
	_add_key("brake", KEY_S)
	_add_key("brake", KEY_DOWN)
	_add_key("steer_left", KEY_A)
	_add_key("steer_left", KEY_LEFT)
	_add_key("steer_right", KEY_D)
	_add_key("steer_right", KEY_RIGHT)

func _add_key(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action, event)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	add_child(sun)

	_make_box(Vector3(0, -0.35, 0), Vector3(200, 0.5, 200), Color(0.18, 0.38, 0.19), true)
	_make_box(Vector3(0, -0.02, 0), Vector3(12, 0.12, 180), Color(0.12, 0.13, 0.15), true)
	for side in [-1, 1]:
		_make_box(Vector3(side * 6.35, 0.03, 0), Vector3(0.22, 0.08, 180), Color(0.92, 0.9, 0.75), false)
	for z in range(-85, 90, 10):
		_make_box(Vector3(0, 0.045, z), Vector3(0.16, 0.025, 4.0), Color(0.95, 0.88, 0.55), false)
	_build_street_props()
	for i in range(18):
		var z := -82.0 + float(i) * 9.5
		for side in [-1, 1]:
			var height := 5.0 + float((i * 7 + side * 3) % 8)
			var width := 5.0 + float((i * 3) % 4)
			var building_color := Color(0.34 + float(i % 4) * 0.07, 0.36, 0.4 + float(i % 3) * 0.06)
			_make_box(Vector3(side * (12.0 + width * 0.5), height * 0.5, z), Vector3(width, height, 6.5), building_color, true)

func _build_street_props() -> void:
	for i in range(16):
		var z := -78.0 + float(i) * 10.0
		for side in [-1, 1]:
			var x := float(side) * 8.2
			_make_box(Vector3(x, 2.2, z), Vector3(0.12, 4.4, 0.12), Color(0.2, 0.21, 0.22), false)
			_make_box(Vector3(x - float(side) * 0.55, 4.35, z), Vector3(1.2, 0.12, 0.12), Color(0.2, 0.21, 0.22), false)
			_make_box(Vector3(x - float(side) * 1.05, 4.2, z), Vector3(0.5, 0.16, 0.28), Color(0.95, 0.83, 0.55), false)
	for i in range(12):
		var z := -72.0 + float(i) * 13.0
		for side in [-1, 1]:
			var trunk := MeshInstance3D.new()
			var trunk_mesh := CylinderMesh.new()
			trunk_mesh.top_radius = 0.18
			trunk_mesh.bottom_radius = 0.25
			trunk_mesh.height = 2.2
			trunk.mesh = trunk_mesh
			trunk.position = Vector3(float(side) * 10.5, 1.1, z)
			var bark := StandardMaterial3D.new()
			bark.albedo_color = Color(0.28, 0.16, 0.09)
			trunk.material_override = bark
			add_child(trunk)
			var crown := MeshInstance3D.new()
			var crown_mesh := SphereMesh.new()
			crown_mesh.radius = 1.15
			crown_mesh.height = 2.3
			crown.mesh = crown_mesh
			crown.position = Vector3(float(side) * 10.5, 2.7, z)
			var leaves := StandardMaterial3D.new()
			leaves.albedo_color = Color(0.12, 0.32 + float(i % 3) * 0.035, 0.14)
			crown.material_override = leaves
			add_child(crown)

func _make_box(pos: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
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

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72.0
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

	_make_touch_button(layer, "◀", Vector2(28, -125), Vector2(82, 82), "steer_left")
	_make_touch_button(layer, "▶", Vector2(122, -125), Vector2(82, 82), "steer_right")
	_make_touch_button(layer, "BRAKE", Vector2(-218, -125), Vector2(92, 82), "brake")
	_make_touch_button(layer, "GAS", Vector2(-112, -125), Vector2(92, 82), "accelerate")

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
	button.modulate = Color(1, 1, 1, 0.88)
	button.button_down.connect(func(): car.call("set_control", action, true))
	button.button_up.connect(func(): car.call("set_control", action, false))
	layer.add_child(button)
