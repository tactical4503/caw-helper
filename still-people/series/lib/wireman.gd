class_name Wireman
extends Figure
## WIREMAN, from the approved reference: "Wireman in the Narrow Hallway" and the five-view sheet.
## Cream mask laced on with green wire, the II mark, cable for hair, wire sewn through skin, terminal block on the breastbone, knife switch in the right hand.
var hair := []           # [local offset from head, direction, length, radius]
var trail := []          # [bone, offset, direction, length, radius]
static func recipe() -> Dictionary:
	var q := Recipe.blank(); q.skin = "#b08674"
	q.body = {height = 2.75, leg_len = -.6, torso_len = .35, shoulders = 2.5, muscle = 1.9, chest = 1.6, upper_back = 1.3, waist = 1.0, belly = .15, hips = .5, neck = 2.6, neck_len = -.75, upper_arm = 1.7, forearm = 2.4, wrist = 3.0, hand = 1.9, fingers = -.1, arm_len = .55, thigh = 1.9, calf = 1.8, knee = 2.0, ankle = 2.5, head = .15, chest_w = .8, slope = .6, seat = .4}
	return q
func _init() -> void: super._init(recipe()); flat = .3
func _measure() -> void:
	super._measure()
	for q: Array in [[2, 1.1, 1.1, 1.1], [3, 1.15, 1.2, 1.2], [4, 1.32, 1.35, 1.4], [5, 1.24, 1.42, 1.45], [6, 1.08, 1.5, 1.45], [7, 1.25, 1.7, 1.6], [8, 1.5, 1.4, 1.5]]: for i in 3: _t[q[0]][i + 1] *= q[i + 1]
func skin() -> void: style("skin", r.skin, "#8a5a56", .1, .12); mottle = [Color("#b58a76"), Color("#94686a"), Color("#c0a070")]
func scar(P: Array, w: Array) -> void: paint("#7a3a38", .2); tube(P, .004, w, 4); paint("#5a2428"); for i in P.size() - 1: var m: Vector3 = (P[i] + P[i + 1]) / 2; var d: Vector3 = (P[i + 1] - P[i]).normalized().cross(Vector3(0, 0, 1)).normalized() * .016; rod(m - d, m + d, .0025, w)
func stitch(a: Vector3, b: Vector3, out: Vector3, rad: float, w: Array) -> void: # one loop of wire sewn through him, with the sore places where it goes in
	paint("#1d6a2c" if int(a.y * 60) % 3 else "#174f24", .45); tube(arc(a, b, out, 8), rad, w, 6); paint("#6a3436", .1); for p: Vector3 in [a, b]: lump(p, Vector3.ONE * rad * 1.45, Basis.IDENTITY, w, 6, 3)
func build() -> Dictionary:
	var W := [HEAD, HEAD, 1.0]; skin(); var R := []; for t: float in [1.0, .965, .92, .86, .76, .68, .6, .52, .44, .36, .28, .18]: R.append(torso_ring(t, 0, t * 1.5))
	loft(R, 2.0, true, 1); var nj := joint[NECK]; loft([limb_ring(nj, joint[HEAD].y + .08, Vector2(.12, .13), -.01, [HEAD, NECK, .6], 0, 10), limb_ring(nj, nj.y - .06, Vector2(.2, .19), .01, [CHEST, NECK, .9], .3, 10)], 2)
	for s: int in [-1, 1]:
		var S := joint[ARM_L if s < 0 else ARM_R]; var A := ARM_L if s < 0 else ARM_R; var F0 := FORE_L if s < 0 else FORE_R; var cx := absf(S.x); var AA := [A, A, 1.0]; var FF := [F0, F0, 1.0]
		var on := func(t: float, a: float, sink: float) -> Vector3: return torso(t, a, -sink)
		skin(); sleeve(s, 0.0, 2.0, 0, 0, 9); lump(on.call(.81, s * .50, .075), Vector3(.135, .165, .115), Basis(Vector3.BACK, deg_to_rad(s * 66)), [CHEST, A, .94], 12, 7)
		lump(S + Vector3(-s * .03, .015, 0), Vector3(.165, .185, .175), Basis(Vector3.BACK, deg_to_rad(s * 18)), [A, CHEST, .6], 12, 7); lump(Vector3(s * cx * .42, S.y + .08, .045), Vector3(.095, cx * .6, .13), Basis(Vector3.BACK, deg_to_rad(s * 58)), [CHEST, A, .88], 12, 7)
		lump(on.call(.66, s * 1.75, .08), Vector3(.11, .22, .14), Basis(Vector3.BACK, deg_to_rad(-s * 12)), [CHEST, SPINE, .85], 10, 6); lump(on.call(.78, s * 2.55, .07), Vector3(.13, .17, .10), Basis(Vector3.BACK, deg_to_rad(s * 30)), [CHEST, A, .85], 10, 5)
		lump(S + Vector3(0, -up_len * .56, -.045), Vector3(.105, .165, .095), Basis.IDENTITY, AA, 10, 6); lump(S + Vector3(s * .025, -up_len * .5, .06), Vector3(.10, .19, .09), Basis.IDENTITY, AA, 10, 6)
		lump(joint[F0] + Vector3(s * .02, -fore_len * .26, -.01), Vector3(.115, .18, .118), Basis(Vector3.BACK, deg_to_rad(s * 6)), FF, 10, 7); lump(joint[F0] + Vector3(0, .0, .03), Vector3(.085, .08, .075), Basis.IDENTITY, [F0, A, .5], 8, 5)
		for i in 4: lump(on.call(.27 + .095 * i, s * .24, .02), Vector3(.075, .046, .045), Basis.IDENTITY, [SPINE, CHEST, .85 - .2 * i], 8, 5)
		for i in 3: lump(on.call(.36 + .09 * i, s * .85, .025), Vector3(.06, .035, .05), Basis(Vector3.BACK, deg_to_rad(s * 25)), [SPINE, CHEST, .7 - .2 * i], 8, 4)
		skin(); _hand(s); var hj := joint[HAND_L if s < 0 else HAND_R]; var HH := [HAND_L if s < 0 else HAND_R, HAND_L if s < 0 else HAND_R, 1.0]; stitch(hj + Vector3(s * .036, .02, -.02), hj + Vector3(s * .034, -.10, .012), Vector3(s * .045, 0, -.01), .0085, HH); stitch(hj + Vector3(s * .034, .05, .03), hj + Vector3(s * .034, -.07, .04), Vector3(s * .035, 0, .015), .007, HH); paint("#8c6060"); # veins on the forearm
		for i in 3: tube(range(6).map(func(j: int) -> Vector3: var u := 1.15 + j * .15; var a := -.6 + i * .55 + .25 * sin(j * 1.7 + i * 2.1); var q := arm_r(u) + (.028 if u < 1.6 else .004); return Vector3(S.x + sin(a) * q, arm_y(u), S.z - cos(a) * q)), .0045, FF, 4)
		# wire through the arms, as on the reference: shoulder, biceps, elbow, forearm
		var ar := func(u: float, a: float, e: float) -> Vector3: var q := arm_r(u) + e; return Vector3(S.x + s * sin(a) * q, arm_y(u), S.z - cos(a) * q)
		for q: Array in [[-.22, .5, .02, 1.1, .075, .013], [.02, .9, .34, 1.35, .05, .012], [.18, .55, .5, .8, .05, .011], [.42, .2, .74, .5, .045, .010], [.55, .35, .86, .6, .045, .010]]: stitch(ar.call(q[0], q[1], .055), ar.call(q[2], q[3], .055), Vector3(s * .6, .25, -.8).normalized() * q[4] * 1.5, q[5], AA)
		for q: Array in [[1.08, .5, 1.36, .9, .06, .012], [1.12, .1, 1.4, .35, .055, .010], [1.35, 1.0, 1.72, .7, .06, .010], [1.5, .15, 1.78, .3, .04, .009]]: stitch(ar.call(q[0], q[1], .05 if q[0] < 1.4 else .02), ar.call(q[2], q[3], .04 if q[2] < 1.6 else .006), Vector3(s * .6, .1, -.8).normalized() * q[4] * 1.4, q[5], FF)
		stitch(on.call(.95, s * .7, 0) + Vector3(0, .06, 0), on.call(.84, s * 1.0, -.05), Vector3(s * .2, .1, -.1), .014, [CHEST, A, .8])
		# the pair that crosses the chest to the terminal block
		for i in 2: var P := range(9).map(func(j: int) -> Vector3: var u := j / 8.0; return on.call(.70 - .035 * i - .05 * sin(u * PI) + .05 * u, s * lerpf(.10, 1.0, u), -.045 - .02 * sin(u * PI)));paint("#1d6a2c", .45); tube(P, .013, [CHEST, CHEST, 1.0], 6); paint("#6a3436", .1); lump(P[8], Vector3.ONE * .026, Basis.IDENTITY, [CHEST, CHEST, 1.0], 6, 3)
		# trousers and boots
		paint("#332c2e", 0.0, "denim"); _s.c2 = Color("#1c181a"); pant(s, 0.0, 1.0, .03, .03, 5); pant(s, .98, 1.9, .03, .055, 4); _puff = 0
		var J := joint[FOOT_L if s < 0 else FOOT_R]; var B0 := [FOOT_L if s < 0 else FOOT_R, FOOT_L if s < 0 else FOOT_R, 1.0]; paint("#1c1614", .55); loft([limb_ring(J, .30, Vector2(.10, .12), .01, [FOOT_L - 1 if s < 0 else FOOT_R - 1, FOOT_L if s < 0 else FOOT_R, .6], 0, 10), limb_ring(J, .17, Vector2(.105, .13), 0, B0, .2, 10), limb_ring(J, .09, Vector2(.11, .16), -.03, B0, .3, 10)], 2, true, 1); lump(Vector3(J.x, .085, -.19), Vector3(.115, .085, .17), Basis.IDENTITY, B0, 10, 5); paint("#0e0a0a"); box(Vector3(J.x, .022, -.09), Vector3(.225, .044, .50), B0); paint("#5a4c40"); for i in 4: rod(Vector3(J.x - .045, .15 + i * .035, -.145 + i * .012), Vector3(J.x + .045, .165 + i * .035, -.145 + i * .012), .005, B0)
	var HB := [HIPS, HIPS, 1.0]; paint("#332c2e", 0.0, "denim"); _s.c2 = Color("#1c181a"); loft([torso_ring(.24, .02, 0), torso_ring(.12, .03, .3), torso_ring(-.02, .03, .6)], 2.0, true, 2)
	paint("#3a2418", .3); loft([torso_ring(.255, .035, 0), torso_ring(.185, .04, .2)], 3.0); paint("#9a7a48", .7); var bk := torso(.22, 0, .05); for b2: Array in [[Vector3(-.045, 0, 0), Vector3(.012, .085, .014)], [Vector3(.045, 0, 0), Vector3(.012, .085, .014)], [Vector3(0, .037, 0), Vector3(.1, .012, .014)], [Vector3(0, -.037, 0), Vector3(.1, .012, .014)]]: box(bk + b2[0], b2[1], HB)
	paint("#4a3020", .15); var pc := torso(.10, -.95, .08); box(pc, Vector3(.19, .22, .10), HB, Basis(Vector3.UP, .75)); paint("#3a2418", .15); box(pc + Vector3(-.01, .06, -.012), Vector3(.20, .11, .115), HB, Basis(Vector3.UP, .75))
	paint("#d8cca8", .35); var tb := torso(.70, 0, .055); box(tb, Vector3(.085, .13, .035), [CHEST, CHEST, 1.0]); paint("#4a443c", .8); for i in 3: for s: int in [-1, 1]: lump(tb + Vector3(s * .02, .038 - i * .038, -.018), Vector3(.0125, .0125, .008), Basis.IDENTITY, [CHEST, CHEST, 1.0], 6, 3)
	scar([torso(.86, -.12, .012), torso(.85, -.3, .02), torso(.86, -.5, .03), torso(.89, -.72, .03)], [CHEST, CHEST, 1.0]); scar([Vector3(joint[THIGH_R].x + .03, joint[THIGH_R].y - .12, -.20), Vector3(joint[THIGH_R].x + .05, joint[THIGH_R].y - .22, -.205), Vector3(joint[THIGH_R].x + .02, joint[THIGH_R].y - .33, -.19)], [THIGH_R, THIGH_R, 1.0])
	_mask(W); _switch(); return _mesh()
# ---- the mask -------------------------------------------------------------------------------------------------------
const MH := .245; const MW := .175
func mk(x: float, y: float, e := 0.0) -> Vector3: # x, y in -1..1 across the shield; y -1 = chin
	var w := MW * (1.0 - .32 * pow(maxf(-y, 0), 1.7) - .06 * pow(maxf(y, 0), 3)); var px := x * w; var bulge := .135 * sqrt(maxf(1.0 - x * x * .93, 0)) * (1.0 - .16 * y * y) + .012 * exp(-pow(x * 5.5, 2) - pow((y + .02) * 4, 2)); return head_c + Vector3(px, y * MH - .01, -(bulge + .05 + e))
func line(P: Array, hw: float, w: Array) -> void: # a painted or cut mark lying on the mask
	for i in P.size() - 1:
		var a: Vector2 = P[i]; var b2: Vector2 = P[i + 1]; var d := (b2 - a) * Vector2(MW, MH); var n := Vector2(-d.y, d.x).normalized() * hw / Vector2(MW, MH); face4([mk(a.x - n.x, a.y - n.y, .0035), mk(a.x + n.x, a.y + n.y, .0035), mk(b2.x + n.x, b2.y + n.y, .0035), mk(b2.x - n.x, b2.y - n.y, .0035)], Vector3(0, 0, -1), w)
func _mask(W: Array) -> void:
	paint("#231c1a", .2); lump(head_c + Vector3(0, .02, .03), Vector3(.155, .21, .17), Basis.IDENTITY, W, 12, 7)
	flat = .75; var rows := 12; var cols := 12
	for j in rows: for i in cols: # rounded shield, thin rim
		var c := func(ii: int, jj: int) -> Vector3: var y := 1.0 - 2.0 * jj / rows; var x := (2.0 * ii / cols - 1.0) * sqrt(maxf(1.0 - pow(absf(y), 3.2), 0.0)); return mk(x, y)
		var q := [c.call(i, j), c.call(i + 1, j), c.call(i + 1, j + 1), c.call(i, j + 1)]; var g := absf(sin(i * 12.9 + j * 78.2) * 43.7); g = g - floorf(g); var edge := 1.0 if i in [0, cols - 1] or j in [0, rows - 1] else 0.0; paint("#" + Color("#e0cc98").lerp(Color("#b89a62"), g * .28 + edge * .4).to_html(false), .25); var ctr := head_c + Vector3(0, 0, .05)
		for t: Array in [[0, 1, 2], [0, 2, 3]]:
			var p := t.map(func(k2: int) -> Vector3: return q[k2]); if (p[2] - p[0] as Vector3).cross(p[1] - p[0]).dot(Vector3(0, 0, -1)) < 0: p = [p[0], p[2], p[1]]
			super.tri(p, [Vector2(.1, .1), Vector2(.3, .1), Vector2(.3, .3)], [W, W, W], ctr, .5)
	flat = .3; paint("#0a0706")
	for s: int in [-1, 1]: line([Vector2(s * .19, .235), Vector2(s * .36, .245), Vector2(s * .54, .205)], .0155, W); disc(mk(s * .045, -.17, .004), .0055, .0055, W)
	paint("#d8c8b0", .8); disc(mk(-.40, .235, .0045), .011, .0095, W); paint("#3a2010", .8); disc(mk(-.39, .232, .0055), .0065, .0075, W); paint("#050303"); disc(mk(-.39, .232, .0065), .003, .0035, W)
	paint("#140c0a"); line(range(11).map(func(i: int) -> Vector2: var x := -.42 + .084 * i; return Vector2(x, -.44 + .55 * x * x + (.035 if i == 10 else 0.0))), .0045, W)
	for i in 5: line([Vector2(-.2 + i * .1, -.565), Vector2(-.21 + i * .105, -.70)], .0042, W)
	paint("#1f6a48"); var cc := Vector2(0, .60); for i in 24: if i % 6 != 0: var a0 := TAU * i / 24; var a1 := TAU * (i + 1.02) / 24; line([cc + Vector2(cos(a0) * .27, sin(a0) * .195), cc + Vector2(cos(a1) * .27, sin(a1) * .195)], .0036, W)
	for s: int in [-1, 1]: line([cc + Vector2(s * .06, .10), cc + Vector2(s * .06, -.10)], .0068, W)
	for s: int in [-1, 1]: for y: float in [.72, .30, -.12, -.52]: # wire lacing round the rim
		var e := sqrt(1.0 - pow(absf(y), 3.2)); var a := mk(s * e * .90, y, .003); stitch(a, a + Vector3(s * .045, 0, .075), Vector3(s * .035, .004, -.03), .0075, W)
	# hair: rooted over the crown and back of the skull
	for i in 30:
		var a := lerpf(-2.5, 2.5, (i + .5) / 30.0) + .12 * sin(i * 5.1); var back := .02 + .13 * absf(cos(i * 2.4)); var y := .20 - .03 * absf(sin(i * 1.7)) - .05 * absf(a) * .5; var p := Vector3(sin(a) * .125, y - .07 * (1 - cos(a)) * .4, -.03 + back * 1.1)
		hair.append([p + head_c - joint[HEAD], Vector3(sin(a) * 1.0, .28 + .25 * absf(cos(i * 1.9)), .1 + back * 3.0).normalized(), .75 + .6 * absf(sin(i * 3.7)), .0095 + .003 * absf(sin(i * 1.3))])
	for q: Array in [[CHEST, torso(.92, PI - .55), Vector3(.5, .1, .6), 3.4, .017], [CHEST, torso(.92, PI + .55), Vector3(-.5, .1, .6), 3.6, .017], [CHEST, torso(.9, PI - .8), Vector3(.7, .1, .5), 3.0, .014], [CHEST, torso(.9, PI + .8), Vector3(-.7, .1, .5), 3.1, .014], [CHEST, torso(.74, PI), Vector3(0, -.3, 1), 4.2, .020], [CHEST, torso(.6, PI - .7), Vector3(.5, 0, 1), 3.0, .013], [CHEST, torso(.6, PI + .7), Vector3(-.5, 0, 1), 2.9, .013], [SPINE, torso(.42, PI), Vector3(0, -.1, 1), 3.2, .016]]: trail.append([q[0], q[1] - joint[q[0]], (q[2] as Vector3).normalized(), q[3], q[4]]); paint("#6a3436", .1); lump(q[1], Vector3.ONE * (q[4] * 1.8), Basis.IDENTITY, [q[0], q[0], 1.0], 6, 3)
## the knife switch he carries, hanging from the right fist; its cable is trail wire "box"
var box_at := Vector3.ZERO
func _switch() -> void:
	var H := [HAND_R, HAND_R, 1.0]; var g := finger(1, 1); var c: Vector3 = joint[HAND_R] + Vector3(-.055, -.13, -.0); paint("#4a4440", .6); tube([c + Vector3(0, 0, .09), c, c + Vector3(0, 0, -.09)], .016, H, 6); tube([c + Vector3(0, 0, 0), c + Vector3(0, -.12, 0)], .017, H, 6)
	var b2 := c + Vector3(0, -.24, 0); paint("#3a3632", .5); box(b2, Vector3(.09, .24, .17), H); paint("#5a544c", .6); box(b2 + Vector3(0, .125, 0), Vector3(.1, .016, .185), H); box(b2 + Vector3(.05, 0, 0), Vector3(.008, .19, .13), H); paint("#0c0a0a", .4); rod(b2 + Vector3(.07, -.04, -.02), b2 + Vector3(.09, .06, .03), .014, H); paint("#6a6258", .6); box(b2 + Vector3(.058, .06, -.03), Vector3(.012, .03, .03), H); for q: Array in [[.09, .06], [-.09, .06], [.09, -.06], [-.09, -.06]]: lump(b2 + Vector3(.055, q[0], q[1]), Vector3.ONE * .006, Basis.IDENTITY, H, 5, 3)
	box_at = b2 + Vector3(0, -.13, 0) - joint[HAND_R]
## what his own cables rest against
static func balls(m: Actor3) -> Array:
	var o := []; var T := m.global_transform
	for q: Array in [[4, Vector3(0, .15, .02), .16], [2, Vector3(0, .12, 0), .29], [2, Vector3(.22, .16, 0), .22], [2, Vector3(-.22, .16, 0), .22], [2, Vector3(0, .02, 0), .28], [1, Vector3(0, .05, 0), .24], [5, Vector3(0, -.05, 0), .19], [8, Vector3(0, -.05, 0), .19], [0, Vector3(0, -.1, 0), .24]]: o.append([T * m.G[q[0]] * (q[1] as Vector3), q[2]])
	return o
