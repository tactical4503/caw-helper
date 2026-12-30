class_name Shops
extends RefCounted
## The three places anybody can walk into: the diner, the Sav-Mor and the laundromat. Wide windows, so the street sees who is in.
static func c(h: String) -> Color: return Color(h)
static func _start(l: Level, id: String) -> Home: var q: Dictionary = Plan.LOTS[id]; var h := Home.new(l, id, -q.w / 2.0, 0, 1, .1); h.title = id; l.homes[id].far = 30.0; return h
static func glass(h: Home, r: String, u: float, w: float, y := .75, hh := 1.75) -> void: # an open shopfront: a frame, and nothing you can climb through
	h.op("w", 0, u, w, y, hh, false); var k := h.ext(); k.solid(h.at(u, 0, y + hh / 2), Vector3(w, hh, .1)); for yy: float in [y - .04, y + hh + .04]: k.block(h.at(u, -.13, yy), Vector3(w + .16, .1, .14), "enamel", c("#d0c8b8"), .5, false)
	for i in range(1, roundi(w / 1.6)): k.block(h.at(u - w / 2 + i * w / roundi(w / 1.6), -.04, y + hh / 2), Vector3(.06, hh, .06), "enamel", c("#d0c8b8"), .5, false)
	if r != "": h.l.lamp(h.at(u, -1.4, 1.5), "#ffe0a8", 6, 1.1, "out", "shops")
static func shell(h: Home, w: float, d: float, top: float, wall: String, tint: String, sign_: String, band: String, su := -1.0) -> void:
	var k := h.ext(w / 2, d / 2); h.skin(0, w, 0, d, 0, top, wall, tint, "concrete"); k.grid(Vector3(h.X(0), h.by + top, h.Z(d)), Vector3(w, 0, 0), Vector3(0, 0, d), Vector3.UP, "asphalt", c("#706c70"), .4, 3); k.block(h.at(w / 2, -.1, top + .1), Vector3(w + .3, .55, .22), "concrete", c("#c0b8a8"), .5, false)
	for s: float in [-.1, w + .1]: k.block(h.at(s, d / 2, top + .1), Vector3(.2, .45, d), "concrete", c("#a8a098"), .5, false)
	var u := w / 2 if su < 0 else su; k.block(h.at(w / 2, -.2, top - .65), Vector3(w * .97, 1.0, .16), "enamel", c(band), .5, false); k.block(h.at(u, -.24, top - .6), Vector3(2.15, 1.7, .2), "enamel", c("#3a3238"), .5, false); k.panel(h.at(u, -.36, top - 1.38), 2.0, 1.58, h.yaw("f"), sign_, Color.WHITE, 1)
	h.l.lamp(h.at(u, -1.8, top - .9), "#fff0c8", 9, 2.0, "out", "shops")
static func diner(l: Level) -> void:
	var h := _start(l, "diner"); var w := 11.0; var red := h.style("checker_red", "wain_teal", "#e8e0d0", {wain = "wain_red", chole = []}); red.erase("chole"); h.title = "The Bellflower Diner"
	h.room("in", 0, w, 0, 5.0, 0, 3.0, red, "lino"); h.room("back", 0, w, 5.0, 7.5, 0, 3.0, h.style("lino", "tile_pink", "#d0e0d8"), "lino"); h.door("front", "w", 0, 5.5, 1.1, 0, ["out", "in"], "door", "#c8d8d0", {title = "The Bellflower Diner"}); h.op("w", 5.0, 9.8, 1.0, 0, 2.1); h.op("w", 5.0, 5.0, 3.4, 1.05, 1.0, false); h.door("back", "w", 7.5, 1.4, .95, 0, ["out", "back"], "door_service", "#c0c0b0", {title = "Kitchen door"}); for q: Array in [[2.5, 4.2], [8.5, 4.2]]: glass(h, "in", q[0], q[1])
	for u: float in [2.6, 4.6, 6.6]: h.P("in", "desk_counter", u, 3.5, "f")
	for i in 6: h.P("in", "stool", 1.9 + i * 1.05, 2.75, "f", {inset = .1})
	for q: Array in [[1.5, .95], [3.8, .95], [7.4, .95], [9.6, .95]]: h.P("in", "table", q[0], q[1], "l", {s = Vector3(.62, 1, .95)}); h.P("in", "chair", q[0] - .75, q[1], "r", {inset = .1}); h.P("in", "chair", q[0] + .75, q[1], "l", {inset = .1})
	h.P("in", "jukebox", 10.5, 3.6, "l"); h.P("in", "vending", .5, 3.0, "r"); h.hang("in", "b", 1.4, 1.5, 1.2, .8, "sign_diner", "#ffffff", 1); h.tv("in", 8.4, 4.75, "f", "tv_news", "tv_set", {y = 0.0}); for u: float in [2.4, 5.5, 8.6]: h.bulb("in", u, 2.2, "#ffd8a0", 7.5, 1.15)
	for q: Array in [["stove", 3.6], ["stove", 4.4], ["sink", 5.6], ["fridge", 7.0], ["fridge", 7.8]]: h.P("back", q[0], q[1], 7.05, "f")
	h.bulb("back", 4.6, 6.2, "#fff0d0", 7, 1.6, "tube_light"); shell(h, w, 7.5, 4.2, "brick_white", "#f0e8e0", "sign_diner", "#8a3a34")
	h.mark("in", 5.5, 1.6, "in"); h.mark("till", 5.6, 4.35, "in"); h.mark("grill", 4.0, 6.2, "back"); h.mark("counter", 3.0, 2.2, "in"); h.mark("counter2", 5.1, 2.2, "in"); for i in 4: h.mark("t%d" % (i + 1), [1.5, 3.8, 7.4, 9.6][i], 1.9, "in")
	h.mark("juke", 9.7, 3.5, "in"); h.mark("tv", 8.4, 3.8, "in"); h.mark("till_use", 6.6, 3.2, "in"); h.mark("porch", 5.5, -1.0, "out"); h.mark("bench", 2.0, -.95, "out"); h.mark("back", 1.6, 8.7, "out"); l.marks.diner_till_use[0].y = 1.2
	var k := h.ext(); k.prop("dumpster", h.at(4.6, 8.4, -.1), 180); k.prop("trash_bag", h.at(6.2, 8.3, -.1), 0, {col = false}); k.prop("newsbox", h.at(9.9, -.5, -.1), 180); k.prop("bench", h.at(2.0, -.45, -.1), h.yaw("f"))
static func mart(l: Level) -> void:
	var h := _start(l, "mart"); var w := 11.0; h.title = "Sav-Mor"; h.room("in", 0, w, 0, 6.2, 0, 3.0, h.style("lino", "paint_mint", "#f0f0e0", {wain = "wain_red"}), "lino"); h.room("back", 0, w, 6.2, 8.4, 0, 3.0, h.style("concrete", "concrete", "#b0a8a0"), "concrete"); h.door("front", "w", 0, 7.8, 1.1, 0, ["out", "in"], "door", "#c0d0d8", {title = "Sav-Mor"}); h.door("back", "w", 6.2, 1.2, .95, 0, ["in", "back"], "door_service", "#c8c0b0", {title = "Stock room"}); h.door("rear", "w", 8.4, 9.6, .95, 0, ["out", "back"], "door_service", "#c0b8b0", {title = "Deliveries"}); glass(h, "in", 3.5, 5.4)
	h.P("in", "desk_counter", 9.6, 2.3, "l"); h.P("in", "phone_desk", 9.6, 1.8, "l", {y = 1.1, col = false}); for q: Array in [[2.0, 2.2], [2.0, 3.25], [5.0, 2.2], [5.0, 3.25]]: h.P("in", "tin_shelf", q[0], q[1] + .19, "b"); h.P("in", "tin_shelf", q[0], q[1] - .19 + .01, "f")
	for u: float in [2.6, 3.7, 4.8, 5.9]: h.P("in", "fridge", u, 5.75, "f", {c = "#d0e0e8"})
	h.P("in", "tin_shelf", .3, 4.4, "r"); h.P("in", "postcard_rack", 8.6, .6, "b"); h.P("in", "cart", 6.6, .9, "l"); h.hang("in", "r", 4.0, 1.4, .9, .65, "cork"); for u: float in [2.6, 7.8]: h.bulb("in", u, 3.0, "#f0ffe8", 9, 1.15, "tube_light")
	for q: Array in [["crate", 3.0, 7.7], ["boxes", 4.4, 7.7], ["boxes", 5.4, 7.6], ["crate", 6.6, 7.7]]: h.P("back", q[0], q[1], q[2])
	h.bulb("back", 5.5, 7.2, "#ffd8a0", 6, 1.2); shell(h, w, 8.4, 4.2, "brick", "#e8d8d0", "sign_mart", "#3a5a48", 7.8)
	h.mark("in", 7.8, 1.6, "in"); h.mark("till", 10.3, 2.4, "in"); h.mark("till_use", 8.8, 2.3, "in"); l.marks.mart_till_use[0].y = 1.2; h.mark("queue", 8.5, 3.2, "in"); h.mark("aisle1", 2.4, 1.35, "in"); h.mark("aisle2", 4.8, 4.35, "in"); h.mark("aisle3", 3.4, 2.75, "in"); h.mark("fridges", 4.2, 4.9, "in"); h.mark("stock", 8.0, 7.3, "back"); h.mark("board", 10.5, 4.6, "in"); h.mark("porch", 7.8, -.8, "out"); h.mark("wait", 4.4, -.8, "out"); h.mark("back", 9.6, 9.5, "out")
	var k := h.ext(); k.prop("newsbox", h.at(6.6, -.45, -.1), 180); k.prop("cart", h.at(1.0, -.6, -.1), 90); k.prop("cart", h.at(1.0, -1.05 + .75, -.1), 90, {col = false}) if false else null; k.prop("crate", h.at(2.4, -.5, -.1), 0, {s = .6}); k.prop("flower_pot", h.at(2.4, -.5, .4), 0, {col = false}); k.prop("flower_pot", h.at(3.2, -.45, -.1), 0, {col = false})
static func suds(l: Level) -> void:
	var h := _start(l, "suds"); var w := 10.0; h.title = "Suds"; h.room("in", 0, w, 0, 7.8, 0, 3.0, h.style("vinyl_hex", "paint_mint", "#e0f0f0", {wain = "wain_teal"}), "lino"); h.door("front", "w", 0, 2.2, 1.1, 0, ["out", "in"], "door", "#a8d0d0", {title = "Suds"}); h.door("rear", "w", 7.8, 8.6, .95, 0, ["out", "in"], "door_service", "#a8b8b0", {title = "Yard"}); glass(h, "in", 6.4, 5.4)
	for i in 6: h.P("in", "washer", 1.0 + i * .74, 7.35, "f"); h.P("in", "washer", 9.6, 1.6 + i * .74, "l", {c = "#e8e0c0"})
	for i in 4: h.P("in", "washer", 3.6 + i * .74, 3.9, "f"); h.P("in", "washer", 3.6 + i * .74, 4.62, "b", {c = "#c8e0d8"})
	for u: float in [4.6, 6.4, 8.0]: h.P("in", "chair", u, .8, "f", {inset = .1})
	h.P("in", "vending", .5, 3.2, "r"); h.P("in", "table", 1.3, 5.2, "r", {s = Vector3(.9, 1, .8)}); h.tv("in", .5, 1.6, "r", "tv_card", "tv_set"); h.hang("in", "l", 4.4, 1.4, .9, .65, "sign_missing"); for q: Array in [[3.0, 2.2], [7.0, 2.2], [5.0, 6.0]]: h.bulb("in", q[0], q[1], "#d8fff0", 7.5, 1.1, "tube_light")
	shell(h, w, 7.8, 4.2, "brick_tan", "#e8e8e0", "sign_suds", "#2f6f6c", 2.4); h.mark("in", 2.2, 1.6, "in"); h.mark("wash1", 2.6, 6.55, "in"); h.mark("wash2", 4.6, 3.2, "in"); h.mark("wash3", 8.8, 4.4, "in"); h.mark("sit", 5.5, 1.5, "in"); h.mark("fold", 2.2, 5.2, "in"); h.mark("porch", 2.2, -.8, "out"); h.mark("wait", 6.4, -.9, "out"); h.mark("back", 8.6, 9.0, "out"); h.mark("lint", 6.6, 5.4, "in")
	h.ext().prop("bench", h.at(6.4, -.4, -.1), h.yaw("f")); h.ext().prop("trash_can", h.at(9.2, -.4, -.1), 0)
