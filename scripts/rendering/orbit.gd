extends Area3D
## A floating arcade token. Only the optional effect query sees this layer.
const LAYER := 256
var center := Vector3.ZERO
var clock := 0.0
var flash := 0.0
var touches := 0
var rotor := Node3D.new()
var glow := StandardMaterial3D.new()
var halo := MeshInstance3D.new()

func _ready() -> void:
	collision_mask = 0
	monitoring = false
	center = position
	var shape := CollisionShape3D.new()
	var ball := SphereShape3D.new()
	ball.radius = .48
	shape.shape = ball
	add_child(shape)
	add_child(rotor)
	glow.emission_enabled = true
	glow.albedo_color = Color("257572")
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("1a343c")
	dark.metallic = .56
	dark.roughness = .28
	for i in 3:
		var hoop := MeshInstance3D.new() if i < 2 else halo
		var torus := TorusMesh.new()
		torus.inner_radius = [.36,.40,.25][i]
		torus.outer_radius = [.45,.43,.28][i]
		torus.rings = 48
		torus.ring_segments = 10
		torus.material = dark if i == 0 else glow
		hoop.mesh = torus
		hoop.rotation.x = PI*.5
		hoop.position.z = .058 if i == 1 else 0.
		rotor.add_child(hoop)
	var jewel := MeshInstance3D.new()
	var gem := BoxMesh.new()
	gem.size = Vector3.ONE*.19
	gem.material = glow
	jewel.mesh = gem
	jewel.rotation = Vector3(.59,.77,.74)
	rotor.add_child(jewel)
	enable(false)

func enable(on: bool) -> void:
	visible = on
	collision_layer = LAYER if on else 0
	set_physics_process(on)
	if not on:
		clock = 0.
		touches = 0
		flash = 0.
		position = center
	_animate()

func pulse() -> void:
	touches += 1
	flash = 1.

func _physics_process(delta: float) -> void:
	clock += delta
	flash = maxf(0.,flash-delta*1.7)
	_animate()

func _animate() -> void:
	var phase := clock*TAU/3.
	position = center + Vector3(1.55*sin(phase), .19*sin(phase*2.), .22*cos(phase))
	rotor.rotation = Vector3(.16*sin(phase),.36*cos(phase),clock*.91)
	rotor.scale = Vector3.ONE*(1.-.24*flash)
	halo.rotation.y = clock*2.3 + flash*TAU
	halo.scale = Vector3.ONE*(1.+2.5*flash)
	glow.emission = Color("39f7ec").lerp(Color("ff8525"),smoothstep(.12,.64,flash))
	glow.emission_energy_multiplier = 1.7 + 4.2*flash
