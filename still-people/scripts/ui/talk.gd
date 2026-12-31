class_name Talk
extends Control
## Conversation. Each sort of line has its own look, so nobody has to work out who is talking:
##   somebody else  a card with a name tab in their colour, serif     you  sans, set in from the right, tan tab
##   thinking, and things that are simply so  italic, no tab           the Receiver  blue card, dot type, a line with something on it
## What you can say back is always a list to the right, numbered. The room behind is never darkened.
const NOISE := "#%&/=+*?<>|:;0123456789"
var box := PanelContainer.new(); var col := Ui.vb(6); var who := Ui.text("name", "", false, Color.TRANSPARENT, 24); var sub := Ui.text("small", ""); var txt := Ui.text("speech", "", true); var opts := Ui.vb(4); var optbox := PanelContainer.new(); var more := Ui.text("small", ""); var line := ""; var shown := 0.0; var full := 0; var rate := 60.0; var signal_ := false; var id := ""; var t := 0.0; var mat := ShaderMaterial.new(); var tint := Ui.BONE; var narr := false; var mine := false; var hold := 0.0; var show_a := 0.0
var log_: Array = []; var past := PanelContainer.new(); var pastl := Ui.vb(10)
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; mat.shader = preload("res://shaders/signal.gdshader"); add_child(box); box.mouse_filter = MOUSE_FILTER_IGNORE; box.add_child(col); col.mouse_filter = MOUSE_FILTER_IGNORE; add_child(optbox); optbox.add_child(opts); optbox.mouse_filter = MOUSE_FILTER_IGNORE
	var h := Ui.hb(12); h.name = "Name"; add_child(h); h.add_child(who); sub.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(sub); who.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; sub.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; col.add_child(txt); more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; more.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; add_child(more); visible = false
	past.add_theme_stylebox_override("panel", Ui.box("ink", 12, 18)); past.visible = false; add_child(past); past.add_child(Ui.scroll(pastl)); optbox.add_theme_stylebox_override("panel", Ui.box("ink", 12, 10))
func speak(name_: String, text: String) -> void:
	id = People.id_of(name_); var P := People.get_(id); mine = name_ != "" and (name_ == People.you() or name_.begins_with("You")); narr = name_ == ""; signal_ = id == "receiver"; tint = Color(P.col).lightened(.12) if P.size() else (Ui.TAN if not narr else Ui.ASH); if mine: tint = Ui.TAN
	rate = P.get("rate", 58.0) if not narr else 46.0; line = text; full = text.length(); shown = 0; hold = 0; visible = true; past.visible = false; log_.append([name_, text]); if log_.size() > 40: log_.pop_front()
	var role := "wire" if signal_ else ("thought" if narr else ("body" if mine else "speech")); txt.add_theme_font_override("font", Ui.font(role)); txt.add_theme_font_size_override("font_size", Ui.fs({wire = 23, thought = 21, body = 21, speech = 21}[role] * Cfg.v.sub)); txt.add_theme_color_override("font_color", {wire = Color("#c4d8ee"), thought = Color("#e3dcea")}.get(role, Ui.BONE)); txt.material = mat if signal_ else null; mat.set_shader_parameter("amt", Cfg.v.flash)
	var s := Ui.cut(Ui.flat(Color("#1a2330f5") if signal_ else (Color("#1d1a20f2") if narr else Color(Ui.NIGHT, .96)), Color.TRANSPARENT, 0, 16), 14); s.set_content_margin_all(18); s.set("border_width_" + ("top" if narr else ("right" if mine else "left")), 2 if narr else 5); s.border_color = Ui.PHONE if signal_ else (Ui.BRUISE if narr else tint); box.add_theme_stylebox_override("panel", s)
	who.get_parent().visible = not narr; who.text = "" if narr else (P.n if P.size() else name_); who.add_theme_color_override("font_color", Ui.NIGHT); who.add_theme_font_override("font", Ui.font("wire" if signal_ else "name")); who.add_theme_font_size_override("font_size", Ui.fs(22)); sub.text = "" if P.is_empty() or not People.met(id) else P.t; sub.add_theme_color_override("font_color", Color(Ui.NIGHT, .85)); _put(); _lay()
func done() -> bool: return shown >= full
func finish() -> void: shown = full; _put()
func _put() -> void:
	if signal_ and not done():
		var n := int(shown); var s := line.substr(0, n)
		for i in mini(3, full - n): s += NOISE[randi() % NOISE.length()] if line[n + i] != " " else " "
		txt.text = s + line.substr(n + 3); txt.visible_characters = n + 3; return
	txt.text = line; txt.visible_characters = -1 if done() else int(shown)
## what has been said, for anybody who pressed on too soon
func earlier() -> void:
	past.visible = not past.visible; if not past.visible: return
	Ui.clear(pastl); pastl.add_child(Ui.text("label", "Said so far"))
	for q: Array in log_:
		var v := Ui.vb(0); pastl.add_child(v)
		if q[0] != "": v.add_child(Ui.text("small", q[0], false, Ui.TAN))
		v.add_child(Ui.text("body", q[1], true) if q[0] != "" else Ui.text("thought", q[1], true, Color.TRANSPARENT, 18))
	Sfx.play("paper", null, -8); await get_tree().process_frame; await get_tree().process_frame; (pastl.get_parent() as ScrollContainer).scroll_vertical = 99999
func _lay() -> void:
	var W := size.x; var many := opts.get_child_count() > 0; var ow := minf(W * .36, 470.0) if many else 0.0; var w := minf(W - 96 - (ow + 16 if many else 0.0), 700.0 if not many else 640.0); optbox.visible = many
	txt.custom_minimum_size = Vector2(w - 40, Ui.fs(28 * Cfg.v.sub) * (2 if not many else 1)); box.custom_minimum_size = Vector2(w, 0); box.reset_size(); var tot := w + (ow + 16 if many else 0.0); var x := (W - tot) / 2 + (90 if mine and not many else 0); var bh := box.get_combined_minimum_size().y; var by := size.y - 34; box.position = Vector2(x, by - bh)
	if many: optbox.custom_minimum_size = Vector2(ow, 0); optbox.reset_size(); optbox.position = Vector2(x + w + 16, by - optbox.get_combined_minimum_size().y); if optbox.position.y > box.position.y: box.position.y = optbox.position.y; box.position.y = minf(box.position.y, by - bh)
	var h: Control = who.get_parent(); h.reset_size(); var hs := h.get_combined_minimum_size(); h.position = Vector2(x + 14 if not mine else x + w - hs.x - 14, box.position.y - hs.y - 3); more.reset_size(); more.position = Vector2(x + w - more.get_combined_minimum_size().x, box.position.y + bh + 6)
	past.custom_minimum_size = Vector2(minf(620, W - 80), size.y * .52); past.reset_size(); past.position = Vector2((W - past.size.x) / 2, size.y * .08)
func _process(d: float) -> void:
	show_a = 1.0 if Cfg.v.still else move_toward(show_a, 1.0 if visible else 0.0, d * 7); if not visible: return
	t += d; if not done():
		if hold > 0: hold -= d
		else:
			var a := int(shown); shown = minf(shown + rate * d, full); _put(); if int(shown) > a and a < full and line[a] in ".?!," and a < full - 1: hold = .16 if line[a] != "," else .07
	_lay(); queue_redraw()
func _draw() -> void:
	var h: Control = who.get_parent()
	if not narr: # the tab on the folder
		var r := Rect2(h.position, h.size).grow_individual(14, 4, 18, 4); draw_colored_polygon([r.position, r.position + Vector2(r.size.x - 12, 0), r.position + Vector2(r.size.x, 12), r.end, r.position + Vector2(0, r.size.y)], Ui.PHONE if signal_ else tint)
	if signal_:
		var pts := PackedVector2Array(); var k := 1.0 if not done() else .15; var x := box.position.x + 16; var w := box.size.x - 32; var y := box.position.y + 9; for i in 90: var u := i / 89.0; pts.append(Vector2(x + w * u, y + sin(u * 60 + t * 20) * sin(u * 7 + t * 3) * 6 * k * sin(u * PI)))
		draw_polyline(pts, Ui.PHONE, 1.5)
	if more.visible: draw_rect(Rect2(more.position, more.size).grow_individual(10, 2, 10, 2), Color(Ui.NIGHT, .92))
