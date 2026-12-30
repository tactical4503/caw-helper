class_name Finder
## The search box over the whole booth: every garment, part, material, pattern, slider and class by name, and a way straight to it.
static var _all: Array = []
static func all() -> Array: # [words, caption, where]
	if _all.size(): return _all
	var add := func(n: String, cap: String, w: Dictionary) -> void: _all.append([n, cap, w])
	for s: String in ["top", "outer", "bottom", "hood", "cape", "badge"]: for id: String in Recipe.options(s): if id != "": add.call(Recipe.pretty(id), Creator.SLOTN[s], {cat = "clothing", sub = {cl = s}, slot = s})
	for q: Array in [["hair", "hair", "Hair"], ["hat", "hats", "Hat"], ["shoe_l", "shoes", "Shoes"], ["glove_l", "gloves", "Gloves"]]: for id: String in Recipe.options(q[0]): if id != "": add.call(Recipe.pretty(id), q[2], {cat = q[1], slot = q[0]})
	for g: String in Wear.GROUPS:
		if g == "Fingers": for id: String in Recipe.options("ring_l3"): if id != "": add.call(Recipe.pretty(id), "Ring", {cat = "accessories", sub = {acg = g, rgl = "ring_l3", hand = "l"}, slot = "ring_l3"})
		if g == "Fingers": continue
		var seen := {}; for s: String in Wear.GROUPS[g]:
			var k := Bench.key_of(s); if s == "badge" or seen.has(k): continue
			seen[k] = 1; for id: String in Recipe.options(s): if id != "": add.call(Recipe.pretty(id), str(Wear.S.get(s, s)).trim_prefix("Left ").capitalize(), {cat = "accessories", sub = {"acg": g, "ac" + g: s}, slot = s})
	var kinds := {}; for s: String in Recipe.MASK_SLOTS:
		var k := Bench.key_of(s); if kinds.has(k): continue
		kinds[k] = 1; for id: String in Recipe.options(s): if id != "": add.call(Recipe.pretty(id), "Mask: " + str(Creator.SLOTN.get(s, s)).trim_prefix("Left ").to_lower(), {cat = "a_mask", sub = {m = s}, slot = s})
	for k: String in Mix.P: for v: String in Mix.choices(k): add.call(Mix.choices(k)[v][0], "Part: " + str(Mix.P[k].n).to_lower(), {cat = "a_garment", sub = {"ga": Mix.P[k].of[0], "mix_" + str(Mix.P[k].of[0]): k}})
	for v: String in Mix.ADD: add.call(Mix.ADD[v][0], "Sewn on", {cat = "a_garment", sub = {ga = "outer", mix_outer = "add"}})
	for v: String in Mix.ADDHAIR: add.call(Mix.ADDHAIR[v][0], "Hair, as well", {cat = "a_hair", sub = {mix_hair = "add"}})
	for m: String in Stuff.ids(): add.call(Stuff.label(m), "Material", {cat = "a_garment", sub = {matg = Stuff.D[m][5]}})
	for m: String in Stuff.PATS: add.call(Stuff.PATS[m], "Pattern", {cat = "a_garment"})
	for m: String in Paint.SHAPES: add.call(Paint.SHAPES[m], "Face paint", {cat = "a_paint", sub = {ink = "paint"}})
	for m: String in Recipe.BODY: add.call(Recipe.BODY[m], "Proportions", {cat = "a_body"})
	for m: String in Recipe.FACE: add.call(Recipe.FACE[m], "Face shape", {cat = "a_face"})
	for m: String in Recipe.SKIN_T: add.call(Recipe.SKIN_T[m], "Skin", {cat = "face"})
	for m: String in Book.ORDER: add.call(Book.cls(m).title, "Class", {cat = "kind"})
	for m: String in Past.D: add.call(Past.D[m].n, "Background", {cat = "past"})
	return _all
static func look(words: String) -> Array:
	var w := Array(words.strip_edges().to_lower().split(" ", false)); if w.is_empty(): return []
	var L := all().filter(func(q: Array) -> bool: var t: String = (q[0] + " " + q[1]).to_lower(); return w.all(func(x: String) -> bool: return t.contains(x)))
	var f: String = w[0]; L.sort_custom(func(a: Array, b: Array) -> bool: return _rank(a, f) < _rank(b, f)); return L
static func _rank(q: Array, f: String) -> int: var t: String = q[0].to_lower(); return (0 if t.begins_with(f) else (1 if t.contains(" " + f) else (2 if t.contains(f) else 3))) * 1000 + mini(t.length(), 99)
static func show(c: Creator, words: String) -> void:
	Ui.clear(c.opts); c.thumbs.clear(); var L := look(words); c.title.text = "Found"
	c.opts.add_child(Ui.text("body", "%d thing%s called that. Choose one to go to it." % [L.size(), "" if L.size() == 1 else "s"] if L.size() else "Nothing by that name. Try one word, or half of one.", true, Color.TRANSPARENT, 16))
	for q: Array in L.slice(0, 40):
		var b: Button = Ui.button(q[0], func() -> void: visit(c, q)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var t := Ui.text("small", q[1]); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; b.add_child(Ui.at(t, 140, 0, 10, 0)); c.opts.add_child(b)
	if L.size() > 40: c.opts.add_child(Ui.text("note", "And %d more. Another word would narrow it down." % (L.size() - 40), true))
static func visit(c: Creator, q: Array) -> void:
	var w: Dictionary = q[2]; var want := "advanced" if Creator.ADV.has(w.cat) else "simple"; if c.mode != want: c._mode(want)
	c.sub.merge(w.get("sub", {}), true); if w.has("slot") and Recipe.options(w.slot).size() > 14: c.sub["find_" + Bench.key_of(w.slot)] = {q = q[0], show = "Everything", order = "As filed", page = 0}
	c.go(w.cat)
