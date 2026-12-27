extends SceneTree
## Run with -- 0 1 2 or -- 3 to split the graphics comparison into separate sessions.
const Views = preload("res://tests/field_review.gd")
const Presets = preload("res://resources/quality_presets/presets.gd")

func _initialize():
	run.call_deferred()

func run():
	var game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	game.ui.hide()
	game.player.set_active(false)
	game.gear.set_display_enabled(false)
	game.gear.hide()
	var shot = Views.LOCATIONS[11]
	var position = Vector3(shot[1][0], shot[1][1], shot[1][2])
	var target = Vector3(shot[2][0], shot[2][1], shot[2][2])
	game.player.teleport_to(position - Vector3.UP * 1.48, target)
	var cam = game.player.camera
	cam.global_position = position
	cam.look_at(target)
	cam.fov = 66
	game.player.set_torch(true)
	game.player.flashlight.global_transform = cam.global_transform
	for arg in OS.get_cmdline_user_args():
		var level := int(arg)
		var opts = game.ui.values.duplicate()
		opts.merge(Presets.LEVELS[level], true)
		game.configure(opts)
		for i in 7:
			await RenderingServer.frame_post_draw
		var path := "res://screenshots/Quality_%d.png" % level
		print(path, " ", root.get_texture().get_image().save_png(path))
	game.shutdown()
