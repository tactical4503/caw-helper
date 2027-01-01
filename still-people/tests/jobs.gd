extends "res://tests/prison.gd"
## The work that is not a contract. jobs.tscn <dir> extra struck|evicted|went|held|taken   air asked|cut|fought|covered|swapped|left   file taken|blank|one   down mine|theirs|argued|closed   page
var J: Jobs; var j: Job
func use_(at: Vector3, want: String, r := 1.0) -> bool: # stand near it, face it, press the key
	for g in 10:
		var q := at + Vector3(sin(g * PI / 5), 0, cos(g * PI / 5)) * r; var y := NAN; var h := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, at.y + .5, q.z), Vector3(q.x, at.y - 2.2, q.z), 1)); if not h.is_empty(): y = h.position.y
		if is_nan(y): continue
		q.y = y + .04; if not p._fits(q, 1.6) or main.level.zone_at(q + Vector3.UP * .3) != main.level.zone_at(at): continue
		p.place(q, 0); p.zone = main.level.zone_at(q + Vector3.UP * .3); await look_at_(at); await secs(.12); if ui.hud.prompt.begins_with(want): await tap(); await secs(.2); await idle(); return true
	ok(false, "cannot reach '%s' at %s, prompt '%s'" % [want, at, ui.hud.prompt]); return false
func usable(want: String) -> Usable:
	for u: Usable in get_tree().get_nodes_in_group("usable"): if u.is_inside_tree() and u.label().begins_with(want) and (not u.cond.is_valid() or u.cond.call()): return u
	return null
func do_(want: String) -> bool:
	var u := usable(want); if u == null: ok(false, "nothing offers '%s'" % want); return false
	return await use_(u.global_position, want)
func settle_(n := 1.2) -> void:
	await secs(n); await idle(); while J.moving: await secs(.1)
	await secs(.6)
func _ready() -> void:
	await start(11.0); J = st.town.jobs; j = J.of(args[1]); Game.setf("j_done"); Game.s.ending = "fight"; await secs(.3); if args[1] == "page": await page(); finish(); return
	print("plan before: ", j.ways().map(func(w: Array) -> String: return "%s %s" % [w[0], w[2]])); await call(args[1] + "_", args[2])
	ok(j.done() and j.how() == args[2], "ended '%s' (%s)" % [j.how(), args[2]]); Game.save(); await main.load_game(1); hook(); J = st.town.jobs; j = J.of(args[1]); ok(j.done() and j.how() == args[2], "and still so after loading"); ui.folder("contract"); await secs(.3); await shot("after"); finish()
func page() -> void:
	ui.folder("contract"); await secs(.4); await shot("folder"); ok(btn("One Too Many") != null, "the folder lists other work"); await press("One Too Many"); await secs(.3); await shot("plan0"); ok(ui.where == "folder" and ui.last_i.get("case", "") == "extra", "a page for it"); ui.close(); J.of("extra").begin(); J.of("extra").learn_("post"); J.of("extra").learn_("bank"); await secs(.2); await shot("hud"); ok(st.obj().contains("5 Alder"), st.obj()); ui.folder("map"); await secs(.4); await shot("map"); J.plan("extra"); await secs(.4); await shot("plan1"); var o: OptionButton = ui.screen.find_children("*", "OptionButton", true, false)[0]; for i in o.item_count: if o.get_item_text(i).begins_with("Wait for nine at night"): o.select(i); o.item_selected.emit(i)
	ok(o.selected > 0, "a later hour can be chosen: " + o.text); await press("Continue investigation"); await secs(2.5); ok(absf(Game.s.hour - 21.0) < .2 and ui.where == "", "waited till %.1f" % Game.s.hour); J.plan("extra"); await secs(.3); await press("Powers"); await secs(.3); ok(ui.where == "folder" and ui.tab == "powers", "and to the abilities"); ui.close(); J.plan("extra"); await secs(.2); await press("Track later"); ok(J.now() == null, "put aside"); for k: String in ["air", "file", "down"]: J.plan(k); await secs(.3); await shot("plan_" + k)
func talk_to(id: String, line: String) -> void:
	var r: Dictionary = st.town.crowd.R[id]; for x: Array in J.asks(id): if x[0].begins_with(line): await (x[1] as Callable).call(); await idle(); return
	ok(false, "%s has nothing about '%s'" % [id, line])
func extra_(e: String) -> void:
	ui.picks = [0]; for x: Array in J.calls(): if x[0].begins_with("Have you"): await (x[1] as Callable).call()
	await idle(); ok(j.on(), "begun by telephone"); match e:
		"struck":
			ui.picks = [0]; await j._argue(); ok(not j.done(), "an opinion is not enough"); await talk_to("harold", "Who lives"); await talk_to("samuel", "The Tull"); await do_("Read the recital"); ok(j.knows("music"), "the programme"); await shot("programme"); ui.picks = [0]; await j._argue(); await idle(); ok(Game.flag("read_back"), "read back")
		"evicted": ui.picks = [0]; await talk_to("irma", "The Office"); ok(not st.town.crowd.R.irma.n and (Game.s.town.absent as Array).has("irma"), "she is gone"); await secs(1); ok(step.in_("s2").is_empty(), "nobody at home")
		"went": Game.s.hour = 22.0; await secs(.6); ui.picks = [0]; await do_("Listen to whoever"); await shot("boy")
		"held", "taken":
			ui.picks = [2]; await j._argue(); await idle(); ok((j as JobExtra).refused(), "refused"); p.place(main.level.mark("s2_lawn") + Vector3.UP * .1, 0); Game.s.hour = 21.95; await secs(.5); st.town.pass_time(.1); await secs(1.5); var F: Array = (j as JobExtra).got; ok(F.size() == 2, "two of them come")
			if e == "held": Game.save(); await main.load_game(1); hook(); J = st.town.jobs; j = J.of("extra"); await secs(1.5); F = (j as JobExtra).got; ok(F.size() == 2, "and still come after a load")
			await secs(1.0); await shot("rent"); if e == "held": for n: NPC in F: n.hurt_all() if n.has_method("hurt_all") else n.receive({dmg = 500.0, post = 0.0, kind = "melee", from = p})
			if e == "taken": p.hp = 900; p.max_hp = 900; p.place(main.level.mark("alder_e"), 0); (j as JobExtra).rent = 39.8; for n: NPC in F: n.place_(main.level.mark("s2_step")) if n.has_method("place_") else n.set_global_position(main.level.mark("s2_step") + Vector3.UP * .1)
			await secs(1.6)
	await settle_()
func air_(e: String) -> void:
	await do_("Sit and watch"); ok(j.on(), "begun by watching"); ok((Game.s.town.absent as Array).has("tasha"), "she is not at home"); await do_("Go through"); await settle_(); ok(p.zone == "stu_wait", "in " + p.zone); var a := j as JobAir; ok(a.men.size() == 2 and is_instance_valid(a.girl), "two floor managers and a guest")
	for n: NPC in a.men: n.set_physics_process(false)
	await shot("green"); p.place(main.level.mark("stu_w2") + Vector3.UP * .05, PI); p.zone = "stu_set"; await secs(.6); await shot("studio"); match e:
		"asked": await do_("Play the tape"); ok(j.knows("rule"), "the tape"); ui.picks = [0, 2]; await do_("Sit down")
		"swapped": ui.picks = [0, 0, 0]; await do_("Sit down")
		"cut": await do_("Pull the studio"); await secs(.4); p.place(main.level.mark("stu_w4") + Vector3.UP * .05, 0); await secs(.4); await shot("dark")
		"covered": st.town.like("channel", 5); await do_("Patch in")
		"fought": for n: NPC in a.men: n.set_physics_process(true); n.receive({dmg = 500.0, post = 0.0, kind = "melee", from = p})
		"left": ui.picks = [1, 0]; await a.talk_(a.girl); await settle_(); return
	await secs(.8); ok(a.free_(), "she can stop: " + str(j.q().get("free", ""))); p.place(a.girl.global_position + Vector3(1.4, .05, 0), 0); await secs(1.0); await walk(main.level.mark("stu_w1"), .6); var D: Door = main.level.doors.stu_set; if not D.is_open(): D.use(p.global_position); await secs(.6)
	ok(await walk(main.level.mark("stu_in"), .7), "walked back to the green room: " + p.zone); await secs(2.5); print("tasha %.1f m behind" % a.girl.global_position.distance_to(p.global_position)); await do_("Back to the lobby"); await settle_(1.5)
	ok(not (Game.s.town.absent as Array).has("tasha"), "and she is back in town")
func file_(e: String) -> void:
	await do_("Look yourself up"); ok(j.knows("office"), "the card"); await do_("Lift the hatch"); await settle_(); ok(p.zone == "pen_sump", "back down: " + p.zone); await shot("hatch"); await do_("Look for your photograph"); await do_("Read the register"); ok((j.q().know as Array).size() == 3, "three things"); ok(not (j as JobFile).ready_(), "not enough yet")
	p.place(main.level.mark("tv_stand") + Vector3.UP * .05, 0); await secs(.3); await do_("Ask for the tape"); ok((j as JobFile).ready_(), "four"); ui.picks = [["taken", "blank", "one"].find(e)]; ui.auto = false; var u := usable("Stand under"); p.place(u.global_position + Vector3(.2, .05, .2), 0); await secs(.3); u.use(); var k := 0
	while not ui.talk.opts.get_child_count() and k < 1500: await get_tree().physics_frame; k += 1; if ui.waiting: if k > 40 and k < 400 and k % 60 == 0: await shot("twin%d" % (k / 60)); ui.talk.finish(); ui._next.emit()
	await shot("choice"); ui.auto = true; ui._picked.emit(ui.picks.pop_front()); await secs(1.5); await idle(); if e == "one":
		var n: NPC = (j as JobFile).twin; ok(n.hostile, "it comes at you"); await shot("fight"); n.receive({dmg = 900.0, post = 0.0, kind = "melee", from = p}); await secs(1.0)
	await settle_()
func down_(e: String) -> void:
	var d := j as JobDown; await talk_to("meilin", "What's this"); ok(j.on() and j.knows("back") and j.knows("hands"), "Mei-Lin knows two of three"); Game.s.hour = 2.2; ui.picks = [0]; for x: Array in J.calls(): if x[0].begins_with("Who is this"): await (x[1] as Callable).call()
	await idle(); ok(j.knows("time"), "the telephone knows the third"); await do_("Lift the hatch"); await settle_(); await do_("Climb out"); await settle_(); await do_("Lift the hatch"); await settle_(); ok(d.up_ok(), "climbed it once"); p.place(main.level.mark("pen_ledge") + Vector3.UP * .05, 0); p.zone = "pen_sump"; await secs(.3); await flat(); await secs(3.5); ok(p.zone == "pen_sump", "not with a ruler in your hand"); p.set_weapon("hands"); await secs(4.5); await settle_(); ok(p.zone == "low_wait", "down: " + p.zone); await shot("wait")
	for n: NPC in d.men: n.set_physics_process(false)
	await do_("Read the rules"); ok(main.level.doors.low_draw.locked, "doors shut"); p.hp -= 20; await secs(.6); ok(p.hp == p.max_hp and d.tray().size() == 1, "a blow costs a thing: %s" % [d.tray()])
	for i in 3: ui.picks = [0]; await do_("Hand something"); await secs(.2); ok(d.handed().size() == i + 1, "handed in %s" % [d.handed()[-1]]); ok(not main.level.doors["low_" + JobDown.HALL[i]].locked, "a door is served")
	await shot("served"); if e != "mine":
		for w: String in ["Open the drawer marked GOOD", "Lift the blanket", "Read the open"]: await do_(w); await shot(w.get_slice(" ", 2))
	else: await do_("Open the drawer marked GOOD"); await do_("Open the drawer marked TEETH")
	ok(not main.level.doors.low_desk.locked, "the Attendant will see you"); p.place(main.level.mark("low_desk") + Vector3.UP * .05, 0); p.zone = "low_desk"; await secs(.5); await look_at_(d.att.global_position); await secs(.3); await shot("attendant"); ui.picks = [{mine = 0, closed = 1, theirs = 2, argued = 3}[e]]; await d.desk(d.att); await secs(.5); if e == "closed": ok(d.att.hostile, "it comes round the counter"); await secs(1.0); await shot("fight"); d.att.receive({dmg = 900.0, post = 0.0, kind = "melee", from = p}); await secs(3.0)
	await settle_(2.0); ok(p.zone == "pen_sump", "back up: " + p.zone); ok(Game.has("ruler") == (e != "theirs"), "ruler %s, abilities %s" % [Game.has("ruler"), Book.slots()]); if e in ["theirs", "argued"]: ok(Game.flag("up_finch") and st.town.done("pickup") == "done", "the town has its things")
