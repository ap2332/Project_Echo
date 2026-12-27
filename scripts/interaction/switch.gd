extends StaticBody3D
## The player uses the same line-of-sight query for breakers, switches and exhibits.

@export var title: String = "Lights"
@export_enum("switch", "power", "inspect") var kind: String = "switch"
@export var circuit: String
@export_multiline var description: String

var _lamps: Array[Node] = []


func _ready() -> void:
	add_to_group(&"echo_controls")


func _circuit() -> Array[Node]:
	if _lamps.is_empty():
		for fixture in get_tree().get_nodes_in_group(&"echo_fixtures"):
			if kind == "power" or fixture.circuit == circuit:
				_lamps.append(fixture)
	return _lamps


func interact_label() -> String:
	if kind == "inspect":
		return title
	var fixtures := _circuit()
	if fixtures.is_empty():
		return title
	var on: bool = fixtures[0].powered if kind == "power" else fixtures[0].requested
	return ("Turn off  ·  " if on else "Turn on  ·  ") + title


func interact(_actor: Node3D) -> Dictionary:
	if kind == "inspect":
		return {"text": description}
	var fixtures := _circuit()
	if fixtures.is_empty():
		return {"cue": "blocked", "text": "Circuit disconnected"}
	if kind == "power":
		var power: bool = not fixtures[0].powered
		for fixture in fixtures:
			fixture.set_power(power)
		return {"cue": "power", "text": "Power restored" if power else "Building power off"}
	if not fixtures[0].powered:
		return {"cue": "blocked", "text": "No power  ·  Check the main breaker"}
	var on: bool = not fixtures[0].requested
	for fixture in fixtures:
		fixture.set_circuit(on)
	return {"cue": "switch"}
