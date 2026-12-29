extends CharacterBody3D
## Human-scale first person locomotion and the seam between input, physics
## and the independently testable chest mount, equipment and spatial audio.

signal prompt_changed(text: String)
signal message(text: String)
signal sound_requested(cue: String, at: Vector3, gain_db: float)
signal stepped(surface: String, at: Vector3, gain_db: float)
signal torch_changed(on: bool)

const Profile = preload("res://scripts/player/movement_profile.gd")
const Rig = preload("res://scripts/camera/chest_rig.gd")
const Focus = preload("res://scripts/interaction/focus.gd")
const Contacts = preload("res://scripts/player/contact_audio.gd")

@export var profile: Profile = Profile.new()

@onready var camera: Camera3D = $Bodycam/Camera
@onready var flashlight: SpotLight3D = $Bodycam/Flashlight
@onready var equipment_anchor: Node3D = $Bodycam/Camera/EquipmentAnchor
@onready var _rig: Rig = $Bodycam
@onready var _body: CollisionShape3D = $Capsule

var active := false
var aim := 0.0
var horizontal_speed := 0.0
var crouch_amount := 0.0
var sprint_amount := 0.0
var stride := 0.0
var focused: Node3D
var _capsule: CapsuleShape3D
var _headroom := PhysicsShapeQueryParameters3D.new()
var _contacts := Contacts.new()
var _focus := Focus.new()
var _gear_state: Dictionary = {}
var _pending_mouse := Vector2.ZERO
var _pitch := 0.0
var _sensitivity := 0.105
var _invert_y := false
var _toggle_crouch := false
var _toggle_sprint := false
var _stay_low := false
var _run := false
var _foot_phase := 0.48
var _prompt := ""
var _step_probe := KinematicCollision3D.new()
var _ledge := PhysicsRayQueryParameters3D.new()


func _ready() -> void:
	_capsule = _body.shape.duplicate() as CapsuleShape3D
	_body.shape = _capsule
	_capsule.radius = profile.radius
	_set_height(profile.standing_height)
	var top := SphereShape3D.new()
	top.radius = profile.radius - 0.001
	_headroom.shape = top
	_headroom.collision_mask = 1
	_ledge.collision_mask = 1
	floor_max_angle = deg_to_rad(profile.slope_limit_degrees)
	floor_snap_length = profile.ground_snap
	_rig.profile = profile
	_rig.reset(0.0)
	set_active(false)


func configure(settings: Dictionary) -> void:
	_sensitivity = clampf(settings.get("mouse_sensitivity", _sensitivity), 0.01, 0.5)
	_invert_y = settings.get("invert_y", _invert_y)
	_toggle_crouch = settings.get("toggle_crouch", _toggle_crouch)
	_toggle_sprint = settings.get("toggle_sprint", _toggle_sprint)
	_rig.configure(settings)


func set_active(enabled: bool) -> void:
	active = enabled
	set_physics_process(enabled)
	set_process_unhandled_input(enabled)
	_pending_mouse = Vector2.ZERO
	if not enabled:
		focused = null
		_set_prompt("")


func teleport_to(pos: Vector3, target: Vector3) -> void:
	# pos is the floor contact point, target is a look-at point in world space.
	global_position = pos
	var direction := (target - pos - Vector3.UP * profile.chest).normalized()
	global_rotation = Vector3(0.0, atan2(-direction.x, -direction.z), 0.0)
	_pitch = clampf(asin(direction.y), -deg_to_rad(profile.max_pitch), deg_to_rad(profile.max_pitch))
	_pending_mouse = Vector2.ZERO
	velocity = Vector3.ZERO
	horizontal_speed = 0.0
	aim = 0.0
	stride = 0.0
	_foot_phase = 0.48
	crouch_amount = 0.0
	sprint_amount = 0.0
	_stay_low = false
	_run = false
	focused = null
	_set_prompt("")
	_set_height(profile.standing_height)
	_rig.reset(_pitch)
	reset_physics_interpolation()


func set_torch(enabled: bool, audible: bool = false) -> void:
	if enabled == flashlight.visible:
		return
	flashlight.visible = enabled
	if audible:
		sound_requested.emit("torch", flashlight.global_position, -2.0)
	torch_changed.emit(enabled)


func get_gear_state() -> Dictionary:
	_gear_state.active = active
	_gear_state.speed = horizontal_speed
	_gear_state.crouch = crouch_amount
	_gear_state.sprint = sprint_amount
	_gear_state.aim = aim
	_gear_state.shake = _rig.shake
	_gear_state.stride = stride
	_gear_state.turn = _rig.turn
	return _gear_state


func _unhandled_input(event: InputEvent) -> void:
	if not active or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		# Physical pixels keep sensitivity independent of viewport stretch.
		_pending_mouse += event.screen_relative


func _update_look() -> Vector2:
	var motion := _pending_mouse * deg_to_rad(_sensitivity) * (1.0 - 0.21 * aim)
	_pending_mouse = Vector2.ZERO
	var previous := _pitch
	var limit := deg_to_rad(profile.max_pitch)
	_pitch = clampf(_pitch + (motion.y if _invert_y else -motion.y), -limit, limit)
	rotation.y = wrapf(rotation.y - motion.x, -PI, PI)
	return Vector2(-motion.x, _pitch - previous)


func _set_height(height: float) -> void:
	_capsule.height = height
	_body.position.y = height * 0.5


func can_stand() -> bool:
	# Sweep the capsule's upper sphere only. The lower half stays planted.
	var bottom := global_position + Vector3.UP * (_capsule.height - profile.radius)
	_headroom.transform = Transform3D(Basis.IDENTITY, bottom)
	_headroom.motion = Vector3.UP * (profile.standing_height - _capsule.height + 0.003)
	var travel := get_world_3d().direct_space_state.cast_motion(_headroom)
	return travel.size() == 2 and travel[0] >= 1.0


func _aim_available() -> bool:
	if equipment_anchor.get_child_count() == 0:
		return true
	var gear := equipment_anchor.get_child(0)
	return not gear.has_method(&"aim_allowed") or gear.aim_allowed()


func _posture(delta: float) -> float:
	if _toggle_crouch:
		if Input.is_action_just_pressed(&"crouch"):
			_stay_low = not _stay_low
	else:
		_stay_low = Input.is_action_pressed(&"crouch")
	if _toggle_sprint:
		if Input.is_action_just_pressed(&"sprint"):
			_run = not _run
	else:
		_run = Input.is_action_pressed(&"sprint")
	var slow := Input.is_action_pressed(&"slow")
	var low := _stay_low or (crouch_amount > 0.0 and not can_stand())
	var old_height := crouch_amount
	crouch_amount = move_toward(crouch_amount, float(low), delta / profile.posture_seconds)
	if old_height != crouch_amount:
		_set_height(lerpf(profile.standing_height, profile.crouching_height, crouch_amount))
	var wants_aim := Input.is_action_pressed(&"aim") and _aim_available()
	aim = lerpf(aim, float(wants_aim), 1.0 - exp(-15.0 * delta))
	var sprint := _run and not slow and not low and not wants_aim and Input.is_action_pressed(&"move_forward")
	sprint_amount = lerpf(sprint_amount, float(sprint and is_on_floor()), 1.0 - exp(-10.0 * delta))
	if slow:
		return profile.sneak
	var speed := profile.run if sprint else lerpf(profile.walk, profile.walk * 0.71, aim)
	return lerpf(speed, profile.crouch, crouch_amount)


func _step_up(motion: Vector3) -> void:
	# Stairs have a continuous support slope. This extra up/forward/down probe
	# is for short kerbs, door sills and deck lips only.
	if motion.length_squared() < 0.0000001:
		return
	if not test_move(global_transform, motion, _step_probe):
		return
	if _step_probe.get_normal().y >= cos(floor_max_angle):
		return
	# A capsule swept down at its current centre can hit a rounded corner
	# instead of the tread. Read the support plane just beyond the lip.
	var forward := motion.normalized()
	var edge := global_position + forward * (profile.radius + 0.02) + motion
	_ledge.from = edge + Vector3.UP * (profile.max_step + 0.004)
	_ledge.to = edge - Vector3.UP * 0.004
	var top := get_world_3d().direct_space_state.intersect_ray(_ledge)
	if top.is_empty() or top.normal.y < cos(floor_max_angle):
		return
	var height: float = top.position.y - global_position.y
	if height < 0.002 or height > profile.max_step:
		return
	var lift := Vector3.UP * (height + 0.002)
	if test_move(global_transform, lift) or test_move(global_transform.translated(lift), motion):
		return
	global_position += lift


func _move_body(delta: float, speed: float) -> float:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_backward")
	var desired := global_basis * Vector3(input.x, 0.0, input.y) * speed
	var horizontal := Vector3(velocity.x, 0.0, velocity.z)
	var grounded := is_on_floor()
	var rate := profile.acceleration if desired.dot(horizontal) >= horizontal.length_squared() else profile.braking
	if not grounded:
		rate = profile.air_control
	horizontal = horizontal.move_toward(desired, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	var before := global_position
	if grounded and Input.is_action_just_pressed(&"jump") and crouch_amount < 0.2 and can_stand():
		velocity.y = sqrt(2.0 * profile.gravity * profile.jump_height)
	elif grounded:
		velocity.y = 0.0
		_step_up(horizontal * delta)
	else:
		velocity.y = maxf(velocity.y - profile.gravity * delta, -31.0)
	var incoming := velocity.y
	move_and_slide()
	var displacement := global_position - before
	displacement.y = 0.0
	horizontal_speed = displacement.length() / delta
	if is_on_floor() and not grounded and incoming < -2.6:
		_emit_step(-1.5)
		_foot_phase = 0.0
	if is_on_floor() and grounded:
		var rise := global_position.y - before.y
		_footfall(displacement.length(), rise)
		return rise if absf(rise) > maxf(0.033, displacement.length() * 0.78) else 0.0
	return 0.0


func _footfall(distance: float, rise: float) -> void:
	var pace := lerpf(0.756, 1.31, sprint_amount)
	pace = lerpf(pace, 0.542, crouch_amount)
	if Input.is_action_pressed(&"slow"):
		pace = 0.434
	# Shorten the footprint on a stair run, while tracking actual displacement.
	var advance := sqrt(distance * distance + 2.9 * rise * rise) / pace
	stride = fmod(stride + PI * advance, TAU)
	_foot_phase += advance
	if _foot_phase >= 1.0:
		_foot_phase = fmod(_foot_phase, 1.0)
		var gain := -3.2 + sprint_amount * 2.8 - crouch_amount * 6.7
		if Input.is_action_pressed(&"slow"):
			gain -= 5.0
		_emit_step(gain)


func _emit_step(gain: float) -> void:
	var at := global_position + global_basis.x * (0.105 if stride < PI else -0.105)
	_rig.foot_contact(1.0 if stride < PI else -1.0, horizontal_speed)
	stepped.emit(_contacts.sample(get_world_3d().direct_space_state, at), at, gain)


func _set_prompt(text: String) -> void:
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


func _interact() -> void:
	var found := _focus.find(camera, profile.interaction_reach)
	var changed := found != focused
	focused = found
	if not focused:
		_set_prompt("")
		return
	if Input.is_action_just_pressed(&"interact"):
		var response: Dictionary = focused.interact(self)
		if response.has("cue"):
			sound_requested.emit(response.cue, focused.global_position, 0.0)
		if response.has("text"):
			message.emit(response.text)
		changed = true
	if changed:
		_set_prompt(focused.interact_label())


func _physics_process(delta: float) -> void:
	var look := _update_look()
	var speed := _posture(delta)
	var rise := _move_body(delta, speed)
	if Input.is_action_just_pressed(&"flashlight"):
		set_torch(not flashlight.visible, true)
	_rig.update_mount(delta, self, _pitch, look, rise)
	_interact()
