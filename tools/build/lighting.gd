extends RefCounted
## Daylight is baked once. Lights on breakers are direct-only and stay live.
const Fixture = preload("res://scripts/interaction/fixture.gd")

func build(builder: Variant) -> void:
    var common: Node3D=builder.area("Weather")
    var scene:=WorldEnvironment.new()
    var env:=Environment.new()
    var sky:=Sky.new()
    var dome:=ShaderMaterial.new()
    dome.shader=load("res://shaders/environment/broken_cloud.gdshader")
    dome.set_shader_parameter("panorama",load("res://assets/hdri/kloofendal_overcast_puresky_4k.hdr"))
    dome.set_shader_parameter("cloud_field",load("res://assets/decals/weather.png"))
    sky.sky_material=dome
    sky.radiance_size=Sky.RADIANCE_SIZE_256
    sky.process_mode=Sky.PROCESS_MODE_QUALITY
    env.sky=sky
    env.background_mode=Environment.BG_SKY
    env.background_energy_multiplier=1.32
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_sky_contribution=.0
    env.ambient_light_color=Color("cbd9e5")
    env.ambient_light_energy=0.165
    env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
    env.tonemap_mode=Environment.TONE_MAPPER_AGX
    env.tonemap_exposure=1.03
    env.tonemap_agx_contrast=1.17
    env.adjustment_enabled=true
    env.adjustment_saturation=.87
    env.adjustment_contrast=1.10
    env.ssao_enabled=true
    env.ssao_radius=0.49
    env.ssao_intensity=1.65
    env.ssao_power=1.28
    env.ssao_detail=.63
    env.ssao_light_affect=0.61
    env.ssao_ao_channel_affect=.45
    env.ssil_enabled=true
    env.ssil_radius=2.38
    env.ssil_intensity=0.45
    env.ssr_enabled=true
    env.ssr_max_steps=72
    env.ssr_depth_tolerance=.17
    env.ssr_fade_out=2.18
    env.fog_enabled=true
    env.fog_light_color=Color("a9b7c3")
    env.fog_density=.00191
    env.fog_sky_affect=.18
    env.fog_aerial_perspective=0.28
    env.volumetric_fog_enabled=true
    env.volumetric_fog_density=.0033
    env.volumetric_fog_albedo=Color("a8b8c3")
    env.volumetric_fog_anisotropy=.39
    env.volumetric_fog_length=56.
    env.volumetric_fog_ambient_inject=.267
    env.volumetric_fog_sky_affect=.02
    env.glow_enabled=true
    env.glow_intensity=0.54
    env.glow_strength=.83
    env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
    env.glow_hdr_threshold=1.07
    var exposure:=CameraAttributesPractical.new()
    exposure.auto_exposure_enabled=true
    exposure.auto_exposure_min_sensitivity=35.
    exposure.auto_exposure_max_sensitivity=260.
    exposure.auto_exposure_scale=.255
    exposure.auto_exposure_speed=1.025
    scene.camera_attributes=exposure
    builder.persist(env,"res://resources/environments/overcast.tres")
    scene.environment=env
    builder.attach(scene,common,"Overcast")
    var sun:=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-54,27,0)
    sun.light_color=Color("ffe3bb")
    sun.light_energy=2.28
    sun.light_angular_distance=2.36
    sun.light_bake_mode=Light3D.BAKE_DISABLED
    sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
    sun.shadow_enabled=true
    sun.directional_shadow_blend_splits=true
    sun.directional_shadow_max_distance=71.
    sun.shadow_normal_bias=1.27
    sun.shadow_bias=.042
    sun.shadow_blur=1.32
    builder.attach(sun,common,"DiffuseSun")
    for row:Array in builder.data.probes:
        var cube:=ReflectionProbe.new()
        cube.position=builder.v(row[1])
        cube.size=builder.v(row[2])
        cube.box_projection=true
        cube.interior=row[3]
        cube.intensity=.87 if row[3] else .74
        cube.max_distance=43 if row[3] else 72
        cube.blend_distance=.56
        cube.cull_mask=1
        cube.mesh_lod_threshold=3.25
        cube.ambient_mode=ReflectionProbe.AMBIENT_COLOR if row[3] else ReflectionProbe.AMBIENT_ENVIRONMENT
        cube.ambient_color=Color("b4bdc2")
        cube.ambient_color_energy=.254
        cube.update_mode=ReflectionProbe.UPDATE_ONCE
        builder.attach(cube,common,"Probe_"+row[0])
    _mist(builder,common,"Atrium",Vector3(-22,1.73,9.76),Vector3(10,3.4,3.72),.018)
    _mist(builder,common,"HighBays",Vector3(23,4.9,-4),Vector3(41,6.63,29),.013)
    _mist(builder,common,"DockHaze",Vector3(9,2.41,10.83),Vector3(5.769,4.76,7.14),.024)
    for row:Array in builder.data.lights:
        _fixture(builder,row)

func _mist(b:Variant,common:Node,label:String,p:Vector3,size:Vector3,density:float) -> void:
    var mist:=FogVolume.new()
    mist.position=p
    mist.size=size
    mist.shape=RenderingServer.FOG_VOLUME_SHAPE_BOX
    var medium:=FogMaterial.new()
    medium.density=density
    medium.albedo=Color("afbac1")
    medium.edge_fade=1.3
    mist.material=medium
    b.attach(mist,common,label)

func _fixture(b:Variant, row:Array) -> void:
    var mount:=Fixture.new()
    var bell:bool=row[9]=="pendant"
    mount.position=b.v(row[2])
    mount.rotation.y=deg_to_rad(row[7])
    mount.circuit=row[1]
    mount.initially_on=row[6]
    b.attach(mount,b.area(row[0]),"Luminaire_"+row[1])
    var shell:MeshInstance3D=b.part_model("Pendant" if bell else "StripLight")
    shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    b.attach(shell,mount,"Housing")
    var emitter:=MeshInstance3D.new()
    if bell:
        var lens:=CylinderMesh.new()
        lens.height=.053
        lens.top_radius=.362
        lens.bottom_radius=.372
        lens.radial_segments=22
        emitter.mesh=lens
        emitter.position.y=.017
    else:
        var lens:=BoxMesh.new()
        lens.size=Vector3(1.183,.036,.26)
        emitter.mesh=lens
        emitter.position.y=.001
        if mount.circuit=="Bench":
            shell.position.z=-.23
            emitter.position.z=-.23
    emitter.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var lamp:=StandardMaterial3D.new()
    lamp.albedo_color=Color("cacbc2")
    lamp.emission_enabled=mount.initially_on
    lamp.emission=Color("ffdeac") if float(row[5])<=3900. else Color("fff1de")
    lamp.emission_energy_multiplier=3.62 if bell else 2.712
    emitter.material_override=lamp
    b.attach(emitter,mount,"Emitter")
    var source:=SpotLight3D.new()
    source.position=emitter.position+Vector3.DOWN*.069
    source.rotation.x=-PI*.5
    source.light_color=lamp.emission
    source.light_energy=row[4]
    source.spot_range=row[3]
    source.spot_angle=48. if bell else (78. if mount.circuit.begins_with("Spine") else 59.)
    source.spot_angle_attenuation=.925
    source.spot_attenuation=1.16
    source.light_volumetric_fog_energy=.407
    source.light_bake_mode=Light3D.BAKE_DISABLED
    source.shadow_enabled=row[8]
    source.set_meta("casts_shadow",row[8])
    source.shadow_bias=.026
    source.shadow_normal_bias=.84
    source.shadow_blur=1.29
    source.light_size=.139
    source.distance_fade_enabled=true
    source.distance_fade_begin=42 if bell else 25
    source.distance_fade_length=9.
    source.distance_fade_shadow=28. if bell else 15.
    source.visible=mount.initially_on
    b.attach(source,mount,"Light")
