class_name Plan
extends RefCounted
## The town on paper. Every street, junction, plot and footpath is here once: the ground, the houses, the routes people walk, the map
## screen and the overhead drawing in docs/town are all made from it. x runs east, y (world z) runs south, in metres.

## h: half the roadway. s: pavement each side (0 = none). Points that two streets share are junctions.
const ROADS := {
	alder = {n = "Alder Street", h = 3.7, s = 1.6, pts = [[-62, 1], [-36, -2], [-8, 2], [20, -2], [50, 0]]},
	mill = {n = "Mill Road", h = 3.5, s = 1.5, pts = [[-62, 54], [-66, 28], [-62, 1], [-59, -28], [-64, -58]]},
	quarry = {n = "Quarry Road", h = 3.2, s = 0.0, pts = [[-62, 1], [-84, 9], [-104, 0], [-110, -26], [-96, -52], [-64, -58]]},
	birch = {n = "Birch Lane", h = 3.2, s = 1.5, pts = [[-64, -58], [-38, -52], [-8, -58], [22, -52], [50, -50]]},
	jubilee = {n = "Jubilee Avenue", h = 4.0, s = 2.0, pts = [[50, -50], [53, -25], [50, 0], [48, 29], [50, 56]]},
	channel = {n = "Channel Row", h = 3.6, s = 1.8, pts = [[50, -50], [78, -46], [102, -55], [107, -76], [84, -90], [60, -86], [50, -70], [50, -50]]},
	pin = {n = "Pin Street", h = 3.3, s = 1.6, pts = [[48, 29], [66, 26], [92, 28], [113, 22], [117, 4]]},
	alley = {n = "Pin Alley", h = 2.6, s = 0.0, pts = [[117, 4], [116, -17], [98, -20.5], [78, -20], [53, -25]]},
	orchard = {n = "Orchard Street", h = 3.6, s = 1.6, pts = [[-62, 54], [-36, 58], [-8, 54], [20, 58], [50, 56]]},
	court = {n = "Orchard Court", h = 3.2, s = 1.5, pts = [[50, 56], [54, 72], [51, 92]], bulb = 8.0},
	commons = {n = "Commons Drive", h = 3.2, s = 1.5, pts = [[-62, 54], [-67, 74], [-60, 95], [-38, 102], [-16, 101]], bulb = 7.5},
	back = {n = "The Backs", h = 1.7, s = 0.0, soil = "gravel", pts = [[-59, -28], [-40, -33], [-8, -34], [24, -32], [40, -31], [52, -31]]}}
## Footpaths: the ways nobody paved but everybody uses.
const PATHS := {
	cut = {n = "the cut-through", w = 1.5, soil = "gravel", pts = [[-13, 5], [-14, 24], [-15, 34], [-13, 50]]},
	garden = {n = "the garden path", w = 1.3, soil = "dirt", pts = [[28, 4], [27, 21], [8, 27], [-14, 24]]},
	green = {n = "the green path", w = 1.6, soil = "gravel", pts = [[-9, 58], [-11, 72], [-11.5, 90], [-14, 94]]},
	yard = {n = "the yard path", w = 1.4, soil = "gravel", pts = [[-10.5, 69], [2, 70], [12, 61]]},
	studio = {n = "the studio walk", w = 1.6, soil = "sidewalk", pts = [[78, -50], [78, -55]]},
	mast = {n = "the mast track", w = 1.6, soil = "dirt", pts = [[53, -66], [66, -76], [84, -85]]},
	woods = {n = "the woods path", w = 1.3, soil = "dirt", pts = [[-104, -40], [-90, -46], [-74, -43], [-61, -34]]},
	steps = {n = "Mill steps", w = 1.4, soil = "gravel", pts = [[-61, -20], [-52, -22], [-46, -31]]}}
const DISTRICTS := {alder = ["Alder Street", [-6, -14]], birch = ["Birch Lane", [-6, -70]], orchard = ["Orchard Court", [24, 48]], commons = ["The Commons", [-44, 86]], jubilee = ["Jubilee District", [84, 6]], channel = ["Channel Row", [80, -70]], out = ["The Outskirts", [-92, -26]]}
const BOUNDS := Rect2(-126, -112, 254, 236)
## Areas with their own ground: car parks and yards, as [name, soil, corners]. A fourth name says whose plot the corners are measured in.
const AREAS := [
	["lot", "asphalt", [[56.2, -14.6], [76, -14.6], [76, 14.6], [56.2, 14.6]]], ["motel", "asphalt", [[-14, .4], [13, .4], [13, -7.5], [-14, -7.5]], "k"], ["apt", "asphalt", [[-52, 78], [-30, 80], [-30, 87], [-54, 87]]], ["pump", "asphalt", [[57.5, -42.2], [71, -42.2], [71, -28], [58, -28]]],
	["studio", "asphalt", [[64, -80], [92, -80], [92, -73], [64, -73]]], ["mill", "gravel", [[-100, -22], [-68, -20], [-68, -6], [-98, -4]]], ["play", "soil", [[-31, 84], [-20, 84], [-20, 93], [-31, 93]]], ["scrap", "dirt", [[-122, -20], [-113.6, -20], [-113.6, 2], [-122, 2]]], ["trans", "gravel", [[84, -108], [102, -108], [102, -95], [84, -95]]]]
## Plots. road + at: where the plot meets its street. set: how far the front stands back. rot: degrees off square. ref: a building drawn by hand elsewhere, else k says which kind of house.
## st: how it is kept: neat, lived, tired, wild, still (nobody has ever seen them mow).
static var LOTS := {
	o = {ref = 1, road = "alder", at = [-47.6, -10], set = 2.2, rot = 0, w = 10, d = 10, no = "2"},
	a = {ref = 1, road = "alder", at = [-33, -12], set = 4.0, rot = -3, w = 13, d = 10, no = "9", st = "lived", gap = 1, fence = "fence"},
	b = {ref = 1, road = "alder", at = [-16.4, -10], set = 6.4, rot = 5, w = 13, d = 10, no = "9", st = "tired", fence = "fence"},
	n1 = {k = "cape", road = "alder", at = [-1.6, -10], set = 3.4, rot = -4, w = 7.6, d = 8.4, no = "14", st = "neat", wall = "siding_blue", roof = "roof_slate", fence = "picket"},
	c = {ref = 1, road = "alder", at = [11.8, -10], set = 5.0, rot = -6, w = 13, d = 10, no = "9", st = "lived", fence = "fence"},
	n2 = {k = "four", road = "alder", at = [25, -12], set = 3.0, rot = 3, w = 8.4, d = 8.6, no = "20", st = "lived", wall = "siding_cream", roof = "shingle", fence = "fence"},
	mart = {ref = 1, road = "alder", at = [37.6, -10], set = 1.2, rot = 0, w = 11, d = 8.4, no = "24"},
	s1 = {k = "bung", road = "alder", at = [-52, 12], set = 3.2, rot = 4, w = 8.6, d = 8, no = "3", st = "tired", wall = "siding", roof = "shingle", fence = "fence"},
	s2 = {k = "two", road = "alder", at = [-40.5, 10], set = 4.6, rot = -2, w = 8.2, d = 8.2, no = "5", st = "neat", wall = "siding_ochre", roof = "roof_red", fence = "picket"},
	s3 = {k = "ranch", road = "alder", at = [-26.5, 10], set = 3.8, rot = -5, w = 12, d = 7.4, no = "11", st = "still", wall = "siding_violet", roof = "roof_slate", fence = "hedge", tint = "#b8b0c0"},
	s4 = {k = "bung", road = "alder", at = [-5, 14], set = 4.2, rot = 5, w = 9, d = 8, no = "15", st = "lived", wall = "siding_cream", roof = "roof_green", fence = "picket"},
	s5 = {k = "cape", road = "alder", at = [6.5, 12], set = 3.0, rot = -3, w = 7.8, d = 8.6, no = "17", st = "neat", wall = "shingle_cedar", roof = "shingle", fence = "picket"},
	s6 = {k = "two", road = "alder", at = [18.5, 10], set = 4.8, rot = 4, w = 8.6, d = 8, no = "21", st = "tired", wall = "siding", roof = "roof_slate", fence = "fence", tint = "#d0b8b0"},
	suds = {ref = 1, road = "alder", at = [37, 10], set = 1.2, rot = 0, w = 10, d = 8, no = "25"},
	w1 = {k = "cape", road = "quarry", at = [-82, 0], set = 4.0, rot = 6, w = 7.6, d = 8, no = "1", st = "wild", wall = "siding", roof = "rust", fence = "fence", tint = "#b0a8a0", empty = 1},
	w2 = {k = "bung", road = "quarry", at = [-82, 14], set = 4.4, rot = -4, w = 8.8, d = 8, no = "2", st = "tired", wall = "brick_tan", roof = "shingle", fence = "fence"},
	w3 = {k = "two", road = "quarry", at = [-95, 14], set = 5.4, rot = 8, w = 8.2, d = 8, no = "4", st = "wild", wall = "siding_ochre", roof = "shingle", fence = "", tint = "#b8a888"},
	b1 = {k = "two", road = "birch", at = [-54, -64], set = 4.2, rot = 3, w = 8.4, d = 8, no = "1", st = "lived", wall = "siding_blue", roof = "shingle", fence = "fence"},
	b2 = {k = "bung", road = "birch", at = [-41.5, -62], set = 3.0, rot = -4, w = 9, d = 8, no = "3", st = "neat", wall = "brick_white", roof = "roof_green", fence = "picket"},
	b3 = {k = "four", road = "birch", at = [-26, -62], set = 4.8, rot = 2, w = 8.6, d = 8.6, no = "5", st = "lived", wall = "siding", roof = "roof_red", fence = "fence"},
	b4 = {k = "cape", road = "birch", at = [-14, -64], set = 3.4, rot = -6, w = 7.8, d = 8.4, no = "7", st = "tired", wall = "siding_ochre", roof = "shingle", fence = "fence"},
	b5 = {k = "ranch", road = "birch", at = [-0.4, -64], set = 4.4, rot = 4, w = 11, d = 7.4, no = "9", st = "still", wall = "siding_cream", roof = "roof_slate", fence = "hedge"},
	b6 = {k = "two", road = "birch", at = [11.6, -60], set = 3.0, rot = -2, w = 8.2, d = 8, no = "11", st = "neat", wall = "stucco", roof = "roof_red", fence = "picket"},
	b7 = {k = "bung", road = "birch", at = [25.2, -58], set = 4.6, rot = 5, w = 8.8, d = 8, no = "13", st = "lived", wall = "siding_violet", roof = "shingle", fence = "fence"},
	b8 = {k = "duplex", road = "birch", at = [37.5, -56], set = 3.2, rot = 0, w = 10, d = 8, no = "15", st = "lived", wall = "brick_orange", roof = "shingle", fence = "fence"},
	b9 = {k = "bung", road = "birch", at = [-47, -48], set = 3.0, rot = -3, w = 8.6, d = 7.4, no = "2", st = "lived", wall = "siding_ochre", roof = "roof_slate", fence = "fence"},
	b10 = {k = "cape", road = "birch", at = [-34.5, -46], set = 3.6, rot = 4, w = 7.6, d = 8, no = "4", st = "neat", wall = "siding_cream", roof = "roof_red", fence = "picket"},
	b11 = {k = "two", road = "birch", at = [-22, -48], set = 2.8, rot = -4, w = 8, d = 7.8, no = "6", st = "tired", wall = "siding", roof = "shingle", fence = "fence"},
	b12 = {k = "four", road = "birch", at = [-8, -50], set = 3.8, rot = 3, w = 8.4, d = 8.2, no = "8", st = "lived", wall = "shingle_cedar", roof = "roof_green", fence = "fence"},
	b13 = {k = "bung", road = "birch", at = [7.5, -49], set = 3.0, rot = -5, w = 9, d = 7.6, no = "10", st = "neat", wall = "siding_blue", roof = "shingle", fence = "picket"},
	b14 = {k = "cape", road = "birch", at = [18.5, -46], set = 3.4, rot = 3, w = 7.8, d = 8, no = "12", st = "tired", wall = "siding_violet", roof = "roof_slate", fence = "fence"},
	b15 = {k = "two", road = "birch", at = [29, -45], set = 2.8, rot = -2, w = 8.2, d = 7.6, no = "14", st = "lived", wall = "siding_cream", roof = "shingle", fence = "fence"},
	f = {ref = 1, road = "orchard", at = [-46, 50], set = 4.6, rot = 4, w = 9, d = 10, no = "11", st = "neat", fence = "picket"},
	h = {ref = 1, road = "orchard", at = [-28, 50], set = 6.0, rot = -4, w = 14.6, d = 9, no = "14", st = "lived", fence = "fence"},
	first = {ref = 1, road = "orchard", at = [-3, 50], set = 5.0, rot = 0, w = 9, d = 9, no = "9"},
	r = {ref = 1, road = "orchard", at = [10.6, 50], set = 5.6, rot = 5, w = 8, d = 9, no = "17", st = "lived", fence = "picket"},
	o1 = {k = "manor", road = "orchard", at = [26.8, 50], set = 6.0, rot = -3, w = 12.4, d = 9.4, no = "19", st = "neat", wall = "brick_white", roof = "roof_slate", fence = "hedge"},
	k = {ref = 1, road = "orchard", at = [-32, 64], set = 7.6, rot = 0, w = 24, d = 6, no = "16"},
	e = {ref = 1, road = "orchard", at = [26.5, 64], set = 11.0, rot = 0, w = 18, d = 15, no = "20", st = "still"},
	c1 = {k = "manor", road = "court", at = [60, 69], set = 5.0, rot = 5, w = 12.6, d = 9.4, no = "1", st = "neat", wall = "stone", roof = "roof_green", fence = "hedge"},
	c2 = {k = "four", road = "court", at = [59, 87], set = 6.0, rot = -6, w = 10, d = 9.4, no = "3", st = "neat", wall = "siding_blue", roof = "roof_slate", fence = "hedge", big = 1},
	c3 = {k = "manor", road = "court", at = [53, 104], set = 5.0, rot = 3, w = 13, d = 9.4, no = "4", st = "still", wall = "stucco", roof = "roof_red", fence = "hedge"},
	c4 = {k = "two", road = "court", at = [41.5, 99], set = 6.4, rot = 4, w = 9.4, d = 8.6, no = "2", st = "lived", wall = "siding_ochre", roof = "roof_green", fence = "hedge"},
	apt1 = {k = "apt", road = "commons", at = [-74, 74], set = 5.0, rot = 0, w = 25, d = 9, fl = 3, no = "1-12", wall = "brick_tan"},
	apt2 = {k = "apt", road = "commons", at = [-42, 108], set = 4.4, rot = 0, w = 27, d = 9, fl = 3, no = "13-24", wall = "brick_orange"},
	apt3 = {k = "apt", road = "commons", at = [-43, 96], set = 3.4, rot = 0, w = 17, d = 7.6, fl = 2, no = "25-28", wall = "brick_tan"},
	j = {ref = 1, w = 33, d = 26},
	diner = {ref = 1, road = "jubilee", at = [42, -23.6], set = 1.0, rot = 0, w = 11, d = 7.5, no = "12"},
	video = {k = "shop", road = "jubilee", at = [42, -38.4], set = 1.0, rot = 0, w = 9, d = 8, sign = "sign_video", wall = "brick", no = "18"},
	flats = {k = "shop", road = "jubilee", at = [40, 30.5], set = 1.2, rot = 0, w = 9, d = 7, fl = 2, sign = "sign_thrift", wall = "brick_orange", no = "6"},
	hall = {k = "hall", road = "jubilee", at = [60, 50.6], set = 3.0, rot = 0, w = 13, d = 15, sign = "sign_union", wall = "brick_tan", no = "5"},
	auto = {k = "garage", road = "channel", at = [69, -40], set = 8.0, rot = 0, w = 13, d = 7, sign = "sign_auto", wall = "brick_white", no = "2"},
	wire = {k = "shop", road = "channel", at = [89, -43], set = 1.4, rot = 0, w = 13, d = 9, fl = 2, sign = "sign_wire", wall = "brick", no = "4"},
	pizza = {k = "shop", road = "pin", at = [80, 34], set = 1.2, rot = 0, w = 10, d = 8, sign = "sign_pizza", wall = "brick_white", no = "3"},
	arcade = {k = "shop", road = "pin", at = [93.4, 33], set = 1.2, rot = 0, w = 12, d = 8, sign = "sign_arcade", wall = "brick", no = "7"},
	pfl = {k = "duplex", road = "pin", at = [107, 32], set = 3.0, rot = 0, w = 10.4, d = 8, no = "9", st = "tired", wall = "siding", roof = "shingle", fence = "fence"},
	tv = {k = "studio", road = "channel", at = [78, -52], set = 5.6, rot = 0, w = 24, d = 13, sign = "sign_ch9", wall = "brick_tan", no = "9"},
	bank = {k = "office", road = "channel", at = [112, -64], set = 2.0, rot = 0, w = 15, d = 10, fl = 3, wall = "stone", no = "12"},
	shut1 = {k = "shop", road = "channel", at = [72, -96], set = 1.6, rot = 0, w = 12, d = 8, sign = "sign_sealed", wall = "brick", no = "17", empty = 1},
	press = {k = "shop", road = "channel", at = [43, -75], set = 1.4, rot = 0, w = 12, d = 9, fl = 2, sign = "sign_press", wall = "brick_orange", no = "21"},
	shut2 = {k = "office", road = "channel", at = [52, -98], set = 3.0, rot = 0, w = 12, d = 9, fl = 2, wall = "brick_tan", no = "19", empty = 1},
	mill = {k = "mill", road = "quarry", at = [-100, -30], set = 9.0, rot = 0, w = 22, d = 14, wall = "brick", no = "8"},
	depot = {k = "shed", road = "mill", at = [-66, -12], set = 4.0, rot = 0, w = 10, d = 8, wall = "metal", no = "6"},
	gone = {k = "two", road = "quarry", at = [-104, -56], set = 7.0, rot = 14, w = 8.6, d = 8.4, no = "13", st = "wild", wall = "siding", roof = "rust", fence = "", tint = "#8a8480", empty = 1, ruin = 1},
	hut = {k = "shed", road = "quarry", at = [-116, -10], set = 5.0, rot = 4, w = 7, d = 6, wall = "rust", no = "10"}}

static var _lines := {}
## The street as a smooth line, a point about every two and a half metres.
static func line(id: String) -> PackedVector2Array:
	if _lines.has(id): return _lines[id]
	var R: Dictionary = ROADS[id] if ROADS.has(id) else PATHS[id]; var P: Array = R.pts.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])); var o := PackedVector2Array(); var n := P.size()
	for i in n - 1:
		var a: Vector2 = P[i]; var b: Vector2 = P[i + 1]; var L := a.distance_to(b); var m := maxi(2, roundi(L / 2.5))
		var ta: Vector2 = (b - P[i - 1]) if i > 0 else b - a; var tb: Vector2 = (P[i + 2] - a) if i + 2 < n else b - a; ta = ta.normalized() * L; tb = tb.normalized() * L
		for k in m: o.append(_her(a, b, ta, tb, float(k) / m))
	o.append(P[n - 1]); _lines[id] = o; return o
static func _her(a: Vector2, b: Vector2, ta: Vector2, tb: Vector2, t: float) -> Vector2: var t2 := t * t; var t3 := t2 * t; return a * (2 * t3 - 3 * t2 + 1) + ta * (t3 - 2 * t2 + t) + b * (-2 * t3 + 3 * t2) + tb * (t3 - t2)
## the line's left and right edges at a distance, mitred so neighbouring pieces share their corners exactly
static func edge(id: String, off: float) -> PackedVector2Array:
	var L := line(id); var o := PackedVector2Array(); var n := L.size()
	for i in n:
		var a := L[maxi(i - 1, 0)]; var b := L[mini(i + 1, n - 1)]; var d1 := (L[i] - a).normalized(); var d2 := (b - L[i]).normalized(); if i == 0: d1 = d2
		if i == n - 1: d2 = d1
		var t := (d1 + d2).normalized(); var nn := Vector2(-t.y, t.x); o.append(L[i] + nn * off / maxf(.5, nn.dot(Vector2(-d1.y, d1.x))))
	return o
static func near(id: String, p: Vector2) -> Array: # [closest point, direction, distance, index]
	var L := line(id); var best := INF; var o := []
	for i in L.size() - 1: var q := Geometry2D.get_closest_point_to_segment(p, L[i], L[i + 1]); var d := q.distance_to(p); if d < best: best = d; o = [q, (L[i + 1] - L[i]).normalized(), d, i]
	return o
## Where a plot meets its pavement. +z looks at the street, -z goes back into the plot.
static func frame(id: String) -> Transform3D:
	var q: Dictionary = LOTS[id]; if not q.has("road"): return Transform3D.IDENTITY
	var at := Vector2(q.at[0], q.at[1]); var N := near(q.road, at); var R: Dictionary = ROADS[q.road]; var d: Vector2 = N[1]; var nn := Vector2(-d.y, d.x); if nn.dot(at - (N[0] as Vector2)) < 0: nn = -nn
	if R.has("bulb"): var e := line(q.road)[-1]; if at.distance_to(e) < R.bulb + 7: nn = (at - e).normalized(); N[0] = e + nn * (float(R.bulb) - float(R.h))
	var o: Vector2 = N[0] + nn * (float(R.h) + float(R.s)); var z := Vector3(-nn.x, 0, -nn.y); return Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), Vector3(o.x, 0, o.y))
## The building's own transform: front centre at the origin, front looking down +z.
static func house(id: String) -> Transform3D:
	var q: Dictionary = LOTS[id]; if id == "j": return Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(76, 0, 0))
	return frame(id) * Transform3D(Basis(Vector3.UP, deg_to_rad(q.get("rot", 0))), Vector3(0, 0, -float(q.set)))
static func corners(id: String, grow := 0.0) -> PackedVector2Array:
	var T := house(id); var q: Dictionary = LOTS[id]; var o := PackedVector2Array(); for c: Vector3 in [Vector3(-q.w / 2.0 - grow, 0, grow), Vector3(q.w / 2.0 + grow, 0, grow), Vector3(q.w / 2.0 + grow, 0, -q.d - grow), Vector3(-q.w / 2.0 - grow, 0, -q.d - grow)]: var v := T * c; o.append(Vector2(v.x, v.z))
	return o
static var _segs := {} # 8 m squares -> the pieces of street that come near them
static func _index() -> void:
	for id: String in ROADS.keys() + PATHS.keys():
		var L := line(id); var g := 9.0; for i in L.size() - 1:
			var a := L[i]; var b := L[i + 1]
			for x in range(floori((minf(a.x, b.x) - g) / 8), floori((maxf(a.x, b.x) + g) / 8) + 1): for y in range(floori((minf(a.y, b.y) - g) / 8), floori((maxf(a.y, b.y) + g) / 8) + 1): (_segs.get_or_add(Vector2i(x, y), []) as Array).append([id, a, b])
static func surface(p: Vector2) -> String:
	if _segs.is_empty(): _index()
	var D := {}; for q: Array in _segs.get(Vector2i(floori(p.x / 8), floori(p.y / 8)), []): var d := Geometry2D.get_closest_point_to_segment(p, q[1], q[2]).distance_to(p); if d < D.get(q[0], INF): D[q[0]] = d
	for id: String in ROADS: if ROADS[id].has("bulb"): var d := p.distance_to(line(id)[-1]) - float(ROADS[id].bulb) + float(ROADS[id].h); if d < D.get(id, 12.0): D[id] = d
	var o := ""; var g := ""
	for id: String in D:
		if ROADS.has(id):
			var R: Dictionary = ROADS[id]
			if D[id] < R.h:
				g = R.get("soil", "asphalt"); if g == "asphalt": return g
			elif D[id] < R.h + R.s: o = "sidewalk"
	if o != "": return o
	if g != "": return g
	for a: Array in AREAS: if Geometry2D.is_point_in_polygon(p, area(a)): return a[1]
	for id: String in D: if PATHS.has(id) and D[id] < PATHS[id].w / 2: return PATHS[id].soil
	return "lawn"
static var _areas := {}
static func area(a: Array) -> PackedVector2Array:
	if not _areas.has(a[0]):
		var o := _poly(a[2]); if a.size() > 3: for i in o.size(): var v := frame(a[3]) * Vector3(o[i].x, 0, o[i].y); o[i] = Vector2(v.x, v.z)
		_areas[a[0]] = o
	return _areas[a[0]]
static func _poly(a: Array) -> PackedVector2Array:
	var o := PackedVector2Array(); for q: Array in a: o.append(Vector2(q[0], q[1]))
	return o
static func district(p: Vector3) -> String:
	if p.x < -69 and p.z < 40: return "out"
	if p.z > 40: return "commons" if p.x < 2 and (p.z > 60 or p.x < -56) else "orchard"
	if p.z < -30 and p.x > 38: return "channel"
	if p.x > 34 : return "jubilee"
	return "birch" if p.z < -33 else "alder"
static func address(id: String) -> String: return "%s %s" % [LOTS[id].no, ROADS[LOTS[id].road].n]
static func street(p: Vector3) -> String: # the nearest name on a sign
	var best := INF; var o := ""; for id: String in ROADS: if id != "back" and id != "alley": var d: float = near(id, Vector2(p.x, p.z))[2]; if d < best: best = d; o = ROADS[id].n
	return o
## the same, but only when you are plainly on it
static func sign_at(p: Vector3) -> String:
	for id: String in ROADS: if id != "back" and near(id, Vector2(p.x, p.z))[2] < float(ROADS[id].h) + .5: return ROADS[id].n
	return ""
