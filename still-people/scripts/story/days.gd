class_name Days
extends RefCounted
## What a person does with a day. Each morning a day is drawn up from their job, whether they are on or off, what they are fond of and
## who they call on, so no two days are quite the same and nobody needs to be watching for any of it to happen.
##
## A day is written "hour place:doing/holding*seconds place:doing | hour ...". ".porch" is at home, "@porch" is at a friend's, "~" goes
## round the places once, in order, instead of drifting between them. +bag comes away with shopping, +dog takes the dog, +run hurries.
const IN := ".hall:tend .sit:sit*50 .stand:peer"
const ZZ := ".hall:zz"
const SHOP := "~mart_in:peer*4 mart_aisle%d:peer*14 mart_aisle%d:tend*14 mart_queue:peer*8 mart_till_use:talk*9 mart_porch:peer*4"
const LOOPS := {alder = "alder_w alder_m alder_e orchard_e orchard_n", birch = "birch_e birch_w mill_n alder_w alder_e", orchard = "court_n court_s orchard_e orchard_w", commons = "com_n com_s corner_w orchard_n", jubilee = "jub_s jub_n birch_e pin_w", channel = "chan_w chan_e jub_n", out = "quarry_w quarry_n mill_n"}
const BENCH := {alder = "seat_alder", birch = "seat_birch", orchard = "seat_orch", commons = "seat_com", jubilee = "seat_jub", channel = "seat_chan", out = "seat_alder"}
const SPOT := {alder = ["alder_m", "alder_sw", "alder_e"], birch = ["birch_m", "birch_w", "birch_e"], orchard = ["orchard_e", "court_n", "orchard_s"], commons = ["com_n", "com_s", "com_picnic"], jubilee = ["jub_m", "pin_w", "jub_s"], channel = ["chan_w"], out = ["quarry_w"]}
const HOOPS := ["n2_side", "b3_car", "b7_side", "b15_side", "c4_car"]
## from, to, the work itself, and the dinner break
const WORK := {
	bank = [8.6, 17.0, "bank_hall:write*70 bank_stand:talk*40 bank_in:peer*12"], till = [7.6, 14.6, "mart_till:tend*80 mart_aisle1:tend*20 mart_till:peer*60"], till2 = [14.2, 21.4, "mart_till:tend*80 mart_aisle3:tend*20 mart_till:peer*50"],
	press = [8.8, 17.2, "press_stand:write*60 press_hall:peer*20 press_sit:write*40"], press2 = [9.4, 17.6, "press_hall:write*40 diner_counter2:talk*30 alder_m:talk/w_book*30 hall_step:talk/w_book*25 jub_m:talk/w_book*30 com_s:talk/w_book*30"],
	garage = [8.0, 17.4, "auto_hall:hammer*50 auto_lawn:wash/w_cloth*25 auto_stand:tend*40 auto_step:drink/w_mug*18 auto_porch:peer*12"], waitress = [6.4, 14.4, "diner_in:tend*14 diner_t1:talk*12 diner_counter:tend*20 diner_t3:talk*12 diner_till:write*20 diner_porch:sweep/w_broom*18"], cook = [6.2, 14.8, "diner_grill:tend/w_spat*90 diner_back:peer*16"],
	pizza = [10.8, 21.6, "pizza_stand:tend*60 pizza_hall:tend*40 pizza_in:talk*14 pizza_step:peer*14"], arcade = [11.6, 22.2, "arcade_stand:tend*40 arcade_hall:hammer*30 arcade_in:peer*14 arcade_porch:peer*16"], suds = [7.4, 14.2, "suds_in:peer*20 suds_fold:tend*50 suds_lint:tend*20 suds_porch:sweep/w_broom*20"], suds2 = [14.0, 21.0, "suds_fold:tend*60 suds_wash2:tend*30 suds_porch:peer*20"],
	tv = [9.0, 18.6, "tv_hall:talk*30 tv_stand:write*50 tv_porch:drink/w_mug*20 tv_sit:peer*30"], thrift = [9.6, 17.6, "flats_stand:tend*50 flats_hall:tend*30 flats_porch:sweep/w_broom*20 flats_in:peer*12"], video = [10.6, 20.4, "video_stand:write*50 video_hall:tend*40 video_porch:peer*16"], wire = [8.6, 17.0, "wire_stand:phone*50 wire_hall:write*50 wire_porch:drink/w_mug*18"],
	council = [9.0, 16.4, "hall_t0:write*60 hall_stand:phone*40 hall_porch:peer*14"], hallkeeper = [14.0, 21.8, "hall_t1:tend*20 hall_t3:tend*20 hall_t5:tend*20 hall_porch:sweep/w_broom*24 hall_stand:peer*20"], loader = [8.2, 16.0, "~move_truck:tend*5 b10_step:peer*4 move_truck:tend*5 b10_step:drink/w_mug*10"],
	janitor = [7.8, 15.6, "apt1_porch:sweep/w_broom*40 apt2_step:sweep/w_broom*40 apt3_porch:sweep/w_broom*30 com_s:sweep/w_rake*30 apt1_side:hammer*30"], sweeper = [6.6, 13.0, "jub_s:sweep/w_broom*24 jub_m:sweep/w_broom*24 jub_n:sweep/w_broom*24 chan_w:sweep/w_broom*24 pin_w:sweep/w_broom*24 pin_e:sweep/w_broom*24"], papers = [6.2, 13.4, "jub_m:cheer/w_news*14 jub_m:peer/w_news*50"],
	substation = [8.0, 14.0, "sub_gate:hammer*50 sub_gate:write*30 chan_n:peer*20"], scrap = [8.4, 16.0, "scrap:tend*40 hut_step:hammer*40 quarry_n:peer*14 mill_side:tend*30 w1_yard:tend*30"], scrap2 = [10.0, 23.4, "hut_porch:peer*40 scrap:tend*40 mill_yard:peer*30 depot_side:tend*30 quarry_w:peer*20"], woods = [6.6, 14.0, "quarry_n:garden*40 quarry_w:garden*40 mill_yard2:peer*30 gone_lawn:garden*30 w3_yard2:garden*40"],
	student = [10.4, 17.0, "$bench:sit*90 diner_t4:write*60 com_picnic:talk/w_book*40 seat_jub:sit*60 hall_t2:write*40"], chess = [9.4, 17.6, "com_picnic:write*90 com_picnic:peer*40 seat_com:sit*60"], busker = [11.0, 21.0, "jub_m:strum/w_guitar*90 pin_w:strum/w_guitar*90 diner_bench:peer*20 suds_wait:strum/w_guitar*60"], bus = [6.4, 18.0, "~dawn_bus:peer*20 lot_phone:phone*20 dawn_bus:drink/w_mug*40"], clinic = [7.6, 16.4, "dawn_bus:away"]}
const NIGHT := {guard = [21.4, 5.6, "depot_porch:peer/w_torch*40 depot_step:peer/w_torch*30 depot_stand:peer*40 mill_s:peer/w_torch*30"], cleaner = [18.4, 23.6, "bank_hall:sweep/w_broom*50 press_hall:sweep/w_broom*50 wire_hall:sweep/w_broom*50"], watcher = [20.8, 3.0, ".yard:peer*60 quarry_n:peer/w_torch*60 birch_w:peer*40 .lawn:write/w_book*50"]}
const LOVE := {car = [".car:wash/w_cloth*90 .lawn:peer*15", ".car:wash/w_cloth*60 .step:drink/w_mug*40"], garden = [".lawn:garden*60 .lawn:water/w_can*40", ".lawn:garden*50 .side:water/w_can*30", ".lawn:sweep/w_rake*70 .step:peer*20", ".yard:garden*50 .lawn:water/w_can*50"], porch = [".porch:peer/w_mug*30 .porch:drink/w_mug*60", ".porch:read/w_news*70 .step:sweep/w_broom*30"], laundry = [".yard:tend*50 .yard2:tend*50", ".lawn:sweep/w_rake*60 .step:sweep/w_broom*30"], fix = [".side:hammer*40 .lawn:hammer*40", ".lawn:hammer*50 .step:tend*30"], bench = ["$bench:sit*90"], grill = [".yard:tend/w_spat*60", ".porch:drink/w_mug*60 .lawn:peer*20"], wash = ["com_wash:tend*70 $bench:sit*60"], hoop = [".side:hoop/w_hoopball*60"]}
## supper is not all eaten indoors; the hour before dark belongs to the front step
const EVE := [IN, ".porch:drink/w_mug*90 .step:peer*30", ".step:peer*50 .lawn:sweep/w_rake*50", ".porch:read/w_news*90", ".mail:read/w_post*20 .lawn:water/w_can*50 .porch:peer*40"]
static func rnd(id: String, day: int) -> RandomNumberGenerator: var r := RandomNumberGenerator.new(); r.seed = ("%s/%d" % [id, day]).hash(); return r
const PAIRS := ["pizza", "video", "arcade", "suds", "garage"] # somebody has to open up
static func off(d: Dictionary, day: int) -> bool:
	if not _off(d, day): return false
	if d.job in PAIRS: for id: String in Locals.all(): var o: Dictionary = Locals.all()[id]; if o.job == d.job: return o.id != d.id or Locals.all().values().any(func(x: Dictionary) -> bool: return x.job == d.job and not _off(x, day))
	return true
static func _off(d: Dictionary, day: int) -> bool: # the weekend moves about: somebody has to mind the shop
	var wk := posmod(day, 7); if d.job in ["bank", "press", "council", "wire", "clinic", "loader", "mail", "kid", "teen"]: return wk >= 5
	var k: int = absi((d.id as String).hash()) % 7; return wk == k or wk == (k + 3) % 7
static func district(d: Dictionary) -> String: return Plan.district(Plan.frame(d.home).origin) if Plan.LOTS.has(d.home) else "out"
static func plan(id: String, day: int, marks: Dictionary, d: Dictionary = Locals.all()[id]) -> Array:
	var r := rnd(id, day); var free := off(d, day); var dis := district(d); var o: Array = [] # [hour, text]
	var love: String = d.get("love", ""); if love == "car" and not marks.has(d.home + "_car"): love = "fix"
	var fond := func() -> String: return LOVE[love][r.randi() % LOVE[love].size()] if love != "" else (LOVE[["garden", "porch", "garden", "fix"][r.randi() % 4]][0] if not (d.home as String).begins_with("apt") else ["$bench:sit*80", "com_wash:tend*50 .porch:peer*40", ".step:peer*50 com_picnic:talk*50"][r.randi() % 3])
	var spot := func() -> String: return SPOT[dis][r.randi() % SPOT[dis].size()] + ":talk*80"
	var shop := func() -> String: return SHOP % [1 + r.randi() % 3, 1 + r.randi() % 3] + " +bag"
	var visit := func() -> String: return "@porch:talk*150" if d.friend != "" else spot.call()
	var loop := func() -> String:
		var L := (LOOPS[dis] as String).split(" "); var s := r.randi() % L.size(); var a := "~"; for i in L.size(): a += L[(s + i) % L.size()] + ":peer*%d " % (r.randi() % 5 + 1)
		return a + "+dog"
	var fun := func() -> String: return [spot.call(), "diner_t%d:sit*200" % (1 + r.randi() % 4), "~pizza_in:peer*30 seat_pin:sit*120", "hall_t%d:talk*150" % (r.randi() % 6), "j_l%d:row*20 j_l%d:cheer*12 j_score:talk*30" % [1 + r.randi() % 2, 3 + r.randi() % 2], "video_porch:peer*20 seat_jub:sit*90", visit.call()][r.randi() % 7]
	var wake := 5.9 + r.randf() * 1.3; var bed := 22.0 + r.randf() * 1.6
	match d.job:
		"kid":
			o = [[6.8, IN]]; bed = 20.4 + r.randf() * .7
			var play := func() -> String: return ["play1:cheer*20 play2:peer*20 seat_play:sit*30", HOOPS[r.randi() % HOOPS.size()] + ":hoop/w_hoopball*60", ".yard:cheer*20 .yard2:peer*20 .lawn:peer*20", "@lawn:cheer*20 @yard:peer*30", "~swing:peer*30 play2:cheer*30", "arcade_in:row*60 arcade_porch:peer*20"][r.randi() % 6]
			if free: o += [[9.0 + r.randf(), play.call()], [12.2, IN], [13.2 + r.randf() * .5, play.call()], [15.6, play.call()], [17.9, IN]]
			else: o += [[7.4 + r.randf() * .2, "orchard_w:away"], [14.9 + r.randf() * .3, play.call()], [16.4 + r.randf() * .4, play.call()], [18.0, IN]]
			if r.randf() < .5: o.append([18.9, ".lawn:cheer*20 .yard:peer*30"]); o.append([19.8, IN])
		"teen":
			o = [[7.0, IN]]; bed = 23.0 + r.randf(); var hang := func() -> String: return ["arcade_in:row*50 arcade_porch:talk*50", "seat_jub:sit*60 jub_s:talk*60", "com_picnic:talk*80 com_s:hoop/w_hoopball*50", "mill_step:peer*60 quarry_w:talk*30", "seat_pin:sit*80 pizza_in:peer*30", "suds_wait:talk*50 lot_phone:phone*40"][r.randi() % 6]
			if free: o += [[11.0 + r.randf(), hang.call()], [15.0, hang.call()], [18.2, IN], [19.4, hang.call()]]
			else: o += [[7.6, "orchard_w:away"], [15.0 + r.randf() * .4, hang.call()], [18.0, IN], [19.3 + r.randf() * .6, hang.call()]]
			o.append([21.8, IN])
		"still": # the same day, to the minute, and always at the same time as each other
			wake = 6.0; bed = 22.0; o = [[6, ".hall:peer .stand:peer*300"], [8, ".porch:peer*400"], [9, ".lawn:water/w_can*400"], [11, ".stand:peer*400"], [13, ".mail:peer*300"], [14, ".lawn:peer*500"], [16, ".sit:sit*400"], [18, ".porch:peer*400"], [20, ".stand:peer*400"]]
		"mail":
			o = [[6.2, IN]]; if free: o += [[9.5, fond.call()], [11.5, shop.call()], [14, visit.call()], [17, IN]]
			else:
				var M: Array = marks.keys().filter(func(m: String) -> bool: return m.ends_with("_mail")); M.sort_custom(func(a: String, b: String) -> bool: return _round(marks[a][0]) < _round(marks[b][0])); var a := "~"; for m: String in M: a += m + ":read/w_post*4 "
				o += [[7.4, a], [15.6, "diner_counter:talk*120"], [16.6, IN]]
		"painter":
			o = [[6.4, IN]]; if free: o += [[10, fond.call()], [13, shop.call()], [15.5, visit.call()], [18, IN]]
			else: var H := ["s1", "b4", "b11", "s6", "w2", "b14", "b12", "n1"]; var q: String = H[posmod(day, H.size())]; o += [[7.8, "%s_lawn:wash/w_cloth*60 %s_side:wash/w_cloth*60 %s_step:drink/w_mug*20" % [q, q, q]], [12, "diner_t2:sit*200"], [13, "%s_side:wash/w_cloth*60 %s_lawn:wash/w_cloth*60" % [q, q]], [17.4, shop.call()], [18.8, IN]]
		"dogwalk": o = [[wake, IN], [wake + 1.1, loop.call()], [9.8, fond.call()], [11.4, shop.call()], [12.8, loop.call()], [14.6, visit.call()], [16.8, loop.call()], [18.4, IN], [19.4 + r.randf() * .4, ".porch:peer*60" if r.randf() < .5 else fun.call()], [21.4, IN]]
		"runner": o = [[5.8, IN], [6.4, loop.call() + " +run"], [8.0, ".step:drink/w_mug*60"], [9.4, "suds_porch:talk*40 suds_wait:sit*60"], [12, IN], [13.6, visit.call()], [15.6, loop.call() + " +run"], [17.4, IN], [19.4, ".porch:drink/w_mug*90"], [20.8, IN]]
		"retired", "home", "leisure", "idle":
			o = [[wake, IN], [wake + 1.2, [".mail:read/w_news*20 .porch:drink/w_mug*70", ".step:sweep/w_broom*40 .mail:read/w_post*20", ".porch:read/w_news*80"][r.randi() % 3]], [9.0 + r.randf() * .6, fond.call()], [10.9 + r.randf() * .7, shop.call() if r.randf() < .55 else spot.call() if d.job != "leisure" else "jub_m:talk*40 flats_in:peer*40 diner_t1:sit*120"], [12.7 + r.randf() * .4, IN if r.randf() < .6 else "diner_t%d:sit*200" % (1 + r.randi() % 4)], [13.9 + r.randf() * .6, visit.call() if r.randf() < .6 else fond.call()], [15.7 + r.randf() * .5, fond.call() if r.randf() < .7 else spot.call()], [16.9 + r.randf() * .4, EVE[r.randi() % EVE.size()]], [18.1 + r.randf() * .4, IN], [19.0 + r.randf() * .7, [".porch:drink/w_mug*90", ".porch:peer*60 .step:peer*30", "@porch:talk*150" if d.friend != "" else ".porch:peer*60", fun.call()][r.randi() % 4]], [21.0 + r.randf() * .6, IN]]
			if d.job == "idle": o[2] = [8.6, ".porch:drink/w_mug*90 .step:peer*40"]; o[5] = [13.6, ".porch:peer*90 .lawn:peer*30"]
		_:
			var W: Array = WORK.get(d.job, []); if d.job in ["till", "till2"]: # one of the two is always on; if the other has the day off it is a long one
				var mate: Dictionary = Locals.all().renee if d.job == "till2" else Locals.all().luz; if off(mate, day) and (not free or d.job == "till"): free = false; W = [WORK.till[0], WORK.till2[1], W[2]]
			var N: Array = NIGHT.get(d.job, [])
			if N.size() and not free: bed = 8.0 if N[1] < 12 else 23.9; o = [[0.0, ""], [15.2, IN], [16.0 + r.randf() * .5, shop.call() if r.randf() < .5 else ".porch:drink/w_mug*90 .step:peer*30"], [17.6, IN], [N[0], N[2]]]
			elif N.size() or free: o = [[wake + .8, IN], [9.4 + r.randf(), fond.call()], [11.2 + r.randf() * .5, shop.call()], [13.0, IN], [14.2 + r.randf() * .5, visit.call() if r.randf() < .6 else fun.call()], [16.4, fond.call()], [17.3, EVE[r.randi() % EVE.size()]], [18.4, IN], [19.4, fun.call()], [21.2, IN]]
			else:
				wake = minf(wake, float(W[0]) - .9); o = [[wake, IN], [float(W[0]) - .45 + r.randf() * .2, W[2]]]; var mid := 12.0 + r.randf() * .9
				if float(W[1]) > 15 and float(W[0]) < 10 and d.job not in ["bus", "clinic"]: o += [[mid, ["diner_t%d:sit*160" % (1 + r.randi() % 4), "seat_jub:sit*120", "seat_chan:sit*120", "~pizza_in:peer*20 seat_pin:sit*120"][r.randi() % 4]], [mid + .9, W[2]]]
				if float(W[0]) > 9.5: o.insert(1, [8.4, fond.call()])
				if float(W[1]) < 18: o += [[float(W[1]), [shop.call(), "", spot.call()][r.randi() % 3]], [float(W[1]) + .8, EVE[r.randi() % EVE.size()]], [float(W[1]) + 1.9, IN], [19.8 + r.randf() * .5, [fun.call(), ".porch:peer*90", visit.call()][r.randi() % 3]], [21.3, IN]]
				else: o.append([float(W[1]), IN]); bed = maxf(bed, float(W[1]) + 1.0)
				if d.job == "bus": o = [[5.6, IN], [6.3, W[2]], [8.4, "dawn_bus:away"], [12.2, W[2]], [13.0, "dawn_bus:away"], [17.6, "diner_counter:talk*60"], [18.8, IN]]
	if bed > 12: o.append([bed, ZZ])
	else: o[0] = [5.0, "" if d.job != "guard" else NIGHT.guard[2]]; o.insert(1, [bed - 2.0, IN]); o.insert(2, [bed, ZZ])
	for q: Array in o: if q[1] == IN or q[1] == ZZ: q[1] = home(id, d, day, q[1] == ZZ, marks)
	return stops(d, o, marks, dis, r)
## being at home: everybody at something, and not everybody at the same thing
static func home(id: String, d: Dictionary, day: int, zz: bool, marks: Dictionary) -> String:
	if Storeys.OF.has(id): return _flat(Storeys.OF[id], id, d, day, zz, marks)
	if not marks.has(d.home + "_cook"): return ZZ if zz else IN
	var H = Locals.house(d.home); var i = H.find(id); var kid: bool = d.age < 19
	if zz: var up = H.filter(func(o: String) -> bool: return Locals.all()[o].age >= 19); var two: bool = marks.has(d.home + "_bed1") and (kid or up.find(id) > 0 and id == "opal" or up.find(id) > 1); return ".bed1:zz" if two else ".bed0:zz"
	var eat := ".eat%d:sit*140" % (i % (3 if marks.has(d.home + "_eat2") else 2)); var A := [eat, ".sit:sit*120", ".dress:tend*30", ".sit:sit*90", ".sink:tend*25"] if kid else [".cook:tend*60", eat, ".sit:sit*170", ".stand:drink/w_mug*35", ".dress:tend*30", ".sink:wash/w_cloth*40"]
	var o := ""; for k in A.size(): o += A[(k + i * 2 + day) % A.size()] + " "
	return o.strip_edges()
## the same, behind a numbered door
static func _flat(k: String, id: String, d: Dictionary, day: int, zz: bool, marks: Dictionary) -> String:
	var H := Locals.house(d.home).filter(func(o: String) -> bool: return Storeys.OF.get(o, "") == k); var i := H.find(id); if zz: return ".%s_bed%d:zz" % [k, 1 if i > 0 and marks.has("%s_%s_bed1" % [d.home, k]) else 0]
	var A := [".%s_cook:tend*60", ".%s_eat" + str(i % 2) + ":sit*140", ".%s_sit:sit*170", ".%s_stand:drink/w_mug*35", ".%s_dress:tend*30", ".%s_sink:wash/w_cloth*40"]; var o := ""; for j in A.size(): o += A[(j + i * 2 + day) % A.size()] % k + " "
	return o.strip_edges()
static func _round(p: Vector3) -> float: # the order a postman would do it in: Alder out and back, Birch, then down to Orchard
	if p.z < -30: return 1000.0 + p.x
	if p.z < 30: return (0.0 + p.x if p.z < 0 else 500.0 - p.x) if p.x > -68 else 900.0 - p.x
	return 2000.0 - p.x
## text into places: [{h, sp = [[mark, clip, prop, seconds]], once, bag, dog, run, away, zz}]
static func stops(d: Dictionary, L: Array, marks: Dictionary, dis: String, r: RandomNumberGenerator) -> Array:
	var o := []; for q: Array in L:
		if q[1] == "": continue
		var S := {h = snappedf(q[0], .01), sp = [], once = false, bag = false, dog = false, run = false, away = false, zz = false}; var w: String = q[1]; if w.begins_with("~"): S.once = true; w = w.substr(1)
		for k: String in w.split(" ", false):
			if k.begins_with("+"): S[k.substr(1)] = true; continue
			var dur := 24.0; if "*" in k: dur = float(k.get_slice("*", 1)); k = k.get_slice("*", 0)
			var prop := ""; if "/" in k: prop = k.get_slice("/", 1); k = k.get_slice("/", 0)
			var m := k.get_slice(":", 0); var clip := k.get_slice(":", 1); if m.begins_with("."): m = d.home + "_" + m.substr(1)
			elif m.begins_with("@"): m = d.friend + "_" + m.substr(1)
			elif m == "$bench": m = BENCH[dis]
			if not marks.has(m) or m == "hut_side": m = d.home + "_step"
			if clip == "away": S.away = true; clip = ""
			if clip == "up": S.away = true; clip = ""
			if clip == "zz": S.zz = true; clip = "bed" if "_bed" in m else ""
			S.sp.append([m, clip, prop, dur * r.randf_range(.8, 1.3)])
		o.append(S)
	return o
