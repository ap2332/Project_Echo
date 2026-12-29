extends RefCounted
## Replace only the exposed metal nosings on the north stair.
## Positions follow stair_run in architecture.py. The collision ramp stays intact.
const HALF := 1.441
const BREAKS := {3: Vector2(-1.06,-.84), 8: Vector2(.31,.47),
		11: Vector2(-.67,-.57), 14: Vector2(.71,1.09), 18: Vector2(-.34,-.08)}
const SILL := preload("res://assets/materials/sill.tres")
var _tool := SurfaceTool.new()


func fit(site: Node3D) -> void:
	var finish := site.get_node_or_null("Main_Stair/Finish") as MeshInstance3D
	if not finish:
		return
	var original := finish.mesh as ArrayMesh
	for i in original.get_surface_count():
		if original.surface_get_material(i) == SILL:
			var mesh := original.duplicate() as ArrayMesh
			mesh.surface_remove(i)
			append_edges(mesh)
			finish.mesh = mesh
			return


func append_edges(mesh: ArrayMesh) -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var metal := ShaderMaterial.new()
	metal.shader = preload("res://shaders/materials/tread_edges.gdshader")
	metal.set_shader_parameter("weather",preload("res://assets/decals/weather.png"))
	_tool.set_material(metal)
	for step in range(1,21):
		if BREAKS.has(step):
			var gap: Vector2 = BREAKS[step]
			_segment(step,-HALF,gap.x)
			_segment(step,gap.y,HALF)
		else:
			_segment(step,-HALF,HALF)
	_tool.index()
	_tool.commit(mesh)


func _section(step: int, x: float) -> PackedVector3Array:
	var y := step*.17
	var z := -3.-(step-1)*.30
	# A lifted end casts a narrow shadow over the exposed stone.
	var lift := 0.
	var cut := 0.
	if BREAKS.has(step):
		var gap: Vector2 = BREAKS[step]
		lift = .010*(1.-smoothstep(.0,.19,absf(x-gap.x)))
		cut = .014*(1.-smoothstep(.0,.055,minf(absf(x-gap.x),absf(x-gap.y))))
	var dent := .0028*pow(maxf(0.,sin(12.*x+step*2.7)),6.)
	var origin := Vector3(-23.+x,y,z)
	var top := .005+lift
	var lip := .006-dent
	return PackedVector3Array([
		origin+Vector3(cut*.24,top*.61,-.043),
		origin+Vector3(-cut,top,-.005),
		origin+Vector3(-cut,top-.003,lip),
		origin+Vector3(cut*.31,-.023+lift,lip),
		origin+Vector3(cut*.31,-.023+lift,-.001),
		origin+Vector3(cut*.24,-.001,-.043)])


func _segment(step: int, start: float, end: float) -> void:
	var count := ceili((end-start)/.09)
	var a := _section(step,start)
	for j in range(1,count+1):
		var b := _section(step,lerpf(start,end,float(j)/count))
		for k in 5:
			_face(a[k],b[k],b[k+1])
			_face(a[k],b[k+1],a[k+1])
		if j==1:
			_cap(a,true)
		if j==count:
			_cap(b,false)
		a = b


func _cap(p: PackedVector3Array, left: bool) -> void:
	for i in range(1,5):
		if left:
			_face(p[0],p[i+1],p[i])
		else:
			_face(p[0],p[i],p[i+1])


func _face(a: Vector3,b: Vector3,c: Vector3) -> void:
	_tool.set_normal((c-a).cross(b-a).normalized())
	for point in [a,b,c]:
		_tool.add_vertex(point)
