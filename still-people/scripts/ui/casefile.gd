class_name CaseFile
extends RefCounted
## One open folder on the desk. Left leaf: whose case, where, and the one thing to do. Right leaf: what is known, the ways in, getting ready, and what it costs.
## What the Receiver says is kept apart from what you have seen for yourself. They are not the same thing.
const LEAVES := ["Evidence", "Approaches", "Preparation", "Outcome"]
## every case the folder can show, in one shape: id, no, name, place, now, status, person or rec, claim, sure, clues, left, ways, whens, gain, cost, ended, job
static func all(sh: Shell) -> Array:
	var st: Story = sh.main.story; var s: String = Game.s.stage; var o := []; var free := s in ["dawn", "free"]
	if s in ["weller", "office", "call", "nine"]:
		var W := []; if s == "nine": for q: Array in [["chair", "Mint door", "The folding chair receipt"], ["postcard", "Violet door", "The postcards"], ["parcel", "Orange door", "The undeliverable parcel"]]: W.append([q[1], q[2] + ".", true, "", Game.has(q[0])])
		if s == "weller": for q: Array in [["Unseen", "He counts what is in the light. Bunks and wardrobes are not.", ""], ["A lie", "The block microphone is in the officers' room. He does what it says.", "forty"], ["The register", "Somebody has been left off the count." if not Game.flag("pen_reg") else "The man who does the counting has never been counted.", "self"], ["By hand", "He is made of something. It can be hit.", "dead"]]: W.append([q[0], q[1], true, "", q[2] != "" and str(Game.s.flags.get("pen_count", "")) == q[2]])
		o.append({id = "main", no = "00", name = {weller = "Ten past two", nine = "Three number nines"}.get(s, "First evening"), place = "Weller County Correctional" if s == "weller" else "Alder Street, Carbon Hill", now = st.obj(), status = "Open", rec = Game.s.recipe, claim = {weller = "", nine = "There is one number nine on Alder Street. Tell me who lives there.", call = "Somebody will ring."}.get(s, ""), sure = {weller = "You woke in a cell that was not there the day before. The officers count at ten past two.", nine = "Three houses on the street carry the number nine. Each has something in it that proves who lives there."}.get(s, "The Address Office takes people on. The counter is staffed at night."), clues = [], left = 0, ways = W, whens = [], gain = "", cost = "", ended = ""})
	if s == "jubilee" or (free and Game.s.ending != ""):
		var C: Dictionary = Contracts.D.jubilee; var W := []; var n := Game.count("transfers"); for i in 3: W.append([C.ways[i][0], C.ways[i][1] + (" Bus transfers found: %d of 3." % n if i == 2 and not free else (" Signed in with the scorekeeper." if i == 1 and Game.flag("signed") else "")), true, "", Game.s.ending == ["fight", "perform", "returned"][i]])
		o.append(_con(C, "jubilee", st.obj() if not free else "", W, C.ends.get(Game.s.ending, "") if free else ""))
	if free and (Game.flag("supper_on") or Game.s.closed.has("supper")):
		var C: Dictionary = Contracts.D.supper; var e: String = Game.s.closed.get("supper", ""); var X := [" You have a card." if Game.has("invitation") else "", " Mr Fenn has explained it." if Game.flag("fenn_honest") else "", "", (" You know who to ring. " + ("Inez will hold the line." if Game.flag("inez_line") else "Nobody can hold the line yet.")) if Game.flag("knows_dolly") else ""]; var W := []; for i in 4: W.append([C.ways[i][0], C.ways[i][1] + X[i], true, "", ["toast", "reel", "fight", "called"][i] == e])
		o.push_front(_con(C, "supper", st.obj() if e == "" else "", W, C.ends.get(e, "")))
	if s == "free" and not Game.rehearsal:
		var cur: String = Game.s.town.get("job", ""); var J := []; for j: Job in st.town.jobs.L: if j.q().st != "" or j.heard(): J.append(_job(st.town, j))
		J.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _rank(a, cur) < _rank(b, cur)); o = J.filter(func(q: Dictionary) -> bool: return q.status != "Closed") + o + J.filter(func(q: Dictionary) -> bool: return q.status == "Closed")
		if not Game.flag("filed"): o.push_front({id = "main", no = "--", name = "No fixed address", place = "Carbon Hill, Ohio", now = "See June Pike at the Address Office when you want a contract.", status = "Open", person = "june", claim = "", sure = "Nothing is asked of you. The town is open: homes, shops, errands and whatever happens at night. Contract 01 starts when you tell June Pike you will take it.", clues = [], left = 0, ways = [], whens = [], gain = "", cost = "", ended = ""})
	if o.is_empty(): o.append({id = "main", no = "--", name = "Between contracts", place = "Carbon Hill, Ohio", now = st.obj(), status = "Open", person = "receiver", claim = "I have more work. Pick up any telephone.", sure = "Nothing is due.", clues = [], left = 0, ways = [], whens = [], gain = "", cost = "", ended = ""})
	return o
static func _rank(q: Dictionary, cur: String) -> int: return 0 if q.id == cur else {Open = 1, Lead = 2}.get(q.status, 3)
static func _con(C: Dictionary, id: String, now: String, W: Array, ended: String) -> Dictionary:
	return {id = id, no = C.no, name = C.name, place = C.rows[0][1], now = now, status = "Closed" if ended != "" else "Open", person = C.person, claim = C.order, sure = C.note, clues = C.rows.slice(1).map(func(r: Array) -> String: return "%s: %s" % [r[0], r[1]]), left = 0, ways = W, whens = [], gain = "Points to spend, a borrowed law, and a line on your record.", cost = "What the street sees you do, it will repeat.", ended = ended}
static func _job(tw: Town, j: Job) -> Dictionary:
	var D := j.data(); var s: String = j.q().st; var F := j.facts(); var K := F.filter(func(f: Array) -> bool: return j.knows(f[0])); var W := j.ways().map(func(w: Array) -> Array: return [w[0], w[1], w[2], w[3], false])
	return {id = j.id, no = "", name = D.n, place = D.get("place", "Carbon Hill"), now = j.obj() if s == "on" else ("" if s == "done" else D.lead), status = {on = "Open", done = "Closed"}.get(s, "Lead"), person = D.get("person", ""), rec = Locals.recipe(D.face) if D.has("face") else (Game.s.recipe if D.get("me", false) else {}), claim = D.order, by = D.by, sure = D.about if s != "" else "", clues = K.map(func(f: Array) -> String: return f[1]), left = F.size() - K.size(), ways = W if s != "" else [], whens = j.whens() if s == "on" else [], gain = "One skill point, and practice in what you are.", cost = "It can end only once. Whoever it touches will remember which way it went.", ended = D.ends[j.how()] if s == "done" else "", job = j}
# ---------------------------------------------------------------- the page
static func page(sh: Shell, v: VBoxContainer) -> void:
	var A := all(sh); var cur: String = sh.last_i.get("case", A[0].id); var q: Dictionary = A[0]; for x: Dictionary in A: if x.id == cur: q = x
	var h := Ui.hb(18); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(h); var ix := index(h, "Case files"); var isc: Control = ix.get_parent()
	for x: Dictionary in A: var b := slip(x.name, func() -> void: sh.last_i["case"] = x.id; sh.folder("contract"), x.id == q.id); ix.add_child(Ui.help(b, "%s.  %s" % [x.status, x.now if x.now != "" else x.ended])); if x.id == q.id: sh.set_meta("casebtn", b)
	var S := spread(h); _left(sh, S[0], q); _right(sh, S[1], q)
	var row := Ui.hb(8); v.add_child(row); var sp := Control.new(); sp.custom_minimum_size.x = isc.custom_minimum_size.x + 10; row.add_child(sp); _acts(sh, row, q)
## an open folder, and its two leaves to write on
static func spread(h: BoxContainer) -> Array:
	var f := TextureRect.new(); f.texture = load("res://assets/tex/ui_folder.webp"); f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.stretch_mode = TextureRect.STRETCH_SCALE; f.size_flags_vertical = Control.SIZE_EXPAND_FILL; h.add_child(Ui.grow(f)); return [_leaf(f, .075, .468), _leaf(f, .548, .935)]
static func index(h: BoxContainer, t: String, w := 218.0) -> VBoxContainer:
	var ix := Ui.vb(4); var sc := Ui.scroll(ix); sc.size_flags_horizontal = 0; sc.custom_minimum_size.x = w * minf(Cfg.v.text, 1.15); h.add_child(sc); ix.add_child(_plate(Ui.text("label", t))); return ix
static func slip(t: String, fn: Callable, on := false, z := 18) -> Button:
	var b := Ui.entry(t, fn, z, on); b.add_theme_stylebox_override("normal", Ui.edge(Color(Ui.NIGHT, .94) if not on else Color("#4a3a1f"), "left", Ui.SODIUM if on else Ui.GREEN, 7 if on else 4, 8)); return b
static func paper_tab(t: String, on: bool, fn: Callable) -> Button:
	var b := Ui.button(t, fn, 0, true); b.custom_minimum_size.y = 34; b.button_pressed = on; b.add_theme_font_size_override("font_size", Ui.fs(16)); b.add_theme_stylebox_override("normal", Ui.cut(Ui.edge(Color("#d9cba9"), "bottom", Color(Ui.TYPE, .5), 2, 3))); b.add_theme_stylebox_override("hover", Ui.cut(Ui.edge(Color("#f7eed6"), "bottom", Ui.STAMP, 3, 3))); b.add_theme_stylebox_override("pressed", Ui.cut(Ui.flat(Color("#3f5b4f"), Color.TRANSPARENT, 0, 3))); b.add_theme_stylebox_override("hover_pressed", Ui.cut(Ui.flat(Color("#3f5b4f"), Color.TRANSPARENT, 0, 3)))
	for k in ["font_color", "font_hover_color", "font_focus_color"]: b.add_theme_color_override(k, Ui.TYPE)
	b.add_theme_stylebox_override("focus", Ui._focus(Ui.STAMP)); return b
static func _plate(c: Control) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Ui.flat(Color(Ui.NIGHT, .94), Color.TRANSPARENT, 0, 10)); p.add_child(c)
	return p
static func _leaf(f: Control, a: float, b: float) -> VBoxContainer:
	var v := Ui.vb(8); f.add_child(v); v.anchor_left = a; v.anchor_right = b; v.anchor_top = .125; v.anchor_bottom = .925; for k in ["left", "right", "top", "bottom"]: v.set("offset_" + k, 0)
	return v
static func ink(role: String, t: String, wrap := true, c := Ui.TYPE, z := 0) -> Label: return Ui.text(role, t, wrap, c, z)
static func cap(t: String) -> Label: return ink("label", t, false, Color("#3f5b4f"))
static func _left(sh: Shell, v: VBoxContainer, q: Dictionary) -> void:
	var top := Ui.hb(14); v.add_child(top); var P: Dictionary = People.get_(q.get("person", "")) if q.get("person", "") != "" else {}; var rec: Dictionary = q.get("rec", {}); if P.size() and P.rec != "": rec = Cast.get_(P.rec)
	if rec.size(): var ph := sh.portrait(rec, Vector2(104, 130), Color("#4a4f48"), .35); ph.rotation = -.025; top.add_child(ph)
	else: var ph := PanelContainer.new(); ph.add_theme_stylebox_override("panel", Ui.flat(Ui.NIGHT, Color.TRANSPARENT, 0, 6)); ph.size_flags_vertical = 0; ph.add_child(Ui.icon("receiver" if q.get("person", "") == "receiver" else "class_human", 92)); top.add_child(ph)
	var n := Ui.vb(3); top.add_child(Ui.grow(n)); if q.no != "" and q.no != "--": n.add_child(cap("Contract " + q.no))
	else: n.add_child(cap("Case"))
	var big: bool = (q.name as String).length() > 20; n.add_child(ink("heading", q.name, true, Ui.TYPE, 21 if big else 25)); n.add_child(ink("body", q.place, true, Ui.TYPE2, 17)); n.add_child(Ui.Mark.new({Open = "Open", Closed = "Closed", Lead = "Not begun"}[q.status], Ui.STAMP if q.status != "Closed" else Color("#3f5b4f"), 17, -.05))
	var body := Ui.vb(7); v.add_child(Ui.scroll(body)); body.add_child(Ui.rule(Color(Ui.TYPE, .45), 2))
	if q.now != "": body.add_child(cap("Current objective" if q.status != "Lead" else "Where it starts")); body.add_child(ink("sub", q.now, true, Ui.TYPE, 19))
	if q.ended != "": body.add_child(cap("How it ended")); body.add_child(ink("sub", q.ended, true, Ui.TYPE, 19))
	if q.claim != "": # a slip of other paper, pinned on: this part is only what you were told
		var s := PanelContainer.new(); var bx := Ui.edge(Color("#cfdbe6"), "left", Ui.CRT, 6, 10); bx.set_content_margin_all(10); bx.content_margin_left = 16; s.add_theme_stylebox_override("panel", bx); var sv := Ui.vb(3); s.add_child(sv); sv.add_child(ink("label", "The Receiver claims", false, Color("#2f4a68"))); sv.add_child(ink("doc", "“%s”" % q.claim, true, Color("#1f2c3a"), 18)); sv.add_child(ink("small", "Told by telephone. Nobody has checked it.", true, Color("#3d5672"))); body.add_child(s)
	elif q.has("by"): body.add_child(ink("small", q.by, true, Ui.TYPE2))
static func _right(sh: Shell, v: VBoxContainer, q: Dictionary) -> void:
	var lf: int = sh.last_i.get("leaf", 0); var t := HFlowContainer.new(); t.add_theme_constant_override("h_separation", 3); t.add_theme_constant_override("v_separation", 3); v.add_child(t)
	for i in LEAVES.size():
		var b := paper_tab(LEAVES[i], i == lf, func() -> void: sh.last_i["leaf"] = i; sh.folder("contract")); t.add_child(Ui.help(b, ["What you have seen for yourself, and what you have found out.", "The ways it could go, and what each still needs.", "What you are taking, and when you leave.", "What it is worth, and what it will cost."][i]))
	var b := Ui.vb(8); v.add_child(Ui.scroll(b)); match lf:
		0:
			b.add_child(cap("Confirmed")); b.add_child(ink("body", q.sure if q.sure != "" else "Nothing yet. You have only been told where to start.", true)); b.add_child(cap("Clues you have found")); if (q.clues as Array).is_empty(): b.add_child(ink("body", "None yet.", true, Ui.TYPE2))
			for i in q.clues.size(): var h := Ui.hb(10); b.add_child(h); h.add_child(Ui.tag(ink("body", "%d" % (i + 1), false, Ui.STAMP))); h.add_child(Ui.grow(ink("doc", q.clues[i], true, Ui.TYPE, 17)))
			if q.left > 0: b.add_child(ink("small", "%s to find out. Ask about, look around, and stay up late." % ("One more thing" if q.left == 1 else "%d more things" % q.left), true, Ui.TYPE2))
		1:
			if (q.ways as Array).is_empty(): b.add_child(ink("body", "You do not know enough to have a plan.", true, Ui.TYPE2))
			for w: Array in q.ways:
				var h := Ui.hb(10); b.add_child(h); var bx := Tick.new(2 if w[4] else (1 if w[2] else 0)); h.add_child(bx); var x := Ui.vb(1); h.add_child(Ui.grow(x)); x.add_child(ink("heading", w[0], true, Ui.TYPE, 20)); x.add_child(ink("body", w[1], true, Ui.TYPE, 17)); x.add_child(ink("small", "Done this way" if w[4] else ("Open to you" if w[2] else "Not yet. Needs " + w[3] + "."), true, Color("#3f5b4f") if w[2] or w[4] else Color("#8a2a20")))
		2: _ready(sh, b, q)
		3:
			if q.ended != "": b.add_child(cap("Filed as")); b.add_child(ink("doc", q.ended, true))
			b.add_child(cap("What it is worth")); b.add_child(ink("body", q.gain if q.gain != "" else "Nobody has said.", true)); b.add_child(cap("What it will cost")); b.add_child(ink("body", q.cost if q.cost != "" else "Nobody has said.", true)); var W: Array = (Game.s.witnesses as Array).slice(-2); if W.size(): b.add_child(cap("People already talking")); for w: Dictionary in W: b.add_child(ink("body", "%s saw %s, %s." % [Game.named(w), w.look, w.act], true, Ui.TYPE, 17))
static func _ready(sh: Shell, b: VBoxContainer, q: Dictionary) -> void:
	var p: Player = sh.main.player; b.add_child(cap("In hand")); var h := Ui.hb(12); b.add_child(h); var pic := PanelContainer.new(); pic.add_theme_stylebox_override("panel", Ui.flat(Ui.NIGHT, Color.TRANSPARENT, 0, 2)); pic.add_child(sh._item_icon(Game.s.weapon, 58)); h.add_child(pic); var x := Ui.vb(0); x.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(Ui.grow(x)); x.add_child(ink("item", Game.ITEMS[Game.s.weapon].n, true)); x.add_child(ink("body", "Health %d of %d" % [p.hp, p.max_hp], true, Ui.TYPE2, 17))
	b.add_child(cap("Abilities")); var S := HFlowContainer.new(); S.add_theme_constant_override("h_separation", 4); S.add_theme_constant_override("v_separation", 4); b.add_child(S); var n := 0; for s: String in Book.slots(): if s != "": n += 1; S.add_child(Ui.help(Ui.icon(Book.raw(s).icon, 44), "%s. %s" % [Book.ab(s).title, Book.ab(s).text]))
	if n == 0: b.add_child(ink("body", "None carried.", true, Ui.TYPE2))
	if q.status != "Open": return
	b.add_child(cap("Leaving")); b.add_child(ink("body", "It is day %d, %s." % [Game.s.day, Town.clock(Game.s.hour)], true, Ui.TYPE, 17)); if (q.whens as Array).is_empty(): return
	if not safe(sh): b.add_child(ink("small", "You cannot sit and wait just now.", true, Color("#8a2a20"))); return
	var o := OptionButton.new(); o.custom_minimum_size.y = 40; o.tooltip_text = "Departure time"; o.add_item("Leave now"); for w: Array in q.whens: o.add_item(w[0])
	o.selected = mini(int(sh.last_i.get("when_" + q.id, 0)), o.item_count - 1); o.item_selected.connect(func(i: int) -> void: sh.last_i["when_" + q.id] = i); b.add_child(Ui.help(o, "When you set out. Waiting passes the hours at once; anything booked for them goes ahead without you."))
static func safe(sh: Shell) -> bool: var tw: Town = sh.main.story.town; return tw.roam() and not Jobs.away(tw.p.zone) and not tw.supper.on and tw.p.state == "move" and tw.get_tree().get_nodes_in_group("foe").all(func(x: Node) -> bool: return not x is NPC or x.dead or x.mind == "routine")
## one thing to press, and four small ones
static func _acts(sh: Shell, row: HBoxContainer, q: Dictionary) -> void:
	var hud: Hud = sh.hud; var st: Story = sh.main.story; var j: Job = q.get("job"); var here: bool = j != null and Game.s.town.get("job", "") == q.id
	if q.status != "Closed":
		var b := Ui.primary({Lead = "Follow the lead"}.get(q.status, "Begin investigation" if j != null and not here else "Continue investigation"), func() -> void:
			var i: int = sh.last_i.get("when_" + q.id, 0) if (q.whens as Array).size() and safe(sh) else 0; if j != null and j.on(): Game.s.town.job = q.id
			sh.last_i.erase("when_" + str(q.id)); if i > 0: st.town.jobs.wait(q.whens[i - 1][1]); return
			sh.close(); hud.goal = ""; hud.objective(st.obj() if q.status == "Open" else q.now), 236); row.add_child(Ui.help(b, "Puts the folder away and marks this case on the map and at the top of the screen." if q.status == "Open" else "Puts the folder away and keeps this at the top of the screen."))
		sh.set_meta("casego", b)
	row.add_child(Ui.help(Ui.button("Review evidence", func() -> void: sh.last_i["leaf"] = 0; sh.folder("contract"), 0, false, ""), "Turns the right-hand leaf to what you know.")); row.add_child(Ui.help(Ui.button("Change equipment", func() -> void: sh.folder("things")), "Opens Belongings. Powers has its own tab."))
	if here and j != null and j.on(): row.add_child(Ui.help(Ui.button("Track later", func() -> void: Game.s.town.job = ""; hud.objective(st.obj()); sh.folder("contract")), "It stays in the folder. Nothing about it changes."))
	if sh.where == "plan" or sh.last_i.get("case", "") != "": row.add_child(Ui.help(Ui.button("Return to contracts", func() -> void: sh.last_i.erase("case"); sh.last_i["leaf"] = 0; sh.folder("contract")), "Back to whichever case you are on."))
	if Game.rehearsal: row.add_child(Ui.button("End the rehearsal", func() -> void: sh.close(); st.end_rehearsal()))
class Tick extends Control: # empty box, open box with a dot, box with a cross through it: not yet, open, done
	var s := 0
	func _init(x: int) -> void: s = x; custom_minimum_size = Vector2(24, 26); mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var r := Rect2(1, 4, 20, 20); draw_rect(r, Ui.TYPE if s > 0 else Color(Ui.TYPE, .5), false, 2); if s == 2: draw_line(r.position + Vector2(3, 3), r.end - Vector2(3, 3), Ui.STAMP, 3.5); draw_line(Vector2(r.end.x - 3, r.position.y + 3), Vector2(r.position.x + 3, r.end.y - 3), Ui.STAMP, 3.5)
		elif s == 1: draw_circle(r.get_center(), 5, Color("#3f5b4f"))
