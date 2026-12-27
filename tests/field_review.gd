extends SceneTree
const LOCATIONS=[
 ["01_Entrance",[-24.6,1.38,48.6],[-19.4,2.1,35]],
 ["02_Exterior",[-15,1.54,23],[-23,2.17,8.5]],
 ["03_Wet_Parking_Lot",[-31,.91,27],[-19,1.12,17]],
 ["04_Reception",[-22.47,1.55,9.1],[-21.47,1.28,3]],
 ["05_Office",[-30.9,1.54,2.32],[-34.26,1.142,8.4]],
 ["06_Corridor",[-7.565,1.585,.4],[-34,1.331,-.213]],
 ["07_Stairwell",[-22.91,1.589,-1.4],[-23,3.462,-8.49]],
 ["08_Meeting_Room",[-27.35,4.917,3.61],[-19.46,4.606,7.13]],
 ["09_Warehouse_Entrance",[-4.74,1.49,.57],[6.6,1.54,-.25]],
 ["10_Warehouse_Interior",[21.15,1.5,5.86],[25.89,2.4,-7]],
 ["11_Loading_Area",[13.68,1.54,21.73],[21.13,2.75,9.35]],
 ["12_Flashlight_Demo",[-8.12,1.51,-3.28],[-8.74,1.13,-8]]
]
func vec(a):return Vector3(a[0],a[1],a[2])
func _initialize():review.call_deferred()
func review():
	var game=load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	var flags=OS.get_cmdline_user_args()
	var t=Time.get_ticks_msec()
	var timings=[]
	var names=[]
	for i in 3:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://screenshots/Menu.png")
	game.command("start")
	game.ui.hide()
	var opts=game.ui.values.duplicate()
	opts.merge(load("res://resources/quality_presets/presets.gd").LEVELS[2],true)
	opts.auto_exposure=false
	opts.aa=1
	game.configure(opts)
	var cam=game.player.camera
	for i in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://screenshots/Equipment.png")
	game.player.set_active(false)
	game.gear.set_display_enabled(false)
	game.gear.hide()
	for j in LOCATIONS.size():
		var view=LOCATIONS[j]
		game.player.teleport_to(vec(view[1])-Vector3.UP*1.48,vec(view[2]))
		cam.global_position=vec(view[1])
		cam.look_at(vec(view[2]))
		cam.fov=66
		if j==11:
			game.player.set_torch(true)
			game.player.flashlight.global_transform=cam.global_transform
		for k in 5:
			var a=Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			timings.append((Time.get_ticks_usec()-a)/1000.)
		for mode in ["Clean","Bodycam"]:
			game.lens.visible=mode=="Bodycam"
			await RenderingServer.frame_post_draw
			var path="res://screenshots/"+view[0]+"_"+mode+".png"
			var result=root.get_texture().get_image().save_png(path)
			print(path," ",result," elapsed ",Time.get_ticks_msec()-t)
			names.append(path)
	for level in ([] if "--skip-presets" in flags else [0,1,2,3]):
		opts.merge(load("res://resources/quality_presets/presets.gd").LEVELS[level],true)
		game.configure(opts)
		for f in 4:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://screenshots/Quality_%d.png"%level)
		print("LEVEL ",level)
	var report=FileAccess.open("res://reports/graphics.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"captures":names,"sample_ms":timings,"duration_ms":Time.get_ticks_msec()-t,"resolution":str(root.size)}, "  "))
	report.close()
	game.shutdown()
