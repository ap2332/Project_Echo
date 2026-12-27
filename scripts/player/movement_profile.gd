extends Resource
## All dimensions are metres. Speeds and acceleration use seconds.

@export_group("Capsule")
@export_range(1.5, 2.1, 0.01) var standing_height := 1.75
@export_range(0.9, 1.45, 0.01) var crouching_height := 1.15
@export_range(0.2, 0.42, 0.01) var radius := 0.32
@export_range(0.12, 0.6, 0.01) var posture_seconds := 0.28
@export_group("Locomotion")
@export var walk := 2.0
@export var run := 4.5
@export var sneak := 0.8
@export var crouch := 1.1
@export var acceleration := 13.5
@export var braking := 19.0
@export var air_control := 2.65
@export var gravity := 13.0
@export var jump_height := 0.46
@export var max_step := 0.19
@export var ground_snap := 0.27
@export var slope_limit_degrees := 45.0
@export var interaction_reach := 2.0
@export_group("Camera")
@export var chest := 1.475
@export var low_chest := 0.905
@export var lean_offset := 0.315
@export var lean_degrees := 8.3
@export var zoom_degrees := 17.0
@export var max_pitch := 84.0
