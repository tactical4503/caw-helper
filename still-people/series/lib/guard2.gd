class_name Guard2
extends Person
## The crossing guard, second study. Older, stooped, in a coat he has worn for years. Guard (version one) is approved and stays as it is.
const LOOK := {skin = "#c49c88", hair = "#cfcabd", shirt = "#d8d0bc", pants = "#57534e", shoe = "#241b16", glove = "#bdb39c", cuff = "#7f9484"}
const COAT := "#849a88"; const EDGE := "#5f7365"; const SASH := "#8f5a3a"
func _init() -> void:
	super._init("elbert"); o = LOOK; r.skin = o.skin; r.nails = "#b0a68f"
	r.body = {height = -.40, fat = -.2, muscle = -.6, shoulders = -.35, slope = 1.3, head = .22, neck = -.2, neck_len = -.15, hand = 5.6, wrist = .3, arm_len = .05, chest_w = -.1, chest = -.5, upper_back = 1.7, hips = .0, belly = .15}; B = r.body
	r.face = {ears = .8, jaw = -.1}; F = r.face; _measure()
func finger(s: int, i: int) -> Dictionary: # stuffed work gloves gone soft
	var d := super.finger(s, i); d.rz *= 1.10 if i < 4 else 1.15; d.rx *= 1.55 if i < 4 else 1.25; d.len *= .92 if i < 4 else .84; return d
const CT := [[1.0, .018], [.95, .034], [.88, .040], [.76, .044], [.6, .056], [.44, .070], [.30, .066], [.16, .058]]
func on(t: float, a: float, e: float) -> Vector3: # a point lying on the coat itself, not on the body under it
	for i in range(1, CT.size()): if t >= CT[i][0] or i == CT.size() - 1: return torso(CT[i - 1][0], a, CT[i - 1][1] + e).lerp(torso(CT[i][0], a, CT[i][1] + e), clampf((CT[i - 1][0] - t) / (CT[i - 1][0] - CT[i][0]), 0, 1))
	return torso(t, a, e)
func strap(a0: float, a1: float, t0: float, t1: float, hw: float, n: int, back := false) -> void:
	for i in n:
		var q := []; var ws := []; var m := Vector3.ZERO; for c: Array in [[i, 1], [i + 1, 1], [i + 1, -1], [i, -1]]: var u := float(c[0]) / n; var t: float = lerpf(t0, t1, u) + hw * c[1]; var a := lerpf(a0, a1, u); q.append(on(t, PI - a if back else a, .011)); ws.append(tw(t)); m += q[-1] / 4
		var o2 := Vector3(m.x * .5, 0, 1.0 if back else -1.0).normalized()
		for T: Array in [[0, 1, 2], [0, 2, 3]]:
			if (q[T[2]] - q[T[0]] as Vector3).cross(q[T[1]] - q[T[0]]).dot(o2) < 0: T = [T[0], T[2], T[1]]
			tri(T.map(func(x: int) -> Vector3: return q[x]), [Vector2(.2, .2), Vector2(.3, .2), Vector2(.3, .3)], T.map(func(x: int) -> Array: return ws[x]), m - o2, 0)
func worn(c: String, dark: String, light: String) -> void: paint(c, .05); mottle = [Color(c), Color(dark), Color(light)]
func coat() -> void: worn(COAT, "#6a7d6c", "#a3a78c")
func build() -> Dictionary:
	var W := [HEAD, HEAD, 1.0]; var HB := [HIPS, HIPS, 1.0]; var C := [CHEST, CHEST, 1.0]; var SH := [SPINE, HIPS, .6]
	for s: int in [-1, 1]: # trousers too long for him, bunched on scuffed shoes
		paint(o.pants); pant(s, 0.0, 1.0, .03, .03, 3); pant(s, 1.0, 1.98, .032, .046, 4); var J := joint[FOOT_L if s < 0 else FOOT_R]; var F0 := [FOOT_L if s < 0 else FOOT_R, FOOT_L if s < 0 else FOOT_R, 1.0]; var K := [FOOT_L - 1 if s < 0 else FOOT_R - 1, FOOT_L if s < 0 else FOOT_R, .7]
		for i in 2: loft([limb_ring(J, J.y + .075 - i * .035, Vector2(.074, .082), 0, K, 0), limb_ring(J, J.y + .040 - i * .035, Vector2(.090, .100), -.006, K, .2)], 1.0, true, 3)
		paint(o.shoe, .2); lump(Vector3(J.x, .050, -.06), Vector3(.056, .050, .135), Basis.IDENTITY, F0, 8, 5); box(Vector3(J.x, .010, -.05), Vector3(.108, .02, .27), F0)
	# a straight, shapeless mackintosh: no waist, no flare
	coat(); var R := []; for q: Array in [[1.0, .018], [.95, .034], [.88, .040], [.76, .044], [.6, .056], [.44, .070], [.30, .066], [.16, .058]]: R.append(torso_ring(q[0], q[1], q[0]))
	loft(R, 2.0, true, 1); var hem := joint[SHIN_L].y + .02; var top := ty(.20); var A := [[top, .205, .182], [lerpf(top, hem, .35), .214, .190], [lerpf(top, hem, .7), .222, .196], [hem, .226, .200]]
	loft(A.map(func(q: Array) -> Ring: return limb_ring(Vector3.ZERO, q[0], Vector2(q[1], q[2]), 0, HB, q[0], 14)), 2.0, true, 2)
	var sk := func(y: float, x: float, e: float, back := 1.0) -> Vector3: var u := clampf(inverse_lerp(top, hem, y), 0, 1); var a := lerpf(.205, .226, u); return Vector3(x, y, -back * (lerpf(.182, .200, u) * sqrt(maxf(1 - pow(x / a, 2), 0)) + e))
	worn("#66745f", "#4f5a4b", "#7d7a62"); var lo := lerpf(top, hem, .84); for i in 14: # road dirt round the hem
		var g0 := ang(i, 14); var g1 := ang(i + 1, 14)
		var pt := func(g: float, y: float, e: float) -> Vector3: var u := inverse_lerp(top, hem, y); return Vector3(sin(g) * (lerpf(.205, .226, u) + e), y, -cos(g) * (lerpf(.182, .200, u) + e))
		var j0 := .018 * sin(i * 2.7); var j1 := .018 * sin((i + 1) % 14 * 2.7); face4([pt.call(g0, lo + j0, .004), pt.call(g1, lo + j1, .004), pt.call(g1, hem - .002, .005), pt.call(g0, hem - .002, .005)], Vector3(sin(g0 + .2), 0, -cos(g0 + .2)), HB)
	paint("#2c302b"); face4([sk.call(lerpf(top, hem, .55), .030, .007), sk.call(lerpf(top, hem, .55), .034, .007), sk.call(hem, .072, .008), sk.call(hem, .004, .008)], Vector3(0, 0, -1), HB); face4([sk.call(lerpf(top, hem, .5), -.004, .007, -1.0), sk.call(lerpf(top, hem, .5), .004, .007, -1.0), sk.call(hem, .024, .008, -1.0), sk.call(hem, -.024, .008, -1.0)], Vector3(0, 0, 1), HB) # it hangs open below, with a vent behind
	paint(EDGE); for i in 5: var t0 := .93 - i * .155; face4([torso(t0, .13, .062), torso(t0, .17, .062), torso(t0 - .155, .17, .076), torso(t0 - .155, .13, .076)], Vector3(0, 0, -1), C if i < 2 else SH)
	for q: Array in [[.80, "#4a4238"], [.64, "#4a4238"], [.34, "#8a7f68"]]: paint(q[1], .3); lump(torso(q[0], .02, .070), Vector3(.015, .015, .007), Basis.IDENTITY, C if q[0] > .6 else SH, 7, 3) # one missing, one that does not match
	paint("#c8bfa8"); rod(torso(.50, .0, .080), torso(.475, .03, .080), .0018, SH)
	worn("#7a907e", "#647566", "#969a80"); for s: int in [-1, 1]: # a man's collar and lapels, lying unevenly
		var a := torso(1.0, s * .30, .040); var b2 := torso(.985, s * 1.5, .055); var c := torso(.90, s * 1.15, .070); var d := torso(.865, s * .62, .080); var e2 := torso(.72 - .02 * s, s * .10, .076); face4([a, b2, c, d], Vector3(s * .3, .5, -1).normalized(), C); face4([a, d, torso(.84, s * .50, .078), e2], Vector3(s * .2, .2, -1).normalized(), C)
	loft([torso_ring(1.01, .020, 0), torso_ring(.985, .050, .1), torso_ring(.955, .052, .2)], 1.0)
	for s: int in [-1, 1]: # pockets pulled out of shape
		var y := lerpf(top, hem, .16) - .012 * s; coat(); var px := s * .125; var q := [sk.call(y, px - .050, .010), sk.call(y - .010 * s, px + .050, .010), sk.call(y - .125, px + .054, .022), sk.call(y - .125, px - .054, .022)]; face4(q, Vector3(s * .4, 0, -1).normalized(), HB); paint(EDGE); rod(q[0], q[1], .0035, HB); rod(q[1], q[2], .0022, HB); rod(q[2], q[3], .0022, HB); rod(q[3], q[0], .0022, HB)
	# the patrol sash, gone the colour of rust, over a belt he does not pull tight
	worn(SASH, "#6e402a", "#a67a54"); strap(-1.05, 1.0, .90, .20, .036, 18); strap(-1.05, 1.0, .90, .20, .036, 18, true)
	loft([torso_ring(.185, .098, 0), torso_ring(.115, .100, .2)], 2.0); paint("#8f8466", .4); box(torso(.150, .08, .108), Vector3(.05, .040, .01), HB, Basis(Vector3.BACK, .12)); lump(torso(.70, .34, .080), Vector3(.022, .026, .006), Basis.IDENTITY, C, 8, 3)
	paint(o.skin); var nj := joint[NECK]; loft([limb_ring(nj, joint[HEAD].y + .05, Vector2(.050, .055), -.010, [HEAD, NECK, .7], 0), limb_ring(nj, nj.y - .03, Vector2(.056, .062), 0, [CHEST, NECK, .9], .2)], 1.5)
	for s: int in [-1, 1]:
		coat(); sleeve(s, 0.0, 1.0, .036, .034, 3); sleeve(s, 1.0, 1.86, .034, .040, 3, false); lump(joint[ARM_L if s < 0 else ARM_R] + Vector3(-s * .018, .004, .006), Vector3(.074, .076, .086), Basis.IDENTITY, [ARM_L if s < 0 else ARM_R, CHEST, .55], 8, 5); paint(EDGE); sleeve(s, 1.80, 1.90, .044, .046, 1, false)
		var H := HAND_L if s < 0 else HAND_R; var HH := [H, H, 1.0]; var FO := [H - 1, H - 1, 1.0]; var f0 := finger(s, 0); var w: float = f0.w; var th: float = f0.th; var q: float = f0.q; var J := joint[H]
		_hands = true; worn(o.glove, "#978c74", "#cfc6ae"); _hand(s); _hands = false
		worn(o.glove, "#978c74", "#cfc6ae"); lump(J + Vector3(0, -.050 * q, 0), Vector3(th * 1.45, .050 * q, w * 1.06), Basis.IDENTITY, HH, 9, 6) # wadding in the palm
		loft([limb_ring(J, J.y + .085, Vector2(.048, .052), 0, FO, 0, 9), limb_ring(J, J.y + .060, Vector2(.060, .066), 0, FO, .1, 9), limb_ring(J, J.y + .020, Vector2(.066, .074), 0, [H - 1, H, .6], .2, 9), limb_ring(J, J.y - .03, Vector2(th * 1.05, w * .74), 0, HH, .3, 9)], 1.0, true, 1) # slack at the wrist
		worn("#a89e88", "#8c826c", "#b5ac96"); lump(J + Vector3(-s * th * .60, -.056 * q, w * .10), Vector3(th * .94, .032 * q, w * .80), Basis.IDENTITY, HH, 9, 5) # a palm grey from other people's sleeves
		paint("#6e6452"); for i in 3: var z := (i - 1) * w * .5; tube([Vector3(J.x + s * th * 1.44, J.y - .038 * q, z * .8), Vector3(J.x + s * th * 1.46, J.y - .056 * q, z), Vector3(J.x + s * th * 1.18, J.y - .078 * q, z * 1.05)], .0045, HH, 4)
	paint("#a89f8a"); var wp := torso(.56, -.24, .090); tube([torso(.99, -.6, .050), torso(.80, -.46, .080), wp + Vector3(0, .02, 0)], .0032, C, 4); tube([torso(.99, .5, .050), torso(.80, .12, .082), wp + Vector3(0, .02, 0)], .0032, C, 4); paint("#8d897f", .5); lump(wp, Vector3(.016, .016, .011), Basis.IDENTITY, C, 8, 4); box(wp + Vector3(.02, .008, 0), Vector3(.026, .010, .012), C)
	var k0 = hs; hs *= .68; _face(W); hs = k0; _old(W); return _mesh()
func _old(W: Array) -> void:
	var hc := head_c; var fz := func(x: float, y: float, e: float) -> Vector3: return hc + face_at(x, y, .004 + e)
	var shade := "#a67d72"; var deep := "#80594e"
	for s: int in [-1, 1]:
		var yw := Basis(Vector3.UP, deg_to_rad(-s * 12)); var yo := Basis(Vector3.UP, deg_to_rad(-s * 26))
		paint(shade); disc(fz.call(s * .041, .006, .0062), .027, .012, W, yw * Basis(Vector3.BACK, deg_to_rad(-s * 10)), 8) # tired hollows under the eyes
		paint("#cda48f"); lump(fz.call(s * .042, .0335, .0085), Vector3(.0275, .0105, .010), yw * Basis(Vector3.BACK, deg_to_rad(-s * 17)), W, 8, 4) # lids that have come down at the outside
		paint(deep); tube([fz.call(s * .018, .006, .010), fz.call(s * .040, .002, .010), fz.call(s * .064, .006, .009)], .0016, W, 4)
		paint("#c6c0b0"); lump(fz.call(s * .040, .058, .010), Vector3(.031, .0085, .012), yw * Basis(Vector3.BACK, deg_to_rad(-s * 21)), W, 7, 4)
		paint("#bf9581"); lump(fz.call(s * .053, -.054, -.010), Vector3(.030, .046, .0135), yo, W, 8, 6) # the cheek has slipped
		paint(deep); tube([fz.call(s * .022, -.026, .008), fz.call(s * .037, -.050, .012), fz.call(s * .040, -.078, .010)], .0020, W, 4); tube([fz.call(s * .070, .030, .002), fz.call(s * .080, .020, .002)], .0014, W, 4); tube([fz.call(s * .070, .022, .002), fz.call(s * .079, .008, .002)], .0014, W, 4)
		tube([fz.call(s * .016, -.0665, .0095), fz.call(s * .029, -.071, .009), fz.call(s * .034, -.079, .008)], .0026, W, 4) # the corners of his mouth
	paint(deep); for i in 2: tube([fz.call(-.040, .080 - i * .011, .003), fz.call(0, .084 - i * .011, .004), fz.call(.040, .080 - i * .011, .003)], .0014, W, 4)
	paint("#cf9684"); lump(fz.call(0, -.030, .034), Vector3(.0185, .014, .016), Basis.IDENTITY, W, 7, 5); paint("#bd927e"); lump(hc + Vector3(0, -.112, -.045) * hsv, Vector3(.040, .020, .045), Basis.IDENTITY, W, 7, 4)
	paint("#b9b4a6"); lump(hc + Vector3(0, .028, .070) * hsv, Vector3(.090, .056, .046) * hs, Basis.IDENTITY, W, 9, 4) # what hair he has left
	worn("#a59d86", "#847b66", "#b8b098"); lump(hc + Vector3(.006, .158, .012), Vector3(.150, .034, .158), Basis(Vector3.RIGHT, .14) * Basis(Vector3.BACK, .08), W, 12, 4); loft([ring(_cir(hc + Vector3(0, 0, .008), .134, .156, 12), W, 0), ring(_cir(hc + Vector3(0, 0, .008), .127, .088, 12), W, .1)], 1.0, true, 0) # a cap that has lost its wire
	worn(SASH, "#6e402a", "#a67a54"); loft([ring(_cir(hc + Vector3(0, 0, .008), .133, .112, 12), W, 0), ring(_cir(hc + Vector3(0, 0, .008), .131, .088, 12), W, .1)], 1.0, true, 0); paint("#2a2420", .35); lump(hc + Vector3(0, .092, -.124), Vector3(.080, .007, .040), Basis(Vector3.RIGHT, .02), W, 10, 3); paint("#8f8466", .5); lump(hc + Vector3(.004, .128, -.130), Vector3(.014, .017, .006), Basis.IDENTITY, W, 8, 3)
static func rest(m: Actor3) -> Dictionary: # bent from the shoulders, looking up from under the cap, hands heavy
	var J := m.J; var P := {hips = J[0] + Vector3(.012, -.030, .035), hb = Basis(Vector3.BACK, .025), spine = Vector3(11, 0, 2), chest = Vector3(18, 0, -3), neck = Vector3(13, 0, 0), head = Vector3(-32, 0, 7), foot_l = {p = Vector3(-.105, J[13].y, .03), b = Basis(Vector3.UP, .20)}, foot_r = {p = Vector3(.095, J[13].y, -.05), b = Basis(Vector3.UP, -.10)}}
	for s: int in [-1, 1]: P["hand_l" if s < 0 else "hand_r"] = {p = Vector3(s * .30, J[7].y - .06 + .015 * s, -.15), f = Vector3(-s * .02, -1, -.12), n = Vector3(-s, 0, .25), pole = Vector3(s * .6, -.2, .8), fist = "hold"}
	return P
