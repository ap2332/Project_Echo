extends SceneTree
var checks:Dictionary={}
func _initialize():execute.call_deferred()
func verify(label:String,result:bool):
	checks[label]=result
	print("PASS " if result else "FAIL ",label)
func execute():
	var game=load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	verify("Main menu",game.state=="menu" and game.ui._menu.visible)
	for label in ["controls","settings"]:
		game.ui._on_command(label)
		await process_frame
		verify(label,game.ui._panel.visible)
		game.ui.handle_escape()
		await process_frame
	var prefs=load("res://scripts/settings/preferences.gd")
	var copy=game.ui.values.duplicate(true)
	copy.mouse_sensitivity=.219
	prefs.save(copy,"user://verification.cfg")
	verify("Persist sensitivity",is_equal_approx(prefs.load_saved("user://verification.cfg").mouse_sensitivity,.219))
	game.command("start")
	await physics_frame
	verify("Start",game.player.active and game.gear.visible)
	var camera:Camera3D=game.player.camera
	game._update_shutter(camera,1./60.)
	camera.rotate_y(.08)
	game._update_shutter(camera,1./60.)
	var shift:Vector2=game.lens.material.get_shader_parameter("sweep")
	verify("Turn shutter",shift.length()>.001 and shift.length()<.0091)
	game._update_shutter(camera,1./60.)
	verify("Rest shutter",game.lens.material.get_shader_parameter("sweep")==Vector2.ZERO)
	game.command("pause")
	verify("Pause",paused and game.ui._menu.visible)
	game.command("resume")
	verify("Resume",not paused and game.player.active)
	game.command("restart")
	verify("Restart",game.player.position.distance_to(Vector3(-22.74,-.09,23.61))<.1)
	for i in 4:
		copy.merge(load("res://resources/quality_presets/presets.gd").LEVELS[i],true)
		game.configure(copy)
		verify("Preset "+str(i),is_equal_approx(root.scaling_3d_scale,copy.scale))
	copy.bodycam=false
	game.configure(copy)
	verify("Clean",not game.lens.visible)
	verify("Lighting",game.site.get_node("Skylight").light_data.get_user_count()>50 and get_nodes_in_group("echo_fixtures").size()==80)
	var linked:=0
	for fixture in get_nodes_in_group("echo_fixtures"):
		if fixture.circuit.begins_with("Spine"):
			fixture.set_power(false)
			var off:bool=not fixture.bounce.visible
			fixture.set_power(true)
			if off and fixture.bounce.visible:linked+=1
	verify("Corridor bounce follows breaker",linked==16)
	verify("Buses",AudioServer.bus_count>=6 and game.sound.clips.size()==29)
	verify("Doors",get_nodes_in_group("echo_doors").size()>=24)
	game.command("menu")
	verify("Return",not game.player.active)
	var f=FileAccess.open("res://reports/integration.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(checks,"  "))
	f.close()
	game.sound.shutdown()
	# Fixed FPS can advance faster than the audio driver. Allow a real mix interval.
	var deadline := Time.get_ticks_msec() + 350
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(8)
		await process_frame
	quit(int(false in checks.values()))
