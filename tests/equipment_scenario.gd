extends SceneTree
## Run with godot --headless --script res://tests/equipment_scenario.gd
## Add -- --capture to a graphical run to save pose checks in user://.

const PlayerScene := preload("res://scenes/player/player.tscn")
const RigScene := preload("res://scenes/player/equipment.tscn")
var player: CharacterBody3D
var gear: Node3D
var shots := false
var errors: Array[String] = []
var sounds := 0
var stage: Node3D

func _initialize() -> void:
	call_deferred(&"_start")

func _expect(result: bool, label: String) -> void:
	if not result:
		errors.append(label)
	print("    ", "PASS " if result else "FAIL ", label)

func _step(frames: int) -> void:
	for i in frames:
		await physics_frame

func _shot(label: String) -> void:
	if not shots:
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := "user://gear_%s.png" % label
	_expect(image.save_png(path) == OK, path)

func _box(label: String, size: Vector3, pos: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	wall.name = label
	wall.position = pos
	var collider := CollisionShape3D.new()
	var hull := BoxShape3D.new()
	hull.size = size
	collider.shape = hull
	wall.add_child(collider)
	var mesh := MeshInstance3D.new()
	var cube := BoxMesh.new()
	cube.size = size
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(0.481, 0.468, 0.416)
	cube.material = finish
	mesh.mesh = cube
	wall.add_child(mesh)
	stage.add_child(wall)
	return wall

func _setup() -> void:
	stage = Node3D.new()
	stage.name = "InstrumentTest"
	root.add_child(stage)
	_box("Bench", Vector3(30,0.2,30), Vector3(0,-0.1,0))
	_box("Divider", Vector3(1.1,2.8,0.11), Vector3(2.0,1.4,-0.63))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.485,0.578,0.647)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.78,0.84,0.94)
	env.environment.ambient_light_energy = 0.78
	env.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	stage.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-48.0,29.0,0.0)
	key.light_energy = 2.0
	stage.add_child(key)
	player = PlayerScene.instantiate()
	stage.add_child(player)
	gear = RigScene.instantiate()
	player.equipment_anchor.add_child(gear)
	gear.sound_requested.connect(func(cue: String, _at: Vector3, _gain: float) -> void:
		if cue == "gear":
			sounds += 1)
	player.configure({"camera_shake":0.0, "fov":108.0})
	player.teleport_to(Vector3.ZERO, Vector3(0,1.475,-4))
	player.set_active(true)

func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _step(2)
	Input.action_release(action)

func _start() -> void:
	shots = "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
	if shots:
		print("Equipment test captures ",OS.get_user_data_dir())
	_setup()
	await _step(3)
	_expect(gear.aim_allowed(), "Ready stance")
	_expect(is_equal_approx(gear._sky_fill, 1.0), "Open sky")
	var canopy := _box("Canopy", Vector3(14,.2,14), Vector3(0,3,0))
	await _step(10)
	_expect(gear._sky_fill > 0.0 and gear._sky_fill < 1.0, "Smooth entry under canopy")
	await _step(36)
	_expect(gear._sky_fill < .01, "Covered equipment")
	canopy.queue_free()
	await _step(46)
	_expect(gear._sky_fill > .99, "Return to open sky")
	_expect(gear.hands.get_child_count() == 5, "Both arms, two instruments and sight")
	var valid := true
	var cloth := {}
	for mesh: MeshInstance3D in gear.hands.get_children():
		valid = valid and mesh.layers == 2 and mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for surface in mesh.mesh.get_surface_count():
			var override: Material = mesh.get_surface_override_material(surface)
			valid = valid and override != null
			if override is ShaderMaterial and override.get_shader_parameter("woven"):
				var source: Material = mesh.mesh.surface_get_material(surface)
				cloth[source.resource_name.trim_prefix("Echo_")] = true
	_expect(cloth.has_all(["Sleeve", "Seam", "Glove", "Pipe"]) and cloth.size() == 4, "Cloth finish only on woven surfaces")
	_expect(valid, "Surface overrides, reflection mask and shadows")
	var base: Transform3D = gear.hands.transform
	await _shot("01_idle")
	Input.action_press(&"move_forward")
	await _step(24)
	_expect(player.horizontal_speed > 1.0, "Walking")
	Input.action_press(&"sprint")
	await _step(20)
	_expect(gear.hands.position.y < base.origin.y - 0.02, "Sprint carry")
	await _shot("02_sprint")
	Input.action_release(&"sprint")
	Input.action_release(&"move_forward")
	await _step(24)
	Input.action_press(&"aim")
	await _step(27)
	_expect(player.aim > 0.99 and absf(gear.hands.position.y) < 0.002, "Sight alignment")
	await _shot("03_aim")
	Input.action_release(&"aim")
	await _tap(&"inspect")
	await _step(47)
	_expect(not gear.aim_allowed() and gear.hands.rotation.y > 0.7, "Inspect housing")
	await _shot("04_inspect")
	await _step(110)
	_expect(gear.aim_allowed(), "Return from inspection")
	await _tap(&"switch_gear")
	await _step(50)
	_expect(gear.reader_equipped and gear.aim_allowed(), "Reader switch")
	await _shot("05_reader")
	Input.action_press(&"aim")
	await _step(24)
	await _shot("06_readout")
	Input.action_release(&"aim")
	await _tap(&"lower_gear")
	await _step(26)
	_expect(gear.lowered and not gear.aim_allowed() and not gear.hands.visible, "Lower")
	await _tap(&"lower_gear")
	await _step(26)
	_expect(not gear.lowered and gear.aim_allowed() and gear.hands.visible, "Raise")
	gear.reset_gear()
	player.teleport_to(Vector3(2,0,0),Vector3(2,1.475,-1.3))
	await _step(5)
	_expect(gear.wall_response > 0.6 and not gear.aim_allowed(), "Wall guard")
	await _shot("07_wall")
	player.teleport_to(Vector3.ZERO,Vector3(0,1.475,-4))
	await _step(31)
	_expect(gear.aim_allowed(), "Release wall guard")
	gear.set_display_enabled(false)
	_expect(not gear.is_visible_in_tree(), "Clean capture override")
	_expect(sounds >= 5, "Foley events")
	player.set_active(false)
	print("EQUIPMENT_TESTS ", "PASS" if errors.is_empty() else "FAIL", " ", errors)
	stage.queue_free()
	await process_frame
	quit(0 if errors.is_empty() else 1)
