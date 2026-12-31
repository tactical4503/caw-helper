class_name Ui
extends RefCounted
## The design system. Paperwork from a county that keeps records on people: charcoal board, ivory type, folder green, one lamp. Rules: docs/INTERFACE.md.
## Every colour, size, gap and state a screen uses comes from here. A screen never sets its own.
## IVORY is what you read. AMBER is what you can act on, or have chosen. RED is danger now. BLUE is information and the Receiver. Nothing is said by colour alone.
const INK := Color("#101011"); const NIGHT := Color("#181819"); const SLATE := Color("#2b2a2a"); const LIFT := Color("#3b3834"); const BONE := Color("#e3d5b8"); const ASH := Color("#b9ad97"); const STAMP := Color("#a8322c"); const ALERT := Color("#ee8172"); const SODIUM := Color("#dea449"); const PHONE := Color("#93aece"); const CRT := Color("#7088a5"); const GREEN := Color("#658777"); const VIOLET := Color("#b08cad"); const BRUISE := Color("#846381"); const OLIVE := Color("#a6a978"); const TAN := Color("#c1a084"); const LINE := Color("#e3d5b838")
const PAPER := Color("#efe4c9"); const TYPE := Color("#26231f"); const TYPE2 := Color("#5a5040") # on paper: ink, and fainter ink
const GAP := [4, 8, 12, 16, 24, 32]
## role = [face, size at 720 lines, tracking px, colour, capitals]. Three jobs: caps announces, serif is the file, sans is the controls
const ROLE := {
	title = ["serif", 38, 0, BONE, false], name = ["serif", 30, 0, BONE, false], heading = ["serif", 25, 0, BONE, false], sub = ["serif", 21, 0, BONE, false], doc = ["read", 18, 0, BONE, false], speech = ["read", 22, 0, BONE, false], thought = ["italic", 21, 0, Color("#c9bfd6"), false],
	boss = ["caps", 62, 5, BONE, true], place = ["caps", 88, 7, BONE, true], numeral = ["caps", 46, 2, SODIUM, true],
	body = ["sans", 18, 0, BONE, false], small = ["sans", 16, 0, ASH, false], label = ["bold", 16, 0, TAN, false], item = ["bold", 18, 0, BONE, false], note = ["bold", 18, 0, BONE, false], warn = ["bold", 18, 0, ALERT, false],
	stat = ["bold", 16, 0, BONE, false], tiny = ["sans", 16, 0, ASH, false], wire = ["dots", 26, 1, PHONE, false]}
const FACES := {serif = "libre-baskerville-latin-700-normal", read = "libre-baskerville-latin-400-normal", italic = "libre-baskerville-latin-400-italic", caps = "six-caps-latin-400-normal", sans = "atkinson-hyperlegible-next-latin-500-normal", bold = "atkinson-hyperlegible-next-latin-700-normal", dots = "dotgothic16-latin-400-normal"}
const SAFE := 24.0; const LEAST := 16 # nothing is set smaller than this
static var th: Theme; static var face := {}; static var _var := {}; static var body: Font; static var bold: Font; static var mono: Font; static var big: Font; static var caps: Font
static func _load() -> void:
	if face.size(): return
	for k: String in FACES: face[k] = load("res://assets/fonts/%s.woff2" % FACES[k])
	face.mincho = face.serif; body = face.sans; bold = face.bold; mono = face.bold; big = face.serif; caps = face.caps
## a role's font with its tracking applied
static func font(role: String) -> Font:
	_load(); var r: Array = ROLE[role]; if r[2] == 0: return face[r[0]]
	if not _var.has(role): var v := FontVariation.new(); v.base_font = face[r[0]]; v.spacing_glyph = r[2]; _var[role] = v
	return _var[role]
static func fs(n: float) -> int: return roundi(n * Cfg.v.text)
## how long something may take to move. Reduced motion makes everything arrive at once
static func dur(t: float) -> float: return 0.01 if Cfg.v.still else t
## text in a role. wrap = break onto new lines; without it long text ends in an ellipsis instead of running out of its box
static func text(role: String, t: String, wrap := false, col := Color.TRANSPARENT, size := 0) -> Label:
	var r: Array = ROLE[role]; var l := Label.new(); l.text = t; l.uppercase = r[4]; l.add_theme_font_override("font", font(role)); l.add_theme_font_size_override("font_size", fs(maxi(size, LEAST) if size > 0 else r[1])); l.add_theme_color_override("font_color", r[3] if col.a == 0 else col); l.add_theme_constant_override("line_spacing", {caps = -10, sans = 2, bold = 1}.get(r[0], 0))
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else: l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return l
static func label(t: String, size := 16, col := BONE, f: Font = null, wrap := false) -> Label:
	_load(); var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", fs(maxi(size, LEAST))); l.add_theme_color_override("font_color", col); if f: l.add_theme_font_override("font", f)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
static func head(t: String, size := 25, col := BONE) -> Label: return text("heading", t, false, col, size)
static func flat(c: Color, bc := Color.TRANSPARENT, w := 0, pad := 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.border_color = bc; s.set_border_width_all(w); s.content_margin_left = pad + 6; s.content_margin_right = pad + 6; s.content_margin_top = pad * .5; s.content_margin_bottom = pad * .5; s.anti_aliasing = false; return s
static func edge(c: Color, side: String, bc: Color, w := 1, pad := 6.0) -> StyleBoxFlat: var s := flat(c, bc, 0, pad); s.set("border_width_" + side, w); return s
## one corner cut off, like an index card: the mark of anything that can be pressed or read
static func cut(s: StyleBoxFlat, n := 9) -> StyleBoxFlat: s.corner_radius_top_right = n; s.corner_detail = 1; s.anti_aliasing = true; return s
static func box(kind: String, _m := 12.0, pad := 14.0) -> StyleBox:
	match kind:
		"note": var s := edge(Color(NIGHT, .95), "left", CRT, 5, pad); s.content_margin_top = pad * .7; s.content_margin_bottom = pad * .7; return s
		"paper": var s := StyleBoxTexture.new(); s.texture = load("res://assets/tex/ui_form.webp"); s.set_content_margin_all(pad); return s
		"card": var s := cut(flat(PAPER, Color(TYPE, .3), 1, pad), 14); s.set_content_margin_all(pad); return s
		"well": var s := flat(Color(INK, .7), Color.TRANSPARENT, 0, pad); s.set_content_margin_all(pad); return s
	var s := cut(flat(Color(NIGHT, .97), LINE, 1, pad), 14); s.set_content_margin_all(pad); return s
## the five states anything pressable has. They differ in fill, edge and lettering, never only in hue
static func _states(t: Theme, ty: String, normal: StyleBox, hover: StyleBox, pressed: StyleBox, ink: Array) -> void:
	t.set_stylebox("normal", ty, normal); t.set_stylebox("hover", ty, hover); t.set_stylebox("pressed", ty, pressed); t.set_stylebox("hover_pressed", ty, pressed); t.set_stylebox("disabled", ty, cut(flat(Color(NIGHT, .55), Color(BONE, .2), 1))); t.set_stylebox("focus", ty, _focus(ink[2]))
	for q: Array in [["font_color", ink[0]], ["font_hover_color", ink[0]], ["font_focus_color", ink[0]], ["font_pressed_color", ink[1]], ["font_hover_pressed_color", ink[1]], ["font_disabled_color", Color(BONE, .5)]]: t.set_color(q[0], ty, q[1])
static func theme() -> Theme:
	_load(); var t := Theme.new(); th = t; t.default_font = body; t.default_font_size = fs(18); t.set_color("font_color", "Label", BONE)
	for ty in ["Button", "OptionButton", "CheckButton", "CheckBox"]:
		t.set_font("font", ty, bold); t.set_font_size("font_size", ty, fs(18)); _states(t, ty, cut(edge(SLATE, "bottom", Color(BONE, .4), 2)), cut(edge(LIFT, "bottom", SODIUM, 2)), cut(edge(Color("#4a3a1f"), "left", SODIUM, 6)), [BONE, BONE, SODIUM])
	for q: Array in [["Primary", SODIUM, Color("#f0c06f"), Color("#b98431"), NIGHT, BONE], ["Danger", STAMP, Color("#c2443b"), Color("#7d231f"), Color("#fff3dc"), SODIUM]]:
		t.set_type_variation(q[0], "Button"); _states(t, q[0], cut(flat(q[1])), cut(edge(q[2], "bottom", BONE, 2)), cut(flat(q[3])), [q[4], q[4], q[5]])
	t.set_type_variation("Quiet", "Button"); _states(t, "Quiet", cut(flat(Color.TRANSPARENT, Color(BONE, .35), 1)), cut(edge(LIFT, "bottom", SODIUM, 2)), cut(edge(Color("#4a3a1f"), "left", SODIUM, 6)), [BONE, BONE, SODIUM])
	# a card with a picture on it. Chosen: amber frame all round, and the tile draws a corner tab as well
	t.set_type_variation("Tile", "Button"); _states(t, "Tile", cut(flat(Color("#232323"), Color(BONE, .22), 1, 0), 12), cut(flat(LIFT, SODIUM, 2, 0), 12), cut(flat(Color("#4a3a1f"), SODIUM, 3, 0), 12), [BONE, BONE, SODIUM])
	t.set_type_variation("Index", "Button"); _states(t, "Index", edge(Color.TRANSPARENT, "left", Color(BONE, .28), 2, 8), edge(LIFT, "left", SODIUM, 4, 8), edge(Color("#4a3a1f"), "left", SODIUM, 7, 8), [BONE, BONE, SODIUM])
	t.set_stylebox("panel", "PanelContainer", box("ink")); t.set_stylebox("panel", "PopupPanel", box("ink")); t.set_stylebox("slider", "HSlider", flat(Color(BONE, .3), Color.TRANSPARENT, 0, 4)); t.set_stylebox("grabber_area", "HSlider", flat(TAN, Color.TRANSPARENT, 0, 4)); t.set_stylebox("grabber_area_highlight", "HSlider", flat(SODIUM, Color.TRANSPARENT, 0, 4)); t.set_icon("grabber", "HSlider", _grab(BONE)); t.set_icon("grabber_highlight", "HSlider", _grab(SODIUM)); t.set_icon("grabber_disabled", "HSlider", _grab(Color(BONE, .4))); t.set_stylebox("focus", "HSlider", _focus(SODIUM))
	t.set_stylebox("normal", "LineEdit", edge(INK, "bottom", SODIUM, 2)); t.set_color("font_color", "LineEdit", BONE); t.set_color("font_placeholder_color", "LineEdit", ASH); t.set_stylebox("focus", "LineEdit", _focus(SODIUM)); t.set_color("caret_color", "LineEdit", SODIUM); t.set_font_size("font_size", "LineEdit", fs(18)); t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	for sb in ["VScrollBar", "HScrollBar"]: t.set_stylebox("scroll", sb, flat(Color(BONE, .12), Color.TRANSPARENT, 0, -1)); t.set_stylebox("grabber", sb, flat(Color(BONE, .6), Color.TRANSPARENT, 0, -1)); t.set_stylebox("grabber_highlight", sb, flat(SODIUM, Color.TRANSPARENT, 0, -1)); t.set_stylebox("grabber_pressed", sb, flat(SODIUM, Color.TRANSPARENT, 0, -1))
	t.set_stylebox("panel", "PopupMenu", flat(NIGHT, BONE, 1)); t.set_color("font_color", "PopupMenu", BONE); t.set_color("font_hover_color", "PopupMenu", NIGHT); t.set_stylebox("hover", "PopupMenu", flat(SODIUM)); t.set_font_size("font_size", "PopupMenu", fs(18)); t.set_constant("v_separation", "PopupMenu", 10); t.set_stylebox("panel", "TooltipPanel", flat(NIGHT, SODIUM, 1, 10)); t.set_color("font_color", "TooltipLabel", BONE); t.set_font_size("font_size", "TooltipLabel", fs(17))
	for ty in ["CheckButton", "CheckBox"]: for q: Array in [["checked", true], ["unchecked", false]]: t.set_icon(q[0], ty, _tick(q[1])); t.set_icon(q[0] + "_disabled", ty, _tick(q[1]))
	return t
static func _focus(c := SODIUM) -> StyleBoxFlat: var f := cut(flat(Color(0, 0, 0, 0), c, 2)); f.draw_center = false; f.set_expand_margin_all(3); return f
static func _grab(c: Color) -> ImageTexture: var i := Image.create(12, 24, false, Image.FORMAT_RGBA8); i.fill(c); i.fill_rect(Rect2i(5, 5, 2, 14), NIGHT); return ImageTexture.create_from_image(i)
static func _tick(on: bool) -> ImageTexture: # a light switch: which end is up is shown by place, brightness and a notch
	var i := Image.create(46, 22, false, Image.FORMAT_RGBA8); i.fill(Color(BONE, .5)); i.fill_rect(Rect2i(2, 2, 42, 18), Color("#6b4d1c") if on else INK); i.fill_rect(Rect2i(24 if on else 4, 4, 18, 14), SODIUM if on else ASH); if on: i.fill_rect(Rect2i(32, 7, 2, 8), NIGHT)
	return ImageTexture.create_from_image(i)
static func button(t: String, fn: Callable, w := 0.0, toggle := false, kind := "") -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(w, 40); b.toggle_mode = toggle; if kind != "": b.theme_type_variation = kind
	b.pressed.connect(func() -> void: Sfx.play("ui_ok"); fn.call()); hum(b); return b
## the one thing a page wants you to do
static func primary(t: String, fn: Callable, w := 0.0) -> Button: var b := button(t, fn, w, false, "Primary"); b.custom_minimum_size.y = 48; b.add_theme_font_size_override("font_size", fs(20)); return b
## a light tick when the pointer or the focus arrives, and a dull one when the thing cannot be pressed
static func hum(b: BaseButton) -> void:
	b.focus_entered.connect(func() -> void: Sfx.play("ui_move", null, -8)); b.mouse_entered.connect(func() -> void: if not b.disabled: Sfx.play("ui_move", null, -14)); b.gui_input.connect(func(e: InputEvent) -> void: if b.disabled and e.is_pressed() and not e.is_echo() and (e is InputEventMouseButton or e.is_action("ui_accept")): Sfx.play("ui_no"))
## a line in an index: a rule down the left, thicker and lit when it is the one that is open
static func entry(t: String, fn: Callable, size := 20, on := false) -> Button:
	var b := button(t, fn, 0, false, "Index"); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", fs(maxi(size, 18))); b.custom_minimum_size.y = maxf(38, size * 1.9); b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if on: b.add_theme_stylebox_override("normal", th.get_stylebox("pressed", "Index"))
	return b
## a row of folder tabs: names, which is open, and what to do with a choice
static func tabs(names: Array, cur: int, fn: Callable) -> HFlowContainer:
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 4); h.add_theme_constant_override("v_separation", 4)
	for i in names.size(): var b := button(names[i], fn.bind(i), 0, true); b.button_pressed = i == cur; h.add_child(b)
	return h
## a card with a picture and a name. face = a texture, or any control. on = it is the one in use
static func tile(face_: Variant, name_: String, on: bool, fn: Callable, sz := Vector2(116, 132), badge := "") -> Button:
	var b := Button.new(); b.theme_type_variation = "Tile"; b.custom_minimum_size = sz * Vector2(1, 1) + Vector2(0, (Cfg.v.text - 1) * 26); b.pressed.connect(func() -> void: Sfx.play("ui_ok"); fn.call()); hum(b); b.set_meta("says", name_); if on: b.add_theme_stylebox_override("normal", th.get_stylebox("pressed", "Tile"))
	var lh = 26.0 * Cfg.v.text if name_ != "" else 0.0; var pic_: Control = face_ if face_ is Control else pic(face_, Vector2.ZERO); pic_.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic_.custom_minimum_size = Vector2.ZERO; b.add_child(at(pic_, 5, 5, 5, 5 + lh)); b.set_meta("pic", pic_)
	if name_ != "": var l := text("small", name_, false, BONE); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l); full(l); l.anchor_top = 1; l.offset_top = -lh - 3; l.offset_left = 5; l.offset_right = -5; l.offset_bottom = -3
	if on or badge != "": b.add_child(full(Corner.new(on, badge)))
	return b
class Corner extends Control: # chosen: a filled tab with a tick. badge: a word at the top
	var on := false; var word := ""
	func _init(o: bool, w: String) -> void: on = o; word = w; mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		if on: draw_colored_polygon([Vector2(0, 0), Vector2(26, 0), Vector2(0, 26)], Ui.SODIUM); draw_polyline([Vector2(5, 8), Vector2(8, 12), Vector2(14, 4)], Ui.NIGHT, 2.5)
		if word != "": var z := Ui.fs(14); var w := Ui.bold.get_string_size(word, 0, -1, z).x + 8; draw_rect(Rect2(size.x - w - 12, 4, w, z + 5), Color(Ui.NIGHT, .9)); draw_string(Ui.bold, Vector2(size.x - w - 8, z + 4), word, 0, -1, z, Ui.BONE)
## the key or pad button that does a thing, drawn as a key
static func draw_key(ci: CanvasItem, p: Vector2, t: String, z := 16, col := BONE, ink := NIGHT) -> float:
	var w := key_w(t, z); var h := z + 8.0; ci.draw_rect(Rect2(p + Vector2(0, 2), Vector2(w, h)), Color(INK, .8)); ci.draw_rect(Rect2(p, Vector2(w, h)), col); ci.draw_rect(Rect2(p + Vector2(0, h - 3), Vector2(w, 3)), col.darkened(.35)); ci.draw_string(bold, p + Vector2((w - bold.get_string_size(t, 0, -1, z).x) / 2, z * .5 + h * .34), t, 0, -1, z, ink); return w
static func key_w(t: String, z := 16) -> float: return maxf(bold.get_string_size(t, 0, -1, z).x + 14, z + 10)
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
static func slider(name: String, lo: float, hi: float, val: float, fn: Callable, step := .01, w := 150.0, show := true) -> HBoxContainer:
	var h := hb(6); var l := label(name, 16); l.custom_minimum_size.x = w * Cfg.v.text; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; h.add_child(l); var s := HSlider.new(); s.min_value = lo; s.max_value = hi; s.step = step; s.value = val; grow(s); s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.custom_minimum_size = Vector2(90, 28); h.add_child(s); var v := label(_num(val, step), 16, BONE, bold); v.custom_minimum_size.x = 48 * Cfg.v.text; v.visible = show; h.add_child(v); s.value_changed.connect(func(x: float) -> void: v.text = _num(x, step); fn.call(x)); s.name = "S"; h.set_meta("slider", s)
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

## Full-screen background: records-office board with a green folder edge down one side, punched. art = a picture instead. dim = the world shows through
class Sheet extends Control:
	var form := "FORM 9"; var side := ""; var art: Texture2D; var dim := 0.0; var t := 0.0; var board: Texture2D
	func _init(f := "FORM 9", s := "", a: Texture2D = null, d := 0.0) -> void: form = f; side = s; art = a; dim = d; mouse_filter = MOUSE_FILTER_STOP; Ui.full(self); if Cfg.v.still: t = 1
	func _process(d: float) -> void: if t < 1: t = minf(t + d * 5, 1); queue_redraw()
	func _draw() -> void:
		if dim > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(Ui.INK, dim * t)); return
		if art == null: board = load("res://assets/tex/ui_board.webp") # kept, or it is let go before it is drawn
		var x: Texture2D = art if art else board; var z := x.get_size() * maxf(size.x / x.get_width(), size.y / x.get_height()); draw_texture_rect(x, Rect2((size - z) / 2, z), false); if art: return
		draw_rect(Rect2(0, 0, 14, size.y), Ui.GREEN.darkened(.45)); draw_rect(Rect2(14, 0, 2, size.y), Ui.GREEN.darkened(.1)); for y in [.2, .5, .8]: draw_circle(Vector2(7, size.y * y), 3.5, Ui.INK)
		if form != "": var w := Ui.bold.get_string_size(form, 0, -1, 14).x; draw_set_transform(Vector2(12, size.y * .5 - 24), -PI / 2); draw_string(Ui.bold, Vector2(0, 0), form, 0, -1, 13, Color(Ui.BONE, .7)); draw_set_transform(Vector2.ZERO); w = w
## A rubber stamp, set slightly wrong.
class Mark extends Control:
	var txt := ""; var col := Ui.STAMP; var sz := 22; var tilt := -.06
	func _init(x: String, c := Ui.STAMP, s := 22, r := -.06) -> void: txt = x.to_upper(); col = c; sz = Ui.fs(maxi(s, 16)); tilt = r; mouse_filter = MOUSE_FILTER_IGNORE; var w := Ui.bold.get_string_size(txt, 0, -1, sz); custom_minimum_size = Vector2(w.x + 26, w.y + 14); size_flags_horizontal = SIZE_SHRINK_BEGIN; size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void:
		var w := custom_minimum_size; draw_set_transform(w / 2, tilt); draw_rect(Rect2(-w / 2 + Vector2(3, 4), w - Vector2(6, 8)), Color(col, .95), false, 2.5); draw_string(Ui.bold, Vector2(-w.x / 2 + 13, sz * .34), txt, 0, -1, sz, col); draw_set_transform(Vector2.ZERO)
## five punched holes. was: what it is being compared with; a hole gained has a cross in it, a hole lost is an empty ring
class Pips extends Control:
	var n := 0; var of := 5; var was := -1
	func _init(v := 0, m := 5, w := -1) -> void: n = v; of = m; was = w; custom_minimum_size = Vector2(m * 22, 18); size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void:
		for i in of:
			var r := Rect2(i * 22, 2, 16, 14); var gain := was >= 0 and i >= was and i < n; draw_rect(r, (Ui.OLIVE if gain else Ui.SODIUM) if i < n else Ui.INK); draw_rect(r, Color(Ui.ALERT if i < was and i >= n else Ui.BONE, .55), false, 1.5)
			if gain: draw_line(r.get_center() - Vector2(4, 0), r.get_center() + Vector2(4, 0), Ui.INK, 2); draw_line(r.get_center() - Vector2(0, 4), r.get_center() + Vector2(0, 4), Ui.INK, 2)
			elif i < was and i >= n: draw_line(r.get_center() - Vector2(4, 0), r.get_center() + Vector2(4, 0), Ui.ALERT, 2)
## 0..100, with a notch wherever reaching it does something
class Measure extends Control:
	var n := 0; var name_ := ""; var says := ""; var at := []
	func _init(t: String, s: String, v: int, g: Array) -> void: name_ = t; says = s; n = v; at = g; custom_minimum_size = Vector2(250, 42 * Cfg.v.text)
	func _draw() -> void:
		var w := size.x; var y := size.y - 12; draw_string(Ui.bold, Vector2(0, y - 8), name_, 0, -1, Ui.fs(17), Ui.BONE); draw_string(Ui.body, Vector2(w * .4, y - 8), says, HORIZONTAL_ALIGNMENT_RIGHT, w * .6, Ui.fs(16), Ui.ASH)
		draw_rect(Rect2(0, y, w, 8), Ui.INK); draw_rect(Rect2(0, y, w * n / 100.0, 8), Ui.TAN); draw_rect(Rect2(0, y, w, 8), Color(Ui.BONE, .4), false, 1); for g: int in at: draw_rect(Rect2(w * g / 100.0 - 1.5, y - 3, 3, 14), Ui.SODIUM if n >= g else Ui.ASH)
## -5..5 either side of a centre line
class Balance extends Control:
	var n := 0; var lab := ["", ""]
	func _init(l: String, r: String, v: int) -> void: lab = [l, r]; n = clampi(v, -5, 5); custom_minimum_size = Vector2(270, 46 * Cfg.v.text)
	func _draw() -> void:
		var w := size.x; var c := w / 2; var y := size.y - 14; draw_string(Ui.body, Vector2(0, y - 8), lab[0], 0, -1, Ui.fs(16), Ui.ASH if n >= 0 else Ui.ALERT); draw_string(Ui.body, Vector2(c - 20, y - 8), lab[1], HORIZONTAL_ALIGNMENT_RIGHT, c + 20, Ui.fs(16), Ui.ASH if n <= 0 else Ui.OLIVE)
		draw_rect(Rect2(0, y, w, 8), Ui.INK); draw_rect(Rect2(0, y, w, 8), Color(Ui.BONE, .4), false, 1); var x := c / 5 * n; if n: draw_rect(Rect2(minf(c, c + x), y + 1, absf(x), 6), Ui.OLIVE if n > 0 else Ui.ALERT)
		draw_rect(Rect2(c - 1.5, y - 4, 3, 16), Ui.BONE)

## The foot of every screen: what you are looking at, what the thing under your hand does, and the way back.
class Foot extends Control:
	var page := ""; var tip := ""; var keys: Array = []; const H := 40.0; var _over: Control; var _foc: Control; var _src: Control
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
		draw_rect(Rect2(Vector2.ZERO, size), Ui.INK); draw_line(Vector2.ZERO, Vector2(size.x, 0), Color(Ui.BONE, .35), 1); var x := size.x - Ui.SAFE; var z := mini(Ui.fs(16), 20); var y := H / 2 + z * .36
		for i in range(keys.size() - 1, -1, -1):
			var q: Array = keys[i]; x -= Ui.body.get_string_size(q[1], 0, -1, z).x; draw_string(Ui.body, Vector2(x, y), q[1], 0, -1, z, Ui.BONE); x -= Ui.key_w(q[0], z - 1) + 8; Ui.draw_key(self, Vector2(x, H / 2 - (z + 7) / 2.0), q[0], z - 1); x -= 20
		var s := tip if tip != "" else page; var mw := x - Ui.SAFE; var zz := mini(Ui.fs(17), 21); while zz > 14 and Ui.body.get_string_size(s, 0, -1, zz).x > mw: zz -= 1
		draw_string(Ui.body, Vector2(Ui.SAFE, H / 2 + zz * .36), s, 0, mw, zz, Ui.BONE if tip != "" else Ui.ASH)
