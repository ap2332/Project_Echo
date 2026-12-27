extends SceneTree
## Repeat the turn at the foot of the stairs at 24 fps, with or without Movie Maker.

func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	var game = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	var opts = game.ui.values.duplicate()
	opts.merge(preload("res://resources/quality_presets/presets.gd").LEVELS[2], true)
	game.configure(opts)
	game.ui.hide()
	var player = game.player
	player.teleport_to(Vector3(-23, 0.032, -2.37), Vector3(-23, 4.73, -9.73))
	var previous := 0.0
	var checks := []
	for frame in 112:
		var angle := 89.0 * (smoothstep(27.0, 45.0, frame) - smoothstep(68.0, 86.0, frame))
		player._pending_mouse.x += (angle - previous) / player._sensitivity
		previous = angle
		await process_frame
		var meter = game.exposure
		print("meter,", frame, ",", rad_to_deg(player.rotation.y), ",", meter.target, ",", meter.gain)
		if frame == 24 or frame == 108:
			checks.append(meter.target < 1.18 and meter.gain < 1.2)
		if frame == 65:
			checks.append(meter.target > 1.34 and meter.gain > 1.30)
	game.exposure.enabled = false
	checks.append(game.exposure.update(player.camera, false, 0.1) == 1.0)
	if checks.has(false) or checks.size() != 4:
		push_error("FAIL stairwell exposure: %s" % [checks])
		quit(1)
		return
	print("PASS window, wall, return and manual exposure")
	game.shutdown()
