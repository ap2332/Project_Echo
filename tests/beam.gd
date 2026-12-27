extends SceneTree
## Inspect the unpowered distribution board from the same camera with and without the beam.
func _initialize():
	run.call_deferred()

func run():
	var game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	game.ui.hide()
	var opts = game.ui.values.duplicate()
	opts.merge(load("res://resources/quality_presets/presets.gd").LEVELS[0], true)
	opts.auto_exposure = false
	opts.scale = 1.0
	game.configure(opts)
	game.player.set_active(false)
	game.gear.hide()
	for fixture in get_nodes_in_group("echo_fixtures"):
		fixture.set_power(false)
	var cam = game.player.camera
	var board = Vector3(-6.237, 1.377, -4.775)
	game.player.teleport_to(Vector3(-8.11, .01, -5.36), board)
	cam.global_position = Vector3(-8.11, 1.54, -5.36)
	cam.look_at(board)
	cam.fov = 66
	game.player.flashlight.global_transform = cam.global_transform
	for state in ["Off", "On"]:
		game.player.set_torch(state == "On")
		for i in 5:
			await RenderingServer.frame_post_draw
		for mode in ["Clean","Bodycam"]:
			game.lens.visible = mode == "Bodycam"
			await RenderingServer.frame_post_draw
			var path = "res://screenshots/Board_%s_%s.png" % [state,mode]
			print(path, " ", root.get_texture().get_image().save_png(path))
	game.shutdown()
