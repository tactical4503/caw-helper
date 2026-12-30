class_name Supper
extends Node
## Contract 02. The Ellery house gives the same supper every night. The order is to see that everybody gets home.
## Five ways to end it: break it up; steal the film it runs on; take the empty chair and give the toast; put the missing guest on the telephone; or go down there and turn out the lights.
var town: Town; var on := false; var cast := {}; var foes: Array = []; var t := 0.0; var seated := false; var over := false; var brawl := false; var help := false; var made: Array = []
func st() -> Story: return town.st
func s() -> Dictionary: return Game.s
func shut() -> bool: return s().closed.has("supper")
func setup() -> void:
	on = false; over = false; foes = []; made = []; cast = {}; seated = false; help = false; var S := st(); if not town.roam(): return
	S.add("e_nur", "Read the card on the smallest chair", func() -> void: await S.words([["", "MISS DOLLY ELLERY. The lace is new. The chair is not. Behind it, in crayon, a girl going out of a window, very pleased with herself."], ["", "On the back of the card, a telephone number, crossed out, and beneath it another, crossed out. Eleven of them. The last is three years old."]]); Game.setf("knows_dolly"); Game.give("invitation", 1, true); Game.note("Dolly Ellery did not vanish from supper in 1961. She climbed out of the nursery window, and her mother has known her telephone number ever since."), "", {cond = func() -> bool: return not Game.flag("knows_dolly")})
	S.add("e_und", "Look at the projector", func() -> void: await _reel(), "", {r = 2.2, cond = func() -> bool: return on and not over}); S.add("e_dinner3", "Take the empty chair", func() -> void: await _toast(), "", {r = 1.8, cond = func() -> bool: return on and not over and _welcome()})
func offer() -> void:
	var R := "Receiver"; await st().ui.say(R, "There is a supper. It is at number twenty. It began in nineteen sixty-one and nobody has been excused."); await st().ui.say(R, "Please see that everybody gets home. We are not particular which home. How is your department."); Game.setf("supper_on"); st().ui.end_talk(); await st().ui.contract("supper"); Game.note("Contract 02. The Ellery house, eight in the evening. See that everybody gets home."); st().ui.hud.objective(obj())
func obj() -> String:
	if shut() or not Game.flag("supper_on"): return ""
	if over: return "It is done. Leave the Ellery house how you like."
	return "Supper is being served at number twenty, Orchard Street. See that everybody gets home." if on else "Contract 02. Be at the Ellery house, 20 Orchard Street, after half past seven."
func _welcome() -> bool: return Game.has("invitation") or s().equip == "leaguecoat" or town.bond("ellery") >= 2 or Game.flag("supper_guest")
# ---- the evening
func _process(d: float) -> void:
	if town == null or town.st == null or town.p == null or not is_instance_valid(town.p): return
	var h := town.hour(); if not on and not shut() and town.roam() and Game.flag("supper_on") and h >= 19.5 and h < 23.5 and town.p.global_position.distance_to(town.level.mark("e_porch")) < 34: _begin()
	if not on: return
	t -= d; if t > 0: return
	t = .3; if not brawl and not over and foes.any(func(n: Variant) -> bool: return is_instance_valid(n) and (n.dead or n.hp < n.max_hp)): _brawl()
	var inside := town.level.home_at(town.p.global_position) == "e"; if not over: for n: Variant in foes: if is_instance_valid(n) and not n.dead and _welcome() and not _rude(n): n.susp = minf(n.susp, .3); if n.mind in ["look", "search"] and n.susp < .32: n.set_mind("routine")
	if over and not inside and town.p.global_position.distance_to(town.level.mark("e_porch")) > 12 and not st().talking: _leave()
	elif not over and town.p.global_position.distance_to(town.level.mark("e_porch")) > 60: _end_night()
## nobody pretends after the first blow: the staff all come, and the guests get under things
func _brawl() -> void:
	brawl = true; var at = town.p.global_position; for n: Variant in foes: if is_instance_valid(n) and not n.dead and n.global_position.distance_to(at) < 24: n._alert(town.p)
	for n: Variant in made: if is_instance_valid(n) and str(n.id).begins_with("guest"): n.say(["Oh, not again.", "Under the table, everybody.", "This is the good part."][str(n.id).right(1).to_int() - 1], 3)
## a guest may go where guests go
func _rude(n: NPC) -> bool: return brawl or n.mind == "chase" or town.p.state in ["attack", "charge", "shoot"] or not town.p.zone in ["out", "e_foy", "e_par", "e_din", "e_lib"]
func _begin() -> void:
	on = true; over = false; brawl = false; var S := st(); cast = {ellery = [["e_dinner2", "talk"]], fenn = [["e_foy", "peer"], ["e_dinner1", "tend"]]}; if Game.flag("met_august") or true: cast.august = [["e_guest1", "talk"]]
	for q: Array in [["guest1", "e_guest1", "talk"], ["guest2", "e_guest3", "peer"], ["guest3", "e_dinner1", "sit"]]:
		var g = S.who(q[0], q[0], q[1], randf() * TAU); g.routine = [{p = town.level.mark(q[1]), clip = q[2], dur = 30}]; g.talk_label = "a guest"; g.title = {guest1 = "A guest in a blue blazer", guest2 = "A guest in brown fur", guest3 = "A guest with his sleeves pushed up"}[q[0]]; g.on_talk = func(x: NPC) -> void: await S.talk(x, {guest1 = [[x.title, "I only stopped to return a casserole dish. Is it still 'sixty-one? She gets upset if it isn't."]], guest2 = [[x.title, "I've had the soup nine thousand times, honey. It's good soup."], [x.title, "It starts over when the film does. Down in the cellar. I can hear the sprockets."]], guest3 = [[x.title, "Someone has to make the toast. Someone always has to. She sits there with her glass up. If it was the right one, I think we could go."]]}[q[0]])
		made.append(g)
	for q: Array in [["foot1", "foot", "footman", ["e_foy", "e_kit", "e_dinner1"]], ["foot2", "foot", "footman", ["e_kit", "e_lib", "e_foy"]], ["keep1", "keep", "keeper", ["e_yard", "e_porch", "e_yard"]], ["foot3", "foot", "footman", ["e_screen", "e_und"]]]:
		var n = S.who(q[0], q[2], q[3][0], 0.0, q[1]); n.squad = "supper"; n.routine = []; for k: String in q[3]: n.routine.append({p = town.level.mark(k), clip = ["peer", "", "tend"][n.routine.size() % 3], dur = 5.0 + n.routine.size() * 2})
		foes.append(n); made.append(n); n.died.connect(_fell)
	town._people(); S.ui.hud.objective(obj()); Sfx.loop("music_booth"); Sfx.play("bell_toll", town.level.mark("e_foy"), -10); if _ally() != "": S.add("e_porch", "Call in a favour", _favour, "", {r = 3.0, cond = func() -> bool: return on and not over and not help})
func _ally() -> String:
	for k: String in Folk.RIVALS: if Game.flag("rv_%s_ally" % k): return k
	return ""
func _favour() -> void:
	help = true; var k := _ally(); var P: Dictionary = Folk.RIVALS[k]; await st().words([["", {mercy = "It starts to rain in the front hall. Only in the front hall.", spindle = "Something in the pantry is being taken apart, unhurriedly, by someone who intends to put it back.", august = "Augusta Lull enters by the front door and says, to everyone, \"Darlings.\"", penny = "Every bell in the servants' passage rings at once, and then the one outside.", channel = "The big television in the parlour announces that it will be right back.", billie = "\"They will all look at the vase,\" says a small voice behind you. \"Now.\" A vase falls."}[k]]])
	town.like(k, 1); Game.make_noise(town.level.mark("e_guest2"), 30, "coin", town.p); for n: Variant in foes: if is_instance_valid(n) and not n.dead and n.id != "foot3": n.susp = .4; n.goal = town.level.mark("e_guest2"); n.last_seen = n.goal; n.set_mind("search"); n.mt = -14.0
	mem_add(P.n)
func mem_add(n: String) -> void: Game.deed("%s came when asked." % n)
func _fell(_n: Fighter) -> void:
	if over: return
	if foes.filter(func(x: Variant) -> bool: return is_instance_valid(x) and not x.dead).size() > 0: return
	_calm(); await st().talk(town.here.get("ellery"), [["Constance Ellery", "You have knocked over the salt."], ["Constance Ellery", "Thirty-seven years. I suppose somebody had to be rude."], ["", "The guests look at the door. One of them tries it. It was never locked."]]); finish("fight")
func _reel() -> void:
	var S := st(); await S.words([["", "The film is six minutes long. A long table, a birthday, a girl of nine slipping down from her chair. Before she reaches the edge of the picture it starts again."]]); if await S.ui.choose("", "The projector is hot. The reel comes off with one good pull.", ["Take the reel", "Leave it running"]) != 0: S.ui.end_talk(); return
	S.ui.end_talk(); Sfx.play("breaker", town.p.chest(), 4); _calm(); await S.words([["", "The screen goes white. Overhead, forty years of cutlery is put down at once."], ["", "Then chairs. Then coats. Somebody says, very clearly, \"Is that the time?\""]]); finish("reel")
func _toast() -> void:
	var S := st(); seated = true; await S.words([["", "The chair is a child's, with a cushion on it. Everyone turns to you with their glass already up."]]); var o := ["To the hostess.", "To absent friends.", "To nobody in particular."]; if Game.flag("knows_dolly"): o.append("To Dolly, who went out of the window.")
	var c = await S.ui.choose("Constance Ellery", "You will say a few words. The guest in that chair always says a few words.", o); S.ui.end_talk()
	if c == 3: _calm(); await S.words([["Constance Ellery", "...She was so pleased with herself. I watched her cross the lawn. I kept the soup warm."], ["Constance Ellery", "I kept everything warm. I'm so sorry. You must all be exhausted. You may get down."], ["", "They get down. It takes them a while to remember how."]]); finish("toast"); return
	if c == 2:
		Game.rep("fear", 1); await S.words([["", "Nobody drinks. Behind you, a tray is set down."]])
		for n: Variant in foes: if is_instance_valid(n) and not n.dead: n.last_seen = town.p.global_position; n.susp = 1; n._alert(town.p)
	else: await S.words([["", "They drink. They sit. The soup is served. It is, as you were told, good soup. It is served again."]]); town.like("ellery", 1)
func call_dolly() -> void: # from any phone while supper is on, once Inez trusts you and you know there is somebody to ring
	var S := st(); await S.ui.say("Inez", "Eleven numbers and she never dialled one. All right. I've got somebody in Duluth. She was still up."); await S.ui.say("Inez", "It's ringing at the house. Don't you dare listen in. ...I'm going to listen in."); _calm(); S.ui.end_talk(); await S.words([["", "In the back hall of the Ellery house a telephone rings, for the first time, to be answered."], ["Constance Ellery", "Dolly? ...No. No, it's nothing, dear. I was only laying the table. How is the dog?"]]); finish("called")
func _calm() -> void:
	over = true; for n: Variant in foes: if is_instance_valid(n) and not n.dead: n.set_mind("routine"); n.susp = 0; n.hostile = false; n.remove_from_group("foe"); n.add_to_group("res"); n.talk_label = "Footman"; n.on_talk = func(x: NPC) -> void: await st().talk(x, [["Footman", "Is it all right to sit down? I don't think I've sat down."]])
func finish(e: String) -> void:
	over = true; s().closed.supper = e; Game.setf("den_cellar" if e != "called" else "ellery_called"); var off: bool = s().mods.size() > 0; if not off: s().points += 2; Game.tell("Two skill points earned", "skill")
	Game.rep("trust", {fight = -2, reel = 1, toast = 2, called = 3}[e]); Game.rep("fear", {fight = 3, reel = 1, toast = 0, called = 0}[e]); Game.rep("office", {fight = 1, reel = 1, toast = 0, called = -1}[e]); town.like("ellery", {fight = -4, reel = 0, toast = 3, called = 4}[e]); town.like("fenn", {fight = 1, reel = 2, toast = 2, called = 2}[e])
	Book.learn(80);Game.deed("Contract 02, The Ellery Supper. " + Contracts.D.supper.ends[e] + (" Off the record." if off else "")); Game.witness("A guest, going home", {fight = "standing over the soup", reel = "coming up from the cellar with something under one arm", toast = "in the smallest chair", called = "on the telephone"}[e]); Game.learn("loose")
	town.news({fight = "Supper ends in uproar", reel = "Guests go home, some to different decades", toast = "Mrs Ellery excuses her guests", called = "Daughter rings"}[e], {fight = "Diners at Number Twenty fled across the lawn a little before ten. Mrs Ellery has asked for the salt cellar back.", reel = "Several persons reported missing between 1961 and 1986 presented themselves at the bus stop last night with coats on. A film is being sought.", toast = "The supper at Number Twenty concluded last night, for the first time. Guests describe the pudding as worth it.", called = "Mrs C. Ellery of Orchard Street received a telephone call. The Courier understands it was about nothing at all, and lasted an hour."}[e], 3)
	Game.note({fight = "I broke up the Ellery supper. The door was never locked.", reel = "I took the film out of the projector. The supper stopped and everybody remembered their coats.", toast = "I toasted Dolly Ellery. Her mother let them get down.", called = "Dolly Ellery rang home. Inez held the line."}[e]); st().ui.hud.objective(obj()); if e == "called": Game.setf("den_cellar")
	Sfx.loop(""); Game.save()
func _leave() -> void: _end_night(); await st().ui.report2()
func _end_night() -> void:
	on = false; cast = {}; for n: Variant in made: if is_instance_valid(n): st().npcs.erase(n.id); n.queue_free()
	made = []; foes = []; st().sound(); town.slots = {}; town.den.setup(); town._windows()
func topics(n: NPC, id: String, S: Callable) -> Array:
	var O := []; var e: String = s().closed.get("supper", "")
	if id == "ellery":
		if not shut() and not Game.has("invitation"): O.append(["I would love to come to supper.", func() -> void: await S.call(["Naturally you would. Fenn, a card. There. Your name is on it. It has been on it for some time.", "Half past seven for eight. The front rooms are yours. The rest of the house is asleep."]); Game.give("invitation"); Game.setf("supper_on"); town.like("ellery", 1); Game.note("Mrs Ellery gave me a card for supper. Guests may use the front rooms. The nursery is upstairs, and not a front room.")])
		if shut(): O.append(["How are you keeping?", func() -> void: await S.call([{fight = "I have one plate now. It is very quick to lay.", reel = "I keep going to say something and finding I needn't. Is that what people have? It's lovely.", toast = "I still lay ten. But I write 'if convenient' on the cards.", called = "She has a dog. She has had several dogs. I had no idea about any of the dogs."}[e]])])
	else:
		if not Game.flag("fenn_honest") and not shut(): O.append(["How do I stop it?", func() -> void: await S.call(["Nobody has asked me that since nineteen seventy-four. I had prepared an answer. It was rather good.", "The film is in the cellar. The stairs are behind the back hall. It runs six minutes. Everything upstairs takes six minutes, if you watch closely.", "Alternatively, there is a small chair in the nursery with a card on it."]); Game.setf("fenn_honest"); town.like("fenn", 1); Game.note("Mr Fenn: the supper runs on a six-minute film in the cellar. Or there is a card on the small chair in the nursery.")])
	return O
