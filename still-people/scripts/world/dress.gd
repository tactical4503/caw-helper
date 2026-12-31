class_name Dress
## What people leave about: the things that say who lives here, what the room is for, and that it is the last week of October.
## Nothing here is in anybody's way. It is all sewn into the room it stands in, so it costs no draw calls.
static func c(h: String) -> Color: return Color(h)
const O := {col = false}
# ---- somebody's front room. What is on the shelf depends on who is on the lease.
const BY_JOB := {clinic = "medicine", retired = "sewing", kid = "toys", mail = "radio", press = "records", press2 = "records", video = "records", garage = "trophies", watcher = "radio", tv = "radio", wire = "radio", substation = "radio", painter = "plans", council = "plans", bank = "trophies", leisure = "trophies", scrap = "radio", woods = "fishing", loader = "fishing", guard = "fishing", janitor = "fishing", arcade = "records", teen = "records", still = "faith", thrift = "records", cook = "sewing", home = "sewing", dogwalk = "trophies", runner = "trophies", pizza = "trophies"}
const SHELF := {medicine = "shelf_medicine", sewing = "shelf_sewing", toys = "shelf_toys", radio = "shelf_radio", records = "shelf_records", trophies = "shelf_trophies", plans = "home_plans", fishing = "wall_fishing", faith = "shelf_faith"}
static func who(id: String) -> Array: return Locals.P.filter(func(q: Array) -> bool: return q[4] == id)
static func shelf(h: Home, r: String, side: String, p: float, y: float, w: float, hh: float, layer: String) -> void: # a real one: a box off the wall with something in it
	var q: Array = h.rooms[r]; var flat: bool = layer in ["home_plans", "wall_fishing"]; var dp := .05 if flat else .2; var u := p; var v := p
	match side:
		"l": u = q[0] + .12 + dp / 2
		"r": u = q[1] - .12 - dp / 2
		"f": v = q[2] + .12 + dp / 2
		"b": v = q[3] - .12 - dp / 2
	var along := side in ["l", "r"]; h.block(u, v, y, dp if along else w + .06, w + .06 if along else dp, hh + .06, "wood_dark", "#c8a890", false, r); var o: float = dp / 2 + .012; var at := h.at(u + (o if side == "l" else -o if side == "r" else 0.0), v + (o if side == "f" else -o if side == "b" else 0.0), float(q[4]) + y); h.l.kit(h.id + "_" + r).panel(at, w, hh, Home.FACE[h.dir({f = "b", b = "f", l = "r", r = "l"}[side])], layer)
static func home(H: Houses, du: float, wu: float, dp: float) -> void:
	var L := who(H.id); if L.is_empty() or H.empty(): return
	var h := H.h; var far := "r" if wu < du else "l"; var near := "l" if wu < du else "r"; var kid := L.any(func(q: Array) -> bool: return q[3] < 14); var old := L.any(func(q: Array) -> bool: return q[3] > 61); var S: String = BY_JOB.get(L[0][5], "records"); if old and absi(H.id.hash()) % 2 == 0: S = ["medicine", "faith", "sewing"][absi(H.id.hash()) % 3]
	shelf(h, "in", far, dp * .62, 1.5, .95, .95, SHELF[S]); h.hang("in", far, dp * .22, 1.55, .42, .5, "home_calendar")
	if H.up_.is_empty(): h.hang("in", near, dp * .72, 1.5, .62, .46, "portraits"); if kid: h.hang("in", near, dp * .9, 1.12, .34, .3, "board_kid")
	if kid: h.P("in", "ball", lerpf(du, wu, .45), dp - .5, "f", O); shelf(h, "in", "b", lerpf(du, wu, .15), 1.3, .7, .7, "shelf_toys") if H.up_.is_empty() and absf(du - wu) > 2.4 else null
	if S == "records" or L.size() > 2: h.P("in", "book_stack", wu + .32, dp - 1.7, "f", {y = .42, col = false})
	h.P("in", "papers", wu - .7, dp * .42, "f", {turn = 30, col = false}) if H.q.get("st", "") in ["tired", "lived"] else null
	h.P("in", "candle_group", wu - .28, dp - 1.72, "f", {y = .42, col = false}) if S == "faith" else null
static func kitchen(H: Houses, side: String, w: float) -> void: H.h.hang("kit", side, w, 1.4, .8, .62, "home_corkboard") # bills, and whose turn it is
# ---- outside, in October
static func october(S: Streets, id: String, pl: Vector3, at: Callable, hy: float, st: String, hw: float, set_: float) -> void:
	var k := absi((id + "oct").hash()); var L := who(id); var kid := L.any(func(q: Array) -> bool: return q[3] < 16); if L.is_empty() or st == "wild" or not kid and k % 5 == 0: return
	var p := func(m: String, x: float, z: float, yaw := 0.0, o := {}) -> void: var v: Vector3 = at.call(x, z); if Plan.surface(Vector2(v.x, v.z)) in ["lawn", "grass", "sidewalk", "gravel"] and not S.walled(Vector2(v.x, v.z), .12): S.l.out(v.x, v.z).prop(m, v, hy + yaw, O.merged(o))
	p.call("jack", pl.x + .95, pl.z + .25, 8 - k % 16); if kid or k % 3 == 0: p.call("jack", pl.x - .95, pl.z + .3, -12, {s = .75}); p.call("pumpkin", pl.x - 1.3, pl.z + .1, 40, {s = .8})
	match k % 4:
		0: p.call("corn_shock", pl.x + 1.45, pl.z + .1); p.call("corn_shock", pl.x - 1.45, pl.z - .1, 50)
		1: p.call("hay_bale", hw * .45, set_ * .45, 24); p.call("pumpkin", hw * .45, set_ * .45 + .5, 0); p.call("scarecrow", hw * .45 - .8, set_ * .45 - .2, 6)
		2: if kid: p.call("sheet_ghost", -hw * .5, set_ * .5, 10, {y = 0.0}); p.call("sheet_ghost", -hw * .5 - .7, set_ * .5 + .4, -20, {s = .8})
static func poster(l: Level, v: Vector3, d: Vector2, side: float, n: int) -> void: # the same cat, on the same poles, all the way down
	if n % 3 != 1: return
	var f := Vector3(d.y, 0, -d.x) * side; l.out(v.x, v.z).panel(v + f * .15 + Vector3.UP * 1.55, .36, .42, rad_to_deg(atan2(-f.x, -f.z)), "street_cat")
static func boards(S: Streets) -> void: # what the town would like you to buy
	for q: Array in [["alder", [22, 16], "ad_coffee"], ["birch", [-20, -80], "ad_tv"], ["mill", [-86, 10], "ad_harvest"], ["orchard", [-20, 74], "ad_harvest"], ["jubilee", [52, 34], "ad_bowling"], ["channel", [96, -60], "ad_tv"], ["quarry", [-104, 20], "ad_coffee"]]:
		if not Plan.ROADS.has(q[0]): continue
		var x := Vector2(q[1][0], q[1][1]); var N := Plan.near(q[0], x); var o: Vector2 = N[0]; var d: Vector2 = N[1]; var nn := Vector2(-d.y, d.x); if nn.dot(x - o) < 0: nn = -nn
		for off: float in [6.6, 7.4, 8.4]:
			var v2 := o + nn * off; var v := Vector3(v2.x, 0, v2.y); var yaw := rad_to_deg(atan2(nn.x, nn.y)); if S.put("notice_stand", v, yaw, .7, O): S.l.out(v.x, v.z).panel(v + Vector3(-nn.x, 0, -nn.y) * .04 + Vector3.UP * 1.3, 1.36, .94, yaw, q[2]); break
	S.l.out(66, 12).panel(Vector3(67.05, 1.45, 12.93), .7, .8, 0, "street_timetable"); S.l.out(66, 12).panel(Vector3(65.0, 1.5, 12.93), .9, .9, 0, "ad_bowling")
# ---- cell forty-one: somebody has been here a long time and left in a hurry
static func cell(h: Home) -> void:
	h.hang("c41", "r", 16.75, 1.62, .95, .8, "cell_notes"); h.hang("c41", "l", 15.0, 1.25, 1.3, 1.3, "cell_scratch"); h.hang("c41", "f", 17.55, 1.5, .34, .5, "timecard"); h.hang("c41", "b", 18.0, 1.75, .5, .4, "postcards"); h.P("c41", "caged_lamp", 18.5, 14.16, "b", {y = 2.42, col = false})
	h.P("c41", "meal_tray", 17.45, 14.5, "f", {turn = 14, col = false}); h.P("c41", "book_stack", 18.55, 15.35, "r", {turn = 20, col = false}); h.P("c41", "papers", 18.0, 15.75, "f", O); h.P("c41", "stool", 17.6, 15.5, "f", {pitch = 90, y = .2, col = false}); h.light("c41", 18.5, 14.5, "#ff9a70", 2.4, .3, 2.2); h.light("c41", 18.5, 14.8, "#ff5030", 4.0, 1.3, 2.3, "pen_red"); h.light("c41", 17.5, 16.6, "#8fb0c8", 2.6, .5, .4)
	for q: Array in [["c38", 9.7, 15.6], ["c40", 15.0, 17.2]]: h.P(q[0], "book_stack", q[1], q[2], "l", O); h.P(q[0], "meal_tray", q[1] - .5, q[2] - .6, "l", O)
	h.hang("c40", "b", 15.0, 1.5, .8, .7, "cell_notes"); h.hang("c38", "l", 16.0, 1.3, 1.2, 1.2, "cell_scratch"); h.P("block", "caged_lamp", .16, 12, "r", {y = 3.4, col = false}); h.P("block", "papers", 18.6, 12.4, "f", O); h.P("guard", "papers", -3.1, 9.9, "b", {y = 1.09, col = false}); h.P("guard", "banker_lamp", -1.8, 10.0, "b", {y = 1.08, col = false})
# ---- Studio B, laid out the way a studio is: cameras on their marks, the lamps on the edge of the set, everybody else in the dark
static func studio(h: Home) -> void:
	var l := h.l
	for q: Array in [[8.8, 4.4, 18], [15.8, 4.4, -18]]: h.P("set", "studio_camera", q[0], q[1], "b", {turn = q[2]})
	h.P("set", "dolly_track", 12.2, 4.5, "b", O); h.P("set", "studio_camera", 12.2, 4.3, "b", {y = .08}); h.P("set", "boom_mic", 13.7, 5.9, "b"); h.P("set", "monitor_trolley", 10.4, 5.2, "b")
	for q: Array in [[8.3, 6.1, 26], [16.1, 6.1, -26], [10.0, 11.2, 0]]: h.P("set", "stage_lamp", q[0], q[1], "b" if q[1] < 8 else "f", {turn = q[2]})
	for q: Array in [[9.4, 3.6, 30], [13.4, 4.9, 200], [16.6, 5.2, 120], [7.6, 6.6, 80]]: h.P("set", "cable_coil", q[0], q[1], "f", {turn = q[2], col = false})
	h.P("set", "makeup_table", 4.78, 11.3, "r"); h.P("set", "makeup_table", 4.78, 12.8, "r"); h.P("set", "folding_chair", 5.5, 11.3, "l", O); h.light("set", 5.5, 11.6, "#ffd8a0", 3.0, .8, 1.5); h.P("set", "coat_rack", 9.0, 13.4); h.P("set", "papers", 12.0, 7.2, "f", {y = .43, col = false, s = .6}); h.P("set", "papers", 6.6, 4.4, "f", O); h.P("set", "crate", 18.9, 11.0, "l"); h.P("set", "box", 18.4, 6.9, "l", O)
	for x: float in [11.3, 13.1]: h.rug("set", x, 6.0, .5, .08, "enamel", "#dea449"); h.rug("set", x, 6.0, .08, .5, "enamel", "#dea449")
	h.light("set", 12.2, 1.6, "#98a0d0", 7, .75, 3.4, "stu_on"); h.light("set", 7.0, 4.0, "#c8a888", 5, .55, 3.0, "stu_on"); h.light("set", 17.6, 4.0, "#c8a888", 5, .55, 3.0, "stu_on")
	# the gallery looks out over all of it
	for e: Array in [[.92, .12], [2.16, .12]]: h.block(20.0, 4.75, e[0], .34, 2.3, e[1], "metal", "#6a7078", false, "gal")
	h.P("gal", "sound_desk", 21.0, 4.75, "r", {turn = 180}); h.P("gal", "chair", 21.9, 4.6, "l", O); h.hang("gal", "f", 23.4, 1.75, 2.6, 1.5, "stu_monitors", "#c8d8e8", 1); h.light("gal", 23.4, 1.2, "#88b0d8", 4.5, 1.0, 1.7); h.P("gal", "banker_lamp", 23.0, 6.2, "f", {y = 1.08, col = false})
	for q: Array in [["wait", 4.18, 2.2, -1.0], ["gal", 20.24, 2.4, 1.0]]: # the light nobody is supposed to open a door under
		h.block(q[1], q[2], 2.42, .16, .8, .3, "metal", "#201c1c", false, q[0]); var n := Below.num(l, h.at(q[1] + q[3] * .095, q[2], 2.42), "ON AIR", PI / 2 * q[3], .0042, "#ff6a50"); n.visibility_range_end = 12
	h.hang("wait", "l", 6.0, 1.7, 1.5, 1.1, "ad_tv"); h.P("wait", "makeup_table", .55, 8.2, "r"); h.P("wait", "papers", 2.0, 6.0, "r", {y = .43, col = false, s = .6}); h.hang("wait", "r", 5.0, 1.5, .9, .8, "home_corkboard")
# ---- Property: a counter, a queue, and everything anybody ever put down
static func property(h: Home) -> void:
	h.P("wait", "ticket_machine", 8.4, 7.2, "f"); h.P("wait", "number_board", 11.9, 9.72, "f", {y = 3.05, col = false}); h.hang("wait", "b", 11.4, 1.72, 4.2, 1.5, "low_drawers"); h.P("wait", "banker_lamp", 12.4, 8.55, "f", {y = 1.05, col = false}); h.light("wait", 12.2, 8.3, "#c8e0a8", 3.2, .9, 1.7); h.light("wait", 1.6, 8.8, "#7f9cc8", 6.5, 1.0, 2.6); h.light("wait", 13.2, 1.2, "#7f9cc8", 5.5, .8, 2.4)
	h.P("wait", "parcel", 10.2, 8.55, "f", {y = 1.05, col = false}); h.P("wait", "book_stack", 11.8, 8.7, "f", {y = 1.05, col = false}); h.P("wait", "papers", 11.2, 8.35, "f", {y = 1.05, col = false, s = .5});
	h.P("wait", "boxes", 13.2, 7.0, "l"); h.P("wait", "wardrobe", .55, 1.6, "r"); h.P("wait", "suitcase" if false else "trunk", 5.8, .7, "b"); h.P("wait", "bicycle", 13.5, 3.6, "l", O); h.hang("wait", "f", 4.4, 1.9, 2.4, 1.6, "pen_lockers"); h.P("wait", "papers", 6.6, 5.6, "f", O)
	h.light("draw", -17, 5, "#7f9cc8", 6, .9, 2.4)
# ---- the Attendant. Red still, but there is a window behind the desk now, and it is cold out there
static func attendant(h: Home) -> void:
	h.hang("desk", "f", 7, 4.0, 3.2, 5.2, "win_lead", "#8ea8d0", 1); for x: float in [5.3, 8.7]: h.block(x, -17.8, 4.0, .16, .14, 5.5, "wood_dark", "#8a5040", false, "desk")
	h.block(7, -17.8, 6.7, 3.6, .16, .2, "wood_dark", "#8a5040", false, "desk"); h.light("desk", 7, -17.0, "#88a8e0", 4.5, 1.5, 3.6)
	for q: Array in [[4.6, 20], [9.4, -20]]: h.P("desk", "banker_lamp", q[0], -14.3, "b", {y = 1.05, turn = q[1], col = false}); h.light("desk", q[0], -13.9, "#b8e0a0", 2.8, .9, 1.6)
	h.P("desk", "papers", 5.6, -14.3, "b", {y = 1.05, col = false, s = .6}); h.P("desk", "book_stack", 8.5, -14.4, "b", {y = 1.05, col = false}); h.P("desk", "ladder", 1.5, -9.0, "r"); h.P("desk", "ladder", 12.5, -5.0, "l")
