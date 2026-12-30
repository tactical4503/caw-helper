class_name Legend
extends RefCounted
## What Carbon Hill makes of you. Six measures that go their own ways, the stories people tell, who saw which coat, and what comes of it.
## Kept in s.standing {known, mystery, fear, trust, notoriety, strange}, s.legends [story], s.seen {resident: [{look, act, day, kind}]}
const M := {
	known = {n = "Recognition", d = "How many people could pick you out.", lo = "Nobody's face", hi = "Known on sight"},
	mystery = {n = "Mystery", d = "How little of it adds up. Night, contradictions and changed clothes feed it. Answers starve it.", lo = "Explained", hi = "Nobody agrees"},
	fear = {n = "Fear", d = "Who would rather you were on the other side of the road.", lo = "Harmless", hi = "Dreaded"},
	trust = {n = "Trust", d = "Who would open a door to you.", lo = "Kept out", hi = "One of us"},
	notoriety = {n = "Notoriety", d = "What you have been seen doing that you should not have been.", lo = "Clean", hi = "Wanted for a word"},
	strange = {n = "Strangeness", d = "What you have been seen doing that nobody can do.", lo = "Ordinary", hi = "Not from here"}}
## [measure, at, name, what it does]. Every one of these is read somewhere: see on().
const GATES := [
	["known", 30, "Your usual", "Shops take a coin off."], ["known", 65, "Weller Television", "The station will put you on the air. Go to its door."],
	["mystery", 30, "Bad witnesses", "One time in three, whoever saw you cannot say what they saw."], ["mystery", 60, "Hard to place", "People take longer to be sure of you."],
	["fear", 30, "Give them room", "Blows you land upset their balance more."], ["fear", 60, "The space under the bed", "With a story that has got about, opens a way through the furniture."],
	["trust", 40, "Come round the back", "Anybody awake will let you in before ten."], ["trust", 70, "A plate kept warm", "Health comes back slowly inside other people's houses."],
	["notoriety", 40, "Spoken for", "The League sends somebody to find you after dark. They carry coins."], ["notoriety", 70, "Hard case", "You bruise less."],
	["strange", 35, "Something behind you", "Your gauge fills a tenth faster."], ["strange", 70, "Not entirely here", "You are harder to see at night."]]
const VIOLENT := ["fight", "break", "hit", "kill", "Bell", "swing", "threat"]
const CRIME := ["climbing in", "standing in the house", "going through", "door in", "flower pot", "taking", "running", "stealing"]
## what the strange ones get called: matched on what they were seen doing
const DOES := [["wall", "Climbs"], ["ceiling", "Climbs"], ["window", "Comes In"], ["house", "Stands There"], ["door in", "Does Not Knock"], ["boxes", "Goes Through Your Things"], ["pot", "Knows Where the Key Is"], ["fight", "Fights"], ["breaking", "Breaks Things"], ["run", "Runs"], ["bowl", "Bowls"], ["furniture", "Comes Out of the Wardrobe"], ["tin", "Took the Tin"], ["head", "Turns Its Head"], ["thread", "Has Strings"], ["light", "Puts the Lights Out"]]
const WHY := {
	violent = ["had it coming to them, whoever it was", "is the League's, and the League says not", "is what the mill let go"],
	crime = ["used to live there. That's all it is. They used to live there", "is looking for a child's shoe", "has the wrong house and has had it for years"],
	strange = ["got out of Weller and brought some of it along", "is three people and only two of them get on", "was here before the houses"],
	plain = ["is somebody's cousin", "works for the Address Office", "isn't there. It's the way the lamp falls"]}
const TWIST := ["taller", "two of them", "no shoes at all", "a voice like a radio in another room", "somebody I went to school with", "walking backwards", "wet through, and it hadn't rained", "carrying something in a sheet"]
static func S() -> Dictionary:
	var s: Dictionary = Game.s; if not s.has("standing") or (s.standing as Dictionary).is_empty(): s.standing = {known = 4.0 * (s.witnesses as Array).size(), mystery = 10.0, fear = maxf(float(s.rep.fear), 0) * 7, trust = clampf(20.0 + float(s.rep.trust) * 6, 0, 100), notoriety = 0.0, strange = 0.0} # an older file: start from what it knows
	if not s.has("legends"): s.legends = []
	if not s.has("seen"): s.seen = {}
	return s.standing
static func v(k: String) -> int: return int(S().get(k, 0))
static func on(k: String, at: int) -> bool: return Game.s.size() > 0 and Game.s.has("standing") and float(Game.s.standing.get(k, 0)) >= at
static func move(k: String, x: float) -> void:
	var st := S(); var was := float(st[k]); var room := (100.0 - was) / 100.0 if x > 0 else was / 100.0; st[k] = clampf(was + x * (.35 + .65 * room), 0, 100)
	for g: Array in GATES: if g[0] == k and was < g[1] and st[k] >= g[1]: Game.tell("%s. %s" % [g[2], g[3]], "skill"); Sfx.play("skill")
static func kind(act: String) -> String:
	for w: String in CRIME: if act.contains(w): return "crime"
	for w: String in VIOLENT: if act.contains(w): return "violent"
	return "strange"
# ---------------------------------------------------------------- being seen
## every sighting in the game comes through here, from Game.witness
static func saw(who: String, act: String, trait_: String) -> bool:
	S(); var r: Dictionary = Game.s.recipe; if on("mystery", 30) and randf() < .33: Game.tell("%s saw something, and is already wrong about it" % who, "witness"); move("mystery", 3); return false
	var L := Attire.look(r); var mem := Attire.memorable(r); var k := kind(act); var night := float(Game.s.hour) >= 21.0 or float(Game.s.hour) < 5.5; var id := _id(who)
	if id != "": var A: Array = Game.s.seen.get(id, []); A.append({look = L, act = act, day = int(Game.s.day), kind = k}); Game.s.seen[id] = A.slice(-4)
	var S_: Array = Game.s.legends; var best := {}; for q: Dictionary in S_: if Attire.alike(q.look, L) > .55: best = q
	move("known", 2.0 + mem * .06)
	if best.is_empty() and S_.size(): move("mystery", 5)
	if night: move("mystery", 3)
	match k: # nothing here is a sum of the others
		"violent": move("notoriety", 6); move("fear", 5)
		"crime": move("notoriety", 5); move("trust", -3)
		"strange": move("strange", 6); move("fear", 2); move("mystery", 2)
	if best.is_empty(): best = {look = L, words = trait_, act = act, kind = k, day = int(Game.s.day), at = _where(), told = 0.0, acts = [act], why = randi() % 3, twist = [], who = who, name = "", mine = false}; S_.append(best); S_.assign(S_.slice(-12))
	elif not act in best.acts: best.acts.append(act); best.acts = (best.acts as Array).slice(-5); best.act = act; best.kind = k; best.at = _where()
	best.told += .5 + mem * .02; _christen(best); return true
static func _id(who: String) -> String:
	for id: String in Locals.all(): if Locals.all()[id].n == who: return id
	return ""
static func _where() -> String:
	var p := Game.player as Player; if p == null or not is_instance_valid(p): return "Alder Street"
	var n := Plan.sign_at(p.global_position); return n if n != "" else "Carbon Hill"
## a name, once enough people have needed one
static func _christen(q: Dictionary) -> void:
	if q.name != "" or q.told < 3.0: return
	q.name = names(q)[0]; Game.s.legend = q.name; if not Game.s.aliases.has(q.name): Game.s.aliases.append(q.name)
	Game.tell("They have started calling you %s" % q.name, "witness"); Sfx.play("sting", null, -8)
static func noun(q: Dictionary) -> String:
	var w: String = q.words; for a: Array in [["beetle", "Beetle"], ["clown", "Weeper"], ["toy head", "Boxhead"], ["paper head", "Paper Relative"], ["sack", "Sackcloth"], ["bell for", "Bell"], ["blinds", "Blind Watcher"], ["moon", "Moon Tenant"], ["pin head", "Pin"], ["muzzle", "Pipe Visitor"], ["cage", "Caged Guest"], ["television", "Man in the Set"], ["child", "Little One"], ["tall", "Long One"], ["doorway", "Wide One"], ["bells", "Jingler"], ["horns", "Horned One"], ["key turning", "Clockwork"], ["patch", "Patch"], ["star", "Star"], ["telephone", "Caller"], ["eye", "Eye"]]: if w.contains(a[0]): return a[1]
	var o: String = str(q.look.get("outer", q.look.get("top", ""))); if o != "": return "%s %s" % [o.get_slice("/", 1).capitalize(), Recipe.pretty(o.get_slice("/", 0)).capitalize()]
	return "Stranger"
static func names(q: Dictionary) -> Array:
	var n := noun(q); var o := []; for d: Array in DOES: if (q.act as String).contains(d[0]): o.append("The %s That %s" % [n, d[1]]); break
	o.append("The %s of %s" % [n, q.at]); o.append(("The Half-Past-Two %s" if q.kind == "strange" else "The Other %s") % n); o.append("Mister %s" % n.get_slice(" ", n.get_slice_count(" ") - 1)); return o
static func top() -> Dictionary:
	var b := {}; for q: Dictionary in Game.s.get("legends", []): if b.is_empty() or q.told > b.told: b = q
	return b
## one night's talk: stories get about, and get worse
static func night() -> void:
	S(); for q: Dictionary in Game.s.legends:
		if q.told < 1.0: continue
		q.told += .6 + v("mystery") * .012 + v("known") * .008; if randf() < .3 + v("mystery") * .005 and (q.twist as Array).size() < 3: var t: String = TWIST[randi() % TWIST.size()]; if not t in q.twist: q.twist.append(t); move("mystery", 2)
		_christen(q)
	for k: String in ["notoriety", "fear"]: move(k, -1.5) # people do get on with their lives
	var q := top(); if q.size() and q.name != "" and main_town(): main_town().news("%s: what we know" % q.name, tv_lines(q)[0][1], 2 if q.told > 6 else 1)
static func main_town() -> Town: return Game.world.story.town if Game.world and is_instance_valid(Game.world) and Game.world.get("story") else null
# ---------------------------------------------------------------- telling it
static func telling(q: Dictionary, id: String) -> String: # each person has their own version, and keeps to it
	var h := absi((id + str(q.day)).hash()); var tw: Array = q.twist; var w: String = q.words if tw.is_empty() or h % 3 == 0 else tw[h % tw.size()]
	var a: String = q.acts[h % q.acts.size()]; var A := ["Down by %s. %s. I had it from %s, who saw them %s." % [q.at, _c(w), q.who, a], "%s, they say, %s. In %s, of all places." % [_c(w), a, q.at], "It was %s. It was %s. I'm not saying it twice." % [w, a]]; return A[h % A.size()]
static func theory(q: Dictionary, id: String) -> String: var W: Array = WHY[q.kind]; return "If you ask me it %s." % W[(absi(id.hash()) + int(q.why)) % W.size()]
static func _c(x: String) -> String: return x.substr(0, 1).to_upper() + x.substr(1)
static func tv_lines(q: Dictionary) -> Array:
	var P := Locals.all().keys(); var a: String = P[absi(str(q.day).hash()) % P.size()]; var b: String = P[absi((str(q.day) + "b").hash()) % P.size()]
	return [["Weller Television", "%s was reported %s in %s. Descriptions agree on %s and on nothing else." % [q.name if q.name != "" else "A person", q.act, q.at, q.words]], [Locals.all()[a].n, telling(q, a)], [Locals.all()[b].n, theory(q, b)], ["Weller Television", "Viewers with a better description are asked to keep it to themselves until the weekend."]]
# ---------------------------------------------------------------- being remembered
## what this resident makes of the coat you are in now: {} nothing to say, or {same: 0..1, q: what they saw}
static func recall(id: String) -> Dictionary:
	var A: Array = Game.s.get("seen", {}).get(id, []); if A.is_empty(): return {}
	var q: Dictionary = A[-1]; return {same = Attire.alike(q.look, Attire.look(Game.s.recipe)), q = q}
static func greet(id: String) -> String: # said once per sighting
	var r := recall(id); if r.is_empty() or r.q.get("said", false): return ""
	r.q.said = true; if r.same > .6:
		match str(r.q.kind):
			"crime": main_town().like(id, -1); return "It's you. You were %s. I'd know that %s anywhere." % [r.q.act, _coat(r.q.look)]
			"violent": move("fear", 2); return "I saw you %s. I'm not going to say anything. I'm just going to stand here." % r.q.act
			_: move("known", 2); return "You're the one who was %s. Does it hurt?" % r.q.act
	if r.same < .35: move("mystery", 3); return "You want to be careful. There was somebody %s, in a %s. Nothing like you." % [r.q.act, _coat(r.q.look)]
	return "Have we met? There was somebody with a %s. No. You're the wrong shape." % _coat(r.q.look)
static func _coat(L: Dictionary) -> String:
	for k: String in ["m_shell", "cape", "outer", "top", "bottom"]: if L.has(k): return ("%s %s" % [(L[k] as String).get_slice("/", 1), Recipe.pretty((L[k] as String).get_slice("/", 0)).to_lower()]) if k != "m_shell" else "head like that"
	return "face like that"
## "What do they say about me?" with an answer of your own at the end of it
static func ask(st: Story, n: NPC, id: String) -> void:
	var q := top(); var nm: String = Locals.all()[id].n if Locals.all().has(id) else n.title
	if q.is_empty(): await st.ui.say(nm, "About you? Nothing. Is that good? I'd take that as good.", n); return
	await st.ui.say(nm, ("They call it %s. " % q.name if q.name != "" else "") + telling(q, id), n); await st.ui.say(nm, theory(q, id), n); q.told += .3; Game.setf("heard_self")
	var same := Attire.alike(q.look, Attire.look(Game.s.recipe)); var c: int = await st.ask(n, nm, "", ["That was me.", "Let them think so.", "It wasn't one person. It was two."]) 
	match c:
		0:
			move("known", 8); move("mystery", -8); q.mine = true
			if same < .35: move("strange", 4); await st.ui.say(nm, "In that? No. You weren't. Were you?", n)
			else: await st.ui.say(nm, "I'd have thought you'd be taller. Well. Good for you.", n); main_town().like(id, 1 if q.kind != "crime" else -1)
		1: move("mystery", 6); q.told += 1.0; _christen(q); await st.ui.say(nm, "I do. I think so most nights.", n)
		2:
			move("mystery", 9); move("known", -5); if not "two of them" in q.twist: q.twist.append("two of them")
			q.told += .6; await st.ui.say(nm, "Two. Two makes it worse. I'll have to ring round.", n)
