extends Harness
## Every garment part on every kind of garment: it must change the mesh, survive the save file, and never leave a hole in the numbers.
func one(slot: String, p: Dictionary) -> Dictionary:
	var r := Recipe.blank(); r.slots = {top = {id = "tee"}, bottom = {id = "trousers"}, hair = {id = "locs"}}; if slot == "outer": r.slots.erase("bottom")
	r.slots[slot] = p; return Recipe.sanitize(r)
func good(r: Dictionary) -> bool:
	var b := BodyBuilder.new(r); b.build(); for v: Vector3 in b.V: if not v.is_finite() or v.length() > 6: return false
	return true
func _ready() -> void:
	await boot(); var n := 0; var same := []; var bad := []; var lost := []; var most := 0
	for g: Array in [["top", "henley"], ["top", "shirt"], ["outer", "trench"], ["outer", "blazer"], ["bottom", "slim"], ["bottom", "jeans"], ["hair", "locs"], ["hood", "hood_plain"]]:
		if not (g[0] in args[1].split(",") or g[1] in args[1].split(",")): continue
		var s: String = g[0]; var h0 := Bench.mark(one(s, {id = g[1]}))
		for k: String in Mix.keys_for(s, g[1]):
			var hits := 0; for v: String in Mix.choices(k):
				var r := one(s, {id = g[1], mix = {k: v}}); n += 1; if r.slots[s].get("mix", {}).get(k, "") != v: lost.append(k + "/" + v)
				if not good(r): bad.append("%s %s %s" % [g[1], k, v])
				if Bench.mark(r) != h0: hits += 1
			if hits < Mix.choices(k).size() - 2: same.append("%s %s only %d of %d" % [g[1], k, hits, Mix.choices(k).size()])
		for a: String in Mix.adds(s, g[1]):
			var r := one(s, {id = g[1], add = [a]}); n += 1; if not good(r): bad.append("%s +%s" % [g[1], a])
			if Bench.mark(r) == h0: same.append("%s +%s" % [g[1], a])
		await get_tree().process_frame
	ok(lost.is_empty(), "%d parts tried, all kept by the file %s" % [n, lost]); ok(bad.is_empty(), "no broken shapes %s" % [bad]); ok(same.is_empty(), "each one changes the garment %s" % [same])
	if args[1] != "wild": finish(); return
	# wild ones: everything at once, on the widest and the smallest
	var g2 := RandomNumberGenerator.new(); g2.seed = 5; for i in 40:
		var r := Recipe.blank(); for k: String in Recipe.BODY: r.body[k] = 1.0 if i % 3 == 0 else (-1.0 if i % 3 == 1 else g2.randf_range(-1, 1))
		for s: String in ["top", "outer", "bottom"]:
			var O := Recipe.options(s).filter(func(x: String) -> bool: return x != "" and Mix.can(s, x)); var id: String = O[g2.randi() % O.size()]; var m := {}
			for k: String in Mix.keys_for(s, id): if g2.randf() < .7: var C := Mix.choices(k).keys(); m[k] = C[g2.randi() % C.size()]
			var A := Mix.adds(s, id).keys(); r.slots[s] = {id = id, mix = m, add = [A[g2.randi() % A.size()], A[g2.randi() % A.size()]] if A.size() else []}
		r = Recipe.sanitize(r); if not good(r): bad.append(str(i))
		var b := BodyBuilder.new(r); b.build(); most = maxi(most, b.V.size() / 3)
	ok(bad.is_empty(), "forty wild outfits hold together, the heaviest %d triangles" % most); finish()
