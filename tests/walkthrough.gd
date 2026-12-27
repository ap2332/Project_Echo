extends SceneTree
## Use with Godot Movie Maker and --fixed-fps 24. All six shots use the production player.
const SHOTS=[
	[Vector3(-22.74,-.10,23.1),Vector3(-22.74,1.61,11),4.65],
	[Vector3(-22.74,.03,10.12),Vector3(-22.74,1.43,-4.),3.92],
	[Vector3(-23,.032,-2.37),Vector3(-23,4.73,-9.73),3.96],
	[Vector3(-27.26,3.44,3.34),Vector3(-20.,4.64,6.37),0.0],
	[Vector3(-5.24,.04,0),Vector3(10.,1.81,.0),4.81],
	[Vector3(23,.03,-3),Vector3(23,1.64,11),4.67]
]
func _initialize():record.call_deferred()
func record():
	var game=load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	var options=game.ui.values.duplicate()
	options.merge(load("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	options.scale=1.
	options.auto_exposure=false
	game.configure(options)
	game.ui.hide()
	var fps=24
	for i in SHOTS.size():
		var shot=SHOTS[i]
		game.player.teleport_to(shot[0],shot[1])
		print("Take ",i)
		if i==3:Input.action_press("inspect")
		else:Input.action_press("move_forward")
		for f in range(5*fps):
			if f==3:Input.action_release("inspect")
			if f>=shot[2]*fps:Input.action_release("move_forward")
			if i==4 and f==10:Input.action_press("lower_gear")
			if i==4 and f==13:Input.action_release("lower_gear")
			await process_frame
		Input.action_release("move_forward")
	game.shutdown()
