class_name Under
extends RefCounted
## The space under the bed. Once a story about you has a name and enough people dread it, the insides of the furniture join up.
## Three steps, kept in town.under: 1 you have been through, 2 somebody saw you come out, 3 you have met what was there first.
static func open() -> bool: return Legend.on("fear", 60) and str(Legend.top().get("name", "")) != ""
static func step() -> int: return int(Game.s.town.get("under", 0))
static func nooks(l: Level) -> Array:
	var o := []; for K: Array in [[l.beds, "bed"], [l.robes, "robe"]]: for q: Array in K[0]: o.append([K[1], q[0], q[1], q[2]])
	return o
## where it lets out today: wherever somebody has a story about you, a house or two that has not heard it yet, and the child
static func ways(town: Town) -> Array:
	var l := town.level; var D := town.step; var here := D.at(town.p.global_position); var o := []; var have := {}; var N := nooks(l); var from := []
	if step() == 2: from.append("b15")
	for id: String in Game.s.get("seen", {}): if Locals.all().has(id): var L: Dictionary = Locals.all()[id]; from.append(L.home + ("" if not Storeys.OF.has(id) else "_" + str(Storeys.OF[id])))
	var K := D.A.keys(); for i in 4: from.append(K[absi((str(D.today()) + str(i)).hash()) % K.size()])
	for a: String in from:
		if have.has(a) or a == here or not D.A.has(a) or o.size() >= 5: continue
		for q: Array in N: if q[3] != "out" and D.inside(a, q[3]) and _beside(town.p, q) != Vector3.INF: have[a] = 1; o.append([a, q]); break
	return o
static func _beside(p: Player, q: Array) -> Vector3:
	for r: float in [1.0, 1.3, 1.6]: for g in 12:
		var c: Vector3 = q[1] + Vector3(sin(g * PI / 6), .04, cos(g * PI / 6)) * r; c.y = q[1].y + .05
		if p.level.zone_at(c + Vector3.UP * .2) == q[3] and p._fits(c, 1.55) and p.clear_to(q[1] + Vector3.UP * 1.3, c + Vector3.UP * 1.3, 1): return c
	return Vector3.INF
static func through(p: Player) -> void:
	var town: Town = Legend.main_town(); var st := town.st; if st.talking or town.crowd == null: return
	st.talking = true; p.control = false
	if step() == 2 and p.zone.begins_with("b15_"): await _first(town, p); return
	var W := ways(town); var c: int = await st.ui.choose("", "It goes back further than the wall. There is carpet in there, and then other people's carpet.", W.map(func(q: Array) -> String: return town.step.named(q[0])) + ["Stay where you are"])
	st.ui.end_talk(); st.talking = false; p.control = true; if c < 0 or c >= W.size(): return
	await go(town, p, W[c])
static func go(town: Town, p: Player, w: Array) -> void:
	p.control = false; Sfx.play("roll", null, -10, .5); await town.st.ui.fade_to(1.0, .4); if not is_instance_valid(p): return
	var q: Array = w[1]; var to := _beside(p, q); p.global_position = to; p.zone = q[3]; p.moves.hid = {}; p.moves.nook.set_meta("q", [q[0], q[1], q[2], to]); p.moves._enter(); p.reset_physics_interpolation(); p.level.follow(to); town.crowd._bodies(true)
	Legend.move("mystery", 2); if step() < 1: Game.s.town.under = 1; Game.note("It joins up. The dark under one bed is the same dark as under another. Somebody ought to see me come out of it."); Game.tell("Now let somebody see you come out", "receiver")
	await town.get_tree().create_timer(.5, false).timeout; await town.st.ui.fade_to(0.0, .6); if is_instance_valid(p): p.control = true
## climbing out in somebody's bedroom is a thing people mention
static func came_out(p: Player) -> void:
	var town := Legend.main_town(); if town == null or not open() or not town.roam(): return
	var a := town.step.at(p.global_position); if a == "": return
	for id: String in town.step.in_(a, false):
		var r: Dictionary = town.crowd.R[id]; if r.zone != p.zone or not (r.n and is_instance_valid(r.n)): continue
		r.n.say(["It's true. It's TRUE.", "I looked under there. I looked before I got in.", "Oh, it's only you. Oh no. It's you."][absi(id.hash()) % 3], 3.5); Sfx.play("sting", p.global_position); Game.make_noise(p.global_position, 10, "alarm", null); Legend.saw(town.step.who(id), "coming out of the furniture", (Recipe.traits(Game.s.recipe) + ["a shape"])[0]); Legend.move("fear", 5)
		if step() == 1: Game.s.town.under = 2; Game.note("%s saw me come out of the dark. So now it's a story with me in it. They all seem to start from one child's room, at %s." % [town.step.who(id), town.step.named("b15")]); Game.tell("Find where these stories start: %s" % town.step.named("b15"), "receiver")
		return
## what was there first
static func _first(town: Town, p: Player) -> void:
	var st := town.st; await st.ui.say("", "There is somebody under here already. It has its knees drawn up, and it has been very careful not to touch the blanket where it hangs down.", null); await st.ui.say("Something small", "This one's mine. I've had it since they built the houses. I don't do anything. I just make sure he looks.", null)
	var c: int = await st.ui.choose("Something small", "They've stopped looking for me. They look for you.", ["Make room. There's enough dark for two.", "He's nine. Find another bed.", "Whose child were you?"])
	match c:
		1: await st.ui.say("Something small", "Then you'll have to be the one that keeps the rest out. There's a rest. Good night.", null); _done(town, "kept", "I sent it away. Somebody has to keep the others out now, and it knows who.", "The boy at %s sleeps through" % town.step.named("b15"), {trust = 22, fear = -12})
		2: await st.ui.say("Something small", "Mrs Harrow's. At Weller, before it was a prison. Nobody's asked. ...It's quite late. I think I'll go home.", null); _done(town, "asked", "It was a child. It had been under there so long it thought that was the job.", "Name found for a grave at Weller", {mystery = -10, trust = 10, strange = 14})
		_: await st.ui.say("Something small", "All right. You do the even nights. Leave a hand out. Not touching. Just out.", null); _done(town, "shared", "We take turns. I have the even nights.", "Under-bed checks up by half", {fear = 20, mystery = 12})
	st.ui.end_talk(); st.talking = false; p.control = true
static func _done(town: Town, how: String, note: String, head: String, mv: Dictionary) -> void:
	Game.s.town.under = 3; Game.s.town.under_how = how; for k: String in mv: Legend.move(k, mv[k])
	Game.note(note); Game.deed("The space under the bed: %s." % {kept = "you keep the rest out", asked = "somebody finally asked", shared = "you do the even nights"}[how]); Game.s.points += 1; Game.tell("Skill point earned", "skill"); town.news(head, "The household declined to comment, but were observed to be smiling, or to be showing their teeth.", 2)
	Game.s.pieces.append({slot = "cape", name = "The blanket, where it hangs down", part = {id = "shroud", c1 = "#2a2438", c2 = "#8a80a8", mat = "shade", pat = "pat_nightsky"}, from = "under"}); Game.tell("Put away in your drawer at the booth: the blanket, where it hangs down", "note"); Game.save()
