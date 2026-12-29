extends RefCounted
## Surface-mounted services on the stair side of the lobby partition.
const Z := -1.862
const STEEL := Color(.135,.16,.164)
const CLIP := Color(.32,.29,.21)
const RUBBER := Color(.045,.039,.033)
var _batch := SurfaceTool.new()


func fit(site: Node3D) -> void:
	if not site.has_node("Main_Stair") or site.has_node("StairServices"):
		return
	_batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://shaders/materials/conduit.gdshader")
	finish.set_shader_parameter("wear",preload("res://assets/decals/weather.png"))
	_batch.set_material(finish)
	# The lintel starts at 2.31 m. Keep all drops on the solid piers.
	for h: float in [2.71,2.83]:
		_rod(Vector3(-25.93,h,Z),Vector3(-20.07,h,Z),.034,STEEL)
	for x: float in [-25.61,-24.71,-23.37,-22.26,-20.46]:
		_box(Vector3(x,2.77,-1.818),Vector3(.071,.34,.06),RUBBER)
		for h: float in [2.71,2.83]:
			_rod(Vector3(x-.022,h,Z),Vector3(x+.022,h,Z),.046,CLIP)
	for x: float in [-25.22,-20.98]:
		_rod(Vector3(x,.02,Z),Vector3(x,2.67,Z),.031,STEEL)
		for h: float in [.37,1.47,2.33]:
			_box(Vector3(x,h,-1.846),Vector3(.108,.043,.122),CLIP)
		# A smaller replacement cover on the west pier. Keep the original backplate.
		var west := x < -23.
		var half := Vector2(.18,.164) if west else Vector2(.22,.205)
		var enamel := Color(.094,.164,.157) if west else Color(.21,.151,.086)
		_box(Vector3(x,2.76,-1.868),Vector3(.42,.39,.16),RUBBER)
		_box(Vector3(x,2.76,-1.96),Vector3(half.x*2.,half.y*2.,.036),enamel)
		if west:
			for row in 4:
				_box(Vector3(x,2.70+row*.041,-1.989),Vector3(.21,.018,.031),RUBBER)
		else:
			_box(Vector3(x+.046,2.84,-1.984),Vector3(.18,.074,.016),CLIP)
		for dx: float in [-1.,1.]:
			for dy: float in [-1.,1.]:
				_box(Vector3(x+dx*(half.x-.034),2.76+dy*(half.y-.034),-1.986),Vector3.ONE*.024,CLIP)
	for x: float in [-23.37,-22.26]:
		_box(Vector3(x,2.671,-1.899),Vector3(.036,.097,.05),CLIP)
	# Short spans between saddles, with a longer slack section at the left box.
	for span: Vector3 in [Vector3(-25.22,-23.37,.29),Vector3(-23.37,-22.26,.047),Vector3(-22.26,-20.98,.096)]:
		var last := Vector3(span.x,2.65,Z-.038)
		for i in range(1,17):
			var t := i/16.
			var p := Vector3(lerpf(span.x,span.y,t),2.65-4.*span.z*t*(1.-t),Z-.038)
			_rod(last,p,.015,RUBBER)
			last = p
	_batch.index()
	var run := MeshInstance3D.new()
	run.name = "StairServices"
	run.mesh = _batch.commit()
	run.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	run.visibility_range_end = 25.
	site.add_child(run)


func _box(at: Vector3,size: Vector3,tint: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_add(mesh,Transform3D(Basis.IDENTITY,at),tint)


func _rod(a: Vector3,b: Vector3,radius: float,tint: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 0
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = a.distance_to(b)+.002
	var axis := (b-a).normalized()
	_add(mesh,Transform3D(Basis(axis.cross(Vector3.BACK),axis,Vector3.BACK),(a+b)*.5),tint)


func _add(mesh: PrimitiveMesh,pose: Transform3D,tint: Color) -> void:
	var arrays := mesh.get_mesh_arrays()
	for i in arrays[Mesh.ARRAY_INDEX]:
		_batch.set_color(tint)
		_batch.set_normal(pose.basis*arrays[Mesh.ARRAY_NORMAL][i])
		var p: Vector3 = pose*arrays[Mesh.ARRAY_VERTEX][i]
		_batch.set_uv(Vector2(p.x+.63*p.z,p.y-.46*p.z))
		_batch.set_uv2(Vector2(p.x,p.y))
		_batch.add_vertex(p)
