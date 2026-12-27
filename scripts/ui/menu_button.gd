extends BaseButton
## A keyboard-accessible text row. Mouse and keyboard share one focus marker.

const Art := preload("res://scripts/ui/field_style.gd")
enum Kind { NAVIGATION, TAB, ACTION, PRIMARY }

var label := ""
var action := ""
var kind := Kind.NAVIGATION
var selected := false:
	set(value):
		selected = value
		queue_redraw()


func setup(title: String, key: String, rect: Rect2, style: int) -> void:
	name = key.to_pascal_case()
	label = title
	accessibility_name = title
	action = key
	kind = style
	position = rect.position
	size = rect.size
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_on_pointer_entered)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _on_pointer_entered() -> void:
	if not disabled and not has_focus():
		grab_focus()


func _draw() -> void:
	var hot := has_focus() and not disabled
	var rect := Rect2(Vector2.ZERO, size)
	var mid := roundf(size.y / 2)
	var bold := hot or kind == Kind.PRIMARY
	var ink := Art.DARK if bold else Art.PAPER
	if kind == Kind.TAB:
		if selected:
			draw_rect(rect, Color(Art.ACCENT, 0.13))
			draw_rect(Rect2(0, 0, 4, size.y), Art.ACCENT)
		elif hot:
			draw_rect(rect, Color(Art.PAPER, 0.08))
		if hot:
			Art.chevron(self, Vector2(size.x - 20, mid), 1, Art.ACCENT)
		Art.text(self, label, Art.DISPLAY, 26, Rect2(21, 0, size.x - 52, size.y),
				Art.ACCENT if selected else Art.PAPER)
		return
	if bold:
		var fill := Art.ACCENT
		if is_pressed():
			fill = fill.darkened(0.14)
		elif kind == Kind.PRIMARY and hot:
			fill = fill.lightened(0.23)
		draw_rect(rect, fill)
	elif kind == Kind.NAVIGATION:
		draw_line(Vector2(0, size.y), size, Art.LINE, 1.25)
	else:
		draw_rect(rect, Color(Art.PAPER, 0.06))
		draw_rect(rect, Art.LINE, false, 1.25)
	if kind == Kind.NAVIGATION:
		Art.glyph(self, action, Vector2(34, mid), ink if hot else Art.DUST)
		Art.text(self, label, Art.DISPLAY, 30, Rect2(70, -1, size.x - 116, size.y), ink)
		if hot:
			var p := Vector2(size.x - 29, mid)
			draw_line(p + Vector2(-17, 0), p + Vector2(4, 0), ink, 2.3)
			Art.chevron(self, p, 1, ink, 8)
	else:
		Art.glyph(self, action, Vector2(26, mid), ink)
		Art.text(self, label, Art.DISPLAY, 23, Rect2(50, 0, size.x - 55, size.y), ink)
