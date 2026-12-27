extends SceneTree
## Use with Godot Movie Maker and --fixed-fps 24. All six shots use the production player.
const SHOTS=[
	[Vector3(-22.74,-.10,23.1),Vector3(-22.74,1.61,11),4.65],
	[Vector3(-31.52,.03,7.8),Vector3(-34.02,1.95,10.84),0.0],
	[Vector3(-23,.032,-2.37),Vector3(-23,4.73,-9.73),3.96],
	[Vector3(-10.24,.04,0),Vector3(10.,1.81,.0),4.81],
	[Vector3(20.12,.03,-6.54),Vector3(18.4,1.25,-10.22),0.0],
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
		if i in [1,4]:Input.action_press("inspect")
		else:Input.action_press("move_forward")
		for f in range(3*fps):
			if f==3:Input.action_release("inspect")
			if f>=shot[2]*fps:Input.action_release("move_forward")
			if i==5 and f==28:Input.action_press("aim")
			if i==5 and f==60:Input.action_release("aim")
			await process_frame
		Input.action_release("move_forward")
	game.shutdown()
