extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(1460)
	var game = preload("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	var options = preload("res://scripts/settings/preferences.gd").defaults()
	options.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	options.scale = 1.
	options.orbit_tokens = false
	game.configure(options)
	game.ui.hide()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	var cam: Camera3D = game.player.camera
	cam.top_level = true
	cam.global_position = Vector3(-22.98579,4.86738,-9.09517)
	cam.rotation_degrees = Vector3(-39.09,179.06,-.098)
	cam.fov = 75.
	game.site.get_node("Weather/Overcast").camera_attributes.exposure_multiplier = 1.36928
	var finish: MeshInstance3D = game.site.get_node("Main_Stair/Finish")
	var stone: MeshInstance3D = game.site.get_node("Main_Stair/Structure")
	var original: ArrayMesh = preload("res://resources/geometry/main_stair_details.res")
	var current: ArrayMesh = finish.mesh
	var old_stone: ShaderMaterial = stone.mesh.surface_get_material(0).duplicate()
	var shader := Shader.new()
	shader.code = FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]).replace('#include "glass_soil.gdshaderinc"',FileAccess.get_file_as_string("res://shaders/materials/glass_soil.gdshaderinc"))
	old_stone.shader = shader
	var log_file := FileAccess.open(OS.get_cmdline_user_args()[1],FileAccess.WRITE)
	log_file.store_line("block,variant,sample,wall_ms,primitives,draw_calls")
	for block in 5:
		var order: String = ["DCBA","ABDC","BCAD","CDBA","DACB"][block]
		for variant in order:
			finish.mesh = original if variant in ["A","B"] else current
			finish.set_surface_override_material(0,null)
			finish.set_surface_override_material(6,original.surface_get_material(0) if variant=="C" else null)
			stone.set_surface_override_material(0,old_stone if variant=="A" else null)
			for i in 5:
				var start := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				RenderingServer.force_sync()
				var ms := (Time.get_ticks_usec()-start)*.001
				log_file.store_line("%d,%s,%d,%.3f,%d,%d"%[block,variant,i,ms,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
				log_file.flush()
			if block==0:
				root.get_texture().get_image().save_png("/dev/shm/stair_"+variant+".png")
	log_file.close()
	game.sound.shutdown()
	quit()
