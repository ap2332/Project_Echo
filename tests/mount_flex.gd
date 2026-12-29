extends SceneTree

func _initialize() -> void:
	var rig = preload("res://scripts/camera/chest_rig.gd").new()
	rig.profile = preload("res://scripts/player/movement_profile.gd").new()
	var reference := Vector2.ZERO
	var shoulder_reference := 0.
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
		# Rate independence, memory through a reversal, and a quiet stop.
		var dt: float = 1./hz
		for tick in hz/2:
			rig._shoulder_roll(1.,1.,dt)
		if hz == 24:
			shoulder_reference = rig._shoulder
		assert(shoulder_reference > .04 and absf(rig._shoulder-shoulder_reference) < .00001)
		assert(rig._shoulder_roll(-1.,1.,dt) > 0.)
		for tick in hz:
			assert(absf(rig._shoulder_roll(-80.,2.,dt)) <= .07801)
		for tick in hz*2:
			rig._shoulder_roll(0.,0.,dt)
		assert(absf(rig._shoulder) < .00001)
		rig._shoulder_roll(1.,1.,dt)
		rig.shake = 0.
		assert(rig._shoulder_roll(1.,1.,dt) == 0. and rig._shoulder == 0.)
		print("PASS flex at ",hz," Hz")
	rig.free()
	quit()
