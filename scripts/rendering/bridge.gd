extends RefCounted
## Retrofit the glazed link without changing its baked mesh or collision shapes.
const SILL = preload("res://assets/materials/sill.tres")
const STEEL = preload("res://assets/materials/steel.tres")

static func fit(bridge: Node3D) -> void:
	var sun := bridge.get_node("../Weather/DiffuseSun") as DirectionalLight3D
	var structure: MeshInstance3D = bridge.get_node("Structure")
	for index in structure.mesh.get_surface_count():
		if structure.mesh.surface_get_material(index) == SILL:
			var deck := SILL.duplicate() as ShaderMaterial
			deck.set_shader_parameter("bridge_deck", true)
			deck.set_shader_parameter("to_sun", sun.global_basis.z.normalized())
			deck.set_shader_parameter("rough", 0.78)
			deck.set_shader_parameter("metal", 0.14)
			structure.set_surface_override_material(index, deck)

	# Deep exterior fins fixed to the seven existing south mullions.
	var fins := MultiMesh.new()
	fins.transform_format = MultiMesh.TRANSFORM_3D
	var blade := BoxMesh.new()
	blade.size = Vector3(0.104, 1.86, 0.51)
	blade.material = STEEL
	fins.mesh = blade
	fins.instance_count = 7
	for i in fins.instance_count:
		fins.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(-5.84 + i * 1.28, 1.84, 2.03)))
	var shade := MultiMeshInstance3D.new()
	shade.name = "SouthFins"
	shade.multimesh = fins
	shade.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	bridge.add_child(shade)

	var supports := StaticBody3D.new()
	supports.name = "FinSupports"
	supports.collision_mask = 2
	supports.set_meta(&"surface", "metal")
	bridge.add_child(supports)
	var hull := BoxShape3D.new()
	hull.size = blade.size
	for i in fins.instance_count:
		var section := CollisionShape3D.new()
		section.shape = hull
		section.transform = fins.get_instance_transform(i)
		supports.add_child(section)
