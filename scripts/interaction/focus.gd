extends RefCounted
## A single interaction interface. Check the nearest surface first. Short
## auxiliary rays make small switches usable without a permanent crosshair.

var _query := PhysicsRayQueryParameters3D.new()


func _init() -> void:
	_query.collision_mask = 1 | 4


func _trace(space: PhysicsDirectSpaceState3D, travel: Vector3) -> Node3D:
	_query.to = _query.from + travel
	var hit := space.intersect_ray(_query)
	if hit.is_empty():
		return null
	var object := hit.collider as Node3D
	if object and object.has_method(&"interact") and object.has_method(&"interact_label"):
		return object
	return null


func find(camera: Camera3D, reach: float) -> Node3D:
	var space := camera.get_world_3d().direct_space_state
	var pose := camera.global_transform
	_query.from = pose.origin
	var forward := -pose.basis.z
	var item := _trace(space, forward * reach)
	if item:
		return item
	for axis in [pose.basis.x, pose.basis.y]:
		for sign_value in [-0.043, 0.043]:
			var direction: Vector3 = forward + axis * sign_value
			item = _trace(space, direction.normalized() * reach)
			if item:
				return item
	return null
