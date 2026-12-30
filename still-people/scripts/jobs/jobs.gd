class_name Jobs
extends Node
## Keeps the pieces of work, shows them in the folder, and moves people between places that have no road.
var town: Town; var L: Array = []; var t := 0.0; var moving := false
func setup(tw: Town) -> void:
	town = tw; if L.is_empty(): for j: Job in [JobExtra.new(), JobAir.new(), JobFile.new(), JobDown.new()]: add_child(j); L.append(j)
	for j: Job in L: j.J = self; j.st = tw.st; j.town = tw; j.p = tw.p; j.level = tw.level
	if tw.st.stage() == "free" and not Game.rehearsal: for j: Job in L: j.setup()
func of(id: String) -> Job:
	for j: Job in L: if j.id == id: return j
	return null
func open() -> bool: return town != null and town.st.stage() == "free" and not Game.rehearsal
func now() -> Job: var j := of(str(Game.s.town.get("job", ""))) if open() else null; return j if j and j.on() else null
func asks(who: String) -> Array:
	var o := []; if open(): for j: Job in L: o += j.asks(who)
	return o
func calls() -> Array:
	var o := []; if open(): for j: Job in L: o += j.calls()
	return o
func _process(d: float) -> void:
	if not open() or town.p == null or not is_instance_valid(town.p) or get_tree().paused or town.st.talking or moving: return
	t -= d; if t > 0: return
	t = .25; for j: Job in L: j.tick(.25)
static func away(z: String) -> bool: return z.begins_with("pen_") or z.begins_with("stu_") or z.begins_with("low_")
## through a door that does not go where it goes
func go(mark: String, yaw := INF, snd := "door_open") -> void:
	if moving: return
	moving = true; var p := town.p; p.control = false; Sfx.play(snd, p.chest()); await town.st.ui.fade_to(1, .4); if not is_instance_valid(p): return
	p.moves.stand(); p.place(town.level.mark(mark) + Vector3.UP * .05, yaw if yaw != INF else town.level.yaw(mark)); p.zone = town.level.zone_at(p.global_position + Vector3.UP * .3); town.level.follow(p.global_position); await get_tree().create_timer(.25).timeout; p.control = true; moving = false; await town.st.ui.fade_to(0, .5)
## somebody is not about any more, or is again
func absent(id: String, gone: bool) -> void:
	var A: Array = Game.s.town.get_or_add("absent", []); if gone == A.has(id): return
	if gone: A.append(id)
	else: A.erase(id)
	if town.crowd and town.crowd.ready_: town.crowd.draw_up(); town.crowd.settle()
func wait(h: float) -> void:
	var dh := fposmod(h - town.hour(), 24.0); town.st.ui.close(); town.p.control = false; await town.st.ui.fade_to(1, .5); town.pass_time(dh); town.st.ui.hud.objective(town.st.obj()); await town.st.ui.fade_to(0, .8); town.p.control = true; Game.save()
# ---------------------------------------------------------------- the folder
func list(v: VBoxContainer) -> void:
	var A := L.filter(func(j: Job) -> bool: return j.q().st != "" or j.heard()); if A.is_empty(): return
	v.add_child(Ui.rule(Ui.STAMP, 1)); v.add_child(Ui.text("sub", "Other work", false, Ui.SODIUM)); for j: Job in A:
		var D := j.data(); var s: String = j.q().st; var b := Ui.entry(D.n, func() -> void: plan(j.id), 20, Game.s.town.get("job", "") == j.id); var h := Ui.hb(14); b.custom_minimum_size.x = 190; h.add_child(b); var x: String = D.ends[j.how()] if s == "done" else (j.obj() if s == "on" else D.lead); var l := Ui.text("body", x, true, Ui.ASH if s == "done" else Ui.BONE, 16); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(Ui.grow(l)); v.add_child(Ui.help(h, "Open it: what is known, the ways it could go, what you are carrying, and when to start."))
## the page before you go: everything known, everything carried, and the hour
func plan(id: String) -> void:
	var j := of(id); var D := j.data(); var ui := town.st.ui; var c := Ui.Sheet.new("FORM 44", "", load("res://assets/tex/ui_desk.webp")); var m := Ui.hb(26); c.add_child(Ui.at(m, 40, 40, 120, 44)); var a := Ui.vb(6); a.size_flags_stretch_ratio = 1.35; m.add_child(Ui.scroll(Ui.grow(a))); (a.get_parent() as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL; (a.get_parent() as Control).size_flags_stretch_ratio = 1.35; var b := Ui.vb(7); m.add_child(Ui.scroll(Ui.grow(b))); (b.get_parent() as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a.add_child(Ui.text("title", D.n, true, Color.TRANSPARENT, 34)); a.add_child(Ui.text("small", D.by, true, Ui.SODIUM, 15)); a.add_child(Ui.rule(Ui.STAMP, 2)); if D.order != "": a.add_child(Ui.text("sub", "“%s”" % D.order, true))
	a.add_child(Ui.text("body", D.about, true)); a.add_child(Ui.text("label", "What you know", false, Ui.SODIUM, 16)); var F := j.facts(); var n := 0
	for f: Array in F: if j.knows(f[0]): n += 1; a.add_child(Ui.text("body", "•  " + f[1], true, Color.TRANSPARENT, 16))
	if n < F.size(): a.add_child(Ui.text("small", "%s left to find out. Asking about, looking and staying up late all count." % ("Everything is" if n == 0 else "%d thing%s" % [F.size() - n, "s are" if F.size() - n > 1 else " is"]), true, Ui.ASH))
	a.add_child(Ui.text("label", "How it ended" if j.done() else "Ways it could go", false, Ui.SODIUM, 16)); if j.done(): a.add_child(Ui.text("body", D.ends[j.how()], true))
	else: for w: Array in j.ways():
		var h := Ui.hb(10); a.add_child(h); var k := Ui.text("heading", w[0], true, Ui.BONE if w[2] else Ui.ASH, 19); k.custom_minimum_size.x = 118; k.size_flags_vertical = 0; h.add_child(k); var wv := Ui.vb(0); h.add_child(Ui.grow(wv)); wv.add_child(Ui.text("body", w[1], true, Ui.BONE if w[2] else Ui.ASH, 16)); wv.add_child(Ui.text("small", "Open to you" if w[2] else "Not yet: " + w[3], true, Ui.SODIUM if w[2] else Ui.STAMP.lightened(.25), 14))
	b.add_child(Ui.text("label", "Going with you", false, Ui.SODIUM, 16)); b.add_child(Ui.text("body", "In hand: %s. Health %d of %d." % [Game.ITEMS[Game.s.weapon].n, town.p.hp, town.p.max_hp], true, Color.TRANSPARENT, 16)); var S := Ui.hb(4); b.add_child(S); var none := true
	for s: String in Book.slots(): if s != "": none = false; S.add_child(Ui.help(Ui.icon(Book.raw(s).icon, 34), "%s. %s" % [Book.ab(s).title, Book.ab(s).text]))
	if none: b.add_child(Ui.text("small", "No abilities carried.", false, Ui.ASH))
	b.add_child(Ui.help(Ui.button("Change abilities", func() -> void: ui.folder("powers")), "Opens Powers. What you put in the seven slots there is what you will have.")); b.add_child(Ui.help(Ui.button("Change what you hold", func() -> void: ui.folder("things")), "Opens Belongings. Choose a weapon to take it in your hand."))
	b.add_child(Ui.text("label", "When", false, Ui.SODIUM, 16)); b.add_child(Ui.text("body", "It is day %d, %s." % [Game.s.day, Town.clock(town.hour())], true, Color.TRANSPARENT, 16)); var safe: bool = town.roam() and not Jobs.away(town.p.zone) and not town.supper.on and town.p.state == "move" and get_tree().get_nodes_in_group("foe").all(func(x: Node) -> bool: return not x is NPC or x.dead or x.mind == "routine")
	if not j.done():
		if safe: for w: Array in j.whens(): b.add_child(Ui.help(Ui.button(w[0], func() -> void: wait(w[1])), "Hours pass at once. Anything booked for those hours goes ahead without you."))
		elif not Jobs.away(town.p.zone): b.add_child(Ui.text("small", "You cannot sit and wait just now.", true, Ui.ASH))
		if j.on() and Game.s.town.get("job", "") != id: b.add_child(Ui.help(Ui.button("Follow this one", func() -> void: Game.s.town.job = id; ui.close(); ui.hud.objective(town.st.obj())), "The line at the top of the screen and the marks on the map will be about this."))
		elif j.on(): b.add_child(Ui.help(Ui.button("Go now", func() -> void: ui.close(); ui.hud.objective(town.st.obj())), "Puts the folder away. The map is already marked."))
		if j.on() and Game.s.town.get("job", "") == id: b.add_child(Ui.help(Ui.button("Put it aside", func() -> void: Game.s.town.job = ""; ui.close(); ui.hud.objective(town.st.obj())), "It stays in the folder, and nothing about it changes."))
	b.add_child(Ui.button("Back to the folder", func() -> void: ui.folder("contract"))); ui.show_(c, "plan", func() -> void: ui.folder("contract"))
