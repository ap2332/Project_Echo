extends SceneTree
const Edges := preload("res://scripts/rendering/tread_edges.gd")
func _initialize() -> void:
	var site := Node3D.new()
	var stairs := Node3D.new()
	stairs.name = "Main_Stair"
	site.add_child(stairs)
	var item := MeshInstance3D.new()
	item.name = "Finish"
	stairs.add_child(item)
	var source: ArrayMesh = preload("res://resources/geometry/main_stair_details.res")
	item.mesh = source
	var builder := Edges.new()
	builder.fit(site)
	var mesh := item.mesh as ArrayMesh
	assert(mesh != source and mesh.get_surface_count()==source.get_surface_count())
	assert(source.surface_get_material(0)==Edges.SILL)
	for k in range(1,source.get_surface_count()):
		assert(mesh.surface_get_material(k-1)==source.surface_get_material(k))
	var surface := mesh.surface_get_arrays(mesh.get_surface_count()-1)
	var v: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = surface[Mesh.ARRAY_INDEX]
	var rows := {}
	for k in range(0,idx.size(),3):
		var a := v[idx[k]]
		var b := v[idx[k+1]]
		var c := v[idx[k+2]]
		var n := (c-a).cross(b-a)
		assert(n.length()>.000001)
		var center := (a+b+c)/3.
		var step := roundi(center.y/.17)
		assert(step >= 1 and step <= 20)
		if n.normalized().y>.8:
			rows[step] = true
		for p in [a,b,c]:
			assert(absf(p.x+23.)<1.442 and absf(p.y-step*.17)<.024)
			assert(absf(p.z+3.+(step-1)*.30)<.044)
		if Edges.BREAKS.has(step):
			var gap: Vector2 = Edges.BREAKS[step]
			assert(maxf(maxf(a.x,b.x),c.x)+23.<gap.x+.006 or minf(minf(a.x,b.x),c.x)+23.>gap.y-.016)
	assert(rows.size()==20)
	builder.fit(site)
	assert(item.mesh==mesh)
	site.free()
	print("PASS 20 treads, ",Edges.BREAKS.size()," gaps, ",idx.size()/3," triangles")
	quit()
