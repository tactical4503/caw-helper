extends "res://tests/doors.gd"
## The first night, played from the title: prison.tscn <dir> self|forty|sneak|fight|skip
func tapkey(a: String) -> void: p.bot = {a: 2}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {a: -1}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}
func go_(k: String, near := .5) -> bool: var r := await walk(main.level.mark("pen_" + k), near); return r
func press_e(what: String) -> void: await get_tree().physics_frame; await get_tree().physics_frame; ok(ui.hud.prompt.contains(what) or ui.hud.prompt == "" and what == "", "prompt '%s' for %s" % [ui.hud.prompt, what]); await tap(); await secs(.3); await idle()
func flat() -> void:
	p.bot = {crouch = 2}; while not p.crouching: await get_tree().physics_frame
	for i in 40: p.bot = {crouch = 1}; await get_tree().physics_frame; if i % 6 == 0 and OS.has_environment("TALK"): print(i, " ", p.crouching, p.moves.prone, " ", p.moves._down_t, " ", p.state, p.control, st.talking, ui.where, ui.waiting)
	p.bot = {stick = Vector2.ZERO}; await secs(.2)
func look_at_(q: Vector3) -> void: var v := q - p.global_position; p.yaw = atan2(-v.x, -v.z); p.facing = p.yaw; await get_tree().physics_frame; await get_tree().physics_frame
func _ready() -> void:
	await boot(); var how: String = args[1]; ui = main.ui; ui.auto = true; Game.slot = 2; Game.erase(2); var was: bool = Cfg.v.seen_weller; Cfg.v.seen_weller = how == "skip"; ui.title(); await secs(.3); ui._new(2); if how == "skip": await secs(.4); ok(ui.where == "again", "asked first"); await shot("again"); ui.short = true; main.begin(true)
	var n := 0; var shots := 0; ui.auto = how != "self"; while ui.where != "creator" and n < 3000: await get_tree().physics_frame; n += 1; if n % 70 == 69 and how == "self" and ui.waiting: shots += 1; await shot("open_%d" % shots); ui.talk.finish(); ui._next.emit()
	ok(ui.where == "creator", "the photograph is the creator (%d frames)" % n); await secs(.6); await shot("photo"); var cr: Creator = ui.find_children("*", "Creator", true, false)[0] if ui.find_children("*", "Creator", true, false).size() else null; if cr == null: for c: Node in ui.get_children(): if c is Creator: cr = c
	ui.auto = true; ok(cr != null, "creator found"); cr.r = Recipe.presets()["Second Shift"].duplicate(true); cr.done.emit(true); if how == "skip": await skip(was); return
	await secs(3.0); hook(); ok(st.stage() == "weller" and p.zone == "pen_c41", "awake in %s" % p.zone); ok(Game.s.recipe.name == "Second Shift", "as " + str(Game.s.recipe.name)); await shot("cell"); ok(not Game.has("ruler"), "nothing on you")
	ok(main.level.doors.pen_c41.locked, "locked in"); await go_("hole"); await look_at_(main.level.mark("pen_hole") + Vector3(-1, 0, 0)); await press_e("panel"); ok(Game.flag("pen_hole"), "panel off")
	await flat(); ok(p.moves.prone, "flat"); await look_at_(p.global_position + Vector3(-3, 0, 0)); p.bot = {stick = Vector2(0, -1)}; await secs(2.6); p.bot = {stick = Vector2.ZERO}; ok(p.zone == "pen_c40", "through the hole: " + p.zone); await tapkey("crouch"); await tapkey("crouch"); await secs(.3); if p.crouching: await tapkey("crouch")
	await shot("dell"); ui.picks = [0]; await st.npcs.dell.on_talk.call(st.npcs.dell); await idle(); ok(Game.flag("met_dell"), "Dell")
	await go_("n40"); if not Game.flag("pen_dark"): p.place(main.level.mark("pen_n40") + Vector3.UP * .05, 0)
	ui.auto = true; await secs(1.2); await shot("dark1"); ui.auto = false; await secs(2.6); await shot("dark2"); ui.auto = true; ui.talk.finish(); ui._next.emit(); await idle(); n = 0; while not p.control and n < 900: await get_tree().physics_frame; n += 1
	ok(Game.flag("pen_dark") and st.out_.count != null, "the lights are out and he is there"); await secs(.4); await shot("block"); var C: NPC = st.out_.count
	Game.save(); await main.load_game(2); hook(); ok(st.stage() == "weller" and st.out_.count != null and Game.flag("pen_hole"), "a reload lands in the same night: " + p.zone); C = st.out_.count
	match how:
		"self", "forty":
			C.set_physics_process(false); p.place(main.level.mark("pen_g_in") + Vector3.UP * .05, 0); await secs(.3); await go_("file", .6); await look_at_(main.level.mark("pen_file") + Vector3(-1, 0, 0)); if how == "self": await use("pen_file", "register")
			ui.picks = [2 if how == "self" else 0]; await use("pen_mic", "microphone"); await idle(); await secs(.5); ok(Game.s.flags.pen_count == how, "settled: " + str(Game.s.flags.pen_count)); await shot("settled")
			await use("pen_key", "key"); ok(Game.has("countykey"), "key"); await use("pen_drawer", "photograph"); ok(Game.flag("pen_photo"), "own file"); ui.picks = [1]; await st.npcs.boyd.on_talk.call(st.npcs.boyd); await idle(); ok(Game.flag("pen_boyd"), "Boyd comes"); await shot("boyd")
		"sneak": # past him, crouched, by way of the bunk in 38
			await use("pen_key", "key"); C.global_position = main.level.mark("pen_east"); C.ri = 4; await secs(.2); p.place(main.level.mark("pen_west") + Vector3.UP * .05, 0); await tapkey("crouch"); await go_("n38"); main.level.doors.pen_c38.use(p.global_position); await secs(.6)
			var q: Array = []; for b: Array in main.level.beds: if b[2] == "pen_c38": q = b
			ok(q.size() > 0, "a bunk in 38"); await walk(q[0], 1.3); await secs(.5); ok(p.moves.nook.on, "the bunk is offered, %.1f m off" % p.global_position.distance_to(q[0])); p.moves._enter(); await secs(.8); ok(p.state == "hide", "under the bunk"); await shot("hidden"); C.susp = 0; C.global_position = main.level.mark("pen_n38"); await secs(1.5); ok(C.mind == "routine", "he counts past you: " + C.mind); await tap(); await secs(.3); C.global_position = main.level.mark("pen_west"); C.set_physics_process(false)
		"fight":
			p.place(main.level.mark("pen_cot") + Vector3.UP * .05, 0); await secs(.3); await use("pen_cot", "mop"); ok(Game.s.weapon == "mop", "armed with a mop"); p.place(C.global_position + Vector3(1.6, .05, 0), 0); var f := 0; p.max_hp = 100; p.hp = 100; while not C.dead and f < 2600 and not p.dead: await look_at_(C.global_position); p.bot = {stick = Vector2(0, -1) if p.global_position.distance_to(C.global_position) > 1.7 else Vector2.ZERO, light = 2 if f % 24 == 0 else 0, block = 1 if C.state == "attack" else 0}; f += 2
			p.bot = {stick = Vector2.ZERO}; ok(C.dead, "put down in %.0f s, %d health left" % [f / 60.0, p.hp]); await secs(.4); ok(Game.s.flags.get("pen_count", "") == "dead", "and it is written down"); await use("pen_key", "key"); p.hp = maxf(p.hp, 60)
	p.place(main.level.mark("pen_dell") + Vector3(.2, .05, -.9), 0); await secs(.3); ui.picks = [0]; await st.npcs.dell.on_talk.call(st.npcs.dell); await idle(); print("dell comes: ", Game.flag("pen_dell"))
	p.place(main.level.mark("pen_east") + Vector3.UP * .05, 0); await secs(.3); await look_at_(main.level.doors.pen_prop.center()); await tap(); await secs(.6); if not main.level.doors.pen_prop.is_open(): await tap(); await secs(.6)
	ok(main.level.doors.pen_prop.is_open() or Game.flag("pen_prop"), "property opens"); ok(await go_("ines", .9) or p.zone == "pen_prop", "in property: " + p.zone); await secs(.3); await shot("prop")
	ui.picks = [0]; await st.npcs.penny.on_talk.call(st.npcs.penny); await idle(); await use("pen_box41", "box 41"); ok(Game.has("ruler") and Game.s.weapon == "ruler", "own things back"); p.place(main.level.mark("pen_ines") + Vector3.UP * .05, 0); var W: Door = main.level.doors.pen_wash; if not W.is_open(): W.use(p.global_position); await secs(.6)
	ok(await go_("grate", .15) or p.zone == "pen_wash", "laundry: " + p.zone); await shot("wash")
	await flat(); await look_at_(main.level.mark("pen_pipe")); p.bot = {stick = Vector2(0, -1)}; await secs(3.4); p.bot = {stick = Vector2.ZERO}; ok(p.zone == "pen_drain", "into the drain: " + p.zone); await tapkey("crouch"); await idle(); await secs(.3); if p.crouching: await tapkey("crouch")
	await shot("drain"); ok(await go_("sump", 1.0), "the wet end: " + p.zone); ui.picks = [1]; await st.npcs.mercy.on_talk.call(st.npcs.mercy); await idle(); ok(Game.flag("met_mercy"), "Mercy"); await shot("sump")
	var L: Vector3 = main.level.mark("pen_ledge"); var S: Vector3 = main.level.mark("pen_sump"); var back := Vector3(S.x - L.x, 0, S.z - L.z).normalized(); p.place(Vector3(L.x, S.y + .05, L.z) + back * 1.75, 0); await look_at_(L); await secs(.2); await tapkey("jump"); await secs(.7); print("ledge: ", p.state, " ", p.global_position - L); await shot("hang"); if p.state == "hang": await tapkey("jump")
	await secs(1.4)
	ok(p.global_position.y > 2.0, "up on the ledge %.2f" % p.global_position.y); if p.global_position.y < 2: p.place(main.level.mark("pen_ledge") + Vector3.UP * .1, 0)
	await secs(.3); await shot("ledge"); p.place(main.level.mark("pen_out") + Vector3.UP * .05, 0); await secs(.3); tap(); await arrive_(was)
func arrive_(was: bool) -> void:
	ui.auto = false; var n := 0; while ui.where != "card" and n < 900: await get_tree().physics_frame; n += 1; if ui.waiting: ui.talk.finish(); ui._next.emit()
	ok(ui.where == "card", "arrival"); await secs(.4); await shot("card"); for b: Node in ui.find_children("*", "Button", true, false): if b.is_visible_in_tree() and b.text == "Walk into town": b.pressed.emit()
	ui.auto = true; await secs(2.2); hook(); ok(st.stage() == "free" and st.town.roam() and p.zone == "out" and p.control, "loose in town at %s, hour %.1f" % [Plan.sign_at(p.global_position), Game.s.hour]); await shot("town"); ok(Cfg.v.seen_weller, "remembered for next time"); Cfg.v.seen_weller = was; Cfg.save(); ok(st.obj().contains("June"), st.obj())
	if Game.flag("pen_dell"): ok(st.town.place_of("dell").size() > 0, "Dell lives in town now"); var at: Vector3 = main.level.mark(st.town.place_of("dell")[0][0]); p.place(at + Vector3(-34, .1, 0), 0); await secs(1.5); p.place(at + Vector3(2, .1, 2), 0); await secs(1.0); ok(is_instance_valid(st.town.here.get("dell")), "and can be met: %s" % [st.town.place_of("dell")]); await shot("dell_town")
	ui.folder("contract"); await secs(.3); await shot("page"); ui.close(); await secs(.2); ui.picks = [0, 0]; p.place(main.level.mark("office_in") + Vector3.UP * .05, 0); await secs(.6); await st.june(st.npcs.june); await idle(); await secs(.5); ok(st.stage() == "call" and main.level.time == "dusk", "June starts Contract 01: %s, %s" % [st.stage(), main.level.time]); Game.save(); await main.load_game(2); hook(); ok(st.stage() == "call", "and it is in the file"); finish()
func skip(was: bool) -> void: await arrive_(was)
