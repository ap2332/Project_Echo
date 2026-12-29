extends RefCounted
## The menu edits a copy. Apply is the only path from draft options to the renderer.

const Prefs := preload("res://scripts/settings/preferences.gd")
const Presets := preload("res://resources/quality_presets/presets.gd")
const Bindings := preload("res://scripts/settings/bindings.gd")
const TABS := {
	"Display": ["display_mode", "resolution", "vsync", "fps_limit"],
	"Graphics": ["preset", "scale", "aa", "upscaling", "shadows", "gi", "reflect", "fog", "ssao", "ssil"],
	"Camera": ["fov", "camera_shake", "bodycam", "auto_exposure", "distortion", "vignette", "aberration", "grain", "motion_blur"],
	"Input": ["orbit_tokens", "mouse_sensitivity", "invert_y", "toggle_crouch", "toggle_sprint", "bindings"],
	"Audio": ["master_volume", "environment_volume", "footsteps_volume", "equipment_volume", "pulse_volume", "ui_volume"]
}
const LABELS := {
	"orbit_tokens": "Orbit tokens", "pulse_volume": "EC-7 pulse",
	"display_mode": "Display mode", "resolution": "Resolution", "vsync": "VSync",
	"fps_limit": "Frame rate limit", "preset": "Graphics preset", "scale": "Render scale",
	"aa": "Anti-aliasing", "upscaling": "Upscaling", "shadows": "Shadow quality",
	"gi": "Global illumination", "reflect": "Reflections", "fog": "Volumetric fog",
	"ssao": "Screen-space ambient occlusion", "ssil": "Screen-space indirect lighting",
	"fov": "Field of view", "camera_shake": "Camera shake", "bodycam": "Camera profile",
	"auto_exposure": "Auto exposure", "distortion": "Lens distortion", "vignette": "Vignette",
	"aberration": "Chromatic aberration", "grain": "Sensor noise", "motion_blur": "Turn blur",
	"mouse_sensitivity": "Mouse sensitivity", "invert_y": "Invert vertical view",
	"toggle_crouch": "Toggle crouch", "toggle_sprint": "Toggle sprint",
	"bindings": "Key bindings", "master_volume": "Master volume",
	"environment_volume": "Environment", "footsteps_volume": "Footsteps",
	"equipment_volume": "Equipment", "ui_volume": "Menu sounds"
}
const HINTS := {
	"orbit_tokens": "Show moving rings outside reception and at bay 02. They change color on contact.",
	"pulse_volume": "Set the volume of the fictional EC-7 pulse.",
	"display_mode": "Fullscreen uses the current monitor at its native desktop resolution.",
	"resolution": "Set the window size. Render scale changes the resolution of the 3D scene.",
	"vsync": "Synchronize frames with your display to reduce tearing.",
	"fps_limit": "Cap the frame rate to reduce power consumption.",
	"preset": "Select a base profile. You can then adjust each setting independently.",
	"scale": "Lower the internal 3D resolution to improve performance.",
	"aa": "Smooth jagged edges. Temporal filtering also reduces shimmer in motion.",
	"upscaling": "Reconstruct a lower resolution image. FSR 2.2 includes temporal filtering.",
	"shadows": "Set the resolution and range of real-time shadows.",
	"gi": "Set the quality of indirect daylight on architectural surfaces.",
	"reflect": "Adjust the quality of reflections on wet roads, glass and metal.",
	"fog": "Set the detail of suspended moisture and visible light beams.",
	"ssao": "Add subtle contact shadows around edges and furniture.",
	"ssil": "Add bounced light from surfaces visible in the current frame.",
	"fov": "Set the horizontal angle of view in degrees.",
	"camera_shake": "Adjust walking, breathing and recoil. Zero disables camera shake.",
	"bodycam": "Select a camera profile. Change a slider to customize the lens.",
	"auto_exposure": "Adapt the camera to changes in brightness when you enter a building.",
	"distortion": "Curve the edges of the image to simulate a wide-angle lens.",
	"vignette": "Adjust the light falloff at the edge of the lens.",
	"aberration": "Offset the color channels slightly near the edges of the frame.",
	"motion_blur": "Set blur during camera turns. Zero disables it.",
	"grain": "Adjust the fine sensor noise in dark areas.",
	"mouse_sensitivity": "Set how far the view turns for each pixel of mouse movement.",
	"invert_y": "Move the mouse up to look down.",
	"toggle_crouch": "Press once to crouch and again to stand. When off, hold the key.",
	"toggle_sprint": "Press once to sprint and again to stop. When off, hold the key.",
	"bindings": "Change the keyboard and mouse controls for exploration.",
	"master_volume": "Adjust the level of all sounds.",
	"environment_volume": "Adjust the wind, dripping water and distant machinery.",
	"footsteps_volume": "Adjust the level of your footsteps.",
	"equipment_volume": "Adjust the flashlight and gear sounds.",
	"ui_volume": "Adjust menu selection sounds."
}
const LEVELS := ["Off", "Medium", "High", "Ultra"]
const CHOICES := {
	"display_mode": Prefs.WINDOW_MODES, "preset": Presets.NAMES,
	"shadows": Presets.NAMES, "gi": LEVELS, "reflect": LEVELS, "fog": LEVELS,
	"aa": ["Off", "FXAA", "TAA", "MSAA 2x", "MSAA 4x"],
	"upscaling": ["Bilinear", "FSR 1.0", "FSR 2.2"]
}
const DISCRETE_STEPS := {"fov": 1.0, "scale": 0.05, "mouse_sensitivity": 0.005}


static func lock_reason(key: String, draft: Dictionary) -> String:
	if key == "resolution" and draft.display_mode == 2:
		return "Fullscreen follows the desktop. Use render scale to adjust 3D resolution."
	if key == "aa" and draft.upscaling == 2:
		return "FSR 2.2 includes temporal filtering. Change upscaling to select another method."
	if key in ["distortion", "vignette", "aberration", "grain", "motion_blur"] and not draft.bodycam:
		return "Turn on bodycam effects to use this lens setting."
	if key == "pause":
		return "Escape is reserved for pause and menu navigation."
	return ""


static func format_value(key: String, draft: Dictionary, is_binding := false) -> String:
	if is_binding:
		return Bindings.label(draft.bindings[key])
	if key=="bodycam":return PROFILE_NAMES[profile_index(draft)]
	var v: Variant = draft[key]
	match key:
		"resolution":
			if draft.display_mode == 2:
				return "Desktop"
			return "%d × %d" % [v.x, v.y]
		"fps_limit":
			return "%d FPS" % v if v else "Unlimited"
		"bindings":
			return "Edit"
		"mouse_sensitivity":
			return "%.3f" % v
		"fov":
			return "%d°" % roundi(v)
		"preset":
			return Presets.NAMES[v] + (" *" if Presets.modified(draft) else "")
		"aa":
			if draft.upscaling == 2:
				return "FSR 2.2"
	if key in CHOICES:
		return CHOICES[key][v]
	if v is bool:
		return "On" if v else "Off"
	return "%d%%" % roundi(v * 100)


static func step_value(draft: Dictionary, key: String, amount: int) -> void:
	var was: Variant = draft[key]
	if key=="bodycam":
		var profile := profile_index(draft)
		var index := posmod(profile+amount,4) if profile!=4 else (0 if amount>0 else 3)
		draft.bodycam=index!=0
		for j in PROFILE_KEYS.size():draft[PROFILE_KEYS[j]]=OPTICS[index][j]
		return
	if key == "resolution":
		var allowed := available_sizes(draft.resolution)
		draft[key] = allowed[posmod(allowed.find(was) + amount, allowed.size())]
	elif key == "fps_limit":
		draft[key] = Prefs.LIMITS[posmod(Prefs.LIMITS.find(was) + amount, Prefs.LIMITS.size())]
	elif key in CHOICES:
		var next := posmod(int(was) + amount, CHOICES[key].size())
		if key == "preset":
			draft.merge(Presets.LEVELS[next], true)
		else:
			draft[key] = next
		if draft.upscaling == 2:
			draft.aa = 2
	elif was is bool:
		draft[key] = not was
	elif was is float:
		var bounds: Vector2 = Prefs.FLOAT_BOUNDS.get(key, Vector2(0, 1))
		var step: float = DISCRETE_STEPS.get(key, 0.01)
		draft[key] = clampf(snappedf(was + step * amount, step), bounds.x, bounds.y)


static func available_sizes(current: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var desktop := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	for value in Prefs.RESOLUTIONS:
		if value == current or not desktop.has_area() or value.min(desktop.size) == value:
			out.append(value)
	return out

const PROFILE_NAMES := ["Clean", "Comfortable", "Bodycam", "Raw Bodycam", "Custom"]
const PROFILE_KEYS := ["camera_shake","distortion","vignette","aberration","grain","motion_blur"]
const OPTICS := [
	[0.,0.,0.,0.,0.,0.],
	[.18,.23,.19,.08,.12,0.],
	[.55,.55,.4,.3,.3,.55],
	[.82,.79,.61,.53,.43,.85]
]

static func profile_index(draft:Dictionary) -> int:
	if not draft.bodycam:
		return 0
	for i in range(1,OPTICS.size()):
		var matches := true
		for j in PROFILE_KEYS.size():
			if not is_equal_approx(draft[PROFILE_KEYS[j]],OPTICS[i][j]):
				matches=false
				break
		if matches:return i
	return 4
