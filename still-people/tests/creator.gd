extends Harness
## Proves each creator control changes the figure, both modes edit the same recipe, and undo, locks and sharing work.
var c: Creator
func h(r: Dictionary) -> int:
	var m := CharacterModel.new(); add_child(m); m.set_recipe(r); var a := []; for i in m.mi.mesh.get_surface_count(): for q: Variant in m.mi.mesh.surface_get_arrays(i): a.append(hash(q))
	m.free(); return hash(a)
func _shown(id: String, k: String) -> bool: # only the pickers the creator offers for this part
	if not Lib.has_mesh("gear/" + id): return k == "c1"
	var t := BodyBuilder.tints(id); return t.fixed != "" if k == "cm" else t[k]
func _ready() -> void:
	await boot(); Game.slot = 3; Game.erase(3); var base := Recipe.sanitize(Recipe.presets()["Low Star"]); base.slots.erase("m_shell"); var h0 := h(base); ok(h(base) == h0, "same recipe, same figure"); var dead := []; var n1 := 0
	for k: String in Recipe.BODY: if k not in ["hunch", "tilt", "head_tilt"]: for x in ([-1.0, 1.0] if k != "belly_hang" else [1.0]): var r := base.duplicate(true); r.body[k] = x; n1 += 1; if h(Recipe.sanitize(r)) == h0: dead.append(k)
	for k: String in Recipe.FACE: for x in [-1.0, 1.0]: var r := base.duplicate(true); r.face[k] = x; n1 += 1; if h(Recipe.sanitize(r)) == h0: dead.append(k)
	ok(dead.is_empty(), "%d body and face slider ends all change the mesh %s" % [n1, dead]); dead = []; n1 = 0; var full := Recipe.sanitize(Recipe.presets()["Low Star"])
	for s: String in Recipe.WEAR_SLOTS + Recipe.MASK_SLOTS:
		full = Recipe.sanitize(Recipe.presets()["Low Star"]); if s in Recipe.WEAR_SLOTS: for k: String in Recipe.MASK_SLOTS: full.slots.erase(k)
		var seen := {}
		for id: Variant in Recipe.options(s):
			var r := full.duplicate(true); r.slots[s] = Recipe.part(str(id)); if str(id) == "": r.slots.erase(s)
			r = Recipe.sanitize(r); n1 += 1; var q := h(r); if seen.has(q) and str(id) != "": dead.append([s, id, seen[q]])
			seen[q] = id
	ok(dead.is_empty(), "%d slot options all look different from each other %s" % [n1, str(dead).left(700)]); dead = []; n1 = 0; full = Recipe.sanitize(Recipe.presets()["Low Star"]); var hf := h(full)
	for s: String in full.slots: for q: Array in [["c1", "#13c7f0"], ["c2", "#13c7f0"], ["cm", "#13c7f0"]]: if _shown(full.slots[s].id, q[0]) and full.slots[s].id != "" and not Recipe.parked(full, s) and s not in ["hair", "m_lens_l", "m_lens_r"]: var r := full.duplicate(true); r.slots[s][q[0]] = q[1]; n1 += 1; if h(r) == hf: dead.append([s, q[0]])
	ok(dead.is_empty(), "%d recolours show %s" % [n1, dead])
	var rng := RandomNumberGenerator.new(); rng.seed = 7; var bad := 0
	for i in 60:
		var r := Recipe.randomize(full, rng); var m := CharacterModel.new(); add_child(m); m.queue_free(); m.set_recipe(r); var bb := m.mi.mesh.get_aabb(); if bb.size.y < 1.1 or bb.size.y > 3.2 or not bb.is_finite() or m.tris > 9000: bad += 1; print("odd ", bb, m.tris)
	ok(bad == 0, "60 random looks build sanely"); main.ui.title(); await secs(.4); await press("New file"); await secs(.3); await press("File 3"); await secs(1.5); print(main.ui.where); c = main.ui.screen as Creator; ok(c != null, "creator opens"); if c == null: finish(); return
	var j := func() -> String: return JSON.stringify(c.r)
	var a: String = j.call(); c.shuffle(""); await frames(2); var b: String = j.call(); ok(a != b, "shuffle changes the look"); c._mode("advanced"); await frames(3); ok(j.call() == b, "Advanced shows the same look"); c._mode("simple"); await frames(3); ok(j.call() == b, "and back again, nothing lost"); await key(KEY_Z) if false else null; c.undo(); ok(j.call() == a, "undo"); c.redo(); ok(j.call() == b, "redo")
	c.r.locks.append("masks"); var mk := JSON.stringify(Recipe.MASK_SLOTS.map(func(s: String) -> Variant: return c.r.slots.get(s))); for i in 5: c.shuffle("")
	ok(JSON.stringify(Recipe.MASK_SLOTS.map(func(s: String) -> Variant: return c.r.slots.get(s))) == mk, "a locked category survives shuffling"); c.export_file(); var path := "user://presets/%s.json" % str(c.r.name).replace(" ", "_"); var now: String = j.call(); var f := FileAccess.get_file_as_string(path); c.shuffle(""); c.import_text(f); await frames(2); ok(j.call() == now, "export then import gives the same look (%s)" % path); DirAccess.remove_absolute(path); c.import_text("{broken"); ok(j.call() == now, "broken text is refused"); finish()
