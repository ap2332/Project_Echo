extends Control
## One focused row handles clicks, drags and keyboard input without popup windows.

const Art := preload("res://scripts/ui/field_style.gd")
const Options := preload("res://scripts/settings/options.gd")
const Prefs := preload("res://scripts/settings/preferences.gd")
const Bindings := preload("res://scripts/settings/bindings.gd")

signal activated(key: String)
signal edited(key: String, click: bool)
signal describe(key: String)

var key := ""
var _draft: Dictionary
var _label := ""
var _binding := false
var _slider := false
var _dragging := false
var _bounds := Vector2(0, 1)
var _rule := ""


func setup(id: String, draft: Dictionary, rect: Rect2, is_binding: bool) -> void:
	name = id.to_pascal_case()
	key = id
	_draft = draft
	_binding = is_binding
	_label = Bindings.NAMES[id] if is_binding else Options.LABELS[id]
	_slider = not is_binding and draft[id] is float
	_bounds = Prefs.FLOAT_BOUNDS.get(key, Vector2(0, 1))
	position = rect.position
	size = rect.size
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(grab_focus)
	focus_entered.connect(_on_focused)
	focus_exited.connect(queue_redraw)
	refresh()


func _on_focused() -> void:
	describe.emit(key)
	queue_redraw()


func refresh() -> void:
	_rule = Options.lock_reason(key, _draft)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _rule.is_empty() else Control.CURSOR_ARROW
	accessibility_name = _label + ", " + Options.format_value(key, _draft, _binding)
	accessibility_description = Options.HINTS.get(key, "") if _rule.is_empty() else _rule
	queue_redraw()


func _track() -> Rect2:
	return Rect2(size.x - 302, size.y * 0.5 - 2, 181, 4)


func _set_slider(x: float, click: bool) -> void:
	var track := _track()
	var u := clampf((x - track.position.x) / track.size.x, 0, 1)
	var value := lerpf(_bounds.x, _bounds.y, u)
	_draft[key] = snappedf(value, Options.DISCRETE_STEPS.get(key, 0.01))
	edited.emit(key, click)


func _step(direction: int) -> void:
	if _binding or key == "bindings":
		activated.emit(key)
	else:
		Options.step_value(_draft, key, direction)
		edited.emit(key, true)


func _gui_input(event: InputEvent) -> void:
	if not _rule.is_empty():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = false
		if event.pressed:
			grab_focus()
			var x: float = event.position.x
			if _slider and x >= _track().position.x - 9 and x <= _track().end.x + 9:
				_dragging = true
				_set_slider(x, true)
			else:
				_step(-1 if x > size.x - 370 and x < size.x - 176 else 1)
		accept_event()
	elif _dragging and event is InputEventMouseMotion:
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_set_slider(event.position.x, false)
		else:
			_dragging = false
		accept_event()
	elif event.is_action_pressed("ui_accept"):
		_step(1)
		accept_event()
	elif not _binding and key != "bindings":
		if event.is_action_pressed("ui_left", true):
			_step(-1)
			accept_event()
		elif event.is_action_pressed("ui_right", true):
			_step(1)
			accept_event()


func _draw() -> void:
	var hot := has_focus()
	var locked := not _rule.is_empty()
	var mid := roundf(size.y * 0.5)
	if hot:
		draw_rect(Rect2(Vector2.ZERO, size), Color(Art.ACCENT, 0.11))
		draw_rect(Rect2(0, 0, 3, size.y), Art.ACCENT)
	draw_line(Vector2(0, size.y), size, Art.LINE, 1.1)
	var name_color := Color(Art.DUST, 0.64) if locked else Art.PAPER
	var ink := (Art.ACCENT if hot else Art.DUST) if not locked else name_color
	var label_width := size.x - (171 if _binding else 372)
	Art.text(self, _label, Art.DISPLAY, 24, Rect2(19, 0, label_width, size.y), name_color)
	var value := Options.format_value(key, _draft, _binding)
	if _binding:
		var w := clampf(Art.width(value, Art.MONO, 16) + 22, 47, 165)
		Art.keycap(self, value, Rect2(size.x - w - 16, mid - 15, w, 30), ink)
	elif _slider:
		var ratio := inverse_lerp(_bounds.x, _bounds.y, _draft[key])
		var bar := _track()
		draw_rect(bar, Art.LINE)
		bar.size.x *= ratio
		draw_rect(bar, ink)
		draw_rect(Rect2(bar.end.x - 3, mid - 8, 6, 16), ink)
		Art.text(self, value, Art.MONO, 18, Rect2(size.x - 99, 0, 79, size.y), ink, HORIZONTAL_ALIGNMENT_RIGHT)
	elif _draft[key] is bool and key != "bodycam":
		var on: bool = _draft[key]
		var track := Rect2(size.x - 68, mid - 10, 48, 20)
		var fill := Art.ACCENT if on else Art.DUST
		draw_rect(track, Color(fill, 0.22))
		draw_rect(Rect2(track.position.x + (26 if on else 3), mid - 7, 19, 14), fill)
		Art.text(self, value, Art.MONO, 18, Rect2(size.x - 170, 0, 86, size.y), ink, HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		if not locked and key != "bindings":
			Art.chevron(self, Vector2(size.x - 298, mid), -1, ink, 6)
		if not locked:
			Art.chevron(self, Vector2(size.x - 26, mid), 1, ink, 6)
		Art.text(self, value, Art.MONO, 18, Rect2(size.x - 281, 0, 237, size.y), ink, HORIZONTAL_ALIGNMENT_CENTER)
