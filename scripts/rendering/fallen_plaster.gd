extends RefCounted
## Thin paint flakes and broken render at the two feet of the stair partition.
## The clear route and collision floor in architecture.py stay unchanged.
var _rng := RandomNumberGenerator.new()
var _chips := SurfaceTool.new()
var _shade := SurfaceTool.new()


func fit(site: Node3D) -> void:
	if not site.has_node("Main_Stair") or site.has_node("FallenPlaster"):
		return
	_rng.seed = 1423
	for tool in [_chips,_shade]:
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plaster := ShaderMaterial.new()
	plaster.shader = preload("res://shaders/materials/fallen_plaster.gdshader")
	plaster.set_shader_parameter("weather",preload("res://assets/decals/weather.png"))
	_chips.set_material(plaster)
	var contact := StandardMaterial3D.new()
	contact.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	contact.vertex_color_use_as_albedo = true
	contact.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shade.set_material(contact)
	# Concentrate the coarse pieces below the leak. Foot traffic carries
	# finer particles along the threshold and out into the hall.
	_cluster(-24.96,-2.08,.34,.13,64,.146)
	_cluster(-24.53,-2.32,.39,.20,39,.084)
	_cluster(-24.28,-1.52,.22,.36,31,.044)
	_cluster(-21.17,-2.02,.32,.12,34,.069)
	_cluster(-21.73,-2.31,.29,.21,17,.033)
	var pile := MeshInstance3D.new()
	pile.name = "FallenPlaster"
	var mesh := _chips.commit()
	_shade.commit(mesh)
	pile.mesh = mesh
	pile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pile.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	pile.visibility_range_end = 19.
	site.add_child(pile)


func _cluster(x: float,z: float,sx: float,sz: float,count: int,scale: float) -> void:
	for i in count:
		var p := Vector3(_rng.randfn(x,sx),0.,_rng.randfn(z,sz))
		var r := .011+scale*pow(_rng.randf(),3.)
		var gap := absf(p.x+23.)-r
		if gap < .73 or gap+2.*r > 2.86 or p.z-r < -2.96:
			continue
		if gap+2.*r > 1.57 and p.z+r > -1.84:
			continue
		_chip(p,r)


func _chip(p: Vector3,r: float) -> void:
	var turn := _rng.randf()*TAU
	var ratio := _rng.randf_range(.32,.85)
	var height := .003+r*_rng.randf_range(.09,.46)
	var tint := Color(.51,.45,.35) if _rng.randf() < .62 else Color(.115,.205,.193)
	var count := _rng.randi_range(4,7)
	var base := PackedVector3Array()
	var top := PackedVector3Array()
	var shadow := PackedVector3Array()
	var hub := p+Vector3.UP*height
	for i in count:
		var angle := (i+_rng.randf_range(-.21,.21))*TAU/count
		var ray := Vector3(cos(angle),0.,sin(angle)*ratio).rotated(Vector3.UP,turn)
		ray *= r*_rng.randf_range(.64,1.)
		base.append(p+ray)
		top.append(p+ray*_rng.randf_range(.68,1.)+Vector3.UP*height*_rng.randf_range(.37,1.23))
		shadow.append(p+ray*1.8+Vector3.UP*.002)
	for i in count:
		var j := (i+1)%count
		_face(hub,top[i],top[j],tint)
		_face(top[i],base[i],base[j],Color(.25,.192,.129))
		_face(top[i],base[j],top[j],Color(.32,.26,.19))
		_shade.set_normal(Vector3.UP)
		_shade.set_color(Color(0,0,0,.88))
		_shade.add_vertex(p+Vector3.UP*.002)
		_shade.set_color(Color(0,0,0,0))
		_shade.add_vertex(shadow[i])
		_shade.add_vertex(shadow[j])


func _face(a: Vector3,b: Vector3,c: Vector3,tint: Color) -> void:
	_chips.set_normal((c-a).cross(b-a).normalized())
	_chips.set_color(tint)
	for v in [a,b,c]:
		_chips.set_uv(Vector2(v.x,v.z))
		_chips.add_vertex(v)
