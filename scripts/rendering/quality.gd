extends RefCounted
var original: LightmapGIData

func apply(site:Node, v:Viewport, opts:Dictionary, lens:ColorRect) -> void:
	var weather:WorldEnvironment=site.get_node("Weather/Overcast")
	var e:=weather.environment
	var lamp:DirectionalLight3D=site.get_node("Weather/DiffuseSun")
	var gi:LightmapGI=site.get_node("Skylight")
	if not original:original=gi.light_data
	gi.light_data=original if opts.gi>0 else null
	RenderingServer.lightmaps_set_bicubic_filter(opts.gi>=2)
	gi.specular_intensity=[0.,.35,.65,1.][opts.gi]
	var forward:=RenderingServer.get_current_rendering_method()=="forward_plus"
	v.scaling_3d_mode=opts.upscaling if forward else 0
	v.scaling_3d_scale=opts.scale
	v.screen_space_aa=1 if opts.aa==1 else 0
	v.use_taa=forward and opts.aa==2
	v.msaa_3d=maxi(0,opts.aa-2)
	# Keep software devices within the shared memory budget.
	if opts.aa>=3 and preload("res://resources/quality_presets/presets.gd").default_index()==0:
		v.msaa_3d=0
		v.use_taa=forward
	v.mesh_lod_threshold=[3.,2.,1.,.7][opts.preset]
	var s:int=opts.shadows
	lamp.directional_shadow_max_distance=[32.,48.,71.,98.][s]
	lamp.light_angular_distance=0. if s==0 else 2.36
	RenderingServer.directional_shadow_atlas_set_size([1024,2048,4096,4096][s],true)
	v.positional_shadow_atlas_size=[1024,2048,4096,4096][s]
	RenderingServer.directional_soft_shadow_filter_set_quality(s+1)
	for l in site.find_children("*","SpotLight3D",true,false):
		l.shadow_enabled=s>0 and l.get_meta("casts_shadow",false)
	for probe in site.find_children("*","ReflectionProbe",true,false):
		probe.visible=opts.reflect>0
		probe.enable_shadows=opts.reflect>=3
		probe.mesh_lod_threshold=5.-opts.reflect
	e.ssao_enabled=forward and opts.ssao
	e.ssil_enabled=forward and opts.ssil
	e.ssil_intensity=.61 if opts.gi==3 else .45
	e.ssr_enabled=forward and opts.reflect>=2
	e.ssr_max_steps=[12,32,72,112][opts.reflect]
	e.volumetric_fog_enabled=forward and opts.fog>0
	if forward and opts.fog>0:
		RenderingServer.environment_set_volumetric_fog_volume_size([32,48,72,104][opts.fog],[32,48,72,112][opts.fog])
	e.glow_enabled=opts.preset>0
	weather.camera_attributes.auto_exposure_enabled=false
	for key in ["distortion","vignette","aberration","grain"]:
		lens.material.set_shader_parameter(key,opts[key])
	lens.visible=opts.bodycam
