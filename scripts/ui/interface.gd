extends CanvasLayer
## Public UI boundary. The main scene owns pause state, world lifetime and renderer settings.

const Prefs := preload("res://scripts/settings/preferences.gd")
const Bindings := preload("res://scripts/settings/bindings.gd")
const Menu := preload("res://scripts/ui/menu_screen.gd")
const PanelScreen := preload("res://scripts/ui/preferences_panel.gd")
const Hud := preload("res://scripts/ui/game_hud.gd")

signal command(action: String)
signal settings_changed(values: Dictionary)
signal ui_sound

var values: Dictionary
var _hud := Hud.new()
var _menu: Menu
var _panel: PanelScreen
var _paused := false
var _return_to := ""
var _settings_path := Prefs.PATH


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	values = Prefs.load_saved(_settings_path)
	Bindings.apply(values.bindings)
	Prefs.apply_display(values)
	add_child(_hud)
	_hud.visible = false


func _clear_menu() -> void:
	if is_instance_valid(_menu):
		_menu.hide()
		_menu.queue_free()
		_menu = null
	if is_instance_valid(_panel):
		_panel.hide()
		_panel.queue_free()
		_panel = null


func _show_menu(paused: bool, initial_action := "") -> void:
	_clear_menu()
	_hud.hide()
	_paused = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_menu = Menu.new()
	add_child(_menu)
	_menu.setup(paused, initial_action)
	_menu.chosen.connect(_on_command)


func show_main() -> void:
	_show_menu(false)


func show_pause() -> void:
	_show_menu(true)


func show_game() -> void:
	_clear_menu()
	_hud.show()
	_hud.set_prompt("", key_label("interact"))


func set_prompt(content: String) -> void:
	_hud.set_prompt(content, key_label("interact"))


func key_label(action: String) -> String:
	return Bindings.label(values.bindings[action]) if action in values.bindings else ""


func toast(content: String) -> void:
	_hud.toast(content)


func set_metrics(content: String) -> void:
	_hud.metrics = content
	_hud.queue_redraw()


func handle_escape() -> bool:
	if not is_instance_valid(_panel):
		return false
	_panel.go_back()
	return true


func is_rebinding() -> bool:
	return is_instance_valid(_panel) and not _panel.binding_target.is_empty()


func _input(event: InputEvent) -> void:
	if is_rebinding():
		get_viewport().set_input_as_handled()
		_panel.capture_input(event)


func _on_command(action: String) -> void:
	ui_sound.emit()
	if action in ["settings", "controls"]:
		_return_to = action
		_clear_menu()
		_panel = PanelScreen.new()
		add_child(_panel)
		_panel.setup(values, action == "controls")
		_panel.tick.connect(ui_sound.emit)
		_panel.closed.connect(_return_from_options)
		_panel.committed.connect(_apply)
	else:
		command.emit(action)


func _return_from_options() -> void:
	_show_menu(_paused, _return_to)


func _apply(draft: Dictionary) -> void:
	Prefs.apply_display(draft, values)
	values = draft.duplicate(true)
	Bindings.apply(values.bindings)
	_commit()
	_return_from_options()


func set_bodycam(enabled: bool) -> void:
	if values.bodycam == enabled:
		return
	values.bodycam = enabled
	_commit()


func _commit() -> void:
	var status := Prefs.save(values, _settings_path)
	if status != OK:
		push_warning("Could not save settings: %s" % error_string(status))
	settings_changed.emit(values)
