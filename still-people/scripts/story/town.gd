class_name Town
extends Node
## Orchard Street keeps its own hours. Thirty-six real minutes to a day. People exist as a place on a timetable until you are near enough to meet them;
## things happen at set times whether or not anybody comes, and what happened is written down, broadcast, and remembered.
const RATE := 24.0 / 2160.0
const PIN := {office = 18.2, call = 18.4, nine = 18.6, jubilee = 22.2, dawn = 6.9}
## id: window, where it is felt, and what somebody might let slip about it beforehand
const EV := {
	pickup = {h = [7.9, 8.9], n = "The missed pickup", tip = "The school bus drove straight past the Harker boy again. Eight o'clock, regular as anything, straight past."},
	sale = {h = [12.0, 14.0], n = "The porch sale", tip = "Odile Finch is selling up on her porch at noon. Only till two. She says two and she means it."},
	brown = {h = [17.6, 18.9], n = "The brownout", tip = "Lights go funny about half past five. The breaker for the whole street is in the shed behind the Harkers', if anybody cared to."},
	last = {h = [23.5, 24.9], n = "Last call", tip = "The motel payphone rings at half eleven some nights. Gus won't touch it. It's never for him."},
	door = {h = [27.0, 28.0], n = "The standing door", tip = "There's a door on the burned lot with no house. At three it's a door. The rest of the time it's just rude."}}
const MARKS_OUT := ["orchard_w", "orchard_e", "orchard_n", "corner_w", "corner_e", "pool", "swing", "picnic2", "laundry", "k_lot", "k_back", "f_yard", "r_yard", "h_yard", "e_yard", "first_step", "grill"]
var quiet: Quiet; var step: Doorstep; var hearsay: Hearsay; var jobs: Jobs
var st: Story; var level: Level; var p: Player; var here := {}; var slots := {}; var ev := ""; var t := 0.0; var escort: NPC; var duel: NPC; var race: NPC; var race_to := ""; var sky_t := 0.0; var mir_t := 0.0; var told := {}; var wet := 0.0; var tv_t := 0.0; var placing: Dyn; var den: Den; var supper: Supper; var crowd: Crowd; var errands: Errands; var happen: Happenings; var _phase := ""
func s() -> Dictionary: return Game.s
func mem() -> Dictionary: return Game.s.town
func roam() -> bool: return st.stage() == "free" and not Game.rehearsal
func hour() -> float: return PIN.get(st.stage(), s().hour) if not Game.rehearsal else 22.2
func late() -> float: var h := hour(); return h + 24.0 if h < 5.0 else h
static func phase(h: float) -> String: return "dawn" if h >= 5.2 and h < 8.6 else ("day" if h >= 8.6 and h < 16.6 else ("dusk" if h >= 16.6 and h < 20.0 else "night"))
static func clock(h: float) -> String: h = fposmod(h, 24.0); var m := int(h * 60); return "%d.%02d" % [m / 60, m % 60]
func bond(id: String) -> int: return int(s().folk.get(id, 1 if Past.id() == "local" else 0))
func like(id: String, n: int) -> void:
	if n > 0 and Kinds.id() == "human": n *= 2
	elif n > 1 and Kinds.id() == "mutant": n -= 1
	s().folk[id] = clampi(bond(id) + n, -5, 8)
func done(e: String) -> String: return mem().get("ev_" + e, "")
func close_ev(e: String, how: String) -> void: mem()["ev_" + e] = how; if ev == e: ev = ""
func setup(story: Story) -> void:
	st = story; level = st.level; p = st.p; here = {}; slots = {}; ev = ""; escort = null; duel = null; race = null; _phase = level.time
	if den == null: den = Den.new(); den.town = self; add_child(den)
	if crowd == null: crowd = Crowd.new(); add_child(crowd); errands = Errands.new(); add_child(errands); happen = Happenings.new(); add_child(happen); step = Doorstep.new(); add_child(step); hearsay = Hearsay.new(); add_child(hearsay); jobs = Jobs.new(); add_child(jobs); quiet = Quiet.new(); add_child(quiet)
	if supper == null: supper = Supper.new(); supper.town = self; add_child(supper)
	level.doors.k_c3.locked = not Game.flag("den_court"); level.doors.k_c3.key = "motelkey"; level.doors.first.locked = true; _things(); den.setup(); supper.setup(); _open_events(); _people(true); crowd.setup(self); errands.setup(self); happen.setup(self); step.setup(self); hearsay.setup(self); jobs.setup(self); quiet.setup(self); _windows()
# ---------------------------------------------------------------- the clock
func _process(d: float) -> void:
	if st == null or p == null or not is_instance_valid(p) or get_tree().paused: return
	if roam() and not st.talking and p.control and not supper.on and not p.zone.begins_with("low_"): pass_time(RATE * d * Game.mod("clock"))
	t -= d; if t <= 0: t = .4; var u := Time.get_ticks_usec(); _tick(.4); if Clockwork.on: Clockwork.add("town", u)
	_watch(d)
## Moves the clock, however far. Anything whose window closes on the way without you is missed, and has its consequence.
func pass_time(dh: float) -> void:
	var a := late(); s().hour = float(s().hour) + dh; var b := a + dh
	for e: String in EV:
		var w: Array = EV[e].h; if done(e) == "" and ((a < w[1] and b >= w[1]) or (a < w[1] + 24.0 and b >= w[1] + 24.0)): _missed(e)
	if a < 29.0 and b >= 29.0: pass
	while s().hour >= 24.0: s().hour -= 24.0; s().day += 1; mem().erase("coins"); mem().erase("watered"); mem().erase("trespass"); Past.midnight(); Legend.night()
	var ph := phase(s().hour); if ph != level.time: Game.s.time = ph; level.drift(ph); st.sound(); _windows()
	if dh > .4 and not supper.on: # hours went by at once: put people where those hours would have taken them
		for id: String in here.keys(): var n: Variant = here[id]; if is_instance_valid(n) and n != escort and n != duel and n != race and not n.dead: _gone(id)
		_people(true)
	_open_events()
func _open_events() -> void:
	if not roam(): return
	var h := late(); for e: String in EV:
		if done(e) != "" or ev == e or h < EV[e].h[0] or h >= EV[e].h[1]: continue
		ev = e; _begin(e)
	if ev != "" and (h < EV[ev].h[0] or h >= EV[ev].h[1]): ev = ""
# ---------------------------------------------------------------- people
func place_of(id: String) -> Array: # today's timetable, bent by whatever is going on
	var h := hour(); var D: Array = Folk.all()[id].day; if Game.s.stage == "weller" or Folk.all()[id].has("need") and not Game.flag(Folk.all()[id].need): return []
	if supper.on and supper.cast.has(id): return supper.cast[id]
	match ev:
		"pickup": if id == "pip": return [["h_drive", "peer"]]
		"sale": if id == "finch": return [["f_yard", "peer"], ["f_porch", "peer"]]
		"brown": if id == "ray": return [["h_gar", "peer"], ["h_drive", "peer"]]
	if id == "pip" and done("pickup") == "missed" and Game.s.day == int(mem().get("pip_day", -1)) and h > 8.9 and h < 19: return [["tree", "peer"]]
	if id == "ellery" and s().closed.get("supper", "") == "fight": return [["e_mas", "peer"]]
	if id == "fenn" and s().closed.get("supper", "") == "fight": return [["e_kit", "sit"], ["e_porch", "tend"]]
	if id in Folk.RIVALS and id != "channel" and Game.s.stage != "free": return []
	if id == "channel" and done("door") == "" and not Game.flag("met_channel"): return []
	if id == "august" and s().closed.has("supper") and h >= 20 and h < 23: return [["e_yard", "peer"]]
	var best: Array = D[-1]; var top := -1.0; for q: Array in D: if q[0] <= h and q[0] > top: best = q; top = q[0]
	if top < 0: for q: Array in D: if q[0] > top: best = q; top = q[0]
	return best.slice(1) if best.size() > 1 and best[1].size() else []
func _people(now := false) -> void:
	for id: String in Folk.all():
		var L := place_of(id); var key := str(L); var n: NPC = here.get(id) if is_instance_valid(here.get(id)) else null; if n == null: here.erase(id)
		if n and (n == escort or n == duel or n == race or n.dead or st.talking or n.frozen or n.mind == "flee"): continue
		if L.is_empty():
			if n and (p.global_position.distance_to(n.global_position) > 20 or not p.clear_to(n.chest())): _gone(id)
			slots[id] = key; continue
		var at: Vector3 = level.mark(L[0][0]); var q = p.global_position.distance_to(n.global_position if n else at)
		if n and q > 62: _gone(id); n = null
		if n == null:
			slots[id] = key; if q > 46 or (not now and q < 24 and p.clear_to(at + Vector3.UP)): continue
			n = st.who(id, id, _stand(id, L[0]), 0.0); here[id] = n; n.title = Folk.all()[id].n; n.set_meta("id", id); if Folk.all()[id].get("kid", false): n.set_meta("kid", true)
			n.on_talk = func(x: NPC) -> void: chat(x, id)
			_routine(n, id, L)
		elif slots.get(id, "") != key: slots[id] = key; n.stand(); n.ri = 0; n.rt = 0; _routine(n, id, L)
		n.talk_label = Folk.all()[id].n if Game.flag("met_" + id) else ("a child" if n.has_meta("kid") else "a stranger"); n.model.visible = level.shown(n.global_position)
func _gone(id: String) -> void: here[id].queue_free(); here.erase(id); st.npcs.erase(id)
func _routine(n: NPC, id: String, L: Array) -> void:
	n.routine = []; var k := 0; for q: Array in L: var r := {p = _stand(id, q), yaw = _face(q[0], id), clip = q[1], dur = 14.0 + float((id.hash() + k * 7) % 12)}; n.routine.append(r); k += 1
	if n.mind == "routine" and L[0][1] in ["sit", "bed"] and p.global_position.distance_to(n.global_position) > 6: n.rt = 0
## two people can like the same tree. Standing spots fan out so nobody stands inside anybody
func _stand(id: String, q: Array) -> Vector3:
	var at := level.mark(q[0]); if q[1] == "bed" or q[1] == "sit" and level.marks[q[0]][1] != "out": return at
	var mine: int = Folk.all().keys().find(id); var used := false; for o: String in Folk.all(): if o != id: for w: Array in place_of(o): if w[0] == q[0]: used = true
	if not used: return at
	var a := mine * 2.4; var b := at + Vector3(sin(a), 0, cos(a)) * 1.15; var c := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, b); return Vector3(c.x, at.y, c.z) if c.distance_to(b) < .7 and absf(c.y - at.y) < .5 else at
func _face(mark: String, id: String) -> float: # toward the wall if there is one to work at, otherwise wherever they like to look
	var at: Vector3 = level.marks[mark][0]; var z: String = level.marks[mark][1]
	for r: Array in level.rects:
		if r[0] != z: continue
		var T: Transform3D = r[8]; var q := T * at; if q.x <= r[1] or q.x >= r[2] or q.z <= r[3] or q.z >= r[4]: continue
		var d := [q.z - r[3], q.x - r[1], r[4] - q.z, r[2] - q.x]; var i := d.find(d.min()); if d[i] < 1.7: return [0.0, PI / 2, PI, -PI / 2][i] - T.basis.get_euler().y
	return float((id + mark).hash() % 628) / 100.0
func home_awake(h: String) -> bool:
	if h == "b10": return happen.state("move", crowd.today()) != "" or s().day > happen.start() # they are always up
	if Plan.LOTS.has(h) and Plan.LOTS[h].has("k"): return crowd.awake(h) or h in ["apt1", "apt2", "apt3"]
	for id: String in Folk.D: if Folk.D[id].home == h: var L := place_of(id); if L.size() and L[0][0].begins_with(h + "_") and L[0][1] != "bed": return true
	return false
func _windows() -> void:
	var dark = level.time in ["night", "dusk"] and not mem().get("blackout", false); for h: String in level.homes: if level.homes[h].glass.size(): level.lights_on(h, dark and (home_awake(h) or h == "k" or (h == "t" and Game.flag("den_tree"))))
func _tick(d: float) -> void:
	_people(); if randf() < .1: _windows()
	_place()
	if escort and is_instance_valid(escort): _escort()
	if duel and is_instance_valid(duel): _duel()
	if race and is_instance_valid(race): _race()
	var h := level.home_at(p.global_position); if h in ["f", "h", "r", "e"] and roam() and not supper.on and not Game.flag("den_attic") and h != mem().get("trespass", ""):
		for id: String in here: var n: NPC = here[id]; if Folk.D.has(id) and Folk.D[id].home == h and not n.dead and level.home_at(n.global_position) == h and bond(id) < 1 and n.seat.size() < 6 and n._sight(p, 7.0, 90) and not st.talking:
			mem().trespass = h; n.say(["That's my floor you're standing on.", "Did I leave the door open? Did you?", "We're having a normal evening. Please."][absi(id.hash()) % 3], 3.2); Game.witness(n.title, "standing in the house"); Game.rep("trust", -1); break
	for id: String in here: # they know you, or have decided they do
		var n: NPC = here[id]; if not told.get(id, false) and n.seat.is_empty() and Game.flag("met_" + id) and not st.talking and n.mind == "routine" and n._sight(p, 5.0, 70): told[id] = true; n.say(_hello(id), 2.8); break
	if level.chatter.size(): level.chatter[1] -= d; if level.chatter[1] <= 0: level.chatter = []
func _place() -> void: # each part of town has its own way of being quiet
	var out_ := p.zone == "out"; var d := Plan.district(p.global_position); var n: String = {birch = "alder"}.get(d, d); if level.time == "night" and n in ["alder", "orchard", "commons"] or level.time == "dusk" and n == "alder": n = "night"
	Sfx.place("place_" + n if not supper.on and not Game.rehearsal else "", (-11.0 if level.time != "dusk" else -13.0) if out_ else -26.0)
func _hello(id: String) -> String:
	var b := bond(id); var tr: Array = Recipe.traits(s().recipe); if b < 0: return ["Keep walking.", "Not today.", "I've nothing to say to the Office."][absi(id.hash()) % 3]
	if randi() % 3 == 0 and tr.size(): return "New look? No. Same %s." % str(tr[randi() % mini(3, tr.size())]).trim_prefix("a ").trim_prefix("an ")
	return {night = ["You're up late.", "Mind the dark bits."], day = ["Afternoon.", "Look who it is."], dawn = ["Morning. Already.", "You're early, or I'm late."], dusk = ["Evening.", "Lamps are coming on. Go careful."]}[level.time][randi() % 2]
# ---------------------------------------------------------------- what happens
func _begin(e: String) -> void:
	match e:
		"pickup": Sfx.play("bus", level.mark("orchard_w"), 2); if here.has("pip"): here.pip.say("It didn't stop. It looked right at me.", 3)
		"sale": _sale()
		"brown":
			mem().blackout = true; LightField.set_group("porch", false); LightField.set_group("street", false); Sfx.play("breaker", null, 2); level.ripple(p.global_position, 60); _windows(); Game.tell("Every light on Orchard Street has gone out", "warn")
			st.add("s_bench", "Throw the street breaker", func() -> void: _relight(), "", {r = 1.9, cond = func() -> bool: return ev == "brown"}); var m = st.who("meter", "coat", "swing", 0.0, "coat"); m.title = "Meter Reader"; m.routine = [{p = level.mark("swing"), dur = 5, clip = "peer"}, {p = level.mark("pool"), dur = 5, clip = "peer"}, {p = level.mark("s_yard"), dur = 6, clip = "peer"}]
		"last": st.ring_at = "k_phone"
		"door": level.doors.first.locked = false; Sfx.loop("", "Music"); st.add("first_step", "Step through", _through, "", {r = 1.5, major = true, once = true, cond = func() -> bool: return ev == "door" and level.doors.first.is_open()})
func _missed(e: String) -> void:
	close_ev(e, "missed")
	match e:
		"pickup": Game.setf("pip_tree"); mem().pip_day = s().day; news("Bus denies existence of boy", "The number four did not stop on Orchard Street this morning. The depot states that there is no number four, and that it has a clean record. The boy has been seen in a tree.", 2)
		"sale": Game.setf("sale_missed"); mem().sold_to = "august"; news("Widow clears house, regrets nothing", "Mrs O. Finch disposed of the late Mr Finch's effects between noon and two. A lady in half a mask took the night light and the lid of a pan, and paid in advance.", 1)
		"brown": Game.setf("brown_missed"); _lights(); like("ray", -1); news("Orchard Street dark for an hour", "Power returned by itself a little before seven. One household reports that somebody had read the meter, washed up, and gone.", 2); if st.npcs.has("meter") and is_instance_valid(st.npcs.meter): st.npcs.meter.queue_free()
		"last": Game.setf("last_missed"); st.ring_at = ""; news("Night programme: one song, six hours", "Listeners report that Miss Calloway played the same record from midnight until dawn and did not say why. She did not sound tired.", 1)
		"door": close_ev("door", ""); level.doors.first.locked = true # it is patient
func _lights() -> void: mem().erase("blackout"); LightField.set_group("porch", true); LightField.set_group("street", Level.TIMES[level.time].street); level.ripple(p.global_position, 60); _windows()
func _relight() -> void:
	p.model.play("use"); Sfx.play("breaker", p.chest(), 4); close_ev("brown", "done"); _lights(); Game.setf("brown_fixed"); like("ray", 2); like("nadine", 1); Game.rep("trust", 1); Game.deed("Put the lights back on, Orchard Street."); Game.learn("dark"); news("Lights restored by passer-by", "An individual described as %s threw the street breaker at %s. Mr R. Harker says they are welcome to his nail gun." % [", ".join(Recipe.traits(s().recipe).slice(0, 2)), clock(hour())], 2); Game.note("I put Orchard Street's lights back on. Ray Harker owes me one. The dark seems to think I owe it one.")
func _sale() -> void:
	var L := [["potlid", "w_potlid", 2], ["umbrella", "w_umbrella", 3], ["nightlight", "table_lamp", 2], ["decor:rocker", "rocker", 2], ["decor:mannequin", "mannequin", 2]]; for i in L.size():
		var q: Array = L[i]; var it: String = q[0]; var nm: String = Game.ITEMS[it].n if Game.ITEMS.has(it) else Den.DECOR[it.get_slice(":", 1)].n; st.add(level.off("f_yard", Vector3(-2.4 + i * 1.2, .05, .9)), "%s, %d coins" % [nm, Past.price(q[2])], func() -> void: buy(it, q[2]), q[1], {pitch = 90 if (q[1] as String).begins_with("w_") else 0, cond = func() -> bool: return ev == "sale" and not owned(it)})
func owned(it: String) -> bool: return Game.has(it) if not it.begins_with("decor:") else mem().get(it, false)
func buy(it: String, n: int) -> bool:
	n = Past.price(n); if not Game.take("coin", n): Game.tell("You need %d coins" % n, "warn"); return false
	if it.begins_with("decor:"): mem()[it] = true; den.gain(it.get_slice(":", 1))
	else: grant(it)
	Sfx.play("coin", p.chest()); if ev == "sale": Game.setf("sale_done"); like("finch", 1); mem().ev_sale = "done"
	return true
func grant(it: String) -> void:
	Game.give(it, 10 if it == "nails" else 1); var K: Dictionary = Game.ITEMS[it]
	if K.t == "ranged": Game.s.ranged = it; var a: String = Game.RANGED[it].ammo; if a != "": Game.give(a, {nails = 20, flares = 4, film = 6}[a], true)
	if K.t == "keep" and s().keep.size() < 2: s().keep.append(it)
func _through() -> void:
	p.control = false; await st.ui.fade_to(1, .8); close_ev("door", "done"); await st.words([["", "A hall. Your hall, before the split levels. Four coats on the hooks. The second one down is yours and it still fits."], ["", "At the end of the hall a television is on with the sound off. A man inside it looks up, and trims a second from the end of what you were about to do."], [People.you(), "Who lives here?"], ["Channel Nine", "NOBODY, FOLKS. And they've been terrific."]]); Game.setf("met_channel"); await st.ui.introduce("channel"); p.control = true; Game.learn("door"); Game.note("There is a hall behind the standing door. It opens at three. A man with a television for a head lives in the last room, or on it."); news("Door on burned lot found open", "Neighbours closed it. Neighbours report it was open again.", 1); level.doors.first.target = 0; pass_time(.6); await st.ui.fade_to(0, .8)
func _escort() -> void:
	var g: Vector3 = level.mark("corner_w"); if escort.global_position.distance_to(g) < 5.0 or p.global_position.distance_to(g) < 3.0 and escort.global_position.distance_to(p.global_position) < 5: _walked(); return
	var q = escort.global_position.distance_to(p.global_position); var to = p.global_position + (escort.global_position - p.global_position).normalized() * 1.3; escort.routine = [{p = to if q > 2.4 else escort.global_position, dur = 99}]; escort.ri = 0; escort.cfg = escort.cfg.duplicate(); escort.cfg.walk = 2.6 if q > 4 else 1.7
func _walked() -> void:
	var n = escort; escort = null; close_ev("pickup", "done"); Game.setf("pip_safe"); like("pip", 2); like("nadine", 2); like("bea", 1); like("leo", 1); Game.rep("trust", 2); Game.deed("Walked a boy to school."); Sfx.play("bus", n.global_position, 2); await st.talk(n, [["Pip Harker", "It stops for Leo. It has to. He writes it down."], ["Pip Harker", "Don't hold my hand now. People can see. ...You can use the treehouse. I'll tell it."]]); Game.setf("den_tree"); den.setup(); news("School attendance up by one", "A stranger was observed walking a child to the corner at an ordinary speed. The child has asked us to say he was walking the stranger.", 2); Game.note("Pip says I can use the treehouse behind the shed. He says he'll tell it."); slots.erase("pip")
# ---------------------------------------------------------------- rivals: duels and races
const PRIZE := {mercy = "", spindle = "", august = "shadow", penny = "swap", channel = "", billie = ""}
func fight(n: NPC, id: String) -> void:
	duel = n; n.stand(); n.set_meta("res_cfg", n.cfg); n.kind = "rival"; n.cfg = NPC.KIND.rival; n.trick = Folk.RIVALS[id].move; n.hostile = true; n.duel = true; n.max_hp = 120.0 + 25 * int(mem().get("wins_" + id, 0)); n.hp = n.max_hp; n.max_posture = 70; n.posture = 0; n.model.set_held(Game.WEAPONS[Folk.RIVALS[id].kit].mesh); n.remove_from_group("res"); n.add_to_group("foe"); n.frozen = false; n.scripted = false; n.susp = 1; n.last_seen = p.global_position; n.seen_t = 0; n.set_mind("chase"); st.ui.hud.boss = n; Sfx.play("sting"); Sfx.loop("music_night"); if not n.yielded.is_connected(_won): n.yielded.connect(_won)
func _duel() -> void:
	if p.hp <= 12 and not p.dead: _lost()
	elif p.global_position.distance_to(duel.global_position) > 30: _lost(true)
func _calm(n: NPC) -> void:
	n.duel = false; n.hostile = false; n.kind = "res"; n.cfg = NPC.KIND.res; n.trick = ""; n.blocking = false; n.remove_from_group("foe"); if not n.is_in_group("res"): n.add_to_group("res")
	n.model.set_held(""); n.model.set_flash(Color(0, 0, 0, 0)); n.model.visible = true; n.set_state("move"); n.set_mind("routine"); n.routine = []; n.home = n.global_position; st.ui.hud.boss = null; duel = null; slots.erase(n.get_meta("id")); st.sound()
func _won(n: NPC) -> void:
	var id: String = n.get_meta("id"); await get_tree().create_timer(1.2).timeout; if not is_instance_valid(n): return
	_calm(n); n.hp = 40; var first := int(mem().get("wins_" + id, 0)) == 0; mem()["wins_" + id] = int(mem().get("wins_" + id, 0)) + 1; Game.setf("rv_%s_beat" % id); like(id, 1); await st.talk(n, [[n.title, {mercy = "Oh. It's stopped. For a second there, it stopped.", spindle = "Good stitch. That one'll hold.", august = "Bravo. Do let me tell it, I tell it better.", penny = "Fine. FINE. You were there first. Put it in writing.", channel = "AND THAT'S OUR SHOW. ...Nobody has ever pulled the plug and stayed in the room.", billie = "I didn't see that. I did not see that! Tell me what it looked like."}[id]]])
	n.frozen = false; n.model.stop()
	if first:
		s().points += 1; Game.tell("Skill point earned", "skill"); if PRIZE[id] != "": Game.learn(PRIZE[id])
		else: grant(Folk.RIVALS[id].gift)
		news("Two seen fighting, then talking", "%s and %s were observed behind Orchard Street. Accounts agree that somebody won. They do not agree on who was who." % [n.title, _alias()], 2); Game.deed("Beat %s." % n.title); Game.rep("fear", 1)
func _lost(ran := false) -> void:
	var n = duel; var id: String = n.get_meta("id"); mem()["losses_" + id] = int(mem().get("losses_" + id, 0)) + 1; _calm(n); p.hp = maxf(p.hp, 25); news("%s seen %s" % [_alias().capitalize(), "leaving in a hurry" if ran else "sitting on the kerb"], "%s declined to comment, and then commented at length." % n.title, 1); if ran: n.say("Next time, then.", 3); return
	await st.talk(n, [[n.title, {mercy = "That's enough. You're soaked.", spindle = "Down you go. Stay down till it's set.", august = "We'll say you slipped.", penny = "Delivered!", channel = "CUT. We'll fix it in the edit.", billie = "Yes. That's how it went both times."}[id]]])
func start_race(n: NPC) -> void:
	race = n; n.stand(); race_to = "corner_e" if p.global_position.distance_to(level.mark("corner_e")) > p.global_position.distance_to(level.mark("corner_w")) else "corner_w"; n.cfg = n.cfg.duplicate(); n.cfg.walk = 4.7; n.routine = [{p = level.mark(race_to), dur = 99}]; n.ri = 0; Game.tell("First to the %s end of Orchard Street" % ("east" if race_to == "corner_e" else "west"), "warn"); st.ui.hud.objective("Beat Penny to the %s corner of Orchard Street." % ("east" if race_to == "corner_e" else "west"))
func _race() -> void:
	var g: Vector3 = level.mark(race_to); var me = p.global_position.distance_to(g) < 3.0; if not me and race.global_position.distance_to(g) > 1.6: return
	var n = race; race = null; n.cfg = NPC.KIND.res; slots.erase("penny"); st.ui.hud.objective(""); mem()["race_" + ("won" if me else "lost")] = int(mem().get("race_" + ("won" if me else "lost"), 0)) + 1; if me: like("penny", 2); Game.learn("swap"); Game.deed("Outran the courier.")
	else: like("penny", 1); n.say("Signed for. By me. Before you got here.", 3)
# ---------------------------------------------------------------- noticing: the sky, the mirror, the clock
func _watch(d: float) -> void:
	if st.talking or not p.control or p.cam == null: return
	var look = -p.cam.global_basis.z; var sky = p.zone == "out" and rad_to_deg(look.angle_to(LightField.sun_dir)) < 16 and p.velocity.length() < .3
	if sky: sky_t += d
	elif sky_t > 0: sky_t = 0
	if sky_t > 30: sky_t = -600; _sky_call()
	if sky_t > 3 and fmod(sky_t, 6.0) < d: Sfx.play("fork_hum", null, -22 + sky_t * .5, .5 + sky_t * .01)
	var bare := not Recipe.has_mask(s().recipe); var near = p.global_position.distance_to(level.mark("e_dol")) < 2.6 and p.zone == "e_dol" and bare and level.time == "night"
	mir_t = mir_t + d if near and not s().laws.has("mirrored") else 0.0
	if mir_t > 8: mir_t = 0; await st.words([["", "The mirror is late. You have stopped moving and it has not, quite. It is looking at your face as if it had been told about it."], ["", "Then it does what you were about to do."]]); Game.learn("mirrored")
func _sky_call() -> void:
	var moon := level.time == "night"; Sfx.play("phone_ring", null, 4); p.control = false; await get_tree().create_timer(1.2).timeout; await st.words([["Receiver", "You have been looking at us. Most people blink."], ["Receiver", "The %s is a line like any other. It was never disconnected. Nobody thought to look for the bill." % ("moon" if moon else "sun")], ["Receiver", "We can lend you something. It is not a gift. We do not know how to do gifts." if not mem().get("sky_" + ("moon" if moon else "sun"), false) else "You have already had this one."]])
	p.control = true; if mem().get("sky_" + ("moon" if moon else "sun"), false): return
	mem()["sky_" + ("moon" if moon else "sun")] = true; Game.setf("exchange"); if moon: Game.learn("sleep")
	else: s().points += 1; Game.tell("Skill point earned", "skill"); Game.tell("The operator will take your calls: dial 0000", "receiver")
	Game.note("I looked at the %s for half a minute and it answered. The operator is on 0000 now, from any phone." % ("moon" if moon else "sun")); Game.rep("office", 1)
# ---------------------------------------------------------------- what gets written down
func news(head: String, text: String, weight := 1) -> void:
	s().news.append({d = s().day, h = hour(), head = head, text = text, w = weight}); if s().news.size() > 40: s().news.pop_front()
	if weight >= 2 and not s().media.has(head): s().media.append(head)
func _alias() -> String: return s().legend if s().legend != "" else "the relief"
func paper() -> Dictionary: # the Courier prints whatever happened since the last one
	var L: Array = s().news.filter(func(q: Dictionary) -> bool: return q.d >= s().day - 1); L.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.w * 100 + a.d * 24 + a.h > b.w * 100 + b.d * 24 + b.h); L = L.duplicate()
	var W: Array = s().witnesses; if W.size() and L.size() < 3: var w: Dictionary = W[(s().day * 7) % W.size()]; L.append({head = "Letters: %s" % _alias(), text = "Sir, I saw it. It was %s, %s. My wife says it was not. We are not speaking. Yours, %s." % [w.look, w.act, w.who], w = 1})
	var fill := [["Town council meets, again", "The council met on Tuesday, and on what the minutes also describe as Tuesday."], ["Supper at Number Twenty", "Mrs C. Ellery received guests last evening. The Courier has never been able to establish that any of them left."], ["Lost: one league", "Ten persons and a bus. Finder please return to Alder Street."], ["Weather", "Dry, except near the crossroads."], ["Corrections", "Yesterday's Courier stated that number nine had one resident. We apologise to the others."]]; var i := int(s().day)
	while L.size() < 4: var q: Array = fill[i % fill.size()]; L.append({head = q[0], text = q[1], w = 0}); i += 1
	return {day = s().day, lead = L[0], rest = L.slice(1, 4), small = _small()}
func _small() -> Array:
	var A := ["FOR SALE. Wedding dress, size 12, worn once by mistake.", "WANTED. Night manager. Must not mind being the only one.", "ROOM. By the week, coins only. Ask Gus, Sycamore Court.", "OPERATOR. If the line has been kind to you, dial 0000.", "For a lighter step, 1969. For a bigger head, 0611. We take no responsibility.", "PIANO LESSONS. She can hear you anyway."]; return range(3).map(func(i: int) -> String: return A[(int(s().day) * 2 + i) % A.size()])
func read_paper() -> void:
	if not Game.has("newspaper"): Game.give("newspaper", 1, true)
	var D := paper(); await st.ui.paper(D); if int(D.lead.w) >= 2 and not s().laws.has("moth") and s().media.size() >= 2: await st.words([["", "You are in it again. You fold the page along the crease that says %s, and then again, and it moves." % _alias()]]); Game.learn("moth")
func radio() -> void:
	var L: Array = [["Inez, on the radio", "This is the voice after midnight." if level.time == "night" else "This is a recording of the voice after midnight."]]; var N: Array = s().news; if N.size(): var q: Dictionary = N[-1]; L.append(["Inez, on the radio", "%s. %s" % [q.head, q.text]])
	var nx := _next_event(); if nx != "": L.append(["Inez, on the radio", "A listener writes: \"%s\"" % EV[nx].tip])
	else: L.append(["Inez, on the radio", "It is %s. If you know where your children are, consider telling them where you are." % clock(hour())])
	if Game.flag("last_missed") and level.time == "night": L = [["", "The same song, from the beginning. She lets it finish. She starts it again."]]
	await st.words(L); mem().radio = s().day
func tv() -> void:
	var h := late(); if h > 25 and not Game.flag("met_channel"): await st.words([["", "Snow. Then a kitchen, from above. It takes you a moment to recognise the back of your own head."], ["Television", "DON'T TURN ROUND, FOLKS, THEY HATE THAT."]]); return
	if Legend.top().get("told", 0.0) >= 1.0: Legend.move("known", 1); await st.words(Legend.tv_lines(Legend.top())); return
	var tr: Array = Recipe.traits(s().recipe); var A: Array = [["Television", "Authorities are looking for a person with %s. Authorities would like it known that they are not in a hurry." % (tr[0] if tr.size() else "a face")]]; if s().media.size(): A = [["Television", "%s. More after these messages." % s().media[-1]], ["Television", "One viewer says monster. One viewer says lovely manners. The people have spoken, and they should stop." if s().rep.fear > 0 and s().rep.trust > 0 else ("Viewers are advised to keep a light on." if s().rep.fear > s().rep.trust else "Viewers have asked for your address, to send a cake.")]]
	await st.words(A)
func _next_event() -> String:
	var h := late(); var best := ""; var bt := 99.0; for e: String in EV: if done(e) == "": var w := fposmod(float(EV[e].h[0]) - h, 24.0); if w < bt and w < 14: bt = w; best = e
	return best
# ---------------------------------------------------------------- things to use
func _things() -> void:
	for q: String in ["f_phone", "h_phone", "k_phone", "e_phone"]: st.add(q, func() -> String: return "Answer" if st.ring_at == q else "Pick up the receiver", func() -> void: st.phone(q))
	for q: String in ["f_tv", "h_tv", "r_tv", "e_tv", "k_c5_tv", "k_c2_tv", "k_c1_tv"]: st.add(q, "Watch for a minute", tv)
	for q: String in ["h_radio", "r_sink"]: st.add(q, "Listen", radio, "", {r = 1.5})
	for q: String in ["orchard_n", "k_lot", "street_phone"]: st.add(level.off(q, Vector3(1.6, 0, .9)), "Carbon Hill Courier. Take one", read_paper, "ice_machine" if q == "k_lot" else "crate", {s = .55 if q == "k_lot" else .7, r = 1.8})
	st.add("k_c6_desk", "", Callable()).on = false; for q: String in ["r_garden", "r_garden2"]: st.add(q, "Water the beds", func() -> void: _water(q), "", {r = 1.6, major = true, cond = func() -> bool: return Game.flag("reyes_ask") and not (mem().get("watered", []) as Array).has(q)})
	for q: Array in [["f_chair", Vector3.ZERO], ["e_bed", Vector3.ZERO]]: st.add(level.mark(q[0]), "Look at the clock", _twenty, "", {r = 2.0, cond = func() -> bool: return absf(hour() - 21.67) < .25 and not s().laws.has("watchstop")})
	if roam() and not mem().has("coins"): mem().coins = []
	var rng := RandomNumberGenerator.new(); rng.seed = int(s().day) * 97 + 5; var M := MARKS_OUT.duplicate(); for i in 7: # small change, every day somewhere else
		var k: String = M[rng.randi() % M.size()]; M.erase(k); st.add(level.off(k, Vector3(rng.randf_range(-1.2, 1.2), .03, rng.randf_range(-1.2, 1.2))), "Pick up the coin", func() -> void: mem().coins.append(k); Game.give("coin"), "sheet_tins", {minor = true, once = true, s = .35, r = 1.4, tint = "#e8c050", cond = func() -> bool: return roam() and not (mem().get("coins", []) as Array).has(k)})
	for w: Array in LEFT: st.add(level.off(w[1], Vector3(w[2], .05, w[3])), "Take the " + (Game.ITEMS[w[0]].n as String).to_lower(), func() -> void: Game.give(w[0]), "w_" + w[0], {once = true, pitch = 90, cond = func() -> bool: return roam() and not Game.has(w[0])})
	st.add("tree", "Keep still", _still, "", {r = 2.4, cond = func() -> bool: return roam() and not s().laws.has("hush") and (late() >= 23.0)})
	st.add("k_back", "Take the flash camera", func() -> void: grant("camera"), "w_camera", {once = true, pitch = 90, cond = func() -> bool: return roam() and not Game.has("camera") and hour() > 20}); st.add("pool", "Take the claw hammer", func() -> void: Game.give("hammer"), "w_hammer", {once = true, pitch = 90, cond = func() -> bool: return not Game.has("hammer")}); st.add("grill", "Take the bat", func() -> void: Game.give("bat"), "w_bat", {once = true, pitch = 90, cond = func() -> bool: return not Game.has("bat")})
	st.add("h_cel", "Take the flare pistol", func() -> void: grant("flare"), "w_flare", {once = true, pitch = 90, cond = func() -> bool: return not Game.has("flare")}); st.add("e_kit", "Take the kitchen knife", func() -> void: Game.give("knife"), "w_knife", {once = true, pitch = 90, cond = func() -> bool: return not Game.has("knife")}); st.add("h_gar", "Take a strip of nails", func() -> void: mem().nails = s().day; Game.give("nails", 10), "sheet_tins", {once = true, cond = func() -> bool: return Game.has("nailer") and int(mem().get("nails", 0)) != int(s().day)})
func _water(q: String) -> void:
	p.model.play("tend"); Sfx.play("hush", p.chest(), -6); mem().watered = (mem().get("watered", []) as Array) + [q]; if mem().watered.size() >= 2 and not Game.flag("reyes_garden"): Game.setf("reyes_garden"); like("reyes", 2); Game.tell("The beds are done. He'll have noticed.")
## somebody put these down and has not come back for them: item, where, how far from it
const LEFT := [["pan", "e_kit", .6, .3], ["leash", "h_yard", 1.0, .4], ["bagball", "k_c5_tv", .8, .6], ["mop", "e_screen", 1.2, .5], ["bottle", "corner_e", .9, -.6], ["cane", "f_yard", -1.0, .6]]
func _still() -> void: await st.words([["", "You sit with your knees up in somebody's childhood and do not move."], ["", "The dog stops. The fridge three houses down stops. Something that was walking on the grass stops too, and waits to hear which of you it was."], ["", "It isn't you. You fold the quiet along its crease and put it in your coat."]]); Game.learn("hush")
func _twenty() -> void: await st.words([["", "Twenty to ten. You wait for it to be nineteen minutes to. It waits for you."], ["", "Somewhere a bus is due. Everyone in the room is very still, including the ones who aren't here."]]); Game.learn("watchstop")
# ---------------------------------------------------------------- conversation
func chat(n: NPC, id: String) -> void:
	if st.talking: return
	var P: Dictionary = Folk.all()[id]; var rival := Folk.RIVALS.has(id); st._hold(n)
	if n.seat.size() == 6 and n.model.rotation.x < -1: st._free(n); return
	if not Game.flag("met_" + id):
		Game.setf("met_" + id); if P.has("line"): st.ui.end_talk(); st.shot(n, 1.8); await st.ui.introduce(id); st.shot(n)
		await st.ui.say(n.title, P.talk[0] if rival else P.talk.any[0], n)
	else: await st.ui.say(n.title, _line(id, P, rival), n)
	if int(mem().get("chat_" + id, 0)) != int(s().day): mem()["chat_" + id] = s().day; like(id, 1)
	while is_instance_valid(n):
		var O: Array = _topics(n, id); O.append_array(jobs.asks(id)); O.append(["Heard anything?", func() -> void: await _gossip(n, id)]); O.append(["Good %s." % {night = "night", dusk = "evening"}.get(level.time, "day"), Callable()]); var c := await st.ask(n, n.title, _lead(id), O.map(func(q: Array) -> String: return q[0])); if not O[c][1].is_valid(): break
		await O[c][1].call(); if O[c].size() > 2 or not is_instance_valid(n) or not st.talking: break
	if is_instance_valid(n) and st.talking: st._free(n)
func _lead(id: String) -> String: var b := bond(id); return "They are waiting to see if you'll go." if b < 0 else (["Well?", "Was there something?", "Go on, then."][(int(s().day) + absi(id.hash())) % 3] if b < 4 else "They've made room for you to lean on something.")
func _line(id: String, P: Dictionary, rival: bool) -> String:
	if rival: var i := int(mem().get("ln_" + id, 0)) + 1; mem()["ln_" + id] = i; return P.talk[i % P.talk.size()]
	var L: Array = P.talk.any.duplicate(); L.append_array(P.talk.get("night" if level.time == "night" else "day", [])); var i := int(mem().get("ln_" + id, 0)) + 1; mem()["ln_" + id] = i; return L[i % L.size()]
func _gossip(n: NPC, id: String) -> void:
	var A := []; var e := _next_event(); if e != "": A.append(EV[e].tip)
	var W: Array = s().witnesses; if W.size(): var w: Dictionary = W[randi() % W.size()]; A.append("%s says there's something about with %s. Saw it %s. Friend of yours?" % [w.who, w.look, w.act])
	if s().media.size(): A.append("Did you see the Courier? \"%s.\" They never ring to check." % s().media[-1])
	if not s().closed.has("supper"): A.append("The Ellerys do a supper every night at eight. I've been twice. I've been told I've been twice.")
	if not Game.flag("den_court"): A.append("Gus has number three going, if you need somewhere that's yours. Coins only. He says it's clean, and he says it quickly.")
	var r: String = Folk.RIVALS.keys()[(int(s().day) + absi(id.hash())) % 6]; if not Game.flag("met_" + r): A.append({mercy = "There's a woman stands at the crossroads in the dry. Then it isn't dry.", spindle = "Somebody's been mending the laundry. Not the clothes. The laundry.", august = "The Ellery lawn, after five. Half a face, very good manners. Don't lend her anything.", penny = "You'll hear the bells first. If you see her, she's already been.", channel = "If the set's still on after two, turn it off at the wall. If it's still on after that, come and find me.", billie = "There's a little lady sits by the empty pool. She said hello before I came round the corner."}[r])
	mem().gos = int(mem().get("gos", 0)) + 1; await st.ui.say(n.title, A[int(mem().gos) % A.size()], n)
func _topics(n: NPC, id: String) -> Array:
	var O := []; var S := func(L: Array) -> void: for q: String in L: await st.ui.say(n.title, q, n)
	if Folk.RIVALS.has(id): return _rival(n, id, S)
	match id:
		"finch":
			if ev == "sale": O.append(["What's for sale?", func() -> void: await S.call(["It's all marked. Coins on the step. If it was his, it's cheap. If it was ours, it isn't out here."])])
			if Game.has("newspaper") and not s().laws.has("standin"): O.append(["Could you cut me a pattern?", func() -> void: Game.setf("finch_fitted"); await S.call(["Out of the Courier? You're in it, it'll drape nicely. Stand still. Not that still.", "There. That's you, more or less. Leave it somewhere and people will talk to it for a good ten seconds."]); Game.learn("standin"); like("finch", 1)])
			elif not s().laws.has("standin"): O.append(["Could you cut me a pattern?", func() -> void: await S.call(["Bring me paper, dear. Newsprint's best. It already knows what people look like."])])
		"ray":
			if Game.flag("brown_fixed") and not Game.has("nailer"): O.append(["You said I was welcome to something.", func() -> void: await S.call(["Nail gun. Don't point it at anything you'd have to explain."]); grant("nailer")])
			if Game.has("nailer") and Game.count("coin") > 0: O.append(["Got any nails? (1 coin)", func() -> void: if Game.take("coin"): Game.give("nails", 10)])
			if ev == "brown": O.append(["What's happened to the lights?", func() -> void: await S.call(["Breaker's in the shed out back, past the swings. I'd go. I was going to go. There's a fella out there reading the meter and we haven't got a meter."])])
		"nadine":
			if not Game.flag("nurs_told"): O.append(["Who's the fifth plate for?", func() -> void: await S.call(["Upstairs, at the back. There's a room with a chair and a very small coat. We don't remember it being built."]); Game.setf("nurs_told"); like("nadine", 1); Game.note("The Harkers have a nursery nobody remembers building. Nadine lays a fifth plate for it.")])
			if bond("nadine") >= 3 and not Game.flag("den_attic"): O.append(["Is anybody using the attic?", func() -> void: await S.call(["Corey, for sulking. Go on. Mind the third stair, and if you hear a baby, that's nothing, we've had it looked at."]); Game.setf("den_attic"); den.setup(); Game.note("Nadine Harker says I can use the attic.")])
		"corey": if s().media.size() and not Game.flag("corey_tape"): O.append(["Have you got me on tape?", func() -> void: await S.call(["Eleven minutes of you. In nine of them you're facing away. Hey, there's a number that comes up between channels. Four-two-four-two. It does something to the colour."]); Game.setf("corey_tape"); like("corey", 1); Game.note("Corey Harker taped a number from between the channels: 4242.")])
		"pip":
			if ev == "pickup" and escort == null: O.append(["I'll walk you to the corner.", func() -> void: await S.call(["You have to go at my speed. My speed is quite fast."]); escort = n; st.ui.hud.objective("Walk Pip to the west corner before the bus gives up."), true])
			if Game.flag("pip_tree") and not Game.flag("den_tree"): O.append(["Can I come up?", func() -> void: await S.call(["Are you small?", "Then are you sorry?", "...Okay. You can use it. But it's still mine at weekends."]); Game.setf("den_tree"); den.setup(); like("pip", 1); Game.note("Pip let me use the treehouse. You have to be small or sorry. I was sorry.")])
		"leo": if not Game.flag("leo_sky"): O.append(["What's on the list?", func() -> void: await S.call(["You. Four times. And things to try. Look at the sun for thirty seconds, somebody answers. I got to nineteen."]); Game.setf("leo_sky"); Game.note("Leo Ortiz says if you look straight at the sun, or the moon, for thirty seconds, somebody answers.")])
		"reyes":
			if not Game.flag("reyes_ask"): O.append(["Need a hand with anything?", func() -> void: await S.call(["Two beds want water. This side and that side. I'd do it. My knees have a prior engagement."]); Game.setf("reyes_ask")])
			elif Game.flag("reyes_garden") and not s().laws.has("tilt"): O.append(["The beds are done.", func() -> void: await S.call(["I saw. You came back for the second one. Most don't.", "Here. My level. Twenty-six years, and the only honest thing down there. You lean on it hard enough and the ground agrees with you."]); Game.setf("reyes_level"); Game.learn("tilt")])
		"gus":
			if not Game.flag("den_court"): O.append(["Is there a room? (3 coins)", func() -> void: await _rent(n, S)])
			O.append(["What's in lost property?", func() -> void: await _lost_property(n)])
		"yolanda": O.append(["Could you take a look at me?", func() -> void: await _patch(S)])
		"inez":
			if mem().get("danny", false) and ev == "last": O.append(["Danny's on the phone. Now.", func() -> void: await _danny(n), true])
			if not Game.flag("interview") and s().day > 1: O.append(["You could ask me yourself.", func() -> void: await _interview(n, S)])
		"ellery", "fenn": O.append_array(supper.topics(n, id, S))
	return O
func _patch(S: Callable) -> void:
	p.hp = p.max_hp; Game.setf("yolanda_kit"); if int(mem().get("mint_day", 0)) != int(s().day): mem().mint_day = s().day; Game.give("mints")
	await S.call(["Bruise, bruise, that's a bite, that's a bruise from a shape I'm not going to ask about. Done."])
func _trade(id: String, it: String, S: Callable) -> void:
	if Game.take("coin", 4): grant(it); like(id, 1)
	else: await S.call(["That's not four."])
func _rent(n: NPC, S: Callable) -> void:
	if not Game.take("coin", 3): await S.call(["Coins. Three. It's not a principle, it's just all the register takes."]); return
	await S.call(["Number three, upstairs. Bed, set, wardrobe. The last guest left it very clean. On foot. In November."]); Game.give("motelkey"); Game.setf("den_court"); level.doors.k_c3.locked = false; den.setup(); like("gus", 1); Game.note("Number three at Sycamore Court is mine by the week. There is a book by the door for how I want things kept."); news("Court has paying guest", "Mr G. Pell confirms number three is let. Asked to whom, he described %s." % ", ".join(Recipe.traits(s().recipe).slice(0, 3)), 1)
func _lost_property(n: NPC) -> void:
	var L := [["decor:grand_clock", 3], ["decor:tv_set", 2], ["decor:trunk", 2], ["decor:plant", 1], ["decor:mirror_tall", 2], ["decor:toy_shelf", 1], ["decor:hook", 1], ["flares", 2], ["film", 1]].filter(func(q: Array) -> bool: return not owned(q[0]) or q[0] in ["flares", "film"]); if mem().get("sold_to", "") == "" and done("sale") == "done": pass
	var O: Array = L.slice(0, 5).map(func(q: Array) -> String: return "%s (%d)" % [Game.ITEMS[q[0]].n if Game.ITEMS.has(q[0]) else Den.DECOR[(q[0] as String).get_slice(":", 1)].n, q[1]]); O.append("Never mind."); var c := await st.ask(n, n.title, "You have %d coins. It was all left behind. Mostly on purpose." % Game.count("coin"), O); if c < L.slice(0, 5).size(): buy(L[c][0], L[c][1])
func _interview(n: NPC, S: Callable) -> void:
	await S.call(["On the air? You? All right. One question, because one's all anybody listens to.", "What should people do if they see you?"]); var c := await st.ask(n, n.title, "The red light's on.", ["Say hello.", "Leave a light on.", "Run.", "(Say nothing. Breathe.)"]); Game.setf("interview"); Game.rep("trust", [2, 1, -1, 0][c]); Game.rep("fear", [-1, 0, 2, 1][c]); news(["\"Say hello,\" says %s", "\"Leave a light on,\" says %s", "\"Run,\" advises %s", "Forty seconds of breathing from %s"][c] % _alias(), "Miss Calloway's guest answered one question on last night's programme. Calls were received. %s" % ["Several people have said hello to the wrong person.", "Lamp oil is sold out.", "Two did, on principle.", "It is the station's most requested recording."][c], 3); like("inez", 1); await S.call([["Oh, they'll hate how much they like that.", "That's kinder than it sounded. I'll leave the pause in.", "Well. That'll sell batteries.", "...That was the best radio I've ever made."][c]])
func _danny(n: NPC) -> void:
	close_ev("last", "done"); st.ring_at = ""; Game.setf("last_done"); Game.setf("inez_line"); like("inez", 3); Game.rep("trust", 1); await st.ui.say(n.title, "Danny's been dead since eighty-nine. ...Don't you dare hang up on him. MOVE.", n); await st.ui.say("", "She is gone nine minutes. When she comes back she sits down at the desk and does not put a record on.", n); await st.ui.say(n.title, "He wanted to know if I'd fed the dog. That's all. Eleven years on that board and nobody ever carried one through for me.", n); await st.ui.say(n.title, "I can hold a line open to anybody. If somebody's waiting on the other end of it. You remember that.", n); news("A silence on the night programme", "At eleven forty Miss Calloway left her desk. Listeners describe nine minutes of an open window. Many stayed on for it.", 2); Game.deed("Carried a last call."); Game.note("Inez can hold a line open to anywhere, if somebody is waiting on the other end.")
func _rival(n: NPC, id: String, S: Callable) -> Array:
	var P: Dictionary = Folk.RIVALS[id]; var O := []; if not Game.flag("goal_" + id): O.append(["What do you want?", func() -> void: await S.call([{mercy = "I want to be rained on by something that isn't me. That's not much, is it. You'd think a sky would manage.", spindle = "A piece. Went missing when they had me open. I'd know it if I heard it.", august = "To be asked, darling. Just once, to be on the list and not beside it.", penny = "One letter left. Forty-one Linden Way. There's no Linden Way. Yet.", channel = "AN ENDING. Everybody gets one. I've got yours here somewhere.", billie = "Something I haven't already seen. You do keep nearly managing it."}[id]]); Game.setf("goal_" + id); like(id, 1); s().rivals[id] = P.goal])
	O.append(["Fight me.", func() -> void: await S.call([{mercy = "You'll get wet.", spindle = "Mind the wheel.", august = "Here? In these shoes? Oh, very well.", penny = "Quick, then.", channel = "LIVE, FROM ORCHARD STREET.", billie = "I'll try to be surprised."}[id]]); st._free(n); fight(n, id), true])
	if id == "penny": O.append(["Race you.", func() -> void: await S.call(["Oh, you POOR thing. Go."]); st._free(n); start_race(n), true])
	if not Game.has(P.gift): O.append(["Trade? (4 coins for the %s)" % Game.ITEMS[P.gift].n.to_lower(), func() -> void: await _trade(id, P.gift, S)])
	if mem().get("sold_to", "") == id and not Game.has("nightlight"): O.append(["That's Mrs Finch's night light. (2 coins)", func() -> void: buy("nightlight", 2)])
	if bond(id) >= 2 and not Game.flag("rv_%s_ally" % id): O.append(["If I needed somebody.", func() -> void: await S.call([{mercy = "Leave a window open. I'll come in with the weather.", spindle = "Knock twice on anything metal.", august = "For a party? Need you ask. No, do ask. Say it again.", penny = "I'm already on my way. That's a joke. It's also true.", channel = "WE'LL INTERRUPT OUR SCHEDULED PROGRAMME.", billie = "I'll be there. I was."}[id]]); Game.setf("rv_%s_ally" % id); Game.tell("%s will come if you need them" % n.title, "receiver")])
	return O
# ---------------------------------------------------------------- telephones, once the first contract is closed
func phone(q: String) -> void: # called with the receiver already up
	if await happen.ring(q): return
	if q == "k_phone" and ev == "last" and not mem().get("danny", false):
		await st.ui.say("A man, far off", "Is Inez there? It's Danny. I've not got long, love, they're only letting us have the one."); var c := await st.ask(null, "A man, far off", "Is she up?", ["Hold on. I'll fetch her.", "I can take a message.", "You have the wrong number."])
		if c == 0: mem().danny = true; st.ring_at = ""; await st.ui.say("A man, far off", "I'll be here. I'll be here till they say."); st.ui.hud.objective("Inez is in number six, upstairs. The line will not hold for long."); return
		if c == 1: close_ev("last", "done"); st.ring_at = ""; await st.ui.say("A man, far off", "Ask her if she's feeding the dog. She'll know. Tell her it's warm here."); Game.setf("last_done"); like("inez", 2); Game.note("Danny rang for Inez. I took a message: is she feeding the dog. It is warm there."); return
		_missed("last"); return
	var o := ["Just listening.", "Dial a number."]; if st.stage() == "free" and not s().closed.has("supper"): o.append("Is there work?")
	if st.stage() == "free" and not Game.flag("filed"): o.erase("Is there work?"); await st.ui.say("Receiver", "You are not on our books. June Pike, at the Address Office, will put you on them.")
	if Game.flag("inez_line") and supper.on and Game.flag("knows_dolly"): o.append("Inez. I need you to hold a line.")
	var C := jobs.calls() if not supper.on else []; for x: Array in C: o.append(x[0])
	var c := await st.ask(null, "Receiver", ["The line is open. The line is always open.", "You have reached you.", "Nothing has happened yet today."][int(s().day) % 3], o)
	if not (mem().get("lines", []) as Array).has(q): mem().lines = (mem().get("lines", []) as Array) + [q]
	if (mem().lines as Array).size() >= 4 and not s().laws.has("call"): await st.words([["Receiver", "That is all four of our telephones in Carbon Hill. Nobody has lifted all four since we put them in."], ["Receiver", "You may ring them yourself, now. Somebody always answers. It is the only rule we have ever got people to keep."]]); Game.learn("call")
	for x: Array in C: if x[0] == o[c]: await (x[1] as Callable).call(); return
	match o[c]:
		"Dial a number.": await st.ui.dial(self)
		"Is there work?": await supper.offer()
		"Inez. I need you to hold a line.": await supper.call_dolly()
		_: if not Game.rehearsal: st.ui.saved(Game.save())
## numbers that do something. Anything from here marks the file as borrowed time: contracts closed under it earn no points.
const CODES := {"1969": ["grav", "A lighter step", .45], "0611": ["heads", "A bigger head", 1.0], "4242": ["palette", "Another channel", 1.0], "2100": ["clock", "Hurry the day", 4.0], "0911": ["harm", "Somebody up there", .0], "1986": ["law_cost", "Free calls", .0], "7331": ["small", "A smaller step", 1.0]}
func dialled(n: String) -> String:
	if n == "0000":
		if not Game.flag("exchange"): return "This number is not in service. It says so very gently."
		return "exchange"
	if n == "0940": if not mem().get("dial_bus", false): mem().dial_bus = true; Game.give("coin", 9, true); return "The nine-forty thanks you for your patience. Your refund is in the tray."
	if n == "1998": return "That is this year. This year is engaged."
	if n == "0009": return "A bedroom. Someone small, asleep. Someone else, not."
	if not CODES.has(n): return "It rings and rings. Somebody in another house lifts their head."
	var c: Array = CODES[n]; mem()["code_" + n] = true; toggle(c[0], c[2]); return "%s: %s." % [c[1], "on" if s().mods.has(c[0]) else "off"]
func toggle(k: String, v: float) -> void:
	if s().mods.has(k): s().mods.erase(k)
	else: s().mods[k] = v
	apply_mods(); Sfx.play("ui_ok")
func apply_mods() -> void:
	var m: ShaderMaterial = st.ui.main.mat; m.set_shader_parameter("channel", 1.0 if s().mods.has("palette") else 0.0); if p.model.recipe.size(): p.apply_look()
