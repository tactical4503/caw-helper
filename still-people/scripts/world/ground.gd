class_name Ground
extends RefCounted
## Lays the town's ground from the plan. The land is cut into small squares; each square is divided between roadway, pavement, yards,
## paths and lawn so that nothing overlaps and nothing is drawn twice, and buildings with cellars get a real hole.
const CELL := 3.0
const LOOK := {asphalt = ["asphalt", "#d0c8d8", .4, 2], sidewalk = ["sidewalk", "#ffffff", .5, 2], lawn = ["lawn", "#e8e4d0", .4, 0], gravel = ["gravel", "#d8d0c8", .4, 0], soil = ["soil", "#d8c8b8", .4, 0], dirt = ["dirt", "#e0d8d0", .4, 0], grass = ["grass", "#ffffff", .4, 0]}
const CURB := .1
static func build(l: Level) -> void:
	var t0 := Time.get_ticks_msec(); var B := Plan.BOUNDS; var hold := {}; var tri := {} # square -> shapes laid over it, in order of who wins
	var put := func(poly: PackedVector2Array, soil: String, rank: int) -> void:
		var r := Rect2(poly[0], Vector2.ZERO); for v in poly: r = r.expand(v)
		for i in range(floori(r.position.x / CELL), floori(r.end.x / CELL) + 1): for j in range(floori(r.position.y / CELL), floori(r.end.y / CELL) + 1): (hold.get_or_add(Vector2i(i, j), []) as Array).append([rank, poly, soil])
	for f: Array in l.FOOT:
		if f[1] - f[0] < .1: continue
		var P := PackedVector2Array(); for c: Vector3 in [Vector3(f[0], 0, f[2]), Vector3(f[1], 0, f[2]), Vector3(f[1], 0, f[3]), Vector3(f[0], 0, f[3])]: var w := (f[4] as Transform3D) * c; P.append(Vector2(w.x, w.z))
		put.call(P, "", 0)
	for id: String in Plan.ROADS:
		var R: Dictionary = Plan.ROADS[id]; var soil: String = R.get("soil", "asphalt"); var low: bool = id == "back"; var L := Plan.line(id); var h: float = R.h; var w: float = h + R.s
		for pass_ in 2:
			var off := h if pass_ == 0 else w; if pass_ == 1 and R.s <= 0: continue
			var a := Plan.edge(id, off); var b := Plan.edge(id, -off); for i in L.size() - 1: put.call(PackedVector2Array([a[i], a[i + 1], b[i + 1], b[i]]), soil if pass_ == 0 else "sidewalk", (1 if not low else 4) if pass_ == 0 else 2)
			if R.has("bulb"): put.call(_disc(L[-1], R.bulb + (0.0 if pass_ == 0 else float(R.s)), 20), "asphalt" if pass_ == 0 else "sidewalk", 1 if pass_ == 0 else 2)
		if not R.has("bulb"): # a street that ends on another is rounded off under it
			for e in [0, -1]: if not low: put.call(_disc(L[e], h, 12), soil, 1)
	for a: Array in Plan.AREAS: put.call(Plan.area(a), a[1], 3)
	for id: String in Plan.PATHS: var L := Plan.line(id); var o: float = Plan.PATHS[id].w / 2; var a := Plan.edge(id, o); var b := Plan.edge(id, -o); for i in L.size() - 1: put.call(PackedVector2Array([a[i], a[i + 1], b[i + 1], b[i]]), Plan.PATHS[id].soil, 4)
	for i in range(floori(B.position.x / CELL), ceili(B.end.x / CELL)): for j in range(floori(B.position.y / CELL), ceili(B.end.y / CELL)):
		var c := Vector2(i, j) * CELL; var left: Array = [PackedVector2Array([c, c + Vector2(CELL, 0), c + Vector2(CELL, CELL), c + Vector2(0, CELL)])]; var k := l.out(c.x + 1, c.y + 1); var T: PackedVector3Array = tri.get_or_add(k, PackedVector3Array())
		var over: Array = hold.get(Vector2i(i, j), []); over.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
		for q: Array in over:
			var rest := []
			for piece: PackedVector2Array in left:
				if q[2] != "": for s in Geometry2D.intersect_polygons(piece, q[1]): _lay(k, T, s, q[2])
				rest.append_array(Geometry2D.clip_polygons(piece, q[1]))
			left = rest; if left.is_empty(): break
		for piece: PackedVector2Array in left: _lay(k, T, piece, "lawn" if c.x > -76 + 5 * sin(c.y * .13) + 4 * sin(c.y * .41 + c.x * .3) and c.y > -84 + 5 * sin(c.x * .11) + 3 * sin(c.x * .37) else "grass")
		tri[k] = T
	_curbs(l, tri)
	for k: Kit in tri: var sh := ConcavePolygonShape3D.new(); sh.backface_collision = true; sh.set_faces(tri[k]); var cs := CollisionShape3D.new(); cs.shape = sh; k.body.add_child(cs)
	if OS.has_environment("SP_TIME"): print("ground ms ", Time.get_ticks_msec() - t0)
static func _disc(c: Vector2, r: float, n: int) -> PackedVector2Array:
	var o := PackedVector2Array(); for k in n: o.append(c + Vector2.from_angle(TAU * k / n) * r)
	return o
static func _lay(k: Kit, T: PackedVector3Array, raw: PackedVector2Array, soil: String) -> void:
	var s := PackedVector2Array(); for v in raw: if s.is_empty() or s[-1].distance_to(v) > .004: s.append(v)
	while s.size() > 1 and s[0].distance_to(s[-1]) <= .004: s.remove_at(s.size() - 1)
	if s.size() < 3: return
	var area := 0.0; for i in s.size(): area += s[i].cross(s[(i + 1) % s.size()])
	if absf(area) < .0004: return
	var ix := Geometry2D.triangulate_polygon(s); if ix.is_empty(): s = Geometry2D.convex_hull(s); s.remove_at(s.size() - 1); ix = Geometry2D.triangulate_polygon(s)
	var q: Array = LOOK[soil]; var b: Kit.Buf = k.bufs[1 if q[3] == 2 else 0]; var n := b.P.size(); var y := CURB if soil == "sidewalk" else 0.0; var ly := Vector2(Lib.wl(q[0]), q[3]); var tint := Color(q[1])
	for v in s: var d := .86 + .14 * sin(v.x * 1.7 + v.y * .9) * sin(v.y * 1.1 - v.x * .4); b.P.append(Vector3(v.x, y, v.y)); b.N.append(Vector3.UP); b.U.append(v * q[2]); b.L.append(ly); b.C.append(Color(tint.r * d, tint.g * d, tint.b * d))
	for i in range(0, ix.size(), 3):
		var a := ix[i]; var e := ix[i + 1]; var f := ix[i + 2]; if (s[e] - s[a]).cross(s[f] - s[a]) < 0: var g := e; e = f; f = g
		b.I.append_array(PackedInt32Array([n + a, n + e, n + f])); for m: int in [a, e, f]: T.append(Vector3(s[m].x, y, s[m].y))
## the upright of the kerb, both sides, wherever no other street breaks it
static func _curbs(l: Level, tri: Dictionary) -> void:
	for id: String in Plan.ROADS:
		var R: Dictionary = Plan.ROADS[id]; if R.s <= 0: continue
		var L := Plan.line(id); var runs := []
		for q: Array in [[R.h, 1.0, -1.0], [-R.h, -1.0, 1.0], [R.h + R.s, 1.0, 1.0], [-R.h - R.s, -1.0, -1.0]]: runs.append([Plan.edge(id, q[0]), q[2] * q[1], absf(q[0]) > R.h])
		if R.has("bulb"): for q: Array in [[R.bulb, false], [R.bulb + R.s, true]]: var a := _disc(L[-1], q[0], 24); a.append(a[0]); runs.append([a, 0.0, q[1]])
		for r: Array in runs: for i in (r[0] as PackedVector2Array).size() - 1:
			var a: Vector2 = r[0][i]; var b: Vector2 = r[0][i + 1]; var m := maxi(1, ceili(a.distance_to(b) / .7))
			for k in m:
				var p := a.lerp(b, float(k) / m); var e := a.lerp(b, float(k + 1) / m); var c := (p + e) / 2; var t := (e - p).normalized(); var nn := Vector2(-t.y, t.x)
				var up := Plan.surface(c + nn * .12); var dn := Plan.surface(c - nn * .12); if (up == "sidewalk") == (dn == "sidewalk"): continue
				var out := -nn if up == "sidewalk" else nn; var K := l.out(c.x, c.y); K.grid(Vector3(p.x, CURB, p.y), Vector3(e.x - p.x, 0, e.y - p.y), Vector3(0, -CURB, 0), Vector3(out.x, 0, out.y), "concrete", Color("#d8d0c8") if not r[2] else Color("#a8a890"), .5, 3)
				var T: PackedVector3Array = tri.get_or_add(K, PackedVector3Array()); var P := [Vector3(p.x, CURB, p.y), Vector3(e.x, CURB, e.y), Vector3(e.x, 0, e.y), Vector3(p.x, 0, p.y)]; for x: int in [0, 1, 2, 0, 2, 3]: T.append(P[x])
				tri[K] = T
