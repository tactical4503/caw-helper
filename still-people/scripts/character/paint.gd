class_name Paint
## Face paint and garment marks: up to ten layers each, every one a shape with its own place, turn, size, stretch, strength and material.
## Nothing here is a finished face. The shapes lie on the real facets of the head, so they bend round a cheek.
const MAX := 10
const SHAPES := {ink_disc = "Disc", ink_ring = "Ring", ink_halfdisc = "Half disc", ink_square = "Square", ink_tri = "Triangle", ink_bar = "Bar", ink_cross = "Cross", ink_star = "Star", ink_dots = "Three dots", ink_arc = "Arc", ink_whole = "Whole field", ink_rays = "Rays", ink_diamond = "Clown diamond", ink_tear = "Tear", ink_smile = "Curled smile", ink_jagged = "Torn grin", ink_claws = "Claw marks", ink_bolt = "Lightning", ink_spiral = "Spiral", ink_swipe = "Brush swipe", ink_palm = "Handprint", ink_rouge = "Rouge", ink_wing = "Butterfly", ink_burst = "Sunburst", ink_lash = "Stage lashes", ink_weep = "Running paint", ink_craze = "Porcelain cracks", ink_arch = "Painted eyebrow", mark_freckles = "Freckles", mark_scar = "Scar", mark_moles = "Moles", mark_furrow = "Forehead lines", mark_crow = "Crow's feet", mark_glyph = "Circle glyph", mark_sigil = "Aerial sigil", mark_wreath = "Wreath", mark_seam = "Panel seam", mark_gear = "Cogwheel", mark_code = "Bar code", mark_keyhole = "Keyhole", mark_web = "Web", mark_rose = "Rose", mark_petal = "Four petals", mark_stars = "Small stars", crescent = "Crescent", badge_eye = "Eye", badge_moth = "Moth", badge_flame = "Flame", badge_sun = "Rising sun", badge_heart = "Broken heart"}
const SKINMARKS := ["mark_freckles", "mark_scar", "mark_moles", "mark_furrow", "mark_crow"]
const PLACES := {chest = "Chest", back = "Back", sleeve_l = "Left sleeve", sleeve_r = "Right sleeve", leg_l = "Left leg", leg_r = "Right leg"}
## whole designs, only as starting points: each is a list of layers you can pull apart
static func designs() -> Dictionary:
	var W := "#efe8cf"; var K := "#15121a"; var R := "#a01c26"; var T := "#2f7f8a"; var Y := "#e8a838"
	var L := func(id: String, c: String, x: float, y: float, s: float, o := {}) -> Dictionary: return {id = id, c1 = c, x = x, y = y, scl = s}.merged(o)
	return {
		"Sad clown" = [L.call("ink_whole", W, 0, -.1, 2.5), L.call("ink_diamond", T, .37, .14, 1.15, {mirror = true}), L.call("ink_smile", R, 0, -.52, 1.25, {rot = 180.0}), L.call("ink_tear", K, .37, -.2, .4)],
		"Torn grin" = [L.call("ink_jagged", R, 0, -.48, 1.7), L.call("ink_disc", K, .36, .14, .75, {mirror = true}), L.call("ink_weep", K, .36, -.12, .7, {mirror = true})],
		"Porcelain" = [L.call("ink_whole", "#e8e0d4", 0, 0, 2.7, {mat = "porcelain"}), L.call("ink_craze", "#4a3a3a", .3, .4, 1.3, {rot = 30.0}), L.call("ink_rouge", "#c86a6a", 0, -.22, 1.5, {op = .75}), L.call("ink_disc", R, 0, -.5, .24)],
		"Two halves" = [L.call("ink_whole", K, .95, 0, 2.6, {sx = .7}), L.call("ink_whole", W, -.95, 0, 2.6, {sx = .7}), L.call("ink_star", Y, .36, .14, .8), L.call("mark_petal", R, -.36, .14, .8)],
		"War stripes" = [L.call("ink_bar", K, 0, .14, 1.9, {stretch = .5}), L.call("ink_claws", R, .4, -.25, .7, {mirror = true})],
		"Moon and sun" = [L.call("crescent", "#c8ccd8", .38, .16, 1.0, {mat = "chrome"}), L.call("ink_burst", Y, -.38, .14, 1.05, {mat = "gold"}), L.call("mark_stars", W, 0, .62, 1.0)],
		"Signal" = [L.call("mark_sigil", "#40f0e0", 0, .52, 1.1, {mat = "pure_light", pow = .7}), L.call("ink_bar", "#40f0e0", .5, -.12, .6, {mat = "pure_light", rot = 60.0, mirror = true})],
		"Machine" = [L.call("ink_whole", "#8a9098", 0, -.62, 2.0, {mat = "steely", sx = 1.2, stretch = .52}), L.call("mark_seam", K, .45, .1, 1.0, {mirror = true}), L.call("mark_code", K, 0, .62, .6)],
		"Weeping" = [L.call("ink_weep", K, .36, -.18, .95, {mirror = true}), L.call("ink_lash", K, .36, .16, 1.0, {mirror = true})],
		"Saint" = [L.call("mark_glyph", Y, 0, .58, .9, {mat = "gold"}), L.call("ink_tear", Y, .36, -.2, .45, {mat = "gold", mirror = true})]}
static func sanitize(d: Variant, marks := false) -> Array:
	var o := []; if not d is Array: return o
	for q: Variant in d:
		if o.size() >= MAX or not q is Dictionary or not SHAPES.has(q.get("id", "")): continue
		var p := {id = q.id}; for c: String in ["c1", "c2"]: if Color.html_is_valid(str(q.get(c, ""))): p[c] = str(q[c])
		for k: Array in [["x", -1, 1], ["y", -1, 1], ["rot", -180, 180], ["scl", .1, 3], ["sx", .2, 3], ["stretch", .2, 3]]: if q.has(k[0]): p[k[0]] = clampf(float(q[k[0]]), k[1], k[2])
		if q.get("mirror", false): p.mirror = true
		if marks: p.on = q.get("on", "chest") if PLACES.has(q.get("on", "chest")) else "chest"
		Recipe._surface(q, p); o.append(p)
	return o
static func _style(b: BodyBuilder, p: Dictionary, dflt: String) -> void:
	var c: String = p.get("c1", dflt); b.style(p.id, c, c, 0.0, p.get("gloss", .05)); var l: float = b._s.l
	if p.has("mat"): b.style(p.mat, c, p.get("c2", c), 0.0, p.get("gloss", -1.0))
	b.dress(p); b._s.l = l; b._s.y[0] = 0 # the shape is the cut-out; the material is everything else
const RV := [1.0, .91, .78, .64, .54, .42, .28, .13, 0.0]
## where on the head: arc metres round from the nose, metres up. Exactly on the facets the head is built from.
static func on_head(b: BodyBuilder, px: float, py: float, inf: float) -> Vector3:
	var ys := RV.map(func(v: float) -> float: return b.head(v, 0).y / b.hsv.y); var j := 0; while j < 7 and py < ys[j + 1]: j += 1
	var f := clampf((py - ys[j]) / (ys[j + 1] - ys[j]), 0, 1); var st = TAU / BodyBuilder.SEG; var a := clampf(px / .098, -PI, PI); var i := floorf(a / st); var g = a / st - i
	var P = b.head(RV[j], i * st).lerp(b.head(RV[j], (i + 1) * st), g).lerp(b.head(RV[j + 1], i * st).lerp(b.head(RV[j + 1], (i + 1) * st), g), f); var n := Vector3(sin(a), clampf((py - .06) * 7, -.6, 1.4), -cos(a)).normalized(); return P + n * inf
static func face(b: BodyBuilder) -> void:
	var i := 0
	for p: Dictionary in b.r.get("paint", []):
		_style(b, p, "#" + Color(b.r.skin).darkened(.5).to_html(false) if p.id in SKINMARKS else "#8a1f2b")
		for m: float in ([1.0, -1.0] if p.get("mirror", false) else [1.0]): _stamp(b, p, m, .044, func(x: float, y: float) -> Vector3: return b.head_c + on_head(b, p.get("x", 0.0) * .15 * m + x, p.get("y", 0.0) * .13 + y, .0014 + i * .0004), func(_x: float, _y: float) -> Array: return [BodyBuilder.HEAD, BodyBuilder.HEAD, 1.0])
		i += 1
static func _stamp(b: BodyBuilder, p: Dictionary, m: float, base: float, at: Callable, bw: Callable) -> void:
	var s: float = base * p.get("scl", 1.0); var hx: float = s * p.get("sx", 1.0); var hy: float = s * p.get("stretch", 1.0); var ro := deg_to_rad(p.get("rot", 0.0)); var cov := Lib.cover(p.id); var n := 8; var G := []; var W := []
	for j in n + 1: for i in n + 1:
		var q := Vector2(lerpf(hx, -hx, i / float(n)), lerpf(hy, -hy, j / float(n))).rotated(ro); q.x *= m; G.append(at.call(q.x, q.y)); W.append(bw.call(q.x, q.y))
	for j in n: for i in n:
		if cov[j * n + i] == 0: continue
		var I := [j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i]; var T := [Vector2(i, j) / n, Vector2(i + 1, j) / n, Vector2(i + 1, j + 1) / n, Vector2(i, j + 1) / n]; for q in 4: T[q] = T[q].clampf(.004, .996)
		var c: Vector3 = (G[I[0]] + G[I[2]]) * .5; var axis: Vector3 = p.get("_axis", Vector3(b.head_c.x, c.y, b.head_c.z)); axis.y = c.y; var nn: Vector3 = (G[I[2]] - G[I[0]]).cross(G[I[1]] - G[I[0]]); var fl := nn.dot(c - axis) < 0
		for t: Array in ([[0, 2, 1], [0, 3, 2]] if fl else [[0, 1, 2], [0, 2, 3]]): b.tri(t.map(func(x: int) -> Vector3: return G[I[x]]), t.map(func(x: int) -> Vector2: return T[x]), t.map(func(x: int) -> Array: return W[I[x]]), axis, .6)
## the colour a spot on the face has been painted, or none: lids and lips take it too
static func colour_at(b: BodyBuilder, px: float, py: float, under: Color) -> Color:
	for p: Dictionary in b.r.get("paint", []):
		for m: float in ([1.0, -1.0] if p.get("mirror", false) else [1.0]):
			var s: float = .044 * p.get("scl", 1.0); var q := Vector2((px - p.get("x", 0.0) * .15 * m) * m, py - p.get("y", 0.0) * .13).rotated(-deg_to_rad(p.get("rot", 0.0))); var u: float = .5 - q.x / (2 * s * p.get("sx", 1.0)); var v: float = .5 - q.y / (2 * s * p.get("stretch", 1.0))
			if u > 0 and u < 1 and v > 0 and v < 1 and Lib.solid(p.id, u, v): under = under.lerp(Color(p.get("c1", "#8a1f2b")), p.get("op", 1.0))
	return under
## marks on clothes: a signature that can go on anything you wear
static func garment(b: BodyBuilder) -> void:
	var i := 0
	for p: Dictionary in b.r.get("marks", []):
		_style(b, p, "#efe8cf"); var on: String = p.get("on", "chest"); var x0: float = p.get("x", 0.0); var y0: float = p.get("y", 0.0); var lift := .009 + i * .0012; i += 1
		for m: float in ([1.0, -1.0] if p.get("mirror", false) else [1.0]):
			if on in ["chest", "back"]:
				var e := maxf(b.e_top, b.e_out) + lift; var a0 := 0.0 if on == "chest" else PI; var sg := 1.0 if on == "chest" else -1.0; var tt := func(y: float) -> float: return clampf(.62 + y0 * .4 + y / b.torso_h, .04, .97)
				_stamp(b, p.merged({_axis = Vector3.ZERO}), m, .09, func(x: float, y: float) -> Vector3: return b.torso(tt.call(y), a0 + sg * (x0 * 1.3 * m + x / .16), e), func(_x: float, y: float) -> Array: return b.tw(tt.call(y)))
			else:
				var arm := on.begins_with("sleeve"); var s := -1 if on.ends_with("_l") else 1; var J = b.joint[(BodyBuilder.ARM_L if arm else BodyBuilder.THIGH_L) + (0 if s < 0 else 3)]; var len_ = b.up_len + b.fore_len if arm else b.leg
				var uu := func(y: float) -> float: return clampf(.7 - y0 * .6 - y / len_ * 2, .1, 1.9)
				_stamp(b, p.merged({_axis = J}), m, .07, func(x: float, y: float) -> Vector3: var u: float = uu.call(y); var rr = (b.arm_r(u) + b.e_arm if arm else b.leg_r(u) + b.e_leg) + .006 + lift; var a = s * PI / 2 + x0 * 1.5 * m + x / rr; return Vector3(J.x + sin(a) * rr, b.arm_y(u) if arm else b.leg_y(u), J.z - cos(a) * rr), func(_x: float, y: float) -> Array: return b.arm_w(s, uu.call(y)) if arm else b.leg_w(s, uu.call(y)))
