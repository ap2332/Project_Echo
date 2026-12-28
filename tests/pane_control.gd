extends SceneTree
## Environment only. Run at 60 fixed updates per second. See reports/terminal.md.
const RATE := 60
const COUNT := 600
var exposure := preload("res://scripts/rendering/exposure.gd").new()

func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0]
	var site := preload("res://scenes/world/calder.tscn").instantiate()
	root.add_child(site)
	preload("res://scripts/rendering/bridge.gd").fit(site.get_node("Transfer_Bridge"))
	if not "--baseline" in args:
		load("res://scripts/rendering/packing.gd").new().fit(site)
	var camera := Camera3D.new()
	camera.near = .04
	camera.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(54.0)) * 9.0 / 16.0))
	root.add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var lens := ColorRect.new()
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://shaders/post_processing/bodycam.gdshader")
	lens.material = shader
	layer.add_child(lens)
	lens.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var opts := preload("res://scripts/settings/preferences.gd").defaults()
	opts.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	opts.scale = 1.0
	var reflections := "--reflections" in args
	if reflections:
		opts.reflect = 2
	preload("res://scripts/rendering/quality.gd").new().apply(site,root,opts,lens)
	exposure.enabled = not "--clean" in args
	lens.visible = exposure.enabled
	var attrs: CameraAttributes = site.get_node("Weather/Overcast").camera_attributes
	# Only the sorting floor changes. Keep the revised wall and glazing in both runs.
	var floor_material := preload("res://assets/materials/industrial_floor.tres")
	var previous := Shader.new()
	previous.code = FileAccess.get_file_as_string(folder+"/baseline.txt")
	assert(not previous.code.is_empty())
	var variants := [previous, floor_material.shader]
	var csv := FileAccess.open(folder+"/control.csv", FileAccess.WRITE)
	csv.store_line("round,variant,frame,rep,elapsed_ms,cpu_ticks")
	var poses := [[55, 19.65, 1.56, 2.1, 71.0, -9.0, 1.34852],
			[146, 19.993311, 1.557299, 2.595563, 49.750473, -14.174297, 1.379234]]
	for cycle in 5:
		var order := [0,1] if cycle==0 or cycle%2==1 else [1,0]
		for mask in order:
			floor_material.shader = variants[mask]
			for pose in poses:
				camera.position=Vector3(pose[1],pose[2],pose[3])
				camera.rotation=Vector3(deg_to_rad(pose[5]),PI-deg_to_rad(pose[4]),0.)
				attrs.exposure_multiplier=pose[6]
				for rep in range(-2,1 if cycle==0 else 3):
					var tick := cpu_ticks()
					var start := Time.get_ticks_usec()
					await physics_frame
					await RenderingServer.frame_post_draw
					var image := root.get_texture().get_image()
					var elapsed := (Time.get_ticks_usec()-start)*.001
					if cycle>0 and rep>=0:
						csv.store_line("%d,%d,%d,%d,%.3f,%d"%[cycle,mask,pose[0],rep,elapsed,cpu_ticks()-tick])
					if cycle==0 and rep==0:
						image.save_png(folder+"/sample-%d-%d.png"%[mask,pose[0]])
				csv.flush()
				print(cycle," mask ",mask," pose ",pose[0])
	csv.close()
	quit()

func cpu_ticks() -> int:
	var row := FileAccess.open("/proc/self/stat", FileAccess.READ).get_line().split(" ")
	return int(row[13])+int(row[14])
