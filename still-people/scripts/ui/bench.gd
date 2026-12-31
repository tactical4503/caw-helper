class_name Bench
## The deeper tools of the fitting booth: the searchable catalogue, the material editor, the shape sliders, eyes and paint.
## Everything edits the same Recipe through Creator, so undo, locks and both modes keep working.
const NAMES := {fit = "Looseness", sleeve = "Sleeve length", len = "Length", flare = "Flare", collar = "Collar size", sole = "Sole height", shaft = "Shaft height", toe = "Toe width", cuff = "Cuff", sleeve_w = "Sleeve width", shoulder = "Shoulder width", slant = "Slanted hem", pad = "Padding", rise = "Rise", drop = "Drop", volume = "Volume", count = "How many", curl = "Curl", heel = "Heel height", open = "How open", depth = "Depth", height = "Height", width = "Width", lean = "Lean", dense = "Thickness of growth"}
const OLD := ["fit", "sleeve", "len", "flare", "collar", "cuff", "sole", "shaft", "toe"]
static var _live := {}
static func mark(r: Dictionary) -> int: var b := BodyBuilder.new(r); b.build(); return hash([b.V, b.C, b.U, b.U2, b.C0, b.C1, b.C2])
## only sliders that really move something on this piece. Found by trying each one, then remembered.
static func live(slot: String, id: String, p := {}) -> Array:
	var key := slot + "/" + id + (str(p.get("mix", {})) if Mix.used(p) else ""); if _live.has(key): return _live[key]
	var q := Recipe.blank(); q.slots = {}; q.slots[slot] = {id = id}.merged({mix = p.get("mix", {}).duplicate(), add = p.get("add", []).duplicate()} if Mix.used(p) else {})
	if slot in ["hood", "cape"]: q.slots.top = {id = "tee"}
	if slot.begins_with("m_") and slot != "m_shell": _live[key] = []; return []
	var h0 := mark(q); var L := []
	for k: String in OLD + Recipe.SHAPE:
		for x: float in [1.0, -1.0]:
			q.slots[slot][k] = x; var ch := mark(q) != h0; q.slots[slot].erase(k)
			if ch: L.append(k); break
	_live[key] = L; return L
static func shapes(c: Creator, slot: String) -> void:
	var L := live(slot, c.part(slot).get("id", ""), c.part(slot)); if L.is_empty(): return
	for k: String in L: c.opts.add_child(Ui.slider(NAMES.get(k, k.capitalize()), -1, 1, c.part(slot).get(k, 0.0), func(x: float) -> void: c.setp(slot, k, x, slot + k)))

# ---- taking a garment apart ------------------------------------------------------------------------------------
static func mixer(c: Creator, slot: String, view: String) -> void:
	var p = c.part(slot); var id: String = p.get("id", ""); var K := Mix.keys_for(slot, id); var A := Mix.adds(slot, id); if K.is_empty() and A.is_empty(): return
	var twins := {sl_l = "Sleeves", sh_l = "Shoulders", leg_l = "Legs"}; if c.mirror: K = K.filter(func(k: String) -> bool: return not k in ["sl_r", "sh_r", "leg_r"])
	var tabs: Array = K + (["add"] if A.size() else []); var cur: String = c.sub.get("mix_" + slot, tabs[0]); if not cur in tabs: cur = tabs[0]
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 3); f.add_theme_constant_override("v_separation", 3); c.opts.add_child(f); var m: Dictionary = p.get("mix", {}); var on: Array = p.get("add", [])
	for k: String in tabs:
		var n: String = "Sewn on" if k == "add" and slot != "hair" else ("As well" if k == "add" else (twins[k] if c.mirror and twins.has(k) else Mix.P[k].n)); if m.has(k) or (k == "add" and on.size()): n = "• " + n
		var b: Button = Ui.button(n, func() -> void: c.sub["mix_" + slot] = k; c.refresh(), 0, true); b.button_pressed = k == cur; b.custom_minimum_size.y = 36; b.add_theme_font_size_override("font_size", Ui.fs(17)); f.add_child(b)
	var g = c.grid_(4)
	if cur == "add":
		for a: String in A: c.tile(g, A[a][0], _mixed(c, slot, "add", a), "back" if a in ["bowback", "buttonsback", "key", "spine"] else view, on.has(a), func() -> void: sew(c, slot, a); c.refresh())
		if on.size() >= Mix.MAX: c.opts.add_child(Ui.text("small", "Five is all it will hold. Take one off first.", true, Ui.SODIUM))
	else:
		c.tile(g, "As cut", _mixed(c, slot, cur, ""), view, not m.has(cur), func() -> void: swap(c, slot, cur, ""); c.refresh()); var D := Mix.choices(cur)
		for v: String in D: c.tile(g, D[v][0], _mixed(c, slot, cur, v), view, m.get(cur, "") == v, func() -> void: swap(c, slot, cur, v); c.refresh())
	var row := HFlowContainer.new(); c.opts.add_child(row)
	if slot in ["top", "outer", "bottom"]: var s := CheckButton.new(); s.text = "Strip what it came with"; s.button_pressed = p.get("strip", false); s.toggled.connect(func(x: bool) -> void: _strip(c, slot, x)); row.add_child(s)
	if Mix.used(p): row.add_child(Ui.button("Put it back as cut", func() -> void: _uncut(c, slot)))
static func _twin(c: Creator, k: String) -> Array: return [k, k.left(-1) + "r"] if c.mirror and k in ["sl_l", "sh_l", "leg_l"] else [k]
static func swap(c: Creator, slot: String, k: String, v: String) -> void:
	c.push(); var p: Dictionary = c.r.slots[slot]; var m: Dictionary = p.get("mix", {}).duplicate()
	for q: String in _twin(c, k): if v == "": m.erase(q)
	if v != "": for q: String in _twin(c, k): m[q] = v
	p.mix = m; if m.is_empty(): p.erase("mix")
	c.apply()
static func sew(c: Creator, slot: String, a: String) -> void:
	var p: Dictionary = c.r.slots[slot]; var L: Array = p.get("add", []).duplicate(); if not L.has(a) and L.size() >= Mix.MAX: return
	c.push(); if L.has(a): L.erase(a)
	else: L.append(a)
	p.add = L; if L.is_empty(): p.erase("add")
	c.apply()
static func _strip(c: Creator, slot: String, x: bool) -> void:
	c.push(); c.r.slots[slot].strip = x; if not x: c.r.slots[slot].erase("strip")
	c.apply()
static func _uncut(c: Creator, slot: String) -> void:
	c.push(); for k: String in ["mix", "add", "strip"]: c.r.slots[slot].erase(k)
	c.apply(); c.refresh()
static func _mixed(c: Creator, slot: String, k: String, v: String) -> Dictionary:
	var q = c.r.duplicate(true); var p: Dictionary = q.slots[slot]
	if k == "add": var L: Array = p.get("add", []); if not L.has(v): p.add = L.slice(0, Mix.MAX - 1) + [v]
	if k != "add": var m: Dictionary = p.get_or_add("mix", {}); for w: String in _twin(c, k): if v == "": m.erase(w)
	if k != "add" and v != "": for w: String in _twin(c, k): p.mix[w] = v
	if slot == "hair": c._bare(q); q.slots.erase("hat"); q.slots.erase("hood")
	if slot in ["top", "bottom"]: q.slots.erase("outer"); q.slots.erase("cape")
	return q
# ---- the catalogue: search, favourites, what you wore lately, order, pages --------------------------------------
static func key_of(slot: String) -> String: return "ring" if slot.begins_with("ring_") else slot.trim_suffix("_l").trim_suffix("_r")
static func _list(kind: String, k: String) -> Array:
	if not Game.s.has(kind) or not Game.s[kind] is Dictionary: Game.s[kind] = {}
	if not Game.s[kind].has(k): Game.s[kind][k] = []
	return Game.s[kind][k]
static func wore(slot: String, id: String) -> void:
	if id == "": return
	var L := _list("lately", key_of(slot)); L.erase(id); L.push_front(id); if L.size() > 12: L.resize(12)
static func find(slot: String, words: String, show: String, order: String) -> Array:
	var L: Array = Recipe.options(slot); var k := key_of(slot); var w := words.strip_edges().to_lower()
	if show == "Favourites": L = L.filter(func(id: String) -> bool: return _list("fav", k).has(id))
	elif show == "Worn lately": L = _list("lately", k).filter(func(id: String) -> bool: return L.has(id))
	if w != "": L = L.filter(func(id: String) -> bool: return Array(w.split(" ", false)).all(func(q: String) -> bool: return (Recipe.pretty(id) + " " + id).to_lower().contains(q)))
	if order == "A to Z": L = L.duplicate(); L.sort_custom(func(a: String, b: String) -> bool: return Recipe.pretty(a).naturalnocasecmp_to(Recipe.pretty(b)) < 0 if a != "" and b != "" else a == "")
	elif order == "Newest first": L = L.duplicate(); L.reverse()
	return L
const PAGE := 18
static func browse(c: Creator, slot: String, view: String) -> void:
	var st: Dictionary = c.sub.get_or_add("find_" + key_of(slot), {q = "", show = "Everything", order = "As filed", page = -1}); var all := Recipe.options(slot).size() - 1
	var line := LineEdit.new(); line.text = st.q; line.placeholder_text = "Search %d" % all; line.clear_button_enabled = true; line.size_flags_horizontal = Control.SIZE_EXPAND_FILL; line.name = "Search"
	c.opts.add_child(line); var row := Ui.hb(6); c.opts.add_child(row); var o1 := _pick(["Everything", "Favourites", "Worn lately"], st.show); var o2 := _pick(["As filed", "A to Z", "Newest first"], st.order); row.add_child(Ui.grow(o1)); row.add_child(Ui.grow(o2))
	var box: VBoxContainer = Ui.vb(4); c.opts.add_child(box); var fill := func() -> void: _fill(c, slot, view, st, box)
	line.text_changed.connect(func(t: String) -> void: st.q = t; st.page = 0; fill.call())
	o1.item_selected.connect(func(i: int) -> void: st.show = o1.get_item_text(i); st.page = 0; fill.call())
	o2.item_selected.connect(func(i: int) -> void: st.order = o2.get_item_text(i); st.page = 0; fill.call()); fill.call()
static func _pick(L: Array, cur: String) -> OptionButton:
	var o := OptionButton.new(); for t: String in L: o.add_item(t)
	o.selected = maxi(L.find(cur), 0); o.custom_minimum_size = Vector2(86, 40); o.clip_text = true; return o
static func _fill(c: Creator, slot: String, view: String, st: Dictionary, box: VBoxContainer) -> void:
	Ui.clear(box); var L := find(slot, st.q, st.show, st.order); var cur: String = c.part(slot).get("id", ""); var n := maxi(1, ceili(L.size() / float(PAGE)))
	if st.page < 0: st.page = maxi(L.find(cur), 0) / PAGE
	st.page = clampi(st.page, 0, n - 1); if L.is_empty(): box.add_child(Ui.text("small", "Nothing here by that name." if st.q != "" else "Nothing yet.", true, Ui.SODIUM))
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); box.add_child(g)
	for id: String in L.slice(st.page * PAGE, (st.page + 1) * PAGE):
		var q = c.r.duplicate(true); for s: String in c.pair(slot): var p: Dictionary = q.slots.get(s, {}).duplicate(true); p.id = id; q.slots[s] = p
		if slot in ["hair", "hat", "hood", "glasses", "beard", "stache"]: c._bare(q)
		if slot == "hair": q.slots.erase("hat"); q.slots.erase("hood")
		if slot in ["top", "bottom"]: q.slots.erase("outer"); q.slots.erase("cape")
		c.tile(g, ("★ " if _list("fav", key_of(slot)).has(id) else "") + Recipe.pretty(id), q, view, cur == id, func() -> void: wore(slot, id); c.setp(slot, "id", id); c.refresh(), 100)
	var row: HBoxContainer = Ui.hb(4); box.add_child(row)
	if n > 1:
		row.add_child(Ui.button("Previous", func() -> void: st.page = posmod(st.page - 1, n); _fill(c, slot, view, st, box), 90)); row.add_child(Ui.tag(Ui.text("small", "%d of %d" % [st.page + 1, n]))); row.add_child(Ui.button("Next", func() -> void: st.page = posmod(st.page + 1, n); _fill(c, slot, view, st, box), 90))
static func _fav(F: Array, id: String, on: bool) -> void:
	if on: F.erase(id)
	else: F.push_front(id)

# ---- materials: the whole piece, or any part of it that can be made of something else ---------------------------------
static func parts_of(r: Dictionary, slot: String) -> Array:
	var b := BodyBuilder.new(r); b.build(); return Recipe.REGIONS.keys().filter(func(k: String) -> bool: return b.regs.get(r.slots.get(slot, {}).get("id", "") + "/" + k, false))
static func _at(c: Creator, slot: String, reg: String) -> Dictionary: var p = c.part(slot); return p if reg == "" else (p.get("reg", {}) as Dictionary).get(reg, {})
static func put(c: Creator, slot: String, reg: String, k: String, v: Variant, key := "") -> void:
	c.push(key); for s: String in c.pair(slot):
		if not c.r.slots.has(s): continue
		var p: Dictionary = c.r.slots[s]
		if reg != "":
			if not p.has("reg"): p.reg = {}
			if not p.reg.has(reg): p.reg[reg] = {}
			p = p.reg[reg]
		if v == null: p.erase(k)
		else: p[k] = v
	c.apply()
## which = "" for everything, or only "material", "colour", or the "quick" few
static func surface(c: Creator, slot: String, view: String, which := "") -> void:
	var id: String = c.part(slot).get("id", ""); if id == "" or (Lib.has_mesh("gear/" + id) and not BodyBuilder.tints(id).mat):
		if id != "" and which != "material": c.slot_colors(slot)
		elif id != "": c.opts.add_child(Ui.text("small", "This is made of what it is made of.", true))
		return
	var R := parts_of(c.r, slot); var reg: String = c.sub.get("reg_" + slot, ""); if reg != "" and not R.has(reg): reg = ""
	if R.size():
		var f := HFlowContainer.new(); c.opts.add_child(f)
		for k: String in [""] + R: var b: Button = Ui.button("All of it" if k == "" else Recipe.REGIONS[k], func() -> void: c.sub["reg_" + slot] = k; c.refresh(), 0, true); b.button_pressed = k == reg; f.add_child(b)
	var q := _at(c, slot, reg); var mat: String = q.get("mat", ""); var base = c.part(slot); if which != "colour": _stuff(c, slot, reg, q, mat, which)
	if which == "material": return
	c.section("Colour")
	if reg == "" and Lib.has_mesh("gear/" + id): c.slot_colors(slot); return
	var L := [["Main colour", q.get("c1", base.get("c1" if reg == "" else "c2", "#888888")), func(x: String) -> void: put(c, slot, reg, "c1", x, slot + reg + "c1")], ["Second colour", q.get("c2", "#555555"), func(x: String) -> void: put(c, slot, reg, "c2", x, slot + reg + "c2")]]
	if Stuff.lit(mat): L.append(["Highlight", q.get("c3", Stuff.D[mat][6] if Stuff.D[mat].size() > 6 else "#ffffff"), func(x: String) -> void: put(c, slot, reg, "c3", x, slot + reg + "c3")])
	c.colors_for(L)
	if reg != "" and q.size(): c.opts.add_child(Ui.button("Put this part back as made", func() -> void: _unreg(c, slot, reg)))
static func _stuff(c: Creator, slot: String, reg: String, q: Dictionary, mat: String, which: String) -> void:
	var gr: String = c.sub.get("matg", Stuff.D[mat][5] if Stuff.D.has(mat) else "Cloth"); var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 3); row.add_theme_constant_override("v_separation", 3); c.section("Made of"); c.opts.add_child(row); var base = c.part(slot); var show := {c1 = q.get("c1", base.get("c1", "#8a8478")), wear = .1}; for k in ["c2", "pat"]: if q.has(k): show[k] = q[k]
	for k: String in Stuff.GROUPS: var b: Button = Ui.button(k, func() -> void: c.sub.matg = k; c.refresh(), 0, true); b.button_pressed = k == gr; b.custom_minimum_size.y = 36; b.add_theme_font_size_override("font_size", Ui.fs(17)); row.add_child(b)
	var g = c.grid_(); c.ball(g, "As made", show, mat == "", func() -> void: put(c, slot, reg, "mat", null); c.refresh())
	for m: String in Stuff.ids(): if Stuff.D[m][5] == gr: c.ball(g, Stuff.label(m), show.merged({mat = m}), mat == m, func() -> void: put(c, slot, reg, "mat", m); c.refresh())
	if which == "quick": return
	c.section("Printed with"); var P := Stuff.PATS.keys(); var o := OptionButton.new(); o.custom_minimum_size.y = 40; o.add_item("Nothing"); for k: String in P: o.add_item(Stuff.PATS[k])
	o.selected = P.find(q.get("pat", "")) + 1; o.item_selected.connect(func(i: int) -> void: put(c, slot, reg, "pat", null if i == 0 else P[i - 1]); c.refresh()); c.opts.add_child(o)
	c.section("Surface"); var S := [["wear", "Wear", 0, 1, .15], ["gloss", "Shine", 0, 1, Stuff.D[mat][2] if Stuff.D.has(mat) else Recipe.GLOSS.get(mat, 0.0)], ["dirt", "Dirt", 0, 1, 0.0], ["op", "Solidity", .15, 1, 1.0]]
	if Stuff.D.has(mat) and Stuff.D[mat][3] != "": S.append_array([["pow", "Strength", 0, 1, Stuff.D[mat][4]], ["spd", "Drift", 0, 1, .5]])
	S.append_array([["tile", "Size of the grain", -1, 1, 0.0], ["turn", "Direction", -180, 180, 0.0]])
	for d: Array in S: c.opts.add_child(Ui.slider(d[1], d[2], d[3], q.get(d[0], d[4]), func(x: float) -> void: put(c, slot, reg, d[0], x, slot + reg + d[0]), 1.0 if d[0] == "turn" else .01))
static func _unreg(c: Creator, slot: String, reg: String) -> void:
	c.push(); for s: String in c.pair(slot): if c.r.slots.has(s): (c.r.slots[s].get("reg", {}) as Dictionary).erase(reg)
	c.apply(); c.refresh()
static func _try(c: Creator, slot: String, reg: String, m: Variant) -> Dictionary:
	var q = c.r.duplicate(true)
	for s: String in c.pair(slot):
		var p: Dictionary = q.slots.get(s, {}); if reg != "": p = p.get_or_add("reg", {}).get_or_add(reg, {})
		if m == null: p.erase("mat")
		else: p.mat = m
	return q

# ---- eyes ------------------------------------------------------------------------------------------------------
static func eyes(c: Creator) -> void:
	c.section("Pupils"); c.opts.add_child(Ui.text("small", "The painted eyes stay as they are until you choose something here, and come back when you ask.", true, Ui.ASH))
	var side: String = c.sub.get("eyeside", "both"); var row: HBoxContainer = Ui.hb(4); c.opts.add_child(row)
	for k: Array in [["both", "Both"], ["l", "Left"], ["r", "Right"]]: var b: Button = Ui.button(k[1], func() -> void: c.sub.eyeside = k[0]; c.refresh(), 0, true); b.button_pressed = side == k[0]; row.add_child(b)
	var S := ["l", "r"] if side == "both" else [side]; var cur: Dictionary = c.r.get("iris_" + S[0], {})
	var setk := func(k: String, v: Variant, key: String) -> void: _iris(c, S, k, v, key)
	var g = c.grid_(4); c.tile(g, "As painted", _irised(c, S, {}), "face", cur.is_empty(), func() -> void: _iris(c, S, "", null, ""); c.refresh())
	for k: String in Eyes.PUPILS: c.tile(g, Eyes.NAMES[k], _irised(c, S, cur.merged({pupil = k}, true)), "face", cur.get("pupil", "") == k, func() -> void: setk.call("pupil", k, ""); c.refresh())
	c.section("Surface"); var h = c.grid_(4); for k: String in Eyes.SURF: c.tile(h, Eyes.NAMES[k], _irised(c, S, cur.merged({surf = k}, true)), "face", cur.get("surf", "") == k, func() -> void: setk.call("surf", k if cur.get("surf", "") != k else null, ""); c.refresh())
	if cur.is_empty(): return
	c.opts.add_child(Ui.slider("Iris size", .3, 2.4, cur.get("size", 1.0), func(x: float) -> void: setk.call("size", x, "isz"))); c.opts.add_child(Ui.slider("Pupil size", .3, 2.4, cur.get("psize", 1.0), func(x: float) -> void: setk.call("psize", x, "ipz")))
	c.colors_for([["Pupil colour", cur.get("c3", "#050406"), func(x: String) -> void: setk.call("c3", x, "ic3")]])
static func _iris(c: Creator, S: Array, k: String, v: Variant, key: String) -> void:
	c.push(key)
	for s: String in S:
		if k == "": c.r.erase("iris_" + s); continue
		var q: Dictionary = c.r.get("iris_" + s, {}).duplicate(); if v == null: q.erase(k)
		else: q[k] = v
		c.r["iris_" + s] = q
	c.apply()
static func _irised(c: Creator, S: Array, q: Dictionary) -> Dictionary:
	var r = c.r.duplicate(true); c._bare(r)
	for s: String in S:
		if q.is_empty(): r.erase("iris_" + s)
		else: r["iris_" + s] = q.duplicate()
	return r

# ---- paint on the face, marks on the clothes -------------------------------------------------------------------------
static func paint(c: Creator, kind: String) -> void:
	var L: Array = c.r.get(kind, []); var i: int = clampi(c.sub.get("lay_" + kind, 0), 0, maxi(L.size() - 1, 0)); var v := "face" if kind == "paint" else "torso"
	if kind == "paint":
		if Recipe.has_mask(c.r): c.opts.add_child(Ui.text("small", "Your mask covers this. It is still there underneath.", true, Ui.SODIUM))
		c.section("Starting points"); var g = c.grid_(4); var D := Paint.designs(); var no = c.r.duplicate(true); c._bare(no); no.erase("paint"); c.tile(g, "Bare face", no, "face", L.is_empty(), func() -> void: _paintset(c, kind, []))
		for k: String in D: var q = c.r.duplicate(true); c._bare(q); q.paint = D[k]; c.tile(g, k, q, "face", false, func() -> void: _paintset(c, kind, (D[k] as Array).duplicate(true)))
	c.section("Layers"); var row := HFlowContainer.new(); c.opts.add_child(row)
	for j in L.size(): var b: Button = Ui.button("%d %s" % [j + 1, Paint.SHAPES[L[j].id]], func() -> void: c.sub["lay_" + kind] = j; c.refresh(), 0, true); b.button_pressed = j == i; row.add_child(b)
	if L.size() < Paint.MAX: row.add_child(Ui.button("Add a layer", func() -> void: _paintadd(c, kind)))
	if L.is_empty(): c.opts.add_child(Ui.text("small", "Up to %d shapes, one over another." % Paint.MAX, true, Ui.ASH)); return
	var p: Dictionary = L[i]; var ed: HBoxContainer = Ui.hb(4); c.opts.add_child(ed); ed.add_child(Ui.button("Take off", func() -> void: _paintcut(c, kind, i))); if i > 0: ed.add_child(Ui.button("Move under", func() -> void: _paintswap(c, kind, i, i - 1)))
	if i < L.size() - 1: ed.add_child(Ui.button("Move over", func() -> void: _paintswap(c, kind, i, i + 1)))
	if kind == "marks":
		var f := HFlowContainer.new(); c.opts.add_child(f); for k: String in Paint.PLACES: var b: Button = Ui.button(Paint.PLACES[k], func() -> void: _layer(c, kind, i, "on", k, ""); c.refresh(), 0, true); b.button_pressed = p.get("on", "chest") == k; f.add_child(b)
	else: var m := CheckButton.new(); m.text = "Same on the other side"; m.button_pressed = p.get("mirror", false); m.toggled.connect(func(x: bool) -> void: _layer(c, kind, i, "mirror", x, "")); c.opts.add_child(m)
	for d: Array in [["x", "Across", -1, 1, 0.0], ["y", "Up and down", -1, 1, 0.0], ["scl", "Size", .1, 3, 1.0], ["sx", "Width", .2, 3, 1.0], ["stretch", "Height", .2, 3, 1.0], ["rot", "Turn", -180, 180, 0.0], ["op", "Strength", .15, 1, 1.0]]: c.opts.add_child(Ui.slider(d[1], d[2], d[3], p.get(d[0], d[4]), func(x: float) -> void: _layer(c, kind, i, d[0], x, kind + str(i) + d[0]), 1.0 if d[0] == "rot" else .01))
	c.section("Shape"); var g2 = c.grid_(4)
	for k: String in Paint.SHAPES:
		var q = c.r.duplicate(true); c._bare(q); q[kind][i].id = k; c.tile(g2, Paint.SHAPES[k], q, "back" if p.get("on", "") == "back" else v, p.id == k, func() -> void: _layer(c, kind, i, "id", k, ""); c.refresh())
	c.section("Paint"); var ms := ["", "gold", "chrome", "velvet", "porcelain", "pure_light", "sequins", "oilslick", "rust", "scales", "dead_channel", "embers"]; var o := OptionButton.new(); for k: String in ms: o.add_item("Greasepaint" if k == "" else Stuff.label(k))
	o.selected = maxi(ms.find(p.get("mat", "")), 0); o.item_selected.connect(func(x: int) -> void: _layer(c, kind, i, "mat", null if x == 0 else ms[x], "")); c.opts.add_child(o); c.colors_for([["Colour", p.get("c1", "#efe8cf"), func(x: String) -> void: _layer(c, kind, i, "c1", x, kind + str(i) + "c")]])
static func _paintset(c: Creator, kind: String, L: Array) -> void:
	c.push(); c.r[kind] = L; if L.is_empty(): c.r.erase(kind)
	c.sub["lay_" + kind] = 0; c.apply(); c.refresh()
static func _paintadd(c: Creator, kind: String) -> void: c.push(); var L: Array = c.r.get(kind, []); L.append({id = "ink_star", c1 = "#a01c26", x = 0.0, y = .5 if kind == "paint" else 0.0, scl = .8}.merged({on = "chest"} if kind == "marks" else {})); c.r[kind] = L; c.sub["lay_" + kind] = L.size() - 1; c.apply(); c.refresh()
static func _paintcut(c: Creator, kind: String, i: int) -> void: var L: Array = c.r[kind].duplicate(true); L.remove_at(i); _paintset(c, kind, L)
static func _paintswap(c: Creator, kind: String, i: int, j: int) -> void: c.push(); var L: Array = c.r[kind]; var t: Variant = L[i]; L[i] = L[j]; L[j] = t; c.sub["lay_" + kind] = j; c.apply(); c.refresh()
static func _layer(c: Creator, kind: String, i: int, k: String, v: Variant, key: String) -> void:
	c.push(key); if v == null: c.r[kind][i].erase(k)
	else: c.r[kind][i][k] = v
	c.apply()
