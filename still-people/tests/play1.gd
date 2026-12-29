extends Harness
## Movement, camera, doors, mantle, stealth, combat: driven through the same input layer as a person.
var p: Player; var st: Story
func hold(b: Dictionary, t: float) -> void: p.bot = b; await secs(t); p.bot = {stick = Vector2.ZERO}
func tap(a: String) -> void: p.bot = {a: 2}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {a: -1}; await get_tree().physics_frame; await get_tree().physics_frame; p.bot = {stick = Vector2.ZERO}
func _ready() -> void:
	await boot(); Game.slot = 3; Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Low Star"]; await main.new_game(); await secs(.6); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}; main.ui.auto = true; print("zone ", p.zone, " npcs ", st.npcs.keys()); await shot("p01_start")
	var a := p.global_position; await hold({stick = Vector2(0, -1)}, .8); ok(p.global_position.distance_to(a) > 1.5, "walks (%.2f m)" % p.global_position.distance_to(a)); await shot("p02_walk")
	p.place(level_m("a_porch") + Vector3(0, .05, 3), 0); await secs(.5); await shot("p03_street"); a = p.global_position; await hold({stick = Vector2(0, -1), sprint = 1}, .7); ok(p.global_position.distance_to(a) > 2, "sprints"); ok(p.stam < 100, "sprint costs stamina")
	p.place(level_m("a_porch"), 0); await secs(.4); print("focus ", main.focus, " prompt ", main.ui.hud.prompt); await tap("interact"); await secs(.7); ok(main.level.doors.a_front.is_open(), "front door opens"); await hold({stick = Vector2(0, -1)}, 1.0); print("zone ", p.zone); ok(p.zone.begins_with("a_"), "walks through the door"); await shot("p04_inside")
	await tap("crouch"); await secs(.4); ok(p.crouching, "crouches"); a = p.global_position; await hold({stick = Vector2(0, -1)}, .6); ok(p.last_step_r < 3, "crouched steps are quiet (%.1f)" % p.last_step_r); await tap("crouch")
	# garage gap
	p.place(level_m("b_gar") + Vector3(0, 0, 0), 0); await secs(.3); print("gar zone ", p.zone)
	# mantle through the locker window
	Game.s.stage = "jubilee"; st.setup(); await secs(.3); var w := level_m("j_window"); p.place(w + Vector3(0, .05, 0), _yaw_in(w)); await secs(.4); await shot("p05_window"); p.place(Vector3(w.x - 1.1, .05, w.z), -PI / 2); await secs(.2); await tap("jump"); await secs(.8); print("on ", p.global_position); await hold({stick = Vector2(0, -1), walk = 1}, .5); print("prompt ", main.ui.hud.prompt); await tap("jump")
	await secs(.9); print("after mantle zone ", p.zone, " ", p.global_position, " crouch ", p.crouching); ok(p.zone.begins_with("j_"), "climbs in through the locker window"); await shot("p06_locker")
	# combat against a pinsetter
	st.alma.scripted = true; for q in ["pin2", "pin3", "coat2", "watch"]: st.npcs[q].queue_free(); st.npcs.erase(q)
	p.place(Vector3(92, .05, 0), PI / 2); var f: NPC = st.npcs.pin1; f.global_position = Vector3(88.6, .05, 0); f.facing = -PI / 2; f._alert(p); p.lock = f; await secs(.3); await shot("p07_fight"); var h := f.hp; var t0 := tk(); var hits := 0; var blocks := 0; p.struck.connect(func(r: String, _h: Dictionary) -> void: print("  kit ", r)); f.struck.connect(func(r: String, _h: Dictionary) -> void: print("  pin ", r, " hp ", f.hp))
	while not f.dead and tk() - t0 < 14000 and not p.dead:
		if f.state == "attack": p.bot = {block = 1, stick = Vector2.ZERO}
		elif f.global_position.distance_to(p.global_position) > 1.8: p.bot = {stick = Vector2(0, -1)}
		elif p.state == "move": p.bot = {light = 2, stick = Vector2.ZERO}
		else: p.bot = {stick = Vector2.ZERO}
		await get_tree().physics_frame
	ok(f.dead, "defeats a pinsetter (%.1f s, kit hp %d)" % [(tk() - t0) / 1000.0, p.hp]); p.bot = {stick = Vector2.ZERO}; await shot("p08_after")
	finish()
func level_m(k: String) -> Vector3: return main.level.mark(k)
func _yaw_in(w: Vector3) -> float: return atan2(-(77 - w.x), 0) if false else 0.0
func tk() -> int: return int(Engine.get_physics_frames() * 1000.0 / 60)
