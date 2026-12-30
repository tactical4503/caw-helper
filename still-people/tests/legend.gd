extends "res://tests/doors.gd"
## What people make of you: six measures, stories, being recognised or not, the station, the League's visitor, the way under the beds. legend.tscn <dir>
func see(who: String, act: String) -> void: Game.witness(who, act)
func dress(k: String) -> void: Game.s.recipe = Recipe.presets()[k].duplicate(true); p.apply_look()
func _ready() -> void:
	await start(22.0); var C := st.town.crowd; dress("Second Shift"); ok(Game.s.standing.is_empty() or Legend.v("known") <= 4, "nobody knows you yet"); seed(4)
	var S0 := Legend.S().duplicate(); see("Walter Lindqvist", "climbing in at a window"); ok(Legend.v("notoriety") > S0.notoriety and Legend.v("fear") == int(S0.fear), "a crime is notoriety, not fear"); var S1 := Legend.S().duplicate(); see("Peg Lindqvist", "walking up a wall"); ok(Legend.S().strange > S1.strange and Legend.S().notoriety == S1.notoriety, "the impossible is strangeness, not notoriety"); ok(Game.s.legends.size() == 1, "one coat, one story: %d" % Game.s.legends.size())
	for w: String in ["Dale Rusk", "Irma Tull", "Opal Baptiste", "Grace Okafor", "Samuel Okafor"]: see(w, "walking up a wall")
	Legend.night(); ok(Legend.top().name != "", "it has a name: " + str(Legend.top().name)); print("names on offer: ", Legend.names(Legend.top())); print("tv: ", Legend.tv_lines(Legend.top()))
	var a := Legend.telling(Legend.top(), "walt"); var b := Legend.telling(Legend.top(), "ada"); print("  ", a, "\n  ", b, "\n  ", Legend.theory(Legend.top(), "walt")); ok(a == Legend.telling(Legend.top(), "walt"), "each keeps to their own version")
	var g := Legend.greet("peg"); ok(g.contains("You're the one"), "same coat: '%s'" % g); ok(Legend.greet("peg") == "", "and says it once"); dress("Usher Nine"); g = Legend.greet("walt"); ok(not g.contains("It's you"), "another coat: '%s'" % g)
	see("Marcus Baptiste", "going through the boxes"); ok(Game.s.legends.size() == 2, "a new look is a new story"); var m0: float = Legend.S().mystery
	Game.s.hour = 11.0; C.settle(); p.place(C.R.dale.pos + Vector3(1.2, .1, 0), 0); await secs(1.0); C._bodies(true); var n: NPC = C.R.dale.n; ok(n != null, "somebody to ask")
	if n: ui.picks = [2, 1, 3]; await C.chat(n, "dale"); await idle(); ok(Legend.S().mystery > m0 and Game.flag("heard_self"), "told your own story, and let it stand")
	Legend.S().known = 10.0; ok(Past.price(3) == 3, "a stranger's price"); Legend.S().known = 40.0; ok(Past.price(3) == 2, "a regular's price")
	Game.s.recipe.slots.outer = {id = "plated", c1 = "#c0c8d0", c2 = "#808890", mat = "steely"}; Game.s.recipe.slots.top = {id = "tee", c1 = "#c0c8d0", c2 = "#808890", mat = "neon"}; p.apply_look(); print("steel: ", Attire.words(Game.s.recipe, "cyborg")); ok(Attire.fx.armour > .02 and Attire.fx.noise > 1.0 and Attire.fx.expo > 1.0, "steel is heavy, neon shows"); p.hp = 100; p.receive({dmg = 20.0, post = 0.0, from = null, kind = "x"}); ok(p.hp > 80.5, "and it takes some of the blow: %.1f" % p.hp); p.set_state("move"); dress("Second Shift"); p.hp = 100
	Legend.S().known = 70.0; p.place(main.level.mark("tv_stand") + Vector3.UP * .05, 0); await secs(.6); for w: Dictionary in C.R.values(): if w.n and w.n.global_position.distance_to(p.global_position) < 4: C._fold(w.id)
	ui.picks = [2, 0]; await use("tv_stand", "air"); ok(int(Game.s.town.get("aired", -9)) == C.today(), "on the air; called " + str(Game.s.legend)); await shot("station")
	await key(KEY_ESCAPE); ui.folder("legacy"); await secs(.4); await shot("legacy"); ui.close(); await secs(.2)
	Legend.S().notoriety = 50.0; Game.s.hour = 23.0; st.town.pass_time(0.01); main.level.time = "night"; p.place(Vector3(-20, .1, 0), 0); await secs(.5); st.town.hearsay.send(); await secs(.5); var L: Variant = st.town.hearsay.man; ok(L != null and L.hostile, "the League sends somebody"); await shot("league"); if L: L.receive({dmg = 500.0, post = 0.0, from = p, kind = "x"}); await secs(.5); ok(Legend.S().notoriety < 45, "and hears back: %d" % Legend.v("notoriety")); p.hp = 100
	# under the bed
	Legend.S().fear = 70.0; Game.s.hour = 2.0; C.settle(); ok(Under.open(), "the way is open"); step.home("s1").shown = step.today(); await under("s1"); var W := Under.ways(st.town); print("ways: ", W.map(func(q: Array) -> String: return step.named(q[0]))); ok(W.size() >= 2, "%d ways on" % W.size())
	ui.picks = [0]; await shot("hole"); await bot2({light = 2}); await secs(2.2); ok(p.state == "hide" and step.at(p.global_position) == W[0][0], "came through to %s: %s" % [W[0][0], p.zone]); await shot("other"); await tap(); await secs(.5); ok(p.state == "move", "out"); ok(Under.step() >= 1, "step %d" % Under.step())
	if Under.step() == 1: # somebody asleep, and a wardrobe or a bed in the same room
		for x: String in step.A:
			if Under.step() == 2: break
			for id: String in step.in_(x, false):
				if not C.R[id].n: p.place(C.R[id].pos + Vector3(.8, .1, 0), 0); await secs(.2); C._bodies(true)
				if C.R[id].n and C.R[id].zone == main.level.zone_at(p.global_position): p.zone = C.R[id].zone; Under.came_out(p); break
	ok(Under.step() == 2, "seen coming out"); await secs(.3); await shot("seen"); ui.picks = [2]; await under("b15"); ok(p.zone.begins_with("b15"), "at the child's bed: " + p.zone); await bot2({light = 2}); await idle(); await secs(.4); ok(Under.step() == 3 and Game.s.town.under_how == "asked", "what was there first: " + str(Game.s.town.get("under_how", "")))
	if p.state == "hide": await tap()
	var keep := Legend.S().duplicate(); Game.save(); await main.load_game(1); hook(); ok(Legend.v("mystery") == int(keep.mystery) and Game.s.legends.size() == 2 and Under.step() == 3, "kept in the file"); finish()
func bot2(o: Dictionary) -> void: p.bot = o; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}
func under(a: String) -> void:
	for q: Array in Under.nooks(main.level): if step.inside(a, q[3]): var to := Under._beside(p, q); if to != Vector3.INF: p.place(to, 0); p.zone = q[3]; await secs(.5); p.moves.nook.set_meta("q", [q[0], q[1], q[2], to]); p.moves._enter(); await secs(.7); return
