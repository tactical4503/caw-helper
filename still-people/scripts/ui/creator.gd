class_name Creator
extends Control
## The fitting booth. Simple and Advanced are two sets of controls over one Recipe, so nothing is lost by switching.
signal done(ok: bool)
const SIMPLE := {body = "Body", face = "Face", hair = "Hair", hats = "Hats", masks = "Masks", clothing = "Clothing", shoes = "Shoes", gloves = "Gloves", accessories = "Accessories", colors = "Colors", kind = "Class", past = "Background", personality = "Personality", voice = "Voice", movement = "Movement"}
const ADV := {a_body = "Proportions", a_face = "Face shape", a_skin = "Skin and eyes", a_hair = "Hair", a_paint = "Paint and marks", a_garment = "Garments", a_mask = "Mask workshop", a_gear = "Accessories", a_files = "Outfits and files"}
const SLOTN := {hair = "Hair", top = "Shirt", outer = "Outer layer", hood = "Hood", cape = "Cape", bottom = "Bottoms", badge = "Back badge", hat = "Hat", shoe_l = "Left shoe", shoe_r = "Right shoe", glove_l = "Left glove", glove_r = "Right glove", m_shell = "Shell", m_fore = "Forehead", m_brow_l = "Left brow", m_brow_r = "Right brow", m_socket_l = "Left socket", m_socket_r = "Right socket", m_lens_l = "Left lens", m_lens_r = "Right lens", m_nose = "Nose", m_cheek_l = "Left cheek", m_cheek_r = "Right cheek", m_mouth = "Mouth", m_jaw = "Jaw", m_chin = "Chin", m_ear_l = "Left ear", m_ear_r = "Right ear", m_horn_l = "Left horn", m_horn_r = "Right horn", m_side_l = "Left side", m_side_r = "Right side", m_back = "Back plate", m_hinge = "Hinges", m_strap = "Straps", m_cable = "Cable", m_decor = "Decoration"}
const GROUPV := {"Face" = "head", "Neck and chest" = "torso", "Arms" = "torso", "Fingers" = "ring_l", "Waist and legs" = "legs", "Back" = "back", "Emblems" = "torso"}
const DIMS := {top = ["fit", "sleeve", "len", "flare", "collar"], outer = ["fit", "sleeve", "len", "flare", "collar"], bottom = ["fit", "len", "flare"], shoe = ["sole", "shaft", "toe"], hair = ["len"]}
const DIMN := {fit = "Looseness", sleeve = "Sleeve length", len = "Length", flare = "Flare", collar = "Collar size", sole = "Sole height", shaft = "Shaft height", toe = "Toe length"}
static var MODES := {hair = ["hair"], hats = ["hat"], clothing = ["top", "outer", "bottom", "hood", "cape", "badge"], shoes = ["shoe_l"], gloves = ["glove_l"], accessories = Wear.S.keys()}
const BUILDS := Looks.BUILDS
var r := {}; var orig := {}; var mode := "simple"; var cat := "body"; var sub := {}; var undo_: Array = []; var redo_: Array = []; var last_key := ""; var last_t := 0.0; var stage := FitStage.new(); var tabs = Ui.vb(2); var opts = Ui.vb(6); var title = Ui.head("Body", 30); var pick: Picker; var target := "c1"; var mirror := true; var name_e := LineEdit.new(); var b_undo: Button; var b_redo: Button; var b_simple: Button; var b_adv: Button; var _dirty := false; var thumbs: Thumbs; var first := false; var msg = Ui.label("", 14, Ui.SODIUM); var sc: ScrollContainer; var _slots_tab := {}; var _msg_t := 0.0; var lockb: Button; var act_i := 0; var cmpb: Button
func open(rec: Dictionary, is_first: bool) -> Creator: r = Recipe.sanitize(rec); orig = r.duplicate(true); first = is_first; return self
func _ready() -> void:
	Ui.full(self); add_child(Ui.Sheet.new("FORM 7", "Fitting booth")); thumbs = Thumbs.new(); thumbs.px = Vector2i(92, 92); add_child(thumbs)
	var root = Ui.hb(10); add_child(Ui.full(root)); root.offset_left = 14; root.offset_right = -14; root.offset_top = 10; root.offset_bottom = -40
	var left = Ui.vb(6); left.custom_minimum_size.x = 138; root.add_child(left); left.add_child(Ui.head("Fitting booth", 21, Ui.BONE)); var mb = Ui.hb(4); left.add_child(mb); b_simple = Ui.button("Simple", func() -> void: _mode("simple"), 66, true); b_adv = Ui.button("Advanced", func() -> void: _mode("advanced"), 66, true); mb.add_child(b_simple); mb.add_child(b_adv); finder.placeholder_text = "Find anything"; finder.clear_button_enabled = true; finder.text_changed.connect(_find); left.add_child(finder); left.add_child(Ui.scroll(tabs))
	var mid = Ui.vb(6); mid.size_flags_horizontal = SIZE_EXPAND_FILL; mid.size_flags_stretch_ratio = 1.05; root.add_child(mid); var nr = Ui.hb(6); mid.add_child(nr); name_e.text = r.name; name_e.placeholder_text = "Name on the file"; name_e.max_length = 24; name_e.size_flags_horizontal = SIZE_EXPAND_FILL; name_e.text_changed.connect(func(t: String) -> void: r.name = t); nr.add_child(name_e); b_undo = Ui.button("Undo", undo); b_redo = Ui.button("Redo", redo); nr.add_child(b_undo); nr.add_child(b_redo)
	var fr = Ui.panel("ink", 4); fr.size_flags_vertical = SIZE_EXPAND_FILL; mid.add_child(fr); fr.add_child(stage); var br := HFlowContainer.new(); mid.add_child(br); br.add_theme_constant_override("h_separation", 6); br.add_child(_drop("Light", FitStage.LIGHTS.keys(), func(i: int) -> void: stage.set_light(FitStage.LIGHTS.keys()[i]))); br.add_child(_drop("Distance", FitStage.FAR.keys(), func(i: int) -> void: stage.set_far(FitStage.FAR.values()[i]))); br.add_child(_drop("Pose", FitStage.ACTS, func(i: int) -> void: stage.act = FitStage.ACTS[i]; stage._t = 0)); var sil = Ui.button("Outline", func() -> void: pass, 0, true); sil.tooltip_text = "Only your shape, as they will see it down a dark street"; sil.toggled.connect(func(x: bool) -> void: stage.outline(x)); br.add_child(sil); cmpb = Ui.button("Compare", func() -> void: pass, 0, true); cmpb.tooltip_text = "Stand beside what you have on now, then keep changing"; cmpb.toggled.connect(func(x: bool) -> void: stage.beside(r.duplicate(true) if x else {})); br.add_child(cmpb); br.add_child(Ui.button("What will they say?", func() -> void: _street(true))); Ui.chain.call_deferred(br); fxl = Ui.text("small", "", true, Ui.BONE); fxl.custom_minimum_size.y = 34 * Cfg.v.text; mid.add_child(fxl); _works.call_deferred()
	var right = Ui.panel("ink", 12); right.custom_minimum_size.x = 356; root.add_child(right); var rv = Ui.vb(6); right.add_child(rv); var hr = Ui.hb(6); rv.add_child(hr); title.size_flags_horizontal = SIZE_EXPAND_FILL; hr.add_child(title); lockb = Ui.button("Lock", _lock, 0, true); lockb.tooltip_text = "Locked categories are left alone by Shuffle"; hr.add_child(lockb); hr.add_child(Ui.button("Shuffle", func() -> void: shuffle(cat))); sc = Ui.scroll(opts); rv.add_child(sc); rv.add_child(msg)
	var wr = Ui.hb(6); rv.add_child(wr); var ar = Ui.hb(6); rv.add_child(ar); ar.add_child(Ui.button("Shuffle all", func() -> void: shuffle(""))); var ws = Ui.slider("Boldness", .1, 1, wild, func(x: float) -> void: wild = x, .05, 72.0, false); ws.tooltip_text = "How much a shuffle is allowed to change"; wr.add_child(Ui.grow(ws));  var sp := Control.new(); sp.size_flags_horizontal = SIZE_EXPAND_FILL; ar.add_child(sp); if not first: ar.add_child(Ui.button("Leave as I was", func() -> void: r = orig; done.emit(false)))
	var ok = Ui.button("Sign for it" if first else "Wear this", func() -> void: done.emit(true)); ok.name = "OK"; ar.add_child(ok); var row := ar.get_children().filter(func(c: Node) -> bool: return c is Button)
	for i in row.size(): # the far corner is the one place the d-pad could not find by itself
		if i > 0: row[i].focus_neighbor_left = row[i].get_path_to(row[i - 1])
		if i < row.size() - 1: row[i].focus_neighbor_right = row[i].get_path_to(row[i + 1])
	stage.set_light("Booth"); apply(); _mode("simple"); resized.connect(_shrink); _shrink()
func _shrink() -> void: await get_tree().process_frame; if is_inside_tree(): stage.stretch_shrink = maxi(1, roundi(stage.size.y * get_window().size.y / maxf(size.y, 1) / 360.0 * (size.y / maxf(get_window().size.y, 1))))
func _drop(t: String, items: Array, fn: Callable) -> OptionButton:
	var o := OptionButton.new(); o.tooltip_text = t; o.size_flags_horizontal = SIZE_EXPAND_FILL; o.item_selected.connect(fn); o.clip_text = true; o.custom_minimum_size.x = 104
	for i: String in items: o.add_item(i)
	return o
func _street(on: bool) -> void: say(("They will say: " + ", ".join(Recipe.traits(r).slice(0, 4)) + ".") if on else "")
func say(t: String) -> void: msg.text = t; msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; msg.visible = t != ""
# ---- edits
func push(key := "") -> void:
	var now := Time.get_ticks_msec() / 1000.0; if key != "" and key == last_key and now - last_t < 1.2: last_t = now; return
	last_key = key; last_t = now; undo_.append(r.duplicate(true)); if undo_.size() > 80: undo_.pop_front()
	redo_.clear(); _btns()
func _btns() -> void: b_undo.disabled = undo_.is_empty(); b_redo.disabled = redo_.is_empty()
func undo() -> void: if undo_.size(): redo_.append(r.duplicate(true)); r = undo_.pop_back(); last_key = ""; name_e.text = r.name; apply(); refresh(); _btns()
func redo() -> void: if redo_.size(): undo_.append(r.duplicate(true)); r = redo_.pop_back(); last_key = ""; name_e.text = r.name; apply(); refresh(); _btns()
func apply() -> void: _dirty = true
func _process(_d: float) -> void: if _dirty: _dirty = false; stage.m.set_recipe(r); _works()
## the clothes as rules: said under the figure, apart from how anything looks
var fxl: Label
func _works() -> void:
	if fxl: var W := Attire.words(r, r.get("persona", {}).get("kind", Kinds.id())); fxl.text = "Worn: " + Attire.how(r).to_lower() + ("" if W.is_empty() else ". " + ". ".join(PackedStringArray(W.map(func(q: Array) -> String: return q[0])))) + "."
func _unhandled_input(e: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if e is InputEventKey and e.pressed and e.ctrl_pressed: if e.keycode == KEY_Z: redo() if e.shift_pressed else undo(); accept_event()
	if e is InputEventKey and e.pressed and e.ctrl_pressed and e.keycode == KEY_Y: redo(); accept_event()
	if e is InputEventJoypadButton and e.pressed and e.button_index in [9, 10]: var K: Array = (SIMPLE if mode == "simple" else ADV).keys(); go(K[posmod(K.find(cat) + (1 if e.button_index == 10 else -1), K.size())]); accept_event()
func shuffle(only: String) -> void:
	push(); var map := {a_body = "body", a_face = "face", a_skin = "face", a_hair = "hair", a_paint = "face", a_garment = "clothing", a_mask = "masks", a_gear = "accessories", a_files = ""}; var g := RandomNumberGenerator.new(); g.randomize(); only = map.get(only, only)
	if only == "colors": _recolor(g)
	elif only == "kind": r.persona.kind = Book.ORDER[g.randi() % Book.ORDER.size()]
	elif only == "past": r.persona.bg = Past.D.keys()[g.randi() % Past.D.size()]
	else: r = _tame(r, _cut(Recipe.randomize(r, g, only), g) if only in ["", "clothing"] else Recipe.randomize(r, g, only), g)
	apply(); refresh(); Sfx.play("cloth")
## how much of a shuffle to keep. At full strength everything goes; lower down, most of you stays put
var wild := 1.0
## the shuffle takes garments apart as well, now and then
func _cut(q: Dictionary, g: RandomNumberGenerator) -> Dictionary:
	if q.locks.has("clothing"): return q
	for s: String in ["top", "outer", "bottom", "hood"]:
		var p: Dictionary = q.slots.get(s, {}); if p.get("id", "") == "" or g.randf() > .55 * wild: continue
		var K := Mix.keys_for(s, p.id); var A := Mix.adds(s, p.id).keys(); if K.is_empty(): continue
		var m := {}; for i in 1 + g.randi() % 3: var k: String = K[g.randi() % K.size()]; var C := Mix.choices(k).keys(); m[k] = C[g.randi() % C.size()]
		for w: Array in [["sl_l", "sl_r"], ["sh_l", "sh_r"], ["leg_l", "leg_r"]]: if g.randf() < .75: if m.has(w[0]): m[w[1]] = m[w[0]]
		p.mix = m; if A.size() and g.randf() < .4: p.add = [A[g.randi() % A.size()]]
	return Recipe.sanitize(q)
func _tame(a: Dictionary, b: Dictionary, g: RandomNumberGenerator) -> Dictionary:
	if wild >= .99: return b
	for k: String in ["body", "face"]:
		for x: String in b[k]:
			if b[k][x] is float or b[k][x] is int: b[k][x] = snappedf(lerpf(a[k].get(x, 0.0), b[k][x], wild * wild), .01)
			elif g.randf() > wild: b[k][x] = a[k].get(x, b[k][x])
	if g.randf() > wild: b.skin = a.skin
	var kept := {}
	for s: String in Recipe.WEAR_SLOTS + Recipe.MASK_SLOTS:
		var n := s.trim_suffix("_l").trim_suffix("_r") if not s.begins_with("m_") else "mask"; if not kept.has(n): kept[n] = g.randf() > wild
		if not kept[n]: continue
		if a.slots.has(s): b.slots[s] = a.slots[s].duplicate(true)
		else: b.slots.erase(s)
	return Recipe.sanitize(b)
func _recolor(g: RandomNumberGenerator) -> void: var h := g.randf(); for s: String in r.slots: if r.slots[s].get("id", "") != "" and not s.begins_with("m_lens"): r.slots[s].c1 = "#" + Color.from_hsv(fposmod(h + [0.0, .08, .5, .42][g.randi() % 4], 1), g.randf_range(.3, .75), g.randf_range(.3, .85)).to_html(false)
func _lock() -> void: 
	var L: Array = r.locks
	if L.has(cat): L.erase(cat)
	else: L.append(cat)
func _mode(m_: String) -> void:
	mode = m_; b_simple.button_pressed = m_ == "simple"; b_adv.button_pressed = m_ != "simple"; Ui.clear(tabs); _slots_tab = {}; var C: Dictionary = SIMPLE if m_ == "simple" else ADV
	for k: String in C: var b = Ui.button(C[k], func() -> void: go(k), 0, true); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size.y = 27; tabs.add_child(b); _slots_tab[k] = b
	var twin := {body = "a_body", face = "a_face", hair = "a_hair", hats = "a_gear", masks = "a_mask", clothing = "a_garment", shoes = "a_garment", gloves = "a_garment", accessories = "a_gear", colors = "a_skin", a_body = "body", a_face = "face", a_skin = "colors", a_hair = "hair", a_paint = "face", a_garment = "clothing", a_mask = "masks", a_gear = "accessories", a_files = "body"}; go(cat if C.has(cat) else twin.get(cat, C.keys()[0]))
var finder := LineEdit.new()
func _find(t: String) -> void:
	if t.strip_edges().length() < 2: if title.text == "Found": go(cat)
	if t.strip_edges().length() >= 2: Finder.show(self, t)
func go(k: String) -> void:
	if finder.text != "": finder.text = ""
	if k != "movement" and stage.act == "Walk": stage.act = "Stand"
	cat = k; for q: String in _slots_tab: _slots_tab[q].set_pressed_no_signal(q == k)
	title.text = (SIMPLE if mode == "simple" else ADV)[k]; stage.view = {body = "full", face = "head", hair = "head", hats = "head", masks = "head", clothing = "torso", shoes = "feet", gloves = "hands", a_face = "head", a_skin = "head", a_hair = "head", a_paint = "head", a_mask = "head", a_garment = "full"}.get(k, "full"); lockb.visible = mode == "simple" and k != "colors"; lockb.set_pressed_no_signal(r.locks.has(k)); sc.scroll_vertical = 0; say(""); refresh()
func refresh() -> void:
	var keep := sc.scroll_vertical; thumbs.clear(); Ui.clear(opts); pick = null; lockb.set_pressed_no_signal(r.locks.has(cat)); call("_t_" + cat); _btns(); await get_tree().process_frame; if is_inside_tree(): sc.scroll_vertical = keep
# ---- shared builders
func grid_(cols := 4) -> GridContainer: var g := GridContainer.new(); g.columns = cols; g.add_theme_constant_override("h_separation", 5); g.add_theme_constant_override("v_separation", 5); opts.add_child(g); return g
func tile(g: Container, label: String, rec: Dictionary, view: String, on: bool, fn: Callable, w := 72) -> void:
	var b := Button.new(); b.toggle_mode = true; b.button_pressed = on; b.custom_minimum_size = Vector2(w, w + 32); b.tooltip_text = label; Ui.help(b, label); var t := TextureRect.new(); t.mouse_filter = MOUSE_FILTER_IGNORE; t.position = Vector2(4, 3); t.size = Vector2(w - 8, w - 8); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; b.add_child(t); var l = Ui.label(label, 12); l.clip_text = true; l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.max_lines_visible = 2; l.add_theme_constant_override("line_spacing", -5); l.position = Vector2(2, w - 5); l.size = Vector2(w - 4, 36); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = MOUSE_FILTER_IGNORE; if on: l.add_theme_color_override("font_color", Ui.BONE)
	b.add_child(l); g.add_child(b); thumbs.want(t, rec, view); b.pressed.connect(func() -> void: Sfx.play("cloth"); fn.call())
func section(t: String) -> void: opts.add_child(Ui.label(t, 16, Ui.SODIUM, Ui.bold))
func pair(slot: String) -> Array:
	# both sides when mirroring
	if (slot.ends_with("_l") or slot.ends_with("_r")) and mirror: return [slot.left(-2) + "_l", slot.left(-2) + "_r"]
	return [slot]
func part(slot: String) -> Dictionary: return r.slots.get(slot, {})
func setp(slot: String, k: String, v: Variant, key := "") -> void:
	push(key); for s: String in pair(slot):
		if not r.slots.has(s): r.slots[s] = {id = ""}
		var x: Variant = v; if k == "pos" and s != slot: x = [-v[0], v[1], v[2]]
		if k == "rot" and s != slot: x = [v[0], -v[1], -v[2]]
		r.slots[s][k] = x.duplicate() if x is Array else x
	apply()
func choices(slot: String, view: String) -> void:
	if Recipe.options(slot).size() > 14: Bench.browse(self, slot, view); return
	var g := grid_(); var cur: String = part(slot).get("id", "")
	for id: String in Recipe.options(slot):
		var q := r.duplicate(true); for s: String in pair(slot): var p: Dictionary = q.slots.get(s, {}).duplicate(true); p.id = id; q.slots[s] = p
		if slot in ["hair", "hat"]: _bare(q)
		if slot == "badge": view = "back"
		tile(g, Recipe.pretty(id), q, view, cur == id, func() -> void: setp(slot, "id", id); refresh())
## everyday pieces with a name and a price tag's worth of taste; each is only a starting point
func rack(slot: String, view: String) -> void:
	var L: Array = Recipe.rack().get(slot.trim_suffix("_l").trim_suffix("_r"), []); if L.is_empty(): return
	section("Off the rack"); var g := grid_(); var cur := part(slot)
	for e: Array in L:
		var q := r.duplicate(true); for s: String in pair(slot): q.slots[s] = e[1].duplicate(true)
		if slot == "hat": _bare(q)
		var on: bool = cur.get("id", "") == e[1].id and cur.get("c1", "") == e[1].get("c1", "") and cur.get("mat", "") == e[1].get("mat", "")
		tile(g, e[0], q, view, on, func() -> void: _wear(slot, e[1]))
	pieces(slot, view); section("Every shape")
func _wear(slot: String, p: Dictionary) -> void:
	push(); for s: String in pair(slot): r.slots[s] = p.duplicate(true)
	apply(); refresh()
## single pieces you made and kept, by socket. Left and right share a drawer.
func pieces(slot: String, view: String) -> void:
	var key := slot.trim_suffix("_l").trim_suffix("_r"); if slot.begins_with("ring_"): key = "ring"
	var have = part(slot).get("id", "") != ""; var mine: Array = Game.s.pieces.filter(func(x: Dictionary) -> bool: return x.get("slot", "") == key)
	if mine.is_empty() and not have: return
	section("Your drawer"); if mine.size(): var g := grid_(); for x: Dictionary in mine:
		var q := r.duplicate(true); for s: String in pair(slot): q.slots[s] = (x.part as Dictionary).duplicate(true)
		if slot == "hat": _bare(q)
		q = Recipe.sanitize(q); tile(g, str(x.name), q, view, false, func() -> void: _wear(slot, q.slots.get(slot, {})))
	var row := HFlowContainer.new(); opts.add_child(row)
	if have: row.add_child(Ui.button("Keep this piece", func() -> void: _keep_piece(slot, key)))
	if mine.size(): row.add_child(Ui.button("Throw out the oldest", func() -> void: Game.s.pieces.erase(mine[0]); refresh()))
func _keep_piece(slot: String, key: String) -> void:
	Game.s.pieces.append({slot = key, name = Recipe.pretty(part(slot).id), part = part(slot).duplicate(true)}); if Game.s.pieces.size() > 60: Game.s.pieces.pop_front()
	refresh()
func _bare(q: Dictionary) -> void: if q.slots.has("m_shell"): q.slots.m_shell.id = ""; for s: String in Recipe.MASK_SLOTS: q.slots.erase(s)
func slider_dim(slot: String, k: String) -> void: opts.add_child(Ui.slider(DIMN[k], -1, 1, part(slot).get(k, 0.0), func(x: float) -> void: setp(slot, k, x, slot + k)))
func colors_for(list: Array) -> void:
	# [[label, getter hex, setter]]
	var row := HFlowContainer.new(); opts.add_child(row); var cur: Array = [0]; var bs: Array = []; pick = Picker.new()
	for i in list.size():
		var b = Ui.button(list[i][0], func() -> void: _tgt(cur, i, bs, list), 0, true); b.button_pressed = i == 0; bs.append(b); row.add_child(b)
	pick.picked.connect(func(x: String) -> void: list[cur[0]][1] = x; list[cur[0]][2].call(x)); opts.add_child(pick); pick.set_hex(list[0][1])
func slot_colors(slot: String) -> void:
	var id: String = part(slot).get("id", ""); if id == "": opts.add_child(Ui.label("Pick something first.", 14, Ui.SODIUM)); return
	var t = BodyBuilder.tints(id) if Lib.has_mesh("gear/" + id) else {c1 = true, c2 = true, fixed = "", mat = true}; var L := []
	for q: Array in [["c1", "Main colour", "#888888", t.c1], ["c2", "Second colour" if t.c1 else "Main colour", "#555555", t.c2], ["cm", "Fittings", t.fixed, t.fixed != ""]]:
		if q[3]: L.append([q[1], part(slot).get(q[0], q[2]), func(x: String) -> void: setp(slot, q[0], x, slot + q[0])])
	colors_for(L)
func material(slot: String) -> void:
	var id: String = part(slot).get("id", ""); if id == "" or (Lib.has_mesh("gear/" + id) and not BodyBuilder.tints(id).mat): return
	section("Material"); var o := OptionButton.new(); o.add_item("As made"); for m_: String in Recipe.MATS: o.add_item(m_.replace("_v", " (tall)").replace("_h", " (wide)").capitalize())
	o.selected = Recipe.MATS.find(part(slot).get("mat", "")) + 1; o.item_selected.connect(func(i: int) -> void: _mat(slot, i)); opts.add_child(o); opts.add_child(Ui.slider("Wear", 0, 1, part(slot).get("wear", .15), func(x: float) -> void: setp(slot, "wear", x, slot + "wear"))); opts.add_child(Ui.slider("Shine", 0, 1, part(slot).get("gloss", Recipe.GLOSS.get(part(slot).get("mat", ""), 0.0)), func(x: float) -> void: setp(slot, "gloss", x, slot + "gloss")))
func xform(slot: String) -> void:
	var p := part(slot); section("Placement"); for d: Array in [["pos", ["Left / right", "Up / down", "In / out"], -.12, .12, 0.0], ["rot", ["Pitch", "Turn", "Roll"], -90, 90, 0.0], ["scl", ["Width", "Height", "Depth"], .3, 2.2, 1.0]]:
		for i in 3: opts.add_child(Ui.slider(d[1][i], d[2], d[3], (p.get(d[0], [d[4], d[4], d[4]]) as Array)[i], func(x: float) -> void: var a: Array = (part(slot).get(d[0], [d[4], d[4], d[4]]) as Array).duplicate(); a[i] = x; setp(slot, d[0], a, slot + d[0] + str(i)), 1.0 if d[0] == "rot" else .005))
	opts.add_child(Ui.button("Reset placement", func() -> void: _unplace(slot)))
func slot_tabs(list: Array, key: String) -> String:
	if not sub.has(key) or not list.has(sub[key]): sub[key] = list[0]
	var g := HFlowContainer.new(); g.add_theme_constant_override("h_separation", 3); g.add_theme_constant_override("v_separation", 3); opts.add_child(g)
	for s: String in list:
		if mirror and s.ends_with("_r") and list.has(s.left(-2) + "_l") and s != "m_side_r": continue
		var n: String = SLOTN.get(s, Wear.S.get(s, s)); if mirror and s.ends_with("_l") and s != "m_side_l": n = {"m_lens_l": "Lenses"}.get(s, n.trim_prefix("Left ").capitalize() + "s")
		var b = Ui.button(n, func() -> void: sub[key] = s; refresh(), 0, true); b.button_pressed = sub[key] == s; b.custom_minimum_size.y = 24; if Recipe.parked(r, s): b.modulate.a = .5
		if key != "cl" and part(s).get("id", "") != "": b.text = "• " + n
		g.add_child(b)
	return sub[key]
func mirror_box() -> void: var c := CheckButton.new(); c.text = "Edit both sides together"; c.button_pressed = mirror; c.toggled.connect(func(x: bool) -> void: mirror = x; refresh()); opts.add_child(c)
func bodies(keys: Array) -> void: for k: String in keys: opts.add_child(Ui.slider(Recipe.BODY[k], -1 if k not in ["hunch", "belly_hang"] else 0, 1, r.body.get(k, 0.0), func(x: float) -> void: push("b" + k); r.body[k] = x; apply()))
func faces(keys: Array) -> void: for k: String in keys: opts.add_child(Ui.slider(Recipe.FACE[k], -1, 1, r.face.get(k, 0.0), func(x: float) -> void: push("f" + k); r.face[k] = x; apply()))
func _tgt(cur: Array, i: int, bs: Array, list: Array) -> void:
	cur[0] = i
	for j in bs.size(): bs[j].set_pressed_no_signal(j == i)
	pick.set_hex(list[i][1])
func _mat(slot: String, i: int) -> void:
	push()
	for s: String in pair(slot):
		if not r.slots.has(s): continue
		if i == 0: r.slots[s].erase("mat")
		else: r.slots[s].mat = Recipe.MATS[i - 1]
	apply()
func _unplace(slot: String) -> void:
	push()
	for s: String in pair(slot):
		if r.slots.has(s): for k in ["pos", "rot", "scl"]: r.slots[s].erase(k)
	apply(); refresh()
func _hairc(x: String) -> void:
	push("hairc"); r.hair_c = x
	if r.slots.has("hair"): r.slots.hair.c1 = x
	apply()
func _copy_side(s: String) -> void:
	push(); var q: Dictionary = part(s).duplicate(true)
	if q.has("pos"): q.pos[0] = -q.pos[0]
	if q.has("rot"): q.rot[1] = -q.rot[1]; q.rot[2] = -q.rot[2]
	r.slots[s.left(-2) + ("_r" if s.ends_with("_l") else "_l")] = q; apply(); refresh()
func _keep_mask() -> void:
	var p := {}; for s: String in Recipe.MASK_SLOTS: if part(s).get("id", "") != "": p[s] = part(s).duplicate(true)
	Game.s.pieces.append({slot = "mask", name = Recipe.pretty(part("m_shell").id), part = p}); if Game.s.pieces.size() > 60: Game.s.pieces.pop_front()
	say("Kept."); refresh()
## somebody else's clothes, on what you are: your name, class and background are not part of an outfit
func become(q: Dictionary, named := false) -> void:
	push(); var n: String = r.name; var L: Array = r.locks; var k: Dictionary = r.persona; r = Recipe.sanitize(q); r.locks = L; r.persona.kind = k.get("kind", "human"); r.persona.erase("bg"); if k.has("bg"): r.persona.bg = k.bg
	if n != "" and not named: r.name = n
	name_e.text = r.name; apply(); refresh()
func _keep() -> void:
	var q := r.duplicate(true); if q.name == "": q.name = "Outfit %d" % (Game.s.outfits.size() + 1)
	Game.s.outfits.append(q); if Game.s.outfits.size() > 24: Game.s.outfits.pop_front()
	say("Kept."); refresh()
# ---- Simple
func _t_body() -> void:
	section("Whole characters"); var P = Recipe.presets(); var g := grid_(); for k: String in P: tile(g, k, P[k], "full", false, func() -> void: become(P[k]))
	section("Builds"); var h := grid_(); for k: String in BUILDS: var q = Recipe.blank(); q.body = BUILDS[k]; q.skin = r.skin; q.slots = {top = Recipe.part("tank", "#a598b9"), bottom = Recipe.part("shorts", "#36506e")}; tile(h, k, q, "full", false, func() -> void: push(); r.body = BUILDS[k].duplicate(); apply(); refresh())
	section("Adjust"); bodies(["height", "fat", "muscle", "shoulders", "belly", "hips", "leg_len", "hunch"])
func _t_face() -> void:
	if Recipe.has_mask(r): section("Your mask covers this. It is still there underneath."); opts.add_child(Ui.button("Look underneath", func() -> void: var q := r.duplicate(true); _bare(q); stage.m.set_recipe(q)))
	section("Eyes"); var g := grid_(); for e: String in Recipe.EYES: var q := r.duplicate(true); _bare(q); q.face.eye_l = e; q.face.eye_r = e; tile(g, Recipe.pretty(e), q, "face", r.face.eye_l == e, func() -> void: push(); r.face.eye_l = e; r.face.eye_r = e; apply(); refresh())
	section("Mouth"); var h := grid_(); for e: String in Recipe.MOUTHS: var q := r.duplicate(true); _bare(q); q.face.mouth = e; tile(h, Recipe.pretty(e.trim_prefix("mouth_")), q, "face", r.face.mouth == e, func() -> void: push(); r.face.mouth = e; apply(); refresh())
	section("Skin"); var f := HFlowContainer.new(); opts.add_child(f); for s: String in Recipe.SKINS: var b := Button.new(); b.custom_minimum_size = Vector2(28, 28); b.add_theme_stylebox_override("normal", Ui.flat(Color(s), Ui.STAMP if r.skin == s else Ui.BONE, 3 if r.skin == s else 1, 0)); b.add_theme_stylebox_override("hover", Ui.flat(Color(s), Ui.BONE, 2, 0)); f.add_child(b); b.pressed.connect(func() -> void: push(); r.skin = s; apply(); refresh())
	_finish(); section("Shape"); faces(["jaw", "cheeks", "nose_len", "ears", "brow_w", "eye_gap"])
func _finish() -> void:
	section("Skin finish"); var g := grid_(); for t: String in Recipe.SKIN_T:
		var q := r.duplicate(true); _bare(q); q.skin_t = t; tile(g, Recipe.SKIN_T[t], q, "face", r.get("skin_t", "") == t, func() -> void: _skin(t))
func _skin(t: String) -> void:
	push(); r.skin_t = t; if t == "": r.erase("skin_t")
	apply(); refresh()
func _t_hair() -> void: choices("hair", "tall"); section("Colour"); colors_for([["Hair colour", r.hair_c, _hairc]])
func _t_hats() -> void: rack("hat", "face"); choices("hat", "face"); section("Colour"); slot_colors("hat")
func _t_masks() -> void:
	section("Whole masks"); var M = Recipe.masks(); var g := grid_(); var no := r.duplicate(true); _bare(no); tile(g, "No mask", no, "face", not Recipe.has_mask(r), func() -> void: push(); _strip_mask(); apply(); refresh())
	for k: String in M: var q := r.duplicate(true); _bare(q); q.slots.merge(M[k].duplicate(true), true); tile(g, k, q, "face", part("m_shell").get("id", "") == M[k].m_shell.id, func() -> void: push(); _strip_mask(); r.slots.merge(M[k].duplicate(true), true); apply(); refresh())
	rack_masks(); section("Quick swaps"); var s := slot_tabs(["m_nose", "m_mouth", "m_horn_l", "m_ear_l", "m_lens_l", "m_brow_l"], "qs"); if Recipe.parked(r, s): opts.add_child(Ui.label("This shell has no socket for that part. It is kept for later.", 14, Ui.SODIUM, null, true))
	choices(s, "face"); section("Shell colour"); slot_colors("m_shell")
func rack_masks() -> void:
	section("Plain masks"); var g := grid_(); for e: Array in Recipe.rack().m_shell:
		var q := r.duplicate(true); _bare(q); q.slots.m_shell = e[1].duplicate(true); tile(g, e[0], q, "face", part("m_shell").get("id", "") == e[1].id, func() -> void: push(); _strip_mask(); r.slots.m_shell = e[1].duplicate(true); apply(); refresh())
func _strip_mask() -> void: for s: String in Recipe.MASK_SLOTS: r.slots.erase(s)
func _t_clothing() -> void: var s := slot_tabs(["top", "outer", "bottom", "hood", "cape", "badge"], "cl"); var v: String = {bottom = "legs", badge = "back", cape = "back", hood = "face"}.get(s, "torso"); stage.view = "head" if v == "face" else v; rack(s, v); choices(s, v); if part(s).get("id", "") != "": _fit(s); section("Colour"); slot_colors(s)
func _fit(s: String) -> void: if s != "badge": slider_dim(s, "fit")
func _t_shoes() -> void: mirror = true; rack("shoe_l", "feet"); choices("shoe_l", "feet"); section("Colour"); slot_colors("shoe_l")
func _t_gloves() -> void: mirror = true; rack("glove_l", "hands"); choices("glove_l", "hands"); section("Colour"); slot_colors("glove_l")
func _t_accessories() -> void: var s := _gear_pick("ac"); if part(s).get("id", "") != "": section("Colour"); slot_colors(s)
## where on the body, then which socket, then what hangs from it
func _gear_pick(key: String) -> String:
	var G := Wear.GROUPS.keys(); if not sub.has(key + "g"): sub[key + "g"] = G[0]
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 3); row.add_theme_constant_override("v_separation", 3); opts.add_child(row); var n: String = sub[key + "g"]
	for k: String in G: var b = Ui.button(k, func() -> void: sub[key + "g"] = k; refresh(), 0, true); b.button_pressed = n == k; row.add_child(b)
	if n == "Fingers":
		var hand: String = sub.get("hand", "l"); var hr = Ui.hb(4); opts.add_child(hr); for h: String in ["l", "r"]: var b = Ui.button("Left hand" if h == "l" else "Right hand", func() -> void: sub.hand = h; refresh(), 0, true); b.button_pressed = hand == h; hr.add_child(b)
		var s := slot_tabs(range(1, 6).map(func(i: int) -> String: return "ring_%s%d" % [hand, i]), "rg" + hand); stage.view = "ring_" + hand; if part("glove_" + hand).get("id", "") == "mitten": opts.add_child(Ui.label("A mitten hides rings. They are still on underneath.", 14, Ui.SODIUM, null, true))
		choices(s, stage.view); _ring_tools(s, hand); pieces(s, stage.view); return s
	if n not in ["Back"]: mirror_box()
	var s := slot_tabs(Wear.GROUPS[n], key + n); var v: String = "back" if s == "badge" else GROUPV[n]; stage.view = v; choices(s, "face" if v == "head" else v); pieces(s, "face" if v == "head" else v); return s
func _ring_tools(s: String, hand: String) -> void:
	var row := HFlowContainer.new(); opts.add_child(row); row.add_child(Ui.button("Same on every finger", func() -> void: _rings(s, range(1, 6).map(func(i: int) -> String: return "ring_%s%d" % [hand, i])))); row.add_child(Ui.button("Copy to the other hand", func() -> void: _rings(s, ["ring_%s%s" % ["r" if hand == "l" else "l", s.right(1)]])))
func _rings(s: String, to: Array) -> void:
	push(); var p := part(s).duplicate(true); for q: String in to: r.slots[q] = p.duplicate(true)
	apply(); refresh()
func _t_colors() -> void:
	var L := [["Skin", r.skin, func(x: String) -> void: push("skin"); r.skin = x; apply()]]
	for s: String in ["top", "outer", "bottom", "hood", "cape", "shoe_l", "glove_l", "hat", "m_shell", "badge"]: if part(s).get("id", "") != "": L.append([SLOTN[s].trim_prefix("Left ").capitalize(), part(s).get("c1", "#888888"), func(x: String) -> void: setp(s, "c1", x, s + "c1")]); if s in ["top", "outer", "bottom", "m_shell"]: L.append([SLOTN[s] + " trim", part(s).get("c2", "#555555"), func(x: String) -> void: setp(s, "c2", x, s + "c2")])
	colors_for(L); opts.add_child(Ui.label("Shuffle picks one family of colours for everything you are wearing.", 14, Ui.ASH, null, true))
func _picks(D: Dictionary, cur: String, fn: Callable) -> void: for k: String in D: var b = Ui.button(D[k], func() -> void: push(); fn.call(k); apply(); refresh(), 0, true); b.button_pressed = cur == k; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; opts.add_child(b)
func _t_kind() -> void: stage.view = "full"; PowersUi.booth(self)
func _t_past() -> void: stage.view = "full"; Past.page(self)
func _t_personality() -> void: opts.add_child(Ui.label("How you stand about when nobody needs you, and what the neighbours remember. It never changes how you fight.", 15, Ui.BONE, null, true)); _picks(Recipe.NATURES, r.persona.get("nature", "plain"), func(k: String) -> void: r.persona.nature = k; stage.m.set_base(CharacterModel.IDLES[k]))
func _t_voice() -> void:
	opts.add_child(Ui.label("A murmur, not words. Captions carry the words.", 15, Ui.BONE, null, true)); var D := {}; for v: String in Recipe.VOICES: D[v] = v.capitalize()
	_picks(D, r.persona.voice, func(k: String) -> void: r.persona.voice = k; Sfx.voice_as(k, r.persona.pitch, "Relief operator, number nine.")); opts.add_child(Ui.slider("Pitch", .6, 1.6, r.persona.pitch, func(x: float) -> void: push("pitch"); r.persona.pitch = x)); opts.add_child(Ui.button("Say something", func() -> void: Sfx.voice_as(r.persona.voice, r.persona.pitch, "Relief operator, number nine.")))
func _t_movement() -> void: 
	stage.act = "Walk"; var D := {}
	for v: String in Recipe.MOVES: D[v] = v.capitalize()
	opts.add_child(Ui.label("Only the walk changes. Speed and noise stay the same for everyone.", 15, Ui.BONE, null, true)); _picks(D, r.persona.move, func(k: String) -> void: r.persona.move = k)
# ---- Advanced
func _t_a_body() -> void: for g: Array in [["Frame", ["height", "head", "neck_len", "neck", "shoulders", "slope", "torso_len", "hunch", "tilt", "head_tilt"]], ["Torso", ["upper_back", "chest", "chest_w", "bust", "waist", "belly", "belly_hang", "hips", "seat"]], ["Mass", ["fat", "muscle", "girth"]], ["Arms", ["arm_len", "upper_arm", "forearm", "wrist", "hand", "fingers"]], ["Legs", ["leg_len", "thigh", "knee", "calf", "ankle", "foot_len", "foot_wid"]]]: section(g[0]); bodies(g[1])
func _t_a_face() -> void: for g: Array in [["Skull", ["skull_w", "skull_h", "skull_d", "forehead", "cheeks", "jaw", "chin", "ears"]], ["Nose", ["nose_len", "nose_wid", "nose_bridge"]], ["Eyes", ["eye_size_l", "eye_size_r", "eye_gap", "eye_y_l", "eye_y_r", "eye_tilt", "brow", "brow_w", "brow_a"]], ["Mouth", ["mouth_w", "mouth_y", "mouth_skew"]], ["One side only", ["brow_l", "brow_r", "cheek_l", "cheek_r", "ear_l", "ear_r", "nose_skew", "jaw_skew"]]]: section(g[0]); faces(g[1])
func _t_a_skin() -> void:
	colors_for([["Skin", r.skin, func(x: String) -> void: push("skin"); r.skin = x; apply()], ["Left eye", r.eye_l, func(x: String) -> void: push("el"); r.eye_l = x; apply()], ["Right eye", r.eye_r, func(x: String) -> void: push("er"); r.eye_r = x; apply()], ["Patches", r.get("skin2", "#f0d8c0"), func(x: String) -> void: push("s2"); r.skin2 = x; apply()], ["Fingernails", r.get("nails", "#d8a898"), func(x: String) -> void: push("nl"); r.nails = x; apply()]]); opts.add_child(Ui.label("Patches show with the two-tone finish.", 14, Ui.ASH)); _finish()
	for side: String in ["eye_l", "eye_r"]:
		section("Left eye" if side == "eye_l" else "Right eye"); var o := OptionButton.new(); for e: String in Recipe.EYES: o.add_item(Recipe.pretty(e))
		o.selected = Recipe.EYES.find(r.face[side]); o.item_selected.connect(func(i: int) -> void: push(); r.face[side] = Recipe.EYES[i]; apply()); opts.add_child(o)
	Bench.eyes(self); section("Lids and lips"); colors_for([["Eyelids", r.get("lid", r.skin), func(x: String) -> void: push("lid"); r.lid = x; apply()], ["Lips", r.get("lip", "#7a4a48"), func(x: String) -> void: push("lip"); r.lip = x; apply()]])
func _t_a_hair() -> void: choices("hair", "tall"); if part("hair").get("id", "") != "": Bench.mixer(self, "hair", "tall"); Bench.shapes(self, "hair"); Bench.surface(self, "hair", "face")
func _t_a_paint() -> void:
	var k: String = sub.get("ink", "paint"); var row = Ui.hb(4); opts.add_child(row); for q: Array in [["paint", "On the face"], ["marks", "On the clothes"]]: var b = Ui.button(q[1], func() -> void: sub.ink = q[0]; refresh(), 0, true); b.button_pressed = k == q[0]; row.add_child(b)
	stage.view = "head" if k == "paint" else "torso"; Bench.paint(self, k)
func _t_hair_c() -> void: colors_for([["Hair", r.hair_c, _hairc]])
func _t_a_garment() -> void:
	mirror_box(); var s := slot_tabs(["top", "outer", "bottom", "hood", "cape", "shoe_l", "shoe_r", "glove_l", "glove_r", "hat", "badge"], "ga"); var b := s.trim_suffix("_l").trim_suffix("_r"); stage.view = {shoe = "feet", glove = "hands", bottom = "legs", hat = "head", badge = "back", cape = "back", hood = "head"}.get(b, "torso"); var o := OptionButton.new(); var L = Recipe.options(s); for id: String in L: o.add_item(Recipe.pretty(id))
	o.selected = maxi(L.find(part(s).get("id", "")), 0); o.item_selected.connect(func(i: int) -> void: setp(s, "id", L[i]); refresh()); opts.add_child(o); pieces(s, {shoe = "feet", glove = "hands", bottom = "legs", badge = "back", cape = "back", hat = "face", hood = "face"}.get(b, "torso")); if part(s).get("id", "") == "": return
	Bench.mixer(self, s, {bottom = "legs", cape = "back", hood = "face"}.get(b, "torso")); Bench.shapes(self, s)
	if s in ["hat", "badge"]: xform(s)
	if s == "badge": section("Colour"); slot_colors(s)
	else: Bench.surface(self, s, {shoe = "feet", glove = "hands", bottom = "legs", cape = "back", hat = "face", hood = "face"}.get(b, "torso"))
func _t_a_mask() -> void:
	mirror_box(); var s := slot_tabs(Recipe.MASK_SLOTS, "m"); if part("m_shell").get("id", "") == "": opts.add_child(Ui.label("Start with a shell. Everything else bolts onto it.", 15, Ui.SODIUM, null, true)); if s != "m_shell": return
	if Recipe.parked(r, s): opts.add_child(Ui.label("This shell has no socket here. The part is parked and comes back if you change shells.", 14, Ui.SODIUM, null, true)); return
	choices(s, "face"); if part(s).get("id", "") == "": return
	if s.ends_with("_l") or s.ends_with("_r"):
		opts.add_child(Ui.button("Copy to the other side", func() -> void: _copy_side(s)))
	xform(s); Bench.surface(self, s, "face")
func _t_a_gear() -> void:
	var s := _gear_pick("ge"); if part(s).get("id", "") == "": return
	if Lib.has_mesh("gear/" + str(part(s).id)): xform(s); Bench.surface(self, s, stage.view if stage.view in Thumbs.V else "face")
	else: xform(s); Bench.shapes(self, s); Bench.surface(self, s, stage.view if stage.view in Thumbs.V else "face")
func _t_a_files() -> void:
	section("Outfits in this file"); var row = Ui.hb(); opts.add_child(row); row.add_child(Ui.button("Keep this outfit", _keep)); var g := grid_(); for i: int in Game.s.outfits.size(): var q: Dictionary = Recipe.sanitize(Game.s.outfits[i]); tile(g, q.name, q, "full", false, func() -> void: become(q, true))
	if Game.s.outfits.size(): opts.add_child(Ui.button("Throw out the oldest", func() -> void: Game.s.outfits.pop_front(); refresh()))
	section("Masks you made"); var mr = Ui.hb(); opts.add_child(mr); if Recipe.has_mask(r): mr.add_child(Ui.button("Keep this mask", _keep_mask))
	var mk: Array = Game.s.pieces.filter(func(x: Dictionary) -> bool: return x.get("slot", "") == "mask"); var mg := grid_(); for x: Dictionary in mk:
		var q := r.duplicate(true); _bare(q); q.slots.merge((x.part as Dictionary).duplicate(true), true); q = Recipe.sanitize(q); tile(mg, str(x.name), q, "face", false, func() -> void: push(); r = q.duplicate(true); apply(); refresh())
	section("Share"); opts.add_child(Ui.label("Presets are plain text. Copy one to a friend, or save it to a file in your STILL PEOPLE folder.", 14, Ui.ASH, null, true)); var h := HFlowContainer.new(); opts.add_child(h); h.add_child(Ui.button("Copy as text", func() -> void: DisplayServer.clipboard_set(JSON.stringify(r)); say("Copied."))); h.add_child(Ui.button("Paste from text", func() -> void: import_text(DisplayServer.clipboard_get()))); h.add_child(Ui.button("Save to file", func() -> void: say(export_file())))
	section("Preset files"); var fs := preset_files(); if fs.is_empty(): opts.add_child(Ui.label("None yet.", 14, Ui.ASH))
	for f: String in fs: opts.add_child(Ui.button(f.get_basename(), func() -> void: import_text(FileAccess.get_file_as_string("user://presets/" + f))))
static func preset_files() -> Array: return Array(DirAccess.get_files_at("user://presets")).filter(func(f: String) -> bool: return f.ends_with(".json")) if DirAccess.dir_exists_absolute("user://presets") else []
func export_file() -> String:
	DirAccess.make_dir_recursive_absolute("user://presets"); var n: String = (r.name if r.name != "" else "preset").validate_filename().replace(" ", "_"); var f := FileAccess.open("user://presets/%s.json" % n, FileAccess.WRITE); if f == null: return "Could not write the file."
	f.store_string(JSON.stringify(r, "\t")); f.close(); refresh.call_deferred(); return "Saved as %s.json" % n
func import_text(t: String) -> void:
	var d: Variant = JSON.parse_string(t); if not d is Dictionary or not d.has("slots"): say("That is not a STILL PEOPLE preset."); return
	push(); r = Recipe.sanitize(d); name_e.text = r.name; apply(); refresh(); say("Loaded %s." % r.name)
## Thumbnails: the real character with the real part on, photographed one per frame and cached.
