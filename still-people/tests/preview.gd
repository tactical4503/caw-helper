extends Node
# godot --path . --rendering-method gl_compatibility -s tests/preview.gd -- out.png [mode]
func _ready() -> void: _go()
func _go() -> void:
	var a := OS.get_cmdline_user_args(); var mode := a[1] if a.size() > 1 else "presets"; get_window().size = Vector2i(1600, 620)
	await get_tree().process_frame
	var w := Node3D.new(); add_child(w); var cam := Camera3D.new(); w.add_child(cam); cam.fov = 34; var L: Array = []; var P: Dictionary = Recipe.presets(); var R := RandomNumberGenerator.new(); R.seed = 7
	if mode == "presets" or mode == "back": L = P.values()
	elif mode == "nude": for x in 8: var r := Recipe.blank(); r.skin = Recipe.SKINS[x % 7]; r.face.eye_l = Recipe.EYES[x]; r.face.eye_r = Recipe.EYES[x]; r.face.mouth = Recipe.MOUTHS[x]; r.slots.hair = Recipe.part(Recipe.options("hair")[x + 1]); r.body = [{}, {fat = 1.0, belly = 1.0, belly_hang = 1.0, thigh = 1.0, hips = 1.0, waist = 1.0}, {fat = -1.0, height = 1.0, neck_len = 1.0, leg_len = 1.0}, {height = -1.0, head = 1.0, foot_len = 1.0, hand = 1.0}, {muscle = 1.0, shoulders = 1.0, chest = 1.0, upper_arm = 1.0, waist = -1.0}, {hips = 1.0, bust = 1.0, seat = 1.0, thigh = 1.0, waist = -.8}, {calf = 1.0, forearm = 1.0, shoulders = -1.0}, {hunch = 1.0, belly = 1.0, fat = -.6, arm_len = 1.0}][x]; L.append(r)
	elif mode == "random": for x in 8: L.append(Recipe.randomize(Recipe.blank(), R))
	elif mode == "face": for x in 5: var r: Dictionary = Recipe.randomize(Recipe.blank(), R, "face"); r.slots.hair = Recipe.part(Recipe.options("hair")[2 + x * 2]); r.slots.top = Recipe.part("shirt", "#efe8cf"); L.append(r)
	elif mode == "clips": for x in 8: L.append(P.values()[x % 8])
	elif mode == "clips2": for x in 8: L.append(P.values()[x % 8])
	var CL: Array = ["light1", "heavy", "charge", "block", "stagger", "dodge", "aim", "throw"] if mode == "clips" else ["down", "kneel", "sit", "mantle", "phone", "bowl", "coat_slam", "hush"]
	var i := 0; var face := mode == "face"; var t := 0
	for r: Dictionary in L:
		var m := CharacterModel.new(); w.add_child(m); m.set_recipe(r); t += m.tris; m.position.x = (i - (L.size() - 1) / 2.0) * (.98 if not face else .42); m.rotation_degrees.y = (180 - 25 if mode != "back" else 25) if not face else 160; m.external_light = true; m.apply_light([Vector3(m.position.x - 2, 2.6, 4), Vector3(m.position.x + 2, 2, 1.5), Vector3(0, 3, -4), Vector3.ZERO], [Vector3(1.5, 1.4, 1.25), Vector3(.3, .5, .6), Vector3(1.0, .4, .35), Vector3.ZERO], Vector3(.3, .28, .32))
		if mode.begins_with("clips"): m.set_held("w_ruler"); m.play(CL[i]); m.clip_rate = 0.0; m.clip_t = Clips.length(CL[i]) * .42; m.rotation_degrees.y = 120
		if mode == "back": m.speed = 3.2 if i % 2 == 0 else 0.0; m.crouch = 1.0 if i % 2 == 1 else 0.0; m.set_held(["w_ruler", "w_folding2", "w_fork", "w_pin", "w_wrench", "w_shears"][i % 6])
		i += 1
	RenderingServer.set_default_clear_color(Color(.3,.3,.34))
	print("tris avg ", t / maxi(L.size(), 1)); cam.position = Vector3(0, 1.3, 5.3) if not face else Vector3(0, 1.62, 1.75); cam.look_at(Vector3(0, .95 if not face else 1.6, 0))
	for c in w.get_children(): if c is CharacterModel: for f in 40 + c.get_index() * 5: c.animate(.033)
	for f in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[0]); get_tree().quit()
