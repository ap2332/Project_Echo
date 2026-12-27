extends AnimatableBody3D
## Each door is one hinged leaf. The local +X axis runs from hinge to latch.
## Use a swept clearance check before each small angular increment. A blocked
## closing leaf backs off instead of ever pushing the capsule through a jamb.

@export var title: String = "Door"
@export var width: float = 1.15
@export var height: float = 2.2
@export var initial_angle: float = 0.0
@export_range(86.0, 115.0) var swing_degrees: float = 98.0
@export_range(0.3, 1.5) var swing_seconds: float = 0.78

var angle: float
var is_open: bool
var blocked: bool = false
var _closed: Transform3D
var _from: float
var _target: float
var _elapsed: float
var _duration: float
var _clearance := PhysicsShapeQueryParameters3D.new()
var _actor: Node3D


func _ready() -> void:
	add_to_group(&"echo_doors")
	_closed = transform
	# The transform is integrated only on the fixed physics clock.
	sync_to_physics = false
	var envelope := BoxShape3D.new()
	envelope.size = Vector3(width + 0.016, height, 0.103)
	_clearance.shape = envelope
	_clearance.collision_mask = 2
	reset_door()


func reset_door() -> void:
	set_physics_process(false)
	angle = deg_to_rad(initial_angle)
	is_open = not is_zero_approx(angle)
	blocked = false
	_target = angle
	transform = _pose(angle)
	reset_physics_interpolation()


func _pose(yaw: float) -> Transform3D:
	return _closed * Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO)


func interact_label() -> String:
	return ("Close  ·  " if is_open else "Open  ·  ") + title


func interact(actor: Node3D) -> Dictionary:
	_actor = actor
	var local := _closed.affine_inverse() * get_parent_node_3d().to_local(actor.global_position)
	var side := 1.0 if local.z >= 0.0 else -1.0
	if not is_zero_approx(angle):
		side = signf(angle)
	_move_to(0.0 if is_open else deg_to_rad(swing_degrees) * side)
	return {"cue": "open" if is_open else "close"}


func _move_to(goal: float) -> void:
	_from = angle
	_target = goal
	is_open = not is_zero_approx(goal)
	blocked = false
	_elapsed = 0.0
	_duration = maxf(0.19, swing_seconds * absf(goal - angle) / deg_to_rad(swing_degrees))
	set_physics_process(true)


func _contact_distance(pose: Transform3D, point: Vector3) -> float:
	var relative := pose.affine_inverse() * point
	var dx := relative.x - clampf(relative.x, 0.0, width)
	return dx * dx + relative.z * relative.z


func _touches_player(next: float) -> bool:
	var parent := get_parent_node_3d().global_transform
	var pose := parent * _pose(next)
	_clearance.transform = pose.translated_local(Vector3(width * 0.5, height * 0.5, 0.0))
	for hit in get_world_3d().direct_space_state.intersect_shape(_clearance, 2):
		var actor := hit.collider as Node3D
		if actor and _contact_distance(pose, actor.global_position) <= _contact_distance(global_transform, actor.global_position):
			return true
	return false


func _physics_process(delta: float) -> void:
	_elapsed = minf(_duration, _elapsed + delta)
	var proposed := lerpf(_from, _target, smoothstep(0.0, _duration, _elapsed))
	# Limit arc travel to 4 cm, including at the outer edge of a wide door.
	var parts := maxi(1, ceili(absf(proposed - angle) * width / 0.04))
	var previous := angle
	for i in range(1, parts + 1):
		var next := lerpf(previous, proposed, float(i) / parts)
		if _touches_player(next):
			if not is_open and absf(angle) > 0.005:
				_move_to(signf(angle) * deg_to_rad(swing_degrees))
			else:
				set_physics_process(false)
				is_open = not is_zero_approx(angle)
			blocked = true
			if is_instance_valid(_actor) and _actor.has_signal(&"message"):
				_actor.emit_signal(&"message", "Door obstructed")
			return
		angle = next
		transform = _pose(angle)
	if _elapsed >= _duration:
		set_physics_process(false)
