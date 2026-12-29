extends RefCounted
## Lifted fragments along the margins of the damp patch on the east wall.
const WALL := -20.075
var _tool := SurfaceTool.new()
var _noise := FastNoiseLite.new()


func fit(site: Node3D) -> void:
	if not site.has_node("Main_Stair") or site.has_node("LoosePlaster"):
		return
	_noise.seed = 1415
	_noise.frequency = 1.
	_noise.fractal_octaves = 3
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://shaders/materials/plaster_flakes.gdshader")
	finish.set_shader_parameter("weather", preload("res://assets/decals/weather.png"))
	finish.set_shader_parameter("stone", preload("res://assets/textures/concrete_wall_006/concrete_wall_006_diff_2k.jpg"))
	_tool.set_material(finish)
	# Coordinates in the wall plane (z, y). Widening fractures follow the joint.
	_trace(Vector2(-9.18,5.17),Vector2(-8.89,5.57),.114,.039)
	_trace(Vector2(-8.84,5.61),Vector2(-8.26,5.67),.086,.029)
	_trace(Vector2(-8.16,5.68),Vector2(-7.87,5.59),.048,.018)
	_trace(Vector2(-7.63,5.54),Vector2(-7.19,5.42),.059,.022)
	_trace(Vector2(-7.22,4.89),Vector2(-7.57,5.04),.083,.031)
	_trace(Vector2(-7.67,5.08),Vector2(-8.12,5.02),.039,.018)
	_trace(Vector2(-8.44,5.03),Vector2(-8.78,4.96),.071,.027)
	_trace(Vector2(-8.93,4.99),Vector2(-9.03,5.08),.040,.016)
	var skin := MeshInstance3D.new()
	skin.name = "LoosePlaster"
	skin.mesh = _tool.commit()
	skin.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	skin.visibility_range_end = 18.
	site.add_child(skin)


func _trace(a: Vector2, b: Vector2, width: float, lift: float) -> void:
	var along := a.direction_to(b)
	var inward := Vector2(along.y,-along.x)
	var steps := ceili(a.distance_to(b)/.009)
	var last := PackedVector3Array()
	for i in range(steps+1):
		var t := float(i)/steps
		var p := a.lerp(b,t)
		var coarse := _noise.get_noise_2dv(p*7.)
		var fine := _noise.get_noise_2dv(p*31.)
		var taper := .11+.89*smoothstep(0.,.18,minf(t,1.-t))
		# Limit slope changes so the return is not a row of spikes at grazing angles.
		var base := p+inward*(.053*coarse+.011*fine)
		var span := width*taper*maxf(.15,.76+.53*coarse+.24*fine)
		var adhesion := smoothstep(-.41,.14,_noise.get_noise_2dv(p*12.))
		var h := lift*taper*(.41+.21*coarse+.07*fine)*(.21+.79*adhesion)
		# Thin dark return runs under the lifted edge and into the original wall.
		var row := PackedVector3Array()
		for uv in [Vector2(-.48,-.002), Vector2(-.07,h*.24), Vector2(.36,h),
				Vector2(.56,h*.79), Vector2(.59,-.002)]:
			var q: Vector2 = base+inward*span*uv.x
			row.append(Vector3(WALL-uv.y,q.y,q.x))
		if i:
			for k in 4:
				_triangle(last[k],row[k],row[k+1],k)
				_triangle(last[k],row[k+1],last[k+1],k)
		last = row


func _triangle(a: Vector3, b: Vector3, c: Vector3, band: int) -> void:
	var n := (c-a).cross(b-a).normalized()
	for v in [a,b,c]:
		_tool.set_normal(n)
		_tool.set_uv(Vector2(band,WALL-v.x))
		_tool.add_vertex(v)
