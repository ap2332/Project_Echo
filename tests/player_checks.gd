extends SceneTree
## Run in a fixed physics clock with godot --headless --fixed-fps 60 --script tests/player_checks.gd

const Player = preload("res://scripts/player/controller.gd")
const PlayerScene = preload("res://scenes/player/player.tscn")
const Door = preload("res://scripts/interaction/door.gd")
const Switch = preload("res://scripts/interaction/switch.gd")
const Fixture = preload("res://scripts/interaction/fixture.gd")

var stage := Node3D.new()
var player: Player
var door: Door
var lamps: Array[Fixture] = []
var toggle: Switch
var breaker: Switch
var results: Array[Dictionary] = []
var steps: Array[String] = []
var events: Array[String] = []
var last_prompt := ""
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, passed: bool, value: Variant = "") -> void:
	var status := "PASS" if passed else "FAIL"
	print("%s %s  %s" % [status, name, value])
	results.append({"name": name, "status": status, "observed": str(value)})
	if not passed:
		failed += 1


func _shape(node: Node3D, dimensions: Vector3, offset := Vector3.ZERO) -> void:
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = dimensions
	shape.position = offset
	node.add_child(shape)


func _box(pos: Vector3, dimensions: Vector3, tag := "concrete", rotation := Basis.IDENTITY) -> void:
	var body := StaticBody3D.new()
	body.set_meta(&"surface", tag)
	body.transform = Transform3D(rotation, pos)
	_shape(body, dimensions)
	stage.add_child(body)


func _fixture(state: bool, circuit: String) -> void:
	var lamp := Fixture.new()
	lamp.circuit = circuit
	lamp.initially_on = state
	var light := OmniLight3D.new()
	light.name = "Light"
	var lens := MeshInstance3D.new()
	lens.name = "Emitter"
	lens.material_override = StandardMaterial3D.new()
	lamp.add_child(light)
	lamp.add_child(lens)
	stage.add_child(lamp)
	lamps.append(lamp)


func _control(kind: String, pos: Vector3) -> Switch:
	var control := Switch.new()
	control.kind = kind
	control.circuit = "Reception"
	control.description = "Log 014"
	control.position = pos
	control.collision_layer = 4
	_shape(control, Vector3(0.23, 0.27, 0.08))
	stage.add_child(control)
	return control


func _world() -> void:
	root.add_child(stage)
	_box(Vector3(0, -0.1, 0), Vector3(70.0, 0.2, 70.0))
	_box(Vector3(4, 1.40, -1.5), Vector3(2.0, 0.22, 3.0))
	_box(Vector3(8.05, 2, 0), Vector3(0.1, 4, 10))
	_box(Vector3(12, 0.073, -2), Vector3(2.0, 0.146, 4.0))
	var tilt := Basis(Vector3.RIGHT, atan2(3.4, 6.0))
	_box(Vector3(-4, 1.7, -3.0) - tilt.y * 0.11, Vector3(2.7, 0.22, sqrt(36 + 3.4 * 3.4)), "metal", tilt)
	_box(Vector3(-4, 3.30, -8), Vector3(2.7, 0.20, 4.0), "wood")
	door = Door.new()
	door.title = "Reception"
	door.position = Vector3(-0.575, 0.006, 6)
	door.collision_mask = 2
	_shape(door, Vector3(1.15, 2.2, 0.06), Vector3(0.575, 1.10, 0))
	stage.add_child(door)
	_fixture(true, "Reception")
	_fixture(true, "Reception")
	_fixture(false, "Warehouse")
	toggle = _control("switch", Vector3(2, 1.23, 6))
	breaker = _control("power", Vector3(3, 1.23, 6))
	_control("inspect", Vector3(4, 1.23, 6))
	_box(Vector3(5, 1.3, 6.23), Vector3(0.83, 2.6, 0.12))
	_control("inspect", Vector3(5, 1.23, 6))
	player = PlayerScene.instantiate()
	stage.add_child(player)
	player.stepped.connect(func(surface: String, _p: Vector3, _db: float) -> void: steps.append(surface))
	player.prompt_changed.connect(func(text: String) -> void: last_prompt = text)
	player.sound_requested.connect(func(cue: String, _p: Vector3, _db: float) -> void: events.append(cue))
	player.message.connect(func(text: String) -> void: events.append(text))
	player.set_active(true)
	player.configure({"camera_shake": 0.0})


func _ticks(n: int) -> void:
	for i in range(n):
		await physics_frame


func _go(x: float, z: float, toward: Vector3 = Vector3.FORWARD) -> void:
	var point := Vector3(x, 0.005, z)
	player.teleport_to(point, point + Vector3.UP * 1.475 + toward)
	await _ticks(4)


func _tap(action: String) -> void:
	await process_frame
	Input.action_press(action)
	await _ticks(2)
	Input.action_release(action)
	await _ticks(2)


func _motion_tests() -> void:
	await _go(0, 1)
	_check("spawn supported", player.is_on_floor() and absf(player.position.y) < 0.01, player.position.y)
	await _ticks(36)
	_check("no footsteps at rest", steps.is_empty(), steps.size())
	Input.action_press("move_forward")
	await _ticks(65)
	_check("walk speed", absf(player.horizontal_speed - 2.0) < 0.04, player.horizontal_speed)
	_check("distance-driven steps", steps.size() in [2, 3], steps.size())
	Input.action_press("sprint")
	await _ticks(45)
	_check("sprint speed", absf(player.horizontal_speed - 4.5) < 0.04, player.horizontal_speed)
	Input.action_release("sprint")
	Input.action_press("slow")
	await _ticks(37)
	_check("quiet walk speed", absf(player.horizontal_speed - 0.8) < 0.04, player.horizontal_speed)
	Input.action_release("slow")
	Input.action_press("crouch")
	await _ticks(29)
	_check("crouching speed", absf(player.horizontal_speed - 1.1) < 0.04, player.horizontal_speed)
	Input.action_release("move_forward")
	Input.action_release("crouch")
	await _ticks(31)
	_check("braking", player.horizontal_speed < 0.01, player.horizontal_speed)
	await _tap("jump")
	var peak := player.position.y
	for i in range(50):
		await physics_frame
		peak = maxf(peak, player.position.y)
	_check("jump and landing", peak > 0.38 and peak < 0.58 and player.is_on_floor(), peak)
	await _go(4, 0.72)
	Input.action_press("crouch")
	await _ticks(24)
	_check("smooth crouch height", is_equal_approx(player.get_node("Capsule").shape.height, 1.15), player.camera.global_position.y)
	Input.action_press("move_forward")
	await _ticks(91)
	Input.action_release("crouch")
	await _ticks(41)
	_check("low ceiling prevents standing", not player.can_stand() and player.crouch_amount >= 0.999, player.position)
	await _ticks(118)
	_check("automatic standing under clear headroom", player.crouch_amount < 0.01 and player.position.z < -3.5, player.position)
	Input.action_release("move_forward")
	await _go(12, 1)
	Input.action_press("move_forward")
	await _ticks(82)
	_check("small kerb", player.position.y > 0.13 and player.position.z < -1.0, player.position)
	Input.action_release("move_forward")
	await _go(-4, 1.2)
	Input.action_press("move_forward")
	await _ticks(319)
	_check("stair slope up", player.position.z < -6.5 and absf(player.position.y - 3.4) < 0.016, player.position)
	Input.action_release("move_forward")
	Input.action_press("move_backward")
	await _ticks(359)
	_check("stair slope down", player.position.z > 0.4 and absf(player.position.y) < 0.018, player.position)
	Input.action_release("move_backward")
	_check("surface routing", steps.has("wood") and steps.has("metal") and steps.has("concrete"), steps.size())
	_check("wetness field", player._contacts.wet_at(Vector3(-20.15, -0.12, 18.5)))
	await _go(0, 1)
	player.configure({"toggle_crouch": true, "toggle_sprint": true})
	await _tap("crouch")
	await _ticks(24)
	_check("toggle crouch", player.crouch_amount > 0.99)
	await _tap("crouch")
	await _ticks(21)
	Input.action_press("move_forward")
	await _tap("sprint")
	await _ticks(34)
	_check("toggle sprint", player.horizontal_speed > 4.45)
	Input.action_release("move_forward")
	player.configure({"toggle_crouch": false, "toggle_sprint": false})


func _view_tests() -> void:
	await _go(7.636, 0)
	player.configure({"fov": 108.0})
	var aspect := player.get_viewport().get_visible_rect().size.aspect()
	var hfov := rad_to_deg(2.0 * atan(tan(deg_to_rad(player.camera.fov * 0.5)) * aspect))
	_check("horizontal field of view", absf(hfov - 108.0) < 0.03, hfov)
	Input.action_press("lean_right")
	await _ticks(35)
	var side := player.camera.global_position.x
	_check("lean stops before wall", side > 7.79 and side < 7.892, side)
	Input.action_release("lean_right")
	await _ticks(30)
	_check("lean recovers", absf(player.camera.global_position.x - player.position.x) < 0.003)
	Input.action_press("lean_left")
	await _ticks(30)
	_check("opposite lean", player.camera.global_position.x < player.position.x - 0.3)
	Input.action_release("lean_left")
	await _ticks(33)
	var fov := player.camera.fov
	Input.action_press("aim")
	await _ticks(25)
	_check("aim narrows field of view", player.camera.fov < fov - 9.0, player.camera.fov)
	Input.action_release("aim")
	await _ticks(29)
	var rest := player.camera.global_position
	await _ticks(41)
	_check("shake zero", player.camera.global_position.distance_to(rest) < 0.0001, player.camera.global_position.distance_to(rest))
	player.configure({"camera_shake": 1.0})
	await _ticks(97)
	_check("breathing motion", player.camera.global_position.distance_to(rest) > 0.0001, player.camera.global_position.distance_to(rest))
	await _tap("flashlight")
	_check("torch on", player.flashlight.visible and player.flashlight.shadow_enabled and events.has("torch"), player.flashlight.light_energy)
	await _tap("flashlight")
	_check("torch off", not player.flashlight.visible)


func _interaction_tests() -> void:
	await _go(0, 8.42)
	_check("interaction reach", player.focused == null, last_prompt)
	await _go(0, 7.35)
	_check("closed door in focus", player.focused == door and last_prompt.contains("Open"), last_prompt)
	await _tap("interact")
	await _ticks(50)
	_check("hinge swings away", door.is_open and door.angle > 1.55 and events.has("open"), door.angle)
	Input.action_press("move_forward")
	await _ticks(40)
	Input.action_release("move_forward")
	await _ticks(13)
	var z := player.position.z
	_check("enter door sweep", absf(z - 6.0) < 0.28, z)
	door.interact(player)
	await _ticks(94)
	_check("door anti-pinch", door.is_open and door.angle > 1.54 and absf(player.position.z - z) < 0.012 and events.has("Door obstructed"), door.angle)
	Input.action_press("move_forward")
	await _ticks(55)
	Input.action_release("move_forward")
	_check("clear doorway", player.position.z < 4.61, player.position.z)
	door.interact(player)
	await _ticks(54)
	_check("door closes", not door.is_open and absf(door.angle) < 0.001, door.angle)
	await _go(0, 4.65, Vector3.BACK)
	await _tap("interact")
	await _ticks(54)
	_check("two-sided hinge", door.is_open and door.angle < -1.55, door.angle)
	await _go(2, 7.12, Vector3(0, -0.25, -1.12))
	_check("switch focus", player.focused == toggle, last_prompt)
	await _tap("interact")
	_check("local switch", not lamps[0].lit and not lamps[1].lit and not lamps[0].emitter.material_override.emission_enabled)
	await _tap("interact")
	_check("visible emitter follows light", lamps[0].lit and lamps[0].light.visible and lamps[1].emitter.material_override.emission_enabled)
	await _go(3, 7.12, Vector3(0, -0.25, -1.12))
	await _tap("interact")
	_check("power cut", not lamps[0].lit and not lamps[1].lit and not lamps[2].lit and not lamps[0].powered)
	toggle.interact(player)
	await _tap("interact")
	_check("power restoration remembers switches", lamps[0].lit and lamps[1].lit and not lamps[2].lit and lamps[0].powered)
	await _go(4, 7.12, Vector3(0, -0.25, -1.12))
	await _tap("interact")
	_check("inspect", events.has("Log 014"))
	await _go(5, 7.12, Vector3(0, -0.25, -1.12))
	_check("wall occludes interaction", not player.focused)
	player.set_active(false)
	var point := player.position
	Input.action_press("move_forward")
	await _ticks(30)
	_check("input disabled", point.is_equal_approx(player.position))
	Input.action_release("move_forward")
	player.set_active(true)


func _run() -> void:
	_world()
	await _motion_tests()
	await _view_tests()
	await _interaction_tests()
	var report := {"passed": results.size() - failed, "failed": failed, "checks": results}
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report="):
			var save := FileAccess.open(arg.trim_prefix("--report="), FileAccess.WRITE)
			if save:
				save.store_string(JSON.stringify(report, "  ") + "\n")
				save.close()
	print("PLAYER_CHECKS  ", report.passed, " passed  ", failed, " failed")
	quit(0 if failed == 0 else 1)
