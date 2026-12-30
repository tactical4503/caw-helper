extends "res://tests/story.gd"
## Game code alone, nothing drawn: milliseconds for each sixtieth of a second, then what each part saves when it is switched off. cost.tscn <dir> [parts]
func run_(k := 240) -> float:
	RenderingServer.render_loop_enabled = false; var a := Time.get_ticks_usec()
	for i in k: await get_tree().process_frame
	return (Time.get_ticks_usec() - a) / 1000.0 / k
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Relief"]; await main.new_game(); p = main.player; st = main.story; for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.hour = 8.0; st.go("free"); p.bot = {stick = Vector2.ZERO}; p.place(Vector3(-20, .1, 0), -PI / 2); await secs(6.0); var b := await run_(); for i in 4: b = minf(b, await run_())
	print("all %.2f ms" % b); if args.size() < 2: finish(); return
	var T: Array[Node] = [st.town, ui, ui.hud, p, st, main, main.level]; for c: Node in st.town.get_children() + p.get_children() + main.level.get_children().filter(func(x: Node) -> bool: return x.get_script() != null and not x is NPC and not x is Door and not x is Kit): if c.get_script(): T.append(c)
	var out := []; for t: Node in T:
		var m := t.process_mode; t.process_mode = Node.PROCESS_MODE_DISABLED if t.get_child_count() == 0 or t in [ui.hud] else m; t.set_process(false); t.set_physics_process(false); var q := await run_(120); t.process_mode = m; t.set_process(true); t.set_physics_process(true); out.append([b - q, t.get_script().get_global_name() if t.get_script() else t.name]); print("  . %.2f %s" % out[-1])
	var N: Array = main.level.get_children().filter(func(x: Node) -> bool: return x is NPC); for x: NPC in N: x.set_process(false); x.set_physics_process(false)
	out.append([b - await run_(120), "%d people" % N.size()]); for x: NPC in N: x.set_process(true); x.set_physics_process(true)
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0]); for x: Array in out.slice(0, 14): print("  %.2f %s" % x)
	finish()
