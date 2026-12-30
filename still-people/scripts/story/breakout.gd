class_name Breakout
extends Node
## The night at Weller. Forty cells, forty-one people, and an officer who has to make it come out right.
## Everything decided here is kept: who came with you, what became of the Count, whether you saw your own file. Flags all begin "pen_".
## Ways past the Count: keep out of his light, lie to him, let him count himself, call him to the wrong end of the block, or put him down.
var st: Story; var level: Level; var p: Player; var count: NPC; var t := 0.0; var say_t := 0.0; var num := 1; var busy := false; var seen_dark := false
func setup(story: Story) -> void:
	st = story; level = st.level; p = st.p; count = null; busy = false; if st.stage() != "weller": return
	var D := level.doors; D.pen_c41.locked = true; D.pen_prop.locked = not f("pen_prop"); _lights(not f("pen_dark")); _people(); _things()
func on() -> bool: return st != null and is_instance_valid(st) and st.stage() == "weller"
func f(k: String) -> bool: return Game.flag(k)
func m(k: String) -> Vector3: return level.mark("pen_" + k)
func _lights(full: bool) -> void:
	for i in 7: LightField.set_group("pen_%d" % i, full)
	LightField.set_group("pen_red", not full); level.rebake(level.homes.pen.kits)
func obj() -> String:
	if not f("pen_hole"): return "Find a way out of cell 41."
	if not f("pen_dark"): return "Cell 40 has a door that opens."
	if f("pen_pipe"): return "Climb out."
	if f("pen_box"): return "The laundry drains somewhere. Find where."
	if f("pen_prop"): return "Your things are in box 41."
	if Game.has("countykey"): return "The property room is at the far end of the block."
	return "The Count is walking the block. The property key hangs in the officers' room."
func targets() -> Array:
	if not f("pen_hole"): return [[m("hole"), "Something loose"]]
	if not f("pen_dark"): return [[m("n40"), "Cell 40's door"]]
	if f("pen_pipe"): return [[m("out"), "Hatch"]]
	if f("pen_box"): return [[m("grate"), "Drain"]]
	if f("pen_prop"): return [[m("box41"), "Box 41"]]
	return [[level.doors.pen_prop.center(), "Property"]] if Game.has("countykey") else [[m("key"), "Officers' room"]]
# ---------------------------------------------------------------- who is in tonight
func _people() -> void:
	var d := st.who("dell", "dell", "pen_dell" if not f("pen_dell") else "pen_dell2", PI); d.title = "Dell Pruitt"; d.talk_label = "the man in forty" if not f("met_dell") else "Dell"; d.on_talk = dell; d.routine = [{p = d.position, yaw = PI, clip = "peer" if not f("pen_dell") else "", dur = 30.0}]
	var b := st.who("boyd", "boyd", "pen_boyd" if not f("pen_boyd") else "pen_wash", PI / 2); b.title = "Officer Boyd"; b.talk_label = "the officer" if not f("met_boyd") else "Boyd"; b.on_talk = boyd; b.routine = [{p = b.position, yaw = PI / 2, clip = "", dur = 30.0}]
	var y := st.who("penny", "penny", "pen_ines", 0); y.title = "Penny Route"; y.talk_label = "somebody in a hurry" if not f("met_penny") else "Penny"; y.on_talk = penny; y.routine = [{p = m("ines"), yaw = 0.0, clip = "tend", dur = 9.0}, {p = m("box12"), yaw = 0.0, clip = "tend", dur = 7.0}]
	var r := st.who("mercy", "mercy", "pen_sump", 0); r.title = "Mercy Raine"; r.talk_label = "somebody under an umbrella" if not f("met_mercy") else "Mercy"; r.on_talk = mercy; r.position.x -= 2.2; r.routine = [{p = r.position, yaw = PI, clip = "peer", dur = 30.0}]
	if f("pen_dark") and str(Game.s.flags.get("pen_count", "")) in ["", "true"]: _count()
	elif Game.s.flags.get("pen_count", "") == "self": var c := st.who("countd", "count", "pen_mid", PI / 2); c.title = "The Count"; c.talk_label = "the Count"; c.on_talk = func(n: NPC) -> void: await st.talk(n, [["The Count", "Forty. And one to do the counting. It was always the same one. I kept leaving him off."]]); c.routine = [{p = m("mid"), yaw = PI / 2, clip = "", dur = 30.0}]
func _count() -> void:
	count = st.who("count", "count", "pen_west", -PI / 2, "coat"); count.title = "The Count"; count.max_hp = 64.0; count.hp = 64.0
	var R := []; for q: Array in [["west", 0.0], ["n38", PI], ["n40", PI], ["n41", PI], ["east", 0.0], ["mid", 0.0]]: R.append({p = m(q[0]), yaw = q[1], clip = "peer", dur = 3.4})
	count.routine = R; count.died.connect(func(_x: Fighter) -> void: settle("dead"))
func _things() -> void:
	st.add("pen_bed", "Read the wall", func() -> void: await st.words([["", "Somebody has kept count above the bunk. Hundreds, in fives. The last mark is still white, and there is plaster under your own fingernail."]]); Game.setf("pen_wall"), "", {r = 1.5, minor = true})
	st.add("pen_hole", func() -> String: return "Pull the panel off" if not f("pen_hole") else "Look through the hole", hole, "", {r = 1.6, cond = func() -> bool: return not f("pen_hole")})
	st.add("pen_key", "Take the property key", func() -> void: Game.give("countykey"); level.doors.pen_prop.key = "countykey"; st.ui.hud.objective(obj()), "", {cond = func() -> bool: return not Game.has("countykey") and not f("pen_prop")})
	level.doors.pen_prop.key = "countykey"
	st.add("pen_mic", "Speak on the block microphone", mic, "", {r = 1.6, cond = func() -> bool: return f("pen_dark") and count != null and is_instance_valid(count) and not count.dead})
	st.add("pen_file", "Read the register", register, "", {r = 1.6}); st.add("pen_drawer", "Look for your photograph", photo, "", {r = 1.6})
	st.add("pen_box41", "Open box 41", box, "", {r = 1.6, cond = func() -> bool: return not f("pen_box")}); st.add("pen_out", "Climb out", out, "", {r = 1.9})
	st.add("pen_cot", "Take the blanket and the mop", func() -> void: Game.setf("pen_mop"); Game.give("mop"); p.set_weapon("mop"); st.hint("pen_arm", "%s swings what you are holding. Hold it for a heavy blow. %s blocks." % [Cfg.label("light"), Cfg.label("block")]), "", {r = 1.6, cond = func() -> bool: return not f("pen_mop")})
func register() -> void:
	await st.words([["", "East block. Forty cells, forty names, a tick for each. Under the fortieth somebody has ruled a line in chalk and written 41, and no name."], ["", "Tonight's count is signed forty times, in the same hand, getting smaller. In the box marked COUNTED BY there is nothing. He has never put himself down."]]); Game.setf("pen_reg"); Game.note("The night officer's register. Forty names and a chalk 41. Whoever does the counting has never counted himself.")
func photo() -> void:
	await st.words([["", "Forty photographs in forty envelopes. The forty-first envelope has one too. It is of the height chart. The light has gone round somebody who was not there."], ["", "On the back, in pencil: BORN CARBON HILL. PARENTS LIVING. SEE WELLER TELEVISION. The date is a year from now."]]); if not f("pen_photo"): Game.setf("pen_photo"); Game.note("My photograph at Weller is of an empty chart. On the back: born Carbon Hill, parents living, see Weller Television. Dated a year from now."); Game.s.points += 1; Game.tell("Skill point earned", "skill")
# ---------------------------------------------------------------- the opening, before you have a face
func opening() -> void:
	st.talking = true; p.control = false; st.ui.hud.muted = true; p.cam_free = true; p.model.visible = false; Sfx.loop("music_night")
	var R = Recipe.presets()["Low Star"].duplicate(true); R.slots = {top = Recipe.part("tee", "#8a8578"), bottom = Recipe.part("trousers", "#8a8578", "", "cloth"), m_shell = Recipe.part("shell_hood", "#8a7a60", "#3a2a1c", "burlap", {wear = .6})}; Game.s.recipe = R; p.apply_look()
	_shot(m("g_in") + Vector3(-2.2, 1.35, 1.0), m("g_in") + Vector3(-3.7, .85, -.95), m("g_in") + Vector3(-2.9, 1.1, -.2), 9.0); await st.ui.fade_to(0, 1.2)
	await st.ui.say("Weller Television", "Good evening. It is ten past two. Weller County Correctional reports a full house: forty beds, forty names, and everybody in one of them."); await _cut()
	_shot(m("west") + Vector3(0, 1.7, 0), m("east") + Vector3(0, 1.5, 0), m("west") + Vector3(5, 1.6, 0), 14.0)
	await st.ui.say("Weller Television", "The night officer has been asked to count again."); await st.ui.say("The Count", "Thirty-eight. Thirty-nine. Forty."); LightField.set_group("pen_5", false); LightField.set_group("pen_6", false); level.rebake(["pen_block"]); Sfx.play("breaker", m("mid"), 2); await st.ui.say("The Count", "Forty-one."); await _cut()
	p.place(m("stand") + Vector3.UP * .05, 0); p.facing = PI; p.model.rotation.y = 0.0; p.facing = 0.0; p.model.visible = true; _shot(m("plate") + Vector3(.15, 1.5, .5), m("stand") + Vector3(0, 1.35, 0), m("plate") + Vector3(.05, 1.45, .1), 9.0)
	await st.ui.say("Officer Boyd", "This one came out blank. The chart's there, the light's there. We'll need another."); await st.ui.say("Officer Boyd", "Take the bag off. Look at the lens. Whoever you are.")
	Sfx.play("neon_tick"); st.ui.end_talk(); await st.ui.fade_to(1, .12); _uncut(); st.talking = false
func _uncut() -> void: if tw: tw.kill()
var tw: Tween
func _cut() -> void: st.ui.end_talk(); await st.ui.fade_to(1, .35); _uncut(); st.ui.fade_to(0, .5)
func _shot(from: Vector3, look: Vector3, to: Vector3, sec: float) -> void:
	p.cam.fov = 55; level.follow(from); p.cam.look_at_from_position(from, look); tw = create_tween(); tw.tween_method(func(u: float) -> void: var a := from.lerp(to, u); p.cam.look_at_from_position(a, look); level.follow(a), 0.0, 1.0, sec)
## the photograph is taken; you wake in the cell it was taken for
func begin() -> void:
	p.cam_free = false; p.model.visible = true; p.control = true; st.ui.hud.muted = false; LightField.set_group("pen_5", true); LightField.set_group("pen_6", true); level.rebake(["pen_block"]); p.apply_look(); p.place(m("cell") + Vector3.UP * .05, PI); p.set_weapon("hands")
	st.go("weller"); await st.ui.fade_to(0, 1.2); st.hint("pen_1", "Move and look about. %s uses whatever you are facing." % Cfg.label("interact"))
func hole() -> void:
	Game.setf("pen_hole"); Sfx.play("shell", m("hole")); Game.make_noise(m("hole"), 3, "step", p); await st.words([["A voice, through the wall", "Mind the edge, it bites. You'll want to be flat. Everybody does, in here."]]); st.ui.hud.objective(obj()); st.hint("pen_2", "Hold %s, or tap it twice, to lie flat. Crawl through. The same key stands you up." % Cfg.label("crouch"))
func dell(n: NPC) -> void:
	st._hold(n); var W := "Dell Pruitt"; if not f("met_dell"):
		Game.setf("met_dell"); n.talk_label = "Dell"; await st.ui.say(W, "There. Company. I'm Dell. I'm in for a telephone. Not stealing one. Answering it.", n); await st.ui.say(W, "You're forty-one. There isn't a forty-one. They chalked it on Tuesday and by Wednesday there was a cell behind it.", n); await st.ui.say(W, "He's been round nine times tonight to make it forty. He isn't an officer, he's just what does the counting. Don't be stood up in his light when he gets to the end.", n); Game.note("Dell Pruitt, cell 40. Says my cell was not there until they chalked the number on it. Something in uniform is trying to make the count come out right.")
	if f("pen_dell"): await st.ui.say(W, "Right behind you. I'm good at behind.", n); st._free(n); return
	if f("pen_prop") or Game.s.flags.get("pen_count", "") is String and Game.s.flags.get("pen_count", "") != "":
		if await st.ask(n, W, "Is it clear? Tell me it's clear. You can lie, I'd still like to hear it.", ["It's clear. Come on.", "Stay here. It's safer."]) == 0: _comes("dell", n, "He came out of forty with his shoes in his hand.")
		else: await st.ui.say(W, "It's not. But thank you for the shape of it.", n)
	else:
		var c := await st.ask(n, W, "The door's not locked. I put soap in the bolt in August. I've just never fancied it on my own.", ["What gets him off the block?", "How do I hide in here?", "I'll come back for you."])
		if c == 0: await st.ui.say(W, "The microphone in the officers' room. He does what it says, it's all he's got. Tell him a number and he'll go and check it.", n)
		elif c == 1: await st.ui.say(W, "Under the bunk in thirty-eight. In the wardrobe in thirty-seven, there's a mop in there as well. He only counts what's in the light.", n)
		else: await st.ui.say(W, "People do say that. All right.", n)
	st._free(n)
func boyd(n: NPC) -> void:
	st._hold(n); var W := "Officer Boyd"; if not f("met_boyd"): Game.setf("met_boyd"); n.talk_label = "Boyd"; await st.ui.say(W, "Don't. Don't tell me your number. If I know it I've got to write it down, and he'll read it.", n); await st.ui.say(W, "I'm days. I only came back for my flask. There's no night officer at Weller. There's been no night officer since the budget.", n)
	if f("pen_boyd"): await st.ui.say(W, "After you. No, really. After you.", n); st._free(n); return
	var O := ["Who is out there, then?", "Come with me.", "Stay under the lamp."]; var c := await st.ask(n, W, "He walks up and down and makes it add up.", O)
	if c == 0: await st.ui.say(W, "He's in the register. No, that's it, he's not. Read who it's counted by. I showed the warden that and the warden went on leave.", n)
	elif c == 1:
		if f("pen_reg") or str(Game.s.flags.get("pen_count", "")) in ["forty", "self", "dead"]: _comes("boyd", n, "He left his keys on the hook and his hat on the camera.")
		else: await st.ui.say(W, "Past that? You find out what he is, then ask me.", n)
	else: await st.ui.say(W, "It's a good lamp.", n)
	st._free(n)
func _comes(id: String, n: NPC, note: String) -> void:
	Game.setf("pen_" + id); Legend.move("trust", 5); await st.ui.say(n.title, {dell = "Shoes off. Trust me. I've had a lot of time to think about shoes.", boyd = "Right. Right. I'm off shift, is what I am. I've been off shift since two."}[id], n); Game.note(note); n.routine = [{p = m("dell2" if id == "dell" else "wash"), yaw = PI, clip = "", dur = 60.0}]; n.ri = 0; n.rt = 0; Game.tell("%s is coming with you" % n.title, "witness")
func penny(n: NPC) -> void:
	st._hold(n); var W := "Penny Route"; if not f("met_penny"): Game.s.flags.met_penny = true; await st.ui.say(W, "Can't stop. Room seven, out by the laundry, back by the count. Only there's no back tonight, is there? He's counting it WRONG.", n)
	var c := await st.ask(n, W, "Your lot's in forty-one. It wasn't there yesterday either. Four seconds. Ask.", ["Which way is out?", "You leave every night. Why come back?", "Who else has gone?"])
	if c == 0: await st.ui.say(W, "Laundry. There's a grate under the sign that says sealed. It's sealed the way a letter is. Flat on your front, straight on, and up at the wet end.", n)
	elif c == 1: await st.ui.say(W, "Somebody has to be the one who comes back or it isn't leaving, it's just getting lost. ...I'm not coming back.", n); town_like("penny", 1)
	else: await st.ui.say(W, "The whole Annex. Nine's in the televisions. Eleven took her machine. Billie said goodbye to me on Monday, so. That's when I packed.", n); Game.note("The Annex at Weller is empty: Penny Route, Mercy Raine, Channel Nine, Billie Glass, two more. They were all going to the same town.")
	st._free(n)
func town_like(id: String, x: int) -> void: st.town.like(id, x)
func mercy(n: NPC) -> void:
	st._hold(n); var W := "Mercy Raine"; if not f("met_mercy"): Game.s.flags.met_mercy = true; await st.ui.say(W, "Mind. It's wet this end. It wasn't, before me.", n)
	var c := await st.ask(n, W, "Up there is a car park behind a television station. I looked. Then I came down again. It had stopped raining.", ["Come up with me.", "How do I get up?", "Is that Weller?"])
	if c == 0: await st.ui.say(W, "You first. I'll bring the weather after. It isn't something you want on your back.", n); town_like("mercy", 1)
	elif c == 1: await st.ui.say(W, "Jump and hold on. If you're little there's a crate. They always leave a crate, and then they're surprised.", n)
	else: await st.ui.say(W, "It's all Weller. This is where it keeps people and that's where it shows them. The town's called something else so nobody writes.", n)
	st._free(n)
# ---------------------------------------------------------------- the first wrong thing
func _dark() -> void:
	busy = true; st.talking = true; p.control = false; Game.setf("pen_dark"); st.ui.hud.muted = true; p.cam_free = true; var a := p.global_position + Vector3(0, 1.75, 0); a.z = m("mid").z; var b := m("west") + Vector3(0, 1.45, 0); p.cam.fov = 60; p.cam.look_at_from_position(a, b)
	for i in 7: LightField.set_group("pen_%d" % (6 - i), false); level.rebake(["pen_block"]); Sfx.play("breaker", m("mid"), -4, .8 + i * .06); await get_tree().create_timer(.28, false).timeout
	LightField.set_group("pen_red", true); level.rebake(level.homes.pen.kits); Sfx.play("sting"); _count(); count.frozen = true; await get_tree().create_timer(.5, false).timeout; tw = create_tween(); tw.tween_property(p.cam, "fov", 26.0, 3.5)
	await st.ui.say("The Count", "Thirty-eight. Thirty-nine. Forty."); await st.ui.say("The Count", "There is somebody standing up."); st.ui.end_talk(); _uncut(); p.cam_free = false; st.ui.hud.muted = false; st.talking = false; p.control = true; count.frozen = false; count.last_seen = p.global_position; busy = false; st.ui.hud.objective(obj()); Game.save()
	Game.note("The lights went one at a time, and then he was there. He counts whatever he can see."); st.hint("pen_3", "%s crouches: quieter, and harder to see. Stay out of his light, or get into a bunk or a wardrobe before he looks." % Cfg.label("crouch"))
	await get_tree().create_timer(12.0, false).timeout; if on() and is_instance_valid(p) and Book.slots().size() and Book.slots()[0] != "": var A := Book.ab(Book.slots()[0]); st.hint("pen_4", "Something in you answered him. %s uses %s: %s" % [Cfg.label(Powers.ACTS[0]), A.n, A.d])
func mic() -> void:
	st._hold(null); var O := ["Forty. All present.", "Forty-one. Officers' room."]; if f("pen_reg"): O.append("Count the officer.")
	var c := await st.ask(null, "Block microphone", "The switch is warm. Out on the block the walking has stopped. He is waiting to be told.", O + ["Say nothing"])
	if c == 0:
		await st.ui.say("The Count", "Forty."); await st.ui.say("", "He says it the way other people say thank you. A door shuts at the far end, a door that was yours, and then there is no door there and never was."); settle("forty")
	elif c == 1:
		await st.ui.say("The Count", "Forty-one."); st._free(null); count.hostile_wake(m("g_in")); count.goal = m("g_in"); Game.tell("He is coming here. Be somewhere else.", "warn"); return
	elif c == 2 and f("pen_reg"): await st.ui.say("The Count", "The officer is not on the. The officer is. One."); await st.ui.say("The Count", "Forty. And one. It was me. It comes out. It comes OUT."); settle("self")
	st._free(null)
func settle(how: String) -> void:
	if str(Game.s.flags.get("pen_count", "")) != "": return
	Game.setf("pen_count", how); Game.s.points += 1; Game.tell("Skill point earned", "skill"); Game.note({"forty": "I told him forty. He was so relieved he took my cell with him.", "self": "He had left himself off. Now it comes out, and he has stopped walking.", "dead": "I put the Count down on the floor of the block. The register still says forty."}[how]); Book.learn(30)
	match how:
		"dead": Legend.move("notoriety", 14); Legend.move("fear", 8)
		"self": Legend.move("trust", 8); Legend.move("strange", 5)
		"forty": Legend.move("mystery", 12)
	if how != "dead" and is_instance_valid(count): var at := count.global_position; count.queue_free(); st.npcs.erase("count"); count = null; if how == "self": Game.s.flags.pen_at = [at.x, at.z]; _people_self()
	_lights(true); Sfx.play("breaker", m("mid")); st.ui.hud.objective(st.obj()); Game.save()
func _people_self() -> void: var c := st.who("countd", "count", "pen_mid", PI / 2); c.title = "The Count"; c.talk_label = "the Count"; c.on_talk = func(n: NPC) -> void: await st.talk(n, [["The Count", "Forty. And one to do the counting. It was always the same one. I kept leaving him off."]]); c.routine = [{p = m("mid"), yaw = PI / 2, clip = "", dur = 30.0}]
func box() -> void:
	Game.setf("pen_box"); await st.words([["", "A metre stick. Three mints. Four coins for a telephone. A coat that has been folded by somebody who liked you."], ["", "The label says HELD FOR, and then a name that is yours in the way a coat is yours: it fits, and somebody else has had it on."]]); for q: Array in [["ruler", 1], ["mints", 3], ["coin", 4]]: Game.give(q[0], q[1])
	p.set_weapon("ruler"); st.ui.hud.objective(obj()); st.hint("pen_5", "%s opens your folder. Belongings is what you carry. Powers is what you can do." % Cfg.label("journal")); Game.save()
# ---------------------------------------------------------------- out
func out() -> void:
	if busy: return
	busy = true; st._hold(null); await st.ui.say("", "The hatch is not locked. It has WELLER TELEVISION stencilled on the inside, where only somebody leaving could read it."); st.ui.end_talk(); Game.s.flags.pen_out = true; await arrive()
func arrive() -> void:
	await st.ui.fade_to(1, .8); Cfg.v.seen_weller = true; Cfg.save(); var W := []; for q: Array in [["dell", "Dell Pruitt, who answers telephones"], ["boyd", "Officer Boyd, who was off shift"]]: if f("pen_" + q[0]): W.append(q[1])
	Game.s.hour = 6.6; Game.s.day = 1; Game.setf("from_weller"); Game.s.stage = "free"; Game.s.beats.append("free"); Game.s.zone = "out"; Game.setf("j_open", false); Game.s.flags.erase("j_open"); Game.s.journal.append("Carbon Hill, ten miles from Weller and on the same telephone exchange. June Pike at the Address Office gives work to people without an address.")
	st.town.news("Weller reports nobody missing", "Weller County Correctional counted its prisoners at ten past two and again at breakfast. Both counts came to forty. A spokesman could not say who had been spoken for.", 2)
	p.hp = p.max_hp; Game.s.hp = p.hp; st.setup(); p.place(level.mark("tv_side") + Vector3.UP * .05, level.yaw("tv_side") + PI); st.talking = false; p.control = true; st.ui.fade_to(0, .8); await st.ui.card("Carbon Hill", ["You come up behind Channel Nine at twenty-five to seven, in a car park, with your own things in your own hands.", ("With you: " + ", and ".join(PackedStringArray(W)) + ".") if W.size() else "Nobody came with you.", "Weller will not say you are gone. It would have to say you were there."], "Walk into town")
	Game.save(); st.ui.hud.objective(st.obj()); st.hint("town", "The town is open. Doors can be knocked on, people talk, and %s has the map. June Pike is at the Address Office when you want work." % Cfg.label("journal"))
func _process(d: float) -> void:
	if not on() or p == null or not is_instance_valid(p) or busy or st.talking or get_tree().paused: return
	t -= d; say_t -= d; if t > 0: return
	t = .15; if not f("pen_dark") and p.zone == "pen_block": _dark(); return
	if f("pen_box") and not f("pen_pipe") and p.zone == "pen_drain": Game.setf("pen_pipe"); st.ui.hud.objective(obj()); st.hint("pen_6", "%s at a ledge takes hold of it. %s again pulls you up." % [Cfg.label("jump"), Cfg.label("jump")]); st.words([["Channel Nine, down a pipe", "AND WE'RE BACK. Forty-one. I'll be right through this wall all the way to town."]])
	if not f("pen_prop") and level.doors.pen_prop.is_open(): Game.setf("pen_prop"); st.ui.hud.objective(obj())
	if count and is_instance_valid(count) and not count.dead and count.mind == "routine" and say_t <= 0 and count.global_position.distance_to(p.global_position) < 13: say_t = 3.4; num = num % 41 + 1; count.say(["Thirty-eight.", "Thirty-nine.", "Forty.", "Forty... one."][num - 38] if num >= 38 else "%d." % num, 2.0)
