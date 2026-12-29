class_name Shell
extends CanvasLayer
## Every screen that is not the world: title, files, booth, dialogue, folder, settings, cards, death. One at a time.
signal _next
signal _picked(i: int)
var main: Node; var hud := Hud.new(); var root := Control.new(); var screen: Control = null; var where := ""; var dlg: PanelContainer; var dl_who := Ui.head("", 26); var dl_txt := Ui.label("", 18, Ui.INK, null, true); var dl_opts := Ui.vb(4); var dl_more := Ui.label("", 15, Ui.TOBACCO, Ui.mono); var typing := 0.0; var full := 0; var waiting := false; var hint_p: PanelContainer; var hint_l := Ui.label("", 16, Ui.INK, null, true); var hint_t := 0.0; var auto := false; var picks: Array = []; var tab := "contract"; var rain_p: Rain; var speaker: NPC; var back := Callable(); var capture := ""; var cap_btn: Button; var fade := ColorRect.new(); var _prev := ""
func _init() -> void: layer = 10; process_mode = Node.PROCESS_MODE_ALWAYS
func _ready() -> void:
	Game.ui = self; root.theme = Ui.theme(); add_child(Ui.full(root)); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; rain_p = Rain.new(); root.add_child(rain_p); root.add_child(hud); hud.muted = true; hud.shell = self
	dlg = Ui.panel("bone", 14); root.add_child(dlg); dlg.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); dlg.grow_horizontal = Control.GROW_DIRECTION_BOTH; dlg.grow_vertical = Control.GROW_DIRECTION_BEGIN; dlg.custom_minimum_size = Vector2(620, 96); dlg.offset_bottom = -26; var v := Ui.vb(4); dlg.add_child(v); v.add_child(dl_who); dl_txt.custom_minimum_size.y = 46; v.add_child(dl_txt); v.add_child(dl_opts); dl_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; v.add_child(dl_more); dlg.visible = false
	hint_p = Ui.panel("mint", 12); root.add_child(hint_p); hint_p.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT); hint_p.position = Vector2(24, 112); hint_p.custom_minimum_size = Vector2(326, 0); hint_p.add_child(hint_l); hint_p.visible = false; hint_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.color = Color.BLACK; fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(Ui.full(fade)); fade.modulate.a = 0; Cfg.changed.connect(func() -> void: if Ui.th: Ui.th.default_font_size = Ui.fs(15))
func playing() -> bool: return screen == null
func _process(d: float) -> void:
	hint_t -= d if screen == null else 0.0; hint_p.visible = hint_t > 0 and screen == null and not dlg.visible
	if typing < full: typing += d * 62; dl_txt.visible_characters = int(typing)
	dl_more.visible = waiting and typing >= full; if speaker and is_instance_valid(speaker): speaker.model.talking = 1.0 if typing < full and dlg.visible else 0.0
	if auto and waiting: typing = full; _next.emit.call_deferred()
func _input(e: InputEvent) -> void:
	if capture != "": _capture(e); return
	if e.is_echo() or not e.is_pressed(): return
	if waiting and dlg.visible and screen == null and (e.is_action("interact") or e.is_action("light") or e.is_action("ui_accept") or e.is_action("jump")):
		get_viewport().set_input_as_handled(); if typing < full: typing = full; dl_txt.visible_characters = -1
		else: _next.emit()
		return
	if e.is_action("pause") or (screen and (e.is_action("ui_cancel") or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_B))):
		if screen != null: _back(); get_viewport().set_input_as_handled()
		elif not dlg.visible and main.running: folder("contract"); get_viewport().set_input_as_handled()
	elif e.is_action("journal") and not (e is InputEventMouseButton):
		if where == "folder" and not root.get_viewport().gui_get_focus_owner() is LineEdit: close(); get_viewport().set_input_as_handled()
		elif screen == null and not dlg.visible and main.running: folder("journal"); get_viewport().set_input_as_handled()
	elif where == "folder" and e is InputEventJoypadButton and e.button_index in [9, 10]: var K := TABS.keys(); folder(K[posmod(K.find(tab) + (1 if e.button_index == 10 else -1), K.size())]); get_viewport().set_input_as_handled()
func _back() -> void: if back.is_valid(): Sfx.play("ui_back"); back.call()
func show_(c: Control, name_: String, on_back := Callable()) -> void:
	if screen: root.remove_child(screen); screen.queue_free()
	screen = c; where = name_; back = on_back; root.add_child(Ui.full(c)); root.move_child(fade, -1); hud.visible = false; get_tree().paused = main.running; main.mouse(false); if not c is Creator: Ui.first_focus.call_deferred(c)
func close() -> void:
	if screen: root.remove_child(screen); screen.queue_free()
	screen = null; where = ""; back = Callable(); hud.visible = true; get_tree().paused = false; main.mouse(not dlg.visible)
# ---- dialogue
func say(who: String, text: String, n: NPC = null) -> void:
	speaker = n; dlg.visible = true; Ui.clear(dl_opts); dl_who.text = who; dl_who.visible = who != ""; dl_txt.text = text; dl_txt.visible_characters = 0; typing = 0; full = text.length(); waiting = true; dl_more.text = Cfg.label("interact") + "  go on"; main.mouse(true)
	if who == "Receiver": Sfx.voice_as("radio", .9, text)
	elif who in ["Kit", "You, on tape"]: Sfx.voice_as(Game.s.recipe.get("persona", {}).get("voice", "low"), Game.s.recipe.get("persona", {}).get("pitch", 1.0), text)
	elif who != "": Sfx.voice(n.id if n else who, text, n.chest() if n else null)
	await _next; waiting = false; Sfx.play("ui_ok", null, -8)
func choose(who: String, line: String, o: Array, n: NPC = null) -> int:
	speaker = n; dlg.visible = true; dl_who.text = who; dl_who.visible = who != ""; dl_txt.text = line; full = line.length(); typing = full; dl_txt.visible_characters = -1; waiting = false; Ui.clear(dl_opts); main.mouse(false)
	for i in o.size(): var b := Ui.button(o[i], func() -> void: _picked.emit(i)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; dl_opts.add_child(b); if i == 0: b.grab_focus.call_deferred()
	if auto: _auto_pick(o.size())
	var r: int = await _picked; Ui.clear(dl_opts); main.mouse(true); return r
func _auto_pick(n: int) -> void: await get_tree().process_frame; await get_tree().process_frame; _picked.emit(clampi(picks.pop_front() if picks.size() else 0, 0, n - 1))
func end_talk() -> void: dlg.visible = false; waiting = false; dlg.reset_size(); if speaker and is_instance_valid(speaker): speaker.model.talking = 0
func hint(t: String) -> void: hint_l.text = t; hint_t = 9.0 + t.length() * .03; hint_p.reset_size()
func saved(ok: bool) -> void: Game.toast.emit("Filed. File %d saved" % Game.slot if ok else ("Rehearsals are not kept" if Game.rehearsal else "Could not save"), "")
func rain(on: bool) -> void: rain_p.on = on
func fade_to(a: float, t := .5) -> void: var w := create_tween(); w.tween_property(fade, "modulate:a", a, t); await w.finished
# ---- cards
func card(title: String, lines: Array, button := "Go on", kind := "bone") -> void:
	var c := _dim(.72); var p := Ui.panel(kind, 26); c.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER); p.grow_horizontal = Control.GROW_DIRECTION_BOTH; p.grow_vertical = Control.GROW_DIRECTION_BOTH; p.custom_minimum_size.x = 520; var v := Ui.vb(9); p.add_child(v); v.add_child(Ui.head(title, 40))
	for l: String in lines: v.add_child(Ui.label(l, 17, Ui.INK, null, true))
	var got: Array = [false]; v.add_child(Ui.button(button, func() -> void: got[0] = true)); show_(c, "card", func() -> void: got[0] = true)
	while not got[0]: await get_tree().process_frame; if auto: await get_tree().create_timer(.05, true).timeout; got[0] = true
	close()
func _dim(a := .6) -> Control: var c := Control.new(); var b := ColorRect.new(); b.color = Color(.05, .04, .07, a); c.add_child(Ui.full(b)); return c
func contract() -> void: await card("Contract 01: Jubilee Lanes", ["Address: the end of Alder Street. Tenant: does not answer the bell. The tenant is the bell.", "Fight her. Join the league and play it out. Or find what she is waiting for and send it home.", "The front is locked. The locker room window is loose, and there is a service door in the alley. What the street sees you do, it will repeat."], "Take the contract")
func night_card() -> void: await card("The night of October 31", ["You told the Receiver %s." % {truth = "the truth", lie = "a kinder past", blame = "it was you"}.get(Game.s.flags.get("report2", "truth"), "the truth"), "Somewhere between the phone box and your bed it stops raining."], "Morning")
func report_card() -> void:
	var L: Array = ["Known as: " + Game.s.legend, "How it ended: " + {fight = "The Bell was broken.", perform = "The league was played out.", returned = "The nine-forty came back."}.get(Game.s.ending, "")]; for w: Dictionary in (Game.s.witnesses as Array).slice(0, 4): L.append("%s saw %s (%s)." % [w.who, w.look, w.act])
	var fl: String = Game.s.flags.get("said", ""); L.append("Number nine belongs to %s now." % {vale = "Mrs Vale", lester = "Lester Song", kit = "you", nobody = "nobody"}.get(fl, "nobody")); await card("Address Office: closed file", L, "Sign it", "mint")
# ---- title, files, booth
func title() -> void:
	var c := Control.new(); var art := TextureRect.new(); art.texture = load("res://assets/tex/title.png"); art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; c.add_child(Ui.full(art)); var sh := ColorRect.new(); sh.color = Color(.04, .03, .06, .0); c.add_child(Ui.full(sh))
	var v := Ui.vb(7); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); v.grow_vertical = Control.GROW_DIRECTION_BEGIN; v.offset_left = 44; v.offset_bottom = -36; v.custom_minimum_size.x = 210; var latest := 0; var ld := ""
	for i in [1, 2, 3]: var q: Dictionary = Game.peek(i); if q.size() and str(q.get("date", "")) >= ld: latest = i; ld = str(q.get("date", ""))
	v.add_child(_outl("Carbon Hill, Ohio. October 1998.", 18)); if latest > 0: v.add_child(Ui.button("Continue file %d" % latest, func() -> void: main.load_game(latest)))
	v.add_child(Ui.button("New file", func() -> void: files(true))); if latest > 0: v.add_child(Ui.button("Open a file", func() -> void: files(false)))
	v.add_child(Ui.button("Settings", func() -> void: settings(title))); v.add_child(Ui.button("Credits", credits)); v.add_child(Ui.button("Quit", func() -> void: get_tree().quit())); show_(c, "title"); Sfx.loop("music_title"); Sfx.loop("amb_wind", "SFX", -14)
func _outl(t: String, z: int) -> Label: var l := Ui.label(t, z, Ui.PAPER, Ui.bold); l.add_theme_color_override("font_outline_color", Color("#1a1018")); l.add_theme_constant_override("outline_size", 8); return l
func _page(t: String, on_back: Callable, w := 640.0) -> VBoxContainer:
	var c := Control.new(); var bg := TextureRect.new(); bg.texture = load("res://assets/tex/ui_ink.png"); bg.stretch_mode = TextureRect.STRETCH_TILE; c.add_child(Ui.full(bg)); var p := Ui.panel("bone", 22); c.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_VCENTER_WIDE); p.anchor_left = .5; p.anchor_right = .5; p.offset_left = -w / 2; p.offset_right = w / 2; p.anchor_top = 0; p.anchor_bottom = 1; p.offset_top = 22; p.offset_bottom = -22; var v := Ui.vb(8); p.add_child(v); var h := Ui.hb(); v.add_child(h); var l := Ui.head(t, 38); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(l); h.add_child(Ui.button("Back", on_back)); c.set_meta("v", v); v.set_meta("c", c); return v
func files(fresh: bool) -> void:
	var v := _page("New file" if fresh else "Open a file", title); for i in [1, 2, 3]:
		var q: Dictionary = Game.peek(i); var h := Ui.hb(10); v.add_child(h); var t := "File %d: empty" % i; if q.size(): t = "File %d: %s\n%s, %d min, %s" % [i, q.recipe.get("name", "Kit") if q.recipe.get("name", "") != "" else "Kit", {office = "Address Office", call = "The dead phone", nine = "Three number nines", jubilee = "Jubilee Lanes", dawn = "Morning after", free = "Contract closed"}.get(q.stage, "Just started"), int(q.played / 60.0), q.date]
		var b := Ui.button(t, func() -> void: _pick_file(i, fresh, q.size() > 0)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y = 58; b.disabled = not fresh and q.is_empty(); h.add_child(b)
		if q.size(): h.add_child(Ui.button("Erase", func() -> void: confirm("Erase file %d? This cannot be undone." % i, func() -> void: Game.erase(i); files(fresh), func() -> void: files(fresh))))
	show_(v.get_meta("c"), "files", title)
func _pick_file(i: int, fresh: bool, used: bool) -> void:
	if not fresh: main.load_game(i)
	elif used: confirm("File %d is in use. Write over it?" % i, func() -> void: _new(i), func() -> void: files(true))
	else: _new(i)
func confirm(t: String, yes: Callable, no: Callable) -> void: var c := _dim(.85); var p := Ui.panel("bone", 24); c.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_CENTER); p.grow_horizontal = 2; p.grow_vertical = 2; p.custom_minimum_size.x = 380; var v := Ui.vb(10); p.add_child(v); v.add_child(Ui.label(t, 19, Ui.INK, Ui.bold, true)); v.add_child(Ui.button("No", no)); v.add_child(Ui.button("Yes", yes)); show_(c, "confirm", no)
func _new(i: int) -> void: Game.slot = i; Game.s = Game.fresh(); Game.played = 0; Game.s.recipe = Recipe.presets()["Low Star"]; creator(true)
func creator(first := false) -> void:
	var cr = Creator.new().open(Game.s.recipe, first); cr.done.connect(func(ok: bool) -> void: _fitted(cr, ok, first)); show_(cr, "creator", func() -> void: title() if first else _fitted(cr, false, false)); Sfx.loop("music_booth" if first else "music_dusk")
func _fitted(cr: Creator, ok: bool, first: bool) -> void:
	if ok: Game.s.recipe = Recipe.sanitize(cr.r)
	if first: main.new_game(); return
	main.player.apply_look(); close(); main.story.resume_music(); if ok: Game.save()
func credits() -> void:
	var v := _page("Credits", title); for t: String in ["STILL PEOPLE. Story, world and original character art by its author.", "Texture and reference images generated with Higgsfield, then packed by hand-written tools in this project.", "Meshes built in Blender with Python. All code, sound and music made for this game.", "Godot Engine, MIT licence. Copyright Juan Linietsky, Ariel Manzur and contributors.", "Jersey 10, Barlow Semi Condensed and VT323, SIL Open Font License."]: v.add_child(Ui.label(t, 17, Ui.INK, null, true))
	show_(v.get_meta("c"), "credits", title)
func death() -> void:
	var c := _dim(.55); var v := Ui.vb(10); c.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.grow_horizontal = 2; v.grow_vertical = 2; v.custom_minimum_size.x = 360; var l := Ui.head("Vacant", 80, Ui.PAPER); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); var q := Ui.label("The address remembers you." if not Game.rehearsal else "It was only a rehearsal.", 19, Ui.PAPER, null, true); q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(q)
	if Game.rehearsal: v.add_child(Ui.button("End the rehearsal", func() -> void: close(); main.story.end_rehearsal()))
	else: v.add_child(Ui.button("Move back in", func() -> void: main.load_game(Game.slot)))
	v.add_child(Ui.button("Title", func() -> void: main.to_title())); show_(c, "death")
# ---- the folder
const TABS := {contract = "Contract", map = "Map", journal = "Journal", things = "Things", skills = "Skills", street = "The street", system = "File"}
func folder(t: String) -> void:
	tab = t; var c := _dim(.62); var o := Ui.vb(0); c.add_child(o); Ui.full(o); o.offset_left = 44; o.offset_right = -44; o.offset_top = 24; o.offset_bottom = -24; var h := Ui.hb(3); o.add_child(h); for k: String in TABS: var b := Ui.button(TABS[k], func() -> void: folder(k), 0, true); b.button_pressed = k == t; b.custom_minimum_size = Vector2(100, 32); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(b); if k == t: c.set_meta("f", b)
	var p := Ui.panel("bone", 20); p.size_flags_vertical = Control.SIZE_EXPAND_FILL; o.add_child(p); var v := Ui.vb(8); p.add_child(v); call("_f_" + t, v); show_(c, "folder", close); c.get_meta("f").grab_focus.call_deferred()
func _f_contract(v: VBoxContainer) -> void:
	var st: String = Game.s.stage; v.add_child(Ui.head({office = "First evening", call = "First evening", nine = "Three number nines", jubilee = "Contract 01: Jubilee Lanes", dawn = "Morning after", free = "Closed file"}.get(st, "Contract"), 38)); v.add_child(Ui.label(main.story.obj(), 18, Ui.INK, Ui.bold, true)); var L: Array = []
	if st == "nine": for q: Array in [["chair", "The folding chair receipt, mint door"], ["postcard", "The postcards, violet door"], ["parcel", "The undeliverable parcel, orange door"]]: L.append([Game.has(q[0]), q[1]])
	elif st == "jubilee": L = [[Game.flag("j_done") and Game.s.ending == "fight", "Fight: break the bell."], [Game.flag("signed"), "Perform: wear a league coat, sign in with the scorekeeper, bowl beside your Replay."], [Game.count("transfers") >= 3, "Return: three bundles of bus transfers (%d found), the mechanical board, and the lights kept on." % Game.count("transfers")]]
	elif st in ["dawn", "free"]: L = [[true, "Contract 01 closed: " + {fight = "fought", perform = "performed", returned = "returned"}.get(Game.s.ending, "")]]
	for q: Array in L: var c := CheckBox.new(); c.text = q[1]; c.button_pressed = q[0]; c.disabled = true; c.focus_mode = Control.FOCUS_NONE; c.add_theme_color_override("font_disabled_color", Ui.INK); v.add_child(c)
	if Game.rehearsal: v.add_child(Ui.button("End the rehearsal", func() -> void: close(); main.story.end_rehearsal()))
func _f_map(v: VBoxContainer) -> void: var m := MapView.new(); m.level = main.level; m.story = main.story; m.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(m)
func _f_journal(v: VBoxContainer) -> void:
	v.add_child(Ui.head("Journal", 38)); var l := Ui.vb(10); v.add_child(Ui.scroll(l)); var J: Array = Game.s.journal.duplicate(); J.reverse(); if J.is_empty(): l.add_child(Ui.label("Nothing written down yet.", 17, Ui.DIM))
	for t: String in J: l.add_child(Ui.label(t, 17, Ui.INK, null, true))
func _f_things(v: VBoxContainer) -> void:
	v.add_child(Ui.head("Things", 38)); var h := Ui.hb(18); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var g := GridContainer.new(); g.columns = 6; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); h.add_child(Ui.scroll(g)); var side := Ui.vb(8); side.custom_minimum_size.x = 260; h.add_child(side); var n := Ui.head("", 28); var d := Ui.label("", 16, Ui.INK, null, true); var use := Ui.button("", Callable(self, "_noop")); use.visible = false; side.add_child(n); side.add_child(d); side.add_child(use); var cur: Array = [""]; use.pressed.connect(func() -> void: _use(cur[0]))
	for k: String in Game.ITEMS:
		if not Game.has(k): continue
		var b := Button.new(); b.custom_minimum_size = Vector2(66, 66); var ic := _item_icon(k); ic.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(Ui.full(ic)); g.add_child(b); if Game.count(k) > 1: var q := Ui.label(str(Game.count(k)), 16, Ui.INK, Ui.mono); q.position = Vector2(48, 44); b.add_child(q)
		var f := func() -> void: _inspect(k, n, d, use, cur)
		if Game.s.weapon == k or Game.s.equip == k: b.add_theme_stylebox_override("normal", Ui.flat(Color("#f6e6c0"), Ui.ORANGE, 3))
		b.focus_entered.connect(f); b.pressed.connect(f); if cur[0] == "": f.call()
func _noop() -> void: pass
func _inspect(k: String, n: Label, d: Label, use: Button, cur: Array) -> void: cur[0] = k; var it: Dictionary = Game.ITEMS[k]; n.text = it.n; d.text = it.d; use.visible = it.t in ["weapon", "disguise"] or k == "mints"; use.text = {weapon = "In hand" if Game.s.weapon == k else "Hold this", disguise = "Take it off" if Game.s.equip == k else "Wear it", tool = "Have one"}.get(it.t, ""); use.disabled = it.t == "weapon" and Game.s.weapon == k
func _item_icon(k: String) -> Control:
	if Lib.icon_names.has(k): return Ui.icon(k, 60)
	var i: String = {pin = "w_pin", shears = "w_shears", wrench = "w_wrench"}.get(k, ""); var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.texture = main.item_pics.get(i); return t
func _use(k: String) -> void:
	var it: Dictionary = Game.ITEMS[k]; var p: Player = main.player; if it.t == "weapon": p.set_weapon(k)
	elif it.t == "disguise": main.story.wear()
	elif k == "mints" and p.hp < p.max_hp and Game.take("mints"): p.hp = minf(p.hp + 45, p.max_hp); Sfx.play("mint")
	folder("things")
func _f_skills(v: VBoxContainer) -> void:
	v.add_child(Ui.head("Skills", 38)); v.add_child(Ui.label("Points to spend: %d. Points come from closing contracts and settling altered tenants." % Game.s.points, 17, Ui.INK, null, true)); for k: String in Game.SKILLS: var h := Ui.hb(12); v.add_child(h); var n := Ui.head(Game.SKILLS[k].n, 28); n.custom_minimum_size.x = 110; h.add_child(n); var r := Game.skill(k); var pip := Pips.new(); pip.n = r; h.add_child(pip); var d := Ui.label(Game.SKILLS[k].d, 16); d.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(d); var b := Ui.button("Learn", func() -> void: _learn(k), 80); b.disabled = Game.s.points < 1 or r >= 5; h.add_child(b)
func _learn(k: String) -> void: Game.s.points -= 1; Game.s.skills[k] = Game.skill(k) + 1; main.player.refresh(); Sfx.play("skill"); folder("skills")
func _f_street(v: VBoxContainer) -> void:
	v.add_child(Ui.head(Game.s.legend if Game.s.legend != "" else "What the street says", 38)); var h := Ui.hb(20); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var a := Ui.vb(7); a.custom_minimum_size.x = 300; h.add_child(a); for k: Array in [["fear", "Fear"], ["trust", "Trust"], ["office", "Address Office"]]: var b := RepBar.new(); b.label = k[1]; b.n = Game.s.rep[k[0]]; a.add_child(b)
	a.add_child(Ui.label("If somebody saw you now, they might say:", 15, Ui.TOBACCO, Ui.bold, true)); a.add_child(Ui.label(", ".join(Recipe.traits(Game.s.recipe).slice(0, 5)) + ".", 16, Ui.INK, null, true)); var l := Ui.vb(8); h.add_child(Ui.scroll(l)); l.add_child(Ui.label("Witnesses", 17, Ui.TOBACCO, Ui.bold)); if Game.s.witnesses.is_empty(): l.add_child(Ui.label("Nobody has seen you do anything.", 16, Ui.DIM))
	for w: Dictionary in Game.s.witnesses: l.add_child(Ui.label("%s remembers %s: %s." % [w.who, w.look, w.act], 16, Ui.INK, null, true))
func _f_system(v: VBoxContainer) -> void:
	v.add_child(Ui.head("File %d" % Game.slot, 38)); v.add_child(Ui.button("Back to the street", close, 260)); v.add_child(Ui.button("Save", func() -> void: saved(Game.save()); close(), 260)); v.add_child(Ui.button("Settings", func() -> void: settings(func() -> void: folder("system")), 260)); v.add_child(Ui.button("Quit to title", func() -> void: confirm("Leave? Anything since your last save is lost.", main.to_title, func() -> void: folder("system")), 260)); for b in v.get_children(): b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
# ---- settings
var _sback := Callable(); var _stab := "Picture"
func settings(on_back: Callable) -> void:
	_sback = on_back; var v := _page("Settings", on_back, 720); var h := Ui.hb(4); v.add_child(h); for t: String in ["Picture", "Sound", "Play", "Controls"]: var b := Ui.button(t, func() -> void: _stab = t; settings(_sback), 100, true); b.button_pressed = t == _stab; h.add_child(b)
	var l := Ui.vb(8); v.add_child(Ui.scroll(l)); match _stab:
		"Picture": _opt(l, "World detail", "world_height", {"240 lines" = 240, "270 lines" = 270, "360 lines" = 360, "540 lines" = 540}); _tog(l, "Full screen", "fullscreen"); _sl(l, "Brightness", "brightness", .7, 1.5); _sl(l, "Dither", "dither", 0, 1); _sl(l, "Vertex wobble", "jitter", 0, 1); _sl(l, "Field of view", "fov", 50, 80, 1); _sl(l, "Text size", "text", .85, 1.35); l.add_child(Ui.label("Text size applies fully the next time a screen opens.", 14, Ui.DIM))
		"Sound": _sl(l, "Everything", "master", 0, 1); _sl(l, "Music", "music", 0, 1); _sl(l, "Effects", "sfx", 0, 1); _tog(l, "Captions", "captions")
		"Play": _sl(l, "Mouse speed", "sens", .2, 3); _sl(l, "Stick speed", "pad_sens", .2, 3); _tog(l, "Invert vertical look", "invert_y"); _tog(l, "Hold to crouch", "crouch_hold"); _tog(l, "Guard is a toggle", "block_toggle"); _sl(l, "Combat help (softer hits, slower enemies)", "assist", 0, 1); _sl(l, "Camera shake", "shake", 0, 1); _sl(l, "Flashes", "flash", 0, 1)
		"Controls":
			for a: String in Cfg.ACTIONS: var r := Ui.hb(8); l.add_child(r); var n := Ui.label(Cfg.ACTIONS[a], 16); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(n); var b := Ui.button(Cfg.label(a), Callable(self, "_noop"), 130); b.pressed.connect(func() -> void: capture = a; cap_btn = b; b.text = "Press a key"); r.add_child(b); var pads := Ui.label(_pad(a), 15, Ui.TOBACCO); pads.custom_minimum_size.x = 120; r.add_child(pads)
			l.add_child(Ui.button("Restore the defaults", func() -> void: Cfg.binds = Cfg.DEF.duplicate(true); Cfg.apply(); Cfg.save(); settings(_sback)))
	show_(v.get_meta("c"), "settings", on_back)
func _pad(a: String) -> String:
	for q: Variant in Cfg.binds[a].slice(1): return {b0 = "A / Cross", b1 = "B / Circle", b2 = "X / Square", b3 = "Y / Triangle", b4 = "Back", b6 = "Start", b7 = "Left stick in", b8 = "Right stick in", b9 = "Left bumper", b10 = "Right bumper", b11 = "D-pad up", b12 = "D-pad down", b13 = "D-pad left", b14 = "D-pad right", a4 = "Left trigger", a5 = "Right trigger"}.get(q, str(q))
	return ""
func _capture(e: InputEvent) -> void:
	var code: Variant = null; if e is InputEventKey and e.pressed: code = e.physical_keycode
	elif e is InputEventMouseButton and e.pressed: code = "m%d" % e.button_index
	if code == null: return
	get_viewport().set_input_as_handled(); if not (code is int and code == KEY_ESCAPE and capture != "pause"): Cfg.rebind(capture, code)
	capture = ""; settings(_sback)
func _sl(l: Control, n: String, k: String, lo: float, hi: float, st := .05) -> void: l.add_child(Ui.slider(n, lo, hi, Cfg.v[k], func(x: float) -> void: Cfg.set_v(k, x); main.settings_changed(), st, 290))
func _tog(l: Control, n: String, k: String) -> void: var c := CheckButton.new(); c.text = n; c.button_pressed = Cfg.v[k]; c.toggled.connect(func(x: bool) -> void: Cfg.set_v(k, x)); l.add_child(c)
func _opt(l: Control, n: String, k: String, D: Dictionary) -> void:
	var h := Ui.hb(6); l.add_child(h); var q := Ui.label(n, 14); q.custom_minimum_size.x = 290; h.add_child(q); var o := OptionButton.new()
	for t: String in D: o.add_item(t); if D[t] == Cfg.v[k]: o.selected = o.item_count - 1
	o.item_selected.connect(func(i: int) -> void: Cfg.set_v(k, D.values()[i]); main.settings_changed()); o.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(o)
class Pips extends Control:
	var n := 0
	func _init() -> void: custom_minimum_size = Vector2(120, 28)
	func _draw() -> void: for i in 5: draw_rect(Rect2(i * 22, 6, 17, 17), Ui.INK); draw_rect(Rect2(i * 22 + 2, 8, 13, 13), Ui.ORANGE if i < n else Ui.PAPER)
class RepBar extends Control:
	var n := 0; var label := ""
	func _init() -> void: custom_minimum_size = Vector2(280, 42)
	func _draw() -> void: draw_string(Ui.bold, Vector2(0, 14), label, 0, -1, Ui.fs(15), Ui.INK); for i in range(-5, 6): var x := (i + 5) * 24.0; var on := (n > 0 and i > 0 and i <= n) or (n < 0 and i < 0 and i >= n); draw_rect(Rect2(x, 20, 20, 13), Ui.INK); draw_rect(Rect2(x + 1.5, 21.5, 17, 10), (Ui.ORANGE if i < 0 else Color("#2f6f5c")) if on else (Ui.TOBACCO if i == 0 else Ui.PAPER))
class Rain extends Control:
	var on := false; var a := 0.0; var t := 0.0
	func _init() -> void: Ui.full(self); mouse_filter = MOUSE_FILTER_IGNORE
	func _process(d: float) -> void: var p = Game.player as Player; var w := 1.0 if on and p and p.zone == "out" else 0.0; a = move_toward(a, w, d * 3); t += d; visible = a > .01; if visible: queue_redraw()
	func _draw() -> void: for i in 90: var h := fposmod(sin(i * 91.7) * 4375.5, 1.0); var g := fposmod(sin(i * 37.1) * 9137.3, 1.0); var z := .5 + g; var y := fposmod(t * 900 * z + h * 700, size.y + 60) - 40; var x := fposmod(g * 3000 - t * 40, size.x); draw_line(Vector2(x, y), Vector2(x - 3 * z, y + 26 * z), Color(.6, .7, .95, .16 * a * z), 1.0 + z * .4)
class MapView extends Control:
	var level: Level; var story: Story
	func _draw() -> void:
		var x0 := -56.0; var x1 := 112.0; var k := minf(size.x / (x1 - x0), size.y / 50.0); var oy := size.y * .5; var P := func(x: float, z: float) -> Vector2: return Vector2((x - x0) * k, oy + z * k)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#d8cfae")); draw_rect(Rect2(P.call(x0, -3.6), Vector2(size.x, 7.2 * k)), Color("#b5aa8a"))
		for r: Array in level.rects: var q := Rect2(P.call(r[1], r[3]), Vector2(r[2] - r[1], r[4] - r[3]) * k); draw_rect(q, Color("#f4ecd2")); draw_rect(q, Ui.INK, false, 1.5)
		for n: Array in [["9", -19, -23.5, "Mint"], ["9", -2, -23.5, "Violet"], ["9", 19, -23.5, "Orange"], ["Address Office", -48, -21, ""], ["Jubilee Lanes", 86, -16.5, ""], ["Alder Street", 40, 0.8, ""]]: var s: String = n[0] + (" " + n[3] if n[3] != "" else ""); draw_string(Ui.bold, P.call(n[1] - 4, n[2]), s, 0, -1, 15, Ui.TOBACCO)
		var p = Game.player as Player; var c: Vector2 = P.call(p.global_position.x, p.global_position.z); var f := Vector2(-sin(p.facing), -cos(p.facing)); draw_colored_polygon([c + f * 11, c + f.orthogonal() * 6 - f * 6, c - f.orthogonal() * 6 - f * 6], Ui.ORANGE); for t: Array in story.targets(): var q: Vector2 = P.call(t[0].x, t[0].z); draw_circle(q, 6, Ui.INK); draw_circle(q, 4, Ui.MINT); draw_string(Ui.body, q + Vector2(9, 5), t[1], 0, -1, 14, Ui.INK)
