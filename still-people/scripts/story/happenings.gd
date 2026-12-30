class_name Happenings
extends Node
## Things that happen in Carbon Hill on their own days at their own hours. They are booked into people's diaries at dawn and go ahead whether
## or not you turn up. Whatever comes of them stays: in the paper, in what people say, on the lawn, and in what somebody does next week.
## w: weekday (0-6, 5 and 6 are the weekend). once: only ever the once. from: not before this many days in. h: hours, past 24 is small hours.
const E := {
	move = {n = "The moving truck", from = 0, once = true, h = [9.0, 13.0], at = "b10_lawn", tip = "Number four Birch is let. There's a truck there this morning and nobody's seen who it's for.", say = ["Mind the corner.", "It's all books. Or it's all the one book.", "Who did you say was moving in?", "I've not seen them. I've seen their lamp."],
		cast = {ramon = "~move_truck:tend*4 b10_step:tend*4 move_truck:tend*4 b10_step:drink/w_mug*8", mort = "b10_lawn:peer*30 move_truck:peer*20", mai = "b10_lawn:talk*60", joon = "b10_lawn:talk*60"}},
	phone = {n = "The Commons telephone", from = 1, w = [0, 4], h = [11.0, 12.6], at = "com_phone", tip = "That box on the Commons rings about eleven. We don't answer it. We did once.", say = [], cast = {}},
	argue = {n = "Words at number twenty-one", from = 1, once = true, w = [1, 4], h = [17.9, 19.3], at = "s6_lawn", tip = "Rick and Shelly Dunne are building up to something. It'll be on the lawn, about six. It always is.", say = ["You said Tuesday.", "It IS Tuesday, Rick. It's been Tuesday.", "Read the instructions, then!", "I'm not having this out here.", "Where would you like it, the paper?", "Step TWO, Shelly. It stops at step two."],
		cast = {rick = "s6_lawn:talk*300", shelly = "s6_lawn:talk*300", harold = "s5_lawn:sweep/w_broom*60", dale = "s1_porch:peer*90"}},
	lost = {n = "Frank Loomis is missing", from = 2, once = true, w = [2, 3], h = [15.0, 28.5], at = "mill_yard", tip = "Frank Loomis went for a paper at ten and he's not come back. Edith's asking everybody.", say = ["Frank!", "He'd his slippers on.", "Try the mill. He worked the mill.", "Frank Loomis!", "He knows the way. That's what frightens me."],
		cast = {frank = "mill_yard:peer*400", edith = "b13_lawn:peer*30 b13_step:peer*30 birch_m:peer*40", hector = "~birch_e:peer/w_torch*20 birch_w:peer/w_torch*20 quarry_w:peer/w_torch*30 scrap:peer/w_torch*30", mai = "~birch_w:peer/w_torch*20 alder_w:peer/w_torch*20 mill_s:peer/w_torch*20", dwayne = "~chan_n:peer/w_torch*30 jub_n:peer/w_torch*20 birch_e:peer/w_torch*30", pat = "~alder_m:peer/w_torch*20 pool:peer/w_torch*20 play1:peer/w_torch*20"}},
	league = {n = "League night", from = 0, w = [3], h = [19.6, 22.0], at = "j_lobby", tip = "Thursday league, seven-thirty at the lanes. They'll let you put money on it.", say = ["Mind the oil.", "That one was mine.", "Strike! ...No. Give it a second.", "Lane three keeps score by itself.", "Who's bowling for the empty side?"],
		cast = {stan = "j_l1:row*16 j_l3:cheer*14", vince = "j_l3:peer*16 j_l1:row*14", wanda = "j_l2:row*18 j_l4:cheer*14", pat = "j_l4:peer*18 j_l2:row*14", lamar = "j_score:talk*40 j_l1:row*14", leroy = "j_l3:cheer*20 j_l2:row*14", basia = "j_l4:cheer*30 j_score:talk*30"}},
	broke = {n = "A breakdown on Jubilee", from = 1, w = [4, 0], h = [8.0, 10.6], at = "jub_s", tip = "Lou's van gives out on Jubilee every time it's damp. Eight o'clock, bonnet up, language.", say = ["She was fine yesterday. Yesterday was damp too.", "Try it now. ...Don't try it now.", "It's making the noise the wireless makes."], cast = {lou = "jub_s:hammer*90", ozzie = "jub_s:talk*60"}},
	party = {n = "The Haverfords' evening", from = 0, w = [5], h = [19.5, 23.0], at = "c2_lawn", tip = "Saturday do at the Haverfords'. Court Street, number three. You needn't be asked, they've lost the list.", say = ["Is this the same record?", "It's a very long record.", "Lorraine, who's that by the hedge?", "Another. Go on. It's the same one.", "We do this every Saturday. Has it been Saturday long?"],
		cast = {lorraine = "c2_porch:drink/w_mug*40 c2_lawn:dance*40", grant = "c2_lawn:talk*60 c2_step:drink/w_mug*30", vivian = "c2_lawn:dance*50 c2_porch:talk*30", charles = "c2_lawn:talk*60", jess = "c2_lawn:write/w_book*30 c2_lawn:talk*40", nia = "c2_lawn:dance*70", tasha = "c2_lawn:dance*60 c2_porch:drink/w_mug*30", bo = "c2_step:strum/w_guitar*200"}},
	birthday = {n = "Toby Farrow is eight", from = 0, w = [6], h = [14.5, 17.0], at = "b15_lawn", tip = "It's the Farrow boy's birthday Sunday. Half past two, on the lawn. He's eight. He was eight last time.", say = ["Make a wish!", "I'm EIGHT.", "You were eight last year.", "Can the lady at the window have cake?", "Pass the parcel. Don't open the parcel."],
		cast = {toby = "b15_lawn:cheer*40 b15_step:peer*20", holly = "b15_lawn:peer*50", janet = "b15_step:tend*40 b15_lawn:tend*30", bill = "b15_lawn:talk*60", finn = "b15_lawn:cheer*40", maeve = "b15_lawn:dance*40", olek = "b15_lawn:cheer*50", sofia = "b15_lawn:dance*40", tobi = "b15_lawn:cheer*40"}},
	sale = {n = "A yard sale", from = 0, w = [6, 2], h = [9.8, 13.0], at = "", tip = "Yard sale at %s, ten till one. Bring coins. Don't bring anything back.", say = ["Everything must go. Most of it's trying to.", "It worked when we put it out.", "Is that ours? That's ours.", "Two for that. One if you don't tell me what it's for."], cast = {}},
	meet = {n = "The quiet ones at the mill", from = 1, w = [2, 5], h = [24.4, 26.6], at = "mill_yard2", tip = "Don't walk by the mill after midnight. There's people stand there. I know them. I don't think they do.", say = [], cast = {pruitt = "mill_yard2:talk*900", ashworth = "mill_yard2:talk*900", don = "mill_yard2:talk*900", donna = "mill_yard2:talk*900"}}}
const YARDS := ["b2", "s2", "b9", "n1", "b7", "s5"]
const GOODS := [["decor:plant", 1], ["decor:rocker", 2], ["decor:trunk", 2], ["decor:toy_shelf", 2], ["decor:mannequin", 2], ["decor:radio", 2], ["umbrella", 2], ["pan", 2], ["cane", 2], ["bat", 3]]
const LINES := ["It's for you. It's been for you since nine.", "Whoever this is, they are describing your shoes.", "A woman reads out six house numbers, and then says: and that's everyone who's awake.", "You hear this telephone, ringing, from very far away."]
var town: Town; var st: Story; var p: Player; var level: Level; var t := 0.0; var say_t := 3.0; var said := 0; var stage: Array = []; var up := ""; var stare := 0.0
func book() -> Dictionary: return town.mem().get_or_add("hap", {})
func yard(day: int) -> String: return YARDS[posmod(day * 5 + 1, YARDS.size())]
func start() -> int: return int(town.mem().get_or_add("since", int(Game.s.day)))
## is this one of its days?
func due(e: String, day: int) -> bool:
	var q: Dictionary = E[e]; if day < start() + int(q.from): return false
	if q.get("once", false):
		for k: String in book(): if k.get_slice("@", 0) == e and k != "%s@%d" % [e, day]: return false
	return not q.has("w") or posmod(day, 7) in q.w
func at(e: String, day: int) -> String: return E[e].at if e != "sale" else yard(day) + "_lawn"
func state(e: String, day := town.crowd.today()) -> String: return book().get("%s@%d" % [e, day], "")
func on(e: String) -> bool: return town.roam() and due(e, town.crowd.today()) and state(e) in ["", "seen"] and town.crowd.hour() >= E[e].h[0] and town.crowd.hour() < E[e].h[1]
func done(e: String, how: String) -> void: book()["%s@%d" % [e, town.crowd.today()]] = how; town.mem().last_hap = e
func setup(tw: Town) -> void:
	town = tw; st = tw.st; p = tw.p; level = tw.level; stage = []; up = ""; var A := _prompt
	A.call("move", "move_truck", Vector3(0, .1, 0), "Carry a box in", _box, "", {r = 2.2}); A.call("league", "j_score", Vector3.ZERO, "Put money on it", _bet, "", {r = 2.0, also = func() -> bool: return not town.mem().has("bet")}); A.call("broke", "jub_s", Vector3(1.0, .3, 0), "Lend a hand", _push, "", {r = 2.6}); A.call("party", "c2_lawn", Vector3(0, .1, 1.2), "Join in", _dance, "speaker", {r = 2.2}); A.call("birthday", "b15_lawn", Vector3(0, 0, 1.0), "Put something in the card", _card, "porch_table", {r = 2.0}); A.call("argue", "s6_lawn", Vector3(0, .1, 1.4), "Say something", _words, "", {r = 2.4})
func _prompt(e: String, mk: String, off: Vector3, label: String, fn: Callable, mesh := "", o := {}) -> void:
	var also: Callable = o.get("also", Callable()); o.hide = true; o.cond = func() -> bool: return on(e) and (not also.is_valid() or also.call())
	st.add(level.off(mk, off), label, fn, mesh, o)
func _goods() -> Array:
	var r := RandomNumberGenerator.new(); r.seed = town.crowd.today() * 31 + 7; var o := GOODS.duplicate(); while o.size() > 5: o.remove_at(r.randi() % o.size())
	return o
var wares: Array = []
func _lay_out(day: int) -> void: # today's yard, with today's things on it
	for u: Variant in wares: if is_instance_valid(u): st.props.erase(u); u.queue_free()
	wares = []
	var L: Array = _goods(); for i in L.size(): var q: Array = L[i]; var it: String = q[0]; var ms: String = Den.DECOR[it.get_slice(":", 1)].m if it.begins_with("decor:") else Game.WEAPONS[it].mesh; var u := st.add(level.off(yard(day) + "_lawn", Vector3(-2.2 + i * 1.1, .03, 1.0)), "%s, %d coins" % [town.errands.title(it), q[1]], func() -> void: _purchase(it, q[1]), ms, {pitch = 0 if it.begins_with("decor:") else 90, r = 1.4, hide = true, cond = func() -> bool: return on("sale") and not town.owned(it)}); wares.append(u)
## dawn: into the diaries. Everybody sets out in time to be there.
func bookings(day: int) -> void:
	_lay_out(day)
	for e: String in E:
		if not due(e, day) or state(e, day) not in ["", "seen", "danced", "gave", "signed"]: continue
		var q: Dictionary = E[e]; var a: float = q.h[0]; var b: float = q.h[1]; for id: String in q.cast: var early := 1.2 if e in ["meet", "league", "party"] else .5; var from := 10.0 if id == "frank" else 19.0 if e == "lost" and id != "edith" else a - early; town.crowd.detour(id, from, minf(b, 23.4) if e == "lost" and id != "frank" else b, q.cast[id])
		if e != "sale": continue
		var y := yard(day); var n := 0; for id: String in town.crowd.R:
			if Locals.all()[id].home == y: town.crowd.detour(id, a - .4, b, "%s_lawn:tend*40 %s_step:peer*30" % [y, y])
			elif n < 6 and Days.off(town.crowd.R[id].d, day) and absi((id + str(day)).hash()) % 3 == 0 and town.crowd.R[id].d.job != "still": n += 1; town.crowd.detour(id, a + n * .3, a + n * .3 + 1.1, "%s_lawn:peer*30 %s_lawn:talk*40" % [y, y])
	if day <= int(town.mem().get("rick_out", -99)): town.crowd.detour("rick", 18.2, 29.0, "@porch:peer*90 @step:peer*60") # sleeping at the garage man's
	if state("party", day - 1) != "": town.crowd.detour("lorraine", 8.6, 11.0, "c2_lawn:sweep/w_rake*60 c2_step:drink/w_mug*40")
func _process(d: float) -> void:
	if town == null or p == null or not is_instance_valid(p) or get_tree().paused or not town.roam() or not town.crowd.ready_: return
	t -= d; if t > 0: return
	t = .5; _audit(); var now := ""; for e: String in E:
		if not on(e): continue
		if state(e) == "": _begin(e)
		if p.global_position.distance_to(level.mark(at(e, town.crowd.today()))) >= 24: continue
		now = e; if state(e) == "": book()["%s@%d" % [e, town.crowd.today()]] = "seen"
	_dress(); if now == "" or st.talking: return
	say_t -= .5; var L: Array = E[now].say; if say_t <= 0 and L.size(): say_t = randf_range(4.0, 6.5); var N: Array = E[now].cast.keys().filter(func(id: String) -> bool: var n: Variant = town.crowd.R[id].n; return n != null and is_instance_valid(n) and n.global_position.distance_to(p.global_position) < 17); if N.size(): said += 1; var n: NPC = town.crowd.R[N[said % N.size()]].n; n.bark_cd = 0; n.say(L[said % L.size()], 3.0)
	if now == "meet": _watching()
## close the books on anything that ended while you were elsewhere, however long you were elsewhere
func _audit() -> void:
	var T := town.crowd.today() * 24.0 + town.crowd.hour(); var L: float = town.mem().get_or_add("hap_t", T); if T <= L: return
	for day in range(int(L / 24.0) - 1, town.crowd.today() + 1): for e: String in E:
		var b: float = day * 24.0 + E[e].h[1]; if b <= L or b > T or not due(e, day): continue
		var k := "%s@%d" % [e, day]; var was: String = book().get(k, ""); if was in ["", "seen"]: book()[k] = "missed" if was == "" else "watched"; _after(e, day, was == "seen")
	town.mem().hap_t = T; while book().size() > 60: book().erase(book().keys()[0])
func _begin(e: String) -> void:
	if e == "phone" and st.ring_at == "": st.ring_at = "com_phone"
	if e == "lost" and not Game.flag("lost_note"): Game.setf("lost_note"); town.news("Man, 76, goes for paper", "Mr F. Loomis of Birch Street left home at ten for a newspaper. He has not returned. Neither, in a sense, has the newspaper.", 2)
## what is left on the ground
func _dress() -> void:
	var k := ""; for e: String in ["broke", "party", "birthday", "lost", "move"]: if on(e): k += e + " "
	if state("party", town.crowd.today() - 1) != "" and town.crowd.hour() < 11: k += "litter "
	if k == up: return
	if stage.size() and p.global_position.distance_to((stage[0] as Node3D).global_position) < 45 and k.length() < up.length(): return # clear up when nobody is looking
	up = k; for n: Variant in stage: if is_instance_valid(n): n.queue_free()
	stage = []; var L := {broke = [["van", "jub_s", Vector3(2.6, 0, 1.2), 90]], party = [["speaker", "c2_lawn", Vector3(-1.6, 0, .4), 20], ["jack", "c2_step", Vector3(1.0, 0, .3), 0], ["folding_chair", "c2_lawn", Vector3(2.2, 0, -.6), -40]], birthday = [["jack", "b15_step", Vector3(.9, 0, 0), 0], ["ball", "b15_lawn", Vector3(-1.5, 0, 1.4), 0], ["parcel", "b15_lawn", Vector3(.9, 0, 1.2), 25]], lost = [["easel", "birch_m", Vector3(.8, 0, 0), 0], ["easel", "alder_m", Vector3(.8, 0, 0), 0], ["easel", "jub_m", Vector3(.8, 0, 0), 0]], move = [["boxes", "b10_lawn", Vector3(1.2, 0, .4), 12], ["floor_lamp", "b10_lawn", Vector3(-1.1, 0, .8), 0], ["trunk", "b10_step", Vector3(1.4, 0, -.4), 80]], litter = [["trash_bag", "c2_lawn", Vector3(1, 0, .5), 0], ["trash_bag", "c2_lawn", Vector3(1.7, 0, .2), 60], ["folding_chair", "c2_lawn", Vector3(-1.4, 0, 1), 130]]}
	for e: String in k.split(" ", false): for q: Array in L[e]:
		var m := Dyn.new(q[0]); level.add_child(m); m.global_position = level.off(q[1], q[2]); m.rotation.y = level.yaw(q[1]) + deg_to_rad(q[3]); stage.append(m)
		if q[0] == "van": var b := StaticBody3D.new(); b.collision_layer = 1; var c := CollisionShape3D.new(); var x := BoxShape3D.new(); var bb := m.mesh.get_aabb(); x.size = bb.size; c.shape = x; c.position = bb.get_center(); b.add_child(c); m.add_child(b)
# ---------------------------------------------------------------- what you did about it
func _like(L: Array, n := 1) -> void:
	for id: String in L: Game.setf("met_l_" + id)
	Game.rep("trust", n)
func _box() -> void:
	var n := int(town.mem().get("boxes", 0)) + 1; town.mem().boxes = n; p.model.play("use"); Sfx.play("board", p.chest()); if n < 3: Game.tell(["A box. It says KITCHEN. It hums.", "A box. It says YOURS."][n - 1]); return
	done("move", "helped"); _like(["ramon", "mort"]); town.mem()["decor:armchair"] = true; town.den.gain("armchair"); town.news("New neighbour settles in", "Number four Birch Street is occupied. Removers were assisted by %s. The occupant sent out an armchair by way of thanks, and did not come to the door." % town._alias(), 1); await st.words([["Ramon Moreno", "That's the lot. They've left you a chair. No, I've not seen them either. It was on the step when I turned round."]])
func _bet() -> void:
	var c := await st.ask(null, "League night", "Three coins a side. The empty side has its own scorecard, and it's ahead.", ["Stan's side.", "Wanda's side.", "The empty side.", "Just watching."]); st._free(null); if c > 2: return
	if Game.take("coin", 3): town.mem().bet = [c, town.crowd.today()]; Sfx.play("coin", p.chest()); Game.tell("Three coins on %s" % ["Stan's side", "Wanda's side", "the empty side"][c])
	else: Game.tell("You need 3 coins", "warn")
func winner(day: int) -> int: return absi(("league%d" % day).hash()) % 7 % 3
func _push() -> void:
	var c := await st.ask(null, "Lou Ferrante", "It's got a cough. You any good with a cough?", ["Push.", "Give it a strip of nails." if Game.count("nails") >= 5 else "Hit it with something.", "Sorry about your van."]); st._free(null); if c == 2: return
	if c == 1 and Game.count("nails") >= 5: Game.take("nails", 5)
	p.model.play("use"); Sfx.play("breaker", p.chest(), 2); done("broke", "helped"); _like(["lou", "ozzie"]); Game.give("coin", 3); town.news("Van starts", "A van on Jubilee Avenue started at %s after eleven attempts and one passer-by." % Town.clock(town.hour())); await st.words([["Lou Ferrante", "There she goes. Here, take that, and come by the shop. I'll look at what you've got and not ask where you got it."]])
func _dance() -> void:
	p.model.play("dance"); await get_tree().create_timer(2.2).timeout; if not on("party"): return
	done("party", "danced"); _like(["lorraine", "grant", "vivian", "nia"], 2); Game.rep("fear", -1); Game.deed("Danced on the Haverfords' lawn."); town.news("Haverford evening \"the same as ever\"", "Guests at Court Street danced until eleven. Among them was %s, whom several people had been told not to look at, and who was, it is agreed, a lovely mover." % town._alias(), 2); await st.words([["Lorraine Haverford", "Oh, you CAME. Nobody ever comes. I mean, everybody comes. Nobody ever comes in from outside."], ["Lorraine Haverford", "If you're ever out by the mill on a Tuesday, late, and you see the Merriweathers: don't let them see you first. There. That's my party piece."]])
func _card() -> void:
	var c := await st.ask(null, "Toby Farrow's card", "It has a rocket on it. Everybody has signed it. Some of them have signed it several times.", ["Put two coins in.", "Sign it.", "Leave it."]); st._free(null); if c == 2: return
	if c == 0 and not Game.take("coin", 2): Game.tell("You need 2 coins", "warn"); return
	done("birthday", "gave" if c == 0 else "signed"); _like(["toby", "janet"], 2 if c == 0 else 1); town.news("Toby Farrow, eight", "Toby Farrow of Birch Street was eight on Sunday. Cards were received from everybody, and one from %s." % town._alias()); await st.words([["Toby Farrow", "Are you a grown-up in there or is it another one all the way down?"], [People.you(), "I haven't looked."], ["Toby Farrow", "I made the whole town in the sand. You're in it. I put you by the big tree so you'd have somewhere."]])
func _words() -> void:
	var c := await st.ask(null, "Shelly Dunne", "What? WHAT? Go on, then. You've got a face like you've an opinion.", ["\"He's frightened of step three.\"", "\"She's been doing it on her own.\"", "\"Give me the instructions.\"", "Walk on."]); st._free(null); if c == 3: return
	done("argue", "helped"); _like(["rick", "shelly"], 2); Game.deed("Built a cot on somebody's lawn."); town.news("Cot completed", "A cot was finished on the lawn of 21 Alder Street at %s last night. Neighbours applauded, then went in." % Town.clock(town.hour()), 1); await st.words([["Rick Dunne", ["I'm not frigh- all right. All right. What if it's like everybody else here? What if it just stays the size it is?", "...Yeah. Yeah, I've been at the garage. I've been at the garage on purpose.", "It's in Swedish. It's been in Swedish the whole time."][c]], ["Shelly Dunne", "Hold that end. No, that end. You as well, whatever you are."], ["", "It takes forty minutes. There is one screw left over. None of you mention it."]])
func _purchase(it: String, n: int) -> void: if town.buy(it, n): if state("sale") in ["", "seen"]: town.mem().sale_day = town.crowd.today()
## Frank, wherever he has got to. Called by the crowd when you speak to him while he is lost.
func frank(n: NPC) -> bool:
	if not on("lost"): return false
	await st.ui.say("Frank Loomis", "They've moved my machine. I only came for the paper and I thought I'd see if they needed me. They don't answer.", n); var c := await st.ask(n, "Frank Loomis", "What time's the whistle?", ["Edith's looking for you, Frank.", "The mill shut in 1979.", "(Leave him to it.)"]); if c == 2: st._free(n); return true
	await st.ui.say("Frank Loomis", ["Is she? Is it that late? ...She'll have the light on. She leaves it on, you know, in case.", "Did it? Oh. Then who's been clocking me in?"][c], n); done("lost", "found"); st._free(n); town.crowd.detour("frank", town.crowd.hour(), 29.0, "b13_porch:talk*300"); town.crowd.detour("edith", town.crowd.hour(), 29.0, "b13_porch:talk*300"); _like(["frank", "edith"], 3); Game.rep("fear", -1); Game.s.points += 1; Game.deed("Found Frank Loomis."); town.news("Loomis home", "Mr F. Loomis was home by %s, with a newspaper. He was found by %s, who had thought to look where he used to be." % [Town.clock(town.hour()), town._alias()], 2); Game.tell("Frank is on his way home. A point to spend", "receiver"); return true
func _watching() -> void:
	var q := p.global_position.distance_to(level.mark("mill_yard2")); if q < 6.5 and not p.model.visible == false:
		done("meet", "caught"); Sfx.play("sting"); Game.rep("fear", 1); for id: String in E.meet.cast:
			var n: Variant = town.crowd.R[id].n; if n != null and is_instance_valid(n): n.bark_cd = 0; n.say("You're early.", 3.5)
			town.crowd.detour(id, town.crowd.hour(), 29.0, ".porch:peer*400")
		Game.note("Four of them, at the mill, after midnight. They turned round all at once and told me I was early. Then they walked home, in step."); return
	stare += .5 if q < 26 else 0.0; if stare >= 9.0:
		stare = 0; done("meet", "watched"); Game.s.points += 1; Game.tell("You watched, and were not seen. A point to spend", "receiver"); await st.words([["", "They do not speak. They stand in the yard with their faces to the wall of the mill, as if it had a window in it."], ["", "Every few minutes one of them says a name. It is always somebody who lives here. Then the others breathe out."]]); Game.note("Miss Pruitt, Mr Ashworth and the Merriweathers stand at the mill after midnight and say our names. Nobody else seems to be meant to know.")
func ring(q: String) -> bool: # did this telephone belong to one of ours?
	if q != "com_phone" or not on("phone"): return false
	st.ring_at = ""; done("phone", "answered"); var i := absi(("ph%d" % town.crowd.today()).hash()) % LINES.size(); await st.ui.say("Receiver", LINES[i]); var c := await st.ask(null, "Receiver", "Are you still there?", ["Who is this?", "Yes.", "(Put it down gently.)"]); if c < 2: await st.ui.say("Receiver", ["Somebody who used to live in your house.", "Good. Look in the tray."][c])
	if c == 1: Game.give("coin", 4)
	Game.note("The telephone on the Commons: \"%s\"" % LINES[i]); return true
# ---------------------------------------------------------------- what happened without you
func _after(e: String, day: int, seen: bool) -> void:
	town.mem().last_hap = e
	match e:
		"move": town.news("New neighbour, unseen", "Somebody has moved into number four Birch Street. The removers say the house was already furnished when they got there. They unpacked anyway.", 1)
		"phone": st.ring_at = "" if st.ring_at == "com_phone" else st.ring_at; town.news("Telephone rings itself out", "The box on the Commons rang for an hour and a half yesterday. Residents counted. It was an even number.")
		"argue": town.mem().rick_out = day + 3; town.news("Lawn dispute, no winner", "Voices were raised at 21 Alder Street. Mr R. Dunne has taken a bag to Mr Doyle's. A cot remains in its box.", 1)
		"lost": town.mem().frank_still = true; town.crowd.recast(); town.news("Loomis returns", "Mr F. Loomis was in his own chair at five this morning. Mrs Loomis says he is very well, and very punctual, and that she would like somebody to come and have a look at him.", 2)
		"league":
			var w := winner(day); town.news("League: %s" % ["Kowalczyk by nine", "Krol by a pin", "Nobody, again"][w], ["Mr S. Kowalczyk's side took Thursday's league by nine pins. He has been carrying the ball about all day.", "Ms W. Krol's side won by a single pin, which fell late, and by itself.", "Thursday's league was won by the side with nobody on it. The side has declined to be photographed."][w], 1); if town.mem().has("bet"):
				var b: Array = town.mem().bet; town.mem().erase("bet"); if b[0] == w: Game.give("coin", 8); Game.tell("The league paid out: eight coins", "receiver")
				else: Game.tell("The league result is in. Your three coins stayed at the lanes", "note")
		"broke": town.news("Van abandoned, then not", "A van left on Jubilee Avenue at half past ten had gone by eleven. Mr L. Ferrante has it. Mr L. Ferrante had been at home.")
		"party": town.news("Haverford evening \"the same as ever\"", "Dancing on the lawn at Court Street until eleven. The record is understood to have finished at some point." if seen else "Guests at Court Street report a marvellous time. Asked for details, they looked at each other.", 1)
		"birthday": town.news("Toby Farrow, eight", "Toby Farrow of Birch Street was eight on Sunday. There was cake. There was one slice left over, and it was labelled.")
		"sale": town.news("Yard sale clears", "Everything on the lawn at %s went by one o'clock%s." % [Plan.address(yard(day)), "" if town.mem().get("sale_day", -1) != day else ", some of it to %s" % town._alias()])
		"meet": town.mem().slept = day; town.news("Grass flattened at mill", "Four patches of grass at the mill have been stood on. The grass was stood on for some time. The feet were side by side.")
# ---------------------------------------------------------------- word gets round
func soon() -> Array: # [event, day, hours away], nearest first
	var o := []; var T := town.crowd.hour(); for day in [town.crowd.today(), town.crowd.today() + 1]: for e: String in E: if due(e, day) and state(e, day) == "": var q: float = (day - town.crowd.today()) * 24.0 + E[e].h[0] - T; if q > -1.0 and q < 20: o.append([e, day, q])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2]); return o
func tip() -> String:
	var L := soon(); if L.is_empty(): return ""
	var q: Array = L[randi() % mini(3, L.size())]; return (E[q[0]].tip % Plan.address(yard(q[1]))) if q[0] == "sale" else E[q[0]].tip
func cards() -> Array:
	var o := []; for q: Array in soon(): if q[0] in ["league", "party", "birthday", "sale", "lost", "move"]: o.append(["Noticeboard", "%s, from %s. %s" % [E[q[0]].n.to_upper(), Town.clock(E[q[0]].h[0]), (E[q[0]].tip % Plan.address(yard(q[1]))) if q[0] == "sale" else E[q[0]].tip]])
	return o.slice(0, 3)
