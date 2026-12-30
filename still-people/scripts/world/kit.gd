class_name Kit
extends Node3D
## One zone of static world (a room, or a 24 m slab of outdoors): merges every surface into one mesh, bakes light per vertex.
class Op:
	var ax := "x"; var at := 0.0; var c0 := 0.0; var c1 := 0.0; var y0 := 0.0; var y1 := 2.1; var trim := true
	func _init(a: String, p: float, mid: float, w: float, lo := 0.0, hi := 2.1, tr := true) -> void: ax = a; at = p; c0 = mid - w / 2; c1 = mid + w / 2; y0 = lo; y1 = hi; trim = tr
class Buf:
	var P := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var L := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var G := PackedVector3Array()
const T := .1
const VANISH := 46.0 # mailboxes, flower beds, sills: the shader thins them out before this
## Where the thing being drawn stands. Everything is drafted square to its own front door and turned into place as it is written down.
static var M := Transform3D.IDENTITY
# four lots of surface: dry, wet, small, and the dry ones again drawn plainly for a long way off
var zone := "out"; var bufs := [Buf.new(), Buf.new(), Buf.new(), Buf.new()]; var fine := false; var small: MeshInstance3D; var mi := MeshInstance3D.new(); var body := StaticBody3D.new(); var wet_mat: ShaderMaterial; var draw_far := 0.0
var bounds := AABB(); var tris := 0
func _init(z: String, far := 0.0) -> void: zone = z; name = z.validate_node_name(); draw_far = far; body.collision_layer = 1; body.collision_mask = 0

# ---- raw surfaces
func grid(o: Vector3, A: Vector3, D: Vector3, n: Vector3, layer: String, tint := Color.WHITE, uvm := .5, step := 1.0, flag := 0, ao := Callable(), uv_o := Vector2.ZERO, fit := false) -> void:
	if zone == "out" and flag != 2 and not fine: _plain = true; _grid(o, A, D, n, layer, tint, uvm, maxf(step * 3.5, 4.0), flag, ao, uv_o, fit); _plain = false
	_grid(o, A, D, n, layer, tint, uvm, step, flag, ao, uv_o, fit)
var _plain := false; var plain: ArrayMesh; var full: ArrayMesh
func _grid(o: Vector3, A: Vector3, D: Vector3, n: Vector3, layer: String, tint: Color, uvm: float, step: float, flag: int, ao: Callable, uv_o: Vector2, fit: bool) -> void:
	var la := A.length(); var ld := D.length()
	if la < .005 or ld < .005: return
	var B: Buf = bufs[3 if _plain else 1 if flag == 2 else 2 if fine else 0]; var nu := maxi(1, roundi(la / step)); var nv := maxi(1, roundi(ld / step)); var base := B.P.size(); var ly := Vector2(Lib.wl(layer), flag); var flip := D.cross(A).dot(n) < 0; var wn := M.basis * n
	for j in nv + 1: for i in nu + 1:
		var u := float(i) / nu; var v := float(j) / nv; var p := o + A * u + D * v; var c := tint; if ao.is_valid(): var k: float = ao.call(p); c = Color(tint.r * k, tint.g * k, tint.b * k)
		B.P.append(M * p); B.N.append(wn); B.U.append(Vector2(u, v) if fit else uv_o + Vector2(la * u, ld * v) * uvm); B.L.append(ly); B.C.append(c)
	for j in nv: for i in nu:
		var a := base + j * (nu + 1) + i; var q := [a, a + 1, a + nu + 2, a, a + nu + 2, a + nu + 1]; if flip: q = [a, a + nu + 2, a + 1, a, a + nu + 1, a + nu + 2]
		B.I.append_array(PackedInt32Array(q))
func panel(c: Vector3, w: float, h: float, yaw: float, layer: String, tint := Color.WHITE, flag := 0) -> void: # upright picture quad, front faces local -Z
	var r := Basis(Vector3.UP, deg_to_rad(yaw)); grid(c + r * Vector3(w / 2, h / 2, 0), r * Vector3(-w, 0, 0), Vector3(0, -h, 0), r * Vector3(0, 0, -1), layer, tint, 1, 4, flag, Callable(), Vector2.ZERO, true)
func block(c: Vector3, s: Vector3, layer: String, tint := Color.WHITE, uvm := .5, col := true, yaw := 0.0) -> void:
	var r := Basis(Vector3.UP, deg_to_rad(yaw)); var h := s / 2; fine = zone == "out" and s.x + s.y + s.z - maxf(s.x, maxf(s.y, s.z)) < .24 # sills, spindles and trim: nothing at all from down the road
	for f: Array in [[Vector3(h.x, h.y, -h.z), Vector3(-s.x, 0, 0), Vector3(0, -s.y, 0), Vector3(0, 0, -1)], [Vector3(-h.x, h.y, h.z), Vector3(s.x, 0, 0), Vector3(0, -s.y, 0), Vector3(0, 0, 1)], [Vector3(h.x, h.y, h.z), Vector3(0, 0, -s.z), Vector3(0, -s.y, 0), Vector3(1, 0, 0)], [Vector3(-h.x, h.y, -h.z), Vector3(0, 0, s.z), Vector3(0, -s.y, 0), Vector3(-1, 0, 0)], [Vector3(-h.x, h.y, -h.z), Vector3(s.x, 0, 0), Vector3(0, 0, s.z), Vector3(0, 1, 0)], [Vector3(-h.x, -h.y, -h.z), Vector3(s.x, 0, 0), Vector3(0, 0, s.z), Vector3(0, -1, 0)]]:
		grid(c + r * f[0], r * f[1], r * f[2], r * f[3], layer, tint, uvm, 2.0)
	fine = false; if col: solid(c, s, yaw)
func solid(c: Vector3, s: Vector3, yaw := 0.0) -> void:
	var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = s; cs.shape = b; cs.transform = M * Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), c); body.add_child(cs)
func ramp(a: Vector3, b: Vector3, w: float) -> void: # walkable slope, a and b on the surface centre line
	var d := b - a; var cs := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(w, .3, d.length()); cs.shape = s; var z := -d.normalized(); var x := Vector3.UP.cross(z).normalized(); var y := z.cross(x); cs.transform = M * Transform3D(Basis(x, y, z), (a + b) / 2 - y * .15); body.add_child(cs)
## roofs: solid from above for whoever can get up there, nothing to anybody below, and not part of the walking map
const ROOF := 16
var top: StaticBody3D
func deck(quads: Array) -> void:
	if top == null: top = StaticBody3D.new(); top.collision_layer = ROOF; top.collision_mask = 0; top.name = "roof"; body.add_child(top)
	var F := PackedVector3Array(); for q: Array in quads: for t: Array in [[0, 1, 2], [0, 2, 3]]:
		var a: Vector3 = M * q[t[0]]; var b: Vector3 = M * q[t[1]]; var c: Vector3 = M * q[t[2]]; if (b - a).cross(c - a).length() < .01: continue
		F.append_array([a, b, c] if (a - c).cross(a - b).y > 0 else [a, c, b])
	var s := ConcavePolygonShape3D.new(); s.set_faces(F); var cs := CollisionShape3D.new(); cs.shape = s; top.add_child(cs)
static var _size := {}
static func _tiny(key: String, sv: Vector3) -> bool:
	if not _size.has(key):
		var b := AABB(); var got := false
		for q: Dictionary in Lib.surfaces(key): for v: Vector3 in q.v: b = b.expand(v) if got else AABB(v, Vector3.ZERO); got = true
		_size[key] = b.size
	var z: Vector3 = _size[key] * sv; return maxf(z.x, maxf(z.y, z.z)) < 1.05 or z.y < 1.4 and maxf(z.x, z.z) < 2.6
func prop(id: String, p: Vector3, yaw := 0.0, o := {}) -> void: # o: s scale, c tint, col bool, pitch
	var key := "props/" + id; if not Lib.has_mesh(key): key = "gear/" + id
	var s: Variant = o.get("s", 1.0); var sv: Vector3 = s if s is Vector3 else Vector3.ONE * s; var r := Basis.from_euler(Vector3(deg_to_rad(o.get("pitch", 0.0)), deg_to_rad(yaw), deg_to_rad(o.get("roll", 0.0)))) * Basis.from_scale(sv); var B: Buf = bufs[2 if zone == "out" and _tiny(key, sv) else 0]; var tint := Color(o.get("c", "#ffffff")); var bb := AABB(); var first := true; var nb := M.basis * r.inverse().transposed()
	var n0 := B.P.size()
	for q: Dictionary in Lib.surfaces(key):
		var lay: String = q.layer; if lay == "*": lay = "metal"
		var ly := Vector2(Lib.wl(lay if Lib.world_layers.has(lay) else "white"), 1 if q.emit else 0); var c := (Color(q.color) if (q.color as String).begins_with("#") else Color("#b0a080")) * (Color.WHITE if q.emit else tint); var v: PackedVector3Array = q.v; var n: PackedVector3Array = q.n; var uv: PackedVector2Array = q.uv
		for i in v.size():
			B.I.append(B.P.size()); B.P.append(M * (p + r * v[i])); B.N.append((nb * n[i]).normalized()); B.U.append(uv[i]); B.L.append(ly); B.C.append(c)
			if first: bb = AABB(v[i], Vector3.ZERO); first = false
			else: bb = bb.expand(v[i])
	if zone == "out" and B == bufs[0]: _copy(B, bufs[3], n0)
	if o.get("col", true): var ins: float = o.get("inset", 0.0); solid(p + Basis(Vector3.UP, deg_to_rad(yaw)) * (bb.get_center() * sv), (bb.size * sv - Vector3(ins, 0, ins)).max(Vector3.ONE * .04), yaw)

static func _copy(B: Buf, F: Buf, n0: int) -> void:
	for i in B.P.size() - n0: F.I.append(F.P.size() + i)
	F.P.append_array(B.P.slice(n0)); F.N.append_array(B.N.slice(n0)); F.U.append_array(B.U.slice(n0)); F.L.append_array(B.L.slice(n0)); F.C.append_array(B.C.slice(n0))
# ---- architecture
static func cut(ops: Array, ax: String, at: float, lo: float, hi: float, y0: float, y1: float) -> Array:
	var o := []
	for q: Op in ops:
		if q.ax == ax and absf(q.at - at) < .16 and q.c1 > lo and q.c0 < hi and q.y1 > y0 and q.y0 < y1: o.append(q)
	o.sort_custom(func(a: Op, b: Op) -> bool: return a.c0 < b.c0); return o
## one wall face. at = finished face, line = centre line. sgn = direction the face looks along its axis.
func wall(ax: String, at: float, line: float, lo: float, hi: float, y0: float, y1: float, sgn: float, bands: Array, ops: Array, ao := Callable(), trim := "", col := true) -> void:
	var n := Vector3(sgn, 0, 0) if ax == "x" else Vector3(0, 0, sgn); var P := func(t: float, y: float) -> Vector3: return Vector3(at, y, t) if ax == "x" else Vector3(t, y, at)
	var rects := []; var hs := cut(ops, ax, line, lo, hi, y0, y1); var br := [lo, hi] # columns between door edges; doors may stand one above another
	for q: Op in hs: br.append(clampf(q.c0, lo, hi)); br.append(clampf(q.c1, lo, hi))
	br.sort()
	for i in br.size() - 1:
		var a: float = br[i]; var b: float = br[i + 1]; if b - a < .002: continue
		var y := y0; var here := hs.filter(func(q: Op) -> bool: return q.c0 < (a + b) / 2 and q.c1 > (a + b) / 2); here.sort_custom(func(p: Op, q: Op) -> bool: return p.y0 < q.y0)
		for q: Op in here:
			if q.y0 > y + .01: rects.append([a, b, y, q.y0])
			y = maxf(y, q.y1)
		if y < y1 - .01: rects.append([a, b, y, y1])
	for q: Op in hs:
		# reveals to the centre line
		var dp := Vector3(line - at, 0, 0) if ax == "x" else Vector3(0, 0, line - at); var al := Vector3(0, 0, 1) if ax == "x" else Vector3(1, 0, 0); var h := minf(q.y1, y1) - maxf(q.y0, y0); var jl: String = trim if trim != "" else bands[0][0]; var jt: Color = Color("#8a7a66") if trim != "" else bands[0][1]
		grid(P.call(q.c0, q.y1), dp, Vector3(0, -h, 0), al, jl, jt); grid(P.call(q.c1, q.y1), dp, Vector3(0, -h, 0), -al, jl, jt); grid(P.call(q.c0, q.y1), dp, al * (q.c1 - q.c0), Vector3.DOWN, jl, jt)
		if q.y0 > y0 + .05: grid(P.call(q.c0, q.y0), dp, al * (q.c1 - q.c0), Vector3.UP, jl, jt)
		if trim != "" and q.trim: for e: Array in [[q.c0 - .09, q.c0, maxf(q.y0, y0), q.y1 + .09], [q.c1, q.c1 + .09, maxf(q.y0, y0), q.y1 + .09], [q.c0, q.c1, q.y1, q.y1 + .09]]: grid((P.call(e[0], e[3]) as Vector3) + n * .015, al * (e[1] - e[0]), Vector3(0, e[2] - e[3], 0), n, trim, Color("#a89880"), 1.0, 3.0)
	for r: Array in rects:
		if col: var th := absf(at - line) + .02; var mid := (at + line) / 2; solid(Vector3(mid, (r[2] + r[3]) / 2, (r[0] + r[1]) / 2) if ax == "x" else Vector3((r[0] + r[1]) / 2, (r[2] + r[3]) / 2, mid), Vector3(th, r[3] - r[2], r[1] - r[0]) if ax == "x" else Vector3(r[1] - r[0], r[3] - r[2], th))
		var yb := y0
		for b: Array in bands: # [layer, tint, top height above y0, uv/m]
			var a := maxf(r[2], yb); var e := minf(r[3], y0 + b[2]); yb = y0 + b[2]
			if e - a > .01: grid(P.call(r[0], e), (Vector3(0, 0, 1) if ax == "x" else Vector3(1, 0, 0)) * (r[1] - r[0]), Vector3(0, a - e, 0), n, b[0], b[1], b[3], 1.0, 0, ao, Vector2(r[0], -e + (y0 + b[2])) * b[3])
## whole room. s: floor/ftint/fuv, ceil, bands, h, trim, skip ("" or letters nsew to omit), wet
func room(x0: float, x1: float, z0: float, z1: float, y: float, h: float, s: Dictionary, ops: Array) -> void:
	var bx := Vector3((x0 + x1) / 2, y + h / 2, (z0 + z1) / 2); var hx := Vector3(x1 - x0, h, z1 - z0) / 2; var ao := func(p: Vector3) -> float:
		var d := (hx - (p - bx).abs()).max(Vector3.ZERO); var e := [d.x, d.y, d.z]; e.sort(); return clampf(.5 + .55 * e[1], .5, 1.0)
	var sk: String = s.get("skip", "")
	if not sk.contains("f"):
		for q: Array in around(x0, x1, z0, z1, s.get("hole", [])): grid(Vector3(q[0], y, q[2]), Vector3(q[1] - q[0], 0, 0), Vector3(0, 0, q[3] - q[2]), Vector3.UP, s.floor, s.get("ftint", Color.WHITE), s.get("fuv", .5), 1.0, 2 if s.get("wet", false) else 0, ao, Vector2(q[0], q[2]) * s.get("fuv", .5)); solid(Vector3((q[0] + q[1]) / 2, y - .12, (q[2] + q[3]) / 2), Vector3(q[1] - q[0], .24, q[3] - q[2]))
		if s.has("hole"): var q: Array = s.hole; var dn := Vector3(0, -.3, 0); for e: Array in [[Vector3(q[0], y, q[2]), Vector3(q[1] - q[0], 0, 0), Vector3(0, 0, 1)], [Vector3(q[0], y, q[3]), Vector3(q[1] - q[0], 0, 0), Vector3(0, 0, -1)], [Vector3(q[0], y, q[2]), Vector3(0, 0, q[3] - q[2]), Vector3(1, 0, 0)], [Vector3(q[1], y, q[2]), Vector3(0, 0, q[3] - q[2]), Vector3(-1, 0, 0)]]: grid(e[0], e[1], dn, e[2], "wood_dark", Color("#a09080"), .5, 3)
	if s.get("ceil", "") != "":
		for q: Array in around(x0, x1, z0, z1, s.get("chole", [])): grid(Vector3(q[0], y + h, q[2]), Vector3(q[1] - q[0], 0, 0), Vector3(0, 0, q[3] - q[2]), Vector3.DOWN, s.ceil, s.get("ctint", Color("#c8c0b0")), .5, 1.2, 0, ao)
	var b: Array = s.bands.duplicate(true); b[-1][2] = h; var tr: String = s.get("trim", "wood_dark")
	if not sk.contains("w"): wall("x", x0 + T, x0, z0 + T, z1 - T, y, y + h, 1, b, ops, ao, tr)
	if not sk.contains("e"): wall("x", x1 - T, x1, z0 + T, z1 - T, y, y + h, -1, b, ops, ao, tr)
	if not sk.contains("n"): wall("z", z0 + T, z0, x0 + T, x1 - T, y, y + h, 1, b, ops, ao, tr)
	if not sk.contains("s"): wall("z", z1 - T, z1, x0 + T, x1 - T, y, y + h, -1, b, ops, ao, tr)
## a floor with a stairwell in it, as up to four pieces
static func around(x0: float, x1: float, z0: float, z1: float, h: Array) -> Array:
	if h.is_empty(): return [[x0, x1, z0, z1]]
	return [[x0, x1, z0, h[2]], [x0, x1, h[3], z1], [x0, h[0], h[2], h[3]], [h[1], x1, h[2], h[3]]].filter(func(q: Array) -> bool: return q[1] - q[0] > .02 and q[3] - q[2] > .02)
func quad4(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, layer: String, tint: Color, uvm := .5) -> void: # any flat four-sided piece; texture runs level
	var B: Buf = bufs[0]; var i := B.P.size(); var u := Vector3.UP.cross(n).normalized(); if u.length() < .1: u = Vector3.RIGHT
	var v := n.cross(u); for p: Vector3 in [a, b, c, d]: B.P.append(M * p); B.N.append(M.basis * n); B.U.append(Vector2(p.dot(u), -p.dot(v)) * uvm); B.L.append(Vector2(Lib.wl(layer), 0)); B.C.append(tint)
	var fl := (c - a).cross(b - a).dot(n) < 0; B.I.append_array(PackedInt32Array([i, i + 2, i + 1, i, i + 3, i + 2] if fl else [i, i + 1, i + 2, i, i + 2, i + 3]))
func gable2(x0: float, x1: float, z0: float, z1: float, y: float, h: float, layer: String, tint: Color, wl: String, wt: Color, over := .45, trim := Color("#cfc6b4")) -> void: # ridge along z
	var xm := (x0 + x1) / 2; var run := (x1 - x0) / 2; var k := (run + over) / run
	for s in [-1, 1]:
		var e := Vector3(s * (run + over), -h * k, 0); var n := Vector3(s * h, run, 0).normalized(); var L := Vector3(0, 0, z1 - z0 + over * 2); var o := Vector3(xm, y + h, z0 - over); grid(o, L, e, n, layer, tint, .5, 1.5); grid(o - Vector3(0, .08, 0), L, e, -n, "wood", Color("#6a6058"), .5, 3); grid(o + e, L, Vector3(0, -.14, 0), Vector3(s, 0, 0), "wood", trim, .5, 3)
		deck([[o, o + L, o + L + e, o + e]])
		for q: Array in [[z0 - over, -1.0], [z1 + over, 1.0]]: grid(Vector3(xm, y + h, q[0]), e, Vector3(0, -.16, 0), Vector3(0, 0, q[1]), "wood", trim, .5, 3)
	for q: Array in [[z0 - T, -1.0], [z1 + T, 1.0]]: quad4(Vector3(x0 - T, y, q[0]), Vector3(xm, y + h, q[0]), Vector3(xm, y + h, q[0]), Vector3(x1 + T, y, q[0]), Vector3(0, 0, q[1]), wl, wt)
func hip(x0: float, x1: float, z0: float, z1: float, y: float, h: float, inset: float, layer: String, tint: Color, over := .5) -> void:
	x0 -= over; x1 += over; z0 -= over; z1 += over; var zm := (z0 + z1) / 2; var a := Vector3(x0, y, z0); var b := Vector3(x1, y, z0); var c := Vector3(x1, y, z1); var d := Vector3(x0, y, z1); var r0 := Vector3(x0 + inset, y + h, zm); var r1 := Vector3(x1 - inset, y + h, zm)
	for q: Array in [[a, b, r1, r0], [c, d, r0, r1], [b, c, r1, r1], [d, a, r0, r0]]: var n: Vector3 = (q[1] - q[0] as Vector3).cross(q[2] - q[0]).normalized(); n = n if n.y > 0 else -n; quad4(q[0], q[1], q[2], q[3], n, layer, tint)
	deck([[a, b, r1, r0], [c, d, r0, r1], [b, c, r1, r1], [d, a, r0, r0]])
	grid(a, Vector3(x1 - x0, 0, 0), Vector3(0, 0, z1 - z0), Vector3.DOWN, "wood", Color("#6a6058"), .5, 4); for q: Array in [[a, Vector3(x1 - x0, 0, 0), Vector3(0, 0, -1)], [d, Vector3(x1 - x0, 0, 0), Vector3(0, 0, 1)], [a, Vector3(0, 0, z1 - z0), Vector3(-1, 0, 0)], [b, Vector3(0, 0, z1 - z0), Vector3(1, 0, 0)]]: grid(q[0] + Vector3(0, .1, 0), q[1], Vector3(0, -.22, 0), q[2], "wood", Color("#cfc6b4"), .5, 4)
func rail(a: Vector3, b: Vector3, tint: Color, h := .92, post := true) -> void: # balusters between two points at the same height
	var d := b - a; var L := d.length(); if L < .1: return
	var ax := absf(d.x) > absf(d.z); var bar := Vector3(L, .06, .08) if ax else Vector3(.08, .06, L); for y: float in [.1, h]: block((a + b) / 2 + Vector3(0, y, 0), bar, "wood", tint, .5, false)
	var n := maxi(2, roundi(L / .24)); for i in range(1, n): block(a + d * i / n + Vector3(0, h / 2 + .05, 0), Vector3(.035, h - .08, .035), "wood", tint, .5, false)
	if post: for p: Vector3 in [a, b]: block(p + Vector3(0, h / 2 + .05, 0), Vector3(.1, h + .1, .1), "wood", tint, .5, false)
	solid((a + b) / 2 + Vector3(0, h / 2, 0), Vector3(L, h, .08) if ax else Vector3(.08, h, L))
func shell(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, layer: String, tint: Color, uvm: float, ops: Array) -> void: # outside faces
	var b := [[layer, tint, y1 - y0, uvm]]; var ao := func(p: Vector3) -> float: return clampf(.55 + (p.y - y0) * .5, .55, 1.0) * clampf(.7 + (y1 - p.y) * .35, .7, 1.0)
	wall("x", x0 - T, x0, z0 - T, z1 + T, y0, y1, -1, b, ops, ao, ""); wall("x", x1 + T, x1, z0 - T, z1 + T, y0, y1, 1, b, ops, ao, ""); wall("z", z0 - T, z0, x0 - T, x1 + T, y0, y1, -1, b, ops, ao, ""); wall("z", z1 + T, z1, x0 - T, x1 + T, y0, y1, 1, b, ops, ao, "")
func gable(x0: float, x1: float, z0: float, z1: float, y: float, h: float, layer: String, tint: Color, wallL: String, wt: Color, over := .5) -> void: # ridge along x
	var zm := (z0 + z1) / 2; var run := (z1 - z0) / 2; var k := (run + over) / run
	for s in [-1, 1]:
		var e := Vector3(0, -h * k, s * (run + over)); var n := Vector3(0, run, s * h).normalized(); grid(Vector3(x0 - over, y + h, zm), Vector3(x1 - x0 + over * 2, 0, 0), e, n, layer, tint, .5, 1.5); grid(Vector3(x0 - over, y + h - .08, zm), Vector3(x1 - x0 + over * 2, 0, 0), e, -n, "wood", Color("#6a6058"), .5, 3)
		var o := Vector3(x0 - over, y + h, zm); var L := Vector3(x1 - x0 + over * 2, 0, 0); deck([[o, o + L, o + L + e, o + e]])
		grid(Vector3(x0 - over, y + h - h * k, zm + s * (run + over)), Vector3(x1 - x0 + over * 2, 0, 0), Vector3(0, -.14, 0), Vector3(0, 0, s), "wood", Color("#cfc6b4"), .5, 3)
	for q: Array in [[x0 - T, -1.0], [x1 + T, 1.0]]:
		var B: Buf = bufs[0]; var i := B.P.size(); var n := Vector3(q[1], 0, 0); var t := [Vector3(q[0], y, z0 - T), Vector3(q[0], y + h, zm), Vector3(q[0], y, z1 + T)]
		for v: Vector3 in t: B.P.append(M * v); B.N.append(M.basis * n); B.U.append(Vector2(v.z, -v.y) * .5); B.L.append(Vector2(Lib.wl(wallL), 0)); B.C.append(wt)
		var fl: bool = (t[2] - t[0] as Vector3).cross(t[1] - t[0]).dot(n) < 0; B.I.append_array(PackedInt32Array([i, i + 2, i + 1] if fl else [i, i + 1, i + 2]))
func steps(x0: float, x1: float, za: float, zb: float, ya: float, yb: float, n: int, layer: String, tint: Color) -> void: # visual treads + ramp
	for i in n:
		var u0 := float(i) / n; var u1 := float(i + 1) / n; var z0 := lerpf(za, zb, u0); var z1 := lerpf(za, zb, u1); var y := lerpf(ya, yb, u1 if yb > ya else u0); var yp := lerpf(ya, yb, u0 if yb > ya else u1)
		grid(Vector3(x0, y, minf(z0, z1)), Vector3(x1 - x0, 0, 0), Vector3(0, 0, absf(z1 - z0)), Vector3.UP, layer, tint, .5, 2); var zr := z0 if yb > ya else z1; grid(Vector3(x0, y, zr), Vector3(x1 - x0, 0, 0), Vector3(0, yp - y, 0), Vector3(0, 0, signf(za - zb) if yb > ya else signf(zb - za)), layer, tint.darkened(.35), .5, 2)
	ramp(Vector3((x0 + x1) / 2, ya, za), Vector3((x0 + x1) / 2, yb, zb), x1 - x0)

# ---- light baking
var lamps: Variant = null; var packed: Array = [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
func bake() -> void: # thread safe: touches only this zone's buffers, and whichever lamps it was handed
	var ls = lamps if lamps != null else LightField.in_zone(zone); var near: Array[LightField.L] = []
	var box := AABB(); var got := false
	for B: Buf in bufs: for p in B.P: box = box.expand(p) if got else AABB(p, Vector3.ZERO); got = true
	bounds = box
	for l in ls: if box.grow(l.r).has_point(l.pos): near.append(l)
	for B: Buf in bufs:
		B.G.resize(B.P.size()); for i in B.P.size(): B.G[i] = LightField.bake_point(B.P[i], B.N[i], zone, near)
	for k in 4:
		var B: Buf = bufs[k]; var g := PackedFloat32Array(); g.resize(B.G.size() * 3); for i in B.G.size(): var v := B.G[i]; g[i * 3] = v.x; g[i * 3 + 1] = v.y; g[i * 3 + 2] = v.z
		packed[k] = g
func attach() -> void: if mi.get_parent() == null: add_child(mi); add_child(body)
var stale := true
func commit() -> void:
	stale = false
	attach()
	tris = 0; full = ArrayMesh.new(); plain = null; for k: int in [0, 1]: _hang(full, k)
	if bufs[3].P.size(): plain = ArrayMesh.new(); for k: int in [3, 1]: _hang(plain, k)
	mi.mesh = plain if plain and plainly else full
	if bufs[2].P.size():
		if small == null: small = MeshInstance3D.new(); small.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(small)
		var s := ArrayMesh.new(); _hang(s, 2); small.mesh = s
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if draw_far > 0 and zone != "out": mi.visibility_range_end = draw_far
var plainly := false
func seen_from(p: Vector3, haze: float) -> void: # how much of this piece of town is worth drawing from here
	if mi.mesh == null or zone != "out": return
	var d := p.distance_to(p.clamp(bounds.position, bounds.end)); mi.visible = d < haze; if small: small.visible = d < VANISH
	var x := d > (30.0 if plainly else 36.0); if x != plainly and plain: plainly = x; mi.mesh = plain if x else full
func _hang(m: ArrayMesh, k: int) -> void:
	var B: Buf = bufs[k]; if B.P.is_empty(): return
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = B.P; a[Mesh.ARRAY_NORMAL] = B.N; a[Mesh.ARRAY_TEX_UV] = B.U; a[Mesh.ARRAY_TEX_UV2] = B.L; a[Mesh.ARRAY_COLOR] = B.C; a[Mesh.ARRAY_CUSTOM0] = packed[k]; a[Mesh.ARRAY_INDEX] = B.I; tris += B.I.size() / 3
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mat: ShaderMaterial = Lib.world_mat if k != 2 else Lib.small_mat()
	if k == 1:
		if wet_mat == null: wet_mat = Lib.new_world_mat()
		mat = wet_mat; var c := bounds.get_center(); var L = LightField.in_zone(zone); L.sort_custom(func(x: LightField.L, y: LightField.L) -> bool: return x.pos.distance_squared_to(c) < y.pos.distance_squared_to(c)); var ps := PackedVector3Array(); var cs := PackedVector3Array()
		for i in mini(8, L.size()): ps.append(L[i].pos); cs.append(Vector3(L[i].col.r, L[i].col.g, L[i].col.b) * minf(L[i].power, 1.6) * .8)
		mat.set_shader_parameter("wl_n", ps.size()); ps.resize(8); cs.resize(8); mat.set_shader_parameter("wl_pos", ps); mat.set_shader_parameter("wl_col", cs)
	m.surface_set_material(m.get_surface_count() - 1, mat)
