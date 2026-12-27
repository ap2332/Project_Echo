extends SceneTree
## Use a real display. The wall clock measures render throughput independently of physics ticks.
const ViewList=preload("res://tests/field_review.gd")
func _initialize():run.call_deferred()
func run():
	var game=load("res://scenes/main/main.tscn").instantiate()
	root.add_child(game)
	game.command("start")
	game.player.set_active(false)
	var opts=game.ui.values.duplicate()
	opts.merge(load("res://resources/quality_presets/presets.gd").LEVELS[0],true)
	opts.auto_exposure=true # Reproduce the original stability run with exposure metering.
	game.configure(opts)
	var records=[]
	var start=Time.get_ticks_usec()
	for i in 4:await RenderingServer.frame_post_draw
	start=Time.get_ticks_usec()
	var previous=start
	var zone=-1
	while previous-start<600000000:
		var next=int((previous-start)/50000000.0)%12
		if next!=zone:
			zone=next
			var shot=ViewList.LOCATIONS[zone]
			game.player.teleport_to(Vector3(shot[1][0],shot[1][1]-1.48,shot[1][2]),Vector3(shot[2][0],shot[2][1],shot[2][2]))
			game.player.set_torch(zone==11)
			print("Benchmark zone ",zone," after ",(previous-start)/1000000.)
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		records.append([(now-previous)/1000.,zone,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),Performance.get_monitor(Performance.MEMORY_STATIC)])
		previous=now
	var f=FileAccess.open("res://reports/stability_samples.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"seconds":(previous-start)/1000000.,"resolution":str(root.size),"columns":["frame_ms","station","draw_calls","objects","godot_static_bytes"],"samples":records}))
	f.close()
	game.shutdown()
