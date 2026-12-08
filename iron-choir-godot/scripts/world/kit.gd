class_name Kit
## Procedural geometry and the shared material library.
## Every mesh in IRON CHOIR is built here from code, so the whole game rebuilds
## from the repository with no external model files.

const TEX := "res://assets/textures/"

static var _mats: Dictionary = {}
static var _tex: Dictionary = {}


static func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load(TEX + name)
	return _tex[name]


# --- Materials ----------------------------------------------------------------------------

static func mat(key: String, color: Color, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	_mats[key] = m
	return m


static func emissive(key: String, color: Color, energy := 2.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color.darkened(0.5)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	m.roughness = 0.6
	_mats[key] = m
	return m


static func unshaded(key: String, color: Color, additive := false) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	m.no_depth_test = false
	_mats[key] = m
	return m


## World-space (triplanar) tiling material: walls and floors of any size share
## one material and never stretch.
static func surface(key: String, albedo: String, normal: String, rough_map: String, tint: Color, scale: float, rough := 1.0, normal_strength := 1.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(albedo)
	m.albedo_color = tint
	if normal != "":
		m.normal_enabled = true
		m.normal_texture = tex(normal)
		m.normal_scale = normal_strength
	if rough_map != "":
		m.roughness_texture = tex(rough_map)
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = rough
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.uv1_triplanar_sharpness = 4.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[key] = m
	return m


static func stone() -> StandardMaterial3D:
	return surface("stone", "stone_floor_albedo.png", "stone_floor_normal.png", "stone_floor_rough.png", Color(1.0, 0.97, 1.0), 1.0 / 6.0, 1.0, 1.2)


static func concrete(tint := Color(1, 1, 1), key := "concrete") -> StandardMaterial3D:
	return surface(key, "concrete_albedo.png", "concrete_normal.png", "concrete_rough.png", tint, 1.0 / 7.0, 1.0, 1.0)


static func dark_concrete() -> StandardMaterial3D:
	return concrete(Color(0.62, 0.6, 0.68), "concrete_dark")


static func metal_plate(tint := Color(1, 1, 1), key := "metal") -> StandardMaterial3D:
	var m := surface(key, "metal_albedo.png", "metal_normal.png", "metal_rough.png", tint, 1.0 / 2.5, 1.0, 1.0)
	m.metallic = 0.55
	return m


static func facade(key := "facade") -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex("windows_albedo.png")
	m.emission_enabled = true
	m.emission_texture = tex("windows_emission.png")
	m.emission_energy_multiplier = 1.6
	m.roughness = 0.7
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / 24.0
	m.uv1_triplanar_sharpness = 8.0
	_mats[key] = m
	return m


# --- Mesh building -----------------------------------------------------------------------

static func box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


## A tapered tube along +Y from 0 to `length`, elliptical cross-section
## (radius scaled by `flat` on Z), capped. Used for limbs.
static func limb(length: float, r0: float, r1: float, flat := 1.0, seg := 12, rings := 4, bulge := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var verts: Array = []
	for r in rings + 1:
		var t := float(r) / rings
		var rad := lerpf(r0, r1, t) + sin(t * PI) * bulge
		var ring: Array = []
		for s in seg:
			var a := TAU * s / seg
			ring.append(Vector3(cos(a) * rad, t * length, sin(a) * rad * flat))
		verts.append(ring)
	for r in rings:
		for s in seg:
			var a: Vector3 = verts[r][s]
			var b: Vector3 = verts[r][(s + 1) % seg]
			var c: Vector3 = verts[r + 1][(s + 1) % seg]
			var d: Vector3 = verts[r + 1][s]
			_quad(st, a, d, c, b)
	# Caps: rounded with a centre vertex pushed out.
	var bot := Vector3(0, -r0 * 0.5, 0)
	var top := Vector3(0, length + r1 * 0.5, 0)
	for s in seg:
		st.add_vertex(bot)
		st.add_vertex(verts[0][s])
		st.add_vertex(verts[0][(s + 1) % seg])
		st.add_vertex(top)
		st.add_vertex(verts[rings][(s + 1) % seg])
		st.add_vertex(verts[rings][s])
	st.generate_normals()
	return st.commit()


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


## Sphere with a displacement function f(dir) -> radius.
static func blob(radius: float, f: Callable, seg := 24, rings := 16) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var pts: Array = []
	for r in rings + 1:
		var v := float(r) / rings
		var phi := v * PI
		var row: Array = []
		for s in seg + 1:
			var u := float(s) / seg
			var th := u * TAU
			var d := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			row.append(d * radius * float(f.call(d)))
		pts.append(row)
	for r in rings:
		for s in seg:
			var uv0 := Vector2(float(s) / seg, float(r) / rings)
			var uv1 := Vector2(float(s + 1) / seg, float(r + 1) / rings)
			st.set_uv(uv0)
			st.add_vertex(pts[r][s])
			st.set_uv(Vector2(uv1.x, uv0.y))
			st.add_vertex(pts[r][s + 1])
			st.set_uv(uv1)
			st.add_vertex(pts[r + 1][s + 1])
			st.set_uv(uv0)
			st.add_vertex(pts[r][s])
			st.set_uv(uv1)
			st.add_vertex(pts[r + 1][s + 1])
			st.set_uv(Vector2(uv0.x, uv1.y))
			st.add_vertex(pts[r + 1][s])
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


## Revolves a profile of (radius, y) points around Y.
static func lathe(profile: PackedVector2Array, seg := 24) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i in profile.size() - 1:
		var p0 := profile[i]
		var p1 := profile[i + 1]
		for s in seg:
			var a0 := TAU * s / seg
			var a1 := TAU * (s + 1) / seg
			var v00 := Vector3(cos(a0) * p0.x, p0.y, sin(a0) * p0.x)
			var v01 := Vector3(cos(a1) * p0.x, p0.y, sin(a1) * p0.x)
			var v10 := Vector3(cos(a0) * p1.x, p1.y, sin(a0) * p1.x)
			var v11 := Vector3(cos(a1) * p1.x, p1.y, sin(a1) * p1.x)
			_quad(st, v00, v10, v11, v01)
	st.generate_normals()
	return st.commit()


## Extrudes a polygon (XY plane, counter-clockwise) along Z by `depth`,
## centred on Z = 0, with an optional bevel inset on the front and back.
static func extrude(poly: PackedVector2Array, depth: float, bevel := 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(poly)
	var hz := depth * 0.5
	var inner := poly
	if bevel > 0.0:
		var off := Geometry2D.offset_polygon(poly, -bevel)
		if off.size() > 0 and (off[0] as PackedVector2Array).size() == poly.size():
			inner = off[0]
	var tri_inner := Geometry2D.triangulate_polygon(inner)
	if tri_inner.is_empty():
		inner = poly
		tri_inner = tris
	# Faces.
	for i in range(0, tri_inner.size(), 3):
		for k in [0, 2, 1]:
			var p := inner[tri_inner[i + k]]
			st.set_normal(Vector3(0, 0, 1))
			st.add_vertex(Vector3(p.x, p.y, hz))
		for k in [0, 1, 2]:
			var p := inner[tri_inner[i + k]]
			st.set_normal(Vector3(0, 0, -1))
			st.add_vertex(Vector3(p.x, p.y, -hz))
	# Sides (and bevels).
	var n := poly.size()
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ia := inner[i]
		var ib := inner[(i + 1) % n]
		var side := Vector3(b.y - a.y, -(b.x - a.x), 0).normalized()
		var e := hz - bevel * 0.6 if bevel > 0.0 else hz
		var pa := Vector3(a.x, a.y, e)
		var pb := Vector3(b.x, b.y, e)
		var qa := Vector3(a.x, a.y, -e)
		var qb := Vector3(b.x, b.y, -e)
		st.set_normal(side)
		st.add_vertex(pa)
		st.add_vertex(qa)
		st.add_vertex(qb)
		st.add_vertex(pa)
		st.add_vertex(qb)
		st.add_vertex(pb)
		if bevel > 0.0:
			var fa := Vector3(ia.x, ia.y, hz)
			var fb := Vector3(ib.x, ib.y, hz)
			var ba := Vector3(ia.x, ia.y, -hz)
			var bb := Vector3(ib.x, ib.y, -hz)
			var nf := (side + Vector3(0, 0, 1)).normalized()
			var nb := (side + Vector3(0, 0, -1)).normalized()
			st.set_normal(nf)
			st.add_vertex(pa)
			st.add_vertex(pb)
			st.add_vertex(fb)
			st.add_vertex(pa)
			st.add_vertex(fb)
			st.add_vertex(fa)
			st.set_normal(nb)
			st.add_vertex(qa)
			st.add_vertex(bb)
			st.add_vertex(qb)
			st.add_vertex(qa)
			st.add_vertex(ba)
			st.add_vertex(bb)
	return st.commit()


static func instance(parent: Node, mesh: Mesh, material: Material, xf := Transform3D.IDENTITY, shadows := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	if material != null:
		mi.material_override = material
	mi.transform = xf
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Basis whose Y axis points along `dir`, with Z as close to `hint` as allowed.
static func basis_y(dir: Vector3, hint: Vector3) -> Basis:
	var y := dir.normalized()
	var x := hint.cross(y)
	if x.length() < 1e-4:
		x = Vector3.RIGHT.cross(y) if absf(y.x) < 0.9 else Vector3.FORWARD.cross(y)
	x = x.normalized()
	var z := x.cross(y).normalized()
	return Basis(x, y, z)


## Two-bone IK: the middle joint for a chain root->target with the given
## bone lengths, bending toward `pole`.
static func ik(root: Vector3, target: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:
	var to := target - root
	var d := clampf(to.length(), absf(l1 - l2) + 1e-3, l1 + l2 - 1e-3)
	var dir := to.normalized() if to.length() > 1e-5 else Vector3.DOWN
	var a := (l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d)
	var along := l1 * a
	var h := sqrt(maxf(l1 * l1 - along * along, 0.0))
	var bend := (pole - root) - dir * (pole - root).dot(dir)
	if bend.length() < 1e-4:
		bend = Vector3.UP.cross(dir)
	return root + dir * along + bend.normalized() * h
