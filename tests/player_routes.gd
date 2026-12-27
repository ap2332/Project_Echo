extends SceneTree
## Drive the production controller and check every room marker in the packed site.
## Each route starts with one spawn. No position changes are injected between stops.
## godot --headless --fixed-fps 60 --script tests/player_routes.gd

const Player = preload("res://scripts/player/controller.gd")
const PlayerScene = preload("res://scenes/player/player.tscn")
const Door = preload("res://scripts/interaction/door.gd")
const FLOOR := 3.4

var player: Player
var world: Node3D
var markers: Dictionary = {}
var reached: Array[String] = []
var results: Array[Dictionary] = []
var doors: Array[String] = []
var footsteps: Dictionary = {}
var failures: Array[String] = []
var group := ""
var distance := 0.0
var air_ticks := 0
var use_count := 0
var route_ok := true


func _initialize() -> void:
	_run.call_deferred()


func _record(name: String, passed: bool, info: String = "") -> void:
	var key := group + " / " + name
	var status := "PASS" if passed else "FAIL"
	print(status, "  ", key, "  ", info)
	results.append({"name": key, "status": status, "observed": info})
	if not passed:
		failures.append(key)


func _settle(count: int) -> void:
	for i in range(count):
		await physics_frame


func _begin(name: String, x: float, z: float, h: float) -> void:
	group = name
	route_ok = true
	for door in get_nodes_in_group(&"echo_doors"):
		door.reset_door()
	var start := Vector3(x, h + 0.017, z)
	player.teleport_to(start, start + Vector3.UP * 1.475 + Vector3.FORWARD)
	await _settle(8)
	_record("Spawn supported", player.is_on_floor() and absf(player.position.y - h) < 0.06, str(player.position))


func _walk(x: float, z: float, height: float, label := "") -> void:
	if not route_ok:
		return
	var target := Vector2(x, z)
	var start := player.position
	var offset := target - Vector2(start.x, start.z)
	var limit := ceili(60.0 * offset.length()) + 155
	var stalled := 0
	var longest_air := 0
	player.rotation.y = atan2(-offset.x, -offset.y)
	await _settle(3)
	Input.action_press("move_forward")
	for i in range(limit):
		var before := player.position
		if offset.length() <= 0.104:
			break
		player.rotation.y = atan2(-offset.x, -offset.y)
		if player.focused is Door and not player.focused.is_open:
			doors.append(str(player.focused.get_path()))
			Input.action_release("move_forward")
			await process_frame
			Input.action_press("interact")
			await _settle(2)
			Input.action_release("interact")
			await _settle(52)
			Input.action_press("move_forward")
		await physics_frame
		distance += player.position.distance_to(before)
		if not player.is_on_floor():
			longest_air += 1
			air_ticks = maxi(air_ticks, longest_air)
		else:
			longest_air = 0
		stalled = stalled + 1 if before.distance_to(player.position) < 0.0002 else 0
		if stalled >= 40:
			break
		offset = target - Vector2(player.position.x, player.position.z)
	Input.action_release("move_forward")
	await _settle(15)
	var observed := player.position
	var error := target.distance_to(Vector2(observed.x, observed.z))
	var good := error < 0.21 and absf(height - observed.y) < 0.126 and player.is_on_floor()
	if not good:
		_record("Blocked en route to %s" % Vector3(x, height, z), false, "Stopped at %s, facing %s" % [observed, str(player.focused)])
		route_ok = false
		return
	if label != "":
		_record(label, true, str(observed))
		if markers.has(label) and not reached.has(label):
			reached.append(label)


func _visit(label: String) -> void:
	var point: Vector3 = markers[label]
	await _walk(point.x, point.z, point.y - 0.035, label)


func _room(label: String, inside_x: float = INF) -> void:
	var point: Vector3 = markers[label]
	var x := point.x if is_inf(inside_x) else inside_x
	var h := point.y - 0.035
	await _walk(x, 0.0, h)
	if not is_inf(inside_x):
		await _walk(x, point.z, h)
	await _visit(label)
	if not is_inf(inside_x):
		await _walk(x, point.z, h)
	await _walk(x, 0, h)


func _stair_up() -> void:
	await _walk(-23, 0, 0)
	await _visit("Stair base")
	await _visit("Stair top")
	await _walk(-20.79, -9.84, FLOOR)
	await _walk(-20.79, -2.38, FLOOR)
	await _walk(-22.89, -2.38, FLOOR)
	await _walk(-22.89, 0.0, FLOOR, "Clear stairwell balustrade")


func _stair_down() -> void:
	await _walk(-22.9, 0.0, FLOOR)
	await _walk(-22.9, -2.36, FLOOR)
	await _walk(-25.21, -2.36, FLOOR)
	await _walk(-25.21, -9.86, FLOOR)
	await _visit("Stair top")
	await _visit("Stair base")
	await _walk(-23.0, 0.0, 0.0, "Return to ground floor")


func _arrival() -> void:
	await _begin("Arrival to loading bay", -22.0, 47.0, -0.12)
	if player.is_on_floor():
		reached.append("Entrance")
	await _visit("Parking")
	await _walk(-22.74, 18.61, -0.12)
	await _walk(-22.74, 9.0, 0.0, "Enter through left glass leaf")
	await _visit("Reception")
	await _visit("Lobby")
	await _stair_up()
	await _room("Board", -21.33)
	await _stair_down()
	await _visit("L1 corridor east")
	await _visit("Transfer")
	await _visit("Freight west")
	await _visit("Freight center")
	await _visit("Bay 23")


func _office_tour() -> void:
	await _begin("Office circuit", -22.74, 23.61, -0.12)
	await _walk(-22.74, 0, 0, "Direct walk from starting point")
	await _visit("L1 corridor west")
	for room in ["L1 Meeting  A", "Staff", "L1 Office  01", "L1 Kitchen", "Dispatch", "L1 WC  /  W", "L1 WC  /  M", "Janitor", "L1 Power"]:
		await _room(room)
	await _stair_up()
	await _visit("L2 corridor west")
	for room in ["L2 Files", "Director", "L2 Service", "L2 Studio", "Lounge", "L2 WC  /  W", "L2 WC  /  M"]:
		await _room(room)
	await _visit("L2 corridor east")
	await _visit("L2 corridor west")
	await _walk(-39.75, 0.0, FLOOR, "West emergency exit")
	await _walk(-39.75, 8.42, 0.0, "Outdoor stair descent")
	await _walk(-39.75, 14.6, -0.12, "Return to pavement")


func _east_and_bays() -> void:
	await _begin("Outdoor service track", 9, 17.11, -0.12)
	if player.is_on_floor():
		reached.append("Bay 9")
	await _walk(9, 8.7, 0, "Enter raised dock")
	await _walk(6.862, 8.7, 0)
	await _walk(6.862, 0, 0, "Pass rack end")
	await _visit("Freight center")
	await _walk(42.211, 0, 0)
	await _visit("Freight east")
	await _walk(46.13, -1.0, -0.12, "East emergency exit")
	await _walk(46.13, -21.27, -0.12)
	await _walk(-2.2, -21.27, -0.12)
	await _visit("Equipment")


func _gatehouse() -> void:
	await _begin("Gatehouse", -22, 47, -0.12)
	await _walk(-22, 41.34, -0.12)
	await _visit("Gatehouse")
	await _walk(-22, 41.34, -0.12, "Gatehouse exit")


func _run() -> void:
	world = load("res://scenes/world/calder.tscn").instantiate()
	root.add_child(world)
	for child in world.get_node("Waypoints").get_children():
		markers[child.get_meta("zone")] = child.global_position
	player = PlayerScene.instantiate()
	root.add_child(player)
	player.configure({"camera_shake": 0.55})
	player.stepped.connect(func(mat: String, _p: Vector3, _gain: float) -> void: footsteps[mat] = int(footsteps.get(mat, 0)) + 1)
	player.set_active(true)
	await _arrival()
	await _office_tour()
	await _east_and_bays()
	await _gatehouse()
	group = "Coverage"
	var missing: Array[String] = []
	for label: String in markers:
		if not reached.has(label):
			missing.append(label)
	_record("All packed waypoints reached", missing.is_empty(), str(missing))
	_record("Walking remains grounded", air_ticks <= 4, "Longest airborne interval %d ticks" % air_ticks)
	var report := {
		"passed": results.size() - failures.size(), "failed": failures.size(), "failures": failures,
		"checks": results, "waypoints": markers.size(), "visited": reached, "distance_m": snappedf(distance, 0.01),
		"doors_opened_by_action": doors, "footsteps": footsteps, "max_airborne_ticks": air_ticks
	}
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report="):
			var save := FileAccess.open(arg.trim_prefix("--report="), FileAccess.WRITE)
			if save:
				save.store_string(JSON.stringify(report, "  ") + "\n")
				save.close()
	print("ROUTE_CHECKS  ", report.passed, " passed  ", failures.size(), " failed  ", reached.size(), "/", markers.size(), " markers  ", report.distance_m, " m")
	quit(0 if failures.is_empty() else 1)
