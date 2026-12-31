extends Take
## The Weller Report, both ends of Episode One, second version. 0 to 15, and 80 to 90 with the tape cut into it. Same desk, same evening.
var N: Newsroom; var hal: Actor3; var hb: Person; var glasses := MeshInstance3D.new(); var mouth := MeshInstance3D.new(); var lids := MeshInstance3D.new(); var third := Control.new(); var slip := Node3D.new(); var LIPS: Dictionary; var end := false; var T0 := 0.0
const CUT := 2.99; const HX := .26; const LX := .20
func _init() -> void: frames = 360
func build(w: Node) -> void:
	mat.shader = preload("res://series/shaders/cine_tube.gdshader"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#8a90a0"); env.ambient_light_energy = .38; N = Newsroom.new(); w.add_child(N); N.logo.position = Vector3(LX, 2.02, 1.03); N.title.position = Vector3(LX, 1.60, 1.03); N.title.scale = Vector3.ONE * .92
	hb = Person.new("hal"); hal = Actor3.new(hb); w.add_child(hal); for q: Array in [[glasses, hb.glasses_mesh], [mouth, hb.mouth_mesh], [lids, hb.lid_mesh]]: var m: MeshInstance3D = q[0]; m.mesh = q[1]; m.material_override = hal.mat; hal.add_child(m)
	Cine.ambient(Vector3(.17, .16, .17), Vector3(.05, .05, .06)); Cine.spot(w, Vector3(1.3, 2.5, -2.6), Vector3(.2, 1.1, 0), "#fff0dc", 1.9, 7, 40); Cine.spot(w, Vector3(-1.7, 2.1, -2.2), Vector3(.1, 1.0, .3), "#ffe2c0", .55, 7, 42); Cine.spot(w, Vector3(.1, 2.9, -.4), Vector3(.2, 1.5, 1.05), "#e8f4ff", .55, 5, 52); LIPS = JSON.parse_string(FileAccess.get_file_as_string("res://series/episodes/ep1_v2/desk_lips.json"))
	w.add_child(slip); slip.position = Vector3(.25, .669, -.60) # the call slip the street is written on
	for q: Array in [[Vector3.ZERO, Vector3(.21, .004, .125), "#f0d67c"], [Vector3(0, .003, -.050), Vector3(.21, .002, .014), "#b84c2c"]]: var n := N.box(q[0], q[1], q[2]); N.remove_child(n); slip.add_child(n)
	for i in 4: var n := N.box(Vector3(.02 - .012 * (i % 2), .0035, -.024 + i * .022), Vector3(.13 + .02 * (i % 2), .001, .005), "#4a4038"); N.remove_child(n); slip.add_child(n)
	post.add_child(third); third.z_index = 1; var W := post.size.x; var y := 438; for q: Array in [[Color("#efe6d2"), 0, 26], [Color("#dc6c30"), 26, 4], [Color("#a83414"), 30, 3]]: var r := ColorRect.new(); r.color = q[0]; r.position = Vector2(0, y + q[1]); r.size = Vector2(W * .62, q[2]); third.add_child(r)
	var l := Label.new(); l.text = "HAL TREADWAY"; l.position = Vector2(20, y); l.add_theme_font_override("font", Newsroom.FONT); l.add_theme_font_size_override("font_size", 19); l.add_theme_color_override("font_color", Color("#0e4450")); third.add_child(l)
func pose(lt: float, _d: float, _f: int) -> void:
	var t := lt + T0; var id := t < CUT
	for i in 5: var a: float = t - [0.0, .26, .52, .78, 1.16][i]; var s := clampf(a / .20, 0, 1); s = 1 - pow(1 - s, 3); N.rings[i].scale = Vector3.ONE * maxf(s * (1 + .07 * sin(s * PI)), .0001)
	N.title.visible = t > 1.55; var L := N.logo.position; var near := t >= 84.7
	if id: cam.position = Vector3(L.x, L.y - .18, -1.24 + .05 * t); cam.rotation = Vector3(0, PI, 0); cam.fov = 50
	elif near: cam.position = Vector3(HX - .005, 1.185, -3.9); cam.rotation = Vector3(-.0085, PI, 0); cam.fov = 9.4 # a longer lens, not a push: he does not come any closer
	else: var u := Cine.ss(CUT, 15, t) if not end else Cine.ss(79, 84, t); cam.position = Vector3(LX + .03, 1.36, lerpf(-2.02, -1.92, u)); cam.rotation = Vector3(-.075, PI, 0); cam.fov = 51
	# ---- Hal. He has told this town the news for a long time.
	var li := str(int(round(t * fps))); var o: float = LIPS.get(li, 0.0); var emph := 0.0; for q: Array in [[3.35, 2.2], [3.85, 1.2], [4.75, 2.6], [6.35, 1.8], [8.55, 2.4], [10.15, 2.2], [11.2, 1.8], [80.75, 1.6], [81.9, 1.2], [82.95, 2.2]]: emph += q[1] * exp(-pow((t - q[0]) * 4.5, 2))
	var ask: float = Cine.key(t, [[0, 0.0], [12.3, 0.0], [13.1, 1.0], [15, .8], [80, 0.0], [85.4, 0.0], [86.6, .9], [90, .75]]); var read: float = Cine.key(t, [[0, 0.0], [6.35, 0.0], [6.62, 1.0], [7.35, 1.0], [7.65, 0.0], [90, 0.0]])
	var still := 1 - .85 * maxf(Cine.ss(12.9, 13.6, t) * float(not end), Cine.ss(86.8, 87.4, t)); var br := sin(t * 1.55) * .8; hal.visible = not id; var seat := Vector3(HX, hal.J[0].y - .47, .06); var sq := Cine.ss(9.25, 9.55, t) * (1 - Cine.ss(9.95, 10.25, t)); slip.rotation.y = lerpf(.13, -.02, Cine.ss(9.5, 9.9, t)); slip.position.x = lerpf(.262, .25, Cine.ss(9.5, 9.9, t))
	var dn := func(s: int) -> Dictionary: return {p = Vector3(HX + s * (.205 + .0 * t), .705, -.40), f = Vector3(-s * .62, -.12, -1), n = Vector3(0, -1, 0), pole = Vector3(s, -.45, .5), fist = Actor3.fist("flat", "relax", .55)}
	var R: Dictionary = dn.call(1); if sq > 0: R = _mix(R, {p = slip.position + Vector3(.115, .040, .075), f = Vector3(-.50, -.35, -1), n = Vector3(-.35, -1, 0), pole = Vector3(1, -.45, .5), fist = "pinch"}, sq)
	var P := {hips = seat, spine = Vector3(5 + .8 * ask, 0, 0), chest = Vector3(2 + br * still, 0, 0), neck = Vector3(-2 + 1.5 * ask, 0, 0), head = Vector3(1 + emph + read * 17 + 1.4 * sq - br * .5 * still, (Cine.drift(t * .45, 2) * 1.1 - 3 * read) * still, Cine.drift(t * .35, 7) * .7 * still + 1.6 * ask), hand_l = dn.call(-1), hand_r = R, foot_l = {p = Vector3(HX - .1, .1, -.3), b = Basis.IDENTITY}, foot_r = {p = Vector3(HX + .1, .1, -.3), b = Basis.IDENTITY}, shrug = Vector3(0, .004 * br * still, 0)}
	hal.pose(P); var H := hal.G[4] * Transform3D(Basis.IDENTITY, hb.head_c - hal.J[4]); glasses.transform = H; mouth.transform = H * Transform3D(Basis.IDENTITY.scaled(Vector3(1.0 - .22 * o, maxf(o * 1.15, .001), 1)), hb.face_at(0, -.072, .010)); mouth.visible = o > .06
	var bl := 0.0; for q: float in [3.2, 5.55, 7.62, 9.9, 12.1, 80.35, 81.2, 83.4, 85.75]: bl = maxf(bl, 1 - absf(t - q) / .09)
	lids.visible = bl > .25; lids.transform = H; third.visible = t > 4.0 and t < 7.6; third.position.x = -(1 - Cine.ss(4.0, 4.25, t) + Cine.ss(7.35, 7.6, t)) * 320
	mat.set_shader_parameter("gain", 1.12); mat.set_shader_parameter("snow", .06 * exp(-t * 9)); mat.set_shader_parameter("tear", exp(-t * 7) * .6 if not end else 0.0); mat.set_shader_parameter("black", 0.0)
static func _mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary: return {p = (a.p as Vector3).lerp(b.p, k), f = (a.f as Vector3).lerp(b.f, k), n = (a.n as Vector3).lerp(b.n, k), pole = (a.pole as Vector3).lerp(b.pole, k), fist = Actor3.fist("relax", b.fist, k)}
