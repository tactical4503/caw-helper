extends Take
## The Weller Report, the notice that opens Episode One. 288 frames. Hal's set, voice and face are the same every time.
var N: Newsroom; var hal: Actor3; var hb: Person; var glasses := MeshInstance3D.new(); var mouth := MeshInstance3D.new(); var lids := MeshInstance3D.new(); var key: SpotLight3D; var third := Control.new(); var LIPS: Array; var paper: MeshInstance3D
const T0 := 3.0; const CUT := 2.72; const CLOSE := 8.42
func _init() -> void: frames = 288
func build(w: Node) -> void:
	mat.shader = preload("res://series/shaders/cine_tube.gdshader"); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#8a90a0"); env.ambient_light_energy = .38; N = Newsroom.new(); w.add_child(N); if tall: N.logo.position = Vector3(-.12, 2.06, 1.03); N.title.position = Vector3(-.12, 1.64, 1.03); N.title.scale = Vector3.ONE * .92
	hb = Person.new("hal"); hal = Actor3.new(hb); w.add_child(hal); for q: Array in [[glasses, hb.glasses_mesh], [mouth, hb.mouth_mesh], [lids, hb.lid_mesh]]: var m: MeshInstance3D = q[0]; m.mesh = q[1]; m.material_override = hal.mat; hal.add_child(m)
	Cine.ambient(Vector3(.17, .16, .17), Vector3(.05, .05, .06)); key = Cine.spot(w, Vector3(1.3, 2.5, -2.6), Vector3(.2, 1.1, 0), "#fff0dc", 1.9, 7, 40); Cine.spot(w, Vector3(-1.7, 2.1, -2.2), Vector3(.1, 1.0, .3), "#ffe2c0", .55, 7, 42); Cine.spot(w, Vector3(-.6, 2.9, -.4), Vector3(-.4, 1.4, 1.05), "#e8f4ff", .55, 5, 52); LIPS = JSON.parse_string(FileAccess.get_file_as_string("res://series/episodes/wts/ep1_notice_lips.json"))
	# lower third, drawn over the picture the way a character generator does it
	post.add_child(third); third.z_index = 1; var W := post.size.x; var y := 372 if tall else 292; for q: Array in [[Color("#efe6d2"), 0, 26], [Color("#dc6c30"), 26, 4], [Color("#a83414"), 30, 3]]: var r := ColorRect.new(); r.color = q[0]; r.position = Vector2(0, y + q[1]); r.size = Vector2(W * (.62 if tall else .46), q[2]); third.add_child(r)
	var l := Label.new(); l.text = "HAL TREADWAY"; l.position = Vector2(20 if tall else 30, y + 0); l.add_theme_font_override("font", Newsroom.FONT); l.add_theme_font_size_override("font_size", 19); l.add_theme_color_override("font_color", Color("#0e4450")); third.add_child(l)
func pose(t: float, _d: float, _f: int) -> void:
	# ---- the ident: one ring a note, C G F A E
	for i in 5: var a: float = t - [0.0, .26, .52, .78, 1.16][i]; var s := clampf(a / .20, 0, 1); s = 1 - pow(1 - s, 3); N.rings[i].scale = Vector3.ONE * maxf(s * (1 + .07 * sin(s * PI)), .0001)
	N.title.visible = t > 1.55; var id := t < CUT; var close := t >= CLOSE; var L := N.logo.position
	if id: cam.position = Vector3(L.x, L.y - (.18 if tall else .14), -.62 - (.62 if tall else .0) + .05 * t); cam.rotation = Vector3(0, PI, 0); cam.fov = 40 if not tall else 50
	elif not close: var u := Cine.ss(CUT, CLOSE, t); cam.position = Vector3(.08 if tall else .02, 1.13 if tall else 1.06, lerpf(-1.62, -1.50, u) - (.30 if tall else 0.0)); cam.rotation = Vector3(.10 if tall else 0.0, PI, 0); cam.fov = 60 if tall else 42
	else: var u := Cine.ss(CLOSE, 12, t); cam.position = Vector3(.24 if tall else .20, 1.18, lerpf(-1.18, -1.02, u) - (.12 if tall else 0.0)); cam.rotation = Vector3(0, PI, 0); cam.fov = 48 if tall else 38
	# ---- Hal
	var fi := clampi(int(round((t - T0) * fps)), 0, LIPS.size() - 1); var o: float = LIPS[fi] if t >= T0 else 0.0; var emph := 0.0; for q: Array in [[3.05, 2.0], [3.55, 1.5], [4.45, 3.0], [5.5, 2.0], [6.3, 1.6], [7.0, 2.0], [7.8, 2.4], [8.85, 2.2], [9.65, 2.6], [10.42, 4.5], [10.75, 1.5], [11.75, 3.0]]: emph += q[1] * exp(-pow((t - q[0]) * 5.5, 2))
	var gl := Cine.ss(4.98, 5.16, t) * (1 - Cine.ss(5.50, 5.78, t)); var push := Cine.ss(5.18, 5.28, t) * (1 - Cine.ss(5.36, 5.7, t)); var look: float = Cine.key(t, [[0, 0.0], [5.6, 0.0], [5.85, 9.0], [6.5, 8.0], [6.8, 0.0], [8.2, 0.0], [15, 0.0]]); var still := 1 - .8 * Cine.ss(9.9, 10.3, t)
	hal.visible = not id; var hx := .30; var seat := Vector3(hx, hal.J[0].y - .47, .06)
	var dn := func(s: int) -> Dictionary: return {p = Vector3(hx + s * .20, .705, -.40 + .006 * sin(t * 1.3 + s)), f = Vector3(-s * .55, -.12, -1), n = Vector3(0, -1, 0), pole = Vector3(s, -.2, .5), fist = Actor3.fist("flat", "relax", .55)}
	var hc := hal.G[4] * (hb.head_c - hal.J[4]); var R: Dictionary = dn.call(1); if gl > 0: R = _mix(R, {p = hc + hal.G[4].basis * Vector3(.135, -.055, -.105), f = hal.G[4].basis * Vector3(-.35, 1, -.12), n = hal.G[4].basis * Vector3(-.8, 0, .6), pole = Vector3(1, -1, .1), fist = "pinch"}, gl)
	var P := {hips = seat, spine = Vector3(5, 0, 0), chest = Vector3(2 + sin(t * 1.7) * .7 * still, 0, 0), neck = Vector3(-2, 0, 0), head = Vector3(1 + emph + look * 1.1, Cine.drift(t * .8, 2) * 2.2 * still, Cine.drift(t * .6, 7) * 1.6 * still), hand_l = dn.call(-1), hand_r = R, foot_l = {p = Vector3(hx - .1, .1, -.3), b = Basis.IDENTITY}, foot_r = {p = Vector3(hx + .1, .1, -.3), b = Basis.IDENTITY}}
	hal.pose(P); var H := hal.G[4] * Transform3D(Basis.IDENTITY, hb.head_c - hal.J[4]); glasses.transform = H * Transform3D(Basis(Vector3.RIGHT, .05 * push), Vector3(0, .0045 * push - .003 * (1 - Cine.ss(5.2, 5.3, t)), 0)); mouth.transform = H * Transform3D(Basis.IDENTITY.scaled(Vector3(1.0 - .22 * o, maxf(o * 1.15, .001), 1)), hb.face_at(0, -.072, .010)); mouth.visible = o > .06
	var bl := 0.0; for q: float in [3.35, 5.0, 6.62, 8.2, 9.02]: bl = maxf(bl, 1 - absf(t - q) / .10)
	lids.visible = bl > .25; lids.transform = H
	third.visible = t > 3.95 and t < 7.2; third.position.x = -(1 - Cine.ss(3.95, 4.2, t) + Cine.ss(6.95, 7.2, t)) * 320
	mat.set_shader_parameter("gain", 1.12); mat.set_shader_parameter("snow", .06 * exp(-t * 9) + float(t > 11.93) * .5); mat.set_shader_parameter("tear", exp(-t * 7) * .6 + float(absf(t - 10.36) < .03) * .5 + float(t > 11.93)); mat.set_shader_parameter("black", 0.0)
static func _mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary: return {p = (a.p as Vector3).lerp(b.p, k), f = (a.f as Vector3).lerp(b.f, k), n = (a.n as Vector3).lerp(b.n, k), pole = (a.pole as Vector3).lerp(b.pole, k), fist = Actor3.fist("relax", b.fist, k)}
