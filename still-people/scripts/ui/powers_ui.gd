class_name PowersUi
extends RefCounted
## The pages about what you are and what you can do: seven slots, everything that fits them, and what each would change before you choose it.
const SLOT_D := {regular = "One of four. Any mixture.", move = "Gets you somewhere. One at a time.", guard = "Keeps you in one piece. One at a time.", ult = "Rare and large. One at a time."}
const AIMS := {foe = "One person, up to %d m", any = "One person, up to %d m", front = "Whoever is in front, %.1f m", around = "Everyone within %d m", point = "Where you look, up to %d m", dead = "Somebody already down, within %d m", set = "Something plugged in, within %d m", pal = "Your people, up to %d m"}
static func price(a: Ability, c := "") -> String:
	var G: Dictionary = Book.cls(c if c != "" else Kinds.id()).gauge; var o := PackedStringArray(); var n := str(G.n).to_lower(); var per = a.mode in ["toggle", "sustained"] and not G.get("whole", false)
	if a.cost > 0: o.append(("Adds %s %s" if G.get("fill", false) else "Costs %s %s") % [str(int(a.cost)) if a.cost == int(a.cost) else "%.1f" % a.cost, n] + (" a second" if per else ""))
	if a.breath > 0: o.append("%d breath" % a.breath)
	if a.wait >= 1: o.append("%d seconds between" % roundi(a.wait))
	var r: String = AIMS.get(a.aim, ""); if r != "" and a.law == "": o.append(r % a.reach if "%" in r else r)
	return ".  ".join(o) + ("." if o.size() else "")
static func tile(k: String, z := 56, on := false, dim := false) -> Button:
	var b := Button.new(); b.custom_minimum_size = Vector2(z, z); if k != "": var ic := Ui.icon(Book.raw(k).icon, z - 8); ic.mouse_filter = Control.MOUSE_FILTER_IGNORE; ic.modulate = Color(.35, .32, .38) if dim else Color.WHITE; b.add_child(Ui.at(ic, 4, 4, 4, 4))
	b.add_theme_stylebox_override("hover", Ui.flat(Color(Ui.BONE, .2))); if on: b.add_theme_stylebox_override("normal", Ui.edge(Color(Ui.SODIUM, .2), "bottom", Ui.SODIUM, 3))
	return b
static func flow() -> HFlowContainer: var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 5); f.add_theme_constant_override("v_separation", 5); return f
static func tip(k: String) -> String: var a := Book.ab(k); return "%s. %s" % [a.title, a.text]
# ---- the folder's Powers page
static func page(sh: Shell, v: VBoxContainer) -> void:
	var C := Book.cls(Kinds.id()); var r := Book.rank(); var nx := Book.need(r + 1); var pts := Book.points()
	sh._head(v, "%s, rank %d" % [C.title, r], ("As far as it goes" if r >= Book.MAX_RANK else "%d of %d to rank %d. Use what you are, and finish contracts" % [Book.xp(), nx, r + 1]) + (".  %d to spend on how a power grows." % pts if pts > 0 else "."))
	var i0: int = sh.last_i.get("slot", 0); var row := Ui.hb(6); v.add_child(row); var S := Book.slots()
	for i in 7:
		if i in [4, 5, 6]: var g := Control.new(); g.custom_minimum_size.x = 8; row.add_child(g)
		var c := Ui.vb(2); row.add_child(c); var b := tile(S[i], 70, i == i0); b.pressed.connect(func() -> void: sh.last_i["slot"] = i; sh.last_i.erase("power"); Sfx.play("ui_move"); sh.folder("powers")); c.add_child(Ui.help(b, "%s slot. %s %s" % [Book.SLOT_N[Book.SLOTS[i]], SLOT_D[Book.SLOTS[i]], tip(S[i]) if S[i] != "" else "Empty."]))
		var l := Ui.text("tiny", "%s  %s" % [Cfg.label(Powers.ACTS[i]), ["", "", "", "", "Move", "Defend", "Ultimate"][i]], false, Ui.SODIUM if i == i0 else Ui.ASH.lightened(.2), 14); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING; l.clip_text = false; l.custom_minimum_size.x = 92 if i == 6 else 0; c.add_child(l)
	var h := Ui.hb(20); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var lv := Ui.vb(6); var sc := Ui.scroll(lv); sc.custom_minimum_size.x = 300; sc.size_flags_horizontal = 0; h.add_child(sc); var side := Ui.vb(6); h.add_child(Ui.grow(side))
	var A: Array = Book.of(Book.SLOTS[i0]); var mine := A.filter(func(a: Ability) -> bool: return a.classes.size() > 0); var lent := A.filter(func(a: Ability) -> bool: return a.classes.is_empty()); var cur: String = sh.last_i.get("power", S[i0]); if not A.any(func(a: Ability) -> bool: return a.id == cur): cur = A[0].id
	for g: Array in [[C.title + (" and " + Book.cls(Kinds.half()).title.to_lower() if Kinds.half() != "" else ""), mine], ["Lent by the Receiver", lent]]:
		if g[1].is_empty(): continue
		lv.add_child(Ui.text("label", g[0])); var f := flow(); lv.add_child(f)
		for a: Ability in g[1]:
			var no := Book.why_not(a.id); var b := tile(a.id, 60, S.has(a.id), no != ""); f.add_child(Ui.help(b, tip(a.id) + ("" if no == "" else " Needs: " + no + ".")))
			var see := func() -> void: sh.last_i["power"] = a.id; preview(sh, side, a.id, i0)
			b.focus_entered.connect(see); b.mouse_entered.connect(see); b.pressed.connect(func() -> void: see.call(); put(sh, i0, a.id)); if a.id == cur and sh.last_i.has("power"): v.get_parent().set_meta("f", b)
	lv.add_child(Ui.text("label", "Sets")); for j in 3:
		var q: Array = Book.sets()[j]; var w := Ui.hb(5); lv.add_child(w); var n := Ui.text("name", ["A", "B", "C"][j], false, Color.TRANSPARENT, 20); n.custom_minimum_size.x = 20; w.add_child(n)
		if q.is_empty(): w.add_child(Ui.grow(Ui.text("small", "Nothing kept")))
		else: var p := Ui.hb(2); w.add_child(Ui.grow(p)); for k: String in q[0]: if Book.has(k): p.add_child(Ui.icon(Book.raw(k).icon, 22))
		var u := Ui.button("Use", func() -> void: if Book.use_set(j): Sfx.play("ui_ok"); sh.folder("powers")); u.disabled = q.is_empty(); w.add_child(Ui.help(u, "Put these seven powers back, grown the way they were."))
		w.add_child(Ui.help(Ui.button("Keep", func() -> void: Book.keep_set(j); Sfx.play("ui_ok"); sh.folder("powers")), "Remember the seven powers you have now as set %s." % ["A", "B", "C"][j]))
	preview(sh, side, cur, i0)
static func put(sh: Shell, i: int, k: String) -> void:
	if Book.why_not(k) != "": Sfx.play("empty"); return
	Book.equip(i, "" if Book.slots()[i] == k else k); Sfx.play("ui_ok"); sh.last_i["power"] = k; sh.folder("powers")
static func preview(sh: Shell, side: VBoxContainer, k: String, i: int) -> void:
	Ui.clear(side); var a := Book.ab(k); var no := Book.why_not(k); var at: int = Book.slots().find(k); var top := Ui.hb(14); side.add_child(top); top.add_child(Ui.icon(a.icon, 84)); var t := Ui.vb(1); top.add_child(Ui.grow(t))
	t.add_child(Ui.text("heading", a.title, true, Color.TRANSPARENT, 26)); t.add_child(Ui.text("small", "%s.  %s" % [Book.SLOT_N[a.slot], Book.MODE_N[a.mode]], true, Ui.SODIUM)); t.add_child(Ui.text("small", price(a), true, Ui.BONE))
	var fl := Ui.vb(7); side.add_child(Ui.scroll(fl)); fl.add_child(Ui.text("body", a.text, true)); if a.rule != "": fl.add_child(Ui.text("body", "The catch: " + a.rule[0].to_lower() + a.rule.substr(1), true, Ui.ASH.lightened(.25), 17))
	if a.seen != "": fl.add_child(Ui.text("small", "A resident who watched would say they saw you " + a.seen + ".", true))
	var S := Book.slots(); if at < 0 and S[i] != "" and Book.raw(k).slot == Book.SLOTS[i]: fl.add_child(Ui.text("small", "Takes the place of %s." % Book.raw(S[i]).title, true, Ui.BONE))
	if a.branches.size():
		fl.add_child(Ui.text("label", "How it can grow. One of these at a time")); for j in a.branches.size():
			var B: Dictionary = a.branches[j]; var on := Book.branch(k) == j; var h := Ui.hb(12); fl.add_child(h); var x := Ui.vb(0); h.add_child(Ui.grow(x)); x.add_child(Ui.text("name", B.n, false, Ui.SODIUM if on else Color.TRANSPARENT, 21)); x.add_child(Ui.text("body", B.d, true, Color.TRANSPARENT, 16))
			var b := Ui.button("Undo" if on else "Grow it", func() -> void: if Book.set_branch(k, j): Sfx.play("skill"); sh.last_i["power"] = k; sh.folder("powers"), 92); b.disabled = no != "" or (not on and Book.branch(k) < 0 and Book.points() < 1); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(Ui.help(b, "Give the point back." if on else ("Uses one point. You can take it back whenever you like." if not b.disabled else "A point comes with every rank after the first.")))
	var use := Ui.button("Take it out" if at == i else ("Move it here" if at >= 0 else "Carry this"), func() -> void: put(sh, i, k)); use.disabled = no != "" or a.slot != Book.SLOTS[i]; side.add_child(Ui.help(use, "Needs: %s." % no if no != "" else "On %s." % Cfg.label(Powers.ACTS[i])))
	if no != "": side.add_child(Ui.text("small", "Needs: " + no, true, Ui.STAMP.lightened(.3)))
# ---- what you are: in the folder under Skills, and in the booth
static func about(v: VBoxContainer, c: String, small := false) -> void:
	var C := Book.cls(c); var z := 16 if small else 17; v.add_child(Ui.text("body", C.plays, true, Color.TRANSPARENT, z)); v.add_child(Ui.text("name", C.gauge.n, false, Color(C.tint).lightened(.2), 20)); v.add_child(Ui.text("body", C.gauge.d, true, Color.TRANSPARENT, z))
	for q: Dictionary in C.traits: v.add_child(Ui.text("name", q.n, false, Color.TRANSPARENT, 20)); v.add_child(Ui.text("body", q.d, true, Color.TRANSPARENT, z))
	v.add_child(Ui.text("name", "The trouble: " + str(C.flaw.n).to_lower(), true, Ui.STAMP.lightened(.3), 20)); v.add_child(Ui.text("body", C.flaw.d, true, Color.TRANSPARENT, z))
static func skills(sh: Shell, v: VBoxContainer) -> void:
	var k := Kinds.id(); var C := Book.cls(k); var h := Ui.hb(14); v.add_child(h); h.add_child(Ui.icon(C.icon, 84)); var a := Ui.vb(2); h.add_child(Ui.grow(a)); a.add_child(Ui.text("title", Kinds.title(), true, Color.TRANSPARENT, 30)); a.add_child(Ui.text("body", C.text, true, Color.TRANSPARENT, 17)); a.add_child(Ui.text("small", "The booth can make you something else. What you learned as this one is kept.", true)); about(v, k)
	v.add_child(Ui.text("label", "Three ways it can go")); for P: Dictionary in C.paths:
		var no := Kinds.why_not(k, P.id); var on: bool = Kinds.path().get("id", "") == P.id; var q := Ui.hb(12); v.add_child(q); var t := Ui.vb(0); q.add_child(Ui.grow(t)); t.add_child(Ui.text("name", P.n, false, Ui.SODIUM if on else Color.TRANSPARENT, 21)); t.add_child(Ui.text("body", P.d, true, Color.TRANSPARENT, 17)); if no != "": t.add_child(Ui.text("small", "Needs: " + no))
		var b := Ui.button("Go back" if on else "Become it", func() -> void: if Kinds.become(k, P.id): Sfx.play("skill"); sh.folder("skills"), 110); b.disabled = no != ""; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; q.add_child(Ui.help(b, "Be plain again." if on else "One way at a time. Ones you have paid for can be swapped freely."))
	v.add_child(Ui.text("label", "Half of something else")); if not Kinds.can_half(): v.add_child(Ui.text("body", "At rank 4 there is room for half of another class: its powers up to rank 4, and its standing rules at half strength.", true, Ui.ASH, 17)); return
	var f := flow(); v.add_child(f); for o: String in Book.ORDER:
		if o == k: continue
		var b := Button.new(); b.custom_minimum_size = Vector2(64, 64); b.add_child(Ui.at(Ui.icon(Book.cls(o).icon, 56), 4, 4, 4, 4)); if Kinds.half() == o: b.add_theme_stylebox_override("normal", Ui.edge(Color(Ui.SODIUM, .2), "bottom", Ui.SODIUM, 3))
		b.pressed.connect(func() -> void: Kinds.take_half(o); Sfx.play("ui_ok"); sh.folder("skills")); f.add_child(Ui.help(b, "Half %s. %s" % [Book.cls(o).title.to_lower(), Book.cls(o).text]))
## the booth's page: twelve pictures, then what the chosen one is like to be. Pointing at a power shows it on the figure.
static func booth(cr: Control) -> void:
	var opts: VBoxContainer = cr.opts; var r: Dictionary = cr.r; var k0 := Kinds.now(r.persona.get("kind", "human")); opts.add_child(Ui.text("body", "What you are. It decides how you play and nothing about how you look: any body, face and clothes go with any of these.", true, Color.TRANSPARENT, 16)); var f := flow(); opts.add_child(f)
	for k: String in Book.ORDER:
		var C := Book.cls(k); var b := Button.new(); b.custom_minimum_size = Vector2(82, 96); b.add_child(Ui.at(Ui.icon(C.icon, 66), 6, 2, 6, 24)); var l := Ui.text("tiny", C.title.replace("Dream Entity", "Dream"), false, Ui.BONE, 13); l.position = Vector2(0, 74); l.size = Vector2(82, 18); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l)
		if k == k0: b.add_theme_stylebox_override("normal", Ui.edge(Color(Ui.SODIUM, .2), "bottom", Ui.SODIUM, 3))
		b.pressed.connect(func() -> void: cr.push("kind"); r.persona.kind = k; cr.apply(); cr.refresh()); b.set_meta("says", C.title); f.add_child(Ui.help(b, "%s. %s" % [C.title, C.text]))
	var C := Book.cls(k0); opts.add_child(Ui.text("heading", C.title)); opts.add_child(Ui.text("body", C.text, true)); opts.add_child(Ui.text("label", "Its powers. Point at one to see it"))
	var g := flow(); opts.add_child(g); var d := Ui.text("body", "", true, Color.TRANSPARENT, 16); d.custom_minimum_size.y = 96; opts.add_child(d); var A: Array = Book.all().values().filter(func(a: Ability) -> bool: return k0 in a.classes); A.sort_custom(func(x: Ability, y: Ability) -> bool: return Book.SLOTS.find(x.slot) * 100 + x.rank < Book.SLOTS.find(y.slot) * 100 + y.rank)
	for a: Ability in A:
		var b := tile(a.id, 50); var see := func() -> void: d.text = "%s (%s%s). %s" % [a.title, str(Book.SLOT_N[a.slot]).to_lower(), ", rank %d" % a.rank if a.rank > 1 else "", a.text]; if a.clip != "": cr.stage.m.play(a.clip)
		b.focus_entered.connect(see); b.mouse_entered.connect(see); b.pressed.connect(see); g.add_child(b)
	d.text = "%s. %s" % [A[0].title, A[0].text]; about(opts, k0, true); opts.add_child(Ui.text("label", "Three ways it can go")); for P: Dictionary in C.paths: opts.add_child(Ui.text("name", P.n, false, Color.TRANSPARENT, 20)); opts.add_child(Ui.text("body", P.d, true, Color.TRANSPARENT, 16))
