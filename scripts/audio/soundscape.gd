extends Node

var clips := {}
var voices: Array[AudioStreamPlayer3D] = []
var beds: Array[AudioStreamPlayer] = []
var cursor := 0
var reverb := AudioEffectReverb.new()
var click := AudioStreamPlayer.new()
const BUSES := ["Pulse","Environment","Footsteps","Interaction","Equipment","UI"]

func setup(site: Node) -> void:
	var ceiling := AudioEffectHardLimiter.new()
	ceiling.ceiling_db = -2.5
	ceiling.release = .12
	AudioServer.add_bus_effect(0,ceiling)
	for label in BUSES:
		if AudioServer.get_bus_index(label)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,label)
		if label in ["Pulse","Footsteps","Interaction","Equipment"]:
			AudioServer.add_bus_effect(AudioServer.get_bus_index(label),reverb)
	for key in ["open","close","switch","power","torch","gear","ui","blocked"]:
		clips[key]=load("res://assets/audio/"+key+".wav")
	for key in ["concrete","asphalt","metal","wood","tile","wet","soil"]:
		for i in range(1,4):
			var path: String="step_%s_%d"%[key,i]
			clips[path]=load("res://assets/audio/"+path+".wav")
	for i in 12:
		var p:=AudioStreamPlayer3D.new()
		p.unit_size=2.0
		add_child(p)
		voices.append(p)
	click.stream=clips.ui
	click.bus="UI"
	click.volume_db=-12
	click.process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(click)
	for key in ["wind","indoor"]:
		var bed:=AudioStreamPlayer.new()
		bed.stream=loop_clip(key)
		bed.bus="Environment"
		bed.volume_db=-26
		add_child(bed)
		if DisplayServer.get_name()!="headless":bed.play()
		beds.append(bed)
	for source in site.get_node("SoundSources").get_children():
		var p:=AudioStreamPlayer3D.new()
		p.stream=loop_clip(source.get_meta("cue"))
		p.bus="Environment"
		p.position=source.position
		p.max_distance=source.get_meta("radius")
		p.volume_db=source.get_meta("gain")
		add_child(p)
		if DisplayServer.get_name()!="headless":p.play(randf()*p.stream.get_length())

func loop_clip(key:String) -> AudioStreamOggVorbis:
	var clip:AudioStreamOggVorbis=load("res://assets/audio/"+key+".ogg")
	clip.loop=true
	return clip

func configure(opts:Dictionary) -> void:
	for bus in ["Master","Pulse","Environment","Footsteps","Equipment","UI"]:
		var gain:float=opts.get(bus.to_lower()+"_volume",.85)
		AudioServer.set_bus_mute(AudioServer.get_bus_index(bus),gain <= 0.)
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus),linear_to_db(maxf(.00001,gain)))

func step(surface:String,pos:Vector3,db:float) -> void:
	play("step_%s_%d"%[surface,randi_range(1,3)],pos,db-3.)

func play(cue:String,pos:Vector3,db:float) -> void:
	if not clips.has(cue):return
	var p:=voices[cursor]
	cursor=(cursor+1)%voices.size()
	p.bus="Footsteps" if cue.begins_with("step") else ("Equipment" if cue in ["torch","gear"] else "Interaction")
	p.global_position=pos
	p.stream=clips[cue]
	p.pitch_scale=randf_range(.93,1.06)
	p.volume_db=db-6.
	p.play()

func update(p:Vector3,dt:float) -> void:
	var room:=0
	if p.x>-38 and p.x< -6 and absf(p.z)<11:
		room=2 if absf(p.z)<1.8 else 1
		if absf(p.x+23)<3 and p.z< -1.7:room=3
	elif p.x>2 and p.x<44 and p.z> -19 and p.z<11:room=4
	elif p.x>=-6 and p.x<=2 and absf(p.z)<1.72:room=2
	elif absf(p.x+13.73)<2.5 and absf(p.z-42.44)<2.15:room=1
	var blend:=1.-exp(-3.*dt)
	reverb.room_size=lerpf(reverb.room_size,[.15,.31,.56,.68,.93][room],blend)
	reverb.predelay_msec=lerpf(reverb.predelay_msec,[34.,8.,14.,17.,26.][room],blend)
	reverb.damping=lerpf(reverb.damping,[.83,.66,.49,.51,.36][room],blend)
	reverb.wet=lerpf(reverb.wet,[.028,.115,.18,.22,.32][room],blend)
	for i in 2:
		beds[i].volume_db=lerpf(beds[i].volume_db,-14. if (room==0)==(i==0) else -34.,blend)

func shutdown() -> void:
	for voice in get_children():
		voice.stop()
		voice.stream=null
