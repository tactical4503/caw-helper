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
