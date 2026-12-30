extends Node3D
## Contact sheets of the catalogue, and the honest count. cat.tscn <dir> <what> [columns] [front|back|both|black]
## what: mats | pats | eyes | pupils | mouths | paint | a slot name, or several joined by commas
const SKIN := ["#c98f68", "#643824", "#f0cdb0", "#875036"]
func rec(slot: String, id: String, i: int) -> Dictionary:
	var r := Recipe.blank(); r.skin = SKIN[i % 4]; r.slots = {top = {id = "tee", c1 = "#77706c"}, bottom = {id = "trousers", c1 = "#2a2830"}, hair = {id = "buzz"}, shoe_l = {id = "sneaker", c1 = "#4b3326"}, shoe_r = {id = "sneaker", c1 = "#4b3326"}}
	var H := ["#8a1f2b", "#e8a838", "#2f7f8a", "#a598b9", "#6f8f4a", "#c8452c", "#36506e", "#d8c890"]; var p := {id = id, c1 = H[i % 8], c2 = H[(i + 3) % 8]}
	if slot in ["hair", "beard", "stache"]: p.c1 = ["#2a1c18", "#6a3a20", "#1c1a20", "#c8a060", "#8a2a20"][i % 5]; r.hair_c = p.c1
	if slot == "outer" or slot == "cape": r.slots.top.c1 = "#d8ccb0"
	if slot == "bottom": r.slots.top.id = "bodysuit"
	if slot == "top" and Cuts.of("top", id).get("hem", 0.0) > 1.2: r.slots.bottom = {id = "hotpants", c1 = "#2a2830"}
	if slot.begins_with("shoe"): r.slots.bottom = {id = "hotpants", c1 = "#2a2830"}
	if slot.begins_with("glove"): r.slots.erase("bottom"); r.slots.erase("top"); p.c2 = "#efe8cf"
	r.slots[slot] = p; if slot.ends_with("_l"): r.slots[slot.left(-2) + "_r"] = p
	return Recipe.sanitize(r)
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var what: String = a[1]; var cols := int(a[2]) if a.size() > 2 else 10; var side: String = a[3] if a.size() > 3 else "front"
	LightField.default_amb = Color(.34, .32, .36); LightField.add(Vector3(-2, 3, 4), "#ffe0c0", 14, .62, ["out"]); LightField.add(Vector3(3, 2, 3), "#8090d0", 12, .3, ["out"])
	RenderingServer.global_shader_parameter_set("sp_jitter", 0.0); var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color("#5a5468") if side != "black" else Color("#b8b0a8"); add_child(we); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; add_child(c); c.current = true
	for w: String in what.split(","):
		var L := []; var zoom := "body"
		match w:
			"mats": for m: String in Stuff.ids(): L.append([m, rec("top", "sweater", L.size()).merged({}, true)]); L[-1][1].slots.top = {id = "sweater", c1 = ["#8a1f2b", "#2f7f8a", "#c8a048", "#77706c"][L.size() % 4], c2 = "#efe8cf", mat = m}
			"pats": for m: String in Stuff.PATS: L.append([m, rec("top", "sweater", 0)]); L[-1][1].slots.top = {id = "sweater", c1 = "#36506e", c2 = "#efe8cf", mat = "cotton", pat = m}
			"eyes": zoom = "head"; for m: String in Recipe.EYES: L.append([m, rec("top", "tee", L.size())]); L[-1][1].face.eye_l = m; L[-1][1].face.eye_r = m; L[-1][1].eye_r = "#3a7a8a"
			"mouths": zoom = "head"; for m: String in Recipe.MOUTHS: L.append([m, rec("top", "tee", L.size())]); L[-1][1].face.mouth = m
			"pupils": zoom = "head"; for m: String in Eyes.PUPILS.keys() + Eyes.SURF.keys(): var q := rec("top", "tee", L.size()); q.face.eye_l = "eye_soft"; q.face.eye_r = "eye_wide"; q.eye_l = "#c8a030"; q.eye_r = "#3a9aa8"; for s: String in ["l", "r"]: q["iris_" + s] = {pupil = m if Eyes.PUPILS.has(m) else "round", surf = m if Eyes.SURF.has(m) else ""}; L.append([m, q])
			"paint": zoom = "head"; for m: String in Paint.SHAPES: L.append([m, rec("top", "tee", 2)]); L[-1][1].paint = [{id = m, c1 = ["#8a1f2b", "#efe8cf", "#1c1a20", "#2f7f8a"][L.size() % 4], x = 0.0, y = .1, scl = 1.2}]
			"mix":
				var B := {neck = ["top", "henley"], front = ["outer", "peacoat"], collar = ["outer", "bolero"], sl_l = ["top", "henley"], cuff = ["top", "henley"], sh_l = ["outer", "peacoat"], shape = ["outer", "trench"], hem = ["outer", "trench"], edge = ["top", "tunic"], leg_l = ["bottom", "slim"]}
				for k: String in B: for v: String in Mix.choices(k): var q := rec(B[k][0], B[k][1], L.size()); q.slots[B[k][0]].mix = {k: v}; L.append([Mix.P[k].n.left(9) + " " + v, Recipe.sanitize(q)])
			"add": for v: String in Mix.ADD: var q := rec("outer", "boxcoat", L.size()); q.slots.outer.mix = {hem = "hip"}; q.slots.outer.add = [v]; L.append([v, Recipe.sanitize(q)])
			"addhair": zoom = "head"; for v: String in Mix.ADDHAIR: var q := rec("hair", ["cornrows", "bigafro", "fade"][L.size() % 3], L.size()); q.slots.hair.add = [v]; L.append([v, Recipe.sanitize(q)])
			"hoods": zoom = "hood"; for v: String in Cuts.ids("hood"): var q := rec("hood", v, L.size()); q.slots.hood.mix = {worn = "down"}; L.append([v, Recipe.sanitize(q)])
			"presets": for m: String in Recipe.presets(): L.append([m, Recipe.presets()[m]])
			_:
				if w in ["hair", "hat", "glasses", "beard", "stache", "hood", "lobe_l", "m_shell"]: zoom = "head"
				elif w.begins_with("shoe"): zoom = "feet"
				if w == "hood": zoom = "hood"
				elif w in ["neck", "necklace", "pin_l", "sho_l"]: zoom = "chest"
				elif w in ["hip_l", "waist", "belt", "wrist_l", "thigh_l"]: zoom = "hip"
				elif w.begins_with("glove"): zoom = "hand"
				for m: String in Recipe.options(w): if m != "": L.append([m, rec(w, m, L.size())])
		var gx: float = {hood = .8, body = 1.25, head = .52, feet = .62, hand = .42, chest = .66, hip = .66}[zoom]; var gy: float = {hood = .95, body = 2.1, head = .62, feet = .85, hand = 1.0, chest = .66, hip = .7}[zoom]; var yc: float = {hood = 1.62, body = .98, head = 1.6, feet = .32, hand = .84, chest = 1.32, hip = .86}[zoom]; var hashes := {}; var same := []; var tr := 0
		if side == "both":
			var D := []; for q: Array in L: D.append(q); D.append([q[0], q[1], true])
			L = D
		var rows := maxi(1, int(cols * gx * 9.0 / 16.0 / gy)); var page := 0
		while page * cols * rows < L.size():
			var M := []; for i in cols * rows:
				var n := page * cols * rows + i; if n >= L.size(): break
				var m := CharacterModel.new(); add_child(m); m.set_recipe(L[n][1]); var bk: bool = side == "back" or L[n].size() > 2; m.position = Vector3((i % cols - (cols - 1) * .5) * gx, -(i / cols) * gy - yc + (rows - 1) * .5 * gy, 0.0 if zoom == "body" else (i / cols) * (.9 if zoom in ["head", "hood", "chest", "hip"] else -1.2)); m.rotation.y = PI + (PI - .5 if bk else -.4); if zoom == "hand": pass
				if zoom == "hand": m.rotation.y = PI * .5 + PI
				if zoom == "feet": m.rotation.y = PI - 1.0
				if side == "black": m.mat.set_shader_parameter("black", 1.0)
				M.append(m); if L[n].size() < 3: var h := (m.mi.mesh.surface_get_arrays(0)[0] as PackedVector3Array).to_byte_array().hex_encode().md5_text(); if hashes.has(h): same.append([L[n][0], hashes[h]])
				if L[n].size() < 3: hashes[(m.mi.mesh.surface_get_arrays(0)[0] as PackedVector3Array).to_byte_array().hex_encode().md5_text()] = L[n][0]; tr = maxi(tr, m.tris)
				var t := Label3D.new(); t.text = L[n][0]; t.pixel_size = .0011 * gx; t.font_size = 64; t.outline_size = 12; t.position = m.position + Vector3(0, yc - gy * (.48 if not zoom in ["head", "hood", "feet"] else .36), .9); add_child(t); M.append(t)
			c.position = Vector3(0, 0, 9); c.size = maxf(rows * gy, cols * gx * 9 / 16.0); RenderingServer.render_loop_enabled = false; for i in 14: await get_tree().process_frame
			RenderingServer.render_loop_enabled = true; for i in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%s%d.png" % [a[0], w, side, page]); for m: Node in M: m.free()
			page += 1
		print("%s: %d entries, %d different shapes, most triangles on one person %d%s" % [w, L.size() / (2 if side == "both" else 1), hashes.size(), tr, "" if same.is_empty() else ", same shape: %s" % [same.slice(0, 12)]])
	print("DONE"); get_tree().quit()
