extends Control
## Draft changes survive tab switches. Apply commits them together. Back discards them.

const Art := preload("res://scripts/ui/field_style.gd")
const Action := preload("res://scripts/ui/menu_button.gd")
const Row := preload("res://scripts/ui/setting_row.gd")
const Options := preload("res://scripts/settings/options.gd")
const Prefs := preload("res://scripts/settings/preferences.gd")
const Bindings := preload("res://scripts/settings/bindings.gd")
const ROW_H := 45
const ROWS := 11
const PAGE_W := 1120
const TAB_W := 254
const LEFT := TAB_W + 44
const COL_W := (PAGE_W - 44) / 2

signal closed
signal committed(draft: Dictionary)
signal tick

var draft: Dictionary
var tab := "Display"
var binding_target := ""
var _from_controls := false
var _controls := false
var _original: Dictionary
var _tip := ""
var _notice := ""
var _surface := Control.new()
var _tabs: Array[BaseButton] = []
var _rows: Array[Control] = []
var _footer: Array[BaseButton] = []
var _curtain: ColorRect


func setup(values: Dictionary, controls_only: bool) -> void:
	name = "Preferences"
	_original = values
	draft = values.duplicate(true)
	_from_controls = controls_only
	_controls = controls_only
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_surface.name = "Fields"
	_surface.size = Vector2(PAGE_W, 816)
	_surface.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_surface)
	resized.connect(_layout)
	_layout()
	_build_page()


func _layout() -> void:
	_surface.position = Vector2(roundf(clampf(size.x * 0.07, 84, 150)), roundf((size.y - 816) * 0.5))
	queue_redraw()


func _button(label: String, key: String, rect: Rect2, kind: int) -> BaseButton:
	var button := Action.new()
	button.setup(label, key, rect, kind)
	_surface.add_child(button)
	return button


func _clear(controls: Array) -> void:
	for node in controls:
		_surface.remove_child(node)
		node.queue_free()
	controls.clear()


func _build_page() -> void:
	_clear(_tabs)
	_clear(_footer)
	if not _controls:
		for title in Options.TABS:
			var button := _button(title.to_upper(), title,
					Rect2(0, 147 + _tabs.size() * 58, TAB_W, 54), Action.Kind.TAB)
			button.pressed.connect(_select_tab.bind(title, true))
			_tabs.append(button)
	var back := _button("BACK", "back", Rect2(0, 746, 153, 55), Action.Kind.ACTION)
	var restore := _button("RESET KEYS" if _controls else "RESET PAGE",
			"restart", Rect2(PAGE_W - 417, 746, 179, 55), Action.Kind.ACTION)
	var apply := _button("APPLY CHANGES", "apply", Rect2(PAGE_W - 221, 746, 221, 55), Action.Kind.PRIMARY)
	back.pressed.connect(go_back)
	restore.pressed.connect(_reset)
	apply.pressed.connect(_apply)
	_footer.assign([back, restore, apply])
	_select_tab(tab, false)


func _select_tab(next_tab: String, play_sound: bool) -> void:
	tab = next_tab
	_notice = ""
	_tip = ""
	if play_sound:
		tick.emit()
	_clear(_rows)
	for button in _tabs:
		button.selected = button.action == tab
	var keys: Array = Bindings.NAMES.keys() if _controls else Options.TABS[tab]
	for i in keys.size():
		var x := LEFT
		var width := PAGE_W - LEFT
		if _controls:
			x = 0 if i < ROWS else COL_W + 44
			width = COL_W
		var row := Row.new()
		row.setup(keys[i], draft, Rect2(x, 147 + (i % ROWS) * ROW_H, width, ROW_H), _controls)
		_surface.add_child(row)
		row.activated.connect(_activate)
		row.edited.connect(_preview)
		row.describe.connect(_describe)
		_rows.append(row)
	_route_focus()
	if _controls or play_sound:
		_rows[0].grab_focus()
	else:
		_tabs[Options.TABS.keys().find(tab)].grab_focus()
	queue_redraw()


func _route_focus() -> void:
	# Keep keyboard navigation local to a column. Tab also visits every actionable control.
	var order := _tabs + _rows + _footer
	for i in order.size():
		order[i].focus_next = order[i].get_path_to(order[(i + 1) % order.size()])
		order[i].focus_previous = order[i].get_path_to(order[i - 1])
	for i in _tabs.size():
		var button := _tabs[i]
		button.focus_neighbor_top = button.get_path_to(_tabs[i - 1] if i > 0 else _footer[0])
		button.focus_neighbor_bottom = button.get_path_to(_tabs[i + 1] if i + 1 < _tabs.size() else _footer[0])
		button.focus_neighbor_right = button.get_path_to(_rows[0])
	for i in _rows.size():
		var row := _rows[i]
		var end_of_column := (i % ROWS == ROWS - 1 or i + 1 == _rows.size())
		var upper: Control = _rows[i - 1] if i % ROWS > 0 else _footer[0]
		if i == 0 and not _controls:
			upper = _tabs[Options.TABS.keys().find(tab)]
		var lower: Control = _footer[2] if end_of_column else _rows[i + 1]
		row.focus_neighbor_top = row.get_path_to(upper)
		row.focus_neighbor_bottom = row.get_path_to(lower)
		if _controls:
			var peer := _rows[mini(i + ROWS, _rows.size() - 1) if i < ROWS else i - ROWS]
			row.focus_neighbor_left = row.get_path_to(peer)
			row.focus_neighbor_right = row.get_path_to(peer)
	for i in _footer.size():
		var button := _footer[i]
		button.focus_neighbor_top = button.get_path_to(_rows[-1] if i > 0 or _controls else _tabs[-1])
		button.focus_neighbor_bottom = button.get_path_to(_rows[0] if i > 0 or _controls else _tabs[0])


func _activate(key: String) -> void:
	tick.emit()
	if not _controls:
		_controls = true
		_build_page()
		return
	binding_target = key
	_curtain = ColorRect.new()
	_curtain.name = "Capture"
	_curtain.color = Color("061011e8")
	_curtain.mouse_filter = MOUSE_FILTER_STOP
	add_child(_curtain)
	_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_curtain.draw.connect(_draw_capture)
	_curtain.queue_redraw()


func _draw_capture() -> void:
	var top := roundf(size.y * 0.5)
	var label: String = Bindings.NAMES[binding_target].to_upper()
	Art.text(_curtain, "BIND CONTROL", Art.MONO, 17,
			Rect2(0, top - 142, size.x, 28), Art.ACCENT, HORIZONTAL_ALIGNMENT_CENTER)
	Art.text(_curtain, label, Art.DISPLAY, 68,
			Rect2(0, top - 99, size.x, 92), Art.PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	Art.text(_curtain, "Press a key or mouse button.", Art.MONO, 20,
			Rect2(0, top + 30, size.x, 40), Art.PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	Art.text(_curtain, "An assigned key swaps controls. Press Esc to cancel.", Art.MONO, 16,
			Rect2(0, top + 92, size.x, 36), Art.DUST, HORIZONTAL_ALIGNMENT_CENTER)


func capture_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var code := Bindings.from_event(event)
	if code == KEY_ESCAPE:
		_end_capture()
	elif code != 0 and code != KEY_UNKNOWN:
		var other := Bindings.assign(draft.bindings, binding_target, code)
		_notice = ""
		if not other.is_empty():
			_notice = "Swapped %s and %s." % [Bindings.NAMES[binding_target], Bindings.NAMES[other]]
		_end_capture()


func _end_capture() -> void:
	binding_target = ""
	_curtain.queue_free()
	_curtain = null
	_refresh()
	tick.emit()


func _preview(key: String, click: bool) -> void:
	_notice = ""
	if click:
		tick.emit()
	_refresh()
	_describe(key)


func _describe(key: String) -> void:
	_tip = Options.lock_reason(key, draft)
	if _tip.is_empty() and not _controls:
		_tip = Options.HINTS.get(key, "")
	queue_redraw()


func _refresh() -> void:
	for row in _rows:
		row.refresh()
	queue_redraw()


func _reset() -> void:
	var defaults := Prefs.defaults()
	if _controls:
		draft.bindings = defaults.bindings
	else:
		for key in Options.TABS[tab]:
			if key != "bindings":
				draft[key] = defaults[key]
	_notice = "Default controls restored." if _controls else "Default %s settings restored." % tab.to_lower()
	_refresh()
	tick.emit()


func _apply() -> void:
	if not Bindings.valid(draft.bindings):
		_notice = "Invalid key assignment. Reset the keys and try again."
		queue_redraw()
		return
	tick.emit()
	committed.emit(draft)


func go_back() -> void:
	if not binding_target.is_empty():
		_end_capture()
		return
	tick.emit()
	if _controls and not _from_controls:
		_controls = false
		_build_page()
		return
	closed.emit()


func _draw() -> void:
	var p := _surface.position
	var end := p.x + PAGE_W + 47.0
	var a := Color("091214f7")
	var b := Color("091214ed")
	var c := Color("09121465")
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(end, 0), Vector2(end, size.y),
			Vector2(0, size.y)]), PackedColorArray([a, b, b, a]))
	draw_polygon(PackedVector2Array([Vector2(end, 0), Vector2(size.x, 0), size, Vector2(end, size.y)]),
			PackedColorArray([b, c, c, b]))
	draw_set_transform(p)
	Art.mark(self, Vector2(5, 17), 0.8)
	Art.text(self, "PROJECT ECHO", Art.MONO, 16, Rect2(43, 9, 255, 37), Art.DUST)
	Art.text(self, "CONTROLS" if _controls else "SETTINGS", Art.DISPLAY, 67, Rect2(-2, 38, 492, 81))
	if _controls:
		Art.text(self, "Move the mouse to look around.", Art.MONO, 17,
				Rect2(LEFT, 59, PAGE_W - LEFT, 44), Art.DUST, HORIZONTAL_ALIGNMENT_RIGHT)
	elif _preset_modified():
		Art.text(self, "* Custom graphics", Art.MONO, 16,
				Rect2(PAGE_W - 292, 59, 292, 44), Art.DUST, HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(0, 132), Vector2(PAGE_W, 132), Art.LINE, 1)
	var tip := _notice if not _notice.is_empty() else _tip
	if tip.is_empty():
		tip = "Select a control to change its binding." if _controls else "Select a category to edit its settings."
	Art.text(self, tip, Art.MONO, 17, Rect2(1, 652, PAGE_W, 46), Art.DUST)
	draw_line(Vector2(0, 710), Vector2(PAGE_W, 710), Art.LINE, 1)
	if draft != _original:
		Art.text(self, "Unsaved changes", Art.MONO, 16, Rect2(181, 746, 286, 55), Art.ACCENT)


func _preset_modified() -> bool:
	return tab == "Graphics" and Options.Presets.modified(draft)
