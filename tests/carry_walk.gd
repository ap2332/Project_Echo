extends SceneTree
## Two moving views, one edit. Capture at 30 fps, including the game mix.
func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	seed(1410)
	var game = preload("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	var options = preload("res://scripts/settings/preferences.gd").defaults()
	options.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	options.scale = 1.
	options.orbit_tokens = true
	game.configure(options)
	game.ui.hide()
	var player = game.player
	var rig = player.camera.get_parent()
	var log_file := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	log_file.store_line("frame,x,y,z,yaw,speed,roll_deg,pitch_deg,eye_height,gain,contacts,wall_ms")
	var starts := [Vector3(23.28,.03,2.45),Vector3(22.69,-.085,15.1)]
	var target := [Vector3(23.28,1.46,9.65),Vector3(22.69,1.36,22.3)]
	for i in 2:
		player.teleport_to(starts[i],target[i])
		var previous := 0.
		for j in 150:
			var start := Time.get_ticks_usec()
			var f := j + 150*i
			var delta := 34. if i == 0 else -38.
			var pan := delta*(smoothstep(7.,29.,j)-smoothstep(31.,56.,j))
			player._pending_mouse.x += (pan-previous) / player._sensitivity
			previous = pan
			match j:
				35: Input.action_press("move_forward")
				106: Input.action_release("move_forward")
			if j == (134 if i==0 else 119):Input.action_press("fire")
			if j == (136 if i==0 else 121):Input.action_release("fire")
			await process_frame
			var p: Vector3 = player.global_position
			var gain: float = game.site.get_node("Weather/Overcast").camera_attributes.exposure_multiplier
			log_file.store_line("%d,%.5f,%.5f,%.5f,%.4f,%.4f,%.5f,%.5f,%.5f,%.5f,%d,%.3f"%[f,p.x,p.y,p.z,pan,player.horizontal_speed,rad_to_deg(rig.rotation.z),rad_to_deg(rig.rotation.x),rig.position.y,gain,game.tokens[1+i].touches,(Time.get_ticks_usec()-start)*.001])
			if j%10==0:log_file.flush()
		print("view ",i," position ",player.global_position," contacts ",game.tokens[1+i].touches)
	log_file.close()
	if DisplayServer.get_name() == "headless":
		game.command("menu")
		game.sound.shutdown()
		OS.delay_msec(400)
		quit()
		return
	game.shutdown()
