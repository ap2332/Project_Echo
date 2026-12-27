extends SceneTree

var failed := false
var game
func _initialize():
	run.call_deferred()

func verify(label:String, result:bool):
	print("PASS " if result else "FAIL ",label)
	failed = failed or not result

func ticks(n:int):
	for i in n:
		await physics_frame

func trigger():
	Input.action_press("fire")
	await ticks(2)
	Input.action_release("fire")

func run():
	game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	var gear = game.gear
	var shot = gear.shot
	game.player.teleport_to(Vector3(-23,.032,-2.37),Vector3(-23,1,-6))
	await ticks(12)
	Input.action_press("fire")
	await ticks(2)
	verify("single report and flash", shot.count == 1 and shot.lamp.visible)
	verify("impact and kick", shot.impacts.size() == 1 and shot.kick.x > 0)
	verify("equipment bus",shot.voices[0].bus == &"Equipment")
	await ticks(30)
	Input.action_release("fire")
	verify("held input and recovery",shot.count == 1 and not shot.lamp.visible and shot.kick.length()<.001)
	gear._set_item(true)
	await trigger()
	verify("reader lock", shot.count == 1)
	gear._set_item(false)
	gear.lowered = true
	await trigger()
	verify("carry lock", shot.count == 1)
	gear.lowered = false
	await ticks(25)
	await trigger()
	await trigger()
	verify("cooldown", shot.count == 2)
	game.command("pause")
	await trigger()
	verify("pause lock",shot.count == 2)
	game.command("restart")
	await ticks(3)
	verify("reset",shot.count == 0 and shot.impacts.is_empty() and not shot.lamp.visible)
	gear._check = 1.0
	await trigger()
	verify("inspection lock",shot.count == 0)
	gear._check = 0.0
	gear.wall_response = 1.0
	await trigger()
	verify("wall lock",shot.count == 0)
	gear.wall_response = 0.0
	game.player.sprint_amount = 1.0
	await trigger()
	verify("sprint lock",shot.count == 0)
	var rig = game.player.camera.get_parent()
	rig.shake = 0.0
	await ticks(32)
	var baseline: Vector3 = rig.rotation
	await trigger()
	await ticks(2)
	verify("zero camera shake",shot.count == 1 and rig.rotation.is_equal_approx(baseline))
	game.command("menu")
	game.sound.shutdown()
	# Fixed FPS runs faster than the audio thread. Let it release stopped voices.
	var deadline := Time.get_ticks_msec() + 350
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(8)
		await process_frame
	quit(int(failed))
