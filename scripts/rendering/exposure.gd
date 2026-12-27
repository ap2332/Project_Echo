extends RefCounted
## Meter the fraction of open sky near the view direction. No GPU readback.
var enabled := false
var gain := 1.0
var target := 1.0
var interval := 0.0

func adapt(dt: float) -> void:
	var rate := 6.0 if target < gain else 2.45
	gain = lerpf(gain, target, 1.0 - exp(-dt * rate))

func update(cam: Camera3D, torch: bool, dt: float) -> float:
	if not enabled:
		gain = 1.0
		interval = 0.0
		return gain
	interval -= dt
	if interval <= 0:
		interval = 0.1
		var space := cam.get_world_3d().direct_space_state
		var origin := cam.global_position
		var open := 0
		for ray in [Vector3.UP, Vector3(-.65,.32,-1), Vector3(.65,.32,-1), Vector3(0,.14,-1), Vector3(0,.85,-1)]:
			var direction: Vector3 = ray if ray == Vector3.UP else cam.global_basis * ray
			var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 38.0, 1)
			if space.intersect_ray(query).is_empty():
				open += 1
		target = lerpf(1.38, .84, open / 5.0)
		if torch:
			target = minf(target, 1.06)
	adapt(dt)
	return gain
