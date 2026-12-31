class_name JobExtra
extends Job
## 5 Alder Street has one tenant and is charged for two. The order says to make it come out right. It does not say how to read that.
var got: Array = []; var rent := 0.0
func _init() -> void: id = "extra"
func data() -> Dictionary: return {place = "5 Alder Street", face = "irma", n = "One Too Many", by = "From the Receiver, by telephone. Irma Tull, 5 Alder Street.", order = "There is one more tenant at number five than there is rent. Make it come out right.", lead = ("Any phone, or June Pike, has" if Game.flag("filed") else "June Pike, at the Address Office, has") + " a small one: a sum that does not come out at 5 Alder Street.",
	about = "Miss Tull teaches the piano. She lives alone, and is charged for two. The Receiver reads an order the way that suits it. You are allowed to read it back.",
	ends = {struck = "You read the order back to the Receiver, correctly. A name was struck off, and nobody was.", evicted = "Miss Tull was asked to leave, and left.", went = "Teddy Tull finished his piece and went home.", held = "The rent came to collect. You did not let it in.", taken = "Nobody was at the door. Number five is let to nobody now."}}
func irma() -> bool: return not (Game.s.town.get("absent", []) as Array).has("irma")
func night() -> bool: var h := town.hour(); return h >= 21.0 or h < 4.5
func refused() -> bool: return q().get("no", -9) is float or q().get("no", -9) is int and int(q().get("no", -9)) > -9
func obj() -> String:
	if refused(): return "The rent comes for Miss Tull tonight, after ten. Be at 5 Alder Street."
	var n := (q().know as Array).size(); return "Find out who the second tenant at 5 Alder Street is. (%d known%s)" % [n, "; enough to argue with, on any phone" if n >= 2 else ""]
func targets() -> Array: return [[level.mark("s2_step"), "5 Alder"]] + ([[level.mark("street_phone"), "Phone"]] if (q().know as Array).size() >= 2 and not refused() else [])
func facts() -> Array: return [["post", "Harold Finkel delivers to two names there. T. Tull gets one letter a year, from the bank."], ["bank", "Samuel Okafor: she has paid for two since 1941. The second is a brother. He would be sixty-six. He is on the books as nine."], ["music", "The recital programme lists five pupils. The fifth is Teddy, every year, with the same piece."], ["irma", "Miss Tull says it herself: if she stops paying for him, there will be nobody anywhere who has him written down."], ["boy", "He practises after nine at night, in the front room. He is keeping very good time."]]
func ways() -> Array:
	var n := (q().know as Array).size(); return [["Read it back", "A tenant is a person. An extra tenant can be a mistake in the writing. Ring up and say so, with proof.", n >= 2, "two things you can prove (%d so far)" % n], ["Give notice", "Tell Miss Tull to go. It is what the Receiver means by it. She will not be back.", true, ""], ["Hear him out", "Somebody plays in there after nine. Ask him what he is waiting for.", night() or knows("boy"), "it has to be after nine at night"], ["Refuse", "Tell the Receiver no. It sends the rent to collect in person, that night. Stand in the door.", true, ""]]
func whens() -> Array: return [["Wait for morning, half past eight", 8.5], ["Wait for nine at night", 21.0]]
func calls() -> Array:
	if q().st == "": return [["Have you anything small?", func() -> void: await offer("Receiver")]] if Game.flag("filed") else [] # it does not know you yet. June does
	if not on() or refused(): return []
	return [["About 5 Alder Street.", _argue]]
func offer(who: String, n: NPC = null) -> void:
	await hears(n, who, ["There is one more tenant at number five than there is rent. Make it come out right."] if who == "Receiver" else ["Small one, since you ask. Five Alder. The sum's out by one, and it's been out since before my mother had this desk. It wants it to come out right. It didn't say how. It never does.", "I'd go and look, before you do anything it'd be pleased with."]); st.ui.end_talk(); begin("One Too Many. Irma Tull at 5 Alder Street is charged for two and there is one of her. The Receiver wants it to come out right.")
func _argue() -> void:
	var R := "Receiver"; var K: Array = q().know; var c: int = await st.ask(null, R, "Five Alder Street. One tenant over. Is it done.", ["The extra one is a name. Strike the name." , "There is nobody extra. Leave her alone.", "I won't do it.", "Not yet."])
	match c:
		0:
			if K.size() < 2: await hears(null, R, ["That is an opinion. We have a great many opinions. We keep them in the basement.", "Bring two things that are written down, or that somebody will say."]); return
			await hears(null, R, ["Read us what you have."]); await hears(null, People.you(), [facts().filter(func(f: Array) -> bool: return f[0] == K[0])[0][1], facts().filter(func(f: Array) -> bool: return f[0] == K[1])[0][1]]); await hears(null, R, ["...", "The order says a tenant. A tenant pays, or sleeps, or answers the door. He does none of these. He plays.", "The order stands. The reading was ours, and it was wrong. Strike him from the rent. She may keep him anywhere else she likes."])
			Game.setf("read_back"); Legend.move("trust", 12); Legend.move("known", 6); town.like("l_irma", 3); town.news("Exchange admits to a misreading", "The Address Office has corrected an entry of fifty-seven years' standing at 5 Alder Street. It is thought to be the first time. Miss I. Tull will be refunded, in coins.", 2); Game.give("coin", 5); close("struck"); st.ui.end_talk(); await st.words([["", "It can be told that it is wrong. You will want to remember that."]])
		1: await hears(null, R, ["Then where does the other one go. You have said what is not so. We asked for what is."])
		2: await _refuse()
func _refuse() -> void:
	q().no = int(Game.s.day) if town.hour() < 22.0 and town.hour() > 5 else int(Game.s.day) + (1 if town.hour() >= 5 else 0); await hears(null, "Receiver", ["You are allowed to. It is in the terms.", "Somebody will be round for the rent tonight. After ten. They are not a department. They are only what is owed."]); Game.note("I refused to clear 5 Alder Street. Something is coming to collect instead, after ten tonight."); Legend.move("trust", 4); st.ui.hud.objective(st.obj()); Game.save()
func asks(who: String) -> Array:
	if who == "june" and q().st == "": return [["Have you anything small?", func() -> void: await offer("June Pike", st.npcs.get("june"))]]
	if not on(): return []
	var n: NPC = town.crowd.R[who].n if town.crowd.R.has(who) else null
	match who:
		"harold": if not knows("post"): return [["Who lives at 5 Alder?", func() -> void: await hears(n, "Harold Finkel", ["Two names on the box. I. Tull and T. Tull. T. Tull gets the one letter a year, from the bank, and it's always gone when I look back.", "I've never met T. I've never asked. You start asking, on this round, you'd never get done."]); learn_("post", "Harold delivers to two names at 5 Alder. T. Tull gets one letter a year, from the bank.")]]
		"samuel": if not knows("bank"): return [["The Tull account.", func() -> void: await hears(n, "Samuel Okafor", ["I shouldn't. ...She's paid for two since 1941. Same day, every month. The second name is Edward. He's her brother.", "He'd be sixty-six. We have him down as nine. I raised it once. I was asked, very politely, by telephone, to lower it."]); learn_("bank", "Samuel at the bank: Miss Tull has paid for a brother since 1941. He is still nine.")]]
		"irma":
			var O := []; if not refused():
				O.append(["You're charged for two.", func() -> void: await hears(n, "Irma Tull", ["Yes. I pay it, too. ...He went through the ice when he was nine, and the Office sent a form asking was he still at this address.", "I put yes. If I stop, there'll be nobody anywhere who has him written down. It's only four dollars."] if (q().know as Array).size() else ["It's an old house. It was charged for before I was in it. Will that be all?"]); if (q().know as Array).size(): learn_("irma", "Miss Tull pays her dead brother's rent so that somebody still has his name.")])
				O.append(["The Office wants the house back. Tonight.", func() -> void: await _evict(n)])
			else: O.append(["Somebody's coming tonight. Stay upstairs.", func() -> void: await hears(n, "Irma Tull", ["I've a poker. I'm not saying I'd be any use with it. I'm saying I have one."]); town.like("l_irma", 1)])
			return O
	return []
func _evict(n: NPC) -> void:
	var c: int = await st.ask(n, "Irma Tull", "I see. Is there a form? ...Do I get to leave a note, for whoever has the piano?", ["Go on. Pack.", "No. Forget I said it."]); if c != 0: await hears(n, "Irma Tull", ["I don't think I will. But I'll be civil about it."]); return
	await hears(n, "Irma Tull", ["He won't know where I've gone, you see. He's not good with addresses."]); Legend.move("fear", 14); Legend.move("trust", -16); Game.rep("office", 2); Game.give("coin", 8); town.news("Music teacher leaves after 57 years", "Miss I. Tull of 5 Alder Street has gone, and did not say where. Neighbours report that somebody is still practising.", 3); close("evicted"); st.ui.end_talk(); J.absent("irma", true)
func setup() -> void:
	got = []; rent = 0.0; if on(): q().sent = false # a file opened again that night: they are still coming
	st.add(level.off("s2_up0_mid", Vector3(.6, .9, 0)), "Read the recital programme", func() -> void: await st.words([["", "PUPILS OF MISS I. TULL. Four names, and four pieces. Then a fifth, in ink, in the place where there is a fifth every year since they started printing it."], ["", "TEDDY. He will be playing the same one."]]); learn_("music", "The recital programme at 5 Alder has a fifth pupil, Teddy, every year, always the same piece."), "sheet_paper", {r = 1.7, hide = true, cond = func() -> bool: return on() and not knows("music")})
	st.add(level.off("s2_stand", Vector3(0, 1.0, 0)), "Listen to whoever is playing", boy, "", {r = 2.0, cond = func() -> bool: return on() and night()})
func boy() -> void:
	var T := "Teddy Tull"; st._hold(null); Sfx.play("act_strum_2", level.mark("s2_stand"), -4); learn_("boy", "Somebody nine years old plays in the front room at 5 Alder after nine at night. He keeps very good time."); await hears(null, "", ["There is no piano in here. It was sold in 1960. It is being played very well."]); await hears(null, T, ["I'm not allowed to stop till she says. She doesn't say. She just listens."])
	var c: int = await st.ask(null, T, "Is it you that's come about the rent?", ["You've finished, Teddy. It was perfect.", "Keep playing. I'll see to the rent.", "What happens when you stop?"])
	if c == 2: await hears(null, T, ["I think it's just quiet. I don't mind quiet. I mind if she minds."]); c = await st.ask(null, T, "Was it all right, though? The middle bit?", ["It was perfect. You can go home.", "Play it once more for her."])
	if c == 0: await hears(null, T, ["Oh. Good. I did think so."]); await hears(null, "", ["The last note goes on for some time. Upstairs, somebody who has not cried since 1941 is getting it over with."]); Legend.move("strange", 10); Legend.move("trust", 8); town.like("l_irma", 2); town.news("Alder Street quiet after nine", "Residents near number five report the first silent evening in living memory. Miss I. Tull has bought a wireless.", 1); close("went")
	st._free(null)
func due() -> bool: var h := town.hour(); var d := int(Game.s.day); var no := int(q().no); return d == no and h >= 22.0 or d == no + 1 and h < 4.0
func tick(d: float) -> void:
	if not on() or not refused(): return
	got = got.filter(func(n: Variant) -> bool: return is_instance_valid(n)); var h := town.hour(); var late := int(Game.s.day) > int(q().no) + 1 or int(Game.s.day) == int(q().no) + 1 and h >= 4.0
	if late and got.filter(func(n: NPC) -> bool: return not n.dead).is_empty() or late and rent >= 0: _taken(); return
	if not due(): return
	var door := level.mark("s2_step"); if got.is_empty() and q().get("sent", false) == false:
		if p.global_position.distance_to(door) > 42 or Jobs.away(p.zone): return
		q().sent = true; Sfx.play("alert", door); for i in 2:
			var at := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, door + Vector3(-9.0 + 18.0 * i, 0, -7.0)); var n := st.who("rent%d" % i, "coat", at, 0.0, "coat" if i == 0 else "pin"); n.title = "What is owed"; n.routine = [{p = door, dur = 60.0, clip = "peer"}]; got.append(n); n.died.connect(func(_x: Fighter) -> void: _fell())
		Game.tell("Somebody has come about the rent", "warn"); return
	for n: NPC in got: if not n.dead and n.global_position.distance_to(door) < 2.6: rent += d; if int(rent) % 8 == 0 and fmod(rent, 8.0) < .25: n.say(["Two. There are two.", "We are only collecting.", "She did put yes."][int(rent / 8) % 3], 2.6)
	if rent > 40.0: _taken()
func _fell() -> void:
	if got.any(func(n: Variant) -> bool: return is_instance_valid(n) and not (n as NPC).dead): return
	Legend.move("trust", 14); Legend.move("notoriety", 10); town.like("l_irma", 4); town.news("Disturbance at the door of number five", "Miss I. Tull thanks the person responsible and says that she had a poker, and would have used it.", 2); close("held")
func _taken() -> void:
	for n: Variant in got: if is_instance_valid(n): n.queue_free()
	got = []; Legend.move("trust", -8); town.news("Number five found open", "The door of 5 Alder Street stood open at dawn. The kettle was warm. Miss I. Tull is not expected.", 3); Game.tell("Nobody stopped them at 5 Alder Street", "warn"); close("taken", 0); J.absent("irma", true)
