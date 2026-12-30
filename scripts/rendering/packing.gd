extends RefCounted
## Discarded shipping materials. Coordinates follow the sorting floor in freight.py.
const KRAFT := Color("906344")
const PAPER := Color("c3bb9f")
const INK := Color("352c2a")
const BAND := Color("135350")
var _mesh := SurfaceTool.new()
var _has_cases := false
var _cases := SurfaceTool.new()
var _rng := RandomNumberGenerator.new()


func fit(site: Node3D) -> void:
	preload("res://scripts/rendering/mill.gd").new().fit(site)
	preload("res://scripts/rendering/render_loss.gd").new().fit(site)
	preload("res://scripts/rendering/plaster_flakes.gd").new().fit(site)
	preload("res://scripts/rendering/tread_edges.gd").new().fit(site)
	preload("res://scripts/rendering/slab_edge.gd").new().fit(site)
	preload("res://scripts/rendering/conduit.gd").new().fit(site)
	preload("res://scripts/rendering/fallen_plaster.gd").new().fit(site)
	_rng.seed = 746151
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cases.begin(Mesh.PRIMITIVE_TRIANGLES)
	_dress_rows(site)
	if _has_cases:
		var stock := MeshInstance3D.new()
		stock.name = "PickedCases"
		var kraft := ShaderMaterial.new()
		kraft.shader = preload("res://shaders/materials/picked.gdshader")
		kraft.set_shader_parameter("wear",preload("res://assets/decals/weather.png"))
		kraft.set_shader_parameter("fibres",preload("res://assets/textures/plywood/plywood_diff_1k.jpg"))
		_cases.set_material(kraft)
		stock.mesh = _cases.commit()
		stock.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		site.add_child(stock)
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
	_spalls()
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
	# Keep the landing independent of the warehouse visibility range.
	_mesh = SurfaceTool.new()
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_landing_chips()
	_tread_chips()
	_mesh.set_material(material)
	var chips := MeshInstance3D.new()
	chips.name = "LandingChips"
	chips.mesh = _mesh.commit()
	chips.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	chips.visibility_range_end = 18.
	site.add_child(chips)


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
				var picked := row == 2 and kind.begins_with("Pallet") and (absf(p.z-2.979)<.01 and p.y<1.5
						or absf(p.z-4.321)<.01 and absf(p.y-1.453)<.01)
				if picked:
					_partial_load(site,pose,0 if p.y<1. else (1 if p.z<4. else 2))
				else:
					loads.set_instance_transform(kept,pose)
					kept += 1
				if kind.begins_with("Pallet") and _rng.randf() < .51:
					_bind(pose, 1.022 if kind == "PalletA" else .951, picked)
			loads.visible_instance_count = kept
			node.multimesh = loads


func _bind(pose: Transform3D, height: float, cut: bool) -> void:
	var tint := BAND if _rng.randf() < .6 else Color("d1b57a")
	for side in [-1.,1.]:
		var x: float = side * _rng.randf_range(.16,.39)
		# Consume the same random sequence for untouched loads and floor litter.
		if cut:
			continue
		var width := pose.basis.x * .022
		var a := pose * Vector3(x,.109,-.427)
		var b := pose * Vector3(x,height,-.427)
		var c := pose * Vector3(x,height,.427)
		var d := pose * Vector3(x,.109,.427)
		_quad(a,b,b+width,a+width,tint)
		_quad(b,c,c+width,b+width,tint)
		_quad(c,d,d+width,c+width,tint)


# Use the same deck and orientation as the full loads. Local +Z faces the aisle.
func _partial_load(site: Node3D, frame: Transform3D, layout: int) -> void:
	if frame.basis.z.x < 0.:
		frame.basis = frame.basis.rotated(Vector3.UP,PI)
	_has_cases = true
	var deck := MeshInstance3D.new()
	deck.name = "PickDeck%d" % layout
	deck.mesh = preload("res://resources/geometry/prop_pallet.res")
	deck.transform = frame
	deck.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	site.add_child(deck)
	var base := frame.translated_local(Vector3.UP*.1415)
	# Rear cases rest on the deck, independently of the front stack.
	_case(base,Vector3(-.276,0,-.209),Vector3(.527,.54,.38),.018,Color("89613d"),2)
	if layout != 2:
		_case(base,Vector3(.272,0,-.204),Vector3(.516,.38,.377),-.028,Color("ae8455"),0)
	if layout == 0:
		_case(base,Vector3(-.238,0,.215),Vector3(.586,.354,.379),-.047,Color("9c7049"),1)
		_case(base,Vector3(-.246,.354,.215),Vector3(.496,.287,.328),.026,Color("b18b5d"),3)
		_case(base,Vector3(.307,0,.22),Vector3(.432,.227,.36),.058,Color("786044"),2)
	elif layout == 1:
		_case(base,Vector3(-.30,0,.213),Vector3(.443,.253,.382),.025,Color("a4815c"),0)
		_case(base,Vector3(-.30,.253,.21),Vector3(.407,.306,.34),-.02,Color("97653a"),2)
		_case(base,Vector3(.247,0,.216),Vector3(.542,.375,.353),-.065,Color("ac7847"),4)
	else:
		_case(base,Vector3(-.278,0,.21),Vector3(.517,.586,.369),.016,Color("b48a54"),1)
		_case(base,Vector3(.293,0,.14),Vector3(.447,.164,.50),.12,Color("967345"),3)
		_case(base,Vector3(.285,.164,.14),Vector3(.361,.131,.412),-.018,Color("c1a070"),0)


func _panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	var normal := (c-a).cross(b-a).normalized()
	_cases.set_normal(normal)
	_cases.set_color(tint)
	for point: Vector3 in [a,b,c,a,c,d]:
		var u := point.z if absf(normal.x) > .7 else point.x
		var v := point.z if absf(normal.y) > .7 else point.y
		_cases.set_uv(Vector2(u,-v))
		_cases.add_vertex(point)


# Darken the narrow contact band at the foot, with a lighter crease at the lid.
func _case(deck: Transform3D, offset: Vector3, size: Vector3, yaw: float, tint: Color, mark: int) -> void:
	var f := deck * Transform3D(Basis(Vector3.UP,yaw),offset)
	var x := f.basis.x*size.x*.5
	var z := f.basis.z*size.z*.5
	var h := f.basis.y*size.y
	var c := f.origin
	var corners := [c-x+z,c+x+z,c+x-z,c-x-z]
	for i in 4:
		var a: Vector3 = corners[i]
		var b: Vector3 = corners[(i+1)%4]
		var face := tint.darkened(.06*(i%3))
		_panel(a,a+h*.055,b+h*.055,b,face.darkened(.42))
		var crease := a.lerp(b,.035)
		_panel(a+h*.055,a+h*.965,crease+h*.965,crease+h*.055,face.darkened(.16))
		_panel(crease+h*.055,crease+h*.965,b+h*.965,b+h*.055,face)
		_panel(a+h*.965,a+h,b+h,b+h*.965,face.lightened(.08))
	_panel(c-x+z,c+x+z,c+x-z,c-x-z,tint.darkened(.72))
	var top := c+h
	if mark == 4:
		# One flap folds down. The other three rise away from the contents.
		var fold := top+z+z*.32-h*.57
		_panel(top-x+z,fold-x,fold+x,top+x+z,tint.darkened(.16))
		_panel(top+x-z,top-x-z,top-x-z*1.15+h*.6,top+x-z*1.15+h*.53,tint)
		for side in [-1.,1.]:
			var edge: Vector3 = x*side
			var tip := edge*1.13+h*.44
			_panel(top+edge-z,top+edge+z,top+tip+z*.94,top+tip-z,tint.lightened(.06))
		var inside := c+h*.78
		_panel(inside-x*.9-z*.89,inside+x*.9-z*.89,inside+x*.9+z*.89,inside-x*.9+z*.89,KRAFT.darkened(.35))
		return
	_panel(top-x-z,top+x-z,top+x+z,top-x+z,tint.lightened(.07))
	var tape := Color("b49769") if mark != 3 else Color("e2dcc3")
	var strip := x*.108
	top += f.basis.y*.001
	_panel(top-strip-z,top+strip-z,top+strip+z,top-strip+z,tape)
	var front := c+z+f.basis.z*.0015
	var lip := front+h
	_panel(lip-strip,lip+strip,lip+strip-h*.23,lip-strip-h*.19,tape.darkened(.11))
	if mark == 1 or mark == 3:
		var center := front+x*.43+h*.52
		var w := x*.34
		var v := f.basis.y*minf(.061,size.y*.29)
		_panel(center-w-v,center-w+v,center+w+v,center+w-v,PAPER)
		for j in 12:
			var bar := center+f.basis.z*.002+x*(.048*j-.27)
			var width := x*(.009+.006*(j%3))
			_panel(bar-v*.46,bar+v*.67,bar+width+v*.67,bar+width-v*.46,INK)
	if mark == 2 or mark == 1:
		# Pair of stencilled orientation arrows.
		var y := f.basis.y*.039
		for shift in [-.70,-.50]:
			var p: Vector3 = front+x*shift+h*.48
			_panel(p-y,p+y*.48,p+y*.48+x*.055,p-y+x*.055,INK)
			_panel(p-x*.055+y*.46,p+y*1.05,p+x*.052+y*1.05,p+x*.115+y*.46,INK)

# Broken render collects below the damp patches. Use the offcut mesh so that
# the chips cast shadows without another material, body or draw submission.
func _spalls() -> void:
	var colors := [Color("b8a78c"), Color("d6c9b2"), Color("837768"), Color("54758a")]
	for centre: Vector2 in [Vector2(19.63,10.42), Vector2(17.24,10.65), Vector2(26.18,10.52)]:
		var count := _rng.randi_range(38,83)
		for i in count:
			var size := .014 + .109*pow(_rng.randf(),3.)
			var x := centre.x + _rng.randfn(0.,.51)
			var z := centre.y - absf(_rng.randfn(0.,.054/size*.24))
			if absf(x-23.) < 2.82 or z < 8.4:
				continue
			var p := Vector3(x,.001,z)
			var tint: Color = colors[_rng.randi_range(0,3)]
			var tip := p + Vector3(.16,.28,-.08)*size
			var angle := _rng.randf_range(-PI,PI)
			var rim := PackedVector3Array()
			for k in 5:
				var a := angle + k*TAU/5.
				rim.append(p + Vector3(cos(a),0.,sin(a))*size*_rng.randf_range(.48,1.))
			for k in 5:
				var b := rim[k]
				var c := rim[(k+1)%5]
				_mesh.set_normal((c-tip).cross(b-tip).normalized())
				_mesh.set_color(tint)
				_mesh.add_vertex(tip)
				_mesh.set_color(tint.darkened(.35))
				_mesh.add_vertex(b)
				_mesh.add_vertex(c)


# Plaster fragments below the damaged landing wall. The skirting runs along Z.
func _landing_chips() -> void:
	for i in 54:
		var x := -20.19 - absf(_rng.randfn(.0,.32))
		var z := _rng.randfn(-10.02,.42)
		if z < -10.80 or z > -9.04 or x < -21.36:
			continue
		var radius := .008+.063*pow(_rng.randf(),3.)
		var p := Vector3(x,3.408,z)
		var tone := Color("c8bcac") if i%3 else Color("667875")
		var frame := Transform3D(Basis(Vector3.UP,_rng.randf_range(-PI,PI)),p)
		_strip(frame,radius*1.62,radius*_rng.randf_range(.45,1.18),radius*.17,tone.darkened(_rng.randf_range(.1,.48)))


# Chips accumulate beside the stringers. Leave the travel lane and the
# marked end treads clear. Each cluster rests on a single horizontal face.
func _tread_chips() -> void:
	var debris := RandomNumberGenerator.new()
	debris.seed = 147
	for step: int in [2,4,5,8,10,11,13,15,16,18,19]:
		var side := -1. if debris.randf()<.55 else 1.
		for i in debris.randi_range(4,12):
			var x := -23.+side*(1.30-.34*pow(debris.randf(),2.))
			var z := -3.-(step-1)*.30-debris.randf_range(.10,.24)
			var at := Vector3(x,step*.17+.0015,z)
			var size := .012+.075*pow(debris.randf(),2.)
			var tone := Color("bda88c") if i%3 else Color("50565a")
			var pose := Transform3D(Basis(Vector3.UP,debris.randf_range(-PI,PI)),at)
			_strip(pose,size,size*.58,size*.18,tone.darkened(debris.randf_range(.08,.48)))
