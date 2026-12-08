class_name MarcusRig
extends Node3D
## Marcus Vane's model and animation, built and posed entirely in code.
##
## Look (fixed by the character sheet, do not redesign): a large rounded
## natural afro, dark rectangular sunglasses, an angular face with trimmed
## facial hair, gold chains, an off-white tank top, a long burgundy-purple coat
## with gold trim worn open, extremely baggy dark trousers, chunky black shoes,
## and THE LAST WORD, an oversized two-handed sword.
##
## Animation is pose-driven: THE LAST WORD's path comes from CombatData (the
## same keys the hit test uses), both arms are solved with two-bone IK onto
## its grip, legs are solved onto gait or stance foot targets, and the coat
## tails are spring-driven by the legs and the body's motion. Every part is a
## separate mesh placed between its two joints each frame.

const SKIN := Color(0.30, 0.19, 0.13)
const COAT := Color(0.25, 0.045, 0.085)
const GOLD := Color(0.78, 0.58, 0.26)
const TANK := Color(0.86, 0.83, 0.76)
const TROUSER := Color(0.085, 0.075, 0.10)
const SHOE := Color(0.03, 0.03, 0.035)
const HAIR := Color(0.06, 0.045, 0.035)

const UPPER_ARM := 0.30
const FOREARM := 0.28
const THIGH := 0.46
const SHIN := 0.45
const ANKLE := 0.09

var body: Marcus
var root: Node3D

# Parts.
var parts := {}
var sword: Node3D
var trail: MeshInstance3D
var flask_bottle: MeshInstance3D
var skirt: Array = []  # [{node, angle, swing, vel}]

# Smoothed pose state.
var grip := CMath.cs(0.34, 0.98, 0.3)
var blade_dir := CMath.cs_dir(28.0, -42.0)
var hands := 1.0
var edge := Vector3(-1, 0, 0)
var pelvis_h := 0.92
var lean := 0.0
var twist := 0.0
var gait := 0.0
var tumble := Basis()
var crouch := 0.0
var _trail_pts: Array = []
var _prev_pos := Vector3.ZERO
var _vel_local := Vector3.ZERO
var _was_state := -1


func _init(owner_body: Marcus) -> void:
	body = owner_body


func _ready() -> void:
	root = Node3D.new()
	add_child(root)
	_build()
	_prev_pos = body.global_position


# --- Construction --------------------------------------------------------------------------

func _m(key: String, c: Color, rough: float, metal := 0.0, detail := "", normal := "", uv := 4.0) -> StandardMaterial3D:
	var k := "marcus_" + key
	if Kit._mats.has(k):
		return Kit._mats[k]
	var m := Kit.mat(k, c, rough, metal)
	if detail != "":
		m.albedo_texture = Kit.tex(detail)
	if normal != "":
		m.normal_enabled = true
		m.normal_texture = Kit.tex(normal)
		m.normal_scale = 0.8
	m.uv1_scale = Vector3(uv, uv, uv)
	return m


func _part(name: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := Kit.instance(root, mesh, mat)
	parts[name] = mi
	return mi


func _build() -> void:
	var skin := _m("skin", SKIN, 0.55)
	skin.rim_enabled = true
	skin.rim = 0.25
	var coat := _m("coat", COAT, 0.78, 0.0, "fabric_detail.png", "fabric_normal.png", 6.0)
	coat.rim_enabled = true
	coat.rim = 0.12
	coat.rim_tint = 0.7
	var coat2s: StandardMaterial3D = coat.duplicate()
	coat2s.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gold := _m("gold", GOLD, 0.32, 0.9)
	var tank := _m("tank", TANK, 0.85, 0.0, "fabric_detail.png", "fabric_normal.png", 8.0)
	var trousers := _m("trousers", TROUSER, 0.9, 0.0, "fabric_detail.png", "fabric_normal.png", 5.0)
	var shoe := _m("shoe", SHOE, 0.28, 0.0)
	var sole := _m("sole", Color(0.09, 0.09, 0.1), 0.8)
	var hair := _m("hair", HAIR, 0.95, 0.0, "hair_detail.png", "hair_normal.png", 3.0)
	var lens := _m("lens", Color(0.02, 0.02, 0.03), 0.08, 0.6)
	var beard := _m("beard", Color(0.05, 0.04, 0.035), 0.95)

	# Torso: tank top under the open coat.
	_part("torso", Kit.limb(0.5, 0.165, 0.19, 0.72, 16, 5, 0.01), tank)
	_part("belly", Kit.limb(0.2, 0.17, 0.165, 0.74, 16, 2), _m("belt", Color(0.05, 0.035, 0.03), 0.5))
	_part("neck", Kit.limb(0.13, 0.055, 0.05, 1.0, 10, 1), skin)
	for side in ["l", "r"]:
		_part("chain_" + side, _torus(0.1 if side == "l" else 0.13, 0.0065), gold)

	# Coat: an open shell over the chest and back, lapels and shoulder pads.
	_part("coat_body", _coat_shell(), coat)
	_part("lapel_l", _lapel(), gold)
	_part("lapel_r", _lapel(), gold)
	_part("collar", _collar(), coat)
	for side in ["l", "r"]:
		_part("pad_" + side, Kit.blob(0.1, func(d: Vector3) -> float: return 1.0 - 0.35 * absf(d.y), 14, 8), coat)
		_part("upper_" + side, Kit.limb(UPPER_ARM, 0.068, 0.06, 1.0, 12, 3, 0.012), coat)
		_part("fore_" + side, Kit.limb(FOREARM, 0.058, 0.07, 1.0, 12, 3), coat)
		_part("cuff_" + side, Kit.limb(0.05, 0.073, 0.074, 1.0, 12, 1), gold)
		_part("hand_" + side, _hand(), skin)
		_part("thigh_" + side, Kit.limb(THIGH, 0.125, 0.135, 0.95, 14, 4, 0.03), trousers)
		_part("shin_" + side, Kit.limb(SHIN, 0.135, 0.175, 0.95, 14, 4, 0.015), trousers)
		_part("shoe_" + side, _shoe(), shoe)
		_part("sole_" + side, Kit.box(Vector3(0.13, 0.035, 0.3)), sole)

	# Skirt: nine panels around the waist, open at the front.
	var angles := [40.0, 75.0, 110.0, 145.0, 180.0, -145.0, -110.0, -75.0, -40.0]
	for a in angles:
		var panel := MeshInstance3D.new()
		panel.mesh = _skirt_panel()
		panel.material_override = coat2s
		root.add_child(panel)
		var hem := MeshInstance3D.new()
		hem.mesh = _skirt_hem()
		hem.material_override = gold
		panel.add_child(hem)
		skirt.append({"node": panel, "angle": deg_to_rad(a), "swing": 0.1, "vel": 0.0, "side": 0.0, "svel": 0.0})

	# Head.
	_part("head", _head(), skin)
	_part("jaw_hair", _beard(), beard)
	_part("mustache", Kit.box(Vector3(0.075, 0.012, 0.02)), beard)
	_part("nose", Kit.limb(0.05, 0.016, 0.022, 0.9, 8, 1), skin)
	_part("ear_l", Kit.blob(0.028, func(_d: Vector3) -> float: return 1.0, 8, 6), skin)
	_part("ear_r", Kit.blob(0.028, func(_d: Vector3) -> float: return 1.0, 8, 6), skin)
	_part("afro", _afro(), hair)
	_part("glasses", _glasses(), lens)
	_part("frame", _glasses_frame(), _m("frame", Color(0.04, 0.04, 0.045), 0.3, 0.5))

	_build_sword()

	flask_bottle = _part("flask", Kit.lathe(PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(0.035, 0.002), Vector2(0.038, 0.05), Vector2(0.032, 0.09),
		Vector2(0.012, 0.11), Vector2(0.012, 0.14), Vector2(0.0, 0.142)]), 12), null)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.85, 0.42, 0.12, 0.85)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.5, 0.15)
	glass.emission_energy_multiplier = 0.6
	glass.roughness = 0.1
	flask_bottle.material_override = glass
	flask_bottle.visible = false

	trail = MeshInstance3D.new()
	trail.top_level = true
	trail.mesh = ImmediateMesh.new()
	var tm := StandardMaterial3D.new()
	tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.vertex_color_use_as_albedo = true
	tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	tm.cull_mode = BaseMaterial3D.CULL_DISABLED
	trail.material_override = tm
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trail)


func _torus(radius: float, thick: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = radius - thick
	t.outer_radius = radius + thick
	t.rings = 24
	t.ring_segments = 6
	return t


func _hand() -> ArrayMesh:
	# Mitten with a thumb, palm along +Y.
	var st := SurfaceTool.new()
	st.append_from(Kit.limb(0.095, 0.042, 0.036, 0.5, 10, 2), 0, Transform3D.IDENTITY)
	st.append_from(Kit.limb(0.055, 0.016, 0.013, 1.0, 8, 1), 0, Transform3D(Basis(Vector3(0, 0, 1), 0.7), Vector3(0.03, 0.02, 0.0)))
	return st.commit()


func _shoe() -> ArrayMesh:
	# Side profile of a chunky shoe, extruded across its width. Toe toward +Z.
	var prof := PackedVector2Array([
		Vector2(-0.12, 0.0), Vector2(0.17, 0.0), Vector2(0.2, 0.03), Vector2(0.19, 0.075),
		Vector2(0.1, 0.11), Vector2(0.02, 0.135), Vector2(-0.07, 0.15), Vector2(-0.13, 0.13), Vector2(-0.135, 0.05)])
	# Profile x -> forward (Z), y -> up; extrude along X.
	var poly := PackedVector2Array()
	for p in prof:
		poly.append(Vector2(p.x, p.y))
	var m := Kit.extrude(poly, 0.13, 0.025)
	var st := SurfaceTool.new()
	st.append_from(m, 0, Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3.ZERO))
	return st.commit()


func _coat_shell() -> ArrayMesh:
	# Open cylinder from the waist (y 0) to the shoulders (y 0.52), missing the
	# front between +-34 degrees; slightly thick (inner and outer walls).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 6
	var cols := 18
	var gap := deg_to_rad(34.0)
	var radius := func(t: float) -> Vector2:
		return Vector2(lerpf(0.2, 0.245, t) + sin(t * PI) * 0.015, lerpf(0.15, 0.17, t))
	for wall in [0, 1]:
		var inset := 0.0 if wall == 0 else -0.012
		for r in rows:
			for c in cols:
				var corners: Array = []
				for k in [[r, c], [r + 1, c], [r + 1, c + 1], [r, c + 1]]:
					var t := float(k[0]) / rows
					var a: float = lerpf(gap, TAU - gap, float(k[1]) / cols)
					var rr: Vector2 = radius.call(t)
					# The top rows round in toward the neck.
					var shrink := 1.0 - maxf(t - 0.82, 0.0) * 1.6
					corners.append(Vector3(sin(a) * (rr.x + inset) * shrink, t * 0.52, cos(a) * (rr.y + inset) * shrink))
				if wall == 0:
					Kit._quad(st, corners[0], corners[3], corners[2], corners[1])
				else:
					Kit._quad(st, corners[0], corners[1], corners[2], corners[3])
	st.generate_normals()
	return st.commit()


func _lapel() -> ArrayMesh:
	# A gold-trimmed lapel edge running down the coat's front opening.
	return Kit.limb(0.52, 0.016, 0.02, 0.4, 6, 3)


func _collar() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := 14
	var gap := deg_to_rad(50.0)
	for c in cols:
		var a0 := lerpf(gap, TAU - gap, float(c) / cols)
		var a1 := lerpf(gap, TAU - gap, float(c + 1) / cols)
		var b0 := Vector3(sin(a0) * 0.13, 0.0, cos(a0) * 0.11)
		var b1 := Vector3(sin(a1) * 0.13, 0.0, cos(a1) * 0.11)
		var t0 := Vector3(sin(a0) * 0.16, 0.11, cos(a0) * 0.14)
		var t1 := Vector3(sin(a1) * 0.16, 0.11, cos(a1) * 0.14)
		Kit._quad(st, b0, t0, t1, b1)
		Kit._quad(st, b0, b1, t1, t0)
	st.generate_normals()
	return st.commit()


func _skirt_panel() -> ArrayMesh:
	# A gently curved strip hanging down from its hinge at y 0, slightly flared.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := 5
	var length := 0.68
	for r in rows:
		var y0 := -length * r / rows
		var y1 := -length * (r + 1) / rows
		var w0 := lerpf(0.1, 0.14, float(r) / rows)
		var w1 := lerpf(0.1, 0.14, float(r + 1) / rows)
		var c0 := 0.02 * sin(float(r) / rows * PI)
		var c1 := 0.02 * sin(float(r + 1) / rows * PI)
		for side in [-1.0, 1.0]:
			var a := Vector3(0, y0, c0)
			var b := Vector3(side * w0, y0, -0.015)
			var c := Vector3(side * w1, y1, -0.015)
			var d := Vector3(0, y1, c1)
			if side > 0:
				Kit._quad(st, a, d, c, b)
			else:
				Kit._quad(st, a, b, c, d)
	st.generate_normals()
	return st.commit()


func _skirt_hem() -> ArrayMesh:
	var m := Kit.box(Vector3(0.29, 0.035, 0.018))
	var st := SurfaceTool.new()
	st.append_from(m, 0, Transform3D(Basis(), Vector3(0, -0.66, -0.012)))
	return st.commit()


func _head() -> ArrayMesh:
	# Angular head: broad cheekbones, a squared jaw and chin. Face toward +Z.
	return Kit.blob(0.118, func(d: Vector3) -> float:
		var r := 1.0
		r *= 1.0 + 0.1 * maxf(d.z, 0.0) * (1.0 - absf(d.y))
		if d.y < -0.1:
			# Jaw narrows to a squared chin.
			var k := clampf((-d.y - 0.1) / 0.9, 0.0, 1.0)
			r *= lerpf(1.0, 0.82, k * absf(d.x))
			r *= 1.0 + 0.12 * k * maxf(d.z, 0.0)
		r *= 1.0 - 0.08 * absf(d.x) * maxf(d.y, 0.0)
		return r, 22, 14)


func _beard() -> ArrayMesh:
	# A thin shell over the jaw line and chin: trimmed facial hair.
	return Kit.blob(0.122, func(d: Vector3) -> float:
		if d.y > -0.05 or d.z < -0.45:
			return 0.0
		var r := 1.0
		r *= 1.0 + 0.1 * maxf(d.z, 0.0) * (1.0 - absf(d.y))
		var k := clampf((-d.y - 0.1) / 0.9, 0.0, 1.0)
		r *= lerpf(1.0, 0.82, k * absf(d.x))
		r *= 1.0 + 0.12 * k * maxf(d.z, 0.0)
		return r * 1.03, 22, 14)


func _afro() -> ArrayMesh:
	# A big rounded natural afro, with clumped coils at the surface.
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 2.6
	noise.fractal_octaves = 3
	return Kit.blob(0.25, func(d: Vector3) -> float:
		var r := 1.0 + 0.05 * noise.get_noise_3dv(d * 3.0) + 0.02 * noise.get_noise_3dv(d * 9.0)
		# Flatter underneath where it meets the neck, cut back above the face.
		if d.y < -0.35:
			r *= lerpf(1.0, 0.55, clampf((-d.y - 0.35) / 0.65, 0.0, 1.0))
		if d.z > 0.4 and d.y < 0.25:
			r *= lerpf(1.0, 0.62, clampf((d.z - 0.4) / 0.6, 0.0, 1.0) * clampf((0.25 - d.y) / 0.6, 0.0, 1.0))
		return r, 32, 22)


func _glasses() -> ArrayMesh:
	var st := SurfaceTool.new()
	for side in [-1.0, 1.0]:
		st.append_from(Kit.box(Vector3(0.058, 0.03, 0.01)), 0, Transform3D(Basis(Vector3.UP, side * 0.18), Vector3(side * 0.036, 0, 0)))
	return st.commit()


func _glasses_frame() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.append_from(Kit.box(Vector3(0.14, 0.008, 0.012)), 0, Transform3D(Basis(), Vector3(0, 0.017, -0.002)))
	for side in [-1.0, 1.0]:
		st.append_from(Kit.box(Vector3(0.006, 0.006, 0.12)), 0, Transform3D(Basis(), Vector3(side * 0.068, 0.012, -0.06)))
	return st.commit()


func _build_sword() -> void:
	sword = Node3D.new()
	root.add_child(sword)
	var steel := _m("steel", Color(0.7, 0.71, 0.74), 0.34, 0.82)
	var dark_steel := _m("dark_steel", Color(0.16, 0.16, 0.18), 0.45, 0.9)
	var gold := _m("gold", GOLD, 0.32, 0.9)
	var leather := _m("grip", Color(0.07, 0.04, 0.035), 0.7, 0.0, "fabric_detail.png", "fabric_normal.png", 10.0)
	Kit.instance(sword, _blade_mesh(0.0), steel)
	Kit.instance(sword, _fuller_mesh(), dark_steel)
	var guard := PackedVector2Array([
		Vector2(-0.24, 0.12), Vector2(-0.2, 0.14), Vector2(-0.08, 0.15), Vector2(0.0, 0.18),
		Vector2(0.08, 0.15), Vector2(0.2, 0.14), Vector2(0.24, 0.12), Vector2(0.2, 0.1),
		Vector2(0.06, 0.11), Vector2(0.0, 0.09), Vector2(-0.06, 0.11), Vector2(-0.2, 0.1)])
	guard.reverse()
	Kit.instance(sword, Kit.extrude(guard, 0.075, 0.012), gold)
	Kit.instance(sword, Kit.limb(0.06, 0.03, 0.024, 1.0, 10, 1), gold, Transform3D(Basis(), Vector3(0, 0.12, 0)))
	Kit.instance(sword, Kit.limb(0.35, 0.021, 0.023, 1.0, 10, 6, -0.002), leather, Transform3D(Basis(), Vector3(0, -0.24, 0)))
	for i in 5:
		Kit.instance(sword, _torus(0.023, 0.003), gold, Transform3D(Basis(), Vector3(0, -0.2 + i * 0.075, 0)))
	Kit.instance(sword, Kit.blob(0.038, func(d: Vector3) -> float: return 1.0 - 0.25 * absf(d.y), 12, 8), gold, Transform3D(Basis(), Vector3(0, -0.27, 0)))


## THE LAST WORD's blade: broad, double-edged, thick at the spine with sharp
## bevelled edges and an angled clipped tip. Y runs along the blade, X across
## its width, Z through its thickness.
func _blade_mesh(_unused: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y0 := 0.17
	var y_end := CombatData.BLADE_LENGTH
	var tip_low := y_end - 0.16
	var t := 0.017
	var rows := 10
	var outline_r: Array = []  # right edge (x > 0)
	var outline_l: Array = []
	for i in rows + 1:
		var y := lerpf(y0, tip_low, float(i) / rows)
		var w := lerpf(0.13, 0.118, float(i) / rows)
		outline_r.append(Vector2(w, y))
		outline_l.append(Vector2(-w, y))
	# Clipped tip: the left edge runs on to the point, the right edge is cut.
	outline_l.append(Vector2(-0.08, y_end - 0.02))
	outline_l.append(Vector2(-0.03, y_end))
	outline_r.append(Vector2(0.04, y_end - 0.06))
	outline_r.append(Vector2(-0.03, y_end))
	var n := maxi(outline_l.size(), outline_r.size())
	# Resample both edges to the same count.
	var L := _resample(outline_l, n)
	var R := _resample(outline_r, n)
	for i in n - 1:
		for face in [1.0, -1.0]:
			var a: Vector2 = L[i]
			var b: Vector2 = L[i + 1]
			var c: Vector2 = R[i + 1]
			var d: Vector2 = R[i]
			var ia := Vector2(a.x * 0.62, a.y)
			var ib := Vector2(b.x * 0.62, b.y)
			var ic := Vector2(c.x * 0.62, c.y)
			var id := Vector2(d.x * 0.62, d.y)
			var z: float = t * face
			# Flat (the spine plateau).
			var q := [Vector3(ia.x, ia.y, z), Vector3(ib.x, ib.y, z), Vector3(ic.x, ic.y, z), Vector3(id.x, id.y, z)]
			# Bevels down to the sharp edges at z = 0.
			var bl := [Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(ib.x, ib.y, z), Vector3(ia.x, ia.y, z)]
			var br := [Vector3(id.x, id.y, z), Vector3(ic.x, ic.y, z), Vector3(c.x, c.y, 0), Vector3(d.x, d.y, 0)]
			for quad in [q, bl, br]:
				if face > 0:
					Kit._quad(st, quad[0], quad[1], quad[2], quad[3])
				else:
					Kit._quad(st, quad[0], quad[3], quad[2], quad[1])
	st.generate_normals()
	return st.commit()


func _resample(pts: Array, n: int) -> Array:
	var lengths: Array = [0.0]
	for i in range(1, pts.size()):
		lengths.append(lengths[i - 1] + (pts[i] as Vector2).distance_to(pts[i - 1]))
	var total: float = lengths[lengths.size() - 1]
	var out: Array = []
	for k in n:
		var target := total * k / (n - 1)
		var j := 1
		while j < pts.size() - 1 and lengths[j] < target:
			j += 1
		var seg: float = maxf(lengths[j] - lengths[j - 1], 1e-6)
		out.append((pts[j - 1] as Vector2).lerp(pts[j], clampf((target - lengths[j - 1]) / seg, 0.0, 1.0)))
	return out


func _fuller_mesh() -> ArrayMesh:
	# A dark etched channel down the middle of each face.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in [1.0, -1.0]:
		var z: float = 0.0175 * face
		var a := Vector3(-0.02, 0.24, z)
		var b := Vector3(-0.015, 1.2, z)
		var c := Vector3(0.015, 1.2, z)
		var d := Vector3(0.02, 0.24, z)
		if face > 0:
			Kit._quad(st, a, b, c, d)
		else:
			Kit._quad(st, a, d, c, b)
	st.generate_normals()
	return st.commit()


# --- Animation ------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if body == null:
		return
	delta = minf(delta, 0.05)
	var vel := (body.global_position - _prev_pos) / maxf(delta, 1e-4)
	_prev_pos = body.global_position
	var to_local := body.global_transform.basis.inverse()
	_vel_local = _vel_local.lerp(to_local * vel, 1.0 - exp(-12.0 * delta))
	_pose(delta)
	_update_trail()


func _sword_target() -> Array:
	var s := body.state
	if s == Marcus.State.ACT:
		return CombatData.sword_at(body.act, body.act_f)
	if body.plunging:
		return [CMath.cs(0.02, 1.55, 0.32), CMath.cs_dir(0.0, -82.0), 2.0]
	if s == Marcus.State.AIR:
		if body.velocity.y > 0.0:
			return [CMath.cs(0.4, 1.12, 0.12), CMath.cs_dir(62.0, -8.0), 1.0]
		return [CMath.cs(0.45, 1.2, 0.05), CMath.cs_dir(80.0, 10.0), 1.0]
	if s == Marcus.State.MANTLE:
		return [CMath.cs(0.42, 0.9, -0.15), CMath.cs_dir(150.0, -60.0), 1.0]
	if s == Marcus.State.DEAD:
		return [CMath.cs(0.5, 0.25, 0.3), CMath.cs_dir(40.0, -10.0), 1.0]
	if body.guard_up() or body.guarding:
		return [CMath.cs(0.1, 1.25, 0.36), CMath.cs_dir(-85.0, 16.0), 2.0]
	if body.sprinting:
		return [CMath.cs(0.36, 0.95, -0.12), CMath.cs_dir(162.0, -34.0), 1.0]
	if body.speed > 0.5:
		var k := clampf(body.speed / CombatData.RUN_SPEED, 0.0, 1.0)
		var swing := sin(gait) * 0.05 * k
		return [CMath.cs(0.36, 0.98 + swing, lerpf(0.3, 0.12, k)), CMath.cs_dir(lerpf(28.0, 70.0, k), lerpf(-42.0, -48.0, k)), 1.0]
	var breathe := sin(Time.get_ticks_msec() * 0.0021) * 0.012
	return [CMath.cs(0.34, 0.98 + breathe, 0.3), CMath.cs_dir(28.0, -42.0 + breathe * 40.0), 1.0]


func _pose(delta: float) -> void:
	var s := body.state
	var t := _sword_target()
	var exact := s == Marcus.State.ACT and body.act_f > 3.0
	var k := 1.0 if exact else 1.0 - exp(-14.0 * delta)
	grip = grip.lerp(t[0], k)
	var new_dir: Vector3 = blade_dir.slerp(t[1], k).normalized() if blade_dir.dot(t[1]) > -0.95 else (t[1] as Vector3)
	# Edge leads the swing; settles to face down-forward at rest.
	var swing_v := new_dir - blade_dir
	swing_v -= new_dir * swing_v.dot(new_dir)
	if swing_v.length() > 0.004:
		edge = edge.slerp(swing_v.normalized(), 0.5).normalized()
	edge -= new_dir * edge.dot(new_dir)
	if edge.length() < 1e-3:
		edge = Vector3(-1, 0, 0)
	edge = edge.normalized()
	blade_dir = new_dir
	hands = lerpf(hands, t[2], k)

	# --- Whole-body ---------------------------------------------------------------
	var speed := Vector2(_vel_local.x, _vel_local.z).length()
	var run_k := clampf(speed / CombatData.RUN_SPEED, 0.0, 1.4)
	var target_pelvis := 0.9
	var target_lean := 0.0
	var target_twist := 0.0
	var tumble_target := Basis()
	var hurt_back := 0.0
	var act_id := body.act_id if s == Marcus.State.ACT else ""
	var f := body.act_f

	if s == Marcus.State.GROUND:
		target_pelvis = lerpf(0.88, 0.95, minf(run_k, 1.0)) - (0.06 if body.guarding else 0.0)
		target_lean = deg_to_rad(9.0) * minf(run_k, 1.0) + (deg_to_rad(8.0) if body.sprinting else 0.0)
	elif s == Marcus.State.ACT:
		var hy := CMath.yaw_of(Vector3(-blade_dir.x, 0, blade_dir.z)) if Vector2(blade_dir.x, blade_dir.z).length() > 0.2 else 0.0
		target_twist = clampf(hy * 0.42, deg_to_rad(-55.0), deg_to_rad(60.0))
		target_pelvis = 0.86
		target_lean = deg_to_rad(10.0)
		if act_id.begins_with("light") or act_id.begins_with("heavy") or act_id in ["run_attack", "guard_counter", "roll_attack"]:
			var hits: Array = body.act["hits"]
			if not hits.is_empty():
				var h: Dictionary = hits[0]
				var into := clampf((f - float(h["from"]) + 4.0) / 8.0, 0.0, 1.0) * clampf((float(h["to"]) + 10.0 - f) / 8.0, 0.0, 1.0)
				target_pelvis -= 0.1 * into
				target_lean += deg_to_rad(14.0) * into
		match act_id:
			"roll":
				var rf := clampf((f - 2.0) / 15.0, 0.0, 1.0)
				rf = rf * rf * (3.0 - 2.0 * rf)
				var axis := Basis(Vector3.UP, body.act_motion_yaw) * Vector3.RIGHT
				tumble_target = Basis(axis, rf * TAU)
				target_pelvis = lerpf(0.9, 0.55, sin(rf * PI))
				target_twist = 0.0
			"backstep":
				target_lean = -deg_to_rad(12.0) * sin(clampf(f / 12.0, 0.0, 1.0) * PI)
				target_pelvis = 0.88
			"plunge_land", "gadget":
				target_pelvis = 0.62 if f < 24.0 else 0.85
				target_lean = deg_to_rad(28.0)
				target_twist = 0.0
			"land_heavy":
				target_pelvis = lerpf(0.6, 0.9, clampf(f / 22.0, 0.0, 1.0))
				target_lean = deg_to_rad(20.0) * (1.0 - clampf(f / 22.0, 0.0, 1.0))
			"land_light":
				target_pelvis = 0.82
			"flask":
				target_twist = 0.0
				target_lean = -deg_to_rad(6.0) * sin(clampf((f - 8.0) / 26.0, 0.0, 1.0) * PI)
			"guard_hit", "guard_break":
				target_lean = -deg_to_rad(10.0)
				target_pelvis = 0.82
			_:
				if act_id.begins_with("hurt_"):
					var level := int(act_id.substr(5))
					var tot: float = body.act["total"]
					var amt := sin(clampf(f / tot, 0.0, 1.0) * PI)
					hurt_back = [0.25, 0.5, 0.9, 1.0][level] * amt
					target_twist = 0.0
					if level == CombatData.Hurt.KNOCKDOWN:
						var down := clampf(f / 12.0, 0.0, 1.0) * clampf((70.0 - f) / 14.0, 0.0, 1.0)
						tumble_target = Basis(Vector3.RIGHT, -deg_to_rad(84.0) * down)
						target_pelvis = lerpf(0.9, 0.3, down)
						hurt_back = 0.0
	elif s == Marcus.State.AIR:
		target_pelvis = 0.95
		target_lean = deg_to_rad(6.0)
		if body.plunging:
			target_lean = deg_to_rad(18.0)
	elif s == Marcus.State.MANTLE:
		target_pelvis = 0.75
		target_lean = deg_to_rad(30.0)
	elif s == Marcus.State.DEAD:
		tumble_target = Basis(Vector3.RIGHT, -deg_to_rad(88.0))
		target_pelvis = 0.28

	var sm := 1.0 - exp(-12.0 * delta)
	pelvis_h = lerpf(pelvis_h, target_pelvis, sm)
	lean = lerpf(lean, target_lean - hurt_back * 0.5, sm)
	twist = lerpf(twist, target_twist, 1.0 - exp(-18.0 * delta))
	tumble = tumble.slerp(tumble_target, 1.0 if act_id == "roll" else 1.0 - exp(-10.0 * delta))

	# Gait.
	var ground := s == Marcus.State.GROUND or (s == Marcus.State.ACT and act_id in ["sprint_stop", "land_light"])
	if ground and speed > 0.3:
		var stride := lerpf(1.1, 1.9, clampf(speed / CombatData.SPRINT_SPEED, 0.0, 1.0))
		gait = fmod(gait + speed * delta / stride * PI, TAU)
	var bob := absf(sin(gait)) * 0.035 * minf(run_k, 1.0) if ground else 0.0

	# Pivot the tumble about the body's centre.
	var pivot := Vector3(0, 0.62, 0)
	root.transform = Transform3D(tumble, pivot - tumble * pivot)

	# --- Spine -----------------------------------------------------------------------
	var pelvis := Vector3(0, pelvis_h + bob, -sin(lean) * 0.1)
	var pelvis_basis := Basis(Vector3.UP, twist * 0.4) * Basis(Vector3.RIGHT, lean * 0.4)
	var chest_basis := Basis(Vector3.UP, twist) * Basis(Vector3.RIGHT, lean + hurt_back * -0.35)
	var chest := pelvis + chest_basis * Vector3(0, 0.5, 0)
	var neck := pelvis + chest_basis * Vector3(0, 0.56, 0.01)
	var head_basis := chest_basis * Basis(Vector3.RIGHT, -lean * 0.6)
	if body.target != null:
		var to_t: Vector3 = body.to_local(body.target.global_position) - neck
		var look_yaw := clampf(CMath.yaw_of(to_t) - twist, -0.9, 0.9)
		head_basis = Basis(Vector3.UP, twist + look_yaw * 0.6) * Basis(Vector3.RIGHT, lean * 0.4)
	var head := neck + head_basis * Vector3(0, 0.15, 0.015)

	_place("belly", pelvis + pelvis_basis * Vector3(0, -0.1, 0), pelvis_basis)
	_place("torso", pelvis + chest_basis * Vector3(0, 0.02, 0), chest_basis)
	_place("neck", neck - chest_basis * Vector3(0, 0.03, 0), chest_basis)
	_place("coat_body", pelvis + chest_basis * Vector3(0, 0.02, -0.005), chest_basis)
	_place("collar", neck + chest_basis * Vector3(0, -0.04, -0.01), chest_basis)
	for side in [-1.0, 1.0]:
		var name := "lapel_l" if side > 0 else "lapel_r"
		var bottom := pelvis + chest_basis * Vector3(side * 0.12, 0.02, 0.15)
		var top := pelvis + chest_basis * Vector3(side * 0.1, 0.5, 0.135)
		_place_between(name, bottom, top, chest_basis.z)
	_place("chain_l", neck + chest_basis * Vector3(0, -0.12, 0.08), chest_basis * Basis(Vector3.RIGHT, deg_to_rad(68.0)))
	_place("chain_r", neck + chest_basis * Vector3(0, -0.17, 0.07), chest_basis * Basis(Vector3.RIGHT, deg_to_rad(62.0)))
	_place("head", head, head_basis)
	_place("jaw_hair", head + head_basis * Vector3(0, -0.004, 0.002), head_basis)
	_place("mustache", head + head_basis * Vector3(0, -0.045, 0.118), head_basis)
	_place("nose", head + head_basis * Vector3(0, -0.02, 0.112), head_basis * Basis(Vector3.RIGHT, deg_to_rad(-150.0)))
	_place("ear_l", head + head_basis * Vector3(0.118, -0.0, -0.01), head_basis)
	_place("ear_r", head + head_basis * Vector3(-0.118, -0.0, -0.01), head_basis)
	_place("afro", head + head_basis * Vector3(0, 0.1, -0.045), head_basis)
	_place("glasses", head + head_basis * Vector3(0, 0.016, 0.128), head_basis)
	_place("frame", head + head_basis * Vector3(0, 0.016, 0.128), head_basis)

	# --- Sword and arms ---------------------------------------------------------
	var sword_basis := Basis(edge, blade_dir, edge.cross(blade_dir).normalized())
	sword_basis = Basis(sword_basis.x, sword_basis.y, sword_basis.x.cross(sword_basis.y).normalized())
	sword.transform = Transform3D(sword_basis.orthonormalized(), grip)

	var shoulder_r := chest + chest_basis * Vector3(-0.2, -0.04, -0.01)
	var shoulder_l := chest + chest_basis * Vector3(0.2, -0.04, -0.01)
	var hand_r := grip
	var hand_l: Vector3
	var left_two := hands > 1.5
	if left_two:
		hand_l = grip - blade_dir * 0.17
		if body.guarding or body.guard_up():
			hand_l = grip + blade_dir * 0.75
	else:
		# The free hand: open and forward in the ready stance, swinging when running.
		var swing := -sin(gait) * 0.22 * minf(run_k, 1.0)
		hand_l = chest + chest_basis * Vector3(0.3, -0.18 - 0.12 * minf(run_k, 1.0), 0.34 + swing)
		if s == Marcus.State.AIR:
			hand_l = chest + chest_basis * Vector3(0.42, 0.05, 0.1)
		if s == Marcus.State.MANTLE:
			hand_l = chest + chest_basis * Vector3(0.18, 0.2, 0.38)
	flask_bottle.visible = act_id == "flask" and f > 4.0 and f < 40.0
	if flask_bottle.visible:
		var drink := clampf((f - 10.0) / 10.0, 0.0, 1.0) * clampf((34.0 - f) / 8.0, 0.0, 1.0)
		hand_l = (chest + chest_basis * Vector3(0.2, -0.22, 0.3)).lerp(head + head_basis * Vector3(0.02, -0.07, 0.14), drink)
		var tilt := Basis(Vector3.RIGHT, -drink * 2.2)
		flask_bottle.transform = Transform3D(tilt, hand_l + Vector3(0, 0.02, 0))
	_arm("r", shoulder_r, hand_r, chest + chest_basis * Vector3(-0.5, -0.4, -0.3), blade_dir)
	_arm("l", shoulder_l, hand_l, chest + chest_basis * Vector3(0.5, -0.4, -0.3), blade_dir if left_two else chest_basis.z)
	_place("pad_r", shoulder_r + chest_basis * Vector3(0.01, 0.03, 0), chest_basis)
	_place("pad_l", shoulder_l + chest_basis * Vector3(-0.01, 0.03, 0), chest_basis)

	# --- Legs -----------------------------------------------------------------------
	var hip_r := pelvis + pelvis_basis * Vector3(-0.11, -0.04, 0)
	var hip_l := pelvis + pelvis_basis * Vector3(0.11, -0.04, 0)
	var feet := _feet_targets(s, act_id, f, speed, run_k)
	_leg("r", hip_r, feet[0], chest_basis.z)
	_leg("l", hip_l, feet[1], chest_basis.z)

	_skirt(delta, pelvis, pelvis_basis, speed, feet)


func _feet_targets(s: int, act_id: String, f: float, speed: float, run_k: float) -> Array:
	var stance := Vector3(0.2, 0.0, 0.1)
	var right := CMath.cs(stance.x, 0.0, -stance.z)
	var left := CMath.cs(-stance.x, 0.0, stance.z)
	if s == Marcus.State.GROUND and body.guarding:
		right = CMath.cs(0.22, 0.0, -0.18)
		left = CMath.cs(-0.2, 0.0, 0.18)
	if (s == Marcus.State.GROUND or act_id == "sprint_stop" or act_id == "land_light") and speed > 0.3:
		var dir := Vector3(_vel_local.x, 0.0, _vel_local.z).normalized()
		var stride := lerpf(0.5, 0.95, clampf(speed / CombatData.SPRINT_SPEED, 0.0, 1.0))
		var lift := lerpf(0.1, 0.24, clampf(speed / CombatData.SPRINT_SPEED, 0.0, 1.0))
		var width := 0.13
		right = CMath.cs(width, 0.0, 0.0) + dir * cos(gait) * stride * 0.5 + Vector3.UP * maxf(sin(gait), 0.0) * lift
		left = CMath.cs(-width, 0.0, 0.0) - dir * cos(gait) * stride * 0.5 + Vector3.UP * maxf(-sin(gait), 0.0) * lift
	elif s == Marcus.State.ACT:
		if act_id.begins_with("light") or act_id.begins_with("heavy") or act_id in ["run_attack", "guard_counter", "plunge_land", "gadget"]:
			right = CMath.cs(0.26, 0.0, -0.3)
			left = CMath.cs(-0.18, 0.0, 0.32)
		elif act_id == "roll":
			var tuck := sin(clampf((f - 2.0) / 15.0, 0.0, 1.0) * PI)
			right = CMath.cs(0.14, 0.3 * tuck, 0.2 * tuck)
			left = CMath.cs(-0.14, 0.3 * tuck, 0.1 * tuck)
	elif s == Marcus.State.AIR:
		var up := body.velocity.y > 0.0
		right = CMath.cs(0.15, 0.32 if up else 0.12, 0.16 if up else -0.05)
		left = CMath.cs(-0.15, 0.22 if up else 0.05, -0.12 if up else 0.12)
		if body.plunging:
			right = CMath.cs(0.16, 0.38, 0.1)
			left = CMath.cs(-0.16, 0.38, 0.1)
	elif s == Marcus.State.MANTLE:
		var p := body.mantle_progress()
		right = CMath.cs(0.14, 0.1 + 0.4 * sin(p * PI), 0.25 * p)
		left = CMath.cs(-0.14, 0.2 + 0.5 * sin(p * PI), 0.1 * p)
	return [right, left]


func _place(name: String, at: Vector3, basis: Basis) -> void:
	(parts[name] as Node3D).transform = Transform3D(basis.orthonormalized(), at)


func _place_between(name: String, a: Vector3, b: Vector3, hint: Vector3) -> void:
	(parts[name] as Node3D).transform = Transform3D(Kit.basis_y(b - a, hint), a)


func _arm(side: String, shoulder: Vector3, hand: Vector3, pole: Vector3, hand_dir: Vector3) -> void:
	var elbow := Kit.ik(shoulder, hand, UPPER_ARM, FOREARM, pole)
	var wrist := elbow + (hand - elbow).normalized() * FOREARM
	_place_between("upper_" + side, shoulder, elbow, Vector3.FORWARD)
	_place_between("fore_" + side, elbow, wrist, Vector3.FORWARD)
	var cuff_dir := (wrist - elbow).normalized()
	(parts["cuff_" + side] as Node3D).transform = Transform3D(Kit.basis_y(cuff_dir, Vector3.FORWARD), wrist - cuff_dir * 0.05)
	# The hand closes around the grip: palm across the blade axis.
	var hb := Kit.basis_y(cuff_dir.lerp(hand_dir, 0.35).normalized(), hand_dir.cross(cuff_dir))
	(parts["hand_" + side] as Node3D).transform = Transform3D(hb, wrist)


func _leg(side: String, hip: Vector3, foot: Vector3, forward: Vector3) -> void:
	var ankle := foot + Vector3.UP * ANKLE
	var knee := Kit.ik(hip, ankle, THIGH, SHIN, hip + forward * 0.6 + Vector3.DOWN * 0.2)
	var shin_end := knee + (ankle - knee).normalized() * SHIN
	_place_between("thigh_" + side, hip, knee, forward)
	_place_between("shin_" + side, knee, shin_end, forward)
	var fwd := Vector3(forward.x, 0.0, forward.z).normalized()
	var fb := Basis(Vector3.UP.cross(fwd).normalized() * -1.0, Vector3.UP, fwd)
	fb = Basis(fb.x, fb.y, fb.x.cross(fb.y).normalized())
	(parts["shoe_" + side] as Node3D).transform = Transform3D(fb.orthonormalized(), shin_end + Vector3.DOWN * ANKLE + fwd * 0.02)
	(parts["sole_" + side] as Node3D).transform = Transform3D(fb.orthonormalized(), shin_end + Vector3.DOWN * (ANKLE - 0.015) + fwd * 0.03)


## Coat tails: each panel hangs from the waist ring and is pushed out by the
## thigh beneath it, dragged by the body's motion and flung out by spins.
func _skirt(delta: float, pelvis: Vector3, pb: Basis, speed: float, feet: Array) -> void:
	var waist_y := -0.02
	var moving := Vector3(_vel_local.x, 0.0, _vel_local.z)
	var spin := body.state == Marcus.State.ACT and body.act_id == "roll"
	for p in skirt:
		var a: float = p["angle"]
		var out_dir := Vector3(sin(a), 0.0, cos(a))
		var hinge := pelvis + pb * Vector3(sin(a) * 0.21, waist_y, cos(a) * 0.17)
		var target := 0.06
		# Legs underneath push the panel outward.
		for foot in feet:
			var fv: Vector3 = foot
			var leg_out := Vector3(fv.x, 0.0, fv.z)
			target += maxf(leg_out.dot(out_dir) - 0.08, 0.0) * 0.9
		# Motion: panels on the trailing side lift away from the legs.
		target += maxf(-moving.dot(out_dir), 0.0) * 0.08
		target += speed * 0.012
		if body.state == Marcus.State.AIR:
			target += 0.25 if body.velocity.y < 0.0 else 0.05
		if spin:
			target += 0.3
		target = clampf(target, 0.05, 1.25)
		var side_target := clampf(moving.dot(Vector3(cos(a), 0.0, -sin(a))) * -0.04, -0.35, 0.35)
		# Spring-damper.
		var acc: float = (target - p["swing"]) * 160.0 - p["vel"] * 14.0
		p["vel"] += acc * delta
		p["swing"] += p["vel"] * delta
		var sacc: float = (side_target - p["side"]) * 90.0 - p["svel"] * 10.0
		p["svel"] += sacc * delta
		p["side"] += p["svel"] * delta
		var yaw_b := pb * Basis(Vector3.UP, a)
		var b: Basis = yaw_b * Basis(Vector3.RIGHT, -float(p["swing"])) * Basis(Vector3.FORWARD, float(p["side"]))
		(p["node"] as Node3D).transform = Transform3D(b.orthonormalized(), hinge)


func _update_trail() -> void:
	var im := trail.mesh as ImmediateMesh
	im.clear_surfaces()
	var live: bool = (body.state == Marcus.State.ACT and not body.act["hits"].is_empty() and _hit_open()) or (body.plunging and body.plunge_hang <= 0.0)
	if live:
		var g := sword.global_transform
		_trail_pts.append([g * Vector3(0, 0.35, 0), g * Vector3(0, CombatData.BLADE_LENGTH, 0), 1.0])
	for p in _trail_pts:
		p[2] = float(p[2]) - 0.16
	while not _trail_pts.is_empty() and float(_trail_pts[0][2]) <= 0.0:
		_trail_pts.pop_front()
	while _trail_pts.size() > 10:
		_trail_pts.pop_front()
	if _trail_pts.size() < 2:
		return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p in _trail_pts:
		var a: float = clampf(float(p[2]), 0.0, 1.0)
		im.surface_set_color(Color(1.0, 0.78, 0.55, a * 0.12))
		im.surface_add_vertex(p[0])
		im.surface_set_color(Color(1.0, 0.92, 0.85, a * 0.5))
		im.surface_add_vertex(p[1])
	im.surface_end()


func _hit_open() -> bool:
	for h in body.act["hits"]:
		if body.act_f >= float(h["from"]) - 1.0 and body.act_f < float(h["to"]) + 1.0:
			return true
	return false
