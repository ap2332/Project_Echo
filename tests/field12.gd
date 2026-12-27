extends SceneTree
## Paired captures for the 1.2 materials and lens review.
const Views = preload("res://tests/field_review.gd")
const Extras = preload("res://tests/optics.gd")
const Stations = [
	["27_Repack",[20.12,1.55,-6.54],[18.4,1.25,-10.22]],
	Views.LOCATIONS[9], Views.LOCATIONS[1], Extras.EXTRA[5],
	["28_Counter",[26.74,1.51,-8.11],[27.88,1.14,-11.1]],
	["29_OfficeWindow",[-31.52,1.54,7.8],[-34.02,1.95,10.84]],
	["23_Returns",[20.24,1.33,-2.69],[18.71,.61,-4.72]],
	["24_South",[-28,1.45,17.54],[-34.15,2.13,11.6]],
	Views.LOCATIONS[6], Views.LOCATIONS[4], Extras.EXTRA[2],
	["25_Receiving",[22.9,1.56,-5.71],[28,1.6,6.9]],
	["26_Sidings",[-25,1.48,19.8],[-13,2,13.2]]
]
func _initialize():
	review.call_deferred()

func review():
	var game=load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	game.ui.hide()
	var opts=game.ui.values.duplicate()
	opts.merge(load("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	opts.scale=1.
	opts.ssao=true
	opts.shadows=1
	opts.auto_exposure=false
	game.configure(opts)
	var dir="res://screenshots/field12/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var cam=game.player.camera
	game.player.set_active(false)
	for shot in Stations:
		var pos=Vector3(shot[1][0],shot[1][1],shot[1][2])
		var target=Vector3(shot[2][0],shot[2][1],shot[2][2])
		game.player.teleport_to(pos-Vector3.UP*1.48,target)
		cam.global_position=pos
		cam.look_at(target)
		cam.fov=66
		var show_kit:bool=int(shot[0].left(2))>=24
		game.gear.set_display_enabled(show_kit)
		game.gear.visible=show_kit
		for i in 1:await RenderingServer.frame_post_draw
		for mode in ["Clean","Bodycam"]:
			game.lens.visible=mode=="Bodycam"
			await RenderingServer.frame_post_draw
			var path=dir+shot[0]+"_"+mode+".png"
			print(path," ",root.get_texture().get_image().save_png(path))
	game.shutdown()
