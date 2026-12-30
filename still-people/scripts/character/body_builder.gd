class_name BodyBuilder
## Parametric human. Body and every garment are sampled from the same surface functions, so clothing fits any build
## by construction: no refitting pass, no scaled-up mannequin. Rest pose has identity bone rotations (arms down, facing -Z).
enum {HIPS, SPINE, CHEST, NECK, HEAD, ARM_L, FORE_L, HAND_L, ARM_R, FORE_R, HAND_R, THIGH_L, SHIN_L, FOOT_L, THIGH_R, SHIN_R, FOOT_R, JAW, TAIL}
const NAMES := ["hips", "spine", "chest", "neck", "head", "arm_l", "fore_l", "hand_l", "arm_r", "fore_r", "hand_r", "thigh_l", "shin_l", "foot_l", "thigh_r", "shin_r", "foot_r", "jaw", "tail", "f_l1", "f_l1b", "f_l2", "f_l2b", "f_l3", "f_l3b", "f_l4", "f_l4b", "f_l5", "f_l5b", "f_r1", "f_r1b", "f_r2", "f_r2b", "f_r3", "f_r3b", "f_r4", "f_r4b", "f_r5", "f_r5b"]
const PARENT := [-1, 0, 1, 2, 3, 2, 5, 6, 2, 8, 9, 0, 11, 12, 0, 14, 15, 4, 2, 7, 19, 7, 21, 7, 23, 7, 25, 7, 27, 10, 29, 10, 31, 10, 33, 10, 35, 10, 37]
const FMT := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
const FIN := 19; const BONES := 39      # five digits a hand, two joints each: index, middle, ring, little, thumb
var r: Dictionary; var B: Dictionary; var F: Dictionary
var joint: Array[Vector3] = []          # absolute rest positions
var k := 1.0; var leg := 0.0; var torso_h := 0.0; var base_y := 0.0; var thigh_len := 0.0; var shin_len := 0.0; var up_len := 0.0; var fore_len := 0.0; var ankle_h := 0.09; var sole := 0.0
var _t: Array; var hs := 1.0; var hsv := Vector3.ONE; var head_c: Vector3
# output
var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var C := PackedColorArray(); var C0 := PackedByteArray(); var C1 := PackedByteArray(); var C2 := PackedByteArray(); var BO := PackedInt32Array(); var WE := PackedFloat32Array()
var _s := {}                             # current surface style
# how thick the clothes are, so accessories sit on top of them
var e_top := .004; var e_out := 0.0; var e_bot := .012; var e_arm := .0; var e_cuff := .0; var e_leg := .0; var e_hem := .0; var e_shaft := .0; var shut := true; var osl_ := 0.0; var hooded := false; var long_top := false
func b(n: String) -> float: return B.get(n, 0.0)
func f(n: String) -> float: return F.get(n, 0.0)
func _init(recipe: Dictionary) -> void: r = recipe; B = r.body; F = r.face; _measure()

func _measure() -> void:
	k = 1.0 + .15 * b("height"); var fat := b("fat"); var mu := maxf(b("muscle"), -.5); var sh := slot("shoe_l")
	sole = {platform = .09, clown = .025, boot = .02, welly = .02, hoof = .05}.get(sh.get("id", ""), .008) + .05 * maxf(sh.get("sole", 0.0), 0); if Ends.lift(sh) >= 0: sole = Ends.lift(sh)
	leg = .86 * k * (1 + .16 * b("leg_len")); torso_h = .58 * k * (1 + .13 * b("torso_len")); shin_len = leg * .485; thigh_len = leg * .515; ankle_h = .085; base_y = sole + ankle_h + leg
	up_len = .285 * k * (1 + .17 * b("arm_len")); fore_len = .255 * k * (1 + .17 * b("arm_len"))
	var gut := .5 * maxf(b("belly"), -.4) ; var ff := maxf(fat, -.6)
	# t, half width, front depth, back depth
	_t = [[0.0, .112 + .05 * b("hips") + .03 * ff, .085 + .03 * ff, .095 + .04 * b("seat") + .02 * ff],
		[.13, .168 + .062 * b("hips") + .05 * ff, .1 + .05 * ff + .09 * maxf(b("belly_hang"), 0) * maxf(gut + .3, 0), .118 + .065 * b("seat") + .03 * ff],
		[.30, .152 + .055 * b("waist") + .07 * ff + .03 * b("hips"), .1 + .17 * gut + .08 * ff, .092 + .04 * ff + .02 * b("seat")],
		[.44, .142 + .06 * b("waist") + .068 * ff + .012 * mu, .1 + .2 * gut + .075 * ff, .088 + .04 * ff],
		[.60, .152 + .035 * b("waist") + .05 * ff + .025 * mu, .108 + .1 * gut + .05 * ff + .03 * b("chest") + .02 * b("bust"), .1 + .03 * ff + .03 * b("upper_back")],
		[.76, .168 + .035 * b("shoulders") + .04 * ff + .03 * mu, .116 + .03 * gut + .035 * ff + .045 * b("chest") + .085 * maxf(b("bust"), -.3) + .02 * mu, .112 + .025 * ff + .05 * b("upper_back") + .015 * mu],
		[.88, .165 + .058 * b("shoulders") + .03 * ff + .03 * mu, .092 + .02 * ff + .04 * b("chest") + .03 * maxf(b("bust"), 0), .104 + .02 * ff + .055 * b("upper_back") + .015 * mu],
		[.965, .11 + .045 * b("shoulders") + .02 * ff + .02 * mu, .062 + .01 * ff, .075 + .015 * ff + .03 * b("upper_back")],
		[1.0, .062 + .022 * b("neck") + .01 * ff, .056 + .02 * b("neck"), .06 + .02 * b("neck")]]
	_t[5][1] += .04 * b("chest_w"); _t[4][1] += .024 * b("chest_w"); _t[6][1] += .016 * b("chest_w"); _t[7][1] -= .028 * b("slope"); _t[6][1] -= .006 * b("slope")
	for row: Array in _t: for i in [1, 2, 3]: row[i] = maxf(row[i] * lerpf(1.0, k, .5) * (1 + (.24 if row[0] < .95 else .1) * b("girth")), .045)
	var nl := .075 * k * (1 + .9 * b("neck_len")); var hipx := maxf(.088 + .02 * b("girth") + .03 * b("hips") + .022 * b("thigh") + .02 * ff, .06); var shx := torso_w(.88) + .008 + .012 * b("upper_arm")
	joint.resize(BONES); joint[HIPS] = Vector3(0, base_y + .04, 0); joint[SPINE] = Vector3(0, ty(.36), 0); joint[CHEST] = Vector3(0, ty(.62), 0); joint[NECK] = Vector3(0, ty(.98), .012); joint[HEAD] = joint[NECK] + Vector3(0, nl, -.008)
	for s in [-1, 1]:
		var o := 0 if s < 0 else 3
		joint[ARM_L + o] = Vector3(s * shx, ty(.9 - .035 * b("slope")), 0); joint[FORE_L + o] = joint[ARM_L + o] + Vector3(0, -up_len, 0); joint[HAND_L + o] = joint[FORE_L + o] + Vector3(0, -fore_len, 0)
		joint[THIGH_L + o] = Vector3(s * hipx, base_y, 0); joint[SHIN_L + o] = Vector3(s * hipx, base_y - thigh_len, 0); joint[FOOT_L + o] = Vector3(s * hipx, sole + ankle_h, 0)
	hs = (1.0 + .28 * b("head")) * lerpf(1.0, k, .35); hsv = Vector3(1 + .2 * f("skull_w"), 1 + .16 * f("skull_h"), 1 + .16 * f("skull_d")) * hs; head_c = joint[HEAD] + Vector3(0, .118 * hsv.y, -.012 * hs)
	joint[JAW] = head_c + Vector3(0, -.03 * hsv.y, .02); joint[TAIL] = Vector3(0, ty(.7), torso(.7, PI, .02).z)
	for s in [-1, 1]: for i in 5: var g := finger(s, i); joint[g.bone] = g.at; joint[g.bone + 1] = g.at + Vector3(0, -g.len * .5, 0)
## one digit: where it starts, how long and thick it is. i = 0 index .. 3 little, 4 thumb
func finger(s: int, i: int) -> Dictionary:
	var id: String = Ends.base(slot("glove_l" if s < 0 else "glove_r").get("id", "")); var e := {"": 0.0, "mitten": .014, "fingerless": 0.0, "dress": .002}.get(id, .006) as float; var q := (1 + .3 * b("hand")) * lerpf(1, k, .5); var J := joint[HAND_L if s < 0 else HAND_R]; var w := .042 * q + e; var th := .017 * q + e; var bone := FIN + (0 if s < 0 else 10) + i * 2
	if i == 4: return {bone = bone, at = J + Vector3(-s * .006, -.022 * q, -w * .85), len = .078 * q * (1 + .3 * b("fingers")), rx = th * .85, rz = w * .27, q = q, w = w, th = th, e = e}
	return {bone = bone, at = J + Vector3(-s * .003, -.082 * q, (i - 1.5) * w * .5), len = .075 * q * (1 + .6 * b("fingers")) * (1.5 if id == "claw" else 1.0) * [.92, 1.03, .97, .76][i], rx = th * .78, rz = w * .235, q = q, w = w, th = th, e = e}
func ty(t: float) -> float: return base_y - .03 + t * torso_h
func _row(t: float) -> Array:
	for i in range(1, _t.size()):
		if t <= _t[i][0] or i == _t.size() - 1:
			var a: Array = _t[i - 1]; var c: Array = _t[i]; var u := clampf((t - a[0]) / (c[0] - a[0]), 0, 1); u = u * u * (3 - 2 * u) * .6 + u * .4
			return [lerpf(a[1], c[1], u), lerpf(a[2], c[2], u), lerpf(a[3], c[3], u)]
	return [.1, .1, .1]
func torso_w(t: float) -> float: return _row(t)[0]
## Surface point of the trunk. a = 0 front, PI back, PI/2 right.
func torso(t: float, a: float, inf := 0.0) -> Vector3:
	var q := _row(t); var sn := sin(a); var cs := cos(a); var x = signf(sn) * pow(absf(sn), .82) * (q[0] + inf); var z = -signf(cs) * pow(absf(cs), .82) * ((q[1] if cs > 0 else q[2]) + inf); var y := ty(t)
	if cs > 0: y -= maxf(b("belly_hang"), 0) * maxf(b("belly") + .3, 0) * .075 * cs * clampf(1 - absf(t - .27) / .24, 0, 1)
	if cs > 0 and b("bust") > 0: y -= b("bust") * .025 * cs * clampf(1 - absf(t - .74) / .1, 0, 1)
	return Vector3(x, y, z)
func arm_r(u: float) -> float: # 0 shoulder .. 1 elbow .. 2 wrist
	var fa := b("fat"); var mu := b("muscle"); var P := [.062 + .014 * mu + .014 * fa + .014 * b("upper_arm"), .056 + .02 * mu + .016 * fa + .022 * b("upper_arm"), .043 + .006 * mu + .009 * fa + .006 * b("upper_arm") + .006 * b("forearm"), .044 + .01 * mu + .009 * fa + .018 * b("forearm"), .03 + .005 * fa + .009 * b("wrist")]
	var x := clampf(u, 0, 2) * 2.0; var i := mini(int(x), 3); return maxf(lerpf(P[i], P[i + 1], x - i) * (1 + .22 * b("girth")), .02)
func leg_r(u: float) -> float: # 0 hip .. 1 knee .. 2 ankle
	var fa := b("fat"); var mu := b("muscle"); var P := [.092 + .032 * b("thigh") + .03 * fa + .012 * mu, .08 + .032 * b("thigh") + .024 * fa + .016 * mu, .056 + .012 * b("knee") + .01 * fa, .056 + .024 * b("calf") + .01 * fa + .012 * mu, .037 + .01 * b("ankle") + .005 * fa]
	var x := clampf(u, 0, 2) * 2.0; var i := mini(int(x), 3); return maxf(lerpf(P[i], P[i + 1], x - i) * (1 + .2 * b("girth")), .025)
## Head surface in head-centre space, before skull scaling. v: 0 chin .. 1 crown
func head(v: float, a: float, inf := 0.0) -> Vector3:
	var j := .02 * f("jaw"); var ch := .02 * f("cheeks"); var R := [[0.0, -.128 - .022 * f("chin"), .026 + j * .7, .092 + .008 * f("chin"), -.02], [.13, -.1 - .014 * f("chin"), .058 + j, .106, .035], [.28, -.062, .076 + j * .8, .108, .082], [.42, -.022, .087 + ch, .108, .1], [.54, .016, .091 + ch * .5, .101, .112], [.64, .048, .093, .112 + .013 * f("brow"), .116], [.78, .086, .09, .1 - .022 * f("forehead"), .112], [.91, .116, .068, .07 - .02 * f("forehead"), .088], [1.0, .131, .03, .028, .04]]
	var q: Array = R[-1]
	for i in range(1, R.size()):
		if v <= R[i][0]:
			var u: float = (v - R[i - 1][0]) / (R[i][0] - R[i - 1][0]); q = []; for c in 5: q.append(lerpf(R[i - 1][c], R[i][c], u))
			break
	var sn := sin(a); var cs := cos(a); var ax := .016 * f("jaw_skew") * clampf(1 - v * 2.2, 0, 1); var sd := (f("cheek_l") if sn < 0 else f("cheek_r")) * .014 * clampf(1 - absf(v - .4) * 4, 0, 1) if absf(sn) > .1 else 0.0
	return Vector3(ax + signf(sn) * pow(absf(sn), .85) * (q[2] + inf + sd), q[1] + (inf if v > .95 else 0.0), -signf(cs) * pow(absf(cs), .85) * ((q[3] if cs > 0 else q[4]) + inf)) * hsv
var _ft := []
func face_at(x: float, y: float, inf := 0.0) -> Vector3: # drop a point onto the actual facets of the front of the face
	if _ft.is_empty():
		var RV := [1.0, .91, .78, .64, .54, .42, .28, .13, 0.0]
		for j in 8: for i in range(-3, 3):
			var q := [head(RV[j], ang(i)), head(RV[j + 1], ang(i)), head(RV[j + 1], ang(i + 1)), head(RV[j], ang(i + 1))]; _ft.append([q[0], q[1], q[2]]); _ft.append([q[0], q[2], q[3]])
	var P := Vector3(x * hsv.x, y * hsv.y, -1); var best := .02
	for t: Array in _ft:
		var h: Variant = Geometry3D.ray_intersects_triangle(P, Vector3(0, 0, 1), t[0], t[1], t[2]); if h != null: best = minf(best, h.z)
	return Vector3(P.x, P.y, best - inf)

# ---- emission ----------------------------------------------------------------------------------------------
func slot(n: String) -> Dictionary: return r.slots.get(n, {})
## layer is a painted surface or a material from Stuff. Extra keys come from the part being drawn: see dress().
func style(layer: String, c1: Variant, c2: Variant = null, wear := 0.0, gloss := -1.0) -> void:
	var a: Color = c1 if c1 is Color else Color(c1); var d: Color = a.darkened(.4) if c2 == null else (c2 if c2 is Color else Color(c2)); var g: float = Recipe.GLOSS.get(layer, 0.0) if gloss < 0 else gloss; var x := [255, 255, 255, 0]; var y := [0, 128, 0, 0]
	if Stuff.D.has(layer):
		var m: Array = Stuff.D[layer]; layer = m[1]; if gloss < 0: g = m[2]
		x[3] = Stuff.FX[m[3]]; y[1] = int(m[4] * 255); if m.size() > 6: var h := Color(m[6]); x[0] = h.r8; x[1] = h.g8; x[2] = h.b8
	_s = {l = float(Lib.al(layer)), c1 = a, c2 = d, w = wear, g = g, x = x, y = y, t = null}
## the finer points of a material: highlight, pattern, strength, drift, dirt, see-through, print size and direction
func dress(q: Dictionary) -> void:
	if q.has("c3"): var h := Color(q.c3); _s.x[0] = h.r8; _s.x[1] = h.g8; _s.x[2] = h.b8
	if q.get("pat", "") != "": _s.y[0] = Lib.al(q.pat)
	if q.has("pow"): _s.y[1] = int(q.pow * 255)
	if q.has("spd"): _s.y[2] = int(q.spd * 255)
	if q.has("dirt"): _s.y[3] = int(q.dirt * 255)
	if q.has("op"): _s.c1.a = q.op
	if q.has("tile") or q.has("turn"): _s.t = Transform2D(deg_to_rad(q.get("turn", 0.0)), Vector2.ZERO).scaled(Vector2.ONE * pow(2.0, -q.get("tile", 0.0) * 2.0))
## one region of a piece: p.reg[name] overrides colour and material there, everything else falls back to what the piece is made of
var regs := {}
func region(p: Dictionary, n: String, layer: String, c1: Variant, c2: Variant = null) -> void:
	regs[p.get("id", "") + "/" + n] = true
	var q: Dictionary = p.get("reg", {}).get(n, {}); if q.is_empty(): style(layer, c1, c2, p.get("wear", .15)); return
	style(q.get("mat", layer), q.get("c1", c1), q.get("c2", c2), q.get("wear", p.get("wear", .15)), q.get("gloss", -1.0)); dress(q)
func skin() -> void: var x: String = r.get("skin_t", ""); style("skin" if x == "" else x, r.skin, Color(r.skin).darkened(.3) if not r.has("skin2") or x != "skin_vitiligo" else Color(r.skin2))
func style_slot(p: Dictionary, layer := "cloth", d1 := "#888888", d2 := "") -> void:
	var c1: String = p.get("c1", d1); style(p.get("mat", layer), c1, p.get("c2", d2 if d2 != "" else "#" + Color(c1).darkened(.35).to_html(false)), p.get("wear", 0.15), p.get("gloss", -1.0)); dress(p)
func trim_style(p: Dictionary, layer := "cloth") -> void:
	regs[p.get("id", "") + "/trim"] = true
	if (p.get("reg", {}) as Dictionary).has("trim"): region(p, "trim", layer, p.get("c2", "#" + Color(p.get("c1", "#888888")).darkened(.35).to_html(false))); return
	style(layer, p.get("c2", "#" + Color(p.get("c1", "#888888")).darkened(.35).to_html(false)), null, p.get("wear", .15))
func vert(p: Vector3, n: Vector3, uv: Vector2, b0: int, b1: int, w: float) -> void:
	V.append(p); N.append(n); U.append(uv if _s.t == null else _s.t * uv); U2.append(Vector2(_s.l, _s.g)); C.append(_s.c1); var c: Color = _s.c2; C0.append_array([c.r8, c.g8, c.b8, int(_s.w * 255)]); C1.append_array(_s.x); C2.append_array(_s.y)
	BO.append_array([b0, b1, 0, 0]); WE.append_array([w, 1.0 - w, 0, 0])
func tri(p: Array, uv: Array, bw: Array, ctr: Variant, smooth := .5) -> void: # clockwise from outside
	var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0]); if n.length_squared() < 1e-12: return
	n = n.normalized()
	for i in 3: var rd: Vector3 = p[i] - (ctr[i] if ctr is Array else ctr); rd = rd.normalized() if rd.length() > .001 else n; var m := (n * (1 - smooth) + rd * smooth).normalized() if n.dot(rd) > 0 else n; vert(p[i], m, uv[i], bw[i][0], bw[i][1], bw[i][2])
class Ring:
	var p := PackedVector3Array()
	var w := []
	var c := Vector3.ZERO
	var v := 0.0
func ring(pts: Array, bw: Variant, v: float) -> Ring:
	var o := Ring.new(); o.v = v
	for i in pts.size(): o.p.append(pts[i]); o.w.append(bw[i] if bw[0] is Array else bw); o.c += pts[i]
	o.c /= pts.size(); return o
func loft(R: Array, urep := 2.0, closed := true, caps := 0, smooth := .5) -> void: # rings listed top -> bottom, angle increasing front->right->back
	var n: int = R[0].p.size(); var last := n if closed else n - 1
	for j in R.size() - 1:
		var A: Ring = R[j]; var D: Ring = R[j + 1]; var a := A.c; var d := D.c; if absf(a.y - d.y) < .004: a = (a + d) * .5; d = a
		for i in last:
			var q := (i + 1) % n; var u0 := urep * i / n; var u1 := urep * (i + 1) / n
			tri([A.p[i], D.p[i], D.p[q]], [Vector2(u0, A.v), Vector2(u0, D.v), Vector2(u1, D.v)], [A.w[i], D.w[i], D.w[q]], [a, d, d], smooth); tri([A.p[i], D.p[q], A.p[q]], [Vector2(u0, A.v), Vector2(u1, D.v), Vector2(u1, A.v)], [A.w[i], D.w[q], A.w[q]], [a, d, a], smooth)
	for e in 2:
		if caps & (1 << e):
			var X: Ring = R[0] if e == 0 else R[-1]; var ctr = X.c + (Vector3(0, -.05, 0) if e == 0 else Vector3(0, .05, 0))
			for i in range(1, n - 1): tri([X.p[0], X.p[i], X.p[i + 1]] if e == 0 else [X.p[0], X.p[i + 1], X.p[i]], [Vector2(.5, .5), Vector2(.3, .4), Vector2(.4, .3)], [X.w[0], X.w[i], X.w[i + 1]], ctr, 0.0)
func patch(fn: Callable, nu: int, nv: int, bw: Callable, two_sided := false, uvs := Vector2.ONE) -> void: # fn(u,v)->Vector3, u: left..right seen from outside, v: 0 top..1 bottom
	for i in nu: for j in nv:
		var c := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]; var P := []; var T := []; var W := []
		for q: Array in c: var u := float(q[0]) / nu; var v := float(q[1]) / nv; P.append(fn.call(u, v)); T.append(Vector2(u, v) * uvs); W.append(bw.call(u, v))
		var ctr: Vector3 = (P[0] + P[2]) * .5; var nn: Vector3 = (P[2] - P[0]).cross(P[1] - P[0]).normalized(); var inw := nn.dot(Vector3(ctr.x, 0, ctr.z)) < 0; if inw: nn = -nn
		ctr -= nn * .15; var q1 := [[0, 2, 1], [0, 3, 2]] if inw else [[0, 1, 2], [0, 2, 3]]; var q2 := [[0, 1, 2], [0, 2, 3]] if inw else [[0, 2, 1], [0, 3, 2]]
		for t: Array in q1: tri(t.map(func(x: int) -> Vector3: return P[x]), t.map(func(x: int) -> Vector2: return T[x]), t.map(func(x: int) -> Array: return W[x]), ctr, .5)
		if two_sided: for t: Array in q2: tri(t.map(func(x: int) -> Vector3: return P[x]), t.map(func(x: int) -> Vector2: return T[x]), t.map(func(x: int) -> Array: return W[x]), ctr + nn * .3, .5)

# ---- weights ------------------------------------------------------------------------------------------------
func tw(t: float) -> Array:
	if t < .2: return [HIPS, SPINE, 1.0]
	if t < .45: return [SPINE, HIPS, smoothstep(.2, .42, t)]
	if t < .72: return [CHEST, SPINE, smoothstep(.45, .7, t)]
	return [CHEST, NECK, 1.0 - .5 * smoothstep(.95, 1.02, t)]
const SEG := 12
func ang(i: float, n := SEG) -> float: return TAU * i / n
func torso_ring(t: float, inf: float, v: float, dy := 0.0) -> Ring:
	var P := []; for i in SEG: P.append(torso(t, ang(i), inf) + Vector3(0, dy, 0))
	return ring(P, tw(t), v)
func limb_ring(top: Vector3, y: float, rad: Vector2, zoff: float, bw: Array, v: float, n := 8, xoff := 0.0) -> Ring:
	var P := []; for i in n: var a := ang(i + .5, n); P.append(Vector3(top.x + xoff + sin(a) * rad.x, y, top.z + zoff - cos(a) * rad.y))
	return ring(P, bw, v)
func arm_w(s: int, u: float) -> Array:
	var o := 0 if s < 0 else 3
	if u < .75: return [ARM_L + o, CHEST, 1.0 if u > .12 else .72]
	if u < 1.25: return [FORE_L + o, ARM_L + o, smoothstep(.75, 1.25, u)]
	return [FORE_L + o, HAND_L + o, 1.0]
func leg_w(s: int, u: float) -> Array:
	var o := 0 if s < 0 else 3
	if u < .7: return [THIGH_L + o, HIPS, 1.0 if u > .2 else .75]
	if u < 1.3: return [SHIN_L + o, THIGH_L + o, smoothstep(.7, 1.3, u)]
	return [SHIN_L + o, FOOT_L + o, 1.0 if u < 1.9 else .7]
func arm_y(u: float) -> float: return joint[ARM_L].y - (minf(u, 1) * up_len + maxf(u - 1, 0) * fore_len)
func leg_y(u: float) -> float: return joint[THIGH_L].y - (minf(u, 1) * thigh_len + maxf(u - 1, 0) * shin_len)
var _puff := 0.0
func sleeve(s: int, u0: float, u1: float, inf0: float, inf1: float, steps: int, cap := true) -> void:
	var J := joint[ARM_L if s < 0 else ARM_R]; var R := []
	if cap:
		var cq := arm_r(0) + inf0; var cb := [CHEST, ARM_L if s < 0 else ARM_R, .45]; R.append(limb_ring(J, J.y + cq * .62, Vector2(cq * .42, cq * .5), 0, cb, 0, 8, -s * cq * .45)); R.append(limb_ring(J, J.y + cq * .3, Vector2(cq * .8, cq * .86), 0, cb, .1, 8, -s * cq * .16)); u0 = maxf(u0, .14)
	for i in steps + 1:
		var u := lerpf(u0, u1, float(i) / steps); var q := arm_r(u) + lerpf(inf0, inf1, float(i) / steps); q += _puff * (i % 2); R.append(limb_ring(J, arm_y(u), Vector2(q * .94, q * 1.05), 0, arm_w(s, u), u * 1.4))
	loft(R, 2.0, true, 3 if cap else 2)
func pant(s: int, u0: float, u1: float, inf0: float, inf1: float, steps: int, gather := 0.0) -> void:
	var J := joint[THIGH_L if s < 0 else THIGH_R]; var R := []
	if u0 < .05: var hr := (leg_r(0) + inf0); R.append(limb_ring(J, J.y + hr * .95, Vector2(hr * .5, hr * .6), 0, [HIPS, HIPS, 1.0], 0, 8, -s * .02)); R.append(limb_ring(J, J.y + hr * .5, Vector2(hr * .86, hr * .9), 0, [HIPS, THIGH_L if s < 0 else THIGH_R, .65], .1, 8, -s * .008))
	for i in steps + 1:
		var q := float(i) / steps; var u := lerpf(u0, u1, q); var e := lerpf(inf0, inf1, q) + (gather * sin(q * PI) if gather > 0 else 0.0); var rad := leg_r(u) + e; if gather > 0 and i == steps: rad = leg_r(u) + .012
		R.append(limb_ring(J, leg_y(u), Vector2(rad * .97, rad * 1.04), .006 * sin(clampf(u - 1, 0, 1) * PI), leg_w(s, u), u * 1.5, 8))
	loft(R, 2.0, true, 3 if u0 < .05 else 2)

# ---- assembly -----------------------------------------------------------------------------------------------
func build() -> Dictionary:
	if r.get("mask_only", false): # a mask on a stand: the shell and what is fixed to it, nobody inside
		if Recipe.covered(r): _head()
		_headgear(); return _mesh()
	var top := slot("top"); var outer := slot("outer"); var bot := slot("bottom"); if bot.is_empty(): bot = {id = "boxers", c1 = "#c8b48c", c2 = "#7a2a34", mat = "stripe_v"}
	var tid: String = top.get("id", ""); var oid: String = outer.get("id", ""); var bid: String = bot.id
	var skirted := bid in ["skirt", "longskirt", "pleated"]; var TS := Mix.of("top", tid, top); var OS := Mix.of("outer", oid, outer); var BS := Mix.of("bottom", bid, bot); long_top = TS.size() > 0 and TS.hem > .95; hooded = slot("hood").get("id", "") != "" and not Mix.hood_down(slot("hood"))
	# skin
	skin(); var tuck := func(t: float) -> float: return -.012 if (tid != "" and TS.is_empty() and t < .93 and t > .08) or t < .2 else 0.0
	var R := []; for t: float in [1.0, .965, .88, .76, .6, .44, .3, .13, 0.0]: R.append(torso_ring(t, tuck.call(t), t * 1.5))
	loft(R, 2.0, true, 2)
	var nj := joint[NECK]; var nr := .056 + .017 * b("neck") + .008 * b("fat"); loft([limb_ring(nj, joint[HEAD].y + .035, Vector2(nr * .92, nr), -.008, [HEAD, NECK, .7], 0), limb_ring(nj, nj.y + .02, Vector2(nr, nr * 1.05), 0, [NECK, CHEST, .6], .2), limb_ring(nj, nj.y - .035, Vector2(nr * 1.25, nr * 1.2), .002, [CHEST, NECK, .9], .4)], 1.5)
	var sl_len: float = {tank = 0.0, tee = .55, polo = .58, longsleeve = 1.93, hoodie = 1.93, bowling = .62, shirt = 1.95, sweater = 1.95, turtleneck = 1.95, ruffled = 1.6}.get(tid, 0.0); if sl_len > 0: sl_len = clampf(sl_len + .6 * top.get("sleeve", 0.0), .2, 1.97)
	var osl: float = {jacket = 1.95, cardigan = 1.93, blazer = 1.95, puffer = 1.93, denim = 1.93, anorak = 1.95, bomber = 1.92, coat = 1.95, longcoat = 1.97, raincoat = 1.95, housecoat = 1.75, straitlaced = 1.97}.get(oid, 0.0); if osl > 0: osl = clampf(osl + .6 * outer.get("sleeve", 0.0), .3, 1.97)
	var leg_c: float = {boxers = .38, trousers = 1.92, jeans = 1.9, sweats = 1.86, baggy = 1.72, wide = 1.95, shorts = .72, cargo = 1.92, overalls = 1.92, tights = 1.94}.get(bid, 0.0); if leg_c > 0: leg_c = clampf(leg_c + .5 * bot.get("len", 0.0), .2, 1.96)
	if OS.size(): osl = maxf(Tailor.cover(OS, outer, -1), Tailor.cover(OS, outer, 1))
	osl_ = osl; e_arm = (.02 if sl_len > .4 else 0.0) + (.018 if osl > .5 else 0.0); e_cuff = .034 if osl > 1.85 else (.02 if sl_len > 1.85 else 0.0)
	for s in [-1, 1]:
		var cov := maxf(sl_len if TS.is_empty() else Tailor.cover(TS, top, s), osl if OS.is_empty() else Tailor.cover(OS, outer, s)); skin(); if BS.size(): leg_c = Tailor.leg_cover(BS, bot, s)
		if cov < 1.9: sleeve(s, 0.0 if cov < .1 else maxf(cov - .15, 0), 2.0, 0, 0, 8 if cov < .1 else 5, cov < .1)
		if leg_c < 1.9: pant(s, maxf(leg_c - .15, 0.0), 2.0, 0, 0, 6)
		_hand(s); _foot(s)
	_head()
	if BS.size(): e_bot = .02; e_leg = .02; Tailor.legs(self, BS, bot, long_top)
	elif bid != "": _bottom(bot, bid, leg_c, skirted)
	if TS.size(): e_top = maxf(Tailor.along(TS.prof, .4) + .035 * maxf(top.get("fit", 0.0), -.25), .01) if oid == "" else .016; Tailor.wear(self, TS, top, oid != "" and oid != "apron")
	elif tid != "": _top(top, tid, sl_len, oid)
	if OS.size(): e_out = Tailor.along(OS.prof, .4) + .035 * maxf(outer.get("fit", 0.0), -.25); shut = not OS.has("open"); Tailor.wear(self, OS, outer)
	elif oid != "": _outer(outer, oid, osl)
	if slot("cape").get("id", "") != "": Tailor.cape(self, Cuts.of("cape", slot("cape").id), slot("cape"))
	if hooded: Tailor.hood(self, Cuts.of("hood", slot("hood").id), slot("hood"))
	elif slot("hood").get("id", "") != "": var hs := Cuts.of("hood", slot("hood").id); _hood(slot("hood"), maxf(e_out, e_top) + .006, 1.0 + 5.0 * hs.get("w", 0.0) + 2.0 * hs.get("h", 0.0))
	_badge(); Wear.build(self); Paint.garment(self); _headgear(); return _mesh()

func _bottom(p: Dictionary, id: String, L: float, skirted: bool) -> void:
	var e := .012 + .03 * maxf(p.get("fit", 0.0), -.3); if id == "tights": e = .005
	e_bot = e; style_slot(p, "denim" if id == "jeans" else "cloth", "#3a3a5c"); var R := []; for t: float in [.33, .24, .13, .04, -.02]: R.append(torso_ring(maxf(t, 0), e + (.012 if id in ["baggy", "wide"] else 0.0), t * 1.5, minf(t, 0) * .5))
	loft(R, 2.0, true, 2)
	if skirted:
		var n := {skirt = .95, pleated = .85, longskirt = 1.8}[id] as float; n = clampf(n + .5 * p.get("len", 0.0), .3, 1.92); if id == "pleated" and not p.has("mat"): _s.l = float(Lib.al("pleat"))
		_skirt(.13, n, e, .1 + .1 * p.get("flare", 0.0) + (.06 if id == "pleated" else 0.0), 5)
	else:
		var f1: float = {trousers = .018, jeans = .02, sweats = .03, baggy = .04, wide = .055, shorts = .03, cargo = .025, overalls = .026, boxers = .025, tights = .005}[id] + .05 * p.get("flare", 0.0)
		e_leg = e + .01; e_hem = f1 if L > 1.8 else 0.0
		for s in [-1, 1]: pant(s, 0.02, L, e + .004, maxf(f1, .004), 6 if L > 1 else 3, (.055 + .03 * p.get("flare", 0.0)) if id == "baggy" else (.026 if id == "sweats" else 0.0))
		if id in ["jeans", "sweats"] and L > 1: for s in [-1, 1]: var J := joint[THIGH_L if s < 0 else THIGH_R]; style("denim" if id == "jeans" else "rib", Color(p.get("c1", "#3a3a5c")).lightened(.18 if id == "jeans" else 0.0)); var q := leg_r(L) + (f1 if id == "jeans" else .01); loft([limb_ring(J, leg_y(L - .1), Vector2.ONE * (q + .008), 0, leg_w(s, L), 0), limb_ring(J, leg_y(L), Vector2.ONE * (q + .01), 0, leg_w(s, L), .15)], 2.0, true, 2)
		if id == "jeans": style_slot(p, "denim", "#3a3a5c"); for s in [-1, 1]: patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.2, .06, v), PI + s * .55 + lerpf(.26, -.26, u), e + .007), 1, 1, func(_u: float, _v: float) -> Array: return [HIPS, SPINE, 1.0], false, Vector2(.3, .3))
		if id == "sweats": style("cloth", p.get("c2", "#efe8cf")); for s in [-1, 1]: patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.31, .16, v), s * .1 + lerpf(-.025, .025, u), e + .012), 1, 2, func(_u: float, _v: float) -> Array: return [HIPS, SPINE, 1.0], true)
		if id == "cargo": for s in [-1, 1]:
			var J := joint[THIGH_L if s < 0 else THIGH_R]; var rr := leg_r(.55) + .03; trim_style(p); _box(Vector3(J.x + s * rr, leg_y(.55), 0), Vector3(.03, .13, .1), [THIGH_L if s < 0 else THIGH_R, HIPS, 1.0])
		if id == "overalls":
			patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.82, .3, v), lerpf(-.75, .75, u), .03), 5, 4, func(_u: float, v: float) -> Array: return tw(lerpf(.82, .3, v)))
			patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.6, .3, v), PI + lerpf(-.7, .7, u), .03), 5, 3, func(_u: float, v: float) -> Array: return tw(lerpf(.6, .3, v)))
			for s in [-1, 1]: _strap([[.82, .5 * s], [.95, .75 * s], [.975, 1.6 * s], [.92, PI - .5 * s], [.6, PI - .3 * s]], .02, .036)
	trim_style(p, "leather" if id in ["trousers", "cargo", "wide", "jeans"] else "cloth"); if id != "tights" and id != "overalls" and not long_top and not slot("top").get("id", "") in ["tank", "tee", "polo", "longsleeve", "bowling", "hoodie", "sweater", "turtleneck", "ruffled", "shirt"]: loft([torso_ring(.345, e + .006, 0), torso_ring(.295, e + .008, .12)], 3.0)
func _strap(path: Array, w: float, inf: float) -> void:
	for i in path.size() - 1:
		var a: Array = path[i]; var c: Array = path[i + 1]; patch(func(u: float, v: float) -> Vector3: var t := lerpf(a[0], c[0], v); return torso(minf(t, .97), lerpf(a[1], c[1], v), inf) + Vector3((u - .5) * w * 2, 0, 0), 1, 2, func(_u: float, v: float) -> Array: return tw(lerpf(a[0], c[0], v)), true)
func _skirt(t0: float, L: float, e: float, flare: float, steps: int, open := 0.0, cloth := .0) -> void:
	var q0 := _row(t0); var R := []; var y0 := ty(t0); var y1 := leg_y(L); var hx := absf(joint[THIGH_L].x)
	for i in steps + 1:
		var u := float(i) / steps; var y := lerpf(y0, y1, u); var lu := clampf((joint[THIGH_L].y - y) / leg * 2, 0, 2); var need := hx + leg_r(lu) + .018; var P := []; var W := []; var w := maxf(q0[0] + e + cloth, need if u > .15 else 0.0) + flare * u; var fr := maxf(q0[1] + e + cloth, leg_r(lu) + .025) + flare * u * .8; var bk := maxf(q0[2] + e + cloth, leg_r(lu) + .025) + flare * u * .8
		for j in SEG: var a := ang(j); var sn := sin(a); var cs := cos(a); P.append(Vector3(signf(sn) * pow(absf(sn), .82) * w, y, -signf(cs) * pow(absf(cs), .82) * (fr if cs > 0 else bk))); W.append(_skirt_w(lu, u, sn))
		R.append(ring(P, W, u * (y0 - y1) * 3))
	if open <= 0: loft(R, 4.0); _flip_loft(R)
	else: # split front: start and end either side of the opening
		var O := []; for g: Ring in R: var P := []; var W := []; for j in range(1, SEG): P.append(g.p[j]); W.append(g.w[j])
		for g: Ring in R: O.append(ring(Array(g.p).slice(0, SEG), g.w, g.v))
		loft(O, 4.0); _flip_loft(O)
## cloth hangs from the hips, then from whichever leg is nearer, then from the shins: it can stride and it can sit down
func _skirt_w(lu: float, u: float, sn: float) -> Array:
	if u < .05: return [HIPS, HIPS, 1.0]
	if lu < .3: return [THIGH_R if sn > 0 else THIGH_L, HIPS, .35 + .4 * absf(sn)]
	var m := smoothstep(-.6, .6, sn); return [THIGH_R, THIGH_L, m] if lu < 1.04 else [SHIN_R, SHIN_L, m]
func _flip_loft(R: Array) -> void:
	var keep: Color = _s.c1; _s.c1 = keep.darkened(.55); var S := []
	for g: Ring in R: var P := Array(g.p); var W = g.w.duplicate(); P.reverse(); W.reverse(); S.append(ring(P, W, g.v))
	loft(S, 4.0, true, 0, 0.0); _s.c1 = keep
func _top(p: Dictionary, id: String, L: float, oid: String) -> void:
	var fit: float = p.get("fit", 0.0); var e: float = {tank = .008, tee = .014, polo = .016, longsleeve = .013, hoodie = .03, bowling = .024, shirt = .014, sweater = .024, turtleneck = .01, ruffled = .02}[id] + .035 * maxf(fit, -.3); if oid != "" and oid != "apron": e = minf(e, .016)
	e_top = e; style_slot(p, "knit_band" if id == "sweater" and not p.has("mat") else "cloth", "#8a8478"); var hem = (.2 if id in ["bowling", "sweater", "tee", "polo", "longsleeve", "hoodie"] else .28) - .2 * p.get("len", 0.0); hem = clampf(hem, .02, .5); var up := .93 if id in ["tank", "bowling"] else .965
	var R := []; for t: float in [up, .88, .76, .6, .44, lerpf(hem, .44, .5), hem]: R.append(torso_ring(t, e + (.01 if t == hem and id != "sweater" else 0.0), t * 1.5))
	loft(R, 2.0, true, 2)
	if L > 0 and L > osl_: for s in [-1, 1]: sleeve(s, 0, L, e * .8, (.03 if L < 1 else .008) + .04 * p.get("flare", 0.0), 3 if L < 1 else 7)
	if p.has("c2"): trim_style(p)
	else: style("cloth", Color(p.get("c1", "#888888")).darkened(.12))
	if id == "polo": _placket(e, .74, up)
	if id == "polo" and L > osl_: for s in [-1, 1]: var J := joint[ARM_L if s < 0 else ARM_R]; loft([limb_ring(J, arm_y(L - .07), Vector2.ONE * (arm_r(L) + .032), 0, arm_w(s, L), 0), limb_ring(J, arm_y(L), Vector2.ONE * (arm_r(L) + .034), 0, arm_w(s, L), .1)], 2.0)
	if id == "longsleeve": var nj := joint[NECK]; loft([limb_ring(nj, nj.y + .012, Vector2.ONE * (.072 + .018 * b("neck")), 0, [CHEST, NECK, .7], 0), limb_ring(nj, nj.y - .02, Vector2.ONE * (.088 + .02 * b("neck")), 0, [CHEST, NECK, .9], .15)], 3.0)
	if id == "hoodie":
		if oid == "" and not hooded: _hood(p, e)
		style_slot(p, "cloth", "#6a6a74"); patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.44, hem + .04, v), lerpf(.62, -.62, u) * (.72 + .28 * minf(v * 2, 1)), e + .014), 4, 2, func(_u: float, v: float) -> Array: return tw(lerpf(.44, hem, v)), false, Vector2(1, .6)); trim_style(p); for s in [-1, 1]: patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.93, .74, v), s * .16 + lerpf(-.02, .02, u), e + .014), 1, 2, func(_u: float, _v: float) -> Array: return [CHEST, SPINE, 1.0], true)
		loft([torso_ring(hem + .04, e + .006, 0), torso_ring(hem - .015, e + .002, .2)], 4.0)
	if id in ["bowling", "shirt", "polo"]: if id != "polo": _placket(e, hem, up)
	if id in ["bowling", "shirt", "polo"]: _collar(.022, .03 + .02 * p.get("collar", 0.0))
	if id == "bowling" and L > osl_: for s in [-1, 1]: var J := joint[ARM_L if s < 0 else ARM_R]; loft([limb_ring(J, arm_y(L - .1), Vector2.ONE * (arm_r(L) + .031), 0, arm_w(s, L), 0), limb_ring(J, arm_y(L), Vector2.ONE * (arm_r(L) + .034), 0, arm_w(s, L), .1)], 2.0)
	if id == "turtleneck": style_slot(p, "knit", "#444444"); var nj := joint[NECK]; loft([limb_ring(nj, joint[HEAD].y + .0, Vector2.ONE * (.066 + .017 * b("neck")), 0, [NECK, CHEST, .8], 0), limb_ring(nj, nj.y - .02, Vector2.ONE * (.078 + .02 * b("neck")), 0, [NECK, CHEST, .4], .2)], 3.0)
	if id == "ruffled": style("pleat_plain", p.get("c2", "#efe8cf")); for i in 3: var t := .92 - i * .09; patch(func(u: float, v: float) -> Vector3: return torso(t - v * .07, lerpf(-.38, .38, u), e + .008 + .035 * v), 3, 1, func(_u: float, _v: float) -> Array: return [CHEST, SPINE, 1.0], true, Vector2(1, .4))
func _hood(p: Dictionary, e: float, big := 1.0) -> void: # a hood lying down behind the neck
	style_slot(p, "cloth", "#6a6a74"); var P := []; for i in 9: var a := lerpf(.75, TAU - .75, i / 8.0); var m := sin(i / 8.0 * PI); P.append(torso(.95 - .015 * m, a, e + .012 + .03 * m) + Vector3(0, .02 + .012 * m, 0))
	Wear.tube(self, P, [.014, .026, .04, .05, .054, .05, .04, .026, .014].map(func(x: float) -> float: return x * minf(big, 1.7)), [[CHEST, NECK, .85]], 6)
func _placket(e: float, t0: float, t1: float) -> void: patch(func(u: float, v: float) -> Vector3: return torso(lerpf(t1, t0, v), lerpf(-.09, .09, u), e + .007), 1, 6, func(_u: float, v: float) -> Array: return tw(lerpf(t1, t0, v)), false, Vector2(.2, 2))
func _collar(h: float, w: float) -> void:
	var nj := joint[NECK]; var rr := .068 + .02 * b("neck") + .008 * b("fat")
	for s in [-1, 1]: patch(func(u: float, v: float) -> Vector3: var a := (lerpf(PI, .18, u) if s > 0 else lerpf(-.18, -PI, u)); var q := rr + v * w; return Vector3(sin(a) * q, nj.y + h - v * (h + .02 + .02 * (1 - absf(a) / PI)), nj.z - cos(a) * q * 1.08), 5, 1, func(_u: float, _v: float) -> Array: return [CHEST, NECK, .8], true)
func _outer(p: Dictionary, id: String, L: float) -> void:
	var e: float = {jacket = .034, cardigan = .03, blazer = .034, puffer = .05, denim = .034, anorak = .044, bomber = .045, vest = .026, coat = .04, longcoat = .042, raincoat = .05, housecoat = .045, apron = .034, poncho = .05, straitlaced = .03}[id] + .04 * maxf(p.get("fit", 0.0), -.35)
	e_out = e; shut = not id in ["cardigan", "blazer", "apron", "poncho"]; style_slot(p, {raincoat = "rubber", housecoat = "quilt", denim = "denim", puffer = "patent", cardigan = "knit"}.get(id, "cloth"), "#5a4a3a"); var skirt: float = {coat = .75, longcoat = 1.5, raincoat = .8, housecoat = 1.35, straitlaced = 1.1}.get(id, 0.0); if skirt > 0: skirt = clampf(skirt + .5 * p.get("len", 0.0), .2, 1.9)
	if id == "apron":
		patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.8, .13, v), lerpf(-1.0, 1.0, u), e), 6, 5, func(_u: float, v: float) -> Array: return tw(lerpf(.8, .13, v)), true, Vector2(1, 1.2))
		var n := clampf(.9 + .5 * p.get("len", 0.0), .3, 1.8); var y0 := ty(.13); patch(func(u: float, v: float) -> Vector3: var q := torso(.13, lerpf(-1.0, 1.0, u), e + .02 * v); q.z = minf(q.z, -leg_r(clampf(v * n, 0, 1.9)) - .035); return Vector3(q.x * (1 + .15 * v), lerpf(q.y, leg_y(n), v), q.z), 6, 3, func(u: float, v: float) -> Array: return [HIPS, THIGH_R if u > .5 else THIGH_L, 1.0 - .7 * v], true, Vector2(1, .8))
		trim_style(p); loft([torso_ring(.4, e + .004, 0), torso_ring(.35, e + .006, .1)], 3.0); for s in [-1, 1]: _strap([[.8, .55 * s], [.95, .7 * s], [.97, 1.7 * s], [.88, PI - .3 * s]], .018, e + .002)
		return
	if id == "poncho":
		var R := []; var nr := .085 + .02 * b("neck"); var y := ty(1.0) + .02; var w := joint[ARM_R].x + arm_r(.3) + .05
		for i in 6:
			var u := i / 5.0; var P := []; var W := []; for j in SEG: var a := ang(j); var q := torso(clampf(1 - u, .2, 1), a, e); P.append(Vector3(sin(a) * lerpf(nr, w + .06 * u, minf(u * 1.8, 1)), y - u * (.55 + .2 * p.get("len", 0.0)) * k - .05 * absf(sin(a)) * u, minf(q.z, -lerpf(nr, .16, u)) if cos(a) > .1 else (maxf(q.z, lerpf(nr, .17, u)) if cos(a) < -.1 else 0.0))); W.append([CHEST, SPINE, 1.0 - u * .6])
			R.append(ring(P, W, u * 1.5))
		loft(R, 4.0); _flip_loft(R); return
	var hem: float = .13 if skirt > 0 else {jacket = .1, bomber = .24, vest = .2, cardigan = .12, blazer = .06, puffer = .2, denim = .2, anorak = .08}.get(id, .1); if skirt <= 0: hem = clampf(hem - .2 * p.get("len", 0.0), .0, .5)
	if id in ["cardigan", "blazer"]:
		var gp := func(t: float) -> float: return (.13 if id == "cardigan" else .06) + .42 * smoothstep(.62, .97, t) + (.22 * smoothstep(.3, .05, t) if id == "blazer" else 0.0)
		patch(func(u: float, v: float) -> Vector3: var t := lerpf(.97, hem, v); var g: float = gp.call(t); return torso(t, lerpf(g, TAU - g, u), e * (.55 if v < .01 else 1.0)), 12, 7, func(_u: float, v: float) -> Array: return tw(lerpf(.97, hem, v)), true, Vector2(2, 1.4))
		for s in [-1, 1]: sleeve(s, 0, L, e * .7, .02 + .05 * p.get("flare", 0.0), 7)
		if id == "blazer": style(p.get("mat", "cloth"), p.get("c2", "#" + Color(p.get("c1", "#5a4a3a")).lightened(.08).to_html(false)))
		else: trim_style(p, "rib")
		for s in [-1, 1]:
			var wd = (.34 + .2 * p.get("collar", 0.0)) if id == "blazer" else .09; var lo := .6 if id == "blazer" else hem
			patch(func(u: float, v: float) -> Vector3: var t := lerpf(.965, lo, v); var g: float = gp.call(t); var pk = wd * ((1 - absf(v - .35) * 1.4) if id == "blazer" else 1.0); return torso(t, s * (g + maxf(pk, .03) * u), e * (.7 if v < .01 else 1.0) + .01), 1, 6, func(_u: float, v: float) -> Array: return tw(lerpf(.965, lo, v)), true, Vector2(.3, 1.4))
		if id == "blazer": _collar(.02, .05 + .03 * p.get("collar", 0.0))
		style("brass", p.get("c2", "#a8803a") if id == "blazer" else "#4a3626"); for i in (2 if id == "blazer" else 4): var t := lerpf(.52, hem + .06, i / 3.0); _box(torso(t, -.09, e + .014), Vector3(.018, .018, .01), tw(t))
		if id == "blazer": style_slot(p, "cloth", "#5a4a3a"); for s in [-1, 1]: patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.27, .2, v), s * .85 + lerpf(.3, -.3, u), e + .01), 2, 1, func(_u: float, _v: float) -> Array: return tw(.24), false, Vector2(.4, .15))
		return
	if id == "puffer":
		var R := []; for i in 11: var t := lerpf(.965, hem, i / 10.0); R.append(torso_ring(t, e * (.5 if i == 0 else 1.0) + (.024 if i % 2 == 1 else 0.0), t * 1.5))
		loft(R, 2.0, true, 2, .7); for s in [-1, 1]: _puff = .02; sleeve(s, 0, L, e * .8, .03, 9); _puff = 0.0
		trim_style(p); _placket(e + .02, hem, .93); var nj := joint[NECK]; style_slot(p, "patent", "#5a4a3a"); loft([limb_ring(nj, nj.y + .055, Vector2.ONE * (.085 + .018 * b("neck")), 0, [CHEST, NECK, .7], 0), limb_ring(nj, nj.y + .015, Vector2.ONE * (.108 + .02 * b("neck")), 0, [CHEST, NECK, .8], .2), limb_ring(nj, nj.y - .03, Vector2.ONE * (.115 + .02 * b("neck")), 0, [CHEST, NECK, .9], .4)], 2.0, true, 0, .7); return
	if id == "anorak": if not hooded: _hood(p, e)
	if id == "anorak": style_slot(p, "cloth", "#5a4a3a")
	var R := []; for t: float in [.97, .88, .76, .6, .44, lerpf(hem, .44, .5), hem]: R.append(torso_ring(t, e * (.55 if t > .95 else 1.0) + (.03 if id == "bomber" and t < .44 and t > hem else 0.0), t * 1.5))
	loft(R, 2.0, true, 2 if skirt <= 0 else 0); if skirt > 0: _skirt(hem, skirt, e, .06 + .1 * p.get("flare", 0.0), 5)
	if L > 0: for s in [-1, 1]: sleeve(s, 0, L, e * .7, .02 + .05 * p.get("flare", 0.0), 7)
	trim_style(p, "knit" if id == "bomber" else p.get("mat", "cloth") if not str(p.get("mat", "")).contains("_") else "cloth"); if id != "straitlaced": _placket(e, hem, .9)
	if id in ["jacket", "coat", "longcoat", "housecoat", "raincoat"]: _collar(.045, .06 + .05 * p.get("collar", 0.0))
	if id == "denim":
		_collar(.04, .055 + .05 * p.get("collar", 0.0)); style("denim", Color(p.get("c1", "#36506e")).darkened(.12)); for s in [-1, 1]: patch(func(u: float, v: float) -> Vector3: return torso(lerpf(.8, .66, v), s * .5 + lerpf(.24, -.24, u), e + .008), 2, 1, func(_u: float, _v: float) -> Array: return [CHEST, SPINE, 1.0], false, Vector2(.4, .3))
		style("brass", "#a8803a"); for s in [-1, 1]: _box(torso(.77, s * .5, e + .012), Vector3(.012, .012, .008), [CHEST, SPINE, 1.0])
	if id == "anorak": style("cloth", p.get("c2", "#efe8cf")); loft([torso_ring(.66, e + .004, 0), torso_ring(.6, e + .004, .12)], 3.0)
	if id in ["bomber", "denim"]: loft([torso_ring(hem + .05, e + .01, 0), torso_ring(hem - .02, e - .01, .2)], 4.0)
	if id in ["longcoat", "housecoat", "coat"]: loft([torso_ring(.4, e + .008, 0), torso_ring(.34, e + .01, .1)], 3.0)
	if id == "straitlaced": style("leather", p.get("c2", "#855b47")); for t: float in [.75, .55, .36]: loft([torso_ring(t + .025, e + .008, 0), torso_ring(t - .025, e + .01, .1)], 3.0)
	if id != "vest" and L > 1: for s in [-1, 1]: var J := joint[ARM_L if s < 0 else ARM_R]; loft([limb_ring(J, arm_y(L - .14), Vector2.ONE * (arm_r(L) + .024 + .05 * p.get("flare", 0.0)), 0, arm_w(s, L), 0), limb_ring(J, arm_y(L), Vector2.ONE * (arm_r(L) + .027 + .05 * p.get("flare", 0.0)), 0, arm_w(s, L), .1)], 2.0)
func _badge() -> void:
	var p := slot("badge"); if p.get("id", "") == "": return
	style(p.id, p.get("c1", "#d8c08a"), p.get("c1", "#d8c08a"), p.get("wear", .2)); var e := .06 + .035 * maxf(maxf(slot("top").get("fit", 0.0), slot("outer").get("fit", 0.0)), 0) ; var oid: String = slot("outer").get("id", ""); e = {"": .032, "apron": .032, "vest": .034}.get(oid, .052) + .035 * maxf(slot("outer" if oid != "" else "top").get("fit", 0.0), 0); var sc: Array = p.get("scl", [1, 1, 1]); var po: Array = p.get("pos", [0, 0, 0])
	var w: float = .82 * sc[0]; var h: float = .19 * sc[1]; patch(func(u: float, v: float) -> Vector3: return torso(clampf(.68 + po[1] * 2 + lerpf(h, -h, v), .05, .95), PI - lerpf(-w, w, u) + po[0] * 6, e), 5, 5, func(_u: float, v: float) -> Array: return tw(clampf(.68 + lerpf(h, -h, v), .05, .95)))
func _box(c: Vector3, d: Vector3, bw: Array) -> void:
	var h := d * .5; loft([ring([c + Vector3(-h.x, h.y, -h.z), c + Vector3(h.x, h.y, -h.z), c + Vector3(h.x, h.y, h.z), c + Vector3(-h.x, h.y, h.z)], bw, 0), ring([c + Vector3(-h.x, -h.y, -h.z), c + Vector3(h.x, -h.y, -h.z), c + Vector3(h.x, -h.y, h.z), c + Vector3(-h.x, -h.y, h.z)], bw, .3)], 1.0, true, 3, 0.0)
func _hand(s: int) -> void:
	var g := slot("glove_l" if s < 0 else "glove_r"); var id: String = Ends.base(g.get("id", "")); var made = Ends.GLOVES.has(g.get("id", "")); var H := HAND_L if s < 0 else HAND_R; var J := joint[H]; var W := [H, H, 1.0]
	var paint := func() -> void:
		if id == "": skin()
		elif made: style_slot(g, Ends.GLOVES[g.id].m, "#2a2830")
		else: style_slot(g, {work = "leather", long = "cloth", mitten = "knit", claw = "rubber", bandage = "burlap", fingerless = "leather", dress = "cloth", dish = "rubber"}[id], "#2a2830")
	paint.call(); var f0 := finger(s, 0); var q: float = f0.q; var e: float = f0.e; var w: float = f0.w; var th: float = f0.th; var y := J.y
	if id == "fingerless": w += .004; th += .004
	# palm: a wedge, thicker at the heel of the hand, with the knuckles standing a little proud
	loft([limb_ring(J, y + .012, Vector2(arm_r(2) * .8 + e, arm_r(2) + e), 0, [H, H - 1, .5], 0, 6), limb_ring(J, y - .03 * q, Vector2(th * 1.15, w * .98), 0, W, .15, 6), limb_ring(J, y - .066 * q, Vector2(th * 1.08, w * 1.05), -.001, W, .25, 6), limb_ring(J, y - .092 * q, Vector2(th * .8, w * .98), -.001, W, .3, 6)], 1.0, true, 2)
	if id == "mitten": var m := finger(s, 1); var b0: int = m.bone; loft([limb_ring(J, y - .075 * q, Vector2(th * 1.05, w * 1.02), -.001, [b0, H, .5], 0, 6), limb_ring(J, y - .082 * q - m.len * .48, Vector2(th, w), -.001, [b0 + 1, b0, .5], .15, 6), limb_ring(J, y - .082 * q - m.len * .95, Vector2(th * .7, w * .62), -.001, [b0 + 1, b0, 1.0], .3, 6)], 1.0, true, 2)
	for i in ([4] if id == "mitten" else [0, 1, 2, 3, 4]):
		var d := finger(s, i); var a := d.bone as int; var c: Vector3 = d.at; var L: float = d.len; var rx: float = d.rx; var rz: float = d.rz; var bare := id == "fingerless"; var tip := .12 if id == "claw" else .62
		loft([limb_ring(c, c.y + .014 * q, Vector2(rx * 1.02, rz * 1.02), 0, [a, H, .4], 0, 4), limb_ring(c, c.y - L * .42, Vector2(rx * .98, rz * 1.02), 0, [a, a, 1.0], .08, 4)] + ([] if bare else [limb_ring(c, c.y - L * .58, Vector2(rx * .95, rz), 0, [a + 1, a + 1, 1.0], .12, 4), limb_ring(c, c.y - L * .86, Vector2(rx * .8, rz * .88), 0, [a + 1, a + 1, 1.0], .17, 4), limb_ring(c, c.y - L, Vector2(rx * tip, rz * tip), 0, [a + 1, a + 1, 1.0], .2, 4)]), 1.0, true, 2)
		if bare: skin(); loft([limb_ring(c, c.y - L * .38, Vector2(rx * .84, rz * .86), 0, [a, a, 1.0], 0, 4), limb_ring(c, c.y - L * .5, Vector2(rx * .82, rz * .84), 0, [a + 1, a, .5], .05, 4), limb_ring(c, c.y - L * .86, Vector2(rx * .74, rz * .78), 0, [a + 1, a + 1, 1.0], .15, 4), limb_ring(c, c.y - L, Vector2(rx * .5, rz * .55), 0, [a + 1, a + 1, 1.0], .2, 4)], 1.0, true, 2); paint.call()
		if id in ["", "fingerless"]: # fingernails, on the back of the hand
			style("plain", r.get("nails", "#" + Color(r.skin).lerp(Color("#f0c8b8"), .45).to_html(false)), null, 0, .3); var n0 := s * (rx * .74 + .0012); var n1 := s * (rx * .52 + .0012); var hz := rz * .5; var P := [Vector3(c.x + n0, c.y - L * .8, c.z - hz), Vector3(c.x + n0, c.y - L * .8, c.z + hz), Vector3(c.x + n1, c.y - L * 1.0, c.z + hz * .8), Vector3(c.x + n1, c.y - L * 1.0, c.z - hz * .8)]; var N1 := [a + 1, a + 1, 1.0]; var cc := c - Vector3(s * .02, L * .9, 0)
			for t: Array in ([[0, 1, 2], [0, 2, 3]] if s < 0 else [[0, 2, 1], [0, 3, 2]]): tri(t.map(func(x: int) -> Vector3: return P[x]), [Vector2.ZERO, Vector2(.1, 0), Vector2(.1, .1)], [N1, N1, N1], cc, .3)
			paint.call()
	if made: Ends.glove(self, s, g); return
	var F0 := H - 1
	if id in ["long", "work", "dish"]:
		trim_style(g, "leather" if id == "work" else "cloth"); var L: float = {long = .9, work = .35, dish = .55}[id]; if id != "work": style_slot(g, "cloth" if id == "long" else "rubber", "#2a2830")
		loft([limb_ring(J, y + fore_len * L, Vector2.ONE * (arm_r(2 - L) + (.03 if id != "dish" else .04)), 0, [F0, F0, 1.0], 0), limb_ring(J, y + fore_len * L * .5, Vector2.ONE * (arm_r(2 - L * .5) + .026), 0, [F0, F0, 1.0], .3), limb_ring(J, y - .005, Vector2.ONE * (arm_r(2) + .01), 0, [H, F0, .5], .6)], 2.0)
	if id == "dress": trim_style(g, "cloth"); Wear.band(self, J, y + .012, arm_r(1.95) + .007, .022, [F0, F0, 1.0])
	if id == "fingerless": trim_style(g, "leather"); Wear.band(self, J, y + .014, arm_r(1.95) + .008, .03, [F0, F0, 1.0])
	if id == "bandage": for i in 4: loft([limb_ring(J, y + .03 + i * .045, Vector2.ONE * (arm_r(1.9 - i * .15) + .006 + .004 * (i % 2)), 0, [F0, F0, 1.0], 0), limb_ring(J, y - .012 + i * .045, Vector2.ONE * (arm_r(1.95 - i * .15) + .012), 0, [F0, F0, 1.0], .1)], 2.0)
func _foot(s: int) -> void:
	var p := slot("shoe_l" if s < 0 else "shoe_r"); var id: String = p.get("id", ""); var J := joint[FOOT_L if s < 0 else FOOT_R]; var F0 := FOOT_L if s < 0 else FOOT_R; var W := [F0, F0, 1.0]; var e := .004
	if Ends.SHOES.has(id): Ends.shoe(self, s, p); return
	var L := .2 * (1 + .3 * b("foot_len")) * lerpf(1, k, .5); var w := .043 * (1 + .4 * b("foot_wid")) + .006 * b("fat"); var toe := 1.0; var h := .058
	if id in ["", "sandal"]: skin()
	else: style_slot(p, "rubber" if id == "welly" else ("cloth" if id == "hightop" else "leather"), "#3a2a22"); e = .012
	match id:
		"oxford": L *= 1.06; toe = .82
		"mary": toe = .95; h *= .8
		"clown": L *= 1.45; toe = 1.45; h = .075; w *= 1.2
		"welly", "boot": w *= 1.18; h = .075; toe = 1.08
		"pointed": L *= 1.25; toe = .3
		"hoof": L *= .75; toe = .9; h = .09
		"platform": w *= 1.1
		"slipper": w *= 1.1; toe = 1.2; h *= .8
	toe *= 1 + .4 * p.get("toe", 0.0); w += e; var g := func(z: float, hw: float, y0: float, y1: float, v: float) -> Ring: # section across the foot, front to back
		return ring([J + Vector3(0, y1 - J.y, z), J + Vector3(-hw * .75, lerpf(y0, y1, .75) - J.y, z), J + Vector3(-hw, y0 - J.y, z), J + Vector3(hw, y0 - J.y, z), J + Vector3(hw * .75, lerpf(y0, y1, .75) - J.y, z)], W, v)
	var bz := .062 + e; var y := sole; loft([g.call(bz, w * .72, y, y + h * 1.25, 0), g.call(bz * .3, w * .85, y, y + h * 1.75, .15), g.call(-L * .3, w * .95, y, y + h * 1.25, .35), g.call(-L * .62, w * 1.08 * lerpf(1, toe, .6), y, y + h * .85 * (1.35 if id == "clown" else 1.0), .55), g.call(-L * .86, w * .82 * toe, y, y + h * .6 * (1.6 if id == "clown" else 1.0), .7), g.call(-L * .92, w * .45 * toe, y, y + h * .3, .75)], 1.0, true, 3, .35)
	if id == "": return
	var shaft: float = {boot = .32, hightop = .2, welly = .52, platform = .1, sneaker = .04, hoof = .4}.get(id, 0.0) + .3 * p.get("shaft", 0.0) * (1.0 if id in ["boot", "welly", "platform", "hoof", "sneaker", "hightop"] else 0.0)
	if shaft > .1: e_shaft = .036 if id == "welly" else .024
	if shaft > .02:
		var S := F0 - 1; var R := []; for i in 4: var u := i / 3.0; var y2 := lerpf(J.y + shin_len * shaft, J.y - .02, u); var lu := 2 - shaft * (1 - u); R.append(limb_ring(J, y2, Vector2.ONE * (leg_r(lu) + (.03 if id == "welly" else .018)), .004, [F0, S, 0.0 if u < .5 else u * .6], u))
		loft(R, 2.0, true, 1); trim_style(p, "rubber"); loft([limb_ring(J, J.y + shin_len * shaft + .006, Vector2.ONE * (leg_r(2 - shaft) + (.036 if id == "welly" else .024)), .004, [S, S, 1.0], 0), limb_ring(J, J.y + shin_len * shaft - .03, Vector2.ONE * (leg_r(2 - shaft) + (.036 if id == "welly" else .024)), .004, [S, S, 1.0], .1)], 2.0, true, 1)
	trim_style(p, "rubber"); var t := maxf(sole, .012); loft([ring([J + Vector3(-w * .8, t - J.y, bz + .004), J + Vector3(w * .8, t - J.y, bz + .004), J + Vector3(w * 1.05, t - J.y, -L * .3), J + Vector3(w * 1.14 * lerpf(1, toe, .6), t - J.y, -L * .64), J + Vector3(w * .55 * toe, t - J.y, -L * .95), J + Vector3(-w * .55 * toe, t - J.y, -L * .95), J + Vector3(-w * 1.14 * lerpf(1, toe, .6), t - J.y, -L * .64), J + Vector3(-w * 1.05, t - J.y, -L * .3)].map(func(q: Vector3) -> Vector3: return q), W, 0), ring([J + Vector3(-w * .8, -J.y, bz + .004), J + Vector3(w * .8, -J.y, bz + .004), J + Vector3(w * 1.05, -J.y, -L * .3), J + Vector3(w * 1.14 * lerpf(1, toe, .6), -J.y, -L * .64), J + Vector3(w * .55 * toe, -J.y, -L * .95), J + Vector3(-w * .55 * toe, -J.y, -L * .95), J + Vector3(-w * 1.14 * lerpf(1, toe, .6), -J.y, -L * .64), J + Vector3(-w * 1.05, -J.y, -L * .3)], W, .1)].map(func(q: Ring) -> Ring: var P := Array(q.p); P.reverse(); return ring(P, W, q.v)), 3.0, true, 3, 0.0)
	if id == "slipper": style("cloth", p.get("c2", "#efe8cf")); _box(J + Vector3(0, sole + h * 1.35 - J.y + .012, -L * .5), Vector3(.045, .04, .045), W); _box(J + Vector3(0, sole + h * 1.3 - J.y, -L * .22), Vector3(w * 1.9, .03, .05), W)
	if id == "sandal": style_slot(p, "leather", "#855b47"); for q: Array in [[.62, .85, 1.14], [.34, 1.15, 1.02], [-.05, 1.72, .92]]: _box(J + Vector3(0, sole + h * q[1] * .5 - J.y + .002, -L * q[0]), Vector3(w * q[2] * 2.06, h * q[1] + .006, .026), W)
	if id == "mary": _box(J + Vector3(0, sole + h * 1.42 - J.y, -L * .24), Vector3(w * 1.85, .016, .02), W); style("brass", p.get("c2", "#a8803a")); _box(J + Vector3(s * w * .95, sole + h * 1.1 - J.y, -L * .24), Vector3(.008, .018, .018), W)
	if id == "oxford": style("leather", p.get("c2", "#2a1a12")); loft([g.call(-L * .7, w * 1.04, y, y + h * .84, 0), g.call(-L * .73, w * 1.03, y, y + h * .83, .05)], 1.0); _box(J + Vector3(0, sole + h * 1.28 - J.y, -L * .3), Vector3(w * 1.2, .012, .07), W)
	if id in ["boot", "sneaker", "hightop", "oxford"]: style("cloth", p.get("c2", "#efe8cf")); for i in 4: _box(J + Vector3(0, sole + h * lerpf(.93, 1.44, i / 3.0) - J.y + .004, -L * lerpf(.56, .2, i / 3.0)), Vector3(w * 1.0, .007, .012), W)

func _head() -> void:
	var HW := [HEAD, HEAD, 1.0]; var o := head_c; skin(); var R := []
	if Recipe.covered(r): var ms := slot("m_shell"); style("cloth" if ms.id != "shell_fold" else "paper", Color(ms.get("c1", "#4a4048")).darkened(.45 if ms.id != "shell_fold" else .12)) # a lining: no bare skin through the gaps
	for v: float in [1.0, .91, .78, .64, .54, .42, .28, .13, 0.0]:
		var P := []; for i in SEG: P.append(o + head(v, ang(i)))
		R.append(ring(P, HW, (1 - v) * .8))
	loft(R, 2.0, true, 3, .4)
	var hood: bool = Recipe.covered(r); if hood: _hair(not r.slots.m_shell.id in ["shell_fold", "shell_moon"]); return
	# nose, ears
	var nl := .05 + .022 * f("nose_len"); var nw := .019 + .009 * f("nose_wid"); var ny := .016; var br := .012 + .01 * f("nose_bridge"); var P0 := face_at(0, ny + .01, .002 + br * .4); var tip := face_at(0, ny - nl, .026 + .012 * f("nose_len")) + Vector3(.014 * f("nose_skew"), 0, 0); var und := face_at(0, ny - nl - .014, .002); var l := face_at(-nw, ny - nl - .006, .002); var rr := face_at(nw, ny - nl - .006, .002); var c := o + Vector3(0, -.02, 0)
	for t: Array in [[P0, l, tip], [P0, tip, rr], [l, und, tip], [und, rr, tip]]: tri([t[0] + o, t[2] + o, t[1] + o] if false else [t[0] + o, t[1] + o, t[2] + o], [Vector2(0, 0), Vector2(.1, .2), Vector2(.2, 0)], [HW, HW, HW], c, .3); tri([t[0] + o, t[2] + o, t[1] + o], [Vector2(0, 0), Vector2(.1, .2), Vector2(.2, 0)], [HW, HW, HW], c, 0.0)
	var es := 1.0 + .5 * f("ears"); for s in [-1, 1]: _gear("ear_human", {c1 = r.skin, mat = "skin" if r.get("skin_t", "") == "" else r.skin_t}, o + head(.45, PI / 2 * s * 1.06, -.004), Vector3.ZERO, Vector3(es, es * 1.05, es) * (1 + .45 * f("ear_l" if s < 0 else "ear_r")), s < 0, HEAD)
	# painted features ride on the face surface
	var gap := .041 + .012 * f("eye_gap"); Paint.face(self)
	for s in [-1, 1]:
		var side := "l" if s < 0 else "r"; style(F.get("eye_" + side, "eye_tired"), Paint.colour_at(self, s * gap, .016 + .02, Color(r.get("lid", r.skin))), r["eye_" + side], 0, 2.0); if r.has("iris_" + side): Eyes.dress(self, F.get("eye_" + side, "eye_tired"), r["iris_" + side])
		var z := .034 * (1 + .35 * f("eye_size_" + side)); var ey := .016 + .014 * f("eye_y_" + side); var tilt := .35 * f("eye_tilt")
		patch(func(u: float, v: float) -> Vector3: var x := lerpf(-z, z, u); var y := lerpf(z, -z, v); return o + face_at(s * gap + x, ey + y - s * -x * tilt, .0055), 4, 4, func(_u: float, _v: float) -> Array: return HW, false, Vector2.ONE)
		if s > 0: for i in range(U.size() - 96, U.size()): U[i].x = 1.0 - U[i].x
		style("hair", r.hair_c); var bw := .5 + .5 * f("brow_w"); if bw > .1: patch(func(u: float, v: float) -> Vector3: var x := lerpf(-.027, .027, u); return o + face_at(s * (gap + .002) + x, ey + z * .62 + .004 + s * x * -.35 * f("brow_a") + .011 * f("brow_l" if s < 0 else "brow_r") - v * .013 * bw - absf(x) * .15, .0085), 4, 1, func(_u: float, _v: float) -> Array: return HW, false, Vector2(1, .3))
	var mc := Paint.colour_at(self, 0, -.085, Color(r.skin)); style(F.get("mouth", "mouth_flat"), mc, Color(r.lip) if r.has("lip") else mc.lerp(Color("#7a2a30"), .55), 0, 2.0); var mw := .037 * (1 + .35 * f("mouth_w")); var my := -.066 + .012 * f("mouth_y")
	patch(func(u: float, v: float) -> Vector3: var x := lerpf(-mw, mw, u); return o + face_at(x, my + lerpf(mw, -mw, v) * .85 + x * .5 * f("mouth_skew"), .0055), 6, 4, func(_u: float, _v: float) -> Array: return HW); _hair(false)
func _hair(under_mask: bool) -> void:
	var p := slot("hair"); var id: String = p.get("id", ""); if id == "": return
	if Hair.D.has(id): Hair.grow(self, id, p, slot("hat").get("id", "") != "" or hooded or Recipe.covered(r), under_mask); return
	if under_mask and not id in ["long", "ponytail"]: return
	var HW := [HEAD, HEAD, 1.0]; var o := head_c; style(p.get("mat", "hair"), p.get("c1", r.hair_c)); var hat: bool = slot("hat").get("id", "") != "" or hooded; var vol: float = {buzz = .004, short = .014, slick = .009, receding = .009, bob = .02, long = .018, curls = .035, afro = .07, mohawk = .003, bun = .012, ponytail = .01, rollers = .012, spikes = .012}[id] * (1 + .7 * p.get("fit", 0.0)); if hat or Recipe.covered(r): vol = minf(vol, .009)
	var low := func(a: float) -> float: # hairline height around the skull
		var d := absf(wrapf(a, -PI, PI)); var fr := .84 if id != "receding" else .97; return lerpf(fr, .55, smoothstep(.55, 1.25, d)) if d < 1.3 else lerpf(.55, .22 if id in ["bob", "long"] else .3, smoothstep(1.3, 2.1, d))
	if not under_mask:
		var R := []
		for q: float in [0.0, .3, .6, .85, 1.0]:
			var P := []; for i in SEG: var a := ang(i); var lo: float = low.call(a); P.append(o + head(lerpf(1.0, lo, q), a, vol * (1 if q < .9 else .35) * (1.3 if id in ["curls", "afro"] and (i % 2) == 0 else 1.0)) + Vector3(0, vol * (1 - q) * .8, 0))
			R.append(ring(P, HW, q))
		loft(R, 3.0, true, 1, .3)
	match id:
		"bob", "long":
			var y1 = -.13 if id == "bob" else -.36 * (1 + .5 * p.get("len", 0.0)); patch(func(u: float, v: float) -> Vector3: var a := lerpf(1.25, TAU - 1.25, 1 - u); var q := head(.5, a, vol * .9 + .012 * v); return o + Vector3(q.x * (1 + .08 * v), lerpf(q.y, y1 * hs, v), q.z + .01 * v), 8, 4, func(_u: float, v: float) -> Array: return [HEAD, CHEST, 1.0 - .55 * maxf(v - .4, 0)], true, Vector2(3, 1))
		"mohawk": if not hat: for i in 7: var v := i / 6.0; var a := lerpf(-.25, PI + .5, v); var c := Vector3(0, .035 + sin(a) * .1, -cos(a) * .11) * hsv; _spike(o + c * .9, c.normalized(), .1 * (1 + p.get("len", 0.0)), .028)
		"spikes": if not hat: for i in 14: var a := i * 2.4; var v := .7 + .28 * (i % 4) / 4.0; var c := head(v, a); _spike(o + c * .95, (c + Vector3(0, .06, 0)).normalized(), .075 * (1 + p.get("len", 0.0)), .024)
		"bun": _ball(o + head(.86, PI, .02), .05 * hs)
		"ponytail": for i in 5: _ball(o + head(.72, PI, .03) + Vector3(0, -.055 * i, .02 * sin(i)), .034 * hs * (1 - i * .1), HEAD if i < 3 else CHEST)
		"rollers": style("pleat_plain", p.get("c2", "#a598b9")); if not hat: for q: Array in [[.97, 0, 0], [.86, .5, 1], [.86, -.5, 1], [.8, 1.4, 1], [.8, -1.4, 1], [.85, 2.4, 1], [.85, -2.4, 1], [.62, 2.7, 1], [.62, -2.7, 1]]: _ball(o + head(q[0], q[1], .018), .03 * hs, HEAD, Vector3(1.35, .8, .8))
func _spike(c: Vector3, d: Vector3, L: float, w: float) -> void:
	var s := d.cross(Vector3.FORWARD if absf(d.z) < .8 else Vector3.UP).normalized() * w; var q := d.cross(s).normalized() * w; var tip := c + d * L; var W := [HEAD, HEAD, 1.0]; var B0 := [c + s, c + q, c - s, c - q]
	for i in 4: tri([tip, B0[(i + 1) % 4], B0[i]], [Vector2(0, 0), Vector2(.2, 1), Vector2(0, 1)], [W, W, W], c, .2)
func _ball(c: Vector3, rad: float, bone := HEAD, sq := Vector3.ONE) -> void:
	var R := []
	for i in 5:
		var t := PI * (i + .15) / 4.3; var P := []; for j in 7: var a := ang(j, 7); P.append(c + Vector3(sin(a) * sin(t), cos(t), -cos(a) * sin(t)) * rad * sq)
		R.append(ring(P, [bone, bone, 1.0], i * .2))
	loft(R, 2.0, true, 3, .5)
## which colours a gear mesh really has: "c1"/"c2" from the recipe, or the biggest fixed one (tinted through "cm"). Drives which pickers the creator shows.
static func tints(id: String) -> Dictionary:
	var o := {c1 = false, c2 = false, fixed = "", mat = false}; var most := 0
	for s: Dictionary in Lib.surfaces("gear/" + id):
		if s.layer == "*": o.mat = true
		if s.color in ["c1", "c2"]: o[s.color] = true
		elif s.v.size() > most: most = s.v.size(); o.fixed = s.color
	return o
func _gear(id: String, p: Dictionary, at: Vector3, rot_deg: Vector3, scl: Vector3, flip: bool, bone: int, sec := -1) -> void:
	var sc: Array = p.get("scl", [1, 1, 1]); var po: Array = p.get("pos", [0, 0, 0]); var ro: Array = p.get("rot", [0, 0, 0]); var bs := Basis.from_euler(Vector3(deg_to_rad(rot_deg.x + ro[0]), deg_to_rad(rot_deg.y + ro[1]), deg_to_rad(rot_deg.z + ro[2]))) * Basis.from_scale(Vector3(sc[0], sc[1], sc[2]) * scl); var mir := Basis.from_scale(Vector3(-1, 1, 1)); if flip: bs = mir * bs
	var of := Vector3(-po[0] if flip else po[0], po[1], po[2]); var bc := Wear.base(id); var c1: String = p.get("c1", bc if bc != "" else "#8a8478"); var c2: String = p.get("c2", "#" + Color(c1).darkened(.35).to_html(false)); var mat: String = p.get("mat", "cloth" if id.begins_with("hat_") else "enamel"); var W := [bone, sec if sec >= 0 else bone, 1.0]; var nb := bs.inverse().transposed(); var fixed: String = tints(id).fixed if p.has("cm") else ""
	for s: Dictionary in Lib.surfaces("gear/" + id):
		var ly: String = mat if s.layer == "*" else s.layer; var col: String = c1 if s.color == "c1" else c2 if s.color == "c2" else (p.cm if s.color == fixed else s.color); style(ly, col, c2 if s.color == "c1" else null, p.get("wear", .2) if s.layer == "*" else .1, p.get("gloss", -1.0) if s.layer == "*" else -1.0); if s.layer == "*": dress(p)
		var v: PackedVector3Array = s.v; var n: PackedVector3Array = s.n; var uv: PackedVector2Array = s.uv; var um := 1.0 if s.fit else 1.0
		for i in range(0, v.size(), 3): for j: int in ([0, 2, 1] if flip else [0, 1, 2]): vert(at + of + bs * v[i + j], (nb * n[i + j]).normalized(), uv[i + j] * um, W[0], W[1], 1.0)
func _headgear() -> void:
	var fit := hsv * 1.0; var on = Recipe.covered(r) or slot("m_shell").get("id", "") in ["shell_frame", "shell_television"]; var hat := slot("hat")
	for sl: String in Recipe.MASK_SLOTS:
		var p := slot(sl); if p.get("id", "") == "" or Recipe.parked(r, sl): continue
		var left := sl.ends_with("_l"); var base := sl.trim_suffix("_l").trim_suffix("_r"); var a: Array = Recipe.SOCKET[base]; var at := Vector3(-a[0] if left else a[0], a[1], a[2]); var rot := Vector3.ZERO
		if on and base in ["m_fore", "m_brow", "m_socket", "m_lens", "m_nose", "m_cheek", "m_mouth", "m_chin"]: at = _shell_front(r.slots.m_shell.id, at)
		elif not on and base != "m_strap": at.z *= .92
		if base in ["m_socket", "m_lens", "m_brow", "m_cheek"]: rot.y = -14 if not left else -14
		if base == "m_horn": rot.z = -8
		_gear(p.id, p, head_c + at * fit, rot, fit, left, JAW if base == "m_jaw" else HEAD)
	if hat.get("id", "") != "": _gear(hat.id, hat, head_c + Vector3(0, (.035 if on else .0) + (.0 if slot("hair").get("id", "") in ["", "buzz"] else .008), 0) * fit, Vector3.ZERO, fit * (1.18 if on else 1.03), false, HEAD)
## shells differ in depth: slide face parts out until they sit on the shell
func _shell_front(shell: String, at: Vector3) -> Vector3:
	var best := INF; for s: Dictionary in Lib.surfaces("gear/" + shell):
		var v: PackedVector3Array = s.v
		for i in range(0, v.size(), 3):
			var h: Variant = Geometry3D.ray_intersects_triangle(Vector3(at.x, at.y, -1), Vector3(0, 0, 1), v[i], v[i + 1], v[i + 2]); if h != null: best = minf(best, h.z)
	return Vector3(at.x, at.y, best - .002) if best < .1 else at
func _mesh() -> Dictionary:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_TEX_UV2] = U2; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_CUSTOM0] = C0; a[Mesh.ARRAY_CUSTOM1] = C1; a[Mesh.ARRAY_CUSTOM2] = C2; a[Mesh.ARRAY_BONES] = BO; a[Mesh.ARRAY_WEIGHTS] = WE
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, FMT); m.custom_aabb = AABB(Vector3(-1.6, -.4, -1.6), Vector3(3.2, 3.4, 3.2))
	return {mesh = m, joints = joint, tris = V.size() / 3, far = _simple(a, m)}
## The same person as seen from across the road: about a quarter of the triangles and a sixth of the points to move about.
static func _simple(a: Array, whole: ArrayMesh) -> ArrayMesh:
	var n: int = a[0].size(); if n < 2400: return whole
	var ix := PackedInt32Array(); ix.resize(n); for i in n: ix[i] = i
	var q := a.duplicate(); q[Mesh.ARRAY_INDEX] = ix; var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, q, [], {}, null, "", FMT); im.generate_lods(60, 25, []); var best := PackedInt32Array()
	for i in im.get_surface_lod_count(0): var L := im.get_surface_lod_indices(0, i); if L.size() >= 1650 and (best.is_empty() or L.size() < best.size()): best = L
	if best.is_empty(): return whole
	var to := {}; var pick := PackedInt32Array(); var out := PackedInt32Array(); for i: int in best:
		if not to.has(i): to[i] = pick.size(); pick.append(i)
		out.append(to[i])
	var o := []; o.resize(Mesh.ARRAY_MAX); o[Mesh.ARRAY_INDEX] = out
	for k in Mesh.ARRAY_MAX:
		if a[k] == null or k == Mesh.ARRAY_INDEX: continue
		var w: int = a[k].size() / n; var x: Variant = a[k].duplicate(); x.resize(pick.size() * w); var from: Variant = a[k]
		for i in pick.size(): for j in w: x[i * w + j] = from[pick[i] * w + j]
		o[k] = x
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, FMT); m.custom_aabb = whole.custom_aabb; return m
