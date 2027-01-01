class_name Crowd
extends Node
## The rest of the town. Every resident is always somewhere, doing something, whether or not you are there to see it. Three ways of being:
## far off they are a dot moving along a line; within sight they are a body walking that line; close by they are a person with feet,
## doors, manners and a seat. They only ever change from one to another where you cannot see it happen.
const NEAR := 20.0; const SEE := 66.0; const HAZE := 48.0; const MOST := 28
const SMALL := [["Did you hear them at it last night?", "I heard the first half. Then it was quiet, which was worse."], ["Is it me or is it Tuesday again?", "It's you. It's also Tuesday."], ["They've put a new form out.", "Is it the same form?"], ["You coming to the hall tonight?", "If there's soup."], ["That house. Somebody's in it.", "Nobody's in it. That's the trouble with it."], ["Bus was early.", "Bus was yesterday's."], ["You look tired.", "I look rested. This is what rested looks like."], ["Your phone ring at all?", "Once. I let it."], ["I saw your brother.", "I haven't got a brother."], ["Good growing weather.", "For what, though."], ["Sav-Mor's out of candles.", "Then who's got them all?"], ["Lovely evening.", "It is. Look at it."], ["That new one from the Office.", "Shh. They're right there."], ["Lights went again at ours.", "They'll come back. They like to be asked."], ["How's the leg?", "Which one?"], ["Kids are out late.", "Whose kids?"]]
var town: Town; var st: Story; var level: Level; var p: Player; var W: Walks; var R := {}; var occ := {}; var t := 0.0; var day := -99; var ready_ := false; var ch_t := 5.0; var hi_t := 0.0; var last_h := -1.0
var log := {spawn_seen = 0, gone_seen = 0, stuck = 0, late = 0, arrive = 0, legs = 0, nopath = 0, hop = 0} # what the day-long test reads
static var job: Thread
static func sew_all() -> void: # called while the title is up; a couple of seconds of somebody else's processor
	if job == null: job = Thread.new(); job.start(_sewing)
static func _sewing() -> void:
	for id: String in Locals.all(): CharacterModel.keep(Locals.recipe(id))
	for id: String in Folk.all(): CharacterModel.keep(Cast.keyed(id))
func _exit_tree() -> void: clear()
func clear() -> void:
	for id: String in R: _fold(id)
	R = {}; occ = {}; ready_ = false; day = -99
func setup(tw: Town) -> void:
	clear(); town = tw; st = tw.st; level = tw.level; p = tw.p; sew_all(); W = null
	for id: String in Locals.all(): R[id] = {id = id, d = Locals.all()[id], plan = [], i = -1, k = 0, dw = 0.0, pos = Vector3.ZERO, leg = PackedVector3Array(), lk = 0, at = false, zone = "out", carry = "", gone = false, side = (absi(id.hash()) % 100) / 100.0 * .8 - .4, pace = 1.05 + (absi((id + "p").hash()) % 100) / 300.0 - (.25 if Locals.all()[id].age > 68 else 0.0), n = null, dog = null, stuck = 0.0, was = Vector3.INF, mark = ""}
func hour() -> float: var h := town.hour(); return h + 24.0 if h < 5.0 else h
func today() -> int: return int(Game.s.day) - (1 if town.hour() < 5.0 else 0)
# ---------------------------------------------------------------- the day
func _start() -> bool:
	if ready_: return true
	if NavigationServer3D.map_get_iteration_id(level.get_world_3d().navigation_map) == 0: return false
	W = Walks.open(level.get_world_3d()); ready_ = true; settle(); return true
func draw_up() -> void: # this morning, for everybody
	day = today(); recast(); for id: String in R: R[id].plan = Days.plan(id, day, level.marks, R[id].d)
	if town.roam() and town.happen: town.happen.bookings(day)
	for id: String in Game.s.town.get("absent", []): if R.has(id): detour(id, 0.0, 99.0, "orchard_w:away") # not in town, or not any more
func recast() -> void: if town.mem().get("frank_still", false): R.frank.d = R.frank.d.duplicate(); R.frank.d.job = "still" # he came back like that
## something has come up: between two hours these people are doing this instead
func detour(id: String, a: float, b: float, text: String) -> void:
	if not R.has(id): return
	var r: Dictionary = R[id]; var S: Array = Days.stops(r.d, [[a, text]], level.marks, Days.district(r.d), Days.rnd(id + "x%d" % int(a * 10), day)); var o := []; var after := {}
	for s: Dictionary in r.plan: if s.h < a: o.append(s)
	for s: Dictionary in r.plan: if s.h < b: after = s
	o += S; if after.size(): after = after.duplicate(true); after.h = b; o.append(after)
	for s: Dictionary in r.plan: if s.h > b: o.append(s)
	r.plan = o; if ready_ and day == today() and last_h >= 0: var i := _index(r, hour()); if i >= 0 and (i != r.i or (hour() >= a and hour() < b)): r.i = i; _begin(r)
func _index(r: Dictionary, h: float) -> int:
	var o := -1; for i in r.plan.size(): if r.plan[i].h <= h: o = i
	return o
## Put everybody where the hour says, as if they had been getting on with it: used on loading and when hours are skipped.
func settle() -> void:
	for id: String in R: _fold(id)
	occ = {}; last_h = -1.0; if day != today(): draw_up()
	var h := hour(); last_h = h
	for id: String in R:
		var r: Dictionary = R[id]; r.i = _index(r, h); r.gone = false; r.at = false; r.leg = PackedVector3Array(); r.lk = 0; r.stuck = 0.0
		if r.i < 0: r.pos = level.mark(_m(r.d.home + "_hall")); r.i = 0; r.k = 0; r.at = true; r.dw = 99.0; r.zone = level.zone_at(r.pos); r.i = -1; continue
		var S: Dictionary = r.plan[r.i]; var el: float = (h - S.h) / Town.RATE; var from: Vector3 = level.mark(r.plan[r.i - 1].sp[-1][0]) if r.i > 0 else level.mark(_m(r.d.home + "_hall")); var tour := 0.0; for q: Array in S.sp: tour += q[3] + (30.0 if S.once else 6.0)
		r.pos = from; r.k = 0; _go(r, from)
		var L := Walks.long(r.leg); if L < el * _pace(r) or L == INF:
			el -= 0.0 if L == INF else L / _pace(r); if S.once: r.k = mini(int(el / maxf(tour / S.sp.size(), 1.0)), S.sp.size() - 1)
			else: r.k = int(el / maxf(tour / S.sp.size(), 1.0)) % S.sp.size()
			_leave(r); var at := _place(r, S.sp[r.k]); r.pos = at; r.leg = PackedVector3Array(); r.at = true; r.dw = S.sp[r.k][3] * randf_range(.2, 1.0); r.gone = S.away
		else: _along(r, el * _pace(r))
		r.zone = level.zone_at(r.pos)
	_bodies(true)
## Five in the morning: a new day, and everybody goes on from wherever they are.
func _roll(h: float) -> void:
	last_h = -1.0; draw_up(); last_h = h; for id: String in R:
		var r: Dictionary = R[id]; r.i = _index(r, h); if r.i >= 0: _begin(r)
func _m(n: String) -> String: return n if level.marks.has(n) else n.get_slice("_", 0) + "_step"
func _pace(r: Dictionary) -> float: return 2.7 if r.i >= 0 and r.plan[r.i].run else r.pace
func stop_of(id: String) -> Dictionary: var r: Dictionary = R[id]; return r.plan[r.i] if r.i >= 0 and r.i < r.plan.size() else {}
func _begin(r: Dictionary) -> void: # the next thing they had in mind
	var was: Dictionary = r.plan[r.i - 1] if r.i > 0 else {}; if was.get("bag", false): r.carry = "w_sack" if absi((r.id as String).hash()) % 3 == 0 else "w_bag"
	elif r.at and (r.zone as String).begins_with(r.d.home): r.carry = ""
	r.k = 0; if r.gone: r.pos = level.mark(r.plan[r.i - 1].sp[0][0] if r.i > 0 else r.d.home + "_step"); r.gone = false; r.zone = "out"
	_go(r, _here(r))
func _here(r: Dictionary) -> Vector3:
	if r.n == null: return r.pos
	return (r.n as NPC).seat[-1] if (r.n as NPC).seat.size() else (r.n as NPC).global_position
func _go(r: Dictionary, from: Vector3) -> void:
	_leave(r); var q: Array = r.plan[r.i].sp[r.k]; var to := _place(r, q); r.at = false; r.stuck = 0.0; log.legs += 1; budget -= 1; r.lk = 0
	r.leg = W.route(from, to, r.side); if r.leg.size() < 2: log.nopath += 1; r.leg = PackedVector3Array([from, to])
	r.goal = to; if r.n: _tell(r)
func _tell(r: Dictionary) -> void: # hand the body its orders
	var n: NPC = r.n; var q: Array = r.plan[r.i].sp[r.k] if r.i >= 0 else [r.d.home + "_hall", "", "", 99.0]; n.stand(); n.leg = r.leg.duplicate(); n.lk = r.lk; n.pace = _pace(r); n.ri = 0; n.rt = 0
	n.routine = [{p = r.get("goal", r.pos), yaw = _yaw(r, q), clip = q[1], dur = 1e9, local = true}]; _hold(r, r.carry if not r.at else q[2])
func _hold(r: Dictionary, prop: String) -> void:
	var n: NPC = r.n; if n.get_meta("prop", "") == prop: return
	n.set_meta("prop", prop); n.model.set_held(prop); n.model.stop(); if prop in ["w_sack", "w_box"]: n.model.play("carry")
## A mark is a place, not a point. The first there has it; the rest stand round.
func _place(r: Dictionary, q: Array) -> Vector3:
	var m: String = q[0]; r.mark = m; var L: Array = occ.get_or_add(m, []); var i := 0; while i < L.size() and L[i] != "": i += 1
	if i < L.size(): L[i] = r.id
	else: L.append(r.id)
	var at := level.mark(m); at.y = at.y if at.y < .6 or level.marks[m][1] != "out" else floorf(at.y); if q[1] == "sit" and i < 2: return at + Vector3(.35 * i, 0, 0).rotated(Vector3.UP, level.yaw(m))
	var a0 := float(absi(m.hash()) % 628) / 100.0; if q[1] == "talk" and level.marks[m][1] == "out": at = _snap(at, at + Vector3(sin(a0 + i * 2.1), 0, cos(a0 + i * 2.1)) * .72); return at
	if i == 0 or q[1] == "bed": return at
	for k in 6: var b := at + Vector3(sin(a0 + (i + k) * 1.05), 0, cos(a0 + (i + k) * 1.05)) * (1.0 + .25 * (i / 5)); var c := _snap(at, b); if c != at: return c
	return at
func _snap(at: Vector3, b: Vector3) -> Vector3: var c := NavigationServer3D.map_get_closest_point(W.map, b); return Vector3(c.x, at.y, c.z) if Vector2(c.x - b.x, c.z - b.z).length() < .5 and absf(c.y - at.y) < .6 and level.zone_at(Vector3(c.x, at.y + .2, c.z)) == level.zone_at(at + Vector3.UP * .2) else at
func _leave(r: Dictionary) -> void:
	if r.mark != "" and occ.has(r.mark): var i: int = occ[r.mark].find(r.id); if i >= 0: occ[r.mark][i] = ""
	r.mark = ""
func _yaw(r: Dictionary, q: Array) -> float:
	var m: String = q[0]; var at: Vector3 = r.get("goal", level.mark(m)); if q[1] == "talk" and level.marks[m][1] == "out": var v := level.mark(m) - at; if v.length() > .2: return atan2(-v.x, -v.z)
	if level.aims.has(m): return level.aims[m] + level.yaw(m)
	var tail := m.substr(m.find("_") + 1); var lot := m.get_slice("_", 0)
	if Plan.LOTS.has(lot) and level.marks[m][1] == "out":
		var H := Plan.house(lot).basis; var f := H.z; match tail:
			"car": f = H.x
			"side": f = H.x
			"step": f = -H.z if q[1] in ["sweep", "wash", "hammer"] else H.z
			"yard", "yard2": f = -H.z.rotated(Vector3.UP, (absi((m + r.id).hash()) % 30) / 10.0 - 1.5)
			"lawn": f = H.z.rotated(Vector3.UP, (absi((m + r.id).hash()) % 30) / 10.0 - 1.5) if q[1] != "wash" else -H.z
		return atan2(-f.x, -f.z)
	return town._face(m, r.id)
func _process(d: float) -> void:
	if town == null or p == null or not is_instance_valid(p) or get_tree().paused: return
	t -= d; if t > 0: return
	var dt := .25 - t; t = .25; if not _start(): return
	var h := hour(); if absf(h - last_h) > .4 and not (last_h > 28.5 and h < 5.5): settle(); return
	if today() != day: _roll(h)
	last_h = h; budget = 3; var u := Time.get_ticks_usec(); for id: String in R: _live(R[id], dt, h)
	if Clockwork.on: Clockwork.add("crowd_live", u); u = Time.get_ticks_usec()
	_bodies(false); if Clockwork.on: Clockwork.add("crowd_bodies", u); u = Time.get_ticks_usec()
	_chatter(dt); if Clockwork.on: Clockwork.add("crowd_chatter", u)
func _live(r: Dictionary, dt: float, h: float) -> void:
	if r.n and (not is_instance_valid(r.n) or r.n.dead): r.n = null
	var n: NPC = r.n; if n and (n.scripted or n.frozen or n.mind != "routine"): return
	if budget <= 0: pass # a whole street does not step off the kerb in the same instant
	elif r.i + 1 < r.plan.size() and h >= r.plan[r.i + 1].h:
		if not r.at and r.i >= 0: log.late += 1
		r.i += 1; _begin(r); return
	if r.i < 0 or r.gone: return
	var S: Dictionary = r.plan[r.i]; var q: Array = S.sp[r.k]
	if n:
		r.pos = n.global_position; r.lk = n.lk; r.zone = level.zone_at(n.global_position)
		if not r.at:
			if n.leg.is_empty() and Vector2(r.goal.x - r.pos.x, r.goal.z - r.pos.z).length() < .5 or n.seat.size(): _arrive(r, q)
			else: _unstick(r, dt)
	elif not r.at:
		if _along(r, _pace(r) * dt): _arrive(r, q)
	if not r.at: return
	r.dw -= dt; if S.away: if n == null or _unseen(r.pos): r.gone = true; _fold(r.id)
	if r.gone or r.dw > 0 or S.sp.size() < 2 or S.away: return
	if S.once and r.k == S.sp.size() - 1: return
	if budget <= 0: return
	r.k = (r.k + 1) % S.sp.size(); _go(r, _here(r))
func _arrive(r: Dictionary, q: Array) -> void:
	r.at = true; r.dw = q[3]; r.leg = PackedVector3Array(); log.arrive += 1; r.zone = level.zone_at(r.pos)
	if r.n: _hold(r, q[2]) if q[2] != "" or r.carry == "" or r.zone.begins_with(r.d.home) else null
## moves the dot. True when it gets there.
func _along(r: Dictionary, s: float) -> bool:
	while s > 0 and r.lk < r.leg.size():
		var v: Vector3 = r.leg[r.lk] - r.pos; var L := v.length(); if L <= s: r.pos = r.leg[r.lk]; r.lk += 1; s -= L
		else: r.pos += v / L * s; s = 0
	r.zone = level.zone_at(r.pos + Vector3.UP * .2) if randf() < .3 else r.zone; return r.lk >= r.leg.size()
func _unstick(r: Dictionary, dt: float) -> void:
	var n: NPC = r.n; if r.was.distance_to(n.global_position) > .5: r.was = n.global_position; r.stuck = 0.0; return
	r.stuck += dt; if r.stuck < 3.0: return
	if Clockwork.on: print("STUCK %s at %s leg %d/%d next %s goal %s mark %s lite %s hits %s" % [r.id, n.global_position.snappedf(.1), n.lk, n.leg.size(), n.leg[n.lk].snappedf(.1) if n.lk < n.leg.size() else "-", r.goal.snappedf(.1), r.mark, n.lite, range(n.get_slide_collision_count()).map(func(i: int) -> String: var o: Object = n.get_slide_collision(i).get_collider(); return str(o.title) if o is NPC else o.get_class() if o else "?")])
	r.stuck = 0.0; log.stuck += 1; n.repath = 0; r.tries = int(r.get("tries", 0)) + 1
	r.float = Time.get_ticks_msec() + 3500 # a tight step or a gatepost: for a few seconds they follow the line of the path and nothing else
	if r.tries % 3 == 1: n.lite = true; return
	if n.lk < n.leg.size() - 1: n.lk += 1
	if r.tries % 3 == 0 and _unseen(n.global_position): log.hop += 1; var c := NavigationServer3D.map_get_closest_point(W.map, r.goal if n.lk >= n.leg.size() - 1 else n.leg[n.lk]); n.global_position = c + Vector3.UP * .05 # nobody saw
	elif r.tries % 3 == 2: r.leg = W.route(n.global_position, r.goal, 0.0); if r.leg.size() > 1: n.leg = r.leg.duplicate(); n.lk = 0
# ---------------------------------------------------------------- bodies
func _unseen(at: Vector3) -> bool:
	if not is_instance_valid(p) or p.cam == null or not p.cam.is_inside_tree(): return true
	var c := p.cam.global_position; if c.distance_to(at) > 64: return true
	if not p.cam.is_position_in_frustum(at + Vector3.UP * .9) and not p.cam.is_position_in_frustum(at + Vector3.UP * 1.7) and not p.cam.is_position_in_frustum(at) and c.distance_to(at) > 3: return true
	var sp := p.get_world_3d().direct_space_state; for y: float in [.3, 1.0, 1.6]: if sp.intersect_ray(PhysicsRayQueryParameters3D.create(c, at + Vector3.UP * y, 1)).is_empty(): return false
	return true
func _reach(r: Dictionary) -> float: # how close you must be for them to be worth a body
	if r.zone == "out": return SEE
	var hm := level.home_at(r.pos); if level.indoors.has(r.zone): return 16.0 if level.home_at(p.global_position) == hm else 3.0
	return minf(float(level.homes[hm].get("far", 20.0)) if level.homes.has(hm) else 24.0, 34.0)
func _bodies(now: bool) -> void:
	var c := p.global_position; var L := []; var have := 0
	for id: String in R:
		var r: Dictionary = R[id]; var q := c.distance_to(r.pos); var far := _reach(r)
		if r.n:
			have += 1; var n: NPC = r.n; if n.scripted or n.frozen: continue
			if q > far + 12.0 and _unseen(r.pos) or q > far + 30.0: _fold(id); have -= 1; continue
			n.lite = q > (NEAR + 3.0 if n.lite else NEAR + 6.0) or Time.get_ticks_msec() < int(r.get("float", 0)); n.model.step_rate = 15 if q < 16 else 10 if q < 34 else 7; n.model.visible = level.shown(n.global_position + Vector3.UP * .1)
		elif not r.gone and q < far and CharacterModel.have(id).size() > 0: L.append([q if r.zone == "out" else q * 1.8 + 6.0, id])
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var made := 0
	for q: Array in L:
		if have >= MOST or made >= (99 if now else 2): break
		var r: Dictionary = R[q[1]]; var far_ := c.distance_to(r.pos) > HAZE; if not now and not far_ and not _unseen(r.pos): continue # they will come round a corner like anybody else
		var u := Time.get_ticks_usec(); _embody(r); if Clockwork.on: Clockwork.add("embody", u)
		if far_ and not now: _fade(r.n)
		have += 1; made += 1
func _embody(r: Dictionary) -> void:
	var n := NPC.new(); var id: String = r.id; var y := 0.0; n.make("res", "l_" + id, CharacterModel.have(id).bb.r, r.pos + Vector3.UP * .05, y, level); r.n = n; n.title = r.d.n; n.set_meta("local", id); if r.d.has("kid"): n.set_meta("kid", true)
	n.talk_label = r.d.n if Game.flag("met_l_" + id) else ("a child" if r.d.has("kid") and r.d.age < 13 else "a neighbour"); n.on_talk = func(x: NPC) -> void: chat(x, id)
	level.add_child(n); n.lite = p.global_position.distance_to(r.pos) > NEAR; if ready_ and last_h >= 0 and p.global_position.distance_to(r.pos) <= HAZE and not _unseen(r.pos): log.spawn_seen += 1
	_tell(r); if not r.at and r.lk < r.leg.size(): var v: Vector3 = r.leg[r.lk] - r.pos; n.facing = atan2(-v.x, -v.z)
	elif r.at: n.facing = n.routine[0].yaw; n.leg.clear()
	n.model.rotation.y = n.facing; if r.d.has("dog") and r.i >= 0 and r.plan[r.i].dog: r.dog = Dog.new().setup(n, r.d.dog); level.add_child(r.dog)
func _fade(n: NPC) -> void: n.model.set_fade(1.0); var tw := n.create_tween(); tw.tween_method(func(v: float) -> void: n.model.set_fade(v), 1.0, 0.0, 1.6) # out of the haze at the end of the street
func _fold(id: String) -> void:
	var r: Dictionary = R[id]; if r.n and is_instance_valid(r.n): log.gone_seen += 1 if ready_ and r.n.model.visible and not _unseen(r.n.global_position) else 0; r.pos = _here(r); r.lk = r.n.lk; r.n.queue_free()
	r.n = null; if r.dog and is_instance_valid(r.dog): r.dog.queue_free()
	r.dog = null
var _lit := {}; var _lit_at := -9999
func awake(lot: String) -> bool: # is anybody up in there, living or working; one count for the whole town, good for half a second
	if Time.get_ticks_msec() - _lit_at > 500:
		_lit = {}; _lit_at = Time.get_ticks_msec(); for id: String in R: var r: Dictionary = R[id]; if r.at and r.i >= 0 and r.zone != "out" and not r.plan[r.i].zz: _lit[(r.zone as String).get_slice("_", 0)] = true
	return _lit.has(lot)
# ---------------------------------------------------------------- manners
func _chatter(dt: float) -> void:
	ch_t -= dt; hi_t -= dt; act_t -= dt; if act_t <= 0: _work_noise()
	if st.talking or not p.control: return
	var N := []; for id: String in R: if R[id].n and R[id].n.global_position.distance_to(p.global_position) < 13 and R[id].n.mind == "routine": N.append(R[id])
	if ch_t <= 0:
		ch_t = randf_range(5.5, 10.0); for r: Dictionary in N:
			if not r.at or r.i < 0 or r.plan[r.i].sp[r.k][1] != "talk": continue
			var M := N.filter(func(o: Dictionary) -> bool: return o != r and o.at and o.mark == r.mark); if M.is_empty(): continue
			var q: Array = gossip(r.id, M[0].id); (r.n as NPC).say(q[0], 2.8); var o: String = M[0].id; get_tree().create_timer(3.1).timeout.connect(func() -> void: if R.has(o) and R[o].n and is_instance_valid(R[o].n) and not st.talking: R[o].n.bark_cd = 0; R[o].n.say(q[1], 2.8)); ch_t += 4; break
	if hi_t <= 0:
		for r: Dictionary in N:
			var n: NPC = r.n; if n.seat.size() or r.d.job == "still": continue
			if n.lite or not n._sight(p, 4.5, 60) or town.hour() < 6 or r.get("hi", -9.0) > hour() - 1.0: continue
			r.hi = hour(); hi_t = 9.0; if n.model.clip == "": n.model.play("wave")
			n.say(_hello(r), 2.4); break
const NOISE := {hammer = ["act_hammer", -9, .7], sweep = ["act_sweep", -11, .9], water = ["act_water", -13, 1.4], hoop = ["act_ball", -8, 1.0], strum = ["act_strum", -7, 1.8]}; var act_t := 1.0; var budget := 3; var act_i := 0
func _work_noise() -> void: # you hear what people are doing before you see it
	act_t = .45; for id: String in R:
		var r: Dictionary = R[id]; if r.n == null or not r.at or r.i < 0 or r.pos.distance_to(p.global_position) > 26: continue
		var q: Array = NOISE.get(r.plan[r.i].sp[r.k][1], []); if q.size() and Time.get_ticks_msec() > int(r.get("noise", 0)): r.noise = Time.get_ticks_msec() + int(q[2] * 1000.0 * randf_range(.85, 1.2)); Sfx.play(q[0], r.pos + Vector3.UP, q[1])
		if r.dog and is_instance_valid(r.dog) and randf() < .012: Sfx.play("act_bark", r.dog.global_position, -8)
func _hello(r: Dictionary) -> String:
	if Game.flag("met_l_" + r.id): return ["You again. Good.", "Still here, then.", "Mind how you go."][randi() % 3]
	return {dawn = ["Morning.", "Early for you people."], day = ["Afternoon.", "Hot enough?", "You're from the Office."], dusk = ["Evening.", "Getting dark earlier. Earlier than it should."], night = ["Go home, love.", "Who's that?"]}[level.time][randi() % 2]
func gossip(a: String, b: String) -> Array: return SMALL[absi((a + b + str(int(hour()))).hash()) % SMALL.size()]
const DOING := {mart = "the Sav-Mor", diner = "the diner", suds = "the Suds", pizza = "Stan's", arcade = "the arcade", hall = "the Union Hall", video = "the video shop", flats = "Lou's", auto = "the garage", bank = "the bank", press = "the Courier", tv = "Channel Nine", wire = "Cable and Wire", mill = "the mill", depot = "the depot", scrap = "the scrapyard", sub = "the substation", seat = "sit down for a minute", com = "the Commons", jub = "Jubilee", pin = "Pin Street", chan = "Channel Row", j = "the lanes", dawn = "the bus"}
func plans(r: Dictionary) -> String: # honest: it is what they will actually do next
	var nx: Dictionary = {}; for i in range(r.i + 1, r.plan.size()): nx = r.plan[i]; break
	if nx.is_empty(): return "Bed, eventually."
	var m: String = nx.sp[0][0]; var k := m.get_slice("_", 0); var at := Town.clock(nx.h); if nx.zz: return "Bed. %s, if they'll let me." % at
	if k == r.d.home: return "Home by %s. I've things to see to." % at
	if k == r.d.friend: for o: String in R: if R[o].d.home == k: return "Going over to see %s about %s." % [(R[o].d.n as String).get_slice(" ", 0) if not (R[o].d.n as String).begins_with("Dr") else R[o].d.n, at]
	return "I'm for %s at %s." % [DOING.get(k, (Plan.street(level.mark(m)))), at]
func chat(n: NPC, id: String) -> void:
	if st.talking: return
	var r: Dictionary = R[id]; if id == "frank" and town.happen.on("lost"): await town.happen.frank(n); return
	st._hold(n); var T: Array = r.d.talk; var k := int(town.mem().get("l_" + id, 0)); town.mem()["l_" + id] = k + 1; Game.setf("met_l_" + id); var seen_ := Legend.greet(id); await st.ui.say(r.d.n, T[k % T.size()] if seen_ == "" else seen_, n)
	var rc = town.quiet.recall(id); if rc != "": await st.ui.say(r.d.n, rc, n)
	while is_instance_valid(n):
		var X := town.jobs.asks(id); var c: int = await st.ask(n, r.d.n, "", X.map(func(q: Array) -> String: return q[0]) + ["Where are you off to?", "Heard anything?", "What do they say about me?", "I'll let you get on."]); 
		if c < X.size():
			await (X[c][1] as Callable).call(); if st.talking and is_instance_valid(n): continue
			return
		c -= X.size(); if c in [0, 1, 2]: town.quiet.note(id, ["plans", "tale", "me"][c])
		if c == 0: await st.ui.say(r.d.n, plans(r), n)
		elif c == 1: await st.ui.say(r.d.n, tale(r), n)
		elif c == 2: await Legend.ask(st, n, id)
		else: break
	st._free(n); if is_instance_valid(n): n.talk_label = r.d.n; _tell(r); if not r.at: r.leg = W.route(n.global_position, r.goal, r.side); n.leg = r.leg.duplicate(); n.lk = 0
func tale(r: Dictionary) -> String:
	var A := []; var e: String = town._next_event(); if e != "": A.append(Town.EV[e].tip)
	var hp: String = town.happen.tip(); if hp != "": A.append(hp); A.append(hp)
	if int(town.mem().get("slept", -9)) == today() - 1: A.append("Didn't sleep. Nobody slept. I heard my name said, about one, and I thought, well, that's me done then.")
	var N: Array = Game.s.news; if N.size(): A.append("It was in the Courier. \"%s.\" I knew somebody'd write it down." % N[-1].head)
	if Game.s.witnesses.size(): var w: Dictionary = Game.s.witnesses[-1]; A.append("%s saw somebody with %s, %s. I said, that's nobody from here." % [w.who, w.look, w.act])
	var o: Dictionary = R[R.keys()[absi((r.id + str(int(hour() * 2))).hash()) % R.size()]]; if o != r and o.i >= 0 and not o.plan[o.i].zz: var k: String = (o.plan[o.i].sp[0][0] as String).get_slice("_", 0); A.append("%s? %s, this time of day. You could set a watch." % [o.d.n, "Gone off somewhere on the bus" if o.gone else "Home" if k == o.d.home else "Down at " + DOING[k] if DOING.has(k) and k != "seat" else "Out and about"])
	var g := Legend.top(); if g.get("told", 0.0) >= 1.0: A.append(Legend.telling(g, r.id)); A.append(Legend.telling(g, r.id) + " " + Legend.theory(g, r.id))
	return A[randi() % A.size()] if A.size() else "Nothing. That's what I heard. Nothing, all night."
## A dog, on a lead, attached to somebody
class Dog extends Node3D:
	var who: NPC; var legs: Array = []; var ph := 0.0; var lead := MeshInstance3D.new(); var body: Dyn; var t := 0.0; var gy := 0.0
	func setup(n: NPC, k: String) -> Dog:
		who = n; body = Dyn.new(k + "_body"); add_child(body); body.rotation.y = 0; for q: Array in [[-.08, -.24], [.08, -.24], [-.08, .24], [.08, .24]]: var m := Dyn.new(k + "_leg"); m.position = Vector3(q[0], .38, q[1]); body.add_child(m); legs.append(m)
		var im := BoxMesh.new(); im.size = Vector3(.012, .012, 1); var sm := StandardMaterial3D.new(); sm.albedo_color = Color("#5a1a18"); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lead.mesh = im; lead.material_override = sm; add_child(lead); lead.top_level = true; return self
	func _ready() -> void: global_position = who.global_position + Vector3(.6, 0, -.5); gy = who.global_position.y
	func _process(d: float) -> void:
		if not is_instance_valid(who): queue_free(); return
		visible = who.model.visible; var f := who.fwd(); var want := who.global_position + f.rotated(Vector3.UP, -1.0) * .95; if who.model.speed < .1: want = who.global_position + f.rotated(Vector3.UP, -.8 + sin(t * .3) * .5) * 1.0
		t += d; var v := want - global_position; v.y = 0; var s := minf(v.length() * 2.5, 3.4); if s > .12: global_position += v.normalized() * s * d; rotation.y = lerp_angle(rotation.y, atan2(-v.x, -v.z) if v.length() > .25 else who.facing, minf(1, d * 6))
		gy = move_toward(gy, who.global_position.y, d * 1.5); global_position.y = gy; ph += d * s * 7; for i in 4: (legs[i] as Node3D).rotation.x = sin(ph + (0.0 if i in [0, 3] else PI)) * minf(s, 1.0) * .55
		body.rotation.z = sin(t * 9) * .02; var a := who.model.hand_pos(); var b := global_position + Vector3(0, .5, -.3).rotated(Vector3.UP, rotation.y); var L := a.distance_to(b); if L > .05 and L < 4: lead.global_transform = Transform3D(Basis.looking_at(b - a, Vector3.UP) * Basis.from_scale(Vector3(1, 1, L)), (a + b) / 2)
