extends Node3D
const Orbit := preload("res://scripts/rendering/orbit.gd")
## Presentation only. The ray locates the surface effect and never deals damage.
const REPORTS = [preload("res://assets/audio/ec7_0.wav"), preload("res://assets/audio/ec7_1.wav")]
const INTERVAL := 0.19
var accent := AudioStreamPlayer.new()
var age := 1.0
var count := 0
var kick := Vector3.ZERO
var lamp := OmniLight3D.new()
var voices: Array[AudioStreamPlayer] = []
var impacts: Array[Node3D] = []
var side := 0.0
var strength := 1.0

func _ready() -> void:
	accent.stream = preload("res://scripts/audio/pulse.gd").make_clip()
	accent.bus = &"Pulse"
	accent.volume_db = -6.
	add_child(accent)
	for clip in REPORTS:
		var voice := AudioStreamPlayer.new()
		voice.bus = &"Pulse"
		voice.stream = clip
		voice.volume_db = -5.5
		voice.max_polyphony = 4
		add_child(voice)
		voices.append(voice)
	lamp.light_color = Color("ffb56a")
	lamp.omni_range = 3.8
	lamp.light_volumetric_fog_energy = 0.0
	lamp.hide()
	add_child(lamp)
	var flare := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radius = 0.022
	shape.height = 0.107
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.albedo_color = Color(1.0, 0.66, 0.23, 0.66)
	shape.material = glow
	flare.mesh = shape
	flare.layers = 2
	flare.rotation.x = PI / 2
	flare.position.z = -0.046
	flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp.add_child(flare)

func reset() -> void:
	accent.stop()
	age = 1.0
	count = 0
	kick = Vector3.ZERO
	lamp.hide()
	for voice in voices:
		voice.stop()
	for mark in impacts:
		if is_instance_valid(mark):
			mark.queue_free()
	impacts.clear()

func advance(delta: float, ready_to_fire: bool, camera: Camera3D, state: Dictionary) -> void:
	age += delta
	if ready_to_fire and age >= INTERVAL and Input.is_action_just_pressed(&"fire"):
		var voice := voices[count % voices.size()]
		voice.pitch_scale = randf_range(0.971, 1.028)
		accent.play()
		voice.play()
		count += 1
		age = 0.0
		side = randf_range(-1.0, 1.0)
		strength = (1.0 - 0.30 * state.aim) * (1.0 - 0.14 * state.crouch)
		camera.get_parent().shot_impulse(side, strength)
		var origin := camera.global_position
		var query := PhysicsRayQueryParameters3D.create(origin, origin - camera.global_basis.z * 85.0, 1)
		var token_query := PhysicsRayQueryParameters3D.create(origin, query.to, Orbit.LAYER)
		token_query.collide_with_areas = true
		token_query.collide_with_bodies = false
		var hit := camera.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():token_query.to = hit.position
		var token := camera.get_world_3d().direct_space_state.intersect_ray(token_query)
		if not token.is_empty() and token.collider is Orbit:
			token.collider.pulse()
		elif not hit.is_empty():
			_impact(hit)
	lamp.visible = age < 0.048
	lamp.light_energy = 4.2 * exp(-age * 65.0)
	# A sharp initial rise, a small undershoot, then a settled grip.
	var lift := (1.0 - exp(-age*68.0)) * exp(-age*11.0)
	var settle := smoothstep(.055,.15,age)*(1.-smoothstep(.15,.34,age))
	var pulse := (1.72*lift - .38*settle + .16*exp(-age*52.))*strength
	kick = Vector3(.128, side*.027, -.032-side*.037) * pulse * (0.24 + 0.76 * state.shake)

func _impact(hit: Dictionary) -> void:
	var surface: String = hit.collider.get_meta(&"surface", "concrete")
	var metal := surface == "metal"
	var wood := surface == "wood"
	var normal: Vector3 = hit.normal
	if normal.is_zero_approx():
		return
	var mark := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.radial_segments = 9
	disc.top_radius = 0.013
	disc.bottom_radius = 0.022
	disc.height = 0.003
	var stain := StandardMaterial3D.new()
	stain.albedo_color = Color("36261c") if wood else Color("292727")
	disc.material = stain
	mark.mesh = disc
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hit.collider.add_child(mark)
	mark.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, normal)), hit.position + normal * 0.001)
	impacts.append(mark)
	if impacts.size() > 32:
		var oldest: Node3D = impacts.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()
	var burst := CPUParticles3D.new()
	burst.emitting = false
	burst.one_shot = true
	burst.amount = 13 if metal else 21
	burst.lifetime = 0.24 if metal else 0.52
	burst.explosiveness = 1.0
	burst.direction = Vector3.UP
	burst.spread = 69
	burst.initial_velocity_min = 0.45
	burst.initial_velocity_max = 4.2 if metal else 1.65
	burst.gravity = Vector3.DOWN * (8.0 if metal or wood else 2.6)
	burst.scale_amount_min = 0.35
	burst.scale_amount_max = 1.45
	var chip := BoxMesh.new()
	chip.size = Vector3(0.008,0.044,0.008) if metal or wood else Vector3.ONE * 0.017
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color("ffa337") if metal else (Color("ae8351") if wood else Color("afa699"))
	finish.emission_enabled = metal
	finish.emission = Color("ff9524")
	finish.emission_energy_multiplier = 4.0
	chip.material = finish
	burst.mesh = chip
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.add_child(burst)
	burst.finished.connect(burst.queue_free)
	burst.emitting = true
