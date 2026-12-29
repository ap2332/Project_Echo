extends SceneTree
## Check the footprint, front winding and depth without rendering a level.
func _initialize() -> void:
	var site := Node3D.new()
	var stair := Node3D.new()
	stair.name = "Main_Stair"
	site.add_child(stair)
	var layer := preload("res://scripts/rendering/plaster_flakes.gd").new()
	layer.fit(site)
	layer.fit(site)
	var skin: MeshInstance3D = site.get_node("LoosePlaster")
	var verts := skin.mesh.get_faces()
	var bounds := skin.mesh.get_aabb()
	var bad_faces := 0
	for i in range(0,verts.size(),3):
		var n := (verts[i+2]-verts[i]).cross(verts[i+1]-verts[i])
		if not n.is_finite() or n.length_squared()<1e-18 or (i%24 < 18 and n.x >= 0.):
			bad_faces += 1
	print("Triangles ",verts.size()/3,", bounds ",bounds,", invalid ",bad_faces)
	var valid := site.get_child_count()==2 and bad_faces==0 and verts.size()>0
	valid = valid and bounds.position.x < layer.WALL-.02 and bounds.end.x > layer.WALL
	site.free()
	quit(0 if valid else 1)
