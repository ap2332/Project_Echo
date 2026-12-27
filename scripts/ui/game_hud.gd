extends Control
## A clear view by default. Draw only requested context and performance information.

const Art := preload("res://scripts/ui/field_style.gd")
var key := ""
var prompt := ""
var notice := ""
var metrics := ""
var _remaining := 0.0


func _ready() -> void:
	name = "Context"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)


func set_prompt(content: String, binding: String) -> void:
	if content == prompt and binding == key:
		return
	prompt = content
	key = binding
	queue_redraw()


func toast(content: String) -> void:
	notice = content
	_remaining = 3.25
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining <= 0:
		notice = ""
		set_process(false)
	if _remaining < 0.35:
		queue_redraw()


func _draw() -> void:
	if not prompt.is_empty():
		var key_width := maxf(32, Art.width(key, Art.MONO, 17) + 18)
		var area := Vector2(key_width + 43 + Art.width(prompt, Art.MONO, 19), 49)
		var p := (Vector2(size.x * 0.5, size.y * 0.59) - area * 0.5).round()
		draw_rect(Rect2(p, area), Art.PLATE)
		Art.keycap(self, key, Rect2(p + Vector2(9, 9), Vector2(key_width, 31)), Art.ACCENT)
		Art.text(self, prompt, Art.MONO, 19,
				Rect2(p + Vector2(key_width + 23, 0), Vector2(area.x - key_width - 25, area.y)))
	if not notice.is_empty():
		var alpha := clampf(_remaining / 0.35, 0.0, 1.0)
		var w := minf(size.x - 64, Art.width(notice, Art.MONO, 18) + 46)
		var p := Vector2((size.x - w) * 0.5, size.y - 97).round()
		draw_rect(Rect2(p, Vector2(w, 49)), Color(Art.PLATE, alpha * 0.81))
		draw_rect(Rect2(p, Vector2(3, 49)), Color(Art.ACCENT, alpha))
		Art.text(self, notice, Art.MONO, 18, Rect2(p, Vector2(w, 49)),
				Color(Art.PAPER, alpha), HORIZONTAL_ALIGNMENT_CENTER)
	if not metrics.is_empty():
		var lines := metrics.split("\n")
		var max_width := 0.0
		for line in lines:
			max_width = maxf(max_width, Art.width(line, Art.MONO, 16))
		draw_rect(Rect2(24, 24, max_width + 32, 24 * lines.size() + 22), Art.PLATE)
		for i in lines.size():
			Art.text(self, lines[i], Art.MONO, 16, Rect2(40, 35 + i * 24, max_width + 8, 24),
					Art.ACCENT if i == 0 else Art.PAPER)
