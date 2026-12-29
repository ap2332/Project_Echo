extends RefCounted
## South industrial strip. All coordinates are outside the yard fence.
var _st := SurfaceTool.new()
var _rng := RandomNumberGenerator.new()

func fit(site: Node3D) -> void:
	var facade := site.get_node_or_null("Fence_South/Finish") as MeshInstance3D
	if facade == null:
		return
	for i in facade.mesh.get_surface_count():
		if facade.mesh.surface_get_material(i).resource_name == "Far":
			var siding := ShaderMaterial.new()
			siding.shader = preload("res://shaders/materials/mill.gdshader")
			siding.set_shader_parameter("grime", preload("res://assets/decals/weather.png"))
			facade.set_surface_override_material(i, siding)
	_rng.seed = 38011
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Roof at 10.515 m. Group exhaust stacks along the production line.
	for x in [36.,37.4,48.2]:
		var base := Vector3(x,10.47,72.2)
		var end := base + Vector3.UP * (1.95 if x < 40 else 1.1)
		_rod(base,end,.28,.26,Color("927964"))
		_rod(end,end+Vector3.UP*.17,.42,.4,Color("454448"))
		_rod(base,base+Vector3.UP*.32,.56,.38,Color("565450"))
	for x in [33.4,39.,45.,50.6]:
		_rod(Vector3(x,1.,69.69),Vector3(x,10.35,69.69),.1,.1,Color("796759"))
	# Sparse growth between the two mature stands.
	for tree in [Vector3(34.6,-.32,54.2),Vector3(40.5,-.32,59.6),Vector3(18.2,-.32,53.)]:
		_limb(tree, Vector3(_rng.randf_range(-.55,.7),_rng.randf_range(3.6,5.),.2),.19,5)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = .89
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_st.set_material(mat)
	_st.generate_normals()
	var strip := MeshInstance3D.new()
	strip.mesh = _st.commit()
	strip.name = "SouthWorks"
	strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	strip.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	site.add_child(strip)

func _limb(start: Vector3, delta: Vector3, r: float, level: int) -> void:
	var end := start + delta
	_rod(start,end,maxf(r,.031),maxf(r*.68,.022),Color("615047").lightened(_rng.randf_range(0.,.14)))
	if level == 0:
		return
	var spin := _rng.randf_range(0.,TAU)
	for i in (3 if level >= 3 else 2):
		var angle := spin + i*2.4
		var out := Vector3(cos(angle),.28,sin(angle))
		var spread := _rng.randf_range(.13,.36) if i == 0 else _rng.randf_range(.59,1.05)
		var axis := (delta.normalized() + out*spread + Vector3.UP*.07).normalized()
		var reach := delta.length()*_rng.randf_range(.51,.81)
		_limb(end,axis*reach,r*(.72 if i == 0 else .56),level-1)

func _rod(a: Vector3, b: Vector3, r: float, tip: float, tint: Color) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var steps := 8 if r > .2 else 3
	_st.set_color(tint)
	for i in steps:
		var angle := TAU*i/steps
		var p := u*cos(angle)+v*sin(angle)
		angle += TAU/steps
		var q := u*cos(angle)+v*sin(angle)
		for point in [a+r*p,b+tip*p,b+tip*q,a+r*p,b+tip*q,a+r*q]:
			_st.add_vertex(point)
