extends "res://tests/story.gd"
## Close looks at things the other tests only use: weapons in the hand, people asleep and seated, a furnished home. Also counts what each place costs to draw. look.tscn <dir>
var cam: Camera3D; var tw: Town
func aim_at(at: Vector3, from: Vector3, n: String, fov := 50.0) -> void: p.cam_free = true; p.cam.fov = fov; p.cam.look_at_from_position(from, at); await get_tree().physics_frame; await secs(.1); await shot(n)
func inside(n: NPC) -> Vector3: # a spot in the same room, high up, toward the middle
	for r: Array in main.level.rects: if r[0] == n.zone and n.global_position.x > r[1] and n.global_position.x < r[2] and n.global_position.z > r[3] and n.global_position.z < r[4]:
		var g := n.global_position; return Vector3(r[1] + .35 if g.x > (r[1] + r[2]) / 2 else r[2] - .35, g.y + 1.5, r[3] + .35 if g.z > (r[3] + r[4]) / 2 else r[4] - .35)
	return n.global_position + Vector3(1.5, 1.4, 1.5)
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Second Shift"]; await main.new_game(); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}
	for k: String in ["met_june", "receiver", "filed", "j_done", "den_court", "den_tree", "den_attic", "den_cellar"]: Game.setf(k)
	Game.s.hour = 14.0; st.go("free"); tw = st.town; await secs(.5); ui.hud.visible = false; p.place(m("orchard_n") + Vector3(0, .1, 0), 0)
	for w: String in Game.TRICKS.keys() + ["nailer", "flare", "camera", "remote"]:
		Game.give(w); if Game.RANGED.has(w): Game.s.ranged = w; Game.s.weapon = "ruler"; p.set_weapon("ruler"); p.bot = {stick = Vector2.ZERO, aim = 1}
		else: p.set_weapon(w)
		await secs(.4); var h := p.model.hand_pos(); await aim_at(h, h + Vector3(.5, .25, -1.0) if not Game.RANGED.has(w) else h + Vector3(1.0, .2, -.35), "w_" + w, 40)
	p.bot = {stick = Vector2.ZERO}; p.cam_free = false
	var H := tw.den.h("court"); H.items.clear(); p.place(m("k_c3_sit") + Vector3(0, .1, 0), 0); await secs(.3); var z := "k_c3"; var R: Array = main.level.rects.filter(func(q: Array) -> bool: return q[0] == z)[0]; var fy := p.global_position.y; var i := 0
	for k: String in ["hook", "mannequin", "tv_set", "grand_clock", "trunk", "rocker"]:
		var at := Vector3(lerpf(R[1] + .6, R[2] - .6, (i % 3) / 2.0), fy, lerpf(R[3] + .7, R[4] - .9, i / 3)); var it := {k = k, p = [at.x, at.y, at.z, PI]}; if k in ["hook", "mannequin"]: it.look = Game.s.recipe.duplicate(true)
		H.items.append(it); i += 1
	tw.den.setup(); p.visible = false; await secs(.3); var c := Vector3((R[1] + R[2]) / 2, fy + 1.0, (R[3] + R[4]) / 2); await aim_at(c, Vector3(R[2] - .3, fy + 2.1, R[4] - .3), "den1", 75); await aim_at(c, Vector3(R[1] + .3, fy + 2.1, R[4] - .3), "den2", 75); for k in 2: var o := Vector3(H.items[k].p[0], fy + .9, H.items[k].p[2]); await aim_at(o, o.move_toward(c, 1.6) + Vector3.UP * .4, "den_%d" % k, 60)
	p.visible = true; p.cam_free = false
	tw.pass_time(12.6); await secs(1.0); print("night at ", Town.clock(tw.hour()))
	for id: String in ["finch", "nadine", "reyes", "gus", "yolanda", "ellery"]:
		var L := tw.place_of(id); if L.is_empty(): print(id, " nowhere"); continue
		p.place(m(L[0][0]) + Vector3(0, .1, 0), 0); await secs(.2); tw._people(true); await secs(1.6); var n: Variant = tw.here.get(id)
		if not is_instance_valid(n): print(id, " not here"); continue
		print(id, " ", L[0], " seat ", n.seat.size(), " rot ", n.model.rotation); p.visible = false; p.place(p.global_position + Vector3(0, 0, 0), 0); await aim_at(n.global_position + Vector3(0, .3, 0), inside(n), "bed_" + id, 70); p.cam_free = false; p.visible = true
	Game.s.hour = 18.9; tw.pass_time(.45); await secs(.6); for id: String in ["finch", "ray", "nadine", "gus", "reyes", "bea"]:
		var L := tw.place_of(id); if L.is_empty(): continue
		p.place(m(L[0][0]) + Vector3(0, .1, 0), 0); await secs(.2); tw._people(true); await secs(2.0); var n: Variant = tw.here.get(id)
		if not is_instance_valid(n): continue
		print(id, " ", L[0], " seat ", n.seat.size()); p.visible = false; await aim_at(n.global_position + Vector3(0, .8, 0), inside(n), "eve_" + id, 70); p.cam_free = false; p.visible = true
	ui.hud.visible = true
	for q: String in ["orchard_n", "orchard_w", "k_lot", "h_dinner1", "e_dinner1", "street_phone", "e_yard"]:
		if not main.level.marks.has(q): continue
		p.place(m(q) + Vector3(0, .1, 0), 0); await secs(.6); var worst := 0; var tr := 0; RenderingServer.render_loop_enabled = true
		for a in 8: p.yaw = a * PI / 4; await secs(.12); await RenderingServer.frame_post_draw; worst = maxi(worst, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))); tr = maxi(tr, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)))
		var t0 := Time.get_ticks_usec(); for a in 60: await get_tree().physics_frame
		print("cost %-13s draws %4d  triangles %6d  people %2d  cpu %.1f ms/tick" % [q, worst, tr, tw.here.size(), Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000 + Performance.get_monitor(Performance.TIME_PROCESS) * 1000 * 0]); t0 = 0
	var big := 0.0; var tot := 0; main.level.drift("night")
	for a in 600:
		var t0 := Time.get_ticks_usec(); await get_tree().process_frame; var dt := (Time.get_ticks_usec() - t0) / 1000.0; big = maxf(big, dt); tot += 1
	print("relight: longest frame %.0f ms (software renderer)" % big); finish()
