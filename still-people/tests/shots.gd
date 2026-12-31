extends "res://tests/odd.gd"
## The twenty-seven pictures every visual change is judged by, always taken the same way: shots.tscn <dir> menus|creator|world|rooms|homes_|streets|people|stands   (RES=1366x768 for other sizes)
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
	p.place(Vector3(30, .1, 0), -1.1); p.zone = "out"; await secs(1.0); calm(); await pic("21_rain"); st.ui.rain(false)
	await rooms()
## stand somewhere exact and look a given way
func at_(m: String, off: Vector3, yaw: float, n: String, pitch := -.1) -> void:
	await jump(m, "", yaw); p.place(main.level.mark(m) + off, yaw if is_finite(yaw) else p.yaw); p.pitch = pitch; await secs(.9); calm(); await pic(n)
func rooms() -> void:
	if p == null: await start()
	p.control = true; await at_("stu_w2", Vector3(-3.4, 0, -.4), PI + .5, "22_studio"); await at_("stu_w3", Vector3(0, 0, 0), PI * .5, "22_studio_b"); await at_("stu_tape", Vector3(0, 0, -.6), PI * .5, "22_studio_gallery")
	await at_("low_in", Vector3(2.0, 0, -1.0), -.35, "23_property"); await at_("low_desk", Vector3.ZERO, PI, "24_attendant"); await at_("low_dk", Vector3.ZERO, PI, "24_attendant_far"); await at_("pen_cell", Vector3(-.2, 0, -.2), PI + .7, "01_prison"); await at_("pen_hole", Vector3(.4, 0, -.6), -.8, "01_prison_b")
	await at_("low_d1", Vector3(0, 0, 0), PI * .5, "24_drawers")
func quiet() -> void: # what is left on the screen when nothing is happening
	await start(); p.control = true; await secs(9.0); await pic("09_quiet"); print("overlay at rest: ", st.ui.hud.vis)
func homes_() -> void:
	await start(); p.control = true
	for id: String in ["n2", "s2", "b3", "b9", "b11", "o1", "s3", "b13"]:
		if main.level.marks.has(id + "_hall"): await at_(id + "_hall", Vector3(0, .05, 0), main.level.marks[id + "_hall"][2] + (.5 if absi(id.hash()) % 2 else -.5), "18_home_" + id)
func streets() -> void:
	await start(); p.control = true; await hour(9.0)
	for id: String in ["n2", "b3", "s4", "c4", "b1"]: var F := Plan.frame(id); var v: Vector3 = F * Vector3(2.0, .1, 3.0); p.place(v, atan2((F.basis.z).x, (F.basis.z).z)); p.zone = "out"; await secs(1.2); calm(); await pic("19_yard_" + id)
	for q: Array in [["alder", Vector2(22, 16)], ["mill", Vector2(-86, 10)]]: var N := Plan.near(q[0], q[1]); var o: Vector2 = N[0]; var dd: Vector2 = q[1] - o; p.place(Vector3(o.x, .1, o.y), atan2(-dd.x, -dd.y)); await secs(1.0); calm(); await pic("19_board_" + q[0])
	p.place(Vector3(66, .1, 8.5), PI); await secs(1.0); calm(); await pic("19_busstop")
func people() -> void:
	await start(); await jump("spawn"); var j: Variant = st.npcs.get("june", tw.here.get("june")); ui.auto = false; if j: j.on_talk.call(j)
	await secs(1.6); await pic("11_dialogue"); ui.auto = true; for i in 60: if ui.talk.visible: ui.talk.finish(); ui._next.emit(); ui._picked.emit(0); await secs(.1)
	ui.end_talk(); ui.close(); p.control = true; p.place(Vector3(-20, .1, 0), -PI / 2); await dress({m_shell = {id = "crescent", c1 = "#e8dcc0"}, hat = {id = Recipe.options("hat")[4], c1 = "#201820"}}, {girth = 1.0, fat = 1.0, shoulders = 1.0, height = 1.0, head = 1.0}); await secs(.6); calm(); await pic("25_oversized"); await jump("f_liv" if main.level.marks.has("f_liv") else "spawn"); await pic("25_oversized_indoors")
	p.place(Vector3(-20, .1, 0), -PI / 2); await dress({}, {height = -1.0, leg_len = -1.0, torso_len = -1.0, head = .6}, "doll"); await secs(.6); calm(); await pic("26_small")

func stands() -> void:
	await start(); p.control = true; p.place(Vector3(-20, .1, 0), -PI / 2); ui.close()
	for q: Array in [["Relief", "human", "plain"], ["Usher Nine", "doll", "plain"], ["Second Shift", "animatronic", "plain"], ["Off-Season", "apparition", "plain"], ["Your Uncle", "human", "stern"], ["Low Star", "human", "polite"], ["Feed Season", "human", "restless"], ["Visitor", "human", "curious"]]:
		Game.s.recipe = Recipe.sanitize(Recipe.presets().get(q[0], Recipe.presets().values()[0])); Game.s.recipe.persona.kind = q[1]; Game.s.recipe.persona.nature = q[2]; p.apply_look(); p.cam_free = true; p.facing = 0; await secs(1.6); var at := p.global_position + Vector3.UP * p.model.height() * .53; p.cam.fov = 32; p.cam.look_at_from_position(at + Vector3(1.0, .2, -3.6), at); await pic("33_stand_%s_%s" % [q[1], q[2]]); p.cam_free = false
	Game.s.recipe = Recipe.sanitize(Recipe.presets()["Low Star"]); p.apply_look(); p.place(Vector3(-20, .1, 0), 0); p.yaw = .9; await secs(2.0); await pic("38_back_lowstar"); p.place(Vector3(-6, .1, 4), 0); p.yaw = PI; await secs(1.0); await pic("39_wall")
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true; await call(args[1] if args.size() > 1 else "menus"); Game.erase(1); finish()
