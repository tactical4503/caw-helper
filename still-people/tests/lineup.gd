extends Harness
## Contact sheets for looking at: hands, jewellery, eyewear, clothes. Usage: lineup <folder> hands|tops|outer|bottoms|shoes|face|arms|waist|back|masks|hats
var cam := Camera3D.new(); var vp := SubViewport.new()
func add_(r: Dictionary, x: float, turn := .35, y := 0.0) -> CharacterModel:
	var m := CharacterModel.new(); m.external_light = true; vp.add_child(m); m.set_recipe(Recipe.sanitize(r)); m.position = Vector3(x, y, 0); m.rotation.y = turn; m.apply_light([Vector3(-2, 3, -5), Vector3(3, 2, -4), Vector3.ZERO, Vector3.ZERO], [Vector3.ONE * 1.15, Vector3.ONE * .5, Vector3.ZERO, Vector3.ZERO], Vector3.ONE * .3); return m
func base() -> Dictionary: var r := Recipe.blank(); r.slots = {hair = Recipe.part("short"), top = Recipe.part("tee", "#d8c890"), bottom = Recipe.part("trousers", "#36506e")}; Recipe.both(r.slots, "shoe", Recipe.part("sneaker", "#efe8cf", "#8a1f2b")); return r
func _ready() -> void:
	args = OS.get_cmdline_user_args(); dir = args[0]; await get_tree().process_frame; RenderingServer.render_loop_enabled = false; vp.own_world_3d = true; vp.size = Vector2i(1600, 800); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp); vp.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; var k: String = args[1]; var L := []; var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("#4a4454"); vp.add_child(e)
	var slot: String = {tops = "top", outer = "outer", bottoms = "bottom", shoes = "shoe_l", back = "back", hats = "hat"}.get(k, ""); var y := .95; var size := 2.2; var step := .95; var turn := .35
	if k == "hands":
		var P: Array = CharacterModel.HANDS.keys(); y = .84; size = .3; step = .9; turn = 0
		for i in P.size():
			var r := base(); r.nails = "#a02030"
			for j in 5: r.slots["ring_r%d" % (j + 1)] = Recipe.part(["band", "signet", "stone", "coil", "knuckle"][j])
			var m := add_(r, 0, 0); m.hand_r = P[i]; L.append([m, i])
	elif slot != "":
		for id: String in Recipe.options(slot):
			if id == "": continue
			var r := base(); r.slots[slot] = Recipe.part(id)
			if slot == "shoe_l": r.slots.shoe_r = Recipe.part(id)
			L.append([r, L.size()])
	else:
		var G: Array = {face = ["glasses", "stache", "beard", "lobe_r"], arms = ["neck", "necklace", "pin_r", "sho_r", "arm_r", "wrist_r"], waist = ["belt", "waist", "thigh_r", "ankle_r"], masks = ["m_shell"], marks = ["decal", "decal_r"], skins = []}[k]
		for s: String in G:
			for id: String in Recipe.options(s):
				if id == "": continue
				var r := base(); r.slots[s] = Recipe.part(id, "#e8d8a0") if k == "marks" else Recipe.part(id); if k == "marks": r.slots.top.c1 = "#36407a"
				L.append([r, L.size()])
		if k == "skins":
			for q: String in Recipe.SKIN_T: var r := base(); r.skin_t = q; r.slots.erase("top"); L.append([r, L.size()])
	if k in ["face", "masks", "hats"]: y = 1.68; size = .5; step = .42; turn = -.5
	if k == "skins": y = 1.45; size = .8; step = .55
	if k in ["arms", "tops", "outer", "marks"]: y = 1.2; size = 1.1; step = .8; turn = -.5
	if k == "bottoms": y = .55; size = 1.2; step = .7; turn = -.5
	if k == "waist": y = .55; size = 1.25; step = .8; turn = -.6
	if k == "shoes": y = .16; size = .5; step = .6; turn = -.7
	if k == "back": y = 1.2; size = 1.5; step = 1.1; turn = PI - .5
	if k == "hands": _hands(L); return
	var cols := int(ceilf(sqrt(L.size() * 2.0 * size / step))); var rows := ceili(L.size() / float(cols)); vp.size = Vector2i(1600, int(1600.0 * rows * size / (cols * step)))
	for q: Array in L:
		var m: CharacterModel = q[0] if q[0] is CharacterModel else add_(q[0], 0, turn); m.position = Vector3(-(q[1] % cols - (cols - 1) * .5) * step, -(q[1] / cols) * (size + 6), 0)
		if k == "hands": m.position.x -= m.joints[BodyBuilder.HAND_R].x
		for i in 24: m.animate(.05)
	var out := Image.create(vp.size.x, vp.size.y, false, Image.FORMAT_RGBA8); var h := vp.size.y / rows; vp.size.y = h; cam.size = size; cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.far = 60; RenderingServer.render_loop_enabled = true
	for j in rows:
		cam.position = Vector3(0, y - j * (size + 6), -8); cam.look_at(Vector3(0, y - j * (size + 6), 0)); await frames(2); await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); out.blit_rect(im, Rect2i(0, 0, im.get_width(), h), Vector2i(0, j * h))
	out.save_png(args[0] + "/%s.png" % k); ok(true, "%s: %d figures" % [k, L.size()]); finish()

func _hands(L: Array) -> void: # each pose from the back of the hand and from the palm side
	vp.size = Vector2i(400, 400); cam.size = .3; var out := Image.create(400 * L.size() / 2, 1600, false, Image.FORMAT_RGBA8); RenderingServer.render_loop_enabled = true
	for q: Array in L:
		var m: CharacterModel = q[0]; m.position = Vector3(0, -q[1] * 10.0, 0); for i in 40: m.animate(.05)
		for side in 2:
			var c: Vector3 = m.sk.to_global(m.sk.get_bone_global_pose(BodyBuilder.HAND_R).origin) + Vector3(0, -.07, 0); cam.position = c + (Vector3(1, .15, -.5) if side == 0 else Vector3(-.15, .1, -1)); cam.near = .3 if side == 0 else .05; cam.look_at(c); await frames(2); await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); out.blit_rect(im, Rect2i(0, 0, 400, 400), Vector2i((q[1] % (L.size() / 2)) * 400, side * 400 + (q[1] / (L.size() / 2)) * 800))
	out.save_png(args[0] + "/hands.png"); finish()
