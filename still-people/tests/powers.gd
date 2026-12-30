extends "res://tests/story.gd"
## Every class's own abilities, plain and grown both ways, pressed through the real slots: powers.tscn <dir> <class> [class ...]
const HOME := Vector3(-65.4, .1, 1)
var tw: Town; var pw: Powers; var only := ""
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Relief"]; await main.new_game(); p = main.player; st = main.story; for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.hour = 14.0; st.go("free"); tw = st.town; pw = p.laws.pw; await secs(.5)
	if args[1] == "pages": await pages(); finish(); return
	if args[1] == "traits": await traits(); finish(); return
	for c: String in args.slice(1): only = c.get_slice(":", 1) if ":" in c else ""; await cls(c.get_slice(":", 0))
	finish()
func cls(c: String) -> void:
	Game.s.recipe.persona.kind = c; Kinds.kin().xp[c] = Book.need(10); p.apply_look(); ok(Kinds.id() == c and pw._cls == c, "is a " + c); ok(not Book.slots().has(""), "seven slots, all filled: " + str(Book.slots()))
	for a: Ability in Book.all().values():
		if not c in a.classes or a.law != "" or (only != "" and not a.id in only.split(",")): continue
		for v in 1 + a.branches.size():
			await spot(); Kinds.kin().up.clear(); if v: ok(Book.set_branch(a.id, v - 1), "grown: " + a.branches[v - 1].n) if Book.points() < 1 else Book.set_branch(a.id, v - 1)
			var i := Book.SLOTS.find(a.slot); Book.equip(i, a.id); var good: Variant = await call("_" + ({floor = "under", house = "arrest"}.get(a.id, a.id) as String), v); if OS.has_environment("SHOTS") and v == 0: await shot(a.id)
			ok(good == true, "%s%s" % [a.title, "" if v == 0 else ": " + a.branches[v - 1].n])
			p.bot = {stick = Vector2.ZERO}
func spot() -> void:
	pw.clear(); for g: String in ["foe", "gone_"]: for f: Node in get_tree().get_nodes_in_group(g): f.queue_free()
	for n: Node in main.level.get_children(): if n is NPC and n.dead: n.queue_free()
	p.laws.cd = {}; p.laws.dark_t = 0; if p.laws._dark.size(): p.laws._lights_back()
	p.max_hp = 100; p.hp = 100; p.stam = 200; p.max_stam = 200; p.posture = 0; p.iframe = 0; p.crouching = false; p.set_state("move"); p.model.stop(); p.lock = null; p.bot = {stick = Vector2.ZERO}; Game.s.hour = 14.0; p.place(HOME, 0); p.pitch = -.05; pw.gauge = pw.top() if not pw.G().get("fill", false) else 0.0; pw.shut = 0; await secs(.15); pw.gauge = pw.top() if not pw.G().get("fill", false) else 0.0
func foe(o: Vector3, awake := false, face := 1) -> NPC:
	var n := st.who("dummy%d" % randi(), "foot", p.global_position + o, 0.0, "coat"); n.max_hp = 300; n.hp = 300; n.scripted = not awake; n.home_yaw = n.look_yaw(p.global_position) + (0.0 if face > 0 else PI); n.facing = n.home_yaw; n.model.rotation.y = n.facing; n.retreats = 0; return n
func hunt(n: NPC) -> NPC: n.scripted = false; n.susp = 1; n.last_seen = p.global_position; n.seen_t = 0; n.sees = true; n.set_mind("chase"); return n
## press the slot the ability is in, hold it for a while, let go
func go(k: String, held := 0.0, keep := false) -> bool:
	var i := Book.slots().find(k); var a: String = Powers.ACTS[i]; await get_tree().physics_frame; var c0 := pw.ready_in(k); p.bot[a] = 2; await get_tree().physics_frame; var fired := pw.ready_in(k) > c0 or pw.hold.size() > 0 or pw.on.has(pw._mark(Book.ab(k))) or p.climb.up; p.bot[a] = 1
	if held > 0: await secs(held)
	if not keep: await get_tree().physics_frame; p.bot[a] = -1; await get_tree().physics_frame; p.bot.erase(a)
	if not fired: print("  %s: not fired. state %s control %s blocked '%s' hold %s zone %s" % [k, p.state, p.control, pw.blocked(Book.ab(k)), pw.hold.keys(), p.zone])
	return fired or pw.ready_in(k) > c0
func aim_at(q: Vector3) -> void:
	# the way a hand does it: look, correct, look
	p.yaw = p.look_yaw(q); p.facing = p.yaw
	for i in 6: await frames(3); var a := q - p.cam.global_position; var b := -p.cam.global_basis.z; p.yaw = wrapf(p.yaw + wrapf(atan2(-a.x, -a.z) - atan2(-b.x, -b.z), -PI, PI), -PI, PI); p.pitch = clampf(p.pitch + asin(a.normalized().y) - asin(b.y), -1.2, 1.0)
	await frames(2)
func hit(f: NPC, x := 20.0) -> void: p.receive({dmg = x, post = 5.0, from = f, kind = "melee"})
func at(n: NPC) -> Vector3: return n.global_position
# ---- human
func _sand(v: int) -> Variant: var a := foe(Vector3(0, 0, -2)); var b := foe(Vector3(1.5, 0, -4.2)); hunt(a); a.frozen = true; await go("sand"); await frames(3); a.think = 9; return pw.blind(a) and pw.blind(b) == (v == 2) and (v != 1 or a.hp < 292)
func _talk(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -6)); var b := foe(Vector3(2.5, 0, -7)); a.set_mind("search"); a.susp = .8; b.set_mind("search"); if v == 1: hunt(a); a.scripted = true
	await go("talk", 1.3); return a.mind == "routine" and a.susp == 0 and (b.mind == "routine") == (v == 2)
func _brick(v: int) -> Variant: var a := foe(Vector3(0, 0, -7)); await aim_at(a.chest()); await go("brick"); await secs(.6); return a.hp < 290 and (v != 2 or pw.suffers(a, "vuln").size() > 0) and (v != 1 or pw.ready_in("brick") < 2)
func _run(v: int) -> Variant: var a := foe(Vector3(.8, 0, -1.2)); p.stam = 60; await go("run"); p.bot = {stick = Vector2(0, -1), sprint = 1}; await secs(1.0); var d := p.global_position.distance_to(HOME); print("  ran ", d, " stam ", p.stam); return d > 5.5 and p.stam > 57 and (v != 2 or a.posture > 5 or a.state == "stagger") and (v != 1 or pw.on.run.t > 5)
func _lid(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -1.4)); await go("lid"); await secs(.1); hit(a); await secs(.35); var good := p.hp == 100 and a.posture > 8 and p.model.held_l != null; if v == 1: good = good and at(a).distance_to(p.global_position) > 1.9
	elif v == 2: good = good and Kinds.m("speed") > .99
	a.global_position = p.global_position + Vector3(0, 0, 1.4); hit(a); return good and p.hp < 100
func _home(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -4)); if v < 2: var r := st.who("nb", "lester", p.global_position + Vector3(4, 0, 3), 0.0); r.scripted = true
	p.hp = 50; await go("home"); await secs(3.6); var x := a.hp; print("  hp ", p.hp, " foe ", x); if st.npcs.has("nb"): st.npcs.nb.queue_free(); st.npcs.erase("nb")
	return p.hp > 60 and x < 300 and pw.noflinch()
# ---- slasher
func _throw(v: int) -> Variant: var a := foe(Vector3(0, 0, -7), false, -1); await aim_at(a.chest()); await go("throw"); await secs(.4); return a.hp < 275 and a.has_meta("bleed") == (v != 2) or (v == 2 and a.hp < 245) and (v != 1 or a.state == "held")
func _ankle(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.4)); var b := foe(Vector3(0, 0, 1.6)); await go("ankle"); await secs(.1); return pw.suffers(a, "slow").size() > 0 and a.slow < .5 and (v != 1 or a.state == "stagger") and (pw.suffers(b, "slow").size() > 0) == (v == 2)
func _tracks(v: int) -> Variant: var a := foe(Vector3(0, 0, -9 if v != 1 else -22), true); a.home = p.global_position + Vector3(6, 0, -9 if v != 1 else -22); await secs(2.0); var n := pw.trail.size(); print("  prints ", n); return n > 1 and (v != 2 or a.has_meta("tracked"))
func _under(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -2.6)); await go("floor"); await frames(3); hit(a); var good := p.hp == 100 and not p.model.visible and pw.unseen(); p.bot = {stick = Vector2(0, -1)}; await secs(.7); p.bot = {stick = Vector2.ZERO}; if v == 2: good = good and pw.on.floor.t > 7
	pw.on.floor.t = .02; await frames(12); print("  under ", a.hp, " ", a.state); return good and a.hp < 300 and a.state in ["held", "stagger"] and p.model.visible
func _behind(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -7), v == 2, -1 if v < 2 else 1); if v == 2: hunt(a); a.frozen = true
	await go("behind"); await frames(3); return p.global_position.distance_to(at(a)) < 1.6 and a.fwd().dot(at(a) - p.global_position) > 0 and (v != 1 or a.state == "held")
func _stride(v: int) -> Variant: var a := foe(Vector3(0, 0, -2)); await go("stride"); hit(a, 40); await frames(6); return p.hp > 80 and p.state == "move" and a.slow < .7 and (v != 1 or a.posture > 1) and (v != 2 or pw.on.stride.t > 8)
func _reel(v: int) -> Variant: var a := foe(Vector3(0, 0, -7)); a.scripted = false; var t0 := 14.0 if v != 1 else 20.0; await go("reel"); await frames(3); var good: bool = pw.suffers(a, "fear").size() > 0 and Kinds.m("dmg") > 1.6; await secs(1.0); good = good and a.mind == "flee"; var b := foe(Vector3(0, 0, -1.3)); b.hp = 4; hunt(b); b.frozen = true; pw.on_them([{op = "hurt", dmg = 9, post = 1}], [b]); return good and b.dead and pw.on.reel.t > t0
# ---- doll
func _hand(v: int) -> Variant: var a := foe(Vector3(0, 0, -5)); var b := foe(Vector3(3, 0, -5)); a.max_posture = 900; await go("hand"); var n := pw.pals.size(); await secs(2.4); return a.state == "held" and pw.gauge < 5.3 and n == (2 if v == 1 else 1) and (b.state == "held") == (v == 1) and (v != 2 or a.hp < 300)
func _tea(v: int) -> Variant: var a := foe(Vector3(0, 0, -9), true, -1); await aim_at(p.global_position + Vector3(0, 0, -4)); await go("tea"); p.place(HOME + Vector3(0, 0, 14), 0); await secs(5.5); print("  tea ", a.state, " ", a.mind, " ", a.model.clip); return a.state == "held" and a.model.clip == "sit" and (v != 1 or pw.zones[0].a.call > 13) and (v != 2 or pw.suffers(a, "slow").size() > 0)
func _headturn(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -12 if v != 1 else -19)); await go("headturn"); await secs(.8); var good: bool = pw.suffers(a, "eye").size() > 0 and pw._pal("head") != null and p.model._kept.size() > 0; if v == 2: a.global_position = pw._pal("head").global_position + Vector3(.6, 0, 0); await secs(.3); good = good and a.state == "held"
	await go("headturn"); await frames(3); return good and pw._pal("head") == null and p.model._kept.is_empty()
func _thread(v: int) -> Variant:
	var o := p.global_position; var a: NPC; if v == 1: await go("thread"); await secs(.2); var one := pw.pals.size() == 1 and p.global_position.distance_to(o) < .3; p.place(o + Vector3(0, 0, 8), 0); await secs(.2); pw.cd.clear(); pw.gauge = 4; await go("thread"); return one and p.global_position.distance_to(o) < 1.0
	main.level.dummies.append([o + Vector3(0, 0, -12), 1.0]); if v == 2: a = foe(Vector3(1.2, 0, 0)); 
	await go("thread"); await frames(3); main.level.dummies.pop_back(); print("  moved ", p.global_position.distance_to(o), " pals ", pw.pals.size()); return p.global_position.distance_to(o + Vector3(0, 0, -12)) < 1.2 and pw._pal("body") != null and (v != 2 or a.hp < 300)
func _apart(v: int) -> Variant: var a := foe(Vector3(.6, 0, -2)); a.max_posture = 900; await go("apart"); p.bot = {stick = Vector2(0, -1)}; await secs(1.2); var d := p.global_position.distance_to(HOME); print("  went ", d); var good = d > 4.5 and p.shape.height < .6 and p.model.scale.x < .7 and (v != 1 or a.posture > 0 or a.hp < 300 or a.state == "stagger") and (v != 2 or pw.on.apart.t > 7); await secs(4.4 if v != 2 else 9.0); return good and p.shape.height > 1.5
func _pose(v: int) -> Variant: var a := hunt(foe(Vector3(0, 0, -1.4))); a.frozen = true; a.seen_t = 0; await go("pose"); await secs(.4); hit(a); await frames(3); var good: bool = p.hp == 100 and (a.state == "held" if v != 1 else pw.suffers(a, "fear").size() > 0) and (v != 2 or pw.on.pose.t > 6); p.bot = {stick = Vector2(1, 0)}; await frames(4); return good and not pw.on.has("pose")
func _sisters(v: int) -> Variant: var a := foe(Vector3(0, 0, 7)); a.max_posture = 9999; await go("sisters"); var n := pw.pals.size(); await secs(3.5); print("  sisters ", n, " foe ", a.hp); return n == (6 if v == 1 else 3) and a.hp < 281 and (v != 2 or pw.pals[0].t > 40)
# ---- animatronic
func _scream(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -5)); var b := foe(Vector3(0, 0, 4)); if v == 1: a.model.set_recipe(Recipe.presets()["Low Star"])
	await go("scream", 1.3); await frames(3); print("  mask ", Recipe.has_mask(a.model.recipe), " hp ", a.hp, " t ", a.held_t); return a.state in ["held", "stagger"] and a.hp < 300 and (b.hp < 300) == (v == 2) and (v != 1 or a.hp < 270)
func _claw(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -8)); var c := str(Game.s.items); await go("claw"); await secs(.4); var good := Vector2(at(a).x - p.global_position.x, at(a).z - p.global_position.z).length() < 2.2 and a.hp < 300; if v == 1: good = good and str(Game.s.items) != c
	if v == 2: good = good and (at(a).y > .6 or pw.suffers(a, "lift").size() > 0); await secs(1.4); good = good and a.hp < 285
	return good
func _eyes(v: int) -> Variant: var a := foe(Vector3(0, 0, -9 if v != 1 else -14)); await go("eyes"); await secs(.4); var good := pw.blind(a) and pw.gauge < pw.top(); await go("eyes"); await secs(.9); return good and not pw.blind(a) and not pw.on.has("eyes")
func _lure(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -9), true, -1); await aim_at(p.global_position + Vector3(0, 0, -4)); await go("lure"); var n := pw.pals.size(); p.place(HOME + Vector3(0, 0, 14), 0); var came := false; for i in 55: await secs(.1); came = came or a.mind == "search"
	print("  goose ", a.hp, " ", a.state, " ", a.model.clip); return came and n == (3 if v == 1 else 1) and (a.hp < 295 if v != 2 else (a.state == "held" and a.model.clip == "down"))
func _battery(v: int) -> Variant: main.level.sets.append([p.global_position + Vector3(0, .5, -1), "out"]); var a := foe(Vector3(0, 0, -2.5)); pw.gauge = 10; p.hp = 50; await go("battery"); await frames(3); main.level.sets.pop_back(); return pw.gauge > 65 and (a.hp < 300) == (v == 1) and (p.hp > 75) == (v == 2)
func _rails(v: int) -> Variant: var a := foe(Vector3(0, 0, -3)); var b := foe(Vector3(0, 0, -7.6 if v == 2 else -40)); await go("rails"); await secs(1.6); var d := p.global_position.distance_to(HOME); print("  rails ", d, " ", a.hp); return d > (13.0 if v == 1 else 6.0) and a.hp < 300 and (v != 2 or b.hp < 300)
func _shutter(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.4)); p.hp = 60; await go("shutter"); hit(a); p.bot = {stick = Vector2(0, -1)}; await secs(1.0); var good := a.hp < 300 and p.global_position.distance_to(HOME) < .5 and (p.hp > 65 if v == 2 else p.hp == 60); p.bot = {stick = Vector2.ZERO}; await secs(3.4); return good and (v != 1 or at(a).distance_to(p.global_position) > 2.2) and not pw.on.has("shutter")
func _show(v: int) -> Variant: var a := foe(Vector3(0, 0, -6 if v != 1 else -13)); p.bot.stick = Vector2(0, -1); await go("show", 1.5, true); var d := p.global_position.distance_to(HOME); var good := a.state == "held" and pw.on.has("show") and (d > 1.0) == (v == 2); p.bot.pow_ult = -1; p.bot.stick = Vector2.ZERO; await secs(.8); return good and not pw.on.has("show") and a.state != "held"
# ---- plush
func _arm(v: int) -> Variant: var a := foe(Vector3(0, 0, -4.5 if v == 2 else -6)); var b := foe(Vector3(0, 0, 4.5)); await go("arm"); await secs(.4); var d := at(a).distance_to(p.global_position); print("  arm ", d, " ", a.hp); return a.hp < 300 and (d < 2.2 if v == 1 else d > (4.6 if v == 2 else 6.5)) and (b.hp < 300) == (v == 2)
func _hug(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.4)); a.max_posture = 900; p.hp = 50; await go("hug"); await frames(4); return a.state == "held" and p.hp > 60 and a.hp < (285 if v == 1 else 300) and (v != 2 or a.model.clip == "down")
func _button(v: int) -> Variant: var F := range(6).map(func(i: int) -> NPC: return foe(Vector3(-2 + i % 2 * 3.0, 0, -4 - i * 2.0))); await go("button"); var n := F.filter(func(f: NPC) -> bool: return f.hp < 300).size(); print("  buttons ", n); return n == (6 if v == 1 else 4) and (v != 2 or F[0].state == "held")
func _flat(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.6)); a.max_posture = 900; await go("flat"); p.bot = {stick = Vector2(0, -1)}; await secs(.7); var good: bool = p.model.scale.y < .3 and p.shape.height < .5 and (v != 1 or a.posture > 5); p.bot = {stick = Vector2.ZERO}; await go("flat"); await frames(3); return good and p.shape.height > 1.5 and p.model.scale.y > .9
func _stuffed(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -5), true); if v == 2: a.global_position.z = p.global_position.z - 2.0; a.scripted = true
	await go("stuffed"); await secs(.8); var good := not a.sees and p.model.scale.y < .4; if v == 1: a.global_position = p.global_position + Vector3(0, 0, -1.5); await secs(.5); good = good and not a.sees
	if v == 2: a.scripted = true; a.global_position = p.global_position + Vector3(0, 0, -1.4); await frames(2)
	print("  jack ", at(a).distance_to(p.global_position), " ", a.hp); await go("stuffed"); await secs(.3); print("   ", pw.on.keys(), " ", a.hp, " ", a.state); return good and p.model.scale.y > .9 and (v != 2 or a.hp < 300)
## up a wall, over the edge, and in a hall across the ceiling: see also tests/climb
func _climb(v: int) -> Variant:
	var w: Vector3 = main.level.mark("b_bed"); var q := _wall(w); if q.is_empty(): print("  no wall"); return false
	p.place(q[0], q[1]); await secs(.2); var g0 := pw.gauge; var y0 := p.global_position.y; await go("climb"); if not p.climb.up: print("  not up"); return false
	p.bot = {stick = Vector2(0, -1)}; var top := y0; var ceil_ := false; for i in 150: await get_tree().physics_frame; top = maxf(top, p.global_position.y); ceil_ = ceil_ or p.climb.n.y < -.7; if ceil_: break
	p.bot = {stick = Vector2.ZERO}; await secs(.3); print("  climbed ", top - y0, " ceiling ", ceil_, " spent ", g0 - pw.gauge); if OS.has_environment("SHOTS"): await shot("climb_%d" % v)
	var a: NPC; if v == 2: p.bot = {stick = Vector2.ZERO}; a = foe(Vector3.ZERO); a.global_position = Vector3(p.global_position.x, y0, p.global_position.z) + Vector3(.5, 0, 0); await frames(3)
	p.bot = {stick = Vector2.ZERO, jump = 2}; await frames(3); p.bot = {stick = Vector2.ZERO}; print("  land ", p.mant, " ", p.state, " ", p.global_position, " foe ", at(a) if a else 0); await secs(1.2); print("  down at ", p.global_position.y - y0, " ", p.state); return ceil_ and top - y0 > 1.0 and absf(p.global_position.y - y0) < .4 and p.state == "move" and not p.cs.disabled and (v != 2 or a.hp < 300)
func _wall(c: Vector3) -> Array:
	var sp := p.get_world_3d().direct_space_state; for i in 24: var a := i * PI / 12; var d := Vector3(sin(a), 0, cos(a)); for h: Array in [[.3, 2.2]]:
		var lo := sp.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3.UP * .3, c + Vector3.UP * .3 + d * 6, 1)); var hi := sp.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3.UP * 1.9, c + Vector3.UP * 1.9 + d * 6, 1)); if lo.is_empty() or hi.is_empty() or absf(lo.position.distance_to(c + Vector3.UP * .3) - hi.position.distance_to(c + Vector3.UP * 1.9)) > .05 or absf(lo.normal.dot(d)) < .95: continue
		var at_: Vector3 = lo.position - d * .55; var y := p._down(at_, c.y); if not is_nan(y) and p._fits(Vector3(at_.x, y + .04, at_.z), 1.6): return [Vector3(at_.x, y + .04, at_.z), atan2(-d.x, -d.z)]
	return []
func _stuffing(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.4)); await go("stuffing"); var g := pw.gauge; hit(a, 30); await secs(.35); print("  soft ", p.hp, " ", g - pw.gauge, " ", at(a).distance_to(p.global_position)); return p.hp > 99 and (g - pw.gauge < 20) == (v == 1) and at(a).distance_to(p.global_position) > 1.9 and (v != 2 or a.hp < 300)
func _giant(v: int) -> Variant: var a := foe(Vector3(1.2, 0, -2.5)); p.hp = 50; await go("giant"); await frames(4); print("  big ", p.model.scale, " ", Kinds.m("dmg"), " ceil ", main.level.ceiling(p.global_position), " ", a.hp); var good: bool = p.model.scale.y > 1.6 and Kinds.m("dmg") > 1.4; p.bot = {stick = Vector2(0, -1)}; await secs(1.0); return good and a.hp < 300 and (v != 1 or pw.on.giant.t > 17) and (v != 2 or p.hp > 54)
# ---- alien
func _well(v: int) -> Variant: var a := foe(Vector3(3.2 if v != 1 else 5.0, 0, -6)); await aim_at(p.global_position + Vector3(0, 0, -6)); await go("well"); await secs(1.5); var x := absf(at(a).x - p.global_position.x); await secs(2.0); print("  well ", x, " ", a.hp); return x < 2.4 and a.hp < 300 and (v != 2 or a.slow < .5)
func _lift(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -6)); var b := foe(Vector3(2, 0, -6)); await go("lift"); await secs(1.2); var y := at(a).y; var yb := at(b).y; var good := y > 1.6; print("  one ", a.state, " ", a.velocity, " ", a.scripted, " ", pw.suffers(a, "lift")); if v == 1: var x := at(a).x; p.yaw = -.6; await secs(.8); good = good and absf(at(a).x - x) > 1.0
	await secs(2.4); print("  up ", y, " other ", yb, " hp ", a.hp); return good and a.hp < 285 and at(a).y < 1.0 and (yb > 1.4) == (v == 2)
func _abduct(v: int) -> Variant: var a := foe(Vector3(0, 0, -6)); var b := foe(Vector3(2, 0, -7)); await go("abduct"); await frames(4); var o := at(a); var good: bool = not a.visible and a.collision_layer == 0 and (not b.visible) == (v == 2); await secs(6.3); print("  back ", a.visible, " ", at(a).distance_to(o)); return good and a.visible and a.hp < 300 and a.mind == "routine" and (v != 1 or at(a).distance_to(o) > 8)
func _probe(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.4)); var b := foe(Vector3(0, 0, -15)); pw.gauge = 20; p.hp = 50; await go("probe"); await frames(3); return pw.gauge > 50 and pw.suffers(a, "vuln").size() > 0 and (p.hp > 60) == (v == 1) and (pw.suffers(b, "eye").size() > 0) == (v == 2)
func _disc(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -4)); await go("disc"); var n := pw.pals.size(); await secs(2.6); var good := a.hp < 300 and n == (3 if v == 1 else 1); if v == 2: hit(a); good = good and p.hp == 100 and pw.pals.is_empty(); hit(a); good = good and p.hp < 100
	return good
func _sideways(v: int) -> Variant: var a := foe(Vector3(1.0, 0, -11)); p.pitch = 0; await secs(.1); await go("sideways"); await secs(1.3); var d := p.global_position.distance_to(HOME); print("  fell ", d, " ", a.hp, " ", p.state); return d > 8 and (v != 1 or a.hp < 300) and (v != 2 or pw.ready_in("sideways") < 1.5)
func _bubble(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.2)); await go("bubble"); await secs(.8); var d := at(a).distance_to(p.global_position); p.receive({dmg = 20.0, post = 1.0, from = a, kind = "shot"}); var good := p.hp == 100 and d > (3.4 if v == 1 else 2.3); await secs(4.6); print("  bubble ", d); return good and (v != 2 or a.hp < 300)
func _saucer(v: int) -> Variant: var a := foe(Vector3(0, 0, -9)); p.pitch = -.12; await secs(.1); await aim_at(at(a)); await go("saucer"); await secs(2.0); var good := at(a).y > .8 or a.hp < 300; await secs(2.0); print("  saucer ", a.hp, " ", pw.zones[0].t if pw.zones.size() else -1); return good and a.hp < 300 and (v != 1 or pw.zones[0].t > 10) and (v != 2 or pw.zones[0].r > 4)
# ---- mastermind
func _muscle(v: int) -> Variant: var a := foe(Vector3(0, 0, -6)); a.max_posture = 9999; await go("muscle"); pw.gauge = 90; await frames(3); var room := pw.gauge; await secs(4.0); print("  muscle ", a.hp, " room ", room); return a.hp < 290 and room <= 80.1 and pw.pals.size() == 1 and (v != 1 or pw.pals[0].t > 80) and (v != 2 or absf(at(a).x - HOME.x) + absf(at(a).z - HOME.z + 6) > .8)
func _lookout(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -20 if v != 2 else -32)); a.scripted = false; a.frozen = v != 1; if v == 1: a.global_position.z = p.global_position.z - 13
	await aim_at(p.global_position + Vector3(0, 0, -8)); await go("lookout"); await secs(3.5); print("  look ", at(a), " ", a.mind); return pw.suffers(a, "eye").size() > 0 and (v != 1 or pw.pals[0].said)
func _stagehand(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -14), true, -1); await aim_at(p.global_position + Vector3(0, 0, -8)); await go("stagehand"); p.place(HOME + Vector3(60, 0, 0), 0); for i in 40: await secs(.1); if i % 5 == 0: print("   ", a.mind, " susp ", snappedf(a.susp, .01), " sees ", a.sees, " q ", snappedf(at(a).distance_to(pw.pals[0].global_position), .1), " last ", a.last_seen)
	var b := foe(Vector3.ZERO, true); b.global_position = pw.pals[0].global_position + Vector3(1.0, 0, 0); await secs(.6); print("  hand ", a.mind, " ", b.state, " ", b.visible); return a.mind in ["search", "look"] and (b.state == "held" if v != 2 else not b.visible) and (v != 1 or pw.pals[0].model.recipe == p.model.recipe)
func _order(v: int) -> Variant: await go("muscle") if Book.slots().has("muscle") else pw.run("pal", {role = "fight", mesh = "Third Shift", t = 40.0, dmg = 11.0, post = 20.0, every = 1.2, speed = 4.4, keep = 20}, {foes = [], at = p.global_position, one = null, ab = Book.ab("muscle")}); var near_ := foe(Vector3(3, 0, 1)); var a := foe(Vector3(0, 0, -8)); a.max_posture = 9999; near_.max_posture = 9999; var t := pw.pals[0].t as float; await aim_at(a.chest()); await go("order"); await secs(3.6); print("  ordered ", a.hp, " other ", near_.hp); return a.hp < 300 and near_.hp > 285 and (v != 2 or pw.pals[0].t > t + 5) and (v != 1 or pw.pals[0].hot[1] == 1.5)
func _letter(v: int) -> Variant: var F := [foe(Vector3(0, 0, -6)), foe(Vector3(3, 0, -7)), foe(Vector3(-3, 0, -8)), foe(Vector3(-4, 0, -6))]; await go("letter"); await secs(5.0); var n := F.filter(func(f: NPC) -> bool: return f.hp < 300).size(); print("  letters ", n, " ", F[0].hp); return n == (4 if v == 2 else 2) and (v != 1 or F[0].hp < 275)
func _trade(v: int) -> Variant:
	var q: Node3D; if v != 1: pw.run("pal", {role = "look", mesh = "Night Bus", t = 40.0, r = 9.0, keep = 20}, {foes = [], at = p.global_position + Vector3(0, 0, -9), one = null, ab = Book.ab("lookout")}); q = pw.pals[0]; q.global_position = p.global_position + Vector3(0, 0, -9)
	else: q = foe(Vector3(0, 0, -9))
	var a := foe(Vector3(2, 0, -9)); await secs(.1); await go("trade"); await frames(3); return p.global_position.distance_to(HOME) > 8 and q.global_position.distance_to(HOME) < 1.5 and pw.blind(a) == (v == 2)
func _fallguy(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.4)); var b := foe(Vector3(2, 0, 0)); await go("fallguy"); hit(a); await frames(2); var u := pw.unseen(); return p.hp == 100 and b.hp < 300 and u == (v == 1) and (v != 2 or pw.on.fallguy.t > 12)
func _board(v: int) -> Variant: var a := foe(Vector3(0, 0, -7)); a.max_posture = 9999; await go("board"); var n := pw.pals.size(); await secs(4.0); print("  board ", n, " ", a.hp); return n == (6 if v == 1 else 4) and pw.kept() == 0 and a.hp < 280 and (v != 2 or pw.pals[0].t > 35)
# ---- cyborg
func _radar(v: int) -> Variant: var a := foe(Vector3(0, 0, -25)); await go("radar"); await frames(3); return pw.suffers(a, "eye").size() > 0 and (pw.suffers(a, "vuln").size() > 0) == (v == 1) and (v != 2 or pw.suffers(a, "eye").t > 20)
func _saw(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.3)); a.max_posture = 9999; await go("saw", 1.2, true); var g := pw.gauge; var good := a.hp < 275 and pw.on.has("saw"); p.bot.pow1 = -1; await secs(.1); print("  saw ", a.hp, " heat ", g); return good and (g < 12 if v == 1 else g > 12) and not pw.on.has("saw") and (v != 2 or a.has_meta("bleed"))
func _tripod(v: int) -> Variant: var a := foe(Vector3(0, 0, -7)); await go("tripod"); await secs(2.5); var good := a.hp < 295 and (v != 2 or pw.suffers(a, "slow").size() > 0); pw.cd.clear(); pw.gauge = 0; await go("tripod"); await frames(4); return good and pw.pals.filter(func(q: Pal) -> bool: return not q.done).size() == (2 if v == 1 else 1)
func _fuse(v: int) -> Variant: var a := foe(Vector3(0, 0, -6 if v != 1 else -12)); pw.gauge = 40 if v == 2 else 0; await go("fuse"); await frames(3); return a.state == "held" and a.hp < 300 and (v != 2 or pw.gauge < 20)
func _parts(v: int) -> Variant: Game.s.items.nails = 4; p.hp = 5; var a := foe(Vector3(0, 0, -1.5)); await go("parts"); await frames(2); var x := p.hp; var good := Game.count("nails") == 0 and x > (90 if v == 2 else 45); a.hp = 1; a.receive({dmg = 9.0, post = 1.0, from = p, kind = "power"}); pw.cd.clear(); p.hp = 5; await go("parts"); return good and a.has_meta("spent") and p.hp > 45 and (v != 1 or Kinds.m("dmg") > 1.15)
func _hook(v: int) -> Variant:
	var a: NPC; if v == 1: a = foe(Vector3(0, 0, -9)); await aim_at(a.chest()); await go("hook"); await secs(.5); return at(a).distance_to(p.global_position) < 2.3
	var c := main.level.mark("b_bed") as Vector3; var o := Vector3(p.global_position); p.place(HOME + Vector3(0, 0, 6), 0); await secs(.2); var h := _house(); if h.is_empty(): print("  no house"); return false
	p.place(h[0], p.look_yaw(h[1])); await aim_at(h[1]); await secs(.2); await aim_at(h[1]); await go("hook"); await secs(1.6); await shot("hooked%d" % v); print("  aimed ", h[1], " hooked ", h[0], " to ", p.global_position, " ", p.state, " ", c.y, o.y); return p.global_position.y > 2.0 and p.state == "move" and (v != 2 or pw.ready_in("hook") < .1)
## somewhere on the street with a roof edge in reach
func _house() -> Array:
	var sp := p.get_world_3d().direct_space_state; for z: float in [-9.0, -10.5, -12.0, 9.0, 10.5, 12.0]: for x in range(-70, 60, 2):
		var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 14, z), Vector3(x, 0, z), 17)); if r.is_empty() or r.position.y < 2.3 or r.position.y > 7.5 or r.normal.y < .75 or r.collider.collision_layer != Kit.ROOF: continue
		var s := Vector3(x, .1, 0); if not p._fits(s + Vector3.UP * .05, 1.6): continue
		var e: Vector3 = s + Vector3.UP * 1.8; var q: Vector3 = r.position + Vector3.UP * .02; var hit_ := sp.intersect_ray(PhysicsRayQueryParameters3D.create(e, e + (q - e) * 1.05, 17)); if hit_.size() and hit_.position.distance_to(q) < .5 and p._fits(r.position + Vector3.UP * .1, 1.6): return [s, hit_.position]
	return []
func _plate(v: int) -> Variant: var a := foe(Vector3(0, 0, -2)); await go("plate"); hit(a, 30); pw.gauge = 60; var good := p.hp > 88 and (Kinds.m("speed") > .95) == (v == 1); pw.on.plate.t = .05; await frames(12); print("  vent ", a.hp); return good and a.hp < (270 if v == 2 else 300)
func _redline(v: int) -> Variant: var a := foe(Vector3(0, 0, -6)); pw.gauge = 50; await go("redline"); await frames(3); var good = Kinds.m("speed") > 1.2 and a.slow < .6 and (v != 1 or pw.on.redline.t > 14); pw.on.redline.t = .05; await frames(12); print("  shut ", pw.shut); return good and (pw.shut > 0) == (v != 2)
# ---- dream entity
func _paper(v: int) -> Variant: await aim_at(p.global_position + Vector3(0, 0, -5)); await go("paper"); await secs(.2); var good = pw.walls.size() == (4 if v == 1 else 1) and (v != 2 or pw.walls[0][1] > 20); var a := foe(Vector3(0, 0, -10)); return good and not a.clear_to(p.chest())
func _sandman(v: int) -> Variant: var a := foe(Vector3(0, 0, -6)); var b := foe(Vector3(2, 0, -6)); a.susp = .6; await go("sandman"); await secs(.5); var good := a.state == "held" and a.model.clip == "down" and (b.state == "held") == (v == 1); var x := a.hp; a.receive({dmg = 10.0, post = 1.0, from = p, kind = "power"}); await secs(.2); print("  sleep ", x - a.hp, " ", a.state, " ", a.susp); return good and x - a.hp > 19 and a.state != "held"
func _rooms(v: int) -> Variant: var a := foe(Vector3(0, 0, -6)); var b := foe(Vector3(2, 0, -6)); var o := at(a); var ob := at(b); await go("rooms"); await frames(4); var d := at(a).distance_to(o); print("  rooms ", d); return d > (22 if v == 1 else 10) and (at(b).distance_to(ob) > 5) == (v == 2)
func _sheep(v: int) -> Variant: var a := foe(Vector3(0, 0, -5)); await go("sheep"); var n := pw.pals.size(); await secs(1.6); print("  sheep ", n, " ", a.hp, " ", a.state); return n == (10 if v == 1 else 5) and a.hp < 300 and (v != 2 or a.model.clip == "down")
func _cut(v: int) -> Variant: var a := foe(Vector3(0, 0, -3)); await go("cut"); await frames(4); var d := p.global_position.distance_to(HOME); return d > 5.5 and (v != 1 or pw._pal("body") != null) and (v != 2 or a.hp < 300)
func _rewind(v: int) -> Variant: var a := foe(Vector3(0, 0, -8)); pw.hist.clear(); var o := p.global_position; await secs(2.2); hunt(a); a.frozen = true; hit(a, 50); p.place(o + Vector3(5, 0, 0), 0); await secs(.5); await go("rewind"); await frames(3); print("  rewound ", p.hp, " ", p.global_position.distance_to(o)); return p.hp == 100 and p.global_position.distance_to(o) < .5 and (a.hp < 260) == (v == 2)
func _awake(v: int) -> Variant: var a := foe(Vector3(0, 0, -20)); await go("awake"); await frames(4); var good = a.slow < .2 and pw.suffers(a, "eye").size() > 0 and (v != 1 or pw.on.awake.t > 13); pw.on.awake.t = .05; await frames(12); return good and (pw.gauge < 10) == (v != 2)
# ---- apparition
func _sheet(v: int) -> Variant: var a := foe(Vector3(0, 0, -5 if v != 2 else -11)); a.scripted = false; var c := str(Game.s.items); await go("sheet"); await secs(1.0); return pw.suffers(a, "fear").size() > 0 and a.mind == "flee" and (v != 1 or str(Game.s.items) != c)
func _cold(v: int) -> Variant:
	await aim_at(p.global_position + Vector3(0, 0, -5)); var a := foe(Vector3(0, 0, -5)); a.max_posture = 900; await go("cold"); await secs(1.0); var good := a.slow < .5 and a.posture > 5; if v == 2: p.global_position = pw.zones[0].n.global_position; await frames(4); good = good and pw.unseen()
	return good and (v != 1 or pw.zones[0].r > 4.5)
func _coat(v: int) -> Variant: var a := foe(Vector3(0, 0, -2.4)); var b := foe(Vector3(0, 0, -7), true); await go("coat"); await secs(.8); var good: bool = pw.rode.size() > 0 and not a.visible and not b.sees and p.model.recipe == a.model.recipe; p.bot = {stick = Vector2(1, 0)}; await secs(1.0); p.bot = {stick = Vector2.ZERO}; good = good and (v != 1 or pw.rode.t > 12); await go("coat"); await frames(3); print("  coat ", a.state, " ", a.visible); return good and a.visible and pw.rode.is_empty() and a.state == ("held" if v == 2 else "stagger") and at(a).distance_to(p.global_position) < 1.2
func _glass(v: int) -> Variant:
	var S: Array = main.level.sets; if v != 2: S.append([p.global_position + Vector3(1, .5, 0), "out"])
	S.append([p.global_position + Vector3(0, .5, -14), "out"]); var a := foe(Vector3(1, 0, -15)); await go("glass"); await frames(4); S.pop_back(); if v != 2: S.pop_back()
	print("  glass ", p.global_position.distance_to(HOME)); return p.global_position.distance_to(HOME) > 11 and (a.state == "held") == (v == 1)
func _puddle(v: int) -> Variant: var a := foe(Vector3(0, 0, -2)); a.max_posture = 900; Game.s.hour = 1.0; main.level.set_time("night"); await secs(.2); await go("puddle"); p.bot = {stick = Vector2(0, -1)}; await secs(1.0); var d := p.global_position.distance_to(HOME); print("  puddle ", d, " ", pw.on.keys()); var good = d > 4 and not p.model.visible and (v != 2 or a.posture > 5) and (v != 1 or pw.on.puddle.t > 8); pw.on.puddle.t = .02; await frames(12); main.level.set_time("day"); return good and p.model.visible
func _outline(v: int) -> Variant: var a := foe(Vector3(0, 0, -1.4)); a.max_posture = 900; await go("outline"); hit(a); await frames(3); return p.hp == 100 and a.posture > 40 and (v != 1 or pw.on.outline.t > 4) and (v != 2 or a.slow < .5)
func _arrest(v: int) -> Variant: var q: Vector3 = main.level.mark("b_bed"); p.place(Vector3(q.x, q.y + .05, q.z), 0); await secs(.2); p.hp = 40; var a := foe(Vector3(.8, 0, .4)); a.max_posture = 9999; await secs(.3); await go("house"); await secs(6.0); print("  house ", p.zone, " ", a.zone, " ", a.hp, " doors ", pw.haunt.get("doors", []).size(), " me ", p.hp); return a.hp < (276 if v == 1 else 300) and pw.haunt.size() > 0 and (p.hp > 52) == (v == 2)
# ---- mutant
func _tendril(v: int) -> Variant: var a := foe(Vector3(0, 0, -3)); var b := foe(Vector3(0, 0, -5)); p.hp = 50; await go("tendril"); await frames(3); return a.hp < 300 and b.hp < 300 and p.hp > 56 and (v != 1 or a.has_meta("bleed")) and (v != 2 or a.state == "held")
func _grow(v: int) -> Variant: await go("grow"); await secs(1.0); var g := pw.top() - pw.gauge; var good := Kinds.m("dmg") > 1.3 and Kinds.m("reach") > 1.3 and (v != 1 or Kinds.m("harm") < .8); print("  ate ", g); await go("grow"); await frames(2); return good and Kinds.m("reach") < 1.05 and (v != 2 or g < 5)
func _spit(v: int) -> Variant: var a := foe(Vector3(0, 0, -6)); a.max_posture = 900; p.hp = 50; await aim_at(at(a)); await go("spit"); await secs(1.7); print("  spit ", a.hp, " slow ", a.slow, " off ", at(a).distance_to(pw.zones[0].at) if pw.zones.size() else -1.0, " me ", p.hp); return a.hp < 298 and a.slow < .6 and (v != 1 or pw.zones[0].r > 3.4)
func _eat(v: int) -> Variant: Game.s.items.mints = 2; pw.gauge = 5; p.hp = 20; await go("eat"); return Game.count("mints") == 1 and pw.gauge > (80 if v == 1 else 45) and p.hp > (65 if v == 1 else 40) and (v != 2 or Kinds.m("dmg") > 1.2)
func _arms(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -2)); a.max_posture = 9999; await go("arms"); var n := pw.pals.size(); await secs(2.4); var x := a.hp; var good := n == (4 if v == 1 else 2) and x < 290; if v == 2: hit(a); good = good and p.hp == 100 and pw.pals.size() == 1
	return good
func _legs(v: int) -> Variant:
	var a := foe(Vector3(.8, 0, -9.5)); if v == 1: a.queue_free()
	p.bot.stick = Vector2(0, -1); await go("legs", .75); var top := 0.0; for i in 90: await get_tree().physics_frame; top = maxf(top, p.global_position.y); if p.state != "leap" and i > 20: break
	p.bot.stick = Vector2.ZERO; var d := p.global_position.distance_to(HOME); print("  leapt ", d, " high ", top); if v == 1: return top > 2 and d > 7 and await _grip()
	return top > 2 and d > 7
func _grip() -> bool:
	# jump at the side of a building
	var h := _front(); if h.is_empty(): print("  no front"); return false
	p.place(h[0], h[1]); await secs(.2); pw.cd.clear(); pw.gauge = 90; p.bot.stick = Vector2(0, -1); await go("legs", .5); for i in 60: await get_tree().physics_frame; if p.climb.up: break
	p.bot.stick = Vector2.ZERO; print("  grip ", p.climb.up, " ", p.state); return p.climb.up
func _front() -> Array:
	var sp := p.get_world_3d().direct_space_state; for x in range(-60, 60, 3): for s: float in [-1.0, 1.0]:
		var o := Vector3(x, .1, 0); if not p._fits(o + Vector3.UP * .05, 1.6): continue
		var lo := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP, o + Vector3(0, 1, 14 * s), 1)); var hi := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 3, o + Vector3(0, 3, 14 * s), 1)); if lo.size() and hi.size() and absf(lo.position.z - hi.position.z) < .1 and absf(lo.normal.z) > .9: return [Vector3(x, .1, lo.position.z - 3.0 * s), 0.0 if s < 0 else PI]
	return []
func _shed(v: int) -> Variant: var a := hunt(foe(Vector3(0, 0, -3))); p.hp = 50; await go("shed"); await secs(.7); var d := p.global_position.distance_to(HOME); print("  shed ", d, " body ", pw.pals.map(func(q: Pal) -> String: return q.role), " ", a.sees, " ", a.mind); var good := d > 2.5 and not a.sees and pw._pal("body") != null or v == 1 and a.hp < 300; await secs(2.0); return good and (v != 1 or a.hp < 300) and (p.hp > 75) == (v == 2)
func _hatch(v: int) -> Variant: var a := foe(Vector3(0, 0, -6)); a.max_posture = 9999; p.hp = 30; await go("hatch"); var n := pw.pals.size(); await secs(3.0); print("  hatch ", n, " ", a.hp, " me ", p.hp); return n == (10 if v == 1 else 6) and a.hp < 270 and p.hp > 35
# ---- occultist
func _seance(v: int) -> Variant:
	var D := [foe(Vector3(0, 0, -3)), foe(Vector3(1, 0, -4))]; for f: NPC in D: f.hp = 1; f.receive({dmg = 9.0, post = 1.0, from = p, kind = "power"})
	var a := foe(Vector3(0, 0, -8)); a.max_posture = 9999; await go("seance"); var n := pw.pals.size(); await secs(4.0); print("  raised ", n, " ", a.hp); return n == (2 if v == 1 else 1) and a.hp < 295 and (v != 2 or pw.suffers(a, "eye").size() > 0)
func _price(v: int) -> Variant:
	Game.s.items.coin = 3; var a := foe(Vector3(0, 0, -5)); await go("price"); await secs(1.5); var good: bool = a.mind == "flee" and Game.count("coin") == [0, 2, 3][v]; for q: Dictionary in pw.aff: if q.k == "leave": q.t = .05
	await secs(.3); return good and not is_instance_valid(a) or a.dead
func _poppet(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -8)); await go("poppet"); var b := foe(Vector3(0, 0, -1.5)); await frames(2); b.receive({dmg = 20.0, post = 5.0, from = p, kind = "power"}); var good := a.hp < 290; if v == 1: var x := a.hp; hit(b); good = good and a.hp < x
	return good and (v != 2 or pw.link.t > 25)
func _cards(v: int) -> Variant: var o := p.global_position; await go("cards"); await secs(.2); var laid := pw.card.size() > 0; p.place(o + Vector3(7, 0, 0), 0); var a := foe(Vector3(1, 0, 0)); await secs(.2); pw.cd.clear(); await go("cards"); await frames(3); var good := laid and p.global_position.distance_to(o) < .5 and (pw.card.size() > 0) == (v == 1); return good and (v != 2 or a.hp < 300)
func _circle(v: int) -> Variant: p.hp = 50; await go("circle"); var a := foe(Vector3(0, 0, -5), true); hunt(a); await secs(3.0); var d := at(a).distance_to(p.global_position); print("  circle ", d, " hp ", p.hp); return d > (3.9 if v == 1 else 2.1) and (p.hp > 60) == (v == 2) and p.hp >= 50
func _grimoire(v: int) -> Variant:
	var a := foe(Vector3(0, 0, -5)); a.max_posture = 9999; a.scripted = false; a.cfg = a.cfg.duplicate(); await go("grimoire", .5, true); var good := a.state == "held" and a.model.clip == "kneel"; await secs(1.2); good = good and a.hp < 300; hit(a, 5); await frames(2); good = good and (pw.hold.size() > 0) == (v == 1); if v != 1: return good
	await secs(2.2); print("  verse ", pw.chant.get("n", -1)); return good

## the lines on the class page, one at a time
func be(c: String) -> void: await spot(); Game.s.recipe.persona.kind = c; p.apply_look(); await secs(.1); pw.gauge = pw.top() if not pw.G().get("fill", false) else 0.0
func step_noise(walk: bool, crouch := false) -> float:
	p.place(HOME, 0); p.crouching = crouch; p.last_step_r = 0; p.bot = {stick = Vector2(0, -1)}; if walk: p.bot.walk = 1
	await secs(1.2); var r := p.last_step_r; p.bot = {stick = Vector2.ZERO}; p.crouching = false; await frames(2); return r
func pace(crouch: bool) -> float:
	p.place(HOME, 0); if crouch: p._crouch(true)
	p.bot = {stick = Vector2(0, -1)}; await secs(1.0); var d := p.global_position.distance_to(HOME); p.bot = {stick = Vector2.ZERO}; p._crouch(false); await frames(2); return d
func drop(h: float) -> float: p.hp = 100; p.place(HOME + Vector3(0, h, 0), 0); await secs(1.8); return 100 - p.hp
func traits() -> void:
	await be("human"); var n0 := await step_noise(false); var b0 := tw.bond("gus"); tw.like("gus", 1); ok(tw.bond("gus") == b0 + 2, "human: favours count twice"); ok(await drop(6.0) > 10, "a six metre fall hurts"); ok(await drop(3.0) == 0, "a three metre one does not"); var c0 := await pace(true)
	await be("slasher"); var ns := await step_noise(false); ok(ns < n0 * .5, "slasher: quiet at a walk %.1f / %.1f" % [ns, n0]); p.stam = 200; p.bot = {stick = Vector2(0, -1), sprint = 1}; await secs(1.0); var s1 := 200 - p.stam; await be("human"); p.stam = 200; p.bot = {stick = Vector2(0, -1), sprint = 1}; await secs(1.0); ok(s1 > (200 - p.stam) * 1.2, "slasher: running costs more")
	await be("doll"); ok(await pace(true) > c0 * 1.4, "doll: crouching hardly slows you"); ok(await drop(6.0) == 0, "doll: falls do not hurt"); pw.gauge = 1; await secs(.2); print("  joints ", pw.gauge, " ", pw.top(), " ", pw.worn); ok(pw.mod("speed") < .91, "doll: missing joints slow you")
	await be("animatronic"); var d: Door = main.level.doors.a_front; if d.is_open(): d.use(p.global_position); await secs(.8)
	var q := d.center(); var nrm := (Vector3.RIGHT if d.axis_x else Vector3.BACK).rotated(Vector3.UP, d.yaw0); var from := q + nrm * 1.8; if main.level.zone_at(from) != "out": from = q - nrm * 1.8
	p.place(Vector3(from.x, from.y - .9, from.z), 0); p.yaw = p.look_yaw(q); p.facing = p.yaw; p.stam = 200; p.bot = {stick = Vector2(0, -1), sprint = 1}; await secs(.6); print("  door ", q, " me ", p.global_position, " from ", from, " ", p.state, " ", d.locked, " tgt ", d.target); ok(d.is_open(), "animatronic: doors open when run at"); pw.gauge = 0; await frames(3); ok(pw.mod("speed") < .7, "animatronic: flat, it hardly walks")
	await be("plush"); var f := foe(Vector3(0, 0, -1.4)); p.receive({dmg = 30.0, post = 1.0, from = f, kind = "melee"}); ok(p.hp > 75 and pw.gauge < 95, "plush: a third comes out of the stuffing"); ok(await drop(7.0) == 0 or p.hp > 75, "plush: no fall hurts")
	await be("cyborg"); pw.gauge = 100; await frames(6); ok(pw.shut > 4 and pw.blocked(Book.ab("radar")) != "", "cyborg: full heat shuts everything")
	await be("occultist"); pw.gauge = 60; Game.s.items.coin = 5; await go_coin(); ok(pw.gauge < 51, "occultist: a coin off the account"); pw.gauge = 100; p.hp = 100; await frames(4); ok(p.hp < 70 and pw.gauge < 5, "occultist: collected at a hundred")
	await be("apparition"); ok(await step_noise(false, true) == 0, "apparition: nothing at all when crouched")
	await be("dream"); f = foe(Vector3(0, 0, -1.4)); hit(f); ok(pw.gauge < 80, "dream: easily woken"); await be("mutant"); p.hp = 50; await secs(2.0); ok(p.hp > 51.5, "mutant: wounds close"); b0 = tw.bond("gus"); tw.like("gus", 2); ok(tw.bond("gus") == b0 + 1, "mutant: slower to be liked")
	await be("alien"); ok(Game.mod("grav") < .85, "alien: weighs less"); await be("mastermind"); ok(Kinds.m("dmg") < .8, "mastermind: soft hands")
	# small under furniture, and no growing back there
	await be("plush"); Kinds.kin().xp.plush = Book.need(10); Book.fill(); Book.equip(0, "stuffed"); var b: Vector3 = main.level.mark("b_bed"); var und := Vector3.INF
	for x in range(-24, 25): for z in range(-24, 25): var a := b + Vector3(x * .1, .03, z * .1); if und == Vector3.INF and p._fits(a, .5, .18) and not p._fits(a, .95, .24) and main.level.zone_at(a) == main.level.zone_at(b): und = a
	p.place(b + Vector3(-1.4, .1, 1.5), 0); await secs(.2); await go("stuffed"); await secs(.2); ok(p.big < .5, "a toy"); print("  under ", und, " bed ", b); p.place(und, 0); await secs(.2); pw.cd.clear(); await go("stuffed"); await secs(.5); ok(p.big < .5 and pw.on.has("toy"), "it stays small under the furniture"); await shot("under"); var room := b; for x in range(-24, 25): for z in range(-24, 25): var a := b + Vector3(x * .1, .05, z * .1); if room == b and p._fits(a, 1.65, .45) and main.level.zone_at(a) == main.level.zone_at(b): room = a
	p.place(room, 0); await secs(.8); ok(p.big > .9 and not pw.on.has("toy"), "and grows back in the open")
	Book.equip(6, "giant"); p.place(HOME, 0); await secs(.2); pw.gauge = pw.top(); await go("giant"); await secs(.2); var big := p.big; await shot("giant"); p.place(room, 0); await secs(.3); print("  big ", big, " in here ", p.big); ok(big > 1.7 and p.big < 1.6, "as big as the room will take"); await shot("giant_in")
	# loadouts survive a save
	Book.keep_set(1); var was := Book.slots().duplicate(); Book.equip(0, "hug"); Game.save(); await main.load_game(1); p = main.player; st = main.story; tw = st.town; pw = p.laws.pw; p.bot = {stick = Vector2.ZERO}; await secs(.3); ok(Kinds.id() == "plush" and p.big == 1.0 and Book.slots()[0] == "hug", "reloaded with the slots as they were, and one's own size"); ok(Book.use_set(1) and Book.slots() == was, "a kept set comes back")
	# six constructs at once on Alder Street
	Kinds.kin().xp.mastermind = Book.need(10); await be("mastermind"); Book.fill(); var F := range(3).map(func(i: int) -> NPC: return foe(Vector3(-3 + i * 3, 0, -6))); await go("muscle"); pw.cd.clear(); pw.gauge = 100; await go("lookout"); pw.cd.clear(); pw.gauge = 100; Book.equip(6, "board"); await go("board"); await secs(1.5); await shot("crew"); ok(pw.pals.size() >= 5, "%d of them at once" % pw.pals.size()); await secs(3); ok(F.any(func(x: NPC) -> bool: return x.hp < 300), "and they work")
func go_coin() -> void: p.bot = {coin = 2, stick = Vector2.ZERO}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}; await secs(.4)

func pages() -> void:
	for c: String in ["plush", "mastermind"]:
		await be(c); Kinds.kin().xp[c] = Book.need(7); Book.fill(); ui.auto = false; ui.folder("powers"); await secs(.5); await shot("powers_" + c); ui.close(); await secs(.2); ui.folder("skills"); await secs(.5); await shot("skills_" + c); ui.close(); await secs(.2)
