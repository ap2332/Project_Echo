extends SceneTree
## Run with --fixed-fps 30. Use the movie writer for synchronized game audio.
func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	seed(8824)
	var game = preload("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	var opts = preload("res://scripts/settings/preferences.gd").defaults()
	opts.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	opts.scale = 1.
	game.command("start")
	var bus := AudioServer.get_bus_index("Pulse")
	assert(bus > 0 and not game.tokens[0].visible and game.tokens[0].collision_layer == 0)
	opts.pulse_volume = 0.
	game.configure(opts)
	assert(AudioServer.is_bus_mute(bus))
	opts.pulse_volume = .85
	opts.orbit_tokens = true
	game.configure(opts)
	assert(not AudioServer.is_bus_mute(bus))
	assert(game.tokens[0].visible and game.tokens[0].collision_layer == 256)
	game.ui.hide()
	var starts := [Vector3(-22.74,-.09,23.61),Vector3(23.,.03,4.7),Vector3(23.,-.09,17.3)]
	var log_file: FileAccess
	if OS.get_cmdline_user_args().size():
		log_file = FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
		log_file.store_line("frame,scene,wall_ms,pulses,contacts,wet,model_pitch,camera_pitch")
	for i in 3:
		game.player.teleport_to(starts[i],game.tokens[i].center)
		for frame in 90:
			var start := Time.get_ticks_usec()
			if frame == 44 or (i==1 and frame==17):
				Input.action_press("fire")
			if frame == 46 or frame == 19:
				Input.action_release("fire")
			await process_frame
			if log_file:
				log_file.store_line("%d,%d,%.3f,%d,%d,%.4f,%.5f,%.5f"%[90*i+frame,i,(Time.get_ticks_usec()-start)*.001,game.gear.shot.count,game.tokens[i].touches,game.sound.reverb.wet,game.gear.shot.kick.x,game.player.camera.get_parent().rotation.x])
				if frame%10==0:log_file.flush()
		assert(game.tokens[i].touches == 1)
		print("Scene ",i," touches ",game.tokens[i].touches," pulses ",game.gear.shot.count," wet ",game.sound.reverb.wet," size ",root.size)
	if log_file:log_file.close()
	game.command("restart")
	assert(game.tokens[0].touches == 0)
	if DisplayServer.get_name() == "headless":
		game.command("menu")
		game.sound.shutdown()
		OS.delay_msec(400)
		quit()
		return
	game.shutdown()
