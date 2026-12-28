extends SceneTree
## Run with godot --headless --script tests/cargo_support.gd after asset import.

class Survey extends "res://scripts/rendering/packing.gd":
	var cartons: Array[Dictionary] = []

	func _case(_deck: Transform3D, offset: Vector3, size: Vector3, yaw: float,
			_tint: Color, _mark: int) -> void:
		var points := PackedVector2Array()
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			var local: Vector2 = Vector2(size.x,size.z)*corner*.5
			points.append(Vector2(offset.x,offset.z) + local.rotated(-yaw))
		cartons.append({"points":points, "base":offset.y, "top":offset.y+size.y})


func _initialize() -> void:
	var site := Node3D.new()
	var survey := Survey.new()
	var total := 0
	var clearance := INF
	for layout in 3:
		survey.cartons.clear()
		survey._partial_load(site,Transform3D.IDENTITY,layout)
		for item in survey.cartons:
			total += 1
			var points: PackedVector2Array = item.points
			var supported: bool = is_zero_approx(item.base)
			for p in points:
				assert(absf(p.x) <= .59 and absf(p.y) <= .46, "Outside deck")
			assert((item.top+.1415)*.96 < 1.19, "Shelf clearance")
			for other in survey.cartons:
				if is_same(other,item):
					continue
				if is_equal_approx(item.base,other.top):
					var margin := _margin(points,other.points)
					if margin >= 0.:
						supported = true
						clearance = minf(clearance,margin)
				elif minf(item.top,other.top) - maxf(item.base,other.base) > .0001:
					assert(Geometry2D.intersect_polygons(points,other.points).is_empty(),
							"Carton overlap")
			assert(supported, "Unsupported corner")
	assert(total == 14)
	print("Cartons ",total,", minimum support margin in mm ",clearance*960.)
	site.free()
	quit()


func _margin(points: PackedVector2Array, base: PackedVector2Array) -> float:
	var distance := INF
	for i in 4:
		var edge := (base[(i+1)%4]-base[i]).normalized()
		for p in points:
			distance = minf(distance,edge.cross(p-base[i]))
	return distance
