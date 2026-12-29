extends SceneTree
## Environment only. Run at 24 fixed updates per second. See reports/stair.md.
const RATE := 24
const COUNT := 240
var exposure := preload("res://scripts/rendering/exposure.gd").new()

func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := args[0]
	var site := preload("res://scenes/world/calder.tscn").instantiate()
	root.add_child(site)
	preload("res://scripts/rendering/bridge.gd").fit(site.get_node("Transfer_Bridge"))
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
	preload("res://scripts/rendering/quality.gd").new().apply(site,root,opts,lens)
	exposure.enabled = not "--clean" in args
	lens.visible = exposure.enabled
	var attrs: CameraAttributes = site.get_node("Weather/Overcast").camera_attributes
	var last := Vector3.ZERO
	var dt := 1.0 / RATE
	var start := Time.get_ticks_usec()
	print("device ", RenderingServer.get_video_adapter_name(), " ", root.size)
	var log_file := FileAccess.open(folder+"/timing.csv", FileAccess.WRITE)
	log_file.store_line("frame,x,y,z,yaw_deg,pitch_deg,roll_rad,gain,frame_ms,save_ms")
	for i in range(-5, COUNT):
		await physics_frame
		var index := maxi(i,0)
		var t := index * dt
		var travel := smoothstep(.85, 8.1, t)
		var z := lerpf(-2.05,-9.87,travel)
		var x := -23.19 + .31*sin(PI*travel) - .54*smoothstep(6.3,8.5,t)
		var stride := sin(PI*travel)
		var rise := clampf((-z-3.)/6.,0.,1.)*3.4
		var yaw := 18.*(1.-smoothstep(.8,2.4,t)) - 64.*smoothstep(6.4,9.25,t)
		var pitch := 7. + 12.*smoothstep(.85,2.8,t) - 25.*smoothstep(3.5,7.6,t)
		camera.position = Vector3(x,1.54+rise+.016*stride*sin(t*10.),z)
		camera.rotation = Vector3(deg_to_rad(pitch),deg_to_rad(yaw),.012*stride*sin(t*5.))
		var view := -camera.global_basis.z
		var local := camera.global_basis.inverse()*last
		var sweep := (Vector2(local.x,-local.y)*.004/dt).limit_length(.009)
		shader.set_shader_parameter("sweep",sweep if last.dot(view)>.96 else Vector2.ZERO)
		last = view
		attrs.exposure_multiplier = exposure.update(camera,false,dt)
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		var end := Time.get_ticks_usec()
		if i >= 0:
			if frame.save_jpg(folder+"/%04d.jpg" % index,.97) != OK:
				quit(2)
				return
			var elapsed := (end-start)/1000.0
			var save := (Time.get_ticks_usec()-end)/1000.0
			log_file.store_line("%d,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.3f,%.3f" % [index,camera.position.x,camera.position.y,camera.position.z,yaw,pitch,camera.rotation.z,attrs.exposure_multiplier,elapsed,save])
			if index%10==0:
				log_file.flush()
				print("frame ", index, " ms ",elapsed," size ",frame.get_size())
		start = Time.get_ticks_usec()
	log_file.close()
	quit()
