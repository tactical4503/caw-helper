class_name Harness
extends Node
## Drives the real game. Screens are opened by the same calls and events a person causes; results are printed as PASS/FAIL.
var main: Node; var dir := ""; var args: PackedStringArray; var always := false; var fails := 0; var n := 0
func boot() -> void:
	args = OS.get_cmdline_user_args(); dir = args[0] if args.size() else "/tmp"; get_tree().root.set_meta("test", true); Sfx.on = false; main = load("res://main.tscn").instantiate(); add_child(main)
	for i in 12: await get_tree().process_frame
	RenderingServer.render_loop_enabled = always
func frames(k := 1) -> void: for i in k: await get_tree().process_frame
func secs(t: float) -> void: await get_tree().create_timer(t, true).timeout
## Frames are only drawn around a screenshot. Needs --fixed-fps 60 (tools/gd.sh passes it); drop this if the game ever uses GPU particles.
func shot(name_: String) -> void:
	RenderingServer.render_loop_enabled = true; await frames(4); while main and main.ui.photo.q.size() + main.ui.photo.wait > 0: await frames(1)
	await frames(2); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/" + name_ + ".png"); RenderingServer.render_loop_enabled = always
func ok(c: bool, what: String) -> void:
	n += 1; print(("PASS " if c else "FAIL ") + what); if not c: fails += 1
func key(code: int) -> void:
	for d in [true, false]: var e := InputEventKey.new(); e.keycode = code; e.physical_keycode = code; e.pressed = d; Input.parse_input_event(e); await frames(2)
func pad(b: int) -> void:
	for d in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = d; Input.parse_input_event(e); await frames(2)
func click(p: Vector2) -> void:
	var q := get_viewport().get_screen_transform() * p; var m := InputEventMouseMotion.new(); m.position = q; m.global_position = q; Input.parse_input_event(m); await frames(1)
	for d in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = q; e.global_position = q; e.pressed = d; Input.parse_input_event(e); await frames(2)
func btn(t: String) -> Button:
	for b: Button in main.ui.root.find_children("*", "Button", true, false): if (b.text.begins_with(t) or "File %s" % b.get_meta("file", 0) == t or b.get_meta("says", "") == t) and b.is_visible_in_tree(): return b
	return null
func press(t: String) -> bool:
	var b := btn(t); if b == null: ok(false, "button exists: " + t); return false
	await click(b.get_global_rect().get_center()); return true
func finish() -> void:
	ok(Sfx.missing.is_empty(), "no missing sounds %s" % [Sfx.missing.keys()]); print("DONE %d checks, %d failed" % [n, fails]); get_tree().quit(1 if fails else 0)
## a new file, straight to the fitting booth (the first night has its own test: prison)
func to_booth(n: int) -> void:
	Cfg.v.seen_weller = true; await press("File %d" % n); await secs(.4); await shot("02_again"); await press("Start in Carbon Hill, that morning");
	for i in 120: if not main.ui.screen is Creator: await secs(.1)
	await secs(1.0)
