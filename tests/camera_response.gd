extends SceneTree
const Options=preload("res://scripts/settings/options.gd")
const Prefs=preload("res://scripts/settings/preferences.gd")
func _initialize():
	var draft=Prefs.defaults()
	assert(Options.profile_index(draft)==2)
	for step in [3,0,1,2]:
		Options.step_value(draft,"bodycam",1)
		assert(Options.profile_index(draft)==step)
		print(Options.format_value("bodycam",draft))
	Options.step_value(draft,"grain",1)
	assert(Options.profile_index(draft)==4)
	for fps in [24,60,120]:
		var meter=preload("res://scripts/rendering/exposure.gd").new()
		meter.gain=1.38
		meter.target=.84
		for i in roundi(fps*.5):meter.adapt(1./fps)
		assert(absf(meter.gain-.84)<.03)
		meter.target=1.38
		for i in roundi(fps*1.25):meter.adapt(1./fps)
		assert(absf(meter.gain-1.38)<.03)
		print("PASS exposure at ",fps," Hz")
	quit()
