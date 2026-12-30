extends "res://tests/story.gd"
## Shops, machines, drawers and things that happen by themselves. errand.tscn <dir> shops | events | missed
var tw: Town; var C: Crowd; var H: Happenings
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Second Shift"]; await main.new_game(); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}; for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.legend = "The Second Shift"; Game.s.hour = 10.0; st.go("free"); tw = st.town; C = tw.crowd; H = tw.happen; while not C.ready_ or CharacterModel.made.size() < 80: await get_tree().process_frame
	await call(args[1]); finish()
func at_day(d: int, h: float) -> void: Game.s.day = d + (1 if h >= 24 else 0); Game.s.hour = fposmod(h, 24.0); tw.mem().hap_t = d * 24.0 + h; C.settle(); await secs(1.2)
func find_(label: String) -> Usable:
	for u: Variant in st.props: if is_instance_valid(u) and u.ok() and label in u.label(): return u
	return null
func tap(label: String, picks := []) -> bool:
	var best: Usable = null; for u: Variant in st.props: if is_instance_valid(u) and u.ok() and label in u.label() and (best == null or u.global_position.distance_to(p.global_position) < best.global_position.distance_to(p.global_position)): best = u
	if best == null: return false
	ui.picks = picks; best.use(); await secs(1.0); return true
func shops() -> void:
	await at_day(1, 11.0); Game.give("coin", 60, true); var open_ := 0
	for k: String in Errands.SHOPS:
		p.place(.08 * Vector3.UP + m(Errands.SHOPS[k].at), 0); await secs(.6); var id := tw.errands.keeper(k); open_ += 1 if id != "" else 0; var n := Game.count("coin"); var had: Dictionary = Game.s.items.duplicate(); var dec: Dictionary = tw.den.own().duplicate(); p.hp = 40
		if id != "" and k != "bank": ok(await tap("Speak to the counter", [0, 9]), "%s: %s serves" % [k, id]); await secs(1.0); ok(Game.count("coin") < n and (Game.s.items != had or tw.den.own() != dec or p.hp > 40 or k == "press"), "%s: paid %d and got it" % [k, n - Game.count("coin")])
		else: print("%s: counter %s" % [k, id])
		if true: p.yaw = main.level.yaw(Errands.SHOPS[k].at); await secs(.4); await shot("shop_" + k)
	ok(open_ >= 7, "%d of %d shops staffed at eleven" % [open_, Errands.SHOPS.size()]); await secs(.5)
	p.place(m("bank_stand"), 0); await secs(.5); var c0 := Game.count("coin"); if tw.errands.keeper("bank") != "": await tap("counter", [0]); ok(tw.mem().account.sum == 5 and Game.count("coin") == c0 - 5, "five paid in"); Game.s.day += 3; await secs(.5); tw.mem().account.day = Game.s.day - 3; await secs(.6); await tap("counter", [1]); ok(Game.count("coin") > c0, "interest: %d" % (Game.count("coin") - c0))
	await at_day(1, 11.0); var got := 0; for q: Array in Errands.HOLDS: p.place(main.level.off(q[0], Vector3(q[1] * .5, .1, q[2] * .5)), 0); await secs(.15); if await tap("Look in the " + q[3]): got += 1
	ok(got == Errands.HOLDS.size(), "went through %d of %d drawers" % [got, Errands.HOLDS.size()]); ok(tw.errands.today("rummaged").size() == got, "and each is empty until tomorrow")
	var seen_ := 0; for u: Variant in st.props.duplicate(): if is_instance_valid(u) and u.label() == "Look closer": u.use(); seen_ += 1; await secs(.12)
	ok(seen_ == Errands.SIGNS.size(), "%d addresses have something to notice, of %d" % [seen_, Errands.SIGNS.size()]); await secs(.5); ok(tw.mem().noticed.size() >= seen_ - 2, "noticed %d" % tw.mem().noticed.size())
	Game.witness("A tester", "testing"); var w: int = Game.s.witnesses.size(); p.place(m("suds_wash1"), 0); await secs(.3); await tap("Wash what"); await secs(3.5); ok(Game.s.witnesses.size() == w - 1, "the wash takes a witness's word away"); p.place(m("diner_juke"), 0); ok(await tap("Put a record on"), "the jukebox plays")
	p.place(m("arcade_in"), 0); await secs(.3); await tap("Put a coin in"); ok(ui.where == "cabinet", "the machine takes a coin"); var g: Cabinet = ui.screen; var tt := 0.0
	while is_instance_valid(g) and not g.done_ and tt < 14: # play it: go to the lowest passenger that isn't a hat
		var best: Dictionary = {}; for q: Dictionary in g.things: if not q.bad and (best.is_empty() or q.y > best.y): best = q
		g.bot = 0.0 if best.is_empty() else clampf((best.x - g.x) * .3, -1, 1); g.bot = .001 if g.bot == 0 else g.bot; await get_tree().process_frame; tt += get_process_delta_time(); if tt > 7 and tt < 7.1: await shot("cabinet")
	var sc := g.score if is_instance_valid(g) else 0; ok(sc > 100, "scored %d in %.0f s" % [sc, tt]); if is_instance_valid(g): g.leave()
	await secs(.5); ok(ui.screen == null and int(tw.mem().hi) == sc, "score kept"); await tap("noticeboard"); await secs(.5)
func events() -> void:
	Game.give("coin", 40, true); Game.give("nails", 10, true); tw.mem().since = 1; var W := {move = 1, league = 3, party = 5, birthday = 6, sale = 9, broke = 4, argue = 4, phone = 7}
	for e: String in W:
		var q: Dictionary = Happenings.E[e]; var h: float = q.h[0] + .75; var d: int = W[e]; Game.s.day = d; var mk := H.at(e, d); await at_day(d, h); p.place(main.level.off(mk, Vector3(1.6, .1, 4.5 if e != "league" else 0)), main.level.yaw(mk)); await secs(1.5); C._bodies(true); await secs(4.0); ok(H.on(e), "%s is on" % e)
		var here_ := 0; for id: String in q.cast: var r: Dictionary = C.R[id]; if r.pos.distance_to(m(mk)) < 14: here_ += 1
		if q.cast.size(): ok(here_ >= mini(q.cast.size() - 2, 5), "%s: %d of %d came" % [e, here_, q.cast.size()])
		var v := m(mk) - p.global_position; p.yaw = atan2(-v.x, -v.z); await secs(.4); await shot(e)
		match e:
			"move": for i in 3: await tap("Carry a box in")
			"league": ok(await tap("Put money on it", [H.winner(d)]), "bet placed")
			"broke": await tap("Lend a hand", [1])
			"party": await tap("Join in"); await secs(3)
			"birthday": await tap("Put something in the card", [0])
			"argue": await tap("Say something", [2])
			"sale": var n := Game.count("coin"); ok(await tap(" coins"), "bought something off the lawn"); ok(Game.count("coin") < n, "paid for it")
			"phone": ok(st.ring_at == "com_phone", "it is ringing"); ui.picks = [1]; p.place(m("com_phone"), 0); await secs(.2); await tap("Answer", [1]); await secs(1)
		if e not in ["league", "sale"]: ok(H.state(e, d) not in ["", "seen", "missed", "watched"], "%s ended: %s" % [e, H.state(e, d)])
		await secs(.4); if e == "league": var n := Game.count("coin"); tw.pass_time(3.0); await secs(1.5); ok(Game.count("coin") == n + 8, "the league paid out")
	await at_day(9, 20.0); p.place(main.level.off("mill_yard", Vector3(1.4, .1, 1.4)), 0); await secs(1.0); C._bodies(true); await secs(1.0); ok(H.on("lost"), "Frank is missing"); var f: NPC = C.R.frank.n; ok(f != null, "and he is at the mill"); if f: ui.picks = [0]; C.chat(f, "frank"); await secs(2.5); await shot("frank"); ok(H.state("lost", 9) == "found", "found"); tw.pass_time(1.2); await secs(1); ok(C.R.frank.pos.distance_to(m("b13_porch")) < 9 or not C.R.frank.at, "on his way home")
	p.place(main.level.off("mill_yard2", Vector3(3, .1, 14)), 0); await at_day(12, 25.0); await secs(1.0); C._bodies(true); var v := m("mill_yard2") - p.global_position; p.yaw = atan2(-v.x, -v.z); await secs(1.5); await shot("meet"); var pts: int = Game.s.points; await secs(9.5); ok(H.state("meet", 12) == "watched" and Game.s.points == pts + 1, "watched the quiet ones: " + H.state("meet", 12)); print("news ", Game.s.news.map(func(q: Dictionary) -> String: return q.head))
func missed() -> void: # stay in and let a fortnight go by
	tw.mem().since = 1; await at_day(1, 6.0); p.place(m("orchard_n"), 0); for i in 14 * 6: tw.pass_time(4.0); await secs(.55 if i < 60 else .52)
	var B := H.book(); print("book ", B); var kinds := {}; for k: String in B: kinds[k.get_slice("@", 0)] = B[k]
	ok(kinds.size() == Happenings.E.size(), "all %d kinds of thing happened without anybody watching: %s" % [Happenings.E.size(), kinds.keys()]); ok(tw.mem().get("frank_still", false) and C.R.frank.d.job == "still", "Frank came back, and keeps very regular hours"); ok(int(tw.mem().get("rick_out", 0)) > 0, "Rick moved out"); ok(tw.home_awake("b10"), "there is a light on at number four")
	ok(Game.s.news.size() > 12, "%d things in the paper" % Game.s.news.size()); await at_day(int(tw.mem().rick_out), 19.5); ok(Game.s.day > 0 and C.R.rick.plan.any(func(q: Dictionary) -> bool: return q.sp[0][0] == "b7_porch"), "Rick is at the Doyles'"); Game.save(); var a: Dictionary = B.duplicate(); Game.load_slot(1); ok(Game.s.town.hap.size() == a.size() and a.keys().all(func(k: String) -> bool: return Game.s.town.hap.get(k) == a[k]), "the book survives saving")
