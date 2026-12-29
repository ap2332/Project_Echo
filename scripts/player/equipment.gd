extends Node3D
## Camera-space gestures for the EC-7 and scanner.
## The root remains a stable anchor. Only Hands moves relative to it.

signal sound_requested(cue: String, at: Vector3, gain_db: float)

const SURFACE = preload("res://shaders/materials/equipment_surface.gdshader")
const PRINT = preload("res://assets/models/viewmodels/markings.png")
const METAL = [
	preload("res://assets/textures/metal_plate_02/metal_plate_02_diff_1k.jpg"),
	preload("res://assets/textures/metal_plate_02/metal_plate_02_arm_1k.jpg"),
	preload("res://assets/textures/metal_plate_02/metal_plate_02_nor_gl_1k.jpg")
]
const WEAVE = [
	preload("res://assets/textures/denim_fabric_04/denim_fabric_04_diff_1k.jpg"),
	preload("res://assets/textures/denim_fabric_04/denim_fabric_04_arm_1k.jpg"),
	preload("res://assets/textures/denim_fabric_04/denim_fabric_04_nor_gl_1k.jpg")
]
const LEATHER = [
	preload("res://assets/textures/brown_leather/brown_leather_albedo_1k.jpg"),
	preload("res://assets/textures/brown_leather/brown_leather_arm_1k.jpg"),
	preload("res://assets/textures/brown_leather/brown_leather_nor_gl_1k.jpg")
]
const SWITCH_SECONDS := 0.78
const INSPECT_SECONDS := 2.35

@onready var hands: Node3D = $Hands
@onready var _housing: MeshInstance3D = $Hands/EC7_Housing
@onready var _optic: MeshInstance3D = $Hands/EC7_Optics
@onready var _reader: MeshInstance3D = $Hands/CX3_Reader
@onready var _support: MeshInstance3D = $Hands/Left_Support

var shot := preload("res://scripts/player/discharge.gd").new()
var reader_equipped := false
var lowered := false
var wall_response := 0.0
var _player: Node
var _clock := 0.0
var _switch := 0.0
var _check := 0.0
var _carry := 0.0
var _stride_weight := 0.0
var _swapped := false
var _sky_query := PhysicsRayQueryParameters3D.new()
var _sky_timer := 0.0
var _sky_target := 1.0
var _sky_fill := -1.0
var _sweep := PhysicsShapeQueryParameters3D.new()

func _ready() -> void:
	_player = get_parent()
	while _player != null and not _player.has_method(&"get_gear_state"):
		_player = _player.get_parent()
	var volume := SphereShape3D.new()
	volume.radius = 0.095
	_sky_query.collision_mask = 1
	_sweep.shape = volume
	_sweep.collision_mask = 1
	_sweep.margin = 0.002
	add_child(shot)
	_bind_finishes()
	reset_gear()

func _bind_finishes() -> void:
	var shared := {}
	for item in hands.get_children():
		if item is not MeshInstance3D:
			continue
		var model := item as MeshInstance3D
		model.layers = 2
		model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		model.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		# Keep the fine lettering and hand silhouettes at their authored resolution.
		model.lod_bias = 3.0
		for i in model.mesh.get_surface_count():
			var source := model.mesh.surface_get_material(i) as StandardMaterial3D
			var key := source.resource_name.trim_prefix("Echo_")
			if not shared.has(key):
				shared[key] = _finish(source, key)
			model.set_surface_override_material(i, shared[key])

func _finish(source: StandardMaterial3D, key: String) -> Material:
	if key == "Lens":
		var glass := StandardMaterial3D.new()
		glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.albedo_color = Color(0.27, 0.52, 0.54, 0.12)
		glass.roughness = 0.17
		glass.metallic_specular = 0.33
		return glass
	var surface := ShaderMaterial.new()
	surface.shader = SURFACE
	surface.set_shader_parameter(&"pigment", source.albedo_color)
	surface.set_shader_parameter(&"metal_base", source.metallic)
	surface.set_shader_parameter(&"rough_base", source.roughness)
	var maps := METAL
	var scale := 2.15
	var mean := 0.071
	var relief := 0.23
	var edge := 0.32
	if key in ["Sleeve", "Seam", "Pipe", "Glove"]:
		surface.set_shader_parameter(&"woven", true)
		maps = WEAVE
		scale = 3.1
		mean = 0.128
		relief = 0.60
		edge = 0.0
	elif key in ["Rubber", "Patch"]:
		maps = LEATHER
		scale = 3.7
		mean = 0.035
		relief = 0.39
		edge = 0.025
	elif key == "Shell" or key == "Orange":
		edge = 0.16
	var printed := key == "Mark" or key == "Screen"
	var mode := 2 if key == "Screen" else 1 if printed else 3 if key == "Pin" else 0
	surface.set_shader_parameter(&"finish", mode)
	surface.set_shader_parameter(&"colour_map", PRINT if printed else maps[0])
	surface.set_shader_parameter(&"arm_map", maps[1])
	surface.set_shader_parameter(&"normal_map", maps[2])
	surface.set_shader_parameter(&"density", scale)
	surface.set_shader_parameter(&"mean_luminance", mean)
	surface.set_shader_parameter(&"relief", relief)
	surface.set_shader_parameter(&"fade", edge)
	return surface

func reset_gear() -> void:
	shot.reset()
	_sky_timer = 0.0
	_sky_fill = -1.0
	_clock = 0.0
	_switch = 0.0
	_check = 0.0
	_carry = 0.0
	_stride_weight = 0.0
	wall_response = 0.0
	lowered = false
	_set_item(false)
	if _player != null:
		_pose(0.0, _player.get_gear_state())

func set_display_enabled(enabled: bool) -> void:
	visible = enabled

func _set_item(reader: bool) -> void:
	reader_equipped = reader
	_reader.visible = reader
	_support.visible = not reader
	_housing.visible = not reader
	_optic.visible = not reader

func aim_allowed() -> bool:
	return not lowered and _carry < 0.15 and _check <= 0.0 and _switch <= 0.0 and wall_response < 0.12

func _foley() -> void:
	sound_requested.emit("gear", global_position, -5.0)

func _gestures(delta: float) -> void:
	if Input.is_action_just_pressed(&"switch_gear") and _switch <= 0.0:
		_switch = SWITCH_SECONDS
		_swapped = false
		_check = 0.0
		lowered = false
		_foley()
	if _switch > 0.0:
		_switch = maxf(_switch - delta, 0.0)
		if not _swapped and _switch <= 0.5 * SWITCH_SECONDS:
			_set_item(not reader_equipped)
			_swapped = true
			_foley()
		return
	if Input.is_action_just_pressed(&"lower_gear"):
		lowered = not lowered
		_check = 0.0
		_foley()
	elif Input.is_action_just_pressed(&"inspect") and wall_response < 0.2:
		lowered = false
		_check = INSPECT_SECONDS if _check <= 0.0 else minf(0.51, _check)
		_foley()
	_check = maxf(_check - delta, 0.0)

func _clearance(delta: float) -> void:
	# The first cast protects the forward end. The two shorter oblique casts
	# account for the elbow and the inspection pose beside a door frame.
	var space := get_world_3d().direct_space_state
	_sweep.transform = global_transform
	var response := 0.0
	var reach := 0.72 if reader_equipped else 1.05
	for segment in [Vector3(0.05,-0.12,-reach), Vector3(0.29,-0.18,-0.59), Vector3(-0.31,-0.16,-0.62)]:
		_sweep.motion = global_basis * segment
		var fraction := space.cast_motion(_sweep)
		if fraction.size() == 2:
			response = maxf(response, 1.0 - smoothstep(0.26, 1.0, fraction[0]))
	# Move inward immediately on approach. Relax more slowly after a corner.
	wall_response = maxf(response, lerpf(wall_response, response, 1.0 - exp(-11.0 * delta)))

# Approximate incident sky behind and above the wearer. A bright opening in
# front should not light the camera-facing side of a sleeve.
func _update_fill(delta: float) -> void:
	_sky_timer -= delta
	if _sky_timer <= 0.0:
		_sky_timer = .10
		var space := get_world_3d().direct_space_state
		var rear := global_basis.z.slide(Vector3.UP).normalized()
		var side := rear.cross(Vector3.UP)
		_sky_query.from = global_position
		var open := 0
		for direction in [Vector3.UP, rear + Vector3.UP * .55 + side * .65, rear + Vector3.UP * .55 - side * .65]:
			_sky_query.to = global_position + direction * 24.0
			if space.intersect_ray(_sky_query).is_empty():
				open += 1
		_sky_target = open / 3.0
	var fill := _sky_target if _sky_fill < 0.0 else lerpf(_sky_fill, _sky_target, 1.0 - exp(-9.0 * delta))
	if is_equal_approx(fill, _sky_fill):
		return
	_sky_fill = fill
	for model in hands.get_children():
		if model is MeshInstance3D:
			model.set_instance_shader_parameter(&"sky_fill", fill)


func _physics_process(delta: float) -> void:
	if not is_visible_in_tree() or _player == null:
		return
	var state: Dictionary = _player.get_gear_state()
	if not state.active:
		return
	_update_fill(delta)
	_clearance(delta)
	_gestures(delta)
	var allowed: bool = aim_allowed() and not reader_equipped and state.sprint < 0.12
	shot.advance(delta, allowed, _player.camera, state)
	_pose(delta, state)

func _pose(delta: float, state: Dictionary) -> void:
	_clock = fmod(_clock + delta, 120.0 * TAU)
	_stride_weight = lerpf(_stride_weight, clampf(state.speed / 2.0, 0, 1), 1.0 - exp(-12.0 * delta))
	_carry = move_toward(_carry, float(lowered), delta / 0.37)
	var low := smoothstep(0.0, 1.0, _carry)
	var swap := smoothstep(0.0, 0.86, sin(PI * _switch / SWITCH_SECONDS))
	var check := smoothstep(0.0, 0.52, _check) * smoothstep(0.0, 0.63, INSPECT_SECONDS - _check)
	var retract := maxf(low, swap)
	var run: float = state.sprint * (1.0 - check)
	var aim: float = state.aim * (1.0 - maxf(retract, wall_response))
	var pos := Vector3(0.159, -0.138, -0.378)
	var rot := Vector3(-0.107, 0.245, -0.074)
	if reader_equipped:
		pos = Vector3(0.191, -0.119, -0.422)
		rot = Vector3(-0.235, -0.215, -0.073)
	pos += Vector3(0.009, -0.013, 0.009) * float(state.crouch)
	pos += Vector3(-0.041, -0.055, 0.008) * run
	rot += Vector3(-0.235, 0.478, -0.403) * run
	if reader_equipped:
		pos = pos.lerp(Vector3(0.0, 0.036,-0.365), aim)
		rot = rot.lerp(Vector3(-0.046,0,0), aim)
	else:
		pos = pos.lerp(Vector3(0.0, 0.0,-0.401), aim)
		rot = rot.lerp(Vector3.ZERO, aim)
	var slow_turn := sin(_check * 2.9)
	if reader_equipped:
		pos = pos.lerp(Vector3(0.007,-0.026,-0.335), check)
		rot = rot.lerp(Vector3(-0.31, slow_turn * 0.5, 0.077), check)
	else:
		pos = pos.lerp(Vector3(0.068, 0.012, -0.355), check)
		rot = rot.lerp(Vector3(0.03 + slow_turn * 0.092, 1.08, -0.20 + slow_turn * 0.24), check)
	var phase: float = state.stride
	var sway: float = state.shake * (1.0 - 0.92 * aim)
	var turn: Vector2 = state.turn
	var step := _stride_weight * (1.0 + 1.27 * run)
	pos += sway * Vector3(
		0.008 * sin(phase) * step + turn.x * 0.111,
		0.0027 * sin(_clock * 1.47) - step * 0.007 * cos(phase * 2.0 + 0.61) - turn.y * 0.106,
		0.005 * sin(phase * 2.0) * step)
	rot += sway * Vector3(
		-turn.y * 0.518 + 0.009 * step * cos(phase * 2.0),
		-turn.x * 0.627 + 0.014 * sin(phase+0.23) * step,
		0.023 * sin(phase) * step - turn.x * 0.76)
	pos = pos.lerp(Vector3(0.14, -0.267, -0.216), wall_response)
	rot = rot.lerp(Vector3(-1.07, 0.51, -0.19), wall_response)
	pos.y -= 0.68 * retract
	rot.x -= 0.55 * retract
	# A delayed dip gives the first-person model a separate settling motion.
	var follow := sin(shot.age*18.)*exp(-shot.age*9.)*shot.strength*sway
	pos += Vector3(-.017*follow, .026*follow, shot.kick.x*.46)
	rot.z -= .052*follow
	rot += shot.kick
	hands.position = pos
	hands.rotation = rot
	shot.transform = hands.transform.translated_local(Vector3(0, -0.066, -0.475))
	hands.visible = retract < 0.999
