extends RefCounted
## One physical key or mouse button per action. Escape always exits a dialog.
## Negative codes identify mouse buttons without serializing InputEvent objects.

const NAMES := {
	"move_forward": "Move forward",
	"move_backward": "Move backward",
	"move_left": "Move left",
	"move_right": "Move right",
	"sprint": "Sprint",
	"slow": "Walk slowly",
	"crouch": "Crouch",
	"jump": "Jump",
	"lean_left": "Lean left",
	"lean_right": "Lean right",
	"interact": "Interact",
	"flashlight": "Flashlight",
	"fire": "Fire EC-7",
	"aim": "Aim",
	"inspect": "Inspect gear",
	"switch_gear": "Switch gear",
	"lower_gear": "Lower / raise gear",
	"bodycam": "Bodycam / clean view",
	"performance": "Performance readout",
	"screenshot": "Save screenshot",
	"pause": "Pause / resume"
}
const MOUSE_LABELS := {
	MOUSE_BUTTON_LEFT: "LMB",
	MOUSE_BUTTON_RIGHT: "RMB",
	MOUSE_BUTTON_MIDDLE: "MMB",
	MOUSE_BUTTON_XBUTTON1: "MOUSE 4",
	MOUSE_BUTTON_XBUTTON2: "MOUSE 5"
}


static func from_event(event: InputEvent) -> int:
	if event is InputEventKey:
		return event.physical_keycode if event.physical_keycode else event.keycode
	if event is InputEventMouseButton and event.button_index in MOUSE_LABELS:
		return -event.button_index
	return 0


static func label(code: int) -> String:
	if code < 0:
		return MOUSE_LABELS.get(-code, "")
	if code == KEY_ESCAPE:
		return "ESC"
	if code == KEY_CTRL:
		return "CTRL"
	if code == KEY_SPACE:
		return "SPACE"
	if DisplayServer.get_name() == "headless": return OS.get_keycode_string(code as Key)
	var local := DisplayServer.keyboard_get_keycode_from_physical(code as Key)
	return OS.get_keycode_string(local if local else (code as Key)).to_upper()


static func defaults() -> Dictionary:
	var bindings := {}
	for action in NAMES:
		var mapping: Dictionary = ProjectSettings.get_setting("input/" + action, {})
		var events: Array = mapping.get("events", [])
		assert(not events.is_empty(), "Missing project binding for %s" % action)
		bindings[action] = from_event(events[0])
	return bindings


static func valid(bindings: Dictionary) -> bool:
	if bindings.get("pause") != KEY_ESCAPE or bindings.size() != NAMES.size():
		return false
	var seen := {}
	for action in NAMES:
		var code: Variant = bindings.get(action)
		if not code is int or code == 0 or code in seen:
			return false
		if code < 0 and -code not in MOUSE_LABELS:
			return false
		if code > 0 and (code >= KEY_UNKNOWN or label(code).is_empty()):
			return false
		seen[code] = true
	return true


static func assign(bindings: Dictionary, action: String, code: int) -> String:
	# Swap occupied keys so rebinding never strands an action or changes two controls to one key.
	if action == "pause" or code == KEY_ESCAPE or code == 0 or bindings[action] == code:
		return ""
	var other: String = bindings.find_key(code) if bindings.has_all([action]) and code in bindings.values() else ""
	if not other.is_empty():
		bindings[other] = bindings[action]
	bindings[action] = code
	return other


static func apply(bindings: Dictionary) -> void:
	for action in bindings:
		var code: int = bindings[action]
		var binding: InputEvent
		if code < 0:
			var click := InputEventMouseButton.new()
			click.button_index = -code as MouseButton
			binding = click
		else:
			var key := InputEventKey.new()
			key.physical_keycode = code as Key
			binding = key
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, binding)
