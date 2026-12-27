extends Node3D
## A lamp keeps its local switch position through a building power cut.

@export var circuit: String
@export var initially_on: bool = true

var requested: bool
var powered: bool = true
var lit: bool = false
var bounce: OmniLight3D
var _lens: StandardMaterial3D
var _color: Color
@onready var light: Light3D = $Light
@onready var emitter: MeshInstance3D = $Emitter


func _ready() -> void:
	add_to_group(&"echo_fixtures")
	if circuit.begins_with("Spine"):
		# Local bounce from the diffuser. Follow the same breaker as the direct lamp.
		bounce = OmniLight3D.new()
		bounce.position.y = -.71
		bounce.omni_range = 3.22
		bounce.light_color = light.light_color
		bounce.light_energy = .34
		bounce.light_volumetric_fog_energy = 0.
		bounce.distance_fade_enabled = true
		bounce.distance_fade_begin = 17.
		bounce.distance_fade_length = 7.
		add_child(bounce)
	requested = initially_on
	_lens = emitter.material_override as StandardMaterial3D
	if _lens:
		# Keep per-lamp emission independent even when a scene instance shares resources.
		_lens = _lens.duplicate() as StandardMaterial3D
		emitter.material_override = _lens
		_color = _lens.albedo_color
	_refresh()


func set_circuit(enabled: bool) -> void:
	requested = enabled
	_refresh()


func set_power(enabled: bool) -> void:
	powered = enabled
	_refresh()


func reset_fixture() -> void:
	powered = true
	requested = initially_on
	_refresh()


func _refresh() -> void:
	lit = requested and powered
	light.visible = lit
	if bounce: bounce.visible = lit
	if _lens:
		_lens.emission_enabled = lit
		_lens.albedo_color = _color if lit else Color(0.42, 0.44, 0.43)
