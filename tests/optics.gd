extends SceneTree
const Base = preload("res://tests/field_review.gd")
const EXTRA = [
 ["13_Window",[-23,4.9,-8],[-23,5,-11]],
 ["14_Threshold",[-22.74,1.55,13],[-22.74,1.6,5]],
 ["15_Exit",[-22.74,1.55,7],[-22.74,1.6,17]],
 ["16_Beam",[-8.11,1.54,-5.36],[-6.237,1.377,-4.775]],
 ["17_Turn",[-22,1.52,0],[-10,1.52,0]],
 ["18_Plaster",[-18,1.52,1.15],[-14,1.52,1.75]],
 ["19_Rack",[23,1.5,0],[27,2,9]],
 ["20_Asphalt",[-24,.43,21],[-16,.3,16]],
 ["21_Descent",[-23,4.8,-9.7],[-23,1.3,-2]],
 ["22_Instrument",[-22.74,1.5,20],[-23,1.5,11]]
]
func _initialize():run.call_deferred()
func run():
	var game=load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	game.ui.hide()
	var opts=game.ui.values.duplicate()
	opts.merge(load("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	opts.scale=1.
	opts.ssao=true
	opts.auto_exposure=false
	game.configure(opts)
	var baseline=OS.get_cmdline_user_args().has("baseline")
	var dir="res://screenshots/optics/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var cam=game.player.camera
	game.player.set_active(false)
	var views=Base.LOCATIONS+EXTRA
	for j in [4,6,9,0,1,2,3,5,7,8,10,11,12,13,14,15,16,17,18,19,20,21]:
		if OS.get_cmdline_user_args().has("dynamic"):break
		var shot=views[j]
		var pos=Vector3(shot[1][0],shot[1][1],shot[1][2])
		var target=Vector3(shot[2][0],shot[2][1],shot[2][2])
		game.gear.visible=j==21
		game.gear.set_display_enabled(j==21)
		game.player.teleport_to(pos-Vector3.UP*1.48,target)
		cam.global_position=pos
		cam.look_at(target)
		cam.fov=66
		game.player.set_torch(j in [11,15])
		game.player.flashlight.global_transform=cam.global_transform
		for i in 2:await RenderingServer.frame_post_draw
		for mode in (["Baseline"] if baseline else ["Clean","Bodycam"]):
			game.lens.visible=mode=="Bodycam"
			await RenderingServer.frame_post_draw
			var path=dir+shot[0]+"_"+mode+".png"
			print(path," ",root.get_texture().get_image().save_png(path))
	if not baseline:
		game.gear.hide()
		opts.auto_exposure=true
		game.configure(opts)
		cam.global_position=Vector3(-22.74,1.53,6)
		cam.look_at(Vector3(-22.74,1.6,14))
		for i in 4:await RenderingServer.frame_post_draw
		print("Interior gain ",game.exposure.gain)
		cam.global_position=Vector3(-22.74,1.53,17)
		for i in 4:await RenderingServer.frame_post_draw
		print("Exterior gain ",game.exposure.gain)
		for i in 5:
			cam.rotate_y(.082)
			game.lens.visible=true
			await RenderingServer.frame_post_draw
		print("Sweep ",game.lens.material.get_shader_parameter("sweep"))
		root.get_texture().get_image().save_png(dir+"Turn.png")
		for i in 3:await RenderingServer.frame_post_draw
		print("Rest ",game.lens.material.get_shader_parameter("sweep"))
		root.get_texture().get_image().save_png(dir+"Rest.png")
	game.shutdown()
