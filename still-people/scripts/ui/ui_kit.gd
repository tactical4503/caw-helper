class_name Ui
extends RefCounted
## Office stationery, 1998. One theme, a handful of builders, used by every screen.
const INK := Color("#222438"); const PAPER := Color("#efe8cf"); const MINT := Color("#9cbeae"); const ORANGE := Color("#e56935"); const LILAC := Color("#a598b9"); const TOBACCO := Color("#855b47"); const DIM := Color("#6f6a72")
static var th: Theme; static var big: Font; static var body: Font; static var bold: Font; static var mono: Font
static func box(n: String, m := 12.0, pad := 14.0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new(); s.texture = load("res://assets/tex/ui_%s.png" % n); s.set_texture_margin_all(m + 12); s.set_content_margin_all(pad); s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT; s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT; return s
static func flat(c: Color, bc := Color.TRANSPARENT, w := 0, pad := 6.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.border_color = bc; s.set_border_width_all(w); s.content_margin_left = pad + 3; s.content_margin_right = pad + 3; s.content_margin_top = pad * .5; s.content_margin_bottom = pad * .5; s.anti_aliasing = false; return s
static func fs(n: int) -> int: return roundi(n * Cfg.v.text)
static func theme() -> Theme:
	big = load("res://assets/fonts/" + _font("jersey")); body = load("res://assets/fonts/" + _font("barlow-semi-condensed-latin-400")); bold = load("res://assets/fonts/" + _font("barlow-semi-condensed-latin-600")); mono = load("res://assets/fonts/" + _font("vt323"))
	var t := Theme.new(); th = t; t.default_font = body; t.default_font_size = fs(15); t.set_color("font_color", "Label", INK)
	for ty in ["Button", "OptionButton", "CheckButton", "CheckBox"]:
		t.set_font("font", ty, bold); t.set_font_size("font_size", ty, fs(15)); t.set_color("font_color", ty, INK); t.set_color("font_hover_color", ty, Color("#0e1020")); t.set_color("font_focus_color", ty, Color("#0e1020")); t.set_color("font_pressed_color", ty, PAPER); t.set_color("font_hover_pressed_color", ty, PAPER); t.set_color("font_disabled_color", ty, Color(INK, .4))
		t.set_stylebox("normal", ty, flat(Color("#e4dcc0"), Color("#a89c80"), 1)); t.set_stylebox("hover", ty, flat(Color("#f6e6c0"), ORANGE, 2)); t.set_stylebox("pressed", ty, flat(Color("#b8502a"), INK, 1)); t.set_stylebox("hover_pressed", ty, flat(Color("#c85c30"), INK, 2)); t.set_stylebox("disabled", ty, flat(Color("#cfc8b2"), Color("#a89c80"), 1)); t.set_stylebox("focus", ty, _focus())
	t.set_stylebox("panel", "PanelContainer", box("bone")); t.set_stylebox("panel", "PopupPanel", box("bone")); t.set_stylebox("slider", "HSlider", flat(Color("#8a8070"), INK, 1, 2)); t.set_stylebox("grabber_area", "HSlider", flat(ORANGE, INK, 1, 2)); t.set_stylebox("grabber_area_highlight", "HSlider", flat(Color("#ff8048"), INK, 1, 2)); t.set_icon("grabber", "HSlider", _grab(PAPER)); t.set_icon("grabber_highlight", "HSlider", _grab(Color("#ffffff"))); t.set_stylebox("focus", "HSlider", _focus())
	t.set_stylebox("normal", "LineEdit", flat(Color("#fbf6e4"), INK, 1)); t.set_color("font_color", "LineEdit", INK); t.set_stylebox("focus", "LineEdit", _focus()); t.set_color("caret_color", "LineEdit", ORANGE); t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	for sb in ["VScrollBar", "HScrollBar"]: t.set_stylebox("scroll", sb, flat(Color(INK, .15), Color.TRANSPARENT, 0, 2)); t.set_stylebox("grabber", sb, flat(TOBACCO, INK, 1, 3)); t.set_stylebox("grabber_highlight", sb, flat(ORANGE, INK, 1, 3)); t.set_stylebox("grabber_pressed", sb, flat(ORANGE, INK, 1, 3))
	t.set_stylebox("panel", "PopupMenu", flat(PAPER, INK, 2)); t.set_color("font_color", "PopupMenu", INK); t.set_color("font_hover_color", "PopupMenu", PAPER); t.set_stylebox("hover", "PopupMenu", flat(ORANGE)); t.set_stylebox("panel", "TooltipPanel", flat(INK, MINT, 1)); t.set_color("font_color", "TooltipLabel", PAPER); return t
static func _font(p: String) -> String:
	for f in ResourceLoader.list_directory("res://assets/fonts/"): if f.begins_with(p) and (f.ends_with(".woff2") or f.ends_with(".ttf")): return f
	push_error("font " + p); return ""
static func _focus() -> StyleBoxFlat: var f := flat(Color(0, 0, 0, 0), Color("#1d6f78"), 2); f.draw_center = false; f.expand_margin_left = 2; f.expand_margin_right = 2; f.expand_margin_top = 2; f.expand_margin_bottom = 2; return f
static func _grab(c: Color) -> ImageTexture: var i := Image.create(10, 18, false, Image.FORMAT_RGBA8); i.fill(INK); i.fill_rect(Rect2i(1, 1, 8, 16), c); i.fill_rect(Rect2i(4, 4, 2, 10), TOBACCO); return ImageTexture.create_from_image(i)
static func label(t: String, size := 15, col := INK, font: Font = null, wrap := false) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", fs(size)); l.add_theme_color_override("font_color", col); if font: l.add_theme_font_override("font", font)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
static func head(t: String, size := 34, col := INK) -> Label: return label(t, size, col, big)
static func button(t: String, fn: Callable, w := 0.0, toggle := false) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(w, 28); b.toggle_mode = toggle; b.pressed.connect(func() -> void: Sfx.play("ui_ok"); fn.call()); b.focus_entered.connect(func() -> void: Sfx.play("ui_move", null, -8)); b.mouse_entered.connect(func() -> void: Sfx.play("ui_move", null, -14)); return b
static func panel(kind := "bone", pad := 14.0) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(kind, 12, pad)); return p
static func vb(sep := 6) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func hb(sep := 6) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", sep); return v
static func scroll(c: Control) -> ScrollContainer: var s := ScrollContainer.new(); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.follow_focus = true; s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.add_child(c); return s
static func slider(name: String, lo: float, hi: float, val: float, fn: Callable, step := .01, w := 120.0, show := true) -> HBoxContainer:
	var h := hb(6); var l := label(name, 14); l.custom_minimum_size.x = w; l.clip_text = true; h.add_child(l); var s := HSlider.new(); s.min_value = lo; s.max_value = hi; s.step = step; s.value = val; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.custom_minimum_size = Vector2(80, 20); h.add_child(s); var v := label(_num(val, step), 14, TOBACCO, mono); v.custom_minimum_size.x = 38; v.visible = show; h.add_child(v); s.value_changed.connect(func(x: float) -> void: v.text = _num(x, step); fn.call(x)); s.name = "S"; h.set_meta("slider", s)
	s.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.double_click: s.value = clampf(0.0, lo, hi)); return h
static func _num(x: float, step: float) -> String: return str(int(x)) if step >= 1 else "%.2f" % x
static func icon(n: String, sz := 40) -> TextureRect: var t := TextureRect.new(); t.texture = Lib.icon(n); t.custom_minimum_size = Vector2(sz, sz); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; return t
static func clear(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()
static func full(c: Control) -> Control: c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); return c
static func first_focus(n: Node) -> void:
	for b in n.find_children("*", "Button", true, false): if b.is_visible_in_tree() and not b.disabled: b.grab_focus(); return
