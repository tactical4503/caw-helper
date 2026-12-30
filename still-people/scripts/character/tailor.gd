class_name Tailor
## The cutting room. Every garment in cuts.gd is a list of decisions: how far it stands off the body and where, what the neck
## and hem do, how each sleeve is built, what sits on the shoulders, how it closes. All of it is sampled from the body that wears it.
## d runs down the figure: 0 neck, 1 hips, 2 knees, 3 ankles. Sleeves run u: 0 shoulder, 1 elbow, 2 wrist.
const D0 := .87
const KNOTS := [.035, .12, .24, .4, .56, .7, .87, 1.0, 1.15, 1.4, 1.7, 2.05, 2.45]
static func num(p: Dictionary, k: String) -> float: return p.get(k, 0.0)
static func y_at(b: BodyBuilder, d: float) -> float: return b.ty(1 - d) if d <= D0 else lerpf(b.ty(1 - D0), b.leg_y(2), (d - D0) / (3 - D0))
## a point on the figure as cloth sees it: over the trunk, then clear of both legs
static func surf(b: BodyBuilder, d: float, a: float, ix: float, iz := -9.0, sq := 0.0) -> Vector3:
	if iz < -8: iz = ix
	var sn := sin(a); var cs := cos(a); var ax := signf(sn) * pow(absf(sn), .82); var az := -signf(cs) * pow(absf(cs), .82); var P: Vector3
	if d <= D0: P = b.torso(1 - d, a)
	else:
		var y := y_at(b, d); var q := b._row(1 - D0); var lu := clampf((b.joint[BodyBuilder.THIGH_L].y - y) / b.leg * 2, 0, 2); var m := smoothstep(D0, 1.05, d); var hx := absf(b.joint[BodyBuilder.THIGH_L].x)
		P = Vector3(ax * lerpf(q[0], maxf(q[0] * .8, hx + b.leg_r(lu) + .012), m), y, az * lerpf(q[1] if cs > 0 else q[2], maxf((q[1] if cs > 0 else q[2]) * .75, b.leg_r(lu) + .02), m))
	var o := Vector3(P.x + ax * ix, P.y, P.z + az * iz)
	if sq > 0: var k := lerpf(1.0, 1.0 / maxf(absf(sn), absf(cs)), sq); o.x *= k; o.z *= k
	return o
static func wt(b: BodyBuilder, d: float, sn: float) -> Array:
	if d <= D0: return b.tw(1 - d)
	return b._skirt_w(clampf((b.joint[BodyBuilder.THIGH_L].y - y_at(b, d)) / b.leg * 2, 0, 2), (d - D0) * .5, sn)
## rows of points, top to bottom, going round front, right, back, left. The same rows make the lining.
static func grid(b: BodyBuilder, P: Array, W: Array, closed := true, uv := Vector2(3, 1.5), lining := false, axis := Vector3.ZERO, smooth := .5, flip := false) -> void:
	var n: int = P[0].size(); var cols := n if closed else n - 1; var rows := P.size() - 1
	for pass_ in (2 if lining else 1):
		var inner := (pass_ == 1) != flip; var keep: Dictionary = b._s
		if pass_ == 1: b._s = b._s.duplicate(); b._s.c1 = Color(b._s.c1.darkened(.5), b._s.c1.a); b._s.g = 0.0
		for j in rows: for i in cols:
			var q := (i + 1) % n; var A: Vector3 = P[j][i]; var Bq: Vector3 = P[j][q]; var C: Vector3 = P[j + 1][q]; var D: Vector3 = P[j + 1][i]; var u0 := uv.x * i / cols; var u1 := uv.x * (i + 1) / cols; var v0 := uv.y * j / rows; var v1 := uv.y * (j + 1) / rows
			var ca := Vector3(axis.x, A.y, axis.z); var cd := Vector3(axis.x, D.y, axis.z); if absf(A.y - D.y) < .004: ca = Vector3(axis.x, A.y - .05, axis.z); cd = ca
			var T := [A, D, C, Bq]; var UVs := [Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v1), Vector2(u1, v0)]; var WW := [W[j][i], W[j + 1][i], W[j + 1][q], W[j][q]]; var CC := [ca, cd, cd, ca]
			for t: Array in ([[0, 2, 1], [0, 3, 2]] if inner else [[0, 1, 2], [0, 2, 3]]): b.tri([T[t[0]], T[t[1]], T[t[2]]], [UVs[t[0]], UVs[t[1]], UVs[t[2]]], [WW[t[0]], WW[t[1]], WW[t[2]]], [CC[t[0]], CC[t[1]], CC[t[2]]], 0.0 if pass_ == 1 else smooth)
		b._s = keep
static func along(prof: Array, d: float, c := 1) -> float:
	if d <= prof[0][0]: return prof[0][mini(c, prof[0].size() - 1)]
	for i in range(1, prof.size()):
		if d <= prof[i][0]: return lerpf(prof[i - 1][mini(c, prof[i - 1].size() - 1)], prof[i][mini(c, prof[i].size() - 1)], (d - prof[i - 1][0]) / maxf(prof[i][0] - prof[i - 1][0], .001))
	return prof[-1][mini(c, prof[-1].size() - 1)]
static func neck(kind: String, a: float, k: float) -> float:
	var w := absf(wrapf(a, -PI, PI)); var sn := sin(a); var fr := maxf(cos(a), 0); var bk := maxf(-cos(a), 0)
	match kind:
		"boat": return .055 + .02 * fr
		"vee": return .035 + (.24 + .12 * k) * clampf(1 - w / .62, 0, 1)
		"deep": return .035 + (.42 + .1 * k) * clampf(1 - w / .55, 0, 1)
		"scoop": return .045 + (.13 + .1 * k) * fr * fr
		"square": return .04 + (.16 if w < .75 else 0.0)
		"off": return .17 + .02 * fr
		"tube": return .26 - .03 * fr
		"halter": return .04 + .2 * absf(sn) + .42 * bk
		"backless": return .04 + .5 * bk * bk
		"one": return .04 + .2 * clampf(.5 - sn * .9, 0, 1)
		"keyhole": return .035
		"heart": return .24 - .05 * absf(sin(w * 2)) if w < 1.6 else .28
		"waist": return .6
		"under": return .33 - .02 * fr
	return .035
static func hem(kind: String, a: float, j: int) -> float:
	var cs := cos(a); var sn := sin(a); match kind:
		"tails": return .85 * smoothstep(.55, .8, -cs) 
		"swallow": return 1.35 * smoothstep(.5, .95, -cs) * (1.0 if absf(sn) > .12 else .45)
		"highlow": return .75 * (.5 - .5 * cs)
		"train": return 1.5 * maxf(-cs, 0)
		"slant": return .4 * sn
		"steep": return .85 * sn
		"points": return .3 if j % 2 == 0 else 0.0
		"kerchief": return .45 * pow(absf(sin(a * 2)), 2.0)
		"front": return .32 * smoothstep(.4, .9, cs)
		"shirt": return .12 * absf(cs) 
		"dagger": return .5 if j % 3 == 0 else 0.0
		"arch": return -.35 * maxf(cs, 0)
	return 0.0
## the trunk of a garment
static func shell(b: BodyBuilder, S: Dictionary, p: Dictionary, e: float, cap_in := 9.0) -> Dictionary:
	var L: float = S.hem + (.9 if S.hem > .95 else .3) * num(p, "len"); var n: int = S.get("n", 12); var prof: Array = S.get("prof", [[0, .014]]); var vol := 1 + .8 * num(p, "volume"); var fl := .16 * num(p, "flare"); var sl := .5 * num(p, "slant"); var nk: String = S.get("neck", "crew"); var hf: String = S.get("hemf", ""); var sq: float = S.get("sq", 0.0)
	var gap: Array = S.get("open", []); var nv := clampi(int(5 + maxf(L - .5, 0) * 3), 6, 11) if not S.has("nv") else int(S.nv); var pl: float = S.get("pleat", 0.0); var P := []; var W := []; var K: Array = KNOTS if not S.has("nv") else []; if K.size(): nv = K.size() + 1
	var twist: float = S.get("twist", 0.0); var rib: float = S.get("rib", 0.0); var op := 1 + num(p, "open"); var cols := n if gap.is_empty() else n + 1
	for i in nv + 1:
		var f := float(i) / nv; var rp := []; var rw := []; var g := along(gap, f if K.is_empty() else (0.0 if i == 0 else (1.0 if i == nv else clampf(K[i - 1] / L, 0, 1)))) * op if gap.size() else 0.0
		for j in cols:
			var a := TAU * j / n if gap.is_empty() else lerpf(g, TAU - g, float(j) / n); var d0 := neck(nk, a, num(p, "depth")) if not S.has("from") else S.from as float; var d1 := clampf(L + hem(hf, a, j) * (1 + .5 * num(p, "slant") if hf != "" else 1.0) + (sl * sin(a) if hf == "" else 0.0), d0 + .1, 2.93); var d := lerpf(d0, d1, f) if K.is_empty() else (d0 if i == 0 else (d1 if i == nv else clampf(K[i - 1], d0, d1)))
			var inf := along(prof, d) * vol; var iz := along(prof, d, 2) * vol if prof[0].size() > 2 else inf; if cos(a) < 0 and prof[0].size() > 3: iz = along(prof, d, 3) * vol
			var x := e + fl * smoothstep(.75, maxf(L, 1.0), d) + (pl * (j % 2) * smoothstep(.55 if L > 1 else .3, L, d) if pl > 0 else 0.0) + (rib if i % 2 == 1 else 0.0); inf = maxf(minf(inf + x, cap_in if d < 1.4 else 9.0), .007); iz = maxf(minf(iz + x, cap_in if d < 1.4 else 9.0), .007); if i == 0 and nk in ["crew", "boat"]: inf *= .6; iz *= .6
			rp.append(surf(b, d, a + twist * maxf(d - .8, 0), inf, iz, sq * smoothstep(.0, .2, d))); rw.append(wt(b, d, sin(a)))
		P.append(rp); W.append(rw)
	grid(b, P, W, gap.is_empty(), Vector2(S.get("tile_u", 3.0 if L < 1.2 else 4.0), maxf(L * 1.5, .6)), L > .95 or gap.size() > 0 or along(prof, L) > .05 or nk in ["off", "tube", "one"])
	return {P = P, W = W, L = L}
## one sleeve, as a run of rings: [u, side, depth, set back]
static func sleeve(b: BodyBuilder, s: int, seg: Array, p: Dictionary, e: float, first := true, gath := 0.0, n := 8) -> void:
	var J: Vector3 = b.joint[BodyBuilder.ARM_L if s < 0 else BodyBuilder.ARM_R]; var R := []; var wid := .07 * num(p, "sleeve_w"); var st := 1 + .45 * num(p, "sleeve"); var bone := BodyBuilder.ARM_L if s < 0 else BodyBuilder.ARM_R; var i := 0; var u0: float = seg[0][0]
	if first and u0 < .1:
		var q = b.arm_r(0) + seg[0][1] + e; var cb := [BodyBuilder.CHEST, bone, .45]; var up: float = seg[0][1] * .5; R.append(b.limb_ring(J, J.y + q * .62 + up * .4, Vector2(q * .42, q * .5), 0, cb, 0, n, -s * q * .45)); R.append(b.limb_ring(J, J.y + q * .3 + up * .2, Vector2(q * .8, q * .86), 0, cb, .1, n, -s * q * .16))
	for q: Array in seg:
		var u := clampf(q[0] if q[0] < .3 else .3 + (q[0] - .3) * st, 0, 1.98); if first and u0 < .1: u = maxf(u, .14)
		var x: float = q[1] + e * .7 + wid * minf(u, 1) + (gath if i % 2 == 1 else 0.0); var z: float = (q[2] if q.size() > 2 else q[1]) + e * .7 + wid * 1.4 * minf(u, 1) + (gath if i % 2 == 1 else 0.0); var r := b.arm_r(u); var rx := maxf(r * .94 + x, r + .004); var rz := maxf(r * 1.05 + z, r + .004); i += 1
		R.append(b.limb_ring(J, b.arm_y(u) - (q[4] if q.size() > 4 else 0.0) * b.up_len, Vector2(rx, rz), (q[3] if q.size() > 3 else 0.0), b.arm_w(s, u), u * 1.4, n, s * maxf(x - .03, 0) * .6))
	b.loft(R, 2.0, true, 1 if first else 0); if seg[-1][1] > .02 or not first: b._flip_loft(R)
	else: b.loft([R[-1], R[-1]], 2.0, true, 2)
## how far down the arm or leg the cloth really hides the skin
static func cover(S: Dictionary, p: Dictionary, s: int) -> float:
	var seg: Array = S.get("sl_l" if s < 0 else "sl_r", S.get("sl", [])); if seg.is_empty(): return 0.0
	if seg[0][0] is Array: seg = seg[0]
	return 0.0 if seg[0][0] > .1 or S.get("m", "") in ["gauze", "lace"] or p.get("mat", "") in ["gauze", "clear_glass", "cellophane", "smoke", "jellied", "spectral", "projected"] else end_u(seg, p)
static func leg_cover(S: Dictionary, p: Dictionary, s: int) -> float: return clampf((S.get("leg_r", S.leg) if s > 0 else S.leg)[-1][0] + .5 * num(p, "len"), .1, 1.97) if S.has("leg") else 0.0
static func end_u(seg: Array, p: Dictionary) -> float: var q: float = seg[-1][0]; return clampf(q if q < .3 else .3 + (q - .3) * (1 + .45 * num(p, "sleeve")), 0, 1.98)

# ---- what sits on the shoulders ---------------------------------------------------------------------------
static func shoulder(b: BodyBuilder, kind: String, s: int, p: Dictionary, e: float) -> void:
	var J: Vector3 = b.joint[BodyBuilder.ARM_L if s < 0 else BodyBuilder.ARM_R]; var W := [BodyBuilder.CHEST, BodyBuilder.ARM_L if s < 0 else BodyBuilder.ARM_R, .7]; var r := b.arm_r(0) + e; var k := 1 + .7 * num(p, "shoulder"); var top := J + Vector3(0, r * .75, 0)
	var C := func(x: float, y: float, z: float) -> Vector3: return top + Vector3(s * x, y, z)
	match kind:
		"pad": _slab(b, [C.call(-.07, .012, 0), C.call(.045 * k, .012, 0), C.call(.06 * k, -.05, 0)], .06 + r * .5, .022, W)
		"box": _slab(b, [C.call(-.09, .02, 0), C.call(.1 * k, .02, 0), C.call(.1 * k, -.1, 0)], .075 + r * .5, .03, W)
		"pagoda": _slab(b, [C.call(-.08, .0, 0), C.call(.02, .02, 0), C.call(.1 * k, .1 * k, 0)], .05 + r * .4, .02, W, .35)
		"tiers": for i in 3: _slab(b, [C.call(-.06, .035 - i * .045, 0), C.call(.06, .045 - i * .05, 0), C.call((.14 - i * .015) * k, .075 - i * .05, 0)], .075 + r * .3 - i * .006, .016, W, .3)
		"spikes": for i in 5: var a := lerpf(-1.2, 1.2, i / 4.0); cone(b, C.call(.02 + .02 * cos(a), .005, sin(a) * r * .8), Vector3(s * (.4 + .5 * cos(a)), .9, sin(a) * .8), .09 * k, .018, W)
		"horn": for i in 1: tusk(b, C.call(.0, .0, 0), Vector3(s * 1.0, .5, 0), Vector3(0, 1.2, -.1), .22 * k, .045, W)
		"ball": b._ball(C.call(.02, .0, 0), (.075 + r * .3) * k, W[0], Vector3(1.1, .85, 1.1))
		"epaulette":
			_slab(b, [C.call(-.09, .012, 0), C.call(.05 * k, .008, 0)], .045 + r * .2, .014, W); for i in 9: var a := lerpf(-1.5, 1.5, i / 8.0); var c: Vector3 = C.call(.03 * k + cos(a) * .03, -.004, sin(a) * (.05 + r * .2)); Wear.tube(b, [c, c + Vector3(s * .012, -.03, 0), c + Vector3(s * .012, -.075 * k, 0)], [.006, .006, .005], [W], 3)
		"wing": for i in 6: var a := lerpf(-.2, 1.15, i / 5.0); feather(b, C.call(-.02 + i * .004, .0, .03 + i * .012), Vector3(s * cos(a), sin(a) + .15, .35).normalized(), (.17 + .035 * i) * k, .04, Vector3(0, .3, 1), W)
		"petal": for i in 5: var a := lerpf(-1.6, 1.6, i / 4.0); feather(b, C.call(.0, .012, sin(a) * r * .5), Vector3(s * (.35 + cos(a)), -.7, sin(a) * .9).normalized(), .17 * k, .055, Vector3(s, 1, 0), W)
		"fin": feather(b, C.call(.0, .0, 0), Vector3(s * .7, .9, .25).normalized(), .26 * k, .09, Vector3(0, 0, 1), W)
		"roll": Wear.tube(b, [C.call(-.05, .03, -.07 - r * .2), C.call(.045, .01, -.05 - r * .3), C.call(.06, 0, 0), C.call(.045, .01, .05 + r * .3), C.call(-.05, .03, .07 + r * .2)], [.018, .034 * k, .042 * k, .034 * k, .018], [W], 6)
		"cap": for i in 2: _slab(b, [C.call(-.05, .025 - i * .04, 0), C.call(.05, .0 - i * .045, 0), C.call(.075 * k, -.06 - i * .045, 0)], .07 + r * .5, .014, W)
		"speaker": b._box(C.call(.045, .03, 0), Vector3(.12, .12, .13) * k, W); b.style("grille", "#2a2830"); b._box(C.call(.045, .03, -.066 * k), Vector3(.09, .09, .012) * k, W)
		"bow": for q in [-1, 1]: feather(b, C.call(.01, .02, 0), Vector3(s * .35, .35, q).normalized(), .15 * k, .06, Vector3(0, 1, 0), W)
static func _slab(b: BodyBuilder, path: Array, half: float, th: float, W: Array, taper := .8) -> void: # a bent plank running outward
	var R := []; for i in path.size():
		var c: Vector3 = path[i]; var h := half * lerpf(1.0, taper, i / float(path.size() - 1)); var q: Vector3 = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized(); var up := Vector3(-q.y, q.x, 0) * signf(q.x if absf(q.x) > .01 else c.x); up = up.normalized() * th * .5
		R.append(b.ring([c + up + Vector3(0, 0, -h), c + up + Vector3(0, 0, h), c - up + Vector3(0, 0, h), c - up + Vector3(0, 0, -h)] if c.x > 0 else [c + up + Vector3(0, 0, h), c + up + Vector3(0, 0, -h), c - up + Vector3(0, 0, -h), c - up + Vector3(0, 0, h)], W, i * .4))
	solid(b, R)
## closed solid from square-ish rings in any direction: faces point away from the middle of each segment
static func solid(b: BodyBuilder, R: Array, smooth := .15) -> void:
	var n: int = R[0].p.size()
	for j in R.size() - 1:
		var m: Vector3 = (R[j].c + R[j + 1].c) * .5
		for i in n: var q := (i + 1) % n; face(b, [R[j].p[i], R[j + 1].p[i], R[j + 1].p[q], R[j].p[q]], [Vector2(i * .25, R[j].v), Vector2(i * .25, R[j + 1].v), Vector2(i * .25 + .25, R[j + 1].v), Vector2(i * .25 + .25, R[j].v)], [R[j].w[i], R[j + 1].w[i], R[j + 1].w[q], R[j].w[q]], m, smooth)
	for e in 2: var X = R[0] if e == 0 else R[-1]; var m: Vector3 = (R[1] if e == 0 else R[-2]).c; for i in range(1, n - 1): face(b, [X.p[0], X.p[i], X.p[i + 1]], [Vector2(.1, .1), Vector2(.2, .1), Vector2(.2, .2)], [X.w[0], X.w[i], X.w[i + 1]], m, 0.0)
static func face(b: BodyBuilder, P: Array, T: Array, W: Array, m: Vector3, smooth := .15) -> void:
	var nn: Vector3 = (P[2] - P[0]).cross(P[1] - P[0]); var out := nn.dot((P[0] + P[2]) * .5 - m) >= 0
	for i in range(1, P.size() - 1): var t := [0, i, i + 1] if out else [0, i + 1, i]; b.tri([P[t[0]], P[t[1]], P[t[2]]], [T[t[0]], T[t[1]], T[t[2]]], [W[t[0]], W[t[1]], W[t[2]]], m, smooth)
static func cone(b: BodyBuilder, c: Vector3, dir: Vector3, L: float, w: float, W: Array) -> void:
	var d := dir.normalized(); var s := d.cross(Vector3.FORWARD if absf(d.z) < .8 else Vector3.UP).normalized() * w; var q := d.cross(s).normalized() * w; var tip := c + d * L; var B0 := [c + s, c + q, c - s, c - q]; for i in 4: face(b, [tip, B0[i], B0[(i + 1) % 4]], [Vector2(0, 0), Vector2(.2, .6), Vector2(0, .6)], [W, W, W], c, .2)
static func tusk(b: BodyBuilder, c: Vector3, dir: Vector3, bend: Vector3, L: float, w: float, W: Array, steps := 5) -> void:
	var P := [c]; var R := [w]; var d := dir.normalized(); for i in steps: d = (d + bend * (1.0 / steps)).normalized(); P.append(P[-1] + d * L / steps); R.append(w * (1 - (i + 1.0) / steps) + .003)
	Wear.tube(b, P, R, [W], 5)
## a flat blade: feather, petal, leaf, plate
static func feather(b: BodyBuilder, c: Vector3, dir: Vector3, L: float, w: float, up: Vector3, W: Array, notch := .0) -> void:
	var s := dir.cross(up).normalized(); var n := s.cross(dir).normalized(); var P := [c, c + dir * L * .35 + s * w + n * w * .2, c + dir * L, c + dir * L * .35 - s * w + n * w * .2]; var mid := c + dir * L * .4 + n * w * .45
	for i in 4: for o in [1, -1]: face(b, [mid + n * .002 * o, P[i] + n * .002 * o, P[(i + 1) % 4] + n * .002 * o], [Vector2(.5, .4), Vector2(.5 + [0, .3, 0, -.3][i], [0, .35, 1, .35][i]), Vector2(.5 + [0, .3, 0, -.3][(i + 1) % 4], [0, .35, 1, .35][(i + 1) % 4])], [W, W, W], mid - n * .1 * o, .3)

# ---- collars ----------------------------------------------------------------------------------------------
static func collar(b: BodyBuilder, kind: String, p: Dictionary, e: float) -> void:
	var nj: Vector3 = b.joint[BodyBuilder.NECK]; var r := .068 + .02 * b.b("neck") + .008 * b.b("fat"); var k := 1 + .8 * num(p, "collar"); var W := [BodyBuilder.CHEST, BodyBuilder.NECK, .8]
	var ringy := func(L: Array, open := 0.0, lin := true) -> void: # [radius, height, forward lean]
		var P := []; var WW := []; for q: Array in L:
			var rp := []; var rw := []; for j in (12 if open == 0 else 13): var a := TAU * j / 12.0 if open == 0 else lerpf(open, TAU - open, j / 12.0); rp.append(Vector3(sin(a) * q[0], nj.y + q[1] + (q[2] if q.size() > 2 else 0.0) * -cos(a), nj.z - cos(a) * q[0] * 1.06)); rw.append(W)
			P.append(rp); WW.append(rw)
		grid(b, P, WW, open == 0, Vector2(3, .5), lin, Vector3(0, 0, nj.z))
	match kind:
		"rib": ringy.call([[r + .012, .01], [r + .022, -.012], [r + .03, -.03]], 0.0, false)
		"roll": ringy.call([[r + .004, .06 * k], [r + .02, .062 * k], [r + .026, .02], [r + .024, -.03]], 0.0, false)
		"turtle": ringy.call([[r, .075 * k], [r + .01, .03], [r + .02, -.03]], 0.0, false)
		"mandarin": ringy.call([[r + .012, .045 * k], [r + .02, -.025]], .14)
		"funnel": ringy.call([[r + .055, .1 * k, .01], [r + .04, .04], [r + .035, -.035]])
		"cowl": ringy.call([[r + .02, .035], [r + .055, .04 * k, -.01], [r + .075 * k, .0, -.02], [r + .06, -.05, -.03]])
		"stand": ringy.call([[r + .075, .17 * k, .0], [r + .04, .06], [r + .025, -.03]], .55)
		"tower": ringy.call([[r + .1 * k, .27 * k, .03], [r + .06, .12], [r + .03, -.04]], .75)
		"shirt": b._collar(.022, .03 + .02 * num(p, "collar"))
		"wide": b._collar(.04, .075 * k)
		"dagger": for s in [-1, 1]: var q0 := surf(b, .03, s * .2, e + .012); for o in [1]: face2(b, [q0, surf(b, .08, s * 1.1, e + .016), surf(b, .3 * k, s * .62, e + .02)], [W, W, W])
		"peter":
			for s in [-1, 1]:
				var P := []; var WW := []
				for i in 3: var rp := []; var rw := []; P.append(rp); WW.append(rw); for j in 6: var a: float = s * lerpf(.1, PI, j / 5.0); var q := [r + .004, r + .045 * k, r + .062 * k][i] as float; rp.append(Vector3(sin(a) * q, nj.y + [.014, .0, -.03][i], nj.z - cos(a) * q * 1.12)); rw.append(W)
				grid(b, P, WW, false, Vector2(1.5, .3), true, Vector3(0, 0, nj.z), .5, s < 0)
		"sailor":
			b.patch(func(u: float, v: float) -> Vector3: return surf(b, .03 + .3 * k * v, PI + lerpf(-1.15, 1.15, u) * (1 - .1 * v), e + .014), 6, 3, func(_u: float, v: float) -> Array: return b.tw(1 - .3 * v), true)
			for s in [-1, 1]: face2(b, [surf(b, .03, s * 1.6, e + .014), surf(b, .05, s * .7, e + .016), surf(b, .36, s * .04, e + .02), surf(b, .16, s * 1.0, e + .018)], [W, W, b.tw(.64), W])
		"ruff": _frill(b, nj + Vector3(0, .02, 0), r + .01, r + .1 * k, .028, 28, W, 2)
		"frill": _frill(b, nj + Vector3(0, .012, 0), r + .006, r + .05 * k, .018, 22, W, 1)
		"bertha": _tier(b, .05, .22 * k, e + .012, .035, .02, 20)
		"fan": for i in 9: var a := lerpf(-1.15, 1.15, i / 8.0); feather(b, nj + Vector3(sin(a) * r * .9, -.01, .035 + r * .5), Vector3(sin(a) * .95, cos(a) * .9 + .1, .28).normalized(), .3 * k, .055, Vector3(0, .2, 1), W)
		"halo": for i in 11: var a := lerpf(-1.5, 1.5, i / 10.0); feather(b, nj + Vector3(sin(a) * r, .0, .06 + r * .4), Vector3(sin(a), cos(a) + .2, .2).normalized(), (.24 + .12 * (i % 2)) * k, .03, Vector3(0, 0, 1), W)
		"fur": Wear.tube(b, _ring_path(b, .055, .5, e + .03, 11), [.03, .042 * k, .048 * k, .05 * k, .052 * k, .052 * k, .052 * k, .05 * k, .048 * k, .042 * k, .03], [W], 6)
		"bolster": Wear.tube(b, _ring_path(b, .03, 0.0, e + .05 * k, 13), [.05 * k], [W], 7)
		"notch", "peak", "shawl":
			var lo := .5 if kind != "shawl" else .62; var wd := .3 * k
			for s in [-1, 1]: b.patch(func(u: float, v: float) -> Vector3: var g := .06 + .46 * (1 - v); var pk := wd * ({notch = 1 - absf(v - .35) * 1.5, peak = 1.35 - absf(v - .28) * 2.4, shawl = 1.0 - .75 * v * v}[kind] as float); return surf(b, lerpf(.035, lo, v), s * (g + maxf(pk, .02) * u), e * (.7 if v < .01 else 1.0) + .011), 2, 6, func(_u: float, v: float) -> Array: return b.tw(1 - lerpf(.035, lo, v)), true, Vector2(.4, 1.4))
			b._collar(.02, .05 * k)
		"bow": for s in [-1, 1]: feather(b, surf(b, .1, 0, e + .03), Vector3(s, .25, -.1).normalized(), .13 * k, .045, Vector3(0, 0, -1), W); feather(b, surf(b, .1, 0, e + .025), Vector3(s * .35, -1, -.05).normalized(), .2 * k, .03, Vector3(0, 0, -1), W)
		"jabot": for i in 4: b.patch(func(u: float, v: float) -> Vector3: return surf(b, .07 + i * .075 + v * .09, lerpf(-.3, .3, u) * (1 - i * .12) * k, e + .012 + .04 * v + (.008 if int(u * 4 + .5) % 2 == 0 else 0.0)), 4, 1, func(_u: float, _v: float) -> Array: return b.tw(.8), true, Vector2(1, .3))
		"chain": Wear.tube(b, _ring_path(b, .1, 0.0, e + .02, 14), [.012, .016], [W], 4)
		"cage": for i in 3: ringy.call([[r + .03 + .02 * i, .03 + i * .045 + .006], [r + .03 + .02 * i, .03 + i * .045 - .006]]); for q in [1]: for j in 6: var a := TAU * j / 6; Wear.tube(b, [nj + Vector3(sin(a) * (r + .02), -.03, -cos(a) * (r + .02)), nj + Vector3(sin(a) * (r + .075), .13, -cos(a) * (r + .075))], [.005, .005], [W], 3)
static func face2(b: BodyBuilder, P: Array, W: Array) -> void: # a flap you can see from both sides. W: one binding, or one for each point
	if not W[0] is Array: var one := W; W = P.map(func(_q: Vector3) -> Array: return one)
	var m := Vector3.ZERO; for q: Vector3 in P: m += q / P.size()
	var n: Vector3 = (P[1] - P[0]).cross(P[2] - P[0]).normalized(); if n.dot(Vector3(m.x, 0, m.z)) < 0: n = -n
	var T := []; for q: Vector3 in P: T.append(Vector2(q.x * 4, q.y * 4))
	for o in [1.0, -1.0]: face(b, P.map(func(q: Vector3) -> Vector3: return q + n * .0015 * o), T, W, m - n * o * .1, .2)
static func _ring_path(b: BodyBuilder, d: float, gap: float, inf: float, n: int) -> Array:
	var P := []; for i in n: var a := lerpf(gap, TAU - gap, i / float(n - 1)); P.append(surf(b, d - .03 * -cos(a), a, inf))
	return P
static func _frill(b: BodyBuilder, c: Vector3, r0: float, r1: float, amp: float, n: int, W: Array, layers := 1) -> void:
	for l in layers:
		var P := []; var WW := []; for i in 2: var rp := []; var rw := []; P.append(rp); WW.append(rw); for j in n: var a := TAU * j / n; var q := r0 if i == 0 else r1 * (1 - .14 * l); rp.append(c + Vector3(sin(a) * q, (amp * (1 if (j + l) % 2 == 0 else -1) if i == 1 else 0.0) + l * .03, -cos(a) * q * 1.05)); rw.append(W)
		grid(b, P, WW, true, Vector2(n * .25, .5), true, Vector3(c.x, 0, c.z), .0)
## a flounce: hangs from d0 to d1 standing further off at the bottom, crimped
static func _tier(b: BodyBuilder, d0: float, d1: float, i0: float, out: float, amp: float, n: int, hf := "", prof := []) -> void:
	var P := []; var W := []; for i in 3: var rp := []; var rw := []; P.append(rp); W.append(rw); for j in n: var a := TAU * j / n; var d := lerpf(d0, d1 + hem(hf, a, j) * .5, i / 2.0); var base := along(prof, d) if prof.size() else 0.0; rp.append(surf(b, d, a, base + i0 + out * i / 2.0 + (amp * (j % 2) * i / 2.0))); rw.append(wt(b, d, sin(a)))
	grid(b, P, W, true, Vector2(n * .25, .4), true, Vector3.ZERO, .3)

# ---- closures ---------------------------------------------------------------------------------------------
static func close(b: BodyBuilder, kind: String, p: Dictionary, e: Callable, lo: float) -> void:
	lo = minf(lo - .05, 1.0); var n := 5
	var at := func(d: float, a: float, up := .006) -> Vector3: return surf(b, d, a, e.call(d) + up)
	var btn := func(d: float, a: float, z := .016) -> void: b._box(at.call(d, a, .01), Vector3(z, z, .008), wt(b, d, sin(a)))
	match kind:
		"buttons": strip(b, .05, lo, 0, .09, e); b.region(p, "hardware", "enamel", p.get("c2", "#c8b48c")); for i in n: btn.call(lerpf(.12, lo - .03, i / float(n - 1)), 0.0)
		"double": b.region(p, "hardware", "brass", "#a8803a"); for i in 4: for s in [-1, 1]: btn.call(lerpf(.34, minf(lo, .82), i / 3.0), s * .34, .02)
		"zip": b.region(p, "hardware", "brass", "#8a8a90"); strip(b, .06, lo, 0, .035, e, .008)
		"biker": b.region(p, "hardware", "brass", "#a8a8b0"); strip(b, .1, lo, .55, .035, e, .01, -.62); for i in 2: btn.call(.1, [-.5, .75][i], .018)
		"toggles": strip(b, .05, lo, 0, .09, e); for i in 4: var d := lerpf(.16, lo - .06, i / 3.0); b.region(p, "hardware", "wood", "#6a4a2a"); Wear.tube(b, [at.call(d, -.16, .016), at.call(d, .16, .016)], [.007, .011, .007] if false else [.009, .009], [wt(b, d, 0)], 4); b.trim_style(p, "leather"); strip(b, d - .008, d + .008, 0, .3, e, .007)
		"laces": for i in 7: var d := lerpf(.12, lo - .03, i / 6.0); for s in [-1, 1]: b.region(p, "laces", "cloth", "#efe8cf"); Wear.tube(b, [at.call(d, -s * .1, .01), at.call(d + lo * .11, s * .1, .012)], [.004, .004], [wt(b, d, 0)], 3)
		"backlaces": for i in 8: var d := lerpf(.1, lo - .03, i / 7.0); for s in [-1, 1]: b.region(p, "laces", "cloth", "#efe8cf"); Wear.tube(b, [at.call(d, PI - s * .13, .01), at.call(d + lo * .09, PI + s * .13, .012)], [.005, .005], [wt(b, d, 0)], 3)
		"buckles": for i in 4: var d := lerpf(.16, minf(lo, .95) - .05, i / 3.0); b.region(p, "panel", "leather", p.get("c2", "#3a2a22")); band(b, d - .018, d + .018, e, .006); b.region(p, "hardware", "brass", "#a8a8b0"); btn.call(d, .0, .034)
		"wrap": b.trim_style(p); b.patch(func(u: float, v: float) -> Vector3: var d := lerpf(.05, lo, v); return at.call(d, lerpf(-.62, .75, v) + lerpf(.09, -.09, u) , .01), 1, 7, func(_u: float, v: float) -> Array: return wt(b, lerpf(.05, lo, v), 0), true, Vector2(.2, 2))
		"frogs": for i in 5: var d := lerpf(.13, minf(lo, .8), i / 4.0); b.trim_style(p, "cloth"); for s in [-1, 1]: Wear.tube(b, [at.call(d, 0, .012), at.call(d - .025, s * .2, .012), at.call(d, s * .36, .012), at.call(d + .025, s * .2, .012), at.call(d, 0, .012)], [.005], [wt(b, d, 0)], 3)
		"pins": b.region(p, "hardware", "brass", "#c8c8d0"); for i in 5: var d := lerpf(.15, minf(lo, .9), i / 4.0); Wear.tube(b, [at.call(d, -.16, .01), at.call(d - .02, .0, .018), at.call(d, .16, .01), at.call(d + .016, .0, .018), at.call(d, -.16, .01)], [.0035], [wt(b, d, 0)], 3)
		"snap": strip(b, .05, lo, 0, .16, e, .008); b.region(p, "hardware", "brass", "#c8c8d0"); for i in 6: for s in [-1, 1]: btn.call(lerpf(.1, lo - .03, i / 5.0), s * .1, .009)
static func strip(b: BodyBuilder, d0: float, d1: float, a: float, w: float, e: Callable, up := .006, shear := 0.0) -> void: b.patch(func(u: float, v: float) -> Vector3: var d := lerpf(d0, d1, v); return surf(b, d, a + shear * v + lerpf(-w, w, u), e.call(d) + up), 1, 7, func(_u: float, v: float) -> Array: return wt(b, lerpf(d0, d1, v), 0), false, Vector2(w * 2, 2 * (d1 - d0)))
static func band(b: BodyBuilder, d0: float, d1: float, e: Callable, up := .008, n := 12) -> void:
	var P := []; var W := []; for d: float in [d0, d1]: var rp := []; var rw := []; P.append(rp); W.append(rw); for j in n: var a := TAU * j / n; rp.append(surf(b, d, a, e.call(d) + up)); rw.append(wt(b, d, sin(a)))
	grid(b, P, W, true, Vector2(3, .2))

# ---- extras -----------------------------------------------------------------------------------------------
static func extra(b: BodyBuilder, x: Array, p: Dictionary, e: Callable, L: float) -> void:
	var at := func(d: float, a: float, up := .008) -> Vector3: return surf(b, d, a, e.call(d) + up)
	var main := func() -> void: b.style_slot(p)
	var c := 1 + .6 * num(p, "count")
	match x[0]:
		"belt": b.region(p, "panel", "leather", p.get("c2", "#3a2a22")); band(b, x[1] - .03, x[1] + .03, e, .012); b.region(p, "hardware", "brass", "#a8803a"); b._box(at.call(x[1], 0, .018), Vector3(.045, .05, .01), wt(b, x[1], 0))
		"sash": b.trim_style(p); band(b, x[1] - .06, x[1] + .06, e, .014); for s in [0, 1]: feather(b, at.call(x[1], .7, .022), Vector3(.25 + .2 * s, -1, -.1).normalized(), .34, .035, Vector3(0, 0, -1), wt(b, x[1], 1))
		"obi": b.trim_style(p); band(b, x[1] - .13, x[1] + .13, e, .016); b._box(at.call(x[1], PI, .05), Vector3(.2, .17, .07), b.tw(1 - x[1])); b.region(p, "laces", "cloth", "#c8452c"); band(b, x[1] - .012, x[1] + .012, e, .024)
		"pockets": b.region(p, "panel", p.get("mat", "cloth"), "#" + Color(p.get("c1", "#777777")).darkened(.12).to_html(false)); var d: float = x[1]; for s in [-1, 1]: b.patch(func(u: float, v: float) -> Vector3: return at.call(d + .13 * v, s * .72 + lerpf(-.26, .26, u) * -s * s, .01), 2, 1, func(_u: float, _v: float) -> Array: return wt(b, d, s), false, Vector2(.4, .3))
		"chest": b.trim_style(p); for s in [-1, 1]: b.patch(func(u: float, v: float) -> Vector3: return at.call(.24 + .13 * v, s * .5 + lerpf(-.2, .2, u), .01), 2, 1, func(_u: float, _v: float) -> Array: return b.tw(.7), false, Vector2(.4, .3))
		"bellows": b.trim_style(p); for i in int(3 * c): for s in [-1, 1]: var d := .3 + i * .22; b._box(at.call(d, s * .75, .025), Vector3(.1, .1, .05), wt(b, d, s))
		"tiers": for i in int(x[1]): var q0 := lerpf(x[2], L, i / float(x[1])); var q1 := lerpf(x[2], L, (i + 1.3) / x[1]); _alt(b, p, i % 2 == 0); _tier(b, q0, minf(q1, 2.95), .012, x[3] if x.size() > 3 else .06, .022, 20, "", _pf(e))
		"ruffle": b.trim_style(p); _tier(b, x[1], x[1] + x[2], .006, .05, .024, 24, "", _pf(e))
		"peplum": main.call(); _tier(b, .58, .95 + .2 * num(p, "len"), .008, .1, .012, 16, x[1] if x.size() > 1 else "", _pf(e))
		"fringe": b.trim_style(p); for i in int(26 * c): var a := TAU * i / int(26 * c); var P0: Vector3 = at.call(x[1], a, .006); var P1 := surf(b, minf(x[1] + x[2] * (1 + .2 * (i % 3)), 2.95), a + .03 * (i % 2), e.call(x[1]) + .02); var w := .011; var t := Vector3(cos(a), 0, sin(a)) * w; face2(b, [P0 - t, P0 + t, P1 + t * .6, P1 - t * .6], [wt(b, x[1], sin(a)), wt(b, x[1], sin(a)), wt(b, x[1] + x[2], sin(a)), wt(b, x[1] + x[2], sin(a))])
		"yoke": b.region(p, "panel", p.get("mat", "cloth"), p.get("c2", "#4a4048")); b.patch(func(u: float, v: float) -> Vector3: return at.call(.05 + (.17 + (.09 * (1 - absf(u - .5) * 2) if x.size() > 1 else 0.0)) * v, PI + lerpf(-1.3, 1.3, u), .007), 6, 2, func(_u: float, _v: float) -> Array: return b.tw(.86)); for s in [-1, 1]: b.patch(func(u: float, v: float) -> Vector3: return at.call(.06 + (.13 + (.09 * (1 - absf(u - .5) * 2) if x.size() > 1 else 0.0)) * v, s * .62 + lerpf(-.5, .5, u), .007), 4, 2, func(_u: float, _v: float) -> Array: return b.tw(.86))
		"side": b.region(p, "panel", p.get("mat", "cloth"), p.get("c2", "#4a4048")); for s in [-1, 1]: strip(b, .22, minf(L, 1.0), s * PI / 2, .24, e, .006)
		"centre": b.region(p, "panel", p.get("mat", "cloth"), p.get("c2", "#4a4048")); strip(b, x[1] if x.size() > 1 else .06, minf(L, 2.8) - .01, 0, x[2] if x.size() > 2 else .3, e, .007)
		"half": b.region(p, "panel", p.get("mat", "cloth"), p.get("c2", "#4a4048")); b.patch(func(u: float, v: float) -> Vector3: var d := lerpf(.045, minf(L, 1.0) - .01, v); return at.call(d, lerpf(0, PI, u), .006), 6, 7, func(_u: float, v: float) -> Array: return wt(b, lerpf(.045, minf(L, 1.0), v), 1))
		"hoops": b.trim_style(p); for i in int(x[1] * c): var d := lerpf(x[2], L, (i + 1.0) / int(x[1] * c)); band(b, d - .018, d + .018, e, .006, 16)
		"bars": b.trim_style(p); for j in int(x[1]): var a = TAU * (j + .5) / x[1]; var P := []; for i in 6: P.append(at.call(lerpf(x[2], L, i / 5.0), a, .008)); if i == 5: Wear.tube(b, P, [.009], _ws(b, x[2], L, sin(a), 6), 4)
		"spine": b.region(p, "nails", "enamel", p.get("c2", "#d8ccb0")); for i in int(8 * c): var d := lerpf(.06, minf(L, .95), i / (8.0 * c)); cone(b, at.call(d, PI, 0), Vector3(0, .5, 1), (.05 + .035 * sin(i / (8.0 * c) * PI)) * (1 + num(p, "volume")), .022, wt(b, d, 0))
		"plates": b.region(p, "panel", "enamel", p.get("c2", "#a8a8b0")); for i in int(5 * c): var d := lerpf(.14, minf(L, .9), i / (5.0 * c)); for s in [-1, 1]: b.patch(func(u: float, v: float) -> Vector3: return at.call(d + .11 * v, s * lerpf(.05, 1.25, u), .01 + .022 * v), 4, 1, func(_u: float, _v: float) -> Array: return b.tw(1 - d), true, Vector2(.6, .2))
		"ribs": b.region(p, "nails", "enamel", p.get("c2", "#efe8cf")); for i in int(5 * c): var d := .22 + i * .075; for s in [-1, 1]: Wear.tube(b, [at.call(d - .03, s * .06, .008), at.call(d, s * .7, .016), at.call(d - .02, s * 1.5, .012), at.call(d - .05, s * 2.6, .008)], [.008, .011, .009, .006], [b.tw(1 - d)], 4)
		"harness": b.region(p, "panel", "leather", p.get("c2", "#2a2024")); for s in [-1, 1]: b._strap([[.98, .8 * s], [.8, .55 * s], [.6, .2 * s], [.45, .0], [.3, -.5 * s]], .016, e.call(.4) + .012); b._strap([[.98, PI - .8 * s], [.75, PI], [.45, PI + .9 * s]], .016, e.call(.4) + .012); band(b, .5, .54, e, .012); band(b, .68, .72, e, .012)
		"bandolier": b.region(p, "panel", "leather", p.get("c2", "#3a2a22")); b._strap([[.97, -.9], [.8, -.5], [.6, .1], [.4, .7], [.28, 1.6], [.3, 2.6], [.55, PI + .1], [.8, PI + .5], [.97, PI + 1.1]], .024, e.call(.4) + .014); b.region(p, "hardware", "brass", "#a8803a"); for i in 6: var q := i / 5.0; b._box(surf(b, lerpf(.22, .64, q), lerpf(-.45, .85, q), e.call(.4) + .03), Vector3(.016, .045, .018), b.tw(.55))
		"bowback": b.trim_style(p); for s in [-1, 1]: feather(b, at.call(x[1], PI, .02), Vector3(s, .28, .15).normalized(), .26 * (1 + num(p, "volume")), .09, Vector3(0, 0, 1), wt(b, x[1], 0)); feather(b, at.call(x[1], PI, .018), Vector3(s * .35, -1, .12).normalized(), .42, .05, Vector3(0, 0, 1), wt(b, x[1], 0))
		"tabard": b.trim_style(p); for f in [0.0, PI]: b.patch(func(u: float, v: float) -> Vector3: var d := lerpf(.03, L * .9, v); return at.call(d, f + lerpf(-.62, .62, u) * (1.0 if d < .8 else .85), .016), 3, 7, func(u: float, v: float) -> Array: return wt(b, lerpf(.03, L * .9, v), (u - .5) * (1 if f == 0 else -1)), true, Vector2(1, 2))
		"bib": b.region(p, "panel", "cloth", p.get("c2", "#efe8cf")); b.patch(func(u: float, v: float) -> Vector3: return at.call(lerpf(.05, .5, v), lerpf(-.5, .5, u) * (1 - v * .35), .008), 4, 4, func(_u: float, _v: float) -> Array: return b.tw(.7))
		"cage":
			var CP := [[.8, .03], [1.0, .16], [1.4, .27], [1.9, .33], [2.5, .35], [2.85, .35]]; b.trim_style(p, "wood"); for q: Array in CP.slice(1): var P := []; for j in 16: P.append(surf(b, q[0] + .1 * num(p, "len"), TAU * j / 16, q[1] * (1 + .7 * num(p, "volume")))); if j == 15: Wear.tube(b, P, [.011], range(16).map(func(z: int) -> Array: return wt(b, q[0], sin(TAU * z / 16))), 4, true)
			for j in 10: var a := TAU * j / 10; Wear.tube(b, CP.map(func(q: Array) -> Vector3: return surf(b, q[0] + .1 * num(p, "len"), a, q[1] * (1 + .7 * num(p, "volume")))), [.009], CP.map(func(q: Array) -> Array: return wt(b, q[0], sin(a))), 3)
		"capelet": main.call(); var P := []; var W := []; for i in 5: var rp := []; var rw := []; P.append(rp); W.append(rw); for j in 17: var a := lerpf(.12, TAU - .12, j / 16.0); rp.append(cape_at(b, x[1] * i / 4.0, a, .05, .02)); rw.append([BodyBuilder.CHEST, BodyBuilder.SPINE, .9]); if i == 4 and j == 16: grid(b, P, W, false, Vector2(4, 1), true)
		"studs": b.region(p, "hardware", "brass", "#c8c8d0"); for i in int(14 * c): var a := i * 2.399; var d := .12 + .55 * fmod(i * .618, 1.0); cone(b, at.call(d, a, .0), surf(b, d, a, 1.0) - surf(b, d, a, 0), .03, .01, b.tw(1 - d))
		"patches": for i in int(6 * c): b.region(p, "panel", ["cloth", "denim", "corduroy"][i % 3], Color(p.get("c2", "#a87a4a")).lightened(.1 * (i % 3))); var a := i * 2.2 + .4; var d := .2 + .5 * fmod(i * .37, 1.0); b.patch(func(u: float, v: float) -> Vector3: return at.call(d + .12 * v, a + lerpf(-.2, .2, u), .006), 2, 1, func(_u: float, _v: float) -> Array: return b.tw(1 - d), false, Vector2(.3, .3))
		"vents": b.region(p, "panel", "rubber", "#1c1a20"); for s in [-1, 1]: for i in 4: b.patch(func(u: float, v: float) -> Vector3: return at.call(.28 + i * .05 + .02 * v, s * .8 + lerpf(-.22, .22, u), .006 + .012 * v), 1, 1, func(_u: float, _v: float) -> Array: return b.tw(.65), true)
		"tubes": b.region(p, "panel", "rubber", p.get("c2", "#2a2830")); for s in [-1, 1]: Wear.tube(b, [at.call(.1, s * .4, .015), at.call(.28, s * 1.2, .06), at.call(.5, s * 1.9, .07), at.call(.66, s * 2.7, .02)], [.014, .018, .018, .014], [b.tw(.5)], 5)
		"feathers":
			for r in int(x[1] * c): for i in 14: var a := TAU * (i + .5 * (r % 2)) / 14; var d := lerpf(x[2], L, r / float(x[1])); _alt(b, p, r % 2 == 0); feather(b, at.call(d, a, .004), (surf(b, d + .4, a, e.call(d) + .16) - surf(b, d, a, e.call(d))).normalized(), .15 + .03 * r, .035, Vector3(sin(a), .2, -cos(a)), wt(b, d + .1, sin(a)))
		"scarf": b.trim_style(p); Wear.tube(b, _ring_path(b, .05, 0.0, e.call(.05) + .03, 11), [.034], [[BodyBuilder.CHEST, BodyBuilder.NECK, .8]], 6)
		"train": main.call(); b.patch(func(u: float, v: float) -> Vector3: return surf(b, lerpf(.7, 2.93, v), PI + lerpf(-.7, .7, u) * (1 + .3 * v), e.call(.9) + .02 + .36 * v * v), 5, 6, func(u: float, v: float) -> Array: return wt(b, lerpf(.7, 2.6, v), (u - .5) * -1), true, Vector2(2, 3))
		"buttonsback": b.region(p, "hardware", "enamel", p.get("c2", "#c8b48c")); for i in 8: b._box(at.call(.08 + i * .08, PI, .008), Vector3(.014, .014, .01), b.tw(.8 - i * .07))
		"key": b.style("brass", p.get("c2", "#a8803a")); Wear.tube(b, [at.call(.3, PI, -.01), at.call(.3, PI, .09)], [.012, .012], [b.tw(.7)], 5); for s in [-1, 1]: feather(b, at.call(.3, PI, .1), Vector3(s, 0, .1), .12, .06, Vector3(0, 0, 1), b.tw(.7))
		"mirror": b.style("chrome", "#c8d0d8"); for i in int(9 * c): var a := i * 2.399; var d := .15 + .5 * fmod(i * .618, 1.0); var q: Vector3 = at.call(d, a, .012); b._box(q, Vector3(.07, .07, .01) if absf(cos(a)) > .5 else Vector3(.01, .07, .07), b.tw(1 - d))
static func _alt(b: BodyBuilder, p: Dictionary, one: bool, m := "cloth") -> void:
	if one: b.style_slot(p, m)
	else: b.trim_style(p, m)
static func _ws(b: BodyBuilder, d0: float, d1: float, sn: float, n: int) -> Array:
	var o := []; for i in n: o.append(wt(b, lerpf(d0, d1, i / float(n - 1)), sn))
	return o
static func _pf(e: Callable) -> Array:
	var o := []; for i in 16: o.append([i * .2, e.call(i * .2)])
	return o

# ---- whole garments ---------------------------------------------------------------------------------------
static func wear(b: BodyBuilder, S: Dictionary, p: Dictionary, under := false) -> void:
	var e := .035 * maxf(num(p, "fit"), -.25); var pf: Array = S.get("prof", [[0, .014]]); b.style_slot(p, S.get("m", "cloth"), "#8a8478"); var vol := 1 + .8 * num(p, "volume"); var L: float = S.hem + (.9 if S.hem > .95 else .3) * num(p, "len"); var fl := .16 * num(p, "flare")
	var info := shell(b, S, p, e, .016 if under else 9.0); var off := func(d: float) -> float: return minf(maxf(along(pf, d) * vol + e + fl * smoothstep(.75, maxf(L, 1.0), d), .007) + S.get("rib", 0.0), .016 if under and d < 1.4 else 9.0)
	var sl: Dictionary = {}; for s in [-1, 1]:
		var seg: Array = S.get("sl_l" if s < 0 else "sl_r", S.get("sl", [])); if seg.is_empty() or (under and b.osl_ > .2): continue
		b.style_slot(p, S.get("m", "cloth"), "#8a8478"); if (p.get("reg", {}) as Dictionary).has("sleeve_r") and s > 0: b.region(p, "sleeve_r", S.get("m", "cloth"), p.get("c1", "#8a8478"))
		elif (p.get("reg", {}) as Dictionary).has("sleeves"): b.region(p, "sleeves", S.get("m", "cloth"), p.get("c1", "#8a8478"))
		elif S.get("sleeve2", false): b.trim_style(p, S.get("m", "cloth"))
		var many: Array = seg if seg[0][0] is Array else [seg]; for i in many.size(): sleeve(b, s, many[i], p, e, i == 0 and many[i][0][0] < .1, S.get("gath", 0.0)); if S.get("sleeve2", false) and many.size() > 1: if i % 2 == 0: b.style_slot(p, S.get("m", "cloth"))
		if S.has("cuff"): var u := end_u(many[-1], p); var J: Vector3 = b.joint[BodyBuilder.ARM_L if s < 0 else BodyBuilder.ARM_R]; var c: Array = S.cuff; b.region(p, "cuff", S.get("mt", "cloth"), p.get("c2", "#" + Color(p.get("c1", "#888888")).darkened(.3).to_html(false))); var cl: float = c[0] * (1 + .8 * num(p, "cuff")); var R := [b.limb_ring(J, b.arm_y(u - cl), Vector2.ONE * (b.arm_r(u - cl) + c[1]), 0, b.arm_w(s, u - cl), 0), b.limb_ring(J, b.arm_y(u), Vector2.ONE * (b.arm_r(u) + c[2]), 0, b.arm_w(s, u), .2)]; b.loft(R, 2.0); b._flip_loft(R)
	if not under:
		for q: Variant in S.get("sh", []): var kind: String = q if q is String else q[0]; for s in [-1, 1]: if q is String or q[1] == s: b.style_slot(p, S.get("m", "cloth")) if not kind in ["spikes", "epaulette", "horn"] else b.region(p, "nails", "brass", p.get("c2", "#c8b48c")); shoulder(b, kind, s, p, e)
	for q: Array in S.get("x", []): if not under or q[0] in ["tiers", "peplum"] and L > 1.2: extra(b, q, p, off, L)
	if S.has("cl") and not under: b.trim_style(p, S.get("mt", "cloth")); close(b, S.cl, p, off, L)
	if S.has("col") and not (under and S.col in ["fan", "halo", "tower", "stand", "fur", "bolster", "bertha", "cage", "funnel", "ruff", "sailor"]): b.region(p, "collar", S.get("mt", S.get("m", "cloth")), p.get("c2", p.get("c1", "#888888")) if S.get("col2", true) else p.get("c1", "#888888")); collar(b, S.col, p, e + along(pf, .05))
	for q: Array in S.get("straps", []): b.style_slot(p, S.get("m", "cloth")); for s in [-1, 1]: b._strap([[1 - q[0], q[1] * s], [.95, .75 * s], [.975, 1.6 * s], [.92, PI - q[1] * s], [1 - q[2], PI - q[1] * s]], q[3], along(pf, .2) + .002)
## trousers: a waist, two legs, and whatever happens on the way down
static func legs(b: BodyBuilder, S: Dictionary, p: Dictionary, under := false) -> void:
	var e := .004 if under else .012 + .03 * maxf(num(p, "fit"), -.3); b.style_slot(p, S.get("m", "cloth"), "#3a3a5c"); var top: float = clampf(S.get("rise", .33) + .14 * num(p, "rise"), .16, .74); var seat: float = S.get("seat", 0.0); var R := []; for q: float in [top, lerpf(top, .3, .5), .3, .13, .04, -.02]: if q <= top: R.append(b.torso_ring(maxf(q, 0), e + seat * sin(clampf(1 - q / top, 0, 1) * PI * .6), q * 1.5, minf(q, 0) * .5))
	if S.has("leg"):
		b.loft(R, 2.0, true, 2); var G: Array = S.leg; var L := Tailor.leg_end(S, p); var fl := .06 * num(p, "flare"); var vol := 1 + .8 * num(p, "volume")
		for s in [-1, 1]:
			var LG: Array = S.get("leg_r", G) if s > 0 else G; b.style_slot(p, S.get("m", "cloth"), "#3a3a5c"); if s > 0 and S.get("two", false): b.trim_style(p, S.get("m", "cloth"))
			var J: Vector3 = b.joint[BodyBuilder.THIGH_L if s < 0 else BodyBuilder.THIGH_R]; var Q := []; var hr: float = b.leg_r(0) + e + .004 + along(LG, 0) * .4; Q.append(b.limb_ring(J, J.y + hr * .95, Vector2(hr * .5, hr * .6), 0, [BodyBuilder.HIPS, BodyBuilder.HIPS, 1.0], 0, 8, -s * .02)); Q.append(b.limb_ring(J, J.y + hr * .5, Vector2(hr * .86, hr * .9), 0, [BodyBuilder.HIPS, BodyBuilder.THIGH_L if s < 0 else BodyBuilder.THIGH_R, .65], .1, 8, -s * .008))
			var end: float = minf(LG[-1][0] + .5 * num(p, "len"), 1.97); var us := []; for q: Array in LG: us.append(q[0] / LG[-1][0] * end)
			var st: int = us.size() if S.get("rings", false) else (maxi(7, us.size()) if L > 1 else 5); for i in st: var u: float = lerpf(.03, end, i / float(st - 1)) if not S.get("rings", false) else us[i]; var g = e + maxf(along(LG, u / end * LG[-1][0]) * vol + fl * u / 2, -.004) + S.get("gath", 0.0) * (i % 2); var rr = b.leg_r(u) + g; Q.append(b.limb_ring(J, b.leg_y(u), Vector2(rr * .97, rr * 1.04), .006 * sin(clampf(u - 1, 0, 1) * PI), b.leg_w(s, u), u * 1.5, 8, s * maxf(g - .05, 0) * .75))
			b.loft(Q, 2.0, true, 1); b._flip_loft(Q.slice(-2))
			if S.has("cuff"): var c: Array = S.cuff; b.region(p, "cuff", S.get("mt", "cloth"), p.get("c2", "#" + Color(p.get("c1", "#3a3a5c")).lightened(.12).to_html(false))); var g := e + along(LG, LG[-1][0]) * vol + fl; var F := [b.limb_ring(J, b.leg_y(end - c[0]), Vector2.ONE * (b.leg_r(end) + (g if c[1] > 0 else 0.0) + absf(c[1])), 0, b.leg_w(s, end), 0), b.limb_ring(J, b.leg_y(end), Vector2.ONE * (b.leg_r(end) + (g if c[1] > 0 else 0.0) + absf(c[1]) + .003), 0, b.leg_w(s, end), .2)]; b.loft(F, 2.0); b._flip_loft(F)
		for q: Array in S.get("x", []): leg_extra(b, q, p, S, e, L)
	else: b.loft(R, 2.0)
	if S.has("skirt"):
		b.style_slot(p, S.get("m", "cloth"), "#3a3a5c"); var K: Dictionary = S.skirt.merged({from = 1 - top + .12}); shell(b, K, p, e); var vol := 1 + .8 * num(p, "volume"); var L: float = K.hem + .9 * num(p, "len"); var fl := .16 * num(p, "flare"); for q: Array in K.get("x", []): extra(b, q, p, func(d: float) -> float: return along(K.prof, d) * vol + e + fl * smoothstep(.75, maxf(L, 1.0), d), L)
	b.region(p, "trim", S.get("mt", "leather"), p.get("c2", "#" + Color(p.get("c1", "#3a3a5c")).darkened(.35).to_html(false))); if not under: b.loft([b.torso_ring(top + .012, e + .006, 0), b.torso_ring(top - .04, e + .008, .12)], 3.0)
	for q: Array in S.get("straps", []): for s in [-1, 1]: b._strap([[top, q[0] * s], [.8, q[0] * s * 1.05], [.95, .75 * s], [.975, 1.6 * s], [.92, PI - .5 * s], [.7, PI - .25 * s], [top, PI - q[0] * s]], q[1], maxf(b.e_top, .012) + .014)
static func leg_end(S: Dictionary, p: Dictionary) -> float: return clampf(maxf(S.leg[-1][0], S.get("leg_r", S.leg)[-1][0]) + .5 * num(p, "len"), .15, 1.97) if S.has("leg") else 0.0
static func leg_extra(b: BodyBuilder, x: Array, p: Dictionary, S: Dictionary, e: float, L: float) -> void:
	var G: Array = S.leg; var vol := 1 + .8 * num(p, "volume"); var at := func(s: int, u: float, a: float, up: float) -> Vector3: var J: Vector3 = b.joint[BodyBuilder.THIGH_L if s < 0 else BodyBuilder.THIGH_R]; var r := b.leg_r(u) + e + along(G, u) * vol + up; return Vector3(J.x + s * sin(a) * r, b.leg_y(u), J.z - cos(a) * r)
	for s in [-1, 1]:
		var W := func(u: float) -> Array: return b.leg_w(s, u)
		var bandy := func(u0: float, u1: float, up: float) -> void: var J: Vector3 = b.joint[BodyBuilder.THIGH_L if s < 0 else BodyBuilder.THIGH_R]; var q0 := b.leg_r(u0) + e + along(G, u0) * vol + up; var q1 := b.leg_r(u1) + e + along(G, u1) * vol + up; b.loft([b.limb_ring(J, b.leg_y(u0), Vector2.ONE * q0, 0, W.call(u0), 0), b.limb_ring(J, b.leg_y(u1), Vector2.ONE * q1, 0, W.call(u1), .2)], 2.0)
		var strp := func(u0: float, u1: float, a: float, w: float, up: float) -> void: b.patch(func(u: float, v: float) -> Vector3: return at.call(s, lerpf(u0, u1, v), a + lerpf(-w, w, u) * s, up), 1, 6, func(_u: float, v: float) -> Array: return W.call(lerpf(u0, u1, v)), true, Vector2(.3, 2))
		match x[0]:
			"knee": b.trim_style(p, "leather"); b._box(at.call(s, .98, 0, .008), Vector3(.1, .14, .03), W.call(1.0))
			"stripe": b.trim_style(p); strp.call(.04, L - .02, PI / 2, .22, .006)
			"front": b.trim_style(p); strp.call(.06, L - .02, 0, .5, .006)
			"cargo": b.trim_style(p); for u: float in ([.55, 1.35] if x.size() > 1 else [.55]): b._box(at.call(s, u, PI / 2, .018), Vector3(.045, .13, .1), W.call(u))
			"straps": b.region(p, "panel", "leather", "#2a2024"); for i in 5: if .3 + i * .34 < L: bandy.call(.25 + i * .34, .29 + i * .34, .008); 
			"buckles": b.region(p, "hardware", "brass", "#c8c8d0"); for i in 5: if .3 + i * .34 < L: b._box(at.call(s, .27 + i * .34, .5, .014), Vector3(.03, .025, .02), W.call(.27 + i * .34))
			"laces": b.region(p, "laces", "cloth", "#efe8cf"); for i in 8: if .32 + i * .22 < L: for q in [-1, 1]: Wear.tube(b, [at.call(s, .1 + i * .22, PI / 2 + q * .25, .008), at.call(s, .3 + i * .22, PI / 2 - q * .25, .01)], [.004], [W.call(.2 + i * .22)], 3)
			"fringe": b.trim_style(p, "leather"); for i in 16: var u := lerpf(.12, L - .06, i / 15.0); var q: Vector3 = at.call(s, u, PI / 2, .004); face2(b, [q + Vector3(0, .012, 0), q - Vector3(0, .012, 0), q + Vector3(s * .06, -.07, .01), q + Vector3(s * .065, -.05, .0)], [W.call(u), W.call(u), W.call(u), W.call(u)])
			"flounce":
				b.trim_style(p); for i in int(x[1]):
					var u := lerpf(x[2], L, i / float(x[1])); var J: Vector3 = b.joint[BodyBuilder.THIGH_L if s < 0 else BodyBuilder.THIGH_R]; var P := []; var WW := []
					for j in 2: var rp := []; var rw := []; P.append(rp); WW.append(rw); for q in 14: var a := TAU * q / 14; var r := b.leg_r(u) + e + along(G, u) * vol + .004 + j * (.045 + .02 * (q % 2)); rp.append(Vector3(J.x + sin(a) * r, b.leg_y(minf(u + j * (L - x[2]) / x[1] * 1.15, 1.97)), J.z - cos(a) * r)); rw.append(W.call(u))
					grid(b, P, WW, true, Vector2(3, .3), true, J, .2)
			"plates": b.region(p, "panel", "enamel", p.get("c2", "#a8a8b0")); for i in 3: b.patch(func(u: float, v: float) -> Vector3: return at.call(s, .2 + i * .22 + .24 * v, lerpf(-1.2, 1.2, u) * s, .012 + .016 * v), 4, 1, func(_u: float, _v: float) -> Array: return W.call(.4 + i * .2), true); b.patch(func(u: float, v: float) -> Vector3: return at.call(s, 1.15 + .7 * v, lerpf(-1.1, 1.1, u) * s, .016), 4, 3, func(_u: float, v: float) -> Array: return W.call(1.15 + .7 * v), true); b._ball(at.call(s, 1.0, 0, .0), .055, BodyBuilder.SHIN_L if s < 0 else BodyBuilder.SHIN_R, Vector3(1, 1.1, .7))
			"zips": b.region(p, "hardware", "brass", "#c8c8d0"); for i in 3: b.patch(func(u: float, v: float) -> Vector3: return at.call(s, .4 + i * .45 + .16 * v * u, lerpf(.1, 1.1, u) * s, .008) + Vector3(0, -.012 * v, 0), 3, 1, func(_u: float, _v: float) -> Array: return W.call(.45 + i * .45), true)
			"holes": b.skin(); for i in 3: if [.45, .98, 1.4][i] + .16 < L: b.patch(func(u: float, v: float) -> Vector3: return at.call(s, [.45, .98, 1.4][i] + .16 * v, ([.3, -.1, .4][i] + lerpf(-.4, .4, u)) * s, .004), 2, 1, func(_u: float, _v: float) -> Array: return W.call([.45, .98, 1.4][i]))
			"spikes": b.region(p, "nails", "brass", "#c8c8d0"); for i in 7: var u := .12 + i * .26; cone(b, at.call(s, u, PI / 2, -.004), Vector3(s, .15, 0), .05, .014, W.call(u))

# ---- capes and hoods --------------------------------------------------------------------------------------
## a cape clears the arms: from the neck it runs out over the shoulders, then falls
static func cape_at(b: BodyBuilder, d: float, a: float, out: float, lift: float) -> Vector3:
	var nj: Vector3 = b.joint[BodyBuilder.NECK]; var r0 := .075 + .02 * b.b("neck"); var sx: float = absf(b.joint[BodyBuilder.ARM_R].x) + b.arm_r(.1) + b.e_arm * .6 + .03 + lift; var sn := sin(a); var cs := cos(a); var zf := maxf(-surf(b, .3, 0, maxf(b.e_out, b.e_top) + .03 + lift).z, .15); var zb := maxf(surf(b, .25, PI, maxf(b.e_out, b.e_top) + .03 + lift).z, .15); var z := zf if cs > 0 else zb
	var y0 := nj.y + .02; var ys: float = b.joint[BodyBuilder.ARM_R].y + b.arm_r(0) * .75 + lift; var t := clampf(d / .22, 0, 1)
	if t < 1: var q := sin(t * PI / 2); return Vector3(sn * lerpf(r0, sx, q), lerpf(y0, ys - .06, (1 - sqrt(1 - t * t * .96)) / .8 * absf(sn) + t * .55 * (1 - absf(sn))), nj.z * (1 - t) - cs * lerpf(r0, z, q))
	var y1 := y_at(b, d); var f := (d - .22) / 2.7; var yt := lerpf(y0, ys - .06, absf(sn) + .55 * (1 - absf(sn))); var y := lerpf(yt, y1, clampf((d - .22) / .4, 0, 1)); var w := sx + out * f; var need := (b.leg_r(clampf(d - 1, 0, 2)) + .05) if d > 1 else 0.0; return Vector3(sn * w, y, -cs * maxf(z + out * f, need))
static func cape(b: BodyBuilder, S: Dictionary, p: Dictionary) -> void:
	b.style_slot(p, S.get("m", "cloth"), "#5a2a34"); var e := .03 * maxf(num(p, "fit"), -.3); var n: int = S.get("n", 18); var tiers: int = S.get("tiers", 1); var L0: float = S.len + .7 * num(p, "len"); var side: float = S.get("side", 0.0)
	for t in tiers:
		var L := clampf(L0 if t == tiers - 1 else lerpf(.6, L0, (t + .15) / tiers), .3, 2.92); var P := []; var W := []; var nv := clampi(int(6 + L * 2.0), 7, 11); var op: Array = S.open; var out: float = (S.out + .25 * num(p, "flare")) * (1 + .8 * num(p, "volume")); var closed: bool = op[1] <= 0
		for i in nv + 1:
			var rp := []; var rw := []; var f := float(i) / nv; for j in (n if closed else n + 1):
				var g: float = lerpf(op[0], op[1], f) * (1 + num(p, "open")); var a := TAU * j / n if closed else lerpf(g, TAU - g, j / float(n)); if side != 0: a = lerpf(-.5, PI + .5, j / float(n))
				var hf: String = S.get("hemf", ""); var dd: float = {scallop = -.35 * pow(absf(sin(j * PI * 5 / n)), .8), corner = .35 * pow(absf(cos(a)), 3.0) - .1, slant = .3 * sin(a), points = .25 if j % 3 == 0 else -.1, dagger = [.0, -.35, .1, -.15, -.4][j % 5]}.get(hf, 0.0); dd += .3 * num(p, "slant") * sin(a)
				var d := clampf(L + dd, .3, 2.95) * f; if i < 5: d = [0.0, .06, .12, .175, .23][i]
				else: d = lerpf(.23, clampf(L + dd, .3, 2.95), (i - 4) / float(nv - 4))
				var wob: float = (S.get("pleat", 0.0) + (.035 if n <= 30 and not closed else .018) * smoothstep(.3, 1.6, d)) * (j % 2); var q := cape_at(b, d, a, out, e + (tiers - 1 - t) * .012); var v := Vector3(q.x, 0, q.z).normalized() * wob * f; rp.append(q + v); rw.append([BodyBuilder.CHEST, BodyBuilder.NECK, .85] if d < .25 else ([BodyBuilder.CHEST, BodyBuilder.SPINE, 1 - .6 * clampf((d - .25) / .6, 0, 1)] if d < .9 else _cw(b, d, sin(a))))
			P.append(rp); W.append(rw)
		if t % 2 == 1: b.trim_style(p, S.get("m", "cloth"))
		else: b.style_slot(p, S.get("m", "cloth"), "#5a2a34")
		var keep: Dictionary = b._s; grid(b, P, W, closed, Vector2(5, L * 1.5), false); if (p.get("reg", {}) as Dictionary).has("lining"): b.region(p, "lining", "cloth", p.get("c2", "#2a1a22")); grid(b, P, W, closed, Vector2(5, L * 1.5), false, Vector3.ZERO, .5, true)
		else: b._s = keep.duplicate(); b._s.c1 = Color(p.get("c2", "#" + Color(p.get("c1", "#5a2a34")).darkened(.45).to_html(false))); grid(b, P, W, closed, Vector2(5, L * 1.5), false, Vector3.ZERO, .5, true)
		if S.has("plume"):
			for r in int(S.plume): for i in 15: var a := lerpf(.7, TAU - .7, (i + .5 * (r % 2)) / 15.0); var d := .1 + (L - .4) * r / float(S.plume); var c := cape_at(b, d, a, out, e + .006); var c1 := cape_at(b, d + .5, a, out, e + .04); _alt(b, p, r % 2 == 0, "feathers"); feather(b, c, (c1 - c).normalized(), (c1 - c).length() * 1.05, .05, Vector3(sin(a), .3, -cos(a)), W[mini(int(r * nv / float(S.plume)), nv)][clampi(int((i + .5) / 15.0 * n), 0, n - 1)])
		if S.has("ribs"): b.region(p, "nails", "wood", "#3a2a22"); for i in int(S.ribs): var j := int((i + .5) / S.ribs * n); Wear.tube(b, P.map(func(r: Array) -> Vector3: return r[j] + Vector3(r[j].x, 0, r[j].z).normalized() * .008), [.011, .01, .009, .008, .007, .006, .005], W.map(func(r: Array) -> Array: return r[j]), 3)
		if S.get("fringe", false): b.trim_style(p); for j in n: for h in 2: var A: Vector3 = P[-1][j].lerp(P[-1][(j + 1) % P[-1].size()], h * .5); var bw: Array = W[-1][j]; face2(b, [A + Vector3(-.008, 0, 0), A + Vector3(.008, 0, 0), A + Vector3(.006, -.08, 0), A + Vector3(-.006, -.08, 0)], [bw, bw, bw, bw])
		if S.get("swag", false): b.trim_style(p, "velour"); for i in 5: var a := lerpf(.9, TAU - .9, i / 4.0); var c := cape_at(b, .5, a - .5, out, .04); var c1 := cape_at(b, .5, a + .5, out, .04); Wear.tube(b, [c, c.lerp(c1, .5) * Vector3(1.04, 1, 1.04) + Vector3(0, -.12, 0), c1], [.03, .055, .03], [b.tw(.6)], 5)
	if S.has("cl"): b.region(p, "hardware", "brass", "#a8803a"); for i in 5: var q := cape_at(b, .16 + i * .13, 0, 0, e + .008); b._box(q, Vector3(.018, .018, .01), b.tw(.8 - i * .1))
	b.region(p, "collar", S.get("m", "cloth"), p.get("c2", p.get("c1", "#5a2a34"))); if S.has("col"): collar(b, S.col, p, maxf(b.e_out, b.e_top) + .03)
	b.region(p, "hardware", "brass", "#a8803a"); if S.open[0] > .1 and side == 0: for s in [-1, 1]: b._ball(cape_at(b, .05, s * S.open[0], 0, .01), .016, BodyBuilder.CHEST)
static func _cw(b: BodyBuilder, d: float, sn: float) -> Array: return b._skirt_w(clampf((b.joint[BodyBuilder.THIGH_L].y - y_at(b, d)) / b.leg * 2, 0, 2), (d - D0) * .5 + .06, sn)
static func hood(b: BodyBuilder, S: Dictionary, p: Dictionary) -> void:
	b.style_slot(p, S.get("m", "cloth"), "#4a4048"); var o: Vector3 = b.head_c; var k: Vector3 = b.hsv * (1.18 if Recipe.covered(b.r) else 1.0); var fw: float = S.f + .07 * num(p, "depth"); var ww: float = S.w + .05 * num(p, "width"); var hh: float = S.h + .06 * num(p, "height"); var op := clampf(S.get("o", .9) + .3 * num(p, "open"), .3, 1.1); var pk: Array = S.get("pk", [0, 0]); var sk: float = S.get("skew", 0.0) + .08 * num(p, "slant"); var ln := num(p, "len"); var nj: Vector3 = b.joint[BodyBuilder.NECK]
	for layer in (2 if S.get("two", false) else 1):
		var P := []; var W := []; var m := 10; var g := layer * .025; if layer == 1: b.trim_style(p, S.get("m", "cloth"))
		var Z := [-.105 - fw - g * 2, -.06, .02, .1, .145 + g]; var RW := [op, 1.0, 1.04, .9, .42]; var RH := [lerpf(.4, 1.0, op), 1.0, 1.03, .9, .4]
		if pk[1] > 0: Z.insert(4, .13 + pk[0] * .6); RW.insert(4, .6); RH.insert(4, 1.0 + pk[1] * 1.6); Z[5] = .13 + pk[0]; RW[5] = .06; RH[5] = 1.0 + pk[1] / .16
		for i in Z.size():
			var rp := []; var rw := []; var q: float = clampf(i / float(Z.size() - 1), 0, 1); for j in m + 1:
				var t := lerpf(-1.0, 1.0, j / float(m)); var a := t * PI * .5; var sx := sin(a); var cy := cos(a); if S.has("sq"): var c := 1 / maxf(absf(sx), absf(cy)); sx *= lerpf(1, c * .92, S.sq); cy *= lerpf(1, c * .92, S.sq)
				var half: float = (.098 + ww + g) * RW[i]; var top: float = (.135 + hh + g) * RH[i]; var low := (nj.y - .02 - o.y) / k.y - .03 * ln; var y: float; var x: float; var ed := absf(t)
				if ed < .7:
					x = sin(t / .7 * PI * .5) * half; y = cos(t / .7 * PI * .5) * top
					if S.has("sq"): x = clampf(x * 1.35, -half, half); y = minf(top, y * 1.45)
				else: var h := (ed - .7) / .3; x = signf(t) * half * (1 - .25 * h * (1 - op * .4)); y = lerpf(0.0, low, h)
				if pk[1] > 0 and i == Z.size() - 1: x *= .5; y = lerpf(y, top, .8 * (1 - ed))
				var z: float = Z[i] + (.03 * (1 - ed) if i == 0 else 0.0) + S.get("flare", 0.0) * (1.0 if i == 0 else 0.0) * -.4; if i == 0 and S.has("flare"): x *= 1 + S.flare * 4; y *= 1 + S.flare * 3 * (1.0 if y > 0 else .3)
				rp.append(o + Vector3(x + sk * cy * (q + .3) * (1.0 if ed < .7 else .3), y, z) * k); rw.append([BodyBuilder.HEAD, BodyBuilder.CHEST, 1.0 if ed < .8 else .75])
			P.append(rp); W.append(rw)
		# arches run left to right over the top: walk them so the outside faces out
		var m0 := o + Vector3(0, -.01, .0) * k
		for pass_ in 2:
			var keep: Dictionary = b._s
			if pass_ == 1:
				if (p.get("reg", {}) as Dictionary).has("lining"): b.region(p, "lining", "cloth", p.get("c2", "#2a1a22"))
				else: b._s = b._s.duplicate(); b._s.c1 = Color(b._s.c1.darkened(.6), b._s.c1.a)
			for i in P.size() - 1: for j in m:
				var Q := [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]]; var WW := [W[i][j], W[i + 1][j], W[i + 1][j + 1], W[i][j + 1]]; var T := [Vector2(j * .3, i * .3), Vector2(j * .3, i * .3 + .3), Vector2(j * .3 + .3, i * .3 + .3), Vector2(j * .3 + .3, i * .3)]; var mid: Vector3 = (Q[0] + Q[2]) * .5; var c := Vector3(m0.x, minf(m0.y, mid.y) if mid.y > m0.y - .02 else mid.y, clampf(mid.z, m0.z - .1, m0.z + .02))
				if pass_ == 0: face(b, Q, T, WW, c, .45)
				else: Q.reverse(); T.reverse(); WW.reverse(); _inner(b, Q, T, WW, c)
			b._s = keep
		if layer == 0:
			var back: Array = P[-1]; b.style_slot(p, S.get("m", "cloth"), "#4a4048"); var cc := Vector3.ZERO; for q: Vector3 in back: cc += q / back.size()
			if pk[1] <= 0: for j in m: face(b, [cc, back[j], back[j + 1]], [Vector2(.5, .5), Vector2(.2, .2), Vector2(.4, .2)], [W[-1][j], W[-1][j], W[-1][j + 1]], m0, .4)
			var front: Array = P[0]; b.region(p, "trim", S.get("m", "cloth"), p.get("c2", "#" + Color(p.get("c1", "#4a4048")).darkened(.3).to_html(false))); Wear.tube(b, front, [.03 if S.get("ruff", false) else .007], W[0], 5 if S.get("ruff", false) else 4)
			if S.get("ruff", false): for j in range(1, m): for h in 3: cone(b, front[j], (front[j] - o) + Vector3((h - 1) * .05, .02, -.12 + h * .03), .05, .016, W[0][j])
			if S.get("frame", false): b.region(p, "nails", "brass", "#c8a860"); for r: Array in P: Wear.tube(b, r.map(func(q: Vector3) -> Vector3: return o + (q - o) * 1.02), [.007], W[0], 4)
			if S.get("horns", false): b.region(p, "nails", "enamel", "#d8ccb0"); for s in [-1, 1]: tusk(b, o + Vector3(s * .07, .13 + hh, -.01) * k, Vector3(s * .7, .7, 0), Vector3(-s * .3, .9, -.6), .2, .03, W[0][5])
			if S.has("beak"): b.region(p, "panel", S.get("m", "cloth"), p.get("c2", p.get("c1", "#4a4048"))); var tip: Vector3 = front[m / 2] + Vector3(0, -.05, -S.beak * k.z); for q in [[m / 2 - 2, m / 2], [m / 2, m / 2 + 2]]: face2(b, [front[q[0]], front[q[1]], tip], [W[0][5], W[0][5], W[0][5]])
			if S.get("veil", false): b.style("gauze", p.get("c2", "#efe8cf"), null, .1); for j in range(1, m - 1): face2(b, [front[j], front[j + 1], front[j + 1] * Vector3(1, 0, 1) + Vector3(0, o.y - .2 * k.y, -.01), front[j] * Vector3(1, 0, 1) + Vector3(0, o.y - .2 * k.y, -.01)], [W[0][5], W[0][5], W[0][5], W[0][5]])
			if S.get("bow", false): for s in [-1, 1]: feather(b, o + Vector3(.0, -.16, -.09) * k, Vector3(s, .1, -.1).normalized(), .1, .035, Vector3(0, 0, -1), [BodyBuilder.NECK, BodyBuilder.HEAD, .5]); feather(b, o + Vector3(.0, -.16, -.088) * k, Vector3(s * .3, -1, -.05).normalized(), .16, .025, Vector3(0, 0, -1), [BodyBuilder.CHEST, BodyBuilder.NECK, .7])
			if S.has("tail"): var tq := []; for i in 7: tq.append(o + Vector3(.02 * sin(i), .06 - .1 * maxf(i - 1, 0) * (1 + .5 * ln), .15 + .1 * sin(i / 6.0 * PI)) * k); if i == 6: b.style_slot(p, S.get("m", "cloth"), "#4a4048"); Wear.tube(b, tq, [.06, .05, .036, .03, .025, .022, .02], [[BodyBuilder.HEAD, BodyBuilder.HEAD, 1.0], [BodyBuilder.HEAD, BodyBuilder.NECK, .7], [BodyBuilder.NECK, BodyBuilder.CHEST, .5], [BodyBuilder.CHEST, BodyBuilder.CHEST, 1.0], [BodyBuilder.CHEST, BodyBuilder.CHEST, 1.0], [BodyBuilder.CHEST, BodyBuilder.CHEST, 1.0], [BodyBuilder.CHEST, BodyBuilder.CHEST, 1.0]], 5)
	# the part that covers the neck, and for some the shoulders too
	b.style_slot(p, S.get("m", "cloth"), "#4a4048"); var cp: bool = S.has("cape"); var P2 := []; var W2 := []
	for q: Array in ([[.09, .05, 0.0], [.105, .0, 0.0], [.14, -.04, 0.0]] if not cp else [[.09, .05, 0.0], [.105, .0, 0.0]]): var rp := []; var rw := []; P2.append(rp); W2.append(rw); for j in 13: var a := lerpf(.35, TAU - .35, j / 12.0); rp.append(Vector3(sin(a) * (q[0] + .3 * ww) * k.x, nj.y + q[1], nj.z - cos(a) * (q[0] + .02) * k.z)); rw.append([BodyBuilder.NECK, BodyBuilder.CHEST, .6 if q[1] > 0 else .1])
	if cp: for d: float in [.06, .12, .18, .24, .45, .72 + .3 * maxf(ln, -.3)]: var rp := []; var rw := []; P2.append(rp); W2.append(rw); for j in 13: var a := lerpf(.2, TAU - .2, j / 12.0); rp.append(cape_at(b, d, a, .05, .012 + .01 * (j % 2))); rw.append([BodyBuilder.CHEST, BodyBuilder.SPINE, .9])
	grid(b, P2, W2, false, Vector2(3, 1), true, Vector3(0, 0, nj.z))
static func _inner(b: BodyBuilder, P: Array, T: Array, W: Array, c: Vector3) -> void:
	var nn: Vector3 = (P[2] - P[0]).cross(P[1] - P[0]); var inw := nn.dot((P[0] + P[2]) * .5 - c) < 0
	for t: Array in ([[0, 1, 2], [0, 2, 3]] if inw else [[0, 2, 1], [0, 3, 2]]): b.tri([P[t[0]], P[t[1]], P[t[2]]], [T[t[0]], T[t[1]], T[t[2]]], [W[t[0]], W[t[1]], W[t[2]]], c, 0.0)
