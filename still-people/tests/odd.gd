extends "res://tests/powers.gd"
## Combinations nobody plans for, each a picture and a check: odd.tscn <dir>
func dress(o: Dictionary, body: Dictionary, kind := "human") -> void:
	var r := Recipe.sanitize(Recipe.presets()["Relief"]); for k: String in body: r.body[k] = body[k]
	for k: String in o: r.slots[k] = o[k]
	r.persona.kind = kind; Game.s.recipe = Recipe.sanitize(r); p.apply_look(); await secs(.15); pw = p.laws.pw; pw.gauge = pw.top()
func P(id: String, c1: String, c2: String, mat := "", pat := "") -> Dictionary: return {id = id, c1 = c1, c2 = c2, mat = mat, pat = pat}
func run_(z: float, t: float) -> float: var a := p.global_position; p.yaw = z; p.bot = {stick = Vector2(0, -1), sprint = 1}; await secs(t); p.bot = {stick = Vector2.ZERO}; await secs(.2); return a.distance_to(p.global_position)
func draws() -> int: RenderingServer.render_loop_enabled = true; await frames(4); var d := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); RenderingServer.render_loop_enabled = false; return d
func again_() -> void: Game.save(); await main.load_game(1); p = main.player; st = main.story; tw = st.town; pw = p.laws.pw; p.bot = {stick = Vector2.ZERO}; await secs(.4)
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Relief"]; await main.new_game(); p = main.player; st = main.story; for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.hour = 8.0; st.go("free"); tw = st.town; pw = p.laws.pw; await secs(.6); var D: Dictionary = main.level.doors
	# the widest person there is, in everything at once
	await dress({top = P("hoodie", "#c8452c", "#e8dcc0", "fleecy"), outer = P("puffer", "#36506e", "#d8a040", "quilted"), hood = P("hood_deep", "#c8452c", "#e8dcc0"), cape = P("cloak", "#4a1410", "#c8a040", "velour"), bottom = P("cargo", "#6a6850", "#3a3828", "canvas")}, {girth = 1.0, fat = 1.0, belly = 1.0, shoulders = 1.0, chest = 1.0, hips = 1.0, thigh = 1.0, upper_arm = 1.0}); await shot("wide"); p.yaw = PI; await secs(.3); await shot("wide_back"); var d: Door = D.o_back; if d.locked: d.locked = false
	if not d.is_open(): d.use(p.global_position)
	await secs(.8); var c := d.center(); var nr := (Vector3.RIGHT if d.axis_x else Vector3.BACK).rotated(Vector3.UP, d.yaw0); var f := c + nr * 1.5; f.y = main.level.mark("spawn").y + .05; p.place(f, 0); var z0: String = main.level.zone_at(p.global_position + Vector3.UP * .3); await run_(p.look_yaw(c - nr * 1.5), 1.0); ok(main.level.zone_at(p.global_position + Vector3.UP * .3) != z0, "the widest person there is fits through a door"); await shot("wide_door")
	# a small doll in somebody's furnished flat
	await dress({}, {height = -1.0, leg_len = -1.0, torso_len = -1.0, head = .6}, "doll"); Kinds.kin().xp.doll = Book.need(10); Book.fill(); var z := "apt1_n11"; var M: Array = main.level.marks.keys().filter(func(k: String) -> bool: return k.begins_with(z)); ok(M.size() > 3, "the flat has places in it: %d" % M.size()); var went := 0
	for k: String in M:
		var to: Vector3 = main.level.mark(k); p.place(to + Vector3.UP * .05, 0); await secs(.15); if p.global_position.distance_to(to) < .7 and main.level.zone_at(p.global_position + Vector3.UP * .3).begins_with(z): went += 1
	ok(went >= M.size() / 2, "she can stand at %d of %d of them" % [went, M.size()]); p.place(main.level.mark(M[0]) + Vector3.UP * .05, 0); p.yaw = main.level.yaw(M[0]); await secs(.5); await shot("doll"); p._crouch(true); await secs(.4); await shot("doll_low"); p._crouch(false); ok(await draws() < 220, "and it is drawn in under 220")
	# wall to ceiling and back, stuffed
	Kinds.kin().xp.plush = Book.need(10); await dress({}, {}, "plush"); Book.fill(); if not Book.slots().has("climb"): Book.equip(Book.SLOTS.find("move"), "climb")
	ok(await _climb(0) == true, "plush: up the wall, on to the ceiling, and down on both feet")
	# a crew on Alder Street at eight in the morning
	p.place(Vector3(-20, .1, 0), -PI / 2); Game.s.hour = 8.0; tw.crowd.settle(); Kinds.kin().xp.mastermind = Book.need(10); await dress({}, {}, "mastermind"); Book.fill(); await secs(.5); for k: String in ["muscle", "lookout", "board"]:
		pw.cd.clear(); pw.gauge = 100; if not Book.slots().has(k): Book.equip(Book.SLOTS.find(Book.ab(k).slot), k)
		await go(k); await secs(.4)
	await secs(1.0); await shot("crew"); var n := pw.pals.size(); ok(n >= 4, "%d of them out at once" % n); var dr := await draws(); ok(dr < 260, "Alder Street with a crew: %d draws" % dr); p.place(Vector3(0, .1, 0), -PI / 2); await secs(3.0); ok(pw.pals.all(func(x: Variant) -> bool: return not is_instance_valid(x) or not x is Node3D or x.global_position.y > -1), "nobody fell through the street"); pw.clear()
	# lit clothes at night
	Game.s.hour = 23.0; tw.pass_time(.01); main.level.time = "night"; p.place(Vector3(-44, .1, 1), 0); await dress({top = P("tee", "#40e0d0", "#ffffff", "cotton"), outer = P("jacket", "#303038", "#202028", "cotton"), bottom = P("trousers", "#303038", "#202028", "cotton")}, {}); await secs(.6); var e0: float = Attire.fx.expo; await dress({top = P("tee", "#40e0d0", "#ffffff", "neon"), outer = P("jacket", "#ff40a0", "#40e0d0", "pure_light"), bottom = P("trousers", "#ffb030", "#202028", "lantern")}, {}); await secs(.5); await shot("lit"); ok(Attire.fx.expo > e0, "lit clothes are easier to see: %.2f over %.2f" % [Attire.fx.expo, e0])
	# seven slots, another seven, and the file closed and opened between them
	Kinds.kin().xp.human = Book.need(10); Book.fill(); Book.keep_set(0); var A: Array = Book.slots().duplicate(); Book.slots()[0] = ""; Book.slots()[6] = ""; Book.keep_set(1); var B: Array = Book.slots().duplicate(); await again_(); ok(Book.slots() == B, "opened with the second set"); ok(Book.use_set(0) and Book.slots() == A, "and changed to the first"); await again_(); ok(Book.slots() == A, "which is still on after another load")
	# a new face after a legend
	for w: String in ["Walter Lindqvist", "Peg Lindqvist", "Dale Rusk", "Irma Tull"]: Game.witness(w, "walking up a wall")
	var L: Dictionary = Legend.top().duplicate(true); ok(L.size() > 0, "a story about: " + str(L.get("look", L))); await dress({hat = P("hat_topper", "#101014", "#a03020"), top = P("ruffled", "#e8dcc0", "#a03020"), outer = P("longcoat", "#101014", "#a03020"), hair = P("bob", "#a03020", "")}, {height = 1.0}); ok(not Legend.greet("walt").contains("It's you"), "a new coat is not recognised"); await again_(); ok(Game.s.legends.size() >= 1 and str(Legend.top().get("name", "")) == str(L.get("name", "")), "the old story is still told")
	# the same flat, a second time
	Game.s.hour = 11.0; tw.crowd.settle(); var q := "apt2_n13"; ok(not Finds.has(q), "nothing taken from the flat yet"); await look_in(q); ok(Finds.has(q), "found what was in it"); await again_(); var n0 = Game.s.items.size(); await look_in(q, true); ok(Finds.has(q) and Game.s.items.size() == n0, "looked again after a load: nothing given twice"); finish()
func look_in(q: String, twice := false) -> void:
	var to: Vector3 = main.level.mark(tw.step.A[q].lot + "_" + Finds.D[q][0]); p.place(to + Vector3.UP * .05, 0); await secs(1.5)
	for u: Usable in get_tree().get_nodes_in_group("usable"): if u.global_position.distance_to(p.global_position) < 2.2 and u.label().begins_with("Look in the" if twice else "Go through the"): u.use(); await secs(.6); await idle(); return
	ok(false, "no box at " + q)
