extends SceneTree

func _initialize() -> void:
	var rig = preload("res://scripts/camera/chest_rig.gd").new()
	rig.profile = preload("res://scripts/player/movement_profile.gd").new()
	var reference := Vector2.ZERO
	for hz in [24, 60, 120]:
		rig.shake = 0.
		assert(rig._advance_flex(Vector3.ONE,1./hz) == Vector2.ZERO)
		rig.shake = .55
		rig.foot_contact(1.,2.)
		for tick in range(hz/4):
			rig._advance_flex(Vector3.ZERO,1./hz)
		if hz == 24:reference = rig._flex
		assert(reference.length() > .001 and reference.distance_to(rig._flex) < .00001)
		for tick in hz:
			rig._advance_flex(Vector3.ZERO,1./hz)
		assert(rig._flex.length() < .0001)
		for tick in hz:
			rig.foot_contact(-1.,7.)
			assert(rig._advance_flex(Vector3.ONE*12.,1./hz).length() <= .05601)
		print("PASS flex at ",hz," Hz")
	rig.free()
	quit()
