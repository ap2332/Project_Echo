extends Control
## Draw on top of the live camera. Leave the right side of the site visible.

const Art := preload("res://scripts/ui/field_style.gd")
const Action := preload("res://scripts/ui/menu_button.gd")
const MAIN := {
	"start": "START DEMO", "settings": "SETTINGS", "controls": "CONTROLS", "quit": "QUIT"
}
const PAUSE := {
	"resume": "RESUME", "restart": "RESTART DEMO", "settings": "SETTINGS",
	"menu": "RETURN TO MAIN MENU", "quit": "QUIT"
}

signal chosen(action: String)

var paused := false
var heading_font := FontVariation.new()
var overline_font := FontVariation.new()
var navigation: Array[BaseButton] = []


func setup(is_paused: bool, initial_action := "") -> void:
	paused = is_paused
	name = "PauseMenu" if paused else "MainMenu"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heading_font.base_font = Art.DISPLAY
	heading_font.spacing_glyph = -3
	overline_font.base_font = Art.DISPLAY
	overline_font.spacing_glyph = 11
	var options: Dictionary = PAUSE if paused else MAIN
	for key in options:
		var button := Action.new()
		button.setup(options[key], key, Rect2(0, 0, 411, 65), Action.Kind.NAVIGATION)
		add_child(button)
		navigation.append(button)
		button.pressed.connect(chosen.emit.bind(key))
	for i in navigation.size():
		var button := navigation[i]
		var previous := navigation[i - 1]
		var next := navigation[(i + 1) % navigation.size()]
		button.focus_neighbor_top = button.get_path_to(previous)
		button.focus_neighbor_bottom = button.get_path_to(next)
		button.focus_previous = button.get_path_to(previous)
		button.focus_next = button.get_path_to(next)
	var index := maxi(0, options.keys().find(initial_action))
	navigation[index].grab_focus()
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var x := roundf(clampf(size.x * 0.07, 84, 150))
	var top := _origin_y() + (352 if paused else 416)
	for i in navigation.size():
		navigation[i].position = Vector2(x, top + 68 * i)
	queue_redraw()


func _origin_y() -> float:
	return roundf(size.y * 0.5 - 415.0)


func _draw() -> void:
	var x := roundf(clampf(size.x * 0.07, 84, 150))
	var y := _origin_y()
	var footer := size.y - 73
	var h := 65.0
	var alpha := 0.28 if paused else 0.055
	_scrim([0.0, x + 240.0, x + 555.0, x + 965.0, size.x],
		[0.925, 0.824, 0.515, alpha + 0.024, alpha], true)
	_scrim([0.0, 131.0, size.y - 204.0, size.y], [0.34, 0.0, 0.0, 0.53], false)
	Art.mark(self, Vector2(x + 6, h - 14), 1)
	Art.text(self, "CALDER FREIGHT", Art.MONO, 18, Rect2(x + 60, h - 18, 186, 36))
	draw_rect(Rect2(x + 243, h - 8, 1.4, 17), Color(Art.PAPER, 0.4))
	Art.text(self, "TERMINAL 03", Art.MONO, 18, Rect2(x + 264, h - 18, 167, 36), Art.DUST)
	if paused:
		Art.text(self, "PROJECT ECHO", Art.MONO, 18, Rect2(x, y + 112, 500, 32), Art.ACCENT)
		Art.text(self, "PAUSED", heading_font, 147, Rect2(x - 5, y + 124, 620, 175))
		Art.keycap(self, "ESC", Rect2(x, footer - 16, 58, 32))
		Art.text(self, "Resume", Art.MONO, 17, Rect2(x + 77, footer - 18, 201, 36))
	else:
		Art.text(self, "PROJECT", overline_font, 41, Rect2(x - 1, y + 104, 520, 60))
		Art.text(self, "ECHO", heading_font, 221, Rect2(x - 9, y + 101, 590, 279))
		var version := str(ProjectSettings.get_setting("application/config/version", ""))
		Art.text(self, "V" + version, Art.MONO, 17, Rect2(x, footer - 17, 108, 34), Art.DUST)
		draw_line(Vector2(x + 86, footer), Vector2(x + 158, footer), Art.LINE, 1.5)
		Art.text(self, "ENVIRONMENT DEMO", Art.MONO, 17,
				Rect2(x + 181, footer - 17, 253, 34), Art.DUST)
	var right := size.x - x
	var status := "PAUSED" if paused else "STANDBY"
	var chip := Rect2(right - 178, h - 21, 178, 42)
	draw_rect(chip, Color(Art.DARK, 0.74))
	Art.glyph(self, "camera", Vector2(right - 149, h), Art.PAPER)
	draw_circle(Vector2(right - 112, h), 4.5, Art.ACCENT, true, -1, true)
	Art.text(self, status, Art.MONO, 18, Rect2(right - 94, h - 18, 98, 36))
	Art.text(self, "15:30   /   OVERCAST", Art.MONO, 17,
			Rect2(right - 327, footer - 17, 327, 34), Art.PAPER, HORIZONTAL_ALIGNMENT_RIGHT)


func _scrim(edges: Array, alpha: Array, horizontal: bool) -> void:
	for i in edges.size() - 1:
		var p: Vector2 = Vector2.RIGHT * edges[i] if horizontal else Vector2.DOWN * edges[i]
		var q: Vector2 = Vector2.RIGHT * edges[i + 1] if horizontal else Vector2.DOWN * edges[i + 1]
		var extent := Vector2.DOWN * size.y if horizontal else Vector2.RIGHT * size.x
		var a := Color(Color("071113"), alpha[i])
		var b := Color(Color("071113"), alpha[i + 1])
		draw_polygon(PackedVector2Array([p, q, q + extent, p + extent]),
				PackedColorArray([a, b, b, a]))
