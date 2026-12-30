class_name Actor3
extends Node3D
## A game character posed by hand: same recipe, same mesh, same 39 bones, but driven by targets instead of clips. World space in, bones out.
## Rest pose faces -Z with every bone unrotated; limbs hang along -Y. s = -1 left, 1 right.
var sk := Skeleton3D.new(); var mi := MeshInstance3D.new(); var mat: ShaderMaterial; var bb: BodyBuilder; var J: Array[Vector3] = []; var G: Array[Transform3D] = []
func _init(builder: BodyBuilder) -> void:
	mat = Cine.actor_mat(); add_child(sk); sk.add_child(mi); mi.skeleton = NodePath(".."); mi.material_override = mat; mi.extra_cull_margin = 16.0
	for i in BodyBuilder.BONES: sk.add_bone(BodyBuilder.NAMES[i])
	for i in BodyBuilder.BONES: sk.set_bone_parent(i, BodyBuilder.PARENT[i])
	bb = builder; var o := bb.build(); J = o.joints; mi.mesh = o.mesh
	for i in BodyBuilder.BONES: var p: int = BodyBuilder.PARENT[i]; sk.set_bone_rest(i, Transform3D(Basis.IDENTITY, J[i] - (J[p] if p >= 0 else Vector3.ZERO)))
	sk.reset_bone_poses(); mi.skin = sk.create_skin_from_rest_transforms(); G.resize(BodyBuilder.BONES); for i in BodyBuilder.BONES: G[i] = Transform3D(Basis.IDENTITY, J[i])
func rel(i: int) -> Vector3: var p: int = BodyBuilder.PARENT[i]; return J[i] - (J[p] if p >= 0 else Vector3.ZERO)
func at(i: int) -> Vector3: return G[BodyBuilder.PARENT[i]] * rel(i)
func bone(i: int, b: Basis) -> void: G[i] = Transform3D(b, at(i))
static func eul(v: Vector3) -> Basis: return Basis.from_euler(Vector3(deg_to_rad(v.x), deg_to_rad(v.y), deg_to_rad(v.z)))
## basis whose -Y runs along d, with x as near to the wanted side as possible
static func along(d: Vector3, x: Vector3) -> Basis: var y := -d.normalized(); x = (x - y * x.dot(y)).normalized(); return Basis(x, y, x.cross(y))
## p: hips Vector3, hb Basis, spine/chest/neck/head = euler degrees relative to parent (X+ leans forward), or head_b = world Basis
## hand_l/r: {p, f fingers dir, n palm normal, pole, fist: Array|String}, foot_l/r: {p ankle, b Basis, pole}
func pose(p: Dictionary) -> void: # targets are in this node's parent space when it is unrotated and at the origin
	G[0] = Transform3D(p.get("hb", Basis.IDENTITY), p.hips); var fl := Vector3(-1, 1, 1)
	bone(1, G[0].basis * eul(p.get("spine", Vector3.ZERO) * fl)); bone(2, G[1].basis * eul(p.get("chest", Vector3.ZERO) * fl)); bone(3, G[2].basis * eul(p.get("neck", Vector3.ZERO) * fl))
	bone(4, p.head_b if p.has("head_b") else G[3].basis * eul(p.get("head", Vector3.ZERO) * fl)); bone(17, G[4].basis * eul(Vector3(p.get("jaw", 0.0), 0, 0))); bone(18, G[2].basis)
	for s: int in [-1, 1]:
		var o := 0 if s < 0 else 3; var h: Dictionary = p.get("hand_l" if s < 0 else "hand_r", {}); var sh := at(5 + o); if p.has("shrug"): sh += G[2].basis * (p.shrug * Vector3(s, 1, 1))
		if h.is_empty(): h = {p = sh + G[2].basis * Vector3(s * .14, -(bb.up_len + bb.fore_len) * .96, -.06), f = G[2].basis * Vector3(0, -1, -.1), n = G[2].basis * Vector3(-s, 0, 0)}
		var T: Vector3 = h.p; var a := bb.up_len; var b := bb.fore_len; var ax := T - sh; var L := clampf(ax.length(), absf(a - b) + .02, (a + b) * .998); ax = ax.normalized(); var pole: Vector3 = h.get("pole", G[2].basis * Vector3(s * .5, -.7, .6)); pole = (pole - ax * pole.dot(ax)).normalized()
		var ca := (a * a + L * L - b * b) / (2 * a * L); var d1 := ax * ca + pole * sqrt(maxf(1 - ca * ca, 0)); var el := sh + d1 * a; var d2 := (sh + ax * L - el).normalized(); var hx := pole.cross(ax).normalized()
		G[5 + o] = Transform3D(along(d1, hx), sh); var f: Vector3 = (h.f as Vector3).normalized(); var n: Vector3 = h.n; var hb := along(f, n * -s); var fx := hb.x - d2 * hb.x.dot(d2); var fb := along(d2, hx.lerp(fx.normalized(), .5) if hx.dot(fx) > -.6 else hx)
		G[6 + o] = Transform3D(fb, el); G[7 + o] = Transform3D(hb, el + d2 * b); _fingers(s, h.get("fist", "relax"))
		var q: Dictionary = p.get("foot_l" if s < 0 else "foot_r", {}); var hj := at(11 + o); if q.is_empty(): q = {p = Vector3(hj.x, J[13].y, hj.z), b = Basis.IDENTITY}
		a = bb.thigh_len; b = bb.shin_len; T = q.p; ax = T - hj; L = clampf(ax.length(), absf(a - b) + .02, (a + b) * .9985); ax = ax.normalized(); pole = q.get("pole", (q.b as Basis) * Vector3(s * .22, 0, -1)); pole = (pole - ax * pole.dot(ax)).normalized()
		ca = (a * a + L * L - b * b) / (2 * a * L); d1 = ax * ca + pole * sqrt(maxf(1 - ca * ca, 0)); el = hj + d1 * a; d2 = (hj + ax * L - el).normalized(); hx = ax.cross(pole).normalized()
		G[11 + o] = Transform3D(along(d1, hx), hj); G[12 + o] = Transform3D(along(d2, hx), el); G[13 + o] = Transform3D(q.b, el + d2 * b)
	_write()
func _fingers(s: int, P: Variant) -> void:
	if P is String: P = CharacterModel.HANDS[P]
	var b0 := BodyBuilder.FIN + (0 if s < 0 else 10); var H := G[7 if s < 0 else 10].basis
	for i in 4: bone(b0 + i * 2, H * Basis.from_euler(Vector3(deg_to_rad((1.5 - i) * P[5]), 0, deg_to_rad(-s * P[i][0])))); bone(b0 + i * 2 + 1, G[b0 + i * 2].basis * Basis(Vector3.BACK, deg_to_rad(-s * P[i][1])))
	bone(b0 + 8, H * Basis.from_euler(Vector3(deg_to_rad(-P[4][1]), 0, deg_to_rad(-s * P[4][0])))); bone(b0 + 9, G[b0 + 8].basis * Basis.from_euler(Vector3(deg_to_rad(-P[4][1] * .6), 0, deg_to_rad(-s * P[4][2]))))
static func fist(a: String, b: String, k: float, tremble := 0.0, t := 0.0) -> Array: # blend two hand poses, with a shake in the fingers
	var A: Array = CharacterModel.HANDS[a]; var B: Array = CharacterModel.HANDS[b]; var o := []
	for i in 5:
		var r := []
		for j in A[i].size(): r.append(lerpf(A[i][j], B[i][j], k) + tremble * sin(t * 47.0 + i * 1.9 + j) * .6 + tremble * sin(t * 31.0 + i * 3.1))
		o.append(r)
	o.append(lerpf(A[5], B[5], k)); return o
var headless := false # for the body we are looking out of
func _write() -> void:
	if headless: sk.set_bone_pose_scale(4, Vector3.ONE * .001)
	for i in BodyBuilder.BONES:
		var p: int = BodyBuilder.PARENT[i]
		if p < 0: sk.set_bone_pose_position(0, G[0].origin); sk.set_bone_pose_rotation(0, G[0].basis.get_rotation_quaternion())
		else: var l := G[p].affine_inverse() * G[i]; sk.set_bone_pose_rotation(i, l.basis.orthonormalized().get_rotation_quaternion()); sk.set_bone_pose_position(i, l.origin)
