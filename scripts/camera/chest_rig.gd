extends Node3D
## Inertial chest mount. The player's body responds directly to the mouse.
## The recorded image has a small, bounded lag and a damped return to rest.

const Profile = preload("res://scripts/player/movement_profile.gd")

@onready var camera: Camera3D = $Camera
@onready var flashlight: SpotLight3D = $Flashlight
var profile: Profile
var shot_rotation := Vector3.ZERO
var _bank := 0.0
var _bank_speed := 0.0
var _shoulder := 0.0
var _shot_rate := 1.0
var shot_age := 1.0
var shake := 0.55
var horizontal_fov := 108.0
var turn := Vector2.ZERO
var lean := 0.0
var _elapsed := 0.0
var _cycle_strength := 0.0
# Mount flex in pitch and roll. This state never changes the body transform.
var _flex := Vector2.ZERO
var _flex_rate := Vector2.ZERO
var _last_velocity := Vector3.ZERO
var _offset := Vector3.ZERO
var _recoil := Vector3.ZERO
var _step_filter := 0.0
var _clearance := PhysicsShapeQueryParameters3D.new()
var _beam := PhysicsRayQueryParameters3D.new()


func _ready() -> void:
	var lens_guard := SphereShape3D.new()
	lens_guard.radius = 0.115
	_clearance.shape = lens_guard
	_clearance.collision_mask = 1
	_beam.collision_mask = 1
	get_viewport().size_changed.connect(_refresh_projection)


func configure(values: Dictionary) -> void:
	shake = clampf(values.get("camera_shake", shake), 0.0, 1.0)
	horizontal_fov = clampf(values.get("fov", horizontal_fov), 90.0, 120.0)
	_refresh_projection()


func _refresh_projection() -> void:
	if profile:
		_update_projection(get_parent().aim)


func _update_projection(zoom: float) -> void:
	var size := get_viewport().get_visible_rect().size
	var aspect := size.x / size.y if size.y > 0.0 else 16.0 / 9.0
	var horizontal := deg_to_rad(horizontal_fov - zoom * profile.zoom_degrees)
	# KEEP_HEIGHT expects a vertical field of view, even on an ultrawide screen.
	camera.fov = rad_to_deg(2.0 * atan(tan(horizontal * 0.5) / maxf(aspect, 0.25)))


func shot_impulse(side: float, strength: float) -> void:
	_shot_rate = clampf(1.0 + (1.0 - strength) * .55 - _cycle_strength * .14 + .04 * side, .8, 1.23)
	shot_rotation = Vector3(0.049, 0.011 * side, -0.028 * side) * strength
	shot_age = 0.0


func reset(pitch: float) -> void:
	_bank = 0.0
	_bank_speed = 0.0
	_shoulder = 0.0
	shot_age = 1.0
	shot_rotation = Vector3.ZERO
	turn = Vector2.ZERO
	lean = 0.0
	_elapsed = 0.0
	_cycle_strength = 0.0
	_flex = Vector2.ZERO
	_flex_rate = Vector2.ZERO
	_last_velocity = Vector3.ZERO
	_offset = Vector3.ZERO
	_recoil = Vector3.ZERO
	_step_filter = 0.0
	position = Vector3.UP * profile.chest
	rotation = Vector3(pitch, 0, 0)
	flashlight.rotation = Vector3.ZERO
	_update_projection(0.0)


func _integrate_inertia(local_velocity: Vector3, delta: float) -> Vector3:
	# Analytic underdamped oscillator. This keeps the same timing at any tick rate.
	_recoil += (_last_velocity - local_velocity).limit_length(5.5) * Vector3(0.087, 0.061, 0.072)
	_last_velocity = local_velocity
	const DECAY := 11.0
	const FREQUENCY := 14.0
	var x0 := _offset
	var v0 := _recoil
	var damp := exp(-DECAY * delta)
	var sine := sin(FREQUENCY * delta) / FREQUENCY
	var cosine := cos(FREQUENCY * delta)
	_offset = damp * (cosine * x0 + sine * (v0 + DECAY * x0))
	_recoil = damp * (cosine * v0 - sine * (DECAY * v0 + (DECAY * DECAY + FREQUENCY * FREQUENCY) * x0))
	return _offset.limit_length(0.047)


func foot_contact(side: float, speed: float) -> void:
	if shake <= 0.0:
		return
	# The strap has more slack on one shoulder. Drive the mount from the
	# same contacts as the sound, including changes in stride on stairs.
	var load_factor := clampf(speed / profile.walk, .22, 1.48)
	var impact := load_factor * (1.0 + .105*side + .083*sin(_elapsed*2.39))
	_flex_rate += Vector2(-.51, side*.38)*impact


func _advance_flex(change: Vector3, delta: float) -> Vector2:
	if shake <= 0.0:
		_flex = Vector2.ZERO
		_flex_rate = Vector2.ZERO
		return _flex
	# Solve a damped oscillator in closed form between contact impulses.
	const DECAY := 8.0
	const FREQ := 15.0
	var velocity := (_flex_rate + Vector2(.33*change.z, -.29*change.x)).limit_length(1.6)
	var x := _flex
	var envelope := exp(-DECAY*delta)
	var sine := sin(FREQ*delta)/FREQ
	var cosine := cos(FREQ*delta)
	_flex = envelope*(cosine*x + sine*(velocity + DECAY*x))
	_flex_rate = envelope*(cosine*velocity - sine*(DECAY*velocity + (DECAY*DECAY + FREQ*FREQ)*x))
	return _flex.limit_length(.056)


# A sustained pan loads the shoulder strap. Let the camera trail the
# quicker bank on a reversal. Walking puts more weight on the mount.
func _shoulder_roll(yaw_rate: float, weight: float, delta: float) -> float:
	if shake <= 0.:
		_shoulder = 0.
		return 0.
	var target := .078*tanh(yaw_rate*.82)*lerpf(.65,1.,clampf(weight,0.,1.))
	_shoulder += (target-_shoulder)*(1.-exp(-5.4*delta))
	return _shoulder


func _integrate_bank(target: float, delta: float) -> float:
	if shake <= 0.0:
		_bank = 0.0
		_bank_speed = 0.0
		return 0.0
	# Exact spring response to a constant target over one physics tick.
	const DECAY := 9.0
	const FREQ := 11.0
	target = clampf(target, -.14, .14)
	var x := _bank - target
	var v := _bank_speed
	var d := exp(-DECAY * delta)
	var s := sin(FREQ * delta) / FREQ
	var c := cos(FREQ * delta)
	_bank = target + d * (c * x + s * (v + DECAY * x))
	_bank_speed = d * (c * v - s * (DECAY * v + (DECAY * DECAY + FREQ * FREQ) * x))
	return clampf(_bank, -.16, .16)


func _lens_clearance(base: Vector3, motion: Vector3) -> float:
	var body := get_parent_node_3d().global_transform
	_clearance.transform = Transform3D(Basis.IDENTITY, body * base)
	_clearance.motion = body.basis * motion
	var travel := get_world_3d().direct_space_state.cast_motion(_clearance)
	return travel[0] if travel.size() else 0.0


func update_mount(delta: float, player: CharacterBody3D, pitch: float, look: Vector2, rise: float) -> void:
	_elapsed = fmod(_elapsed + delta, 120.0 * TAU)
	var zoom: float = player.aim
	var low: float = player.crouch_amount
	var run: float = player.sprint_amount
	var phase: float = player.stride
	var movement: float = player.horizontal_speed if player.is_on_floor() else 0.0
	var velocity_local := player.global_basis.inverse() * player.velocity
	turn = ((turn + look) * exp(-delta * 16.0)).clamp(Vector2(-0.08, -0.08), Vector2(0.08, 0.08))
	var lean_goal := Input.get_axis(&"lean_left", &"lean_right") * (1.0 - run)
	lean = lerpf(lean, lean_goal, 1.0 - exp(-11.6 * delta))
	_cycle_strength = lerpf(_cycle_strength, clampf(movement / profile.walk, 0.0, 1.0), 1.0 - exp(-13.0 * delta))
	# The vertical correction absorbs discrete kerbs, not jumps or the stair slope.
	_step_filter = clampf((_step_filter - rise) * exp(-delta * 17.0), -0.15, 0.15)
	var height := lerpf(profile.chest, profile.low_chest, low)
	var amplitude := _cycle_strength * (1.0 + 1.14 * run) * (1.0 - low * 0.36)
	var scale := shake * (1.0 - 0.67 * zoom)
	var bob := Vector3(
		0.021 * sin(phase) + 0.0028 * sin(phase * 2.0),
		-0.019 * cos(phase * 2.0) + 0.0031 * sin(phase),
		0.009 * sin(phase * 2.0 + 0.4)
	) * amplitude
	var breath := sin(_elapsed * 1.40)
	bob.y += 0.0035 * breath
	var flex := _advance_flex((velocity_local - _last_velocity).limit_length(4.5),delta)
	var inertia := _integrate_inertia(velocity_local, delta)
	bob += Vector3(-.14*flex.y,.22*flex.x,0.)
	var shift := Vector3(lean * profile.lean_offset, _step_filter, -0.054)
	shift += (bob + inertia) * scale
	var base := Vector3.UP * height
	var safe := _lens_clearance(base, shift)
	position = base + shift * safe
	var yaw_rate := look.x / maxf(delta, .001)
	var bank := _integrate_bank(yaw_rate * .055 - velocity_local.x * .023, delta)
	var shoulder := _shoulder_roll(yaw_rate, amplitude, delta)
	bank = clampf(bank + shoulder, -.185, .185)
	var rock := (0.024 * sin(phase + 0.16 + breath * .09) + 0.0028 * sin(phase * 2.0)) * amplitude + bank + flex.y
	var nod := 0.0064 * sin(phase * 2.0 - 0.3) * amplitude + 0.0015 * breath + inertia.z * .57 + flex.x - .18*absf(shoulder)
	rotation = Vector3(
		pitch + (nod - 0.31 * turn.y) * scale,
		(-turn.x * 0.36 + amplitude * sin(phase) * 0.0032) * scale,
		-deg_to_rad(profile.lean_degrees) * lean * safe + rock * scale
	)
	shot_age += delta
	var t := shot_age * _shot_rate
	var kick := exp(-t * 9.8) * sin(t * 24.0)
	var twist := exp(-t * 8.9) * sin(t * 18.0)
	rotation += shot_rotation * Vector3(kick, kick, twist) * shake
	_update_projection(zoom)
	if flashlight.visible:
		_follow_lens(delta)


func _follow_lens(delta: float) -> void:
	var lag := Vector3(-turn.y, -turn.x, 0.0) * 0.38 * shake
	flashlight.rotation = flashlight.rotation.lerp(lag, 1.0 - exp(-25.0 * delta))
	_beam.from = flashlight.global_position
	_beam.to = _beam.from - flashlight.global_basis.z * 5.3
	var hit := get_world_3d().direct_space_state.intersect_ray(_beam)
	var distance := _beam.from.distance_to(hit.position) if not hit.is_empty() else 5.3
	# Limit near-field glare on a wall. Power drops faster than it recovers.
	var power := 0.10 + 12.5 * smoothstep(0.03, 4.85, distance)
	var response := 36.0 if power < flashlight.light_energy else 7.0
	flashlight.light_energy = lerpf(flashlight.light_energy, power, 1.0 - exp(-response * delta))
