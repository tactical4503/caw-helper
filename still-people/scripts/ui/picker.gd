class_name Picker
extends VBoxContainer
## Full-spectrum colour: field, hue strip, RGB, hex, office swatches and your own saved palette.
signal picked(hex: String)
var h := 0.0; var sv := Vector2(.6, .6); var field := TextureRect.new(); var strip := TextureRect.new(); var rgb: Array = []; var hexed := LineEdit.new(); var mine := HFlowContainer.new(); var late := HFlowContainer.new(); var _t := -1.0; var chip := ColorRect.new(); var _mute := false
func _init() -> void:
	add_theme_constant_override("separation", 5); var row = Ui.hb(6); add_child(row)
	field.custom_minimum_size = Vector2(200, 128); field.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; field.stretch_mode = TextureRect.STRETCH_SCALE; field.focus_mode = FOCUS_ALL; field.size_flags_horizontal = SIZE_EXPAND_FILL; field.name = "Field"; row.add_child(field); field.gui_input.connect(_field); field.draw.connect(func() -> void: var p := Vector2(sv.x, 1 - sv.y) * field.size; field.draw_circle(p, 5, Color.BLACK); field.draw_circle(p, 3.5, color()); if field.has_focus(): field.draw_rect(Rect2(Vector2.ZERO, field.size), Ui.SODIUM, false, 3)); field.focus_entered.connect(field.queue_redraw); field.focus_exited.connect(field.queue_redraw)
	strip.custom_minimum_size = Vector2(30, 128); strip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; strip.stretch_mode = TextureRect.STRETCH_SCALE; strip.focus_mode = FOCUS_ALL; strip.name = "Hue"; row.add_child(strip); strip.gui_input.connect(_strip); strip.draw.connect(func() -> void: strip.draw_rect(Rect2(0, h * strip.size.y - 2, 30, 4), Color.WHITE); strip.draw_rect(Rect2(0, h * strip.size.y - 3, 30, 6), Color.BLACK, false, 1); if strip.has_focus(): strip.draw_rect(Rect2(Vector2.ZERO, strip.size), Ui.SODIUM, false, 3)); strip.focus_entered.connect(strip.queue_redraw); strip.focus_exited.connect(strip.queue_redraw)
	var im := Image.create(1, 48, false, Image.FORMAT_RGB8); for y in 48: im.set_pixel(0, y, Color.from_hsv(y / 48.0, .9, .95))
	strip.texture = ImageTexture.create_from_image(im)
	for i in 3: var s = Ui.slider(["Red", "Green", "Blue"][i], 0, 255, 0, func(_x: float) -> void: _from_rgb(), 1, 60); add_child(s); rgb.append(s.get_meta("slider"))
	var hr = Ui.hb(6); add_child(hr); hr.add_child(Ui.label("Hex", 17)); hexed.max_length = 7; hexed.custom_minimum_size.x = 104; hexed.text_submitted.connect(_hexed); hr.add_child(hexed); chip.custom_minimum_size = Vector2(44, 34); hr.add_child(chip); hr.add_child(Ui.button("Save colour", _keep))
	var sw := HFlowContainer.new(); add_child(sw); for q: String in Recipe.PALETTE: sw.add_child(_sw(q))
	add_child(late); add_child(mine); _mine(); _late(); picked.connect(func(_x: String) -> void: _t = .8); set_process(true)
## a colour you settled on is remembered for a while, without being asked
func _process(d: float) -> void:
	if _t <= 0: return
	_t -= d; if _t > 0: return
	var L := Bench._list("lately", "colour"); var x := "#" + color().to_html(false); if L.size() and L[0] == x: return
	L.erase(x); L.push_front(x); if L.size() > 9: L.resize(9)
	_late()
func _late() -> void:
	Ui.clear(late); var L := Bench._list("lately", "colour"); if L.is_empty(): return
	late.add_child(Ui.text("small", "Used lately ", false)); for q: String in L: late.add_child(_sw(q))
func _hexed(t: String) -> void:
	if Color.html_is_valid(t): set_hex(t, true)
	else: _sync()
func _keep() -> void:
	var x := "#" + color().to_html(false); if not Game.s.palettes.has(x): Game.s.palettes.append(x)
	if Game.s.palettes.size() > 20: Game.s.palettes.pop_front()
	_mine()
func _sw(q: String) -> Button: var b := Button.new(); b.custom_minimum_size = Vector2(30, 28); b.tooltip_text = q; b.focus_entered.connect(b.queue_redraw); b.add_theme_stylebox_override("normal", Ui.flat(Color(q), Ui.BONE, 1, 0)); b.add_theme_stylebox_override("hover", Ui.flat(Color(q), Ui.SODIUM, 3, 0)); b.add_theme_stylebox_override("pressed", Ui.flat(Color(q), Ui.BONE, 2, 0)); b.pressed.connect(func() -> void: set_hex(q, true)); return b
func _mine() -> void:
	Ui.clear(mine); if Game.s.palettes.size(): mine.add_child(Ui.text("small", "Saved ", false))
	for q: String in Game.s.palettes: mine.add_child(_sw(q))
func color() -> Color: return Color.from_hsv(h, sv.x, sv.y)
func set_hex(x: String, tell := false) -> void:
	var c := Color(x); if c.s > .01 and c.v > .01: h = c.h
	sv = Vector2(c.s, c.v); _sync(); if tell: picked.emit("#" + c.to_html(false))
func _from_rgb() -> void: if not _mute: set_hex("#" + Color8(int(rgb[0].value), int(rgb[1].value), int(rgb[2].value)).to_html(false), true)
func _sync() -> void:
	_mute = true; var c := color(); rgb[0].value = c.r8; rgb[1].value = c.g8; rgb[2].value = c.b8; hexed.text = "#" + c.to_html(false); chip.color = c
	var im := Image.create(24, 16, false, Image.FORMAT_RGB8); for y in 16: for x in 24: im.set_pixel(x, y, Color.from_hsv(h, x / 23.0, 1 - y / 15.0))
	field.texture = ImageTexture.create_from_image(im); field.queue_redraw(); strip.queue_redraw(); _mute = false
func _emit() -> void: _sync(); picked.emit("#" + color().to_html(false))
func _field(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index == 1) or (e is InputEventMouseMotion and e.button_mask & 1): sv = Vector2(clampf(e.position.x / field.size.x, 0, 1), 1 - clampf(e.position.y / field.size.y, 0, 1)); field.grab_focus(); _emit(); return
	var v := _dir(e); if v != Vector2.ZERO: sv = (sv + Vector2(v.x, -v.y) * .05).clamp(Vector2.ZERO, Vector2.ONE); _emit(); field.accept_event()
func _strip(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index == 1) or (e is InputEventMouseMotion and e.button_mask & 1): h = clampf(e.position.y / strip.size.y, 0, .999); strip.grab_focus(); _emit(); return
	var v := _dir(e); if v.y != 0: h = fposmod(h + v.y * .02, 1); _emit(); strip.accept_event()
func _dir(e: InputEvent) -> Vector2:
	if not e.is_pressed(): return Vector2.ZERO
	for q: Array in [["ui_left", Vector2.LEFT], ["ui_right", Vector2.RIGHT], ["ui_up", Vector2.UP], ["ui_down", Vector2.DOWN]]: if e.is_action(q[0]): return q[1]
	return Vector2.ZERO
