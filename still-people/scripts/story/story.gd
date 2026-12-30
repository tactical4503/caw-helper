class_name Story
extends Node
## The slice, start to finish. Stages rebuild themselves from the save, so any reload lands somewhere true.
var level: Level; var p: Player; var ui: Shell; var npcs := {}; var props: Array = []; var ring_t := 0.0; var ring_at := ""; var bus_t := -1.0; var trip_t := 0.0; var power := true; var talking := false; var bus: Dyn; var bowl_t := 0.0; var alma: NPC; var ended := false; var hint_done := {}; var busy := false; var town: Town; var out_: Breakout
func s() -> Dictionary: return Game.s
func stage() -> String: return Game.s.stage
func f(k: String) -> bool: return Game.flag(k)
func m(k: String) -> Vector3: return level.mark(k)
func mo(k: String, v: Vector3) -> Vector3: return level.mark(k) + v.rotated(Vector3.UP, level.yaw(k)) # a step away from a named place, whichever way its house was turned
func add(at: Variant, label: Variant, fn: Callable, mesh := "", o := {}) -> Usable:
	var pos: Vector3 = m(at) if at is String else at; var z: String = level.marks[at][1] if at is String else level.zone_at(pos); var u := Usable.new().setup(pos, label, fn, z, mesh, o); level.add_child(u); props.append(u); return u
func who(id: String, rec: String, mark: Variant, yaw := 0.0, kind := "res") -> NPC:
	var pos: Vector3 = m(mark) if mark is String else mark; pos.y = floorf(pos.y * 10 + .5) / 10 if mark is String and pos.y < .4 else pos.y; var n = Cast.npc(kind, id, rec, pos + Vector3(0, .05, 0), yaw + (level.yaw(mark) if mark is String else 0.0), level); level.add_child(n); npcs[id] = n; return n
func clear() -> void:
	for n: Variant in npcs.values() + props: if is_instance_valid(n): n.queue_free()
	npcs = {}; props = []; ring_at = ""; bus_t = -1; alma = null; ui.hud.boss = null; if bus: bus.queue_free(); bus = null
func go(st: String) -> void: Game.s.stage = st; Game.s.beats.append(st); setup(); Game.save()
func obj() -> String:
	match stage():
		"weller": return out_.obj()
		"office": return "Talk to June Pike at the counter."
		"call": return "The dead payphone is ringing. Answer it."
		"nine":
			var n := proofs(); return "Three houses, one number. Find proof of who lives at number nine. (%d of 3%s)" % [n, ", enough to report from any phone" if n >= 2 else ""]
		"jubilee":
			if ended: return "Leave Jubilee Lanes and report from any phone."
			if bus_t >= 0: return "Keep the lanes lit until the bus comes."
			if f("signed"): return "Bowl from the foul line, then let your Replay bowl beside you."
			if Game.count("transfers") >= 3: return "Three bundles of transfers. The mechanical board in the pin corridor wants names."
			return "Contract 01, Jubilee Lanes. The tenant will not answer the bell. Get in, and decide what answering means."
		"dawn": return "Morning. Hear what the street thinks it saw. June keeps the file."
		"free" when town and town.jobs and town.jobs.now() and not town.supper.on: return town.jobs.now().obj()
		"free": return town.supper.obj() if town and town.supper and town.supper.obj() != "" else ("June Pike, at the Address Office, has work for people without an address. There is no hurry." if not f("filed") else "" if Game.s.closed.size() else "Contract closed. The street is yours, and so is the one behind it. Any phone will know if there is work.")
	return ""
func proofs() -> int: return int(Game.has("chair")) + int(Game.has("postcard")) + int(Game.has("parcel"))

# ---------------------------------------------------------------- stage setup
func setup() -> void:
	if out_ == null: out_ = Breakout.new(); add_child(out_)
	clear(); ended = f("j_done") and stage() == "jubilee"; var st := stage(); var t: String = {weller = "night", jubilee = "night", dawn = "dawn", free = Town.phase(Game.s.hour)}.get(st, "dusk"); Game.s.time = t; if level.time != t: level.set_time(t)
	power = true; if not f("breaker_off"): pass
	level.doors.b_front.locked = not f("b_open"); level.doors.b_front.lock_text = "Locked. The garage door is stuck a foot off the ground."; level.doors.j_front.locked = st != "jubilee" or not (f("j_open") or ended); level.doors.j_alley.locked = st == "jubilee" and not f("alley_open")
	if st == "dawn" or st == "free" and f("filed"): for q in ["j_front", "j_alley"]: level.doors[q].locked = false
	for d: Door in level.doors.values(): if d.is_open(): d.target = 0
	if st != "weller": _people(st); _things(st)
	if st == "call": ring_at = "office_phone"
	if st == "jubilee": _jubilee()
	if town == null: town = Town.new(); add_child(town)
	town.setup(self); town.apply_mods(); out_.setup(self); sound(); ui.hud.objective(obj())
func wet() -> bool: return level.time == "night" and stage() != "weller" and (stage() != "free" or int(Game.s.day) % 3 == 1)
func sound() -> void: resume_music(); Sfx.loop({dusk = "amb_wind", night = "amb_rain" if wet() else "amb_wind", dawn = "amb_birds", day = "amb_birds"}[level.time], "SFX", -9); ui.rain(wet())
func _people(st: String) -> void:
	var gone: String = {vale = "vale", lester = "lester"}.get(s().flags.get("report1", ""), "") if st in ["dawn", "free"] else ""
	var j = who("june", "june", "june", PI); j.talk_label = "June Pike"; j.on_talk = june; j.routine = [{p = m("june"), yaw = PI + level.yaw("june"), clip = "write", dur = 12}, {p = mo("june", Vector3(1.6, 0, 0)), yaw = PI + level.yaw("june"), clip = "tend", dur = 6}, {p = mo("june", Vector3(-1.4, 0, -.1)), yaw = -PI / 2 + level.yaw("june"), dur = 5}]
	if st in ["office", "call", "nine", "dawn", "free"]:
		if gone != "vale":
			var v = who("vale", "vale", "a_sink", 0); v.talk_label = "Mrs Vale"; v.on_talk = vale; v.routine = [{p = m("a_sink"), yaw = PI + level.yaw("a_sink"), clip = "tend", dur = 9}, {p = m("a_liv"), yaw = PI / 2 + level.yaw("a_liv"), clip = "", dur = 7}, {p = m("a_hall"), yaw = level.yaw("a_hall"), dur = 4}, {p = m("a_bed"), yaw = PI / 2 + level.yaw("a_bed"), clip = "tend", dur = 6}]
			if st in ["dawn", "free"]: v.routine = [{p = mo("a_porch", Vector3(.8, 0, .6)), yaw = PI + level.yaw("a_porch"), clip = "peer", dur = 20}]
		if gone != "lester":
			var l = who("lester", "lester", "c_liv", 0); l.talk_label = "Lester Song"; l.on_talk = lester; l.routine = [{p = mo("c_liv", Vector3(-.4, 0, -1.2)), yaw = PI + level.yaw("c_liv"), clip = "write", dur = 9}, {p = m("c_hall"), yaw = level.yaw("c_hall"), dur = 4}, {p = m("c_lau"), yaw = PI / 2 + level.yaw("c_lau"), clip = "hammer", dur = 9}]
			if st in ["dawn", "free"]: l.routine = [{p = m("alder_m"), yaw = PI, clip = "talk", dur = 12}, {p = m("alder_e"), yaw = PI, clip = "peer", dur = 8}]
	if gone != "":
		var n = who("new", "coat_h" if gone == "vale" else "pin_h", "a_porch" if gone == "vale" else "c_porch", PI); n.title = "New tenant"; n.talk_label = "The new tenant"; n.on_talk = func(x: NPC) -> void: await talk(x, [["", "They have the right number on the door and somebody else's slippers."], ["New tenant", "We've always lived here. Ask anyone. Ask at the office. They'll have it written down by now."]])
	if st == "dawn" or st == "free" and f("filed"):
		var d = who("dot" if s().ending == "returned" else "wick", "dot" if s().ending == "returned" else "wick", Vector3(60, .1, -5.4), PI / 2); d.talk_label = d.title; d.on_talk = morning; d.routine = [{p = Vector3(60, .1, -5.3), yaw = PI / 2, clip = "talk", dur = 9}, {p = m("jub_n"), yaw = PI, clip = "peer", dur = 9}]
func _phones() -> void:
	for q: String in ["office_phone", "street_phone", "lot_phone", "a_phone", "b_phone", "c_phone"]: add(q, func() -> String: return "Answer" if ring_at == q else "Pick up the receiver", func() -> void: phone(q))
func _things(st: String) -> void:
	_phones(); add("booth", "Fitting booth: change your look", func() -> void: ui.creator(), "", {r = 1.9}); add("office_board", "Rehearse a closed contract", rehearse, "", {cond = func() -> bool: return stage() == "free" and f("filed") and not Game.rehearsal}); add("june", "", Callable(), "").on = false
	add("a_table", "Read the rental receipt", func() -> void: await words([["", "THREE FOLDING CHAIRS. Rented to number nine, October 31. The same receipt, sixteen times, sixteen years."], [People.you(), "Who sits in the third one?"]]); proof("chair"), "sheet_paper", {once = true, cond = func() -> bool: return st == "nine" and not Game.has("chair")})
	add(mo("b_bed", Vector3(-1.4, .62, 1.5)), "Take the postcards", func() -> void: await words([["", "Alder Street, 1983. Alder Street, 1991. Alder Street, tomorrow. All in your handwriting. All addressed to number nine."]]); proof("postcard"); _wake_coat(), "sheet_postcards", {once = true, r = 2.1, cond = func() -> bool: return st == "nine" and not Game.has("postcard")})
	add("c_wash", "Pick up the parcel", func() -> void: await words([["", "UNDELIVERABLE, says the stamp. It is addressed to number nine. It is warm on one side, as if someone has been sitting next to it."]]); proof("parcel"), "parcel", {once = true, cond = func() -> bool: return st == "nine" and not Game.has("parcel")})
	add("b_bench", "Take the folding rule", func() -> void: Game.give("folding"), "w_folding2", {once = true, s = .8, pitch = 90, yaw = 90, cond = func() -> bool: return not Game.has("folding")}); add("c_bedside", "Take the office mints", func() -> void: Game.setf("mints_c"); Game.give("mints", 2), "sheet_tins", {once = true, cond = func() -> bool: return not f("mints_c")}); add("a_bedside", "Take the pattern shears", func() -> void: Game.give("shears"), "w_shears", {once = true, pitch = 90, cond = func() -> bool: return not Game.has("shears")})
	add("office_bench", "Take the tuning fork", func() -> void: Game.give("fork"); hint("fork", "Hold %s to raise the fork. Tap the shot to make a noise over there. Hold the shot and let go for a bolt. %s changes the tuning." % [Cfg.label("aim"), Cfg.label("tuning")]), "w_fork", {once = true, s = 1.2, pitch = 90, yaw = 90, cond = func() -> bool: return f("receiver") and not Game.has("fork")})
	add("b_up", "", Callable()).on = false; add("b_bedside", "Press play on the recorder", tape_replay, "", {cond = func() -> bool: return st == "nine" and not f("replay")})
	add("office_wardrobe", func() -> String: return "Hang up the league coat" if s().equip == "leaguecoat" else "Wear the league coat", func() -> void: wear(), "", {cond = func() -> bool: return Game.has("leaguecoat")})
	if st == "nine" and not f("coat_dead"):
		var c = who("coat", "coat", level.old("b", Vector3(-10.6, 1.42, -17.7)), PI / 2 + level.yaw("b_bed"), "coat"); c.frozen = true; c.scripted = true; c.died.connect(func(_x: Fighter) -> void: Game.setf("coat_dead"); Game.s.points += 1; Game.tell("Skill point earned", "skill"); ui.hud.objective(obj()))
		if f("coat_awake"): _wake_coat()
	if st in ["jubilee"]:
		var w = who("watch", "watch", m("watch_home"), 0, "watch"); w.position.y = .15; w.routine = [{p = m("watch_home"), yaw = 0, clip = "peer", dur = 9}, {p = m("watch_a"), yaw = 0, clip = "peer", dur = 7}, {p = m("watch_b"), yaw = 0, clip = "peer", dur = 7}]
		var c = who("coat2", "coat", Vector3(58, .05, -8), 0, "coat"); c.routine = [{p = Vector3(60, 0, -8), dur = 4}, {p = Vector3(72, 0, -10), dur = 4, clip = "peer"}, {p = Vector3(66, 0, 5), dur = 4}]
	if st in ["dawn", "free"]: add("a_yard", "", Callable()).on = false
func proof(i: String) -> void:
	Game.give(i); var n := proofs(); Game.note({chair = "Mrs Vale rents three chairs every October. Two are for her. She never says who the third is for.", postcard = "The postcards in my old room are in my own handwriting. I don't remember writing them.", parcel = "Lester has a parcel for number nine that nobody will sign for. It was posted from the Address Office."}[i]); ui.hud.objective(obj())
	if n == 2: Game.tell("Enough to report. Any phone will do.", "receiver")

# ---------------------------------------------------------------- words
## one conversation at a time
func words(L: Array) -> void: await talk(null, L)
func talk(n: NPC, L: Array) -> void:
	if talking: return
	_hold(n); for q: Array in L: await ui.say(q[0], q[1], n)
	_free(n)
## The camera leaves your shoulder for a conversation: a close shot with the face clear of the words. Falls back to the normal view if a wall is in the way.
var cam2 := Camera3D.new(); var lit: Fighter; var lit_was := 0.0
func shot(n: Fighter, dist := 1.5) -> bool:
	if cam2.get_parent() == null: add_child(cam2); cam2.near = .05
	var h: Vector3 = n.global_position + Vector3.UP * n.model.height() * .9; var fw: Vector3 = (p.global_position - n.global_position) if n != p else n.fwd(); fw.y = 0; fw = fw.normalized() if fw.length() > .1 else n.fwd(); var sp = level.get_world_3d().direct_space_state; var best := Vector3.INF; var bl := 0.0
	for a: float in ([.32, -.32, .7, -.7, 1.1, -1.1] if n != p else [2.0, -2.0, 1.3, -1.3, .6, -.6]):
		var dir := fw.rotated(Vector3.UP, a); var q := PhysicsRayQueryParameters3D.create(h, h + dir * (dist + .25), 3); var r = sp.intersect_ray(q); var l: float = dist if r.is_empty() else h.distance_to(r.position) - .25; if l > bl + .15: bl = l; best = h + dir * l; if l >= dist - .01: break
	if bl < .75: return false
	lit = n; lit_was = n.model.rim; n.model.rim = maxf(lit_was, .2)
	cam2.global_position = best + Vector3.UP * .04; cam2.fov = 40; cam2.look_at(h, Vector3.UP); var sz: float = bl * .2; cam2.look_at(h - cam2.global_basis.x * sz - Vector3.UP * bl * .17, Vector3.UP); cam2.current = true; if n != p: p.model.visible = best.distance_to(p.global_position + Vector3.UP * 1.4) > 1.0
	return true
func unshot() -> void:
	if is_instance_valid(lit): lit.model.rim = lit_was; lit = null
	if cam2.current: p.cam.current = true; p.model.visible = true
## first sight of Alma: the lanes stop for her name
func _meet_alma() -> void:
	talking = true; p.control = false; Game.setf("met_alma"); alma.frozen = true; var was = alma.mind; Engine.time_scale = .15; shot(alma, 2.0); await ui.introduce("alma"); Engine.time_scale = 1.0; unshot(); if not is_inside_tree() or alma == null or not is_instance_valid(alma): return
	alma.frozen = false; talking = false; p.control = true; if was == "chase": ui.hud.heat = 3
func _hold(n: NPC) -> void:
	talking = true; p.control = false; if n: n.frozen = false; n.scripted = true; n.set_meta("r", n.routine); n.routine = []; n.home = n.global_position; n.home_yaw = n.look_yaw(p.global_position); n.model.set_base("talk"); n.model.look = Vector2.ZERO; shot(n)
func _free(n: NPC) -> void:
	ui.end_talk(); talking = false; p.control = true; unshot()
	if n and is_instance_valid(n): n.scripted = false; n.model.set_base(""); n.routine = n.get_meta("r", []); n.model.talking = 0
func ask(n: NPC, who_: String, line: String, opts: Array) -> int: return await ui.choose(who_, line, opts, n)
func hint(k: String, t: String) -> void: if not f("h_" + k): Game.setf("h_" + k); ui.hint(t)
func june(n: NPC) -> void:
	_hold(n); var st := stage()
	if st == "free" and not f("filed"):
		if not f("met_june"): await ui.say("June Pike", "You'll be from Weller. It's the shoes. We had it on the set this morning: nobody missing. So you're nobody, and I've a vacancy for that.", n)
		var X := town.jobs.asks("june"); var c := await ask(n, "June Pike", "There's a night's work. It starts at dusk and it goes on until it's finished.", ["I'll take it."] + X.map(func(q: Array) -> String: return q[0]) + ["Not yet."]); if c > 0 and c <= X.size(): await (X[c - 1][1] as Callable).call(); _free(n); return
		if c != 0: await ui.say("June Pike", "It'll keep. It's kept since ninety-one.", n); _free(n); return
		ui.end_talk(); await ui.fade_to(1, .6); talking = false; go("office"); await ui.fade_to(0, .6); n = npcs.june; _hold(n); st = "office"
	if st == "office":
		Game.setf("met_june"); await ui.introduce("june"); await ui.say("June Pike", "You're the relief. You look exactly like the relief. That's meant kindly.", n); await ui.say("June Pike", "Address Office rules. We don't decide who lives where. We just write it down and then it's true.", n)
		var c := await ask(n, "June Pike", "Anything you'd like to know before it rings?", ["What rings?", "I grew up on this street.", "What happened to the last relief?"])
		if c == 0: await ui.say("June Pike", "That payphone. It's been disconnected since eighty-six. It's very punctual.", n)
		elif c == 1: await ui.say("June Pike", "I know. Number nine. All three of them, as of this morning.", n); Game.setf("kin")
		else: await ui.say("June Pike", "He's still on the payroll. We just can't find which house.", n)
		await ui.say("June Pike", "Take this. It shows you the room a second late. And here's your old house key, for what it's worth.", n); Game.give("mirror"); Game.give("key"); Game.note("June Pike keeps the ledger at the Address Office. What she writes down tends to become the case."); _free(n); go("call"); return
	elif st == "call": await ui.say("June Pike", "It won't stop on my account.", n)
	elif st == "nine":
		await ui.say("June Pike", "Vale, Song, and yours. Mint door, orange door, violet door. If the violet one sticks, the garage never closed properly. You'd know that.", n); if not Game.has("fork"): await ui.say("June Pike", "And take the fork from the bench in the back. It isn't cutlery.", n)
	elif st == "jubilee":
		if ended: await ui.say("June Pike", "Don't tell me. Tell the phone. I'll only have to write it down.", n)
		else: await ui.say("June Pike", "Alma Voss ran the Thursday league. In ninety-one a bus went out and the league didn't come back. She's kept the lanes open ever since. Open's not the word. Kept.", n); await ui.say("June Pike", "She isn't a monster until you get there. Bear that in mind.", n); Game.note("Jubilee Lanes: the Thursday league left on a bus in 1991. Alma Voss never closed the scoreboard.")
	elif st in ["dawn", "free"]:
		if not f("filed"):
			Game.setf("filed"); await ui.say("June Pike", "Morning. I've had %s in. They all saw you. None of them agree." % ("three calls" if s().witnesses.size() > 1 else "one call"), n)
			for w: Dictionary in (s().witnesses as Array).slice(0, 3): await ui.say("June Pike", "%s says it was %s." % [w.who, w.look], n)
			await ui.say("June Pike", "So that's what I've put. \"%s\". It's in the ledger now. Sorry, or congratulations." % s().legend, n); _free(n); await ui.report_card(); go("free"); return
		await ui.say("June Pike", ["Quiet day. The bad kind.", "The cork board's there if you want to practise something that already happened.", "You've got a very memorable outline. Try to be careful with it."][randi() % 3], n)
	if st in ["nine", "jubilee", "free"] and not Game.rehearsal: if await ask(n, "June Pike", "Shall I write you down?", ["Save my file.", "Not now."]) == 0: ui.saved(Game.save())
	_free(n)
func st_late() -> bool: return stage() in ["dawn", "free"]
func vale(n: NPC) -> void:
	_hold(n); var c0 := int(s().flags.get("vale_n", 0)); Game.setf("vale_n", c0 + 1)
	if st_late(): await ui.say("Mrs Vale", rumour("vale"), n); _free(n); return
	if f("spooked_vale"): await ui.say("Mrs Vale", "Whatever you did out there, wipe your feet of it.", n)
	if c0 == 0:
		await ui.say("Mrs Vale", "You're late, dear. Your tea's gone cold and warm again.", n); var c := await ask(n, "Mrs Vale", "You are staying for supper.", ["I'm from the Address Office.", "Do you live here alone?", "Yes. Thank you."])
		if c == 0: await ui.say("Mrs Vale", "Number nine since nineteen sixty-two. The others are new. One of them's newer than this morning.", n)
		elif c == 1: await ui.say("Mrs Vale", "There's me and there's him. He's very quiet. He's a chair, mostly.", n); Game.setf("vale_chair")
		else: await ui.say("Mrs Vale", "Good. You always were the polite one. Which one were you?", n); Game.rep("trust", 1)
		await ui.say("Mrs Vale", "The receipt's on the table if you need it for your forms.", n); Game.note("Mrs Vale (mint door) says she has lived at number nine since 1962. She talks to someone who is not there.")
	else: await ui.say("Mrs Vale", ["He says you walk like your mother.", "Don't answer the phone in the hall. It's only me.", "If the coat's moved, tell it to sit down."][randi() % 3], n)
	_free(n)
func lester(n: NPC) -> void:
	_hold(n); var c0 := int(s().flags.get("lester_n", 0)); Game.setf("lester_n", c0 + 1)
	if st_late(): await ui.say("Lester Song", rumour("lester"), n); _free(n); return
	if c0 == 0:
		await ui.say("Lester Song", "Shut the door, shut the door. It hears the draught. You're Office? You've got Office shoes.", n); var c := await ask(n, "Lester Song", "They moved my number last night. I was in the house at the time.", ["Who moved it?", "There's a parcel for you.", "What do you listen to?"])
		if c == 0: await ui.say("Lester Song", "The Receiver. It asks who lives somewhere, and whoever you say, does. So think before you're helpful.", n); Game.setf("knows_receiver")
		elif c == 1: await ui.say("Lester Song", "Not for me. For nine. I'm nine, but I'm not that nine. It's on the machine out back. Take it, please.", n)
		else: await ui.say("Lester Song", "The bell at Jubilee. It's stopped being a bell and started being a sentence. Brass cracks it. White, it says her name.", n); Game.setf("knows_brass")
		await ui.say("Lester Song", "Here. For the payphones. Throw one and people come to see who paid. Works on everything with a face, and some without.", n); Game.give("coin", 4); Game.note("Lester Song (orange door) records the phone line at night. Brass tuning cracks shells. White tuning separates the voice from what is wearing it."); hint("coin", "%s throws a coin. Anyone who hears it goes to look." % Cfg.label("coin"))
	else: await ui.say("Lester Song", ["If you hear yourself on the line, hang up first.", "I've got forty hours of nobody. It's getting better at it.", "Shadows are honest. Look at the shadow before you hit anything."][randi() % 3], n)
	_free(n)
func morning(n: NPC) -> void:
	_hold(n)
	if n.id == "dot": await ui.say("Dot Voss", "Mum's asleep on the bus. First time since ninety-one. She keeps holding the bell rope like it's my hand.", n); await ui.say("Dot Voss", rumour("dot"), n)
	else: await ui.say("Wick", {fight = "Ten frames, no bell. It's so quiet I can hear what I've been doing.", perform = "Thursday's closed. First time I've written that. It took two goes."}.get(s().ending, "Closed Thursdays."), n); await ui.say("Wick", rumour("wick"), n)
	_free(n)
func rumour(who_: String) -> String:
	var w: Array = s().witnesses.filter(func(x: Dictionary) -> bool: return x.who != ""); var tr = Recipe.traits(s().recipe); var a: String = w[randi() % w.size()].look if w.size() else (tr[0] if tr.size() else "nobody in particular"); var e: String = {fight = "broke the bell with its bare hands", perform = "bowled a perfect game against itself", returned = "called a bus that stopped running seven years ago"}.get(s().ending, "walked about"); return {vale = "They're saying it had %s and it %s. I said that's no way to talk about family." % [a, e], lester = "I've got it on tape. %s. It %s. Then it says my name, but nicely." % [a.capitalize().substr(0, 1) + a.substr(1), e], dot = "The driver says %s waved us on. Was that you?" % a, wick = "League's telling it that %s %s. I'd have said shorter." % [a, e]}[who_]

# ---------------------------------------------------------------- phones
func phone(q: String) -> void:
	if talking: return
	ring_at = "" if ring_at == q else ring_at; _hold(null); p.turn_to(p.look_yaw(m(q)), 1, 20); p.model.play("phone"); Sfx.play("pickup_phone", m(q)); shot(p); var R := "Receiver"; var st := stage()
	if st == "call" and q == "office_phone":
		await ui.introduce("receiver")
		await ui.say(R, "Hello. Good evening. Hello. You are the relief."); await ui.say(R, "There is one number nine on Alder Street. There are three. Tell me who lives at number nine.")
		var c := await ask(null, R, "Take your time. I have already waited.", ["Which one?", "Who is this?", "I used to."])
		await ui.say(R, ["Yes.", "This is the line. You are the other end.", "Used to is a very large house."][c]); await ui.say(R, "Bring two proofs or three. Whoever you say lives there, will. Whoever you do not say, won't. Sorry.")
		Game.setf("receiver"); Game.give("receiver"); Game.note("The Receiver wants a name for number nine. Whatever I report becomes true."); _hang(); go("nine"); hint("sneak", "%s to crouch. Darkness hides you, carpet forgives you, floorboards do not. Hold %s on a door to ease it open." % [Cfg.label("crouch"), Cfg.label("interact")]); return
	elif st == "nine" and proofs() >= 2:
		await ui.say(R, "You have been reading other people's post. Thank you."); var o := ["Mrs Vale lives at number nine.", "Lester Song lives at number nine.", "I live at number nine.", "Nobody lives at number nine.", "Not yet."]; var c := await ask(null, R, "Who lives at number nine?", o)
		if c < 4:
			var k: String = ["lester", "vale", "", ""][c]; Game.s.flags["report1"] = k; Game.s.flags["said"] = ["vale", "lester", "kit", "nobody"][c]; await ui.say(R, ["Then the other one never did. Noted.", "Then the other one never did. Noted.", "Yes. We thought so too. The bed has been kept warm.", "A brave answer. The houses will have to look after themselves."][c]); Game.rep("office", [1, 1, 2, -1][c]); Game.rep("trust", [0, 0, 1, 1][c]); Game.note("I told the Receiver: " + o[c])
			await ui.say(R, "Now. Contract one. Jubilee Lanes, the end of the street. The tenant will not answer the bell. The tenant is the bell. Make it answer. How is your department."); Game.s.points += 1; _hang(); await ui.contract(); go("jubilee"); return
	elif st == "nine": await ui.say(R, "Two proofs or three. I am not particular. I am only particular.")
	elif st == "jubilee" and ended:
		await ui.say(R, "The bell has stopped. We heard it stop. Tell me what happened at Jubilee Lanes."); var tr: String = {fight = "I broke the Bell. She fell.", perform = "We played out the league. She let them go.", returned = "I called the bus back. She got on."}[s().ending]; var c := await ask(null, R, "Whatever you say will be what happened.", [tr + " (True)", "The tenant moved out years ago. (Lie)", "It was me. I'm the noise complaint. (Take the blame)"])
		Game.s.flags["report2"] = ["truth", "lie", "blame"][c]; Game.rep("office", [1, -1, 0][c]); Game.rep("trust", [0, 1, 2][c]); Game.rep("fear", [0, 0, 2][c]); await ui.say(R, ["Thank you. It is filed.", "Then she did. How kind of the past to change for you.", "Then the street will need something to call you."][c]); s().legend = Game.legend(); if not s().aliases.has(s().legend): s().aliases.append(s().legend)
		Game.note("I closed Contract 01. The street has started calling me %s." % s().legend); _hang(); await ui.night_card(); if f("from_weller"): s().day += 1; s().hour = 7.0
		go("dawn"); p.place(m("spawn"), PI); return
	elif st == "jubilee": await ui.say(R, "She keeps the league coat in the lockers, the tickets in three places, and her voice in the office. How you use them is your department.")
	elif stage() in ["dawn", "free"] and not Game.rehearsal: await town.phone(q)
	else: await ui.say(R, ["You have reached you. Leave a message.", "The line is open. The line is always open.", "Nothing has happened yet today."][randi() % 3]); if not Game.rehearsal: ui.saved(Game.save())
	_hang()
func _hang() -> void:
	if not is_inside_tree(): return
	p.model.stop(); Sfx.play("hangup", p.chest()); _free(null)
func tape_replay() -> void:
	await words([["", "The reel turns. Footsteps. A door. Someone breathing in time with you."], ["You, on tape", "Is this on? I'm going to walk to the window and back. If you hear me do it twice, don't be polite. Run."]]); Game.setf("replay"); Game.learn("replay"); Sfx.play("replay"); Game.note("The recorder keeps my last three seconds. If I let them out, they walk around without me."); hint("replay", "%s releases a Replay: your last three seconds, walking, making noise, and fighting without you." % Book.key("replay"))
func _wake_coat() -> void:
	if not npcs.has("coat") or not is_instance_valid(npcs.coat) or npcs.coat.dead: return
	Game.setf("coat_awake"); var c: NPC = npcs.coat; c.frozen = false; c.scripted = false; c.susp = .7; c.last_seen = m("b_bed"); c.set_mind("search"); c.goal = m("b_bed"); c.say("I live here too.", 3); Sfx.play("sting"); ui.hud.objective("The coat on the landing has got up. Fight it, hide from it, or leave it the house."); hint("fight", "%s light, %s heavy (hold to charge), %s guard: raise it just before a hit to parry. %s steps away." % [Cfg.label("light"), Cfg.label("heavy"), Cfg.label("block"), Cfg.label("jump")])

# ---------------------------------------------------------------- Contract 01
func _jubilee() -> void:
	if ended:
		if s().ending != "fight": var a = who("alma", "alma", m("j_foul") if s().ending == "perform" else Vector3(72, .05, 2), 0); a.talk_label = "Alma Voss"; a.on_talk = func(x: NPC) -> void: await talk(x, [["Alma Voss", {perform = "Two of you, and neither one late. That's a league.", returned = "She kept the tickets. All that time. I had the lights on for the wrong people."}.get(s().ending, "")]])
		return
	alma = who("alma", "bell", "j_alma", PI / 2, "alma"); alma.guard_zone = ["j_hall", "j_lobby", "j_bar", "j_shoe"]; alma.calm_group = "league"; ui.hud.boss = alma; alma.died.connect(func(_x: Fighter) -> void: finish("fight")); alma.on_white = _white; var A := [Vector3(98, 0, -7), Vector3(92, 0, -7), Vector3(87.4, 0, -2), Vector3(87.4, 0, 4), Vector3(92, 0, 7), Vector3(100, 0, 7)]; alma.routine = []; for i in A.size(): alma.routine.append({p = A[i], yaw = PI / 2 if i > 1 and i < 4 else -PI / 2, clip = "tend" if i % 2 else "", dur = 4.0})
	if f("tape_heard"): alma.model.set_recipe(Cast.get_("alma"))
	var w = who("wick", "wick", "j_wick", -PI / 2); w.talk_label = "Wick, scorekeeper"; w.on_talk = wick; w.routine = [{p = m("j_wick"), yaw = -PI / 2 + level.yaw("j_wick"), clip = "write", dur = 30}]
	var d = who("dot", "dot", "j_dot", PI / 2); d.talk_label = "Woman in a yellow raincoat"; d.on_talk = dot; d.routine = [{p = m("j_dot"), yaw = PI / 2 + level.yaw("j_dot"), clip = "peer", dur = 10}, {p = m("j_dotgo"), yaw = PI / 2 + level.yaw("j_dotgo"), dur = 8}]
	for q: Array in [["pin1", [[107.4, -6], [107.4, 6], [107.4, 11]]], ["pin2", [[99, -10.6], [94, -10.2], [106, -10.4]]], ["pin3", [[90.4, -9.4], [84.2, -9.2], [87.5, -7]]]]: var n = who(q[0], "pin", Vector3(q[1][0][0], .05, q[1][0][1]), 0, "pin"); n.calm_group = "league"; for r: Array in q[1]: n.routine.append({p = Vector3(r[0], 0, r[1]), clip = ["peer", "tend", ""][randi() % 3], dur = randf_range(3, 6)})
	for i in 3: var tk: String = ["j_t1", "j_t2", "j_t3"][i]; add(tk, "Take the bus transfers", func() -> void: Game.setf(tk); Game.give("transfers"); ui.hud.objective(obj()); if Game.count("transfers") == 1: Game.note("Bus transfers, October 1991. Ten names, three bundles. They were printed and never handed out."), "sheet_paper", {once = true, s = 1.2, tint = "#f0c890", cond = func() -> bool: return not f(tk)})
	add("j_coat", "Take a league coat", func() -> void: Game.give("leaguecoat"); wear(); hint("coat", "In the league coat the staff see the league. Don't fight, and don't be caught in the back rooms."), "", {once = true, cond = func() -> bool: return not Game.has("leaguecoat")}); add("j_tape", "Play the reel: A. VOSS, UNCUT", tape_alma, "tape_deck", {cond = func() -> bool: return not f("tape_heard")}); add("j_board", "Set the names on the mechanical board", board, "", {cond = func() -> bool: return Game.count("transfers") >= 3 and bus_t < 0 and not ended, r = 2.2})
	add("j_breaker", func() -> String: return "Reset the breaker" if not power else "Cut the lights", breaker, "", {r = 1.9, cond = func() -> bool: return not (power and bus_t >= 0)}); add("j_foul", "Bowl", bowl, "ball", {r = 1.6, dy = .82, s = 1.0, cond = func() -> bool: return f("signed") and not ended and p.state == "move"}); add("j_desk", "Take the lane wrench", func() -> void: Game.give("wrench"), "w_wrench", {once = true, pitch = 90, cond = func() -> bool: return not Game.has("wrench")}); add("j_pin2", "Take a league pin", func() -> void: Game.give("pin"), "w_pin", {once = true, cond = func() -> bool: return not Game.has("pin")})
	add("j_window", "The locker room window is loose. (%s climbs)" % Cfg.label("jump"), func() -> void: hint("mantle", "%s near a ledge climbs it." % Cfg.label("jump")), "", {r = 1.6})
func wear() -> void: s().equip = "" if s().equip == "leaguecoat" else "leaguecoat"; p.apply_look(); Sfx.play("cloth"); Game.changed.emit()
func tape_alma() -> void:
	await words([["Alma, on tape", "This is Alma Voss, Jubilee Lanes, for the station. The Thursday league left on the nine-forty. My daughter had their transfers. She forgot to hand them out."], ["Alma, on tape", "So they couldn't get back on. That's all. Nobody vanished. They had no ticket home. I told her it was all right. Please leave that part in."], ["", "The station did not leave that part in."]]); Game.setf("tape_heard"); Game.give("tape"); Game.note("The uncut reel. Dot forgot to hand out the bus transfers. Alma has been waiting for a league that had no ticket home."); if alma and not alma.dead: alma.model.set_recipe(Cast.get_("alma")); Sfx.play("sting"); Game.tell("You can see her face now", "")
func _white(n: NPC) -> void:
	n.say("Dot? Is that you with the tickets?" if not f("tape_heard") else "I told her it was all right.", 3.4); if not f("tape_heard"): n.model.set_recipe(Cast.get_("alma")); await get_tree().create_timer(3.0).timeout; if is_instance_valid(n) and not n.dead and not f("tape_heard"): n.model.set_recipe(Cast.get_("bell"))
func wick(n: NPC) -> void:
	_hold(n); Game.setf("met_wick")
	if ended: await ui.say("Wick", "I've put down the pencil. It's heavier than it looks.", n)
	elif s().equip != "leaguecoat":
		await ui.say("Wick", "League only on Thursdays. It's always Thursday. Coats are in the lockers.", n); if f("signed"): await ui.say("Wick", "And put yours back on before she sees.", n)
	elif not f("signed"):
		await ui.say("Wick", "Ah. You're down as two. League rule: nobody bowls alone. Name?", n); var c := await ask(n, "Wick", "And your partner's?", ["Same name. We're close.", "They're running three seconds late.", "Forget it."])
		if c < 2: Game.setf("signed"); await ui.say("Wick", "Lane three. Together, mind. She listens for it. If one ball lands before the other she starts the year again.", n); Game.note("Signed in for the Thursday league, party of two. Alma listens for two balls landing together."); if not f("replay"): Game.setf("replay"); Game.learn("replay")
		if c < 2: hint("bowl", ("Bowl from the foul line. Straight after, press %s, then bowl again so you and your Replay go together." % Book.key("replay")) if Book.slots().has("replay") else "You are not carrying Replay. Put it in a slot under Powers, then bowl from the foul line, let it go, and bowl again together.")
	else: await ui.say("Wick", "Two balls. One sound.", n)
	ui.hud.objective(obj()); _free(n)
func dot(n: NPC) -> void:
	_hold(n); if ended: await ui.say("Dot Voss", "I can hear the road again.", n); _free(n); return
	if not f("met_dot"):
		Game.setf("met_dot"); await ui.say("Dot", "Are you waiting for the nine-forty too? I've been early for it since October.", n); var c := await ask(n, "Dot", "I had their transfers. Ten of them. I put them somewhere safe and then I couldn't remember being safe.", ["Where did you leave them?", "Is Alma your mother?"])
		if c == 1: await ui.say("Dot", "She rings so I'll know where the door is. She doesn't know I never left.", n)
		await ui.say("Dot", "Three bundles. The shoe counter, by the jukebox, and the workbench in service. If the board had the names on, and the lights stayed lit, the driver would stop. He's a stickler.", n); Game.note("Dot lost three bundles of transfers: shoe counter, jukebox, service workbench. The names go on the mechanical board in the pin corridor.")
	else: await ui.say("Dot", "Names on the board. Lights on. Then we just have to be on time.", n)
	_free(n)
func board() -> void:
	p.model.play("use"); await words([["", "Ten slats turn over, one at a time. ABEL. BRUNO. CARLA. DEAN. ETTA. FRANK. GUS. HOLLY. IRA. JO. Somewhere a long way off, a bus changes down."]]); bus_t = 0.0; trip_t = 12.0; Game.make_noise(m("j_board"), 14, "tone", p); Sfx.play("board"); ui.hud.objective(obj()); Game.note("The names are up. The bus is coming, as long as the lanes stay lit. The breaker is in the service corridor.")
func _wake(id: String, at: Vector3) -> void: if npcs.has(id) and is_instance_valid(npcs[id]): npcs[id].hostile_wake(at)
func breaker() -> void:
	p.model.play("use"); _power(not power); if power and bus_t >= 0: trip_t = 19.0
func _power(on: bool) -> void:
	power = on; level.set_power(on); Sfx.play("breaker", m("j_breaker"), 3); if not on: Game.make_noise(m("j_breaker"), 7, "tone", p)
func bowl() -> void:
	p.set_state("use"); p.st = -.95; p.facing = -PI / 2; p.model.rotation.y = p.facing; p.model.play("bowl"); bowl_t = 1.5; await get_tree().create_timer(.95).timeout; if is_inside_tree(): _ball(p.global_position + Vector3(.8, 0, .2)); Game.setf("bowled")
func _ball(at: Vector3) -> void:
	var b := Dyn.new("ball", Color("#4858c8")); b.zone = "j_hall"; level.add_child(b); b.global_position = Vector3(at.x, .02, at.z); Sfx.play("roll", at); var tw := b.create_tween(); tw.tween_property(b, "global_position:x", 104.4, 1.7); tw.tween_callback(func() -> void: Sfx.play("pins", b.global_position); Game.make_noise(b.global_position, 6, "bowl", null); b.queue_free())
func _physics_process(d: float) -> void:
	if p == null or level == null: return
	if ring_at != "": ring_t -= d; if ring_t <= 0: ring_t = 3.0; Sfx.play("phone_ring", m(ring_at), 2)
	if stage() != "jubilee" or ended: return
	if alma and not alma.dead and not talking and not busy and not f("intro_alma") and p.state == "move" and (alma.mind == "chase" or (p.global_position.distance_to(alma.global_position) < 13 and p.clear_to(alma.chest()))): _meet_alma(); return
	bowl_t = maxf(bowl_t - d, 0); var e := p.echo as Echo if p.echo and is_instance_valid(p.echo) else null
	if e and e.model.clip == "bowl" and not e.has_meta("b"): e.set_meta("b", 1); get_tree().create_timer(.5).timeout.connect(func() -> void: if is_instance_valid(e): _ball(e.global_position + Vector3(.8, 0, 1.4)))
	if e and e.model.clip == "bowl" and p.model.clip == "bowl" and f("signed") and s().equip == "leaguecoat" and not busy and alma.mind != "chase": _perform()
	if bus_t >= 0 and not busy:
		if power: bus_t += d; trip_t -= d; if trip_t <= 0 and bus_t < 44: _power(false); ui.hud.objective("The breaker has tripped. Reset it in the service corridor."); _wake("pin2", m("j_breaker"))
		if bus_t > 48: _return()
func _perform() -> void:
	busy = true; alma.scripted = true; await get_tree().create_timer(2.3).timeout; if not is_inside_tree() or alma == null or alma.dead: return
	Sfx.play("bell_toll", alma.chest(), -4); alma.frozen = true; await words([["", "Two balls. One sound. The bell does not ring. For the first time tonight you can hear the rain."], ["Alma Voss", "That's both of you. That's... everyone's in. I can put the lights down." if f("tape_heard") else "BOTH. YOU'RE BOTH. ...Oh. You're both here. I can stop."], ["Alma Voss", "You'll want your name on the board. Everybody does. Nobody comes back for it."]]); finish("perform")
func _return() -> void:
	busy = true; bus = Dyn.new("bus"); level.add_child(bus); bus.position = Vector3(20, 0, -.6); bus.rotation.y = -PI / 2; var tw := bus.create_tween(); tw.tween_property(bus, "position:x", 66.0, 3.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); Sfx.play("bus"); alma.scripted = true; alma.frozen = true; for q in ["pin1", "pin2", "pin3"]: if npcs.has(q) and is_instance_valid(npcs[q]) and not npcs[q].dead: npcs[q].frozen = true
	await words([["", "Headlights cross the ceiling of Jubilee Lanes, left to right, like someone turning a page."], ["Dot", "That's us. Mum? That's the nine-forty. I found them. I found all of them."], ["Alma Voss", "You had them safe." if f("tape_heard") else "IS THAT... Dot. You're soaking. You had them safe."], ["", "One by one the pins lie down."]]); finish("returned")
func finish(e: String) -> void:
	if ended: return
	busy = true; ended = true; s().ending = e; Game.setf("j_done"); Game.setf("j_open"); s().points += 1; Game.rep("trust", {fight = -1, perform = 1, returned = 2}[e]); Game.rep("fear", {fight = 2, perform = 1, returned = 0}[e])
	if e == "fight": Game.give("clapper"); Game.note("The Bell is broken. It took her with it. Her shadow never had a bell for a head."); Sfx.loop("")
	elif e == "perform": Game.give("belljaw"); Game.note("We played the league out. Alma turned the scoreboard off herself.")
	else: Game.give("postcard", 1, true); Game.note("The nine-forty came back for them. Alma got on with her daughter.")
	Book.learn(80);Game.deed("Contract 01, Jubilee Lanes. " + Contracts.D.jubilee.ends[e]); Game.witness("Wick", {fight = "breaking the Bell", perform = "bowling beside a perfect copy", returned = "calling the bus"}[e]); if s().flags.get("spotted", false): Game.witness("Someone at a window", "running")
	await get_tree().create_timer(2.2 if e == "fight" else .3).timeout; if not is_inside_tree(): return
	busy = false; setup(); Game.save(); ui.hud.objective(obj()); Game.tell("Contract resolved. Leave how you like.", "")
func rehearse() -> void:
	if talking or Game.rehearsal: return
	talking = true; p.control = false
	if await ui.choose("", "Rehearse Jubilee Lanes? You can try another way through. Nothing you do in there will be kept.", ["Rehearse it", "Leave it"]) != 0: ui.end_talk(); talking = false; p.control = true; return
	ui.end_talk(); talking = false; Game.begin_rehearsal(); for k in ["j_done", "j_open", "signed", "bowled", "tape_heard", "met_dot", "j_t1", "j_t2", "j_t3", "alley_open", "breaker_off", "spotted"]: Game.s.flags.erase(k)
	Game.s.items.transfers = 0; Game.s.items.mints = 3; Game.s.stage = "jubilee"; Game.s.ending = ""; Game.s.witnesses = []; Game.s.equip = ""; ended = false; busy = false; p.control = true; p.hp = 100; p.apply_look(); setup(); p.place(Vector3(62, .1, 2), -PI / 2)
func end_rehearsal() -> void: Game.end_rehearsal(); ended = false; busy = false; p.dead = false; p.hp = 100; p.set_state("move"); p.apply_look(); setup(); p.place(m("office_in"), 0)
func resume_music() -> void: Sfx.loop({dusk = "music_dusk", night = "music_night", dawn = "music_dawn", day = "music_day"}[level.time])
func locked(d: Door) -> void:
	if d.key != "" and Game.has(d.key): d.locked = false
	elif d == level.doors.j_alley and p.zone.begins_with("j_"): Game.setf("alley_open"); d.locked = false; Game.tell("Unlocked from inside", "")
	elif d == level.doors.j_front and p.zone.begins_with("j_"): Game.setf("j_open"); d.locked = false; Game.tell("Unlocked from inside", "")
	elif d == level.doors.b_front and p.zone.begins_with("b_"): Game.setf("b_open"); d.locked = false
func quieted(n: NPC) -> void:
	if n.id == "coat": Game.s.flags.quiet = true
	elif n.id == "meter": Game.s.points += 1; Game.tell("Skill point earned", "skill")
func targets() -> Array:
	if stage() == "weller": return out_.targets()
	var o := []; if town and town.jobs and town.jobs.now(): o.append_array(town.jobs.now().targets())
	if stage() == "free" and not f("filed"): o.append([m("june"), "June Pike"])
	match stage():
		"office", "dawn": o.append([m("june"), "June Pike"])
		"call": o.append([m("office_phone"), "Dead payphone"])
		"nine":
			if not Game.has("chair"): o.append([m("a_table"), "Mint door"])
			if not Game.has("postcard"): o.append([m("b_bedside"), "Violet door"])
			if not Game.has("parcel"): o.append([m("c_wash"), "Orange door"])
			if proofs() >= 2: o.append([m("street_phone"), "Phone"])
		"jubilee": o.append([m("lot_phone"), "Phone"] if ended else [m("j_window"), "Locker window"])
	return o
