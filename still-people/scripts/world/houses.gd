class_name Houses
extends RefCounted
## Everybody else's house. Each is drawn from its line in the plan: a kind, a state of upkeep, and a front room you can see into from
## the pavement, with a door its own people use. Drafted like the rest: u across the front from the left, w back from it.
const SHOW := ["tv_card", "tv_news", "static"]
const PAPER := ["paper_green", "paper_brown", "paper_rose", "paper_blue", "paper_circles", "paper_fern", "paper_swan", "paper_fruit", "paint_mint", "paint_mustard", "paint_pink", "panel"]
const FLOOR := ["carpet", "carpet_beige", "hardwood", "parquet", "carpet_violet"]
const DOORS := ["door_blue", "door_green", "door", "door_grand"]
static func c(h: String) -> Color: return Color(h)
static func build(l: Level, id: String) -> void:
	var q: Dictionary = Plan.LOTS[id]; var k: String = q.k; var H := new(); H.l = l; H.id = id; H.q = q; H.rng.seed = id.hash(); H.w = q.w; H.d = q.d
	l.placed(Plan.house(id), func() -> void:
		H.h = Home.new(l, id, -H.w / 2, 0, 1, H.rng.randf_range(.25, .6) if k in ["bung", "cape", "two", "four", "manor"] else .12); H.h.trim = c(["#d8d0c0", "#efe8dc", "#c8c0b0", "#8a9088"][H.rng.randi() % 4]); H.call(k))
var l: Level; var id := ""; var q: Dictionary; var h: Home; var w := 8.0; var d := 8.0; var rng := RandomNumberGenerator.new(); var K: Kit; var panes: Array = []; var up_: Array = []; var rise_ := 2.75
func pick(a: Array) -> Variant: return a[rng.randi() % a.size()]
func neat() -> bool: return q.get("st", "") in ["neat", "still"]
func empty() -> bool: return q.has("empty")
# ---- pieces
## a pane on the outside wall. The lit one shows when somebody is up; now and then somebody is standing at it.
func pane(side: String, p: float, y: float, ww: float, hh: float, who := false) -> void:
	var n: Vector3 = Home.NV[{f = "s", b = "n", l = "w", r = "e"}[side]]; var at: Vector3 = {f = h.at(p, 0), b = h.at(p, d), l = h.at(0, p), r = h.at(w, p)}[side]; at.y = h.by + y; var yaw: float = Home.FACE[{f = "s", b = "n", l = "w", r = "e"}[side]]; var m := at + n * .13; var al := Vector3(absf(n.z), 0, absf(n.x)); var out := n.abs(); var shut: String = q.get("shut", ""); panes.append([side, p, y, ww, hh])
	if q.has("ruin") or empty() and rng.randf() < .5: h.dark.panel(m, ww, hh, yaw, "fence", c("#8a8078")); h.lit.panel(m, ww, hh, yaw, "fence", c("#8a8078"))
	else:
		h.dark.panel(m, ww, hh, yaw, pick(["sash_dark", "sash_dark", "win_dark"])); h.lit.panel(m, ww, hh, yaw, pick(["sash_lit", "sash_lit", "win_lit", "win_blinds"]) if q.k != "apt" else "win_flat", c(pick(["#ffffff", "#ffffff", "#ffe8c0", "#c0d8ff"])), 1)
		if who: figure(m + n * .015, al, hh, yaw)
	for e: Array in [[-.035, .07, .16, .12], [hh + .04, .08, .16, .08]]: K.block(at + n * .15 + Vector3(0, float(e[0]), 0), al * (ww + e[2]) + out * e[3] + Vector3(0, e[1], 0), "wood", h.trim, .5, false)
	if shut != "": for s in [-1, 1]: K.panel(at + n * .125 + Vector3(0, hh / 2, 0) + al * s * (ww / 2 + .23), .36, hh, yaw, "door_plain", c(shut))
func figure(at: Vector3, al: Vector3, hh: float, _yaw: float) -> void:
	var x := rng.randf_range(-.18, .18); var s := hh * .55; var B: Kit = h.lit; var dk := c("#241c28"); var n := al.cross(Vector3.UP); if n.dot(at - h.at(w / 2, d / 2)) < 0: n = -n
	B.quad4(at + al * (x - .24) + Vector3.UP * .02, at + al * (x + .24) + Vector3.UP * .02, at + al * (x + .13) + Vector3.UP * s * .68, at + al * (x - .13) + Vector3.UP * s * .68, n, "white", dk); B.quad4(at + al * (x - .09) + Vector3.UP * s * .7, at + al * (x + .09) + Vector3.UP * s * .7, at + al * (x + .08) + Vector3.UP * s, at + al * (x - .08) + Vector3.UP * s, n, "white", dk)
## the front door, the room behind it, and the window that shows it
func front(du: float, wu: float, o := {}) -> void:
	var u0 := clampf(minf(du - .9, wu - 1.3), .12, w); var u1 := clampf(maxf(du + .9, wu + 1.3), 0, w - .12); if o.has("u0"): u0 = o.u0; u1 = o.u1
	var dp: float = o.get("dp", 3.7); var y := 0.0; var gone_ := empty(); if gone_:
		if q.has("ruin"): h.dark.panel(h.at(du, -.13, 0), .95, 2.1, h.yaw("f"), "door_plain", c("#8a7a70")); h.lit.panel(h.at(du, -.13, 0), .95, 2.1, h.yaw("f"), "door_plain", c("#8a7a70"))
		if q.st == "wild": K.panel(h.at(du, -.15, 1.1), .7, .45, h.yaw("f"), "sign_sealed")
		pane("f", wu, .9, 1.4, 1.15); if q.has("ruin"): return
	var was := rng; if gone_: rng = RandomNumberGenerator.new(); rng.seed = 9
	var up := []; if o.has("up"): up = Storeys.well(o.up, wu > du, dp); u0 = .12 if wu < du else u0; u1 = float(o.up) - .12 if wu > du else u1
	var pp: String = pick(PAPER); var st := h.style(pick(FLOOR), pp, pick(["#ffffff", "#f0e8d8", "#e8e0e8"]), {wain = pick(["panel", "wain_teal"])} if rng.randf() < .4 else {}); if up.size(): st.chole = [up[0], up[1], up[2], dp]; h.op("w", dp, (up[0] + up[1]) / 2, up[1] - up[0], 2.0, .6, false); rise_ = o.get("rise", 2.75); up_ = up
	h.room("in", u0, u1, 0, dp, y, 2.5, st, "carpet"); var ww := 1.5
	h.door("front", "w", 0, du, .95, 0, ["out", "in"], pick(DOORS), pick(["#ffffff", "#e8d0c0", "#d0e0d8", "#c8b8c8", "#e0c090"]) if not gone_ else "#8a7a70", {title = title(), own = true, locked = true, text = "knock"})
	if gone_: _within(du, wu, dp, u0, u1); _behind(du, dp); rng = was; return
	h.mark("wout", wu, -.7, "out"); h.mark("win", wu, .7, "in"); h.op("w", 0, wu, ww, .85, 1.2, false); K.solid(h.at(wu, 0, 1.45), Vector3(ww, 1.2, .1)); for s in [-1, 1]: K.block(h.at(wu + s * (ww / 2 + .04), -.14, 1.45), Vector3(.09, 1.36, .08), "wood", h.trim, .5, false); h.kit_panel("in", wu + s * (ww / 2 - .12), .1, .8, .5, 1.35, pick(["curtain"]), pick(["#e0c0a0", "#a8c0b8", "#c8a0a8", "#c8c0a0"]))
	for yy: float in [.8, 2.1]: K.block(h.at(wu, -.14, yy), Vector3(ww + .26, .09, .12), "wood", h.trim, .5, false)
	K.block(h.at(wu, -.02, 1.5), Vector3(ww, .035, .035), "wood", h.trim, .5, false)
	_within(du, wu, dp, u0, u1); _behind(du, dp); Dress.home(self, du, wu, dp)
## what they keep in it
func _within(du: float, wu: float, dp: float, u0: float, u1: float) -> void:
	if up_.size() and q.k != "duplex": wu += .6 if wu < du else -.6 # clear of the bottom step
	var a := (u0 + u1) / 2; var far := u1 if wu < du else u0; var near := u0 if wu < du else u1; var kind: int = rng.randi() % 4
	h.hang("in", "b", wu, 1.35, .9, .65, pick(["portraits", "postcards", "map", "mirror_cab", "poster_league"])); h.bulb("in", a, 1.9, pick(["#ffd098", "#ffc080", "#ffe0b0"]), 6.5, 1.5)
	var tw := 1.0; if up_.size() and q.k != "duplex": near = up_[1] - .12 if wu < du else up_[0] + .12; tw = 2.35
	if up_.size() and kind == 2: kind = 4
	match kind:
		0, 1: h.P("in", "sofa", wu, dp - .55, "f"); h.tv("in", near + (.5 if near < wu else -.5), tw, "r" if near < wu else "l", pick(SHOW)); h.P("in", "coffee_table", wu, dp - 1.7); h.light("in", near + (.9 if near < wu else -.9), tw + .2, "#88b0e0", 3.6, .9, .9); h.mark("sit", wu + (.95 if du > wu else -.95), dp - 1.5, "in")
		2: h.P("in", "table", wu, 1.75); h.P("in", "chair", wu, dp - 1.15, "f", {inset = .1}); h.P("in", "chair", wu, .85, "b", {inset = .1}); h.P("in", "bookshelf", wu, dp - .28, "f"); h.P("in", "radio", wu + .3, 1.75, "f", {y = .76, col = false, s = .7}); h.mark("sit", wu - .6, dp - 1.2, "in")
		4: h.P("in", "table", wu, 2.45); h.P("in", "chair", wu - .82, 2.45, "r", {inset = .1}); h.P("in", "chair", wu + .82, 2.45, "l", {inset = .1}); h.P("in", "bookshelf", wu, dp - .28, "f"); h.P("in", "radio", wu + .3, 2.45, "f", {y = .76, col = false, s = .7}); h.mark("sit", wu + (.95 if du > wu else -.95), 1.6, "in")
		3: h.P("in", "armchair_green" if rng.randf() < .5 else "armchair", wu + .5, dp - .7, "f"); h.P("in", "rocker", wu - .7, dp - .9, "f", {turn = -20}); h.P("in", "side_table", wu + 1.1, dp - .5, "f") if wu + 1.3 < u1 else null; h.tv("in", wu - .3, .5, "b", pick(SHOW)); h.light("in", wu, 1.3, "#88b0e0", 3.6, .8, .9); h.mark("sit", wu + .4, dp - 1.35, "in")
	h.mark("stand", lerpf(du, wu, .5), .95, "in"); h.mark("hall", du, 1.5, "in"); l.homes[id].far = 25.0; _aim("stand", "f")
func _aim(m: String, side: String) -> void: l.aims[id + "_" + m] = {b = 0.0, l = PI / 2, f = PI, r = -PI / 2}[side]
func stack(u: float, wb: float, y1: float, layer := "brick", wide := .8) -> void: # one that comes up through the house only shows above the ceiling
	if u < .3 or u > w - .3: h.chimney(u, wb, y1, layer, wide); return
	var lo := 5.25 if q.k in ["two", "four", "duplex"] else 2.62; K.block(h.at(u, wb, (lo + y1) / 2), Vector3(wide, y1 - lo, .6), layer, c("#d8c8c0"), .5, false); K.block(h.at(u, wb, y1), Vector3(wide + .14, .14, .74), "concrete", c("#a8a0a0"), .5, false)
## what is behind the front room: somewhere to cook and eat, and somewhere to sleep. Measured from the outside wall on the front door's side.
func _behind(du: float, dp: float) -> void:
	var W := w if q.k != "manor" else 9.2; var left := du < W / 2; var ao := du - .1 if left else W - .1 - du; var kw := maxf(maxf(4.35, ao + .72), W * .54); var dd := d - .1; 
	var U := func(a: float) -> float: return .1 + a if left else W - .1 - a
	var V := func(a: float) -> float: return U.call(kw + a) # kitchen, bedroom
	var mate: String = "l" if left else "r"; var away: String = "r" if left else "l"
	h.room("kit", minf(U.call(0), U.call(kw)), maxf(U.call(0), U.call(kw)), dp, dd, 0, 2.5, h.style(pick(["vinyl_hex", "checker", "lino"]), pick(["paint_mustard", "paint_mint", "plaster", "paper_fruit"]), "#ffffff", {wain = pick(["wain_teal", "panel"])} if rng.randf() < .5 else {}), "lino"); var bw := W - .2 - kw; var bs := h.style(pick(["carpet", "carpet_beige", "carpet_violet", "hardwood"]), pick(["paper_rose", "paper_blue", "paper_swan", "paper_green", "paper_brown"]), "#f0e8f0"); if up_.size() and rise_ * (dp - up_[2]) / (up_[3] - up_[2]) < 2.5: bs.chole = [up_[0], up_[1], dp, up_[2] + 2.56 / rise_ * (up_[3] - up_[2])]
	h.room("bed", minf(V.call(0), V.call(bw)), maxf(V.call(0), V.call(bw)), dp, dd, 0, 2.5, bs, "carpet"); if up_.size(): Storeys.over(self, "bed", up_, dp, rise_)
	h.op("w", dp, du, 1.2, 0, 2.1); h.op("u", U.call(kw), dp + .84, 1.2, 0, 2.1)
	var k := 0; for g: Array in [["counter", .6], ["stove", 1.5], ["sink", 2.42], ["fridge", 3.35], ["counter", 4.35]]: if g[1] < kw - .5: h.P("kit", g[0], U.call(g[1]), dd - .4, "f"); if g[0] == "counter": h.P("kit", "wall_cabinet", U.call(g[1]), dd - .25, "f", {y = 1.7, col = false}); k += 1
	h.P("kit", "table", U.call(.68), dp + 1.12, "f", {s = Vector3(.78, 1, .85)}); h.P("kit", "chair", U.call(.72), dp + .42, "b", {inset = .15}); h.P("kit", "chair", U.call(.72), dp + 1.86, "f", {inset = .15}); h.hang("kit", "l" if left else "r", dp + 1.1, 1.35, .7, .55, pick(["home_corkboard", "home_corkboard", "map", "postcards"]))
	h.mark("eat0", U.call(1.42), dp + .5, "kit"); h.mark("eat1", U.call(1.42), dp + 1.72, "kit"); if ao > 2.75: h.P("kit", "chair", U.call(1.62), dp + 1.14, mate, {inset = .15}); h.mark("eat2", U.call(2.2), dp + 1.3, "kit")
	h.mark("cook", U.call(1.5), dd - 1.08, "kit"); h.mark("sink", U.call(2.42), dd - 1.08, "kit"); h.bulb("kit", U.call(kw * .45), dp + 1.6, pick(["#ffe0b0", "#ffd8a0", "#f0f0d8"]), 6.0, 1.4)
	h.P("bed", "bed", V.call(bw - .85), dd - 1.12, "f"); h.P("bed", "dresser", V.call(bw - .75), dp + .36, "b"); h.mark("bed0", V.call(bw - 1.15), dd - 2.42, "bed"); h.mark("dress", V.call(bw - .8), dp + .98, "bed"); _aim("dress", "f"); if Locals.house(id).size() > 2: h.P("bed", "bunk", V.call(.62), dd - 1.05, "f"); h.mark("bed1", V.call(.85), dd - 2.32, "bed")
	h.hang("bed", "b", V.call(bw - .85), 1.45, .8, .6, pick(["portraits", "postcards", "mirror_cab", "poster_league"])); h.bulb("bed", V.call(bw * .5), dp + 1.4, "#ff9a68", 5.5, .85); for m: String in ["cook", "sink"]: _aim(m, "b")
func title() -> String: return "%s %s" % [q.get("no", ""), Plan.ROADS[q.road].n]
func outs(du: float, porch := 0.0) -> void: # the spots the household uses outdoors
	h.mark("porch", du + (0.0 if porch < 1 else .9), -(porch - .7 if porch > 1 else .9), "out"); l.marks[id + "_porch"][0].y = h.by if porch > 1 else 0.0; h.mark("step", du, -porch - 1.4, "out"); h.mark("lawn", clampf(w * .5 + (1.8 if du < w / 2 else -1.8), .4, w - .4), -maxf(porch + .9, float(q.set) * .72), "out"); h.mark("yard", w * .5, d + 2.4, "out"); h.mark("yard2", w * .5 + 1.7, d + 3.6, "out"); h.mark("side", -1.1, d * .5, "out")
	l.lamp(h.at(du + .5, -.6, 2.2), pick(["#ffb060", "#ffc880", "#ffa050"]), 6.0, 1.5, "out", "porch"); K.prop("ceiling_lamp", h.at(du, -.55 if porch > 1 else -.2, 2.5), 0, {col = false, s = .6}); K.panel(h.at(du + .8, -.14, 1.5), .36, .24, h.yaw("f"), "sign_nine" if q.get("no", "") == "9" else "white", c("#d8d0b8"))
func wall() -> String: return q.get("wall", "siding")
func tint() -> String: return q.get("tint", "#ffffff" if neat() else "#e0d8d0")
func roof() -> String: return q.get("roof", "shingle")
func rt() -> String: return pick(["#a09890", "#8a7f86", "#b0a090", "#988c88"])
func sides(floors: int, y := 1.0) -> void:
	for f in floors: for s: String in ["l", "r"]: for p: float in ([d * .3, d * .72] if d > 7 else [d * .5]): if rng.randf() < .8: pane(s, p, y + f * 2.75, .95, 1.15)
	for f in floors: for u: float in [w * .25, w * .72]: pane("b", u, y + f * 2.75, 1.1, 1.1, rng.randf() < .12)
	K.panel(h.at(w * .5, d + .13, 0), .95, 2.1, h.yaw("b"), "door_screen", c("#c8c0b0")); K.block(h.at(w * .5, d + .7, -h.by / 2), Vector3(1.5, h.by, 1.2), "concrete", c("#b8b0a8"))
# ---- kinds of house
func bung() -> void:
	K = h.ext(w / 2, 3); q.shut = pick(["", "#5a6a58", "#6a4a48", "#4a5a70"]) if neat() else ""; var left := rng.randf() < .5; var du := w * (.3 if left else .7); var wu := w * (.72 if left else .28); var pd: float = pick([1.9, 2.2, 1.7]); front(du, wu); h.skin(0, w, 0, d, 0, 2.65, wall(), tint(), pick(["brick", "stone", "brick_tan"])); sides(1)
	if rng.randf() < .55: h.gable(0, w, 0, d, 2.6, w * .27, "w", roof(), rt(), wall(), tint()); h.porch(0, w, pd, du, {posts = 4, rail = "#" + h.trim.to_html(false), rl = roof(), rt = rt(), rise = .35})
	else: h.gable(0, w, 0, d, 2.6, d * .28, "u", roof(), rt(), wall(), tint()); h.porch(du - 1.5, du + 1.5, pd, du, {posts = 2, rail = "#" + h.trim.to_html(false), rl = roof(), rt = rt(), rise = .3})
	if rng.randf() < .6: stack(w * (.85 if left else .15), d * .5, 5.2)
	outs(du, pd)
func cape() -> void:
	K = h.ext(w / 2, 3); q.shut = pick(["#3a5a4a", "#7a3a34", "#3a4a68", ""]); var left := rng.randf() < .5; var du := w * (.26 if left else .74); var wu := w * (.7 if left else .3); front(du, wu); h.skin(0, w, 0, d, 0, 2.6, wall(), tint(), "stone"); var rise := d * .46; h.gable(0, w, 0, d, 2.55, rise, "u", roof(), rt(), wall(), tint(), .35); sides(1)
	for u: float in [w * .3, w * .7]: # dormers
		var z := 1.0; var y := 2.95; var a := h.sp(u - .75, u + .75, true); K.shell(a[0], a[1], h.Z(z + 1.9), h.Z(z), h.by + y, h.by + y + 1.2, wall(), c(tint()), .5, []); h.gable(u - .75, u + .75, z, z + 2.1, y + 1.15, .6, "w", roof(), rt(), wall(), tint(), .18); h.lit.panel(h.at(u, z - .13, y + .15), .85, .95, h.yaw("f"), "sash_lit", c("#ffffff"), 1); h.dark.panel(h.at(u, z - .13, y + .15), .85, .95, h.yaw("f"), "sash_dark")
	for s in ["l", "r"]: pane(s, d / 2, 3.4, .9, 1.0)
	stack(w + .28, d * .45, 6.4, "brick", .7); h.porch(du - 1.1, du + 1.1, 1.3, du, {posts = 2, rails = false, top = 2.35, rl = roof(), rt = rt(), rise = .3}); outs(du, 1.3)
func two() -> void:
	K = h.ext(w / 2, 3); q.shut = pick(["", "", "#4a5a58", "#6a3a38"]); var left := rng.randf() < .5; var du := w * (.24 if left else .76); var wu := w * (.68 if left else .32); front(du, wu, {up = w}); h.skin(0, w, 0, d, 0, 5.35, wall(), tint(), "brick_tan"); var along := rng.randf() < .5; h.gable(0, w, 0, d, 5.3, (w if along else d) * .29, "w" if along else "u", roof(), rt(), wall(), tint()); sides(2)
	for u: float in [w * .2, w * .5, w * .8]: pane("f", u, 3.65, 1.0, 1.3, rng.randf() < .2 and q.st != "still")
	if along: h.lit.panel(h.at(w / 2, -.13, 6.0), .7, .8, h.yaw("f"), "win_round", c("#ffffff"), 1); h.dark.panel(h.at(w / 2, -.13, 6.0), .7, .8, h.yaw("f"), "win_round")
	var full: bool = rng.randf() < .5; h.porch(0.0 if full else du - 1.4, w if full else du + 1.4, 1.9, du, {posts = 4 if full else 2, rail = "#" + h.trim.to_html(false), rl = roof(), rt = rt(), rise = .45}) if not q.has("ruin") else null; stack(w * .5, d * .8, 7.6); outs(du, 1.9)
	if not empty(): Storeys.house(self, wu > du, w, 3.7, 2.75, 2.45)
func four() -> void:
	K = h.ext(w / 2, 3); var du = w * pick([.3, .7]); var wu = w - du; front(du, wu, {up = w}); h.skin(0, w, 0, d, 0, 5.4, wall(), tint(), "stone"); var a := h.sp(0, w, true); K.hip(a[0], a[1], h.Z(d), 0, h.by + 5.4, 2.1, w * .32, roof(), c(rt()), .55); sides(2); for u: float in [w * .25, w * .75]: pane("f", u, 3.65, 1.25, 1.35, rng.randf() < .2)
	h.porch(0, w, 2.3, du, {posts = 4, pw = .3, rail = "#" + h.trim.to_html(false), rl = roof(), rt = rt(), top = 2.6, rise = .5}); stack(w * .86, d * .5, 8.2, "brick_orange"); outs(du, 2.3); Storeys.house(self, wu > du, w, 3.7, 2.75, 2.45)
func ranch() -> void:
	K = h.ext(w / 2, 3); q.shut = "#5a5060" if q.st == "still" else ""; var du := 5.4; front(du, 2.8); h.skin(0, w, 0, d, 0, 2.65, wall(), tint(), "brick_tan"); h.gable(0, w, 0, d, 2.6, 1.7, "u", roof(), rt(), wall(), tint(), .55); sides(1); K.panel(h.at(w - 2.1, -.13, -h.by + .02), 2.8, 2.1, h.yaw("f"), "garage", c(pick(["#d8d0c0", "#b8c0c8", "#c8b8a8"]))); pane("f", 7.1, 1.1, .9, 1.0, rng.randf() < .2)
	K.block(h.at(du, -.75, -h.by / 2), Vector3(2.2, h.by, 1.5), "concrete", c("#b8b0a8")); outs(du, 0); h.mark("drive", w - 2.1, -3.2, "out"); q.gar = w - 2.1
func duplex() -> void:
	K = h.ext(w / 2, 3); up_ = Storeys.well(w, true, 3.7); h.op("w", 3.7, (up_[0] + up_[1]) / 2, Storeys.STEP, 2.0, .6, false); front(w * .38, w * .17, {u0 = .12, u1 = w * .48}); _other(); pane("f", w * .83, .9, 1.5, 1.2, true); h.skin(0, w, 0, d, 0, 5.35, wall(), tint(), "brick"); h.gable(0, w, 0, d, 5.3, 2.0, "u", roof(), rt(), wall(), tint()); sides(2); for u: float in [.15, .38, .62, .85]: pane("f", w * u, 3.6, .95, 1.25, rng.randf() < .2)
	h.porch(w * .25, w * .75, 1.8, w * .38, {posts = 3, rail = "#" + h.trim.to_html(false), rl = roof(), rt = rt(), rise = .4}); stack(w * .5, d * .6, 7.6); outs(w * .38, 1.8); Storeys.house(self, true, w, 3.7, 2.75, 2.45, "Bin", ["sleep", "live"])
## the other bell: a hall of its own, and the whole of the upstairs
func _other() -> void:
	var st := h.style("lino", "paper_green", "#ffffff", {wain = "panel"}); st.chole = [up_[0], up_[1], up_[2], 3.7]; h.room("Bin", w * .5 + .1, w - .12, 0, 3.7, 0, 2.5, st, "lino"); h.door("Bfront", "w", 0, w * .62, .95, 0, ["out", "Bin"], "door_blue", "#ffffff", {title = title() + ", upstairs", own = true, locked = true, text = "knock"})
	h.bulb("Bin", w * .66, 1.9, "#ffd8a0", 6, 1.3); h.P("Bin", "coat_rack", w * .5 + .5, 3.2); h.P("Bin", "bicycle", w * .7, 3.3, "f", {col = false}); h.mark("B_hall", w * .62, 1.5, "Bin")
func manor() -> void:
	K = h.ext(w / 2, 3); q.shut = pick(["#2f4a40", "#3a3a50"]); var du := 5.0; front(du, 2.3, {dp = 4.4, up = 9.2, rise = 2.95}); var m := 9.2; h.skin(0, m, 0, d, 0, 5.8, wall(), tint(), "stone"); K.hip(h.X(0), h.X(m), h.Z(d), 0, h.by + 5.8, 2.7, 2.6, roof(), c(rt()), .6); h.skin(m, w, 1.6, 7.6, 0, 2.9, wall(), tint(), "stone"); h.gable(m, w, 1.6, 7.6, 2.85, 1.6, "u", roof(), rt(), wall(), tint(), .4)
	K.panel(h.at((m + w) / 2, 1.46, -h.by + .02), 2.7, 2.2, h.yaw("f"), "garage", c("#c8c0b0")); q.gar = (m + w) / 2; for u: float in [1.6, 4.6, 7.6]: pane("f", u, 3.9, 1.1, 1.5, rng.randf() < .15)
	pane("f", 7.5, .9, 1.4, 1.4); var dd := d; for f in 2: for p: float in [2.4, 6.6]: pane("l", p, 1.0 + f * 2.9, 1.0, 1.4)
	for f in 2: for u: float in [2.0, 6.8]: pane("b", u, 1.0 + f * 2.9, 1.2, 1.4)
	h.porch(2.9, 7.1, 2.3, du, {posts = 4, pw = .24, rails = false, top = 2.9, rl = roof(), rt = rt(), stone = true, rise = .5}); stack(-.32, dd * .5, 9.6, "stone", 1.0); outs(du, 2.3); h.mark("drive", (m + w) / 2, -2.0, "out")
	h.op("u", 5.9, 3.3, 1.1, 0, 2.1); h.room("par", 5.9, 9.08, 0, 4.4, 0, 2.5, h.style("parquet", "paper_swan", "#ffffff", {wain = "panel"}), "wood"); h.P("par", "piano", 7.6, 3.95); h.P("par", "stool", 7.6, 3.2, "b", {inset = .12}); h.P("par", "armchair_green", 8.4, 1.0, "l"); h.P("par", "side_table", 8.5, 2.0); h.bulb("par", 7.5, 2.0, "#ffd8a0", 6, 1.3); h.hang("par", "f", 7.5, .9, 1.4, 1.4, "curtain", "#a8c0b8"); h.mark("par", 7.0, 2.0, "par"); Storeys.house(self, false, 9.2, 4.4, 2.95, 2.6)
func apt() -> void:
	K = h.ext(w / 2, 3); var n: int = q.fl; var top := n * 2.8 + .3; var du := w / 2; h.op("w", 0, du, 1.8, 0, 2.2)
	h.skin(0, w, 0, d, 0, top, wall(), "#e8e0d8", "concrete"); var a := h.sp(0, w, true); K.grid(Vector3(a[0], h.by + top, h.Z(d)), Vector3(w, 0, 0), Vector3(0, 0, d), Vector3.UP, "asphalt", c("#706c70"), .4, 3); for e: Array in [[h.at(w / 2, -.1, top + .15), Vector3(w + .3, .5, .2)], [h.at(w / 2, d + .1, top + .15), Vector3(w + .3, .5, .2)], [h.at(-.1, d / 2, top + .15), Vector3(.2, .5, d)], [h.at(w + .1, d / 2, top + .15), Vector3(.2, .5, d)]]: K.block(e[0], e[1], "concrete", c("#b8b0a8"), .5, false)
	var m := roundi(w / 3.4); for f in n: for i in m:
		var u := (i + .5) * w / m; if f == 0 and absf(u - du) < 1.9: continue
		var y := f * 2.8; pane("f", u, y + .95, 1.3, 1.25, rng.randf() < .16); if rng.randf() < .25: K.prop("wall_ac", h.at(u, -.2, y + .72), h.yaw("f"), {col = false})
		if f > 0 and i % 2 == 0: K.block(h.at(u, -.75, y - .06), Vector3(2.5, .12, 1.3), "concrete", c("#a8a098"), .5, false); K.rail(h.at(u - 1.2, -1.36, y), h.at(u + 1.2, -1.36, y), c("#4a4a50"), .95, false); if rng.randf() < .5: K.block(h.at(u + .4, -1.3, y + .6), Vector3(.7, .6, .04), "fabric", c(pick(["#b85a48", "#5a80a0", "#d0b060", "#d8d0c0"])), .8, false)
		if rng.randf() < .85: pane("b", u, y + .95, 1.1, 1.1)
	for f in n: for s: String in ["l", "r"]: pane(s, d * .5, f * 2.8 + .95, 1.0, 1.2)
	K.block(h.at(du, -.8, 2.55), Vector3(3.2, .14, 1.7), "enamel", c("#7a6a58"), .5, false); K.panel(h.at(du, -1.67, 2.62), 1.6, .3, h.yaw("f"), "white", c("#d8d0b8")); for s in [-1, 1]: K.block(h.at(du + s * 1.4, -1.5, 1.25), Vector3(.1, 2.5, .1), "metal", c("#5a5a5c")); K.prop("planter", h.at(du + s * 3.0, -.7, -h.by), 0)
	K.block(h.at(du, -.8, -.06), Vector3(3.2, .12, 1.7), "concrete", c("#b0a8a0")); l.lamp(h.at(du, -1.0, 2.2), "#ffe0a0", 7, 1.8, "out", "porch"); h.mark("porch", du - 1.0, -1.1, "out"); h.mark("step", du + 1.6, -2.4, "out"); h.mark("lawn", du + 6, -1.9, "out"); h.mark("side", du - 6.5, -1.9, "out"); h.mark("yard", w * .3, d + 2.4, "out"); h.mark("yard2", w * .7, d + 2.4, "out")
	K.prop("dish", h.at(w * .8, d * .6, top), 160, {s = .5, col = false}); for u: float in [w * .3, w * .62]: K.block(h.at(u, d * .5, top + .5), Vector3(1.2, 1, 1.2), "metal", c("#8a8a88"), .5, false)
	Storeys.block(self); h.hang("in", "l", 2.6, 1.0, 1.6, 1.1, "filing", "#c8c0a0"); h.P("in", "bicycle", du - 1.55, 3.9, "l", {col = false}); h.mark("hall", du - .3, 3.6, "in"); h.mark("sit", du - .6, 4.2, "in"); h.mark("stand", du + .3, 1.8, "in"); l.homes[id].far = 25.0
func _box(top: float, floors: int) -> void: # flat-roofed street building
	h.skin(0, w, 0, d, 0, top, wall(), "#e0d8d0" if not empty() else "#a8a0a0", "concrete"); K.grid(Vector3(h.X(0), h.by + top, h.Z(d)), Vector3(w, 0, 0), Vector3(0, 0, d), Vector3.UP, "asphalt", c("#706c70"), .4, 3); K.block(h.at(w / 2, -.1, top + .1), Vector3(w + .3, .55, .22), "concrete", c("#c0b8a8"), .5, false); K.block(h.at(-.1, d / 2, top + .1), Vector3(.2, .45, d), "concrete", c("#a8a098"), .5, false); K.block(h.at(w + .1, d / 2, top + .1), Vector3(.2, .45, d), "concrete", c("#a8a098"), .5, false)
	for f in range(1, floors): for i in roundi(w / 2.8): pane("f", (i + .5) * w / roundi(w / 2.8), f * 3.1 + 1.6, 1.1, 1.4, rng.randf() < .15); pane("b", (i + .5) * w / roundi(w / 2.8), f * 3.1 + 1.0, 1.0, 1.2)
func shop() -> void: # a shopfront: the window is glass on goods, the door is real, the room behind the counter is theirs
	K = h.ext(w / 2, 3); var n: int = q.get("fl", 1); var top := 4.2 + (n - 1) * 3.1; var du := w * .5; var shut := empty(); q.no = q.get("no", "")
	if shut: K.panel(h.at(du, -.13, 0), 1.0, 2.1, h.yaw("f"), "door", c("#6a6468")); K.panel(h.at(du, -.15, 1.2), .7, .45, h.yaw("f"), "sign_sealed")
	else:
		h.room("in", du - 2.6, du + 2.6, 0, 4.4, 0, 3.0, h.style(pick(["checker", "lino", "carpet_lanes", "vinyl_hex"]), pick(["paint_mint", "plaster", "panel", "paper_circles"]), "#ffffff", {wain = "wain_red"}), "lino"); h.door("front", "w", 0, du, 1.0, 0, ["out", "in"], "door", "#c8d0c0", {title = title(), own = true, locked = true, text = "staff"}); h.P("in", "desk_counter", du + 1.2, 2.6, "f"); _stock(du); h.bulb("in", du, 2.0, GLOW.get(q.sign, "#fff0c8"), 7, .8 if q.sign == "sign_arcade" else 1.15, "tube_light"); h.mark("stand", du + 1.2, 3.4, "in"); h.mark("sit", du - .8, 2.7, "in"); h.mark("hall", du, 1.4, "in"); l.homes[id].far = 25.0
		h.op("w", 0, du + 1.75, 1.6, .7, 1.8, false); K.solid(h.at(du + 1.75, 0, 1.6), Vector3(1.6, 1.8, .1)); for yy: float in [.66, 2.54]: K.block(h.at(du + 1.75, -.14, yy), Vector3(1.8, .1, .12), "enamel", c("#d8d0c0"), .5, false)
	for u: float in ([w * .17, w * .83] if not shut else [w * .2, w * .8]): if shut or absf(u - du) > 3.5: _glass(u, .7, w * .26, 1.8, shut)
	if not shut: _glass(du - 1.8, .7, 1.6, 1.8, false)
	_box(top, n); K.panel(h.at(du, -.32, 2.55), 1.9, 1.5, h.yaw("f"), q.sign, c("#ffffff" if not shut else "#9a9490"), 1 if not shut else 0); K.block(h.at(du, -.2, 3.3), Vector3(w * .92, 1.1, .16), "wood", c({"brick": "#4a6a60", "brick_orange": "#6a4a38", "brick_white": "#8a3a34"}.get(wall(), "#4a4a5a")), .5, false); K.block(h.at(du, -.22, 3.3), Vector3(2.04, 1.62, .18), "enamel", c("#3a3238"), .5, false)
	if not shut: l.lamp(h.at(du, -1.2, 2.4), pick(["#ffd890", "#ff9a70", "#a8e8d8"]), 8, 1.9, "out", "shops"); l.lamp(h.at(w * .2, -1.0, 1.5), "#ffe0a8", 5, 1.0, "out", "shops")
	for s: String in ["b"]: K.panel(h.at(w * .7, d + .13, 0), 1.0, 2.1, h.yaw("b"), "door_service"); K.prop("ac_unit", h.at(w * .3, d + .7, -h.by), 180); K.prop("trash_can", h.at(w * .52, d + .6, -h.by), 0)
	h.mark("porch", du, -.9, "out"); h.mark("step", du - 1.6, -1.1, "out"); h.mark("lawn", du + 2.2, -1.1, "out"); h.mark("side", w * .16, -1.0, "out"); h.mark("yard", w * .5, d + 1.6, "out")
const GLOW := {sign_arcade = "#c088ff", sign_pizza = "#ffd090", sign_video = "#d8e0ff", sign_thrift = "#ffe0b0"}
## what stands against the back wall and down the left, by trade: prop, across from the middle, in from the street, facing
const GOODS := {sign_arcade = [["arcade_cab", -2.2, 1.0, "r"], ["arcade_cab2", -2.2, 1.9, "r"], ["arcade_cab", -2.2, 2.8, "r"], ["arcade_cab2", -1.2, 3.95, "f"], ["arcade_cab", -.3, 3.95, "f"], ["vending", 2.05, 3.9, "f"]], sign_pizza = [["pizza_oven", -1.7, 3.9, "f"], ["fridge", 2.2, 4.0, "f"], ["table", -1.9, 1.3, "r"], ["stool", -1.2, 1.3, "l"]],
	sign_video = [["bookshelf", -2.4, 1.1, "r"], ["bookshelf", -2.4, 2.4, "r"], ["bookshelf", -1.6, 4.15, "f"], ["bookshelf", -.3, 4.15, "f"], ["tv_set", 2.1, 3.95, "f"]], sign_thrift = [["wardrobe", -2.2, 3.0, "r"], ["mannequin", -2.0, 1.2, "r"], ["coat_rack", -.9, 3.8, "f"], ["shoe_shelf", .3, 4.1, "f"], ["mirror_tall", 2.2, 4.0, "f"]],
	sign_wire = [["mech_board", -1.0, 4.2, "f"], ["filing", .5, 4.05, "f"], ["filing", 1.0, 4.05, "f"], ["phone_desk", -2.0, 1.6, "r"], ["radio", 2.1, 4.0, "f"]], sign_press = [["paper_roll", -2.0, 3.6, "r"], ["desk", -1.9, 1.6, "r"], ["copier", -.6, 3.95, "f"], ["filing", .7, 4.05, "f"], ["filing", 1.2, 4.05, "f"], ["filing", 2.2, 4.05, "f"]]}
func _stock(du: float) -> void:
	for g: Array in GOODS.get(q.sign, [["tin_shelf", -1.9, 4.05, "f"], ["bookshelf", -.6, 4.1, "f"], ["filing", 2.0, 4.0, "f"]]): if Lib.has_mesh("props/" + g[0]): h.P("in", g[0], du + g[1], g[2], g[3])
func _glass(u: float, y: float, ww: float, hh: float, shut: bool) -> void:
	var dress: bool = shut or q.sign == "sign_thrift"; h.dark.panel(h.at(u, -.13, y), ww, hh, h.yaw("f"), "win_goods_dark" if dress else "win_dark", c("#ffffff" if not shut else "#a8a0a0"), 0); h.lit.panel(h.at(u, -.13, y), ww, hh, h.yaw("f"), "win_goods_dark" if dress else "win_lit", c("#ffffff"), 0 if shut else 1); if not dress: K.panel(h.at(u, -.15, y + .5), .62, .85, h.yaw("f"), pick(["poster_league", "poster_phone", "sign_circles"]))
	for yy: float in [y - .05, y + hh + .05]: K.block(h.at(u, -.15, yy), Vector3(ww + .2, .1, .14), "enamel", c("#d8d0c0"), .5, false)
func hall() -> void:
	K = h.ext(w / 2, 4); var du := w / 2; h.room("in", 1.2, w - 1.2, 0, 7.5, 0, 3.4, h.style("hardwood", "plaster", "#e8dcc0", {wain = "panel"})); h.op("w", 0, du, 2.0, 0, 2.3); for i in 3: for j in 2: h.P("in", "table", 3.0 + i * 3.4, 2.4 + j * 2.6, "f"); for s in [-1, 1]: h.P("in", "folding_chair", 3.0 + i * 3.4, 2.4 + j * 2.6 + s * .75, "f" if s > 0 else "b", {inset = .1}); l.seats.append([h.at(3.0 + i * 3.4, 2.4 + j * 2.6 + s * .75), deg_to_rad(h.yaw("f" if s > 0 else "b")), id + "_in", .44])
	h.P("in", "bookshelf", 2.0, 7.2, "f"); h.P("in", "piano", w - 3.0, 7.0, "f") if Lib.has_mesh("props/piano") else null; h.hang("in", "b", du, 1.8, 2.4, 1.3, "sign_circles"); h.hang("in", "l", 3.6, 1.4, 1.4, 1.0, "cork"); for u: float in [3.6, w - 3.6]: h.bulb("in", u, 3.6, "#ffe0a8", 8, 1.7, "tube_light")
	h.mark("hall", du, 1.0, "in"); h.mark("stand", du, 6.4, "in"); h.mark("sit", 3.0, 4.0, "in"); for i in 6: h.mark("t%d" % i, 3.0 + (i % 3) * 3.4 + .9, 2.4 + (i / 3) * 2.6 + .6, "in")
	l.homes[id].far = 25.0; h.skin(0, w, 0, d, 0, 4.2, wall(), "#e8e0d8", "stone"); h.gable(0, w, 0, d, 4.15, 2.6, "w", "shingle", "#90848a", wall(), "#e8e0d8", .4); K.panel(h.at(du, -.16, 2.75), 2.2, 1.45, h.yaw("f"), q.sign, c("#ffffff"), 1); for u: float in [2.2, w - 2.2]: pane("f", u, 1.1, 1.3, 1.9)
	for s: String in ["l", "r"]: for i in 4: pane(s, 2 + i * 3.6, 1.2, 1.1, 2.0)
	K.block(h.at(du, -.8, -h.by / 2), Vector3(4, h.by, 1.6), "stone", c("#b8b0a8")); l.lamp(h.at(du, -1.2, 2.5), "#ffc878", 8, 2.0, "out", "porch"); outs(du, 0)
func garage() -> void:
	K = h.ext(w / 2, 3); h.room("in", .4, 8.4, 0, 6.4, 0, 3.4, h.style("concrete", "concrete", "#a8a0a0", {ceil = "wood_dark"}), "concrete"); h.op("w", 0, 2.4, 3.0, 0, 2.7); h.op("w", 0, 6.4, 3.0, 0, 2.7); h.P("in", "car_red", 6.4, 3.3, "f"); h.P("in", "workbench", 2.4, 5.9, "f"); h.P("in", "pegboard", 2.4, 6.2, "f", {y = 1.15, col = false}); h.P("in", "tyre_stack", 4.4, 5.6, "f"); h.P("in", "barrel", .9, 4.6, "f"); for u: float in [2.4, 6.4]: h.bulb("in", u, 2.6, "#e8f0ff", 7, 1.7, "tube_light")
	h.mark("hall", 2.4, 1.2, "in"); h.mark("stand", 4.8, 1.6, "in"); h.mark("sit", 2.4, 5.0, "in"); l.homes[id].far = 26.0; pane("f", 10.6, .9, 2.4, 1.4, true); h.skin(0, w, 0, d, 0, 4.0, wall(), "#e8e4e0", "concrete"); _roof(4.0); K.panel(h.at(4.4, -.16, 2.75), 1.9, 1.2, h.yaw("f"), q.sign, c("#ffffff"), 1); l.lamp(h.at(4.4, -1.4, 2.8), "#d8f0ff", 9, 2.0, "out", "shops")
	for u: float in [2.6, 6.8]: K.prop("gas_pump", h.at(u, -7.6, -h.by), h.yaw("l")); K.block(h.at(4.7, -7.6, 3.6), Vector3(9, .25, 4.6), "enamel", c("#d8d0c0"), .5, false)
	for u: float in [.8, 8.6]: K.block(h.at(u, -7.6, 1.8 - h.by), Vector3(.2, 3.6, .2), "metal", c("#b84430")); l.lamp(h.at(u, -7.0, 3.2), "#f0f8ff", 8, 1.7, "out", "shops")
	K.prop("tyre_stack", h.at(w + .6, 1.5, -h.by), 0); h.mark("porch", 2.4, -1.6, "out"); h.mark("lawn", 4.7, -5.6, "out"); h.mark("step", 9.6, -1.4, "out"); h.mark("side", 9.6, -6, "out"); h.mark("yard", w * .5, -3.2, "out")
func _roof(top: float) -> void: var o := Vector3(h.X(0), h.by + top, h.Z(d)); K.deck([[o, o + Vector3(w, 0, 0), o + Vector3(w, 0, d), o + Vector3(0, 0, d)]]); K.grid(Vector3(h.X(0), h.by + top, h.Z(d)), Vector3(w, 0, 0), Vector3(0, 0, d), Vector3.UP, "asphalt", c("#706c70"), .4, 3); K.block(h.at(w / 2, -.1, top + .05), Vector3(w + .3, .4, .2), "concrete", c("#c0b8a8"), .5, false)
func studio() -> void: # Channel 9: a lobby with one set always on, and a mast you can see from anywhere
	K = h.ext(w / 2, 4); var du := 6.0; h.room("in", 2.0, 11.0, 0, 5.4, 0, 3.4, h.style("parquet", "paper_circles", "#c8d0e8", {wain = "panel"})); h.op("w", 0, du, 2.0, 0, 2.4); h.op("w", 0, 9.2, 2.4, .6, 2.0, false); K.solid(h.at(9.2, 0, 1.6), Vector3(2.4, 2, .1)); h.P("in", "desk_counter", 8.4, 3.6, "f"); h.P("in", "sofa", 3.4, 4.7, "f"); h.tv("in", 2.5, 1.6, "r", "tv_news", "organ_tv"); h.tv("in", 10.5, 2.2, "l", "static"); h.hang("in", "b", 7.0, 1.4, 1.6, 1.1, "sign_ch9"); h.hang("in", "l", 3.4, 1.4, .9, .65, "portraits"); h.bulb("in", 4.4, 2.4, "#c8d8ff", 7.5, 1.7, "tube_light"); h.bulb("in", 8.8, 2.4, "#c8d8ff", 7.5, 1.7, "tube_light"); h.mark("hall", du, 1.6, "in"); h.mark("sit", 3.6, 3.9, "in"); h.mark("stand", 8.4, 4.4, "in")
	l.homes[id].far = 26.0; h.skin(0, w, 0, d, 0, 6.2, wall(), "#d8d4e0", "concrete"); _roof(6.2); K.panel(h.at(du, -.2, 3.0), 3.0, 2.6, h.yaw("f"), q.sign, c("#ffffff"), 1); K.block(h.at(du, -1.0, 2.75), Vector3(4, .16, 2.0), "enamel", c("#4a5078"), .5, false); for i in 5: pane("f", 13.0 + i * 2.3, 3.8, 1.5, 1.5, i % 3 == 1)
	K.panel(h.at(17.5, -.16, .6), 6.0, 2.2, h.yaw("f"), "mural", c("#c0c0e0")); for p: Array in [[4.5, 6, 200], [12, 8, 150], [19, 5, 170]]: K.prop("dish", h.at(p[0], p[1], 6.2), p[2], {col = false}); l.lamp(h.at(du, -1.6, 2.6), "#90a8ff", 11, 2.2, "out", "shops"); l.lamp(h.at(17.5, -1.6, 3.2), "#8090ff", 9, 1.4, "out", "shops"); l.lamp(h.at(9, 14, 3), "#a070ff", 10, 1.3, "out")
	K.prop("mast", h.at(w + 6, 7, -h.by), 0, {col = false}); K.solid(h.at(w + 6, 7, 2), Vector3(2.2, 4, 2.2)); K.prop("transformer", h.at(-2.6, 8, -h.by), 90); K.panel(h.at(4, d + .13, 0), 1.0, 2.1, h.yaw("b"), "door_service"); h.mark("porch", du + 1.6, -1.2, "out"); h.mark("step", du - 1.8, -1.6, "out"); h.mark("lawn", 14, -2.6, "out"); h.mark("side", 18, -2.4, "out"); h.mark("yard", 4, d + 1.8, "out"); K.block(h.at(du, -.8, -h.by / 2), Vector3(4, h.by, 1.6), "stone", c("#a8a8b8"))
func office() -> void:
	K = h.ext(w / 2, 3); var n: int = q.fl; var top := n * 3.1 + .4
	if not empty(): # a banking hall behind the glass: one counter, one plant, one queue
		var du := w / 2; h.room("in", du - 3.4, du + 3.4, 0, 5.0, 0, 2.95, h.style("checker", "panel", "#d8d0c0", {wain = "panel"}), "lino"); h.op("w", 0, du, 1.7, 0, 2.3); h.op("w", 0, du + 2.4, 1.5, .8, 1.5, false); K.solid(h.at(du + 2.4, 0, 1.5), Vector3(1.5, 1.5, .1)); h.P("in", "desk_counter", du - .6, 3.7, "f"); h.P("in", "armchair", du - 2.8, 1.6, "r"); h.hang("in", "b", du, 1.5, 1.4, .9, "map"); h.hang("in", "l", 3.0, 1.4, .8, .8, "clock_plain") if Lib.world_layers.has("clock_plain") else null
		h.bulb("in", du, 2.2, "#fff0d0", 8, 1.7, "tube_light"); h.mark("in", du, 1.2, "in"); h.mark("hall", du - .8, 4.4, "in"); h.mark("stand", du + .4, 2.8, "in"); h.mark("sit", du - 2.4, 2.2, "in"); l.homes[id].far = 26.0
	h.skin(0, w, 0, d, 0, top, wall(), "#d8d8d8" if not empty() else "#a0989c", "concrete"); _roof(top); for f in n: for i in 5: if f > 0 or i != 2: pane("f", (i + .5) * w / 5, f * 3.1 + 1.0, 1.4, 1.6, rng.randf() < .12); pane("b", (i + .5) * w / 5, f * 3.1 + 1.0, 1.2, 1.4)
	if empty(): K.panel(h.at(w / 2, -.13, 0), 1.7, 2.3, h.yaw("f"), "door_grand", c("#a8a0a0"))
	if q.has("sign"): K.panel(h.at(w / 2, -.17, 2.6), 4.6, .75, h.yaw("f"), q.sign, c("#ffffff"), 0)
	K.block(h.at(w / 2, -.7, -h.by / 2), Vector3(3.4, h.by, 1.4), "stone", c("#a8a8a8")); l.lamp(h.at(w / 2, -1.2, 2.5), "#a8c8ff", 7, 1.4, "out", "shops"); outs(w / 2, 0)
func mill() -> void: # shut since 1989, and the lights come on anyway
	K = h.ext(w / 2, 4); h.room("in", 3, w - 3, 0, 9, 0, 5.4, h.style("concrete", "brick", "#908078", {ceil = "wood_dark"}), "concrete"); h.op("w", 0, 6.4, 3.6, 0, 3.4); h.P("in", "crate", 5, 6.6); h.P("in", "crate", 5.9, 7.2, "f", {turn = 20}); h.P("in", "furnace", w - 5, 7.8, "f", {s = 1.5}); h.P("in", "barrel", 8.6, 7.8); h.P("in", "barrel", 9.3, 8.1); h.P("in", "conveyor", 13.0, 5.0, "l", {col = false, s = Vector3(.8, .7, .7)}); h.P("in", "workbench", 14.6, 8.4, "f"); h.light("in", 6, 4, "#ff9050", 8, 1.0, 2.4); h.light("in", 14, 6, "#6080c0", 9, .9, 3); h.mark("hall", 6.4, 2.0, "in"); h.mark("stand", 9, 5.4, "in"); h.mark("sit", 14.6, 7.4, "in"); h.mark("cache", 14.0, 7.7, "in")
	l.homes[id].far = 30.0; h.skin(0, w, 0, d, 0, 6.6, wall(), "#b8a8a0", "stone"); for i in 3: h.gable(i * w / 3, (i + 1) * w / 3, 0, d, 6.5, 2.2, "w", "rust", "#a89890", wall(), "#b8a8a0", .12)
	for i in 6: if i != 1: pane("f", (i + .5) * w / 6, 3.6, 2.0, 2.0)
	for s: String in ["l", "r"]: for i in 3: pane(s, 2.4 + i * 4.4, 3.4, 2.0, 2.0)
	K.prop("smokestack", h.at(w + 2.6, 6, -h.by), 0, {inset = .8}); K.prop("conveyor", h.at(-2.4, 6, -h.by), 0, {col = false}); for p: Array in [["barrel", -1.2, 1.0], ["barrel", -1.7, 1.7], ["spool", 10.5, -2.4], ["crate", 13.2, -1.6], ["dumpster", 17, -1.8]]: K.prop(p[0], h.at(p[1], p[2], -h.by), rng.randf() * 90)
	l.lamp(h.at(6.4, -1.2, 3.4), "#ff8040", 9, 1.3, "out"); outs(6.4, 0)
func shed() -> void:
	K = h.ext(w / 2, 3); h.room("in", .3, w - .3, 0, d - .4, 0, 3.0, h.style("dirt", "metal", "#988c80", {ceil = "wood_dark"}), "concrete"); h.op("w", 0, w * .4, 2.6, 0, 2.6); h.P("in", "tyre_stack", w - 1.4, d - 1.6); h.P("in", "workbench", w * .4, d - 1.0, "f"); h.P("in", "barrel", .9, 2.2); h.bulb("in", w * .5, d * .45, "#ffb868", 7, 1.2); h.mark("hall", w * .4, 1.2, "in"); h.mark("stand", w * .55, d * .45, "in"); h.mark("sit", w * .4, d - 2.0, "in"); h.mark("cache", w * .4 + .6, d - 1.1, "in"); l.homes[id].far = 24.0
	h.skin(0, w, 0, d, 0, 3.1, wall(), "#b8a898" if wall() == "metal" else "#c8b0a0", "concrete"); h.gable(0, w, 0, d, 3.05, 1.3, "w", "rust", "#b0a098", wall(), "#b8a898", .3); l.lamp(h.at(w * .4, -1, 2.6), "#ffb060", 6, 1.2, "out", "porch"); outs(w * .4, 0)
