class_name Intro
extends Control
## A character arrives. The name is set as large as the screen allows, in type that belongs to them, over a camera already looking at them.
signal over
const LEN := 4.2
var P := {}; var id := ""; var t := 0.0; var on := false; var hit := false
func _init() -> void: Ui.full(self); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
func play(id_: String) -> void: id = id_; P = People.get_(id_); t = 0; on = true; hit = false; visible = true; Sfx.play(P.get("cue", "sting"))
func skip() -> void: if on and t > .6: t = maxf(t, LEN - .45)
func _process(d: float) -> void:
	if not on: return
	t += d / maxf(Engine.time_scale, .01); if t > .62 and not hit: hit = true; Sfx.play("stamp", null, -4)
	queue_redraw(); if t >= LEN: on = false; visible = false; over.emit()
func _e(a: float, b: float) -> float: var x := clampf((t - a) / (b - a), 0, 1); return 1 - pow(1 - x, 3)
func _draw() -> void:
	if P.is_empty(): return
	var W := size.x; var H := size.y; var out := 1 - clampf((t - LEN + .45) / .45, 0, 1); var a := clampf(t * 4, 0, 1) * out; var c := Color(P.col); var ink := Color(Ui.INK, .93 * a); var z := Color(Ui.INK, 0)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(W * .34, 0), Vector2(W * .24, H), Vector2(0, H)]), PackedColorArray([ink, ink, ink, ink])); draw_polygon(PackedVector2Array([Vector2(W * .34, 0), Vector2(W * .74, 0), Vector2(W * .62, H), Vector2(W * .24, H)]), PackedColorArray([ink, z, z, ink])); var bar := 34.0 * _e(0, .3) * out; draw_rect(Rect2(0, 0, W, bar), Color(Ui.INK, a)); draw_rect(Rect2(0, H - bar, W, bar), Color(Ui.INK, a))
	var words: PackedStringArray = (P.n as String).split(" "); if words.size() == 1: words = PackedStringArray([P.n])
	var f: Font = Ui.face[P.face]; var up: bool = P.face != "mincho"; var x := 40.0; var y := H * .36 if P.face != "caps" else H * .4; var i := 0; var maxw := W * .58
	for w: String in words:
		if up: w = w.to_upper()
		var base := {mincho = 128, caps = 176, dots = 92}[P.face] as int; var tw := f.get_string_size(w, 0, -1, base).x; if tw > maxw: base = int(base * maxw / tw); tw = f.get_string_size(w, 0, -1, base).x
		var k := _e(.08 + i * .12, .5 + i * .12); var o := Vector2(x - (1 - k) * 260 + (0 if i == 0 else 26), y); if P.face == "dots": o.x += (6.0 if sin(t * 40 + i) > .93 else 0.0) * Cfg.v.flash; draw_string(f, o + Vector2(4, 0), w, 0, -1, base, Color(Ui.STAMP, .7 * a * k))
		draw_string(f, o + Vector2(3, 4), w, 0, -1, base, Color(0, 0, 0, .6 * a * k)); draw_string(f, o, w, 0, -1, base, Color(c if i == words.size() - 1 else Ui.BONE, a * k)); y += base * (.86 if P.face == "mincho" else (.92 if P.face == "caps" else 1.0)); i += 1
	y -= 40 if P.face != "caps" else 128; var L := _e(.45, .9); draw_line(Vector2(x, y), Vector2(x + 420 * L, y), Color(c, a), 2); var n := int(clampf((t - .7) * 34, 0, P.t.length())); draw_string(Ui.font("sub"), Vector2(x, y + 34), P.t.substr(0, n), 0, -1, 28, Color(Ui.BONE, a)); var b := clampf((t - 1.4) * 2, 0, 1) * a; draw_multiline_string(Ui.body, Vector2(x, y + 60), P.line, 0, 430, Ui.fs(17), 3, Color(Ui.BONE, .85 * b)); draw_string(Ui.mono, Vector2(x, y + 64 + Ui.body.get_multiline_string_size(P.line, 0, 430, Ui.fs(17)).y), P.at, 0, -1, Ui.fs(13), Color(Ui.ASH, b))
	if t > .62: var s := lerpf(1.7, 1.0, clampf((t - .62) * 9, 0, 1)); var q := Vector2(W - 170, 92); draw_set_transform(q, -.11, Vector2(s, s)); draw_rect(Rect2(-86, -22, 172, 44), Color(Ui.STAMP, .9 * a), false, 3); draw_rect(Rect2(-81, -17, 162, 34), Color(Ui.STAMP, .5 * a), false, 1); draw_string(Ui.bold, Vector2(-86, 9), "ON RECORD", HORIZONTAL_ALIGNMENT_CENTER, 172, 25, Color(Ui.STAMP, .95 * a)); draw_set_transform(Vector2.ZERO)
