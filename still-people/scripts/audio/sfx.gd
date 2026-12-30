extends Node
## Sound router. Every id maps to a synthesised file in assets/audio; missing ids are reported once by the test suite, never faked.
var bank := {}; var pool: Array[AudioStreamPlayer3D] = []; var flat: Array[AudioStreamPlayer] = []; var music := {}; var amb := {}; var near := {}; var near_n := ""; var missing := {}; var log_: Array = []; var _pi := 0; var _fi := 0; var ear: Node3D = null; var on := true
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in ResourceLoader.list_directory("res://assets/audio/"): if f.ends_with(".wav") or f.ends_with(".ogg"): bank[f.get_basename()] = load("res://assets/audio/" + f)
	for i in 20: var p := AudioStreamPlayer3D.new(); p.bus = "SFX"; p.unit_size = 5; p.max_distance = 38; p.attenuation_filter_cutoff_hz = 6500; add_child(p); pool.append(p)
	for i in 6: var p := AudioStreamPlayer.new(); p.bus = "SFX"; add_child(p); flat.append(p)
func _find(n: String) -> AudioStream:
	if bank.has(n): return bank[n]
	var v := []; for k in ["_1", "_2", "_3", "_4"]: if bank.has(n + k): v.append(bank[n + k])
	if v.size(): return v[randi() % v.size()]
	missing[n] = true; return null
func play(n: String, at: Variant = null, db := 0.0, pitch := 1.0) -> void:
	log_.append(n); if log_.size() > 200: log_.pop_front()
	var s := _find(n); if s == null or not on: return
	if at is Vector3:
		_pi = (_pi + 1) % pool.size(); var p := pool[_pi]; if ear and ear.get_viewport() and p.get_parent() != ear.get_parent(): p.reparent(ear.get_parent(), false)
		p.stream = s; p.global_position = at; p.volume_db = db; p.pitch_scale = pitch * randf_range(.95, 1.05); p.bus = "SFX"; p.play()
	else: _fi = (_fi + 1) % flat.size(); var q := flat[_fi]; q.stream = s; q.volume_db = db; q.pitch_scale = pitch; q.play()
## Speech is a murmur in the speaker's own grain: syllables, not words. Captions carry the words.
func voice(who: String, text: String, at: Variant = null) -> void:
	var h := absi(who.hash()); var g: String = {receiver = "radio", alma = "gravel", pin = "thin"}.get(who, ["low", "thin", "reed", "gravel"][h % 4]); voice_as(g, .82 + (h % 40) / 100.0, text, at)
func voice_as(g: String, pitch: float, text: String, at: Variant = null) -> void:
	if g == "silent": return
	var n := clampi(text.length() / 7, 2, 9)
	for i in n:
		play("vox_" + g, at, -7, pitch * randf_range(.88, 1.14)); await get_tree().create_timer(randf_range(.08, .15)).timeout
func loop(n: String, bus := "Music", db := 0.0, fade := 1.2) -> void:
	var d := music if bus == "Music" else amb
	for k: String in d.keys(): if k != n: var o: AudioStreamPlayer = d[k]; d.erase(k); var t := o.create_tween(); t.tween_property(o, "volume_db", -50, fade); t.tween_callback(o.queue_free)
	if n == "" or d.has(n): return
	var s := _find(n); if s == null: return
	var p := AudioStreamPlayer.new(); p.stream = s; p.bus = bus; p.volume_db = -50; add_child(p); d[n] = p; p.finished.connect(p.play); if on: p.play()
	p.create_tween().tween_property(p, "volume_db", db, fade)
## The part of town you are standing in, under the weather. One at a time, crossed over slowly; db moves with doors and roofs.
func place(n: String, db := -12.0) -> void:
	for k: String in near.keys(): if k != n: var o: AudioStreamPlayer = near[k]; near.erase(k); var w := o.create_tween(); w.tween_property(o, "volume_db", -50, 3.0); w.tween_callback(o.queue_free)
	near_n = n; if n == "": return
	if not near.has(n):
		var s := _find(n); if s == null: return
		var p := AudioStreamPlayer.new(); p.stream = s; p.bus = "SFX"; p.volume_db = -50; add_child(p); near[n] = p; p.finished.connect(p.play); if on: p.play()
	if absf(float(near[n].get_meta("db", -99.0)) - db) > .5: near[n].set_meta("db", db); near[n].create_tween().tween_property(near[n], "volume_db", db, 2.0)
