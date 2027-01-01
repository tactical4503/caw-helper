class_name Castmate
extends Person
## More of the cast from the reference sheets: Jo, Ruth, and two people who are only ever passing by.
const MORE := {
	jo = {skin = "#cf9268", hair = "#4c2a1a", shirt = "#b4471f", pants = "#36446f", shoe = "#5c3018", belt = "#241a16", buckle = "#d8c8a4", flare = .075, neck = true, hoops = true, puff = true, big = true, body = {height = .0, fat = -.25, shoulders = -.15, muscle = -.25, bust = .35, hips = .35, head = .10, hand = .12, neck = -.1, neck_len = .1, chest_w = -.15, waist = -.3}},
	ruth = {skin = "#cf9468", hair = "#43261a", shirt = "#d8cbb0", stripes = ["#b4532c", "#d8cbb0", "#4a5274", "#d8cbb0"], pants = "#9c431c", bib = "#9c431c", turn = "#b8683a", shoe = "#4a2818", flare = .05, clip = true, freckles = true, big = true, body = {height = -.5, fat = -.2, shoulders = -.45, muscle = -.5, head = .85, hand = .25, neck = -.4, neck_len = -.2, chest_w = -.3}},
	lady = {skin = "#dca27a", hair = "#8a6a48", shirt = "#7a4a68", pants = "#4a3448", skirt = "#7a4a68", shoe = "#3a2018", belt = "#2a1c24", buckle = "#b89858", flare = .03, big = true, body = {height = .0, shoulders = -.1, hips = .3, bust = .3, head = .1, hand = .1}},
	grocer = {skin = "#a8683f", hair = "#1c1210", shirt = "#8fa0a8", pants = "#3c3a44", apron = "#d8d0bc", shoe = "#2a1a14", belt = "#1c1814", buckle = "#a89868", flare = .03, body = {height = .1, shoulders = .4, fat = .2, belly = .5, head = .1, hand = .35}}}
func _init(who: String) -> void: super._init("dale"); o = MORE[who]; r.skin = o.skin; r.body = o.body; B = r.body; F = r.face; _measure()
func build() -> Dictionary:
	var HB := [HIPS, HIPS, 1.0]; var W := [HEAD, HEAD, 1.0]; var C := [CHEST, CHEST, 1.0]; var S: Array = o.get("stripes", [])
	var T := [[1.0, .012], [.95, .022], [.88, .02], [.80, .018], [.72, .018], [.64, .018], [.55, .018], [.46, .020], [.37, .024], [.28, .026], [.12, .030], [-.03, .034]]
	if S.is_empty(): paint(o.shirt); loft(T.map(func(q: Array) -> Ring: return torso_ring(q[0], q[1], q[0])), 2.0, true, 3)
	else:
		for i in T.size() - 1: paint(S[i % S.size()]); loft([torso_ring(T[i][0], T[i][1], 0), torso_ring(T[i + 1][0], T[i + 1][1], .1)], 2.0)
	paint(o.skin); var nj := joint[NECK]; loft([limb_ring(nj, joint[HEAD].y + .04, Vector2(.054, .054), -.008, [HEAD, NECK, .7], 0), limb_ring(nj, nj.y - .03, Vector2(.058, .062), 0, [CHEST, NECK, .9], .2)], 1.5)
	if o.get("neck", false): paint("#a03e1a"); loft([limb_ring(nj, nj.y + .050, Vector2(.066, .070), -.004, [NECK, CHEST, .6], 0), limb_ring(nj, nj.y - .005, Vector2(.072, .078), -.002, [CHEST, NECK, .8], .1), limb_ring(nj, nj.y - .05, Vector2(.085, .090), 0, C, .2)], 1.5)
	else: paint("#" + Color(o.shirt).darkened(.12).to_html(false)); loft([torso_ring(1.01, .016, 0), torso_ring(.97, .034, .1), torso_ring(.94, .026, .2)], 1.0)
	for s: int in [-1, 1]:
		var AR := ARM_L if s < 0 else ARM_R; var pf: float = .032 if o.get("puff", false) else .022
		if S.is_empty(): paint(o.shirt); sleeve(s, 0.0, 1.0, pf, .020, 3); sleeve(s, 1.0, 1.93, .020, .016, 2, false)
		else:
			for i in 9: paint(S[(i + 2) % S.size()]); sleeve(s, lerpf(0.0, 1.93, i / 9.0), lerpf(0.0, 1.93, (i + 1) / 9.0), .024, .024, 1, i == 0)
		paint(o.shirt if S.is_empty() else S[1]); var big: float = 1.22 if o.get("puff", false) else .92; lump(joint[AR] + Vector3(-s * .010, .018, 0), Vector3(.072, .075, .080) * big, Basis.IDENTITY, [AR, CHEST, .6], 7, 4)
		_hands = true; paint(o.skin); _hand(s); _hands = false
		paint(o.pants); pant(s, 0.0, 1.0, .026, .014, 2); pant(s, 1.0, 1.93, .018, o.flare, 3); if o.has("turn"): paint(o.turn); pant(s, 1.72, 1.93, o.flare + .010, o.flare + .016, 1)
		var J := joint[FOOT_L if s < 0 else FOOT_R]; var F0 := [FOOT_L if s < 0 else FOOT_R, FOOT_L if s < 0 else FOOT_R, 1.0]; paint(o.shoe); box(Vector3(J.x, .058, -.040), Vector3(.095, .078, .235), F0); paint("#180c10"); box(Vector3(J.x, .010, -.040), Vector3(.10, .022, .245), F0)
	if o.has("skirt"): paint(o.skirt); loft(_dress(HB), 2.0)
	if o.has("belt"): paint(o.belt); loft([torso_ring(.21, .040, 0), torso_ring(.13, .042, .2)], 2.0); paint(o.buckle, .4); box(torso(.17, 0, .050), Vector3(.052, .044, .012), HB); paint(o.belt); box(torso(.17, 0, .055), Vector3(.030, .024, .012), HB)
	if o.has("apron"): paint(o.apron); for i in 4: face4([torso(.80 - i * .24, -.55, .05), torso(.80 - i * .24, .55, .05), torso(.56 - i * .24, .55, .055), torso(.56 - i * .24, -.55, .055)], Vector3(0, 0, -1), C if i < 2 else HB)
	if o.has("bib"): # corduroy overalls: bib, straps over the shoulder, brass buttons, pockets
		paint(o.bib); loft([torso_ring(.42, .034, 0), torso_ring(.28, .036, .1), torso_ring(.10, .040, .2)], 2.0); var sp := [SPINE, CHEST, .5]
		for i in 2: face4([torso(.74 - i * .18, -.52, .030), torso(.74 - i * .18, .52, .030), torso(.56 - i * .18, .60, .034), torso(.56 - i * .18, -.60, .034)], Vector3(0, 0, -1), C if i == 0 else sp)
		for s: int in [-1, 1]:
			paint("#83360f"); for q: Array in [[.74, .99, .42, .42, 1.0], [.99, .60, PI - .42, PI - .30, -1.0]]: for i in 3: var t0 := lerpf(q[0], q[1], i / 3.0); var t1 := lerpf(q[0], q[1], (i + 1) / 3.0); face4([torso(t0, s * (q[2] - .09), .036), torso(t0, s * (q[2] + .09), .036), torso(t1, s * (q[3] + .09), .036), torso(t1, s * (q[3] - .09), .036)], Vector3(0, .1, -q[4]), C)
			box(torso(1.005, s * .55, .012) + Vector3(0, .008, .02), Vector3(.042, .012, .13), C); paint("#d8a848", .4); lump(torso(.72, s * .42, .042), Vector3(.014, .014, .007), Basis.IDENTITY, C, 7, 3)
			paint("#83360f"); var pq := joint[THIGH_L if s < 0 else THIGH_R] + Vector3(s * .012, -.07, -.115); box(pq, Vector3(.085, .10, .012), [THIGH_L if s < 0 else THIGH_R, HIPS, .8])
		paint("#b85a2c"); box(torso(.60, 0, .040), Vector3(.11, .006, .006), C)
	_face(W); _more(W); return _mesh()
func _more(W: Array) -> void:
	var hc := head_c; paint(o.hair); var fz := func(x: float, y: float, e: float) -> Vector3: return hc + face_at(x, y, .004 + e)
	if o.get("big", false):
		var k := .88 if o.has("bib") else 1.0
		for s: int in [-1, 1]: for q: Array in [[.085, .105, -.052, .050], [.118, .055, -.020, .055], [.130, -.010, .000, .056], [.126, -.075, .008, .054], [.100, -.128, .020, .046], [.055, .140, -.035, .055], [.112, .06, .055, .066], [.122, -.03, .065, .066], [.098, -.11, .070, .060], [.050, .10, .100, .075], [.055, -.01, .118, .078], [.045, -.11, .105, .066]]: lump(hc + Vector3(s * q[0], q[1], q[2]) * hsv, Vector3.ONE * q[3] * hs * k, Basis(Vector3.UP, q[0] * 19.0 + s), W, 6, 4)
		lump(hc + Vector3(0, .152, .01) * hsv, Vector3(.075, .050, .08) * hs, Basis.IDENTITY, W, 7, 4); lump(hc + Vector3(-.045, .112, -.088) * hsv, Vector3(.046, .034, .030) * hs, Basis(Vector3.BACK, .5), W, 6, 4); lump(hc + Vector3(.010, .124, -.092) * hsv, Vector3(.040, .030, .030) * hs, Basis(Vector3.BACK, -.2), W, 6, 4)
	if o.get("hoops", false): paint("#d8a040", .5); for s: int in [-1, 1]: var c := hc + Vector3(s * .102, -.062, -.046) * hsv; var P := []; for i in 9: P.append(c + Vector3(0, cos(ang(i, 8)), sin(ang(i, 8))) * .021); tube(P, .0042, W, 4)
	if o.get("clip", false): paint("#e8dcc0"); box(hc + Vector3(-.066, .104, -.112) * hsv, Vector3(.024, .042, .012), W, Basis(Vector3.BACK, .6))
	if o.get("freckles", false): paint("#a8663c"); for q: Array in [[-.050, -.010], [-.036, -.018], [-.060, -.022], [.050, -.012], [.037, -.019], [.061, -.021]]: lump(fz.call(q[0], q[1], .001), Vector3(.0032, .0032, .002), Basis.IDENTITY, W, 5, 3)
static func bridge() -> Node3D: # balsa, on two grey blocks. It holds forty pounds
	var n := Node3D.new(); var stick := func(a: Vector3, b: Vector3, r: float, c: String) -> void:
		var m := MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(r, r, a.distance_to(b)); m.mesh = q; m.material_override = Newsroom.mat(c); n.add_child(m); m.position = (a + b) / 2; var d := (b - a).normalized(); m.basis = Basis.looking_at(d, Vector3.UP if absf(d.y) < .95 else Vector3.RIGHT)
	for z: float in [-.045, .045]:
		stick.call(Vector3(-.22, 0, z), Vector3(.22, 0, z), .014, "#e0cf9c"); stick.call(Vector3(-.15, .12, z), Vector3(.15, .12, z), .013, "#e0cf9c"); var P := [Vector3(-.21, 0, z), Vector3(-.14, .12, z), Vector3(-.07, 0, z), Vector3(0, .12, z), Vector3(.07, 0, z), Vector3(.14, .12, z), Vector3(.21, 0, z)]
		for i in 6: stick.call(P[i], P[i + 1], .010, "#d2bd84")
	for i in 7: stick.call(Vector3(-.21 + i * .07, 0, -.045), Vector3(-.21 + i * .07, 0, .045), .010, "#d2bd84")
	for i in 3: stick.call(Vector3(-.14 + i * .14, .12, -.045), Vector3(-.14 + i * .14, .12, .045), .010, "#d2bd84")
	for s: float in [-1, 1]: var m := MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(.08, .085, .10); m.mesh = q; m.material_override = Newsroom.mat("#8a837c"); m.position = Vector3(s * .19, -.05, 0); n.add_child(m)
	return n
