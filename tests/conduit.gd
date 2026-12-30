extends SceneTree


func _initialize() -> void:
	var site := Node3D.new()
	var stair := Node3D.new()
	stair.name = "Main_Stair"
	site.add_child(stair)
	for i in 2:
		preload("res://scripts/rendering/conduit.gd").new().fit(site)
	assert(site.get_child_count()==2)
	var run: MeshInstance3D = site.get_node("StairServices")
	assert(run.mesh.get_surface_count()==1 and run.get_child_count()==1)
	var lamp := run.get_node("WorkLight") as SpotLight3D
	assert(lamp.shadow_enabled and lamp.position.x > -21.5)
	assert(lamp.get_meta("casts_shadow",false))
	assert((-lamp.basis.z).dot(Vector3.RIGHT) > .6)
	var points := run.mesh.get_faces()
	for i in range(0,points.size(),3):
		var a := points[i]
		assert((points[i+1]-a).cross(points[i+2]-a).length()>1e-8)
		for v in [a,points[i+1],points[i+2]]:
			assert(v.y>2.31 or abs(v.x+23.)>1.6)
			if v.z < -3.:
				assert(v.x > -20.45 and v.x < -20.04 and v.y > 2.18)
			else:
				assert(v.z>=-2.01 and v.z<=-1.77)
	print("Stair service triangles ",points.size()/3)
	site.free()
	quit()
