extends RefCounted
## Short synthetic accent. The project recordings supply the longer texture.
static func make_clip() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.mix_rate = 48000
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	data.resize(2*12000)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7233
	var low := 0.
	for i in 12000:
		var t := float(i)/sound.mix_rate
		var n := rng.randf_range(-1.,1.)
		low = lerpf(low,n,.31)
		var snap := (.38*n+.64*low)*exp(-t*73.)
		var phase := TAU*(69.*t+2.05*(1.-exp(-t*94.)))
		var thump := sin(phase)*exp(-t*24.)
		var value := tanh(1.6*snap+.88*thump)*smoothstep(0.,.0008,t)*(1.-smoothstep(.18,.25,t))
		data.encode_s16(i*2,roundi(value*30700.))
	sound.data = data
	return sound
