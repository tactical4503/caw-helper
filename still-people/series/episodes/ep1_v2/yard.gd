extends "res://series/episodes/ep1/maintenance_poc.gd"
## Episode One, second version, 01:11 to 01:20. One take, 216 frames. He is out. It has not stopped work.
var out: Outside9; var dale: Actor3; var water := Wires.new(); var hose := Wires.new(); var F9: Fridge9; var sun: DirectionalLight3D; var win: SpotLight3D; var room: OmniLight3D; var ins: SpotLight3D
const T0 := 71.0; const DALE := Vector3(1.5, -.45, 17.9)
const C4 := [[71, Vector3(8.6, 1.02, 2.3)], [72.0, Vector3(7.1, 1.13, 3.3)], [73.0, Vector3(5.4, 1.15, 3.6)], [74.0, Vector3(4.1, 1.15, 2.9)], [75.2, Vector3(3.05, 1.17, 1.5)], [76.6, Vector3(2.80, 1.18, .92)], [80, Vector3(2.78, 1.18, .82)]]
const Y4 := [[71, 146.0], [71.7, 162.0], [72.7, 156.0], [73.2, 118.0], [73.75, 58.0], [74.3, 24.0], [75.3, 12.0], [76.6, 9.6], [80, 9.4]]
const P4 := [[71, 5.0], [71.8, 0.0], [73, -3.0], [74.3, 1.0], [75.5, 3.5], [76.6, 3.2], [80, 3.0]]
const SHUT := 78.1
func _init() -> void: full = true; frames = 216; Kitchen9.loose = true
func build(w: Node) -> void:
	var n0 := Cine.mats.size(); super.build(w); F9 = Fridge9.new(); H.add_child(F9); layer(H.kit9, 1); layer(F9, 1); for n: Node3D in [lm, lead, glass, burn]: n.visible = false
	for l: Light3D in [kl, kf, ll, tv, tl, arc, fill, palm]: l.light_energy = 0; l.visible = false
	for n: Node3D in [H.kit9.letter, H.kit9.coil, H.kit9.eggs, H.kit9.spat]: n.visible = false
	Cine.ambient(Vector3(.105, .095, .105), Vector3.ZERO, Cine.mats.slice(n0)); var n1 := Cine.mats.size(); out = Outside9.new(); w.add_child(out); layer(out, 64); dale = Actor3.new(Person.new("dale")); w.add_child(dale); dale.position = DALE; layer(dale, 64)
	Cine.ambient(Vector3(.40, .30, .26), Vector3(.12, .12, .15), Cine.mats.slice(n1)); for x: Wires in [hose, water]: var r := Wires.Rope.new(); r.fray = false; r.rad = .016 if x == hose else .022; x.R.append(r); w.add_child(x); x.layers = 64
	water.mat.set_shader_parameter("col", Color("#d8e4e8")); water.mat.set_shader_parameter("amb", Vector3(.7, .7, .75)); hose.mat.set_shader_parameter("col", Color("#2a7a38"))
	sun = DirectionalLight3D.new(); w.add_child(sun); sun.look_at_from_position(Vector3(-14, 7.5, 9), Vector3.ZERO); sun.light_color = Color("#ffc070"); sun.light_energy = 3.1; sun.light_cull_mask = 64 | 8; sun.shadow_enabled = true; sun.shadow_caster_mask = 64; sun.directional_shadow_max_distance = 60; sun.shadow_bias = .06; sun.shadow_normal_bias = 1.5
	cam.far = 400; Kitchen9.yard(w, false); win = Kitchen9.sunlight(w); win.light_cull_mask = 1 | 2; win.shadow_caster_mask = 1 | 2; win.light_energy = 17 # no lamp is on in there: this is all daylight
	room = Cine.omni(w, Vector3(3.3, 1.7, -2.2), "#e0d4c4", .5, 6.5, false); room.light_cull_mask = 1 | 2; ins = Cine.spot(w, Vector3(2.6, 2.0, -1.4), Vector3(1.55, 1.2, -5.5), "#ffd8a0", 2.0, 7, 34); ins.light_cull_mask = 1 | 2; ins.shadow_enabled = false; H.kit9.bulb.albedo_color = Color("#2a2620"); ropes.mat.set_shader_parameter("live", 0.0)
func pose(lt: float, d: float, f: int) -> void:
	var t := lt + T0; var c: Vector3 = Cine.key(t, C4); var y: float = Cine.key(t, Y4); var p: float = Cine.key(t, P4); var go := Gait.dist(C4, t); var v: Vector3 = (Cine.key(t + .04, C4) as Vector3) - (Cine.key(t - .04, C4) as Vector3); var on := clampf(v.length() / .08 / .8, 0, 1); var calm := Cine.ss(72, 78, t)
	c += Vector3(Cine.drift(t * .8, 1) * .008, sin(t * lerpf(6.0, 3.0, calm)) * lerpf(.012, .004, calm), 0); c.y -= .022 * (.5 + .5 * cos(go / .6 * TAU)) * on; y += Cine.drift(t * .8, 2) * lerpf(.9, .25, calm); p += Cine.drift(t * .9, 3) * lerpf(.7, .2, calm)
	cam.position = c; cam.rotation = Vector3(deg_to_rad(p), deg_to_rad(y), deg_to_rad(sin(go / .6 * PI) * .5 * on)); cam.fov = 78 - 43 * Cine.ss(74.2, 76.4, t) - 22 * Cine.ss(71.7, 72.2, t) * (1 - Cine.ss(72.7, 73.3, t))
	# ---- the man across the road does the lawn
	var P := {hips = dale.J[0] + Vector3(.006 * sin(t * .9), -.012, 0), chest = Vector3(2 + sin(t * 1.5) * .6, 0, 0), head = Vector3(4, 0, 0), hand_r = {p = Vector3(.12, .98, -.24), f = Vector3(-.2, -.1, -1), n = Vector3(-1, 0, 0), fist = "grip"}, hand_l = {p = Vector3(-.28, .84, -.05), f = Vector3(0, -.8, -1), n = Vector3(1, 0, 0), fist = "grip"}}; dale.pose(P)
	var W := PackedVector3Array(); var Q := PackedVector3Array(); var nz := Vector3(-.10, .95, -.40); for i in 14: var u := i / 13.0; W.append(DALE + nz + Vector3(-.2 * u + .02 * sin(t * 9 + i), .55 * u - 1.5 * u * u, -1.5 * u))
	for i in 18: var u := i / 17.0; Q.append(DALE + nz.lerp(Vector3(1.9, .03, 1.6), u) + Vector3(.25 * sin(u * 7), -sin(u * PI) * .42, 0))
	water.R[0].p = W; hose.R[0].p = Q; _work(t, d, f); _mine(t, c, y, go, on)
	mat.set_shader_parameter("black", 0.0); mat.set_shader_parameter("gain", 1.15 + 2.6 * pow(1 - Cine.ss(71, 72.0, t), 2.0))
func _work(t: float, d: float, f: int) -> void: # the seal, then the door
	var open: float = Cine.key(t, [[71, .62], [77.5, .62], [SHUT, 0.0, "ease"], [80, 0.0]]); F9.up.rotation.y = open; var ub := F9.up.global_basis; var up := F9.up.global_transform; var press := Cine.ss(77.4, 77.7, t)
	var hip := Vector3(2.30, 0, -4.66); var hb := Basis(Vector3.UP, deg_to_rad(26)); var lean: float = Cine.key(t, [[71, 34.0], [75.4, 32.0], [77.1, 40.0], [77.6, 34.0], [SHUT, 40.0], [79, 33.0], [80, 32.0]]); var Pz := {hips = hip + Vector3(0, wm.J[0].y - .10, 0) + hb * Vector3(.01 * sin(t * 1.2), 0, -.05 * press), hb = hb * Actor3.eul(Vector3(-lean * .3, 0, 0)), spine = Vector3(lean * .45, 0, 0), chest = Vector3(lean * .45, 0, 0), neck = Vector3(lean * .3, 0, 0), foot_l = {p = hip + hb * Vector3(-.30, wm.J[13].y, .0), b = hb}, foot_r = {p = hip + hb * Vector3(.30, wm.J[13].y, .16), b = hb}}
	var run: float = Cine.key(t, [[71, 1.70], [73.5, 1.70], [74.9, 1.70], [77.0, 1.28], [80, 1.28]]); var edge := up * Vector3(-.735, run, .02); var look := edge.lerp(up * Vector3(-.5, 1.5, .06), press) - wm.G[4].origin; Pz.head_b = Basis(Vector3.UP, atan2(-look.x, -look.z)) * Basis(Vector3.RIGHT, clampf(atan2(look.y, Vector2(look.x, look.z).length()), -.6, .1)) * Basis(Vector3.BACK, deg_to_rad(-9.0))
	var flat := {p = up * Vector3(-.50, 1.50, .085), f = ub * Vector3(-.2, 1, 0), n = ub * Vector3(0, 0, -1), pole = Vector3(.6, -1, .4), fist = "flat"}
	Pz.hand_l = seq(t, [[0, 0, {p = edge + ub * Vector3(-.045, -.10, .03), f = ub * Vector3(.35, 1, -.15), n = ub * Vector3(1, 0, -.1), pole = Vector3(-.6, -1, .5), fist = "pinch"}], [77.1, 77.5, flat], [78.9, 79.6, {p = hip + hb * Vector3(-.60, .98, -.16), f = hb * Vector3(.1, -1, -.25), n = hb * Vector3(1, 0, 0), pole = hb * Vector3(-1, -.2, .5), fist = "relax"}]])
	Pz.hand_r = {p = up * Vector3(-.05, 1.55, .10), f = ub * Vector3(-.6, .8, 0), n = ub * Vector3(0, 0, -1), pole = Vector3(1, -.8, .4), fist = "flat"}; wm.pose(Pz); wm.pose(Pz)
	var roots := []; for h: Array in wb.hair: var o: Vector3 = wm.G[4].basis * (h[1] as Vector3); roots.append([wm.G[4] * (h[0] as Vector3), o.lerp(Vector3(o.x * .35, -1, o.z * .35), .85).normalized()]) # there is no power in the house
	for h: Array in wb.trail: roots.append([wm.G[h[0]] * (h[1] as Vector3), (wm.G[h[0]].basis * (h[2] as Vector3)).lerp(Vector3.DOWN, .8).normalized()])
	roots.append([wm.G[10] * wb.box_at, wm.G[10].basis * Vector3(0, -1, 0)]); ropes.balls = Wireman.balls(wm); if f == 0: ropes.hang(roots, Vector3(.3, 0, 1)); for i in 40: ropes.step(roots, d, 3)
	ropes.step(roots, d, 5)
func _mine(t: float, c: Vector3, y: float, go: float, on: float) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(y)); var el := me.bb.head_c + Vector3(0, .02, -.02) - me.J[0]; var hp := c - b * el + b * Vector3(0, 0, .05); var g := Vector3(hp.x, -.45, hp.z); var up := Cine.ss(72.0, 72.5, t) * (1 - Cine.ss(73.0, 73.6, t))
	var side := func(s: int) -> Dictionary: return {p = g + b * Vector3(s * .27, .92, -.06 + sin(go / .6 * PI) * -s * .13 * on), f = b * Vector3(0, -1, -.2), n = b * Vector3(-s, 0, 0), fist = "relax"}
	me.pose({hips = hp, hb = b, hand_l = side.call(-1), hand_r = mixh(side.call(1), {p = cam.transform * Vector3(.10, -.27, -.32), f = cam.basis * Vector3(-.45, .9, -.1), n = cam.basis * Vector3(-.4, .1, 1), fist = "hold"}, up), foot_l = Gait.foot(g, b, -1, me.J[13].y, go, .6, .10, on), foot_r = Gait.foot(g, b, 1, me.J[13].y, go, .6, .10, on)})
func detail(_t: float) -> void: ropes.draw(); water.draw(); hose.draw()
func heard() -> Vector3: return wm.G[2].origin
