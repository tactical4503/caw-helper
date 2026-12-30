class_name Wireman
extends BodyBuilder
## WIREMAN. PROVISIONAL DESIGN, built from the written brief: no approved artwork was available.
## A lineman's body grown past his clothes. Rubber hood laced shut with green wire, porcelain insulator where the mouth should be.
var anchors := []        # [bone, local offset, outward direction, length, radius]: where wires leave him
static func recipe() -> Dictionary:
	var r := Recipe.blank(); r.name = "Wireman"; r.skin = "#a08c80"
	r.body = {height = 2.75, leg_len = -.55, torso_len = .15, shoulders = 2.5, muscle = 1.9, chest = 2.1, upper_back = 1.7, waist = -.35, hips = .05, neck = 2.6, neck_len = -.55, upper_arm = 1.7, forearm = 2.1, wrist = 1.9, hand = 1.75, fingers = .1, arm_len = .55, thigh = 1.5, calf = 1.4, knee = 1.2, ankle = 1.5, foot_len = .8, foot_wid = 1.2, head = .22, chest_w = .8, slope = .7, seat = .4}
	r.slots = {bottom = Recipe.part("trousers", "#4a4436", "#2c2820", "denim", {wear = .9, dirt = .55}), shoe_l = Recipe.part("boot", "#2a2018", "#14100c", "leather", {wear = .9}), shoe_r = Recipe.part("boot", "#2a2018", "#14100c", "leather", {wear = .9})}
	return r
func _init() -> void: super._init(recipe())
## the trunk itself is a barrel: the muscles are swellings on it, not armour round it
func _measure() -> void:
	super._measure()
	for q: Array in [[3, 1.0, 1.15, 1.2], [4, 1.28, 1.35, 1.4], [5, 1.22, 1.42, 1.45], [6, 1.06, 1.5, 1.45], [7, 1.25, 1.7, 1.6], [8, 1.5, 1.4, 1.5]]: for i in 3: _t[q[0]][i + 1] *= q[i + 1]
## burnt from the inside: the branching mark a big current leaves
func skin() -> void: style("skin", r.skin, "#5e2a26", .25); dress({pat = "vein", dirt = .2})
## an ellipsoid of muscle laid into the body; ax = long axis
func lump(c: Vector3, rad: Vector3, bs: Basis, w: Array, n := 8, m := 5) -> void:
	var R := []
	for j in m + 1:
		var v := PI * (j + .02) / (m + .04); var P := []
		for i in n: var a := ang(i + .5, n); P.append(c + bs * (Vector3(sin(v) * sin(a), cos(v), -sin(v) * cos(a)) * rad))
		R.append(ring(P, w, float(j) / m))
	loft(R, 1.0, true, 3, .75)
func _torso_extra() -> void:
	skin(); var y9 := joint[ARM_L].y
	for s: int in [-1, 1]:
		var S := joint[ARM_L if s < 0 else ARM_R]; var A := ARM_L if s < 0 else ARM_R; var F0 := FORE_L if s < 0 else FORE_R; var cx := absf(S.x)
		var on := func(t: float, a: float, sink: float) -> Vector3: return torso(t, a, -sink)
		lump(on.call(.80, s * .62, .035), Vector3(.115, .17, .085), Basis(Vector3.BACK, deg_to_rad(s * 72)), [CHEST, A, .92], 10, 6)       # chest
		lump(S + Vector3(-s * .03, .015, 0), Vector3(.15, .175, .165), Basis(Vector3.BACK, deg_to_rad(s * 18)), [A, CHEST, .6], 10, 6)      # shoulder
		lump(Vector3(s * cx * .42, y9 + .075, .045), Vector3(.085, cx * .58, .12), Basis(Vector3.BACK, deg_to_rad(s * 58)), [CHEST, A, .88], 10, 6) # neck to shoulder
		lump(on.call(.66, s * 1.75, .07), Vector3(.10, .2, .13), Basis(Vector3.BACK, deg_to_rad(-s * 12)), [CHEST, SPINE, .85], 10, 6)       # the wide of the back
		lump(on.call(.78, s * 2.55, .06), Vector3(.12, .15, .09), Basis(Vector3.BACK, deg_to_rad(s * 30)), [CHEST, A, .85], 10, 5)          # shoulder blade
		lump(S + Vector3(0, -up_len * .56, -.045), Vector3(.095, .16, .085), Basis.IDENTITY, [A, A, 1.0], 8, 6)
		lump(S + Vector3(s * .02, -up_len * .5, .055), Vector3(.09, .18, .08), Basis.IDENTITY, [A, A, 1.0], 8, 6)
		lump(joint[F0] + Vector3(s * .02, -fore_len * .24, -.01), Vector3(.1, .16, .104), Basis(Vector3.BACK, deg_to_rad(s * 6)), [F0, F0, 1.0], 8, 6)
		for i in 3: lump(on.call(.36 + .1 * i, s * .26, .018), Vector3(.06, .046, .04), Basis.IDENTITY, [SPINE, CHEST, .7 - .25 * i], 8, 4)
	style("rubber", "#1a1816", null, .5, .3) # pole strap and harness
	for q: float in [.16, .20]: loft([torso_ring(q + .035, .02, 0), torso_ring(q, .026, .2)], 3.0)
	for s: int in [-1, 1]:
		var L := []; for i in 9: var u := i / 8.0; var a := lerpf(-s * .55, s * .75, u); var c := torso(lerpf(.2, .93, u), a, .03 + .05 * sin(u * PI)); L.append(c)
		strip(L, .032, [CHEST, SPINE, .7])
	style("rusted", "#6a5a48", null, .7, .3); lump(torso(.18, 0, .035), Vector3(.05, .04, .02), Basis.IDENTITY, [HIPS, SPINE, 1.0], 6, 3)
func strip(P: Array, hw: float, w: Array) -> void:
	for i in P.size() - 1:
		var a: Vector3 = P[i]; var b: Vector3 = P[i + 1]; var sd := (b - a).cross(Vector3(0, 0, -1)).normalized() * hw; var q := [a - sd, a + sd, b + sd, b - sd]
		for t: Array in [[0, 1, 2], [0, 2, 3], [0, 2, 1], [0, 3, 2]]: tri(t.map(func(k2: int) -> Vector3: return q[k2]), [Vector2(0, i * .2), Vector2(.1, i * .2), Vector2(.1, i * .2 + .2)], [w, w, w], a + Vector3(0, 0, .2), .3)
## round stick between two points, for lacing and stitches
func rod(a: Vector3, b: Vector3, rad: float, w: Array) -> void:
	var d := (b - a).normalized(); var x := d.cross(Vector3(0.13, .2, 1)).normalized(); var z := x.cross(d); var A := []; var D := []
	for i in 5: var o := (x * sin(ang(i, 5)) - z * cos(ang(i, 5))) * rad; A.append(a + o); D.append(b + o)
	var up := a.y >= b.y; loft([ring(A if up else D, w, 0), ring(D if up else A, w, .3)] if up else [ring(D, w, 0), ring(A, w, .3)], 1.0, true, 0, .8)
func _head() -> void:
	_torso_extra(); var W := [HEAD, HEAD, 1.0]; var R := []
	style("rubber", "#2b2724", "#171412", .55, .42)
	for q: Array in [[1.0, .012], [.95, .016], [.86, .018], [.74, .017], [.64, .02], [.53, .016], [.42, .017], [.29, .02], [.15, .02], [0.0, .018]]:
		var P := []; for i in 14: var a := ang(i, 14); var p := head(q[0], a, q[1]); p.x += sin(q[0] * 23.0 + i * 2.1) * .0025; P.append(head_c + p)
		R.append(ring(P, W, (1 - q[0]) * 1.2))
	loft(R, 2.0, true, 1, .55)
	var N0 := joint[NECK]; var skirt := [[-.115, .085, .085], [-.16, .115, .12], [-.215, .175, .165]]; var S := [R[-1]]
	for j in 3:
		var P := []
		for i in 14: var a := ang(i, 14); var rag := .035 * sin(i * 2.7) if j == 2 else 0.0; P.append(Vector3(sin(a) * skirt[j][1], head_c.y + skirt[j][0] * hsv.y - rag, head_c.z + .02 - cos(a) * skirt[j][2]))
		S.append(ring(P, [HEAD, CHEST, [.7, .35, .05][j]], 1.3 + j * .2))
	loft(S, 2.0, true, 0, .55); style("rubber", "#14110f", null, .5, .1); for j in 2: pass
	# eyeholes: one round and stretched, one a torn slit with somebody still behind it
	for s: int in [-1, 1]:
		var big := s > 0; var e := head_c + face_at(s * .046, .018 if big else .024, .021); var rr := Vector2(.030, .026) if big else Vector2(.027, .011); var P := []; var P2 := []
		for i in 9: var a := ang(i, 9); P.append(e + Vector3(sin(a) * rr.x, cos(a) * rr.y, .012 * absf(sin(a)))); P2.append(e + Vector3(sin(a) * (rr.x + .009), cos(a) * (rr.y + .009), .012 + .012 * absf(sin(a))))
		style("plain", "#050404", null, 0, 0); for i in range(1, 8): tri([P[0], P[i + 1], P[i]], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], [W, W, W], e + Vector3(0, 0, .3), 0)
		if big: # wet, brown, human
			style("plain", "#c9b8a0", null, 0, .9); disc(e + Vector3(-.004, .001, -.0015), .0150, .0115, W); style("plain", "#4a3018", null, 0, .9); disc(e + Vector3(-.005, .001, -.003), .0078, .0082, W); style("plain", "#060404", null, 0, .9); disc(e + Vector3(-.005, .001, -.0042), .0038, .0040, W)
		style("rubber", "#3a3430", null, .4, .4); for i in 9: var q := (i + 1) % 9; for t: Array in [[P2[i], P[i], P[q]], [P2[i], P[q], P2[q]], [P2[i], P[q], P[i]], [P2[i], P2[q], P[q]]]: tri(t, [Vector2.ZERO, Vector2(.1, 0), Vector2(.1, .1)], [W, W, W], e + Vector3(0, 0, .1), .3)
	# lacing from crown to jaw
	style("rubber", "#1c5a26", null, .35, .45); var last := []
	for i in 8:
		var y := lerpf(.112, -.036, i / 7.0); var g := .011 + .003 * sin(i * 1.9); var l := head_c + face_at(-g, y, .024); var q := head_c + face_at(g, y - .004, .024)
		if i < 1 : l = head_c + head(.93, -.12, .022); q = head_c + head(.93, .12, .022)
		rod(l, q, .0036, W); if last.size(): rod(last[1], l, .0032, W)
		last = [l, q]
	# the insulator: fired porcelain, three skirts, somebody else's town stamped in the glaze
	var mc := head_c + face_at(0, -.072, .012); style("enamel", "#e4dfd0", "#a89f8c", .25, .75)
	var prof := [[.0, .050], [.016, .052], [.020, .036], [.034, .034], [.038, .046], [.050, .046], [.054, .030], [.066, .028], [.070, .038], [.080, .037], [.086, .020], [.094, .017]]; var LR := []
	for q: Array in prof: LR.append(range(10).map(func(i: int) -> Vector3: return mc + Vector3(sin(ang(i, 10)) * q[1], cos(ang(i, 10)) * q[1] * .98, -q[0] * 1.05)))
	for j in LR.size() - 1: for i in 10: var q := (i + 1) % 10; var c := mc + Vector3(0, 0, -prof[j][0]); tri([LR[j][i], LR[j + 1][i], LR[j + 1][q]], [Vector2(i * .1, j * .1), Vector2(i * .1, j * .1 + .1), Vector2(i * .1 + .1, j * .1 + .1)], [W, W, W], c, .5); tri([LR[j][i], LR[j + 1][q], LR[j][q]], [Vector2(i * .1, j * .1), Vector2(i * .1 + .1, j * .1 + .1), Vector2(i * .1 + .1, j * .1)], [W, W, W], c, .5)
	style("plain", "#0a0806", null, 0, 0); disc(mc + Vector3(0, 0, -.0995), .013, .013, W)
	style("leather", "#1a120c", null, .8); for v: float in [.23, .30]: pass
	loft([ring(_band(.36, .026), W, 0), ring(_band(.25, .028), W, .2)], 3.0)
	# where the wires come out
	var C := CHEST
	for q: Array in [[HEAD, head(.93, 2.6, .02) + head_c, Vector3(.25, .5, 1), 1.5, .010], [HEAD, head(.93, -2.6, .02) + head_c, Vector3(-.25, .5, 1), 1.7, .010], [HEAD, head(.75, PI, .02) + head_c, Vector3(0, .3, 1), 2.3, .014], [HEAD, head(.5, 2.2, .02) + head_c, Vector3(.7, .1, .8), 1.2, .009], [HEAD, head(.5, -2.2, .02) + head_c, Vector3(-.7, .1, .8), 1.4, .009],
		[C, torso(.9, PI - .5), Vector3(.4, .4, 1), 2.9, .017], [C, torso(.9, PI + .5), Vector3(-.4, .4, 1), 3.1, .017], [C, torso(.78, PI), Vector3(0, .1, 1), 3.6, .021], [C, torso(.66, PI - .6), Vector3(.5, 0, 1), 2.6, .014], [C, torso(.66, PI + .6), Vector3(-.5, 0, 1), 2.8, .014], [SPINE, torso(.45, PI), Vector3(0, -.1, 1), 2.4, .018],
		[ARM_L, joint[ARM_L] + Vector3(-.10, .09, .05), Vector3(-1, .6, .3), 1.5, .013], [ARM_R, joint[ARM_R] + Vector3(.10, .09, .05), Vector3(1, .6, .3), 1.6, .013], [FORE_L, joint[FORE_L] + Vector3(-.08, -.10, .05), Vector3(-1, 0, .6), 1.3, .011], [FORE_R, joint[FORE_R] + Vector3(.08, -.10, .05), Vector3(1, 0, .6), 1.4, .011], [FORE_R, joint[FORE_R] + Vector3(.05, -.2, .07), Vector3(.6, 0, 1), 1.0, .008], [FORE_L, joint[FORE_L] + Vector3(-.05, -.2, .07), Vector3(-.6, 0, 1), 1.1, .008]]:
		anchors.append([q[0], q[1] - joint[q[0]], (q[2] as Vector3).normalized(), q[3], q[4]]); style("rubber", "#120e0c", null, .6, .4); lump(q[1], Vector3.ONE * (q[4] * 1.9), Basis.IDENTITY, [q[0], q[0], 1.0], 6, 3)
func _band(v: float, e: float) -> Array: return range(14).map(func(i: int) -> Vector3: return head_c + head(v, ang(i, 14), e))
func disc(c: Vector3, rx: float, ry: float, w: Array) -> void:
	for i in 8: var a := ang(i, 8); var d := ang(i + 1, 8); tri([c, c + Vector3(sin(d) * rx, cos(d) * ry, 0), c + Vector3(sin(a) * rx, cos(a) * ry, 0)], [Vector2(.5, .5), Vector2(.6, .5), Vector2(.5, .6)], [w, w, w], c + Vector3(0, 0, .3), 0)
