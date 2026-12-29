extends SceneTree
## Capture the north stair on Project Echo 1.4.6. No interaction input.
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
	player.teleport_to(Vector3(-23.,.03,-2.40),Vector3(-23.,1.505,-6.))
	var previous := Vector2.ZERO
	for i in 180:
		var start := Time.get_ticks_usec()
		var t := i/30.
		var yaw := -18.*smoothstep(.02,.47,t)+20.*smoothstep(.44,1.16,t)-4.*smoothstep(1.35,2.5,t)+6.*smoothstep(2.73,3.54,t)+74.*smoothstep(4.25,5.36,t)-6.*smoothstep(5.4,5.98,t)
		var pitch := 21.*smoothstep(0.,.86,t)-8.*smoothstep(1.16,1.9,t)+6.*smoothstep(2.02,2.54,t)-25.*smoothstep(2.64,4.35,t)+7.*smoothstep(4.63,5.17,t)
		var motion := Vector2(yaw,-pitch)
		player._pending_mouse += (motion-previous)/player._sensitivity
		previous = motion
		if i==13: Input.action_press("move_forward")
		if i==136: Input.action_release("move_forward")
		await process_frame
		var p: Vector3 = player.global_position
		var gain: float = game.site.get_node("Weather/Overcast").camera_attributes.exposure_multiplier
		log_file.store_line("%d,%.5f,%.5f,%.5f,%.4f,%.4f,%.5f,%.5f,%.5f,%.5f,%.3f"%[i,p.x,p.y,p.z,yaw,player.horizontal_speed,rad_to_deg(rig.rotation.z),rad_to_deg(rig.rotation.x),rig.position.y,gain,(Time.get_ticks_usec()-start)*.001])
		if i%10==0:log_file.flush()
	log_file.close()
	print("final position ",player.global_position)
	if DisplayServer.get_name() == "headless":
		game.command("menu")
		game.sound.shutdown()
		OS.delay_msec(400)
		quit()
		return
	game.shutdown()
