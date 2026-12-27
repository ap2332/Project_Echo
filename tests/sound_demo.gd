extends SceneTree
## Record at 24 fps. Six reports across three different acoustic zones.
func _initialize():
	record.call_deferred()

func record():
	var game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	var opts = game.ui.values.duplicate()
	opts.merge(load("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	opts.scale = 1.
	opts.auto_exposure = false
	game.configure(opts)
	game.ui.hide()
	var views = [
		[Vector3(-22.74,-.1,23.1),Vector3(-23.4,.1,11)],
		[Vector3(-23,.032,-2.37),Vector3(-23,3.4,-9.73)],
		[Vector3(20.12,.03,-6.54),Vector3(18.4,1.25,-10.22)]
	]
	for i in views.size():
		game.player.teleport_to(views[i][0],views[i][1])
		print("Room ",i)
		for frame in 60:
			if i==2 and frame==3:Input.action_press("aim")
			if frame in [14,32]:Input.action_press("fire")
			if frame in [16,34]:Input.action_release("fire")
			if frame==47:Input.action_release("aim")
			await process_frame
	print("Shots ",game.gear.shot.count)
	game.shutdown()
