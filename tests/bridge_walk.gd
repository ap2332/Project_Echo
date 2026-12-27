extends SceneTree
## Fixed 24 Hz capture through the link. Pass -- --baseline to isolate the retrofit.
func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	var game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	var options = game.ui.values.duplicate()
	options.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0], true)
	options.scale = 1.0
	options.auto_exposure = true
	game.configure(options)
	game.ui.hide()
	game.player.stepped.disconnect(game.sound.step)  # Silent capture, including headless runs.
	var bridge := game.site.get_node("Transfer_Bridge") as Node3D
	var structure := bridge.get_node("Structure") as MeshInstance3D
	var fins := bridge.get_node("SouthFins") as MultiMeshInstance3D
	var deck := structure.get_surface_override_material(0) as ShaderMaterial
	if not deck or not deck.get_shader_parameter("bridge_deck") or fins.multimesh.instance_count != 7:
		push_error("FAIL bridge assembly")
		quit(1)
		return
	if "--baseline" in OS.get_cmdline_user_args():
		fins.visible = false
		structure.set_surface_override_material(0, null)
	game.player.teleport_to(Vector3(-10.24, 0.04, 0), Vector3(10, 1.81, 0))
	Input.action_press("move_forward")
	for frame in 72:
		await process_frame
	Input.action_release("move_forward")
	if game.player.global_position.x < -5.0:
		push_error("FAIL bridge traversal")
		quit(1)
		return
	print("PASS bridge assembly and traversal ", game.player.global_position)
	game.shutdown()
