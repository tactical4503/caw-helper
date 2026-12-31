class_name JobAir
extends Job
## Tasha Vane read the weather and was asked one more question. That was Tuesday. She is still answering.
var men: Array = []; var girl: NPC; var dark := 0.0; var said := 0.0
func _init() -> void: id = "air"
func data() -> Dictionary: return {place = "Studio B, Weller Television", face = "tasha", n = "Dead Air", by = "Nobody asked. It is on every set in town.", order = "", lead = "Sit down in front of the set in the lobby of Weller Television. Something about the programme is wrong.",
	about = "Tasha Vane is being interviewed in Studio B, behind the lobby on Channel Row. The programme cannot end while there is a guest, and she cannot leave while it is on.",
	ends = {asked = "You sat in the guest's chair and asked the programme a question. It is still thinking.", cut = "The studio lost its supply for a minute. The guest did not wait for the lights.", fought = "The floor managers were put down, and the guest walked out over them.", covered = "Channel Nine interrupted the programme. He has not given it back.", swapped = "You took her chair, and answered everything. They have you on tape now.", left = "You left her on the air. She is very good at it. She is on every night."}}
func inside() -> bool: return p.zone.begins_with("stu_")
func free_() -> bool: return q().get("free", "") != ""
func obj() -> String:
	if free_(): return "Walk Tasha Vane out of Studio B, by either door."
	return "Studio B: Tasha Vane has to be able to stop." if inside() else "Get into Studio B. The lobby of Weller Television leads to it, and so does a stage door in the yard behind."
func targets() -> Array:
	if free_(): return [[level.mark("stu_in"), "Green room"], [level.mark("stu_back"), "Stage door"]]
	return [[level.mark("stu_guest"), "Set"], [level.mark("stu_tape"), "Gallery"], [level.mark("stu_fuse"), "Plant"]] if inside() else [[level.mark("tv_hall"), "Lobby"], [level.mark("tv_yard"), "Stage door"]]
func facts() -> Array: return [["watch", "She thanks him for having her. Then he asks the next one. She has thanked him forty times."], ["rule", "The tape in the gallery: every guest who ever got off asked a question, and it had no answer to give."], ["plant", "The studio runs on its own supply, in the plant room behind the set."], ["friend", "Blair Prescott was meant to be meeting her on Tuesday. On the telephone Tasha said she was live. She meant it as a joke."]]
func ways() -> Array:
	var b := town.bond("channel") >= 2 or Game.flag("rv_channel_ally"); return [["Ask it something", "Take the guest's chair. The programme asks. It has never been asked.", true, ""], ["Cut the supply", "The breaker is in the plant room. In the dark there is no programme, for about a minute.", true, ""], ["By hand", "Two floor managers, who are paid to keep it going.", true, ""], ["Let Channel Nine in", "He can break into anything, for a friend. The gallery has a patch board.", b, "Channel Nine has to think well of you"], ["Leave her", "It is a steady job. Tell the programme it can keep her.", true, ""]]
func whens() -> Array: return [["Wait for noon", 12.0], ["Wait for midnight", 0.0]]
func asks(who: String) -> Array:
	if who == "blair" and on() and not knows("friend"): return [["When did you last see Tasha?", func() -> void: await hears(town.crowd.R.blair.n, "Blair Prescott", ["Tuesday. She was going to meet me after the weather. I rang and she said, I can't, I'm live. I thought it was a joke.", "She's on my mother's set. She's on all of them. Mother says she's come on wonderfully."]); learn_("friend", "Blair rang Tasha on Tuesday. She said she was live.")]]
	return []
func setup() -> void:
	men = []; girl = null; dark = 0.0
	st.add(level.off("tv_sit", Vector3(-.2, .7, 0)), "Sit and watch", watch, "", {r = 1.7, cond = func() -> bool: return q().st == "" or on() and not knows("watch")})
	st.add(level.off("tv_hall", Vector3(1.2, 1.0, -1.2)), "Go through to Studio B", func() -> void: await enter("stu_in"), "", {r = 1.9, cond = on}); st.add("tv_yard", "Try the stage door", func() -> void: await enter("stu_back"), "", {r = 1.9, cond = on})
	st.add("stu_in", "Back to the lobby", func() -> void: await leave("tv_hall"), "", {r = 1.5}); st.add("stu_back", "Out by the stage door", func() -> void: await leave("tv_yard"), "", {r = 1.5})
	st.add(level.off("stu_guest", Vector3(0, .9, 0)), "Sit down in the guest's chair", sit, "", {r = 1.7, cond = func() -> bool: return on() and not free_()})
	st.add(level.off("stu_fuse", Vector3(0, 1.2, 0)), "Pull the studio supply", cut, "", {r = 1.8, cond = func() -> bool: return on() and dark <= 0 and not free_()})
	st.add(level.off("stu_tape", Vector3(0, 1.0, 0)), "Play the tape", tape, "", {r = 1.8, cond = func() -> bool: return on() and not knows("rule")})
	st.add(level.off("stu_patch", Vector3(0, 1.0, 0)), "Patch in Channel Nine", patch, "", {r = 1.7, cond = func() -> bool: return on() and not free_() and (town.bond("channel") >= 2 or Game.flag("rv_channel_ally"))})
	if on() and inside(): _cast()
func watch() -> void:
	st._hold(null); await hears(null, "The programme", ["We're back with Tasha. Tasha, I have to ask."]); await hears(null, "Tasha Vane", ["Well, thank you for having me."]); await hears(null, "The programme", ["We're back with Tasha."]); await hears(null, "", ["It says LIVE. She has not blinked. Behind her there is a wall with nothing behind it."]); st._free(null)
	begin("Dead Air. Tasha Vane has been interviewed on Weller Television since Tuesday. The door to Studio B is behind the lobby."); learn_("watch"); J.absent("tasha", true)
func enter(m: String) -> void: await J.go(m, 0.0); _cast(); st.hint("stu", "The programme is live. The floor managers will put out anybody who is not on the list. Behind the set it is dark.")
func _cast() -> void:
	for n: Variant in men: if is_instance_valid(n): n.queue_free()
	men = []; if not on(): return
	LightField.set_group("stu_on", true); level.rebake(level.homes.stu.kits); dark = 0.0; var R := [["w1", "w2", "w5"], ["w3", "w4", "w6"]]; if not q().get("floor", false): for i in 2:
		var n := st.who("floor%d" % i, "floor", "stu_" + R[i][0], 0.0, "foot"); n.title = "Floor manager"; var T := []; for k: String in R[i]: T.append({p = level.mark("stu_" + k), yaw = PI, clip = "peer", dur = 5.0 + i})
		n.routine = T; men.append(n); n.died.connect(func(_x: Fighter) -> void: _down())
	if is_instance_valid(girl): girl.queue_free()
	girl = st.who("tasha_", "june", "stu_seat", 0.0); girl.model.set_recipe(Locals.recipe("tasha")); girl.title = "Tasha Vane"; girl.talk_label = "Tasha"; girl.on_talk = talk_; girl.routine = [{p = level.mark("stu_seat"), yaw = 0.0, clip = "talk", dur = 60.0}]
func talk_(n: NPC) -> void:
	st._hold(n); if free_(): await hears(n, "Tasha Vane", ["Don't ask me anything. Please. Just walk."]); st._free(n); return
	await hears(n, "Tasha Vane", ["Well, thank you for having me. ...I can't stop. He hasn't finished. If I stop there's nobody on."]); var c: int = await st.ask(n, "Tasha Vane", "I do the weather. It isn't even raining.", ["I'll get you off.", "You're good at this. Stay on."])
	if c == 1: await _left(n)
	else: await hears(n, "Tasha Vane", ["He only asks. That's all it is, it's only asking."])
	st._free(n)
func _left(n: NPC) -> void:
	if await st.ask(n, "The programme", "Is the gentleman quite sure? We should be delighted. We have her down for good.", ["Quite sure.", "No."]) != 0: return
	Legend.move("fear", 8); Legend.move("trust", -14); Game.give("coin", 10); town.news("Weather to continue", "Weller Television is pleased to announce that Miss T. Vane has agreed to stay on. She was not asked twice.", 3); close("left"); st.ui.end_talk(); st._free(n); await J.go("tv_hall")
func tape() -> void: await st.words([["Guest, 1961", "And you? Are you happy, doing this?"], ["", "Then eleven seconds of a chair, and nobody in it. The next tape is another guest and the same eleven seconds. All of them asked it something."]]); learn_("rule", "Tapes in the gallery: a guest gets off Studio B by asking the programme a question. It has no answers in it.")
func cut() -> void:
	learn_("plant"); dark = 55.0; Sfx.play("breaker", p.chest(), 4); LightField.set_group("stu_on", false); level.rebake(level.homes.stu.kits); Game.make_noise(p.global_position, 14, "alarm", p); _free("cut"); Game.tell("The studio is dark. Not for long", "warn")
func _down() -> void: if men.all(func(n: Variant) -> bool: return not is_instance_valid(n) or (n as NPC).dead): q().floor = true; Legend.move("notoriety", 8); if not free_(): _free("fought")
func patch() -> void:
	learn_("plant"); await st.words([["Channel Nine", "WE INTERRUPT THIS PROGRAMME. I have waited nineteen years to say that and mean it."], ["The programme", "We'll be right. We'll be right. We'll be"]]); town.like("channel", 1); _free("covered")
	for n: NPC in men: if is_instance_valid(n) and not n.dead: n.frozen = true; n.hostile = false; n.remove_from_group("foe"); n.say("Is this us? This isn't us.", 4)
func _free(h: String) -> void:
	if free_(): return
	q().free = h; if is_instance_valid(girl): girl.say("Oh. Oh, it's stopped. Which way?", 3.5)
	st.ui.hud.objective(st.obj()); Game.save()
func sit() -> void:
	st._hold(null); var P := "The programme"; var said_ := 0; await hears(null, P, ["We're back, with somebody new. I have to ask."])
	var Q := [["Who are you, when you're at home?", ["Nobody you'd know.", "I'm from the Address Office.", "Who's asking?"]], ["And what do you want people to remember?", ["The hat.", "That I was here.", "What do you remember?"]], ["Last one. It's always the last one. Are you frightened?", ["No.", "Not of you.", "Are you?"]]]
	for i in 3:
		var c: int = await st.ask(null, P, Q[i][0], Q[i][1]); if c != 2: said_ += 1; await hears(null, P, [["How marvellous.", "Isn't that interesting. We'll come back to that.", "Lovely. Hold that. Just like that."][i]]); continue
		await hears(null, "", ["The red light stays on. Nothing comes out of the set. After eleven seconds you can hear that there was never anybody else in the room."]); await hears(null, P, ["...I don't. Nobody has. I'd have to. I'd have to look."]); learn_("rule"); Legend.move("mystery", 8); st._free(null); _free("asked")
		for n: NPC in men: if is_instance_valid(n) and not n.dead: n.frozen = true; n.hostile = false; n.remove_from_group("foe"); n.say("Has anybody got the running order?", 4)
		return
	await hears(null, P, ["That's all we have time for, and we have a great deal of time. Tasha, you've been wonderful. We've got somebody."]); Legend.move("known", 18); Legend.move("mystery", -14); Game.setf("on_tape"); st._free(null); _free("swapped"); town.news("New face on Studio B", "Viewers have warmed to a guest described as %s, who answered everything. The interview will be repeated." % town._alias(), 2)
	for n: NPC in men: if is_instance_valid(n) and not n.dead: n.frozen = true; n.hostile = false; n.remove_from_group("foe"); n.say("Lovely. That's a wrap.", 4)
func leave(m: String) -> void:
	if on() and free_():
		if is_instance_valid(girl) and girl.global_position.distance_to(p.global_position) < 7.0:
			await J.go(m); st._hold(null); await hears(null, "Tasha Vane", ["It's dark. It's really dark. That's weather, that is. I could tell you all about that.", "Thank you for having. No. Thank you."]); st._free(null); var h: String = q().free; Legend.move("trust", 14); town.like("inez", 1); Game.give("film", 3); if h != "swapped": town.news("Weather girl found outdoors", "Miss T. Vane was seen on Channel Row looking straight up. She says that it will be fine, and that she does not know, and that she likes not knowing.", 2)
			Game.s.pieces.append({slot = "top", name = "The guest's blouse, Studio B", part = {id = "puffblouse", c1 = "#e868a0", c2 = "#f0e8d8", mat = "test_card", pat = ""}, from = "air"}); close(h); girl = null; J.absent("tasha", false); _clear(); return
		Game.tell("Tasha is still in there", "warn"); return
	await J.go(m); _clear()
func _clear() -> void:
	for n: Variant in men + ([girl] if is_instance_valid(girl) else []): if is_instance_valid(n): n.queue_free()
	men = []; girl = null
func tick(d: float) -> void:
	if not inside() or not on(): return
	if girl == null or not is_instance_valid(girl): _cast()
	if dark > 0: dark -= d; if dark <= 0: LightField.set_group("stu_on", true); level.rebake(level.homes.stu.kits); Sfx.play("neon")
	if free_() and is_instance_valid(girl):
		var x := girl.global_position.distance_to(p.global_position); var to := p.global_position + (girl.global_position - p.global_position).normalized() * 1.2; girl.routine = [{p = to if x > 2.2 else girl.global_position, dur = 99}]; girl.ri = 0; girl.cfg = girl.cfg.duplicate(); girl.cfg.walk = 3.0 if x > 4 else 1.8; return
	said -= d; if said <= 0: said = 6.5; if is_instance_valid(girl): girl.say(["Well, thank you for having me.", "It'll be brighter by the weekend.", "That's such a good question."][randi() % 3], 3.0)
