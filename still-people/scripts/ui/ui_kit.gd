class_name Ui
extends RefCounted
## The design system. Carbon Hill's land office after dark: carbon paper, hairlines, one red stamp. See docs/INTERFACE.md for the rules.
## Colour carries meaning: BONE is information, SODIUM is something to act on, STAMP is danger or a decision, PHONE is the Receiver, ASH is quiet.
const INK := Color("#0d0a11"); const NIGHT := Color("#17131f"); const SLATE := Color("#262033"); const BONE := Color("#ece4d0"); const ASH := Color("#a0968e"); const STAMP := Color("#d8432b"); const SODIUM := Color("#eaa83a"); const PHONE := Color("#74c8b4"); const VIOLET := Color("#9a88cc"); const LINE := Color("#ece4d033")
## role = [face, size, tracking px, colour, capitals]
const ROLE := {
	title = ["mincho", 54, 0, BONE, false], name = ["mincho", 34, 1, BONE, false], heading = ["mincho", 28, 0, BONE, false], sub = ["mincho", 21, 0, BONE, false],
	boss = ["caps", 54, 5, BONE, true], place = ["caps", 66, 7, BONE, true], numeral = ["caps", 40, 2, SODIUM, true],
	body = ["read", 18, 0, BONE, false], speech = ["read", 20, 0, BONE, false], small = ["read", 16, 0, ASH, false], label = ["bold", 15, 1, SODIUM, false], item = ["bold", 17, 0, BONE, false], note = ["bold", 17, 0, BONE, false], warn = ["bold", 17, 0, STAMP, false],
	stat = ["dots", 16, 0, BONE, false], wire = ["dots", 24, 1, PHONE, false], tiny = ["dots", 14, 0, ASH, false]}
const SAFE := 24.0
static var th: Theme; static var face := {}; static var _var := {}; static var body: Font; static var bold: Font; static var mono: Font; static var big: Font; static var caps: Font
static func _load() -> void:
	if face.size(): return
	for q: Array in [["mincho", "shippori-mincho-b1-latin-800"], ["caps", "six-caps-latin-400"], ["read", "barlow-semi-condensed-latin-400"], ["bold", "barlow-semi-condensed-latin-600"], ["dots", "dotgothic16-latin-400"]]: face[q[0]] = load("res://assets/fonts/%s-normal.woff2" % q[1])
	body = face.read; bold = face.bold; mono = face.dots; big = face.mincho; caps = face.caps
## a role's font with its tracking applied
static func font(role: String) -> Font:
	_load(); var r: Array = ROLE[role]; if r[2] == 0: return face[r[0]]
	if not _var.has(role): var v := FontVariation.new(); v.base_font = face[r[0]]; v.spacing_glyph = r[2]; _var[role] = v
	return _var[role]
static func fs(n: float) -> int: return roundi(n * Cfg.v.text)
## text in a role. wrap = break onto new lines; without it long text ends in an ellipsis instead of running out of its box
static func text(role: String, t: String, wrap := false, col := Color.TRANSPARENT, size := 0) -> Label:
	var r: Array = ROLE[role]; var l := Label.new(); l.text = t; l.uppercase = r[4]; l.add_theme_font_override("font", font(role)); l.add_theme_font_size_override("font_size", fs(size if size > 0 else r[1])); l.add_theme_color_override("font_color", r[3] if col.a == 0 else col); l.add_theme_constant_override("line_spacing", 2 if r[0] == "read" else -4)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else: l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l
static func label(t: String, size := 15, col := BONE, f: Font = null, wrap := false) -> Label:
	_load(); var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", fs(maxi(size, 14) + (1 if size < 16 else 0))); l.add_theme_color_override("font_color", col); if f: l.add_theme_font_override("font", f)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
static func head(t: String, size := 28, col := BONE) -> Label: return text("heading", t, false, col, size)
static func flat(c: Color, bc := Color.TRANSPARENT, w := 0, pad := 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.border_color = bc; s.set_border_width_all(w); s.content_margin_left = pad + 4; s.content_margin_right = pad + 4; s.content_margin_top = pad * .5; s.content_margin_bottom = pad * .5; s.anti_aliasing = false; return s
static func edge(c: Color, side: String, bc: Color, w := 1, pad := 6.0) -> StyleBoxFlat: var s := flat(c, bc, 0, pad); s.set("border_width_" + side, w); return s
static func box(kind: String, _m := 12.0, pad := 14.0) -> StyleBox:
	match kind:
		"note": var s := edge(Color(INK, .88), "left", PHONE, 3, pad); s.content_margin_top = pad * .6; s.content_margin_bottom = pad * .6; return s
		"paper": var s := StyleBoxTexture.new(); s.texture = load("res://assets/tex/ui_form.webp"); s.set_content_margin_all(pad); return s
	var s := flat(Color(INK, .93), LINE, 1, pad); s.set_content_margin_all(pad); return s
static func theme() -> Theme:
	_load(); var t := Theme.new(); th = t; t.default_font = body; t.default_font_size = fs(16); t.set_color("font_color", "Label", BONE)
	for ty in ["Button", "OptionButton", "CheckButton", "CheckBox"]:
		t.set_font("font", ty, bold); t.set_font_size("font_size", ty, fs(16)); for q: Array in [["font_color", BONE], ["font_hover_color", INK], ["font_focus_color", BONE], ["font_pressed_color", BONE], ["font_hover_pressed_color", BONE], ["font_disabled_color", Color(BONE, .32)]]: t.set_color(q[0], ty, q[1])
		t.set_stylebox("normal", ty, edge(Color(SLATE, .55), "bottom", LINE)); t.set_stylebox("hover", ty, flat(BONE)); t.set_stylebox("pressed", ty, edge(Color("#8e2718"), "left", STAMP, 4)); t.set_stylebox("hover_pressed", ty, edge(Color("#a83420"), "left", BONE, 4)); t.set_stylebox("disabled", ty, edge(Color(SLATE, .2), "bottom", Color(LINE, .1))); t.set_stylebox("focus", ty, _focus())
	t.set_stylebox("panel", "PanelContainer", box("ink")); t.set_stylebox("panel", "PopupPanel", box("ink")); t.set_stylebox("slider", "HSlider", flat(Color(BONE, .22), Color.TRANSPARENT, 0, 1)); t.set_stylebox("grabber_area", "HSlider", flat(STAMP, Color.TRANSPARENT, 0, 1)); t.set_stylebox("grabber_area_highlight", "HSlider", flat(SODIUM, Color.TRANSPARENT, 0, 1)); t.set_icon("grabber", "HSlider", _grab(BONE)); t.set_icon("grabber_highlight", "HSlider", _grab(SODIUM)); t.set_stylebox("focus", "HSlider", _focus())
	t.set_stylebox("normal", "LineEdit", edge(Color(INK, .9), "bottom", SODIUM, 1)); t.set_color("font_color", "LineEdit", BONE); t.set_color("font_placeholder_color", "LineEdit", ASH); t.set_stylebox("focus", "LineEdit", _focus()); t.set_color("caret_color", "LineEdit", STAMP); t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	for sb in ["VScrollBar", "HScrollBar"]: t.set_stylebox("scroll", sb, flat(Color(BONE, .07), Color.TRANSPARENT, 0, 0)); t.set_stylebox("grabber", sb, flat(Color(BONE, .35), Color.TRANSPARENT, 0, 1)); t.set_stylebox("grabber_highlight", sb, flat(SODIUM, Color.TRANSPARENT, 0, 1)); t.set_stylebox("grabber_pressed", sb, flat(STAMP, Color.TRANSPARENT, 0, 1))
	t.set_stylebox("panel", "PopupMenu", flat(INK, ASH, 1)); t.set_color("font_color", "PopupMenu", BONE); t.set_color("font_hover_color", "PopupMenu", INK); t.set_stylebox("hover", "PopupMenu", flat(BONE)); t.set_stylebox("panel", "TooltipPanel", flat(INK, SODIUM, 1)); t.set_color("font_color", "TooltipLabel", BONE)
	for ty in ["CheckButton", "CheckBox"]: for q: Array in [["checked", true], ["unchecked", false]]: t.set_icon(q[0], ty, _tick(q[1])); t.set_icon(q[0] + "_disabled", ty, _tick(q[1]))
	return t
static func _focus() -> StyleBoxFlat: var f := flat(Color(0, 0, 0, 0), SODIUM, 0); f.draw_center = false; f.border_width_left = 4; f.border_width_bottom = 2; f.expand_margin_left = 4; return f
static func _grab(c: Color) -> ImageTexture: var i := Image.create(6, 18, false, Image.FORMAT_RGBA8); i.fill(c); return ImageTexture.create_from_image(i)
static func _tick(on: bool) -> ImageTexture: # a punched card: the hole is filled when it is on
	var i := Image.create(30, 14, false, Image.FORMAT_RGBA8); i.fill(Color(BONE, .16)); i.fill_rect(Rect2i(15 if on else 2, 2, 13, 10), SODIUM if on else Color(BONE, .45)); return ImageTexture.create_from_image(i)
static func button(t: String, fn: Callable, w := 0.0, toggle := false) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(w, 30); b.toggle_mode = toggle; b.pressed.connect(func() -> void: Sfx.play("ui_ok"); fn.call()); b.focus_entered.connect(func() -> void: Sfx.play("ui_move", null, -8)); b.mouse_entered.connect(func() -> void: Sfx.play("ui_move", null, -14)); return b
## an index entry: big serif line, no box, slides out when chosen
static func entry(t: String, fn: Callable, size := 24, on := false) -> Button:
	var b := button(t, fn, 0, false); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_override("font", font("heading")); b.add_theme_font_size_override("font_size", fs(size)); b.add_theme_color_override("font_color", BONE if on else Color(BONE, .62)); b.add_theme_color_override("font_hover_color", SODIUM); b.add_theme_color_override("font_focus_color", SODIUM if not on else BONE)
	var e := StyleBoxEmpty.new(); e.content_margin_left = 12; e.content_margin_right = 8; for k in ["normal", "disabled"]: b.add_theme_stylebox_override(k, e if not on else edge(Color.TRANSPARENT, "left", STAMP, 5, 8))
	b.add_theme_stylebox_override("hover", edge(Color(BONE, .06), "left", SODIUM, 5, 8)); b.add_theme_stylebox_override("focus", edge(Color(BONE, .06), "left", SODIUM, 5, 8)); b.add_theme_stylebox_override("pressed", edge(Color(BONE, .1), "left", STAMP, 5, 8)); return b
static func panel(kind := "ink", pad := 14.0) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(kind, 12, pad)); return p
static func vb(sep := 6) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func hb(sep := 6) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
## numbers and tags in a row: never shortened
static func tag(l: Label) -> Label: l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; l.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; return l
static func grow(c: Control) -> Control: c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return c
static func rule(c := LINE, h := 1) -> ColorRect: var r := ColorRect.new(); r.color = c; r.custom_minimum_size.y = h; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; return r
## label .......... value
static func pair(k: String, v: String, vc := BONE) -> HBoxContainer: var h := hb(8); var a := text("small", k); h.add_child(a); var r := rule(); r.size_flags_vertical = Control.SIZE_SHRINK_END; h.add_child(grow(r)); var b := text("item", v, false, vc); b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; h.add_child(b); return h
## left and right go along a row of buttons even when it has wrapped onto two lines
static func chain(row: Control) -> void:
	var L := row.find_children("*", "Control", true, false).filter(func(c: Control) -> bool: return c.focus_mode == Control.FOCUS_ALL); for i in L.size() - 1: L[i].focus_neighbor_right = L[i].get_path_to(L[i + 1]); L[i + 1].focus_neighbor_left = L[i + 1].get_path_to(L[i])
static func scroll(c: Control) -> ScrollContainer: var s := ScrollContainer.new(); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.follow_focus = true; s.size_flags_vertical = Control.SIZE_EXPAND_FILL; grow(s); grow(c); s.add_child(c); return s
static func slider(name: String, lo: float, hi: float, val: float, fn: Callable, step := .01, w := 120.0, show := true) -> HBoxContainer:
	var h := hb(6); var l := label(name, 14); l.custom_minimum_size.x = w; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; h.add_child(l); var s := HSlider.new(); s.min_value = lo; s.max_value = hi; s.step = step; s.value = val; grow(s); s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.custom_minimum_size = Vector2(80, 20); h.add_child(s); var v := label(_num(val, step), 13, SODIUM, mono); v.custom_minimum_size.x = 38; v.visible = show; h.add_child(v); s.value_changed.connect(func(x: float) -> void: v.text = _num(x, step); fn.call(x)); s.name = "S"; h.set_meta("slider", s)
	s.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.double_click: s.value = clampf(0.0, lo, hi)); return h
static func _num(x: float, step: float) -> String: return str(int(x)) if step >= 1 else "%.2f" % x
static func icon(n: String, sz := 40) -> TextureRect: var t := pic(Lib.icon(n), Vector2(sz, sz)); t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if Lib.card_names.has(n) else CanvasItem.TEXTURE_FILTER_NEAREST; return t
static func pic(x: Texture2D, sz: Vector2, cover := false) -> TextureRect: var t := TextureRect.new(); t.texture = x; t.custom_minimum_size = sz; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; return t
## what a control does, in a sentence. The bar at the foot of every screen reads it out when the control is chosen or pointed at
static func help(c: Control, t: String) -> Control: c.set_meta("help", t); return c
static func clear(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()
static func full(c: Control) -> Control: c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); return c
static func at(c: Control, l: float, t: float, r: float, b: float) -> Control: full(c); c.offset_left = l; c.offset_top = t; c.offset_right = -r; c.offset_bottom = -b; return c
static func first_focus(n: Node) -> void:
	if not is_instance_valid(n): return
	for b in n.find_children("*", "Button", true, false): if b.is_visible_in_tree() and not b.disabled and b.focus_mode != Control.FOCUS_NONE: b.grab_focus(); return

## Full-screen background: carbon paper, registration crosses, a form number, the edge of something cropped.
class Sheet extends Control:
	var form := "FORM 9"; var side := ""; var art: Texture2D; var dim := 0.0; var t := 0.0
	func _init(f := "FORM 9", s := "", a: Texture2D = null, d := 0.0) -> void: form = f; side = s; art = a if a else load("res://assets/tex/ui_carbon.webp"); dim = d; mouse_filter = MOUSE_FILTER_STOP; Ui.full(self)
	func _process(d: float) -> void: if t < 1: t = minf(t + d * 4, 1); queue_redraw()
	func _draw() -> void:
		if dim > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(Ui.INK, dim * t))
		else:
			var x := art; var z := x.get_size() * maxf(size.x / x.get_width(), size.y / x.get_height()); draw_texture_rect(x, Rect2((size - z) / 2, z), false)
		var c := Color(Ui.BONE, .45 * t); for p: Vector2 in [Vector2(12, 12), Vector2(size.x - 12, 12), Vector2(12, size.y - 12), Vector2(size.x - 12, size.y - 12)]: draw_line(p - Vector2(5, 0), p + Vector2(5, 0), c); draw_line(p - Vector2(0, 5), p + Vector2(0, 5), c)
## A rubber stamp, set slightly wrong.
class Mark extends Control:
	var txt := ""; var col := Ui.STAMP; var sz := 22; var tilt := -.06
	func _init(x: String, c := Ui.STAMP, s := 22, r := -.06) -> void: txt = x.to_upper(); col = c; sz = Ui.fs(s); tilt = r; mouse_filter = MOUSE_FILTER_IGNORE; var w := Ui.bold.get_string_size(txt, 0, -1, sz); custom_minimum_size = Vector2(w.x + 26, w.y + 14); size_flags_horizontal = SIZE_SHRINK_BEGIN
	func _draw() -> void:
		var w := custom_minimum_size; draw_set_transform(w / 2, tilt); draw_rect(Rect2(-w / 2 + Vector2(3, 5), w - Vector2(6, 10)), Color(col, .85), false, 2); draw_rect(Rect2(-w / 2 + Vector2(6, 8), w - Vector2(12, 16)), Color(col, .4), false, 1); draw_string(Ui.bold, Vector2(-w.x / 2 + 13, sz * .34), txt, 0, -1, sz, Color(col, .92))
		for i in 26: var q := Vector2(fposmod(sin(i * 12.9) * 4375.5, 1.0) * w.x, fposmod(sin(i * 78.2) * 943.5, 1.0) * w.y) - w / 2; draw_rect(Rect2(q, Vector2(2 + i % 3, 1)), Color(Ui.INK, .7))
## five punched holes. was: what it is being compared with; a hole gained is green, a hole lost is red
class Pips extends Control:
	var n := 0; var of := 5; var was := -1
	func _init(v := 0, m := 5, w := -1) -> void: n = v; of = m; was = w; custom_minimum_size = Vector2(m * 16, 14); size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void: for i in of: draw_rect(Rect2(i * 16, 1, 11, 11), (Ui.PHONE if was >= 0 and i >= was else Ui.SODIUM) if i < n else (Color(Ui.STAMP, .75) if i < was else Color(Ui.BONE, .16)))
## 0..100, with a notch wherever reaching it does something
class Measure extends Control:
	var n := 0; var name_ := ""; var says := ""; var at := []
	func _init(t: String, s: String, v: int, g: Array) -> void: name_ = t; says = s; n = v; at = g; custom_minimum_size = Vector2(216, 32 * Cfg.v.text)
	func _draw() -> void:
		var w := size.x; var y := size.y - 7; draw_string(Ui.body, Vector2(0, y - 7), name_, 0, -1, Ui.fs(15), Ui.BONE); draw_string(Ui.body, Vector2(w * .4, y - 7), says, HORIZONTAL_ALIGNMENT_RIGHT, w * .6, Ui.fs(13), Ui.ASH)
		draw_rect(Rect2(0, y, w, 5), Color(Ui.BONE, .16)); draw_rect(Rect2(0, y, w * n / 100.0, 5), Ui.SODIUM); for g: int in at: draw_rect(Rect2(w * g / 100.0 - 1, y - 2, 2, 9), Ui.PHONE if n >= g else Color(Ui.BONE, .6))
## -5..5 either side of a centre line
class Balance extends Control:
	var n := 0; var lab := ["", ""]
	func _init(l: String, r: String, v: int) -> void: lab = [l, r]; n = clampi(v, -5, 5); custom_minimum_size = Vector2(230, 34)
	func _draw() -> void:
		var w := size.x; var c := w / 2; draw_string(Ui.body, Vector2(0, 13), lab[0], 0, -1, Ui.fs(14), Ui.ASH if n >= 0 else Ui.STAMP); draw_string(Ui.body, Vector2(c, 13), lab[1], HORIZONTAL_ALIGNMENT_RIGHT, c, Ui.fs(14), Ui.ASH if n <= 0 else Ui.PHONE)
		draw_rect(Rect2(0, 22, w, 2), Color(Ui.BONE, .2)); draw_rect(Rect2(c - 1, 17, 2, 12), Ui.BONE); var x := c / 5 * n; if n: draw_rect(Rect2(minf(c, c + x), 20, absf(x), 6), Ui.PHONE if n > 0 else Ui.STAMP)

## The foot of every screen: what you are looking at, what the thing under your hand does, and the way back.
class Foot extends Control:
	var page := ""; var tip := ""; var keys: Array = []; var a := 0.0; const H := 32.0; var _over: Control; var _foc: Control; var _src: Control
	func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE; Ui.full(self); anchor_top = 1; offset_top = -H; visible = false
	static func find(c: Control, stop: Node) -> String:
		var n: Node = c
		while n and n != stop:
			if n.has_meta("help"): return n.get_meta("help")
			var s := What.says(n); if s != "": return s
			n = n.get_parent()
		return ""
	func _process(_d: float) -> void:
		if not visible: return
		var v := get_viewport(); var o := v.gui_get_hovered_control(); var f := v.gui_get_focus_owner(); if o != _over: _over = o; if o and find(o, get_parent()) != "": _src = o
		if f != _foc: _foc = f; _src = f
		var x := find(_src, get_parent()) if is_instance_valid(_src) and _src.is_inside_tree() else ""; if x != tip: tip = x; queue_redraw()
	func say(p: String, k: Array) -> void: page = p; keys = k; tip = ""; _src = null; queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(Ui.INK, .9)); draw_line(Vector2.ZERO, Vector2(size.x, 0), Color(Ui.BONE, .22), 1); var x := size.x - 22; var z := Ui.fs(15); var y := H / 2 + z * .36
		for i in range(keys.size() - 1, -1, -1):
			var q: Array = keys[i]; var w := Ui.bold.get_string_size(q[1], 0, -1, z).x; x -= w; draw_string(Ui.bold, Vector2(x, y), q[1], 0, -1, z, Ui.BONE); var kw := maxf(Ui.mono.get_string_size(q[0], 0, -1, z).x + 10, 22); x -= kw + 7; draw_rect(Rect2(x, H / 2 - 10, kw, 20), Ui.BONE); draw_string(Ui.mono, Vector2(x + 5, y), q[0], 0, -1, z, Ui.INK); x -= 16
		var s := tip if tip != "" else page; var mw := x - 26; var zz := Ui.fs(16); while zz > 11 and Ui.body.get_string_size(s, 0, -1, zz).x > mw: zz -= 1
		draw_string(Ui.body, Vector2(24, H / 2 + zz * .36), s, 0, mw, zz, Ui.SODIUM if tip != "" else Ui.BONE)
