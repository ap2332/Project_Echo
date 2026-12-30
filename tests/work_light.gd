extends SceneTree
## Inspect the local light at a fixed exposure, independent of the walking route.

func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	seed(1460)
	var game = preload("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	var options = preload("res://scripts/settings/preferences.gd").defaults()
	options.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0], true)
	options.scale = 1.
	options.orbit_tokens = false
	var lamp: SpotLight3D = game.site.get_node("StairServices/WorkLight")
	game.configure(options)
	assert(not lamp.shadow_enabled)
	game.ui.hide()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.player.hide()
	var cam: Camera3D = game.player.camera
	cam.top_level = true
	cam.global_position = Vector3(-22.85,2.83,-6.1)
	cam.look_at(Vector3(-20.09,1.66,-4.71))
	cam.fov = 56.
	game.site.get_node("Weather/Overcast").camera_attributes.exposure_multiplier = 1.37872
	var prefix := OS.get_cmdline_user_args()[0]
	for mode in ["off","pool","shadow"]:
		lamp.visible = mode != "off"
		lamp.shadow_enabled = mode == "shadow"
		for i in 10:
			await RenderingServer.frame_post_draw
		var error := root.get_texture().get_image().save_png(prefix+mode+".png")
		if error != OK:
			push_error("Cannot save "+mode)
			quit(1)
			return
	game.sound.shutdown()
	quit()
