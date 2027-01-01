class_name Home
extends RefCounted
const SEAT_H := {stool = .5}
## Drafting table for one building. Everything is given in the house's own plan: u runs across the front from its left end,
## w runs back from the front wall, y is measured from the ground floor. The outside is drawn from the same numbers as the
## rooms, so a window you see from the street is the window you stand at upstairs.
const FACE := {n = 0.0, s = 180.0, e = -90.0, w = 90.0}
const NV := {n = Vector3(0, 0, -1), s = Vector3(0, 0, 1), e = Vector3(1, 0, 0), w = Vector3(-1, 0, 0)}
var l: Level; var id := ""; var ox := 0.0; var oz := 0.0; var s := 1; var by := .45; var rooms := {}; var ops: Array; var lit: Kit; var dark: Kit; var trim := Color("#d8d0c0"); var title := ""
## s = 1: the front looks south. s = -1: it looks north, and the whole plan is turned round.
func _init(lv: Level, i: String, x: float, z: float, side: int, base := .45) -> void:
	l = lv; id = i; ox = x; oz = z; s = side; by = base; l.ops[id] = []; ops = l.ops[id]; lit = Kit.new("out"); dark = Kit.new("out"); lit.name = "lit_" + id; dark.name = "dark_" + id; l.kits["lit_" + id] = lit; l.kits["dark_" + id] = dark; l.homes[id] = {kits = [], box = AABB(), glass = [lit, dark], base = base, side = side}
func X(u: float) -> float: return ox + s * u
func Z(w: float) -> float: return oz - s * w
func at(u: float, w: float, y := 0.0) -> Vector3: return Vector3(X(u), by + y, Z(w))
func dir(f: String) -> String: return ({f = "s", b = "n", l = "w", r = "e"} if s > 0 else {f = "n", b = "s", l = "e", r = "w"})[f]
func yaw(f: String) -> float: return FACE[dir(f)]
func ext(u := 5.0, w := 4.0) -> Kit: return l.out(X(u), Z(w))
func sp(a: float, b: float, along_u: bool) -> Array: var p := X(a) if along_u else Z(a); var q := X(b) if along_u else Z(b); return [minf(p, q), maxf(p, q)]
func room(n: String, u0: float, u1: float, w0: float, w1: float, y: float, h: float, st: Dictionary, foot := "wood") -> Kit:
	var a := sp(u0, u1, true); var b := sp(w0, w1, false); st = st.duplicate()
	for k in ["hole", "chole"]: if st.has(k): var q: Array = st[k]; st[k] = sp(q[0], q[1], true) + sp(q[2], q[3], false)
	rooms[n] = [u0, u1, w0, w1, y, h]; var z := id + "_" + n; var k = l.rm(z, a[0], a[1], b[0], b[1], by + y, h, st, id, foot); l.homes[id].kits.append(z); l.marks[z] = [at((u0 + u1) / 2, (w0 + w1) / 2, y), z]
	var bx := AABB(Vector3(a[0], by + y, b[0]), Vector3(a[1] - a[0], h, b[1] - b[0])); l.homes[id].box = bx if (l.homes[id].box as AABB).size == Vector3.ZERO else (l.homes[id].box as AABB).merge(bx); return k
func style(floor_: String, wall: String, wt := "#ffffff", o := {}) -> Dictionary:
	var b := [[wall, Color(wt), 9, .55]]; if o.has("wain"): b = [[o.wain, Color(o.get("wtint", "#ffffff")), .95, .75]] + b
	var d := {floor = floor_, ceil = "plaster", bands = b}; for k: String in o: if k not in ["wain", "wtint"]: d[k] = Color(o[k]) if k in ["ftint", "ctint"] else o[k]
	return d
func op(ax: String, p: float, mid: float, w: float, y := 0.0, h := 2.1, tr := true) -> void: ops.append(Kit.Op.new("x", X(p), Z(mid), w, by + y, by + y + h, tr) if ax == "u" else Kit.Op.new("z", Z(p), X(mid), w, by + y, by + y + h, tr))
func door(n: String, ax: String, p: float, mid: float, w: float, y: float, zs: Array, layer := "door_plain", tint := "#e0d4c4", o := {}) -> void:
	op(ax, p, mid, w, y); if zs.has("out"): # a doorstep, so the floor carries on through the wall
		var c := Vector3(X(p), by + y - .1, Z(mid)) if ax == "u" else Vector3(X(mid), by + y - .1, Z(p)); var k = l.out(c.x, c.z); k.block(c, Vector3(.5, .204, w) if ax == "u" else Vector3(w, .204, .5), "wood_dark", Color("#a09080"))
	l.door(id + "_" + n, "x" if ax == "u" else "z", X(p) if ax == "u" else Z(p), Z(mid) if ax == "u" else X(mid), w, by + y, 2.1, zs.map(func(q: String) -> String: return q if q == "out" else id + "_" + q), layer, tint, o)
func P(r: String, prop: String, u: float, w: float, f := "f", o := {}) -> void:
	o = o.duplicate(); var y: float = o.get("y", 0.0)
	if prop == "sofa": for s: float in [-.45, .45]: l.seats.append([at(u, w, float(rooms[r][4])) + Vector3(s, 0, 0).rotated(Vector3.UP, deg_to_rad(yaw(f) + float(o.get("turn", 0.0)))), deg_to_rad(yaw(f) + float(o.get("turn", 0.0))), id + "_" + r, .42])
	elif prop in ["chair", "armchair", "armchair_green", "rocker", "stool"]: l.seats.append([at(u, w, float(rooms[r][4])), deg_to_rad(yaw(f) + float(o.get("turn", 0.0))), id + "_" + r, SEAT_H.get(prop, .42)])
	elif prop in ["bed", "bunk"]: l.beds.append([at(u, w, float(rooms[r][4])), deg_to_rad(yaw(f)), id + "_" + r, prop == "bunk"])
	elif prop == "wardrobe": l.robes.append([at(u, w, float(rooms[r][4])), deg_to_rad(yaw(f)), id + "_" + r])
	if prop == "mannequin": l.dummies.append([at(u, w, float(rooms[r][4])), deg_to_rad(yaw(f) + float(o.get("turn", 0.0)))])
	elif prop in ["mirror_tall", "vanity"]: l.glass.append([at(u, w, float(rooms[r][4]) + 1.1), id + "_" + r])
	l.kit(id + "_" + r).prop(prop, at(u, w, float(rooms[r][4]) + y), yaw(f) + float(o.get("turn", 0.0)), o)
func light(r: String, u: float, w: float, hex: String, rad: float, pw: float, y := 1.6, g := "") -> void: l.lamp(at(u, w, float(rooms[r][4]) + y), hex, rad, pw, id + "_" + r, g)
func bulb(r: String, u: float, w: float, hex := "#ffd098", rad := 6.5, pw := 1.3, prop := "ceiling_lamp") -> void: var h: float = rooms[r][5]; P(r, prop, u, w, "f", {y = h, col = false}); light(r, u, w, hex, rad, pw, h - .6)
func table_lamp(r: String, u: float, w: float, y := .56, hex := "#ff9a58", pw := 1.3) -> void: P(r, "table_lamp", u, w, "f", {y = y, col = false}); light(r, u, w, hex, 5.2, pw, y + .7)
func mark(n: String, u: float, w: float, r: String) -> void: l.marks[id + "_" + n] = [at(u, w, float(rooms[r][4]) if r != "out" else -by), id + "_" + r if r != "out" else "out"]
func tv(r: String, u: float, w: float, f: String, show: String, prop := "tv_set", o := {}) -> void: # the set, and whatever it is showing
	P(r, prop, u, w, f, o); var d: Vector3 = {f = Vector3(0, 0, s), b = Vector3(0, 0, -s), l = Vector3(-s, 0, 0), r = Vector3(s, 0, 0)}[f]; var side := d.cross(Vector3.UP); var big := prop == "organ_tv"; var c := at(u, w, float(rooms[r][4]) + (.49 if big else .5)) + d * .27 - side * (.0 if not big else -.18); l.kit(id + "_" + r).panel(c, .56 if big else .5, .42 if big else .38, yaw(f), show, Color.WHITE, 1); l.sets.append([c, id + "_" + r, atan2(d.x, d.z), .56 if big else .5, .42 if big else .38])
## a picture, rug or sign. On a wall: side of the room, distance along it, height. Rugs lie on the floor.
func hang(r: String, side: String, p: float, y: float, w: float, h: float, layer: String, tint := "#ffffff", glow := 0) -> void:
	var q: Array = rooms[r]; var u := p; var v := p
	match side:
		"f": v = q[2] + .125
		"b": v = q[3] - .125
		"l": u = q[0] + .125
		"r": u = q[1] - .125
	if layer == "mirror_cab": l.glass.append([at(u, v, float(q[4]) + y), id + "_" + r])
	l.kit(id + "_" + r).panel(at(u, v, float(q[4]) + y), w, h, FACE[dir({f = "b", b = "f", l = "r", r = "l"}[side])], layer, Color(tint), glow)
func kit_panel(r: String, u: float, v: float, y: float, w: float, h: float, layer: String, tint := "#ffffff") -> void: l.kit(id + "_" + r).panel(at(u, v, y), w, h, yaw("b"), layer, Color(tint))
func rug(r: String, u: float, w: float, du: float, dw: float, layer: String, tint := "#ffffff") -> void: var a := sp(u - du / 2, u + du / 2, true); var b := sp(w - dw / 2, w + dw / 2, false); l.kit(id + "_" + r).grid(Vector3(a[0], by + float(rooms[r][4]) + .012, b[0]), Vector3(a[1] - a[0], 0, 0), Vector3(0, 0, b[1] - b[0]), Vector3.UP, layer, Color(tint), .5, 1.0, 0, Callable(), Vector2.ZERO, true)
## one window, both sides of the wall at once. Outside it has a lit and an unlit pane and the household decides which shows.
func win(r: String, side: String, p: float, y: float, w: float, h: float, o := {}) -> void:
	var q: Array = rooms[r]; var d := dir(side); var nv: Vector3 = NV[d]; var c: Vector3 = {f = at(p, q[2]), b = at(p, q[3]), l = at(q[0], p), r = at(q[1], p)}[side]; c.y = by + float(q[4]) + y; var k := ext((q[0] + q[1]) / 2, (q[2] + q[3]) / 2)
	hang(r, side, p, y + h / 2, w, h, o.get("inside", "curtain"), o.get("tint", "#d8c0a8")); var m := c + nv * .14 + Vector3(0, h / 2, 0); lit.panel(m, w, h, FACE[d], o.get("lit", "sash_lit"), Color(o.get("glow", "#ffffff")), 1); dark.panel(m, w, h, FACE[d], o.get("dark", "sash_dark"))
	var along := Vector3(absf(nv.z), 0, absf(nv.x)); var out := nv.abs(); for e: Array in [[-.035, .07, .16, .12], [h + .04, .08, .16, .08]]: k.block(c + nv * .16 + Vector3(0, e[0], 0), along * (w + e[2]) + out * e[3] + Vector3(0, e[1], 0), "wood", trim, .5, false)
	if o.has("shut"): for q2 in [-1, 1]: k.panel(c + nv * .135 + Vector3(0, h / 2, 0) + along * q2 * (w / 2 + .23), .36, h, FACE[d], "door_plain", Color(o.shut))
## outside walls for one block of the plan
func skin(u0: float, u1: float, w0: float, w1: float, y0: float, y1: float, layer: String, tint: String, base := "brick", bt := "#a89890") -> void:
	var a := sp(u0, u1, true); var b := sp(w0, w1, false); var k := ext((u0 + u1) / 2, (w0 + w1) / 2); k.shell(a[0], a[1], b[0], b[1], by + y0, by + y1, layer, Color(tint), .5, ops); l.foot(a[0] - .1, a[1] + .1, b[0] - .1, b[1] + .1)
	if y0 <= 0 and y0 > -.1 and by > .02: var g = l.ground_y(at((u0 + u1) / 2, (w0 + w1) / 2)); k.shell(a[0] - .04, a[1] + .04, b[0] - .04, b[1] + .04, g, by + .02, base, Color(bt), .5, [])
	for x: float in [a[0] - .1, a[1] + .1]: for z: float in [b[0] - .1, b[1] + .1]: k.block(Vector3(x, by + (y0 + y1) / 2, z), Vector3(.14, y1 - y0, .14), "wood", trim, .5, false)
func gable(u0: float, u1: float, w0: float, w1: float, y: float, h: float, ridge: String, layer: String, tint: String, wl: String, wt: String, over := .45) -> void:
	var a := sp(u0, u1, true); var b := sp(w0, w1, false); var k := ext((u0 + u1) / 2, (w0 + w1) / 2)
	if ridge == "u": k.gable(a[0], a[1], b[0], b[1], by + y, h, layer, Color(tint), wl, Color(wt), over)
	else: k.gable2(a[0], a[1], b[0], b[1], by + y, h, layer, Color(tint), wl, Color(wt), over, trim)
func stairs(r: String, u0: float, u1: float, wa: float, wb: float, ya: float, yb: float, layer := "hardwood", tint := "#d8c0a8") -> void: # climbs from wa to wb
	var a := sp(u0, u1, true); l.kit(id + "_" + r).steps(a[0], a[1], Z(wa), Z(wb), by + ya, by + yb, maxi(3, roundi(absf(yb - ya) / .2)), layer, Color(tint))
func rail(r: String, u0: float, w0: float, u1: float, w1: float, y: float, tint := "#6a4a38") -> void: (l.kit(id + "_" + r) if r != "out" else ext(u0, w0)).rail(at(u0, w0, y), at(u1, w1, y), Color(tint))
func block(u: float, w: float, y: float, du: float, dw: float, dy: float, layer: String, tint := "#ffffff", col := true, r := "out") -> void: (ext(u, w) if r == "out" else l.kit(id + "_" + r)).block(at(u, w, y), Vector3(du, dy, dw), layer, Color(tint), .5, col)
## a porch: boards, posts, rails with a gap for the steps, a roof, and a way down to the path
func porch(u0: float, u1: float, d: float, step: float, o := {}) -> void:
	var y: float = o.get("y", 0.0); var g: float = l.ground_y(at((u0 + u1) / 2, -d - 1.5)) - by; var k := ext((u0 + u1) / 2, -d / 2); var tr: String = o.get("rail", "#e8e0d0"); var sw: float = o.get("sw", 1.7); var a := sp(u0, u1, true); var b := sp(-.1, -d, false)
	k.grid(Vector3(a[0], by + y, b[0]), Vector3(a[1] - a[0], 0, 0), Vector3(0, 0, b[1] - b[0]), Vector3.UP, o.get("deck", "deck"), Color(o.get("dt", "#ffffff")), .5, 1.2); k.solid(Vector3((a[0] + a[1]) / 2, by + y - .1, (b[0] + b[1]) / 2), Vector3(a[1] - a[0], .2, b[1] - b[0]))
	var h := by + y - (g + by); if h > .05: for q: Array in [[Vector3(a[0], by + y, Z(-d)), Vector3(a[1] - a[0], 0, 0), NV[dir("f")]], [Vector3(X(u0), by + y, b[0]), Vector3(0, 0, b[1] - b[0]), NV[dir("l")]], [Vector3(X(u1), by + y, b[0]), Vector3(0, 0, b[1] - b[0]), NV[dir("r")]]]: k.grid(q[0], q[1], Vector3(0, -h, 0), q[2], o.get("skirt", "fence"), Color(o.get("st", "#b0a8a0")), .7, 2)
	if o.get("rails", true): for q: Array in [[u0 + .06, -d + .06, step - sw / 2, -d + .06], [step + sw / 2, -d + .06, u1 - .06, -d + .06], [u0 + .06, -d + .06, u0 + .06, -.15], [u1 - .06, -d + .06, u1 - .06, -.15]]: if absf(q[2] - q[0]) + absf(q[3] - q[1]) > .3 and not (o.get("open", "") == "l" and q[0] == u0 + .06 and q[2] == u0 + .06): k.rail(at(q[0], q[1], y), at(q[2], q[3], y), Color(tr))
	var top: float = o.get("top", 2.55); var n: int = o.get("posts", 4); for i in n: var u := lerpf(u0 + .1, u1 - .1, i / float(maxi(1, n - 1))); if absf(u - step) > sw / 2 - .05: var pw: float = o.get("pw", .13); k.block(at(u, -d + .1, y + top / 2), Vector3(pw, top, pw), o.get("pl", "wood"), Color(tr), .5)
	if o.get("roof", true): # lean-to
		var rise: float = o.get("rise", .55); var A := at(u0 - .25, .05, y + top + rise); var B := at(u1 + .25, .05, y + top + rise); var dn := at(0, -d - .3, y + top) - at(0, .05, y + top + rise); dn.x = 0; var nn := (B - A).cross(dn).normalized(); nn = nn if nn.y > 0 else -nn
		k.deck([[A, B, B + dn, A + dn]]); k.grid(A, B - A, dn, nn, o.get("rl", "shingle"), Color(o.get("rt", "#8a7f86")), .5, 1.5); k.grid(A - Vector3(0, .06, 0), B - A, dn, -nn, "wood", Color("#8a8078"), .5, 2); k.grid(A + dn, B - A, Vector3(0, -.16, 0), NV[dir("f")], "wood", Color(tr), .5, 3); for e: Array in [[A, "l"], [B, "r"]]: k.quad4(e[0], e[0] + dn, e[0] + dn, Vector3(e[0].x, e[0].y + dn.y, e[0].z), NV[dir(e[1])], "wood", Color(tr))
	if h > .05: flight(step - sw / 2, step + sw / 2, -d - maxf(.5, h * 1.5), -d, g, y, "concrete" if o.get("stone", false) else "deck")
func flight(u0: float, u1: float, wa: float, wb: float, ya: float, yb: float, layer := "concrete", tint := "#ffffff") -> void: var a := sp(u0, u1, true); ext(u0, wa).steps(a[0], a[1], Z(wa), Z(wb), by + ya, by + yb, maxi(2, roundi(absf(yb - ya) / .17)), layer, Color(tint))
func chimney(u: float, w: float, y1: float, layer := "brick", wide := .8) -> void: var g = l.ground_y(at(u, w)) - by; block(u, w, (g + y1) / 2, wide, .6, y1 - g, layer, "#d8c8c0"); block(u, w, y1, wide + .14, .74, .14, "concrete", "#a8a0a0", false)
## bathroom, kitchen run: the same few rules everywhere so every one of them works
func bath(r: String, u0: float, u1: float, w0: float, w1: float, tub := true) -> void:
	P(r, "toilet", u0 + .45, w1 - .5, "f"); P(r, "vanity", u1 - .6, w1 - .4, "f"); if tub: P(r, "tub", u0 + .55, w0 + .95, "f") if w1 - w0 > 2.9 else null
	bulb(r, (u0 + u1) / 2, (w0 + w1) / 2, "#d0f0e0", 4.6, 1.1)
