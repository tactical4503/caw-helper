extends Take
class Bare extends Person: # the same man without his hat
	func _init() -> void: super._init("dale"); o = o.duplicate(); o.erase("hat")
## The frozen street, restaged: the guard to one side, the man he has stopped in clear view. Timing as in shots/freeze.
var S: Avenue9; var g: Actor3; var dale: Actor3; var bare: Actor3; var me: Actor3; var far: Array[Actor3] = []; var hold := 10.0; const T0 := 2.75; var cup := Node3D.new(); var coffee: Array[MeshInstance3D] = []; var hat: MeshInstance3D; var hit := 0.0
const EYE := Vector3(0, 1.12, 11.2); const GP := Vector3(-1.30, -.5, 12.35); const DP := Vector3(-4.4, -.5, 13.15); const LANE := 13.60
func _init() -> void: hold = float(OS.get_environment("HOLD")) if OS.has_environment("HOLD") else 10.0; frames = int(24 * (T0 + hold + 3.0)); hit = T0 + hold - 1.35
func build(w: Node) -> void:
	S = Avenue9.new(); w.add_child(S); g = Actor3.new(Guard2.new()); w.add_child(g); dale = Actor3.new(Person.new("dale")); w.add_child(dale); bare = Actor3.new(Bare.new()); w.add_child(bare); me = Actor3.new(Person.new("hollis")); me.headless = true; w.add_child(me)
	for q: Array in [["mavis", Vector3(-13.2, -.44, 17.7), 100.0], ["elbert", Vector3(-9.6, -.44, 17.4), -70.0], ["doris", Vector3(-18.5, -.44, 17.8), 80.0]]: var m := Actor3.new(Person.new(q[0])); w.add_child(m); m.position = q[1]; m.rotation_degrees.y = q[2]; far.append(m)
	g.position = GP; dale.position = DP; me.position = Vector3(0, -.5, 0)
	var sun := DirectionalLight3D.new(); w.add_child(sun); sun.look_at_from_position(Vector3(9, 10, -4), Vector3.ZERO); sun.light_color = Color("#fff4dc"); sun.light_energy = 1.55; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 45; sun.shadow_bias = .06; sun.shadow_normal_bias = 1.6
	env.background_color = Color("#74b4e0"); env.fog_sky_affect = 0.0; env.fog_enabled = true; env.fog_light_color = Color("#c4d8dc"); env.fog_density = .0035; Cine.ambient(Vector3(.42, .43, .44), Vector3(.10, .12, .15)); cam.far = 200
	w.add_child(cup); var white := StandardMaterial3D.new(); white.albedo_color = Color("#8f8775"); var c := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = .040; cy.bottom_radius = .028; cy.height = .10; cy.radial_segments = 9; cy.cap_top = false; c.mesh = cy; c.material_override = white; cup.add_child(c); white.cull_mode = BaseMaterial3D.CULL_DISABLED
	var band := MeshInstance3D.new(); var bc := CylinderMesh.new(); bc.top_radius = .0375; bc.bottom_radius = .0345; bc.height = .028; bc.radial_segments = 9; band.mesh = bc; var om := StandardMaterial3D.new(); om.albedo_color = Color("#d8682c"); band.material_override = om; cup.add_child(band)
	var brown := StandardMaterial3D.new(); brown.albedo_color = Color("#5a3018"); brown.roughness = .2; for i in 18: var b := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = .023 - .0011 * i if i < 12 else [.009, .006, .008, .005, .006, .004][i - 12]; sp.height = sp.radius * 2.2; sp.radial_segments = 7; sp.rings = 4; b.mesh = sp; b.material_override = brown; w.add_child(b); coffee.append(b)
	hat = MeshInstance3D.new(); w.add_child(hat); var st := StandardMaterial3D.new(); st.albedo_color = Color("#c09848"); var hm := CylinderMesh.new(); hm.top_radius = .10; hm.bottom_radius = .125; hm.height = .12; hm.radial_segments = 10; hat.mesh = hm; hat.material_override = st; var br := MeshInstance3D.new(); var bm := CylinderMesh.new(); bm.top_radius = .215; bm.bottom_radius = .215; bm.height = .014; bm.radial_segments = 12; br.mesh = bm; br.position.y = -.055; br.material_override = st; hat.add_child(br)
func walk(m: Actor3, a: float, go: float) -> Dictionary: # a mid-stride pose, good enough to stop
	var P := {hips = m.J[0] + Vector3(0, -.03 - .015 * cos(a * 2), 0), chest = Vector3(3, sin(a) * 6, 0)}
	for s: int in [-1, 1]:
		var k := sin(a) * s; P["foot_l" if s < 0 else "foot_r"] = {p = Vector3(s * .09, m.J[13].y + maxf(cos(a) * s, 0) * .09 * go, k * .24 * go), b = Basis(Vector3.RIGHT, -.35 * maxf(k, 0) * go)}
		P["hand_l" if s < 0 else "hand_r"] = {p = Vector3(s * .27, m.J[7].y + .05 + absf(k) * .03, -k * .20 * go), f = Vector3(0, -1, -.25 - k * .3), n = Vector3(-s, 0, 0), pole = Vector3(s * .4, -.2, 1), fist = "relax"}
	return P
func pose(t: float, _d: float, _f: int) -> void:
	var free := T0 + hold; var tl := minf(t, T0) + maxf(t - free, 0.0); var after := maxf(t - free, 0.0) # living time stops, the rest goes on
	S.act(t); var up := Cine.ss(2.25, 2.72, t) * (1 - Cine.ss(free - .06, free + .5, t))
	# our own eyes: a walk that is stopped dead
	var go := Cine.ss(0, .4, tl) * (1 - Cine.ss(2.45, T0, tl)) + Cine.ss(.9, 1.6, after) * .5; var step := minf(tl, T0) * 6.2; var x: float = Cine.key(tl, [[0, 1.15], [T0, 0.0, "out"], [30, 0.0]]); cam.position = EYE + Vector3(x, .012 * sin(step) * go - .02 * exp(-after * 5) * float(after > 0), -.10 * x)
	var look: float = Cine.key(tl, [[0, 62.0], [1.2, 62.0], [2.3, 58.0], [T0, 57.0], [T0 + .5, 57.0], [T0 + 1.2, 62.0], [T0 + 3.0, 66.0]]); var pit: float = Cine.key(tl, [[0, -3.0], [1.4, -5.0], [2.4, -7.0], [T0, -7.0], [T0 + .35, -13.0], [T0 + 1.2, -9.0], [T0 + 3, -11.0]]); cam.rotation_degrees = Vector3(pit, 180 - look, sin(step * .5) * .4 * go); cam.fov = 74 - 18 * Cine.ss(.8, 2.2, after)
	# the guard: palm to us with one hand, the other asks the car on
	var P := Guard2.rest(g); var br := sin(t * 1.7) * .004; P.hips += Vector3(0, br, 0); var calls := Cine.ss(T0 + hold * .28, T0 + hold * .28 + .7, t) * (1 - Cine.ss(free - .5, free, t)); var wave := sin((t - T0) * 3.1) * calls
	P.hand_r = Take_mix(P.hand_r, {p = Vector3(.19, 1.12, -.44), f = Vector3(.03, 1, .05), n = Vector3(.10, 0, -1), pole = Vector3(.9, -1, .3), fist = Actor3.fist("flat", "open", .28)}, up)
	P.hand_l = Take_mix(P.hand_l, {p = Vector3(-.44, .80 + .03 * wave, -.12 - .04 * wave), f = Vector3(-.85, .25 + .35 * wave, -.35 - .45 * wave), n = Vector3(.2, .9, -.35), pole = Vector3(-.6, -1, .3), fist = Actor3.fist("flat", "hold", .30 + .35 * wave)}, calls)
	var gy := deg_to_rad(-46.0); g.rotation.y = gy; var to := lerpf(0.0, 34.0, calls * .5 * Cine.ss(-.2, .6, sin((t - T0) * .9))); P.head = Vector3(-40 + 12 * Cine.ss(.1, .7, after), to, 5); g.pose(P)
	# Dale turns and walks backwards, talking to us: he never sees the car, and we see both
	var D := walk(dale, 1.2 + minf(tl, 1.2) * 5.6 - maxf(tl - 1.2, 0) * 5.6, 1.0 if tl <= T0 else 0.0); var turn := Cine.ss(.75, 1.65, tl); D.head = Vector3(-3, 34.0 * Cine.ss(.55, .95, tl) * (1 - turn) - 6.0 * turn, 5.0 * turn); D.hand_l = {p = Vector3(-.26, 1.16, -.20), f = Vector3(-.3, 1, -.2), n = Vector3(1, 0, 0), pole = Vector3(-1, -.6, .2), fist = "open"}; dale.position = DP + Vector3(1.0, 0, -1.4) * (1 - minf(tl, T0) / T0); dale.rotation.y = deg_to_rad(145.0 + 158.0 * turn); dale.pose(D); dale.visible = t < hit
	var on := t - hit; bare.visible = on >= 0 and on < .85; bare.pose(D); bare.position = dale.position + Vector3(6.2 * maxf(on, 0), .10 * Cine.ss(0, .2, on), 0); bare.basis = Basis(Vector3.BACK, deg_to_rad(-13.0 * Cine.ss(0, .18, on))) * Basis(Vector3.UP, dale.rotation.y) # still stopped, still mid-step
	for i in 3: var F := walk(far[i], i * 1.7 + tl * 5.4, 1.0); far[i].pose(F); var dir: Vector3 = -far[i].basis.z; far[i].position = [Vector3(-13.2, -.44, 17.7), Vector3(-9.6, -.44, 17.4), Vector3(-18.5, -.44, 17.8)][i] + Vector3(dir.x, 0, 0) * (tl - T0) * .95
	# the car: comes on at the same unhurried speed from start to finish
	var v := 6.2; S.car.position = Vector3(DP.x - 1.9 + v * (t - hit), -.5, LANE); S.car.rotation_degrees.y = CARYAW
	# the hat comes down where he was
	var h := t - hit; hat.visible = h > 0; var hp := DP + Vector3(.55 * minf(h, 1.0), 1.75 + 2.4 * h - 4.9 * h * h, -.75 * minf(h, 1.0)); hp.y = maxf(hp.y, -.43); hat.position = hp; var down := float(hp.y <= -.43); hat.rotation = Vector3(h * 5 * (1 - down), h * 2.0 * (1 - down) + 1.1 * down, .0)
	# our left hand and the coffee that has left the cup
	var C := func(q: Vector3) -> Vector3: return cam.transform * q
	var hand := Vector3(-.155, -.245 + .006 * sin(step) * go, -.42); var tip := Cine.ss(2.45, T0, tl) * (1 - Cine.ss(T0, T0 + .3, tl)); cup.transform = cam.transform * Transform3D(Basis(Vector3.BACK, .10) * Basis(Vector3.RIGHT, -.42 * tip), hand + Vector3(.012, .055, -.022))
	var b := cam.basis; me.pose({hips = cam.position + Vector3(0, .5, 0) - Vector3(0, .62, 0) + Vector3(b.z.x, 0, b.z.z) * .14, hb = Basis(Vector3.UP, cam.rotation.y), hand_l = {p = C.call(hand + Vector3(-.045, -.055, .02)) + Vector3(0, .5, 0), f = b * Vector3(.35, .35, -1), n = b * Vector3(1, .1, .3), pole = b * Vector3(-1, -1, .2), fist = "grip"}, hand_r = {p = C.call(Vector3(.4, -.9, -.1)), f = Vector3.DOWN, n = b * Vector3(-1, 0, 0)}})
	for i in 18: # one tongue of it, then drops thrown ahead
		var s := clampf((minf(tl, T0) - 2.50) / (T0 - 2.50), 0, 1); var u := i / 11.0 if i < 12 else 1.0 + (i - 11) * .13; var o := Vector3(.012 + .030 * u * u + (0.0 if i < 12 else .016 * sin(i * 2.4)), .050 + (.105 * u - .040 * u * u + (0.0 if i < 12 else .014 * cos(i * 3.1))) * s, -.026 - .105 * u * s); var p: Vector3 = C.call(hand + o); p += b * Vector3(0, 0, -.25 - .1 * u) * after; p.y -= 4.9 * after * after; coffee[i].position = p; coffee[i].visible = s > .02 and p.y > -.5
	mat.set_shader_parameter("black", 0.0); mat.set_shader_parameter("gain", .97)
static var CARYAW := float(OS.get_environment("CARYAW")) if OS.has_environment("CARYAW") else -90.0
static func Take_mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	if k <= 0: return a
	if k >= 1: return b
	var fa: Array = CharacterModel.HANDS[a.fist] if a.fist is String else a.fist; var fb: Array = b.fist; var f := []
	for i in 5: f.append(range(fa[i].size()).map(func(j: int) -> float: return lerpf(fa[i][j], fb[i][j], k)))
	f.append(lerpf(fa[5], fb[5], k)); return {p = (a.p as Vector3).lerp(b.p, k), f = (a.f as Vector3).slerp(b.f, k), n = (a.n as Vector3).lerp(b.n, k), pole = (a.pole as Vector3).lerp(b.pole, k), fist = f}
