class_name Streets
extends RefCounted
## Everything between the houses: yards and what people leave in them, lamps, poles and wire, trees, signs, parked cars, and the named
## places other parts of the game send people to. Nothing is put down on a street, a path or somebody's wall.
static func c(h: String) -> Color: return Color(h)
var l: Level; var rng := RandomNumberGenerator.new(); var held: Array = [] # [x, z, r] of what is already standing
static func build(lv: Level) -> void:
	var S := new(); S.l = lv; S.rng.seed = 1962
	for id: String in Plan.LOTS: if Plan.LOTS[id].has("k"): Houses.build(lv, id)
	lv.placed(Plan.house("diner"), Shops.diner.bind(lv)); lv.placed(Plan.house("mart"), Shops.mart.bind(lv)); lv.placed(Plan.house("suds"), Shops.suds.bind(lv))
	S.fixtures(); for id: String in Plan.LOTS: S.yard(id)
	for m: String in lv.marks:
		var v: Array = lv.marks[m]; if v[1] == "out": var B := Plan.BOUNDS.grow(-7.5); v[0].x = clampf(v[0].x, B.position.x, B.end.x); v[0].z = clampf(v[0].z, B.position.y, B.end.y); if Plan.LOTS.has(m.get_slice("_", 0)) and Plan.LOTS[m.get_slice("_", 0)].has("k") and S.walled(Vector2(v[0].x, v[0].z), .4) and lv.marks.has(m.get_slice("_", 0) + "_step"): v[0] = lv.marks[m.get_slice("_", 0) + "_step"][0]
	S.poles(); S.lamps(); S.corners(); S.traffic(); S.green(); S.edge()
# ---- putting things down
func clear(p: Vector3, r: float, on := ["lawn", "grass"]) -> bool:
	var v := Vector2(p.x, p.z); if not Plan.BOUNDS.grow(-5).has_point(v): return false
	for a: Vector2 in ([Vector2.ZERO, Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r)] if r > .25 else [Vector2.ZERO]): if Plan.surface(v + a) not in on: return false
	for q: Array in held: if Vector2(q[0], q[1]).distance_to(v) < q[2] + r: return false
	return not walled(v, r)
var _pol: Array = []
func walled(v: Vector2, r: float) -> bool:
	if _pol.size() != l.FOOT.size():
		_pol = []; for f: Array in l.FOOT: _pol.append([(f[4] as Transform3D).affine_inverse(), f])
	for q: Array in _pol: var p: Vector3 = (q[0] as Transform3D) * Vector3(v.x, 0, v.y); var f: Array = q[1]; if p.x > f[0] - r and p.x < f[1] + r and p.z > f[2] - r and p.z < f[3] + r: return true
	return false
func hold(p: Vector3, r: float) -> void: held.append([p.x, p.z, r])
func put(id: String, p: Vector3, yaw: float, r := .4, o := {}, on := ["lawn", "grass"]) -> bool:
	if not clear(p, r, on): return false
	hold(p, r); l.out(p.x, p.z).prop(id, p, yaw, o); return true
func sure(id: String, p: Vector3, yaw: float, r := .4, o := {}) -> void: hold(p, r); l.out(p.x, p.z).prop(id, p, yaw, o)
# ---- places the story and the townspeople know by name
func fixtures() -> void:
	var M := l.marks; var along := func(road: String, x: Vector2, side: float, off: float) -> Vector3: var N := Plan.near(road, x); var d: Vector2 = N[1]; var nn := Vector2(-d.y, d.x); nn *= -1.0 if nn.dot(x - (N[0] as Vector2)) * side < 0 else 1.0; var o: Vector2 = N[0] + nn * off; return Vector3(o.x, .1, o.y)
	var set_ := func(n: String, p: Vector3) -> void: M[n] = [p, "out", 0.0]; hold(p, .7)
	for q: Array in [["orchard_w", "orchard", [-53, 40]], ["orchard_n", "orchard", [4, 40]], ["orchard_e", "orchard", [40, 40]], ["orchard_s", "orchard", [4, 70]], ["corner_w", "orchard", [-54, 40]], ["corner_e", "orchard", [41, 70]], ["alder_w", "alder", [-40, -20]], ["alder_m", "alder", [4, -20]], ["alder_e", "alder", [30, -20]], ["alder_sw", "alder", [-33, 20]], ["alder_s", "alder", [2, 20]], ["alder_se", "alder", [27, 20]], ["birch_w", "birch", [-46, -80]], ["birch_m", "birch", [-6, -80]], ["birch_e", "birch", [30, -80]], ["mill_n", "mill", [-50, -40]], ["mill_s", "mill", [-80, 36]], ["jub_n", "jubilee", [40, -8]], ["jub_s", "jubilee", [60, 22]], ["jub_m", "jubilee", [40, 20]], ["pin_w", "pin", [68, 40]], ["pin_e", "pin", [100, 40]], ["chan_w", "channel", [64, -40]], ["chan_e", "channel", [120, -66]], ["chan_n", "channel", [84, -100]], ["court_n", "court", [62, 70]], ["court_s", "court", [62, 82]], ["com_n", "commons", [-55, 70]], ["com_s", "commons", [-46, 92]], ["quarry_w", "quarry", [-130, -26]], ["quarry_n", "quarry", [-90, -70]]]:
		var R: Dictionary = Plan.ROADS[q[1]]; set_.call(q[0], along.call(q[1], Vector2(q[2][0], q[2][1]), 1, float(R.h) + maxf(.8, float(R.s) * .5)))
	# telephones
	var T := Plan.frame("o"); var ph := T * Vector3(-3.4, .0, -.45); sure("payphone_post", ph, rad_to_deg(T.basis.get_euler().y) + 180, .5); M.street_phone = [ph + T.basis.z * .25 + Vector3.UP * 1.3, "out", 0.0]; l.lamp(ph + T.basis.z * .4 + Vector3.UP * 2.2, "#a8f0d0", 4.5, 1.4, "out")
	sure("payphone_post", Vector3(66, 0, -13.6), 180, .5); M.lot_phone = [Vector3(66, 1.3, -13.35), "out", 0.0]; l.lamp(Vector3(66, 2.2, -13.0), "#a8f0d0", 4.5, 1.4, "out"); var kp := Vector3(-58.6, 0, 87.6); sure("payphone_post", kp, -110, .5); M.com_phone = [kp + Vector3(.25, 1.3, .05), "out", 0.0]; l.lamp(kp + Vector3(.4, 2.2, 0), "#a8f0d0", 4.5, 1.3, "out")
	Dress.boards(self); M.dawn_bus = [Vector3(64, 0, 0), "out", 0.0]; M.watch_window = [Plan.house("s3") * Vector3(-3.2, 1.5, .2), "out", 0.0]; M.watch_a = M.alder_s.duplicate(); M.watch_b = M.alder_sw.duplicate(); M.watch_home = [Plan.house("s3") * Vector3(-.4, 0, 2.6), "out", 0.0]
	# Jubilee's own ground
	var L := l.out(66, 10); L.block(Vector3(66, .5, 11.8), Vector3(3, .08, .5), "wood", c("#ffffff"), .5); sure("bus_shelter", Vector3(66, 0, 12.4), 0, 2.0, {col = false}); L.solid(Vector3(66, 1.2, 13.05), Vector3(3, 2.2, .1)); for q: Array in [["car_blue", 60, -9, 0], ["car_green", 64.4, -9, 180], ["wagon", 70, 9.5, 180], ["car_cream", 60.6, 9.4, 0]]: sure(q[0], Vector3(q[1], 0, q[2]), q[3], 2.2)
	for x: float in [58.2, 61.0, 63.8, 66.6, 69.4, 72.2]: for z: float in [-9, 9.4]: l.out(x, z).grid(Vector3(x - 1.45, .014, z - 2.4), Vector3(.1, 0, 0), Vector3(0, 0, 4.8), Vector3.UP, "enamel", c("#c8c0a0"), .5, 4)
	for q: Array in [["dumpster", 96, -15.0, 0], ["dumpster", 104, -15.0, 6], ["crate", 92, -14.4, 10], ["trash_can", 90.6, -14.2, 0], ["boxes", 88, -14.4, 30], ["trash_bag", 97.8, -14.4, 0], ["barrel", 107, -14.4, 0]]: sure(q[0], Vector3(q[1], 0, q[2]), q[3], .8)
	for x: float in [97.6, 105.6]: l.hides.append([Vector3(x, 0, -15.0), "out"])
	for z: float in [-7, 6.8]: sure("planter", Vector3(74.9, 0, z), 90, .8)
	# the bench and the board outside the Office, the seats outside the shops
	var bench := func(p: Vector3, yaw: float, n: String) -> void: sure("bench", p, yaw, 1.1); var f := Vector3(0, 0, -1).rotated(Vector3.UP, deg_to_rad(yaw)); for s in [-.45, .45]: l.seats.append([p + f.cross(Vector3.UP) * s, deg_to_rad(yaw), "out", .45]); M[n] = [p + f * .75, "out", 0.0]
	for q: Array in [["alder", [2, 20], 4.9, "seat_alder"], ["jubilee", [40, 14], 5.4, "seat_jub"], ["pin", [84, 20], 4.7, "seat_pin"], ["birch", [4, -44], 4.4, "seat_birch"], ["channel", [84, -56], 5.0, "seat_chan"], ["commons", [-50, 96], 4.4, "seat_com"], ["court", [44, 66], 4.4, "seat_court"], ["orchard", [6, 70], 4.8, "seat_orch"]]:
		var p: Vector3 = along.call(q[0], Vector2(q[1][0], q[1][1]), 1, q[2]); var n: Vector2 = Plan.near(q[0], Vector2(p.x, p.z))[0]; var d := Vector2(p.x, p.z) - n; bench.call(p, rad_to_deg(atan2(d.x, d.y)), q[3])
	# playground
	for q: Array in [["slide", -23, 86, 20], ["climber", -27, 90.5, 10], ["sandpit", -28.6, 86.2, 0]]: sure(q[0], Vector3(q[1], 0, q[2]), q[3], 1.8, {col = q[0] != "sandpit"})
	M.play1 = [Vector3(-24.6, 0, 88.6), "out", 0.0]; M.play2 = [Vector3(-28.4, 0, 88.0), "out", 0.0]; bench.call(Vector3(-20.8, 0, 90.6), 90, "seat_play"); bench.call(Vector3(-25.0, 0, 83.4), 180, "seat_play2")
	for q: Array in [[-54, 74, 20], [-50, 72.6, 0]]: sure("laundry_line", Vector3(q[0], 0, q[1]), q[2], 1.9, {col = false})
	M.com_wash = [Vector3(-52, 0, 71.4), "out", 0.0]; sure("picnic", Vector3(-55.6, 0, 91.2), 30, 1.6); M.com_picnic = [Vector3(-54.6, 0, 89.8), "out", 0.0]; for q: Array in [["car", -47, 82.4, 4], ["car_red", -44, 82.6, 184], ["wagon", -36, 83.6, 4], ["car_blue", -33, 83.8, 184]]: sure(q[0], Vector3(q[1], 0, q[2]), q[3], 1.9)
	for q: Array in [["dumpster", -52.4, 85.6, 95], ["trash_bag", -51, 86.4, 0], ["utility_box", -30.6, 79.4, 5]]: sure(q[0], Vector3(q[1], 0, q[2]), q[3], .9)
	# motel court, television yard, scrap, substation
	var K := Plan.frame("k"); for q: Array in [["car", 6.5, -3.4, 0], ["car_cream", -5.0, -3.4, 180], ["van", -10.4, -3.6, 180]]: var p := K * Vector3(q[1], 0, q[2]); sure(q[0], p, rad_to_deg(K.basis.get_euler().y) + q[3], 2.0)
	for q: Array in [["van", 72, -76.4, 90], ["car_blue", 80, -76.6, 90], ["utility_box", 91, -74, 0], ["transformer", 88, -100, 0], ["transformer", 93, -100, 0], ["transformer", 98, -100, 0], ["transformer", 90.5, -104, 0], ["caravan", -118.4, -3.4, 12], ["tyre_stack", -119.4, -9, 0], ["barrel", -117, -13.6, 0], ["barrel", -116.2, -13.2, 0], ["spool", -119.6, -15.4, 0], ["car_red", -118, -17.6, 60]]: sure(q[0], Vector3(q[1], 0, q[2]), q[3], 1.6)
	for i in 8: var x := 85.0 + i * 2.3; for z: float in [-107.6, -95.4]: if z < -100 or absf(x - 94) > 1.6: l.out(x, z).prop("fence", Vector3(x, 0, z), 0, {c = "#8a9a90", s = Vector3(1.15, 1.35, 1)})
	M.sub_gate = [Vector3(94, 0, -94.2), "out", 0.0]; M.scrap = [Vector3(-115.4, 0, -6), "out", 0.0]; sure("water_tower", Vector3(-93, 0, -78), 20, 4.5, {col = false, s = 1.3}); l.out(-93, -78).solid(Vector3(-93, 3, -78), Vector3(7, 6, 7)); l.lamp(Vector3(94, 3, -102), "#a0c0ff", 12, 1.3, "out")
	sure("barrier", Vector3(-109.4, 0, -36), 75, 1.0) if false else null
	sure("truck", Plan.frame("b10") * Vector3(5.6, 0, 3.0), rad_to_deg(Plan.frame("b10").basis.get_euler().y) + 90, 3.4); M.move_truck = [Plan.frame("b10") * Vector3(2.0, .1, .9), "out", 0.0]
# ---- a household's ground
func yard(id: String) -> void:
	var q: Dictionary = Plan.LOTS[id]; if not q.has("road") or q.get("k", "") in ["shop", "studio", "office", "mill", "shed", "garage", "hall"] or id in ["o", "diner", "mart", "suds", "first", "k", "e"]: return
	rng.seed = (id + "yard").hash(); var F := Plan.frame(id); var H := Plan.house(id); var hy := rad_to_deg(H.basis.get_euler().y); var w: float = q.w; var d: float = q.d; var st: String = q.get("st", "lived"); var S: float = q.set; var hw := w / 2; var at := func(x: float, z: float) -> Vector3: return H * Vector3(x, 0, z)
	var pt: Array = l.marks.get(id + "_step", l.marks.get(id + "_porch", [H * Vector3(0, 0, 1)])); var pl: Vector3 = H.affine_inverse() * (pt[0] as Vector3); if q.get("k", "") != "apt" and l.doors.is_empty():
		var door: float = q.get("du", pl.x); var a := F * Vector3((F.affine_inverse() * (H * Vector3(door, 0, 0))).x, 0, .1); a.y = .016; var b := H * Vector3(door, .016, 1.6); _strip(a, b, 1.15, "sidewalk" if st != "wild" else "gravel")
	for i in 5: hold(at.call(pl.x, .5 + i * .85), .72) # keep the steps clear
	if q.get("k", "") == "apt": _strip(F * Vector3(0, .016, .1), H * Vector3(0, .016, 1.5), 2.6, "sidewalk"); _apt(id, at, hy); return
	# drive: beside the house, or up to its own garage
	var gx: float = {a = 0.0, b = 4.1, h = 5.15}.get(id, 0.0); if q.has("gar"): gx = float(q.gar) - hw
	elif q.get("k", "") == "manor": gx = hw - 1.8
	elif q.get("k", "") == "ranch": gx = hw - 2.1
	var dx := gx if gx != 0 else hw + 1.75; var car = ["car", "car_blue", "car_red", "car_green", "car_cream", "wagon", "van"][absi(id.hash()) % 7]; var soil := "gravel" if st in ["tired", "wild", "lived"] else "asphalt"
	if gx != 0 or (clear(at.call(dx, -.8), 1.1) and clear(at.call(dx, S - 1.2), .9)):
		var z1 := .3 if gx != 0 else -3.4; _strip(F * Vector3((F.affine_inverse() * (at.call(dx, 0) as Vector3)).x, .013, .1), at.call(dx, z1) + Vector3.UP * .013, 2.5, soil); var home_car: bool = st != "still" and rng.randf() < .7 and S > 3.0 - (3.4 if gx == 0 else 0.0); if home_car: put(car, at.call(dx, 2.6 if gx != 0 else -.4), hy + (0 if rng.randf() < .6 else 180), 1.5 if gx == 0 else 1.2, {}, ["lawn", "grass", "sidewalk"]) if S > 4 or gx == 0 else null
		if id in ["a", "c", "h", "n2", "b3", "b7", "o1", "c4", "b15"]: put("hoop", at.call(dx + 1.0, -1.5 if gx == 0 else 1.0), hy + 180, .3)
		l.marks[id + "_car"] = [at.call(dx - 1.5, .8 if gx == 0 else 3.0), "out", 0.0]
	# at the pavement: post, bins, the paper nobody has picked up
	var side: float = -1.0 if dx > 0 else 1.0; var mail := F * Vector3(side * hw * .8, 0, -.45); if not l.marks.has(id + "_mail"): put("mailbox", mail, rad_to_deg(F.basis.get_euler().y) + 180, .25); l.marks[id + "_mail"] = [F * Vector3(side * hw * .8, .1, .5), "out", 0.0]
	for k: String in (["trash_can", "recycling"] if st != "still" else ["trash_can"]): put(k, at.call(-hw - .55, -1.4 - (.8 if k == "recycling" else 0.0)), hy, .35)
	if rng.randf() < .4 and st != "still": put("paper_roll", at.call(rng.randf_range(-1, 1), 2.6), rng.randf() * 360, .1, {col = false}, ["lawn", "grass", "sidewalk"])
	if rng.randf() < .2: put("parcel", at.call(pl.x + .5, 1.3), 10, .2, {col = false})
	Dress.october(self, id, pl, at, hy, st, hw, S)
	# beds, hedges, ornaments, wreckage
	match st:
		"neat":
			for x: float in [-hw + 1.2, hw - 1.4]: if absf(x - pl.x) > 1.6: put(["flower_bed", "flower_bed2"][rng.randi() % 2], at.call(x, .7), hy, .5, {col = false})
			put("birdbath", at.call(-hw * .5, S * .62), 0, .5); put("bush", at.call(-hw + .4, 1.5), 0, .5, {inset = .3}); if rng.randf() < .5: put("gnome", at.call(hw * .5, S * .5), hy + 180, .15, {col = false})
		"still": # everything twice, the same distance apart
			for s in [-1, 1]: put("gnome", at.call(s * 2.2, S * .55), hy + 180, .2, {col = false}); put("flower_bed2", at.call(s * (hw - 1.3), .75), hy, .5, {col = false}); put("bush", at.call(s * (hw + .1), 1.6), 0, .5, {inset = .3})
		"lived":
			put("bicycle", at.call(hw * .55, 2.2), hy + 70, .5, {col = false}); put("plastic_chair", at.call(-hw * .4, 2.4), hy + 160, .4); put("hose", at.call(-hw * .75, .32), hy + 180, .25, {col = false}); put("bush", at.call(hw - .4, 1.2), 0, .5, {inset = .3}); if rng.randf() < .4: put("flamingo", at.call(-hw * .6, S * .6), hy + 120, .2, {col = false})
		"tired":
			for i in 2: put("trash_bag", at.call(-hw - .5, -.3 + i * .7), i * 50, .25, {col = false})
			put("tyre_stack", at.call(hw + .5, -d + 1.0), 0, .5); put("weeds", at.call(-hw * .5, S * .5), 0, .3, {col = false}); put("plastic_chair_green", at.call(hw * .4, 2.3), hy + 200, .4)
		"wild": for i in 14: put("weeds", at.call(rng.randf_range(-hw - 2, hw + 2), rng.randf_range(-d - 3, S - .6)), rng.randf() * 360, .25, {col = false, s = rng.randf_range(.8, 1.6)})
	# behind: what the house does when it thinks nobody is looking
	var bz := -d - 2.6; var back: Array = {neat = ["deckchair", "porch_table", "flower_bed", "grill"], lived = ["laundry_line", "grill", "picnic", "doghouse"], tired = ["laundry_line", "compost", "barrel", "spool"], wild = ["barrel", "tyre_stack"], still = ["deckchair", "deckchair"]}[st]; var i := 0
	for k: String in back: var p: Vector3 = at.call(-hw + 1.4 + i * w / 3.4, bz - rng.randf_range(0, 1.6)); put(k, p, hy + rng.randf_range(-20, 20), 1.0 if k != "laundry_line" else 1.9, {col = k not in ["laundry_line"]}); i += 1
	if st != "still" and rng.randf() < .45: put("garden_shed", at.call(-hw + .8, -d - 6.0), hy + 180, 1.5)
	put("ac_unit", at.call(-hw - .7, -d * .6), hy + 90, .5); put("utility_box", F * Vector3(hw + 1.6, 0, -.6), rad_to_deg(F.basis.get_euler().y) + 180, .5) if absi(id.hash()) % 5 == 0 else null
	if rng.randf() < .7: var tr: String = ["tree", "tree_red", "tree", "tree_bare"][rng.randi() % 4]; _tree(tr, at.call(-side * (hw - .6) if false else side * (hw + .4), S * .5 + .3))
	_tree(["tree", "tree_red"][rng.randi() % 2], at.call(rng.randf_range(-hw, hw), -d - rng.randf_range(4.6, 7)))
	# fences: down one side and along the back, with a gap that everybody knows
	var f: String = q.get("fence", ""); if f == "": return
	var deep := 7.5; var pr := {hedge = "hedge", picket = "picket", fence = "fence"}[f] as String; var lean := {neat = 0.0, still = 0.0, lived = 1.5, tired = 5.0, wild = 9.0}[st] as float; var FY := rad_to_deg(F.basis.get_euler().y)
	for e: Array in [[-hw - 2.35, 0], [hw + 2.35, 1]]:
		if e[1] == 1 and f != "hedge" and id not in ["b8", "n2", "s6", "b15", "o1", "r"]: continue
		for k in roundi((deep + d - 1) / 2.0): var p := F * Vector3(e[0], 0, -S - 2.0 - k * 2.0); if k != 3: _fence(pr, p, FY + 90, lean)
	for k in roundi((w + 4.6) / 2.0): var p := F * Vector3(-hw - 1.3 + k * 2.0, 0, -S - d - deep - .6); if k != 2: _fence(pr, p, FY, lean)
	if f == "picket": for k in roundi((w + 3) / 2.0): var x := -hw - .6 + k * 2.0; if absf(x - pl.x) > 1.5 and absf(x - dx) > 2.2: _fence("picket", F * Vector3(x, 0, -.35), FY, 0)
func _fence(pr: String, p: Vector3, yaw: float, lean: float) -> void:
	if not clear(p, .55): return
	hold(p, .5); l.out(p.x, p.z).prop(pr, p, yaw + rng.randf_range(-1.5, 1.5), {pitch = rng.randf_range(-lean, lean)} if pr != "hedge" else {s = Vector3(.8, .85, .8), inset = .4})
func _tree(k: String, p: Vector3, s := 0.0) -> void:
	if not clear(p, .9): return
	hold(p, .8); l.out(p.x, p.z).prop(k, p, rng.randf() * 360, {col = false, s = s if s > 0 else rng.randf_range(.9, 1.3)}); l.out(p.x, p.z).solid(p + Vector3.UP, Vector3(.5, 2, .5))
func _strip(a: Vector3, b: Vector3, w: float, soil: String) -> void: # a drive or a front path, laid over the lawn
	var d := b - a; d.y = 0; if d.length() < .3: return
	var x := Vector3.UP.cross(d.normalized()) * w; var m := (a + b) / 2; var q: Array = Ground.LOOK[soil]; b.y = a.y; l.out(m.x, m.z).grid(a - x / 2, x, d, Vector3.UP, q[0], c(q[1]).darkened(.06), q[2], 1.6)
func _apt(id: String, at: Callable, hy: float) -> void:
	var w: float = Plan.LOTS[id].w; var d: float = Plan.LOTS[id].d
	for q: Array in [["bush", -w * .4, 1.0, .5], ["bush", w * .42, 1.0, .5], ["bush", -w * .22, 1.1, .5], ["recycling", w * .5 + .8, -1.4, .4], ["recycling", w * .5 + .8, -2.2, .4], ["dumpster", w * .5 + 1.2, -4.6, 1.2], ["bicycle", 3.4, 1.3, .5], ["plastic_chair", w * .28, 1.6, .4], ["plastic_chair_green", w * .28 + .9, 1.9, .4], ["utility_box", -w * .5 - .9, -2, .6], ["laundry_line", -w * .2, -d - 2.4, 1.9], ["laundry_line", w * .2, -d - 3.0, 1.9], ["trash_bag", w * .5 + .9, -6.4, .3], ["cart", -w * .34, 1.8, .5]]: put(q[0], at.call(q[1], q[2]), hy + (180 if q[0].begins_with("plastic") else 90 if q[0] == "dumpster" else rng.randf_range(-12, 12)), q[3], {col = q[0] not in ["laundry_line", "bicycle"]})
	for x: float in [-w * .46, w * .46]: _tree("tree_red" if x < 0 else "tree", at.call(x, 3.0)); _tree("tree", at.call(x, -d - 5))
# ---- the street itself
func _along(id: String, gap: float, start: float, fn: Callable) -> void: # calls fn(point, direction, n) every so many metres
	var L := Plan.line(id); var run := -start; var n := 0
	for i in L.size() - 1:
		var a := L[i]; var b := L[i + 1]; var s := a.distance_to(b)
		while run + s >= gap * n: fn.call(a.lerp(b, clampf((gap * n - run) / s, 0, 1)), (b - a).normalized(), n); n += 1
		run += s
func _side(p: Vector2, d: Vector2, off: float, y := 0.0) -> Vector3: return Vector3(p.x - d.y * off, y, p.y + d.x * off)
func poles() -> void:
	for q: Array in [["alder", 1.0, 5.75], ["birch", -1.0, 5.15], ["orchard", -1.0, 5.6], ["mill", 1.0, 5.4], ["jubilee", 1.0, 6.4], ["quarry", 1.0, 4.4], ["commons", -1.0, 5.0]]:
		var was := [Vector3.INF]; _along(q[0], 23.0, 9.0, func(p: Vector2, d: Vector2, _n: int) -> void:
			var v := Vector3.INF; for t: float in [0.0, .5, 1.1, 1.8]: var u := _side(p, d, float(q[1]) * (float(q[2]) + t)); if clear(u, .22, ["lawn", "grass", "sidewalk", "gravel"]): v = u; break
			if v == Vector3.INF: return
			var yaw := rad_to_deg(atan2(-d.y, d.x)) + 90; hold(v, .3); l.out(v.x, v.z).prop("power_pole", v, yaw, {col = false}); l.out(v.x, v.z).solid(v + Vector3.UP * 2, Vector3(.3, 4, .3)); Dress.poster(l, v, d, q[1], _n)
			if was[0] != Vector3.INF and v.distance_to(was[0]) < 42:
				var side := Vector3(-d.y, 0, d.x); for s: float in [-.9, .9]: _wire(was[0] + side * s + Vector3.UP * 8.0, v + side * s + Vector3.UP * 8.0)
			was[0] = v)
func _wire(a: Vector3, b: Vector3) -> void:
	var n := 4; for i in n: var p := a.lerp(b, float(i) / n); var q := a.lerp(b, float(i + 1) / n); p.y -= sin(PI * i / n) * .55; q.y -= sin(PI * (i + 1) / n) * .55; var d := q - p; var k := l.out((p.x + q.x) / 2, (p.z + q.z) / 2); k.quad4(p, q, q + Vector3.UP * .035, p + Vector3.UP * .035, Vector3(-d.z, 0, d.x).normalized(), "enamel", c("#16141c")); k.quad4(p, q, q + Vector3.UP * .035, p + Vector3.UP * .035, Vector3(d.z, 0, -d.x).normalized(), "enamel", c("#16141c"))
func lamps() -> void:
	for id: String in Plan.ROADS:
		if id == "back": continue
		var R: Dictionary = Plan.ROADS[id]; var gap: float = {quarry = 40.0, alley = 32.0}.get(id, 25.0); _along(id, gap, 14.0, func(p: Vector2, d: Vector2, n: int) -> void:
			var s: float = 1.0 if n % 2 else -1.0; var v := _side(p, d, s * (float(R.h) + (.35 if R.s > 0 else .5)), .1 if R.s > 0 else 0.0); var on := Plan.surface(Vector2(v.x, v.z)); if on == "asphalt" or walled(Vector2(v.x, v.z), .3): return
			var yaw := rad_to_deg(atan2(-(p.x - v.x), -(p.y - v.z))); hold(v, .5); l.out(v.x, v.z).prop("street_light", v, yaw, {col = false}); l.out(v.x, v.z).solid(v + Vector3.UP * 1.5, Vector3(.2, 3, .2)); var u := v.move_toward(Vector3(p.x, v.y, p.y), 1.6)
			var hue: String = {channel = "#90b0ff", jubilee = "#ffa060", pin = "#ff9a80", quarry = "#d8a060", alley = "#80e8c8"}.get(id, "#ff8a40"); if (n * 7 + id.length()) % 6 == 0: hue = "#7ae8c0"
			l.lamp(u + Vector3.UP * 5.2, hue, 14, 2.2 if id != "quarry" else 1.5, "out", "street"))
func corners() -> void: # names, stops, hydrants and drains where streets meet
	for q: Array in [["alder", "mill", -57, -4.6], ["alder", "jubilee", 44.6, 5.0], ["birch", "mill", -58.4, -62.6], ["birch", "jubilee", 44.6, -45.2], ["orchard", "mill", -56.6, 50.2], ["orchard", "jubilee", 44.4, 51.0], ["pin", "jubilee", 54.2, 33.8], ["commons", "orchard", -58.2, 59.8], ["court", "jubilee", 55.6, 60.4], ["channel", "birch", 55.6, -44.4]]:
		var p := Vector3(q[2], .1, q[3]); hold(p, .3); var d: Vector2 = Plan.near(q[0], Vector2(p.x, p.z))[1]; var yaw := atan2(-d.y, d.x); var k := l.out(p.x, p.z); k.prop("street_sign", p, rad_to_deg(yaw), {col = false})
		for i in 2: for s in [0.0, PI]:
			var t := Label3D.new(); t.text = (Plan.ROADS[q[i]].n as String).to_upper(); t.font = Ui.bold; t.font_size = 40; t.pixel_size = .0032; t.outline_size = 0; t.modulate = Color("#d8dcc8"); t.double_sided = false; t.visibility_range_end = 26.0; t.position = p + Vector3(0, 2.62 - i * .23, 0) + Vector3(0, 0, .02).rotated(Vector3.UP, yaw + s + i * PI / 2); t.rotation.y = yaw + s + i * PI / 2; l.add_child(t)
	for q: Array in [["alder", "mill"], ["birch", "mill"], ["alder", "jubilee"], ["birch", "jubilee"], ["orchard", "jubilee"], ["pin", "jubilee"], ["orchard", "mill"], ["court", "orchard"]]:
		var R: Dictionary = Plan.ROADS[q[0]]; var L := Plan.line(q[0]); var other: String = q[1]; var e := 0 if Plan.near(other, L[0])[2] < 1.0 else L.size() - 1; var dir := 1 if e == 0 else -1; var off: float = Plan.ROADS[other].h + Plan.ROADS[other].s + .9; var i := e; while L[i].distance_to(L[e]) < off: i += dir
		var d := (L[i] - L[e]).normalized(); var v := _side(L[i], d, float(R.h) + .35, .1); if clear(v, .2, ["sidewalk", "lawn"]): hold(v, .3); l.out(v.x, v.z).prop("stop_sign", v, rad_to_deg(atan2(-d.x, -d.y)), {col = false})
		var s := _side(L[i], d, 0, .013); var x := Vector3(-d.y, 0, d.x); l.out(s.x, s.z).grid(s + x * .2, x * (float(R.h) - .5), Vector3(d.x, 0, d.y) * .4, Vector3.UP, "enamel", c("#d8d0b8"), .5, 3)
	for id: String in ["alder", "birch", "orchard", "jubilee", "channel", "commons", "court", "pin"]:
		var R: Dictionary = Plan.ROADS[id]; _along(id, 46.0, 21.0, func(p: Vector2, d: Vector2, n: int) -> void: put("hydrant", _side(p, d, (1 if n % 2 else -1) * (float(R.h) + .4), .1), 0, .3, {}, ["sidewalk"]))
		_along(id, 30.0, 8.0, func(p: Vector2, d: Vector2, n: int) -> void: var v := _side(p, d, (1 if n % 2 else -1) * (float(R.h) - .3), .004); if Plan.surface(Vector2(v.x, v.z) ) == "asphalt" and Plan.surface(Vector2(p.x - d.y * (float(R.h) + .4) * (1 if n % 2 else -1), p.y + d.x * (float(R.h) + .4) * (1 if n % 2 else -1))) == "sidewalk": l.out(v.x, v.z).prop("drain", v, rad_to_deg(atan2(-d.y, d.x)), {col = false}))
func traffic() -> void: # parked cars and the line down the middle
	for id: String in Plan.ROADS:
		if id in ["back", "alley", "commons", "court"]: continue
		_along(id, 7.5, 4.0, func(p: Vector2, d: Vector2, _n: int) -> void:
			var near_ := false; for o: String in Plan.ROADS: if o != id and Plan.near(o, p)[2] < 8.0: near_ = true
			if not near_: var v := Vector3(p.x, .013, p.y); var f := Vector3(d.x, 0, d.y); var x := Vector3(-d.y, 0, d.x); l.out(p.x, p.y).grid(v - f * 1.4 - x * .08, x * .16, f * 2.8, Vector3.UP, "enamel", c("#c8a850"), .5, 3))
	var k := 0
	for q: Array in [["alder", 27.0, 13.0], ["birch", 24.0, 20.0], ["orchard", 31.0, 16.0], ["mill", 44.0, 24.0], ["channel", 40.0, 30.0], ["pin", 23.0, 18.0], ["commons", 21.0, 24.0], ["jubilee", 38.0, 15.0]]:
		var R: Dictionary = Plan.ROADS[q[0]]; _along(q[0], q[1], q[2], func(p: Vector2, d: Vector2, n: int) -> void:
			var s: float = 1.0 if n % 2 else -1.0; var v := _side(p, d, s * (float(R.h) - 1.05)); for o: String in Plan.ROADS: if o != q[0] and Plan.near(o, p)[2] < 11.0: return
			for m: Array in held: if Vector2(m[0], m[1]).distance_to(Vector2(v.x, v.z)) < 1.2 + m[2] * .5: return
			hold(v, 1.6); var cars := ["car", "car_blue", "wagon", "car_red", "car_cream", "car_green", "van"]; l.out(v.x, v.z).prop(cars[(n * 3 + (q[0] as String).length()) % 7], v, rad_to_deg(atan2(-d.x, -d.y)) + (0 if s > 0 else 180)))
		k += 1
func green() -> void:
	rng.seed = 77
	for q: Array in [["alder", 17.0], ["orchard", 16.0], ["birch", 18.0], ["court", 13.0], ["commons", 17.0], ["jubilee", 24.0], ["channel", 22.0]]: # street trees, planted by somebody with a tape
		var R: Dictionary = Plan.ROADS[q[0]]; _along(q[0], q[1], 6.0, func(p: Vector2, d: Vector2, n: int) -> void: _tree(["tree", "tree_red", "tree_red", "tree"][n % 4], _side(p, d, (1 if n % 2 else -1) * (float(R.h) + float(R.s) + .95)), rng.randf_range(.85, 1.1)))
	for i in 240: # the woods, thick to the west and north, thinning toward people
		var p := Vector3(rng.randf_range(-122, 120), 0, rng.randf_range(-108, 120)); var out_: bool = p.x < -68 and p.z < 60 or p.z < -76 and p.x < 40 or p.x < -88 or p.z > 112 or p.x > 72 and p.z > 44; if out_: _tree(["tree_bare", "tree", "tree_bare", "tree_red"][i % 4], p, rng.randf_range(1.0, 1.7))
	for i in 150:
		var p := Vector3(rng.randf_range(-120, 118), 0, rng.randf_range(-106, 118)); if put("bush", p, rng.randf() * 360, .5, {s = rng.randf_range(.9, 1.4), inset = .3}): l.hides.append([p, "out"])
	for i in 420: var p := Vector3(rng.randf_range(-122, 120), 0, rng.randf_range(-108, 120)); put("weeds", p, rng.randf() * 360, .2, {col = false, s = rng.randf_range(.6, 1.3)})
	for i in 120: var p := Vector3(rng.randf_range(-100, 110), .015 + i * .0002, rng.randf_range(-90, 110)); if clear(p, .9, ["lawn", "grass", "sidewalk"]): p.y += .1 if Plan.surface(Vector2(p.x, p.z)) == "sidewalk" else 0.0; if p.y < .1: l.out(p.x, p.z).grid(p, Vector3(2.4, 0, 0), Vector3(0, 0, 1.7), Vector3.UP, "leaves", Color.WHITE, .5, 2.6)
func edge() -> void: # where the town stops: a thicket you cannot get through
	var B := Plan.BOUNDS.grow(-3.5); for side in 4:
		var n := roundi((B.size.x if side < 2 else B.size.y) / 4.0)
		for i in n: var t := (i + .5) / n; var p := Vector3(lerpf(B.position.x, B.end.x, t), 0, B.position.y if side == 0 else B.end.y) if side < 2 else Vector3(B.position.x if side == 2 else B.end.x, 0, lerpf(B.position.y, B.end.y, t)); l.out(p.x, p.z).prop("hedge", p, 0 if side < 2 else 90, {s = Vector3(2.1, 2.6, 1.6), col = false}); if i % 2: l.out(p.x, p.z).prop(["tree", "tree_bare", "tree_red"][i % 3], p + (Vector3(0, 0, 1.2) if side < 2 else Vector3(1.2, 0, 0)), i * 50, {col = false, s = 1.5})
	for q: Array in [[Vector3(B.get_center().x, 3, B.position.y), Vector3(B.size.x, 8, 1)], [Vector3(B.get_center().x, 3, B.end.y), Vector3(B.size.x, 8, 1)], [Vector3(B.position.x, 3, B.get_center().y), Vector3(1, 8, B.size.y)], [Vector3(B.end.x, 3, B.get_center().y), Vector3(1, 8, B.size.y)]]: l.out(q[0].x, q[0].z).solid(q[0], q[1])
