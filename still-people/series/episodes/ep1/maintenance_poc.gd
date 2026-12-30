extends Take
var full := false; var held := [] # where his wires start, this frame
## Episode One, MAINTENANCE, 00:44 to 00:59. One take, first person, 360 frames at 24.
var H: House9; var S: Street78; var sv := SubViewport.new(); var me: Actor3; var wm: Actor3; var wb: Wireman; var lm: Actor3; var ropes := Wires.new(); var lead := Wires.new(); var glass: MeshInstance3D; var burn: MeshInstance3D
var kl: SpotLight3D; var kf: OmniLight3D; var ll: OmniLight3D; var tv: OmniLight3D; var tl: OmniLight3D; var arc: OmniLight3D; var fill: OmniLight3D; var palm: OmniLight3D; var swing := Vector2.ZERO; var lit := 0.0
const T_JAMB := 9.15; const T_LAMP := 10.90; const T_TABLE := 11.28; const T_ARC := 12.36; const K1 := 13.60; const K2 := 13.90
const CAM := [[0, Vector3(0, 1.6, -.030)], [1.3, Vector3(.001, 1.6, -.030)], [1.75, Vector3(0, 1.6, -.032)], [2.15, Vector3(.015, 1.61, -.33)], [2.7, Vector3(.02, 1.61, -.43)], [3.25, Vector3(.02, 1.61, -.44)], [4.4, Vector3(.06, 1.60, -.56)], [5.35, Vector3(.05, 1.60, -.60)], [6.45, Vector3(.0, 1.59, -1.12)], [7.4, Vector3(0, 1.585, -1.16)], [9.0, Vector3(.02, 1.59, -1.08)], [9.8, Vector3(.05, 1.57, -.86)], [10.7, Vector3(.08, 1.56, -.74)], [11.28, Vector3(.16, 1.55, -.52)], [11.7, Vector3(.02, 1.56, -.47)], [12.24, Vector3(-.06, 1.52, -.47)], [12.45, Vector3(.03, 1.55, -.55)], [13.1, Vector3(-.02, 1.57, -.56)], [13.6, Vector3(-.03, 1.565, -.60)], [15, Vector3(-.03, 1.555, -.61)]]
const YAW := [[0, 180.0], [2.9, 180.0], [3.2, 178.0], [3.7, 118.0], [4.3, 8.0], [4.7, -2.0], [5.4, 1.0], [6.3, -4.0], [7.4, -3.0], [9.0, -4.0], [9.8, -2.0], [11.15, 0.0], [11.42, -62.0], [11.75, -176.0], [12.0, -188.0], [12.3, -190.0], [12.5, -180.0], [13.1, -178.0], [13.45, -181.0], [15, -180.0]]
const PITCH := [[0, 0.0], [1.8, 0.0], [2.6, -3.0], [3.2, -5.0], [3.7, -7.0], [4.4, -2.0], [5.5, -4.0], [6.35, -13.0], [6.9, -11.0], [7.6, -4.0], [9.0, -2.0], [9.8, 1.0], [10.7, 4.0], [11.1, 5.0], [11.42, -14.0], [11.78, -11.0], [12.0, -13.0], [12.24, -31.0], [12.4, -24.0], [12.75, -20.0], [13.05, -6.0], [13.3, 0.0], [15, 1.0]]
# where his weight is, and where each boot lands
const HIP := [[0, Vector3(1.62, 0, -4.35)], [7.2, Vector3(1.62, 0, -4.35)], [8.12, Vector3(1.42, -.03, -4.85)], [8.9, Vector3(1.16, -.20, -5.18)], [9.35, Vector3(.80, -.30, -5.20)], [9.9, Vector3(.36, -.26, -4.92)], [10.35, Vector3(.08, -.18, -4.42)], [10.9, Vector3(.02, -.10, -3.62)], [11.5, Vector3(0, -.10, -3.20)], [12.15, Vector3(.02, -.13, -2.60)], [12.72, Vector3(.0, -.15, -2.02)], [13.2, Vector3(-.02, -.12, -1.30)], [15, Vector3(-.02, -.13, -1.20)]]
const WYAW := [[0, 131.0], [7.3, 128.0], [8.2, 100.0], [9.0, 92.0], [9.5, 104.0], [10.2, 162.0], [10.8, 178.0], [11.6, 180.0], [15, 180.0]]
const LEAN := [[0, 10.0], [7.6, 12.0], [8.9, 30.0], [9.4, 42.0], [9.9, 38.0], [10.4, 24.0], [10.88, 20.0], [11.05, 33.0], [11.5, 31.0], [12.6, 30.0], [13.3, 30.0], [15, 31.0]]
const FL := [[0.0, Vector3(1.45, 0, -4.15), 131.0], [8.12, Vector3(1.22, 0, -4.92), 100.0], [9.75, Vector3(.42, 0, -4.70), 150.0], [10.95, Vector3(.30, 0, -3.35), 172.0], [12.15, Vector3(.28, 0, -2.25), 180.0], [13.2, Vector3(.28, 0, -1.10), 180.0]]
const FR := [[0.0, Vector3(1.80, 0, -4.60), 131.0], [7.5, Vector3(1.55, 0, -5.20), 115.0], [9.0, Vector3(.78, 0, -5.42), 95.0], [10.35, Vector3(-.26, 0, -4.05), 175.0], [11.6, Vector3(-.28, 0, -2.95), 180.0], [12.72, Vector3(-.28, 0, -1.75), 180.0]]
static func fwd(y: float) -> Vector3: return Vector3(-sin(deg_to_rad(y)), 0, -cos(deg_to_rad(y)))
func layer(n: Node, bits: int, shadow_only := false) -> void:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): m.layers = bits; if shadow_only: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
func build(w: Node) -> void:
	# the street, seen only through the lens
	sv.size = Vector2i(512, 512); sv.own_world_3d = true; sv.positional_shadow_atlas_size = 0; add_child(sv); var se := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#f0b878"); e.tonemap_mode = Environment.TONE_MAPPER_AGX; se.environment = e; sv.add_child(se); var n0 := Cine.mats.size(); S = Street78.new(); sv.add_child(S); Cine.ambient(Vector3(.62, .46, .40), Vector3.ZERO, Cine.mats.slice(n0))
	var sun := DirectionalLight3D.new(); sun.look_at_from_position(Vector3(-12, 9, -7), Vector3.ZERO); sun.light_color = Color("#ffd090"); sun.light_energy = 3.6; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 45; sv.add_child(sun); var sc := Camera3D.new(); sc.position = Vector3(0, 1.6, .1); sc.rotation = Vector3(-.06, PI, 0); sc.fov = 88; sv.add_child(sc); sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# the house and the people
	n0 = Cine.mats.size(); H = House9.new(full); w.add_child(H); layer(H, 1); me = Actor3.new(Person.new("hollis")); me.headless = true; w.add_child(me); layer(me, 8); wb = Wireman.new(); wm = Actor3.new(wb); w.add_child(wm); layer(wm, 2); lm = Actor3.new(Person.new("capman")); w.add_child(lm); layer(lm, 4, true)
	w.add_child(ropes); ropes.layers = 2; w.add_child(lead); lead.layers = 1; for h: Array in wb.hair: ropes.add(Vector3(1.62, 2.3, -4.3), h[1], h[2], h[3], 9, .1)
	for h: Array in wb.trail: ropes.add(Vector3(1.8, 1.6, -4.0), h[2], h[3], h[4], 20)
	var bx := ropes.add(Vector3(1.8, .7, -4.7), Vector3.DOWN, 2.6, .016, 16); bx.fray = false; ropes.solids = H.solids
	for i in 3: var r := Wires.Rope.new(); r.rad = [.017, .012, .010][i]; r.tag = [.2, .6, .9][i]; r.fray = i != 2; lead.R.append(r)
	Cine.ambient(Vector3(.105, .092, .098), Vector3.ZERO, Cine.mats.slice(n0)); glass = MeshInstance3D.new(); var q := CylinderMesh.new(); q.top_radius = .0145; q.bottom_radius = .0145; q.height = .0001; q.radial_segments = 24; var am := q.get_mesh_arrays(); var disc := ArrayMesh.new(); var V: PackedVector3Array = []; for i in 24: V.append(Vector3.ZERO); V.append(Vector3(cos(TAU * i / 24), sin(TAU * i / 24), 0) * .0145); V.append(Vector3(cos(TAU * (i + 1) / 24), sin(TAU * (i + 1) / 24), 0) * .0145)
	am = []; am.resize(Mesh.ARRAY_MAX); am[Mesh.ARRAY_VERTEX] = V; disc.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, am); glass.mesh = disc; var gm := ShaderMaterial.new(); gm.shader = preload("res://series/shaders/lens.gdshader"); gm.set_shader_parameter("view", sv.get_texture()); glass.material_override = gm; glass.position = Vector3(0, 1.6, -.004); w.add_child(glass)
	var ring := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = .0135; tm.outer_radius = .021; ring.mesh = tm; ring.rotation.x = PI / 2; ring.position = Vector3(0, 1.6, -.002); var rm := StandardMaterial3D.new(); rm.albedo_color = Color("#4a3820"); ring.material_override = rm; w.add_child(ring)
	burn = MeshInstance3D.new(); w.add_child(burn); var bm := StandardMaterial3D.new(); bm.albedo_color = Color("#8a3020"); bm.emission_enabled = true; bm.emission = Color("#2a0803"); burn.material_override = bm; var b2 := CapsuleMesh.new(); b2.radius = .0045; b2.height = .070; b2.radial_segments = 6; b2.rings = 2; burn.mesh = b2
	kl = Cine.spot(w, Vector3(3.3, 1.5, -2.4), Vector3(.85, 1.15, -5.2), "#ffe2ae", 13, 9, 26); kf = Cine.omni(w, Vector3(2.3, 2.1, -4.6), "#ffd8a0", 1.6, 3.6); ll = Cine.omni(w, Vector3(0, 2.1, -3.15), "#ffe2bc", 0, 7.5); tv = Cine.omni(w, Vector3(-1.75, .95, -5.7), "#6a9cff", 5, 4.6); tl = Cine.omni(w, Vector3(.55, 1.16, -1.05), "#ffc48c", 1.2, 5.5); arc = Cine.omni(w, Vector3(-.36, 1.0, -.12), "#b8ffc8", 0, 3.5, false); fill = Cine.omni(w, Vector3(.1, 1.5, -2.6), "#c08a60", 0, 3.4, false)
	for l: Light3D in [kl, ll, tv]: l.shadow_caster_mask = 1 | 4
	kf.shadow_caster_mask = 1
	palm = Cine.omni(w, Vector3.ZERO, "#ffe8d8", 0, 1.1, false); palm.light_cull_mask = 8
	tl.shadow_caster_mask = 1
func foot(K: Array, t: float) -> Dictionary:
	var i := 0; while i < K.size() - 1 and t >= K[i + 1][0] - .62: i += 1
	var y: float = wm.J[13].y; if i == 0 or t >= K[i][0]: return {p = (K[i][1] as Vector3) + Vector3(0, y, 0), b = Basis(Vector3.UP, deg_to_rad(K[i][2]))}
	var u := clampf((t - (K[i][0] - .62)) / .62, 0, 1); var s := u * u * (3 - 2 * u); var p := (K[i - 1][1] as Vector3).lerp(K[i][1], s) + Vector3(0, y + sin(u * PI) * .13, 0); return {p = p, b = Basis(Vector3.UP, deg_to_rad(lerpf(K[i - 1][2], K[i][2], s))) * Basis(Vector3.RIGHT, -.35 * sin(u * PI) * (1 - u))}
static func mixh(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	if k <= 0: return a
	if k >= 1: return b
	var fa: Array = a.fist if a.fist is Array else CharacterModel.HANDS[a.fist]; var fb: Array = b.fist if b.fist is Array else CharacterModel.HANDS[b.fist]; var f := []
	for i in 5:
		var r := []
		for j in fa[i].size(): r.append(lerpf(fa[i][j], fb[i][j], k))
		f.append(r)
	f.append(lerpf(fa[5], fb[5], k)); var o := {p = (a.p as Vector3).lerp(b.p, k), f = (a.f as Vector3).slerp(b.f, k) if (a.f as Vector3).normalized().dot((b.f as Vector3).normalized()) > -.9 else (a.f if k < .5 else b.f), n = (a.n as Vector3).lerp(b.n, k), fist = f}
	if a.has("pole") or b.has("pole"): o.pole = (a.get("pole", b.get("pole")) as Vector3).lerp(b.get("pole", a.get("pole")), k)
	return o
static func seq(t: float, K: Array) -> Dictionary: # [[start, end, spec], ...] each blends in over its window
	var o: Dictionary = K[0][2]
	for i in range(1, K.size()): if t > K[i][0]: o = mixh(o, K[i][2], smoothstep(K[i][0], K[i][1], t))
	return o
func pose(t: float, d: float, f: int) -> void:
	# ---- his eyes
	var fear := Cine.ss(6.5, 7.6, t) * (1 - .5 * Cine.ss(13.0, 13.2, t)); var br := sin(t * (2.0 + 2.6 * Cine.ss(9.6, 9.8, t))) * (.004 + .005 * fear) * (1.0 - Cine.ss(13.0, 13.15, t)); var c: Vector3 = Cine.key(t, CAM); var close := Cine.ss(1.7, 2.4, t)
	c += Vector3(Cine.drift(t * .8, 1) * .006, br, 0) * close + Vector3(Cine.drift(t * .7, 4) * .0012, Cine.drift(t * .6, 5) * .001, 0) * (1 - close); for q: Array in [[8.12, .004], [9.0, .006], [10.35, .009], [11.5, .012], [12.15, .014], [12.72, .012], [T_TABLE, .02]]: if t > q[0]: c.y -= q[1] * exp(-(t - q[0]) * 9) * sin((t - q[0]) * 34)
	var y: float = Cine.key(t, YAW); var p: float = Cine.key(t, PITCH); y += Cine.drift(t * .9, 2) * .7 * close + fear * sin(t * 39) * .10; p += Cine.drift(t, 3) * .5 * close; var roll: float = Cine.key(t, [[0, 0.0], [3.2, 0.0], [3.8, 2.2], [4.5, 0.0], [11.1, 0.0], [11.4, -5.0], [11.8, 1.5], [12.36, 0.0], [12.45, 4.0], [13.0, 0.0], [15, 0.0]]); cam.position = c; var side := (Cine.ss(11.5, 11.8, t) * (1 - Cine.ss(12.4, 12.6, t))) * 13.0 * float(tall); cam.rotation = Vector3(deg_to_rad(p), deg_to_rad(y - side), deg_to_rad(roll)); cam.fov = lerpf(66, 78, float(tall)) - 4 * Cine.ss(13.1, 14.8, t)
	# ---- the shadow
	var hip: Vector3 = Cine.key(t, HIP); var wy: float = Cine.key(t, WYAW); _shade(t, hip, wy)
	# ---- Wireman
	var lean: float = Cine.key(t, LEAN); var hb := Basis(Vector3.UP, deg_to_rad(wy)); var weight := sin(t * 1.35) * .5; var strain := Cine.ss(8.9, 9.2, t) * (1 - Cine.ss(9.75, 10.0, t)); var rest_r := {}; var twist: float = Cine.key(t, [[0, 0.0], [8.6, 0.0], [9.3, 26.0], [9.95, -14.0], [10.7, 0.0], [15, 0.0]])
	var P := {hips = hip + Vector3(0, wm.J[0].y, 0) + hb * Vector3(sin(t * 29) * .004 * strain, 0, 0), hb = hb * Actor3.eul(Vector3(-lean * .25, 0, weight)), spine = Vector3(lean * .42, twist * .4, -weight), chest = Vector3(lean * .42 + sin(t * 1.6) * 1.2, twist * .6, 0), neck = Vector3(lean * .25, 0, 0), foot_l = foot(FL, t), foot_r = foot(FR, t)}
	var hp := wm.G[4].origin; var look := (c + Vector3(0, -.12, 0) - hp); var face := atan2(-look.x, -look.z) if t > 8.8 else deg_to_rad(wy); var tilt: float = Cine.key(t, [[0, 0.0], [9.2, 8.0], [10.2, 26.0], [10.8, 10.0], [11.5, 22.0], [12.8, 16.0], [15, 14.0]]); var hy := lerp_angle(deg_to_rad(wy), face, .85); var pit := clampf(atan2(look.y, Vector2(look.x, look.z).length()), -.55, .1) if t > 8.8 else -.1; P.head_b = Basis(Vector3.UP, hy) * Basis(Vector3.RIGHT, pit) * Basis(Vector3.BACK, deg_to_rad(-tilt))
	var hang := func(s: int) -> Dictionary: var ph := sin(t * 2.2 + s) * .02; return {p = hip + hb * Vector3(s * .74, .86 + ph * .3, -.24 + ph), f = hb * Vector3(s * -.08, -1, -.18), n = hb * Vector3(-s, 0, -.1), pole = hb * Vector3(s * .8, -.2, .6), fist = "hold"}
	var hr: Dictionary = hang.call(1); hr.fist = "grip"; hr.p += Vector3(0, -.04, 0); var nar := Cine.ss(8.7, 9.2, t) * (1 - Cine.ss(10.2, 10.7, t)); hr.p = (hr.p as Vector3).lerp(hip + hb * Vector3(.36, .80, -.52), nar); P.hand_r = hr
	var kn := func(q: float) -> float: return exp(-pow((t - q) * 17, 2))
	var pull := .035 * (1.0 - clampf(kn.call(K1) + kn.call(K2), 0, 1)) * Cine.ss(13.4, 13.55, t) + .012
	P.hand_l = seq(t, [[0, 0, hang.call(-1)], [7.75, 8.28, {p = Vector3(.765, 1.60, -4.66), f = Vector3(-.06, .30, 1), n = Vector3(1, 0, .12), pole = Vector3(.2, .2, -1), fist = Actor3.fist("open", "hook", .45 * Cine.ss(8.2, 8.5, t))}], [9.85, 10.3, {p = hip + Vector3(.62, 1.55, .55), f = Vector3(.1, .9, .5), n = Vector3(1, 0, .1), pole = Vector3(.6, -.8, -.2), fist = "open"}], [10.45, 10.95, {p = Vector3(.765, 1.50, -2.86), f = Vector3(.05, 1, .12), n = Vector3(1, .05, 0), pole = Vector3(.5, -1, -.2), fist = "open"}], [11.75, 12.2, hang.call(-1)], [12.75, 13.3, {p = Vector3(.42, 1.66, -.66), f = Vector3(-.12, -.05, 1), n = Vector3(-1, -.4, 0), pole = Vector3(1, .1, -.3), fist = "relax"}], [13.32, 13.56, {p = Vector3(.13 if tall else .20, 1.63 if tall else 1.60, -.205 - pull), f = Vector3(-.16, .04, 1), n = Vector3(-1, -.30, -.1), pole = Vector3(1, .1, -.3), fist = [[72, 92], [76, 94], [80, 94], [82, 92], [58, 34, 34], 0.0]}]])
	P.shrug = Vector3(0, .05, 0) * Cine.ss(12.8, 13.3, t); wm.pose(P); wm.pose(P) # twice: his head is aimed from where it ends up
	var roots := []; for h: Array in wb.hair: roots.append([wm.G[4] * (h[0] as Vector3), wm.G[4].basis * (h[1] as Vector3)])
	for h: Array in wb.trail: roots.append([wm.G[h[0]] * (h[1] as Vector3), wm.G[h[0]].basis * (h[2] as Vector3)])
	roots.append([wm.G[10] * wb.box_at, wm.G[10].basis * Vector3(0, -1, 0)]); ropes.balls = Wireman.balls(wm)
	held = roots
	if f == 0: for i in 30: ropes.step(roots, d, 3)
	ropes.step(roots, d, 5)
	# ---- the room answering him
	if t >= T_LAMP and t < T_LAMP + d: swing.y = 5.2
	swing.y += (-swing.x * 26 - swing.y * .7) * d; swing.x += swing.y * d; H.lamp.rotation = Vector3(-swing.x * .55, 0, swing.x * .4); lit = Cine.ss(9.1, 9.35, t) * .16 + Cine.ss(T_LAMP - .05, T_LAMP + .28, t) * .84
	var u := Cine.ss(T_JAMB, T_JAMB + .5, t); var give := Cine.ss(8.5, 9.1, t) * .02; H.jamb[0].rotation = Vector3(-.10 * u, .3 * u, .05 * u); H.jamb[0].position = Vector3(.84 - give - .07 * u, 1.03, -4.65 + give + .10 * u); H.jamb[2].rotation = Vector3(-.16 * u, 0, .10 * u); H.jamb[2].position.y = 2.11 - .05 * u
	for i in H.bits.size():
		var n: Node3D = H.bits[i]; var a: float = t - T_JAMB - (.0 if i < 17 else .12) - House9._r(i + 7) * .35; n.visible = a > 0; if a <= 0: continue
		var o := Vector3(.80, .9 + 1.2 * House9._r(i + 21), -4.75 - .5 * House9._r(i + 33) * float(i % 3 == 0)); var v := Vector3(-1.5 * House9._r(i + 3), 1.2 * House9._r(i + 5), 1.9 * House9._r(i + 9) - .1); var tf := (v.y + sqrt(v.y * v.y + 19.6 * o.y)) / 9.8; var g := minf(a, tf); n.position = o + v * g + Vector3(0, -4.9 * g * g + .01, 0); n.position.x = clampf(n.position.x, -.82, .8); n.rotation = Vector3(4 + i, 3, 7 - i % 5) * g * (1.0 if a < tf else 1.0) * Vector3(1, 1, 0 if a >= tf else 1)
	var fall := clampf((t - T_TABLE) / .36, 0, 1); fall *= fall; H.table.rotation.x = fall * 1.35; H.table.position = Vector3(.60, .20 * fall, -.95 - .22 * fall); H.tlamp.rotation = Vector3(-fall * 1.5, 0, .35 * fall); H.tlamp.position = Vector3(.62 - .1 * fall, .70 - .62 * fall, -1.05 - .55 * fall)
	(H.tlamp.get_child(0) as MeshInstance3D).material_override.set_shader_parameter("emit", .75 if t < T_TABLE + .09 else .06)
	# ---- lines that are not his hair: the one on the floor, the one from the ceiling, the one already on the knob
	var out: float = Cine.key(t, [[0, 0.0], [5.4, 0.0], [6.05, .55, "ease"], [6.56, 1.0, "in"], [15, 1.0]]); var tight := Cine.ss(6.58, 6.72, t); var W1 := PackedVector3Array(); var ctl := [Vector3(1.35, .03, -5.0), Vector3(.98, .03, -5.35), Vector3(.62, .02, -5.05), Vector3(.40, .02, -4.45), Vector3(.52, .02, -3.85), Vector3(.22, .02, -3.35), Vector3(.05, .02, -3.0)]; var str2 := [Vector3(1.35, .5, -4.85), Vector3(.95, .30, -4.74), Vector3(.72, .20, -4.50), Vector3(.58, .11, -4.1), Vector3(.42, .05, -3.75), Vector3(.24, .02, -3.35), Vector3(.10, .02, -3.05)]
	var cv := Curve3D.new(); cv.bake_interval = .05;
	for i in 7: var q: Vector3 = (ctl[i] as Vector3).lerp(str2[i], tight * (1 - Cine.ss(9.9, 10.1, t))); var a0: Vector3 = ctl[maxi(i - 1, 0)] if tight < .5 else str2[maxi(i - 1, 0)]; var a1: Vector3 = ctl[mini(i + 1, 6)] if tight < .5 else str2[mini(i + 1, 6)]; cv.add_point(q, (a0 - a1) * .16, (a1 - a0) * .16)
	var Lc := cv.get_baked_length();
	W1.clear(); for i in 40: var q := cv.sample_baked(maxf(Lc * (out - 1.0) + Lc * i / 39.0, .001 * i), true); q.y += tight * .02 * sin(t * 70 + i * .8) * exp(-maxf(t - 6.58, 0) * 6) * sin(i / 39.0 * PI); W1.append(q)
	lead.R[0].p = W1; var dn: float = Cine.key(t, [[0, .02], [4.5, .02], [5.6, .50], [6.6, .58], [7.6, .66], [11, .70], [15, .7]]); var W2 := PackedVector3Array(); for i in 14: var s := i / 13.0; W2.append(Vector3(.26 + .03 * sin(t * 1.9 - s * 1.8) * s + .05 * s * s, 2.47 - dn * s, -2.05 + .03 * cos(t * 1.4 - s) * s))
	lead.R[1].p = W2; var W3 := PackedVector3Array()
	for i in 44:
		var s := i / 43.0; var a := s / .7 * TAU * 3.2; var g := (s - .7) / .3
		if s < .7: W3.append(Vector3(-.36 + cos(a) * .036, 1.0 + sin(a) * .036, -.038 - .034 * s / .7))
		else: W3.append(Vector3(-.36, 1.0, -.072) + Vector3(cos(TAU * 3.2), sin(TAU * 3.2), 0) * .036 + Vector3(-.10 * g - .03 * sin(g * PI), -.98 * g, -.10 * sin(g * PI)))
	lead.R[2].p = W3 if t > 5.0 else PackedVector3Array([Vector3(0, -5, 0), Vector3(0, -5.1, 0)])
	# ---- Hollis's own body
	_me(t, c, y, fear); S.act(t)
	# ---- light
	var fl := func(s: float) -> float: return .5 + .5 * Cine.drift(t * 3.1, s)
	var hum := .94 + .06 * sin(t * 50.0); var dip := 1.0 - .45 * exp(-pow((t - 6.6) * 9, 2)); kl.light_energy = 13 * dip * (1 - .75 * Cine.ss(10.2, 11.0, t)); kf.light_energy = 1.5 * dip; tv.light_energy = 3.2 + 2.2 * fl.call(3.0) + 2.0 * Cine.ss(13.9, 14.0, t); tl.light_energy = .8 * hum * dip * (1.0 if t < T_TABLE + .09 else 0.0) * (1 - .55 * Cine.ss(10.8, 11.1, t))
	var out2 := Cine.ss(13.02, 13.12, t); ll.light_energy = lit * (1.45 + .3 * fl.call(8.0)) * hum * (1.0 + 1.5 * Cine.ss(12.3, 13.3, t)); ll.position = H.lamp.position + H.lamp.basis * Vector3(0, -.32, 0); (H.mats.bowl as StandardMaterial3D).albedo_color = Color("#4a4234").lerp(Color("#ffecc8"), minf(lit * 3.2, 1)); fill.light_cull_mask = 2; fill.light_energy = 1.0 * Cine.ss(7.6, 8.4, t) * (1 - Cine.ss(11.4, 12.2, t)); palm.position = cam.position + cam.basis * Vector3(0, .05, -.05); palm.light_energy = .2 * Cine.ss(12.42, 12.6, t) * (1 - .6 * Cine.ss(13.1, 13.5, t)); if t > 13: fill.light_cull_mask = 2; fill.position = Vector3(-.12, 1.85, -.32); fill.light_energy = .5 * Cine.ss(13.2, 13.5, t)
	arc.light_energy = 9.0 * exp(-maxf(t - T_ARC, 0) * 8) * float(t >= T_ARC) + .5 * Cine.ss(12.0, 12.3, t) * (1 - out2)
	ropes.mat.set_shader_parameter("live", .25 + .5 * Cine.ss(9.0, 11.0, t)); lead.mat.set_shader_parameter("live", .25 + .9 * exp(-absf(t - T_ARC) * 5)); for w2: Wires in [ropes, lead]: w2.mat.set_shader_parameter("t", t)
	mat.set_shader_parameter("black", 1.0 if t >= 14.93 else 0.0); mat.set_shader_parameter("gain", 1.15)
func _shade(t: float, hip: Vector3, wy: float) -> void:
	var g := Cine.ss(7.2, 7.6, t); var yaw := lerpf(131.0, wy, g); var b := Basis(Vector3.UP, deg_to_rad(yaw)); var at := Vector3(1.56, 0, -4.38).lerp(hip * Vector3(1, 0, 1), g); var wipe := Cine.ss(3.45, 3.55, t) * (1 - Cine.ss(4.0, 4.1, t)); var w := (t - 7.3) * 4.6 * g * (1 - Cine.ss(13.1, 13.3, t)); var J := lm.J; var st := .17 * g * (1 - Cine.ss(13.1, 13.3, t))
	var ft := func(s: int) -> Dictionary: var a := w + (0.0 if s < 0 else PI); return {p = at + b * Vector3(s * .10, J[13].y + maxf(sin(a), 0) * .07 * minf(st * 8, 1) + wipe * maxf(s, 0) * .03, -cos(a) * st - wipe * maxf(s, 0) * .10 * sin(t * 26)), b = b}
	var kn := func(q: float) -> float: return exp(-pow((t - q) * 17, 2))
	var up1 := Cine.ss(4.0, 4.15, t) * (1 - Cine.ss(6.7, 7.3, t)); var tap: float = kn.call(4.17) + kn.call(4.47); var up2 := Cine.ss(13.05, 13.4, t); var tap2: float = kn.call(K1) + kn.call(K2)
	var low := {p = at + b * Vector3(.24, .82, -.05), f = b * Vector3(0, -1, -.1), n = b * Vector3(-1, 0, 0), fist = "relax"}; var kp := {p = at + b * Vector3(.17, 1.42, -.44 - .07 * (tap + tap2)), f = b * Vector3(0, .6, -1), n = b * Vector3(-.2, .6, -1), fist = "fist", pole = b * Vector3(.7, -1, 0)}
	if t > 12.8: # life size on the door, in profile, cap and all
		at = Vector3(-.25 if tall else -.33, 0, -.98); b = Basis(Vector3.UP, deg_to_rad(-90)); kp = {p = at + b * Vector3(.10, 1.56, -.34 - .05 * tap2), f = b * Vector3(0, 1, -.5), n = b * Vector3(-1, 0, 0), fist = "fist", pole = b * Vector3(0, -1, .3)}
	var box := {p = at + b * Vector3(-.26, .80, -.02), f = b * Vector3(0, -1, 0), n = b * Vector3(1, 0, 0), fist = "grip"}; var a := {hips = at + Vector3(0, J[0].y - .015 - absf(sin(w)) * .01, 0), hb = b, chest = Vector3(2, 0, 0), head = Vector3(3, 0, 0), foot_l = ft.call(-1), foot_r = ft.call(1), hand_l = box, hand_r = mixh(low, kp, up1 if t < 12.8 else up2)}; lm.pose(a)
func _me(t: float, c: Vector3, y: float, fear: float) -> void:
	var by := y; var b := Basis(Vector3.UP, deg_to_rad(by)); var el := me.bb.head_c + Vector3(0, .02, -.02) - me.J[0]; var hp := c - b * el + b * Vector3(0, 0, .05); hp.y = me.J[0].y - .03
	var C := func(v: Vector3) -> Vector3: return cam.transform * v
	var D := func(v: Vector3) -> Vector3: return cam.basis * v
	var sh := fear * .0035
	var tr := func(s: float) -> Vector3: return Vector3(sin(t * 43 + s), sin(t * 51 + s * 2), sin(t * 37 + s * 3)) * sh
	var k := .62 if tall else 1.0 # the tall frame is narrower, so he holds his hands closer in
	var R := [[0, 0, {p = Vector3(-.235 * k, 1.37, -.042), f = Vector3(.10, 1, 0), n = Vector3(0, 0, 1), fist = Actor3.fist("flat", "open", .5 + .5 * Cine.ss(2.35, 2.45, t))}], [2.95, 3.5, {p = C.call(Vector3(.26 * k, -.42, -.30)), f = D.call(Vector3(-.1, .5, -1)), n = D.call(Vector3(-.8, -.4, 0)), fist = "relax"}], [4.5, 4.95, {p = C.call(Vector3(.19 * k, -.27, -.46)) + tr.call(1.0), f = D.call(Vector3(-.15, .75, -.6)), n = D.call(Vector3(-.35, .35, -1)), fist = "open"}], [6.55, 6.75, {p = C.call(Vector3(.20 * k, -.29, -.40)) + tr.call(1.0), f = D.call(Vector3(-.12, 1, -.35)), n = D.call(Vector3(-.2, .3, -1)), fist = Actor3.fist("open", "claw", .5, 2.5 * fear, t)}], [11.1, 11.5, {p = C.call(Vector3(.26 * k, -.3, -.34)), f = D.call(Vector3(0, .6, -1)), n = D.call(Vector3(-1, 0, 0)), fist = "open"}],
		[11.52, 11.76, {p = Vector3(-.335, 1.395, -.155) + tr.call(2.0) * 2, f = Vector3(-.2, .35, 1), n = Vector3(.5, -.8, .2), fist = Actor3.fist("pinch", "open", Cine.ss(11.9, 12.0, t), 5, t)}], [11.98, 12.2, {p = Vector3(-.345, 1.03, -.185), f = Vector3(-.05, -.15, 1), n = Vector3(.25, -1, 0), fist = Actor3.fist("open", "grip", Cine.ss(12.14, 12.28, t))}], [T_ARC, T_ARC + .11, {p = C.call(Vector3(.20 * k, -.16, -.30)), f = D.call(Vector3(-.1, 1, -.2)), n = D.call(Vector3(-.5, .1, 1)), fist = "claw"}], [12.5, 12.7, {p = C.call(Vector3(.12 * k, -.23, -.34)) + tr.call(3.0) * 2.2, f = D.call(Vector3(-.12, 1, .1)), n = D.call(Vector3(-.25, .15, 1)), fist = Actor3.fist("claw", "hold", .5, 5, t)}], [13.1, 13.5, {p = C.call(Vector3(.20 * k, -.32, -.30)) + tr.call(3.0), f = D.call(Vector3(-.3, 1, -.1)), n = D.call(Vector3(-.5, .1, 1)), fist = Actor3.fist("claw", "hold", .7, 2, t)}]]
	var L := [[0, 0, {p = Vector3(.245 * k, 1.33, -.042), f = Vector3(-.12, 1, 0), n = Vector3(0, 0, 1), fist = Actor3.fist("flat", "open", .5 + .5 * Cine.ss(2.35, 2.45, t))}], [3.05, 3.6, {p = C.call(Vector3(-.28 * k, -.46, -.28)), f = D.call(Vector3(.1, .4, -1)), n = D.call(Vector3(.8, -.4, 0)), fist = "relax"}], [6.6, 6.9, {p = C.call(Vector3(-.23 * k, -.34, -.42)) + tr.call(5.0), f = D.call(Vector3(.12, 1, -.35)), n = D.call(Vector3(.2, .3, -1)), fist = Actor3.fist("open", "claw", .4, 2.5 * fear, t)}], [10.9, 11.25, {p = Vector3(.50, .86, -.74), f = Vector3(.3, -.4, -1), n = Vector3(0, -1, 0), fist = "open"}], [11.4, 11.7, {p = Vector3(.20 * k, 1.36, -.044), f = Vector3(-.2, 1, 0), n = Vector3(0, 0, 1), fist = "open"}], [12.95, 13.35, {p = C.call(Vector3(-.17 * k, -.44, -.30)) + tr.call(6.0), f = D.call(Vector3(.3, 1, -.1)), n = D.call(Vector3(.5, .1, 1)), fist = "claw"}]]
	me.pose({hips = hp, hb = b, hand_r = seq(t, R), hand_l = seq(t, L)}); burn.visible = t > T_ARC; burn.transform = me.G[10] * Transform3D(Basis(Vector3.RIGHT, PI / 2 + .12), Vector3(-.0180, -.068, 0))
func detail(_t: float) -> void: ropes.draw(); lead.draw()
func heard() -> Vector3: return wm.G[2].origin
