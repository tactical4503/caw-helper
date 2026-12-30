extends Harness
## Opens the pages of the fitting booth and photographs them. booth <folder> simple|adv|gear
func _ready() -> void:
	await boot(); Game.slot = 3; Game.erase(3); main.ui.title(); await secs(.4); await press("New file"); await secs(.3); await press("File 3"); await secs(1.2); var c := main.ui.screen as Creator; c.r = Recipe.sanitize(Recipe.presets()["Low Star"]); c._bare(c.r); c.apply(); var k: String = args[1]
	if k == "simple":
		for p in ["clothing", "hats", "masks", "shoes", "face"]: c.go(p); await _full(c); ok(c.opts.get_child_count() > 2, p + " page has contents"); await shot(p)
	elif k == "adv":
		c._mode("advanced"); for p in ["a_skin", "a_garment", "a_files"]: c.go(p); await _full(c); ok(c.opts.get_child_count() > 2, p + " page has contents"); await shot(p)
	elif k == "class":
		c.go("kind"); await _full(c); await shot("class0"); var i := 0
		for id: String in ["plush", "mastermind", "alien"]: ok(await press(Book.cls(id).title), "picked " + id); await secs(.4); ok(c.r.persona.kind == id, "and it is on the figure's file"); await shot("class_" + id); i += 1
	elif k == "parts":
		c._mode("advanced"); c.sub.ga = "outer"; c.setp("outer", "id", "trench"); c.go("a_garment"); await _full(c); ok(await press("Collar"), "a tab for collars"); await _full(c); await shot("collars")
		Bench.swap(c, "outer", "collar", "ruff"); Bench.swap(c, "outer", "sl_l", "balloon"); ok(c.r.slots.outer.mix == {collar = "ruff", sl_l = "balloon", sl_r = "balloon"}, "both sleeves together"); c.mirror = false; Bench.swap(c, "outer", "sl_r", "none"); Bench.swap(c, "outer", "front", "open"); Bench.sew(c, "outer", "key"); c.refresh(); await _full(c); await shot("mixed"); ok(Recipe.sanitize(c.r).slots.outer.mix == c.r.slots.outer.mix, "the file keeps it")
		for i in 3: c.undo()
		ok(c.r.slots.outer.mix.sl_r == "balloon" and not c.r.slots.outer.has("add"), "undone one at a time"); c.mirror = true
		c.finder.text = "ruff"; c._find("ruff"); await secs(.3); await shot("find"); ok(c.opts.get_child_count() > 5, "ruffs found"); var bad := []; for q: Array in Finder.all(): if not (Creator.SIMPLE.has(q[2].cat) or Creator.ADV.has(q[2].cat)): bad.append(q)
		ok(bad.is_empty() and Finder.all().size() > 900, "%d things in the index" % Finder.all().size()); var g := RandomNumberGenerator.new(); g.seed = 3; for i in 25: var q: Array = Finder.all()[g.randi() % Finder.all().size()]; Finder.visit(c, q); await secs(.05); if c.cat != q[2].cat or c.opts.get_child_count() == 0: bad.append(q)
		ok(bad.is_empty(), "every find goes somewhere %s" % [bad]); c.go("past"); await secs(.2); ok(await press("Tenant in arrears"), "a background"); await secs(.2); ok(c.r.persona.bg == "tenant", "chosen"); await shot("past")
		if args.size() > 2: finish(); return
		c.become(Recipe.presets()["Relief"]); ok(c.r.persona.bg == "tenant" and c.r.persona.kind == "human", "somebody else's clothes, still you"); c._mode("simple"); c.go("body"); c.stage.set_light("Night"); c.stage.set_far(FitStage.FAR["Across the street"]); await secs(1.2); await shot("far"); c.stage.set_far(1.0); c.stage.set_light("Booth"); for i in 2: c.shuffle(""); await secs(.15); await shot("shuffle%d" % i)
	else:
		c.go("accessories")
		for g: String in Wear.GROUPS:
			c.sub["acg"] = g; c.refresh(); await secs(.8); if g == "Fingers": c.setp("ring_l1", "id", "stone"); c.setp("ring_l3", "id", "signet"); c.refresh(); await secs(.8)
			await _full(c); await shot(g.replace(" ", "_"))
		c.setp("glasses", "id", "eye_round"); c._keep_piece("glasses", "glasses"); ok(Game.s.pieces.size() == 1, "a piece can be kept"); c._keep_mask() if Recipe.has_mask(c.r) else null
		c._rings("ring_l1", ["ring_l2", "ring_r1"]); ok(c.r.slots.ring_r1.id == "stone" and c.r.slots.ring_l2.id == "stone", "rings copy across fingers and hands"); c.undo(); ok(c.r.slots.get("ring_r1", {}).get("id", "") != "stone", "and undo")
	finish()
func _full(c: Creator) -> void: # wait until every thumbnail has been photographed
	await secs(.3); RenderingServer.render_loop_enabled = true; while c.thumbs.q.size() + c.thumbs.wait > 0: await frames(1)
