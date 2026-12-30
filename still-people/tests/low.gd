extends "res://tests/doors.gd"
## Lying flat, hanging off a porch roof, in at an upstairs window, under the bed and in the wardrobe. low.tscn <dir>
func bot(o: Dictionary, t: float) -> void:
	p.bot = o; await get_tree().physics_frame; await get_tree().physics_frame
	for k: String in o: if o[k] is int and o[k] == 2: o[k] = 1
	await secs(t); p.bot = {stick = Vector2.ZERO}
func _ready() -> void:
	await start(11.0); Game.s.recipe = Recipe.presets()["Second Shift"]; p.place(Vector3(-20, .1, 0), 0); await secs(.4); p.pitch = -.3
	await bot({crouch = 2, stick = Vector2.ZERO}, .6); ok(p.moves.prone and p.shape.height < .55, "crouch held lies down"); await shot("prone"); var a := p.global_position; await bot({stick = Vector2(0, -1)}, 1.0); ok(a.distance_to(p.global_position) > .5, "crawls %.2f m a second" % a.distance_to(p.global_position)); await shot("crawl")
	await bot({jump = 2, stick = Vector2.ZERO}, .3); ok(not p.moves.prone, "and up again"); p._crouch(false); await bot({crouch = 2, stick = Vector2.ZERO}, .02); await bot({crouch = 2, stick = Vector2.ZERO}, .2); ok(p.moves.prone, "two taps do it too"); p.moves.stand(); await secs(.3)
	var tried := 0; var got := ""; for h: String in step.A: # porch roofs
		if got != "" or step.A[h].sub != "": continue
		for W: Array in step.A[h].win:
			var o: Vector3 = main.level.mark(W[0]); var i: Vector3 = main.level.mark(W[1]); if o.y < 2.0: continue
			var out := (o - i).normalized(); out.y = 0; out = out.normalized()
			tried += 1; for r: float in [1.2, 1.6, 2.0, 2.4, 2.8, 3.2]:
				var q := o + out * r; q.y = step._floor(Vector3(q.x, 1.2, q.z), 0) + .05; if not p._fits(q, 1.6): continue
				p.place(q, atan2(out.x, out.z)); await get_tree().physics_frame; await get_tree().physics_frame; p.stam = 100; if p.moves.grab(): got = h; await secs(.3); await shot("hang"); break
			if got != "":
				ok(p.state == "hang", "%s: hanging at %.2f, feet %.2f" % [h, p.moves.hang.top, p.global_position.y]); a = p.global_position; await bot({stick = Vector2(1, 0)}, .8); ok(p.state == "hang" and a.distance_to(p.global_position) > .3, "hand over hand %.2f m" % a.distance_to(p.global_position)); await bot({stick = Vector2(0, -1)}, 1.2); ok(p.global_position.y > 2.0 and p.state == "move", "up on the roof at %.2f (%s)" % [p.global_position.y, p.state]); await shot("roof")
				p.yaw = atan2(out.x, out.z); var f := 0; while f < 200 and not ui.hud.prompt.contains("window"): var v := o - p.global_position; v.y = 0; p.yaw = atan2(-v.x, -v.z); p.bot = {stick = Vector2(0, -1)}; await get_tree().physics_frame; f += 1
				p.bot = {stick = Vector2.ZERO}; ok(ui.hud.prompt.contains("Climb in"), "the upstairs window offers itself: '%s'" % ui.hud.prompt); await shot("upwin"); await tap(); await secs(1.0); ok(step.at(p.global_position) == h and p.global_position.y > 2.0, "inside upstairs: " + p.zone); await shot("upin"); break
	ok(got != "", "a porch roof within reach (%d windows tried)" % tried)
	var L: Level = main.level; var bed: Array = L.beds.filter(func(q: Array) -> bool: return q[2] == "s1_bed")[0]; step.home("s1").shown = step.today(); p.place(L.mark("s1_dress"), 0)
	for g in 16: var q: Vector3 = bed[0] + Vector3(sin(g * PI / 8), 0, cos(g * PI / 8)) * 1.35; if p._fits(q + Vector3.UP * .05, 1.6) and L.zone_at(q) == "s1_bed": p.place(q, atan2(q.x - bed[0].x, q.z - bed[0].z)); await secs(.5); if ui.hud.prompt.contains("bed"): break
	ok(ui.hud.prompt == "Get under the bed", "'%s'" % ui.hud.prompt); await shot("bed"); await tap(); await secs(.5); ok(p.state == "hide" and not p.model.visible, "under the bed"); await shot("under"); var n: NPC = st.who("t1", "coat", p.global_position + Vector3(1.0, 0, 0), 0, "coat"); await secs(.2); n.look_at(p.global_position); ok(not n._sight(p, 12, 360), "a coat an arm away cannot see you"); await tap(); await secs(.3); ok(p.state == "move" and p.model.visible, "out again"); n.queue_free()
	print("wardrobes ", L.robes.size(), " beds ", L.beds.size()); var R: Array = L.robes[0]; for g in 16: var q: Vector3 = R[0] + Vector3(sin(g * PI / 8), 0, cos(g * PI / 8)) * 1.1; if p._fits(q + Vector3.UP * .05, 1.6) and L.zone_at(q) == R[2]: p.place(q, atan2(q.x - R[0].x, q.z - R[0].z)); await secs(.5); if ui.hud.prompt.contains("ward"): break
	ok(ui.hud.prompt == "Get in the wardrobe", "'%s' %s" % [ui.hud.prompt, R[2]]); await tap(); await secs(.5); await shot("robe"); await tap(); await secs(.3); ok(p.state == "move", "and out")
	finish()
