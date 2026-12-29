extends Node

const Gear = preload("res://scenes/player/equipment.tscn")
var sound := preload("res://scripts/audio/soundscape.gd").new()
var rendering := preload("res://scripts/rendering/quality.gd").new()
@onready var player=$Player
@onready var ui=$Interface
@onready var site=$Calder
@onready var lens=$Film/Lens
var gear:Node3D
var state:="menu"
var tokens: Array[Area3D] = []
var arcade := false
var metrics:=false
var counter:=0.

func _ready() -> void:
	preload("res://scripts/rendering/bridge.gd").fit(site.get_node("Transfer_Bridge"))
	preload("res://scripts/rendering/packing.gd").new().fit(site)
	get_tree().auto_accept_quit=false
	for point in [Vector3(-22.74,1.4,18.4),Vector3(23.,1.48,9.65),Vector3(23.,1.36,22.3)]:
		var token := preload("res://scripts/rendering/orbit.gd").new()
		token.position = point
		site.add_child(token)
		tokens.append(token)
	add_child(sound)
	sound.process_mode=Node.PROCESS_MODE_PAUSABLE
	sound.setup(site)
	gear=Gear.instantiate()
	player.equipment_anchor.add_child(gear)
	gear.sound_requested.connect(sound.play)
	player.sound_requested.connect(sound.play)
	player.stepped.connect(sound.step)
	player.prompt_changed.connect(ui.set_prompt)
	player.message.connect(ui.toast)
	ui.ui_sound.connect(func():sound.click.play())
	ui.command.connect(command)
	ui.settings_changed.connect(configure)
	configure(ui.values)
	player.camera.current=true
	command("menu")

func configure(values:Dictionary) -> void:
	arcade = values.get("orbit_tokens",false)
	for token in tokens:
		token.enable(arcade and state in ["playing","paused"])
	exposure.enabled=values.auto_exposure
	lens.material.set_shader_parameter("blur",values.motion_blur)
	player.configure(values)
	sound.configure(values)
	rendering.apply(site,get_viewport(),values,lens)
	if state=="menu":lens.hide()

func command(action:String) -> void:
	match action:
		"quit":shutdown()
		"menu":
			state="menu"
			get_tree().paused=false
			player.set_active(false)
			player.set_torch(false)
			player.teleport_to(Vector3(-12,-.11,21),Vector3(-29,2.65,8))
			player.camera.fov=56.
			for token in tokens:token.enable(false)
			gear.shot.reset()
			gear.hide()
			lens.hide()
			ui.show_main()
		"start","restart":
			for door in get_tree().get_nodes_in_group("echo_doors"):door.reset_door()
			for fixture in get_tree().get_nodes_in_group("echo_fixtures"):fixture.reset_fixture()
			player.teleport_to(Vector3(-22.74,-.09,23.61),Vector3(-22.74,1.63,9.))
			player.set_torch(false)
			for token in tokens:
				token.enable(false)
				token.enable(arcade)
			gear.reset_gear()
			gear.show()
			command("resume")
		"resume":
			state="playing"
			get_tree().paused=false
			player.set_active(true)
			lens.visible=ui.values.bodycam
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			ui.show_game()
		"pause":
			state="paused"
			player.set_active(false)
			get_tree().paused=true
			ui.show_pause()

func _input(event:InputEvent) -> void:
	if ui.is_rebinding():return
	if event.is_action_pressed("pause"):
		if ui.handle_escape():return
		if state=="paused":command("resume")
		elif state=="playing":command("pause")
	elif event.is_action_pressed("screenshot"):
		await RenderingServer.frame_post_draw
		var file:="user://echo_%d.png"%Time.get_ticks_msec()
		if get_viewport().get_texture().get_image().save_png(file)==OK:ui.toast(ProjectSettings.globalize_path(file))
	elif state=="playing":
		if event.is_action_pressed("bodycam"):ui.set_bodycam(not ui.values.bodycam)
		if event.is_action_pressed("performance"):
			metrics=not metrics
			if not metrics:ui.set_metrics("")

func _process(dt:float) -> void:
	if state=="playing":_update_shutter(player.camera,dt)
	if state=="paused":return
	sound.update(player.global_position,dt)
	counter+=dt
	if metrics and counter>.28:
		counter=0
		ui.set_metrics("%d FPS   %.1f ms    %d draws   %d objects"%[Engine.get_frames_per_second(),dt*1000,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])

func _notification(what:int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():shutdown()

func shutdown() -> void:
	if state=="closing":return
	state="closing"
	gear.shot.reset()
	get_tree().paused=false
	player.set_active(false)
	sound.shutdown()
	await get_tree().create_timer(.18,true,false,true).timeout
	get_tree().quit()

var exposure := preload("res://scripts/rendering/exposure.gd").new()
var last_right := Vector3.ZERO
var last_view := Vector3.ZERO

func _physics_process(dt: float) -> void:
	if state != "playing":return
	var cam:Camera3D = player.camera
	var attrs:CameraAttributes = site.get_node("Weather/Overcast").camera_attributes
	attrs.exposure_multiplier = exposure.update(cam, player.flashlight.visible, dt)

func _update_shutter(cam: Camera3D, dt: float) -> void:
	var view := -cam.global_basis.z
	var sweep := Vector2.ZERO
	if last_view.dot(view) > 0.96 and not last_view.is_equal_approx(view):
		var local := cam.global_basis.inverse() * last_view
		sweep = (Vector2(local.x,-local.y) * .004 / maxf(dt,.001)).limit_length(.009)
	var spin := 0.0
	if last_view.dot(view) > .96 and last_right.dot(cam.global_basis.x) > .96:
		spin = clampf(last_right.dot(cam.global_basis.y) * .002 / maxf(dt,.001), -.009, .009)
	last_right = cam.global_basis.x
	lens.material.set_shader_parameter("spin",spin)
	last_view = view
	lens.material.set_shader_parameter("sweep",sweep)
