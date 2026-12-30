class_name Person
extends Figure
## The approved Weller House cast, modelled from the reference sheets. o = colours and parts; same skeleton as everyone in the game.
const LIST := {
	hollis = {skin = "#c87a4c", hair = "#241610", curl = true, stache = "#1a100c", shirt = "#2a6a9e", cuff = "#30405a", pants = "#44606e", shoe = "#4a2014", belt = true, buttons = true},
	hal = {skin = "#e0a880", hair = "#5a4034", temples = "#d8d4c8", jacket = "#b8642c", shirt = "#efe8d8", tie = "#dca850", pants = "#241c24", shoe = "#1c1014", glasses = true, cuff = "#efe8d8"},
	mavis = {skin = "#cf8050", hair = "#b0a898", curl = true, shirt = "#dc9424", skirt = "#dc9424", cuff = "#2c3a5c", pants = "#2f5074", shoe = "#4a2014", belt = true, buttons = true},
	dale = {skin = "#c87a4c", hair = "#3a2418", curl = true, stache = "#2a1810", hat = "#d8b878", shirt = "#d8c89c", cuff = "#2c3a5c", pants = "#2f5074", shoe = "#4a2014", belt = true, buttons = true},
	doris = {skin = "#a85c34", hair = "#22150f", curl = true, bun = true, shirt = "#33744a", skirt = "#33744a", badge = "#d0c8c0", cuff = "#2c3a5c", pants = "#2f5074", shoe = "#4a2014", belt = true, buttons = true},
	elbert = {skin = "#dca070", hair = "#a88c58", curl = true, stache = "#a08450", shirt = "#2a3e1e", cuff = "#2c3a5c", pants = "#2f5074", shoe = "#4a2014", belt = true, buttons = true},
	capman = {skin = "#c98f68", hair = "#2a2024", cap = "#3a4a3a", shirt = "#5a6450", pants = "#3a3a34", shoe = "#2a2018", belt = true},
	jules = {skin = "#a45a20", hair = "#7a4024", curl = true, stache = "#5a3018", visor = "#e02a14", glove = "#efe8e0", shirt = "#c42c10", pants = "#2f5074", shoe = "#4a2014", belt = true, buttons = true}}
var o := {}
func _init(who: String) -> void: o = LIST[who]; var q := Recipe.blank(); q.skin = o.skin; q.body = {height = .12, fat = -.1, shoulders = .45, muscle = .2, head = .12, hand = .35, neck = .3, chest_w = .3}; super._init(q)
func skin() -> void: paint(o.skin if not o.has("glove") or not _hands else o.glove)
var _hands := false
func build() -> Dictionary:
	var top: String = o.get("jacket", o.shirt); var HB := [HIPS, HIPS, 1.0]; var W := [HEAD, HEAD, 1.0]
	paint(top); var R := []; for q: Array in [[1.0, .012], [.95, .022], [.88, .02], [.76, .018], [.6, .02], [.44, .026], [.3, .03], [.12, .034], [-.03, .04]]: R.append(torso_ring(q[0], q[1], q[0]))
	loft(R, 2.0, true, 3)
	paint(o.skin); var nj := joint[NECK]; var nr := .062; loft([limb_ring(nj, joint[HEAD].y + .04, Vector2(nr, nr), -.008, [HEAD, NECK, .7], 0), limb_ring(nj, nj.y - .03, Vector2(nr * 1.05, nr * 1.1), 0, [CHEST, NECK, .9], .2)], 1.5)
	for s: int in [-1, 1]:
		paint(top); sleeve(s, 0.0, 1.0, .024, .02, 2); sleeve(s, 1.0, 1.9, .02, .02, 2, false); lump(joint[ARM_L if s < 0 else ARM_R] + Vector3(-s * .012, .02, 0), Vector3(.075, .075, .085), Basis.IDENTITY, [ARM_L if s < 0 else ARM_R, CHEST, .6], 6, 4)
		if o.has("cuff"): paint(o.cuff); sleeve(s, 1.86, 1.98, .012, .02, 1, false)
		_hands = true; paint(o.get("glove", o.skin)); _hand(s); _hands = false
		paint(o.pants); pant(s, 0.0, 1.0, .026, .016, 2); pant(s, 1.0, 1.95, .02, .042, 2)
		var J := joint[FOOT_L if s < 0 else FOOT_R]; var F0 := [FOOT_L if s < 0 else FOOT_R, FOOT_L if s < 0 else FOOT_R, 1.0]; paint(o.shoe); box(Vector3(J.x, .062, -.045), Vector3(.115, .085, .27), F0); paint("#180c10"); box(Vector3(J.x, .012, -.045), Vector3(.12, .024, .28), F0)
	if o.has("skirt"): paint(o.skirt); loft(_dress(HB), 2.0)
	if o.get("belt", false): paint("#1c2830"); loft([torso_ring(.20, .046, 0), torso_ring(.12, .048, .2)], 2.0); paint("#c8984c", .4); box(torso(.16, 0, .056), Vector3(.06, .036, .012), HB)
	if o.get("buttons", false): paint("#e8e0d0"); for i in 5: box(torso(.86 - .13 * i, 0, .024), Vector3(.009, .009, .006), [CHEST, SPINE, .8 - .15 * i])
	if o.has("jacket"): _suit()
	else: paint("#" + Color(o.shirt).lightened(.08).to_html(false)); for s: int in [-1, 1]: var a := torso(.985, s * .35, .025); var bb2 := torso(.95, s * 1.0, .05); var c := torso(.84, s * .5, .038); face4([a, bb2, c, c], Vector3(s * .3, .4, -1).normalized(), [CHEST, CHEST, 1.0]); face4([a, bb2, c, c], -Vector3(s * .3, .4, -1).normalized(), [CHEST, CHEST, 1.0])
	if o.has("badge"): paint(o.badge); lump(torso(.74, -.6, .024), Vector3(.022, .022, .01), Basis.IDENTITY, [CHEST, CHEST, 1.0], 6, 3)
	_face(W); return _mesh()
func _dress(HB: Array) -> Array: return [[ty(.3), .17, .15], [ty(.1), .23, .19], [joint[SHIN_L].y + .05, .30, .26], [joint[SHIN_L].y - .16, .33, .29]].map(func(q: Array) -> Ring: return limb_ring(Vector3.ZERO, q[0], Vector2(q[1], q[2]), 0, HB, q[0], 12))
func _suit() -> void:
	var C := [CHEST, CHEST, 1.0]
	var f := func(x: float, t: float, e: float) -> Vector3: var p := torso(t, clampf(x / (torso_w(t) + .02), -1, 1) * 1.1, .040 + e); return Vector3(x, p.y, p.z)
	var n := Vector3(0, .1, -1).normalized(); paint(o.shirt); face4([f.call(-.075, .99, .004), f.call(.075, .99, .004), f.call(.004, .5, .006), f.call(-.004, .5, .006)], n, C)
	paint("#" + Color(o.jacket).lightened(.07).to_html(false)); for s: int in [-1, 1]: face4([f.call(s * .06, .995, .012), f.call(s * .125, .84, .012), f.call(s * .085, .80, .013), f.call(s * .005, .48, .014)], n, C); face4([f.call(s * .06, .995, .012), f.call(s * .11, .95, .012), f.call(s * .125, .84, .012), f.call(s * .05, .8, .012)], n, C)
	paint(o.tie); face4([f.call(-.02, .985, .012), f.call(.02, .985, .012), f.call(.032, .56, .016), f.call(-.032, .56, .016)], n, C); face4([f.call(-.032, .56, .016), f.call(.032, .56, .016), f.call(0, .5, .016), f.call(0, .5, .016)], n, C)
	paint("#a8481c"); for i in 5: face4([f.call(-.024, .93 - i * .08, .018), f.call(.024, .95 - i * .08, .018), f.call(.026, .935 - i * .08, .018), f.call(-.026, .915 - i * .08, .018)], n, C)
	paint("#efe8d8"); box(torso(.74, -.62, .046), Vector3(.05, .013, .006), C)
var glasses_mesh: ArrayMesh; var mouth_mesh: ArrayMesh; var lid_mesh: ArrayMesh # apart from the head, so he can talk and blink
func _face(W: Array) -> void:
	var hc := head_c; var h: Color = Color(o.hair); paint(o.skin); var R := []
	for v: float in [1.0, .9, .76, .62, .42, .24, .1, 0.0]: R.append(ring(range(10).map(func(i: int) -> Vector3: return hc + head(v, ang(i + .5, 10), .004)), W, 1 - v))
	loft(R, 2.0, true, 3)
	var fz := func(x: float, y: float, e: float) -> Vector3: return hc + face_at(x, y, .004 + e)
	paint(o.skin); var n0: Vector3 = fz.call(0, .034, .002); var n1: Vector3 = fz.call(0, -.034, .036); var nl := n1 + Vector3(-.021, -.002, .034); var nr := n1 + Vector3(.021, -.002, .034); var tl := n0 + Vector3(-.009, 0, .004); var tr := n0 + Vector3(.009, 0, .004) # nose wedge
	face4([tl, n0, n1, nl], Vector3(-1, .1, -.5).normalized(), W); face4([tr, n0, n1, nr], Vector3(1, .1, -.5).normalized(), W); face4([nl, n1, nr, nr], Vector3.DOWN, W)
	for s: int in [-1, 1]:
		var e: Vector3 = fz.call(s * .040, .020, .007); var tilt := Basis(Vector3.BACK, deg_to_rad(-s * 5)); var yw := Basis(Vector3.UP, deg_to_rad(-s * 12)); paint("#efe6d4", .3); disc(e, .0215, .0125, W, yw * tilt, 6); paint("#0c0808"); disc(e + yw * Vector3(-s * .002, 0, -.004), .0085, .0098, W, yw, 7); paint("#ffffff"); disc(e + yw * Vector3(.002, .004, -.006), .0022, .0022, W, yw, 4)
		paint("#" + (h if not o.has("temples") else Color("#4a342a")).darkened(.2).to_html(false)); box(fz.call(s * .042, .047, .004) + Vector3(0, .001, 0), Vector3(.05, .0095, .012), W, yw * Basis(Vector3.BACK, deg_to_rad(-s * 9)))
		paint(o.skin); lump(hc + Vector3(s * .094 * hsv.x, -.002, .012), Vector3(.016, .032, .02), Basis.IDENTITY, W, 6, 4); paint("#" + Color(o.skin).darkened(.45).to_html(false)); lump(hc + Vector3(s * .107 * hsv.x, -.002, .008), Vector3(.005, .02, .011), Basis.IDENTITY, W, 5, 3)
		paint("#" + h.to_html(false)); box(hc + Vector3(s * .092 * hsv.x, .03, -.032), Vector3(.012, .062, .03), W)
		if o.has("temples"): paint(o.temples); box(hc + Vector3(s * .094 * hsv.x, .068, -.028), Vector3(.02, .034, .056), W)
	if o.has("stache"): paint(o.stache); box(fz.call(0, -.050, .008), Vector3(.05, .008, .012), W)
	paint("#" + Color(o.skin).lerp(Color("#7a1810"), .6).to_html(false)); lump(fz.call(0, -.068, .001), Vector3(.029, .0058, .008), Basis.IDENTITY, [JAW, HEAD, .5], 6, 3)
	paint(o.hair)
	if o.get("curl", false):
		for q: Array in [[0, .135, -.07, .062], [-.05, .13, -.065, .052], [.05, .13, -.065, .052], [-.085, .105, -.045, .044], [.085, .105, -.045, .044], [0, .14, 0, .07], [-.06, .13, .01, .06], [.06, .13, .01, .06], [-.088, .09, .015, .045], [.088, .09, .015, .045], [0, .12, .07, .068], [-.055, .11, .065, .055], [.055, .11, .065, .055], [0, .06, .098, .06], [-.055, .055, .08, .052], [.055, .055, .08, .052]]: lump(hc + Vector3(q[0], q[1], q[2]) * hsv, Vector3(q[3], q[3] * .82, q[3]) * hs, Basis(Vector3.UP, q[0] * 9.0), W, 7, 4)
	else:
		lump(hc + Vector3(-.03, .118, -.028) * hsv, Vector3(.098, .046, .1) * hs, Basis(Vector3.BACK, .16), W, 8, 4); lump(hc + Vector3(.066, .108, -.035) * hsv, Vector3(.052, .044, .085) * hs, Basis(Vector3.BACK, -.35), W, 7, 4); lump(hc + Vector3(0, .085, .05) * hsv, Vector3(.105, .075, .078) * hs, Basis.IDENTITY, W, 9, 5); lump(hc + Vector3(0, .02, .078) * hsv, Vector3(.088, .06, .05) * hs, Basis.IDENTITY, W, 8, 4)
	if o.get("bun", false): lump(hc + Vector3(0, .15, .09), Vector3.ONE * .06, Basis.IDENTITY, W, 7, 4)
	if o.has("hat"): paint(o.hat); loft([ring(_cir(hc, .2, .17, 12), W, 0), ring(_cir(hc, .215, .172, 12), W, .1)], 1, true, 0); lump(hc + Vector3(0, .15, .01), Vector3(.115, .075, .125), Basis.IDENTITY, W, 10, 5); lump(hc + Vector3(0, .115, .01), Vector3(.205, .012, .215), Basis.IDENTITY, W, 12, 3)
	if o.has("cap"): paint(o.cap); lump(hc + Vector3(0, .115, .012), Vector3(.108, .066, .125), Basis.IDENTITY, W, 10, 5); lump(hc + Vector3(0, .085, -.165), Vector3(.072, .008, .085), Basis.IDENTITY, W, 8, 3)
	if o.has("visor"): paint(o.visor); lump(hc + Vector3(0, .095, -.13), Vector3(.09, .008, .085), Basis.IDENTITY, W, 8, 3)
	var m := Figure.new(Recipe.blank()); m.paint("#2a0808"); m.lump(Vector3.ZERO, Vector3(.024, .010, .005), Basis.IDENTITY, [0, 0, 1.0], 8, 5); m.paint("#e8dcc8"); m.box(Vector3(0, .0065, -.0035), Vector3(.030, .005, .003), [0, 0, 1.0]); m.paint("#" + Color(o.skin).lerp(Color("#7a1810"), .5).to_html(false)); m.lump(Vector3(0, -.0105, -.001), Vector3(.026, .0045, .007), Basis.IDENTITY, [0, 0, 1.0], 6, 3); mouth_mesh = m._mesh().mesh
	var l := Figure.new(Recipe.blank()); l.paint("#" + Color(o.skin).darkened(.08).to_html(false)); for s2: int in [-1, 1]: l.lump(face_at(s2 * .040, .020, .010), Vector3(.0235, .0145, .006), Basis(Vector3.UP, deg_to_rad(-s2 * 12)), [0, 0, 1.0], 7, 4)
	lid_mesh = l._mesh().mesh
	if o.get("glasses", false): # their own mesh so he can move them
		var g := Figure.new(Recipe.blank()); g.paint("#0c090a"); var Z := [0, 0, 1.0]; var c: Vector3 = fz.call(0, .02, 0) - hc
		for s: int in [-1, 1]:
			var x := s * .042; var z := c.z - .02
			for b2: Array in [[Vector3(x, .046, z), Vector3(.07, .006, .007)], [Vector3(x, -.004, z), Vector3(.07, .006, .007)], [Vector3(x - .034, .021, z), Vector3(.006, .055, .007)], [Vector3(x + .034, .021, z), Vector3(.006, .055, .007)], [Vector3(s * .086, .032, z + .005), Vector3(.02, .005, .005)], [Vector3(s * .096, .032, z / 2 + .02), Vector3(.005, .005, -z)]]: g.box(b2[0], b2[1], Z)
		g.box(Vector3(0, .032, c.z - .022), Vector3(.016, .006, .007), Z); glasses_mesh = g._mesh().mesh
func _cir(c: Vector3, r2: float, y: float, n: int) -> Array: return range(n).map(func(i: int) -> Vector3: return c + Vector3(sin(ang(i, n)) * r2, y, -cos(ang(i, n)) * r2))
