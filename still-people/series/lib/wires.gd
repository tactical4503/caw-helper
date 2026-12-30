class_name Wires
extends MeshInstance3D
## Every loose cable in a shot. Fixed-step rope physics, so a take is the same every time it is rendered.
class Rope:
	var p := PackedVector3Array(); var q := PackedVector3Array(); var seg := .1; var rad := .012; var dir := Vector3.ZERO; var stiff := .0; var tag := 0.0; var fray := true; var grip := .55; var tail := Vector3.INF; var heavy := 1.0
var R: Array[Rope] = []; var solids: Array[AABB] = []; var balls := []; var floor_y := 0.0; var mat: ShaderMaterial; var fmat: ShaderMaterial; var m := ArrayMesh.new()
func _init() -> void: mat = Cine.wire_mat(); fmat = Cine.actor_mat(); mesh = m; extra_cull_margin = 32; top_level = true
func add(start: Vector3, d: Vector3, length: float, rad: float, n: int, stiff := .0) -> Rope:
	var r := Rope.new(); r.seg = length / (n - 1); r.rad = rad; r.dir = d; r.stiff = stiff; r.tag = fposmod(R.size() * .377, 1.0)
	for i in n: var u := i * r.seg; r.p.append(Vector3(start.x + d.x * minf(u, .15), maxf(start.y + d.y * minf(u, .1) - maxf(u - .1, 0), floor_y + rad) , start.z + d.z * minf(u, .15) + maxf(u - .1 - start.y + floor_y, 0) * .5 + i * .004 * sin(i + R.size())))
	r.q = r.p.duplicate(); R.append(r); return r
## roots: one world position and direction per rope (or null to leave the end free)
func hang(roots: Array, back := Vector3(0, 0, -1)) -> void: # start again from where the roots are now; what reaches the floor trails behind him
	for i in R.size():
		var r := R[i]; var a: Vector3 = roots[i][0]; var d: Vector3 = roots[i][1]; for j in r.p.size():
			var u := j * r.seg; var o := a + d * minf(u, .12); var fall := maxf(u - .12, 0); var y := maxf(o.y - fall, floor_y + r.rad); r.p[j] = Vector3(o.x, y, o.z) + back * (fall - (o.y - y)) + Vector3(.012 * sin(j * 1.3 + i), 0, .012 * cos(j * 1.1 + i))
		r.q = r.p.duplicate()
func step(roots: Array, dt: float, sub := 6) -> void:
	var h := dt / sub; var old := []; for r in R: old.append(r.p[0])
	for s in sub:
		var k := float(s + 1) / sub
		for ri in R.size():
			var r := R[ri]; var P := r.p; var Q := r.q; var n := P.size(); var root = roots[ri]
			for i in n: var v := (P[i] - Q[i]) * .985; Q[i] = P[i]; P[i] += v.limit_length(.12) + Vector3(0, -9.8 * h * h, 0)
			for it in 4:
				if root != null: P[0] = (old[ri] as Vector3).lerp(root[0], k); if n > 2: P[1] = P[1].lerp(P[0] + (root[1] as Vector3) * r.seg, .6); P[2] = P[2].lerp(P[1] + ((root[1] as Vector3) + Vector3(0, -.8, 0)).normalized() * r.seg, .25 + r.stiff)
				if r.tail != Vector3.INF: P[n - 1] = r.tail
				for i in n - 1:
					var d := P[i + 1] - P[i]; var L := d.length(); if L < .0001: continue
					var c := d * ((L - r.seg) / L * .5); if i == 0 and root != null: P[1] -= c * 2
					else: P[i] += c; P[i + 1] -= c
				for i in range(0, n - 2): var d := P[i + 2] - P[i]; var L := d.length(); if L < r.seg * 1.5 and L > .0001: var c := d * ((L - r.seg * 1.5) / L * .25); P[i + 2] -= c; if i > 0: P[i] += c
			for i in range(1, n):
				var a := P[i]
				for b: Array in balls: # his own body: [centre, radius]
					var d: Vector3 = a - b[0]; var L := d.length(); if L < b[1] + r.rad: a = b[0] + d / maxf(L, .001) * (b[1] + r.rad); Q[i] = Q[i].lerp(a, .15)
				for b: AABB in solids:
					var e := b.grow(r.rad); if not e.has_point(a): continue
					var lo := a - e.position; var hi := e.end - a; var best := INF; var ax := 0; var sg := 1.0
					for x in 3:
						if lo[x] < best: best = lo[x]; ax = x; sg = -1.0
						if hi[x] < best: best = hi[x]; ax = x; sg = 1.0
					a[ax] += sg * best; Q[i] = Q[i].lerp(a, r.grip)
				if a.y < floor_y + r.rad: a.y = floor_y + r.rad; Q[i] = Q[i].lerp(a, r.grip * .8)
				P[i] = a
			r.p = P; r.q = Q
func draw() -> void:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); const S := 6
	for r in R:
		var pts := []; for i in r.p.size() - 1: # smooth between nodes
			var a := r.p[maxi(i - 1, 0)]; var b := r.p[i]; var c := r.p[i + 1]; var d := r.p[mini(i + 2, r.p.size() - 1)]
			for u: float in [0.0, .34, .67]: pts.append(b.cubic_interpolate(c, a, d, u))
		pts.append(r.p[-1]); var x := Vector3.ZERO; var l := 0.0; var base := V.size(); var tape := int(pts.size() * (.35 + .4 * r.tag))
		for i in pts.size():
			var t: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)] as Vector3).normalized(); if x == Vector3.ZERO: x = t.cross(Vector3(.3, .1, .9)).normalized()
			x = (x - t * x.dot(t)).normalized(); var z := t.cross(x); if i > 0: l += (pts[i] as Vector3).distance_to(pts[i - 1])
			for j in S: var n := x * cos(TAU * j / S) + z * sin(TAU * j / S); V.append(pts[i] + n * r.rad * (1.18 if i in [tape, tape + 1] else 1.0)); N.append(n); U.append(Vector2(float(j) / S, l)); C.append(Color(r.tag, 1.0 if i in [tape, tape + 1] and r.fray else 0.0, 0))
			if i > 0: for j in S: var a := base + (i - 1) * S + j; var b := base + (i - 1) * S + (j + 1) % S; I.append_array([a, b, b + S, a, b + S, a + S])
		if r.fray: # bare copper at the cut end
			var e: Vector3 = pts[-1]; var d := (e - pts[-2] as Vector3).normalized(); var sx := d.cross(Vector3(.4, .2, .8)).normalized(); var sz := d.cross(sx)
			for k in 5: var o := (sx * cos(TAU * k / 5) + sz * sin(TAU * k / 5)); var b := V.size(); var w := o.cross(d) * r.rad * .22; var p0 := e + o * r.rad * .5; var p1 := e + o * r.rad * 1.5 + d * (.045 + .012 * sin(k * 2.1)); for v: Vector3 in [p0 - w, p0 + w, p1]: V.append(v); N.append(o); U.append(Vector2(0, 0)); C.append(Color(r.tag, 0, 1)); I.append_array([b, b + 1, b + 2, b, b + 2, b + 1])
	m.clear_surfaces(); var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); m.surface_set_material(0, mat)
