class_name Doorstep
extends Node
## Every front door in Carbon Hill, and what is the other side of it. You can knock, be asked in, find the spare key, use the window, or pull the boards off.
## What you did at an address is kept in town.homes: {key, shown (day you were asked in), cross (day they put you out), office, open, met}
const SHOPS := ["video", "flats", "wire", "pizza", "arcade", "press"]
const GREET := {day = ["Yes?", "It's open. No, it isn't. Who is it?", "If it's about the number, it's on the wall."], night = ["It's gone ten.", "Do you know what time it is? I don't. I'm asking.", "Say something first. So I know it's a person."]}
const YES := ["Come in, then. Mind the step, it moves.", "All right. Shoes are up to you.", "In you come. Don't sit in the one by the window."]
const NO := ["I don't know you well enough to have you see my kitchen.", "Not today. We're expecting ourselves.", "No. But thank you for knocking. Nobody knocks."]
const OUT := ["That's the wrong house. Out you go.", "I'm going to count, and you're going to be on the step.", "You've got a door of your own somewhere. Use that one."]
const WARN := ["Did I let you in?", "Who's that? Who is that?", "I didn't hear a knock."]
var town: Town; var A := {}; var live := {}; var cur := ""; var warned := ""; var wait := 0.0; var again := 0.0; var t := 0.0
func l() -> Level: return town.level
func p() -> Player: return town.p
func home(a: String) -> Dictionary:
	var M: Dictionary = town.mem(); if not M.has("homes"): M.homes = {}
	if not M.homes.has(a): M.homes[a] = {}
	return M.homes[a]
func today() -> int: return town.crowd.today()
func setup(tw: Town) -> void:
	town = tw; live = {}; cur = ""; warned = ""; A = {}
	for id: String in l().doors:
		var d: Door = l().doors[id]; if not d.own: continue
		var lot := id.get_slice("_", 0); if lot in SHOPS: continue
		var sub := id.get_slice("_", 1); var a := lot if sub == "front" else (lot + "_B" if sub == "Bfront" else id); sub = "" if sub == "front" else ("B" if sub == "Bfront" else sub)
		A[a] = {win = [], door = d, lot = lot, sub = sub, folk = Locals.house(lot).filter(func(o: String) -> bool: return Storeys.OF.get(o, "") == sub), out = _side(d, a, lot, sub, false), into = _side(d, a, lot, sub, true)}
		d.locked = not (home(a).get("open", false) or home(a).get("key", false))
	for m: String in l().marks:
		if m.ends_with("_wout"): A[m.trim_suffix("_wout")].win.append([m, m.trim_suffix("_wout") + "_win"])
		elif m.contains("_x") and m.right(1).is_valid_int(): var i := m.rfind("_x"); var n := m.substr(0, i) + "_w" + m.substr(i + 2); var a := at(l().mark(n) + Vector3.UP * .3); if a != "": A[a].win.append([m, n])
	if not Game.noise.is_connected(_heard): Game.noise.connect(_heard)
func inside(a: String, z: String) -> bool: return _in(A[a].lot, A[a].sub, z)
func _in(lot: String, sub: String, z: String) -> bool:
	if not z.begins_with(lot + "_"): return false
	if sub == "": return not z.begins_with(lot + "_B")
	return z.begins_with(lot + "_B") if sub == "B" else z in [lot + "_" + sub, lot + "_" + sub + "b"]
func _side(d: Door, _a: String, lot: String, sub: String, want: bool) -> Vector3:
	var c := d.center(); c.y = d.position.y; var n := Vector3(0, 0, 1).rotated(Vector3.UP, d._base()); for s: float in [1.0, -1.0]: if _in(lot, sub, l().zone_at(c + n * s * .8 + Vector3.UP * .3)) == want: return c + n * s * .8
	return c + n * .8
func at(q: Vector3) -> String: # whose floor this is
	var z := l().zone_at(q); if z == "out": return ""
	for a: String in A: if z.begins_with(A[a].lot + "_") and inside(a, z): return a
	return ""
func of(d: Door) -> String:
	for a: String in A: if A[a].door == d: return a
	return ""
func empty(a: String) -> bool: return A[a].folk.is_empty()
func named(a: String) -> String:
	var s: String = A[a].sub; var o := Plan.address(A[a].lot); return o if s == "" else (o + ", upstairs" if s == "B" else "%s, number %s" % [o, s.trim_prefix("n")])
func in_(a: String, up := true) -> Array: # who is home; up: only the ones who are awake
	return A[a].folk.filter(func(id: String) -> bool: var r: Dictionary = town.crowd.R.get(id, {}); return not r.is_empty() and not r.gone and inside(a, r.zone) and not (up and _zz(r)))
func _zz(r: Dictionary) -> bool: return r.i >= 0 and r.i < r.plan.size() and r.plan[r.i].zz
func welcome(a: String) -> bool: return empty(a) or int(home(a).get("shown", -9)) == today() or A[a].folk.any(func(id: String) -> bool: return town.bond(id) >= 4)
func who(id: String) -> String: return Locals.all()[id].n
func nid(n: NPC) -> String: return n.id.trim_prefix("l_")
# ---------------------------------------------------------------- the door
func prompt(d: Door) -> String:
	var a := of(d); if a == "": return d.lock_text
	if d.is_open() and d.target != 0.0: return "Close the door"
	if at(p().global_position) == a: return "Let yourself out"
	if empty(a): return "Pull off the boards" if A[a].sub == "" else "Try the painted door"
	return "Go in" if welcome(a) else "Knock"
## true when the door has been dealt with here
func use(d: Door) -> bool:
	var a := of(d); if a == "": return false
	if at(p().global_position) == a or (welcome(a) and not empty(a)): _swing(a); return true
	if empty(a): _boards(a)
	else: _knock(a)
	return true
func _swing(a: String) -> void:
	var d: Door = A[a].door; if d.is_open() and d.target != 0.0: d.target = 0.0; d._auto = 0.0; Sfx.play("door_close", d.center(), -4)
	else: d.use(p().global_position, false, true); d._auto = 7.0
func _boards(a: String) -> void:
	var st := town.st; var fl: bool = A[a].sub != ""; var ham := Game.has("hammer"); st._hold(null)
	var c: int = await st.ask(null, named(a), "Nobody has lived here for a while. The door has been painted shut." if fl else "Four boards and six nails. Two of the nails are doing the work.", ["Put a shoulder to it" if fl else ("Draw the nails with your hammer" if ham else "Pull until it gives"), "Leave it"]); st._free(null)
	if c != 0: return
	Sfx.play("board", A[a].door.center(), -10 if ham and not fl else 0); Game.make_noise(A[a].door.center(), 4.0 if ham and not fl else 13.0, "door", p()); if not (ham and not fl): _seen("breaking a door in")
	home(a).open = true; A[a].door.locked = false; A[a].door.use(p().global_position)
func _knock(a: String) -> void:
	var st := town.st; var H := home(a); st._hold(null); for i in 3: Sfx.play("board", A[a].door.center(), -12); await get_tree().create_timer(.22, false).timeout
	await get_tree().create_timer(.7, false).timeout; var up := in_(a); H.met = true
	if up.is_empty():
		var bed := in_(a, false); var tx := "Nobody comes. There are shoes behind the door, so they'll be back." if bed.is_empty() else "Something creaks, and thinks about it, and lies down again. They're asleep."
		await st.ui.say(named(a), tx, null); st._free(null); return
	var id: String = up[0]; for o: String in up: if town.bond(o) > town.bond(id): id = o
	var h := town.hour(); var late := h >= 22 or h < 6; var k := absi((id + str(today())).hash()); var B: int = town.bond(id); var cross := int(H.get("cross", -9)) >= today() - 1; Game.setf("met_l_" + id)
	var opts := ["Ask to come in"]; if not H.get("office", false): opts.append("Say you're from the Address Office")
	opts.append("Say you've got the wrong house"); var c: int = await st.ask(null, who(id), (GREET.night if late else GREET.day)[k % 3], opts); var got: String = opts[c] if c >= 0 and c < opts.size() else ""
	if got.begins_with("Ask"):
		if cross: await st.ui.say(who(id), "You. No. I've had to wash that floor.", null)
		elif B >= 1 or (int(Game.s.rep.trust) >= 3 or Legend.on("trust", 40)) and not late: H.shown = today(); await st.ui.say(who(id), YES[k % 3], null)
		else: await st.ui.say(who(id), NO[k % 3] if not late else "In the morning you can ask me again. In the morning I'll say no.", null); Game.tell("Get to know somebody here first", "note")
	elif got.contains("Office"): H.office = true; H.shown = today(); Game.rep("trust", -1); await st.ui.say(who(id), "Oh. Is it the form? We sent the form. You'd better look at whatever it is you look at.", null)
	else: await st.ui.say(who(id), "Everybody has, at one time or another.", null)
	st._free(null); if int(H.get("shown", -9)) == today(): _swing(a); if not H.get("been", false): H.been = true; town.like(id, 1)
func _seen(what: String) -> void:
	for r: Dictionary in town.crowd.R.values(): if r.n and is_instance_valid(r.n) and r.n._sight(p(), 16.0, 80): Game.witness(who(r.id), what); return
# ---------------------------------------------------------------- the pot, the window and the box: only near ones exist
func _near() -> void:
	var c := p().global_position; for a: String in A:
		var far: float = (A[a].out as Vector3).distance_to(c); if far < 24.0 and not live.has(a): live[a] = _lay(a)
		elif far > 32.0 and live.has(a):
			for u: Variant in live[a]: if is_instance_valid(u): town.st.props.erase(u); u.queue_free()
			live.erase(a)
func _lay(a: String) -> Array:
	var o := []; var st := town.st; var H := home(a); var d: Door = A[a].door
	if not empty(a):
		var side := Vector3(1, 0, 0).rotated(Vector3.UP, d._base()) * .78; var q: Vector3 = d.center() + (A[a].out - d.center()) * Vector3(.5, 0, .5) + side; q.y = _floor(q + Vector3.UP * .3, d.position.y)
		o.append(st.add(q, "Look under the pot", _pot.bind(a), "flower_pot", {r = 1.1, minor = true, s = .8, cond = func() -> bool: return not H.get("pot", false) and at(p().global_position) != a}))
	for i in A[a].win.size():
		var W := [l().mark(A[a].win[i][0]), l().mark(A[a].win[i][1])]
		o.append(st.add(W[0] + Vector3.UP * .9, "Climb in at the window", climb.bind(a, i, true), "", {r = 1.5, minor = true, key = "sill", cond = func() -> bool: return at(p().global_position) != a and p().zone == "out"}))
		o.append(st.add(W[1] + Vector3.UP * .9, "Climb out of the window", climb.bind(a, i, false), "", {r = 1.3, minor = true, cond = func() -> bool: return at(p().global_position) == a}))
	if Finds.D.has(a):
		var F: Array = Finds.D[a]; var k: String = A[a].lot + "_" + F[0]; var trunk: bool = F[1] == "trunk"
		o.append(st.add(_wall(k), func() -> String: return ("Look in the %s again" if Finds.has(a) else "Go through the %s") % ("trunk" if trunk else "box"), take.bind(a), "trunk" if trunk else "parcel", {r = 1.4, yaw = float(absi(a.hash()) % 40) - 20.0, s = .8 if trunk else 1.0}))
	return o
func _floor(q: Vector3, y: float) -> float:
	var r := p().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q, q - Vector3.UP * 2.0, 1 | Kit.ROOF)); return r.position.y if not r.is_empty() else y
func _wall(k: String) -> Vector3: # not in the middle of the floor: against the nearest thing it can lean on
	var m := l().mark(k); var sp := p().get_world_3d().direct_space_state; var best := 9.0; var to := m
	for i in 8:
		var v := Vector3(sin(i * PI / 4), 0, cos(i * PI / 4)); var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(m + Vector3.UP * .25, m + Vector3.UP * .25 + v * 1.6, 3)); if r.is_empty(): continue
		var g: float = m.distance_to(r.position - Vector3.UP * .25); if g < best: best = g; to = m + v * maxf(g - .32, 0)
	return to
func _pot(a: String) -> void:
	var H := home(a); H.pot = true; _seen("looking under a flower pot"); if absi((a + "key").hash()) % 4 == 0: Game.tell("Only a woodlouse. It has the look of a tenant.", "note"); return
	H.key = true; A[a].door.locked = false; Sfx.play("coin", A[a].out, -8); Game.tell("Spare key, " + named(a), "note")
func climb(a: String, i: int, into: bool) -> void:
	if p().climb.up: p().climb.let_go(); p().model.stop()
	var W := [l().mark(A[a].win[i][0]), l().mark(A[a].win[i][1])]; var from := p().global_position; var g: Vector3 = W[1] if into else W[0]; var n: Vector3 = ((W[1] - W[0]) * (1.0 if into else -1.0)).normalized(); var side := n.cross(Vector3.UP); var to := Vector3.INF
	for q: Vector2 in [Vector2.ZERO, Vector2(.3, 0), Vector2(0, .4), Vector2(0, -.4), Vector2(.4, .5), Vector2(.4, -.5), Vector2(.8, 0), Vector2(.7, .7), Vector2(.7, -.7), Vector2(1.2, 0)]:
		var c := g + n * q.x + side * q.y; c.y = _floor(c + Vector3.UP * .5, W[1].y) + .03; if p()._fits(c, 1.2) and (at(c) == a) == into: to = c; break
	if to == Vector3.INF: Game.tell("Something heavy has been pushed up against it", "note"); return
	if into and not welcome(a): _seen("climbing in at a window")
	Sfx.play("door_ease", from + Vector3.UP, -4); Game.make_noise(to, 3.0 if p().laws.own.on("light") else 6.5, "door", p()); p().blocking = false
	p().mant = {a = from, b = to, top = W[1].y + .82}; p().yaw = atan2(-n.x, -n.z); p().facing = p().yaw; p().set_state("mantle"); p().model.play("mantle"); if not p()._fits(to, 1.68): p()._crouch(true)
func take(a: String) -> void:
	var F: Array = Finds.D[a]; var st := town.st; var had := Finds.has(a); var by: NPC = null; for id: String in in_(a): var n: Variant = town.crowd.R[id].n; if n and is_instance_valid(n) and n._sight(p(), 7.0, 100): by = n
	st._hold(null); await st.ui.say(F[3], F[4], null); st._free(null); if had: return
	if not town.mem().has("found"): town.mem().found = []
	town.mem().found.append(a); var goods: bool = F[5] != "learn"; _give(a, F)
	if by and is_instance_valid(by) and goods:
		if town.bond(nid(by)) >= 1: by.say("Take it. It never sat right with any of us.", 3)
		else: by.say("That's ours. That was ours.", 3); town.like(nid(by), -1); Game.witness(who(nid(by)), "going through the boxes")
	if Finds.count() % 10 == 0: Game.s.points += 1; Game.tell("%d addresses gone through. Skill point earned" % Finds.count(), "skill")
	Game.save()
func _give(a: String, F: Array) -> void:
	var g: String = F[5]; Sfx.play("ui_note"); Game.tell("%s  (%d of %d)" % [F[3], Finds.count(), Finds.D.size()], "note"); if g.begins_with("wear:"):
		var q := Finds.piece(g); Game.s.pieces.append({slot = q.slot, name = F[3], part = q.part, from = a}); Game.tell("Put away in your drawer at the booth", "note"); return
	match g:
		"coin": Game.give("coin", 4)
		"film": Game.give("film", 3)
		"watch":
			if Game.has("watch"): Game.give("mints", 2)
			else: Game.give("watch")
		"witnessless": if Game.s.witnesses.size(): Game.tell(Game.s.witnesses.pop_back().who + " has decided not to remember you", "witness")
	Book.learn(12)
# ---------------------------------------------------------------- being somewhere you were not asked
func _process(d: float) -> void:
	if town == null or A.is_empty() or p() == null or not is_instance_valid(p()) or get_tree().paused: return
	t -= d; if t > 0: return
	if cur != "" and Legend.on("trust", 70) and p().hp < p().max_hp: p().hp = minf(p().hp + .5, p().max_hp)
	t = .4; _near(); cur = at(p().global_position); if cur == "" or not town.roam() or town.st.talking or welcome(cur): warned = ""; again = 0; return
	again -= .4; var n := _watcher(); if n == null: return
	if warned != cur: warned = cur; wait = 9.0; n.say(WARN[absi(n.id.hash()) % 3], 3); Sfx.play("alert", n.global_position, -10); return
	wait -= .4; if wait <= 0 and again <= 0: _put_out(cur, n)
func _watcher() -> NPC:
	if not A.has(cur): return null
	for id: String in in_(cur): var n: Variant = town.crowd.R[id].n; if n and is_instance_valid(n) and (n._sight(p(), 7.5, 95) or n.global_position.distance_to(p().global_position) < 1.8 and not p().crouching): return n
	return null
func _heard(q: Vector3, r: float, _k: String, who_: Node) -> void:
	if who_ == null or who_ != p() or cur == "" or not town.roam() or welcome(cur) or town.st.talking: return
	for id: String in in_(cur, false):
		var R: Dictionary = town.crowd.R[id]; if not _zz(R) or absf(R.pos.y - q.y) > 2.0 or (R.pos as Vector3).distance_to(q) > r * .75: continue
		var up: bool = R.n and is_instance_valid(R.n)
		if warned != cur:
			warned = cur; wait = 9.0
			if up: R.n.say("Is somebody there? Don't answer that.", 3)
		elif wait < 6.0 and up and again <= 0: _put_out(cur, R.n)
		return
func _put_out(a: String, n: NPC) -> void:
	again = 30.0; warned = ""; var st := town.st; home(a).cross = today(); n.say(OUT[absi(n.id.hash()) % 3], 3); Game.witness(who(nid(n)), "standing in the house"); Game.rep("trust", -1); town.like(nid(n), -1)
	p().control = false; await get_tree().create_timer(1.4, false).timeout; await st.ui.fade_to(1.0, .35); if is_instance_valid(p()): p().place(A[a].out + Vector3.UP * .05, atan2(A[a].into.x - A[a].out.x, A[a].into.z - A[a].out.z)); A[a].door.target = 0.0; Sfx.play("door_close", A[a].out)
	await st.ui.fade_to(0.0, .5); if is_instance_valid(p()): p().control = true
