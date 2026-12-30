class_name Level
extends Node3D
## Alder Street, three house number nines, the Address Office and Jubilee Lanes. Authored in metres; -Z is north.
signal baked
const W := Color.WHITE
var kits := {}; var rects: Array = []; var doors := {}; var marks := {}; var sky: MeshInstance3D; var sky_mat := ShaderMaterial.new(); var time := "dusk"; var nav := NavigationRegion3D.new(); var _rng := RandomNumberGenerator.new(); var hides: Array = []
var homes := {}; var sets: Array = []; var chatter: Array = []; var terraces: Array = []; var ops := {o = [], a = [], b = [], c = [], j = []}
static func c(h: String) -> Color: return Color(h)
func _init() -> void: _rng.seed = 1998
func build() -> void:
	LightField.clear(); _office(); _ranch("a", -26, false, {siding = "siding", st = "#ffffff", roof = "#8a7f86", hall = ["paper_green", "#ffffff"], liv = ["paper_brown", "#fff0dc"], bed = ["paper_rose", "#ffffff"], carpet = "#ffffff"}); _split(); _ranch("c", 16, true, {siding = "siding_cream", st = "#ffffff", roof = "#a08a78", hall = ["panel", "#e8d8c8"], liv = ["paper_blue", "#ffffff"], bed = ["panel", "#ffffff"], carpet = "#c8b0a0"}); _jubilee(); _late = true; Orchard.build(self); _late = false; for q: Array in _walls: (q[0] as Kit).room(q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8])
	_outdoors(); _doors()
	for k: Kit in kits.values(): add_child(k); k.attach()
	for id: String in homes: lights_on(id, true)
	_sky(); add_child(nav); set_time("dusk")
	if ResourceLoader.exists("res://assets/nav.res"): nav.navigation_mesh = load("res://assets/nav.res")
func kit(z: String) -> Kit:
	if not kits.has(z): kits[z] = Kit.new(z, 34.0 if not z.begins_with("j_hall") else 60.0)
	return kits[z]
func out(x: float, z := 0.0) -> Kit:
	var id := "out%d" % floori((x + 60) / 24) if z < 24 else "out%d_%d" % [floori((x + 60) / 24), floori(z / 24)]
	if not kits.has(id): var k := Kit.new(id, 0.0 if z < 24 else 105.0); k.zone = "out"; kits[id] = k
	return kits[id]
func zone_at(p: Vector3) -> String:
	for r: Array in rects: if p.x >= r[1] and p.x <= r[2] and p.z >= r[3] and p.z <= r[4] and p.y > r[5] - .4 and p.y < r[6] - .1: return r[0]
	return "out"
func ceiling(p: Vector3) -> float:
	for r: Array in rects: if p.x >= r[1] and p.x <= r[2] and p.z >= r[3] and p.z <= r[4] and p.y > r[5] - .4 and p.y < r[6]: return r[6]
	return INF
func surface_at(p: Vector3) -> String:
	for r: Array in rects: if p.x >= r[1] and p.x <= r[2] and p.z >= r[3] and p.z <= r[4] and p.y > r[5] - .4 and p.y < r[6] - .1: return r[7]
	if p.y > .9: return "wood" if ground_y(p) < .5 else "grass"
	if absf(p.z) < 6.6 and p.x < 58: return "asphalt"
	if p.z > 6.5 and (absf(p.z - 56) < 6.5 or p.z < 52 and (p.x < -53 or (p.x > 51 and p.x < 58))): return "asphalt"
	if p.x > 53 and p.x < 77 and p.z > -15 and p.z < 15: return "asphalt"
	return "gravel" if p.z < -31.5 else "grass"
var _late := false; var _walls: Array = [] # while homes are being drawn, walls wait until every door is known
func rm(z: String, x0: float, x1: float, z0: float, z1: float, y: float, h: float, s: Dictionary, o: String, foot := "wood") -> Kit:
	rects.append([z, x0, x1, z0, z1, y, y + h, foot]); var k := kit(z); if _late: _walls.append([k, x0, x1, z0, z1, y, h, s, ops[o]])
	else: k.room(x0, x1, z0, z1, y, h, s, ops[o])
	return k
func op(o: String, ax: String, at: float, mid: float, w: float, lo := 0.0, hi := 2.1, tr := true) -> void: ops[o].append(Kit.Op.new(ax, at, mid, w, lo, hi, tr))
var _dq: Array = []
func door(id: String, ax: String, at: float, mid: float, w: float, y: float, h: float, zones: Array, layer := "door", tint := "#ffffff", o := {}) -> void: _dq.append([id, ax, at, mid, w, y, h, layer, tint, zones, o])
func _doors() -> void:
	for q: Array in _dq: var d = Door.new().setup(q[1], q[2], q[3], q[4], q[5], q[6], q[7], c(q[8]), q[9]); d.name = "door_" + q[0]; d.locked = q[10].get("locked", false); d.lock_text = q[10].get("text", "Locked."); d.title = q[10].get("title", "Door"); d.key = q[10].get("key", ""); add_child(d); doors[q[0]] = d
func lamp(p: Vector3, hex: String, r: float, pw: float, z: Variant, g := "") -> void: LightField.add(p, hex, r, pw, z if z is Array else [z], g)
func ceil_light(z: Variant, x: float, y: float, zz: float, hex := "#ffd9a0", r := 7.0, pw := 1.5, g := "", tube := false) -> void:
	var z0: String = z[0] if z is Array else z; kit(z0).prop("tube_light" if tube else "ceiling_lamp", Vector3(x, y - (.02 if tube else 0.0), zz), 0, {col = false}); lamp(Vector3(x, y - .55, zz), hex, r, pw, z, g)
const F := {n = 0.0, s = 180.0, e = -90.0, w = 90.0}
func win(k: Kit, x: float, y: float, z: float, w: float, h: float, face: String, layer := "win_dark", tint := "#ffffff", glow := false) -> void:
	k.panel(Vector3(x, y, z), w, h, F[face], layer, c(tint), 1 if glow else 0); var nx := {n = Vector3(0, 0, -1), s = Vector3(0, 0, 1), e = Vector3(1, 0, 0), w = Vector3(-1, 0, 0)}[face] as Vector3; var s := Vector3(w + .16, .07, .1) if face in "ns" else Vector3(.1, .07, w + .16)
	k.block(Vector3(x, y - .03, z) + nx * .03, s, "wood", c("#d8d0c0"), .5, false); k.block(Vector3(x, y + h + .03, z) + nx * .02, s, "wood", c("#d8d0c0"), .5, false)

# ---------------------------------------------------------------- houses
func _ranch(p: String, cx: float, mir: bool, st: Dictionary) -> void:
	var X := func(u: float) -> float: return cx + 6.5 - u if mir else cx - 6.5 + u
	var Z := func(w: float) -> float: return -11.0 - w
	var R := func(z: String, u0: float, u1: float, w0: float, w1: float, s: Dictionary, foot: String) -> Kit: var a: float = X.call(u0); var b: float = X.call(u1); return rm(p + "_" + z, minf(a, b), maxf(a, b), Z.call(w1), Z.call(w0), 0, 2.6, s, p, foot)
	var fc := func(f: String) -> float: return F[{f = "s", b = "n", r = "w" if mir else "e", l = "e" if mir else "w"}[f]]
	var P := func(z: String, id: String, u: float, w: float, f: String, o := {}) -> void: kit(p + "_" + z).prop(id, Vector3(X.call(u), o.get("y", 0.0), Z.call(w)), fc.call(f), o)
	for q: Array in [["z", 0.0, 5.8, 1.0], ["x", 7.5, 3.6, 1.7], ["z", 5.2, 2.6, 1.5], ["z", 5.2, 10.2, 1.0], ["z", 6.6, 3.4, .95], ["z", 6.6, 6.4, .9], ["z", 6.6, 9.6, .95], ["z", 10.0, 11.2, 1.0]]: op(p, q[0], Z.call(q[1]) if q[0] == "z" else X.call(q[1]), X.call(q[2]) if q[0] == "z" else Z.call(q[2]), q[3], 0, 2.1 if q[3] < 1.4 else 2.25)
	var liv: Kit = R.call("liv", 0.0, 7.5, 0.0, 5.2, {floor = "carpet", ftint = c(st.carpet), ceil = "plaster", bands = [["panel", c("#c8b098"), .9, .7], [st.liv[0], c(st.liv[1]), 3, .55]]}, "carpet")
	var kt: Kit = R.call("kit", 7.5, 13.0, 0.0, 5.2, {floor = "lino", ceil = "plaster", bands = [["wain_teal" if p == "a" else "wain_red", W, .95, .8], ["plaster", c("#e0d8b8"), 3, .5]]}, "lino")
	R.call("hall", 0.0, 13.0, 5.2, 6.6, {floor = "hardwood", ceil = "plaster", bands = [[st.hall[0], c(st.hall[1]), 3, .55]]}, "wood"); R.call("bed", 0.0, 5.0, 6.6, 10.0, {floor = "carpet_violet" if p == "a" else "carpet", ceil = "plaster", bands = [[st.bed[0], c(st.bed[1]), 3, .55]]}, "carpet"); R.call("bath", 5.0, 8.0, 6.6, 10.0, {floor = "bath", ceil = "plaster", bands = [["bath", c("#c8e0d8"), 1.2, 1.0], ["plaster", c("#d8d8c8"), 3, .5]]}, "lino"); R.call("lau", 8.0, 13.0, 6.6, 10.0, {floor = "lino", ftint = c("#b8b0a0"), ceil = "plaster", bands = [["concrete", c("#b8b0a8"), 3, .5]]}, "lino")
	door(p + "_front", "z", Z.call(0), X.call(5.8), 1.0, 0, 2.1, ["out", p + "_liv"], "door", {a = "#9cbeae", c = "#c87848"}[p], {title = "Number nine"}); door(p + "_bed", "z", Z.call(6.6), X.call(3.4), .95, 0, 2.1, [p + "_hall"], "door_plain", "#e8d8c0"); door(p + "_bath", "z", Z.call(6.6), X.call(6.4), .9, 0, 2.1, [p + "_hall"], "door_plain", "#d0d8d0"); door(p + "_lau", "z", Z.call(6.6), X.call(9.6), .95, 0, 2.1, [p + "_hall"], "door_plain", "#d8d0c0"); door(p + "_back", "z", Z.call(10), X.call(11.2), 1.0, 0, 2.1, ["out", p + "_lau"], "door_service", "#c8c8c0", {title = "Back door"})
	# living room
	P.call("liv", "sofa", 1.0, 2.6, "r"); P.call("liv", "coffee_table", 2.5, 2.6, "r"); P.call("liv", "tv_set", 4.6, 4.7, "f"); P.call("liv", "armchair_green" if p == "a" else "armchair", 2.6, .8, "b"); P.call("liv", "side_table", 1.0, 1.1, "r"); P.call("liv", "table_lamp", 1.0, 1.1, "r", {y = .56, col = false}); P.call("liv", "bookshelf", .45, 4.5, "r"); P.call("liv", "phone_desk", 6.9, 4.7, "f", {y = .56, col = false}); P.call("liv", "side_table", 6.9, 4.7, "f"); P.call("liv", "floor_lamp", 7.0, .6, "b", {inset = .2})
	win(liv, X.call(2.6), .95, Z.call(0) - .12, 1.6, 1.2, "n", "curtain", "#e0c0a0"); marks[p + "_phone"] = [Vector3(X.call(6.9), .7, Z.call(4.7)), p + "_liv"]; marks[p + "_tv"] = [Vector3(X.call(4.6), .9, Z.call(4.45)), p + "_liv"]; liv.panel(Vector3(X.call(4.6), .62, Z.call(4.44)), .5, .4, F.s, "static", c("#a8c8d8"), 1)
	liv.panel(Vector3(X.call(.13), 1.35, Z.call(2.6)), .9, .6, fc.call("r"), "postcards" if p == "a" else "map"); lamp(Vector3(X.call(1.0), 1.3, Z.call(1.1)), "#ff9a58", 6.0, 1.5, p + "_liv"); lamp(Vector3(X.call(4.6), 1.0, Z.call(3.9)), "#78b8c8", 4.0, .8, p + "_liv"); lamp(Vector3(X.call(7.0), 1.9, Z.call(.8)), "#ffc890", 5.0, 1.0, p + "_liv", p + "_floorlamp")
	# kitchen
	for u: float in [9.0, 10.0]: P.call("kit", "counter", u, .45, "b")
	P.call("kit", "sink", 11.0, .45, "b"); P.call("kit", "stove", 11.95, .45, "b"); P.call("kit", "fridge", 12.55, 2.0, "l"); for u: float in [9.0, 10.0]: P.call("kit", "wall_cabinet", u, .3, "b", {y = 1.75, col = false})
	win(kt, X.call(11.0), 1.3, Z.call(0) - .12, 1.0, .8, "n", "win_blinds"); P.call("kit", "table", 10.2, 3.2, "f"); P.call("kit", "chair", 9.2, 3.2, "r", {inset = .1}); P.call("kit", "chair", 11.2, 3.2, "l", {inset = .1}); P.call("kit", "tin_shelf", 12.7, 4.3, "l"); P.call("kit", "radio", 8.6, .4, "b", {y = .92, col = false, s = .6}); ceil_light(p + "_kit", X.call(10.2), 2.6, Z.call(3.0), "#ffe0a0", 6.5, 1.6)
	marks[p + "_table"] = [Vector3(X.call(10.2), .8, Z.call(3.2)), p + "_kit"]; marks[p + "_sink"] = [Vector3(X.call(11.0), 0, Z.call(1.35)), p + "_kit"]
	ceil_light(p + "_hall", X.call(6.4), 2.6, Z.call(5.9), "#ffb070", 7.0, .9); lamp(Vector3(X.call(11.6), 1.9, Z.call(5.9)), "#ffb070", 6.0, .8, p + "_hall"); lamp(Vector3(X.call(1.4), 1.9, Z.call(5.9)), "#ff9060", 5.0, .7, p + "_hall"); P.call("hall", "side_table", 12.6, 5.9, "l"); P.call("hall", "coat_rack", .5, 5.9, "r", {inset = .2}); var hk := kit(p + "_hall"); hk.panel(Vector3(X.call(8.0), 1.2, Z.call(6.6) + .12), .7, .55, F.s, "postcards" if p == "c" else "poster_phone")
	# bedroom, bath, laundry
	P.call("bed", "bed", 1.1, 8.7, "f"); P.call("bed", "dresser", 4.6, 9.0, "l"); P.call("bed", "wardrobe", 4.3, 7.4 if false else 9.65, "f") if false else null; P.call("bed", "wardrobe", .5, 7.05 if false else 7.0, "r") if false else null; P.call("bed", "side_table", 2.2, 9.6, "f"); P.call("bed", "table_lamp", 2.2, 9.6, "f", {y = .56, col = false}); lamp(Vector3(X.call(2.2), 1.25, Z.call(9.4)), "#ff9a68", 4.8, 1.3, p + "_bed"); win(kit(p + "_bed"), X.call(1.1), 1.0, Z.call(10) + .12, 1.2, 1.1, "s", "curtain", "#b8a0c0"); marks[p + "_bedside"] = [Vector3(X.call(2.2), .7, Z.call(9.5)), p + "_bed"]
	P.call("bath", "basin", 5.45, 8.0, "r"); P.call("bath", "washer", 7.55, 9.5, "l", {c = "#d8e0d8"}); ceil_light(p + "_bath", X.call(6.5), 2.6, Z.call(8.6), "#c8f0d8", 4.5, 1.2); kit(p + "_bath").panel(Vector3(X.call(5.13), 1.25, Z.call(8.0)), .5, .7, fc.call("r"), "win_dark", c("#a0b8b8"))
	P.call("lau", "washer", 8.55, 8.2, "r"); P.call("lau", "washer", 8.55, 9.0, "r", {c = "#e8e0c8"}); P.call("lau", "boxes", 12.4, 9.3, "l"); P.call("lau", "workbench", 12.5, 7.9, "l"); P.call("lau", "ladder", 9.9, 9.8, "f", {inset = .1}); ceil_light(p + "_lau", X.call(10.5), 2.6, Z.call(8.3), "#ffd090", 5.0, 1.0)
	# outside
	var k := out(cx); k.shell(cx - 6.5, cx + 6.5, -21, -11, 0, 2.75, st.siding, c(st.st), .5, ops[p]); k.gable(cx - 6.5, cx + 6.5, -21, -11, 2.7, 1.9, "shingle", c(st.roof), st.siding, c(st.st))
	win(k, X.call(2.6), .95, -10.86, 1.6, 1.2, "s", "win_lit", "#ffffff", true); win(k, X.call(9.0), 1.1, -10.86, 1.2, 1.0, "s", "win_blinds", "#ffffff", true); win(k, X.call(1.1), 1.0, -21.14, 1.2, 1.1, "n", "win_dark"); win(k, X.call(6.5), 1.4, -21.14, .7, .6, "n", "win_lit", "#c8f0d8", true); win(k, X.call(-.14), 1.0, -15, 1.2, 1.1, "e" if mir else "w", "win_dark")
	k.panel(Vector3(X.call(6.75), 1.5, -10.85), .5, .34, F.s, "sign_nine", W, 0); k.block(Vector3(X.call(5.8), .06, -10.1), Vector3(1.8, .12, 1.6), "concrete", c("#c0b8b0")); k.prop("trash_can", Vector3(X.call(12.4), 0, -10.3), 0)
	lamp(Vector3(X.call(5.0), 2.3, -10.4), "#ff9c50", 6.5, 1.5, "out", "porch"); k.prop("ceiling_lamp", Vector3(X.call(5.0), 2.6, -10.75), 0, {col = false, s = .7}); lamp(Vector3(X.call(2.6), 1.4, -9.6), "#ffb060", 5.5, .9, "out"); lamp(Vector3(X.call(11.2), 2.2, -21.7), "#a8e0c8", 6.0, 1.0, "out")
	marks[p + "_porch"] = [Vector3(X.call(5.8), .12, -9.7), "out"]; marks[p + "_liv"] = [Vector3(X.call(3.8), 0, Z.call(2.6)), p + "_liv"]; marks[p + "_hall"] = [Vector3(X.call(9.0), 0, Z.call(5.9)), p + "_hall"]; marks[p + "_bed"] = [Vector3(X.call(3.4), 0, Z.call(8.2)), p + "_bed"]; marks[p + "_lau"] = [Vector3(X.call(10.6), 0, Z.call(8.0)), p + "_lau"]; marks[p + "_yard"] = [Vector3(X.call(6.5), 0, -26), "out"]; marks[p + "_wash"] = [Vector3(X.call(8.55), .95, Z.call(8.6)), p + "_lau"]; hides.append([Vector3(X.call(.6), 0, Z.call(9.6)), p + "_bed"])
func _split() -> void: # house B: the split-level Kit grew up in
	var x0 := -12.5; var o := "b"; var Z := func(w: float) -> float: return -11.0 - w
	op(o, "z", -11, x0 + 6.4, 1.0, 0, 2.1); op(o, "x", x0 + 8, -12.6, .95, 0, 2.1); op(o, "z", -17, x0 + 5.75, 1.3, 1.4, 3.5); op(o, "z", -17, x0 + 7.25, 1.3, -1.2, .9); op(o, "z", -11, x0 + 10.4, 3.0, 0, 1.0, false); op(o, "z", -17, x0 + 2.5, 1.0, 1.4, 3.5); op(o, "z", -17, x0 + 2.5, 1.0, -1.2, .9); op(o, "x", x0 + 8, -19.4, 1.2, 2.2, 3.4); op(o, "z", -17, x0 + 10.6, 1.0, 0, 2.1)
	var vio := [["paper_rose", c("#d8c0e8"), 9, .55]]; var f := rm("b_foyer", x0 + 5, x0 + 8, -17, -11, -1.2, 5.2, {floor = "hardwood", ceil = "plaster", bands = vio, skip = "f"}, o)
	rects[-1][7] = "wood"; f.grid(Vector3(x0 + 5, 0, -14), Vector3(3, 0, 0), Vector3(0, 0, 3), Vector3.UP, "hardwood", c("#e0c0b0"), .5); f.solid(Vector3(x0 + 6.5, -.15, -12.5), Vector3(3, .3, 3)); f.steps(x0 + 5.1, x0 + 6.45, -14, -17, 0, 1.4, 8, "carpet_violet", W); f.steps(x0 + 6.55, x0 + 7.9, -14, -17, 0, -1.2, 7, "hardwood", c("#a09080")); f.block(Vector3(x0 + 6.5, .5, -15.5), Vector3(.1, 2.6, 3), "panel", c("#c8a898"), .6)
	f.grid(Vector3(x0 + 5, -1.2, -17), Vector3(3, 0, 0), Vector3(0, 0, 3), Vector3.UP, "concrete", c("#605858"), .5); ceil_light("b_foyer", x0 + 6.5, 4.0, -12.8, "#ffb878", 8, 1.6); f.panel(Vector3(x0 + 5.13, 1.3, -12.4), .9, .65, F.e, "board_kid"); f.prop("coat_rack", Vector3(x0 + 5.4, 0, -11.5), -90, {inset = .2})
	var u := rm("b_up", x0, x0 + 8, -21, -17, 1.4, 2.6, {floor = "carpet_violet", ceil = "plaster", bands = [["panel", c("#c0a0b0"), .9, .7], ["paper_blue", W, 9, .55]]}, o, "carpet"); u.prop("sofa", Vector3(x0 + 4.2, 1.4, -20.4), 180); u.prop("coffee_table", Vector3(x0 + 4.2, 1.4, -19.2), 0); u.prop("tv_set", Vector3(x0 + 1.0, 1.4, -19.3), -90); u.panel(Vector3(x0 + 1.25, 2.02, -19.3), .5, .4, F.e, "static", c("#a8c8d8"), 1); u.prop("bookshelf", Vector3(x0 + 4.2, 1.4, -17.35), 0); u.prop("floor_lamp", Vector3(x0 + 6.0, 1.4, -20.5), 0, {inset = .2}); lamp(Vector3(x0 + 6.0, 3.2, -20.3), "#ffb878", 6, 1.5, "b_up"); lamp(Vector3(x0 + 1.6, 2.4, -19.3), "#88a8e8", 4.5, 1.0, "b_up"); u.prop("side_table", Vector3(x0 + 7.4, 1.4, -17.6), 90); u.prop("phone_desk", Vector3(x0 + 7.4, 1.96, -17.6), 90, {col = false}); u.panel(Vector3(x0 + 2.4, 2.6, -20.87), 1.0, .7, F.s, "postcards"); u.prop("tin_shelf", Vector3(x0 + 2.0, 1.4, -20.7), 180)
	var bd := rm("b_bed", x0, x0 + 5, -17, -11, 1.4, 2.6, {floor = "carpet", ftint = c("#c0b0d8"), ceil = "plaster", bands = [["board_kid" if false else "paper_blue", c("#e0d0ff"), 9, .6]]}, o, "carpet"); bd.prop("bed", Vector3(x0 + 1.0, 1.4, -12.4), 0, {s = .92}); bd.prop("dresser", Vector3(x0 + 4.55, 1.4, -14.0), 90); bd.prop("table_lamp", Vector3(x0 + 4.55, 2.2, -14.3), 90, {col = false}); bd.prop("tape_deck", Vector3(x0 + 4.55, 2.2, -13.7), 90, {col = false}); lamp(Vector3(x0 + 4.2, 2.9, -14.2), "#c890ff", 6.5, 1.7, "b_bed"); bd.panel(Vector3(x0 + .13, 2.3, -14.6), 1.3, .95, F.e, "board_kid"); win(bd, x0 + 2.8, 2.3, -11.13, 1.2, 1.1, "n", "curtain", "#a890c8"); bd.prop("boxes", Vector3(x0 + 4.4, 1.4, -11.6), 0); bd.panel(Vector3(x0 + 1.0, 2.5, -11.13), .6, .8, F.n, "poster_league"); bd.prop("chair", Vector3(x0 + 3.2, 1.4, -15.6), 30, {inset = .1, s = .8})
	var dn := rm("b_den", x0, x0 + 8, -21, -17, -1.2, 2.4, {floor = "checker_red", ceil = "ceiling", bands = [["panel", c("#b89880"), 9, .7]]}, o, "lino"); dn.prop("ball_rack", Vector3(x0 + 3.0, -1.2, -20.6), 180); dn.prop("armchair", Vector3(x0 + 1.0, -1.2, -19.2), -90); dn.prop("workbench", Vector3(x0 + 7.4, -1.2, -19.4), 90); dn.prop("radio", Vector3(x0 + 7.4, -.2, -19.7), 90, {col = false, s = .7}); dn.prop("shoe_shelf", Vector3(x0 + 5.2, -1.2, -20.7), 180); ceil_light("b_den", x0 + 4.0, 1.2, -19.0, "#ff8a50", 6.5, 1.4); dn.panel(Vector3(x0 + .13, .0, -18.0), .6, .8, F.e, "poster_league"); dn.panel(Vector3(x0 + 5.2, .35, -17.13), .8, .6, F.n, "newspaper")
	var lu := rm("b_lau", x0, x0 + 5, -17, -11, -1.2, 2.4, {floor = "concrete", ceil = "wood_dark", bands = [["brick", c("#a89890"), 9, .5]]}, o, "concrete"); lu.prop("furnace", Vector3(x0 + 1.4, -1.2, -11.8), 0, {s = .85}); lu.prop("washer", Vector3(x0 + 4.5, -1.2, -13.6), 90); lu.prop("washer", Vector3(x0 + 4.5, -1.2, -14.4), 90); lu.prop("crate", Vector3(x0 + .6, -1.2, -16.0), 10); lu.prop("boxes", Vector3(x0 + 4.4, -1.2, -11.6), 40); ceil_light("b_lau", x0 + 2.6, 1.2, -14.2, "#ffa060", 5.5, 1.1); lamp(Vector3(x0 + 1.4, -.5, -12.6), "#ff5020", 3.0, 1.2, "b_lau")
	var g := rm("b_gar", x0 + 8, x0 + 13, -17, -11, 0, 2.7, {floor = "concrete", ceil = "wood_dark", bands = [["concrete", c("#a8a0a0"), 9, .5]]}, o, "concrete"); g.prop("workbench", Vector3(x0 + 12.5, 0, -14.2), 90); g.prop("pegboard", Vector3(x0 + 12.85, 1.15, -14.2), 90, {col = false}); g.prop("car_blue", Vector3(x0 + 10.6, 0, -14.4), 180, {s = .78}); g.prop("crate", Vector3(x0 + 8.6, 0, -16.3), 0); g.prop("ladder", Vector3(x0 + 12.75, 0, -11.9), 90, {inset = .1}); ceil_light("b_gar", x0 + 9.2, 2.7, -14.0, "#d8e8ff", 6, 1.2, "", true)
	g.panel(Vector3(x0 + 10.4, 1.0, -11.13), 3.0, 1.6, F.n, "garage", c("#8a8090"))
	door("b_front", "z", -11, x0 + 6.4, 1.0, 0, 2.1, ["out", "b_foyer"], "door", "#a598c8", {title = "Number nine"}); door("b_gar", "x", x0 + 8, -12.6, .95, 0, 2.1, ["b_foyer"], "door_plain", "#c8b8c8"); door("b_bed", "z", -17, x0 + 2.5, 1.0, 1.4, 2.1, ["b_up"], "door_plain", "#c8b8e8", {title = "Your room"}); door("b_lau", "z", -17, x0 + 2.5, 1.0, -1.2, 2.1, ["b_den"], "door_service", "#b0a090"); door("b_back", "z", -17, x0 + 10.6, 1.0, 0, 2.1, ["out", "b_gar"], "door_service", "#c0b8c0", {title = "Garage door"})
	var k := out(-6); var s := "siding_violet"; k.shell(x0, x0 + 8, -21, -11, 0, 4.1, s, W, .5, ops[o]); k.gable(x0, x0 + 8, -21, -11, 4.05, 1.8, "shingle", c("#706478"), s, W); k.shell(x0 + 8.1, x0 + 13, -17, -11, 0, 2.8, s, W, .5, ops[o]); k.grid(Vector3(x0 + 8, 2.8, -17.4), Vector3(5.4, 0, 0), Vector3(0, .0, 6.9), Vector3.UP, "shingle", c("#706478"), .5, 1.5); k.block(Vector3(x0 + 10.6, 2.86, -10.6), Vector3(5.5, .16, .12), "wood", c("#cfc6b4"), .5, false)
	k.panel(Vector3(x0 + 10.4, 1.0, -10.86), 3.0, 1.6, F.s, "garage", c("#c8c0d8")); win(k, x0 + 2.8, 2.3, -10.86, 1.3, 1.2, "s", "win_lit", "#d0a0ff", true); win(k, x0 + 2.4, .3, -10.86, 1.0, .5, "s", "win_dark"); win(k, x0 + 4.2, 2.3, -21.14, 1.4, 1.1, "n", "win_lit", "#ffffff", true); win(k, x0 - .14, 2.3, -14, 1.2, 1.1, "w", "win_dark"); k.panel(Vector3(x0 + 7.3, 1.5, -10.85), .5, .34, F.s, "sign_nine"); k.block(Vector3(x0 + 6.4, .06, -10.1), Vector3(1.8, .12, 1.6), "concrete", c("#c0b8b0")); lamp(Vector3(x0 + 5.6, 2.3, -10.3), "#c090ff", 6.5, 1.5, "out", "porch"); lamp(Vector3(x0 + 2.8, 2.6, -9.5), "#b080ff", 5.0, .9, "out"); k.prop("ceiling_lamp", Vector3(x0 + 5.6, 2.7, -10.75), 0, {col = false, s = .7}); lamp(Vector3(x0 + 10.6, 2.3, -17.8), "#a8e0c8", 6, .9, "out")
	for q: Array in [["b_porch", x0 + 6.4, .12, -9.7, "out"], ["b_phone", x0 + 7.4, 2.1, -17.6, "b_up"], ["b_bedside", x0 + 4.55, 2.35, -13.75, "b_bed"], ["b_hall", x0 + 6.5, 0, -12.6, "b_foyer"], ["b_up", x0 + 5.8, 1.4, -18.8, "b_up"], ["b_den", x0 + 4.5, -1.2, -18.6, "b_den"], ["b_bed", x0 + 2.8, 1.4, -14.6, "b_bed"], ["b_lau", x0 + 2.6, -1.2, -14.4, "b_lau"], ["b_gar", x0 + 8.9, 0, -15.0, "b_gar"], ["b_yard", x0 + 6, 0, -26, "out"], ["b_bench", x0 + 12.3, 1.05, -14.2, "b_gar"]]: marks[q[0]] = [Vector3(q[1], q[2], q[3]), q[4]]
func _office() -> void:
	var o := "o"; op(o, "z", -9, -45.0, 1.1); op(o, "z", -14.5, -49.4, 1.0); op(o, "z", -19, -43.0, 1.0)
	var k := rm("o_front", -51, -41, -14.5, -9, 0, 3.0, {floor = "checker", ceil = "ceiling", bands = [["wain_teal", W, 1.05, .8], ["paper_green", c("#f0f0d8"), 9, .55]]}, o, "lino"); k.prop("desk_counter", Vector3(-46.2, 0, -12.5), 180); k.prop("desk_counter", Vector3(-44.2, 0, -12.5), 180); k.prop("copier", Vector3(-42.0, 0, -14.0), 180); k.prop("filing", Vector3(-47.6, 0, -14.1), 180); k.prop("filing", Vector3(-46.8, 0, -14.1), 180); k.prop("postcard_rack", Vector3(-41.7, 0, -10.2), 90); k.prop("folding_chair", Vector3(-50.4, 0, -10.2), -90); k.prop("folding_chair", Vector3(-50.4, 0, -10.9), -90); k.prop("payphone", Vector3(-50.7, 0, -12.6), -90); k.prop("radio", Vector3(-46.9, 1.08, -12.55), 180, {col = false, s = .6}); k.prop("table_lamp", Vector3(-43.6, 1.08, -12.6), 180, {col = false}); k.panel(Vector3(-44.6, 1.3, -14.37), 1.8, 1.2, F.s, "map"); k.panel(Vector3(-41.13, 1.4, -12.6), 1.2, .9, F.w, "cork"); k.panel(Vector3(-50.87, 1.3, -10.4), .8, 1.0, F.e, "poster_phone"); win(k, -48.4, .9, -9.13, 2.6, 1.6, "n", "win_blinds", "#c8c0b0"); ceil_light("o_front", -46, 3.0, -11.6, "#fff0b8", 9, 1.5, "", true); lamp(Vector3(-43.6, 1.9, -12.4), "#ffb060", 5, 1.3, "o_front"); lamp(Vector3(-50.2, 1.9, -12.6), "#a8f0c8", 3.5, .8, "o_front")
	var b := rm("o_back", -51, -41, -19, -14.5, 0, 3.0, {floor = "hardwood", ceil = "ceiling", bands = [["wain_teal", c("#c0d8d0"), 1.05, .8], ["paper_brown", W, 9, .55]]}, o); b.prop("photo_booth", Vector3(-48.3, 0, -18.2), 180); b.prop("wardrobe", Vector3(-46.0, 0, -18.6), 180); b.prop("coat_rack", Vector3(-44.6, 0, -18.5), 180, {inset = .2}); b.prop("workbench", Vector3(-41.6, 0, -16.6), 90); b.prop("pegboard", Vector3(-41.14, 1.1, -16.6), 90, {col = false}); b.prop("shoe_shelf", Vector3(-50.6, 0, -16.0), -90); b.prop("armchair_green", Vector3(-45.4, 0, -15.2), 0); b.prop("floor_lamp", Vector3(-50.4, 0, -18.4), 0, {inset = .2}); ceil_light("o_back", -46.4, 3.0, -16.6, "#ffc080", 8, 1.6); lamp(Vector3(-50, 1.9, -18), "#ff9060", 4.5, 1.0, "o_back")
	door("o_front", "z", -9, -45.0, 1.1, 0, 2.1, ["out", "o_front"], "door", "#c89868", {title = "Address Office"}); door("o_back", "z", -14.5, -49.4, 1.0, 0, 2.1, ["o_front"], "door_plain", "#d8c8a8", {title = "Fitting room"}); door("o_rear", "z", -19, -43.0, 1.0, 0, 2.1, ["out", "o_back"], "door_service", "#c0c0b0", {title = "Rear door"})
	var e := out(-46); e.shell(-51, -41, -19, -9, 0, 4.9, "brick", c("#e8c8b8"), .5, ops[o]); e.grid(Vector3(-51.1, 4.9, -19.1), Vector3(10.2, 0, 0), Vector3(0, 0, 10.2), Vector3.UP, "asphalt", c("#80787c"), .5, 2); e.panel(Vector3(-46, 3.3, -8.8), 5.2, 1.25, F.s, "sign_office", W, 1); win(e, -48.4, .9, -8.86, 2.6, 1.6, "s", "win_blinds", "#ffe8c0", true); win(e, -42.6, 1.0, -8.86, 1.1, 1.4, "s", "win_lit", "#ffffff", true); e.block(Vector3(-46, 2.7, -8.45), Vector3(10, .1, 1.1), "enamel", c("#7aa898"), .5, false); e.prop("mailbox", Vector3(-43.6, 0, -7.4), 180); lamp(Vector3(-45.4, 2.4, -7.6), "#ffd890", 9, 1.8, "out", ""); lamp(Vector3(-48.4, 1.6, -7.6), "#ffe0a0", 6, 1.0, "out")
	for q: Array in [["office_phone", -50.6, 1.3, -12.6, "o_front"], ["june", -45.0, 0, -13.4, "o_front"], ["booth", -48.3, 0, -17.2, "o_back"], ["office_in", -46.0, 0, -10.6, "o_front"], ["office_board", -41.4, 1.6, -12.6, "o_front"], ["office_bench", -41.8, 1.1, -16.6, "o_back"], ["office_out", -45.0, 0, -7.8, "out"], ["office_wardrobe", -46.0, 1.2, -18.2, "o_back"], ["spawn", -46.6, 0, -16.4, "o_back"]]: marks[q[0]] = [Vector3(q[1], q[2], q[3]), q[4]]

# ---------------------------------------------------------------- Jubilee Lanes
func _jubilee() -> void:
	var o := "j"; for q: Array in [["x", 76, 0, 2.2, 0, 2.4], ["x", 82, 0, 4.0, 0, 2.7], ["z", 5, 79, 1.1, 0, 2.1], ["x", 82, 10.6, 1.0, 0, 2.1], ["z", -5, 79, 1.1, 0, 2.1], ["x", 76, -9.2, 1.2, .95, 2.0], ["x", 82, -10.6, 1.0, 0, 2.1], ["z", -8, 86.5, 2.6, 0, 2.4], ["x", 92, -10.6, 1.0, 0, 2.1], ["z", -13, 100, 1.1, 0, 2.1], ["z", -8, 107, 1.1, 0, 2.1], ["x", 105, 7.2, 1.0, 0, 2.1], ["z", 8, 84.4, 1.0, 0, 2.1]]: op(o, q[0], q[1], q[2], q[3], q[4], q[5])
	op(o, "x", 105, 0, 12.4, .1, 1.3, false)
	var red := [["wain_red", W, 1.05, .7], ["wood", c("#a86848"), 9, .5]]; var L := {floor = "carpet_lanes", ceil = "ceiling", ctint = c("#a08878"), bands = red}
	var k := rm("j_lobby", 76, 82, -5, 5, 0, 3.2, L, o, "carpet"); k.prop("postcard_rack", Vector3(76.6, 0, 3.8), -90); k.prop("vending", Vector3(76.7, 0, -4.2), -90); k.prop("lane_seat", Vector3(76.7, 0, 2.6), -90) if false else null; k.prop("payphone", Vector3(81.7, 0, 4.0), 90); k.panel(Vector3(76.13, 1.3, 2.4), 1.4, 1.1, F.e, "sign_circles"); k.panel(Vector3(78.6, 1.5, -4.87), .8, 1.0, F.s, "sign_missing") if false else null; k.panel(Vector3(80.9, 1.3, -4.87), .8, 1.1, F.s, "poster_league"); ceil_light("j_lobby", 79, 3.2, -1.5, "#ff9a60", 8, 1.6, "j_main"); ceil_light("j_lobby", 79, 3.2, 3, "#ff9a60", 7, 1.2, "j_main"); lamp(Vector3(77.4, 1.6, -4.0), "#60e0ff", 4, 1.1, "j_lobby", "j_main")
	k = rm("j_shoe", 76, 82, 5, 13, 0, 3.0, L, o, "carpet"); k.prop("desk_counter", Vector3(79.8, 0, 7.6), 0); k.prop("desk_counter", Vector3(77.8, 0, 7.6), 0); for x: float in [76.9, 78.2, 79.5, 80.8]: k.prop("shoe_shelf", Vector3(x, 0, 12.6), 0)
	k.panel(Vector3(79, 2.2, 12.85), 1.8, .5, F.n, "sign_shoes", W, 1); k.prop("ball_rack", Vector3(76.6, 0, 10.4), -90); ceil_light("j_shoe", 79, 3.0, 9.4, "#ffc070", 7.5, 1.6, "j_main", true); lamp(Vector3(79, 2.2, 6.2), "#ff7050", 4, .9, "j_shoe", "j_main")
	k = rm("j_lock", 76, 82, -13, -5, 0, 3.0, {floor = "checker_red", ceil = "ceiling", bands = [["wain_teal", W, 1.2, .8], ["plaster", c("#c8c0a8"), 9, .5]]}, o, "lino"); for z: float in [-12.2, -7.9 if false else -11.0]: k.prop("locker", Vector3(81.6 if false else 77.0 + (0 if z < -12 else 0), 0, z), -90) if z > -12 else k.prop("locker", Vector3(78.0, 0, -12.6), 180)
	k.prop("locker", Vector3(79.3, 0, -12.6), 180); k.prop("locker", Vector3(81.65, 0, -7.4), 90); k.prop("lane_seat", Vector3(79.4, 0, -9.4), 0); k.prop("coat_rack", Vector3(81.5, 0, -8.9), 90, {inset = .2}); ceil_light("j_lock", 79, 3.0, -8.6, "#b8f0d8", 7, 1.2, "j_main", true); lamp(Vector3(76.9, 1.9, -9.2), "#7088ff", 3.5, 1.0, "j_lock")
	# the lanes
	k = rm("j_hall", 82, 105, -8, 8, 0, 5.0, {floor = "carpet_lanes", ceil = "ceiling", ctint = c("#806860"), bands = [["wain_red", W, 1.05, .7], ["mural", c("#e0c0c0"), 9, .2]], skip = "f"}, o, "carpet"); k.grid(Vector3(82, 0, -8), Vector3(4, 0, 0), Vector3(0, 0, 16), Vector3.UP, "carpet_lanes", W, .5); k.solid(Vector3(93.5, -.15, 0), Vector3(23, .3, 16)); k.grid(Vector3(86, 0, -8), Vector3(3, 0, 0), Vector3(0, 0, 16), Vector3.UP, "hardwood", c("#ffd8a8"), .5)
	for i in 6:
		var z := -5.0 + i * 2.0; k.grid(Vector3(89, .0, z - .55), Vector3(16, 0, 0), Vector3(0, 0, 1.1), Vector3.UP, "lane", W, .5, 1.0, 0, Callable(), Vector2(0, 0)); for s in [-1, 1]: k.grid(Vector3(89, -.0, z + s * .775 - .225), Vector3(16, 0, 0), Vector3(0, 0, .45), Vector3.UP, "metal", c("#4a4450"), .5, 1.6)
		k.block(Vector3(97, .04, z + 1.0), Vector3(16, .08, .06), "wood_dark", W, .5, false); k.prop("pin_deck", Vector3(104.7, .0, z), 90, {col = false, s = Vector3(1.7, 1.3, 1)}); lamp(Vector3(103.6, 1.6, z), "#fff0c8", 4.5, 1.5, "j_hall", "j_main")
	k.grid(Vector3(89, 0, -8), Vector3(16, 0, 0), Vector3(0, 0, 2), Vector3.UP, "hardwood", c("#906858"), .5); k.grid(Vector3(89, 0, 6), Vector3(16, 0, 0), Vector3(0, 0, 2), Vector3.UP, "hardwood", c("#906858"), .5)
	k.grid(Vector3(104.88, 5, -7.9), Vector3(0, 0, 15.8), Vector3(0, -3.1, 0), Vector3(-1, 0, 0), "mural", W, .2)
	for z: float in [-4, 0, 4]: k.prop("ball_return", Vector3(88.0, 0, z), 90); k.prop("score_board", Vector3(89.5, 3.6, z), 90, {col = false}); k.prop("score_desk", Vector3(85.2, 0, z + 1.2), 90); k.prop("lane_seat", Vector3(84.6, 0, z - .8), -90)
	for x: float in [87, 95, 102]: for z: float in [-4, 4]: ceil_light("j_hall", x, 5.0, z, "#ff8a50" if x < 100 else "#ffb070", 10, 1.5, "j_main", true)
	lamp(Vector3(84, 2.4, 0), "#ff4838", 7, .9, "j_hall", "j_main"); lamp(Vector3(97, 1.5, -7), "#3860d0", 7, .5, "j_hall"); lamp(Vector3(97, 1.5, 7), "#3860d0", 7, .5, "j_hall")
	k = rm("j_off", 82, 89, 8, 13, 0, 3.0, {floor = "carpet", ceil = "ceiling", bands = [["panel", c("#c8a080"), 9, .7]]}, o, "carpet"); k.prop("desk", Vector3(87.6, 0, 11.0), 90); k.prop("chair", Vector3(88.5, 0, 11.0), 90, {inset = .1}); k.prop("filing", Vector3(83.0, 0, 12.5), 0); k.prop("filing", Vector3(83.8, 0, 12.5), 0); k.prop("tape_deck", Vector3(87.6, .8, 11.4), 90, {col = false}); k.prop("table_lamp", Vector3(87.5, .8, 10.4), 90, {col = false}); lamp(Vector3(87.2, 1.7, 10.5), "#ffc060", 6, 1.6, "j_off"); k.panel(Vector3(86, 1.3, 12.87), 1.6, 1.0, F.n, "cork"); k.panel(Vector3(88.87, 1.4, 9.4), .7, .9, F.w, "poster_league"); k.prop("bookshelf", Vector3(85.4, 0, 12.6), 0) if false else null
	k = rm("j_bar", 82, 92, -13, -8, 0, 3.2, {floor = "checker", ceil = "ceiling", ctint = c("#907068"), bands = red}, o, "lino"); for x: float in [84.5, 86.5, 88.5]: k.prop("desk_counter", Vector3(x, 0, -11.0), 180); 
	for x: float in [84, 85.5, 87, 88.5]: k.prop("stool", Vector3(x, 0, -10.2), 0, {inset = .1})
	k.prop("bookshelf", Vector3(85, 0, -12.6), 180); k.prop("bookshelf", Vector3(86.2, 0, -12.6), 180); k.prop("fridge", Vector3(87.8, 0, -12.5), 180); k.prop("jukebox", Vector3(91.4, 0, -8.8), 90); k.panel(Vector3(89.6, 1.7, -12.87), 1.4, .8, F.s, "neon_pin", W, 1); ceil_light("j_bar", 86.5, 3.2, -9.8, "#ff7050", 7, 1.4, "j_main"); lamp(Vector3(90.6, 1.4, -9.2), "#ff50a0", 5, 1.4, "j_bar", "j_main"); lamp(Vector3(89.4, 2.0, -12.2), "#ff3050", 5, 1.2, "j_bar", "j_main")
	k = rm("j_serv", 92, 109, -13, -8, 0, 3.2, {floor = "concrete", ceil = "wood_dark", bands = [["concrete", c("#a89c98"), 9, .5]]}, o, "concrete"); k.prop("breaker", Vector3(96.0, 1.5, -12.8), 180, {col = false, s = 1.4}); k.prop("crate", Vector3(93.4, 0, -12.2), 5); k.prop("crate", Vector3(94.2, 0, -12.3), -8); k.prop("crate", Vector3(93.6, .8, -12.3), 18); k.prop("ladder", Vector3(98.4, 0, -12.7), 180, {inset = .1}); k.prop("ball_rack", Vector3(103.6, 0, -12.5), 180); k.prop("workbench", Vector3(97.6, 0, -8.5), 0); k.prop("boxes", Vector3(108.3, 0, -12.2), 0); k.prop("trash_can", Vector3(101.8, 0, -12.4), 0); ceil_light("j_serv", 100, 3.2, -10.5, "#ffd080", 7.5, 1.1, "", true); lamp(Vector3(96, 2.0, -12.0), "#ff5030", 4, 1.0, "j_serv")
	k = rm("j_pins", 105, 109, -8, 13, 0, 3.4, {floor = "concrete", ftint = c("#a09890"), ceil = "wood_dark", bands = [["brick", c("#908080"), 9, .5]]}, o, "concrete"); for i in 6: k.block(Vector3(105.6, .5, -5.0 + i * 2.0), Vector3(.9, 1.0, 1.3), "metal", c("#706870"), .5); k.prop("pin", Vector3(107.9 + _rng.randf() * .6, 0, -5.4 + i * 2.1), _rng.randf() * 360, {col = false})
	k.prop("mech_board", Vector3(107.0, 0, 12.5), 0); k.prop("speaker", Vector3(108.7, 2.0, 4), 90, {col = false}); k.prop("pin_deck", Vector3(108.6, 0, -2), 90); k.prop("ladder", Vector3(108.75, 0, 1.5), 90, {inset = .1}); for z: float in [-5, 1, 7]: ceil_light("j_pins", 107.4, 3.4, z, "#ff9858", 6, 1.1, "j_main", true)
	lamp(Vector3(107.2, 2.2, 11.4), "#ffe0a0", 5, 1.5, "j_pins")
	door("j_shoe", "z", 5, 79, 1.1, 0, 2.1, ["j_lobby"], "door_plain", "#d89070"); door("j_staff", "x", 82, 10.6, 1.0, 0, 2.1, ["j_shoe"], "door_service", "#c8b0a0", {title = "Staff"}); door("j_lock", "z", -5, 79, 1.1, 0, 2.1, ["j_lobby"], "door_plain", "#90b8b0", {title = "Lockers"}); door("j_lb", "x", 82, -10.6, 1.0, 0, 2.1, ["j_lock"], "door_service", "#b0a898"); door("j_bs", "x", 92, -10.6, 1.0, 0, 2.1, ["j_bar"], "door_service", "#a89888", {title = "Service"}); door("j_alley", "z", -13, 100, 1.1, 0, 2.1, ["out", "j_serv"], "door_service", "#c0b8b0", {title = "Service door", locked = true, text = "Bolted from inside. A coin on the fire escape might bring someone out.", key = "alley"}); door("j_sp", "z", -8, 107, 1.1, 0, 2.1, ["j_serv"], "door_service", "#a8a0a0", {title = "Pin corridor"}); door("j_ph", "x", 105, 7.2, 1.0, 0, 2.1, ["j_hall"], "door_service", "#a88878", {title = "Pin corridor"}); door("j_off", "z", 8, 84.4, 1.0, 0, 2.1, ["j_hall"], "door_plain", "#c89868", {title = "A. Voss, Manager"}); door("j_front", "x", 76, 0, 2.2, 0, 2.4, ["out", "j_lobby"], "door", "#c85848", {title = "Jubilee Lanes", locked = true, text = "Closed. The sign says OPEN."})
	var e := out(88); for q: Array in [[76, 92], [92, 109]]: pass
	for i in 2:
		var kx := out([80.0, 100.0][i]); var x0: float = [76.0, 92.0][i]; var x1: float = [92.0, 109.0][i]; var b := [["brick", c("#d8a898"), 6.2, .5]]; var ao := func(p: Vector3) -> float: return clampf(.55 + p.y * .4, .55, 1.0)
		if i == 0: kx.wall("x", 75.9, 76, -13.1, 13.1, 0, 5.6, -1, b, ops[o], ao)
		else: kx.wall("x", 109.1, 109, -13.1, 13.1, 0, 5.6, 1, b, ops[o], ao)
		kx.wall("z", -13.1, -13, x0 - .1, x1 + .1, 0, 5.6, -1, b, ops[o], ao); kx.wall("z", 13.1, 13, x0 - .1, x1 + .1, 0, 5.6, 1, b, ops[o], ao); kx.grid(Vector3(x0, 5.6, -13.1), Vector3(x1 - x0, 0, 0), Vector3(0, 0, 26.2), Vector3.UP, "asphalt", c("#706468"), .4, 3)
	e = out(77); e.panel(Vector3(75.8, 3.3, 0), 9.0, 2.2, F.w, "sign_jubilee", W, 1); e.prop("roof_pin", Vector3(77.6, 5.5, 7.5), 90, {col = false}); for z: float in [-5.4, 5.4]: win(e, 75.86, .9, z, 2.6, 1.6, "w", "win_lit", "#ff9080", true)
	e.panel(Vector3(75.85, 1.1, 9.4), .9, 1.2, F.w, "poster_league"); e.block(Vector3(74.9, 3.0, 0), Vector3(2.0, .16, 7), "enamel", c("#b03a30"), .5, false); for z: float in [-3.3, 3.3]: e.block(Vector3(74.1, 1.5, z), Vector3(.14, 3, .14), "enamel", c("#e8d8b8"), 1)
	e.block(Vector3(75.3, .45, -9.2), Vector3(1.0, .9, 1.4), "crate" if false else "wood", c("#a08870"), .6); lamp(Vector3(73.6, 3.6, 0), "#ff5a48", 13, 2.4, "out", "j_sign"); lamp(Vector3(73.4, 4.4, 7), "#ff3850", 11, 1.7, "out", "j_sign"); lamp(Vector3(74.6, 1.8, 0), "#ffb070", 6, 1.3, "out", "j_sign"); lamp(Vector3(100, 2.5, -14.2), "#ffd080", 7, 1.5, "out"); out(100).prop("ceiling_lamp", Vector3(100, 2.8, -13.4), 0, {col = false})
	for q: Array in [["j_door", 73.6, 0, 0, "out"], ["j_lobby", 79, 0, 0, "j_lobby"], ["j_window", 75.2, .9, -9.2, "out"], ["j_alley", 100, 0, -14.6, "out"], ["j_coat", 81.4, 1.2, -8.9, "j_lock"], ["j_score", 85.2, 1.1, 1.2, "j_hall"], ["j_wick", 84.4, 0, 1.2, "j_hall"], ["j_foul", 88.6, 0, -1.0, "j_hall"], ["j_alma", 98, 0, 0, "j_hall"], ["j_breaker", 96.0, 1.5, -12.5, "j_serv"], ["j_board", 107, 1.0, 12.1, "j_pins"], ["j_tape", 87.5, .95, 11.4, "j_off"], ["j_t1", 77.8, 1.15, 7.7, "j_shoe"], ["j_t2", 91.0, 1.3, -9.4, "j_bar"], ["j_t3", 97.6, 1.1, -8.7, "j_serv"], ["j_desk", 87.6, .95, 10.8, "j_off"], ["j_pin1", 107.6, 0, -4, "j_pins"], ["j_pin2", 107.6, 0, 4, "j_pins"], ["j_pin3", 99, 0, -10.6, "j_serv"], ["j_bar", 90, 0, -9.6, "j_bar"], ["j_exit_front", 72, 0, 0, "out"], ["j_dot", 80, 0, 1.6, "j_lobby"], ["j_dotgo", 78, 0, -2.4, "j_lobby"], ["busstop", 66, 0, 8.8, "out"]]: marks[q[0]] = [Vector3(q[1], q[2], q[3]), q[4]]

# ---------------------------------------------------------------- outdoors
var FOOT := [[-51.1, -40.9, -19.1, -8.9], [-32.6, -19.4, -21.1, -10.9], [-12.6, -4.4, -21.1, -10.9], [-4.5, .6, -17.1, -10.9], [9.4, 22.6, -21.1, -10.9], [75.9, 109.1, -13.1, 13.1]]
func _in_foot(x: float, z: float) -> bool:
	for r: Array in FOOT: if x > r[0] and x < r[1] and z > r[2] and z < r[3]: return true
	return false
func _strip(x0: float, x1: float, z0: float, z1: float, layer: String, tint: Color, uvm: float, step := 2.0, flag := 0, y := 0.0) -> void: # ground cut around buildings, split per chunk
	var xs := [x0, x1]; var zs := [z0, z1]
	for i in range(-3, 9): var q := -60.0 + i * 24; if q > x0 and q < x1: xs.append(q)
	for q: float in [24, 48, 72]: if q > z0 and q < z1: zs.append(q)
	for r: Array in FOOT: for v: float in [r[0], r[1]]: if v > x0 and v < x1 and r[3] > z0 and r[2] < z1: xs.append(v)
	for r: Array in FOOT: for v: float in [r[2], r[3]]: if v > z0 and v < z1: zs.append(v)
	xs.sort(); zs.sort()
	for i in xs.size() - 1: for j in zs.size() - 1:
		var a: float = xs[i]; var b: float = xs[i + 1]; var p: float = zs[j]; var q: float = zs[j + 1]
		if b - a < .02 or q - p < .02 or _in_foot((a + b) / 2, (p + q) / 2): continue
		var tn := func(v: Vector3) -> float: return .86 + .14 * sin(v.x * 1.7 + v.z * .9) * sin(v.z * 1.1 - v.x * .4)
		out((a + b) / 2, (p + q) / 2).grid(Vector3(a, y, p), Vector3(b - a, 0, 0), Vector3(0, 0, q - p), Vector3.UP, layer, tint, uvm, step, flag, tn, Vector2(a, p) * uvm)
## ground colliders between buildings, so cellars have somewhere to be
func pads(z0: float, z1: float, x0 := -60.0, x1 := 58.0) -> Array:
	var zs := [z0, z1]; var o := []; for r: Array in FOOT: for v: float in [r[2], r[3]]: if v > z0 and v < z1 and r[1] > x0 and r[0] < x1: zs.append(v)
	zs.sort()
	for j in zs.size() - 1:
		var a: float = zs[j]; var b: float = zs[j + 1]; if b - a < .02: continue
		var cuts := FOOT.filter(func(r: Array) -> bool: return r[2] < (a + b) / 2 and r[3] > (a + b) / 2 and r[1] > x0 and r[0] < x1); cuts.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0]); var x := x0
		for r: Array in cuts:
			if r[0] > x: o.append([x, r[0], a, b])
			x = maxf(x, r[1])
		if x < x1: o.append([x, x1, a, b])
	return o
func ground_y(p: Vector3) -> float:
	for t: Array in terraces: if p.x >= t[0] and p.x <= t[1] and p.z >= t[2] and p.z <= t[3]: return t[4]
	return 0.0
func _outdoors() -> void:
	_strip(-60, 58, -4, 4, "asphalt", c("#d0c8d8"), .4, 1.6, 2); _strip(-60, 58, 4, 6.5, "sidewalk", W, .5, 1.25, 2, .1); _strip(-60, 58, -6.5, -4, "sidewalk", W, .5, 1.25, 2, .1); _strip(58, 76, -13, 13, "asphalt", c("#d8d0d0"), .4, 1.6, 2)
	for s in [-1, 1]: for i in 5: var x := -60.0 + i * 24; out(x + 12).grid(Vector3(x, .1, s * 4), Vector3(minf(24, 58 - x), 0, 0), Vector3(0, -.1, 0), Vector3(0, 0, -s), "concrete", W, .5, 3)
	_strip(-60, 58, -31.5, -6.5, "grass", W, .4, 2.0);  _strip(58, 118, -31.5, -13, "asphalt", c("#a8a0a0"), .4, 2.4); _strip(58, 118, 13, 24, "grass", W, .4, 3); _strip(-60, 118, -37, -31.5, "dirt", W, .4, 2.4); _strip(109.1, 118, -13, 13, "grass", W, .4, 3); _strip(-41, 9, -37, -37, "dirt", W, .4)
	for q: Array in [[-60, -12.6, -40, 24], [-12.6, -4.4, -40, -21.1], [-12.6, -4.4, -10.9, 24], [-4.4, 120, -40, 24]]: out(-6).solid(Vector3((q[0] + q[1]) / 2.0, -.25, (q[2] + q[3]) / 2.0), Vector3(q[1] - q[0], .5, q[3] - q[2]))
	for z: float in [-5.25, 5.25]: out(0).solid(Vector3(-1, .05, z), Vector3(118, .1, 2.5))
	for i in 14: var x := -56.0 + i * 8; out(x).grid(Vector3(x, .012, -.08), Vector3(3, 0, 0), Vector3(0, 0, .16), Vector3.UP, "enamel", c("#c8a850"), .5, 3)
	# borders
	for i in 30: var x := -57.0 + i * 6; for z: float in [-37.4, 24.4]: if z < 0 or x > 57: out(x).prop("hedge", Vector3(x, 0, z), 0, {s = Vector3(2.1, 2.3, 1.6), col = false})
	out(-6).solid(Vector3(29, 3, -37.6), Vector3(180, 6, 1)); out(88).solid(Vector3(88, 3, 24.6), Vector3(60, 6, 1)); out(-59).solid(Vector3(-60.2, 3, -7), Vector3(1, 6, 64)); out(117).solid(Vector3(118, 3, -7), Vector3(1, 6, 64))
	for z: float in [-34, -28, -22, -16, -10, -4, 2, 8, 14, 20]: out(-59).prop("fence", Vector3(-59.2, 0, z), 90, {s = Vector3(3, 1.6, 1), col = false}); out(117).prop("hedge", Vector3(117.4, 0, z), 90, {s = Vector3(2.1, 2.3, 1.6), col = false})
	out(-59).prop("water_tower", Vector3(-70, 0, -24), 20, {col = false, s = 1.3})
	# yards: fences between lots with gaps, shortcuts and cover
	for q: Array in [[-38.5, -19], [-16, -22], [5, -20], [27, -20]]: for z: float in [-30.5, -28.5, -26.5, -24.5, -12.5]: if z != q[1]: out(q[0]).prop("fence", Vector3(q[0], 0, z), 90)
	for q: Array in [[-36.5, -23], [-14.5, -1], [7, 23]]: var x: float = q[0]
	for x: float in [-34.5, -32.5, -30.5, -23, -21, -18.5, -13.5, -11.5, -9.5, -2, 0, 2.5, 7.5, 9.5, 11.5, 19, 21, 23]: out(x).prop("fence", Vector3(x, 0, -31.4), 0)
	for q: Array in [["tree_red", -36, -8.4, 0], ["tree", -17.8, -8.6, 40], ["tree_red", 4.4, -8.8, 80], ["tree_bare", 26, -9, 0], ["tree", -29, -26.5, 20], ["tree_bare", -9, -27.5, 60], ["tree_red", 13, -27, 200], ["tree_bare", -54, -12, 10], ["tree_red", -30, 9.0, 0], ["tree", -4, 9.2, 0], ["tree_bare", 20, 9.0, 0], ["tree_red", 46, 9.4, 100], ["tree", 34, -14, 0], ["tree_red", 44, -20, 60], ["tree_bare", 52, -10, 0], ["tree", 38, -27, 0], ["tree_red", 112, -4, 0]]: out(q[1]).prop(q[0], Vector3(q[1], 0, q[2]), q[3], {col = false}); out(q[1]).solid(Vector3(q[1], 1, q[2]), Vector3(.5, 2, .5))
	for q: Array in [[-33.6, -9.6], [-24, -10.0], [-13.4, -9.8], [-1.8, -10.0], [9, -9.7], [18.6, -10.0], [23.6, -14], [-19, -23], [-3.6, -24], [6.4, -26], [30, -9], [41, -10], [57, -11], [59.4, 11], [48, -14], [73, -15.4], [66, -16.2]]: out(q[0]).prop("bush", Vector3(q[0], 0, q[1]), _rng.randf() * 360, {s = _rng.randf_range(.9, 1.3), inset = .3}); hides.append([Vector3(q[0], 0, q[1]), "out"])
	for i in 60: var x := _rng.randf_range(-57, 115); var z := (_rng.randf_range(-31, -22.5) if i % 2 == 0 else (_rng.randf_range(-36.8, -36) if i % 3 == 0 else _rng.randf_range(7, 10.5))); if not _in_foot(x, z) and not (x > 58 and z > 0 and z < 13) and not (x > 72 and z > -31): out(x).prop("weeds", Vector3(x, 0, z), _rng.randf() * 360, {col = false, s = _rng.randf_range(.6, 1.2)})
	for i in 26: var x := _rng.randf_range(-56, 56); var z := _rng.randf_range(-10.2, -7) if i % 2 == 0 else _rng.randf_range(6.8, 10); out(x).grid(Vector3(x, .015 + i * .0004, z), Vector3(2.4, 0, 0), Vector3(0, 0, 1.6), Vector3.UP, "leaves", W, .5, 2.4)
	for q: Array in [["car", -37, 2.6, 90], ["car_blue", -16, -2.7, -90], ["car", 8, 2.7, 90], ["car", 33, -2.6, -90], ["car_blue", 62, -9, 0], ["car", 66.5, -9, 180], ["car", 70, 9.5, 180]]: out(q[1]).prop(q[0], Vector3(q[1], 0, q[2]), q[3])
	for x: float in [-30, -10, 12, 36]: out(x).prop("mailbox", Vector3(x, .1, -6.2), 180)
	for q: Array in [[-52, 1], [-34, -1], [-14, 1], [6, -1], [28, 1], [48, -1]]: var s: float = q[1]; out(q[0]).prop("street_light", Vector3(q[0], .1, s * 6.1), 0 if s > 0 else 180, {col = false}); out(q[0]).solid(Vector3(q[0], 1.5, s * 6.1), Vector3(.2, 3, .2)); lamp(Vector3(q[0], 5.3, s * 4.4), "#ff8a40" if int(q[0]) % 3 != 0 else "#7ae8c0", 14, 2.2, "out", "street")
	for q: Array in [[60.5, 11], [60.5, -11.5], [74, -20]]: out(q[0]).prop("street_light", Vector3(q[0], 0, q[1]), 90 if q[1] == 11 else -90, {col = false}); lamp(Vector3(q[0], 5.2, q[1]), "#80e8c8", 13, 1.7, "out", "street")
	for x: float in [-44, -20, 2, 24, 49.6]: out(x).prop("power_pole", Vector3(x, 0, 7.2), 90, {col = false}); out(x).solid(Vector3(x, 2, 7.2), Vector3(.3, 4, .3))
	for x: float in [-20, 2, 24]: for z: float in [6.6, 7.8]: out(x).block(Vector3(x - 11, 7.4 - .35, z), Vector3(22, .03, .03), "enamel", c("#16141c"), .5, false)
	out(-39).prop("payphone_post", Vector3(-39.2, .1, -5.8), 180); marks.street_phone = [Vector3(-39.2, 1.3, -5.6), "out"]; lamp(Vector3(-39.2, 2.2, -5.3), "#a8f0d0", 4.5, 1.4, "out"); out(66).prop("payphone_post", Vector3(66, 0, -12.2), 180); marks.lot_phone = [Vector3(66, 1.3, -12.0), "out"]; lamp(Vector3(66, 2.2, -11.6), "#a8f0d0", 4.5, 1.4, "out")
	for q: Array in [[-23, -26.5], [15, -25]]: out(q[0]).prop("laundry_line", Vector3(q[0], 0, q[1]), 20, {col = false})
	for q: Array in [[96, -15.0, 0], [104, -15.2, 8]]: out(q[0]).prop("dumpster", Vector3(q[0], 0, q[1]), q[2]); hides.append([Vector3(q[0] + 1.6, 0, q[1]), "out"])
	for q: Array in [["crate", 92, -14.6], ["trash_can", 90.6, -14.2], ["boxes", 88, -14.4], ["trash_can", -39.6, -14], ["crate", -52.4, -16]]: out(q[1]).prop(q[0], Vector3(q[1], 0, q[2]), _rng.randf() * 60)
	out(66).block(Vector3(66, .5, 11.8), Vector3(3, .08, .5), "wood", W, .5); out(66).prop("fence", Vector3(66, 0, 12.6), 0); out(66).panel(Vector3(68.2, 1.2, 11.9), .8, .8, F.n, "sign_circles", W, 0); out(66).block(Vector3(68.2, .7, 11.96), Vector3(.08, 1.4, .08), "metal"); marks.dawn_bus = [Vector3(64, 0, 0), "out"]
	# sealed south side
	var cols := [["siding", "#c0c8c0"], ["siding_cream", "#c8c0b8"], ["siding_violet", "#b8b0c0"], ["siding", "#d0b8b0"]]
	for i in 4:
		var cx: float = [-38, -13, 11, 35][i]; var k := out(cx); k.shell(cx - 6, cx + 6, 11, 19, 0, 2.8, cols[i][0], c(cols[i][1]), .5, []); k.gable(cx - 6, cx + 6, 11, 19, 2.75, 2.0, "shingle", c("#6a6068"), cols[i][0], c(cols[i][1])); k.panel(Vector3(cx + 1, 0, 10.86), 1.0, 2.1, F.n, "door", c("#8a7a78")); k.panel(Vector3(cx + 1, 1.0, 10.82), .8, .5, F.n, "sign_sealed"); win(k, cx - 2.4, .95, 10.86, 1.5, 1.2, "n", "win_dark"); win(k, cx + 4, 1.0, 10.86, 1.1, 1.1, "n", "win_dark"); k.block(Vector3(cx + 1, .06, 10.2), Vector3(1.8, .12, 1.5), "concrete", c("#a8a0a0"))
		if i == 1: win(k, cx - 2.4, .95, 10.84, 1.5, 1.2, "n", "eye_blinds"); lamp(Vector3(cx - 2.4, 1.6, 9.6), "#c8e8a0", 4, .7, "out")
		k.solid(Vector3(cx, 2, 15), Vector3(12, 4, 8))
	marks.watch_window = [Vector3(-15.4, 1.5, 10.9), "out"]
func _sky() -> void:
	var s := SphereMesh.new(); s.radius = 160; s.height = 190; s.radial_segments = 24; s.rings = 10; s.is_hemisphere = false; sky = MeshInstance3D.new(); sky.mesh = s; sky_mat.shader = preload("res://shaders/sky.gdshader"); sky.material_override = sky_mat; sky.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); add_child(sky)
const TIMES := {
	dusk = {amb = "#8a7088", sun = "#f09868", dir = Vector3(-.75, .32, .3), fog = "#4a2a44", far = 95.0, inside = "#68586a", street = true}, night = {amb = "#4c5484", sun = "#5a6aa8", dir = Vector3(.4, .8, .3), fog = "#0e0c20", far = 70.0, inside = "#5a5068", street = true}, dawn = {amb = "#a098a4", sun = "#e8c0a8", dir = Vector3(.8, .3, .2), fog = "#8a7480", far = 120.0, inside = "#7a7078", street = false},
	day = {amb = "#c4c8ce", sun = "#fff0d0", dir = Vector3(.3, .85, .35), fog = "#a8b4c0", far = 150.0, inside = "#8a8684", street = false}}
## Mid-play the change is spread out: the sky crosses over and rooms catch up one by one, nearest first.
func drift(t: String) -> void:
	if t == time: return
	var old: Texture2D = sky_mat.get_shader_parameter("a"); _slow = true; set_time(t); _slow = false; sky_mat.set_shader_parameter("a", old); sky_mat.set_shader_parameter("k", 0.0); var tw := create_tween(); tw.tween_method(func(x: float) -> void: sky_mat.set_shader_parameter("k", x), 0.0, 1.0, 6.0)
var _slow := false; var seats: Array = []; var beds: Array = []
func set_time(t: String) -> void:
	time = t; var q: Dictionary = TIMES[t]; LightField.ambient.clear(); LightField.ambient["out"] = c(q.amb).srgb_to_linear(); LightField.default_amb = c(q.inside).srgb_to_linear(); LightField.sun_col = c(q.sun).srgb_to_linear() * 1.1; LightField.sun_dir = (q.dir as Vector3).normalized(); LightField.set_group("street", q.street); var f := c(q.fog).srgb_to_linear(); RenderingServer.global_shader_parameter_set("sp_fog", Vector4(f.r, f.g, f.b, q.far)); var tx: Texture2D = load("res://assets/tex/sky_%s.png" % t); sky_mat.set_shader_parameter("a", tx); sky_mat.set_shader_parameter("b", tx); sky_mat.set_shader_parameter("k", 0.0); _relight()
func _relight() -> void:
	var now := []
	for n: String in kits:
		var h: String = n.get_slice("_", 0)
		if homes.has(h) and homes[h].kits.has(n) and not homes[h].get("on", false): kits[n].stale = true
		else: now.append(n)
	if not _slow: rebake(now); return
	var p := (Game.player as Player).global_position; for n: String in now: kits[n].stale = true
	now.sort_custom(func(a: String, b: String) -> bool: return _far(a, p) < _far(b, p)); LightField.in_zone("out"); _q = now
func _far(n: String, p: Vector3) -> float: var b: AABB = kits[n].mi.get_aabb(); return p.distance_to(p.clamp(b.position, b.end))
func set_power(on: bool) -> void: LightField.set_group("j_main", on); rebake(kits.keys().filter(func(k: String) -> bool: return k.begins_with("j_")))
func rebake(names: Array) -> void:
	LightField.in_zone("out"); var id := WorkerThreadPool.add_group_task(func(i: int) -> void: kits[names[i]].bake(), names.size()); WorkerThreadPool.wait_for_group_task_completion(id)
	for n: String in names: kits[n].commit()
	baked.emit()
## Interiors of the homes on Orchard Street are lit and drawn only when somebody could see into them.
var _q: Array = []
func _process(_d: float) -> void:
	if _q.is_empty(): return
	var n: String = _q.pop_front(); if _q.is_empty(): baked.emit.call_deferred()
	if kits[n].stale:
		kits[n].bake(); kits[n].commit()
func _cull(p: Vector3) -> void:
	for id: String in homes:
		var h: Dictionary = homes[id]; var b: AABB = h.box; var d := p.distance_to(p.clamp(b.position, b.end)); var on := d < 15.0; if on == h.get("on") and d > 26: continue
		for n: String in h.kits:
			var k: Kit = kits[n]; if d < 26 and k.stale and not _q.has(n): _q.append(n)
			if on and k.stale:
				k.bake(); k.commit(); _q.erase(n)
			k.mi.visible = on
		h.on = on
func home_at(p: Vector3) -> String: var z := zone_at(p); return z.get_slice("_", 0) if homes.has(z.get_slice("_", 0)) else ""
func lights_on(id: String, on: bool) -> void: # which of the two sets of panes the street sees
	var g: Array = homes[id].glass; if g.size(): g[0].visible = on; g[1].visible = not on
func follow(p: Vector3) -> void: sky.global_position = Vector3(p.x, -12, p.z); _cull(p)
func mark(n: String) -> Vector3: return marks[n][0]
