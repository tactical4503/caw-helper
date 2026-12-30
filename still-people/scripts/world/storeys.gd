class_name Storeys
extends RefCounted
## Upstairs, and everybody's flat. A room is furnished from the wall its door is in: x runs away from the door, z away from the window,
## so one drawing serves both sides of a landing and both sides of a building.
class Room:
	var H: Houses; var n := ""; var x0 := 0.0; var sx := 1.0; var z0 := 0.0; var sz := 1.0; var L := 6.0; var D := 4.0
	func U(x: float) -> float: return x0 + sx * x
	func W(z: float) -> float: return z0 + sz * z
	func f(s: String) -> String: return ({l = "r", r = "l"}.get(s, s) if sx < 0 else s) if s in ["l", "r"] else ({f = "b", b = "f"}[s] if sz < 0 else s)
	func P(p: String, x: float, z: float, face := "f", o := {}) -> void:
		if p in ["phone_desk", "radio"]: H.h.P(n, "side_table", U(x), W(z), f(face), {}); o = {y = .56, col = false, s = 1.0 if p == "phone_desk" else .6}
		H.h.P(n, p, U(x), W(z), f(face), o)
	func mark(m: String, x: float, z: float) -> void: H.h.mark(m, U(x), W(z), n)
	func hang(side: String, at: float, y: float, w: float, h: float, layer: String, tint := "#ffffff") -> void: H.h.hang(n, f(side), U(at) if side in ["f", "b"] else W(at), y, w, h, layer, tint)
	func bulb(x: float, z: float, hex: String, r := 6.0, pw := 1.3, prop := "ceiling_lamp") -> void: H.h.bulb(n, U(x), W(z), hex, r, pw, prop)
	func rug(x: float, z: float, a: float, b: float, layer: String, tint := "#ffffff") -> void: H.h.rug(n, U(x), W(z), a, b, layer, tint)
	func tv(x: float, z: float, face: String, show := "static") -> void: H.h.tv(n, U(x), W(z), f(face), show)
	func aim(m: String, side: String) -> void: H._aim(m, f(side))
	func sit(p: String, x: float, z: float, face := "f") -> void: P(p, x, z, face, {inset = .12})
## who has which flat. The rest are let, or say they are.
const OF := {lamar = "n9", coretta = "n9", yuri = "n1", deb = "n6", andre = "n6", meilin = "n11", ozzie = "n3", rosa = "n14", vince = "n14", tasha = "n22", bo = "n19", kendra = "n17", jamal = "n17", leroy = "n24", abe = "n25", derek = "n26", bettina = "n27", simone = "n28", nia = "B", jess = "B", cy = "B"}
## what the two rooms at the top of the stairs are for, front and back
const UP := {n2 = ["teen", "kids"], s2 = ["guest", "music"], s6 = ["store", "cot"], w3 = ["plants", "store"], b1 = ["teen", "kids"], b3 = ["paint", "kids"], b6 = ["guest", "monitors"], b11 = ["watch", "store"], b12 = ["teen", "sew"], b15 = ["study", "kids"], o1 = ["study", "teen"], c1 = ["study", "teen"], c2 = ["guest", "guest"], c3 = ["still", "clocks"], c4 = ["phones", "kids"]}
## flats with nobody's name on the bell
const VACANT := {n2 = "chairs", n4 = "store", n5 = "phones", n7 = "guest", n8 = "plants", n10 = "monitors", n12 = "clocks", n13 = "bare", n15 = "beds", n16 = "still", n18 = "mirrors", n20 = "laid", n21 = "watch", n23 = "study"}
static func lot_of(n: int) -> String: return "apt1" if n < 13 else "apt2" if n < 25 else "apt3"
static func inner(H: Houses, r: String) -> void:
	var L: Dictionary = H.l.homes[H.id]; if not L.has("inner"): L.inner = {}
	var q: Array = H.h.rooms[r]; var a := H.h.sp(q[0], q[1], true); var b := H.h.sp(q[2], q[3], false); L.inner[H.id + "_" + r] = AABB(Vector3(a[0], H.h.by + q[4], b[0]), Vector3(a[1] - a[0], q[5], b[1] - b[0]))
static func room(H: Houses, n: String, u0: float, u1: float, w0: float, w1: float, y: float, hh: float, st: Dictionary, right: bool, back: bool, foot := "wood") -> Room:
	H.h.room(n, minf(u0, u1), maxf(u0, u1), w0, w1, y, hh, st, foot); inner(H, n); var r := Room.new(); r.H = H; r.n = n; r.L = absf(u1 - u0); r.D = w1 - w0
	r.x0 = maxf(u0, u1) if right else minf(u0, u1); r.sx = -1.0 if right else 1.0; r.z0 = w1 if back else w0; r.sz = -1.0 if back else 1.0; return r
static func paper(H: Houses) -> String: return H.pick(Houses.PAPER)
## ---- houses with a staircase. It goes up the wall the front window is nearest to.
const STEP := 1.02
const FOOT := .98 # room to turn onto the bottom step
static func well(W: float, right: bool, dp: float) -> Array: var a := .14; var b := a + STEP; var e := FOOT + (3.4 if dp < 4 else 3.6); return [W - b, W - a, FOOT, e] if right else [a, b, FOOT, e]
## the last few steps go up over the corner of the back room, which has the underside of them in it
static func over(H: Houses, room_: String, q: Array, dp: float, rise: float) -> void:
	var y := func(w: float) -> float: return rise * (w - q[2]) / (q[3] - q[2]) - .06
	if y.call(dp) > 2.46: return
	var e: float = q[2] + (2.5 + .06) / rise * (q[3] - q[2]); var h := H.h; var k: Kit = h.l.kit(H.id + "_" + room_); var A := h.at(q[0], dp, y.call(dp)); var B := h.at(q[1], dp, y.call(dp)); var C := h.at(q[1], e, 2.5); var E := h.at(q[0], e, 2.5); k.quad4(A, B, C, E, Vector3.DOWN, "plaster", Color("#d8d0c4"))
	for u: float in [q[0], q[1]]: k.quad4(h.at(u, dp, y.call(dp)), h.at(u, dp, 2.5), h.at(u, dp, 2.5), h.at(u, e, 2.5), (h.at(u, 0) - h.at((q[0] + q[1]) / 2, 0)).normalized(), "plaster", Color("#e0d8cc"))
static func house(H: Houses, right: bool, W: float, dp: float, y: float, hh: float, from := "in", kinds: Array = []) -> void:
	var was := H.rng; H.rng = RandomNumberGenerator.new(); H.rng.seed = (H.id + "/up").hash(); var h := H.h; var q := well(W, right, dp); var D := H.d - .1
	var A := func(a: float) -> float: return W - .12 - a if right else .12 + a
	var cut := 2.2; var u: float = A.call(cut); var e: float = A.call(0.0); var far: float = A.call(W - .24); var pre := from.trim_suffix("in")
	_flight(H, from, q, 0, y, right)
	var st := h.style("carpet_beige", paper(H), "#f0e8e0", {hole = q, wain = "panel", wtint = "#e0d8cc"}); var land = pre + "land"; h.room(land, minf(e, u), maxf(e, u), 0, D, y, hh, st, "carpet"); inner(H, land)
	var ru: float = q[0] - .04 if right else q[1] + .04; h.rail(land, ru, q[2], ru, q[3], y, "#e8e0d0"); h.rail(land, q[0], q[2] - .04, q[1], q[2] - .04, y, "#e8e0d0"); h.bulb(land, A.call(1.5), D * .62, "#ffd8a0", 5.5, 1.1); h.hang(land, "r" if right else "l", D * .72, 1.3, .6, .75, "portraits"); h.mark(pre + "landing", A.call(1.5), D * .66, land); h.P(land, "side_table", A.call(.4), D - .4, "f")
	h.op("u", u, 1.05, .95, y, 2.1); h.op("u", u, D - 1.05, .95, y, 2.1)
	for i in 2:
		var n = pre + "up%d" % i; var r := room(H, n, u, far, 0.0 if i == 0 else D * .5, D * .5 if i == 0 else D, y, hh, h.style(H.pick(Houses.FLOOR), paper(H), H.pick(["#ffffff", "#f0e8d8", "#e8e0e8"])), right, i == 1, "carpet"); r.bulb(r.L * .5, r.D * .5, "#ffc890", 6, 1.2); _panes(H, r, i == 0)
		if kinds.size(): _flat(r, pre, kinds[i])
		else: fit(r, UP.get(H.id, ["guest", "store"])[i]); r.mark("up%d_find" % i, r.L * .5, 1.2)
	H.rng = was
static func _flight(H: Houses, r: String, q: Array, ya: float, yb: float, right: bool) -> void:
	var h := H.h; h.stairs(r, q[0], q[1], q[2], q[3], ya, yb, "hardwood", "#c8b098"); var k: Kit = h.l.kit(H.id + "_" + r); var s: float = q[0] if right else q[1]; var n: Vector3 = Home.NV["w" if right else "e"] if h.s > 0 else Home.NV["e" if right else "w"]
	k.quad4(h.at(s, q[2], ya), h.at(s, q[3], ya), h.at(s, q[3], yb - .03), h.at(s, q[2], ya + .02), n, "panel", Color("#e8dccc"))
	if ya < .1: for i in range(1, 5): var t := i / 5.0; var hh := (yb - ya) * t - .22; k.solid(h.at((q[0] + q[1]) / 2, lerpf(q[2], q[3], t + .1), ya + hh / 2), Vector3(absf(q[1] - q[0]), hh, (q[3] - q[2]) / 5.0))
	h.block(s, q[2] + .05, ya + .5, .09, .09, 1.0, "wood", "#e8e0d0", false, r)
## the panes were drawn from outside; this hangs the curtains that go with them
static func _panes(H: Houses, r: Room, front: bool) -> void:
	for v: Array in H.panes: if v[0] == ("f" if front else "b"):
		var q: Array = H.h.rooms[r.n]; if v[1] > q[0] + .5 and v[1] < q[1] - .5 and v[2] > q[4] and v[2] < q[4] + q[5] - .5: H.h.hang(r.n, v[0], v[1], v[2] - q[4] + v[4] / 2, v[3], v[4], "curtain", H.pick(["#e0c0a0", "#a8c0b8", "#c8a0a8", "#c8c0a0"])); _way(H, r.n, v, front)
## a window is also a way in, for anybody who can get up to it
static func _way(H: Houses, n: String, v: Array, front: bool) -> void:
	var h := H.h; var i := 0; while h.l.marks.has("%s_%s_w%d" % [H.id, n, i]): i += 1
	h.mark("%s_w%d" % [n, i], v[1], .7 if front else H.d - .7, n); h.l.marks["%s_%s_x%d" % [H.id, n, i]] = [h.at(v[1], -.62 if front else H.d + .62, float(h.rooms[n][4])), "out"]
## ---- flats. A hall and a staircase up the middle, and a door either side of it on every floor.
static func block(H: Houses) -> void:
	var was := H.rng; H.rng = RandomNumberGenerator.new(); H.rng.seed = (H.id + "/flats").hash(); var h := H.h; var w := H.w; var D := H.d - .15; var fl: int = H.q.fl; var du := w / 2; var a := du - 2.0; var b := du + 2.5; var two := w < 20; var n0 := int(str(H.q.no).get_slice("-", 0)); var q := [du + 1.42, du + 2.46, 2.1, D - 1.95]; var num := n0
	for f in fl:
		var y := f * 2.8; var n := "in" if f == 0 else "f%d" % f; var o := {wain = "wain_teal"}; if f > 0: o.hole = q
		if f < fl - 1: o.chole = q
		h.room(n, a, b, 0, D, y, 2.55, h.style("checker" if f == 0 else "lino", "plaster", "#d0d8c8", o), "lino"); if f > 0: inner(H, n)
		if f < fl - 1: _flight(H, n, q, y, y + 2.8, true)
		if f > 0: h.rail(n, q[0] - .04, q[2], q[0] - .04, q[3], y, "#5a5a60")
		if f == fl - 1: h.rail(n, q[0], q[2] - .04, q[1], q[2] - .04, y, "#5a5a60")
		h.bulb(n, du - .4, 1.7, "#d8f0d0", 6, 1.35, "tube_light"); h.bulb(n, du - .4, D - 1.6, "#d8f0d0", 5, 1.0, "tube_light"); h.hang(n, "l", D * .5, 1.2, .9, .65, "cork")
		if f > 0: h.P(n, H.pick(["planter", "bicycle", "umbrella_", "boxes"]).replace("umbrella_", "trash_bag"), a + .5, D * .5 + 1.0, "r", {col = false, s = .8})
		for back: bool in ([false] if two else [false, true]): for right: bool in [false, true]:
			var id := "n%d" % num; var e := b if right else a; var far := w - .12 if right else .12; var m := 0.0 if not back else D * .5; var M := D if back else (4.2 if two else D * .5); var z := D - 1.15 if back else 1.15
			h.door(id, "u", e, z, .92, y, [n, id], H.pick(["door_blue", "door_green", "door"]), H.pick(["#e8d0c0", "#d0e0d8", "#c8b8c8"]), {title = "No. %d" % num, own = true, locked = true, text = "knock"}); num += 1
			var split := 6.2 if not two else INF; var s: float = e + (split if right else -split) if not two else far; var pp := paper(H); var r := room(H, id, e, s, m, M, y, 2.55, h.style(H.pick(["lino", "carpet_beige", "parquet", "hardwood"]), pp, H.pick(["#ffffff", "#f0e8d8", "#e8e0e8"])), not right, back, "lino"); var bd: Room
			if two: h.op("w", M, r.U(minf(5.7, r.L - .62)), .9, y, 2.1); bd = room(H, id + "b", e, far, M, D, y, 2.55, h.style("carpet", paper(H), "#f0e8f0"), right, false, "carpet")
			else: h.op("u", s, r.W(1.15), .9, y, 2.1); bd = room(H, id + "b", s, far, m, M, y, 2.55, h.style("carpet", paper(H), "#f0e8f0"), not right, back, "carpet")
			_panes(H, r, not back); _panes(H, bd, not back and not two); var ppl := OF.keys().filter(func(k: String) -> bool: return OF[k] == id and Locals.all()[k].home == H.id)
			if ppl.size(): _live(r, id); _sleep(bd, id, ppl.any(func(k: String) -> bool: return Locals.all()[k].age < 19) or ppl.size() > 1); _touch(r, bd, ppl[0])
			else: _empty(r, bd, id, VACANT.get(id, "bare"))
			r.mark(id + "_find", 4.7, r.D - 1.55); bd.mark(id + "_find2", bd.L - 1.9, 1.25)
	H.rng = was
static func _live(r: Room, k: String) -> void:
	var H := r.H; var B := r.D; r.P("stove", .6, B - .4); r.P("sink", 1.5, B - .4); r.P("fridge", 2.45, B - .4); r.P("wall_cabinet", 1.5, B - .25, "f", {y = 1.7, col = false}); r.P("table", 4.0, B - .85, "f", {s = Vector3(.8, 1, .85)}); r.sit("chair", 3.32, B - .85, "r"); r.sit("chair", 4.68, B - .85, "l")
	r.mark(k + "_cook", .7, B - 1.1); r.mark(k + "_sink", 1.5, B - 1.1); r.mark(k + "_eat0", 3.3, B - 1.65); r.mark(k + "_eat1", 4.7, B - 1.65); r.mark(k + "_hall", 1.0, 1.2); r.mark(k + "_stand", 4.4, 1.0); r.mark(k + "_sit", 2.75, 1.65); r.aim(k + "_stand", "f")
	for m: String in ["cook", "sink"]: r.aim(k + "_" + m, "b")
	r.P(H.pick(["sofa", "sofa", "armchair"]), 2.7, .6, "b"); r.tv(5.72, 2.25, "l", H.pick(Houses.SHOW)); r.rug(2.8, 1.7, 1.9, 1.3, H.pick(["rug_red", "rug_blue", "carpet_lanes"])); r.bulb(3.0, 2.0, H.pick(["#ffd098", "#ffe0b0", "#ffc080"]), 7, 1.45); r.P("floor_lamp", 1.35, .4, "f", {col = false})
static func _sleep(r: Room, k: String, two: bool) -> void:
	r.P("bed", r.L - .9, r.D - 1.12); r.P("dresser", r.L - .9, .34, "b"); r.mark(k + "_bed0", r.L - 1.75, r.D - 1.3); r.mark(k + "_dress", r.L - 1.0, 1.0); r.aim(k + "_dress", "f"); r.bulb(r.L * .5, r.D * .5, "#ff9a68", 5.5, .95)
	if two: r.P("bunk" if r.L > 3.8 else "wardrobe", .62, r.D - 1.05); r.mark(k + "_bed1", 1.35, r.D - 1.2)
	else: r.P("wardrobe", .7, r.D - .4)
static func _touch(r: Room, b: Room, who: String) -> void: # one thing that could only be theirs
	match who:
		"yuri": r.P("tin_shelf", 5.6, r.D - .3); r.hang("l", 2.6, 1.2, .9, .7, "map")
		"lamar": b.P("arcade_cab2", 1.9, b.D - .5); r.P("rocker", 1.6, 2.2, "r")
		"deb": r.P("sewing", 5.6, r.D - .5); r.hang("l", 2.6, 1.1, .8, .6, "board_kid")
		"meilin": r.P("bookshelf", 5.55, r.D - .28); b.P("desk", 1.9, .5, "b"); r.hang("l", 2.6, 1.2, .9, .7, "map")
		"ozzie": r.P("coat_rack", .5, 2.3); r.P("trash_can", 5.6, r.D - .4)
		"rosa": r.P("grand_clock", 5.6, r.D - .3); r.hang("l", 2.6, 1.1, .9, .7, "portraits")
		"tasha": b.P("vanity", 1.9, b.D - .4); r.P("mirror_tall", 5.6, r.D - .3)
		"bo": r.P("stool", 5.3, 3.3); b.P("trunk", 2.0, b.D - .5); r.P("tape_deck", 4.0, r.D - .85, "f", {y = .76, col = false})
		"kendra": r.P("bucket", .5, 2.4, "f", {col = false}); b.P("desk", 1.9, .5, "b")
		"leroy": b.P("toy_shelf", 1.9, b.D - .3); r.hang("l", 2.6, 1.2, .9, .7, "map")
		"abe": r.P("side_table", 1.6, 2.4); b.P("bookshelf", 2.0, b.D - .28)
		"derek": r.P("workbench", 4.4, .5, "b"); r.P("tyre_stack", .5, 2.5)
		"bettina": b.P("paper_roll", 1.8, b.D - .5); r.P("parcel", .5, 2.4)
		"simone": b.P("tape_deck", 2.0, b.D - .4); r.P("postcard_rack", .5, 2.4)
static func _flat(r: Room, pre: String, kind: String) -> void:
	if kind == "live": _live(r, pre); r.mark(pre + "_find", 4.7, r.D - 1.55)
	else: _sleep(r, pre, true); r.mark(pre + "_find2", r.L * .55, 1.3)
static func _empty(r: Room, b: Room, id: String, kind: String) -> void:
	r.P("sink", 1.5, r.D - .4); r.P("counter", .6, r.D - .4); r.bulb(3.0, 2.0, "#e8e0c0", 6.5, 1.1); r.mark(id + "_hall", 1.0, 1.2); fit(r, kind, 2.2); b.bulb(b.L * .5, b.D * .5, "#d8c8e0", 5, .8)
	if kind in ["bare", "still", "chairs", "mirrors"]: b.P("chair", b.L * .5, b.D * .5, "l", {inset = .12})
	else: b.P("bed", b.L - .9, b.D - 1.12); b.P("wardrobe", .7, b.D - .4)
## ---- what a room is for. s: how much of the wall by the door is already taken
static func fit(r: Room, kind: String, s := 0.0) -> void:
	var L := r.L; var B := r.D; var H := r.H; r.mark(r.n + "_mid", L * .5, B * .5)
	match kind:
		"guest": r.P("bed", L - .95, B - 1.12); r.P("side_table", L - 1.95, B - .35); r.P("dresser", L - 1.2, .36, "b"); r.P("wardrobe", s + .8, B - .4); r.rug(L * .5, B * .45, 1.8, 1.2, "rug_red"); r.hang("b", L - .95, 1.5, .7, .55, "postcards")
		"kids": r.P("bunk", L - .65, B - 1.1); r.P("toy_shelf", s + 1.1, B - .3); r.P("desk", L - 2.2, .5, "b"); r.sit("chair", L - 2.2, 1.15, "f"); r.rug(L * .45, B * .5, 2.0, 1.4, "rug_blue"); r.hang("b", s + 2.7, 1.1, 1.2, .8, "board_kid"); r.P("ball", s + 1.9, B * .4, "f", {col = false})
		"teen": r.P("bed", L - .95, B - 1.12); r.P("desk", L - 2.4, .5, "b"); r.sit("chair", L - 2.4, 1.15, "f"); r.P("tape_deck", s + 1.0, B - .4); r.P("speaker", s + 2.1, B - .4); r.hang("b", s + 1.5, 1.5, .8, .6, "poster_league"); r.hang("b", s + 2.6, 1.4, .7, .6, "postcards")
		"music":
			r.P("piano", L * .5, B - .45); r.sit("stool", L * .5, B - 1.2, "b")
			for i in 3: r.sit("folding_chair", L * .5 - 1.2 + i * 1.2, .8, "b")
			r.P("bookshelf", L - .7, B - .28); r.P("grand_clock", s + .6, B - .3)
		"cot": r.P("crate", L * .5, B * .5); r.P("ladder", L - .6, B - .5); r.P("boxes", L - 1.8, B - .6); r.P("rocker", s + 1.1, B - .8, "f"); r.hang("b", L * .5, 1.3, .9, .7, "board_kid")
		"store": r.P("boxes", L - .8, B - .7); r.P("trunk", L - 2.2, B - .5); r.P("crate", L - .7, 2.3); r.P("mirror_tall", s + .8, B - .3); r.P("rocker", L - 2.6, 1.1, "b"); r.P("toy_shelf", s + 1.9, B - .3)
		"plants":
			for i in 9: r.P(["planter", "plant", "flower_pot"][i % 3], s + .8 + (i % 5) * (L - s - 1.4) / 4.0, B - .5 if i < 5 else .55, "f", {col = false})
			r.P("tub", L * .5 + .8, B * .5, "l")
		"paint":
			r.P("easel", L - 1.4, B - 1.0); r.P("ladder", L - .6, B - .5)
			for i in 4: r.P("bucket", s + 1.0 + i * .5, B - .5, "f", {col = false})
			r.P("workbench", L - 2.2, .5, "b")
		"sew": r.P("sewing", L - 1.2, B - .5); r.P("mannequin", s + 1.0, B - .7); r.P("mannequin", s + 2.0, B - .8, "f", {turn = 30}); r.P("trunk", L - .6, 2.2, "l"); r.P("mirror_tall", L - 2.6, B - .3)
		"study": r.P("desk", L - 1.8, B * .5, "f"); r.sit("chair", L - 1.8, B * .5 + .7, "f"); r.P("bookshelf", L - 1.2, B - .28); r.P("bookshelf", L - 2.4, B - .28); r.P("filing", s + 1.0, B - .4); r.P("armchair", s + 1.4, .8, "b"); r.hang("b", s + 2.0, 1.2, 1.0, .75, "map")
		"phones": for i in 4: r.P("phone_desk", s + .9 + i * (L - s - 1.6) / 3.0, B - .4); r.sit("chair", s + .9 + i * (L - s - 1.6) / 3.0, B - 1.3, "b")
		"monitors":
			for i in 4: r.tv(s + .9 + i * (L - s - 1.6) / 3.0, B - .5, "f", Houses.SHOW[i % 3])
			r.sit("armchair", L * .5, 1.0, "b"); r.P("tape_deck", L - .6, 2.4, "l")
		"watch": r.P("easel", L * .5, .8, "b"); r.sit("chair", L * .5 + .9, 1.0, "f"); r.P("radio", L - 1.0, B - .4); r.P("filing", L - 2.0, B - .4); r.hang("b", s + 1.4, 1.0, 1.4, 1.0, "map"); r.P("ashtray_table", L * .5 - .9, .9, "f", {col = false})
		"still":
			for i in 5: r.P("mannequin", s + .8 + i * (L - s - 1.4) / 4.0, B - .6)
			r.P("table", L * .5, B * .4)
		"clocks":
			for i in 4: r.P("grand_clock", s + .8 + i * (L - s - 1.4) / 3.0, B - .3)
			r.sit("armchair", L * .5, 1.0, "b")
		"chairs": for i in 9: r.sit("folding_chair", s + 1.0 + (i % 3) * 1.0, 1.0 + (i / 3) * .85, "l")
		"beds": for i in 3: r.P("bed", s + .9 + i * 1.35, B - 1.12) if s + .9 + i * 1.35 < L - .6 else null
		"mirrors":
			for i in 5: r.P("mirror_tall", s + .7 + i * (L - s - 1.2) / 4.0, B - .3)
			r.P("mirror_tall", L - .3, 2.3, "l")
		"laid": r.P("dining", L * .55, B * .45); r.P("chandelier", L * .55, B * .45, "f", {y = 2.5, col = false})
		"bare": r.P("trash_bag", L - .7, B - .6, "f", {col = false}); r.P("payphone", L - 1.6, B - .3)
