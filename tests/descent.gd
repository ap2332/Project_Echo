extends SceneTree
## Descend the north stair on Project Echo. No interaction input.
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
	for i in 180:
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
