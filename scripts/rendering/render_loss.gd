extends RefCounted
## Local plaster layers on the stair side of the partitions in architecture.py.
const CELL := .019
const WIDTH := 82
const HEIGHT := 100
var _noise := FastNoiseLite.new()
var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _uv := PackedVector2Array()
var _indices := PackedInt32Array()


func fit(site: Node3D) -> void:
	_noise.seed = 144
	_noise.frequency = 1.
	_noise.fractal_octaves = 4
	_patch(-20.075, -10.02, 4.63, .31, .51)
	_patch(-25.925, -4.12, 1.26, .47, .26)
	_patch(-25.925, -9.78, 5.23, .27, .38)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = _vertices
	data[Mesh.ARRAY_NORMAL] = _normals
	data[Mesh.ARRAY_TEX_UV] = _uv
	data[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var plaster := ShaderMaterial.new()
	plaster.shader = preload("res://shaders/materials/render_loss.gdshader")
	plaster.set_shader_parameter("mineral", preload("res://assets/textures/concrete_wall_006/concrete_wall_006_diff_2k.jpg"))
	plaster.set_shader_parameter("weather", preload("res://assets/decals/weather.png"))
	mesh.surface_set_material(0, plaster)
	var skin := MeshInstance3D.new()
	skin.name = "StairPlaster"
	skin.mesh = mesh
	skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	skin.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	skin.visibility_range_end = 22.
	site.add_child(skin)


func _patch(x: float, z: float, y: float, width: float, height: float) -> void:
	var inward := signf(-23.-x)
	var first := _vertices.size()
	for j in HEIGHT:
		for i in WIDTH:
			var u := (i-WIDTH*.5)*CELL
			var v := (j-HEIGHT*.5)*CELL
			var a := _noise.get_noise_2d((u+z)*3.8, (v+y)*2.9)
			var b := _noise.get_noise_2d((u+z)*21., (v+y)*26.)
			# Small satellite chips follow the fracture to the lower right.
			var d := minf(Vector2((u+.14*v)/width,v/height).length(),
					Vector2((u-.33)/.15,(v+.38)/.16).length()+.27)
			# Delamination spreads along the boundary between the two paints.
			var seam := y+v-float(floor(y/3.4))*3.4-1.12
			var band := Vector2((u-.04)/.62,(seam+.044*a)/.064).length()
			var loss := clampf(.87-minf(d,band+.26)+1.07*a+.51*b, -.4, 1.)
			var rim := smoothstep(-.17,.06,loss)*(1.-smoothstep(.06,.28,loss))
			# The shader clips the outline. Keep all vertices slightly
			# above the original face to prevent depth conflicts.
			var offset := .0035+.0018*b+rim*(.013+.008*a)
			_vertices.append(Vector3(x+inward*offset, y+v, z+u))
			_normals.append(Vector3(inward,0.,0.))
			_uv.append(Vector2(loss, rim))
			if i == 0 or j == 0:
				continue
			var k := first+j*WIDTH+i
			if maxf(maxf(_uv[k].x,_uv[k-1].x),maxf(_uv[k-WIDTH].x,_uv[k-WIDTH-1].x)) < -.24:
				continue
			var left := k-1 if inward > 0. else k-WIDTH
			var right := k-WIDTH if inward > 0. else k-1
			_indices.append_array(PackedInt32Array([k,left,right,left,k-WIDTH-1,right]))
