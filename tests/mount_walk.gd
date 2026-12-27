extends SceneTree
## Repeat a traverse, two stops and two reports. Record at 24 fps.
func _initialize() -> void:
	if not check_bank():
		push_error("FAIL mount timing")
		quit(1)
		return
	record.call_deferred()

func record() -> void:
	var game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	if not check_warehouse(game.site):
		push_error("FAIL warehouse material or layout")
		quit(1)
		return
	game.command("start")
	var opts = game.ui.values.duplicate()
	opts.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0], true)
	opts.scale = 1.0
	game.configure(opts)
	game.ui.hide()
	var player = game.player
	player.stepped.disconnect(game.sound.step)
	player.teleport_to(Vector3(23, .03, -3), Vector3(23, 1.64, 11))
	var previous := 0.0
	for frame in 108:
		match frame:
			5: Input.action_press("move_right")
			26: Input.action_release("move_right")
			34, 79:
				seed(345 + frame)
				Input.action_press("fire")
			36, 81: Input.action_release("fire")
			45: Input.action_press("move_left")
			64: Input.action_release("move_left")
			69: Input.action_press("aim")
			96: Input.action_release("aim")
		var angle := 43.0 * (smoothstep(9.0, 24.0, frame) - smoothstep(47.0, 62.0, frame))
		player._pending_mouse.x += (angle - previous) / player._sensitivity
		previous = angle
		await process_frame
		var rig = player.camera.get_parent()
		print("mount,",frame,",",rad_to_deg(rig.rotation.z),",",rad_to_deg(rig.rotation.x),",",player.horizontal_speed)
	if game.gear.shot.count != 2:
		push_error("FAIL mount reports")
		quit(1)
		return
	print("PASS mount sequence")
	if DisplayServer.get_name() == "headless":
		game.command("menu")
		game.sound.shutdown()
		# Let the audio thread release voices when the simulation runs faster than real time.
		var deadline := Time.get_ticks_msec() + 350
		while Time.get_ticks_msec() < deadline:
			OS.delay_msec(8)
			await process_frame
		quit()
	else:
		game.shutdown()


func check_bank() -> bool:
	var rig = preload("res://scripts/camera/chest_rig.gd").new()
	var ok := true
	var positions := []
	for hz in [24, 60, 120]:
		rig.shake = 0.0
		ok = ok and rig._integrate_bank(.14, .01) == 0.0
		rig.shake = .55
		for tick in range(hz / 2):
			rig._integrate_bank(.1, 1.0 / hz)
		positions.append(rig._bank)
		for tick in range(hz):
			rig._integrate_bank(0.0, 1.0 / hz)
		ok = ok and absf(rig._bank) < .0001
		for tick in range(hz):
			var bank: float = rig._integrate_bank(20.0 if tick < hz / 2 else -20.0, 1.0 / hz)
			ok = ok and absf(bank) <= .16
	rig.free()
	return ok and positions.min() > .095 and positions.max() - positions.min() < .00001


# The material uses the fixed roof and storage layout in freight.py.
func check_warehouse(site: Node) -> bool:
	var sun: DirectionalLight3D = site.get_node("Weather/DiffuseSun")
	if sun.global_basis.z.distance_to(Vector3(.266849,.809017,.523721)) > .001:
		return false
	var slab = preload("res://assets/materials/industrial_floor.tres")
	var mesh: Mesh = site.get_node("Freight_Shell/Structure").mesh
	var found := false
	for surface in mesh.get_surface_count():
		if mesh.surface_get_material(surface) == slab:
			found = true
	if not found or not slab.get_shader_parameter("sorting_floor"):
		return false
	for stock in [preload("res://assets/materials/carton.tres"), preload("res://assets/materials/cardboard.tres")]:
		if not stock.get_shader_parameter("kraft"):
			return false
	var rows := [9.0, 15.14, 30.86, 37.0]
	for row in rows.size():
		var area := site.get_node("Storage_Row_%02d" % (row + 1))
		for south in [false, true]:
			var rack: MultiMeshInstance3D = area.get_node("Rack2" if south else "Rack")
			if rack.multimesh.instance_count != (2 if south else 4):
				return false
			for i in rack.multimesh.instance_count:
				# The headless renderer returns identity for MultiMesh transforms.
				# Use the corresponding physics proxy for the same placement.
				var section: CollisionShape3D = area.get_node("Metal hull/Section_%03d" % ((7 if south else 1) + i))
				var center := section.global_position
				var z := (2.37 if south else -15.57) + i * 2.56
				if center.distance_to(Vector3(rows[row], 2.455, z)) > .001:
					return false
	print("PASS warehouse layout and materials")
	return true
