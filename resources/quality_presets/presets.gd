extends RefCounted
## Preset data shared by settings, runtime graphics and automated comparisons.

const NAMES := ["Low", "Medium", "High", "Ultra"]
const LEVELS: Array[Dictionary] = [
	{
		"preset": 0, "scale": 0.5, "aa": 1, "upscaling": 0, "shadows": 0,
		"gi": 1, "reflect": 0, "fog": 0, "ssao": false, "ssil": false,
		"bodycam": true, "auto_exposure": false
	},
	{
		"preset": 1, "scale": 0.8, "aa": 1, "upscaling": 1, "shadows": 1,
		"gi": 1, "reflect": 1, "fog": 1, "ssao": true, "ssil": false,
		"bodycam": true, "auto_exposure": false
	},
	{
		"preset": 2, "scale": 1.0, "aa": 2, "upscaling": 0, "shadows": 2,
		"gi": 2, "reflect": 2, "fog": 2, "ssao": true, "ssil": true,
		"bodycam": true, "auto_exposure": false
	},
	{
		"preset": 3, "scale": 1.0, "aa": 4, "upscaling": 0, "shadows": 3,
		"gi": 3, "reflect": 3, "fog": 3, "ssao": true, "ssil": true,
		"bodycam": true, "auto_exposure": false
	},
]


static func default_index() -> int:
	var adapter := RenderingServer.get_video_adapter_name().to_lower()
	for identifier in ["llvmpipe", "lavapipe", "swiftshader", "software rasterizer"]:
		if adapter.contains(identifier):
			return 0
	return 2


static func modified(values: Dictionary) -> bool:
	var preset: Dictionary = LEVELS[values.preset]
	for key in preset:
		if key in ["bodycam", "auto_exposure"]:
			continue
		if values[key] != preset[key]:
			return true
	return false
