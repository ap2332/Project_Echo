extends SceneTree
## Descend the north stair on Project Echo. No interaction input.
var _last_pre := 0
var _last_post := 0
var _draws := 0


func _before_draw() -> void:
	_last_pre = Time.get_ticks_usec()


func _after_draw() -> void:
	_last_post = Time.get_ticks_usec()
	_draws += 1


func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	seed(1460)
	var game = preload("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	var options = preload("res://scripts/settings/preferences.gd").defaults()
	options.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	options.scale = 1.
	options.orbit_tokens = false
	game.configure(options)
	game.ui.hide()
	var player = game.player
	var rig = player.camera.get_parent()
	var log_file := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	log_file.store_line("frame,x,y,z,yaw_deg,speed,roll_deg,pitch_deg,eye_height,gain,wall_ms")
	player.teleport_to(Vector3(-23.,3.43,-9.83),Vector3(-23.,4.905,-4.))
	var previous := Vector2.ZERO
	var args := OS.get_cmdline_user_args()
	var delayed := "--delay-services" in args
	var short_run := delayed or "--short-trace" in args
	var services: MeshInstance3D = game.site.get_node("StairServices")
	var trace: FileAccess
	if short_run or "--trace" in args:
		trace = FileAccess.open(args[0]+".trace.csv",FileAccess.WRITE)
		trace.store_line("frame,requested_visible,draw_calls,primitives,mesh,surface,draw,specialization")
	var phases: FileAccess
	if "--phases" in args:
		phases = FileAccess.open(args[0]+".phases.csv",FileAccess.WRITE)
		phases.store_line("frame,draws,before_draw_us,draw_us,after_draw_us")
		RenderingServer.frame_pre_draw.connect(_before_draw)
		RenderingServer.frame_post_draw.connect(_after_draw)
	if delayed:
		services.hide()
	for i in (72 if short_run else 180):
		if delayed and i in [52,58,64]:
			services.visible = i != 58
		var prior := _draws
		var start := Time.get_ticks_usec()
		var t := i/30.
		var yaw := -65.*smoothstep(0.,.39,t)+64.*smoothstep(.46,1.21,t)+7.*smoothstep(1.48,2.44,t)-11.*smoothstep(2.51,3.14,t)+8.*smoothstep(3.44,4.1,t)+31.*smoothstep(4.69,5.78,t)
		var pitch := -8.*smoothstep(0.,.46,t)-31.*smoothstep(.49,1.48,t)+14.*smoothstep(1.68,2.5,t)-10.*smoothstep(2.64,3.69,t)+32.*smoothstep(3.99,5.35,t)
		var motion := Vector2(yaw,-pitch)
		player._pending_mouse += (motion-previous)/player._sensitivity
		previous = motion
		if i==34: Input.action_press("move_forward")
		if i==163: Input.action_release("move_forward")
		await process_frame
		var stop := Time.get_ticks_usec()
		if phases and _draws == prior:
			phases.store_line("%d,0,,," % i)
		elif phases:
			phases.store_line("%d,%d,%d,%d,%d" % [i,_draws-prior,_last_pre-start,
				_last_post-_last_pre,stop-_last_post])
		var p: Vector3 = player.global_position
		var gain: float = game.site.get_node("Weather/Overcast").camera_attributes.exposure_multiplier
		log_file.store_line("%d,%.5f,%.5f,%.5f,%.4f,%.4f,%.5f,%.5f,%.5f,%.5f,%.3f"%[i,p.x,p.y,p.z,yaw,player.horizontal_speed,rad_to_deg(rig.rotation.z),rad_to_deg(rig.rotation.x),rig.position.y,gain,(stop-start)*.001])
		if trace:
			trace.store_line("%d,%d,%d,%d,%d,%d,%d,%d" % [i,int(services.visible),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION)])
			trace.flush()
		if i%10==0:log_file.flush()
	if short_run:
		Input.action_release("move_forward")
	if trace:
		trace.close()
	if phases:
		phases.close()
		RenderingServer.frame_pre_draw.disconnect(_before_draw)
		RenderingServer.frame_post_draw.disconnect(_after_draw)
	log_file.close()
	print("final position ",player.global_position)
	if DisplayServer.get_name() == "headless":
		game.command("menu")
		game.sound.shutdown()
		OS.delay_msec(400)
		quit()
		return
	if "--inspect-plaster" in OS.get_cmdline_user_args():
		await inspect_plaster(game)
	game.shutdown()


func inspect_plaster(game: Node) -> void:
	# Isolate the construction after the timed run. Orient the camera along +X.
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.player.hide()
	game.lens.hide()
	var cam: Camera3D = game.player.camera
	cam.top_level = true
	cam.rotation_degrees = Vector3(0.,-90.,0.)
	cam.fov = 60.
	var skin: MeshInstance3D = game.site.get_node("LoosePlaster")
	print("Flake mesh triangles ",skin.mesh.get_faces().size()/3)
	for i in 46:
		var offset := smoothstep(0.,1.,clampf((i-8.)/29.,0.,1.))
		cam.global_position = Vector3(-21.15,5.35,-8.92+1.12*offset)
		skin.visible = i >= 4 and i < 42
		await process_frame
