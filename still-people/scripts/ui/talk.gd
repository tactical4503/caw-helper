class_name Talk
extends Control
## Conversation. No box: the scene darkens from below, the speaker's name is set large in their own colour, and the words sit under it.
const NOISE := "#%&/=+*?<>|:;0123456789"
var col := Ui.vb(2); var who := Ui.text("name", ""); var sub := Ui.text("tiny", ""); var txt := Ui.text("speech", "", true); var opts := Ui.vb(2); var more := Ui.text("small", ""); var line := ""; var shown := 0.0; var full := 0; var rate := 60.0; var signal_ := false; var id := ""; var t := 0.0; var mat := ShaderMaterial.new(); var tint := Ui.BONE; var narr := false; var hold := 0.0; var show_a := 0.0
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; mat.shader = preload("res://shaders/signal.gdshader"); add_child(col); col.mouse_filter = MOUSE_FILTER_IGNORE; var h := Ui.hb(14); col.add_child(h); h.add_child(who); sub.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(sub); who.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; sub.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; col.add_child(txt); col.add_child(opts); more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; col.add_child(more); visible = false
	for l: Label in [who, sub, txt, more]: l.add_theme_color_override("font_outline_color", Color(.03, .02, .05, .8)); l.add_theme_constant_override("outline_size", 6)
func speak(name_: String, text: String) -> void:
	id = People.id_of(name_); var P := People.get_(id); narr = name_ == ""; signal_ = id == "receiver"; tint = Color(P.col) if P.size() else (Ui.BONE if not narr else Ui.ASH); rate = P.get("rate", 58.0) if not narr else 46.0; line = text; full = text.length(); shown = 0; hold = 0; visible = true
	var role := "wire" if signal_ else ("sub" if narr else "speech"); txt.add_theme_font_override("font", Ui.font(role)); txt.add_theme_font_size_override("font_size", Ui.fs((21 if narr else 20) * Cfg.v.sub)); txt.add_theme_color_override("font_color", Ui.PHONE if signal_ else Ui.BONE); txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if narr else HORIZONTAL_ALIGNMENT_LEFT; txt.material = mat if signal_ else null; mat.set_shader_parameter("amt", Cfg.v.flash)
	who.get_parent().visible = not narr; who.text = "" if narr else (P.n if P.size() else name_); who.add_theme_color_override("font_color", tint); who.add_theme_font_override("font", Ui.font("wire" if signal_ else "name")); who.add_theme_font_size_override("font_size", Ui.fs(28 if signal_ else 32)); who.material = txt.material; sub.text = "" if P.is_empty() or not People.met(id) else P.t; _put(); _lay()
func done() -> bool: return shown >= full
func finish() -> void: shown = full; _put()
func _put() -> void:
	if signal_ and not done():
		var n := int(shown); var s := line.substr(0, n)
		for i in mini(3, full - n): s += NOISE[randi() % NOISE.length()] if line[n + i] != " " else " "
		txt.text = s + line.substr(n + 3); txt.visible_characters = n + 3; return
	txt.text = line; txt.visible_characters = -1 if done() else int(shown)
func _lay() -> void:
	var W := size.x; var w := minf(W - 72, 760); custom_minimum_size = Vector2.ZERO; col.custom_minimum_size.x = w; txt.custom_minimum_size = Vector2(w, Ui.fs(24 * Cfg.v.sub) * (2 if opts.get_child_count() == 0 else 1)); col.reset_size(); col.position = Vector2((W - w) / 2 if narr or W < 1000 else maxf(36, W / 2 - 420), size.y - col.get_combined_minimum_size().y - 22)
func _process(d: float) -> void:
	show_a = move_toward(show_a, 1.0 if visible else 0.0, d * 6); if not visible: return
	t += d; if not done():
		if hold > 0: hold -= d
		else:
			var a := int(shown); shown = minf(shown + rate * d, full); _put(); if int(shown) > a and a < full and line[a] in ".?!," and a < full - 1: hold = .16 if line[a] != "," else .07
	_lay(); queue_redraw()
func _draw() -> void:
	var y := col.position.y - 46; var a := show_a; var cl := Color(Ui.INK, .94 * a); var z := Color(Ui.INK, 0); draw_polygon(PackedVector2Array([Vector2(0, y), Vector2(size.x, y), Vector2(size.x, y + 90), Vector2(0, y + 90)]), PackedColorArray([z, z, Color(Ui.INK, .72 * a), Color(Ui.INK, .72 * a)])); draw_polygon(PackedVector2Array([Vector2(0, y + 90), Vector2(size.x, y + 90), size, Vector2(0, size.y)]), PackedColorArray([Color(Ui.INK, .72 * a), Color(Ui.INK, .72 * a), cl, cl]))
	if narr: return
	var x := col.position.x; var ny = col.position.y + who.get_parent().size.y - 2
	if signal_: # a line with something on it
		var pts := PackedVector2Array(); var k := 1.0 if not done() else .15; for i in 90: var u := i / 89.0; pts.append(Vector2(lerpf(x, x + col.size.x, u), ny + sin(u * 60 + t * 20) * sin(u * 7 + t * 3) * 6 * k * sin(u * PI)))
		draw_polyline(pts, Color(Ui.PHONE, .7 * a), 1.5)
	else: draw_line(Vector2(x, ny), Vector2(x + col.size.x * minf(a, 1), ny), Color(tint, .55 * a), 1.0); draw_rect(Rect2(x - 12, col.position.y + 8, 4, who.get_parent().size.y - 10), Color(tint, a))
