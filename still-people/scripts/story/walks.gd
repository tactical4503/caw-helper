class_name Walks
extends RefCounted
## How people get about: along the pavements, over at the corners, and through the cuts everybody knows. Built once from the plan and
## checked against the ground, so nobody's route goes through a wall.
var A := AStar3D.new(); var map: RID; var cells := {}; var n := 0; var space: PhysicsDirectSpaceState3D
static func open(w: World3D) -> Walks:
	if not ResourceLoader.exists("res://assets/walks.res"): return make(w)
	var W := new(); W.map = w.navigation_map; W.space = w.direct_space_state; var m: WalkMap = load("res://assets/walks.res")
	for i in m.at.size(): W._add(m.at[i], m.weight[i])
	for i in range(0, m.joins.size(), 2): W.A.connect_points(m.joins[i], m.joins[i + 1])
	return W
func pack() -> WalkMap:
	var m := WalkMap.new(); for i in n:
		m.at.append(A.get_point_position(i)); m.weight.append(A.get_point_weight_scale(i)); for j in A.get_point_connections(i): if j > i: m.joins.append(i); m.joins.append(j)
	return m
static func make(w: World3D) -> Walks:
	var W := new(); W.map = w.navigation_map; W.space = w.direct_space_state
	for id: String in Plan.ROADS:
		var R: Dictionary = Plan.ROADS[id]; var off: float = float(R.h) + float(R.s) * .5 if R.s > 0 else maxf(float(R.h) - .8, 0.0)
		if id == "back": W._chain(Plan.edge(id, 0), 1.15); continue
		var L := W._chain(Plan.edge(id, off), 1.0 if R.s > 0 else 1.2); var Q := W._chain(Plan.edge(id, -off), 1.0 if R.s > 0 else 1.2)
		for i in L.size(): if L[i] >= 0 and Q[i] >= 0 and (i % 5 == 2 or i == L.size() - 1): var m := W._pt((W.A.get_point_position(L[i]) + W.A.get_point_position(Q[i])) / 2, 1.9); if m >= 0: W._join(L[i], m); W._join(m, Q[i])
	for id: String in Plan.PATHS: W._chain(Plan.edge(id, 0), 1.0)
	for a in W.A.get_point_ids(): # where two ways come within a stride or two of each other, they are one way
		var p := W.A.get_point_position(a); var c := Vector2i(floori(p.x / 4), floori(p.z / 4))
		for x in range(-1, 2): for y in range(-1, 2): for b: int in W.cells.get(c + Vector2i(x, y), []): if b > a and not W.A.are_points_connected(a, b) and p.distance_to(W.A.get_point_position(b)) < 3.4: W._join(a, b)
	return W
func _pt(p: Vector3, w: float) -> int:
	var q := NavigationServer3D.map_get_closest_point(map, p); if Vector2(q.x - p.x, q.z - p.z).length() > .7 or absf(q.y - p.y) > .8: return -1
	q.y = ground(q); return _add(q, w)
func _add(q: Vector3, w: float) -> int: A.add_point(n, q, w); (cells.get_or_add(Vector2i(floori(q.x / 4), floori(q.z / 4)), []) as Array).append(n); n += 1; return n - 1
func ground(p: Vector3) -> float: var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * .9, p + Vector3.DOWN * 1.3, 1)); return h.position.y if h.size() else p.y
func _chain(E: PackedVector2Array, w: float) -> Array:
	var o := []; var last := -1; for i in E.size():
		var p := Vector3(E[i].x, .2, E[i].y); var road := false; for id: String in Plan.ROADS: if Plan.near(id, E[i])[2] < float(Plan.ROADS[id].h) - .9 and Plan.ROADS[id].s > 0: road = true
		var k := _pt(p, w * (1.6 if road else 1.0)); o.append(k); if k >= 0 and last >= 0: _join(last, k)
		if k >= 0: last = k
	return o
func _join(a: int, b: int) -> void:
	if a == b: return
	var p := A.get_point_position(a); var q := A.get_point_position(b); var d := p.distance_to(q); if d > 7.0 or d < .05: return
	if long(NavigationServer3D.map_get_path(map, p, q, true)) < d * 1.35 + .5: A.connect_points(a, b)
static func long(P: PackedVector3Array) -> float:
	if P.size() < 2: return INF
	var s := 0.0; for i in P.size() - 1: s += P[i].distance_to(P[i + 1])
	return s
## [nearest usable point on the network, the walk to it]
func _reach(p: Vector3) -> Array:
	var C := []; var c := Vector2i(floori(p.x / 4), floori(p.z / 4)); var r := 1
	while C.size() < 3 and r < 8:
		C = []; for x in range(-r, r + 1): for y in range(-r, r + 1): for k: int in cells.get(c + Vector2i(x, y), []): C.append([A.get_point_position(k).distance_to(p), k])
		r += 1
	C.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var best := []; var bl := INF
	for i in mini(3, C.size()): var P := NavigationServer3D.map_get_path(map, p, A.get_point_position(C[i][1]), true); var L := long(P); if P.size() and P[-1].distance_to(A.get_point_position(C[i][1])) < 1.2 and L < bl: bl = L; best = [C[i][1], P]
	return best
## The whole way from here to there. side: how far off the middle of the pavement this person likes to walk.
func route(a: Vector3, b: Vector3, side := 0.0) -> PackedVector3Array:
	var near := a.distance_to(b); if near < 14.0: var D := NavigationServer3D.map_get_path(map, a, b, true); if long(D) < near * 1.8 + 3.0: return D
	var s := _reach(a); var e := _reach(b); if s.is_empty() or e.is_empty(): return NavigationServer3D.map_get_path(map, a, b, true)
	var M := A.get_point_path(s[0], e[0]); if M.is_empty(): return NavigationServer3D.map_get_path(map, a, b, true)
	var o: PackedVector3Array = s[1]; for i in range(1, M.size() - 1):
		var d := (M[i + 1] - M[i - 1]); d.y = 0; var p := M[i]; if d.length() > .1: p += Vector3(-d.z, 0, d.x).normalized() * side
		o.append(p)
	var T := NavigationServer3D.map_get_path(map, A.get_point_position(e[0]), b, true); o.append_array(T); return o
