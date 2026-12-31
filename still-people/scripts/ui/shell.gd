class_name Shell
extends CanvasLayer
## Every screen that is not the world: title, files, booth, conversation, contracts, the folder, settings, death. One at a time.
signal _next
signal _picked(i: int)
var main: Node; var hud = Hud.new(); var root := Control.new(); var screen: Control = null; var where := ""; var talk := Talk.new(); var intro := Intro.new(); var waiting := false; var hint_p: PanelContainer; var hint_l := Ui.text("body", "", true, Color.TRANSPARENT, 18); var hint_t := 0.0; var auto := false; var picks: Array = []; var tab := "contract"; var rain_p: Rain; var speaker: NPC; var back := Callable(); var capture := ""; var cap_btn: Button; var fade := ColorRect.new(); var photo = Thumbs.new(); var last_i := {}; var foot := Ui.Foot.new(); var pad := false
func _init() -> void: layer = 10; process_mode = Node.PROCESS_MODE_ALWAYS
func _ready() -> void:
	Game.ui = self; root.theme = Ui.theme(); add_child(Ui.full(root)); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; rain_p = Rain.new(); root.add_child(rain_p); root.add_child(hud); hud.muted = true; hud.shell = self; photo.px = Vector2i(288, 360); add_child(photo)
	root.add_child(Ui.full(talk)); root.add_child(intro); hint_p = Ui.panel("note", 12); root.add_child(hint_p); hint_p.position = Vector2(28, 112); hint_p.custom_minimum_size = Vector2(360, 0); hint_p.add_child(hint_l); hint_p.visible = false; hint_p.mouse_filter = Control.MOUSE_FILTER_IGNORE; hint_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.color = Color.BLACK; fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(foot); root.add_child(Ui.full(fade)); fade.modulate.a = 0; Cfg.changed.connect(func() -> void: if Ui.th: root.theme = Ui.theme())
func playing() -> bool: return screen == null
func _process(d: float) -> void:
	var quiet: bool = screen == null and not talk.visible and not intro.visible and not hud.arriving() and not hud.fighting(); hint_t -= d if quiet else 0.0; hint_p.visible = hint_t > 0 and quiet
	if hint_p.visible: hint_p.modulate.a = clampf(hint_t * 2, 0, 1); var g: Rect2 = hud.marks.get("goal", Rect2(0, 0, 0, 24)); hint_p.position.y = g.end.y * hud.scale.y + 10; hint_p.position.x = 28
	talk.more.visible = waiting and talk.done(); if speaker and is_instance_valid(speaker): speaker.model.talking = 1.0 if talk.visible and not talk.done() and talk.id != "" else 0.0
	if auto and waiting: talk.finish(); _next.emit.call_deferred()
	if auto and intro.on: intro.t = Intro.LEN
	var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y); if screen and absf(ry) > .25 and not screen is Creator: for s: ScrollContainer in screen.find_children("*", "ScrollContainer", true, false): s.scroll_vertical += int(ry * d * 700)
func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or e is InputEventKey or e is InputEventMouseButton: var j := e is InputEventJoypadButton; if j != pad: pad = j; _foot()
	if capture != "": _capture(e); return
	if e.is_echo() or not e.is_pressed(): return
	if talk.visible and screen == null and e.is_action("journal") and not e is InputEventMouseButton: talk.earlier(); get_viewport().set_input_as_handled(); return
	if talk.visible and screen == null and e is InputEventKey and talk.opts.get_child_count() > 0: var i: int = e.physical_keycode - KEY_1; if i >= 0 and i < talk.opts.get_child_count(): (talk.opts.get_child(i) as Button).pressed.emit(); get_viewport().set_input_as_handled(); return
	if intro.on and (e.is_action("interact") or e.is_action("ui_accept") or e.is_action("jump")): intro.skip(); get_viewport().set_input_as_handled(); return
	if waiting and talk.visible and screen == null and (e.is_action("interact") or e.is_action("light") or e.is_action("ui_accept") or e.is_action("jump")):
		get_viewport().set_input_as_handled(); if not talk.done(): talk.finish()
		else: _next.emit()
		return
	if screen and get_viewport().gui_get_focus_owner() == null and (e is InputEventJoypadButton and e.button_index in [0, 11, 12, 13, 14] or e.is_action("ui_down") or e.is_action("ui_up")): Ui.first_focus(screen); get_viewport().set_input_as_handled(); return # wherever the mouse left things, a pad can always start
	if e.is_action("pause") or (screen and (e.is_action("ui_cancel") or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_B))):
		if screen != null: _back(); get_viewport().set_input_as_handled()
		elif _free(): folder("contract"); get_viewport().set_input_as_handled()
	elif e.is_action("journal") and not (e is InputEventMouseButton):
		if where == "folder" and not root.get_viewport().gui_get_focus_owner() is LineEdit: close(); get_viewport().set_input_as_handled()
		elif screen == null and _free(): folder("journal"); get_viewport().set_input_as_handled()
	elif where == "folder" and e is InputEventJoypadButton and e.button_index in [9, 10]: var K := TABS.keys(); folder(K[posmod(K.find(tab) + (1 if e.button_index == 10 else -1), K.size())]); get_viewport().set_input_as_handled()
	elif where == "settings" and e is InputEventJoypadButton and e.button_index in [9, 10]: _stab = SETS[posmod(SETS.find(_stab) + (1 if e.button_index == 10 else -1), SETS.size())]; settings(_sback); get_viewport().set_input_as_handled()
func _free() -> bool: return not talk.visible and not intro.on and main.running
func _back() -> void: if back.is_valid(): Sfx.play("ui_back"); back.call()
func show_(c: Control, name_: String, on_back := Callable()) -> void:
	var same := name_ == where; if screen: root.remove_child(screen); screen.queue_free()
	screen = c; where = name_; back = on_back; root.add_child(Ui.full(c)); root.move_child(foot, -1); root.move_child(fade, -1); _foot(); hud.visible = false; get_tree().paused = main.running; main.mouse(false); Ui.first_focus.call_deferred(c)
	if not same: c.modulate.a = 0; c.create_tween().tween_property(c, "modulate:a", 1.0, .14)
## one sentence for each screen: what am I looking at
const ABOUT := {files = "Three files, three lives. Choose one to open it; erasing asks first.", settings = "Everything here takes effect at once and is kept for every file.", creator = "Build what you look like. Nothing is final: undo with Ctrl+Z, and come back to any booth later.", bench = "Fit one attachment to each weapon. Taking it off is free; the coins are not returned.", paper = "Today's paper. What you did yesterday may be in it.", dial = "Four figures. People leave numbers all over town.", exchange = "Numbers you have found. Each one bends a rule of the place while it is on.", den = "Your place. Choose a thing to carry it out and set it down.", chest = "Choose a thing to move it between your pockets and the trunk.", credits = "Who made this, and with what.", speed = "How fast this computer ran five busy places. Lower is better; 33 ms is 30 frames a second.", confirm = "Nothing happens until you choose.", card = "",
	folder_contract = "The job in hand: what is wanted, and the ways to do it. You choose the way.", folder_powers = "Seven slots. Choose a slot, then what goes in it. Changing your mind is free.", folder_map = "Carbon Hill from above. The red arrow is you; orange dots are people and places you are looking for.", folder_people = "Everyone you have met. Choose a name to read what you know.", folder_journal = "What happened, newest first.", folder_things = "What you own. Choose a thing to see what it does and to use it.", folder_skills = "What you can do, and what you could learn.", folder_legacy = "What the town believes about you, and why.", folder_system = "Save, change settings, or leave."}
func _foot() -> void:
	var k := where + ("_" + tab if where == "folder" else ""); foot.visible = screen != null and where not in ["title", "death", "card"]; if not foot.visible: return
	var K := [["A", "Choose"], ["B", "Close" if where == "folder" else "Back"]] if pad else [["Enter", "Choose"], ["Esc", "Close" if where == "folder" else "Back"]]; if where in ["folder", "settings", "creator"] and pad: K.push_front(["LB RB", "Turn page"])
	foot.say(ABOUT.get(k, ""), K)
func close() -> void:
	if screen: root.remove_child(screen); screen.queue_free()
	screen = null; where = ""; back = Callable(); foot.visible = false; hud.visible = true; get_tree().paused = false; main.mouse(not talk.visible)
	if is_instance_valid(main.player): main.player.deaf = Engine.get_physics_frames() + 3
# ---- conversation
func say(who: String, text: String, n: NPC = null) -> void:
	speaker = n; Ui.clear(talk.opts); talk.speak(who, text); waiting = true; talk.more.text = "%s  go on      %s  what was said" % [Cfg.label("interact"), Cfg.label("journal")]; main.mouse(true)
	if talk.signal_: Sfx.voice_as("radio", .9, text)
	elif who == People.you() or who.begins_with("You"): Sfx.voice_as(Game.s.recipe.get("persona", {}).get("voice", "low"), Game.s.recipe.get("persona", {}).get("pitch", 1.0), text)
	elif who != "": Sfx.voice(n.id if n else who, text, n.chest() if n else null)
	await _next; waiting = false; Sfx.play("ui_ok", null, -8)
func choose(who: String, text: String, o: Array, n: NPC = null) -> int:
	speaker = n; Ui.clear(talk.opts); talk.speak(who, text); talk.finish(); waiting = false; main.mouse(false)
	for i in o.size():
		var b := Ui.entry(o[i], Callable(self, "_noop"), 18); b.set_meta("says", o[i]); b.text = ("%d   " % (i + 1) if o.size() < 10 else "") + o[i]; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; b.custom_minimum_size.x = 200; talk.opts.add_child(b); if i == 0: b.grab_focus.call_deferred()
		b.pressed.connect(func() -> void:
			if b.has_meta("took"): return
			for x: Button in talk.opts.get_children(): x.set_meta("took", true); x.modulate.a = 1.0 if x == b else .35
			b.add_theme_stylebox_override("normal", Ui.th.get_stylebox("normal", "Primary")); b.add_theme_stylebox_override("hover", Ui.th.get_stylebox("normal", "Primary")); b.add_theme_color_override("font_color", Ui.NIGHT); b.add_theme_color_override("font_hover_color", Ui.NIGHT); b.add_theme_color_override("font_focus_color", Ui.NIGHT); await get_tree().create_timer(.01 if auto or Cfg.v.still else .16, true).timeout; _picked.emit(i))
	if auto: _auto_pick(o.size())
	var r: int = await _picked; Ui.clear(talk.opts); main.mouse(true); return r
func _auto_pick(n: int) -> void: await get_tree().process_frame; await get_tree().process_frame; _picked.emit(clampi(picks.pop_front() if picks.size() else 0, 0, n - 1))
func end_talk() -> void: talk.visible = false; waiting = false; if speaker and is_instance_valid(speaker): speaker.model.talking = 0
## A full introduction, once per person per file.
func introduce(id: String) -> void:
	if Game.flag("intro_" + id): return
	Game.s.flags["intro_" + id] = true; talk.visible = false; intro.play(id); await intro.over
func hint(t: String) -> void: hint_l.text = t; hint_t = 9.0 + t.length() * .03; hint_p.reset_size(); await get_tree().process_frame; await get_tree().process_frame; hint_p.reset_size() # wrapped text only knows its height once it has a width
func saved(ok: bool) -> void: Game.tell("File %d saved" % Game.slot if ok else ("Rehearsals are not kept" if Game.rehearsal else "Could not save"), "system")
func rain(on: bool) -> void: rain_p.on = on
func fade_to(a: float, t := .5) -> void: var w := create_tween(); w.tween_property(fade, "modulate:a", a, t); await w.finished
func portrait(rec: Dictionary, sz := Vector2(150, 188), plate := Color("#3a3d38"), tone := .3) -> Control:
	var f := PanelContainer.new(); f.add_theme_stylebox_override("panel", Ui.flat(Color("#f4ecd8"), Color.TRANSPARENT, 0, 0)); (f.get_theme_stylebox("panel") as StyleBoxFlat).set_content_margin_all(4); var t := Ui.pic(null, sz); t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.texture = _blank(); var m := ShaderMaterial.new(); m.shader = preload("res://shaders/portrait.gdshader"); m.set_shader_parameter("plate", plate); m.set_shader_parameter("tone", tone); t.material = m; f.add_child(t); f.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; f.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	t.tree_entered.connect(func() -> void: photo.want(t, Recipe.sanitize(rec), "bust"), CONNECT_ONE_SHOT); return f
func _blank() -> ImageTexture: var i := Image.create(4, 4, false, Image.FORMAT_RGBA8); return ImageTexture.create_from_image(i)
# ---- documents and cards
func _wait_for(c: Control, name_: String, got: Array) -> void:
	show_(c, name_, func() -> void: got[0] = true); while not got[0]: await get_tree().process_frame; if auto: await get_tree().create_timer(.05, true).timeout; got[0] = true
## a passage between chapters: dark, one heading, a few lines
func card(title: String, lines: Array, button := "Go on") -> void:
	var got: Array = [false]; var c := Ui.Sheet.new("FORM 31", "", null, .9); var v := Ui.vb(12); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = 2; v.grow_vertical = 2; v.custom_minimum_size.x = 640; v.add_child(Ui.text("title", title, true, Color.TRANSPARENT, 40)); v.add_child(Ui.rule(Ui.STAMP, 2)); for l: String in lines: v.add_child(Ui.text("doc", l, true, Color.TRANSPARENT, 20))
	var b := Ui.primary(button, func() -> void: got[0] = true, 180); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(b); await _wait_for(c, "card", got); close()
## the paper itself: heading left, green safety form right, stamped on the way out
func document(D: Dictionary) -> void:
	var got: Array = [false]; var c := Ui.Sheet.new(D.form); var l := Ui.vb(4); c.add_child(Ui.at(l, 60, 44, 0, 44)); l.anchor_right = .5; l.offset_right = -16
	l.add_child(Ui.text("label", D.over, false, Ui.TAN, 18)); var h := Ui.text("place", D.head, true, Color.TRANSPARENT, roundi(D.get("size", 92) * 1.28 / Cfg.v.text)); h.add_theme_constant_override("line_spacing", -18); l.add_child(h); l.add_child(Ui.rule(Ui.STAMP, 2)); l.add_child(Ui.text("sub", D.order, true)); var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL; l.add_child(sp)
	var row := Ui.hb(16); l.add_child(row); row.add_child(portrait(D.rec, Vector2(150, 188) / Cfg.v.text, Color("#4b3230") if D.get("hot", true) else Color("#33443d"))); var cv := Ui.vb(3); cv.alignment = BoxContainer.ALIGNMENT_END; row.add_child(Ui.grow(cv)); cv.add_child(Ui.text("name", D.name, true, Color.TRANSPARENT, roundi(30 / Cfg.v.text))); cv.add_child(Ui.text("body", D.title, true, Ui.ASH))
	var paper := TextureRect.new(); paper.texture = load("res://assets/tex/ui_form.webp"); paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; paper.stretch_mode = TextureRect.STRETCH_SCALE; c.add_child(paper); paper.anchor_left = .5; paper.anchor_right = .5; paper.offset_left = 8; paper.offset_right = 570; paper.anchor_bottom = 1; paper.offset_top = -14; paper.offset_bottom = 16; paper.rotation = .008
	var inkc := Ui.TYPE; var v := Ui.vb(5); paper.add_child(v); Ui.full(v); v.anchor_left = .165; v.anchor_right = .92; v.anchor_top = .075; v.anchor_bottom = .955; for k in ["left", "right", "top", "bottom"]: v.set("offset_" + k, 0)
	var sheet := v; v = Ui.vb(5); sheet.add_child(Ui.scroll(v)); for r: Array in D.rows: var q := Ui.hb(8); var a := Ui.text("label", r[0], false, Color("#3f5b4f"), 16); a.custom_minimum_size.x = Ui.fs(100); a.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; q.add_child(a); q.add_child(Ui.grow(Ui.text("body", r[1], true, inkc, 18))); v.add_child(q)
	v.add_child(Ui.rule(Color(inkc, .4)))
	for w: Array in D.ways: for i in 2: if w[i] != "": v.add_child(Ui.text(["sub", "body"][i], w[i], i == 1, inkc, [21, 18][i]))
	if D.get("note", "") != "": v.add_child(Ui.rule(Color(inkc, .4))); v.add_child(Ui.text("doc", D.note, true, Color("#3c4438"), 17))
	var st := Ui.Mark.new(D.stamp, Ui.STAMP, 36, -.13); st.modulate.a = 0; paper.add_child(st); st.anchor_left = .3; st.anchor_right = .3; st.anchor_top = .77; st.anchor_bottom = .77
	var b := Ui.primary(D.button, func() -> void: _stamp(st, got)); sheet.add_child(b)
	await _wait_for(c, "card", got); close()
func _stamp(st: Control, got: Array) -> void:
	if st.modulate.a > 0: return
	st.modulate.a = 1; st.pivot_offset = st.custom_minimum_size / 2; st.scale = Vector2(1.8, 1.8); Sfx.play("stamp"); var tw := st.create_tween(); tw.tween_property(st, "scale", Vector2.ONE, .09).set_ease(Tween.EASE_IN); tw.tween_interval(.7); tw.tween_callback(func() -> void: got[0] = true)
func contract(id := "jubilee") -> void:
	var C: Dictionary = Contracts.D[id]; var P := People.get_(C.person); await document({form = "FORM %s-A" % C.no, side = "Return within one night", over = "CONTRACT %s" % C.no, head = C.name, order = "“%s”" % C.order, rec = Cast.get_(P.rec), name = P.n, title = P.t, rows = C.rows, ways = C.ways, note = C.note, stamp = "Accepted", button = "Take the contract"})
func night_card() -> void: await card("The night of October 31", ["You told the Receiver %s." % {truth = "the truth", lie = "a kinder past", blame = "it was you"}.get(Game.s.flags.get("report2", "truth"), "the truth"), "Somewhere between the phone box and your bed it stops raining."], "Morning")
func report_card() -> void:
	var W: Array = []; for w: Dictionary in (Game.s.witnesses as Array).slice(0, 4): W.append(["", "%s saw %s, %s." % [Game.named(w), w.look, w.act]])
	if W.is_empty(): W.append(["", "Nobody saw a thing. That's going in too."])
	var fl: String = Game.s.flags.get("said", ""); await document({form = "FORM 01-Z", side = "Closed file", over = "KNOWN AS", head = Game.s.legend, size = 76, order = Contracts.D.jubilee.ends.get(Game.s.ending, ""), rec = Game.s.recipe, hot = false, name = People.you(), title = "Relief, Address Office", rows = [["Contract", "01, Jubilee Lanes"], ["Number nine", "belongs to %s now" % {vale = "Mrs Vale", lester = "Lester Song", kit = "you", nobody = "nobody"}.get(fl, "nobody")]], ways = [["What they saw", ""]] + W, stamp = "Filed", button = "Sign it"})
# ---- title, files, booth
func title() -> void:
	var c := Control.new(); c.add_child(Ui.full(Ui.pic(load("res://assets/tex/title.png"), Vector2.ZERO, true))); var v := Ui.vb(0); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); v.grow_vertical = Control.GROW_DIRECTION_BEGIN; v.add_theme_constant_override("separation", 4); v.offset_left = 44; v.offset_bottom = -22; v.custom_minimum_size.x = 300; var latest := 0; var ld := ""
	for i in [1, 2, 3]: var q: Dictionary = Game.peek(i); if q.size() and str(q.get("date", "")) >= ld: latest = i; ld = str(q.get("date", ""))
	var sub := Ui.text("body", "Carbon Hill, Ohio.  October 1998.", false, Ui.BONE); if latest > 0: v.add_child(Ui.entry("Continue", func() -> void: main.load_game(latest), 20))
	v.add_child(Ui.entry("New file", func() -> void: files(true), 20)); if latest > 0: v.add_child(Ui.entry("Open a file", func() -> void: files(false), 20))
	v.add_child(Ui.entry("Settings", func() -> void: settings(title), 20)); v.add_child(Ui.entry("Credits", credits, 20)); v.add_child(Ui.entry("Quit", func() -> void: get_tree().quit(), 20)); for b: Button in v.find_children("*", "Button", true, false): b.add_theme_stylebox_override("normal", Ui.edge(Color(Ui.NIGHT, .82), "left", Color(Ui.BONE, .5), 3, 5)); b.custom_minimum_size.y = 40
	var gap := Control.new(); gap.custom_minimum_size.y = 6; v.add_child(gap); v.add_child(sub); show_(c, "title"); Sfx.loop("music_title"); Sfx.loop("amb_wind", "SFX", -14)
## a records page: heading, rule, contents, one way back
func _page(t: String, on_back: Callable, form := "FORM 2", w := 920.0) -> VBoxContainer:
	var c := Ui.Sheet.new(form, "Carbon Hill land office"); var v := Ui.vb(10); c.add_child(v); Ui.full(v); v.anchor_left = .5; v.anchor_right = .5; v.offset_left = -w / 2; v.offset_right = w / 2; v.offset_top = 30; v.offset_bottom = -56; var h := Ui.hb(); v.add_child(h); h.add_child(Ui.grow(Ui.text("title", t, false))); var b := Ui.button("Back", on_back, 110); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b); v.add_child(Ui.rule(Ui.STAMP, 2)); v.set_meta("c", c); return v
func files(fresh: bool) -> void:
	var v := _page("New file" if fresh else "Open a file", title, "FORM 3", 1040); for i in [1, 2, 3]: # heights are fixed so all three files always show
		var q: Dictionary = Game.peek(i); var used := q.size() > 0; var b := Ui.button("", func() -> void: _pick_file(i, fresh, used)); b.custom_minimum_size.y = 164; b.disabled = not fresh and not used; b.set_meta("file", i); var row := Ui.hb(10); v.add_child(row); row.add_child(Ui.grow(b)); var h := Ui.hb(16); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(Ui.at(h, 18, 10, 14, 10)); 
		var num := Ui.text("place", str(i), false, Ui.BONE if used else Color(Ui.ASH, .6), roundi(112 / Cfg.v.text)); num.custom_minimum_size.x = 60; num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; h.add_child(num)
		if used:
			h.add_child(portrait(q.recipe, Vector2(104, 130))); var x := Ui.vb(4 if Cfg.v.text < 1.1 else -5); x.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(Ui.grow(x)); x.add_child(Ui.text("name", q.recipe.get("name", "") if q.recipe.get("name", "") != "" else "Relief", false, Color.TRANSPARENT, roundi(28 / Cfg.v.text))); if str(q.get("legend", "")) != "": x.add_child(Ui.text("small", "Known as " + str(q.legend), false, Ui.SODIUM))
			x.add_child(Ui.text("small", {weller = "Weller County Correctional", office = "Address Office", call = "The dead phone", nine = "Three number nines", jubilee = "Jubilee Lanes", dawn = "The morning after", free = "Contract closed"}.get(q.stage, "Just started"), false, Ui.BONE)); x.add_child(Ui.text("small", "%d minutes played.  Saved %s" % [int(q.played / 60.0), q.date])); var er := Ui.button("Erase", func() -> void: confirm("Erase file %d? This cannot be undone." % i, func() -> void: Game.erase(i); files(fresh), func() -> void: files(fresh)), 100); er.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(er)
		else: var e := Ui.tag(Ui.text("sub", "Empty", false, Ui.ASH)); e.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(e)
		for k: Node in h.find_children("*", "Control", true, false): k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_(v.get_meta("c"), "files", title)
func _pick_file(i: int, fresh: bool, used: bool) -> void:
	if not fresh: main.load_game(i)
	elif used: confirm("File %d is in use. Write over it?" % i, func() -> void: _new(i), func() -> void: files(true))
	else: _new(i)
func confirm(t: String, yes: Callable, no: Callable) -> void:
	var c := Ui.Sheet.new("FORM 0", "", null, .94); var v := Ui.vb(14); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = 2; v.grow_vertical = 2; v.custom_minimum_size.x = 580; v.add_child(Ui.text("heading", t, true)); v.add_child(Ui.rule(Ui.STAMP, 2)); var h := Ui.hb(10); v.add_child(h); h.add_child(Ui.button("No", no, 170)); h.add_child(Ui.button("Yes", yes, 170, false, "Danger")); show_(c, "confirm", no)
func _new(i: int) -> void:
	Game.slot = i; Game.s = Game.fresh(); Game.played = 0; Game.s.recipe = Recipe.presets()["Low Star"]; short = false
	if Cfg.v.seen_weller: again()
	else: main.begin()
var short := false
## the record they kept. You have been here before, and they know it
func again() -> void:
	var c := Ui.Sheet.new("FORM 41", "", load("res://assets/tex/ui_desk.webp")); var lamp := ColorRect.new(); lamp.color = Color(Ui.INK, .45); lamp.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(Ui.full(lamp)); var no := "41-%04d" % (absi(str(Game.slot * 7919 + 1998).hash()) % 10000); var o := Ui.hb(40); c.add_child(Ui.at(o, 84, 26, 84, 56)); o.alignment = BoxContainer.ALIGNMENT_CENTER
	var card_ := TextureRect.new(); card_.texture = load("res://assets/tex/ui_record.webp"); card_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; card_.stretch_mode = TextureRect.STRETCH_SCALE; card_.custom_minimum_size = Vector2(470, 0); card_.size_flags_vertical = Control.SIZE_EXPAND_FILL; o.add_child(card_); card_.rotation = -.012
	var last := {}; for i in [1, 2, 3]: var q: Dictionary = Game.peek(i); if q.size() and str(q.get("date", "")) >= str(last.get("date", "")): last = q
	var rec: Dictionary = last.get("recipe", Game.s.recipe); var pic := TextureRect.new(); pic.texture = _blank(); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; var m := ShaderMaterial.new(); m.shader = preload("res://shaders/portrait.gdshader"); m.set_shader_parameter("plate", Color("#6d716a")); m.set_shader_parameter("tone", .55); pic.material = m; card_.add_child(pic); _box(pic, .083, .106, .384, .347); pic.tree_entered.connect(func() -> void: photo.want(pic, Recipe.sanitize(rec), "bust"), CONNECT_ONE_SHOT); photo.want(pic, Recipe.sanitize(rec), "bust")
	var rows := Ui.vb(0); card_.add_child(rows); _box(rows, .44, .085, .94, .37); for q: Array in [["Weller County Correctional", "label"], [str(rec.get("name", "")) if str(rec.get("name", "")) != "" else "Name withheld", "heading"], ["Inmate %s" % no, "item"], ["East block, cell forty-one", "body"], ["Admitted October 1998", "body"]]: rows.add_child(Ui.text(q[1], q[0], true, Ui.TYPE if q[1] != "label" else Color("#3f5b4f"), 0 if q[1] != "heading" else 22))
	var n := Ui.vb(6); card_.add_child(n); _box(n, .07, .53, .94, .84); n.add_child(Ui.text("doc", "Counted at ten past two, and not there at twenty past. The fence is intact. The officers on duty have been asked to stop describing it.", true, Ui.TYPE, 17)); n.add_child(Ui.text("small", "Photograph retained. Property not collected.", true, Ui.TYPE2)); var st := Ui.Mark.new("Not found", Ui.STAMP, 30, -.14); card_.add_child(st); st.anchor_left = .46; st.anchor_top = .4; st.anchor_right = .46; st.anchor_bottom = .4
	var v := Ui.vb(12); v.custom_minimum_size.x = 520; v.alignment = BoxContainer.ALIGNMENT_CENTER; o.add_child(v); v.add_child(Ui.text("title", "You have been out of Weller before.", true, Color.TRANSPARENT, 36)); v.add_child(Ui.text("body", "File %d will begin as a new person. Your other files are not touched, whichever you choose. Either way you decide who you are first." % Game.slot, true)); v.add_child(Ui.rule(Ui.STAMP, 2))
	for q: Array in [["Replay introduction", "Experience the prison escape and opening events. How you get past the count is remembered later.", func() -> void: main.begin()], ["Skip introduction", "Begin in Carbon Hill after the escape, that morning, carrying what you would have carried out.", func() -> void: short = true; main.begin(true)]]:
		var b := Ui.button("", q[2]); b.set_meta("says", q[0]); b.custom_minimum_size.y = 118 * Cfg.v.text; var x := Ui.vb(3); x.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(Ui.at(x, 18, 12, 18, 8)); x.add_child(Ui.text("heading", q[0])); x.add_child(Ui.text("body", q[1], true, Color.TRANSPARENT, 17)); for k: Control in x.get_children(): k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(Ui.help(b, q[1]))
	var bk := Ui.button("Back", func() -> void: files(true), 130); bk.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(bk); show_(c, "again", func() -> void: files(true))
func _box(c: Control, l: float, a: float, r: float, b: float) -> void: c.anchor_left = l; c.anchor_top = a; c.anchor_right = r; c.anchor_bottom = b; for k in ["left", "right", "top", "bottom"]: c.set("offset_" + k, 0)
func creator(first := false) -> void:
	var cr = Creator.new().open(Game.s.recipe, first); cr.done.connect(func(ok: bool) -> void: _fitted(cr, ok, first)); show_(cr, "creator", func() -> void: main.to_title() if first else _fitted(cr, false, false)); Sfx.loop("music_booth" if first else "music_dusk")
func _fitted(cr: Creator, ok: bool, first: bool) -> void:
	if ok: Game.s.recipe = Recipe.sanitize(cr.r); var lk := "Day %d: %s" % [Game.s.day, ", ".join(Recipe.traits(Game.s.recipe).slice(0, 3))]; if not Game.s.looks.has(lk): Game.s.looks.append(lk)
	if first: main.booked(short); return
	main.player.apply_look(); close(); main.story.resume_music(); if ok: Game.save()
func credits() -> void:
	var v := _page("Credits", title, "FORM 9"); var l := Ui.vb(8); v.add_child(Ui.scroll(l)); for t: Array in [["STILL PEOPLE", "Story, world and original character art by its author."], ["Pictures", "Texture and reference images generated with Higgsfield, then packed by tools written for this project."], ["Everything else", "Meshes built in Blender with Python. All code, sound and music made for this game."], ["Engine", "Godot Engine, MIT licence. Copyright Juan Linietsky, Ariel Manzur and contributors."], ["Type", "Six Caps, Libre Baskerville, Atkinson Hyperlegible Next and DotGothic16. SIL Open Font License."]]: l.add_child(Ui.text("sub", t[0], false, Ui.SODIUM)); l.add_child(Ui.text("body", t[1], true))
	show_(v.get_meta("c"), "credits", title)
func death() -> void:
	var c := Vacant.new(); var v := Ui.vb(4); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT); v.grow_horizontal = 0; v.grow_vertical = 2; v.offset_right = -70; v.custom_minimum_size.x = 420; v.add_child(Ui.text("sub", "The address remembers you." if not Game.rehearsal else "It was only a rehearsal.", true)); v.add_child(Ui.text("tiny", "%s, %s" % [People.you(), "between tenancies" if Game.s.deaths < 3 else "vacated %d times" % Game.s.deaths], false, Ui.ASH, 14)); var g := Control.new(); g.custom_minimum_size.y = 18; v.add_child(g)
	if Game.rehearsal: v.add_child(Ui.entry("End the rehearsal", func() -> void: close(); main.story.end_rehearsal()))
	else: v.add_child(Ui.entry("Move back in", func() -> void: main.load_game(Game.slot)))
	v.add_child(Ui.entry("Title", func() -> void: main.to_title())); v.modulate.a = 0; c.side_col = v; show_(c, "death"); Sfx.loop(""); Sfx.play("neon")
# ---- the folder
const TABS := {contract = "Contracts", map = "Map", people = "People", journal = "Journal", things = "Belongings", powers = "Powers", skills = "Skills", legacy = "Legacy", system = "File"}
const BOOKS := ["contract", "people", "journal"] # pages that are an open folder, with the desk showing round it
func folder(t: String) -> void:
	if where != "folder": Sfx.play("paper", null, -6)
	elif t != tab: Sfx.play("ui_tab", null, -4)
	tab = t; var c := Ui.Sheet.new("", "", load("res://assets/tex/ui_desk.webp")); var o := Ui.vb(0); c.add_child(Ui.at(o, 32, 14, 32, 50)); var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 3); row.add_theme_constant_override("v_separation", 3); o.add_child(row)
	for k: String in TABS:
		var b := Ui.button(TABS[k], func() -> void: folder(k), 0, true); b.button_pressed = k == t; b.custom_minimum_size.y = 42; b.add_theme_stylebox_override("normal", Ui.cut(Ui.edge(Color("#2e3d36"), "top", Ui.GREEN, 3))); b.add_theme_stylebox_override("hover", Ui.cut(Ui.edge(Color("#40554b"), "top", Ui.SODIUM, 3))); var on := Ui.cut(Ui.edge(Ui.NIGHT if t not in BOOKS else Color("#3f5b4f"), "top", Ui.SODIUM, 5)); b.add_theme_stylebox_override("pressed", on); b.add_theme_stylebox_override("hover_pressed", on); row.add_child(b); if k == t: c.set_meta("f", b)
	var pl := PanelContainer.new(); var bx := Ui.flat(Color(Ui.NIGHT, .97) if t not in BOOKS else Color.TRANSPARENT, Color.TRANSPARENT, 0, 24); bx.set_content_margin_all(22 if t not in BOOKS else 0); bx.content_margin_top = 16 if t not in BOOKS else 10; bx.content_margin_bottom = 12 if t not in BOOKS else 4; pl.add_theme_stylebox_override("panel", bx); pl.size_flags_vertical = Control.SIZE_EXPAND_FILL; o.add_child(pl)
	var v := Ui.vb(10); pl.add_child(v); call("_f_" + t, v); show_(c, "folder", close); c.get_meta("f").grab_focus.call_deferred()
func _head(v: VBoxContainer, t: String, sub := "") -> void:
	var h := Ui.hb(18); v.add_child(h); var a := Ui.text("title", t, false, Color.TRANSPARENT, 32); a.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; h.add_child(a); if sub != "": var b := Ui.text("body", sub, true, Ui.ASH, 17); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(Ui.grow(b))
	v.add_child(Ui.rule(Ui.STAMP, 2))
func _f_contract(v: VBoxContainer) -> void: CaseFile.page(self, v)
func _f_map(v: VBoxContainer) -> void: _head(v, "Carbon Hill", "You are the red arrow. The amber rings are where you are wanted."); var m := MapView.new(); m.level = main.level; m.story = main.story; m.size_flags_vertical = Control.SIZE_EXPAND_FILL; m.clip_contents = true; v.add_child(m)
func _f_people(v: VBoxContainer) -> void:
	var known := People.D.keys().filter(func(k: String) -> bool: return People.met(k)); var h := Ui.hb(18); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var ix := CaseFile.index(h, "People you have met", 232); var S := CaseFile.spread(h); var L: VBoxContainer = S[0]; var R: VBoxContainer = S[1]
	if known.is_empty(): L.add_child(CaseFile.ink("doc", "You have not met anyone yet. There is a clerk at the counter.")); return
	known.sort_custom(func(a: String, b: String) -> bool: return Folk.RIVALS.has(a) and not Folk.RIVALS.has(b)); var cur: String = last_i.get("people", known[0]); if not known.has(cur): cur = known[0]
	var fill := func(k: String) -> void:
		if L.get_meta("k", "") == k: return
		L.set_meta("k", k); last_i["people"] = k; Ui.clear(L); Ui.clear(R); var P: Dictionary = People.D[k]; var pin := Ui.hb(0); pin.alignment = BoxContainer.ALIGNMENT_CENTER; L.add_child(pin)
		if P.rec != "": var ph := portrait(Cast.get_(P.rec), Vector2(176, 220), Color(P.col).darkened(.55).lerp(Color("#4a4f48"), .5)); ph.rotation = -.02; pin.add_child(ph)
		else: var ph := PanelContainer.new(); ph.add_theme_stylebox_override("panel", Ui.flat(Ui.NIGHT, Color.TRANSPARENT, 0, 14)); ph.add_child(Ui.icon("receiver", 180)); pin.add_child(ph)
		L.add_child(CaseFile.ink("heading", P.n, true, Ui.TYPE, 28)); L.add_child(CaseFile.ink("sub", P.t, true, Color("#3f5b4f"), 19)); if str(P.get("at", "")) != "": L.add_child(CaseFile.ink("body", P.at, true, Ui.TYPE2, 17))
		if str(P.get("line", "")) != "": L.add_child(CaseFile.ink("thought", P.line, true, Color("#4a3a48"), 18))
		var fl := Ui.vb(9); R.add_child(CaseFile.cap("What you know")); R.add_child(Ui.scroll(fl)); if Folk.RIVALS.has(k): var bx := PanelContainer.new(); bx.add_theme_stylebox_override("panel", Ui.flat(Ui.NIGHT, Color.TRANSPARENT, 0, 10)); bx.add_child(_rival_row(k)); fl.add_child(bx)
		for x: String in People.facts(k): fl.add_child(CaseFile.ink("doc", x))
		var more: int = (P.facts as Array).size() - People.facts(k).size(); if more > 0: fl.add_child(CaseFile.ink("small", "There is more to know. Talk to them, and see what they do.", true, Ui.TYPE2))
	for k: String in known: var b := CaseFile.slip(People.D[k].n, func() -> void: last_i["people"] = k; folder("people"), k == cur); b.focus_entered.connect(func() -> void: fill.call(k)); b.mouse_entered.connect(func() -> void: fill.call(k)); ix.add_child(b)
	fill.call(cur)
func _f_journal(v: VBoxContainer) -> void:
	var pg: String = last_i.get("journal", "notes"); var h := Ui.hb(18); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var ix := CaseFile.index(h, "Journal"); var S := CaseFile.spread(h); var L: VBoxContainer = S[0]; var R: VBoxContainer = S[1]
	for q: Array in [["notes", "Notes", "What has happened, newest first."], ["homes", "Addresses", "Every home in Carbon Hill has one box worth going through. What you found is kept here."]]: ix.add_child(Ui.help(CaseFile.slip(q[1], func() -> void: last_i["journal"] = q[0]; folder("journal"), pg == q[0]), q[2]))
	if pg == "homes": L.add_child(CaseFile.ink("heading", "Addresses")); _homes(L, R); return
	L.add_child(CaseFile.ink("heading", "Notes")); var l := Ui.vb(11); L.add_child(Ui.scroll(l)); var J: Array = Game.s.journal.duplicate(); J.reverse(); if J.is_empty(): l.add_child(CaseFile.ink("body", "Nothing written down yet.", true, Ui.TYPE2))
	for i in J.size(): var q := Ui.hb(10); l.add_child(q); var n := Ui.tag(CaseFile.ink("stat", "%d" % (J.size() - i), false, Ui.STAMP, 17)); n.custom_minimum_size.x = 26; q.add_child(n); q.add_child(Ui.grow(CaseFile.ink("doc", J[i], true, Ui.TYPE, 18)))
	R.add_child(CaseFile.ink("heading", "Day %d, %s" % [Game.s.day, Town.clock(Game.s.hour)])); var r := Ui.vb(9); R.add_child(Ui.scroll(r)); r.add_child(CaseFile.cap("What you are doing")); r.add_child(CaseFile.ink("doc", main.story.obj() if main.story.obj() != "" else "Nothing in particular.")); var A := CaseFile.all(self).filter(func(q: Dictionary) -> bool: return q.status == "Open" and q.id != "main"); if A.size(): r.add_child(CaseFile.cap("Still open"))
	for q: Dictionary in A: r.add_child(CaseFile.ink("body", q.name + ".  " + q.place + ".", true, Ui.TYPE, 17))
	r.add_child(CaseFile.cap("Homes looked into")); r.add_child(CaseFile.ink("body", "%d of %d" % [Finds.count(), Finds.D.size()])); var W: Array = (Game.s.witnesses as Array).slice(-3); if W.size(): r.add_child(CaseFile.cap("Seen lately"))
	for w: Dictionary in W: r.add_child(CaseFile.ink("body", "%s saw %s, %s." % [Game.named(w), w.look, w.act], true, Ui.TYPE, 17))
## the boxes, street by street. An address you have not been into is only an address
func _homes(L: VBoxContainer, R: VBoxContainer) -> void:
	var two := [Ui.vb(8), Ui.vb(8)]; var sl := Ui.scroll(two[0]); var sr := Ui.scroll(two[1]); L.add_child(sl); R.add_child(sr); var by := {}
	for a: String in Finds.D: var r: String = Plan.ROADS[Plan.LOTS[a.get_slice("_", 0)].road].n; by.get_or_add(r, []).append(a)
	var i := 0
	for r: String in by:
		var l: VBoxContainer = two[i % 2]; i += 1; var got: Array = by[r].filter(func(a: String) -> bool: return Finds.has(a)); l.add_child(CaseFile.cap("%s  %d of %d" % [r, got.size(), by[r].size()]))
		for a: String in got: var F: Array = Finds.D[a]; l.add_child(CaseFile.ink("body", "%s.  %s" % [Finds.number(a), F[3]], true, Ui.TYPE, 17)); l.add_child(CaseFile.ink("small", "%s. %s" % [Finds.KIND[_kind(F)], F[4]], true, Ui.TYPE2))
		var left: Array = by[r].filter(func(a: String) -> bool: return not Finds.has(a)).map(func(a: String) -> String: return Finds.number(a)); if left.size(): l.add_child(CaseFile.ink("small", "Not been through: " + ", ".join(PackedStringArray(left)), true, Ui.TYPE2))
func _kind(F: Array) -> String: return F[2]
const SORTS := {all = ["All", []], weapon = ["Weapons", ["weapon"]], ranged = ["Instruments", ["ranged"]], keep = ["Keepsakes", ["keep"]], tool = ["Carried", ["tool", "disguise"]], key = ["Kept", ["key", "trophy"]]}
const SORTHELP := {all = "Everything you own.", weapon = "Things to hold and swing. One in hand at a time.", ranged = "Things you raise with %s and let go.", keep = "Small things that change a rule while they are on you. Two at a time.", tool = "Things you use up, and things you wear.", key = "Things that matter to somebody. They cannot be lost."}
func _f_things(v: VBoxContainer) -> void:
	_head(v, "Belongings"); var fl: String = last_i.get("sort", "all"); var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 4); row.add_theme_constant_override("v_separation", 4); v.add_child(row)
	var mine := Game.ITEMS.keys().filter(func(k: String) -> bool: return Game.has(k)); for q: String in SORTS:
		var n: int = mine.filter(func(k: String) -> bool: return q == "all" or Game.ITEMS[k].t in SORTS[q][1]).size(); if n == 0: continue
		var b := Ui.button("%s %d" % [SORTS[q][0], n], func() -> void: last_i["sort"] = q; folder("things"), 0, true); b.button_pressed = q == fl; row.add_child(Ui.help(b, SORTHELP[q] % Cfg.label("aim") if q == "ranged" else SORTHELP[q]))
	var h := Ui.hb(18); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var g := Ui.vb(4); h.add_child(Ui.scroll(g)); var side := Ui.vb(6); side.custom_minimum_size.x = 400; h.add_child(side); var first := true; var cur: String = last_i.get("things", ""); if cur == "" and fl == "all": cur = Game.s.weapon
	if not mine.has(cur) or (fl != "all" and not Game.ITEMS[cur].t in SORTS[fl][1]): cur = ""
	for grp: String in SORTS:
		if grp == "all" or (fl != "all" and fl != grp): continue
		var K := mine.filter(func(k: String) -> bool: return Game.ITEMS[k].t in SORTS[grp][1]); if K.is_empty(): continue
		g.add_child(Ui.text("label", SORTS[grp][0])); var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 5); f.add_theme_constant_override("v_separation", 5); g.add_child(f)
		for k: String in K:
			var using: bool = Game.s.weapon == k or Game.s.equip == k or Game.s.ranged == k or Game.kept(k); var b := Ui.tile(_item_icon(k, 80), Game.ITEMS[k].n, using, func() -> void: _inspect(k, side), Vector2(118, 126), "x%d" % Game.count(k) if Game.count(k) > 1 else ("In use" if using else "")); Ui.help(b, "%s. %s" % [Game.ITEMS[k].n, Game.ITEMS[k].d]); f.add_child(b)
			b.focus_entered.connect(func() -> void: _inspect(k, side)); b.mouse_entered.connect(func() -> void: _inspect(k, side)); if first and (cur == "" or cur == k): first = false; _inspect(k, side)
const STATS := [["Harm", "How much each blow hurts."], ["Weight", "How soon it breaks their balance."], ["Reach", "How far away it lands."], ["Speed", "How quickly you can swing again."], ["Quiet", "How little anybody hears."]]
static func stats(k: String) -> Array: var w := Game.arm(k); return [w.dmg / 1.4, w.post / 1.7, w.rng / 2.7, w.spd / 1.3, 1.15 - w.noise / 12.0].map(func(x: float) -> int: return clampi(roundi(x * 5), 1, 5))
func _inspect(k: String, side: VBoxContainer) -> void:
	last_i["things"] = k; Ui.clear(side); var it: Dictionary = Game.ITEMS[k]; var foot_ := side; side = Ui.vb(6); foot_.add_child(Ui.scroll(side)); side.add_child(_item_icon(k if k != "" else k, 150)); side.add_child(Ui.text("heading", it.n, true)); side.add_child(Ui.text("body", it.d, true))
	if it.t == "weapon":
		var A := stats(k); var hand: String = Game.s.weapon; var B := stats(hand); var up := []; var dn := []; for i in 5:
			var h := Ui.hb(6); side.add_child(Ui.help(h, STATS[i][1])); var l := Ui.text("small", STATS[i][0]); l.custom_minimum_size.x = 84; h.add_child(l); h.add_child(Ui.Pips.new(A[i], 5, B[i] if hand != k else -1)); if A[i] > B[i]: up.append((STATS[i][0] as String).to_lower())
			elif A[i] < B[i]: dn.append((STATS[i][0] as String).to_lower())
		var ft: String = (Game.s.get("fit", {}) as Dictionary).get(k, ""); if ft != "": side.add_child(Ui.text("small", "Fitted: %s. %s" % [Game.FITS[ft].n.to_lower(), Game.FITS[ft].d], true))
		if hand != k: side.add_child(Ui.text("small", "Next to your %s: %s." % [Game.ITEMS[hand].n.to_lower(), "; ".join(PackedStringArray((["more " + ", ".join(up)] if up.size() else []) + (["less " + ", ".join(dn)] if dn.size() else []))) if up.size() + dn.size() else "about the same"], true, Ui.BONE))
	if not (it.t in ["weapon", "disguise", "ranged", "keep"] or k in ["mints", "newspaper"]): return
	var use := Ui.primary({weapon = "In hand" if Game.s.weapon == k else "Hold this", disguise = "Take it off" if Game.s.equip == k else "Wear it", tool = "Have one", key = "Read it", ranged = "Carried" if Game.s.ranged == k else "Carry this", keep = "Put it away" if Game.kept(k) else "Keep it on you"}.get(it.t, ""), func() -> void: _use(k)); use.disabled = (it.t == "weapon" and Game.s.weapon == k) or (it.t == "ranged" and Game.s.ranged == k) or (k == "mints" and main.player.hp >= main.player.max_hp); foot_.add_child(use)
func _item_icon(k: String, z := 60) -> Control:
	if Lib.icon_names.has(k): return Ui.icon(k, z)
	return Ui.pic(main.item_pics.get(Game.WEAPONS[k].mesh if Game.WEAPONS.has(k) else ""), Vector2(z, z))
func _use(k: String) -> void:
	var it: Dictionary = Game.ITEMS[k]; var p: Player = main.player; if it.t == "weapon": p.set_weapon(k)
	elif it.t == "disguise": main.story.wear()
	elif it.t == "ranged": Game.s.ranged = k; p.set_weapon(Game.s.weapon); Sfx.play("cloth"); Game.changed.emit()
	elif it.t == "keep":
		if Game.s.keep.has(k): Game.s.keep.erase(k)
		else:
			if Game.s.keep.size() >= 2: Game.s.keep.pop_front()
			Game.s.keep.append(k)
		Sfx.play("ui_ok")
	elif k == "newspaper": paper(main.story.town.paper()); return
	elif k == "mints" and p.hp < p.max_hp and Game.take("mints"): p.hp = minf(p.hp + 45 * Kinds.m("heal"), p.max_hp); Sfx.play("mint")
	folder("things")
func _f_skills(v: VBoxContainer) -> void:
	_head(v, "Skills", "%d to spend. Points come from contracts, tenants, rivals, and the sky." % Game.s.points); var vv := Ui.vb(5); v.add_child(Ui.scroll(vv)); v = vv; for k: String in Game.SKILLS:
		var h := Ui.hb(16); v.add_child(h); var n := Ui.text("title", Game.SKILLS[k].n, false, Color.TRANSPARENT, 26); n.custom_minimum_size.x = 170; h.add_child(n); var r := Game.skill(k); var m := Ui.vb(3); m.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(Ui.grow(m)); m.add_child(Ui.Pips.new(r)); m.add_child(Ui.text("body", Game.SKILLS[k].d, true)); var b := Ui.button("Learn", func() -> void: _learn(k), 120); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; b.disabled = Game.s.points < 1 or r >= 5; h.add_child(b); v.add_child(Ui.rule())
	PowersUi.skills(self, v)
func _f_powers(v: VBoxContainer) -> void: PowersUi.page(self, v)
func _learn(k: String) -> void: Game.s.points -= 1; Game.s.skills[k] = Game.skill(k) + 1; main.player.refresh(); Sfx.play("skill"); folder("skills")
func _f_legacy(v: VBoxContainer) -> void:
	_head(v, Game.s.legend if Game.s.legend != "" else People.you(), "What the street calls you" if Game.s.legend != "" else "The street has no name for you yet"); var h := Ui.hb(20); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var a := Ui.vb(10); a.custom_minimum_size.x = 280; h.add_child(a); a.add_child(portrait(Game.s.recipe, Vector2(250, 312)))
	a.add_child(Ui.help(Ui.Balance.new("Off the books", "In good standing", Game.s.rep.office), "What the Address Office thinks of you. Only contracts change it."))
	var l := Ui.vb(8); h.add_child(Ui.scroll(l)); _standing(l); l.add_child(Ui.text("label", "What they would say if they saw you now")); l.add_child(Ui.text("body", _cap(", ".join(Recipe.traits(Game.s.recipe).slice(0, 5))) + ".", true, Color.TRANSPARENT))
	var fx := Attire.words(Game.s.recipe, Kinds.id()).map(func(q: Array) -> String: return q[0] + "."); l.add_child(Ui.text("small", Attire.how(Game.s.recipe) + ". " + (" ".join(PackedStringArray(fx)) if fx.size() else "What you are wearing changes nothing but how you look."), true, Ui.BONE))
	_list(l, "What is going round", (Game.s.get("legends", []) as Array).filter(func(q: Dictionary) -> bool: return q.told >= 1.0).map(func(q: Dictionary) -> String: return "%s, %s, %s.%s" % [q.name if q.name != "" else "Somebody with " + q.words, q.act, q.at, " Some say: " + ", ".join(PackedStringArray(q.twist)) + "." if (q.twist as Array).size() else ""]), "No stories yet. Be seen doing something.")
	_list(l, "Who saw what", Game.s.witnesses.map(func(w: Dictionary) -> String: return "%s remembers %s, %s." % [Game.named(w), w.look, w.act]), "Nobody has seen you do anything."); _list(l, "Done", Game.s.deeds, "Nothing on file."); if Game.s.aliases.size() > 1: _list(l, "Other names", Game.s.aliases, "")
	_list(l, "Opinions", _opinions(), "Nobody has made up their mind about you."); _list(l, "Seen as", _seen(), "") if Game.s.looks.size() > 1 else null
	var R: Array = Folk.RIVALS.keys().filter(func(k: String) -> bool: return Game.flag("met_" + k)); if R.size(): l.add_child(Ui.rule()); l.add_child(Ui.text("label", "Rivals")); for k: String in R: l.add_child(Ui.text("name", Folk.RIVALS[k].n, false, Color(Folk.RIVALS[k].col).lightened(.15), 22)); l.add_child(_rival_row(k))
	_list(l, "In the news", Game.s.media, "The Courier has not noticed you yet."); _list(l, "Found out", _found(), "You have not looked very hard.")
## six measures, each going its own way, with the marks along them where something changes
func _standing(l: VBoxContainer) -> void:
	l.add_child(Ui.text("label", "How you are taken")); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 40); g.add_theme_constant_override("v_separation", 14); l.add_child(g)
	for k: String in Legend.M:
		var W: Dictionary = Legend.M[k]; var G: Array = Legend.GATES.filter(func(q: Array) -> bool: return q[0] == k); var v := Legend.v(k); var tip: String = W.d; for q: Array in G: tip += "  %s %d: %s. %s" % ["Reached" if v >= q[1] else "At", q[1], q[2], q[3]]
		var c := Ui.vb(0); c.custom_minimum_size.x = 330; g.add_child(Ui.grow(c)); g.remove_child(c); g.add_child(Ui.help(c, tip)); c.add_child(Ui.Measure.new(W.n, W.lo if v < 50 else W.hi, v, G.map(func(q: Array) -> int: return q[1])))
		var next := G.filter(func(q: Array) -> bool: return v < q[1]); var got := G.filter(func(q: Array) -> bool: return v >= q[1]); if got.size(): c.add_child(Ui.text("small", "%s: %s" % [got[-1][2], got[-1][3]], true, Ui.BONE))
		elif next.size(): c.add_child(Ui.text("small", "%d: %s" % [next[0][1], next[0][2]], true, Ui.ASH))
func _rival_row(k: String) -> Control:
	var T: Dictionary = Game.s.town; var P: Dictionary = Folk.RIVALS[k]; var b := main.story.town.bond(k) as int; return Ui.text("small", "%s.  Won %d, lost %d.  %s.  %s" % [P.rival, int(T.get("wins_" + k, 0)), int(T.get("losses_" + k, 0)), "Will come if you call" if Game.flag("rv_%s_ally" % k) else ("Warm" if b >= 2 else ("Cold" if b < 0 else "Undecided")), P.goal if Game.s.rivals.has(k) else ""], true, Ui.BONE)
func _opinions() -> Array:
	var o := []; var G := ["is owed an apology and won't say what for", "says you're no worse than the last one", "would lend you a ladder", "has started setting a place for you"]; for k: String in Folk.D: if Game.flag("met_" + k): var b: int = main.story.town.bond(k); if absi(b) > 1: o.append("%s %s." % [Folk.D[k].n, G[0 if b < 0 else (1 if b < 3 else (2 if b < 5 else 3))]])
	return o
func _seen() -> Array: return (Game.s.looks as Array).map(func(q: Variant) -> String: return _cap(str(q)) + ".")
func _found() -> Array:
	var o := []; for k: String in Game.s.laws: o.append("%s: %s" % [Laws.D[k].n, Laws.D[k].d])
	for q: Array in [["sky_moon", "The moon is a telephone."], ["sky_sun", "So is the sun."]]: if Game.s.town.get(q[0], false): o.append(q[1])
	for k: String in Den.D: if Game.flag(Den.D[k].flag): o.append("Somewhere to sleep: %s." % (Den.D[k].n as String).to_lower())
	return o
## the workbench: one fitting to a weapon, a few coins each, and you can change your mind
func bench(wp := "") -> void:
	if wp == "" or not Game.has(wp): wp = Game.s.weapon
	if not Game.s.has("fit"): Game.s.fit = {}
	var v := _page("Your bench", close, "FORM 31", 1080); var h := Ui.hb(28); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var a := Ui.vb(4); a.custom_minimum_size.x = 250; h.add_child(a); a.add_child(Ui.text("label", "On the bench")); for k: String in Game.WEAPONS: if Game.has(k): a.add_child(Ui.entry("%s%s" % [Game.ITEMS[k].n, "  +" if Game.s.fit.get(k, "") != "" else ""], func() -> void: bench(k), 22 if k == wp else 18))
	var b := Ui.vb(6); h.add_child(Ui.scroll(b)); b.add_child(Ui.text("title", Game.ITEMS[wp].n, false, Color.TRANSPARENT, 28)); b.add_child(Ui.text("body", Game.ITEMS[wp].d, true, Color.TRANSPARENT, 16)); b.add_child(Ui.text("label", "You have %d coins" % Game.count("coin")))
	for f: String in Game.FITS:
		var F: Dictionary = Game.FITS[f]; var on: bool = Game.s.fit.get(wp, "") == f; var q := Ui.hb(12); b.add_child(q); var t := Ui.vb(0); q.add_child(Ui.grow(t)); t.add_child(Ui.text("name", F.n)); t.add_child(Ui.text("body", F.d, true, Color.TRANSPARENT, 16)); var u := Ui.button("Take off" if on else "Fit, %d" % F.c, func() -> void:
			if on: Game.s.fit.erase(wp)
			elif Game.take("coin", F.c): Game.s.fit[wp] = f
			else: return
			Sfx.play("place"); main.player.set_weapon(Game.s.weapon); Game.changed.emit(); bench(wp), 100); u.disabled = not on and Game.count("coin") < F.c; u.size_flags_vertical = Control.SIZE_SHRINK_CENTER; q.add_child(u)
	show_(v.get_meta("c"), "bench", close)
# ---- the Courier
signal _shut
func paper(D: Dictionary) -> void:
	var c := Ui.Sheet.new("", "", null, .9); var pg := Ui.pic(load("res://assets/tex/ui_paper.webp"), Vector2(514, 688)); pg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pg.stretch_mode = TextureRect.STRETCH_SCALE; c.add_child(pg); pg.set_anchors_preset(Control.PRESET_CENTER); pg.offset_left = -257; pg.offset_right = 257; pg.offset_top = -344; pg.offset_bottom = 344; pg.pivot_offset = Vector2(257, 344); pg.scale = Vector2.ONE * minf(1.0, (root.get_viewport_rect().size.y - 14) / 688.0)
	var ink := Color("#2a2018"); var put := func(q: Control, x: float, y: float, w: float, h: float) -> void: q.mouse_filter = Control.MOUSE_FILTER_IGNORE; q.custom_minimum_size = Vector2(w, h); pg.add_child(q); q.position = Vector2(x, y); q.size = Vector2(w, h)
	var tx := func(r: String, s: String, z: int, mid := false) -> Label: var l := Ui.text(r, s, true, ink, roundi(z / Cfg.v.text)); l.clip_text = false; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if mid else HORIZONTAL_ALIGNMENT_LEFT; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if mid else VERTICAL_ALIGNMENT_TOP; return l
	put.call(tx.call("name", "CARBON HILL COURIER", 30, true), 20, 32, 474, 46); put.call(tx.call("tiny", "Day %d.  October 1998.  One coin, or nothing." % D.day, 13, true), 20, 76, 474, 18); put.call(tx.call("heading", D.lead.head, 34 if (D.lead.head as String).length() < 32 else 27, true), 28, 114, 458, 92)
	var ph := portrait(Game.s.recipe, Vector2(275, 226), Color("#58503f"), .5); ph.modulate = Color(.86, .8, .68); put.call(ph, 15, 221, 275, 226); var T := (D.lead.text as String).split(" "); var h2 := ceili(T.size() * .55); put.call(tx.call("body", " ".join(T.slice(0, h2)), 14), 303, 220, 92, 230); put.call(tx.call("body", " ".join(T.slice(h2)), 14), 406, 220, 92, 230)
	var x := 17.0; for q: Dictionary in D.rest: # headline and story share a column, whatever length either turns out to be
		var col := Ui.vb(3); var hd: Label = tx.call("heading", q.head, 16); col.add_child(hd); col.add_child(tx.call("body", q.text, 13)); put.call(col, x, 464, 114, 206); x += 122
	put.call(tx.call("tiny", "\n\n".join(D.small.slice(0, 2)), 13), 384, 464, 112, 206); var b := Ui.button("Fold it away", func() -> void: close(); _shut.emit(), 150); c.add_child(b); b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); b.grow_horizontal = 0; b.grow_vertical = 0; b.offset_right = -36; b.offset_bottom = -36; Sfx.play("paper"); show_(c, "paper", func() -> void: close(); _shut.emit()); await _shut
# ---- a number, dialled by hand
func dial(town: Town) -> void:
	var c := Ui.Sheet.new("", "", null, .82); var v := Ui.vb(12); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = 2; v.grow_vertical = 2; v.custom_minimum_size.x = 330; var n := [""]; var out := Ui.text("wire", "____", false, Ui.PHONE, 54); out.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(out); var msg := Ui.text("sub", "Four figures.", true); msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; msg.custom_minimum_size.y = 74; v.add_child(msg); var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); v.add_child(g); g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; var done := func() -> void: close(); _shut.emit()
	var hit := func(k: String) -> void:
		if (n[0] as String).length() >= 4: n[0] = ""
		n[0] += k; out.text = (n[0] as String).rpad(4, "_"); Sfx.play("fork_tap", null, -8, .8 + k.to_int() * .06); if (n[0] as String).length() == 4:
			var r := town.dialled(n[0]); if r == "exchange": exchange(town); return
			msg.text = r
	for k: String in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", ""]: g.add_child(Control.new() if k == "" else Ui.button(k, hit.bind(k), 74))
	v.add_child(Ui.button("Hang up", done, 120)); c.set_meta("hit", hit); show_(c, "dial", done); await _shut
## the operator: every number you have found, as a switch
func exchange(town: Town) -> void:
	var v := _page("The Exchange", func() -> void: close(); _shut.emit(), "FORM 0000", 960); v.add_child(Ui.text("body", "Numbers you have found. They bend the rules of the place, not the story in it. While any are on, contracts are closed off the record and pay no points.", true, Ui.ASH)); var l := Ui.vb(8); v.add_child(Ui.scroll(l)); var N := 0
	for k: String in Town.CODES: if Game.s.town.get("code_" + k, false):
		N += 1; var C: Array = Town.CODES[k]; var h := Ui.hb(16); l.add_child(h); var a := Ui.text("stat", k, false, Ui.PHONE, 20); a.custom_minimum_size.x = 80; h.add_child(a); h.add_child(Ui.grow(Ui.text("sub", C[1]))); h.add_child(Ui.button("On" if Game.s.mods.has(C[0]) else "Off", func() -> void: town.toggle(C[0], C[2]); exchange(town), 90))
	if N == 0: l.add_child(Ui.text("body", "None yet. People write them on things, print them between adverts, and tape them off the television.", true, Ui.BONE))
	show_(v.get_meta("c"), "exchange", func() -> void: close(); _shut.emit())
# ---- somewhere of your own
func den_page(id: String) -> void:
	var town: Town = main.story.town; var dn := town.den; var D: Dictionary = Den.D[id]; var v := _page((D.n as String).get_slice(",", 0), close, "FORM 11", 1040); v.add_child(Ui.text("sub", D.say, true)); var h := Ui.hb(28); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var a := Ui.vb(4); h.add_child(Ui.scroll(a)); a.add_child(Ui.text("label", "Put something down")); var own := dn.own(); var any := false
	for k: String in own: if int(own[k]) > 0: any = true; a.add_child(Ui.entry("%s%s" % [Den.DECOR[k].n, "  x%d" % own[k] if int(own[k]) > 1 else ""], func() -> void: close(); dn.begin(id, k), 20))
	if not any: a.add_child(Ui.text("body", "Everything you own is already somewhere.", true, Ui.ASH))
	var b := Ui.vb(4); h.add_child(Ui.scroll(b)); b.add_child(Ui.text("label", "Already here")); var L: Array = dn.h(id).items; for q: Dictionary in L: b.add_child(Ui.entry("Pick up: " + Den.DECOR[q.k].n, func() -> void: L.erase(q); own[q.k] = int(own.get(q.k, 0)) + 1; dn.setup(); den_page(id), 18))
	if L.is_empty(): b.add_child(Ui.text("body", "Bare boards.", true, Ui.ASH))
	b.add_child(Ui.rule()); b.add_child(Ui.text("small", "Mask stands hold the mask you are wearing. A dressmaker's dummy wears whatever you had on. Trunks keep things out of your pockets.", true, Ui.ASH)); show_(v.get_meta("c"), "den", close)
func chest_page(id: String) -> void:
	var dn: Den = main.story.town.den; var C: Dictionary = dn.h(id).chest; var v := _page("The trunk", close, "FORM 12", 1040); var h := Ui.hb(28); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var a := Ui.vb(4); h.add_child(Ui.scroll(a)); a.add_child(Ui.text("label", "On you")); var b := Ui.vb(4); h.add_child(Ui.scroll(b)); b.add_child(Ui.text("label", "In the trunk"))
	for k: String in Game.ITEMS: if Game.has(k) and not Game.ITEMS[k].t in ["key"] and k != Game.s.weapon and k != Game.s.equip and k != Game.s.ranged: a.add_child(Ui.entry("%s%s" % [Game.ITEMS[k].n, "  x%d" % Game.count(k) if Game.count(k) > 1 else ""], func() -> void: C[k] = int(C.get(k, 0)) + Game.count(k); Game.s.items[k] = 0; Sfx.play("cloth"); chest_page(id), 18))
	for k: String in C: if int(C[k]) > 0: b.add_child(Ui.entry("%s%s" % [Game.ITEMS[k].n, "  x%d" % int(C[k]) if int(C[k]) > 1 else ""], func() -> void: Game.s.items[k] = Game.count(k) + int(C[k]); C[k] = 0; Sfx.play("cloth"); chest_page(id), 18))
	show_(v.get_meta("c"), "chest", close)
func report2() -> void:
	var C: Dictionary = Contracts.D.supper; var e: String = Game.s.closed.get("supper", ""); var W: Array = [["What they saw", ""]]; for w: Dictionary in (Game.s.witnesses as Array).slice(-3): W.append(["", "%s saw %s, %s." % [Game.named(w), w.look, w.act]])
	await document({form = "FORM 02-Z", side = "Closed file", over = "KNOWN AS", head = Game.s.legend if Game.s.legend != "" else People.you(), size = 70, order = C.ends.get(e, ""), rec = Game.s.recipe, hot = false, name = People.you(), title = "Relief, Address Office", rows = [["Contract", "02, The Ellery Supper"], ["Borrowed", "Loose Things"]], ways = W, stamp = "Filed", button = "Sign it"})
func _cap(x: String) -> String: return x.substr(0, 1).to_upper() + x.substr(1)
func _list(l: VBoxContainer, t: String, A: Array, none: String) -> void:
	l.add_child(Ui.rule()); l.add_child(Ui.text("label", t)); if A.is_empty(): l.add_child(Ui.text("body", none, true, Ui.ASH, 16))
	for x: String in A: l.add_child(Ui.text("body", x, true, Color.TRANSPARENT, 16))
func _f_system(v: VBoxContainer) -> void:
	_head(v, "File %d" % Game.slot, "%s, %d minutes" % [People.you(), int((Game.s.played + Game.played) / 60.0)]); for q: Array in [["Back to the street", close], ["Save", func() -> void: saved(Game.save()); close()], ["Settings", func() -> void: settings(func() -> void: folder("system"))], ["Quit to title", func() -> void: confirm("Leave? Anything since your last save is lost.", main.to_title, func() -> void: folder("system"))]]: v.add_child(Ui.entry(q[0], q[1], 26))
# ---- settings
const SETS := ["Picture", "Sound", "Play", "Camera", "Overlay", "Reading", "Controls"]
var _sback := Callable(); var _stab := "Picture"
func _noop() -> void: pass
func settings(on_back: Callable) -> void:
	_sback = on_back; var v := _page("Settings", on_back, "FORM 12", 1080); var h := Ui.hb(4); v.add_child(h); for t: String in SETS: var b := Ui.button(t, func() -> void: _stab = t; settings(_sback), 130, true); b.button_pressed = t == _stab; h.add_child(b)
	var l := Ui.vb(12); v.add_child(Ui.scroll(l)); match _stab:
		"Picture": _opt(l, "World detail", "world_height", {"240 lines" = 240, "270 lines" = 270, "360 lines" = 360, "540 lines" = 540}); _tog(l, "Full screen", "fullscreen"); _sl(l, "Brightness", "brightness", .7, 1.5); _sl(l, "Dither", "dither", 0, 1); _sl(l, "Vertex wobble", "jitter", 0, 1); _tog(l, "Moving materials (static, smoke, glow)", "moving_fx"); _sl(l, "Glow on lit clothes and signs", "glow", .3, 1.3); _tog(l, "Show frame rate and costs (F3)", "meter"); if not main.running: l.add_child(Ui.button("Speed test: five busy places, about 80 seconds", func() -> void: await main.meter.run(); speed(title), 290)); l.add_child(Ui.text("small", "Nothing is saved. The results open afterwards and are kept in a file.", true))
		"Sound": _sl(l, "Everything", "master", 0, 1); _sl(l, "Music", "music", 0, 1); _sl(l, "Effects", "sfx", 0, 1); _sl(l, "Voices", "voice", 0, 1)
		"Play": _tog(l, "Hold to crouch", "crouch_hold"); _tog(l, "Guard is a toggle", "block_toggle"); _sl(l, "Combat help (softer hits, slower enemies)", "assist", 0, 1);
		"Camera": _sl(l, "Distance (also the mouse wheel)", "cam_dist", .7, 1.6); _sl(l, "Field of view", "fov", 50, 80, 1); _opt(l, "Shoulder", "cam_side", {"Over the right" = 1, "Over the left" = -1}); _sl(l, "Mouse speed", "sens", .2, 3); _sl(l, "Stick speed", "pad_sens", .2, 3); _tog(l, "Invert vertical look", "invert_y"); _tog(l, "Swing back behind you when you walk", "recentre"); _tog(l, "Thin out what stands in the way", "clear_view"); _sl(l, "Camera shake", "shake", 0, 1)
		"Reading": _sl(l, "Text size", "text", .85, 1.35); _sl(l, "Everything on screen", "ui", .85, 1.3); _sl(l, "Subtitle size", "sub", .85, 1.5); _tog(l, "Reduced motion", "still"); _sl(l, "Flashes and flicker", "flash", 0, 1); _tog(l, "Subtitles", "captions")
		"Overlay": _sl(l, "Overlay size", "hud_scale", .8, 1.4); _opt(l, "When nothing is wrong", "hud_calm", {"Hide it" = 0, "Fade it" = 1, "Leave it up" = 2}); _tog(l, "Health, breath and what powers you", "hud_body"); _tog(l, "Abilities and what you hold", "hud_hands"); _tog(l, "Dot in the middle when there is something to use", "hud_dot"); _opt(l, "Objective", "hud_goal", {"Shows, then fades" = 0, "Stays" = 1, "Never" = 2}); _tog(l, "News feed", "hud_news"); _tog(l, "Arrows for enemies out of view", "hud_threat"); _tog(l, "Light and noise when crouching", "hud_sense")
		"Controls":
			for a: String in Cfg.ACTIONS: var r := Ui.hb(8); l.add_child(r); r.add_child(Ui.grow(Ui.label(Cfg.ACTIONS[a], 18))); var b := Ui.button(Cfg.label(a), Callable(self, "_noop"), 180); b.pressed.connect(func() -> void: capture = a; cap_btn = b; b.text = "Press a key"); r.add_child(b); var pads := Ui.label(_pad(a), 17, Ui.ASH); pads.custom_minimum_size.x = 170; r.add_child(pads)
			l.add_child(Ui.button("Restore the defaults", func() -> void: Cfg.binds = Cfg.DEF.duplicate(true); Cfg.apply(); Cfg.save(); settings(_sback)))
	show_(v.get_meta("c"), "settings", on_back)
## what the speed test found
func speed(on_back: Callable) -> void:
	var v := _page("Speed test", on_back, "FORM 60", 1040); var l := Ui.vb(4); v.add_child(Ui.scroll(l)); var x := FileAccess.get_file_as_string(Meter.FILE).replace("\r", ""); for q: String in x.split("\n"): l.add_child(Ui.text("sub" if q != "" and not q.begins_with(" ") and l.get_child_count() > 5 else "body", q.strip_edges(), true))
	var h := Ui.hb(10); v.add_child(h); h.add_child(Ui.button("Open the folder it is in", func() -> void: OS.shell_open(ProjectSettings.globalize_path("user://")), 220)); h.add_child(Ui.button("Copy it", func() -> void: DisplayServer.clipboard_set(x); Game.tell("Copied", "system"), 120)); show_(v.get_meta("c"), "speed", on_back)
func _pad(a: String) -> String:
	for q: Variant in Cfg.binds[a].slice(1): return {b0 = "A / Cross", b1 = "B / Circle", b2 = "X / Square", b3 = "Y / Triangle", b4 = "Back", b6 = "Start", b7 = "Left stick in", b8 = "Right stick in", b9 = "Left bumper", b10 = "Right bumper", b11 = "D-pad up", b12 = "D-pad down", b13 = "D-pad left", b14 = "D-pad right", a4 = "Left trigger", a5 = "Right trigger"}.get(q, str(q))
	return ""
func _capture(e: InputEvent) -> void:
	var code: Variant = null; if e is InputEventKey and e.pressed: code = e.physical_keycode
	elif e is InputEventMouseButton and e.pressed: code = "m%d" % e.button_index
	if code == null: return
	get_viewport().set_input_as_handled(); if not (code is int and code == KEY_ESCAPE and capture != "pause"): Cfg.rebind(capture, code)
	capture = ""; settings(_sback)
const SETHELP := {world_height = "How sharp the world is drawn. Fewer lines run faster; menus and text stay sharp either way.", fullscreen = "Use the whole screen.", brightness = "Lifts dark places. The game means some of them to stay dark.", dither = "The fine speckle in shadows, like an old television.", jitter = "The slight wobble in shapes from the machines this is modelled on.", moving_fx = "Turn off to stop static and smoke moving on clothes, for comfort or speed.", fov = "How wide you see. Wider can feel less closed in.", cam_dist = "How far behind you the camera stands.", meter = "A small panel with frame time, drawing cost and memory.",
	master = "Everything at once.", music = "The score and the radio.", sfx = "Footsteps, doors, blows. Quiet sounds tell you where people are.", captions = "Shows the words people say while you are walking about.", sub = "Size of spoken lines and subtitles only.", sens = "How far the view turns with the mouse.", pad_sens = "How far the view turns with the right stick.", invert_y = "Push up to look down.", crouch_hold = "On: crouched only while the key is down. Off: press once to crouch, again to stand.", block_toggle = "On: press once to raise your guard, again to lower it.", assist = "Blows hurt you less and enemies swing slower. Nothing is locked by using it.", shake = "Camera shake when something hits.", flash = "Flicker, neon and hurt flashes. Turn down if flashing lights bother you.",
	text = "Size of all writing in menus and on the overlay.", hud_scale = "Size of the overlay while you play.", ui = "Makes every menu and the overlay larger or smaller together. The world is not affected.", still = "Menus, words and prompts arrive at once instead of sliding. The camera stops swaying.", hud_body = "The card at the lower left.", hud_hands = "The slots at the lower right.", hud_dot = "A small mark in the centre when something in front of you can be used.", glow = "How brightly Pure Light, neon and lantern cloth shine. Shapes stay readable at any setting.", cam_side = "Which side the camera starts on. %s swaps it while you play." , recentre = "The camera drifts back behind you while you walk and are not moving it.", clear_view = "People, hats and walls between you and the camera thin out so you can see.", voice = "How loud people talk.", hud_calm = "What the overlay does after a quiet spell. Anything that matters brings it straight back.", hud_goal = "Whether the note about what to do next stays on screen.", hud_news = "Small lines at the top right: things found, saves, who saw you.", hud_threat = "Red marks at the edge of view when somebody behind you attacks.", hud_sense = "Shows how lit and how loud you are while crouched."}
func _sl(l: Control, n: String, k: String, lo: float, hi: float, st := .05) -> void: l.add_child(Ui.help(Ui.slider(n, lo, hi, Cfg.v[k], func(x: float) -> void: Cfg.set_v(k, x); main.settings_changed(), st, 430), SETHELP.get(k, "")))
func _tog(l: Control, n: String, k: String) -> void: var h := Ui.hb(6); l.add_child(Ui.help(h, SETHELP.get(k, ""))); var q := Ui.label(n, 18); q.custom_minimum_size.x = 430 * Cfg.v.text; h.add_child(q); var c := CheckButton.new(); c.tooltip_text = n; c.text = "On" if Cfg.v[k] else "Off"; c.button_pressed = Cfg.v[k]; c.custom_minimum_size.x = 110; c.toggled.connect(func(x: bool) -> void: Cfg.set_v(k, x); c.text = "On" if x else "Off"; Sfx.play("ui_ok")); h.add_child(c)
func _opt(l: Control, n: String, k: String, D: Dictionary) -> void:
	var h := Ui.hb(6); l.add_child(Ui.help(h, (SETHELP.get(k, "") as String).replace("%s", Cfg.label("shoulder")))); var q := Ui.label(n, 18); q.custom_minimum_size.x = 430 * Cfg.v.text; h.add_child(q); var o := OptionButton.new()
	for t: String in D: o.add_item(t); if D[t] == Cfg.v[k]: o.selected = o.item_count - 1
	o.item_selected.connect(func(i: int) -> void: Cfg.set_v(k, D.values()[i]); main.settings_changed()); h.add_child(Ui.grow(o))
## Death. The motel sign finds its letters one at a time.
class Vacant extends Control:
	var t := 0.0; var side_col: Control; var pic: Texture2D = load("res://assets/tex/ui_vacant.webp"); const L := "VACANT"; const AT := [.9, .35, 1.5, .6, 1.25, 1.9]; var lit := {}
	func _init() -> void: Ui.full(self); mouse_filter = MOUSE_FILTER_STOP
	func _process(d: float) -> void:
		t += d; if side_col: side_col.modulate.a = clampf((t - 2.1) * 2, 0, 1)
		for i in 6: if t > AT[i] and not lit.has(i): lit[i] = 1; Sfx.play("neon_tick", null, -6, .9 + i * .05)
		queue_redraw()
	func _draw() -> void:
		var k := maxf(size.x / 960.0, size.y / 540.0); var o := Vector2(0, (size.y - 540 * k) / 2); draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK); var a := clampf(t * 1.6, 0, 1); draw_texture_rect(pic, Rect2(o, Vector2(960, 540) * k), false, Color(1, 1, 1, a))
		draw_set_transform_matrix(Transform2D(Vector2(.965, .262) * k, Vector2(-.075, .997) * k, o + Vector2(106, 214) * k)); var x := 0.0; for i in 6:
			var on := 0.0; if t > AT[i]: var q: float = t - AT[i]; on = 1.0 if q > .5 else (1.0 if fmod(q * (9 + i), 1.0) > .45 else .15); if i == 3 and q > .5: on = .35 if sin(t * 2.3) * sin(t * 17.0) > .45 * (2 - Cfg.v.flash) else 1.0
			var c := Ui.STAMP; for w: Array in [[26, .05], [16, .1], [8, .22]]: draw_string_outline(Ui.caps, Vector2(x, 0), L[i], 0, -1, 122, w[0], Color(c, w[1] * on * a))
			draw_string(Ui.caps, Vector2(x, 0), L[i], 0, -1, 122, Color("#3a2326", a).lerp(Color("#ff8f70"), on)); x += Ui.caps.get_string_size(L[i], 0, -1, 122).x + 9
		draw_set_transform_matrix(Transform2D())
class Rain extends Control:
	var on := false; var a := 0.0; var t := 0.0
	func _init() -> void: Ui.full(self); mouse_filter = MOUSE_FILTER_IGNORE
	func _process(d: float) -> void: var p = Game.player as Player; var w := 1.0 if on and p and p.zone == "out" else 0.0; a = move_toward(a, w, d * 3); t += d; visible = a > .01; if visible: queue_redraw()
	func _draw() -> void: for i in 90: var h := fposmod(sin(i * 91.7) * 4375.5, 1.0); var g := fposmod(sin(i * 37.1) * 9137.3, 1.0); var z := .5 + g; var y := fposmod(t * 900 * z + h * 700, size.y + 60) - 40; var x := fposmod(g * 3000 - t * 40, size.x); draw_line(Vector2(x, y), Vector2(x - 3 * z, y + 26 * z), Color(.6, .7, .95, .16 * a * z), 1.0 + z * .4)
## Survey sheet, centred on the player.
class MapView extends Control:
	var level: Level; var story: Story
	func _draw() -> void:
		var B := Plan.BOUNDS.grow(-4); var k := minf(size.x / B.size.x, size.y / B.size.y); var o := (size - B.size * k) / 2; var P := func(x: float, z: float) -> Vector2: return o + (Vector2(x, z) - B.position) * k
		draw_rect(Rect2(Vector2.ZERO, size), Color("#d8caa6")); draw_rect(Rect2(6, 6, size.x - 12, size.y - 12), Color(Ui.TYPE, .55), false, 1.5); for i in range(1, 17): draw_line(Vector2(i * size.x / 17, 6), Vector2(i * size.x / 17, size.y - 6), Color("#3f5b4f", .16))
		for i in range(1, 8): draw_line(Vector2(6, i * size.y / 8), Vector2(size.x - 6, i * size.y / 8), Color("#3f5b4f", .16))
		var line := func(id: String) -> PackedVector2Array: return PackedVector2Array(Array(Plan.line(id)).map(func(v: Vector2) -> Vector2: return P.call(v.x, v.y)))
		for id: String in Plan.PATHS: draw_polyline(line.call(id), Color(Ui.TYPE, .4), 1)
		for id: String in Plan.ROADS: draw_polyline(line.call(id), Color("#6b5c44"), float(Plan.ROADS[id].h) * 2 * k + 5); if Plan.ROADS[id].has("bulb"): draw_circle(P.call(Plan.line(id)[-1].x, Plan.line(id)[-1].y), float(Plan.ROADS[id].bulb) * k + 2, Color("#6b5c44"))
		for id: String in Plan.ROADS: draw_polyline(line.call(id), Color("#f0e6cb"), float(Plan.ROADS[id].h) * 2 * k + 2); if Plan.ROADS[id].has("bulb"): draw_circle(P.call(Plan.line(id)[-1].x, Plan.line(id)[-1].y), float(Plan.ROADS[id].bulb) * k, Color("#f0e6cb"))
		for id: String in Plan.ROADS: if id != "back": draw_polyline(line.call(id), Color(Ui.TYPE, .25), 1)
		for f: Array in level.FOOT:
			var q := PackedVector2Array(); for c: Vector3 in [Vector3(f[0], 0, f[2]), Vector3(f[1], 0, f[2]), Vector3(f[1], 0, f[3]), Vector3(f[0], 0, f[3])]: var w := (f[4] as Transform3D) * c; q.append(P.call(w.x, w.z))
			if f[1] - f[0] < 1: continue
			draw_colored_polygon(q, Color("#a98f6a")); q.append(q[0]); draw_polyline(q, Color(Ui.TYPE, .8), 1)
		var off := Jobs.away((Game.player as Player).zone)
		put.clear(); put.append(Rect2(P.call((Game.player as Player).global_position.x, (Game.player as Player).global_position.z) - Vector2(21, 21), Vector2(42, 42))) # who you are looking for is named first, then places, then roads; a name with no room is left off
		var p = Game.player as Player; var c: Vector2 = P.call(p.global_position.x, p.global_position.z); var f := Vector2(-sin(p.facing), -cos(p.facing)); if off: _lab(Vector2(size.x / 2, size.y - 14), "You are not on this map just now", Color("#7a2018"), 19)
		else: draw_circle(c, 19, Color("#f7eed6")); draw_arc(c, 19, 0, TAU, 28, Ui.TYPE, 2, true); draw_colored_polygon([c + f * 16, c + f.orthogonal() * 9 - f * 9, c - f.orthogonal() * 9 - f * 9], Ui.STAMP)
		for t: Array in (story.targets() if not off else []): var q: Vector2 = P.call(t[0].x, t[0].z); draw_circle(q, 11, Ui.TYPE); draw_circle(q, 8, Ui.SODIUM); draw_circle(q, 3, Ui.TYPE); _lab(q + Vector2(0, 26), t[1], Color("#7a2018"), 19)
		_lab(P.call(96, 1), "Jubilee Lanes", Ui.TYPE, 17)
		for n: Array in [["o", "Address Office"], ["a", "Mint nine"], ["b", "Violet"], ["c", "Orange"], ["f", "Finch"], ["h", "Harker"], ["r", "Reyes"], ["k", "Sycamore Court"], ["e", "Ellery"], ["first", "Burned nine"], ["diner", "Diner"], ["mart", "Sav-Mor"], ["suds", "Suds"], ["tv", "Channel Nine"], ["hall", "Union Hall"], ["mill", "The mill"]]: var v := Plan.house(n[0]) * Vector3(0, 0, -float(Plan.LOTS[n[0]].d) / 2); _lab(P.call(v.x, v.z) + Vector2(0, 5), n[1], Ui.TYPE, 16)
		for n: String in ["alder", "birch", "orchard", "mill", "jubilee", "channel", "commons", "quarry", "pin", "court"]: var a := Plan.line(n); var v: Vector2 = a[a.size() / 2 if n not in ["alder", "orchard"] else a.size() / 3]; _lab(P.call(v.x, v.y) + Vector2(0, 4), Plan.ROADS[n].n, Color("#2f5346"), 16)
	var put: Array[Rect2] = []
	func _lab(at: Vector2, s: String, c: Color, z: int) -> void:
		z = Ui.fs(z); var w := Ui.bold.get_string_size(s, 0, -1, z).x; var h := z * .95
		for dy: float in [0.0, -.75, .75, -1.5, 1.5, -2.2, 2.2]:
			var o := Vector2(clampf(at.x - w / 2, 4, size.x - w - 4), at.y + dy * h); var r := Rect2(o.x - 3, o.y - h * .85, w + 6, h)
			if put.any(func(q: Rect2) -> bool: return q.intersects(r)): continue
			put.append(r); draw_string_outline(Ui.bold, o, s, 0, -1, z, 6, Color("#efe5c9")); draw_string(Ui.bold, o, s, 0, -1, z, c); return
