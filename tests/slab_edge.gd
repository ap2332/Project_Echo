extends SceneTree

func _initialize() -> void:
	var site := Node3D.new()
	var builder := preload("res://scripts/rendering/slab_edge.gd").new()
	builder.fit(site)
	assert(site.get_child_count() == 0)
	var stair := Node3D.new()
	stair.name = "Main_Stair"
	site.add_child(stair)
	builder.fit(site)
	builder.fit(site)
	assert(site.get_child_count() == 2)
	var skin := site.get_node("StairReveal") as MeshInstance3D
	assert(skin.mesh.get_surface_count() == 1)
	assert(skin.get_child_count() == 0)
	var data := skin.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var uv: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	assert(idx.size() == 18000)
	var low := 3.4
	for point in v:
		low = minf(low, point.y)
		assert(point.y > 2.79 and point.y < 3.4)
		if point.y < 3.07:
			assert(point.z > -5.58 and point.z < -2.9)
	assert(low < 2.91)
	for i in range(0,idx.size(),3):
		var a := v[idx[i]]
		var b := v[idx[i+1]]
		var c := v[idx[i+2]]
		var normal := (c-a).cross(b-a)
		assert(normal.length() > .000001)
		var along := (uv[idx[i]].x+uv[idx[i+1]].x+uv[idx[i+2]].x)/3.
		var inward := Vector3.RIGHT if along < 6. else (Vector3.FORWARD if along < 9. else Vector3.LEFT)
		# The final quad in each section returns under the slab.
		if i%30 >= 24:
			assert(normal.y < 0.)
		else:
			assert(normal.dot(inward) > 0.)
		assert(a.y < 3.4 and a.z >= -9.001 and a.z < -2.73)
		assert(absf(a.x+23.) < 1.78)
	print("6000 triangles, inward faces on three sides, no duplicate mesh")
	site.free()
	quit()
