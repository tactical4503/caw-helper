extends "res://tests/story.gd"
## Goes to front doors. doors.tscn <dir> walk <part 0-2>: walks into a third of all the addresses, to whatever is in the box, and out again, then reloads.
## doors.tscn <dir> knock: asking, refusing, the pot, the window, the boards, being put out.
var step: Doorstep
func start(h: float) -> void:
	await boot(); ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Second Shift"]; await main.new_game(); hook()
	for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.hour = h; st.go("free"); await secs(.6)
func hook() -> void: p = main.player; st = main.story; step = st.town.step; p.bot = {stick = Vector2.ZERO}
func tap() -> void: p.bot = {interact = 2}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {interact = -1}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}
## on foot, the way a person would, along the walkable floor
func walk(to: Vector3, near := .55) -> bool:
	var map := p.get_world_3d().navigation_map; var q := NavigationPathQueryParameters3D.new(); q.map = map; q.start_position = p.global_position; q.target_position = to; q.path_search_max_polygons = 0; var r := NavigationPathQueryResult3D.new(); NavigationServer3D.query_path(q, r); var P := r.path; if OS.has_environment("TALK"): print("PATH ", P)
	var i := 1; var f := 0; var was := p.global_position; var still := 0
	while i < P.size() and f < 1500:
		var v := P[i] - p.global_position; v.y = 0; if v.length() < (.1 if i < P.size() - 1 else near): i += 1; continue
		p.yaw = atan2(-v.x, -v.z); p.bot = {stick = Vector2(0, -1)}; await get_tree().physics_frame; f += 1
		if f % 30 == 0: if OS.has_environment("TALK"): print("  at ", p.global_position, " to ", P[i], " floor ", p.is_on_floor(), " hit ", p.get_last_slide_collision().get_collider() if p.get_last_slide_collision() else null)
		if f % 30 == 0: still = still + 1 if p.global_position.distance_to(was) < .15 else 0; was = p.global_position; if still >= 4: break
	p.bot = {stick = Vector2.ZERO}; await get_tree().physics_frame; var e := p.global_position - to; return Vector2(e.x, e.z).length() < near + .5 and absf(e.y) < 1.0
func facing_(n: NPC, a: String) -> void:
	for r: float in [1.4, 1.0, .7]: for g: float in [0.0, .8, -.8, 1.5, -1.5]:
		var q := n.global_position + n.fwd().rotated(Vector3.UP, g) * r; if step.at(q) == a and p._fits(q, 1.65): p.place(q, 0); return
func _ready() -> void:
	if OS.get_cmdline_user_args()[1] == "knock": await knock()
	else: await round_()
	finish()
func round_() -> void:
	await start(11.0); var part := int(args[2]); var K := Finds.D.keys(); ok(K.size() == step.A.size() and K.all(func(k: String) -> bool: return step.A.has(k)), "a find at each of the %d addresses" % step.A.size())
	var L := []; for i in K.size(): if i % 3 == part and (args.size() < 4 or K[i] in args.slice(3)): L.append(K[i])
	var done := []; for a: String in L:
		Game.s.hour = 11.0; var A: Dictionary = step.A[a]; if step.empty(a): step.home(a).open = true; A.door.locked = false
		else: step.home(a).shown = step.today()
		p.place(A.out + Vector3.UP * .05, atan2(A.out.x - A.into.x, A.out.z - A.into.z)); await secs(.5); var box: Array = step.live.get(a, []); if box.is_empty(): ok(false, a + ": nothing laid out"); continue
		for r: Dictionary in st.town.crowd.R.values(): if r.n: st.town.crowd._fold(r.id) # nobody stands in the way of the test
		await tap(); await secs(.35); if not A.door.is_open(): ok(false, "%s: the door did not open (prompt '%s')" % [a, ui.hud.prompt]); continue
		var k: String = A.lot + "_" + Finds.D[a][0]; var u: Usable = box[-1]; if not await walk(main.level.mark(k)): ok(false, "%s: cannot walk to the box; got to %s in %s" % [a, p.global_position, p.zone]); await shot("bad_" + a); continue
		if step.at(p.global_position) != a: ok(false, "%s: ended in %s" % [a, p.zone])
		if done.size() % 5 == 0: await shot("box_" + a)
		if u.global_position.distance_to(p.global_position) > 1.4: ok(false, "%s: box out of reach %s" % [a, u.global_position - p.global_position])
		u.use(); await idle(); if not Finds.has(a): ok(false, a + ": not found"); continue
		u.use(); await idle(); if A.door.target == 0.0: step._swing(a)
		A.door._auto = 0.0; if not await walk(A.out): ok(false, "%s: cannot get out again; stuck at %s in %s" % [a, p.global_position, p.zone]); await shot("stuck_" + a); continue
		done.append(a)
	ok(done.size() == L.size(), "walked into, searched and left %d of %d addresses" % [done.size(), L.size()]); ok(Finds.count() == done.size(), "nothing given twice: %d" % Finds.count())
	var P: int = Game.s.pieces.size(); Game.save(); await main.load_game(1); hook(); await secs(.6); ok(Finds.count() == done.size() and Game.s.pieces.size() == P, "after loading: %d found, %d garments" % [Finds.count(), P])
	var e := L.filter(func(a: String) -> bool: return step.empty(a)); if e.size(): ok(not step.A[e[0]].door.locked, "%s stays open after loading" % e[0])
func knock() -> void:
	await start(18.5); var W := {}; for a: String in step.A: if step.in_(a).size(): W[a] = step.in_(a)
	print("home and up at 18.30: ", W.keys()); var a: String = W.keys().filter(func(x: String) -> bool: return step.A[x].sub == "" and main.level.marks.has(x + "_win"))[0]; var A: Dictionary = step.A[a]; var id: String = W[a][0]
	p.place(A.out, atan2(A.out.x - A.into.x, A.out.z - A.into.z)); A.door.target = 0.0; A.door.ang = 0.02; await secs(.6); A.door.target = 0.0; await secs(.4); ok(ui.hud.prompt == "Knock", "%s says '%s'" % [a, ui.hud.prompt]); await shot("knock"); ui.picks = [0]; Game.s.rep.trust = 0; for f: String in A.folk: Game.s.folk[f] = 0
	await tap(); await secs(2.0); await idle(); ok(not step.welcome(a), "a stranger is not let in")
	for f: String in A.folk: Game.s.folk[f] = 1
	ui.picks = [0]; await secs(.3); await tap(); await secs(2.0); await idle(); ok(step.welcome(a), "somebody they know is"); await secs(.6); ok(A.door.is_open(), "the door opens"); await walk(main.level.mark(a + "_hall")); await secs(1.0); ok(step.at(p.global_position) == a and step.warned == "", "standing inside, nobody minds"); await shot("inside")
	step.home(a).shown = -9; for f: String in A.folk: Game.s.folk[f] = 0
	p.place(A.out, 0); await secs(.6); var T: int = Game.s.rep.trust; var U: Array = step.live[a].filter(func(u: Usable) -> bool: return u.label().contains("window")); ok(U.size() == 2, "a window you can use"); p.place(main.level.mark(a + "_wout") + Vector3.UP * .5, 0); await secs(.3); U[0].use(); await secs(.3); await shot("window"); await secs(.6); ok(step.at(p.global_position) == a, "in at the window: %s" % p.zone)
	var n: NPC = null; for i in 40:
		await secs(.4); n = step._watcher(); if n: break
		for f: String in step.in_(a): var R: Dictionary = st.town.crowd.R[f]; if R.n: facing_(R.n, a)
	ok(n != null, "somebody sees you"); await secs(.6); ok(step.warned == a, "you are asked who let you in"); await shot("warned")
	for i in 40:
		await secs(.4); if n and is_instance_valid(n): facing_(n, a)
		if step.again > 0: break
	await secs(3.0); ok(step.at(p.global_position) == "" and Game.s.rep.trust == T - 1, "put out on the step: '%s' trust %d" % [p.zone, Game.s.rep.trust]); ok(p.control, "and free to go"); await shot("out")
	var k: String = step.A.keys().filter(func(x: String) -> bool: return step.A[x].folk.size() and absi((x + "key").hash()) % 4 != 0 and x.begins_with("apt"))[0]; p.place(step.A[k].out, 0); await secs(.6); step.live[k][0].use(); ok(step.home(k).get("key", false) and not step.A[k].door.locked, "spare key for " + step.named(k)); await shot("pot")
	var z: String = step.A.keys().filter(func(x: String) -> bool: return step.empty(x) and step.A[x].sub == "")[0]; A = step.A[z]; p.place(A.out, atan2(A.out.x - A.into.x, A.out.z - A.into.z)); await secs(.6); ok(ui.hud.prompt == "Pull off the boards", "%s: '%s'" % [z, ui.hud.prompt]); await shot("boards"); ui.picks = [0]; await tap(); await secs(.4); await idle(); await secs(.5); ok(A.door.is_open() and step.home(z).open, "the boards come off")
	Game.s.hour = 3.0; st.town.crowd.settle(); var b: String = ""; for x: String in step.A: if step.A[x].folk.size() and step.in_(x).is_empty() and step.in_(x, false).size() and not step.home(x).has("cross"): b = x; break
	ok(b != "", "asleep at three: " + b); for f: String in step.A[b].folk: Game.s.folk[f] = 0
	p.place(st.town.crowd.R[step.in_(b, false)[0]].pos + Vector3(.9, .1, 0), 0); await secs(1.2); ok(step.warned == "", "standing over them, not waking them"); Game.make_noise(p.global_position, 9, "step", p); await secs(.1); ok(step.warned == b, "a noise wakes them"); await shot("asleep")
