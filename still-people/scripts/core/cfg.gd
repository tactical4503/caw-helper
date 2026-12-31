extends Node
## Player settings and remappable controls. Saved apart from game files.
signal changed
const PATH := "user://settings.cfg"
var v := {world_height = 270, dither = 1.0, jitter = 1.0, shake = 1.0, flash = 1.0, sway = 1.0, text = 1.0, sub = 1.0, sens = 1.0, pad_sens = 1.0, invert_y = false, crouch_hold = false, block_toggle = false, master = 0.9, music = 0.7, sfx = 1.0, voice = 1.0, captions = true, ripples = true, fullscreen = false, meter = false, brightness = 1.0, assist = 0.0, fov = 62.0, hud_scale = 1.0, hud_calm = 1, hud_goal = 0, hud_news = true, hud_threat = true, hud_sense = true, seen_weller = false, cam_dist = 1.0, moving_fx = true, still = false, ui = 1.0, hud_body = true, hud_hands = true, hud_dot = true, cam_side = 1, recentre = false, clear_view = true, glow = 1.0}
const ACTIONS := {move_f = "Forward", move_b = "Back", move_l = "Left", move_r = "Right", sprint = "Sprint", crouch = "Crouch", jump = "Mantle / dodge", interact = "Use (tap) / ease (hold)", light = "Light attack / shot", heavy = "Heavy attack (hold to charge)", block = "Guard / parry", aim = "Aim instrument", lock = "Lock on", shoulder = "Swap shoulder", peek = "Peek (hold)", weapon = "Switch weapon", tuning = "Fork tuning", coin = "Throw coin", pow1 = "Power 1", pow2 = "Power 2", pow3 = "Power 3", pow4 = "Power 4", pow_move = "Movement power", pow_guard = "Defence power", pow_ult = "Ultimate power", gear = "Change instrument", mint = "Use mint", walk = "Slow walk", journal = "Journal", pause = "Pause"}
const DEF := {move_f = [KEY_W], move_b = [KEY_S], move_l = [KEY_A], move_r = [KEY_D], sprint = [KEY_SHIFT, "b7"], crouch = [KEY_C, "b8"], jump = [KEY_SPACE, "b1"], interact = [KEY_E, "b0"], light = ["m1", "b2"], heavy = ["m3", "b3"], block = ["m2", "b9"], aim = [KEY_Q, "a4"], lock = [KEY_TAB], shoulder = [KEY_X, "b13"], peek = [KEY_F, "b14"], weapon = [KEY_Z, "b11"], tuning = [KEY_5, "b12"], coin = [KEY_G, "a5"], pow1 = [KEY_1], pow2 = [KEY_2], pow3 = [KEY_3], pow4 = [KEY_4], pow_move = [KEY_V], pow_guard = [KEY_R], pow_ult = [KEY_T], gear = [KEY_6, "b11"], mint = [KEY_H], walk = [KEY_ALT], journal = [KEY_J, "b4"], pause = [KEY_ESCAPE, "b6"]}
## held with the right shoulder button on a pad: A X Y B, left shoulder, left trigger, right trigger
const PAD := {pow1 = "b0", pow2 = "b2", pow3 = "b3", pow4 = "b1", pow_move = "b9", pow_guard = "a4", pow_ult = "a5"}
const SHARED := ["interact", "light", "heavy", "jump", "block", "aim", "coin"]
const OLD := {weapon = KEY_1, tuning = KEY_2, gear = KEY_3} # where these lived before there were seven powers
var binds := {}
func _ready() -> void:
	binds = DEF.duplicate(true); var c := ConfigFile.new()
	if c.load(PATH) == OK:
		for k: String in v: v[k] = c.get_value("s", k, v[k])
		for a: String in binds: binds[a] = c.get_value("k", a, binds[a])
		if int(c.get_value("k", "_v", 1)) < 2: _move_keys(c)
	apply()
## a file from before: keys somebody chose stay theirs, and the powers take what is left
func _move_keys(c: ConfigFile) -> void:
	for a: String in OLD: if binds[a][0] is int and binds[a][0] == OLD[a]: binds[a] = DEF[a].duplicate()
	binds.lock = [binds.lock[0]]; if not "b4" in binds.journal: binds.journal.append("b4")
	var used := []; for a: String in binds: if not a.begins_with("pow") and c.has_section_key("k", a): used.append(binds[a][0])
	for a: String in PAD:
		var k: Variant = DEF[a][0]; for q: int in [KEY_V, KEY_B, KEY_N, KEY_M, KEY_Y, KEY_U, KEY_I, KEY_O, KEY_7, KEY_8, KEY_9]: if not k in used: break
		else: k = q
		binds[a] = [k]; used.append(k)
func ev(code: Variant) -> InputEvent:
	if code is String:
		var n := (code as String).substr(1).to_int()
		match (code as String)[0]:
			"m": var m := InputEventMouseButton.new(); m.button_index = n; return m
			"b": var b := InputEventJoypadButton.new(); b.button_index = n; return b
			"a": var a := InputEventJoypadMotion.new(); a.axis = n; a.axis_value = 1.0; return a
	var k := InputEventKey.new(); k.physical_keycode = code; return k
func label(a: String) -> String:
	var code: Variant = binds[a][0]
	if code is String: return {"m1": "LMB", "m2": "RMB", "m3": "MMB"}.get(code, str(code))
	return OS.get_keycode_string(code)
func set_v(k: String, x: Variant) -> void: v[k] = x; apply(); save()
func rebind(a: String, code: Variant) -> void:
	for o: String in binds:
		if o != a and typeof(binds[o][0]) == typeof(code) and binds[o][0] == code: binds[o][0] = binds[a][0]
	binds[a][0] = code; apply(); save()
func apply() -> void:
	for a: String in binds:
		if not InputMap.has_action(a): InputMap.add_action(a, 0.4)
		InputMap.action_erase_events(a)
		for code: Variant in binds[a]: InputMap.action_add_event(a, ev(code))
	for a: String in ["powers"] + PAD.keys():
		var n := "pad_" + a; if not InputMap.has_action(n): InputMap.add_action(n, .5)
		InputMap.action_erase_events(n); InputMap.action_add_event(n, ev("b10" if a == "powers" else PAD[a]))
	for d: Array in [["move_l", 0, -1.0], ["move_r", 0, 1.0], ["move_f", 1, -1.0], ["move_b", 1, 1.0]]:
		var m := InputEventJoypadMotion.new(); m.axis = d[1]; m.axis_value = d[2]; InputMap.action_add_event(d[0], m); InputMap.action_set_deadzone(d[0], 0.22)
	if is_inside_tree(): get_tree().root.content_scale_factor = v.ui
	RenderingServer.global_shader_parameter_set("sp_jitter", v.jitter); RenderingServer.global_shader_parameter_set("sp_glow", v.glow); RenderingServer.global_shader_parameter_set("sp_fx", 1.0 if v.moving_fx else 0.0)
	for b: Array in [["Master", v.master], ["Music", v.music], ["SFX", v.sfx], ["Voice", v.voice]]:
		var i := AudioServer.get_bus_index(b[0])
		if i < 0: AudioServer.add_bus(); i = AudioServer.bus_count - 1; AudioServer.set_bus_name(i, b[0]); AudioServer.set_bus_send(i, "Master")
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(b[1], 0.0001)))
	if DisplayServer.get_name() != "headless": DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	changed.emit()
func save() -> void:
	var c := ConfigFile.new()
	for k: String in v: c.set_value("s", k, v[k])
	for a: String in binds: c.set_value("k", a, binds[a])
	c.set_value("k", "_v", 2); c.save(PATH)
