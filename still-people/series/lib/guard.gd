class_name Guard
extends Person
## The crossing guard. Slight, neat and seventy, with hands the size of trays. Approved design.
const LOOK := {skin = "#e2a68c", hair = "#e6e2d8", shirt = "#f0eade", pants = "#6e6a68", shoe = "#17110f", glove = "#d6d0c0", cuff = "#8fc4a8"}
const COAT := "#8cc8ab"; const SASH := "#e8701c"
func _init() -> void:
	super._init("elbert"); o = LOOK; r.skin = o.skin; r.nails = "#e4dfd2"
	r.body = {height = -.55, fat = -.35, muscle = -.5, shoulders = -.55, slope = .8, head = .10, neck = -.35, neck_len = .25, hand = 6.2, wrist = -.2, arm_len = -.10, chest_w = -.2, upper_back = .5, hips = -.1}; B = r.body; _measure()
func finger(s: int, i: int) -> Dictionary: # soft, padded, close together
	var d := super.finger(s, i); d.rz *= 1.14 if i < 4 else 1.35; d.rx *= 1.5; return d
func build() -> Dictionary:
	var W := [HEAD, HEAD, 1.0]; var HB := [HIPS, HIPS, 1.0]; var C := [CHEST, CHEST, 1.0]
	# trousers and polished shoes
	for s: int in [-1, 1]:
		paint(o.pants); pant(s, 0.0, 1.0, .02, .016, 2); pant(s, 1.0, 1.95, .018, .03, 2)
		var J := joint[FOOT_L if s < 0 else FOOT_R]; var F0 := [FOOT_L if s < 0 else FOOT_R, FOOT_L if s < 0 else FOOT_R, 1.0]; paint(o.shoe, .8); lump(Vector3(J.x, .052, -.06), Vector3(.052, .048, .13), Basis.IDENTITY, F0, 8, 5); box(Vector3(J.x, .010, -.05), Vector3(.10, .02, .26), F0)
	# the raincoat: buttoned to the neck, a full stiff skirt to below the knee
	paint(COAT, .35); var R := []; for q: Array in [[1.0, .016], [.95, .030], [.88, .034], [.76, .034], [.6, .036], [.44, .040], [.30, .046], [.16, .060]]: R.append(torso_ring(q[0], q[1], q[0]))
	loft(R, 2.0, true, 1); var knee := joint[SHIN_L].y
	loft([[ty(.20), .182, .160], [ty(.02), .215, .185], [lerpf(ty(.02), knee, .55), .252, .218], [knee - .09, .292, .250]].map(func(q: Array) -> Ring: return limb_ring(Vector3.ZERO, q[0], Vector2(q[1], q[2]), 0, HB, q[0], 12)), 2.0, true, 2)
	var fr := func(y: float, x: float, e: float) -> Vector3: # a point on the front of the skirt
		var u := clampf(inverse_lerp(ty(.20), knee - .09, y), 0, 1); var a := lerpf(.182, .292, u); var d := lerpf(.160, .250, u); return Vector3(x, y, -d * sqrt(maxf(1 - pow(x / a, 2), 0)) - e)
	paint("#6fae92", .35) # the edge where it closes
	for i in 5: var t0 := .97 - i * .16; face4([torso(t0, .10, .040), torso(t0, .16, .040), torso(t0 - .16, .16, .046), torso(t0 - .16, .10, .046)], Vector3(0, 0, -1), C if i < 2 else [SPINE, HIPS, .6])
	var yl := ty(.17); for i in 4: var y0 := lerpf(yl, knee - .09, i / 4.0); var y1 := lerpf(yl, knee - .09, (i + 1) / 4.0); face4([fr.call(y0, .024, .012), fr.call(y0, .036, .012), fr.call(y1, .036, .010), fr.call(y1, .024, .010)], Vector3(0, 0, -1), HB)
	paint("#f0ead8", .5); for i in 4: lump(torso(.86 - i * .17, 0, .042), Vector3(.0125, .0125, .007), Basis.IDENTITY, C if i < 2 else [SPINE, HIPS, .6], 7, 3)
	for i in 2: lump(fr.call(lerpf(yl, knee, .18 + i * .30), 0, .008), Vector3(.0125, .0125, .007), Basis.IDENTITY, HB, 7, 3)
	paint("#74b395", .35); loft([torso_ring(1.0, .020, 0), torso_ring(.975, .046, .1), torso_ring(.915, .062, .2), torso_ring(.905, .046, .25)], 1.5) # a flat round collar, the same all the way round
	paint("#4f8a72"); face4([torso(.995, -.10, .050), torso(.995, .10, .050), torso(.905, .02, .068), torso(.905, -.02, .068)], Vector3(0, .3, -1).normalized(), C)
	for s: int in [-1, 1]: face4([fr.call(yl - .12, s * .09, .012), fr.call(yl - .12, s * .16, .012), fr.call(yl - .15, s * .165, .012), fr.call(yl - .15, s * .09, .012)], Vector3(s * .3, 0, -1).normalized(), HB)
	# sash and belt
	paint(SASH, .15); var P := range(11).map(func(i: int) -> Array: var u := i / 10.0; return [lerpf(.90, .22, u), lerpf(-.95, .95, u)])
	for i in 10:
		var a: Array = P[i]; var b2: Array = P[i + 1]; var w := C if i < 5 else [SPINE, HIPS, .6]; face4([torso(a[0] + .035, a[1], .052), torso(a[0] - .045, a[1] - .05, .052), torso(b2[0] - .045, b2[1] - .05, .056), torso(b2[0] + .035, b2[1], .056)], Vector3(a[1] * .5, .1, -1).normalized(), w)
		face4([torso(a[0] + .035, PI - a[1], .052), torso(a[0] - .045, PI - a[1], .052), torso(b2[0] - .045, PI - b2[1], .056), torso(b2[0] + .035, PI - b2[1], .056)], Vector3(a[1] * .5, .1, 1).normalized(), w)
	loft([torso_ring(.265, .064, 0), torso_ring(.185, .072, .2)], 2.0); paint("#e8dcb0", .8); box(torso(.225, 0, .078), Vector3(.05, .044, .01), HB); lump(torso(.70, .10, .060), Vector3(.021, .025, .006), Basis.IDENTITY, C, 8, 3)
	# neck, sleeves, hands
	paint(o.skin); var nj := joint[NECK]; loft([limb_ring(nj, joint[HEAD].y + .04, Vector2(.046, .050), -.008, [HEAD, NECK, .7], 0), limb_ring(nj, nj.y - .03, Vector2(.052, .056), 0, [CHEST, NECK, .9], .2)], 1.5)
	for s: int in [-1, 1]:
		paint(COAT, .35); sleeve(s, 0.0, 1.0, .026, .024, 2); sleeve(s, 1.0, 1.80, .024, .034, 2, false); lump(joint[ARM_L if s < 0 else ARM_R] + Vector3(-s * .014, .012, 0), Vector3(.066, .066, .074), Basis.IDENTITY, [ARM_L if s < 0 else ARM_R, CHEST, .6], 7, 4); paint("#6fae92", .35); sleeve(s, 1.74, 1.86, .036, .040, 1, false)
		_hands = true; paint(o.glove); _hand(s); _hands = false
		var H := HAND_L if s < 0 else HAND_R; var HH := [H, H, 1.0]; var f0 := finger(s, 0); var w: float = f0.w; var th: float = f0.th; var J := joint[H]
		paint(o.glove); loft([limb_ring(J, J.y + .085, Vector2(.050, .058), 0, [H - 1, H - 1, 1.0], 0), limb_ring(J, J.y - .02, Vector2(th * .95, w * .72), 0, HH, .3)], 1.0) # the wrist of the glove
		paint("#8f887a"); for i in 3: var z := (i - 1) * w * .5; rod(Vector3(J.x + s * th * .98, J.y - .055 * f0.q, z), Vector3(J.x + s * th * .86, J.y - .088 * f0.q, z * 1.05), .004, HH) # three stitched lines on the back
	# a whistle he has never blown
	paint("#efe8d4"); var wp := torso(.60, -.20, .070); tube([torso(.99, -.55, .045), torso(.82, -.42, .062), wp + Vector3(0, .02, 0)], .0035, C, 4); tube([torso(.99, .55, .045), torso(.82, .20, .064), wp + Vector3(0, .02, 0)], .0035, C, 4); paint("#b8b4ac", .9); lump(wp, Vector3(.016, .016, .011), Basis.IDENTITY, C, 8, 4); box(wp + Vector3(.02, .008, 0), Vector3(.026, .010, .012), C)
	_face(W); _old(W); return _mesh()
func _old(W: Array) -> void: # white brows lifted in the middle, a peaked cap, pink cheeks
	var hc := head_c; var fz := func(x: float, y: float, e: float) -> Vector3: return hc + face_at(x, y, .004 + e)
	for s: int in [-1, 1]:
		paint("#f2eee4"); box(fz.call(s * .041, .052, .008), Vector3(.054, .015, .016), W, Basis(Vector3.UP, deg_to_rad(-s * 12)) * Basis(Vector3.BACK, deg_to_rad(-s * 17)))
		paint("#dc8674"); disc(fz.call(s * .056, -.026, .005), .018, .014, W, Basis(Vector3.UP, deg_to_rad(-s * 22)), 7)
		paint("#c08470"); rod(fz.call(s * .030, -.030, .003), fz.call(s * .046, -.062, .002), .0022, W); rod(fz.call(s * .024, .002, .004), fz.call(s * .055, .000, .003), .0018, W)
	paint("#f0eade"); lump(hc + Vector3(0, .128, .008), Vector3(.128, .034, .140), Basis(Vector3.RIGHT, .10), W, 12, 4); loft([ring(_cir(hc, .110, .118, 12), W, 0), ring(_cir(hc, .112, .084, 12), W, .1)], 1.0, true, 0)
	paint(SASH, .2); loft([ring(_cir(hc, .114, .100, 12), W, 0), ring(_cir(hc, .115, .084, 12), W, .1)], 1.0, true, 0); paint("#17110f", .9); lump(hc + Vector3(0, .078, -.128), Vector3(.082, .007, .052), Basis(Vector3.RIGHT, -.28), W, 10, 3); paint("#e8dcb0", .8); lump(hc + Vector3(0, .112, -.118), Vector3(.016, .019, .006), Basis.IDENTITY, W, 8, 3)
static func rest(m: Actor3) -> Dictionary: # how he stands when nobody is crossing
	var J := m.J; var P := {hips = J[0] + Vector3(0, -.006, 0), spine = Vector3(3, 0, 0), chest = Vector3(5, 0, 0), neck = Vector3(6, 0, 0), head = Vector3(-10, 0, 0)}
	for s: int in [-1, 1]: P["hand_l" if s < 0 else "hand_r"] = {p = Vector3(s * .40, J[7].y + .02, -.05), f = Vector3(s * .05, -1, -.10), n = Vector3(-s, 0, 0), pole = Vector3(s * .8, -.3, .6), fist = "relax"}
	return P
