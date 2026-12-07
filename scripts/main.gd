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
var city_model_count := 0
var city_model_scenes: Dictionary = {}
var asphalt_material: StandardMaterial3D

func _exit_tree() -> void:
	# City GLBs are loaded without the global resource cache; release our scene refs on exit.
	city_model_scenes.clear()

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
			# Driver eye point sits behind the steering wheel and above the dashboard.
			var cockpit_eye := car.global_transform * Vector3(0.34, 1.58, 0.48)
			camera.global_position = camera.global_position.lerp(cockpit_eye, 1.0 - exp(-14.0 * delta))
			var cockpit_look := car.global_transform * Vector3(0.12, 1.38, -28.0)
			camera.look_at(cockpit_look, Vector3.UP)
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
	sun.shadow_enabled = true
	add_child(sun)

	asphalt_material = _create_asphalt_material()
	# Neutral urban sub-base: avoid the oversized bright-green test-field look.
	_make_box(Vector3(0, -0.35, 0), Vector3(520, 0.5, 520), Color(0.22, 0.235, 0.24), true)
	_make_box(Vector3(0, -0.02, 0), Vector3(12, 0.12, 500), Color(0.12, 0.13, 0.15), false, asphalt_material)
	for side in [-1, 1]:
		_make_box(Vector3(side * 6.35, 0.03, 0), Vector3(0.22, 0.08, 500), Color(0.92, 0.9, 0.75), false)
	for z in range(-245, 250, 10):
		_make_box(Vector3(0, 0.045, z), Vector3(0.16, 0.025, 4.0), Color(0.95, 0.88, 0.55), false)
	_build_street_props()
	_build_city_details()
	_build_city_grid()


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

func _build_city_grid() -> void:
	# A connected street grid replaces the original single straight test road.
	var crosswalks: Array[Transform3D] = []
	var lane_marks: Array[Transform3D] = []
	for road_z in [-160, -80, 0, 80, 160]:
		_make_box(Vector3(0, 0.012, float(road_z)), Vector3(500, 0.14, 10.5), Color(0.105, 0.112, 0.125), false, asphalt_material)
		_make_box(Vector3(0, 0.105, float(road_z) - 6.7), Vector3(500, 0.22, 2.6), Color(0.38, 0.39, 0.38), false)
		_make_box(Vector3(0, 0.105, float(road_z) + 6.7), Vector3(500, 0.22, 2.6), Color(0.38, 0.39, 0.38), false)
		for x in range(-240, 245, 12):
			lane_marks.append(Transform3D(Basis(), Vector3(float(x), 0.095, float(road_z))))
		for stripe in range(10):
			crosswalks.append(Transform3D(Basis(), Vector3(-5.2 + float(stripe) * 1.15, 0.11, float(road_z) + 7.8)))
	for road_x in [-160, -80, 80, 160]:
		_make_box(Vector3(float(road_x), 0.014, 0), Vector3(10.5, 0.14, 500), Color(0.105, 0.112, 0.125), false, asphalt_material)
		_make_box(Vector3(float(road_x) - 6.7, 0.105, 0), Vector3(2.6, 0.22, 500), Color(0.38, 0.39, 0.38), false)
		_make_box(Vector3(float(road_x) + 6.7, 0.105, 0), Vector3(2.6, 0.22, 500), Color(0.38, 0.39, 0.38), false)
		for z in range(-240, 245, 12):
			lane_marks.append(Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(float(road_x), 0.095, float(z))))
	_add_box_multimesh("Grid_Road_Dashes", Vector3(3.8, 0.025, 0.16), Color(0.9, 0.84, 0.62), lane_marks)
	_add_box_multimesh("Grid_Crosswalk_Stripes", Vector3(0.62, 0.028, 3.4), Color(0.88, 0.88, 0.84), crosswalks)

	_build_urban_lots()
	_build_real_city_assets()

func _build_urban_lots() -> void:
	# Paved city blocks sit between the connected roads; the old grass plane is only a hidden base now.
	var paving_colors: Array[Color] = [
		Color(0.34, 0.35, 0.35),
		Color(0.31, 0.325, 0.33),
		Color(0.37, 0.37, 0.36),
		Color(0.29, 0.305, 0.31)
	]
	var parking_marks: Array[Transform3D] = []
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
			# Mark a small parking court in alternating blocks, rather than filling every plot with props.
			if lot_index % 3 == 0:
				for bay in range(5):
					var bay_x := float(block_x) - 20.0 + float(bay) * 10.0
					parking_marks.append(Transform3D(Basis(), Vector3(bay_x, 0.055, float(block_z) + 25.0)))
					parking_marks.append(Transform3D(Basis(), Vector3(bay_x, 0.055, float(block_z) + 14.0)))
			lot_index += 1
	_add_box_multimesh("Urban_Lot_Curb_Details", Vector3(0.16, 0.035, 63.0), Color(0.53, 0.54, 0.53), curb_marks)
	_add_box_multimesh("Urban_Parking_Bay_Marks", Vector3(0.12, 0.025, 10.0), Color(0.78, 0.79, 0.76), parking_marks)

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
			_spawn_city_model(model_paths[first_index], Vector3(float(block_x) - 16.0, 0.0, float(block_z)), model_scales[first_index], float((block_index % 4) * 0.5))
			_spawn_city_model(model_paths[second_index], Vector3(float(block_x) + 16.0, 0.0, float(block_z) + 14.0), model_scales[second_index], float(((block_index + 2) % 4) * 0.5))
			block_index += 1

	# A small downtown cluster gives the center skyline a distinct silhouette.
	for tower_position in [Vector3(-34.0, 0.0, -34.0), Vector3(34.0, 0.0, -34.0), Vector3(-34.0, 0.0, 34.0), Vector3(34.0, 0.0, 34.0)]:
		_spawn_city_model("res://assets/city/glass_skyscraper_tower.glb", tower_position, 18.0, 0.0)
	_spawn_city_model("res://assets/city/modern_gas_station.glb", Vector3(200.0, 0.0, 0.0), 10.0, 0.0)
	_spawn_city_model("res://assets/city/car_dealership_showroom.glb", Vector3(-200.0, 0.0, 0.0), 10.0, PI)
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
	add_child(model_instance)
	city_model_count += 1

func _disable_city_collisions(root: Node) -> void:
	for child in root.get_children():
		if child is CollisionObject3D:
			var collision_object := child as CollisionObject3D
			collision_object.collision_layer = 0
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
		# Traffic remains visible and can be sensed, but never forms an invisible road-blocking wall.
		var traffic_body := Area3D.new()
		traffic_body.collision_layer = 2
		traffic_body.collision_mask = 1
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

func _create_asphalt_material() -> StandardMaterial3D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.045
	noise.fractal_octaves = 3
	var noise_texture := NoiseTexture2D.new()
	noise_texture.width = 512
	noise_texture.height = 512
	noise_texture.seamless = true
	noise_texture.noise = noise
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.82, 0.82, 0.82)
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
		material.normal_scale = 0.42
	if ResourceLoader.exists(roughness_path):
		material.roughness_texture = load(roughness_path) as Texture2D
	material.uv1_triplanar = true
	material.uv1_world_triplanar = true
	material.uv1_scale = Vector3(0.333, 0.333, 0.333)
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
