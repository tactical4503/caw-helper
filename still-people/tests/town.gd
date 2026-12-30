extends "res://tests/story.gd"
## A week on Orchard Street, played through the game's own prompts. town.tscn <dir> <day|night|supper|laws|rivals>
var tw: Town
func _ready() -> void:
	await boot(); var how: String = args[1]; ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Second Shift" if how != "supper" else "Usher Nine"]; await main.new_game(); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}
	for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.legend = "The Second Shift"; Game.give("fork"); Game.give("coin", 20); Game.s.hour = {day = 7.6, night = 17.3, race = 9.0, supper = 19.0, laws = 14.0, rivals = 17.2}[how]; st.go("free"); tw = st.town; await secs(.5); ok(main.level.time == Town.phase(Game.s.hour), "the light matches the clock"); await call(how); finish()
## go and stand by somebody, let the town bring them in, talk, choose, leave
func meet(id: String, picks := []) -> void:
	var L := tw.place_of(id); if L.is_empty(): ok(false, "%s is somewhere at %s" % [id, Town.clock(tw.hour())]); return
	if not tw.here.has(id): p.place(m(L[0][0]) + Vector3(0, .1, 0), 0); tw._people(true); await secs(.3)
	if not tw.here.has(id): ok(false, id + " turns up"); return
	var n: NPC = tw.here[id]; ui.picks = picks + [99]; n.set_physics_process(false); var at = n.global_position; await use(at, "Talk"); if is_instance_valid(n): n.set_physics_process(true); n.frozen = false
	if not Game.flag("met_" + id): for q: String in tw.here: print("   ", q, " ", tw.here[q].global_position.snappedf(.1), " met ", Game.flag("met_" + q), " ", tw.here[q].talk_label, " duel ", tw.duel)
	ok(Game.flag("met_" + id), "talked to " + id)
func at_hour(h: float) -> void: tw.pass_time(fposmod(h - tw.hour(), 24.0)); await secs(.3)
func day() -> void:
	p.place(m("h_drive") + Vector3(1.5, .1, 0), 0); tw._people(true); await at_hour(8.0); ok(tw.ev == "pickup", "eight o'clock: the bus misses Pip"); await shot("pip"); await meet("pip", [0]); ok(tw.escort != null, "Pip comes along"); var t := 0.0; var reach := .35; var was := Vector3.INF; var hung := 0.0
	var path := PackedVector3Array(); var pk := 0; reach = .3
	while tw.escort != null and t < 60: # one route, followed corner by corner; asked for again only if it stops working
		if pk >= path.size() or hung > 2: path = NavigationServer3D.map_get_path(p.get_world_3d().navigation_map, p.global_position, m("corner_w"), true); pk = 1; hung = 0
		while pk < path.size() - 1 and Vector2(path[pk].x - p.global_position.x, path[pk].z - p.global_position.z).length() < reach: pk += 1
		var v = path[mini(pk, path.size() - 1)] - p.global_position; v.y = 0
		p.yaw = atan2(-v.x, -v.z); p.bot = {stick = Vector2(0, -1)}; if main.focus is Door and not main.focus.is_open(): main.focus.use(p.global_position)
		await get_tree().physics_frame; t += 1.0 / 60; hung += 1.0 / 60
		if p.global_position.distance_to(was) > .5: was = p.global_position; hung = 0
	print("escort at ", tw.escort.global_position if tw.escort else "-", " me ", p.global_position, " corner ", m("corner_w")); p.bot = {stick = Vector2.ZERO}; await idle(); ok(Game.flag("pip_safe"), "walked to the corner in %.0f s" % t); ok(Game.flag("den_tree"), "the treehouse is mine"); print("clock ", Town.clock(tw.hour()))
	await meet("reyes", [0]); ok(Game.flag("reyes_ask"), "Tomas asks for help"); await use("r_garden", "Water"); await use("r_garden2", "Water"); await meet("reyes", [0]); ok(Game.s.laws.has("tilt"), "Tilt lent"); await shot("reyes")
	await at_hour(12.1); ok(tw.ev == "sale", "noon: the porch sale"); await use(m("f_yard") + Vector3(-2.4, .05, .9), "Pot lid"); ok(Game.has("potlid"), "bought the pot lid"); await shot("sale"); await use(m("f_yard") + Vector3(0, .05, .9), "Night light"); ok(Game.kept("nightlight"), "night light kept")
	ui.auto = false; tw.read_paper(); await secs(.3); await shot("paper"); await press("Fold it away"); await secs(.2); ui.auto = true; await idle(); ok(Game.has("newspaper"), "took a Courier"); await meet("finch", [1]); ok(Game.s.laws.has("standin"), "Stand-in lent"); await meet("gus", [0]); ok(Game.flag("den_court"), "rented number three"); await meet("yolanda" if tw.place_of("yolanda").size() and tw.place_of("yolanda")[0][1] != "bed" else "nadine", [0])
	p.place(m("k_c3_door") + Vector3(0, .1, 0), 0); await secs(.2); ok(not main.level.doors.k_c3.locked, "number three is open"); p.place(m("k_c3_sit") + Vector3(0, .1, 0), PI); await secs(.3); tw.den.begin("court", "armchair"); var put := false
	for i in 24:
		p.yaw = i * PI / 12; p.bot = {stick = Vector2.ZERO}; await get_tree().physics_frame; await get_tree().physics_frame; if tw.den.g_ok: tw.den.put(); put = true; break
	ok(put and tw.den.h("court").items.size() == 1, "an armchair, where I put it"); ui.auto = false; ui.den_page("court"); await secs(.3); await shot("den_page"); ui.close(); ui.chest_page("court"); await secs(.2); await shot("chest"); ui.close(); ui.auto = true; p.place(m("k_c3_sit") + Vector3(0, .1, 0), 0); await secs(.3); await shot("den")
	var d: int = Game.s.day; ui.picks = [0]; tw.den.sleep_menu("court"); await secs(3.5); await idle(); ok(Game.s.day == d + 1 and absf(tw.hour() - 7.0) < .3, "slept until morning, day %d %s" % [Game.s.day, Town.clock(tw.hour())]); ok(tw.done("brown") == "missed" and Game.flag("brown_missed"), "slept through the brownout: missed"); ok(tw.done("last") == "missed", "slept through the last call: missed")
	await main.load_game(1); p = main.player; st = main.story; tw = st.town; p.bot = {stick = Vector2.ZERO}; ok(tw.den.h("court").items.size() == 1 and Game.s.laws.size() >= 2 and tw.done("last") == "missed", "furniture, laws and missed events survive a reload")
	ui.auto = false; for q: String in ["legacy", "skills", "map", "people", "things", "contract"]: ui.folder(q); await secs(.3); await shot("f_" + q)
	ui.close(); print("bonds ", Game.s.folk, " news ", Game.s.news.size())
func night() -> void:
	p.place(m("s_yard") + Vector3(0, .1, 0), 0); await at_hour(17.7); ok(tw.ev == "brown" and Game.s.town.get("blackout", false), "half past five: every light goes"); await secs(.6); await shot("dark"); ok(st.npcs.has("meter"), "something is reading the meter"); await use("s_bench", "breaker"); ok(Game.flag("brown_fixed") and Game.s.laws.has("dark"), "breaker thrown, Brownout lent")
	if is_instance_valid(st.npcs.meter): st.npcs.meter.queue_free(); st.npcs.erase("meter")
	await secs(.5); await meet("ray", [0]); ok(Game.has("nailer") and Game.count("nails") > 0, "Ray gives up the nail gun"); await at_hour(22.0); await meet("inez", [99]); await at_hour(23.6); ok(tw.ev == "last" and st.ring_at == "k_phone", "half eleven: the motel phone rings"); await secs(.4); p.place(m("k_lot") + Vector3(0, .1, 0), 0); await secs(.4); await shot("motel_night"); ui.picks = [0]; await use("k_phone", "Answer"); ok(Game.s.town.get("danny", false), "Danny is holding"); await meet("inez", [0]); ok(Game.flag("inez_line"), "carried the last call to Inez"); ok(Game.s.media.size() > 0, "and it made the news: %s" % [Game.s.media])
	await at_hour(3.1); ok(tw.ev == "door" and not main.level.doors.first.locked, "three o'clock: the standing door"); p.place(m("first_step") + Vector3(0, .1, 0), 0); await secs(.4); await shot("door"); main.level.doors.first.use(p.global_position); await secs(1.2); print("open ", main.level.doors.first.is_open(), " ", tw.ev, " ", Town.clock(tw.hour())); await use("first_step", "Step through"); await secs(3.0); await idle(); ok(Game.s.laws.has("door"), "The Same Door lent"); await shot("after_door")
	p.place(m("orchard_e") + Vector3(0, .1, 0), 0); Game.s.hour = 14.0; tw.pass_time(.01); await secs(7.5); ok(main.level.time == "day", "day"); await shot("noon"); var sd := LightField.sun_dir; p.yaw = atan2(-sd.x, -sd.z); p.pitch = 1.2; p.bot = {stick = Vector2.ZERO}; tw.sky_t = 28.0; await secs(3.6); await idle(); ok(Game.s.town.get("sky_sun", false), "looked at the sun until somebody answered"); await shot("sky")
	ui.auto = false; ui.dial(tw); await secs(.2); for k: String in ["1", "9", "6", "9"]: await press(k) # typed on the pad
	await shot("dial"); ok(Game.s.mods.has("grav"), "1969: a lighter step"); for k: String in ["0", "0", "0", "0"]: await press(k)
	await secs(.2); await shot("exchange"); ok(ui.where == "exchange", "the operator answers"); ui.close(); ui.auto = true; tw.toggle("palette", 1.0); await secs(.2); await shot("palette"); tw.toggle("palette", 1.0)
func supper() -> void:
	await meet("ellery", [0]); ok(Game.has("invitation"), "a card for supper"); await at_hour(19.7); var end: String = args[2] if args.size() > 2 else "toast"
	p.place(m("e_porch") + Vector3(0, .1, 0), 0); await secs(.8); ok(tw.supper.on, "supper is served"); await shot("porch"); p.place(m("e_guest3") + Vector3(.6, .1, 0), 0); await secs(1.5); await shot("parlour"); ok(st.npcs.foot1.mind != "chase", "a guest may stand in the parlour")
	await _end(end)
	ok(Game.s.closed.get("supper", "") == end, "ending: " + end); ok(Game.s.laws.has("loose"), "Loose Things lent"); await secs(.5); await shot("after_" + end); ui.picks = []; p.place(m("orchard_e") + Vector3(0, .1, 0), 0); await secs(1.0); if ui.screen: await shot("report"); await press("Sign it")
	await secs(.4); ok(not tw.supper.on, "the house goes quiet"); await at_hour(8.0); var D := tw.paper(); ok(int(D.lead.w) == 3, "front page: " + D.lead.head); ui.auto = false; tw.read_paper(); await secs(.3); await shot("paper_" + end); ui.close()
func _end(e: String) -> void:
	match e:
		"toast": await use("e_nur", "card"); ok(Game.flag("knows_dolly"), "read Dolly's card"); ui.picks = [3]; await use("e_dinner3", "empty chair")
		"reel": tw.like("august", 3); Game.setf("rv_august_ally"); ui.picks = [0]; if st.npcs.has("foot3"): st.npcs.foot3.queue_free(); st.npcs.erase("foot3")
	if e == "reel": await use("e_und", "projector")
	if e == "called": Game.setf("knows_dolly"); Game.setf("inez_line"); ui.picks = [99]; await use("e_phone", "receiver")
	if e == "fight":
		Game.give("bat"); p.set_weapon("bat"); p.max_hp = 400; p.hp = 400
		st.npcs.foot1.receive({dmg = 5.0, post = 0.0, from = p, kind = "melee"}); await secs(.6); ok(tw.supper.brawl, "one blow and the whole staff knows")
		for k: String in ["foot1", "foot2", "keep1", "foot3"]:
			var f: NPC = st.npcs[k]; await duel(f, 40.0); if k == "foot1": await shot("brawl")
		await secs(1.0); await idle()
func laws() -> void:
	for k: String in Laws.LENT: if not Game.s.laws.has(k): Game.s.laws.append(k)
	p.place(m("pool") + Vector3(0, .1, 0), 0); await secs(.5); var foe := func(o: Vector3) -> NPC:
		var n = st.who("dummy%d" % randi(), "coat", p.global_position + o, 0.0, "coat"); n.scripted = true; return n
	for k: String in Laws.LENT:
		p.stam = 100; p.laws.cd = {}; p.echo_cd = 0; p.set_state("move"); p.place(m("orchard_n") + Vector3(0, .1, 0), PI / 2); p.pitch = -.25; await secs(.75)
		var n: NPC = foe.call(p.fwd() * 3.0) if k in ["tilt", "loose", "watchstop", "mirrored"] else null; await secs(.15); var was = p.global_position; var np = n.global_position if n else Vector3.ZERO; if k == "door": p.place(main.level.doors.f_front.center() - Vector3(0, .9, 1.0), 0); await secs(.1)
		if k in ["shadow", "dark"] and main.level.time != "night": Game.s.hour = 22.0; await secs(8.0)
		if k in ["shadow", "dark"]: p.place(m("k_back" if k == "dark" else "b3_yard") + Vector3(0, .1, 0), 0); await secs(.3)
		if k == "shadow": print("  exposure ", LightField.exposure(p.global_position + Vector3.UP, p.zone))
		var good = p.laws.cast(k); await secs(.25); await shot("law_" + k); await secs(1.6)
		match k:
			"tilt": good = good and n.global_position.distance_to(np) > 2
			"loose", "mirrored": if k == "mirrored": p.receive({dmg = 20.0, post = 5.0, from = n, kind = "melee"})
			"swap": good = good and p.global_position.distance_to(was) > 1
			"dark": good = good and not LightField.in_zone("out").any(func(l: LightField.L) -> bool: return l.pos.distance_to(p.global_position) < 5)
		if k in ["loose", "mirrored"]: good = good and n.hp < n.max_hp
		ok(good, "law works: " + Laws.D[k].n); if n and is_instance_valid(n): st.npcs.erase(n.id); n.queue_free()
		if k == "shadow": Game.s.hour = 14.0; await secs(8.0)
		if k == "dark": p.laws._lights_back()
		p.laws.shadow_t = minf(p.laws.shadow_t, .01); await get_tree().physics_frame; await get_tree().physics_frame
	for g: String in ["nailer", "flare", "camera", "remote"]:
		tw.grant(g); p.place(m("orchard_n") + Vector3(0, .1, 0), 0); p.pitch = -.1; p.set_state("move"); await secs(.3); p.bot = {stick = Vector2.ZERO, aim = 1}; await secs(.4); var cd = -p.cam.global_basis.z; var o = p.cam.global_position + cd * 5.5 - p.global_position; o.y = 0; var n: NPC = foe.call(o); n.hostile = true; if g == "remote": main.level.sets.append([p.global_position + p.fwd() * 5, "out"])
		n.home_yaw = n.look_yaw(p.global_position); n.facing = n.home_yaw; n.model.rotation.y = n.facing; p.set_weapon(Game.s.weapon); var am := Game.count(Game.RANGED[g].ammo) if Game.RANGED[g].ammo != "" else 0; p.bot = {stick = Vector2.ZERO, aim = 1}; await secs(.5); p.bot = {stick = Vector2.ZERO, aim = 1, light = 1}; await secs(.1); p.bot = {stick = Vector2.ZERO, aim = 1}; await secs(.12); await shot("gear_" + g); await secs(.3); p.bot = {stick = Vector2.ZERO}
		print(g, " ", n.state, " ", n.held_t, " ", n.hp, " f ", rad_to_deg(n.fwd().angle_to(p.global_position - n.global_position)), " ", p.ray().collider); ok((n.hp < n.max_hp) if g in ["nailer", "flare"] else (n.state == "held" if g == "camera" else main.level.chatter.size() > 0), "instrument works: " + g); ok(am == 0 or Game.count(Game.RANGED[g].ammo) == am - 1, "uses ammunition: " + g); st.npcs.erase(n.id); n.queue_free(); await secs(.4)
	for w: String in Game.TRICKS: Game.give(w); p.set_weapon(w); p.set_state("move"); p.stam = 100; p.place(m("orchard_n") + Vector3(0, .1, 0), 0); var n: NPC = foe.call(p.fwd() * 1.1); await secs(.15); p.bot = {stick = Vector2.ZERO, light = 2}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}; await secs(.16); await shot("arm_" + w); await secs(.6); ok(n.hp < n.max_hp, "weapon lands: " + w); st.npcs.erase(n.id); n.queue_free()
func rivals() -> void:
	for id: String in ["mercy", "august", "spindle", "penny", "billie", "channel"]:
		if id == "channel": Game.s.town.ev_door = "done"
		if tw.place_of(id).is_empty(): await at_hour({mercy = 17.0, august = 18.0, spindle = 19.5, penny = 9.5, billie = 10.5, channel = 1.5}[id])
		var L := tw.place_of(id); p.place(m(L[0][0]) + Vector3(0, .1, 0), 0); tw._people(true); await secs(.3)
		if not tw.here.has(id): ok(false, id + " is here"); continue
		p.hp = 100; p.max_hp = 100; await meet(id, [0, 0]); if tw.duel == null and tw.here.has(id): tw.fight(tw.here[id], id)
		var n: NPC = tw.duel; ok(n != null, "duel: " + id); if n == null: continue
		n.set_physics_process(true); p.max_hp = 900; p.hp = 900; Tricks.go(n, n.trick); await secs(.4); await shot("duel_" + id); var pts: int = Game.s.points; var t := 0.0
		while tw.duel != null and t < 45:
			var v = n.global_position - p.global_position; p.yaw = atan2(-v.x, -v.z); p.stam = 100; if v.length() > 5: p.place(n.global_position - v.normalized() * 1.5 + Vector3.UP * .1, p.yaw)
			p.bot = {stick = Vector2(0, -1) if v.length() > 1.5 else Vector2.ZERO, light = 2 if int(t * 60) % 24 == 0 else 0}; await get_tree().physics_frame; t += 1.0 / 60
		p.bot = {stick = Vector2.ZERO}; await idle(); await secs(1.6); await idle(); print("  beat ", Game.flag("rv_%s_beat" % id), " pts ", pts, "->", Game.s.points, " duel ", tw.duel); ok(Game.flag("rv_%s_beat" % id) and tw.duel == null and Game.s.points == pts + 1, "%s yields after %.0f s and is still standing" % [id, t]); ok(is_instance_valid(n) and not n.dead and not n.hostile, id + " goes back to their day")
	p.max_hp = 100; p.hp = 14
	ui.auto = false; ui.last_i["people"] = "mercy"; ui.folder("people"); await secs(.4); await shot("rival_page"); ui.folder("legacy"); await secs(.3); await shot("legacy"); ui.close()
func race() -> void:
	await at_hour(9.5); var L := tw.place_of("penny"); p.place(m(L[0][0]) + Vector3(0, .1, 0), 0); tw._people(true); await secs(.3); var n: NPC = tw.here["penny"]; tw.start_race(n); ok(tw.race == n, "Penny is off, to %s" % tw.race_to); await secs(.5); ok(n.global_position.distance_to(m(tw.race_to)) > 5, "and it is a real distance"); var t := 0.0; var d0 = n.global_position.distance_to(m(tw.race_to)); await secs(2.0); ok(n.global_position.distance_to(m(tw.race_to)) < d0 - 2, "she really runs"); await shot("race")
	while tw.race != null and t < 40:
		var path := NavigationServer3D.map_get_path(p.get_world_3d().navigation_map, p.global_position, m(tw.race_to), true); var pk := 1; while pk < path.size() - 1 and Vector2(path[pk].x - p.global_position.x, path[pk].z - p.global_position.z).length() < .35: pk += 1
		var v = path[mini(pk, path.size() - 1)] - p.global_position; v.y = 0
		p.yaw = atan2(-v.x, -v.z); p.stam = 100; p.bot = {stick = Vector2(0 if t < 1 or p.velocity.length() > .8 or fmod(t, 2.0) < 1 else .9, -1), sprint = 1}; if main.focus is Door and not main.focus.is_open(): main.focus.use(p.global_position)
		await get_tree().physics_frame; t += 1.0 / 60
	p.bot = {stick = Vector2.ZERO}; await secs(.5); await idle(); print("race over after %.0f s, laws %s" % [t, Game.s.laws]); ok(t < 40, "the race ends")
	# losing a duel costs pride, not the file
	await at_hour(18.0); L = tw.place_of("august"); p.place(m(L[0][0]) + Vector3(0, .1, 0), 0); tw._people(true); await secs(.3); n = tw.here["august"]; tw.fight(n, "august"); p.hp = 13; await secs(.2); p.receive({dmg = 60.0, post = 0.0, from = n, kind = "melee"}); await secs(1.0); await idle(); await secs(1.0); ok(tw.duel == null and not p.dead and int(Game.s.town.get("losses_august", 0)) == 1, "losing to a rival is survivable and remembered")
	p.hp = 5; Game.s.hour = 14.0; ui.auto = false; p.receive({dmg = 60.0, post = 0.0, from = null, kind = "fall"}); await secs(4.5); ok(p.dead and ui.where == "death", "really dying still says so (%s)" % ui.where); await shot("vacant")
