class_name Wear
## Everything small: jewellery, eyewear, belts, straps, pins, beards. Loops and chains are built round the body that wears them,
## solid objects come from gear.glb. Each socket is one entry in S, so a new accessory is a new id, never a new system.
const S := {glasses = "Eyewear", stache = "Moustache", beard = "Beard", lobe_l = "Left earring", lobe_r = "Right earring", neck = "Collar", necklace = "Necklace", necklace2 = "Second necklace", pin_l = "Left pin", pin_r = "Right pin", sho_l = "Left shoulder", sho_r = "Right shoulder", arm_l = "Left upper arm", arm_r = "Right upper arm", wrist_l = "Left wrist", wrist_r = "Right wrist", belt = "Belt", waist = "Right hip", hip_l = "Left hip", thigh_l = "Left thigh", thigh_r = "Right thigh", ankle_l = "Left ankle", ankle_r = "Right ankle", back = "Back", decal = "Chest emblem", decal_l = "Left sleeve emblem", decal_r = "Right sleeve emblem",
	ring_l1 = "Left index", ring_l2 = "Left middle", ring_l3 = "Left ring finger", ring_l4 = "Left little finger", ring_l5 = "Left thumb", ring_r1 = "Right index", ring_r2 = "Right middle", ring_r3 = "Right ring finger", ring_r4 = "Right little finger", ring_r5 = "Right thumb"}
const GROUPS := {"Face" = ["glasses", "stache", "beard", "lobe_l", "lobe_r"], "Neck and chest" = ["neck", "necklace", "necklace2", "pin_l", "pin_r"], "Arms" = ["sho_l", "sho_r", "arm_l", "arm_r", "wrist_l", "wrist_r"], "Fingers" = ["ring_l1", "ring_l2", "ring_l3", "ring_l4", "ring_l5", "ring_r1", "ring_r2", "ring_r3", "ring_r4", "ring_r5"], "Waist and legs" = ["belt", "waist", "hip_l", "thigh_l", "thigh_r", "ankle_l", "ankle_r"], "Back" = ["back"], "Emblems" = ["decal", "decal_l", "decal_r", "badge"]}
const EMBLEMS := ["", "badge_star", "badge_circles", "badge_pin", "badge_eye", "badge_phone", "teardrop", "crescent", "badge_moth", "badge_moon", "badge_sun", "badge_flame", "badge_hand", "badge_house", "badge_rabbit", "badge_heart"]
static func options(slot: String) -> Array:
	if slot.begins_with("ring_"): return ["", "band", "signet", "stone", "coil", "knuckle"]
	match slot.trim_suffix("_l").trim_suffix("_r"):
		"glasses": return _g("eye_")
		"stache": return ["", "pencil", "walrus", "handlebar", "horseshoe"] + Hair.TACHES.keys()
		"beard": return ["", "goatee", "chinstrap", "full", "long", "braided", "mutton"] + Hair.BEARDS.keys()
		"lobe": return _g("lobe_")
		"neck": return ["", "acc_bowtie", "acc_tie", "acc_beads", "acc_ribbon", "scarf", "longscarf", "choker", "dogcollar"]
		"necklace", "necklace2": return ["", "chain", "pearls"] + _g("pend_").slice(1)
		"pin": return _g("pin_")
		"sho": return _g("sho_")
		"arm": return ["", "armband", "rope", "wrap", "studs"]
		"wrist": return ["", "acc_watch", "wri_calculator", "wri_charm", "bangle", "stack", "cuff", "beads", "ribbon"]
		"belt": return ["", "leather", "chain", "rope", "sash", "tools"]
		"waist", "hip": return ["", "acc_keys", "acc_ticketroll"] + _g("hip_").slice(1)
		"thigh": return ["", "strap", "garter", "sheath"]
		"ankle": return ["", "bells", "chain", "ribbon", "weight"]
		"back": return ["", "acc_windkey", "acc_satchel", "acc_radio"] + _g("back_").slice(1)
		"decal": return EMBLEMS
	return [""]
static func _g(prefix: String) -> Array: return [""] + Lib.mesh_names("gear/" + prefix).map(func(k: String) -> String: return k.trim_prefix("gear/")).filter(func(k: String) -> bool: return k != "back_plate" and k != "back_panel" and k != "back_bow" and k != "back_bowl")

## what an object is made of before anyone dyes it
static func base(id: String) -> String:
	if id in ["band", "signet", "stone", "coil", "knuckle", "chain", "bangle", "stack"]: return "#c8a048"
	for q: Array in [["lobe_", "#c8a048"], ["pend_", "#c8a048"], ["pin_rosette", "#8a1f2b"], ["pin_corsage", "#8c4a62"], ["pin_nametag", "#efe8cf"], ["pin_mic", "#2a2830"], ["pin_", "#c8a048"], ["eye_patch", "#1c1a20"], ["eye_", "#4a3a30"], ["sho_epaulette", "#36506e"], ["sho_bell", "#c8a048"], ["sho_doll", "#e0b08c"], ["sho_plates", "#77706c"], ["sho_", "#4b3326"], ["hip_lantern", "#8a1f2b"], ["hip_radio", "#2a2830"], ["hip_doll", "#a08a68"], ["hip_bells", "#c8a048"], ["hip_chain", "#9aa0a8"], ["hip_", "#4b3326"], ["back_pack", "#5a6a4a"], ["back_umbrella", "#2a2830"], ["back_tank", "#2f7f8a"], ["back_spool", "#855b47"], ["back_fan", "#efe8cf"], ["back_", "#8a7a5a"], ["wri_calc", "#1c1a20"], ["wri_", "#c8a048"], ["acc_watch", "#3a2620"], ["acc_tie", "#8a1f2b"], ["acc_bowtie", "#8a1f2b"], ["acc_ribbon", "#8a1f2b"], ["acc_beads", "#c8452c"], ["acc_satchel", "#6a4a30"], ["acc_ticketroll", "#efe8cf"], ["hat_hardhat", "#e8a838"], ["hat_cyclehelm", "#c8452c"], ["hat_beanie", "#36506e"], ["hat_fedora", "#6a4a30"], ["hat_headscarf", "#8c4a62"], ["shell_domino", "#1c1a20"], ["shell_masquerade", "#8a1f2b"], ["shell_dust", "#e8e0d0"], ["shell_bag", "#a8835a"], ["shell_halfmoon", "#e8e0d0"], ["shell_television", "#5a3a28"]]: if id.begins_with(q[0]): return q[1]
	return ""
# ---- helpers ---------------------------------------------------------------------------------------------------
static func _met(b: BodyBuilder, p: Dictionary, d := "#c8a048") -> void: b.style(p.get("mat", "brass"), p.get("c1", d), p.get("c2", null), p.get("wear", .1), p.get("gloss", -1.0))
static func _two(b: BodyBuilder, p: Dictionary, layer: String, d: String) -> void: b.style(layer, p.get("c2", d), null, .1)
## three scale numbers and an up/down offset reach every built accessory, exactly as they do the solid ones
static func _k(p: Dictionary, i: int) -> float: return (p.get("scl", [1, 1, 1]) as Array)[i]
static func _dy(p: Dictionary) -> float: return (p.get("pos", [0, 0, 0]) as Array)[1]
static func band(b: BodyBuilder, J: Vector3, y: float, r: float, h: float, bw: Array, n := 8, e := .004) -> void:
	b.loft([b.limb_ring(J, y + h * .5, Vector2.ONE * (r - e), 0, bw, 0, n), b.limb_ring(J, y + h * .4, Vector2.ONE * r, 0, bw, .05, n), b.limb_ring(J, y - h * .4, Vector2.ONE * r, 0, bw, .15, n), b.limb_ring(J, y - h * .5, Vector2.ONE * (r - e), 0, bw, .2, n)], 2.0)
## a round section carried along any path, radii may alternate: that is a chain, a rope, a string of beads
static func tube(b: BodyBuilder, P: Array, R: Array, W: Array, n := 4, closed := false) -> void:
	var out := []; var m := P.size()
	for i in m:
		var a: Vector3 = P[(i - 1 + m) % m] if closed else P[maxi(i - 1, 0)]; var c: Vector3 = P[(i + 1) % m] if closed else P[mini(i + 1, m - 1)]; var d := (c - a).normalized(); var side := d.cross(Vector3.UP if absf(d.y) < .9 else Vector3.BACK).normalized(); var z := side.cross(-d).normalized(); var q := []; var r: float = R[i % R.size()]
		for j in n: var t := TAU * (j + .5) / n; q.append(P[i] + side * sin(t) * r - z * cos(t) * r)
		out.append(b.ring(q, W[i % W.size()], i * .3))
	if closed: out.append(out[0])
	b.loft(out, 1.0, true, 0 if closed else 3, .4)
static func loop(b: BodyBuilder, n: int, t0: float, drop: float, inf: float, pw := 1.5) -> Array: # round the neck and down the chest
	var P := []; for i in n: var a := TAU * i / n; P.append(b.torso(.965 - drop * pow((cos(a) + 1) * .5, pw) - (1 - t0), a, inf + .012 * (1 - (cos(a) + 1) * .5)))
	return P
static func tws(b: BodyBuilder, n: int, t0: float, drop: float, pw := 1.5) -> Array:
	var W := []; for i in n: W.append(b.tw(.965 - drop * pow((cos(TAU * i / n) + 1) * .5, pw) - (1 - t0)))
	return W

# ---- assembly --------------------------------------------------------------------------------------------------
static func build(b: BodyBuilder) -> void:
	var J = b.joint; var B = BodyBuilder; var ch := maxf(b.e_top, b.e_out if b.shut else 0.0); var lo := maxf(maxf(b.e_top, b.e_bot), b.e_out)
	var p = b.slot("neck"); if p.get("id", "") != "": _neck(b, p, ch)
	for q in ["necklace", "necklace2"]: p = b.slot(q); if p.get("id", "") != "": _necklace(b, p, ch, .0 if q == "necklace" else .08)
	p = b.slot("belt"); if p.get("id", "") != "": _belt(b, p, lo)
	p = b.slot("back"); if p.get("id", "") != "": b._gear(p.id, p, b.torso(.68, PI, maxf(b.e_top, b.e_out) + .008), Vector3.ZERO, Vector3.ONE, false, B.TAIL if p.id == "acc_windkey" else B.CHEST)
	for q: Array in [["waist", 1], ["hip_l", -1]]: p = b.slot(q[0]); if p.get("id", "") != "": b._gear(p.id, p, b.torso(.3, .95 * q[1], lo + .02), Vector3(0, -50, 0), Vector3.ONE, q[1] < 0, B.HIPS)
	for s: int in [-1, 1]:
		var e := "_l" if s < 0 else "_r"; var o := 0 if s < 0 else 3
		p = b.slot("pin" + e); if p.get("id", "") != "": b._gear(p.id, p, b.torso(.8, .5 * s, maxf(b.e_top, b.e_out) + .008), Vector3(4, -26, 0), Vector3.ONE, s < 0, B.CHEST)
		p = b.slot("sho" + e); if p.get("id", "") != "": b._gear(p.id, p, J[B.ARM_L + o] + Vector3(0, b.arm_r(0) + b.e_arm * .6, 0), Vector3.ZERO, Vector3.ONE, s < 0, B.ARM_L + o if p.id in ["sho_pad", "sho_plates", "sho_bell"] else B.CHEST)
		p = b.slot("arm" + e); if p.get("id", "") != "": _arm(b, p, s)
		p = b.slot("wrist" + e); if p.get("id", "") != "": _wrist(b, p, s)
		p = b.slot("thigh" + e); if p.get("id", "") != "": _thigh(b, p, s)
		p = b.slot("ankle" + e); if p.get("id", "") != "": _ankle(b, p, s)
		p = b.slot("decal" + e); if p.get("id", "") != "": _sleeve_mark(b, p, s)
		for i in 5: p = b.slot("ring%s%d" % [e, i + 1]); if p.get("id", "") != "": _ring(b, p, s, i)
	p = b.slot("decal"); if p.get("id", "") != "":
		b.style(p.id, p.get("c1", "#8a1f2b"), p.get("c1", "#8a1f2b"), p.get("wear", .1)); var w := .42 * _k(p, 0); var h := .1 * _k(p, 1); var ox: float = (p.get("pos", [0, 0, 0]) as Array)[0] * 6; b.patch(func(u: float, v: float) -> Vector3: return b.torso(clampf(.72 + _dy(p) * 2 + lerpf(h, -h, v), .05, .95), lerpf(w, -w, u) + ox, maxf(b.e_top, b.e_out) + .009), 4, 4, func(_u: float, v: float) -> Array: return b.tw(clampf(.72 + lerpf(h, -h, v), .05, .95)))
	_face(b)
static func _neck(b: BodyBuilder, p: Dictionary, ch: float) -> void:
	var nj = b.joint[BodyBuilder.NECK]; var nr = .066 + .018 * b.b("neck") + .008 * b.b("fat"); var W := [BodyBuilder.NECK, BodyBuilder.CHEST, .5]
	match p.id:
		"scarf", "longscarf":
			b.style_slot(p, "knit", "#8a1f2b"); var y = nj.y + .02 + _dy(p); var q = nr * _k(p, 0) + .02; b.loft([b.limb_ring(nj, y + .035, Vector2.ONE * (q - .008), 0, W, 0, 8), b.limb_ring(nj, y + .012, Vector2.ONE * (q + .018), 0, W, .2, 8), b.limb_ring(nj, y - .012, Vector2.ONE * (q + .012), 0, W, .4, 8), b.limb_ring(nj, y - .034, Vector2.ONE * (q + .024), 0, W, .6, 8), b.limb_ring(nj, y - .055, Vector2.ONE * (q + .006), 0, W, .8, 8)], 3.0)
			for s: Array in [[.2, .30 if p.id == "scarf" else .72], [-.12, .18 if p.id == "scarf" else .5]]: b.patch(func(u: float, v: float) -> Vector3: return b.torso(clampf(.95 - v * s[1] * _k(p, 1), .02, .97), s[0] + (u - .5) * .34, ch + .02), 1, 5, func(_u: float, v: float) -> Array: return b.tw(clampf(.95 - v * s[1], .02, .97)), true, Vector2(.5, 2))
		"choker", "dogcollar":
			b.style_slot(p, "velour" if p.id == "choker" else "leather", "#1c1a20"); band(b, nj, nj.y + .035 + _dy(p), nr * _k(p, 0) + .006, (.02 if p.id == "choker" else .034) * _k(p, 1), [BodyBuilder.NECK, BodyBuilder.CHEST, .8]); b.style("lens" if p.id == "choker" else "brass", p.get("c2", "#a02030" if p.id == "choker" else "#9aa0a8"))
			if p.id == "choker": b._ball(Vector3(nj.x, nj.y + .025 + _dy(p), nj.z - nr - .01), .01, BodyBuilder.NECK)
			else: for i in 9: var a := TAU * i / 9; _stud(b, Vector3(nj.x + sin(a) * (nr + .006), nj.y + .035 + _dy(p), nj.z - cos(a) * (nr + .006)), Vector3(sin(a), 0, -cos(a)), .026, BodyBuilder.NECK)
		_:
			var z = b.torso(.93, 0, ch + .02).z; b._gear(p.id, p, Vector3(0, nj.y - .01, z), Vector3(8 if p.id == "acc_tie" else 0, 0, 0), Vector3.ONE, false, BodyBuilder.CHEST)
static func _stud(b: BodyBuilder, c: Vector3, d: Vector3, L: float, bone: int) -> void:
	var s := d.cross(Vector3.UP).normalized() * .008; var q := Vector3.UP * .008; var W := [bone, bone, 1.0]; var P := [c + s, c + q, c - s, c - q]; for i in 4: b.tri([c + d * L, P[(i + 1) % 4], P[i]], [Vector2.ZERO, Vector2(.2, 1), Vector2(0, 1)], [W, W, W], c, .2)
static func _necklace(b: BodyBuilder, p: Dictionary, ch: float, more: float) -> void:
	var n := 26; var drop := (.16 + more) * _k(p, 1) - _dy(p); drop = clampf(drop, .02, .6); _met(b, p); if p.id == "pearls": b.style("enamel", p.get("c1", "#e8e0d0"), null, 0, .7)
	var w := .0042 * _k(p, 0); var P := loop(b, n, 1.0, drop, ch + .006); tube(b, P, [w * 2.6, w * .6] if p.id == "pearls" else [w * 1.5, w * .7], tws(b, n, 1.0, drop), 5 if p.id == "pearls" else 4, true)
	if p.id.begins_with("pend_"): var q: Dictionary = p.duplicate(); q.pos = [0, 0, (p.get("pos", [0, 0, 0]) as Array)[2]]; b._gear(p.id, q, P[0] + Vector3(0, .004, -.004), Vector3.ZERO, Vector3.ONE, false, BodyBuilder.CHEST)
static func _belt(b: BodyBuilder, p: Dictionary, lo: float) -> void:
	var t := .315 + _dy(p); var h := .018 * _k(p, 1); var e := lo + .006
	match p.id:
		"chain", "rope":
			if p.id == "chain": _met(b, p)
			else: b.style_slot(p, "burlap", "#a08a60")
			var P := []; for i in 24: var a := TAU * i / 24; P.append(b.torso(t + .012 * cos(a * 3), a, e + .006))
			tube(b, P, [.009, .005] if p.id == "chain" else [.013], [b.tw(t)], 4, true)
			if p.id == "rope": for s: float in [.12, -.1]: b.patch(func(u: float, v: float) -> Vector3: return b.torso(t - v * .22, s + (u - .5) * .1, e + .014), 1, 3, func(_u: float, v: float) -> Array: return b.tw(t - v * .22), true, Vector2(.2, 1))
		"sash":
			b.style_slot(p, "cloth", "#8a1f2b"); b.loft([b.torso_ring(t + .05, e - .004, 0), b.torso_ring(t + .02, e + .008, .1), b.torso_ring(t - .02, e + .006, .2), b.torso_ring(t - .05, e - .002, .3)], 3.0); b.patch(func(u: float, v: float) -> Vector3: var q = b.torso(maxf(t - v * .1, .1), .9 + (u - .5) * .34 * (1 + v * .5), e + .016); return q + Vector3(0, -v * .28, 0), 2, 4, func(_u: float, v: float) -> Array: return [BodyBuilder.HIPS, BodyBuilder.THIGH_R, 1.0 - .5 * v], true, Vector2(.6, 1.4))
		_:
			b.style_slot(p, "leather", "#3a2620"); b.loft([b.torso_ring(t + h, e - .002, 0), b.torso_ring(t + h * .8, e + .006, .02), b.torso_ring(t - h * .8, e + .006, .1), b.torso_ring(t - h, e - .002, .12)], 4.0); var c = b.torso(t, 0, e + .01); b.style("brass", p.get("c2", "#a8803a")); b._box(c, Vector3(.052, .046 * _k(p, 1), .012), b.tw(t)); b.style("plain", "#120e10"); b._box(c + Vector3(0, 0, -.004), Vector3(.03, .026 * _k(p, 1), .008), b.tw(t))
			if p.id == "tools": for i in 5: var a: float = [-.7, -1.25, .7, 1.25, 2.4][i]; var q = b.torso(t - .03, a, e + .022); b.style("leather", Color(p.get("c1", "#3a2620")).lightened(.12)); b._box(q, Vector3(.05, .08, .05), b.tw(t)); b.style(["wood", "brass", "enamel", "brass", "wood"][i], ["#c99a55", "#9aa0a8", "#8a1f2b", "#a8803a", "#6a3a24"][i]); b._box(q + Vector3(0, .06, 0), Vector3(.016, .07, .016), b.tw(t))
static func _arm(b: BodyBuilder, p: Dictionary, s: int) -> void:
	var J = b.joint[BodyBuilder.ARM_L if s < 0 else BodyBuilder.ARM_R]; var u := .55 - _dy(p) * 4; var W = b.arm_w(s, u); var r = (b.arm_r(u) + b.e_arm + .004) * _k(p, 0); var y = b.arm_y(u); var h := _k(p, 1)
	match p.id:
		"armband": b.style_slot(p, "cloth", "#c8452c"); band(b, J, y, r + .003, .075 * h, W); _two(b, p, "cloth", "#efe8cf"); b.patch(func(q: float, v: float) -> Vector3: var a := s * PI / 2 + (q - .5) * .9; return Vector3(J.x + sin(a) * (r + .008), y + (.5 - v) * .045 * h, J.z - cos(a) * (r + .008)), 2, 1, func(_u: float, _v: float) -> Array: return W)
		"rope": b.style_slot(p, "burlap", "#a08a60"); for i in 3: band(b, J, y + (i - 1) * .02 * h, r + .006, .018 * h, W, 7)
		"wrap": b.style_slot(p, "burlap", "#d8ccb0"); for i in 4: band(b, J, y + (i - 1.5) * .032 * h, r + .003 + .003 * (i % 2), .038 * h, W, 7)
		"studs": b.style_slot(p, "leather", "#1c1a20"); band(b, J, y, r + .004, .045 * h, W); b.style("brass", p.get("c2", "#9aa0a8")); for i in 7: var a := TAU * i / 7; _stud(b, Vector3(J.x + sin(a) * (r + .004), y, J.z - cos(a) * (r + .004)), Vector3(sin(a), 0, -cos(a)), .022, W[0])
static func _wrist(b: BodyBuilder, p: Dictionary, s: int) -> void:
	var H = BodyBuilder.HAND_L if s < 0 else BodyBuilder.HAND_R; var J = b.joint[H]; var F0 = H - 1; var sl: float = b.e_cuff; var r = (b.arm_r(1.9) + sl + .004) * _k(p, 0); var y = J.y + .03 + _dy(p); var W := [F0, F0, 1.0]; var h := _k(p, 1)
	match p.id:
		"bangle": _met(b, p); band(b, J, y - .012, r + .008, .012 * h, W, 9, .008)
		"stack": _met(b, p); for i in 4: b.style("brass", p.get("c1", "#c8a048") if i % 2 == 0 else p.get("c2", "#8a1f2b")); band(b, J, y - .014 + i * .013 * h, r + .006 + .002 * (i % 2), .009 * h, W, 9, .006)
		"cuff": b.style_slot(p, "leather", "#3a2620"); band(b, J, y + .02, r + .004, .075 * h, W); b.style("brass", p.get("c2", "#a8803a")); for i in 2: b._box(Vector3(J.x + s * (r + .006), y + .004 + i * .034 * h, J.z), Vector3(.01, .014, .022), W)
		"beads":
			b.style("enamel", p.get("c1", "#c8452c"), null, 0, .6); var P := []; for i in 14: var a := TAU * i / 14; P.append(Vector3(J.x + sin(a) * (r + .004), y - .008, J.z - cos(a) * (r + .004)))
			tube(b, P, [.0085 * h, .003], [W], 5, true)
		"ribbon": b.style_slot(p, "cloth", "#8a1f2b"); band(b, J, y, r + .003, .022 * h, W); for q: float in [-.6, .6]: b.patch(func(u: float, v: float) -> Vector3: return Vector3(J.x + s * (r + .006 + .015 * v), y - v * .11 * h, J.z + (u - .5) * .022 + q * v * .04), 1, 2, func(_u: float, _v: float) -> Array: return W, true)
		_:
			var q: Dictionary = p.duplicate(); q.pos = [0, 0, 0]; b._gear(p.id, q, Vector3(J.x, y, J.z), Vector3(0, -90, 0), Vector3.ONE * (b.arm_r(1.9) + sl + .006) / .036, s < 0, F0)
static func _thigh(b: BodyBuilder, p: Dictionary, s: int) -> void:
	var T = BodyBuilder.THIGH_L if s < 0 else BodyBuilder.THIGH_R; var J = b.joint[T]; var u := .5 - _dy(p) * 4; var W = b.leg_w(s, u); var y = b.leg_y(u); var r = (b.leg_r(u) + b.e_leg + .006) * _k(p, 0); var h := _k(p, 1)
	match p.id:
		"strap": b.style_slot(p, "leather", "#3a2620"); for i in 2: band(b, J, y + (i - .5) * .055 * h, r, .024 * h, W); b.style("brass", p.get("c2", "#a8803a")); b._box(Vector3(J.x + s * r * .5, y + .027 * h, J.z - r * .9), Vector3(.03, .032 * h, .012), W)
		"garter": b.style_slot(p, "cloth", "#8a1f2b"); band(b, J, y, r + .002, .03 * h, W); b.style("lace", p.get("c2", "#efe8cf")); band(b, J, y - .018 * h, r + .008, .026 * h, W, 8, .01)
		"sheath": b.style_slot(p, "leather", "#3a2620"); band(b, J, y + .03, r, .022 * h, W); band(b, J, y - .05, r - .002, .022 * h, W); var c := Vector3(J.x + s * (r + .012), y - .02, J.z); b._box(c, Vector3(.022, .17 * h, .045), W); b.style("wood", p.get("c2", "#6a3a24")); b._box(c + Vector3(0, .12 * h, 0), Vector3(.02, .08 * h, .028), W)
static func _ankle(b: BodyBuilder, p: Dictionary, s: int) -> void:
	var F = BodyBuilder.FOOT_L if s < 0 else BodyBuilder.FOOT_R; var J = b.joint[F]; var y = J.y + .05 + _dy(p); var r = (b.leg_r(1.88) + maxf(b.e_hem, b.e_shaft) + .006) * _k(p, 0); var W := [F - 1, F - 1, 1.0]; var h := _k(p, 1)
	match p.id:
		"bells":
			b.style_slot(p, "leather", "#3a2620"); band(b, J, y, r, .024 * h, W); b.style("brass", p.get("c2", "#c8a048")); for i in 6: var a := TAU * (i + .5) / 6; b._ball(Vector3(J.x + sin(a) * (r + .012), y - .016, J.z - cos(a) * (r + .012)), .012 * h, W[0])
		"chain":
			_met(b, p); var P := []; for i in 16: var a := TAU * i / 16; P.append(Vector3(J.x + sin(a) * (r + .003), y - .012 * cos(a), J.z - cos(a) * (r + .003)))
			tube(b, P, [.007 * h, .0035], [W], 4, true)
		"ribbon": b.style_slot(p, "cloth", "#8a1f2b"); for i in 3: band(b, J, y + i * .04 * h, r + .002 + i * .003, .016 * h, W)
		"weight": b.style_slot(p, "rubber", "#2a2830"); band(b, J, y + .01, r + .016, .06 * h, W, 8, .014); _two(b, p, "cloth", "#c8452c"); band(b, J, y + .01, r + .019, .016 * h, W)
static func _sleeve_mark(b: BodyBuilder, p: Dictionary, s: int) -> void:
	b.style(p.id, p.get("c1", "#8a1f2b"), p.get("c1", "#8a1f2b"), p.get("wear", .1)); var J = b.joint[BodyBuilder.ARM_L if s < 0 else BodyBuilder.ARM_R]; var u := .45 - _dy(p) * 4; var W = b.arm_w(s, u); var r = b.arm_r(u) + b.e_arm + .012; var h := .075 * _k(p, 1); var w := .62 * _k(p, 0)
	b.patch(func(q: float, v: float) -> Vector3: var a := s * PI / 2 + lerpf(w, -w, q); return Vector3(J.x + sin(a) * r, b.arm_y(u) + (.5 - v) * h, J.z - cos(a) * r), 4, 1, func(_u: float, _v: float) -> Array: return W)
static func _ring(b: BodyBuilder, p: Dictionary, s: int, i: int) -> void:
	var g = b.finger(s, i); var W := [g.bone, g.bone, 1.0]; var c: Vector3 = g.at + Vector3(0, -g.len * .27 + _dy(p) * .3, 0); var rx: float = g.rx * 1.3 * _k(p, 0); var rz: float = g.rz * 1.38 * _k(p, 2); var h: float = g.rz * .62 * _k(p, 1); _met(b, p)
	if p.id == "knuckle": h *= 2.6
	for j in (3 if p.id == "coil" else 1): var y := c.y + (j - 1) * h * 1.25 if p.id == "coil" else c.y; b.loft([b.limb_ring(c, y + h * .5, Vector2(rx, rz), 0, W, 0, 6), b.limb_ring(c, y - h * .5, Vector2(rx, rz), 0, W, .1, 6)], 1.0, true, 3)
	var out := c + Vector3(s * rx * .9, 0, 0)
	if p.id == "signet": b.style("brass", p.get("c2", "#c8a048")); b._box(out, Vector3(rx * .5, h * 2.1, rz * 1.35), W)
	if p.id == "stone": b.style("lens", p.get("c2", "#a02030"), null, 0, 1.0); b._ball(out + Vector3(s * rx * .15, 0, 0), rz * .85, g.bone, Vector3(.8, 1.1, 1))
	if p.id == "knuckle": b.style("brass", p.get("c2", "#8a7a5a")); _stud(b, out, Vector3(s, 0, 0), rx * 1.2, g.bone)
static func _face(b: BodyBuilder) -> void:
	var B = BodyBuilder; var o = b.head_c; var cov := Recipe.covered(b.r); var p = b.slot("glasses"); var sh: String = b.slot("m_shell").get("id", "")
	if p.get("id", "") != "":
		var ey = .016 + .007 * (b.f("eye_y_l") + b.f("eye_y_r")); var at = b.face_at(0, ey, .016) if not cov else b._shell_front(sh, Vector3(0, .018, -.128)) * b.hsv + Vector3(0, 0, -.012); b._gear(p.id, p, o + at, Vector3.ZERO, b.hsv * (1.0 if not cov else 1.15), false, B.HEAD)
	for s: int in [-1, 1]:
		p = b.slot("lobe_l" if s < 0 else "lobe_r"); if p.get("id", "") == "": continue
		var at = b.head(.45, PI / 2 * s * 1.06, .008) + Vector3(0, -.034 * b.hs, 0) if not cov else Vector3(s * .128, -.03, .0) * b.hsv; b._gear(p.id, p, o + at, Vector3.ZERO, Vector3.ONE * b.hs, s < 0, B.HEAD)
	if cov: return
	Hair.face(b); var W := [B.HEAD, B.HEAD, 1.0]; p = b.slot("beard")
	if p.get("id", "") != "" and not Hair.BEARDS.has(p.id):
		b.style("hair", p.get("c1", b.r.hair_c)); var k := _k(p, 0); var id: String = p.id; var th := (.012 if id == "chinstrap" else .017) * k; var wide: float = {goatee = .42, mutton = 1.45}.get(id, 1.42); var L: float = {full = .035, long = .16, braided = .05, goatee = .045}.get(id, .008) * _k(p, 1)
		var top := func(a: float) -> float: var d := absf(a); return lerpf(.155, .47, smoothstep(.35, .95, d)) if id != "chinstrap" else lerpf(.09, .45, smoothstep(.5, 1.25, d))
		var parts := [[-wide, wide, 12]] if id != "mutton" else [[-wide, -.62, 4], [.62, wide, 4]]
		for g: Array in parts: b.patch(func(u: float, v: float) -> Vector3: var a: float = lerpf(g[1], g[0], u); var t0: float = top.call(a); var q = b.head(lerpf(t0, 0.0 if id != "chinstrap" else maxf(t0 - .16, 0), minf(v / .7, 1)), a, th * minf(v * 5, 1) * (1 if absf(a) < wide - .1 else .3)); var dn := maxf(v - .7, 0) / .3; return o + Vector3(q.x * (1 - dn * .55), q.y - dn * L * maxf(cos(a * .9), .0), q.z * (1 - dn * .12)), g[2], 7, func(_u: float, _v: float) -> Array: return W, true, Vector2(2, 1.4))
		if id == "braided": for i in 4: b._ball(o + b.head(0, 0, .01) + Vector3(0, -.05 - i * .035, .012), (.022 - i * .003) * k, B.HEAD)
	p = b.slot("stache")
	if p.get("id", "") != "" and not Hair.TACHES.has(p.id):
		b.style("hair", p.get("c1", b.r.hair_c)); var k := _k(p, 0); var y0 = -.046 + .006 * b.f("mouth_y"); var id: String = p.id; var w: float = {pencil = .034, walrus = .046, handlebar = .042, horseshoe = .04}[id] * k; var h: float = {pencil = .007, walrus = .032, handlebar = .014, horseshoe = .014}[id] * _k(p, 1)
		b.patch(func(u: float, v: float) -> Vector3: var x := lerpf(w, -w, u); return o + b.face_at(x, y0 - absf(x) * .28 - v * h * (1 - .45 * pow(absf(x) / w, 2)), .008 + (.011 if id == "walrus" else .007) * sin(v * PI * .8 + .3)), 8, 2, func(_u: float, _v: float) -> Array: return W, true, Vector2(1, .4))
		if id == "handlebar": for s: int in [-1, 1]: var a = o + b.face_at(s * w * .95, y0 - .018, .01); tube(b, [a, a + Vector3(s * .02, .0, .008), a + Vector3(s * .034, .014, .016), a + Vector3(s * .032, .028, .016)], [.007, .006, .004, .0015], [W])
		if id == "horseshoe": for s: int in [-1, 1]: tube(b, [o + b.face_at(s * w * .95, y0 - .014, .006), o + b.face_at(s * w * 1.02, y0 - .045, .006), o + b.face_at(s * w * .9, y0 - .075, .006)], [.008, .008, .006], [W])
