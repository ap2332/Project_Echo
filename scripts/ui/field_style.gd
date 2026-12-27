extends RefCounted
## Shared palette, type and line art for the recorder and its controls.

const DISPLAY: Font = preload("res://assets/fonts/barlow_condensed_semibold.ttf")
const MONO: Font = preload("res://assets/fonts/plex_mono_medium.ttf")
const PAPER := Color("f0f0e9")
const DUST := Color("aeb9b8")
const DARK := Color("111718")
const ACCENT := Color("ffab58")
const LINE := Color(0.86, 0.91, 0.9, 0.19)
const PLATE := Color(0.025, 0.048, 0.055, 0.81)


static func text(item: CanvasItem, content: String, font: Font, pixels: int,
		area: Rect2, color: Color = PAPER, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var baseline := (area.size.y - font.get_height(pixels)) * 0.5 + font.get_ascent(pixels)
	var pos := (area.position + Vector2.DOWN * baseline).round()
	item.draw_string(font, pos, content, align, area.size.x, pixels, color)


static func width(content: String, font: Font, pixels: int) -> float:
	return ceilf(font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x)


static func keycap(item: CanvasItem, content: String, area: Rect2, ink := PAPER) -> void:
	item.draw_rect(area, Color(ink, 0.08))
	item.draw_rect(area, Color(ink, 0.48), false, 1.25)
	text(item, content, MONO, 16, area, ink, HORIZONTAL_ALIGNMENT_CENTER)


static func mark(item: CanvasItem, origin: Vector2, scale: float, color := ACCENT) -> void:
	# Three cut bars form an E on the identification plate.
	for i in 3:
		var p := origin + Vector2(-2.25 * i, 10.0 * i) * scale
		var w := (30.0 if i != 1 else 21.0) * scale
		item.draw_colored_polygon(PackedVector2Array([
			p, p + Vector2(w, 0), p + Vector2(w - 1.55 * scale, 7 * scale),
			p + Vector2(-1.55, 7) * scale
		]), color)


static func chevron(item: CanvasItem, at: Vector2, sign_x: int, ink: Color, radius := 5.0) -> void:
	var v := Vector2(sign_x * radius * 0.51, radius)
	item.draw_polyline(PackedVector2Array([
		at - v, at + Vector2(v.x, 0), at + Vector2(-v.x, v.y)
	]), ink, 2.2, true)


static func glyph(item: CanvasItem, code: String, at: Vector2, ink: Color) -> void:
	const LINE_WIDTH := 2.15
	match code:
		"start", "resume":
			item.draw_colored_polygon(PackedVector2Array([
				at + Vector2(-6, -10), at + Vector2(10, 0), at + Vector2(-6, 10)
			]), ink)
		"settings":
			for i in 3:
				var p := at + Vector2(0, i * 8 - 8)
				var q := p + Vector2(4 if i == 1 else -4, 0)
				item.draw_line(p + Vector2(-11, 0), Vector2(q.x - 3, p.y), ink, LINE_WIDTH, true)
				item.draw_line(p + Vector2(11, 0), Vector2(q.x + 3, p.y), ink, LINE_WIDTH, true)
				item.draw_circle(q, 3, ink, false, 1.75, true)
		"controls":
			item.draw_rect(Rect2(at - Vector2(12, 8.5), Vector2(24, 17)), ink, false, 1.85)
			for i in 4:
				for j in 2:
					item.draw_rect(Rect2(at + Vector2(i * 5 - 8.5, j * 4 - 5), Vector2(2, 2)), ink)
			item.draw_line(at + Vector2(-5, 4), at + Vector2(5, 4), ink, 1.8)
		"quit":
			item.draw_arc(at, 9.5, -1.03, 4.17, 40, ink, LINE_WIDTH, true)
			item.draw_line(at + Vector2(0, -12), at, ink, LINE_WIDTH, true)
		"restart":
			item.draw_arc(at, 9, -PI + 0.36, PI * 0.83, 40, ink, LINE_WIDTH, true)
			item.draw_polyline(PackedVector2Array([
				at + Vector2(-9, -11), at + Vector2(-9, -2), at + Vector2(-1, -2)
			]), ink, LINE_WIDTH, true)
		"menu":
			for y in [-7, 0, 7]:
				item.draw_line(at + Vector2(-10, y), at + Vector2(10, y), ink, LINE_WIDTH)
		"back":
			item.draw_line(at + Vector2(-9, 0), at + Vector2(9, 0), ink, LINE_WIDTH)
			chevron(item, at + Vector2(-6, 0), -1, ink, 7)
		"apply":
			item.draw_polyline(PackedVector2Array([
				at + Vector2(-9, 0), at + Vector2(-3, 6), at + Vector2(9, -6)
			]), ink, LINE_WIDTH, true)
		"camera":
			item.draw_rect(Rect2(at - Vector2(14, 9), Vector2(28, 18)), ink, false, 2)
			item.draw_circle(at, 5.15, ink, false, 2, true)
			item.draw_circle(at + Vector2(9, -4.5), 1.6, ink, true, -1, true)
