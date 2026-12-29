extends SceneTree

func _initialize() -> void:
	var site := Node3D.new()
	var builder = preload("res://scripts/rendering/render_loss.gd").new()
	builder.fit(site)
	var surface: Array = site.get_node("StairPlaster").mesh.surface_get_arrays(0)
	var points: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = surface[Mesh.ARRAY_INDEX]
	var peak := 0.
	var spans := [0,0,0]
	for i in range(0,indices.size(),3):
		var a := points[indices[i]]
		var b := points[indices[i+1]]
		var c := points[indices[i+2]]
		if (c-a).cross(b-a).x*signf(-23.-a.x)<=0.:
			site.free()
			push_error("Reversed or degenerate plaster face")
			quit(1)
			return
		for k in range(i,i+3):
			var p := points[indices[k]]
			var offset := 2.925-absf(p.x+23.)
			if offset <= 0. or offset > .03 or p.z < -10.85 or p.z > -3.2:
				site.free()
				push_error("Plaster outside wall clearance at "+str(p))
				quit(1)
				return
			peak = maxf(peak,offset)
			spans[0 if p.y<3.4 else (1 if p.x < -23. else 2)] += 1
	site.free()
	if spans.min() < 100 or peak < .01:
		quit(1)
		return
	print("PASS stair plaster ",indices.size()/3," triangles, peak ",peak," m, samples ",spans)
	quit()
