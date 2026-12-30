extends Harness
## Plays the whole slice from a new file, once per ending: story.tscn <dir> <fight|perform|returned>. Conversations, items, phones and saves all go through the game's own code.
var p: Player; var st: Story; var ui: Shell
func m(k: String) -> Vector3: return main.level.mark(k)
func idle() -> void:
	var t := 0; while (st.talking or st.busy or ui.screen != null) and t < 1500: await get_tree().physics_frame; t += 1
	await secs(.15)
## stand near a mark, let the game pick what E would use, then press E
func use(k: Variant, want := "") -> void:
	var at: Vector3 = m(k) if k is String else k; var best := false; var held: Array = st.npcs.values().filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.frozen and want != "Talk"); 
	for n: NPC in held: n.set_physics_process(false) # nobody strolls into the way of the test
	for r: float in [.9, 1.3, .5]:
		for i in 8:
			var a := i * PI / 4; var q := at + Vector3(sin(a), 0, cos(a)) * r; q.y = _floor(at, q); if is_nan(q.y): continue
			if main.level.zone_at(q) != main.level.zone_at(at): continue
			p.place(q, atan2(-(at.x - q.x), -(at.z - q.z))); await get_tree().physics_frame; await get_tree().physics_frame; await get_tree().physics_frame
			if ui.hud.prompt.contains(want) and ui.hud.prompt != "":
				await secs(.12); if ui.hud.prompt.contains(want): best = true; break # still true once the camera has settled
		if best: break
	ok(best, "can reach: %s (%s)" % [k, want if want != "" else ui.hud.prompt])
	if not best: for u: Usable in get_tree().get_nodes_in_group("usable"): if u.global_position.distance_to(at) < 2.5: print("   near: ", u.label(), " ", u.global_position, " ok ", u.ok(), " on ", u.on, " zone ", main.level.zone_at(u.global_position))
	if not best: print("   at ", at, " zone ", main.level.zone_at(at), " me ", p.global_position, " prompt '", ui.hud.prompt, "' screen ", ui.where, " talk ", st.talking, " control ", p.control); return
	p.bot = {interact = 2}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {interact = -1}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}
	for n: Variant in held: if is_instance_valid(n): n.set_physics_process(true)
	await idle()
func _floor(at: Vector3, q: Vector3) -> float: var r = p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, at.y + .7, q.z), Vector3(q.x, at.y - 2.0, q.z), 1)); return (r.position.y + .03) if not r.is_empty() and p._fits(r.position + Vector3.UP * .05, 1.5) else NAN
func npc(id: String) -> void:
	if not st.npcs.has(id): ok(false, "npc present: " + id); return
	var n: NPC = st.npcs[id]; n.set_physics_process(false); await use(n.global_position, "Talk"); if is_instance_valid(n): n.set_physics_process(true)
func _ready() -> void:
	await boot(); var how: String = args[1]; ui = main.ui; ui.auto = true; Game.slot = {fight = 1, perform = 2, returned = 3}[how]; Game.erase(Game.slot); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()[{fight = "Low Star", perform = "Off-Season", returned = "Visitor"}[how]]; await main.new_game(); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}
	await npc("june"); ok(st.stage() == "call", "June's briefing leads to the ringing phone"); await use("office_phone", "Answer"); ok(st.stage() == "nine", "the Receiver sets the first job"); await use("office_bench", "fork"); ok(Game.has("fork"), "fork taken")
	await shot(how + "_1"); await npc("vale"); ok(Game.flag("vale_n"), "met Mrs Vale"); await npc("lester"); ok(Game.count("coin") >= 8, "Lester gives coins"); await use("c_wash", "parcel"); await use("a_table", "receipt"); ok(st.proofs() == 2, "two proofs")
	if how != "perform": await use("b_bedside", "recorder"); ok(Game.flag("replay"), "Replay learned"); await use(m("b_bed") + Vector3(-1.4, .62, 1.5), "postcards"); var c: NPC = st.npcs.coat; ok(Game.flag("coat_awake") and not c.frozen, "the coat gets up"); await secs(.8); await shot(how + "_2"); if how == "fight": await duel(c, 40)
	ui.picks = [{fight = 0, perform = 2, returned = 4}[how]]; await use("street_phone", "receiver")
	if how == "returned": ok(st.stage() == "nine", "Not yet is allowed"); ui.picks = [3]; await use("street_phone", "receiver")
	ok(st.stage() == "jubilee", "report opens Contract 01"); await shot(how + "_3"); ok(FileAccess.file_exists(Game.path(Game.slot)), "autosaved")
	await main.load_game(Game.slot); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}; ok(st.stage() == "jubilee" and Game.has("fork"), "reload keeps the story and items")
	await call(how); ok(st.ended and Game.s.ending == how, "ending: " + how); await secs(.5); await shot(how + "_5"); ui.picks = [{fight = 0, perform = 1, returned = 2}[how]]; await use("lot_phone", "receiver"); ok(st.stage() == "dawn", "morning comes"); await secs(.5); await shot(how + "_6"); print("legend: ", Game.s.legend, " witnesses ", Game.s.witnesses)
	await npc("june"); ok(st.stage() == "free" and Game.flag("filed"), "June files it"); await npc("dot" if how == "returned" else "wick"); await shot(how + "_7")
	var before := JSON.stringify(Game.s.items) + str(Game.s.stage); print(before); ui.picks = [0]; await use("office_board", "Rehearse"); ok(Game.rehearsal and st.stage() == "jubilee", "rehearsal starts"); Game.give("wrench"); st.end_rehearsal(); await secs(.2); print(JSON.stringify(Game.s.items) + str(Game.s.stage)); ok(JSON.stringify(Game.s.items) + str(Game.s.stage) == before and not Game.rehearsal, "rehearsal leaves the real file alone"); finish()
func duel(f: NPC, limit: float) -> void:
	var t := 0.0; f.scripted = false; if f.global_position.distance_to(p.global_position) > 3.5: var nv := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, f.global_position - f.fwd() * 1.8); p.place(nv + Vector3(0, .1, 0), p.look_yaw(f.global_position))
	f._alert(p); f.sees = true; var shotd := false
	while is_instance_valid(f) and not f.dead and t < limit and not p.dead:
		p.lock = f; var q = f.global_position.distance_to(p.global_position); var at: float = f.st * f.atk.get("rate", 1.0) - f.atk.get("t0", 9.0) if f.state == "attack" else -9.0
		if not shotd and t > 1.5: shotd = true; await shot(args[1] + "_duel_" + f.id)
		if p.hp < 40 and Game.count("mints") > 0 and p.state == "move": p.bot = {mint = 2}
		elif at > -.3 and at < .1: p.bot = {jump = 2, stick = Vector2(1, .4)} if f.atk.get("unblock", false) or p.stam > 60 else {block = 1, stick = Vector2.ZERO}
		elif q > f.radius + 1.7:
			if f.mind == "routine": f._alert(p) # it lost us; so go and find it
			var w := NavigationServer3D.map_get_path(p.get_world_3d().navigation_map, p.global_position, f.global_position, true); var k := 1; while k < w.size() - 1 and Vector2(w[k].x - p.global_position.x, w[k].z - p.global_position.z).length() < .35: k += 1
			var v: Vector3 = (w[k] if k < w.size() else f.global_position) - p.global_position; v.y = 0; v = v.normalized().rotated(Vector3.UP, -p.yaw); p.bot = {stick = Vector2(v.x, v.z)}
			if main.focus is Door and not main.focus.is_open(): main.focus.use(p.global_position)
		elif p.state == "move" and p.stam > 25: p.bot = {light = 2, stick = Vector2.ZERO}
		else: p.bot = {stick = Vector2.ZERO}
		if OS.has_environment("TRACE") and fmod(t, 1.0) < .034: print("    %.0f %s %s hp %.0f guard %s q %.1f me %s %s" % [t, f.mind, f.state, f.hp, f.blocking, q, p.state, p.global_position.snappedf(.1)])
		await get_tree().physics_frame; await get_tree().physics_frame; t += 1 / 30.0
	p.lock = null; p.bot = {stick = Vector2.ZERO}; ok(not is_instance_valid(f) or f.dead, "beat %s in %.0f s with %d health left" % [f.id if is_instance_valid(f) else "it", t, p.hp]); await idle(); await secs(2.6)
func fight() -> void: Game.give("mints", 3); p.place(Vector3(94, .05, 0), -PI / 2); await secs(.3); await duel(st.alma, 120)
func perform() -> void:
	await use("j_coat", "league coat"); ok(Game.s.equip == "leaguecoat", "wearing the league coat"); p.place(Vector3(92, .05, 3), 0); await secs(2); ok(st.alma.mind == "routine", "Alma accepts the coat"); await npc("wick"); ok(Game.flag("signed"), "signed in"); await use("j_foul", "Bowl"); await secs(1.7); p.bot = {Powers.ACTS[Book.slots().find("replay")]: 2}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}; ok(p.echo != null, "Replay released"); await secs(.35); p.bot = {interact = 2}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {interact = -1}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}; await secs(.6); await shot("perform_4"); await secs(3); await idle(); await secs(1)
func returned() -> void:
	for f: String in ["pin1", "pin2", "pin3", "alma", "coat2", "watch"]: st.npcs[f].scripted = true
	await npc("dot"); for k in ["j_t1", "j_t2", "j_t3"]: await use(k, "transfers")
	await use("j_tape", "reel"); ok(Game.flag("tape_heard"), "heard the reel"); await use("j_board", "board"); ok(st.bus_t >= 0, "bus is called"); var t := 0; while st.power and t < 2000: await get_tree().physics_frame; t += 1
	ok(not st.power, "the breaker trips"); await shot("returned_4"); await use("j_breaker", "Reset"); ok(st.power, "lights back on"); t = 0
	while not st.ended and t < 5000: await get_tree().physics_frame; t += 1; if not st.power and not st.talking and t % 60 == 0: await use("j_breaker", "Reset")
	await idle(); await secs(.6)
