extends SceneTree
## Compare old and new surface shaders at the window in one rendering session.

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
	game.configure(options)
	game.ui.hide()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	var cam: Camera3D = game.player.camera
	cam.top_level = true
	cam.global_position = Vector3(-23, 4.876, -9.83)
	cam.rotation_degrees = Vector3(-7.56, -115, 2.68)
	cam.fov = 75.
	game.site.get_node("Weather/Overcast").camera_attributes.exposure_multiplier = 1.20786
	var inputs := OS.get_cmdline_user_args()
	if "--landing" in inputs:
		cam.global_position = Vector3(-23.05615,4.1004,-7.54986)
		cam.rotation_degrees = Vector3(-26.26635,-174.0354,-1.19351)
		game.site.get_node("Weather/Overcast").camera_attributes.exposure_multiplier = 1.37872
	var flakes: MeshInstance3D = game.site.get_node_or_null("LoosePlaster")
	var mesh_test := inputs[0] == "--flakes"
	var materials: Array[ShaderMaterial] = []
	var previous := Shader.new()
	var current: Shader = preload("res://shaders/materials/field_surface.gdshader")
	if mesh_test:
		if not flakes:
			quit(1)
			return
	else:
		previous.code = FileAccess.get_file_as_string(inputs[0]).replace('#include "glass_soil.gdshaderinc"', FileAccess.get_file_as_string("res://shaders/materials/glass_soil.gdshaderinc"))
		for instance in game.site.find_children("*", "MeshInstance3D", true, false):
			if not instance.mesh:
				continue
			for surface in instance.mesh.get_surface_count():
				var material: Material = instance.get_active_material(surface)
				if material is ShaderMaterial and material.shader == current and material not in materials:
					materials.append(material)
		print("Shared materials: ", materials.size())
		if materials.is_empty():
			quit(1)
			return
	var file := FileAccess.open(inputs[1], FileAccess.WRITE)
	file.store_line("block,variant,sample,wall_ms,primitives,draw_calls")
	for block in 5:
		var order: String = ["BA", "AB", "BA", "BA", "AB"][block]
		for variant in order:
			if mesh_test:
				flakes.visible = variant == "B"
			for material in materials:
				material.shader = previous if variant == "A" else current
			for i in 5:
				var start := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				RenderingServer.force_sync()
				var ms := (Time.get_ticks_usec()-start)*.001
				var primitives := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
				var calls := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
				file.store_line("%d,%s,%d,%.3f,%d,%d" % [block, variant, i, ms, primitives, calls])
				file.flush()
			if block == (4 if mesh_test else 0):
				root.get_texture().get_image().save_png(inputs[1]+"."+variant+".png")
	file.close()
	game.sound.shutdown()
	quit()
