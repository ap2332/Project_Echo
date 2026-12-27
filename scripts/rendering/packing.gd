extends RefCounted
## Discarded shipping materials. Coordinates follow the sorting floor in freight.py.
const KRAFT := Color("906344")
const PAPER := Color("c3bb9f")
const INK := Color("352c2a")
const BAND := Color("135350")
var _mesh := SurfaceTool.new()
var _rng := RandomNumberGenerator.new()


func fit(site: Node3D) -> void:
	_rng.seed = 746151
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_dress_rows(site)
	# Keep the central lane and the shutter paths clear.
	_carton(Vector3(18.73,.006,3.89), -.43)
	_carton(Vector3(26.81,.006,3.29), .81)
	_carton(Vector3(19.27,.006,8.77), .28)
	_carton(Vector3(31.94,.006,-7.13), -.73)
	_strap(Vector3(17.34,.008,2.43), .37)
	_strap(Vector3(19.71,.008,1.42), -.93)
	_strap(Vector3(25.97,.008,4.29), .81)
	_strap(Vector3(14.14,.008,6.97), -.39)
	for center in [Vector3(16.72,0,1.54), Vector3(18.66,0,5.23), Vector3(19.88,0,7.33),
			Vector3(26.29,0,2.23), Vector3(29.31,0,2.12), Vector3(14.55,0,-6.04)]:
		for i in _rng.randi_range(7,14):
			var offset := Vector3(_rng.randf_range(-.48,.48),.012+i*.0006,_rng.randf_range(-.65,.65))
			var frame := Transform3D(Basis(Vector3.UP, _rng.randf_range(-PI,PI)), center + offset)
			var size := _rng.randf_range(.045,.24)
			if i % 5 == 0:
				_label(frame, size)
			else:
				_strip(frame, size, size*_rng.randf_range(.09,.54), _rng.randf_range(.003,.024),
					KRAFT.darkened(_rng.randf_range(.05,.52)))
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = .87
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh.set_material(material)
	var debris := MeshInstance3D.new()
	debris.name = "PackingOffcuts"
	debris.mesh = _mesh.commit()
	debris.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	debris.visibility_range_end = 32.0
	debris.visibility_range_end_margin = 3.0
	debris.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	site.add_child(debris)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	_mesh.set_normal((c-a).cross(b-a).normalized())
	_mesh.set_color(tint)
	for point in [a,b,c,a,c,d]:
		_mesh.add_vertex(point)


func _strip(frame: Transform3D, length: float, width: float, curl: float, tint: Color) -> void:
	var x := frame.basis.x * length * .5
	var z := frame.basis.z * width * .5
	var p := frame.origin
	var crease := p + x*.52
	var tip := p + x + Vector3.UP*curl
	_quad(p-x-z, crease-z, crease+z, p-x+z, tint)
	_quad(crease-z, tip-z, tip+z, crease+z, tint.darkened(.13))


func _label(frame: Transform3D, size: float) -> void:
	_strip(frame, size, .64*size, .008, PAPER)
	for i in 9:
		var bar := frame.translated_local(Vector3(size*(i*.05-.38),.001,0))
		_strip(bar, size*_rng.randf_range(.009,.036), .36*size, 0., INK)


func _carton(anchor: Vector3, angle: float) -> void:
	var frame := Transform3D(Basis(Vector3.UP, angle), anchor)
	var w := _rng.randf_range(.39,.54)
	var tint := KRAFT.darkened(_rng.randf_range(.0,.23))
	_strip(frame, .78, w, .027, tint)
	for side in [-1,1]:
		for i in 2:
			var flap := frame.translated_local(Vector3(-.20+i*.30,0,side*(w*.5+.094)))
			flap.basis = flap.basis.rotated(Vector3.UP,-side*PI*.5)
			_strip(flap,.188,.295,_rng.randf_range(.011,.068),tint.darkened(.08*i))
	_strip(frame.translated_local(Vector3(0,.002,-.12)),.78,.048,.027,Color("ae8754"))
	_label(frame.translated_local(Vector3(-.122,.002,.052)),.204)


func _strap(anchor: Vector3, angle: float) -> void:
	var frame := Transform3D(Basis(Vector3.UP,angle),anchor)
	var previous := Vector3.ZERO
	var across := Vector3.ZERO
	for i in 33:
		var a := i*.179
		var pos := frame * Vector3(.52*cos(a),.048*pow(sin(2.*a),4.),.24*sin(a)+.044*cos(3.*a))
		var edge := frame.basis * Vector3(.011*cos(a),.006*sin(a),.011*sin(a))
		if i:
			_quad(previous-across,pos-edge,pos+edge,previous+across,BAND)
		previous = pos
		across = edge


# Leave selected upper slots open. Preserve the rack footprint and all floor loads.
func _dress_rows(site: Node3D) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for row in range(1,5):
		for node in site.get_node("Storage_Row_%02d" % row).get_children():
			var kind := str(node.get_meta("catalog", ""))
			if not node is MultiMeshInstance3D or kind not in ["PalletA","PalletB","BinStack","Wrap"]:
				continue
			var loads: MultiMesh = node.multimesh.duplicate()
			var kept := 0
			for i in loads.instance_count:
				var pose := loads.get_instance_transform(i)
				var p := pose.origin
				if p.y > 1.4 and (i+row+roundi(p.z*10)) % 5 == 0:
					continue
				pose.origin.x += _rng.randf_range(-.088,.088)
				if _rng.randf() < .48:
					pose.basis = pose.basis.rotated(Vector3.UP, PI)
				loads.set_instance_transform(kept,pose)
				kept += 1
				if kind.begins_with("Pallet") and _rng.randf() < .51:
					_bind(pose, 1.022 if kind == "PalletA" else .951)
			loads.visible_instance_count = kept
			node.multimesh = loads


func _bind(pose: Transform3D, height: float) -> void:
	var tint := BAND if _rng.randf() < .6 else Color("d1b57a")
	for side in [-1.,1.]:
		var x: float = side * _rng.randf_range(.16,.39)
		var width := pose.basis.x * .022
		var a := pose * Vector3(x,.109,-.427)
		var b := pose * Vector3(x,height,-.427)
		var c := pose * Vector3(x,height,.427)
		var d := pose * Vector3(x,.109,.427)
		_quad(a,b,b+width,a+width,tint)
		_quad(b,c,c+width,b+width,tint)
		_quad(c,d,d+width,c+width,tint)
