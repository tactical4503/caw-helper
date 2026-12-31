class_name CharacterModel
extends Node3D
## Visual body: one skinned mesh, one draw call, one projected-shadow draw call. Animation is driven here, gameplay never is.
const IDLES := {plain = "", polite = "talk", curious = "peer", restless = "tend", stern = ""}
signal footstep(strength: float)
var recipe := {}
var human_shadow := {}                 # optional recipe: the shadow this body *really* casts
var sk := Skeleton3D.new(); var mi := MeshInstance3D.new(); var sh := MeshInstance3D.new(); var mat: ShaderMaterial; var shmat := ShaderMaterial.new()
var joints: Array[Vector3] = []; var bb: BodyBuilder
var held_r: MeshInstance3D; var held_l: MeshInstance3D; var at_r := BoneAttachment3D.new(); var at_l := BoneAttachment3D.new()
# animation inputs
var speed := 0.0; var move := Vector2(0, 1); var crouch := 0.0; var lean := 0.0; var look := Vector2.ZERO; var persona := "plain"; var step_rate := 0; var talking := 0.0
var clip := ""; var clip_t := 0.0; var clip_rate := 1.0; var base_clip := ""; var _base_last := "peer"; var base_t := 0.0; var tris := 0
var _ph := 0.0; var _time := randf() * 10.0; var _acc := 0.0; var _crouch := 0.0; var _spd := 0.0; var _mv := Vector2(0, 1); var _side := 0; var _cw := 0.0; var _tail := Vector2.ZERO; var _lastp := Vector3.ZERO; var _bw := 0.0
var zone := "out"; var _light_t := 0.0; var _lp: Array = []; var _lc: Array = []; var _la := Vector3.ONE * .3; var external_light := false; var unscaled := Vector3.ONE
var _rest: Array[Quaternion] = []
func _init() -> void:
	mat = Lib.new_actor_mat(); shmat.shader = Lib.sh_shadow; add_child(sk); sk.add_child(mi); sk.add_child(sh); mi.skeleton = NodePath(".."); sh.skeleton = NodePath(".."); mi.material_override = mat; sh.material_override = shmat; sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in BodyBuilder.BONES: sk.add_bone(BodyBuilder.NAMES[i])
	for i in BodyBuilder.BONES: sk.set_bone_parent(i, BodyBuilder.PARENT[i])
	at_r.bone_name = "hand_r"; at_l.bone_name = "hand_l"; sk.add_child(at_r); sk.add_child(at_l)
## Bodies sewn ahead of time, on another thread, for people the town keeps bringing back: id -> {bb, mesh, joints, tris}
static var made := {}; static var lock := Mutex.new()
static func sew(r: Dictionary) -> Dictionary:
	lock.lock(); var b := BodyBuilder.new(r); var o: Dictionary = b.build(); lock.unlock(); o.bb = b; return o
static var reg := Mutex.new()
static func have(k: String) -> Dictionary: reg.lock(); var o: Dictionary = made.get(k, {}); reg.unlock(); return o
static func keep(r: Dictionary) -> Dictionary: # the same person is only sewn once; change one stitch and they are somebody else
	if not r.has("_key"): return sew(r)
	var h := r.hash(); var o := have(r._key); if o.get("h", 0) == h: return o
	o = sew(r); o.h = h; reg.lock(); made[r._key] = o; reg.unlock(); return o
func set_recipe(r: Dictionary) -> void:
	recipe = r; var o: Dictionary = keep(r); bb = o.bb; joints = o.joints; tris = o.tris; persona = r.get("persona", {}).get("move", "plain")
	for i in BodyBuilder.BONES: var p: int = BodyBuilder.PARENT[i]; sk.set_bone_rest(i, Transform3D(Basis.IDENTITY, joints[i] - (joints[p] if p >= 0 else Vector3.ZERO)))
	sk.reset_bone_poses(); var skin := sk.create_skin_from_rest_transforms(); whole = o.mesh; slim = o.get("far", o.mesh); mi.mesh = slim if is_far else whole; mi.skin = skin
	if human_shadow.is_empty(): sh.mesh = slim; sh.skin = skin
	else: var h = sew(human_shadow); sh.mesh = h.mesh; sh.skin = skin
	kind = r.get("persona", {}).get("kind", "human"); nature = r.get("persona", {}).get("nature", "plain"); _sd = float(absi(str(r.get("name", "")).hash()) % 628) / 100.0; if o.has("reach"): reach = o.reach
	else: _measure(); o.reach = reach
	_seat(held_r, false); _seat(held_l, true); _acc = 1.0; animate(0.0)
var whole: ArrayMesh; var slim: ArrayMesh; var is_far := false; var can_far := false
func distant(x: bool) -> void: # seen from across the road: fewer triangles, the same person
	if x == is_far: return
	is_far = x; if whole: mi.mesh = slim if x else whole
func bounds() -> AABB: return mi.mesh.get_aabb() if mi.mesh else AABB()
func height() -> float: return joints[4].y + .25 * bb.hs if bb else 1.75
func set_held(id: String, left := false, p := {}) -> void:
	var a := at_l if left else at_r; for c in a.get_children(): c.queue_free()
	var m: MeshInstance3D = null
	if id != "": m = MeshInstance3D.new(); m.mesh = gear_mesh(id, p); m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.add_child(m); _seat(m, left)
	if left: held_l = m
	else: held_r = m
## the grip runs through the closed fist, whatever size the hand is
func _seat(m: Node3D, left: bool) -> void:
	if m == null: return
	m.rotation_degrees = Vector3(-82, 0, 0); if bb: var g = bb.finger(-1 if left else 1, 1); m.position = Vector3((1.0 if left else -1.0) * (g.th + .016), -.082 * g.q - g.len * .2, -.004)
static func gear_mesh(id: String, p := {}) -> ArrayMesh:
	var g = BodyBuilder.new(Recipe.blank()); g._gear(id, p, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false, 0); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = g.V; a[Mesh.ARRAY_NORMAL] = g.N; a[Mesh.ARRAY_TEX_UV] = g.U; a[Mesh.ARRAY_TEX_UV2] = g.U2; a[Mesh.ARRAY_COLOR] = g.C; a[Mesh.ARRAY_CUSTOM0] = g.C0; a[Mesh.ARRAY_CUSTOM1] = g.C1; a[Mesh.ARRAY_CUSTOM2] = g.C2
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, BodyBuilder.FMT); return m
## the head by itself, for people who can put theirs down; and everybody else's idea of the rest
func only_head() -> void: mi.mesh = _part(true); whole = mi.mesh; slim = mi.mesh; sh.visible = false; can_far = false
var _none: ArrayMesh; var _kept: Array = []
func nohead(x: bool) -> void:
	if x == (_kept.size() > 0) or whole == null: return
	if x: _kept = [whole, slim]; whole = _part(false); slim = whole
	else: whole = _kept[0]; slim = _kept[1]; _kept = []
	mi.mesh = slim if is_far else whole
func _part(head: bool) -> ArrayMesh:
	var a := whole.surface_get_arrays(0); var B: PackedInt32Array = a[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var n: int = B.size() / (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(); var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())); var o := PackedInt32Array(); var up := [3, 4, 17]
	for i in range(0, ix.size(), 3):
		var w := 0.0; for j in n: if B[ix[i] * n + j] in up: w += W[ix[i] * n + j]
		if (w > .5) == head: o.append_array([ix[i], ix[i + 1], ix[i + 2]])
	a[Mesh.ARRAY_INDEX] = o; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, BodyBuilder.FMT); m.custom_aabb = whole.custom_aabb; return m
var _off := ""
func set_held2(id: String) -> void: if id != _off: _off = id; set_held(id, true)
func play(c: String, rate := 1.0) -> void: clip = c; clip_t = 0.0; clip_rate = rate; _acc = 1.0
func stop() -> void: clip = ""
func set_base(c: String) -> void:
	if c != "": _base_last = c
	if base_clip != c: base_clip = c; base_t = 0.0 if c != "" else base_t
func hand_pos() -> Vector3: return at_r.global_position
func head_pos() -> Vector3: return global_position + Vector3(0, (joints[4].y if joints.size() else 1.55) * (1 - .32 * _crouch) + .1, 0)
func set_flash(c: Color) -> void: mat.set_shader_parameter("flash", c)
var _fade := 0.0; var _veil := 0.0
func set_fade(f: float) -> void: _fade = f; mat.set_shader_parameter("fade", maxf(_fade, _veil)); sh.visible = f < .9
## thinned out because they are standing between you and yourself
func veil(x: float) -> void: if not is_equal_approx(x, _veil): _veil = x; mat.set_shader_parameter("fade", maxf(_fade, _veil))
## how far they reach, hats, horns and shoulders included: [top, half the shoulders, half the head]
var reach := Vector3(1.78, .3, .14)
func _measure() -> void: var q := FitStage.span(bb); reach = Vector3(q.top, q.w, q.hw)
func light(d: float) -> void:
	if external_light: return
	_light_t -= d
	if _light_t <= 0.0 or _lp.is_empty():
		_light_t = .12; if can_far: var cm := get_viewport().get_camera_3d(); if cm: distant(cm.global_position.distance_squared_to(global_position) > (180.0 if is_far else 240.0))
		var g = LightField.gather(global_position + Vector3.UP * 1.1, zone)
		if _lp.is_empty(): _lp = g.pos; _lc = g.col; _la = g.amb
		_tgt = g
	var k := clampf(d * 7, 0, 1); var tp: Array = _tgt.pos; var tc: Array = _tgt.col
	for i in 4: _lp[i] = tp[i]; _lc[i] = (_lc[i] as Vector3).lerp(tc[i], k)
	_la = _la.lerp(_tgt.amb, k); apply_light(_lp, _lc, _la)
var rim := .05; var _tgt := {}
func apply_light(p: Array, c: Array, a: Vector3) -> void: mat.set_shader_parameter("l_pos", PackedVector3Array(p)); mat.set_shader_parameter("l_col", PackedVector3Array(c)); mat.set_shader_parameter("amb", a + Vector3.ONE * rim)
var _blink := randf_range(1, 5)
func _process(d: float) -> void:
	if not Clockwork.on: _frame(d); return
	var u := Time.get_ticks_usec(); _frame(d); Clockwork.add("model", u)
func _frame(d: float) -> void:
	_blink -= d; if _blink < 0: mat.set_shader_parameter("blink", 1.0 if _blink > -.11 else 0.0); if _blink < -.11: _blink = randf_range(1.6, 6.5) * (.4 if persona == "nervous" else 1.0)
	light(d); shmat.set_shader_parameter("ground", global_position.y); animate(d)
func animate(d: float) -> void:
	_time += d; _spd = lerpf(_spd, speed, minf(1, d * 10)); _crouch = lerpf(_crouch, crouch, minf(1, d * 9)); _mv = _mv.lerp(move, minf(1, d * 9)); if clip != "": clip_t += d * clip_rate
	if base_clip != "": base_t += d
	_bw = move_toward(_bw, 1.0 if base_clip != "" and speed < .1 else 0.0, d * 5); _acc += d
	if joints.is_empty(): return
	var stride := _stride(); var before := _ph; _ph = fposmod(_ph + d * _spd / maxf(stride * 2, .2), 1.0)
	if _spd > .25 and ((before < .5) != (_ph < .5)): footstep.emit(clampf(_spd / 5.0, .15, 1.0))
	if step_rate > 0 and _acc < 1.0 / step_rate: return
	_acc = 0.0; _pose(stride)
func _stride() -> float: return clampf(.42 + _spd * .13, .35, 1.15) * (bb.leg / .86 if bb else 1.0) * (1 - .25 * _crouch) * .5 * 2
func _ik(fwd: float, down: float) -> Vector2: # thigh, shin X rotation
	var a = bb.thigh_len; var b = bb.shin_len; var q := clampf(sqrt(fwd * fwd + down * down), absf(a - b) + .02, (a + b) * .999); var base := atan2(fwd, down); var t := acos(clampf((a * a + q * q - b * b) / (2 * a * q), -1, 1)); var kn := PI - acos(clampf((a * a + b * b - q * q) / (2 * a * b), -1, 1)); return Vector2(base + t, -kn)
func _pose(stride: float) -> void:
	var e: Array[Vector3] = []; e.resize(19); var mv := _mv.normalized() if _mv.length() > .05 else Vector2(0, 1); var run := smoothstep(2.6, 5.2, _spd); var go := smoothstep(.05, .7, _spd); var fat: float = bb.b("fat"); var per := persona
	var wid := maxf(bb.torso_w(.6) + bb.arm_r(.6) - bb.joint[8].x + (.03 if bb.slot("outer").get("id", "") != "" else .01), 0); var splay := rad_to_deg(atan2(wid, bb.up_len)) + 6.0
	var hip: float = -.0 - .30 * _crouch * bb.leg - .02 * go - .05 * run; var bob := absf(sin(_ph * TAU)) * (.022 + .03 * run) * go; hip += bob; var sway := sin(_ph * TAU) * (.018 + .02 * maxf(fat, 0)) * go * (1 - run * .5)
	var tw := sin(_ph * TAU) * lerpf(5, 11, run) * go
	e[0] = Vector3(0, tw * mv.y, -sway * 60); e[1] = Vector3(4 * go + 11 * run + 20 * _crouch, -tw * .7, 0); e[2] = Vector3(2 * run + 16 * _crouch + 9 * bb.b("hunch") + sin(_time * 1.7) * .9, -tw * .9, 0); e[3] = Vector3(-8 * _crouch - 5 * bb.b("hunch"), 0, 0); e[4] = Vector3(-(e[1].x + e[2].x) * .62 + sin(_time * .9) * 1.2, tw * .5, 0)
	var br := sin(_time * 1.7) * 1.2
	for s in [-1, 1]:
		var o := 0 if s < 0 else 3; var ph := fposmod(_ph + (0.0 if s < 0 else .5), 1.0); var sw := sin(ph * TAU)
		var fz: float; var lift := 0.0
		if ph < .5: fz = lerpf(.5, -.5, ph * 2) # planted
		else: var u := (ph - .5) * 2; fz = lerpf(-.5, .5, u * u * (3 - 2 * u)); lift = sin(u * PI) * lerpf(.07, .2, run) * (1 + .5 * _crouch)
		var span := stride * go * (1 - .15 * absf(mv.x)); var fwd = fz * span * mv.y + (.06 * _crouch * -s); var side := fz * span * .55 * mv.x; if per == "limping" and s > 0: lift *= .3; fwd *= .7
		var q := _ik(fwd, bb.leg + hip - lift * go); var ab := maxf(bb.leg_r(.15) - absf(bb.joint[14].x) + .012, 0) * 40; e[11 + o] = Vector3(rad_to_deg(q.x), -s * 8 * _crouch, s * (3 + ab + 9 * _crouch) + rad_to_deg(atan2(side, bb.leg)) - rad_to_deg(sway * .5)); e[12 + o] = Vector3(rad_to_deg(q.y), 0, 0); e[13 + o] = Vector3(-(e[11 + o].x + e[12 + o].x) - (22 * lift / .2 * go) - e[0].x, 0, -e[11 + o].z)
		var a := -sw * lerpf(20, 46, run) * go * mv.y * (-1.0 if false else 1.0); e[5 + o] = Vector3(a + 14 * _crouch + 6 * run - e[2].x * .3, 0, s * (splay + br + 4 * run)); e[6 + o] = Vector3(12 + lerpf(8, 66, run) * go + 26 * _crouch + maxf(a, 0) * .35, 0, -s * splay * .55); e[7 + o] = Vector3(0, 0, 0)
	match per:
		"elegant": e[2].x -= 6; e[4].x += 3; e[1].y += tw * .4; e[7].x = 14; e[10].x = 14; e[10].z = 16; if go < .5 and fmod(_time, 9) < 1.4: e[8] = Vector3(30, 0, -12); e[9] = Vector3(92, 0, 0)
		"nervous": e[2].x += 7; e[4].y += (sin(_time * 1.3) + sin(_time * 3.7)) * 9; e[5].x += 22; e[6].x += 50; if fmod(_time, 6) < 1.0: e[9] = Vector3(120, 0, -10); e[8] = Vector3(60, 0, -14)
		"exhausted": e[1].x += 7; e[2].x += 10; e[4].x += 9; e[5].x -= 4; e[8].x -= 4; e[4].z = sin(_time * .7) * 6
		"heavy": e[0].z *= 1.9; e[2].z = sway * 90; e[5].z -= 5; e[8].z += 5; e[1].y *= 1.5
		"rigid": for i in [1, 2]: e[i].y = 0; e[5].x *= .35; e[8].x *= .35; e[6].x = 8; e[9].x = 8; e[4].y = roundf(sin(_time * .8) * 1.4) * 14
		"limping": e[2].z = sin(_ph * TAU) * 6 * go; e[0].z += 4 * go
	_stand(e, (1 - go) * (1 - _crouch)); hip += _hp.y; sway += _hp.x
	e[2].z += -lean * 20; e[1].z += -lean * 14; e[4].z += lean * 22; e[4].x += look.x * .6; e[2].x += look.x * .25; e[4].y += look.y
	e[2].z += 7 * bb.b("tilt"); e[4].z += 9 * bb.b("head_tilt") - 5 * bb.b("tilt")
	e[17].x = -talking * (6 + 12 * absf(sin(_time * 13)))
	var hp := Vector3(sway, hip, 0); if _bw > 0: hp = _layer(e, _base_last, base_t, _bw, hp)
	if clip != "":
		var ln: float = Clips.D[clip].len; if clip_t > ln and not Clips.D[clip].get("hold", false) and not Clips.D[clip].get("loop", false): clip = ""
		else: hp = _layer(e, clip, clip_t, 1.0, hp)
	var vel := (global_position - _lastp) if is_inside_tree() else Vector3.ZERO; _lastp = global_position if is_inside_tree() else Vector3.ZERO; var lv := global_transform.basis.inverse() * vel if is_inside_tree() else Vector3.ZERO; _tail = _tail.lerp(Vector2(clampf(lv.z * 120, -14, 14), clampf(lv.x * 120, -14, 14)), .3); e[18] = Vector3(_tail.x, 0, _tail.y) + Vector3(0, 0, fposmod(_time * 90, 360) if bb.slot("back").get("id", "") == "acc_windkey" else 0.0)
	for i in 19: sk.set_bone_pose_rotation(i, Quaternion.from_euler(Vector3(deg_to_rad(e[i].x if i > 4 or i == 0 else -e[i].x), deg_to_rad(e[i].y), deg_to_rad(e[i].z))))
	sk.set_bone_pose_position(0, joints[0] + hp); _fingers()
# ---- hands. Each pose: four fingers [knuckle, middle joint], then the thumb [across the palm, back, tip], then spread.
const HANDS := {relax = [[12, 20], [17, 26], [22, 32], [27, 36], [10, -6, 12], 2.0], fist = [[80, 98], [84, 100], [86, 100], [88, 98], [58, 34, 34], 0.0], grip = [[62, 84], [66, 86], [70, 86], [74, 84], [46, 20, 30], 0.0], open = [[-6, 6], [-8, 6], [-6, 8], [-4, 10], [-4, -34, 4], 9.0], flat = [[2, 4], [2, 4], [2, 4], [4, 6], [4, -8, 4], 1.0], point = [[-4, 3], [82, 96], [86, 98], [88, 96], [52, 30, 30], 0.0], pinch = [[46, 44], [50, 46], [70, 72], [76, 74], [40, 4, 14], 0.0], hook = [[28, 72], [30, 74], [32, 74], [34, 72], [10, -10, 20], 1.0], claw = [[18, 66], [14, 70], [16, 70], [22, 68], [12, -30, 40], 12.0], hold = [[34, 46], [36, 48], [38, 50], [42, 52], [32, 8, 22], 2.0]}
const CLIP_HANDS := {phone = ["grip", ""], hush = ["flat", "flat"], hushed = ["claw", "claw"], write = ["pinch", "flat"], bowl = ["hold", "open"], mantle = ["hook", "hook"], sit = ["flat", "flat"], kneel = ["open", "flat"], down = ["relax", "open"], hit_f = ["open", "open"], hit_b = ["open", "open"], stagger = ["claw", "claw"], use = ["pinch", ""], tend = ["pinch", "hold"], dodge = ["fist", "fist"], aim = ["", "hold"], shoot = ["", "open"], bell_sweep = ["claw", "claw"], bell_toll = ["claw", "claw"], bell_roll = ["claw", "claw"], coat_swing = ["open", "open"], coat_slam = ["open", "open"], light1 = ["fist", "fist"], light2 = ["fist", "fist"], light3 = ["fist", "fist"], heavy = ["fist", "fist"], charge = ["fist", "fist"], block = ["fist", "open"], blockhit = ["fist", "open"], parry = ["fist", "open"]}
var hand_r := ""; var hand_l := ""        # a scene can ask for a pose by name
var _hv := PackedFloat32Array(); var near := true
func hand_pose(left: bool) -> String:
	var q := hand_l if left else hand_r; if q != "": return q
	if (held_l if left else held_r) != null: return "grip"
	var c := clip if clip != "" else (base_clip if _bw > .4 else "")
	if c == "throw": return "pinch" if left and clip_t < .2 else ("open" if left else "relax")
	if c == "talk": return "open" if not left and fmod(_time, 2.6) < 1.5 else "relax"
	var h: String = CLIP_HANDS.get(c, ["", ""])[1 if left else 0]; if h != "": return h
	if persona == "rigid": return "flat"
	return "hold" if _spd > 3.6 else "relax"
func _fingers() -> void:
	if not near: return
	if _hv.size() != 24: _hv.resize(24); _hv.fill(8)
	var fid := persona == "nervous" and _spd < 1.0
	for h in 2:
		var s := -1.0 if h == 0 else 1.0; var P: Array = HANDS[hand_pose(h == 0)]; var b0 = BodyBuilder.FIN + h * 10; var o := h * 12
		for i in 4:
			var wob := sin(_time * 1.3 + i * .7 + h * 2) * 2.0 + (maxf(sin(_time * 9 + i * 1.4), 0) * 26 if fid else 0.0)
			for j in 2: _hv[o + i * 2 + j] = lerpf(_hv[o + i * 2 + j], P[i][j] + wob * (1 if P[i][0] < 40 else 0), .3)
			sk.set_bone_pose_rotation(b0 + i * 2, Quaternion.from_euler(Vector3(deg_to_rad((1.5 - i) * _hv[o + 11]), 0, deg_to_rad(-s * _hv[o + i * 2])))); sk.set_bone_pose_rotation(b0 + i * 2 + 1, Quaternion(Vector3.BACK, deg_to_rad(-s * _hv[o + i * 2 + 1])))
		for j in 3: _hv[o + 8 + j] = lerpf(_hv[o + 8 + j], P[4][j], .3)
		_hv[o + 11] = lerpf(_hv[o + 11], P[5], .3)
		sk.set_bone_pose_rotation(b0 + 8, Quaternion.from_euler(Vector3(deg_to_rad(-_hv[o + 9]), 0, deg_to_rad(-s * _hv[o + 8])))); sk.set_bone_pose_rotation(b0 + 9, Quaternion.from_euler(Vector3(deg_to_rad(-_hv[o + 9] * .6), 0, deg_to_rad(-s * _hv[o + 10]))))
## Standing still, which nobody does. Weight goes from one leg to the other, the shoulders answer the hips, the elbows are never quite straight.
var kind := "human"; var nature := "plain"; var _sd := 0.0; var _hp := Vector2.ZERO
func _stand(e: Array[Vector3], k: float) -> void:
	_hp = Vector2.ZERO; if k <= .01: return
	var t := _time + _sd * 3; var w := 0.0; var toe := 9.0
	match kind:
		"animatronic": # holds, then a motor runs
			var c := floorf(t / 2.3); var u := smoothstep(0, .22, fposmod(t, 2.3) / 2.3); var r0 := sin(c * 12.9 + _sd); var r1 := sin((c + 1) * 12.9 + _sd); var tn := lerpf(r0, r1, u); var tick := (1.0 if u > .9 and fposmod(t, 2.3) < .62 else 0.0) * sin(t * 60) * 1.4
			e[4] += Vector3(-3, tn * 24 + tick, 0) * k; e[2].y += tn * 7 * k; e[5] += Vector3(10, 0, 4) * k; e[6].x += 30 * k; e[8] += Vector3(4, 0, -4) * k; e[9].x += (12 + tn * 9) * k; e[1].x -= 2 * k; _hp = Vector2(0, -.006) * k; toe = 3
		"doll", "plush": # nobody is holding them up very hard
			var u2 := fposmod(t * .11, 1.0); var sag := smoothstep(0, .88, u2) * (1 - smoothstep(.9, .95, u2)); e[4] += Vector3(7 + 7 * sag, 4, 9 + 13 * sag) * k; e[2] += Vector3(4 + 4 * sag, 0, 4 + 3 * sag) * k; e[1].z -= 3 * k; e[5] += Vector3(5, 0, -9) * k; e[8] += Vector3(-2, 0, 13 - 4 * sag) * k; e[6].x -= 7 * k; e[9].x -= 5 * k; _hp = Vector2(.012, -.012 - .012 * sag) * k; toe = -11
		"apparition", "dream": # the body arrives a little after they do
			_hp = Vector2(sin(t * .5) * .02, .02 + sin(t * .9) * .016) * k; e[5] += Vector3(-9 + sin(t * .7) * 4, 0, -5) * k; e[8] += Vector3(-9 + sin(t * .7 + 1) * 4, 0, 5) * k; e[6].x += 6 * k; e[9].x += 9 * k; e[2].x += (4 + sin(t * .6) * 2) * k; e[4] += Vector3(5 + sin(t * .43) * 4, sin(t * .31) * 8, 3) * k; e[13].x -= 26 * k; e[16].x -= 20 * k; e[12].x -= 8 * k; toe = 2
		_:
			var pace: float = {restless = .75, stern = .16, polite = .3}.get(nature, .38); w = clampf(sin(t * pace) * 2.6, -1, 1); var big_: float = {stern = .35, polite = .6}.get(nature, 1.0); w *= big_
			_hp = Vector2(w * .026, -.012 - .004 * absf(w)) * k; e[0].z -= w * 3.4 * k; e[0].y += w * 4 * k; e[1].z += w * 2.4 * k; e[2].z += w * 3.0 * k; e[2].y -= w * 4 * k; e[4].z -= w * 2.0 * k; e[4].y += (sin(t * .47) * 6 + maxf(sin(t * .19) - .6, 0) * 40) * k; e[2].x += sin(t * 1.35) * .8 * k
			e[5].x += (3 - w * 5) * k; e[8].x += (2 + w * 5) * k; e[6].x += (7 + maxf(-w, 0) * 13) * k; e[9].x += (6 + maxf(w, 0) * 13) * k; toe = 9 + (3.0 if nature == "stern" else 0.0)
			match nature:
				"stern": e[2].x -= 5 * k; e[4].x += 2 * k; e[5].z -= 3 * k; e[8].z += 3 * k
				"polite": e[5] += Vector3(19, 0, 7) * k; e[8] += Vector3(19, 0, -7) * k; e[6].x += 40 * k; e[9].x += 42 * k; e[4].x -= 3 * k
				"curious": e[4].z += sin(t * .33) * 9 * k; e[2].x += 3 * k; e[4].x -= 2 * k
				"restless": e[9].x += maxf(sin(t * 2.1), 0) * 16 * k; e[5].x += sin(t * 1.2) * 4 * k
	# the feet stay where they are while the hips go
	var side := rad_to_deg(atan(_hp.x / bb.leg)); for o: int in [0, 3]: var s := -1.0 if o == 0 else 1.0; var free := clampf(-w * s, 0, 1) * k; e[11 + o].z += -side + (3.4 * w if kind not in ["animatronic", "doll", "plush", "apparition", "dream"] else 0.0) * k + s * 1.5 * k; e[11 + o].y += -s * toe * k - e[0].y * .8; e[11 + o].x += 9 * free; e[12 + o].x -= 15 * free; e[13 + o].x += 6 * free
func _layer(e: Array[Vector3], c: String, t: float, w0: float, hp: Vector3) -> Vector3:
	var p := Clips.sample(c, t); var w: float = p._w * w0; var full: bool = Clips.D[c].get("full", false); var LL = bb.leg
	for q: String in p:
		if q == "hy": hp.y = hp.y * (1 - w if full else 1.0) + p[q] * LL * w; continue
		if q == "hz": hp.z += p[q] * w; continue
		if q == "_w": continue
		var i: int = Clips.BONE[q]; if i >= 11 and not full: continue
		var v: Vector3 = p[q]; if i in [5, 8]: v.z += e[i].z * .35
		e[i] = e[i].lerp(v, w)
	if full: for i in [13, 16]: e[i] = Vector3(-(e[i - 2].x + e[i - 1].x) * .5, 0, 0) if c != "down" else Vector3(-20, 0, 0)
	elif p.has("hy"): # keep feet planted when a clip drops the hips
		for s in [0, 3]: var q := _ik(tan(deg_to_rad(e[11 + s].x + e[12 + s].x * .5)) * .1 + (.16 if s == 0 else -.12) * w, LL + hp.y); e[11 + s].x = lerpf(e[11 + s].x, rad_to_deg(q.x), w); e[12 + s].x = lerpf(e[12 + s].x, rad_to_deg(q.y), w); e[13 + s].x = -(e[11 + s].x + e[12 + s].x)
	return hp
