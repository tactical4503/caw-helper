extends "res://tests/odd.gd"
## The twenty-seven pictures every visual change is judged by, always taken the same way: shots.tscn <dir> menus|creator|world|people   (RES=1366x768 for other sizes)
func jump(k: String, zone := "", yaw := INF) -> void:
	p.place(main.level.mark(k) + Vector3.UP * .05, yaw if yaw != INF else main.level.yaw(k)); p.yaw = p.facing; if zone != "": p.zone = zone
	await secs(1.0)
func calm() -> void: ui.hud.news.live.clear(); ui.hud.news.wait.clear(); ui.hud.caps.clear(); ui.hint_t = 0; ui.hud.place_t = 0
func pic(n: String) -> void: await secs(.35); await shot(n)
func hour(h: float) -> void: tw.pass_time(fposmod(h - tw.hour(), 24.0)); await secs(.8)
func start() -> void:
	Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Second Shift"]; await main.new_game(); p = main.player; st = main.story
	for k: String in ["met_june", "receiver", "filed", "j_done", "met_dot", "met_alma", "met_wick"]: Game.setf(k)
	for k: String in ["fork", "wrench", "shears", "folding", "mirror", "key", "tape", "postcard", "newspaper"]: Game.give(k, 1, true)
	Game.s.ending = "perform"; Game.s.hour = 11.0; Game.s.points = 2; st.go("free"); tw = st.town; pw = p.laws.pw; Kinds.kin().xp.human = Book.need(6); Book.fill(); await secs(.6)
	for i in 6: Game.note(["Mrs Vale rents three chairs every October. Two are for her.", "The Bell at Jubilee Lanes was rung by somebody with no reflection.", "Harold Finkel delivers to two names at 5 Alder Street."][i % 3])
	calm(); p.bot = {stick = Vector2.ZERO}
func menus() -> void:
	Cfg.v.seen_weller = true; ui._new(1); await secs(.4); await pic("02_returning"); await start(); 
	ui.folder("powers"); await pic("08_abilities"); ui.folder("things"); await pic("12_inventory"); var J = tw.jobs; J.of("extra").begin(); J.of("extra").learn_(J.of("extra").facts()[0][0]); J.of("extra").learn_(J.of("extra").facts()[1][0]); calm(); ui.folder("contract"); await pic("13_contracts"); J.plan("extra"); await pic("14_preparation")
	ui.folder("journal"); await pic("15_journal"); ui.folder("map"); await pic("16_map"); ui.settings(ui.close); await pic("17_settings"); ui.folder("people"); await pic("28_people"); ui.folder("legacy"); await pic("29_standing"); ui.folder("skills"); await pic("30_skills"); ui.close(); ui.title(); await pic("31_title"); ui.files(false); await pic("32_files")
func creator() -> void:
	await start(); ui.creator(false); await secs(.6); var c: Creator = ui.screen; c.r = Recipe.sanitize(Recipe.presets()["Relief"]); c.apply()
	for q: Array in [["body", "03_creator_simple"], ["clothing", "05_clothing"], ["masks", "07_mask"], ["colors", "06_materials"], ["presets", "34_presets"], ["animations", "35_animations"], ["eyes", "36_eyes"]]: c.go(q[0]); await seen(c); await pic(q[1])
	c.r = Recipe.sanitize(Recipe.presets()["Low Star"]); c.apply(); c._mode("simple"); c.customise("top"); await seen(c); await pic("04_creator_advanced"); c.work_on("material"); await seen(c); await pic("06_material"); c._mode("advanced"); c.go("a_mask"); await seen(c); await pic("07_mask_parts"); c._mode("simple"); c.go("body"); c.cmpb.button_pressed = true; c.r = Recipe.sanitize(Recipe.presets()["Second Shift"]); c.r.slots.hat = {id = Recipe.options("hat")[4], c1 = "#201820"}; c.apply(); await seen(c); await pic("37_compare")
func seen(c: Creator) -> void: # every picture taken
	await secs(.5); RenderingServer.render_loop_enabled = true; for i in 900: if c.thumbs.q.size() + c.thumbs.wait > 0: await frames(1)
	await secs(.3)
func world() -> void:
	await start(); await hour(11.0); p.place(Vector3(-20, .1, 0), -PI / 2); p.yaw = -PI / 2; await secs(1.2); calm(); ui.hud.heat = 0; await pic("09_exploration"); await pic("19_alder_day")
	ui.hud.news.push("note", "Found out (1)"); Game.tell("Found out  (1)", "note"); Game.tell("Found out  (2)", "note"); Game.tell("Found out  (3)", "note"); Game.tell("Don Merriweather saw you", "witness"); Game.tell("Donna Merriweather saw you", "witness"); Game.note("One."); Game.note("Two."); Game.give("coin", 3); Game.tell("Skill point earned", "skill"); await pic("27_notifications"); calm()
	var e: NPC = st.spawn_foe("usher", p.global_position + Vector3(3.2, 0, .3), 0) if st.has_method("spawn_foe") else null; ui.hud.heat = 9; if e: e.susp = 1
	await pic("10_combat"); if e: e.queue_free()
	await hour(22.0); calm(); await pic("20_alder_night"); st.ui.rain(true); if main.level.has_method("wet"): main.level.call("wet", true)
	await jump("diner_out" if main.level.marks.has("diner_out") else "orchard_n"); await pic("21_rain"); st.ui.rain(false)
	await hour(15.0); for q: Array in [["apt1_n11", "18_home_a"], ["f_liv", "18_home_b"], ["h_hall", "18_home_c"]]:
		var M: Array = main.level.marks.keys().filter(func(k: String) -> bool: return k.begins_with(q[0]) or main.level.zone_at(main.level.mark(k) + Vector3.UP * .3) == q[0]); if M.size(): await jump(M[0]); calm(); await pic(q[1])
	await jump("stu_w2", "stu_set", PI); calm(); await pic("22_studio"); await jump("low_wait" if main.level.marks.has("low_wait") else "low_desk"); await pic("23_property"); await jump("low_desk", "low_desk"); calm(); await pic("24_attendant")
	await jump("pen_g_in", "pen_c41"); await pic("01_prison")
func people() -> void:
	await start(); await jump("spawn"); var j: Variant = st.npcs.get("june", tw.here.get("june")); ui.auto = false; if j: j.on_talk.call(j)
	await secs(1.6); await pic("11_dialogue"); ui.auto = true; for i in 60: if ui.talk.visible: ui.talk.finish(); ui._next.emit(); ui._picked.emit(0); await secs(.1)
	ui.end_talk(); ui.close(); p.control = true; p.place(Vector3(-20, .1, 0), -PI / 2); await dress({m_shell = {id = "crescent", c1 = "#e8dcc0"}, hat = {id = Recipe.options("hat")[4], c1 = "#201820"}}, {girth = 1.0, fat = 1.0, shoulders = 1.0, height = 1.0, head = 1.0}); await secs(.6); calm(); await pic("25_oversized"); await jump("f_liv" if main.level.marks.has("f_liv") else "spawn"); await pic("25_oversized_indoors")
	p.place(Vector3(-20, .1, 0), -PI / 2); await dress({}, {height = -1.0, leg_len = -1.0, torso_len = -1.0, head = .6}, "doll"); await secs(.6); calm(); await pic("26_small")
	for q: Array in [["Relief", "human"], ["Usher Nine", "doll"], ["Second Shift", "animatronic"]]: Game.s.recipe = Recipe.sanitize(Recipe.presets().get(q[0], Recipe.presets().values()[0])); Game.s.recipe.persona.kind = q[1]; p.apply_look(); p.cam_free = true; p.facing = 0; await secs(1.0); var at := p.global_position + Vector3.UP * p.model.height() * .53; p.cam.fov = 32; p.cam.look_at_from_position(at + Vector3(1.0, .2, -3.4), at); await pic("33_stand_" + q[1]); p.cam_free = false
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true; await call(args[1] if args.size() > 1 else "menus"); Game.erase(1); finish()
