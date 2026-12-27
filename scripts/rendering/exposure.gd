extends RefCounted
## Meter sky and visible exterior glazing. No GPU readback.
const OPEN_GAIN := 0.74
var enabled := false
var gain := 1.0
var target := 1.0
var interval := 0.0

func adapt(dt: float) -> void:
	var rate := 6.0 if target < gain else 2.45
	gain = lerpf(gain, target, 1.0 - exp(-dt * rate))

func update(cam: Camera3D, torch: bool, dt: float) -> float:
	if not enabled:
		target = 1.0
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
		target = lerpf(1.38, OPEN_GAIN, open / 5.0)
		if open < 5:
			var coverage := _pane_coverage(cam, space)
			target = maxf(OPEN_GAIN, target * pow(2.0, -0.4 * coverage))
		if torch:
			target = minf(target, 1.06)
	adapt(dt)
	return gain

# Sample the central field with the current projection, including ADS zoom.
# Only the first surface counts. Interior partitions and opaque cover stay dark.
func _pane_coverage(cam: Camera3D, space: PhysicsDirectSpaceState3D) -> float:
	var size := cam.get_viewport().get_visible_rect().size
	var origin := cam.global_position
	var hits := 0
	var query := PhysicsRayQueryParameters3D.create(origin, origin, 1)
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			var uv := Vector2(0.5 + x * 0.05, 0.5 + y * 0.045)
			query.to = origin + cam.project_ray_normal(size * uv) * 38.0
			var hit := space.intersect_ray(query)
			if hit.is_empty() or not hit.collider is StaticBody3D:
				continue
			var body: StaticBody3D = hit.collider
			var owner := body.shape_find_owner(hit.shape)
			var node := body.shape_owner_get_owner(owner)
			if node and node.get_meta(&"daylight_pane", false):
				hits += 1
	return smoothstep(0.0, 4.0, float(hits))
