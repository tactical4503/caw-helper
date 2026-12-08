extends Node
## Sound (autoload "Sfx"). Every sound is synthesized at startup: no audio
## files ship with the game. Positional one-shots come from a small pool of
## 3D players; the ambience is a looping drone of detuned low voices (the
## "iron choir") over a bed of wind and radio hiss.

const RATE := 22050

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer3D] = []
var _flat: Array[AudioStreamPlayer] = []
var _next := 0
var _next_flat := 0
var ambience: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 1998
	_streams["swing"] = _whoosh(0.2, 900.0, 2600.0, 0.55)
	_streams["swing_heavy"] = _whoosh(0.38, 500.0, 1800.0, 0.7)
	_streams["hit"] = _impact(0.32, 68.0, [920.0, 1430.0, 2210.0, 3170.0], 0.6, 0.5)
	_streams["hit_heavy"] = _impact(0.5, 52.0, [610.0, 980.0, 1530.0, 2470.0], 0.85, 0.6)
	_streams["block"] = _impact(0.6, 90.0, [740.0, 1185.0, 1777.0, 2650.0, 3990.0], 0.35, 1.0)
	_streams["step"] = _thud(0.09, 110.0, 0.35, 2400.0)
	_streams["step2"] = _thud(0.08, 130.0, 0.3, 2800.0)
	_streams["land"] = _thud(0.22, 60.0, 0.8, 1200.0)
	_streams["roll"] = _whoosh(0.3, 300.0, 900.0, 0.4)
	_streams["hurt"] = _thud(0.25, 48.0, 0.9, 900.0)
	_streams["pulse"] = _pulse()
	_streams["eye_alert"] = _blip([880.0, 1320.0], 0.09)
	_streams["eye_attack"] = _blip([1600.0, 1100.0, 700.0], 0.07)
	_streams["tone"] = _blip([520.0], 0.18)
	_streams["flask"] = _blip([660.0, 990.0, 1320.0], 0.1)
	_streams["death"] = _pulse_down()
	for i in 12:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 6.0
		p.max_distance = 60.0
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_pool.append(p)
	for i in 4:
		var f := AudioStreamPlayer.new()
		add_child(f)
		_flat.append(f)
	ambience = AudioStreamPlayer.new()
	ambience.stream = _drone()
	ambience.volume_db = -12.0
	add_child(ambience)


func start_ambience() -> void:
	if not ambience.playing:
		ambience.play()


func play(name: String, at: Vector3, volume_db := 0.0, pitch := 1.0) -> void:
	if not _streams.has(name):
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _streams[name]
	p.global_position = at
	p.volume_db = volume_db
	p.pitch_scale = pitch * _rng.randf_range(0.94, 1.06)
	p.play()


func play_flat(name: String, volume_db := 0.0, pitch := 1.0) -> void:
	if not _streams.has(name):
		return
	var p := _flat[_next_flat]
	_next_flat = (_next_flat + 1) % _flat.size()
	p.stream = _streams[name]
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()


# --- Synthesis -------------------------------------------------------------------------

func _wav(samples: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


## Filtered noise whose cutoff sweeps up then down: a blade through air.
func _whoosh(dur: float, lo: float, hi: float, gain: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var y1 := 0.0
	var y2 := 0.0
	for i in n:
		var t := float(i) / n
		var env := sin(PI * pow(t, 0.7)) * (1.0 - t * 0.3)
		var cut := lerpf(lo, hi, sin(PI * t))
		var a := 1.0 - exp(-TAU * cut / RATE)
		var x := _rng.randf_range(-1.0, 1.0)
		y1 += a * (x - y1)
		y2 += a * (y1 - y2)
		s[i] = (y1 - y2 * 0.6) * env * gain * 2.2
	return _wav(s)


## A blow landing: a low thump, a noise crack and inharmonic metal ringing.
func _impact(dur: float, thump: float, partials: Array, crack: float, ring: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / RATE
		var v := sin(TAU * thump * t * (1.0 - t * 0.6)) * exp(-t * 18.0) * 0.9
		lp += 0.35 * (_rng.randf_range(-1.0, 1.0) - lp)
		v += lp * exp(-t * 45.0) * crack
		for k in partials.size():
			v += sin(TAU * float(partials[k]) * t) * exp(-t * (9.0 + k * 4.0)) * ring * 0.18
		s[i] = v * 0.7
	return _wav(s)


func _thud(dur: float, freq: float, gain: float, noise_cut: float) -> AudioStreamWAV:
	var n := int(dur * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var a := 1.0 - exp(-TAU * noise_cut / RATE)
	for i in n:
		var t := float(i) / RATE
		lp += a * (_rng.randf_range(-1.0, 1.0) - lp)
		s[i] = (sin(TAU * freq * t) * exp(-t * 30.0) * 0.8 + lp * exp(-t * 40.0) * 0.9) * gain
	return _wav(s)


func _blip(freqs: Array, each: float) -> AudioStreamWAV:
	var n := int(each * freqs.size() * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / RATE
		var k := mini(int(t / each), freqs.size() - 1)
		var lt := t - k * each
		var env := minf(lt / 0.005, 1.0) * exp(-lt * 14.0)
		var ph := TAU * float(freqs[k]) * t
		s[i] = (sin(ph) * 0.7 + sin(ph * 2.0) * 0.2 + signf(sin(ph)) * 0.08) * env * 0.5
	return _wav(s)


## DEAD FREQUENCY: a tuned drop through static, ringing out.
func _pulse() -> AudioStreamWAV:
	var n := int(1.1 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	var lp := 0.0
	for i in n:
		var t := float(i) / RATE
		var f := lerpf(420.0, 48.0, minf(t / 0.5, 1.0))
		ph += TAU * f / RATE
		var tone := sin(ph) * exp(-t * 3.0)
		var am := 0.5 + 0.5 * sin(TAU * 31.0 * t)
		lp += 0.5 * (_rng.randf_range(-1.0, 1.0) - lp)
		var hiss := lp * exp(-t * 7.0) * am * 0.4
		var ring := sin(TAU * 1180.0 * t) * sin(TAU * 7.0 * t) * exp(-t * 4.0) * 0.12
		s[i] = (tone * 0.8 + hiss + ring) * 0.8
	return _wav(s)


func _pulse_down() -> AudioStreamWAV:
	var n := int(1.6 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / RATE
		ph += TAU * lerpf(220.0, 40.0, t / 1.6) / RATE
		s[i] = (sin(ph) + 0.4 * sin(ph * 1.5)) * exp(-t * 1.5) * 0.5
	return _wav(s)


## The ambience: low voices on an open fifth, each slowly beating against a
## detuned twin, over wind. Every frequency completes whole cycles in the
## loop, so it repeats without a seam.
func _drone() -> AudioStreamWAV:
	var dur := 8.0
	var n := int(dur * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var voices := [[55.0, 0.35], [55.125, 0.3], [82.5, 0.22], [82.625, 0.2], [110.0, 0.12], [164.875, 0.06], [220.0, 0.03]]
	var lp := 0.0
	var lp2 := 0.0
	var noise := PackedFloat32Array()
	noise.resize(n)
	for i in n:
		lp += 0.02 * (_rng.randf_range(-1.0, 1.0) - lp)
		lp2 += 0.02 * (lp - lp2)
		noise[i] = lp2
	# Crossfade the wind's end into its start so the loop is seamless.
	var fade := int(0.5 * RATE)
	for i in fade:
		var w := float(i) / fade
		noise[i] = noise[i] * w + noise[n - fade + i] * (1.0 - w)
	for i in n:
		var t := float(i) / RATE
		var v := 0.0
		for vo in voices:
			var f: float = vo[0]
			v += sin(TAU * f * t + sin(TAU * 0.125 * t) * 0.4) * float(vo[1])
		var breath := 0.75 + 0.25 * sin(TAU * t / dur)
		s[i] = v * 0.5 * breath + noise[i] * 6.0
	return _wav(s, true)
