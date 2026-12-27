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
	var last := Vector3.ZERO
	var dt := 1.0 / RATE
	var start := Time.get_ticks_usec()
	print("device ", RenderingServer.get_video_adapter_name(), " ", root.size)
	var log_file := FileAccess.open(folder+"/timing.csv", FileAccess.WRITE)
	log_file.store_line("frame,x,y,z,yaw_deg,pitch_deg,gain,frame_ms,save_ms")
	var frames := [0, 154, 281, 413, 555, 600, 601] if "--scout" in args else range(COUNT)
	if reflections:
		frames = [281, 333, 374, 413, 600, 601]
	for i in range(-20 if reflections else -5, frames.size()):
		await physics_frame
		var index: int = frames[maxi(i,0)]
		var t := index * dt
		# Hold by the rack, turn toward bay 02, walk beneath the canopy and stop outside.
		var turn := smoothstep(1.2, 4.6, t)
		var travel := smoothstep(1.6, 9.3, t)
		var cross := smoothstep(1.6, 5.8, t)
		var stride := sin(PI * cross) + sin(PI * travel)
		var yaw := 71.0 * (1.0-turn)
		var pitch := lerpf(-9.0,-2.0,turn) - 9.0*sin(PI*turn)
		camera.position = Vector3(lerpf(19.65,23.0,cross),1.56+.009*stride*sin(t*10.)-.12*smoothstep(10.8,11.7,lerpf(2.1,17.3,travel)),lerpf(2.1,17.3,travel))
		camera.rotation = Vector3(deg_to_rad(pitch),PI-deg_to_rad(yaw),0.)
		# Extra diagnostic angles only. Never append these to the timed walk.
		if index == 600:
			camera.position = Vector3(6.7,4.8,4.0)
			camera.look_at(Vector3(2.,6.5,5.0))
		if index == 601:
			camera.position = Vector3(21.4,1.09,8.1)
			camera.look_at(Vector3(20.,1.3,10.88))
		if index >= COUNT:
			yaw = wrapf(180.0-rad_to_deg(camera.rotation.y),-180.,180.)
			pitch = rad_to_deg(camera.rotation.x)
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
			log_file.store_line("%d,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.3f,%.3f" % [index,camera.position.x,camera.position.y,camera.position.z,yaw,pitch,attrs.exposure_multiplier,elapsed,save])
			if index%10==0:
				log_file.flush()
				print("frame ", index, " ms ",elapsed," size ",frame.get_size())
		start = Time.get_ticks_usec()
	log_file.close()
	quit()
