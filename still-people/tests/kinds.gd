extends "res://tests/story.gd"
## The sixteen older laws, each under the class that has it now and both paths that change it, the fittings, and the running leap and slide. kinds.tscn <dir> <a|b|c|moves>
## what each was called before -> its law, and the two ways it could change
const K0 := {human = ["wind", "revenant", "neighbor"],
	killer = ["mark", "slow", "butcher"],
	alien = ["light", "entity", "visitor"],
	deity = ["kneel", "falsegod", "household"],
	mechanical = ["wound", "construct", "clockwork"],
	entertainer = ["applause", "illusion", "ringmaster"],
	phantom = ["thin", "deadair", "poltergeist"],
	hunter = ["snare", "trapper", "bloodhound"],
	witness = ["look", "unblinking", "testimony"],
	broadcast = ["airwave", "deadfreq", "rerun"],
	dreamer = ["nap", "architect", "sleepwalker"],
	host = ["passenger", "dual", "symbiote"],
	saint = ["vow", "protector", "martyr"],
	doll = ["limp", "marionette", "porcelain"],
	collector = ["fetch", "curator", "magpie"],
	nobody = ["borrow", "undefined", "everybody"]}
var tw: Town
func _ready() -> void:
	await boot(); var how: String = args[1]; ui = main.ui; ui.auto = true; Game.slot = 1 + ["a", "b", "c", "moves"].find(how) % 3; Game.erase(Game.slot); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Relief"]; await main.new_game(); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}
	for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.hour = 14.0; st.go("free"); tw = st.town; await secs(.5); if how == "moves": await moves()
	else:
		var K := K0.keys(); var n := {a = 0, b = 6, c = 11}[how] as int; if args.size() > 2: await kind(args[2]); finish(); return
		for i in range(n, {a = 6, b = 11, c = 16}[how]): await kind(K[i])
	finish()
func spot() -> void: # an empty stretch of road, everything reset
	for f: NPC in get_tree().get_nodes_in_group("foe"): f.queue_free()
	var W := p.laws.own; for k: String in W.busy: W.busy[k] = 0.0
	W.pals = []; W.gaze = []; W.stored = 0; W.ghosted = 0; p.laws.cd = {}; p.hp = 100; p.stam = 200; p.max_stam = 200; p.posture = 0; p.iframe = 0; p.set_state("move"); p.model.stop(); p.bot = {stick = Vector2.ZERO}; Game.s.hour = 14.0; p.place(Vector3(-65.4, .1, 26), 0); p.pitch = -.2; await secs(.35)
func foe(o: Vector3, awake := false) -> NPC:
	var n := st.who("dummy%d" % randi(), "foot", p.global_position + o, 0.0, "coat"); n.scripted = not awake; n.home_yaw = n.look_yaw(p.global_position); n.facing = n.home_yaw; return n
func cast(k: String) -> bool: p.laws.cd = {}; p.stam = 200; return p.laws.cast(k)
func evo(k: String, i: int) -> void:
	var c := Kinds.now(k); Game.s.points = 9; Kinds.kin().path.erase(c); for P: Dictionary in Book.cls(c).paths: if P.evos.has(K0[k][i + 1]): ok(Kinds.become(c, P.id) or Kinds.path().id == P.id, "%s becomes %s" % [Book.cls(c).title, P.n])
func kind(k: String) -> void:
	Game.s.recipe.persona.kind = Kinds.now(k); Kinds.kin().xp[Kinds.now(k)] = Book.need(10); p.apply_look(); var l: String = K0[k][0]; ok(Game.s.laws.has(l) and Kinds.id() == Kinds.now(k), "%s has %s" % [Kinds.id(), Kinds.LAWS[l].n]); Kinds.kin().path.erase(Kinds.now(k)); var W := p.laws.own
	for v in 3:
		await spot(); if v: evo(k, v - 1)
		var a: NPC; var b: NPC; var good := false; var x := 0.0
		match k:
			"human":
				p.hp = 40; p.stam = 200; a = foe(Vector3(0, 0, -8)); a.mind = "search"; good = cast(l); await secs(1.0); good = good and p.hp > 44; if v == 2: good = good and a.mind == "routine"
				if v == 1: p.hp = 5; W.busy.wind = 0; Kinds.kin().erase("back"); p.receive({dmg = 50.0, post = 5.0, from = a, kind = "melee"}); good = not p.dead and p.hp >= 45; await secs(1.8); p.hp = 100
			"killer":
				a = foe(Vector3(0, 0, -1.6)); b = foe(Vector3(2.5, 0, -4)); a.susp = 1; a.mind = "chase"; good = cast(l) and W.marked == a; await shot("mark"); x = a.hp; if v == 2: a.hp = 5
				p.bot = {stick = Vector2.ZERO, light = 2}; await frames(3); p.bot = {stick = Vector2.ZERO}; await secs(.6); if v == 2: good = good and W.marked == b
				else: good = good and x - a.hp > 20
				if v == 1: p.bot = {stick = Vector2.ZERO, walk = 1}; good = good and W.silent()
			"alien":
				a = foe(Vector3(0, 0, -2)); good = cast(l); var y0 := p.global_position.y; x = a.global_position.y; var top := 0.0; var lift := 0.0; await press_("jump"); for i in 60: await get_tree().physics_frame; top = maxf(top, p.global_position.y - y0); lift = maxf(lift, a.global_position.y - x); if i == 30: await shot("light")
				if v == 1: await press_("jump"); await frames(40); good = good and W.kicked
				if v == 2: good = good and lift > .5; await secs(1.6); good = good and a.hp < a.max_hp
				good = good and top > 1.8; print("  rose ", top, " lifted ", lift)
			"deity":
				a = foe(Vector3(1, 0, -3)); p.stam = 60; good = cast(l) and a.state == "held"; x = p.stam; await secs(.3); await shot("kneel"); if v == 1: p.stam = 40; p.laws.cd = {}; a.set_state("move"); p.laws.cast(l); good = good and p.stam >= 25
				if v == 2: a.susp = .9; a.mind = "search"; await secs(2.6); good = good and a.mind == "routine" and a.susp < .1
			"mechanical":
				a = foe(Vector3(0, 0, -1.5)); b = foe(Vector3(1.4, 0, -2.4)); a.mind = "chase"; b.mind = "chase"; a.frozen = true; b.frozen = true; good = cast(l); p.receive({dmg = 40.0, post = 5.0, from = a, kind = "melee"}); good = good and p.hp > 88 and W.stored > 30; if v == 1: good = good and p.state != "hit"
				await secs(.5); x = b.hp; print("  before ", p.state); p.bot = {stick = Vector2.ZERO, heavy = 2}; await get_tree().physics_frame; await get_tree().physics_frame; print("  pressed ", p.state); p.bot = {stick = Vector2.ZERO, heavy = 1}; await secs(.3); p.bot = {stick = Vector2.ZERO}; await secs(.15); print("  let go ", p.state, " ", a.global_position.distance_to(p.global_position)); await secs(.5); good = good and b.hp < x and a.hp < a.max_hp; print("  stored ", W.stored, " a ", a.hp, " b ", b.hp); if v == 2: good = good and W.stored > 10
			"entertainer":
				a = foe(Vector3(6, 0, -6.5), true); a.home_yaw = -PI / 2; a.facing = a.home_yaw; a.cfg = a.cfg.duplicate(); a.cfg.sight = .1; good = cast(l); await secs(1.5); await shot("applause%d" % v); await secs(2.5); print("  mind ", a.mind, " at ", a.global_position, " spot ", W.spot.get("n", null).global_position if W.spot.has("n") else "-"); good = good and a.mind in ["search", "look"] or W.spot.get("hit", false); if v == 2: good = good and W.spot.get("hit", false)
			"phantom":
				var d: Door = main.level.doors.f_front; var c := d.center(); Game.s.town.been[main.level.zone_at(m("h_bed") if main.level.marks.has("h_bed") else m("f_yard"))] = 1; for z: String in main.level.zones() if main.level.has_method("zones") else ["f_hall", "f_front", "f_liv"]: Game.s.town.been[z] = 1
				p.place(Vector3(c.x + 1.3, p.global_position.y, c.z - 1.0), PI); p.global_position.y = c.y - .9; await secs(.3); var was := p.global_position; for q: float in [PI, 0.0, PI / 2, -PI / 2]:
					p.facing = q; p.yaw = q; if cast(l): good = true; break
				await frames(3); print("  through ", was, " to ", p.global_position, " in ", p.zone); good = good and was.distance_to(p.global_position) > .8; await shot("thin"); if v == 1: good = good and W.unseen()
			"hunter":
				good = cast(l); if v == 1: await secs(.1); p.global_position.x += 1.5; good = cast(l) and W.wires.size() == 2
				await shot("snare"); a = foe(Vector3(0, 0, -.9)); a.global_position = W.wires[0].global_position + Vector3(0, .05, 0); await frames(6); good = good and a.state == "held" and a.held_t > 4; if v == 2: good = good and p.laws.dream_t > 0
			"witness":
				a = foe(Vector3(.3, 0, -4)); b = foe(Vector3(-1.2, 0, -5)); good = cast(l); await secs(.3); good = good and a.state == "held" and (b.state == "held") == Kinds.has("unblinking"); p.yaw = PI; p.facing = PI; await secs(.5); good = good and a.state != "held"; if v == 2: W.busy.look = .01; await frames(4); good = good and a.state == "stagger"
			"broadcast":
				main.level.sets.append([p.global_position + Vector3(2, .5, -6), "out"]); a = foe(Vector3(0, 0, -7), true); if v == 2: Game.s.witnesses = [{who = "June", act = "x", look = "y"}]
				good = cast(l); a.scripted = true; a.global_position = p.global_position + Vector3(1.6, 0, -6); await secs(.8); if v == 1: good = good and a.posture > 8 or a.state == "stagger"
				if v == 2: good = good and Game.s.witnesses.is_empty()
				if v == 0: good = good and a.mind == "search"
			"dreamer":
				p.pitch = -.35; await secs(.1); good = cast(l); await secs(.2); await shot("nap%d" % v); a = foe(Vector3.ZERO); a.global_position = W.room.n.global_position + Vector3(1, .1, 0); await frames(4); good = good and a.slow < .5; if v == 1: good = good and W.room.r > 5 and W.room.n.global_position.distance_to(p.global_position) > 2
				if v == 2: await secs(3.3); good = good and a.state == "held"
			"host":
				a = foe(Vector3(1, 0, -6)); b = foe(Vector3(-2, 0, -7)); a.hostile = true; good = cast(l); await secs(.5); await shot("passenger"); await secs(1.5); p.hp = 50; await secs(1.5); good = good and a.state == "held" and a.hp < a.max_hp and (b.state == "held") == Kinds.has("dual"); if v == 2: good = good and p.hp > 50
			"saint":
				a = foe(Vector3(0, 0, -1.5)); good = cast(l); p.hp = 60; p.receive({dmg = 30.0, post = 9.0, from = a, kind = "melee"}); good = good and p.hp == 60; await shot("vow"); if v == 1: good = good and a.hp < a.max_hp
				if v == 2: W.busy.vow = .01; await frames(4); good = good and p.hp > 70
			"doll":
				a = foe(Vector3(0, 0, -7), true); a.susp = 1; a.set_mind("chase"); a.seen_t = 0; good = cast(l); await secs(1.6); await shot("limp"); good = good and p.state == "limp" and not a.sees; if v == 1: var w0 := p.global_position; p.bot = {stick = Vector2(1, 0)}; await secs(.8); good = good and p.state == "limp" and p.global_position.distance_to(w0) > .2
				if v == 2: a.scripted = true; a.global_position = p.global_position + Vector3(0, 0, -1.2); await frames(4); good = good and a.state == "stagger"
				p.bot = {stick = Vector2(0, -1), jump = 2}; await frames(5); p.bot = {stick = Vector2.ZERO}; await secs(.3); good = good and p.state != "limp"
			"collector":
				a = foe(Vector3(0, 0, -4)); if v == 1: a.mind = "chase"; a.susp = 1
				var had := Game.s.items.duplicate() as Dictionary; good = cast(l); if v == 1: good = good and a.posture > 40 or a.state == "stagger"
				else: good = good and str(had) != str(Game.s.items)
			"nobody":
				a = foe(Vector3(0, 0, -5)); good = cast(l) and W.passing(); await secs(.3); await shot("borrow"); a.mind = "chase"; if v == 2: Game.s.witnesses = []; Game.witness("June", "fighting"); good = good and Game.s.witnesses.is_empty()
				a.global_position = p.global_position + p.fwd() * 1.5; p.bot = {stick = Vector2.ZERO, light = 2}; await frames(3); p.bot = {stick = Vector2.ZERO}; await secs(.5); good = good and W.passing() == Kinds.has("undefined")
		ok(good, "%s works%s" % [Kinds.LAWS[l].n, "" if v == 0 else " as " + K0[k][v]])
	if k == "human": Kinds.take_half("slasher"); ok(Game.s.laws.has("mark") and absf(Kinds.m("dmg") - 1.075) < .001, "half of a slasher: its power, and half its temper"); ok(Recipe.sanitize(Game.s.recipe).persona.kind == Kinds.now(k), "the class is saved with the look"); Kinds.take_half("slasher"); ok(not Game.s.laws.has("mark"), "and given back")
func press_(a: String) -> void: p.bot[a] = 2; await get_tree().physics_frame; await get_tree().physics_frame; p.bot.erase(a)
func moves() -> void:
	await spot(); p.place(Vector3(-65, .1, 0), 0); p.yaw = PI / 2; p.facing = PI / 2; p.stam = 200; p.bot = {stick = Vector2(0, -1), sprint = 1}; await secs(.7); var a := p.global_position; p.bot.jump = 2; await frames(2); p.bot.jump = 0; ok(p.state == "leap", "a running jump"); var top := 0.0; var t := 0.0
	while p.state == "leap" and t < 2: await get_tree().physics_frame; t += 1.0 / 60; top = maxf(top, p.global_position.y - a.y); if absf(t - .25) < .01: await shot("leap")
	print("leap %.2f m far, %.2f m high" % [a.distance_to(p.global_position), top]); ok(a.distance_to(p.global_position) > 3.0 and top > .6, "it clears three metres"); await secs(.5)
	a = p.global_position; p.bot.crouch = 2; await frames(2); p.bot.crouch = 0; ok(p.state == "slide", "a slide"); await secs(.25); await shot("slide"); p.bot = {stick = Vector2.ZERO}; await secs(.7); ok(p.crouching and a.distance_to(p.global_position) > 2.0, "ends crouched, %.1f m on" % a.distance_to(p.global_position)); p.bot = {stick = Vector2.ZERO}
	for f: String in Game.FITS:
		await spot(); Game.s.fit = {ruler = f}; p.set_weapon("ruler"); var n := foe(Vector3(0, 0, -1.5)); n.mind = "chase"; var o := foe(Vector3(2, 0, -3)); o.mind = "chase"; n.max_hp = 400; n.hp = 400; n.max_posture = 900; var ho := n.global_position; p.stam = 100
		for i in 3: p.bot = {stick = Vector2.ZERO, light = 2}; await frames(3); p.bot = {stick = Vector2.ZERO}; await secs(.36)
		var w := Game.arm("ruler"); var good := {felt = w.noise < 3, handle = w.rng > 2.3, lead = n.posture > 40, mirror = p.parry_win > .25, hook = n.global_position.distance_to(ho) > .15, glass = n.has_meta("bleed"), bell = o.state == "held" or o.held_t > 1, cork = p.guard_cost < .6, tin = w.get("shell", 0) == 2.0, ribbon = p.stam > 70}[f] as bool; ok(good, "fitting: " + Game.FITS[f].n)
	Game.s.fit = {}; Game.give("coin", 9); ui.auto = false; ui.bench(); await secs(.3); await shot("bench"); ok(await press("Fit, 2"), "bought a fitting"); ok(Game.s.fit.has("ruler"), "and it is on"); ui.close(); ui.folder("skills"); await secs(.3); await shot("skills"); ui.close()
	Game.learn("call"); Game.learn("hush"); await spot(); ok(cast("hush") and p.laws.own.silent(), "Folded Quiet"); p.pitch = -.3; await secs(.1); ok(cast("call"), "The Call"); await secs(.4); await shot("call"); a = p.global_position; ok(p.laws.cast("call") and a.distance_to(p.global_position) > 1.0, "answered from the other end")
