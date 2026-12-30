extends SceneTree

func _initialize() -> void:
	var site := Node3D.new()
	var stair := Node3D.new()
	stair.name = "Main_Stair"
	site.add_child(stair)
	var generator := preload("res://scripts/rendering/fallen_plaster.gd").new()
	generator.fit(site)
	generator.fit(site)
	assert(site.get_child_count() == 2)
	var pile: MeshInstance3D = site.get_node("FallenPlaster")
	assert(pile.mesh.get_surface_count() == 2)
	var faces := pile.mesh.get_faces()
	for i in range(0,faces.size(),3):
		var v := faces[i]
		assert((faces[i+1]-v).cross(faces[i+2]-v).length() > 1e-9)
		for j in 3:
			var point := faces[i+j]
			assert(absf(point.x+23.) > .65 and point.y >= 0. and point.y < .11)
	site.remove_child(pile)
	generator.fit(site)
	assert(site.get_node("FallenPlaster").mesh.get_faces() == faces)
	print("Debris triangles ",faces.size()/3)
	pile.free()
	site.free()
	quit()
