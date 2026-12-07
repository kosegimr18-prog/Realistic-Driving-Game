extends Node3D

const CAR_SCRIPT = preload("res://scripts/car_controller.gd")
var car: CharacterBody3D
var camera: Camera3D
var camera_offset := Vector3(0, 5.2, 10.5)
var camera_mode := 0
var camera_button: Button
var speed_label: Label
var traffic_cars: Array[Node3D] = []
var traffic_speeds: Array[float] = []

func _ready() -> void:
	randomize()
	_setup_input()
	_build_environment()
	_build_traffic()
	_build_car()
	_build_camera()
	_build_hud()

func _process(delta: float) -> void:
	_update_traffic(delta)
	if is_instance_valid(car) and is_instance_valid(camera):
		if camera_mode == 1:
			var cockpit_target := car.global_transform * Vector3(0.0, 1.28, 0.18)
			camera.global_position = camera.global_position.lerp(cockpit_target, 1.0 - exp(-12.0 * delta))
			var look_target := car.global_position + car.global_transform.basis * Vector3(0.0, 1.18, -32.0)
			camera.look_at(look_target, Vector3.UP)
		elif camera_mode == 2:
			var hood_target := car.global_transform * Vector3(0.0, 1.72, -1.48)
			camera.global_position = camera.global_position.lerp(hood_target, 1.0 - exp(-12.0 * delta))
			var hood_look := car.global_position + car.global_transform.basis * Vector3(0.0, 1.2, -24.0)
			camera.look_at(hood_look, Vector3.UP)
		else:
			var target := car.global_position + car.global_transform.basis * camera_offset
			var follow_speed: float = 4.0 + minf(abs(float(car.get("speed"))) * 0.035, 1.5)
			camera.global_position = camera.global_position.lerp(target, 1.0 - exp(-follow_speed * delta))
			camera.look_at(car.global_position + Vector3(0, 1.0, 0), Vector3.UP)
		if is_instance_valid(speed_label):
			var kmh := int(abs(float(car.get("speed"))) * 3.6)
			speed_label.text = "SPEED  %03d km/h     %s" % [kmh, "R" if float(car.get("speed")) < -0.2 else "D"]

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

	_make_box(Vector3(0, -0.35, 0), Vector3(520, 0.5, 520), Color(0.18, 0.38, 0.19), true)
	_make_box(Vector3(0, -0.02, 0), Vector3(12, 0.12, 500), Color(0.12, 0.13, 0.15), true)
	for side in [-1, 1]:
		_make_box(Vector3(side * 6.35, 0.03, 0), Vector3(0.22, 0.08, 500), Color(0.92, 0.9, 0.75), false)
	for z in range(-245, 250, 10):
		_make_box(Vector3(0, 0.045, z), Vector3(0.16, 0.025, 4.0), Color(0.95, 0.88, 0.55), false)
	_build_street_props()
	_build_city_details()
	_build_city_grid()


func _build_city_grid() -> void:
	# A connected street grid replaces the original single straight test road.
	var crosswalks: Array[Transform3D] = []
	var lane_marks: Array[Transform3D] = []
	for road_z in [-160, -80, 0, 80, 160]:
		_make_box(Vector3(0, 0.012, float(road_z)), Vector3(500, 0.14, 10.5), Color(0.105, 0.112, 0.125), false)
		_make_box(Vector3(0, 0.105, float(road_z) - 6.7), Vector3(500, 0.22, 2.6), Color(0.38, 0.39, 0.38), false)
		_make_box(Vector3(0, 0.105, float(road_z) + 6.7), Vector3(500, 0.22, 2.6), Color(0.38, 0.39, 0.38), false)
		for x in range(-240, 245, 12):
			lane_marks.append(Transform3D(Basis(), Vector3(float(x), 0.095, float(road_z))))
		for stripe in range(10):
			crosswalks.append(Transform3D(Basis(), Vector3(-5.2 + float(stripe) * 1.15, 0.11, float(road_z) + 7.8)))
	for road_x in [-160, -80, 80, 160]:
		_make_box(Vector3(float(road_x), 0.014, 0), Vector3(10.5, 0.14, 500), Color(0.105, 0.112, 0.125), false)
		_make_box(Vector3(float(road_x) - 6.7, 0.105, 0), Vector3(2.6, 0.22, 500), Color(0.38, 0.39, 0.38), false)
		_make_box(Vector3(float(road_x) + 6.7, 0.105, 0), Vector3(2.6, 0.22, 500), Color(0.38, 0.39, 0.38), false)
		for z in range(-240, 245, 12):
			lane_marks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(float(road_x), 0.095, float(z))))
	_add_box_multimesh("Grid_Road_Dashes", Vector3(3.8, 0.025, 0.16), Color(0.9, 0.84, 0.62), lane_marks)
	_add_box_multimesh("Grid_Crosswalk_Stripes", Vector3(0.62, 0.028, 3.4), Color(0.88, 0.88, 0.84), crosswalks)

	var front_windows: Array[Transform3D] = []
	var side_windows: Array[Transform3D] = []
	var building_index := 0
	for block_x in [-120, -40, 40, 120]:
		for block_z in [-120, -40, 40, 120]:
			for slot in range(2):
				building_index += 1
				var width := 13.0 + float((building_index * 7) % 8)
				var depth := 14.0 + float((building_index * 5) % 9)
				var floors := 2 + (building_index * 3) % 8
				var height := 3.2 * float(floors) + 1.0
				var offset_x := -17.0 if slot == 0 else 17.0
				var offset_z := 0.0 if slot == 0 else 13.0
				var center := Vector3(float(block_x) + offset_x, 0.0, float(block_z) + offset_z)
				var hue := float((building_index * 13) % 19) / 100.0
				var facade := Color(0.34 + hue, 0.35 + hue * 0.6, 0.39 + hue * 0.4)
				_make_box(center + Vector3(0, height * 0.5, 0), Vector3(width, height, depth), facade, true)
				_make_box(center + Vector3(0, 0.32, 0), Vector3(width + 0.5, 0.64, depth + 0.5), Color(0.22, 0.23, 0.24), false)
				_make_box(center + Vector3(0, height + 0.22, 0), Vector3(width + 0.65, 0.38, depth + 0.65), Color(0.22, 0.24, 0.26), false)
				# Set-back rooftop penthouse and corner piers break up the plain block silhouettes.
				if floors >= 5:
					_make_box(center + Vector3(0, height + 1.05, 0), Vector3(width * 0.52, 1.65, depth * 0.55), Color(0.25, 0.27, 0.3), false)
				for floor_index in range(1, floors):
					var window_y := float(floor_index) * 3.2
					for bay in range(2):
						var window_x := center.x + (-width * 0.27 if bay == 0 else width * 0.27)
						front_windows.append(Transform3D(Basis(), Vector3(window_x, window_y, center.z - depth * 0.505)))
						front_windows.append(Transform3D(Basis(), Vector3(window_x, window_y, center.z + depth * 0.505)))
						var window_z := center.z + (-depth * 0.25 if bay == 0 else depth * 0.25)
						side_windows.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(center.x - width * 0.505, window_y, window_z)))
						side_windows.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(center.x + width * 0.505, window_y, window_z)))
	_add_box_multimesh("Grid_Front_Facade_Windows", Vector3(2.1, 1.45, 0.09), Color(0.12, 0.22, 0.29), front_windows)
	_add_box_multimesh("Grid_Side_Facade_Windows", Vector3(0.09, 1.45, 2.1), Color(0.12, 0.22, 0.29), side_windows)

func _build_city_details() -> void:
	# Repeated city details use MultiMesh to keep draw calls low on Android.
	for side in [-1, 1]:
		_make_box(Vector3(float(side) * 7.35, 0.12, 0), Vector3(1.45, 0.24, 500), Color(0.34, 0.35, 0.36), true)
		_make_box(Vector3(float(side) * 6.55, 0.11, 0), Vector3(0.18, 0.22, 500), Color(0.62, 0.63, 0.61), true)

	var joint_transforms: Array[Transform3D] = []
	for z in range(-245, 250, 5):
		for side in [-1, 1]:
			joint_transforms.append(Transform3D(Basis(), Vector3(float(side) * 7.35, 0.245, float(z))))
	_add_box_multimesh("Sidewalk_Joints", Vector3(1.38, 0.018, 0.045), Color(0.24, 0.25, 0.26), joint_transforms)

	var crossing_transforms: Array[Transform3D] = []
	var stopline_transforms: Array[Transform3D] = []
	for crossing_z in [-190, -110, -30, 50, 130, 210]:
		for stripe in range(12):
			var stripe_x := -5.35 + float(stripe) * 0.97
			crossing_transforms.append(Transform3D(Basis(), Vector3(stripe_x, 0.075, float(crossing_z))))
		stopline_transforms.append(Transform3D(Basis(), Vector3(0, 0.078, float(crossing_z) - 3.0)))
	_add_box_multimesh("Zebra_Crossings", Vector3(0.56, 0.025, 3.8), Color(0.84, 0.85, 0.82), crossing_transforms)
	_add_box_multimesh("Crossing_Stop_Lines", Vector3(11.2, 0.025, 0.16), Color(0.92, 0.88, 0.7), stopline_transforms)

	var cool_windows: Array[Transform3D] = []
	var warm_windows: Array[Transform3D] = []
	var shopfronts: Array[Transform3D] = []
	var shop_signs: Array[Transform3D] = []
	for i in range(52):
		var z := -245.0 + float(i) * 9.5
		for side in [-1, 1]:
			var height := 5.0 + float((i * 7 + side * 3) % 8)
			for floor_index in range(1, 5):
				var window_y := 1.25 + float(floor_index) * 2.0
				if window_y < height - 0.35:
					for bay in [-1, 0, 1]:
						var window_z := z + float(bay) * 1.75
						var window_transform := Transform3D(Basis(), Vector3(float(side) * 12.07, window_y, window_z))
						if i % 4 == 0:
							warm_windows.append(window_transform)
						else:
							cool_windows.append(window_transform)
			shopfronts.append(Transform3D(Basis(), Vector3(float(side) * 12.075, 1.05, z)))
			shop_signs.append(Transform3D(Basis(), Vector3(float(side) * 12.04, 2.02, z)))

	_add_box_multimesh("Cool_Facade_Windows", Vector3(0.045, 0.92, 1.12), Color(0.24, 0.39, 0.48), cool_windows)
	_add_box_multimesh("Warm_Facade_Windows", Vector3(0.045, 0.92, 1.12), Color(0.78, 0.66, 0.39), warm_windows)
	_add_box_multimesh("Shopfront_Glass", Vector3(0.05, 1.75, 2.7), Color(0.055, 0.085, 0.095), shopfronts)
	_add_box_multimesh("Shop_Sign_Bands", Vector3(0.07, 0.12, 2.85), Color(0.76, 0.56, 0.24), shop_signs)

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

func _build_traffic() -> void:
	var paint_colors: Array[Color] = [
		Color(0.72, 0.12, 0.08), Color(0.82, 0.82, 0.78),
		Color(0.12, 0.22, 0.28), Color(0.72, 0.58, 0.18),
		Color(0.16, 0.38, 0.22), Color(0.24, 0.24, 0.28)
	]
	for i in range(6):
		var vehicle := Node3D.new()
		vehicle.name = "TrafficVehicle_%02d" % i
		var body := MeshInstance3D.new()
		var body_mesh := BoxMesh.new()
		body_mesh.size = Vector3(1.8, 0.68, 3.8)
		body.mesh = body_mesh
		body.position.y = 0.72
		var paint := StandardMaterial3D.new()
		paint.albedo_color = paint_colors[i]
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
		var front_z: float = 1.92 if i % 2 == 0 else -1.92
		for x in [-0.58, 0.58]:
			var lamp := MeshInstance3D.new()
			var lamp_mesh := BoxMesh.new()
			lamp_mesh.size = Vector3(0.25, 0.13, 0.06)
			lamp.mesh = lamp_mesh
			lamp.position = Vector3(x, 0.82, front_z)
			lamp.material_override = headlights
			vehicle.add_child(lamp)
		var traffic_body := StaticBody3D.new()
		var traffic_collision := CollisionShape3D.new()
		var traffic_shape := BoxShape3D.new()
		traffic_shape.size = Vector3(1.85, 1.0, 4.0)
		traffic_collision.shape = traffic_shape
		traffic_collision.position.y = 0.72
		traffic_body.add_child(traffic_collision)
		vehicle.add_child(traffic_body)
		var oncoming: bool = i % 2 == 0
		vehicle.position = Vector3(-3.0 if oncoming else 3.0, 0.0, -55.0 - float(i) * 48.0)
		vehicle.rotation.y = PI if oncoming else 0.0
		add_child(vehicle)
		traffic_cars.append(vehicle)
		var traffic_speed: float = 8.0 + float(i % 3) * 2.2
		traffic_speeds.append(traffic_speed if oncoming else -traffic_speed * 0.72)

func _update_traffic(delta: float) -> void:
	if not is_instance_valid(car):
		return
	for i in range(traffic_cars.size()):
		var vehicle := traffic_cars[i]
		vehicle.position.z += traffic_speeds[i] * delta
		if traffic_speeds[i] > 0.0 and vehicle.position.z > car.global_position.z + 40.0:
			vehicle.position.z = car.global_position.z - randf_range(180.0, 300.0)
		elif traffic_speeds[i] < 0.0 and vehicle.position.z < car.global_position.z - 300.0:
			vehicle.position.z = car.global_position.z + randf_range(55.0, 150.0)

func _build_street_props() -> void:
	for i in range(48):
		var z := -235.0 + float(i) * 10.0
		for side in [-1, 1]:
			var x := float(side) * 8.2
			_make_box(Vector3(x, 2.2, z), Vector3(0.12, 4.4, 0.12), Color(0.2, 0.21, 0.22), false)
			_make_box(Vector3(x - float(side) * 0.55, 4.35, z), Vector3(1.2, 0.12, 0.12), Color(0.2, 0.21, 0.22), false)
			_make_box(Vector3(x - float(side) * 1.05, 4.2, z), Vector3(0.5, 0.16, 0.28), Color(0.95, 0.83, 0.55), false)
	for i in range(40):
		var z := -235.0 + float(i) * 12.0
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
	button.button_down.connect(func(): car.call("set_control", action, true))
	button.button_up.connect(func(): car.call("set_control", action, false))
	layer.add_child(button)

func _toggle_camera() -> void:
	camera_mode = (camera_mode + 1) % 3
	if is_instance_valid(camera):
		camera.fov = 88.0 if camera_mode == 1 else 78.0 if camera_mode == 2 else 72.0
	if is_instance_valid(camera_button):
		camera_button.text = ["CAM: REAR", "CAM: COCKPIT", "CAM: HOOD"][camera_mode]
