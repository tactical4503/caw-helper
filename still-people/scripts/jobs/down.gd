class_name JobDown
extends Job
## The older hell, underneath the usual one. It is not hot. It has rules, and they are on the wall:
## nothing is taken, you hand it in; a door opens when a number is served; porters do not hurt you, they tidy; what is handed in is kept warm.
## In play: blows down there cost you things you carry instead of health, and with nothing left to carry you are put out.
const HALL := ["draw", "blan", "ledg"]
var men: Array = []; var att: NPC; var sign_: Label3D; var last_hp := 0.0; var still := 0.0; var on_floor := false
func _init() -> void: id = "down"
func data() -> Dictionary: return {place = "Lost Property, underneath", n = "Something You Have Already Gone Up", by = "A folklore question.", order = "", lead = "Mei-Lin Zhao, at the Commons flats, is writing about an older hell with rules. She would like somebody to check.",
	about = "People in Carbon Hill have handed things in, and gone on without them. There is a place it all goes. It can be got to, by anybody who does it properly.",
	ends = {mine = "You came back up with everything you went down with. The drawers are as full as they were.", theirs = "You left your own things on the counter and brought up what the town had handed in.", argued = "You told the Attendant that nothing is taken, so none of it was theirs. They had to look it up.", closed = "The window at Lost Property is shut. People keep finding things."}}
func inside() -> bool: return p.zone.begins_with("low_")
func facts() -> Array: return [["back", "Go down to it through something you have already gone up."], ["hands", "Empty hands. It does not like to be shown what you would keep."], ["time", "Ten past two. Every telephone in town rings once, and it is open until about three."], ["draw", "In the drawers: Mr Finch's voice, saying goodnight."], ["blan", "Under the blankets: a bus stop, folded, belonging to Pip Harker."], ["ledg", "In the ledgers: Carbon Hill, handed in by the Ellerys in 1961, for one evening. Never collected."]]
func ways() -> Array: return [["Take back your own", "Collect what you handed in, and leave the rest where it is.", true, ""], ["Take theirs", "Leave yours, for good. Carry up what the town gave away.", _found() == 3, "all three lost things found (%d so far)" % _found()], ["Read it the rules", "Nothing is taken. So nothing there belongs to them.", _found() == 3 and (Game.flag("read_back") or knows("ledg")), "all three lost things, and the nerve to argue with a rule"], ["Shut the window", "The Attendant is only a tenant. It can be put out.", true, ""]]
func whens() -> Array: return [["Wait for two in the morning", 2.05]]
func _found() -> int:
	var n := 0; for k: String in HALL: n += int(knows(k))
	return n
func hour_ok() -> bool: var h := town.hour(); return h >= 2.0 and h < 3.4
func up_ok() -> bool: return Game.flag("pen_out") or Game.flag("pen_up")
func handed() -> Array: return q().get_or_add("in", [])
func obj() -> String:
	if inside(): return ["Lost Property. Take a number: hand something in at the window.", "Drawers are being served.", "Blankets are being served.", "Ledgers are being served. After that, the Attendant."][mini(handed().size(), 3)] if handed().size() < 3 or _found() < 3 else "The Attendant will see you."
	var miss := []; for k: String in ["back", "hands", "time"]: if not knows(k): miss.append(k)
	if miss.size(): return "Find out how to go down. (%d of 3 known)" % (3 - miss.size())
	return "The ledge at Weller, by the hatch. Ten past two, empty hands, lie flat, and wait." if up_ok() else "You have to have climbed it first. Go down the hatch at Weller Television, and come up."
func targets() -> Array:
	if inside(): return [[level.mark("low_window"), "Window"]] if handed().size() < 3 else ([[level.doors.low_desk.center(), "Attendant"]] if _found() == 3 else _spots())
	if knows("back"): return [[level.mark("pen_ledge") if p.zone.begins_with("pen_") else level.mark("tv_yard"), "Hatch"]]
	return [[level.mark("com_picnic"), "The Commons"]] if level.marks.has("com_picnic") else []
func _spots() -> Array: return [[level.doors.low_draw.center(), "Drawers"], [level.doors.low_blan.center(), "Blankets"], [level.doors.low_ledg.center(), "Ledgers"]]
func asks(who: String) -> Array:
	if who == "meilin" and not (knows("back") and knows("hands")) and not done(): return [["What's this about an older hell?", func() -> void: await hears(town.crowd.R.meilin.n, "Mei-Lin Zhao", ["Chapter nine. Six informants, none of them related, and it's the same place. A window, a counter, and somebody who says next.", "You go down through something you've already gone up. That's the bit they all lower their voices for. And empty hands. It takes it personally if you're holding something."]); begin("Mei-Lin's thesis: an older hell, with rules. You go down through something you have already gone up, with empty hands."); learn_("back"); learn_("hands")]]
	if who == "dell" and on() and not knows("time"): return [["What time do the telephones ring?", func() -> void: await hears(town.here.get("dell"), "Dell Pruitt", ["Ten past two. All of them, the once. I picked it up. It said: we're open. I said, till when? It said, about three."]); learn_("time", "Dell answered it once. It said: we're open. Till about three.")]]
	return []
func calls() -> Array: return [["Who is this, at this hour?", func() -> void: await hears(null, "A window, being slid up", ["We're open. Till about three. Have you something to hand in?"]); begin("At ten past two every telephone in Carbon Hill rings once. Somebody is open until about three."); learn_("time")]] if hour_ok() and not knows("time") and not done() else []
func setup() -> void:
	men = []; att = null; if q().st != "done" and Finds.has("apt1_n11") and not knows("back"): (q().know as Array).append("back"); if q().st == "": q().st = "on"
	var old := level.get_node_or_null("serving"); if old: old.free()
	sign_ = Below.num(level, level.mark("low_dk") + Vector3(4.9, 2.95, -11.55), "00", 0.0, .0046, "#ffb84a"); var cap := Below.num(level, level.mark("low_dk") + Vector3(4.9, 3.34, -11.55), "NOW SERVING", 0.0, .0026, "#e3d5b8"); cap.name = "serving_cap"; sign_.name = "serving"; _served()
	st.add("low_in", "Go back up", up, "", {r = 1.5}); st.add(level.off("low_window", Vector3(0, 1.1, 0)), func() -> String: return "Hand something in" if handed().size() < 3 else ("Collect what the porters tidied" if tray().size() else "Speak to the window"), window, "", {r = 1.9, cond = func() -> bool: return not done()})
	st.add(level.off("low_rules", Vector3(-.5, 1.3, 0)), "Read the rules", rules, "", {r = 2.0}); st.add(level.off("low_d1", Vector3(0, 1.2, -.6)), "Open the drawer marked GOODNIGHT", func() -> void: await _fetch("draw"), "", {r = 1.8, cond = func() -> bool: return not knows("draw")})
	for k: String in ["low_d2", "low_d3"]: st.add(level.off(k, Vector3(0, 1.2, -.6 if k == "low_d2" else 0)), "Open the drawer marked %s" % {low_d2 = "TEETH", low_d3 = "LAST THINGS SAID"}[k], func() -> void: await _wrong(k), "", {r = 1.8})
	st.add(level.off("low_b1", Vector3(.3, .7, 0)), "Lift the blanket that is the wrong shape", func() -> void: await _fetch("blan"), "", {r = 1.9, cond = func() -> bool: return not knows("blan")}); st.add(level.off("low_l1", Vector3(0, 1.0, -.6)), "Read the open ledger", func() -> void: await _fetch("ledg"), "", {r = 1.9, cond = func() -> bool: return not knows("ledg")})
	if handed().any(func(x: Array) -> bool: return x[0] == "sleep"): p.max_hp = maxf(p.max_hp - 10, 40.0); p.hp = minf(p.hp, p.max_hp)
	if inside(): _staff()
func tray() -> Array: return q().get_or_add("tray", [])
func _served() -> void:
	if is_instance_valid(sign_): sign_.text = "%02d" % (handed().size() + (0 if handed().size() < 3 else 38))
	for i in 3: level.doors["low_" + HALL[i]].locked = handed().size() <= i
	level.doors.low_desk.locked = handed().size() < 3 or _found() < 1
func rules() -> void: await st.words([["", "NOTHING IS TAKEN. YOU HAND IT IN."], ["", "PORTERS DO NOT HURT ANYBODY. PORTERS TIDY. WHAT THEY TIDY IS KEPT AT THE WINDOW."], ["", "A PERSON WITH NOTHING LEFT TO CARRY WILL BE SHOWN OUT."], ["", "PLEASE DO NOT RUN. THEY ARE ASLEEP."]]); st.hint("low", "A blow down here costs you something you carry, not your health. Ask for it back at the window.")
# ---- going down: the hour, the place, the hands, the floor
func tick(d: float) -> void:
	if inside(): _below(d); return
	if done() and how() == "closed" or p.zone != "pen_sump" or p.global_position.y < 2.0: still = 0.0; return
	if p.moves.prone and Game.s.weapon == "hands" and hour_ok() and up_ok() and p.velocity.length() < .2:
		still += d; if still > 2.0: still = -99.0; if q().st == "": q().st = "on"; Game.s.town.job = id
		if still < -50: await _fall()
	else:
		still = maxf(still - d, 0.0) if still > 0 else 0.0; if p.moves.prone and knows("back"): var no := "It is not ten past two" if not hour_ok() else ("Your hands are not empty" if Game.s.weapon != "hands" else ""); if no != "" and randf() < .1: Game.tell(no, "note")
func _fall() -> void:
	Sfx.play("roll", null, -4, .4); await J.go("low_in", 0.0, "hush"); still = 0.0; last_hp = p.hp; _staff(); _served(); if not Game.flag("been_low"): Game.setf("been_low"); await st.words([["A window, being slid up", "Next."]]); Game.note("I lay down where I had climbed up, and it let me go on down. It is a waiting room.")
	st.ui.hud.objective(st.obj()); Game.save()
func _staff() -> void:
	for n: Variant in men: if is_instance_valid(n): n.queue_free()
	men = []; last_hp = p.hp; if done(): return
	for q_: Array in [["dp1", "dp2"], ["bp1", "bp2"], ["lp1", "lp2"], ["dp3", "dp1"]]:
		var n := st.who("porter%d" % men.size(), "porter", "low_" + q_[0], 0.0, "coat"); n.title = "Porter"; n.routine = [{p = level.mark("low_" + q_[0]), yaw = PI, clip = "peer", dur = 6.0}, {p = level.mark("low_" + q_[1]), yaw = 0.0, clip = "peer", dur = 6.0}]; n.guard_zone = [(level.marks["low_" + q_[0]][1] as String)]; men.append(n)
	if is_instance_valid(att): att.queue_free()
	att = st.who("attendant", "attendant", "low_att", PI); att.title = "The Attendant"; att.talk_label = "the Attendant"; att.on_talk = desk; att.routine = [{p = level.mark("low_att"), yaw = PI, clip = "tend", dur = 60.0}]
func _below(_d: float) -> void:
	if att == null or not is_instance_valid(att): _staff()
	if att.hostile: last_hp = p.hp; return
	if p.hp < last_hp - .5: _tidied()
	last_hp = p.hp
func loose() -> Array: return Game.s.items.keys().filter(func(k: String) -> bool: return Game.count(k) > 0 and k != "hands" and Game.ITEMS[k].t in ["weapon", "ranged", "tool"])
func _tidied() -> void: # nothing is taken. It is only tidied.
	p.hp = p.max_hp; last_hp = p.hp; var L := loose(); if L.is_empty(): await _out(); return
	var k: String = Game.s.weapon if Game.s.weapon in L else L[randi() % L.size()]; tray().append([k, Game.count(k)]); Game.s.items.erase(k); if Game.s.weapon == k: p.set_weapon("hands")
	if Game.s.ranged == k: Game.s.ranged = "fork"
	Game.changed.emit(); Game.tell("Tidied away: %s" % Game.ITEMS[k].n.to_lower(), "warn")
func _out() -> void: await J.go("pen_ledge"); _reclaim(); Game.tell("You were shown out. Your things are at your feet", "note")
func _reclaim() -> void:
	for x: Array in tray(): Game.s.items[x[0]] = Game.count(x[0]) + int(x[1])
	q().tray = []; Game.changed.emit()
# ---- the window
func _offers() -> Array:
	var o := []; var S := Book.slots(); var w: String = Game.s.weapon; if w == "hands": for k: String in loose(): if Game.ITEMS[k].t == "weapon": w = k; break
	if w != "hands": o.append(["item", w, "The %s." % Game.ITEMS[w].n.to_lower()])
	for k: String in S.slice(0, 4): if k != "" and o.size() < 3: o.append(["skill", k, "%s. I can do that." % Book.ab(k).title])
	if not handed().any(func(x: Array) -> bool: return x[0] == "name"): o.append(["name", "", "My name, and being known by it."])
	if not handed().any(func(x: Array) -> bool: return x[0] == "sleep"): o.append(["sleep", "", "A good night's sleep. I had one once."])
	return o
func window() -> void:
	var W := "The window"; st._hold(null); if handed().size() >= 3:
		if tray().size(): _reclaim(); await hears(null, W, ["Yours. They mean well. They cannot see a thing and leave it."])
		else: await hears(null, W, ["You have been served. Doors, and then the Attendant. Next. ...There is never anybody next."])
		st._free(null); return
	if tray().size(): _reclaim(); await hears(null, W, ["These were tidied. Do try to hold on to them."])
	var O := _offers(); var c: int = await st.ask(null, W, ["Something you have on you, please.", "Another. It need not be heavy.", "And one more, and that is you served."][handed().size()], O.map(func(x: Array) -> String: return x[2]) + ["Not yet."]); if c >= O.size(): st._free(null); return
	var x: Array = O[c]; handed().append(x.slice(0, 2)); match x[0]:
		"item": Game.s.items.erase(x[1]); p.set_weapon("hands")
		"skill": Book.slots()[Book.slots().find(x[1])] = ""
		"name": Legend.move("known", -15)
		"sleep": p.max_hp = maxf(p.max_hp - 10, 40.0); p.hp = minf(p.hp, p.max_hp); last_hp = p.hp
	Game.changed.emit(); Sfx.play("stamp"); await hears(null, W, [{item = "Thank you. It will be hung up.", skill = "Thank you. You will reach for that, and it will not be there. People do get used to it.", name = "Thank you. We have several like it.", sleep = "Oh, lovely. We don't get many of those."}[x[0]]]); _served(); Game.tell("Now serving: %s" % ["drawers", "blankets", "ledgers"][handed().size() - 1], "note"); st._free(null); st.ui.hud.objective(st.obj()); Game.save()
# ---- what is down there
func _fetch(k: String) -> void:
	await st.words({draw = [["", "It is a voice. It is folded small. It says goodnight, Odile, mind the third stair, and it means it."]], blan = [["", "Not a sleeper. A bus stop, pole and all, folded in half. There is a small lunch box hanging on it. HARKER, P."], ["", "He handed it in himself. He thought that if he had no stop he could stop waiting."]], ledg = [["", "CARBON HILL, ONE TOWN. Handed in by C. Ellery, October 1961. Reason: so that the evening need not end. To be kept until called for."], ["", "Under COLLECTED BY it is blank. Under that somebody has pencilled the only rule that is not on the wall: IF NOTHING IS TAKEN, NOTHING IS OURS."]]}[k])
	learn_(k, {draw = "Mr Finch's voice is in a drawer at Lost Property.", blan = "Pip Harker handed in his own bus stop.", ledg = "Constance Ellery handed in the whole town, in 1961, for one evening. Nobody has collected it."}[k]); _served(); Game.save()
func _wrong(k: String) -> void: await st.words([["", "Teeth. All of them somebody's. They are not pleased about the light."] if k == "low_d2" else ["", "Everybody in here speaks at once, and every one of them says: I'll only be a minute."]]); Game.make_noise(p.global_position, 16, "alarm", p); Game.tell("The porters heard that", "warn")
# ---- the oldest tenant
func desk(n: NPC) -> void:
	st._hold(n); var A := "The Attendant"; await hears(n, A, ["You have had your three doors. I am the Attendant. I was the first to hand something in, and there was nobody to give it to, so I stayed.", "What people sign, I read. It goes up the line and comes out of a telephone. You will know my voice from there."])
	if Game.flag("read_back"): await hears(n, A, ["You read an order back to me once. Nobody had. I have been thinking about it."])
	var O := ["I'll have my own things back.", "I'm shutting this window."]; if _found() == 3: O.append("Keep mine. I'm taking theirs."); if Game.flag("read_back") or knows("ledg"): O.append("Nothing is taken. So none of it is yours.")
	var c: int = await st.ask(n, A, "Now. What have you come to collect?", O + ["Nothing yet."]); if c >= O.size(): st._free(n); return
	match O[c]:
		"I'll have my own things back.": await hears(n, A, ["Of course. Sign here. ...No, you're quite right not to."]); _give_back(false); await _finish("mine", n)
		"Keep mine. I'm taking theirs.":
			await hears(n, A, ["A goodnight, a bus stop and a town. Against three things of yours. You understand it is not a fair exchange."]); _give_back(true); _town(); await _finish("theirs", n)
		"Nothing is taken. So none of it is yours.":
			await hears(n, A, ["It is on the wall. I wrote it on the wall. ...Nothing is taken. Then it is not mine. Then I have been minding it.", "Sixty thousand drawers. I have only been minding it. Take it. Take yours. I should like to sit down."]); _give_back(false); _town(); Legend.move("strange", 12); await _finish("argued", n)
		"I'm shutting this window.":
			await hears(n, A, ["Then you will have to put me out. I should warn you that I have been handed a great deal."]); st._free(n); _stand_back("Not while it is talking."); n.kind = "rival"; n.cfg = NPC.KIND.rival.duplicate(); n.cfg.atk = (n.cfg.atk as Array).filter(func(a: Dictionary) -> bool: return not a.get("trick", false)); n.hostile = true; n.max_hp = 190.0; n.hp = 190.0; n.max_posture = 90; n.remove_from_group("res"); n.add_to_group("foe"); n.model.set_held("w_cane"); n.routine = []; n.hostile_wake(p.global_position); n.set_meta("own", true); st.ui.hud.boss = n
			n.died.connect(func(_x: Fighter) -> void: _won())
func _stand_back(t: String) -> void:
	for n: Variant in men: if is_instance_valid(n) and not (n as NPC).dead: n.frozen = true; n.hostile = false; n.remove_from_group("foe"); n.say(t, 5)
func _won() -> void:
	st.ui.hud.boss = null; _stand_back("Is it home time?")
	await get_tree().create_timer(2.0, false).timeout; if not is_instance_valid(p) or p.dead: return
	_give_back(false); if _found() == 3: _town()
	Legend.move("notoriety", 16); Legend.move("fear", 14); await _finish("closed", null)
## yours: what you handed in. An ability is only ever mislaid: you remember it on the stairs, whatever you signed.
func _give_back(keep: bool) -> void:
	for x: Array in handed(): match x[0]:
		"item": if not keep: Game.s.items[x[1]] = 1
		"skill": var S := Book.slots(); var i := S.slice(0, 4).find(""); if i >= 0 and not S.has(x[1]): S[i] = x[1]
		"name": if not keep: Legend.move("known", 15)
		"sleep": if not keep: p.max_hp += 10
	q()["in"] = []; _reclaim(); Game.changed.emit()
func _town() -> void:
	Game.setf("up_finch"); Game.setf("up_pip"); Game.setf("up_town"); town.like("finch", 4); town.like("pip", 3); town.like("nadine", 2); town.close_ev("pickup", "done"); Game.setf("pip_safe"); if not Game.has("invitation") and not Game.s.closed.has("supper"): Game.give("invitation")
	Legend.move("trust", 18); town.news("Lost things turning up all over", "Mrs O. Finch was heard saying goodnight to somebody, and being answered. The number four stopped on Orchard Street. Mrs C. Ellery has found a receipt, and has gone very quiet.", 3)
func _finish(h: String, n: NPC) -> void:
	st.ui.end_talk(); if n: st._free(n)
	close(h, 2); Game.s.pieces.append({slot = "waist", name = "A roll of numbers, all yours", part = {id = "acc_ticketroll", c1 = "#e8dcc0", c2 = "#a03020", mat = "", pat = ""}, from = "down"}); await up(true)
func up(ended := false) -> void:
	if not ended and handed().size() and on(): Game.tell("The window has kept your place, and what you handed in", "note")
	_reclaim(); await J.go("pen_ledge"); for n: Variant in men + [att]: if is_instance_valid(n): n.queue_free()
	men = []; att = null; if ended: await st.words([["", "It is still ten past two. It has been ten past two the whole time."]] if how() != "closed" else [["", "Behind you a window comes down. It is a small sound. You had been hearing the other one all your life."]])
