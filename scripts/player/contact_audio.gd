extends RefCounted
## A surface is sampled only when a foot lands. Dry asphalt and puddles share
## the catchment field used by the physical ground shader.

const WET_FIELD = preload("res://assets/decals/catchment.png")
var _ground := PhysicsRayQueryParameters3D.new()
var _rain: Image


func _init() -> void:
	_ground.collision_mask = 1
	_rain = WET_FIELD.get_image()
	if _rain and _rain.is_compressed():
		_rain.decompress()


func wet_at(point: Vector3) -> bool:
	if not _rain or _rain.is_empty():
		return false
	var uv := Vector2(point.x / 120.0, point.z / 100.0) + Vector2(0.5, 0.5)
	var pixel := Vector2i(uv * Vector2(_rain.get_size())).clampi(0, 2147483647)
	pixel = pixel.min(_rain.get_size() - Vector2i.ONE)
	return _rain.get_pixelv(pixel).r > 0.53


func sample(space: PhysicsDirectSpaceState3D, foot: Vector3) -> String:
	_ground.from = foot + Vector3.UP * 0.27
	_ground.to = foot - Vector3.UP * 0.48
	var ground := space.intersect_ray(_ground)
	if ground.is_empty():
		return "concrete"
	var material: String = ground.collider.get_meta(&"surface", "concrete")
	if (material == "asphalt" or (material == "concrete" and foot.y < 0.12 and foot.z > 11.2)) and wet_at(ground.position):
		return "wet"
	return material
