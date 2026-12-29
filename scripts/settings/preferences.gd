extends RefCounted
## Keep window management and ConfigFile I/O separate from the menu widgets.

const Presets := preload("res://resources/quality_presets/presets.gd")
const Bindings := preload("res://scripts/settings/bindings.gd")
const PATH := "user://settings.cfg"
const RESOLUTIONS := [
	Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1366, 768),
	Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(1920, 1200),
	Vector2i(2560, 1440), Vector2i(2560, 1600), Vector2i(3440, 1440),
	Vector2i(3840, 2160)
]
const WINDOW_MODES := ["Windowed", "Borderless", "Fullscreen"]
const LIMITS := [0, 30, 45, 60, 75, 90, 120, 144, 165, 240]
const INT_MAX := {
	"preset": 3, "aa": 4, "upscaling": 2, "shadows": 3, "gi": 3, "reflect": 3, "fog": 3,
	"display_mode": 2
}
const FLOAT_BOUNDS := {
	"mouse_sensitivity": Vector2(0.01, 0.5), "fov": Vector2(90, 120), "scale": Vector2(0.5, 1)
}


static func defaults() -> Dictionary:
	var values := {
		"resolution": Vector2i(1280, 720), "display_mode": 0, "vsync": true, "fps_limit": 0,
		"camera_shake": 0.55, "fov": 108.0, "mouse_sensitivity": 0.105,
		"invert_y": false, "toggle_crouch": false, "toggle_sprint": false,
		"distortion": 0.55, "vignette": 0.4, "aberration": 0.3, "grain": 0.30, "motion_blur": 0.55,
		"master_volume": 0.8, "environment_volume": 0.85, "footsteps_volume": 0.8,
		"orbit_tokens": false, "pulse_volume": 0.85, "equipment_volume": 0.85, "ui_volume": 0.65, "bindings": Bindings.defaults()
	}
	values.merge(Presets.LEVELS[Presets.default_index()])
	return values


static func load_saved(path: String = PATH) -> Dictionary:
	var values := defaults()
	var config := ConfigFile.new()
	var status := config.load(path)
	if status == ERR_FILE_NOT_FOUND:
		return values
	if status != OK:
		push_warning("Could not read preferences. Using defaults.")
		return values
	for key in values:
		var v: Variant = config.get_value("settings", key, values[key])
		if key == "bindings":
			if v is Dictionary and not v.has("fire"):
				for code in [-MOUSE_BUTTON_LEFT, KEY_B, KEY_J, KEY_P]:
					if not code in v.values():
						v.fire = code
						break
			if v is Dictionary and Bindings.valid(v):
				values[key] = v
		elif key == "resolution":
			if v is Vector2i and v in RESOLUTIONS:
				values[key] = v
		elif key == "fps_limit":
			if v is int and v in LIMITS:
				values[key] = v
		elif key in INT_MAX:
			if v is int:
				values[key] = clampi(v, 0, INT_MAX[key])
		elif values[key] is float:
			if (v is int or v is float) and is_finite(v):
				var bounds: Vector2 = FLOAT_BOUNDS.get(key, Vector2(0, 1))
				values[key] = clampf(v, bounds.x, bounds.y)
		elif values[key] is bool and v is bool:
			values[key] = v
	if values.upscaling == 2:
		values.aa = 2
	return values


static func save(values: Dictionary, path: String = PATH) -> Error:
	var config := ConfigFile.new()
	for key in values:
		config.set_value("settings", key, values[key])
	var temp := ProjectSettings.globalize_path(path + ".tmp")
	var status := config.save(temp)
	if status != OK:
		return status
	return DirAccess.rename_absolute(temp, ProjectSettings.globalize_path(path))


static func apply_display(values: Dictionary, old: Dictionary = {}) -> void:
	var args := OS.get_cmdline_args()
	var first := old.is_empty()
	if not first or not args.has("--max-fps"):
		Engine.max_fps = values.fps_limit
	if DisplayServer.get_name() == "headless":
		return
	if not first or not args.has("--disable-vsync"):
		var vsync := DisplayServer.VSYNC_ENABLED if values.vsync else DisplayServer.VSYNC_DISABLED
		DisplayServer.window_set_vsync_mode(vsync)
	if first:
		# Preserve command-line capture dimensions and fullscreen requests.
		for flag in ["--resolution", "--fullscreen", "-f", "--maximized", "-m", "--windowed", "-w", "--write-movie"]:
			if flag in args:
				return
	elif old.resolution == values.resolution and old.display_mode == values.display_mode:
		return
	var mode: int = values.display_mode
	if mode == 2:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	var screen := DisplayServer.window_get_current_screen()
	var desktop := DisplayServer.screen_get_usable_rect(screen)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, mode == 1)
	var size: Vector2i = values.resolution
	if desktop.has_area():
		size = size.min(desktop.size)
	DisplayServer.window_set_size(size)
	if desktop.has_area():
		DisplayServer.window_set_position(desktop.position + (desktop.size - size) / 2)
