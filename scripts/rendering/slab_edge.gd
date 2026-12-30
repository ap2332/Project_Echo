extends RefCounted
## Cement facing and the fractured lower edge of the stair opening.
## The existing slab, navigation and lightmap geometry stay intact.
var _tool := SurfaceTool.new()
var _noise := FastNoiseLite.new()


func fit(site: Node3D) -> void:
	if not site.has_node("Main_Stair") or site.has_node("StairReveal"):
		return
	_noise.seed = 148
	_noise.frequency = 1.
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://shaders/materials/slab_edge.gdshader")
	finish.set_shader_parameter("weather",preload("res://assets/decals/weather.png"))
	finish.set_shader_parameter("stone",preload("res://assets/textures/concrete_wall_006/concrete_wall_006_diff_2k.jpg"))
	_tool.set_material(finish)
	# Traverse both sides and the return above the entrance. End at the top step.
	_run(Vector3(-24.5,3.4,-9.),Vector3.BACK,6.,0.)
	_run(Vector3(-24.5,3.4,-3.),Vector3.RIGHT,3.,6.)
	_run(Vector3(-21.5,3.4,-3.),Vector3.FORWARD,6.,9.)
	_tool.index()
	var skin := MeshInstance3D.new()
	skin.name = "StairReveal"
	skin.mesh = _tool.commit()
	skin.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	skin.visibility_range_end = 25.
	site.add_child(skin)


func _run(origin: Vector3, along: Vector3, span: float, start: float) -> void:
	var inward := Vector3.UP.cross(along)
	var count := roundi(span*40.)
	var last := PackedVector3Array()
	for i in range(count+1):
		var u := float(i)/40.
		var x := start+u
		var grit := _noise.get_noise_2d(x*17.,.81)
		var loss := smoothstep(.09,.49,_noise.get_noise_2d(x*.93,1.2)+grit*.28)
		var lip := .032+.001*grit
		var bottom := .284-.035*loss+(.002+.010*loss)*grit
		var inset := .029-.021*loss
		# A remnant of the deeper perimeter beam wraps the west corner.
		# Leave the middle broken away. The shorter east stub ends at the post.
		var seam := x+.044*grit+.087*_noise.get_noise_2d(x*4.,8.)
		var west := smoothstep(3.68,4.34,seam)*(1.-smoothstep(6.93,7.41,seam))
		var east := smoothstep(8.31,8.59,seam)*(1.-smoothstep(9.02,9.48,seam))
		var split := 1.-smoothstep(.028,.18,absf(seam-5.32))
		var depth := west*(.254-.132*split)+east*.117
		depth *= clampf(.88+.17*grit+.31*_noise.get_noise_2d(x*3.,5.),.51,1.21)
		bottom += depth
		var under := .085+depth*.61
		var p := origin+along*u
		var row := PackedVector3Array([p+inward*.002+Vector3.DOWN*.001,
			p+inward*lip+Vector3.DOWN*.016,
			p+inward*(lip-.003)+Vector3.DOWN*(bottom-.064-.021*grit),
			p+inward*inset+Vector3.DOWN*(bottom-.009),
			p+inward*.002+Vector3.DOWN*bottom,
			p-inward*under+Vector3.DOWN*.244])
		if i>0:
			for k in range(5):
				_tri(last[k],row[k],row[k+1],inward,along,start,origin)
				_tri(last[k],row[k+1],last[k+1],inward,along,start,origin)
		last = row


func _tri(a: Vector3,b: Vector3,c: Vector3,inward: Vector3,along: Vector3,start: float,origin: Vector3) -> void:
	var normal := (b-a).cross(c-a).normalized()
	_tool.set_normal(normal)
	for v: Vector3 in [a,c,b]:
		_tool.set_uv(Vector2(start+(v-origin).dot(along),3.4-v.y))
		_tool.set_uv2(Vector2((v-origin).dot(inward),v.z))
		_tool.add_vertex(v)
