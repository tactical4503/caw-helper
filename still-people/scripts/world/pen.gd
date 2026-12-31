class_name Pen
extends RefCounted
## Weller County Correctional, east block, drawn with the same table as the houses. It stands on its own plot well south of town: nobody walks there.
## Forty cells. The number on yours is chalk.
const AT := Vector3(-12, 0, 190)
static func c(h: String) -> Color: return Color(h)
static func build(l: Level) -> void:
	var h := Home.new(l, "pen", AT.x, AT.z, 1, 0.0); h.title = "Weller County Correctional"; l.homes.pen.far = 22.0
	var two := func(o := {}) -> Dictionary: var d := {floor = "concrete", ftint = c("#a8a8a0"), ceil = "concrete", ctint = c("#8a8a84"), bands = [["pen_wall2", c("#ffffff"), 3.0, .333], ["pen_wall", c("#d8d8c0"), 9, .5]], trim = "metal"}; d.merge(o, true); return d
	var cell := {floor = "concrete", ftint = c("#989890"), ceil = "concrete", ctint = c("#90908a"), bands = [["pen_wall", c("#ffffff"), 9, .5]], trim = "metal"}
	h.room("block", 0, 28, 10, 14, 0, 4.2, two.call({wet = true}), "concrete")
	h.room("c37", 2, 5, 14, 17.6, 0, 2.8, cell, "concrete"); h.room("c38", 8, 11, 14, 17.6, 0, 2.8, cell, "concrete"); h.room("c40", 14, 17, 14, 17.6, 0, 2.8, cell, "concrete"); h.room("c41", 17, 20, 14, 17.6, 0, 2.8, cell.merged({bands = [["pen_wall", c("#ffffff"), 9, .5]]}, true), "concrete")
	h.room("guard", -6, 0, 8, 15, 0, 3.0, two.call({floor = "checker", ceil = "ceiling"}), "lino"); h.room("intake", -6, 0, 15, 21, 0, 3.0, two.call({floor = "lino", ceil = "ceiling"}), "lino")
	h.room("prop", 28, 36, 9, 17, 0, 3.0, two.call({}), "concrete"); h.room("wash", 28, 36, 1, 9, 0, 3.0, {floor = "tile_pink", ftint = c("#b8c8b8"), ceil = "concrete", ctint = c("#90908a"), wet = true, bands = [["pooltile", c("#c8d8c8"), 1.6, .8], ["pen_wall", c("#ffffff"), 9, .5]], trim = "metal"}, "concrete")
	var pipe := {floor = "concrete", ftint = c("#606058"), ceil = "pen_drain", ctint = c("#907868"), wet = true, bands = [["pen_drain", c("#d8c8c0"), 9, .6]], trim = "concrete"}
	h.room("drain", 30.8, 33.2, -19, 1, 0, 2.4, pipe, "concrete"); h.room("sump", 28, 36, -29, -19, 0, 6.0, pipe, "concrete")
	# ways through. The holes are for somebody lying down.
	h.op("u", 17, 16.7, .95, 0, .8, false); h.op("w", 1, 32, 1.5, 0, .8, false); h.op("w", -19, 32, 1.8, 0, 2.2, false)
	for q: Array in [["c37", 3.5, {}], ["c38", 9.5, {}], ["c40", 15.5, {}], ["c41", 18.5, {locked = true, text = "There is no handle on this side. There never is."}]]: h.door(q[0], "w", 14, q[1], 1.0, 0, ["block", q[0]], "pen_door", "#ffffff", q[2])
	h.door("gate", "u", 0, 12, 1.1, 0, ["block", "guard"], "door_service", "#a8b8a8", {title = "Officers only"}); h.door("intake", "w", 15, -3, 1.0, 0, ["guard", "intake"], "door_service", "#a8b8a8", {title = "Intake"}); h.door("prop", "u", 28, 12, 1.1, 0, ["block", "prop"], "door_service", "#c8b890", {locked = true, text = "Property. Locked, and the key is a county key.", title = "Property"}); h.door("wash", "w", 9, 34, 1.0, 0, ["prop", "wash"], "door_service", "#a8b8b0", {title = "Laundry"})
	# the block: doors down both sides, most of them only ever shut
	for i in 7: l.kit("pen_block").panel(h.at(2.0 + i * 4.0, 10.125, 1.05), 1.0, 2.1, h.yaw("b"), "pen_door")
	for u: float in [6.5, 12.5, 22.5, 25.5]: l.kit("pen_block").panel(h.at(u, 13.875, 1.05), 1.0, 2.1, h.yaw("f"), "pen_door", c("#e8e8e0"))
	for i in 7: h.P("block", "tube_light", 2.0 + i * 4.0, 12, "f", {y = 4.18, col = false}); h.light("block", 2.0 + i * 4.0, 12, "#cfe0c0", 6.5, 1.25, 3.2, "pen_%d" % i)
	h.light("block", 1.0, 12, "#ff5030", 10, 1.7, 3.0, "pen_red"); h.light("block", 26.5, 12, "#ff5030", 10, 1.7, 3.0, "pen_red"); h.light("block", 14, 12, "#ff5030", 9, 1.0, 3.4, "pen_red")
	h.hang("block", "l", 12, 2.4, 1.6, 1.0, "sign_weller"); h.hang("block", "r", 12, 2.4, 1.3, .6, "sign_property"); h.P("block", "bench", 21, 10.6, "b"); h.P("block", "laundry_cart", 6.4, 10.8, "l"); h.P("block", "laundry_cart", 24.0, 13.2, "f")
	# cells
	for q: Array in [["c38", 8.0], ["c40", 14.0], ["c41", 17.0]]:
		var u0: float = q[1]; h.P(q[0], "bunk", u0 + (.65 if q[0] != "c41" else 2.35), 16.45 if q[0] == "c38" else 15.4 if q[0] == "c40" else 16.45, "b" if q[0] != "c40" else "f"); h.P(q[0], "cell_toilet", u0 + (2.4 if q[0] == "c38" else 1.5), 17.1, "f"); h.light(q[0], u0 + 1.5, 15.6, "#c8d0a8", 4.2, .95, 2.2); h.P(q[0], "tube_light", u0 + 1.5, 15.6, "f", {y = 2.78, col = false, s = .7})
	h.hang("c41", "r", 15.2, 1.5, 1.7, 1.5, "pen_tally"); h.hang("c40", "l", 17.0, 1.5, .9, .7, "postcards"); h.hang("c38", "r", 15.6, 1.4, 2.6, 1.6, "pen_tally", "#d8c8b0")
	Dress.cell(h)
	h.P("c37", "wardrobe", 3.5, 17.1, "f"); h.P("c37", "boxes", 2.7, 15.6, "r"); h.hang("c37", "r", 15.8, .96, 2.6, 1.9, "hell_blankets"); h.light("c37", 3.5, 15.6, "#ffb070", 3.6, .8, 2.2)
	# the officers
	h.P("guard", "desk_counter", -2.6, 10.0, "b"); h.P("guard", "chair", -2.6, 9.2, "b", {turn = 20}); h.P("guard", "mic_desk", -2.2, 9.95, "b", {y = 1.08, col = false}); h.tv("guard", -5.3, 13.6, "r", "tv_news"); h.P("guard", "filing", -5.4, 9.0, "r"); h.P("guard", "filing", -5.4, 9.8, "r"); h.P("guard", "coat_rack", -.7, 14.4); h.hang("guard", "f", -4.0, 1.4, 1.0, .8, "breaker"); h.hang("guard", "l", 11.6, 1.2, 1.6, 1.1, "timecard"); h.hang("guard", "r", 9.6, 1.5, 1.2, .9, "sign_weller"); h.hang("guard", "b", -1.1, 1.9, 1.1, .55, "sign_intake"); h.bulb("guard", -3, 11.6, "#e0e8c0", 7, 1.3, "tube_light"); h.light("guard", -4.6, 13.4, "#80b0d8", 4, .9, 1.0)
	h.hang("intake", "b", -3, 1.3, 2.4, 2.4, "pen_height"); h.P("intake", "tripod_camera", -3, 17.4, "b"); h.P("intake", "filing", -5.5, 16.2, "r"); h.P("intake", "filing", -5.5, 17.0, "r"); h.P("intake", "stool", -.9, 19.6, "l"); h.P("intake", "desk_counter", -5.3, 19.4, "r"); h.light("intake", -3, 19.6, "#fff0d0", 5, 1.7, 2.3); h.P("intake", "ceiling_lamp", -3, 19.2, "f", {y = 3.0, col = false})
	# what they took off everybody
	for u: float in [29.4, 31.4, 33.4]: h.hang("prop", "b", u, 1.0, 2.0, 2.0, "pen_lockers")
	h.hang("prop", "r", 14.6, 1.0, 2.0, 2.0, "pen_lockers"); h.P("prop", "desk_counter", 30.2, 13.6, "f"); h.P("prop", "shoe_shelf", 28.5, 15.2, "r"); h.P("prop", "boxes", 35.2, 10.4, "l"); h.P("prop", "trunk", 31.0, 9.6, "b"); h.P("prop", "coat_rack", 35.4, 16.4); h.bulb("prop", 31.5, 13, "#ffd8a0", 7, 1.4, "tube_light"); h.light("prop", 34.5, 15, "#ffb070", 5, .8, 1.8)
	for w: float in [2.2, 3.2, 4.2]: h.P("wash", "washer", 35.5, w, "l", {c = "#c8d0c8"})
	h.P("wash", "laundry_cart", 29.2, 7.4, "f"); h.P("wash", "laundry_cart", 30.6, 5.6, "l"); h.P("wash", "basin", 28.5, 3.4, "r"); h.P("wash", "basin", 28.5, 4.4, "r"); h.hang("wash", "l", 7.0, .92, 2.4, 1.8, "hell_blankets"); h.bulb("wash", 32, 5.4, "#c8e8d8", 7, 1.15, "tube_light"); h.light("wash", 32, 1.8, "#70a090", 4, .8, .8)
	h.hang("wash", "f", 30.7, .9, 1.0, .8, "sign_sealed"); l.kit("pen_drain").panel(h.at(30.93, -7, .5), 1.4, 1.4, h.yaw("r"), "pen_grate"); l.kit("pen_drain").panel(h.at(33.07, -13, .5), 1.4, 1.4, h.yaw("l"), "pen_grate")
	h.light("drain", 32, -3, "#70a89a", 7, 1.5, 1.4); h.light("drain", 32, -11, "#6a90b8", 7, 1.4, 1.4); h.light("drain", 32, -17, "#6a90b8", 7, 1.5, 1.4)
	# the way up: a ledge, and something to stand on for people who are not tall
	l.kit("pen_sump").block(h.at(32, -27.6, 1.15), Vector3(8, 2.3, 2.8), "concrete", c("#808078")); h.P("sump", "crate", 28.8, -25.7, "f", {s = .95}); h.P("sump", "barrel", 35.3, -20.0); h.P("sump", "ladder", 34.4, -28.6, "f", {y = 2.3, col = false}); h.light("sump", 32, -22, "#80a8c8", 9, 1.6, 3); h.light("sump", 33.5, -28, "#d8c8ff", 9, 2.2, 5.0); l.kit("pen_sump").panel(h.at(32, -19.13, 2.7), 1.6, 1.6, h.yaw("f"), "pen_grate"); l.kit("pen_sump").panel(h.at(29.6, -28.87, 3.4), 2.4, 1.6, h.yaw("b"), "sign_wtv")
	for q: Array in [["cell", 18.6, 15.0, "c41"], ["bed", 19.3, 16.4, "c41"], ["hole", 17.5, 16.7, "c41"], ["dell", 14.9, 16.5, "c40"], ["dell_out", 25.0, 11.0, "block"], ["west", 1.6, 12, "block"], ["east", 26.6, 12, "block"], ["mid", 14, 12, "block"], ["n38", 9.5, 12.6, "block"], ["n40", 15.5, 12.6, "block"], ["n41", 18.5, 12.7, "block"], ["mic", -2.4, 11.0, "guard"], ["key", -.7, 9.4, "guard"], ["file", -5.0, 9.4, "guard"], ["g_in", -1.4, 12.6, "guard"], ["boyd", -1.3, 19.4, "intake"], ["plate", -3.0, 18.2, "intake"], ["stand", -3.0, 20.2, "intake"], ["drawer", -5.0, 16.6, "intake"], ["ines", 33.4, 13.6, "prop"], ["box41", 33.4, 16.4, "prop"], ["box12", 29.8, 16.4, "prop"], ["wash", 33.0, 7.0, "wash"], ["ines2", 30.6, 7.4, "wash"], ["dell2", 33.6, 4.6, "wash"], ["grate", 32, 1.7, "wash"], ["pipe", 32, -8, "drain"], ["sump", 32, -21, "sump"], ["ledge", 32, -27.4, "sump"], ["out", 34.0, -28.2, "sump"], ["cot", 3.4, 15.4, "c37"]]: h.mark(q[0], q[1], q[2], q[3])
	for k in ["ledge", "out"]: var q: Array = l.marks["pen_" + k]; q[0] = q[0] + Vector3(0, 2.3, 0)
	for q: Array in [["mic", 1.2], ["key", 1.3]]: l.marks["pen_" + q[0]][0] = (l.marks["pen_" + q[0]][0] as Vector3) + Vector3(0, q[1], 0)
	l.beds = l.beds.filter(func(q: Array) -> bool: return not q[2] in ["pen_c40", "pen_c41"]) # the hole is what those two cells are for
	for q: Array in [["37", 3.5], ["38", 9.5], ["39", 12.5], ["40", 15.5], ["41", 18.5]]: _num(l, h.at(q[1], 13.86, 2.2), q[0], q[0] == "41")
	for i in 7: _num(l, h.at(2.0 + i * 4.0, 10.14, 2.2), str(8 - i), false, PI)
static func _num(l: Level, p: Vector3, t: String, chalk: bool, y := 0.0) -> void:
	var n := Label3D.new(); n.text = t; n.font = Ui.font("title"); n.font_size = 44; n.pixel_size = .0062; n.modulate = c("#f4f0e4") if chalk else c("#2a2620"); n.outline_size = 0; n.position = p; n.rotation.y = y; n.visibility_range_end = 15.0; n.shaded = false; n.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; n.rotation.z = -.12 if chalk else 0.0; l.add_child(n)
