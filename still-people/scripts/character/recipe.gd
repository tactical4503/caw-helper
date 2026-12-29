class_name Recipe
## The single save record behind BOTH creator modes. Plain data: no nodes, no gameplay stats.
## slots[slot] = {id, c1, c2, mat, wear, gloss, pos[3], rot[3], scl[3], + garment dims}. Parked parts stay stored.
const BODY := {height = "Height", head = "Head size", neck_len = "Neck length", neck = "Neck thickness", shoulders = "Shoulder width", upper_back = "Upper back", chest = "Chest depth", bust = "Bust", waist = "Waist", belly = "Belly projection", belly_hang = "Belly hang", fat = "Soft tissue", muscle = "Muscle", hips = "Hip width", seat = "Seat", torso_len = "Torso length", arm_len = "Arm length", upper_arm = "Upper arm", forearm = "Forearm", wrist = "Wrist", hand = "Hand size", fingers = "Finger length", leg_len = "Leg length", thigh = "Thigh", knee = "Knee", calf = "Calf", ankle = "Ankle", foot_len = "Foot length", foot_wid = "Foot width", hunch = "Hunch"}
const FACE := {skull_w = "Skull width", skull_h = "Skull height", skull_d = "Skull depth", forehead = "Forehead slope", brow = "Brow ridge", cheeks = "Cheekbones", jaw = "Jaw width", chin = "Chin length", nose_len = "Nose length", nose_wid = "Nose width", nose_bridge = "Nose bridge", ears = "Ear size", eye_size_l = "Left eye size", eye_size_r = "Right eye size", eye_gap = "Eye spacing", eye_y_l = "Left eye height", eye_y_r = "Right eye height", eye_tilt = "Eye tilt", mouth_w = "Mouth width", mouth_y = "Mouth height", mouth_skew = "Mouth skew", brow_w = "Eyebrow weight", brow_a = "Eyebrow angle"}
const EYES := ["eye_tired", "eye_wide", "eye_stern", "eye_sad", "eye_narrow", "eye_soft", "eye_old", "eye_hollow"]
const MOUTHS := ["mouth_flat", "mouth_frown", "mouth_crooked", "mouth_pursed", "mouth_open", "mouth_teeth", "mouth_thin", "mouth_stitched"]
const MATS := ["cloth", "denim", "knit", "quilt", "burlap", "leather", "rubber", "patent", "enamel", "brass", "wood", "paper", "plain", "stripe_v", "stripe_h", "check", "plaid", "dots", "stars", "argyle", "zig", "camo", "pleat", "slats"]
const GLOSS := {patent = 0.95, rubber = 0.55, enamel = 0.45, brass = 0.8, leather = 0.3, lens = 1.0, plain = 0.12, grille = 0.3, counter = 0.2}
const MASK_SLOTS := ["m_shell", "m_fore", "m_brow_l", "m_brow_r", "m_socket_l", "m_socket_r", "m_lens_l", "m_lens_r", "m_nose", "m_cheek_l", "m_cheek_r", "m_mouth", "m_jaw", "m_chin", "m_ear_l", "m_ear_r", "m_horn_l", "m_horn_r", "m_side_l", "m_side_r", "m_back", "m_hinge", "m_strap", "m_cable", "m_decor"]
const WEAR_SLOTS := ["hair", "top", "outer", "bottom", "shoe_l", "shoe_r", "glove_l", "glove_r", "hat", "neck", "waist", "back", "wrist", "badge"]
const MOVES := ["plain", "elegant", "nervous", "exhausted", "heavy", "limping", "rigid"]
const NATURES := {plain = "Unremarkable", polite = "Polite", curious = "Curious", restless = "Restless", stern = "Stern"}
const VOICES := ["silent", "low", "thin", "radio", "reed", "gravel"]
## slots a shell has no socket for. The part is parked, never deleted.
const BLOCKS := {shell_bell = ["m_fore", "m_brow", "m_socket", "m_lens", "m_nose", "m_cheek", "m_mouth", "m_jaw", "m_chin", "m_hinge"], shell_slats = ["m_nose", "m_cheek", "m_mouth", "m_jaw", "m_chin", "m_fore"], shell_moon = ["m_ear", "m_cheek", "m_hinge"], shell_hood = ["m_back", "m_strap", "m_ear"], shell_fold = ["m_jaw", "m_ear"], shell_pin = ["m_jaw", "m_hinge"]}
const SOCKET := {m_fore = [0, .085, -.128], m_brow = [.05, .062, -.128], m_socket = [.052, .018, -.122], m_lens = [.052, .018, -.128], m_nose = [0, -.02, -.136], m_cheek = [.062, -.045, -.112], m_mouth = [0, -.085, -.122], m_jaw = [0, -.095, -.012], m_chin = [0, -.135, -.09], m_ear = [.125, .0, .005], m_horn = [.062, .1, .0], m_side = [.128, .0, .02], m_back = [0, 0, .13], m_hinge = [.122, -.06, -.03], m_strap = [0, .03, .005], m_cable = [.05, -.1, .1], m_decor = [0, .15, -.085], m_shell = [0, 0, 0]}
const PALETTE := ["#8a1f2b", "#c8452c", "#e0702c", "#e8a838", "#d8c890", "#efe8cf", "#6f8f4a", "#2f6f5c", "#2f7f8a", "#36506e", "#3a2f58", "#5e4678", "#a598b9", "#8c4a62", "#4b3326", "#855b47", "#77706c", "#2a2830", "#121016", "#9cbeae"]
const SKINS := ["#f0cdb0", "#e0b08c", "#c98f68", "#a86c48", "#875036", "#643824", "#452618", "#b8a898", "#9aa89a", "#c8b8c8"]

static func blank() -> Dictionary:
	return {v = 1, name = "", body = {}, face = {eye_l = "eye_tired", eye_r = "eye_tired", mouth = "mouth_flat"}, skin = "#c98f68", eye_l = "#6a5030", eye_r = "#6a5030", hair_c = "#2a1c18", slots = {}, persona = {move = "plain", voice = "low", pitch = 1.0, nature = "plain"}, locks = []}
static func part(id: String, c1 := "", c2 := "", mat := "", extra := {}) -> Dictionary:
	var d := {id = id}
	if c1 != "": d.c1 = c1
	if c2 != "": d.c2 = c2
	if mat != "": d.mat = mat
	d.merge(extra, true); return d
static func options(slot: String) -> Array:
	var base := slot.trim_suffix("_l").trim_suffix("_r")
	match base:
		"hair": return ["", "buzz", "short", "slick", "receding", "bob", "long", "curls", "afro", "mohawk", "bun", "ponytail", "rollers", "spikes"]
		"top": return ["", "tank", "tee", "bowling", "shirt", "sweater", "turtleneck", "ruffled"]
		"outer": return ["", "jacket", "bomber", "vest", "coat", "longcoat", "raincoat", "housecoat", "apron", "poncho", "straitlaced"]
		"bottom": return ["boxers", "trousers", "baggy", "wide", "shorts", "cargo", "overalls", "skirt", "longskirt", "pleated", "tights"]
		"shoe": return ["", "boot", "welly", "sneaker", "loafer", "platform", "clown", "hoof", "pointed", "slipper"]
		"glove": return ["", "work", "long", "mitten", "claw", "bandage"]
		"badge": return ["", "badge_star", "badge_circles", "badge_pin", "badge_eye", "badge_phone", "teardrop", "crescent"]
		"hat": return [""] + _gear("hat_", [])
		"neck": return ["", "acc_bowtie", "acc_tie", "acc_beads", "acc_ribbon"]
		"waist": return ["", "acc_keys", "acc_ticketroll"]
		"back": return ["", "acc_windkey", "acc_satchel", "acc_radio"]
		"wrist": return ["", "acc_watch"]
	if base.begins_with("m_"):
		var pre := {m_fore = "fore_", m_strap = "strap_"}.get(base, base.trim_prefix("m_") + "_") as String
		return [""] + _gear(pre, [])
	return [""]
static func _gear(prefix: String, _x: Array) -> Array: return Lib.mesh_names("gear/" + prefix).map(func(k: String) -> String: return k.trim_prefix("gear/"))
static func has_mask(r: Dictionary) -> bool: return r.slots.get("m_shell", {}).get("id", "") != ""
static func parked(r: Dictionary, slot: String) -> bool:
	var sh: String = r.slots.get("m_shell", {}).get("id", "")
	for b: String in BLOCKS.get(sh, []):
		if slot == b or slot == b + "_l" or slot == b + "_r": return true
	return false
static func pretty(id: String) -> String:
	if id == "": return "None"
	var s := id
	for p in ["shell_", "fore_", "brow_", "socket_", "lens_", "nose_", "cheek_", "mouth_", "jaw_", "chin_", "ear_", "horn_", "side_", "back_", "hinge_", "strap_", "cable_", "decor_", "hat_", "acc_", "eye_", "badge_"]: s = s.trim_prefix(p)
	return s.replace("_", " ").capitalize()
## Rejects anything malformed so an imported preset can never break a save.
static func sanitize(d: Variant) -> Dictionary:
	var r := blank()
	if not d is Dictionary: return r
	r.name = str(d.get("name", "")).substr(0, 24)
	for k: String in BODY: if (d.get("body", {}) as Dictionary).has(k): r.body[k] = clampf(float(d.body[k]), -1, 1)
	var f: Dictionary = d.get("face", {})
	for k: String in FACE: if f.has(k): r.face[k] = clampf(float(f[k]), -1, 1)
	for k in ["eye_l", "eye_r"]: if f.get(k) in EYES: r.face[k] = f[k]
	if f.get("mouth") in MOUTHS: r.face.mouth = f.mouth
	for k in ["skin", "eye_l", "eye_r", "hair_c"]: if Color.html_is_valid(str(d.get(k, ""))): r[k] = str(d[k])
	var sl: Dictionary = d.get("slots", {})
	for s: String in WEAR_SLOTS + MASK_SLOTS:
		if not sl.has(s) or not sl[s] is Dictionary: continue
		var p: Dictionary = sl[s]; if not options(s).has(p.get("id", "")): continue
		var q := {id = p.id}
		for c in ["c1", "c2", "cm"]: if Color.html_is_valid(str(p.get(c, ""))): q[c] = str(p[c])
		if p.get("mat", "") in MATS: q.mat = p.mat
		for k in ["wear", "gloss", "fit", "len", "sleeve", "flare", "cuff", "collar", "sole", "shaft", "toe"]: if p.has(k): q[k] = clampf(float(p[k]), -1, 1)
		for k in ["pos", "rot", "scl"]:
			if p.get(k) is Array and p[k].size() == 3:
				var lim: float = {pos = 0.25, rot = 180.0, scl = 2.5}[k]; q[k] = (p[k] as Array).map(func(x: Variant) -> float: return clampf(float(x), 0.2 if k == "scl" else -lim, lim))
		r.slots[s] = q
	var pe: Dictionary = d.get("persona", {})
	if pe.get("move") in MOVES: r.persona.move = pe.move
	if pe.get("nature", "") in NATURES: r.persona.nature = pe.nature
	if pe.get("voice") in VOICES: r.persona.voice = pe.voice
	r.persona.pitch = clampf(float(pe.get("pitch", 1.0)), .6, 1.6)
	r.locks = (d.get("locks", []) as Array).filter(func(x: Variant) -> bool: return x is String); return r

# ---- presets -------------------------------------------------------------------------------------------------
static func both(slots: Dictionary, base: String, p: Dictionary) -> void: slots[base + "_l"] = p.duplicate(true); slots[base + "_r"] = p.duplicate(true)
static func masks() -> Dictionary:
	var teal := "#2f7f8a"; var bone := "#d8ccb0"; var m := {}
	var a := {m_shell = part("shell_swept", teal, "#235a66", "enamel", {wear = .7}), m_side_l = part("ear_bolt" if false else "", "", ""), m_strap = part("strap_wide", teal, "#6a5030")}; a.erase("m_side_l")
	both(a, "m_horn", part("horn_swept", teal, "#6a5030", "enamel", {wear = .7})); both(a, "m_socket", part("socket_round", "#6a5a3a", "", "brass")); both(a, "m_lens", part("lens_bead")); both(a, "m_ear", part("horn_low" if false else "ear_bolt", teal, "#6a5030")); m["Low Star"] = a
	a = {m_shell = part("shell_wedge", bone, "#7a5a6a", "enamel", {wear = .3}), m_nose = part("nose_planet", "#d8602c", "", "enamel"), m_mouth = part("mouth_droop", bone, "#5a3040"), m_chin = part("chin_ruff", "#d8602c", "#d8602c"), m_strap = part("strap_single", "", "#6a4a4a"), m_back = part("back_bowl", "", "#8a9ab8")}
	both(a, "m_brow", part("brow_sad", "#7a6078", "", "plain")); both(a, "m_socket", part("socket_round", "#7a6078", "", "plain")); both(a, "m_cheek", part("cheek_crescent", "", teal)); both(a, "m_ear", part("ear_fan", "#a598b9")); m["Orbit"] = a
	a = {m_shell = part("shell_box", "#36407a", "#36407a", "enamel", {wear = .5}), m_nose = part("nose_counter"), m_jaw = part("jaw_speaker", bone, "", "grille"), m_strap = part("strap_single", "", "#5a3a38"), m_side_r = part("side_key"), m_back = part("back_panel", "#36407a", "#d8602c", "enamel")}
	both(a, "m_socket", part("socket_square", bone, "", "enamel")); both(a, "m_lens", part("lens_slit")); both(a, "m_brow", part("brow_slat", bone, "", "enamel")); m["Last Call"] = a
	a = {m_shell = part("shell_fold", bone, bone, "paper", {wear = .2}), m_back = part("back_bow", "", bone), m_mouth = part("mouth_droop", bone, "#4a3a3a")}; both(a, "m_brow", part("brow_angry", "#c8b898", "", "paper")); both(a, "m_socket", part("socket_deep", bone, "", "paper")); both(a, "m_lens", part("lens_bead")); m["Folded"] = a
	a = {m_shell = part("shell_hood", "#a08a68", "#4a2a1c", "burlap", {wear = .5}), m_mouth = part("mouth_zip")}; both(a, "m_lens", part("lens_button", "", "#2a2024")); m["Feed Sack"] = a
	a = {m_shell = part("shell_wedge", "#c8b0a0", "", "rubber", {wear = .3}), m_nose = part("nose_hook", "#c8b0a0", "", "rubber"), m_jaw = part("jaw_hinged", "#c8b0a0", "", "rubber"), m_fore = part("fore_wrinkles", "#c8b0a0", "", "rubber"), m_hinge = part("hinge_plate"), m_strap = part("strap_harness", "", "#2a2024")}
	both(a, "m_socket", part("socket_deep", "#a08878", "", "rubber")); both(a, "m_lens", part("lens_glass", "", "#c8c0b0")); both(a, "m_ear", part("ear_human", "#c8b0a0", "", "rubber", {scl = [1.5, 1.6, 1.4]})); m["Uncle"] = a
	a = {m_shell = part("shell_slats", "#a598b9", "#7a6a90"), m_lens_r = part("lens_glass", "", "#e8d8c0", "", {scl = [1.4, 1.4, 1], pos = [-.05, 0, 0]})}; m["Watcher"] = a
	a = {m_shell = part("shell_bell", "#a8803a", "#7a5a28", "brass", {wear = .4})}; m["Bell"] = a
	a = {m_shell = part("shell_cup", "#6f8f4a", "#c8452c", "patent"), m_nose = part("nose_snout", "#5a7a3a", "", "patent"), m_cable = part("cable_hose", "#2a2830"), m_strap = part("strap_cross", "", "#2a2024")}; both(a, "m_socket", part("socket_goggle", "", "#2a2830", "rubber")); both(a, "m_lens", part("lens_bulb")); both(a, "m_horn", part("horn_antenna", "", "#c8452c")); m["Visitor"] = a
	a = {m_shell = part("shell_moon", "#d8c890", "#36506e", "enamel", {wear = .4}), m_nose = part("nose_wedge", "#d8c890", "", "enamel")}; both(a, "m_lens", part("lens_slit")); m["Nightlight"] = a
	a = {m_shell = part("shell_pin", "#e8dcc8", "#a02018", "enamel", {wear = .3})}; m["Setter"] = a
	a = {m_shell = part("shell_frame", "#77706c", "#8a1f2b", "brass"), m_mouth = part("mouth_grin_bar"), m_strap = part("strap_harness", "", "#2a2024"), m_decor = part("decor_star", "", "#e8a838")}; both(a, "m_ear", part("ear_rabbit", "#efe8cf", "#8c4a62", "cloth")); m["Rabbit Ward"] = a
	return m
static func presets() -> Dictionary:
	var P := {}; var M := masks(); var r := blank()
	r.name = "Low Star"; r.body = {height = .15, shoulders = .6, fat = .85, belly = .8, belly_hang = .5, chest = .6, muscle = .5, hips = .5, thigh = .8, calf = .5, upper_arm = .7, forearm = .4, neck = .7, seat = .6, waist = .7, hand = .4, foot_wid = .5}; r.skin = "#643824"; r.face.eye_l = "eye_stern"; r.face.eye_r = "eye_stern"
	r.slots = {hair = part("buzz"), top = part("bowling", "#7a1420", "#d8c08a", "patent", {fit = .1}), bottom = part("baggy", "#3a2f58", "#2a2440", "cloth"), badge = part("badge_star", "#d8c08a", "#d8c08a")}; both(r.slots, "shoe", part("welly", "#d8a020", "#3a2a18", "rubber", {wear = .6})); both(r.slots, "glove", part("work", "#1c1a20", "", "leather")); r.slots.merge(M["Low Star"].duplicate(true)); r.persona = {move = "heavy", voice = "low", pitch = .8}; P["Low Star"] = r
	r = blank(); r.name = "Relief"; r.body = {shoulders = .1}; r.skin = "#e0b08c"; r.slots = {hair = part("short"), top = part("shirt", "#c8602c", "#efe8cf", "cloth"), outer = part("jacket", "#c8602c", "#8a4020", "cloth", {fit = -.1}), bottom = part("wide", "#3a3a5c", "", "denim")}; both(r.slots, "shoe", part("loafer", "#4b3326", "#2a1a12", "leather")); r.slots.merge(M["Folded"].duplicate(true)); P["Relief"] = r
	r = blank(); r.name = "Off-Season"; r.body = {height = .5, shoulders = -.3, fat = -.5, leg_len = .7, arm_len = .5, neck_len = .6, waist = -.4, hand = .4, fingers = .7}; r.skin = "#f0cdb0"; r.slots = {hair = part("long"), top = part("ruffled", "#efe8cf", "#2f7f8a", "cloth"), outer = part("coat", "#2f7f8a", "#d8602c", "stars"), bottom = part("wide", "#d8602c", "#efe8cf", "stripe_v")}; both(r.slots, "shoe", part("clown", "#8a1f2b", "#efe8cf", "patent")); both(r.slots, "glove", part("mitten", "#efe8cf", "", "knit")); r.slots.hat = part("hat_nightcap", "#2f7f8a", "#d8602c", ""); r.slots.merge(M["Orbit"].duplicate(true)); r.persona.move = "elegant"; P["Off-Season"] = r
	r = blank(); r.name = "Usher Nine"; r.body = {shoulders = .3, torso_len = .3, leg_len = -.2, muscle = .2}; r.skin = "#875036"; r.slots = {hair = part("receding"), top = part("shirt", "#efe8cf", "#36407a"), outer = part("jacket", "#36407a", "#d8602c", "cloth"), bottom = part("trousers", "#2a2440", "#d8602c"), neck = part("acc_bowtie", "#d8602c", "#efe8cf"), back = part("acc_windkey"), waist = part("acc_ticketroll", "#efe8cf")}; both(r.slots, "shoe", part("loafer", "#1c1a20", "", "patent")); both(r.slots, "glove", part("long", "#efe8cf")); r.slots.hat = part("hat_usher", "#d8602c", "#efe8cf"); r.slots.merge(M["Last Call"].duplicate(true)); r.persona = {move = "rigid", voice = "radio", pitch = 1.0}; P["Usher Nine"] = r
	r = blank(); r.name = "Feed Season"; r.body = {height = .7, shoulders = .7, muscle = .9, fat = .1, upper_arm = .6, chest = .5, leg_len = .2, hunch = .4, neck = .5}; r.skin = "#c98f68"; r.slots = {hair = part("receding"), top = part("tank", "#b8a890", "", "cloth", {wear = .8}), bottom = part("overalls", "#36506e", "#855b47", "denim", {wear = .6})}; both(r.slots, "shoe", part("boot", "#4b3326", "#1c1410", "leather", {wear = .5})); both(r.slots, "glove", part("work", "#855b47", "", "leather")); r.slots.merge(M["Feed Sack"].duplicate(true)); r.persona.move = "heavy"; P["Feed Season"] = r
	r = blank(); r.name = "Your Uncle"; r.body = {fat = .3, belly = .5, shoulders = -.2, leg_len = -.3, hunch = .5}; r.skin = "#e0b08c"; r.slots = {hair = part("receding", "#9a948c"), top = part("shirt", "#d8c890", "#8a1f2b", "cloth"), outer = part("sweater" if false else "vest", "#6f8f4a", "#d8c890", "argyle"), bottom = part("trousers", "#855b47", "", "cloth"), neck = part("acc_tie", "#8a1f2b", "#8a1f2b")}; both(r.slots, "shoe", part("slipper", "#8c4a62", "#d8c890", "plaid")); r.slots.merge(M["Uncle"].duplicate(true)); r.persona.move = "exhausted"; P["Your Uncle"] = r
	r = blank(); r.name = "Visitor"; r.body = {height = -.6, head = .7, shoulders = -.6, fat = -.3, hand = .8, fingers = 1.0, foot_len = .7, neck_len = .3, arm_len = .8}; r.skin = "#9aa89a"; r.slots = {top = part("turtleneck", "#2a2830", "", "knit"), outer = part("raincoat", "#d8a020", "#2a2830", "rubber"), bottom = part("tights", "#5e4678", "", "patent")}; both(r.slots, "shoe", part("platform", "#c8452c", "#efe8cf", "patent")); both(r.slots, "glove", part("claw", "#6f8f4a", "", "rubber")); r.slots.merge(M["Visitor"].duplicate(true)); r.persona = {move = "nervous", voice = "reed", pitch = 1.4}; P["Visitor"] = r
	r = blank(); r.name = "Second Shift"; r.body = {bust = .6, hips = .6, waist = -.3, shoulders = -.2, thigh = .4, seat = .4}; r.skin = "#875036"; r.slots = {hair = part("curls"), top = part("sweater", "#efe8cf", "#8c4a62", "stripe_h"), outer = part("apron", "#8c4a62", "#efe8cf", "dots"), bottom = part("pleated", "#5e4678", "#36506e", "plaid")}; both(r.slots, "shoe", part("boot", "#1c1a20", "#efe8cf", "patent")); r.slots.merge(M["Nightlight"].duplicate(true)); P["Second Shift"] = r
	return P

static func randomize(base: Dictionary, rng: RandomNumberGenerator, only := "") -> Dictionary:
	var r := base.duplicate(true); var L: Array = r.locks; var pal: Array = []
	var hue := rng.randf(); for i in 4: pal.append("#" + Color.from_hsv(fposmod(hue + [0.0, .5, .08, .33][i] + rng.randf_range(-.04, .04), 1.0), rng.randf_range(.35, .8), [.42, .6, .3, .85][i]).to_html(false))
	pal.append("#efe8cf"); pal.append("#1c1a20")
	var ok := func(cat: String) -> bool: return not L.has(cat) and (only == "" or only == cat)
	if ok.call("body"):
		r.body = {}; var mass := rng.randf_range(-.6, .9)
		for k: String in BODY: r.body[k] = snappedf(clampf(rng.randfn(0, .32) + (mass if k in ["fat", "belly", "waist", "thigh", "hips", "upper_arm"] else 0.0), -1, 1), .01)
		r.body.hunch = maxf(r.body.hunch, 0); r.body.belly_hang = clampf(r.body.belly * .6, 0, 1)
	if ok.call("face"):
		for k: String in FACE: r.face[k] = snappedf(clampf(rng.randfn(0, .35), -1, 1), .01)
		r.face.eye_l = EYES[rng.randi() % 8]; r.face.eye_r = r.face.eye_l if rng.randf() < .8 else EYES[rng.randi() % 8]; r.face.mouth = MOUTHS[rng.randi() % 8]; r.skin = SKINS[rng.randi() % 7]
	for g: Array in [["hair", ["hair"]], ["hats", ["hat"]], ["clothing", ["top", "outer", "bottom", "badge"]], ["shoes", ["shoe"]], ["gloves", ["glove"]], ["accessories", ["neck", "waist", "back", "wrist"]]]:
		if not ok.call(g[0]): continue
		for s: String in g[1]:
			var pair: bool = s in ["shoe", "glove"]; var opt := options(s); var p := part(opt[rng.randi() % opt.size()], pal[rng.randi() % 6], pal[rng.randi() % 6])
			if s in ["hat", "outer", "neck", "waist", "back", "wrist", "badge"] and rng.randf() < .45: p.id = ""
			if s in ["top", "outer", "bottom"]: p.mat = ["cloth", "cloth", "denim", "knit", "patent", "plaid", "stripe_v", "stripe_h", "check", "dots", "stars", "argyle", "leather", "quilt"][rng.randi() % 14]; p.wear = snappedf(rng.randf() * .7, .01); p.fit = snappedf(rng.randf_range(-.2, .5), .01)
			if s == "shoe": p.mat = ["leather", "rubber", "patent"][rng.randi() % 3]
			if pair: both(r.slots, s, p)
			else: r.slots[s] = p
	if ok.call("masks"):
		var ms := masks(); var ks := ms.keys(); var A: Dictionary = ms[ks[rng.randi() % ks.size()]].duplicate(true)
		for s in MASK_SLOTS: r.slots.erase(s)
		if rng.randf() < .7: # hybrid: real part swaps on the preset, mirrored pairs stay matched
			for b in ["m_nose", "m_mouth", "m_horn", "m_ear", "m_brow", "m_fore", "m_cheek", "m_jaw", "m_lens"]:
				if rng.randf() < .35:
					var pr: bool = b in ["m_horn", "m_ear", "m_brow", "m_cheek", "m_lens"]; var opt := options(b + ("_l" if pr else "")); var p := part(opt[rng.randi() % opt.size()], A.m_shell.get("c1", pal[0]), pal[1], A.m_shell.get("mat", "enamel"))
					if pr: both(A, b, p)
					else: A[b] = p
		if rng.randf() < .6: var c: String = pal[rng.randi() % 5]; A.m_shell.c1 = c
		r.slots.merge(A, true)
	if ok.call("movement"): r.persona.move = MOVES[rng.randi() % MOVES.size()]
	if ok.call("personality"): r.persona.nature = NATURES.keys()[rng.randi() % NATURES.size()]
	if ok.call("voice"): r.persona.voice = VOICES[rng.randi() % VOICES.size()]; r.persona.pitch = snappedf(rng.randf_range(.7, 1.4), .01)
	return r
## What a witness can put into words.
static func traits(r: Dictionary) -> Array:
	var o := []; var s: Dictionary = r.slots; var b: Dictionary = r.body
	if has_mask(r): o.append({shell_swept = "a head like a beetle's, swept back", shell_wedge = "a long crying clown face", shell_box = "a square blue toy head", shell_fold = "a folded paper head", shell_hood = "a sack over the head", shell_bell = "a bell for a head", shell_slats = "blinds where a face goes", shell_moon = "a crescent moon head", shell_pin = "a bowling pin head", shell_cup = "goggles and a muzzle", shell_frame = "a cage around the face"}.get(s.m_shell.id, "a mask"))
	if s.get("m_horn_l", {}).get("id", "") != "" and not parked(r, "m_horn_l"): o.append("horns")
	if s.get("badge", {}).get("id", "") != "": o.append({badge_star = "a big star on the back", badge_circles = "two circles on the back", badge_pin = "a bowling pin on the back", badge_eye = "an eye on the back", badge_phone = "a telephone on the back"}.get(s.badge.id, "a patch on the back"))
	if s.get("shoe_l", {}).get("id", "") != "": o.append(color_word(s.shoe_l.get("c1", "#333333")) + " " + {welly = "rubber boots", boot = "boots", sneaker = "sneakers", clown = "enormous shoes", hoof = "hooves", platform = "platform shoes", slipper = "slippers"}.get(s.shoe_l.id, "shoes"))
	if s.get("back", {}).get("id", "") == "acc_windkey": o.append("a key turning in the back")
	var na: String = r.get("persona", {}).get("nature", "plain"); if na != "plain": o.append({polite = "somebody with very good manners", curious = "somebody looking into every window", restless = "somebody who couldn't stand still", stern = "somebody who stared"}[na])
	if b.get("height", 0) > .5: o.append("very tall")
	elif b.get("height", 0) < -.5: o.append("no taller than a child, but not a child")
	if b.get("fat", 0) > .5: o.append("big as a doorway")
	if s.get("top", {}).get("id", "") != "": var t: Dictionary = s.outer if s.get("outer", {}).get("id", "") != "" else s.top; o.append("a " + color_word(t.get("c1", "#888888")) + " " + (t.id as String).replace("longcoat", "long coat").replace("bowling", "bowling shirt").replace("tee", "T-shirt"))
	return o
static func color_word(h: String) -> String:
	var c := Color(h)
	if c.v < .2: return "black"
	if c.s < .18: return "white" if c.v > .7 else "grey"
	var d := c.h * 360.0
	if d < 14 or d > 345: return "red"
	if d < 42: return "brown" if c.v < .55 else "orange"
	if d < 68: return "yellow" if c.v > .5 else "olive"
	if d < 160: return "green"
	if d < 200: return "teal"
	return "blue" if d < 255 else ("purple" if d < 310 else "pink")
