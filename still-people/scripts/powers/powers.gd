class_name Powers
extends Node
## Runs abilities. The numbers live in data/abilities; every `_op_` below is one thing an ability can do to somebody, to a place, or to you.
const ACTS := ["pow1", "pow2", "pow3", "pow4", "pow_move", "pow_guard", "pow_ult"]
const NEEDS := {floor = "You need to be standing on something", outdoors = "Outdoors only", indoors = "Indoors only", unnoticed = "They have already seen you"}
const MISS := {foe = "Nobody there", any = "Nobody there", front = "Nobody close enough", around = "Nobody close enough", dead = "Nobody here to ask", set = "Nothing near is plugged in", pal = "You have nobody to send"}
var p: Player; var L: Laws; var W: Kinds
var on := {}            # what is on you: id -> {t, a, k, tick}
var cd := {}            # ability -> seconds left
var gauge := 0.0
var aff: Array = []     # what is on other people: {f, k, t, ...}
var zones: Array = []; var pals: Array = []; var walls: Array = []
var hold := {}          # the button being held: {i, a, t}
var card := {}          # the turned card
var hist: Array = []; var _ht := 0.0
var shut := 0.0         # overheated: nothing works
var still := 0.0; var trail: Array = []; var _tt := 0.0; var worn := {}; var steer: NPC; var rode := {}; var haunt := {}; var link := {}; var chant := {}; var _cls := ""
func _init(pl: Player, l: Laws) -> void: p = pl; L = l; W = l.own; name = "Powers"
func world() -> Node: return p.get_parent()
# ---- the gauge
func G() -> Dictionary: return Book.cls(Kinds.id()).gauge
func top() -> float: return float(G().max) * (1.5 if Kinds.has("heirloom") or Kinds.has("overstuffed") else 1.0)
func kept() -> float:
	var x := 0.0; for q: Pal in pals: x += q.keep
	return x * (.5 if Kinds.has("chair") else 1.0)
func room_left() -> float: return top() - kept()
func gain(x: float) -> void:
	x *= Attire.mod("gauge") * (1.1 if Legend.on("strange", 35) else 1.0) if x > 0 else 1.0
	gauge = clampf(gauge + (-x if G().get("fill", false) else x), 0, room_left())
func afford(x: float) -> bool: return x <= 0 or G().get("fill", false) or flag("cool") or gauge >= x - .001
func pay(x: float) -> void:
	if x <= 0 or flag("cool"): return
	if G().get("fill", false): gauge = minf(gauge + x, top())
	else: gauge = maxf(gauge - x, 0)
# ---- questions other systems ask
func mod(k: String) -> float:
	var x := 1.0; for q: Dictionary in on.values(): x *= float(q.a.get("mods", {}).get(k, 1.0))
	if worn.has(k): x *= float(worn[k])
	return x
func flag(k: String) -> bool:
	for q: Dictionary in on.values(): if k in q.a.get("flags", []): return true
	return false
func unseen() -> bool:
	if flag("unseen") or rode.size(): return true
	if on.has("toy") and on.toy.a.get("still", false) and still > .4: return true
	for z: Dictionary in zones: if z.has("mine") and "unseen" in z.mine.get("flags", []) and _in(z, p.global_position): return true
	return false
## how close they have to be before you are a person rather than a thing on the floor
func looks_like() -> float: return 2.0 if on.has("toy") else (.0 if on.has("pose") else (4.0 if Kinds.id() == "doll" and p.crouching and still > 1.2 else 99.0))
func noflinch() -> bool:
	if flag("noflinch"): return true
	for z: Dictionary in zones: if z.has("mine") and "noflinch" in z.mine.get("flags", []) and _in(z, p.global_position): return true
	return false
func ready_in(k: String) -> float: var a := Book.raw(k); return 0.0 if a == null else (L.ready_in(a.law) if a.law != "" else float(cd.get(k, 0.0)))
func share(k: String) -> float: # 0 just used, 1 ready
	var a := Book.ab(k); return 1.0 if a == null or a.wait <= 0 else clampf(1.0 - ready_in(k) / maxf(a.wait * Kinds.m("law_wait"), .1), 0, 1)
func slot(i: int) -> String: return Book.slots()[i]
# ---- buttons
func drive(_d: float) -> void:
	for i in 7:
		if p.pressed(ACTS[i]): press(i)
		elif p.released(ACTS[i]) and hold.get("i", -1) == i: let_go()
func press(i: int) -> bool: return use(slot(i), i)
func use(k: String, i := -1) -> bool:
	if k == "" or not hold.is_empty() or rode.size() and k != "coat": return _no("")
	var a := Book.ab(k); if a == null: return _no("")
	if a.law != "": return L.cast(a.law) if not flag("nohit") else _no("Not like this")
	if k == "coat" and rode.size(): _step_out(); return true
	if on.has(_mark(a)) and a.mode in ["toggle", "form"]: end(_mark(a)); return true
	if k == "headturn" and _pal("head"): _pal("head").leave(); return true
	if k == "cards" and card.size(): return _go_card(a)
	if k == "climb" and p.climb.up: p.climb.let_go(); return true
	var no := blocked(a); if no != "": return _no(no)
	if a.mode == "charged":
		hold = {i = i, a = a, t = 0.0}; if a.clip != "": p.model.play("charge" if a.aim == "front" else a.clip)
	elif a.mode == "sustained":
		if not fire(a, 1.0, false): return false
		hold = {i = i, a = a, t = 0.0}
	else: return fire(a, 1.0)
	return true
func let_go() -> void:
	if hold.is_empty(): return
	var h := hold; hold = {}; var a: Ability = h.a
	if a.mode == "charged":
		p.model.stop(); if a.id == "talk" and h.t < a.time * .95: _no("You stopped halfway through"); return
		fire(a, clampf(h.t / maxf(a.time, .01), 0, 1))
	else: _end_hold(a)
func _end_hold(a: Ability) -> void: end(_mark(a)); chant = {}; cd[a.id] = a.wait * Kinds.m("law_wait"); p.model.stop()
func drop() -> void: # knocked out of it
	if hold.is_empty() or (chant.size() and chant.get("firm", false)): return
	var a: Ability = hold.a; hold = {}; if a.mode == "sustained": _end_hold(a)
	else: p.model.stop()
func _no(t: String) -> bool:
	Sfx.play("empty"); if t != "": Game.tell(t, "warn")
	return false
func _mark(a: Ability) -> String:
	for e: Effect in a.effects: if e.op == "self": return e.args.id
	return a.id
func blocked(a: Ability) -> String:
	if a.mode == "passive": return "Works by itself while you carry it"
	if shut > 0: return "Overheated: %d seconds" % ceili(shut)
	if ready_in(a.id) > 0: return "%s: %d more seconds" % [a.title, ceili(ready_in(a.id))]
	if not afford(a.cost): return "Not enough %s: needs %d" % [str(G().n).to_lower(), int(a.cost)]
	if p.stam < a.breath: return "Out of breath"
	if p.state in ["dead", "stagger", "limp", "mantle"]: return "Not just now"
	if "floor" in a.needs and not p.is_on_floor(): return NEEDS.floor
	if "outdoors" in a.needs and p.zone != "out": return NEEDS.outdoors
	if "indoors" in a.needs and p.zone == "out": return NEEDS.indoors
	return ""
# ---- doing it
func fire(a: Ability, k: float, wait := true) -> bool:
	var c := aim(a); c.k = k; if c.has("no"): return _no(c.no)
	for e: Effect in a.effects: if e.op in ["raise", "trade", "order", "thread", "glass", "parts", "eat", "bribe", "grapple", "blink", "brawl", "rewind", "climb", "ride", "anchor"]: # these can fail, and failing costs nothing
		var no: String = call("_can_" + e.op, e.args, c); if no != "": return _no(no)
	pay(a.cost); if a.breath > 0: p.spend(a.breath)
	if wait and a.mode != "sustained": cd[a.id] = a.wait * Kinds.m("law_wait") * (.0 if a.id == "probe" and Kinds.has("survey") else 1.0)
	if a.clip != "": p.model.play(a.clip); if a.clip in ["throw", "heavy", "pin_jab", "shoot", "bell_toll"] and p.state == "move": p.set_state("throw")
	if a.sound != "": Sfx.play(a.sound, p.chest())
	c.sum = 0; for e: Effect in a.effects: run(e.op, e.args, c)
	Game.s.town["ab_" + a.id] = int(Game.s.town.get("ab_" + a.id, 0)) + 1; _taught(a, c); if a.seen != "": _watched(a)
	Game.changed.emit(); return true
## using something teaches it, a few times a day
func _taught(a: Ability, c: Dictionary) -> void:
	if not (Kinds.id() in a.classes): return
	var D: Dictionary = Kinds.kin().get("today", {}); if int(D.get("day", -1)) != int(Game.s.day): D = {day = int(Game.s.day)}
	var n := int(D.get(a.id, 0)); D[a.id] = n + 1; Kinds.kin().today = D; if n < 8: Book.learn(3 if c.foes.size() else 1)
## residents who can see you remember what it looked like
func _watched(a: Ability) -> void:
	for n: NPC in get_tree().get_nodes_in_group("res"):
		if n.dead or n.lite or n.scripted or n.title == "" or n.global_position.distance_to(p.global_position) > 13.0 or n.witness_cd > 0 or not n._sight(p, 13.0, 75): continue
		n.witness_cd = 20.0; Game.witness(n.title, a.seen); n.last_seen = p.global_position; if n.mind == "routine" and not n.has_meta("kid"): n.set_mind("look")
func aim(a: Ability) -> Dictionary:
	var c := {ab = a, foes = [], at = p.global_position, one = null}
	match a.aim:
		"foe", "any":
			var A := _ahead(a.reach, a.arc, a.aim == "any"); if p.lock is NPC and p.lock.global_position.distance_to(p.global_position) < a.reach and p.clear_to(p.lock.chest()): A = [p.lock]
			if A.is_empty(): c.no = MISS[a.aim]; return c
			c.one = A[0]; c.foes = [A[0]]; c.at = A[0].global_position
			if "unnoticed" in a.needs and (c.one.sees or c.one.mind == "chase"): c.no = NEEDS.unnoticed
		"front":
			for f: NPC in L.foes(a.reach + .4): var v := f.global_position - p.global_position; v.y = 0; if absf(f.global_position.y - p.global_position.y) < 1.8 and (v.length() < .7 or rad_to_deg(_look().angle_to(v)) < a.arc) and p.clear_to(f.chest()): c.foes.append(f)
			c.foes.sort_custom(func(x: NPC, y: NPC) -> bool: return x.global_position.distance_to(p.global_position) < y.global_position.distance_to(p.global_position))
			if c.foes.is_empty() and a.id in ["hug", "probe"]: c.no = MISS.front
			elif a.id in ["hug", "probe"]: c.foes = [c.foes[0]]
			if p.state == "move" and not p.climb.up: p.facing = p.yaw; p.model.rotation.y = p.yaw
		"around": c.foes = L.foes(a.reach)
		"point": c.at = W._aimed(a.reach)
		"dead":
			c.dead = bodies(a.reach); if c.dead.is_empty(): c.no = MISS.dead
		"set":
			var q := _plug(a.reach); if q == Vector3.INF: c.no = MISS.set
			else: c.at = q
		"pal": var A := _ahead(a.reach, 16.0); c.one = A[0] if A.size() else null; c.foes = [A[0]] if A.size() else []; c.at = W._aimed(a.reach)
	return c
func _look() -> Vector3: return Vector3(-sin(p.yaw), 0, -cos(p.yaw))
func _ahead(r: float, deg: float, people := false) -> Array:
	var cam := p.cam.global_position; var z := -p.cam.global_basis.z; var A: Array = L.foes(r); if people: A += get_tree().get_nodes_in_group("res").filter(func(n: NPC) -> bool: return not n.dead and not n.has_meta("kid") and n.global_position.distance_to(p.global_position) < r)
	A = A.filter(func(f: NPC) -> bool: return rad_to_deg(z.angle_to(f.chest() - cam)) < deg and p.clear_to(f.chest())); A.sort_custom(func(x: NPC, y: NPC) -> bool: return z.angle_to(x.chest() - cam) < z.angle_to(y.chest() - cam)); return A
## people who have been put down, nearest first
func bodies(r: float) -> Array:
	var A := []; for n: Node in p.level.get_children(): if n is NPC and n.dead and not n.has_meta("spent") and n.visible and n.global_position.distance_to(p.global_position) < r: A.append(n)
	A.sort_custom(func(x: NPC, y: NPC) -> bool: return x.global_position.distance_to(p.global_position) < y.global_position.distance_to(p.global_position)); return A
## the nearest thing with a flex on it
func _plug(r: float) -> Vector3:
	var best := r; var at := Vector3.INF
	for q: Array in p.level.sets: var x := (q[0] as Vector3).distance_to(p.global_position); if x < best + .6 and p.level.zone_at(p.global_position) == q[1]: best = x; at = q[0]
	for l: LightField.L in LightField.in_zone(p.zone): if l.on: var x := Vector2(l.pos.x - p.global_position.x, l.pos.z - p.global_position.z).length(); if x < best: best = x; at = l.pos
	return at
func stiff(f: NPC) -> bool: return f.kind == "alma"
func N(a: Dictionary, k: String, def: Variant, c: Dictionary) -> Variant:
	var x: Variant = a.get(k, def); return lerpf(x[0], x[1], c.get("k", 1.0)) if x is Array and x.size() == 2 and not x[0] is String and not x[0] is Dictionary else x
func run(op: String, a: Dictionary, c: Dictionary) -> void: call("_op_" + op, a, c)
func many(fx: Array, c: Dictionary) -> void: for e: Dictionary in fx: run(e.op, e, c)
func on_them(fx: Array, foes: Array, at := Vector3.INF) -> void: many(fx, {foes = foes, at = at if at != Vector3.INF else p.global_position, one = foes[0] if foes.size() else null, k = 1.0, sum = 0})
func near(pos: Vector3, r: float) -> Array: return get_tree().get_nodes_in_group("foe").filter(func(f: NPC) -> bool: return not f.dead and Vector2(f.global_position.x - pos.x, f.global_position.z - pos.z).length() < r and absf(f.global_position.y - pos.y) < 2.6)
func afflict(f: NPC, k: String, t: float, x := {}) -> Dictionary:
	for q: Dictionary in aff: if q.f == f and q.k == k: q.merge(x, true); q.t = maxf(q.t, t); return q
	var q := {f = f, k = k, t = t}; q.merge(x, true); aff.append(q); return q
func suffers(f: Object, k: String) -> Dictionary:
	for q: Dictionary in aff: if q.f == f and q.k == k: return q
	return {}
func _stand(f: NPC, t: float, clip := "") -> void:
	if stiff(f): return
	f.held_t = t; f.set_state("held"); f.blocking = false; if clip != "": f.model.play(clip)
	else: f.model.stop()
# ---- what can be done to people
func _op_hold(a: Dictionary, c: Dictionary) -> void:
	for f: NPC in c.foes:
		if stiff(f) or f.dead: continue
		var t: float = N(a, "t", 1.0, c); if f.state == "held" and f.held_t - f.st > t: continue
		c.stay = [t, a.get("clip", "")]; if f.state != "held" or a.get("clip", "") != "": _stand(f, t, a.get("clip", ""))
		else: f.held_t = f.st + t
		if on.has("show") and Kinds.has("headliner"): gain(.6)
func _op_hurt(a: Dictionary, c: Dictionary) -> void:
	for f: NPC in c.foes:
		if f.dead or not f.hostile: continue
		var x: float = N(a, "dmg", 0, c) * _mult(f, a); var y: float = N(a, "post", 0, c) * Kinds.m("post"); var was := f.hp; if f == p: continue
		if x <= 0: f.posture_hit(y, false); continue
		var fl := f.state; f.receive({dmg = x, post = y, from = p, kind = "power", sfx = "hit"}); if a.get("quiet", false) and f.state == "hit": f.set_state(fl); f.model.stop()
		if a.has("drink"): p.hp = minf(p.hp + (was - f.hp) * float(a.drink), p.max_hp)
		if c.has("stay") and not f.dead and f.state != "held": _stand(f, c.stay[0], c.stay[1]) # the blow that comes with a hold does not end it
		landed(f, x)
func _mult(f: NPC, a := {}) -> float:
	var x := Kinds.m("dmg") if Kinds.id() != "mastermind" else 1.0; if a.has("unseen") and f.mind in ["routine", "look"]: x *= float(a.unseen)
	if a.has("mask") and Recipe.has_mask(f.model.recipe): x *= float(a.mask)
	return x
func _op_blind(a: Dictionary, c: Dictionary) -> void:
	for f: NPC in c.foes: if not stiff(f): afflict(f, "blind", N(a, "t", 2.0, c)); f.sees = false; f.seen_t = maxf(f.seen_t, .9); if f.state == "attack": f.set_state("move"); f.model.stop()
func _op_slow(a: Dictionary, c: Dictionary) -> void: for f: NPC in c.foes: if not stiff(f) or a.k > .5: afflict(f, "slow", N(a, "t", 2.0, c), {x = minf(float(a.k), float(suffers(f, "slow").get("x", 1.0)))})
func _op_lean(a: Dictionary, c: Dictionary) -> void: for f: NPC in c.foes: f.posture_hit(float(a.x) * get_physics_process_delta_time(), false) # steady, by the second
func _op_vuln(a: Dictionary, c: Dictionary) -> void: for f: NPC in c.foes: afflict(f, "vuln", a.t, {x = a.k}); if c.get("ab") and c.ab.id == "probe" and Kinds.has("survey"): _eye(f, a.t)
func _op_bleed(a: Dictionary, c: Dictionary) -> void: for f: NPC in c.foes: f.set_meta("bleed", float(a.x))
func _op_push(a: Dictionary, c: Dictionary) -> void:
	if float(a.v) == 0: return
	for f: NPC in c.foes: if not stiff(f): var v: Vector3 = f.global_position - (c.at if c.get("blast", false) else p.global_position); v.y = 0; afflict(f, "shove", .28, {v = (v.normalized() if v.length() > .05 else _look()) * float(a.v)})
## along the ground, over kerbs and round corners
func _shift(f: NPC, v: Vector3) -> void:
	f.move_and_collide(Vector3.UP * .14); var h := f.move_and_collide(v); if h: f.move_and_collide(h.get_remainder().slide(h.get_normal()))
	if f.velocity.y <= 0: f.move_and_collide(Vector3.DOWN * .16)
func _op_repel(a: Dictionary, c: Dictionary) -> void:
	for f: NPC in c.foes: if not stiff(f): var v := f.global_position - p.global_position; v.y = 0; _shift(f, (v.normalized() if v.length() > .05 else _look()) * float(a.v) * get_physics_process_delta_time())
func _op_pull(a: Dictionary, c: Dictionary) -> void:
	for f: NPC in c.foes: if not stiff(f): var v := p.global_position + (f.global_position - p.global_position).normalized() * float(a.to) - f.global_position; v.y = 0; afflict(f, "shove", .3, {v = v / .3})
func _op_lift(a: Dictionary, c: Dictionary) -> void:
	var F: Array = c.foes.duplicate(); if a.has("r") and c.one: F = near(c.one.global_position, a.r)
	for f: NPC in F:
		if stiff(f) or suffers(f, "lift").size(): continue
		var h: float = a.h; var cl := p.level.ceiling(f.global_position + Vector3.UP); if cl != INF: h = clampf(cl - f.global_position.y - 2.0, .3, h)
		_stand(f, float(a.t) + .4, "hit_f"); afflict(f, "lift", a.t, {y = f.global_position.y + h, dmg = a.dmg, y0 = f.global_position.y, follow = a.get("steer", false)})
func _op_calm(a: Dictionary, c: Dictionary) -> void:
	var F: Array = c.foes; if a.has("r") and c.one: F = near(c.one.global_position, a.r) + ([c.one] if not c.one in near(c.one.global_position, a.r) else [])
	for f: NPC in F:
		if f.hostile and (f.kind in ["alma", "pin", "watch"] or (f.mind in ["chase", "fight"] and not (a.get("chase", false) and (f.cfg.get("human", false) or f.kind == "coat")))): Game.tell("They are past talking to", "warn"); continue
		f.susp = 0; f.sees = false; f.set_mind("routine"); f.alarm = false; if not f.hostile: f.witness_cd = 60.0
func _op_forget(a: Dictionary, _c: Dictionary) -> void: for f: NPC in near(p.global_position, a.r): if not stiff(f): f.sees = false; f.seen_t = 3.0; f.susp = minf(f.susp, .5); if f.mind == "chase": f.last_seen = p.global_position; f.set_mind("search"); f.goal = p.global_position
func _op_fear(a: Dictionary, c: Dictionary) -> void:
	var n := 0; for f: NPC in c.foes:
		if stiff(f) or f.dead or (a.get("calm", false) and f.mind in ["chase", "fight"]): continue
		if f.state in ["held", "attack"]: f.set_state("move"); f.model.stop()
		afflict(f, "fear", N(a, "t", 4.0, c)); f.susp = .3; f.sees = false; n += 1
	if n and Kinds.id() == "apparition": gain(6.0 * n)
func _op_sleep(a: Dictionary, c: Dictionary) -> void:
	var F: Array = c.foes.duplicate(); if a.has("r") and c.one: F = near(c.one.global_position, a.r)
	for f: NPC in F:
		if stiff(f) or f.dead or f.state == "attack": continue
		_stand(f, a.t, "down"); f.sees = false; afflict(f, "sleep", a.t, {forget = a.get("forget", false)}); Fx.burst(world(), f.chest(), "#8070c0", 10)
func _op_vanish(a: Dictionary, c: Dictionary) -> void:
	var F: Array = c.foes.duplicate(); if int(a.get("n", 1)) > 1 and c.one: for f: NPC in near(c.one.global_position, 8.0): if not f in F and F.size() < int(a.n): F.append(f)
	for f: NPC in F:
		if stiff(f): continue
		Fx.burst(world(), f.chest(), "#a0f0e0", 24); Fx.ring(world(), f.global_position, "#a0f0e0", 1.4); f.visible = false; f.frozen = true; f.collision_layer = 0; afflict(f, "gone", a.t, {dmg = a.dmg, far = a.get("far", 0.0)})
func _op_misplace(a: Dictionary, c: Dictionary) -> void:
	var F: Array = c.foes.duplicate(); if a.has("r") and c.one: F = near(c.one.global_position, a.r)
	for f: NPC in F:
		if stiff(f): continue
		var q := _far(f.global_position, a.d); if q == Vector3.INF: continue
		Fx.burst(world(), f.chest(), "#8070c0", 18); f.global_position = q; f.facing = randf() * TAU; f.model.rotation.y = f.facing; f.sees = false; f.susp = .2; f.seen_t = 9; f.set_mind("look"); f.last_seen = q + f.fwd() * 4; f.path = PackedVector3Array(); f.repath = 0; Fx.burst(world(), f.chest(), "#8070c0", 18); f.say(["This isn't the kitchen.", "I was just in the hall.", "Who moved the stairs?"][randi() % 3])
func _far(o: Vector3, d: float) -> Vector3:
	var nav := p.get_world_3d().navigation_map; var best := Vector3.INF; var bd := 99.0; var a0 := randf() * TAU
	for i in 16: var q := NavigationServer3D.map_get_closest_point(nav, o + Vector3(cos(a0 + i * .39), 0, sin(a0 + i * .39)) * d * (1.0 if i < 8 else .6)); var e := absf(q.distance_to(o) - d); if absf(q.y - o.y) < 2.5 and e < bd and q.distance_to(p.global_position) > 6: bd = e; best = q
	return best + Vector3.UP * .05 if best != Vector3.INF else best
func _op_rob(_a: Dictionary, c: Dictionary) -> void: for f: NPC in c.foes: if not f.has_meta("robbed") and not stiff(f): f.set_meta("robbed", true); Game.give(["coin", "mints", "nails", "film"][randi() % 4], 1 + randi() % 2)
func _can_bribe(a: Dictionary, c: Dictionary) -> String: return "" if Game.count("coin") >= int(a.coins) and not stiff(c.one) and c.one.kind in ["foot", "keep", "coat", "rival"] and not c.one.duel else ("You need %d coins" % int(a.coins) if Game.count("coin") < int(a.coins) else "It does not use money")
func _op_bribe(a: Dictionary, c: Dictionary) -> void:
	var f: NPC = c.one; if int(a.coins) > 0: Game.take("coin", int(a.coins))
	Fx.coin(world(), p.model.hand_pos(), f.global_position + Vector3.UP * .1, func(_q: Vector3) -> void: Sfx.play("coin", f.global_position)); f.say("That'll do. I was never here.", 3.0); afflict(f, "leave", 14.0); f.sees = false; f.susp = 0
func _can_brawl(a: Dictionary, c: Dictionary) -> String: return "" if near(c.one.global_position, a.r).filter(func(f: NPC) -> bool: return f != c.one and not stiff(f)).size() else "They have nobody to fall out with"
func _op_brawl(a: Dictionary, c: Dictionary) -> void:
	var F: Array = [c.one] + near(c.one.global_position, a.r).filter(func(f: NPC) -> bool: return f != c.one and not stiff(f)); F = F.slice(0, int(a.get("n", 2))); if F.size() % 2: F.pop_back()
	for i in range(0, F.size(), 2): for j in 2: var f: NPC = F[i + j]; f.sees = false; afflict(f, "brawl", a.t, {with = F[i + 1 - j], dmg = a.dmg, n = .3 * j})
	c.one.say("You SAID that? About ME?", 3.0)
func _op_link(a: Dictionary, c: Dictionary) -> void: link = {f = c.one, t = float(a.t), k = float(a.k), back = float(a.get("back", 0.0))}; _eye(c.one, a.t, "✚", "#e0c090")
func _op_neighbours(a: Dictionary, _c: Dictionary) -> void:
	var F := L.foes(11.0); if F.is_empty(): return
	var R := get_tree().get_nodes_in_group("res").filter(func(n: NPC) -> bool: return not n.dead and not n.has_meta("kid") and n.global_position.distance_to(p.global_position) < 24.0); var from := Vector3.INF
	if R.size():
		var n: NPC = R[randi() % R.size()]; from = n.global_position + Vector3.UP * 1.6; if n.bark_cd <= 0: n.say(["Leave them ALONE!", "Oi! That's one of ours!", "I've got plenty more of these!"][randi() % 3])
	elif a.get("anyone", false): from = p.global_position + Vector3(randf_range(-6, 6), 5.0, randf_range(-6, 6))
	if from == Vector3.INF: return
	var f: NPC = F[randi() % F.size()]; lob(from, f.chest(), ["flower_pot", "bucket", "radio", "box"][randi() % 4], .7, func(at: Vector3) -> void: Fx.burst(world(), at, "#c08050", 12); Sfx.play("shell", at); if is_instance_valid(f) and not f.dead and f.global_position.distance_to(at) < 2.4: f.receive({dmg = a.dmg, post = a.post, from = p, kind = "power"}))
# ---- what can be done to a place
func _op_noise(a: Dictionary, c: Dictionary) -> void: Game.make_noise(c.at, N(a, "r", 10, c), "alarm" if N(a, "r", 10, c) > 20 else "tone", p)
func _op_puff(a: Dictionary, _c: Dictionary) -> void: Fx.burst(world(), p.chest() + _look() * float(a.d), a.col, 22); if float(a.d) > 2: Fx.ring(world(), p.global_position, a.col, 5.0)
func _op_ringed(a: Dictionary, _c: Dictionary) -> void: Fx.ring(world(), p.global_position, a.col, a.r); if float(a.t) > 1: zones.append({n = _disc(p.global_position, a.r, a.col, .16), r = float(a.r), t = float(a.t), a = {}, tick = 0.0, carry = true, who = {}})
func _op_dark(_a: Dictionary, _c: Dictionary) -> void: if L.dark_t <= 0: L._c_dark()
func _op_reveal(a: Dictionary, _c: Dictionary) -> void: for f: NPC in get_tree().get_nodes_in_group("foe") + get_tree().get_nodes_in_group("res"): if not f.dead and f.global_position.distance_to(p.global_position) < float(a.get("r", 25.0)): _eye(f, a.t)
func _eye(f: NPC, t: float, mark := "◉", col := "") -> void:
	var q := suffers(f, "eye"); if q.size() and q.get("m") == mark: q.t = maxf(q.t, t); return
	var e := Label3D.new(); e.text = mark; e.no_depth_test = true; e.fixed_size = true; e.pixel_size = .0016; e.font_size = 34; e.modulate = Color(col) if col != "" else (Color("#ff7050") if f.is_in_group("foe") else Color("#a8e0c8")); e.billboard = BaseMaterial3D.BILLBOARD_ENABLED; f.add_child(e); e.position = Vector3(0, 1.5 if mark == "◉" else 2.1, 0); aff.append({f = f, k = "eye", t = t, n = e, m = mark})
func _op_near(a: Dictionary, _c: Dictionary) -> void: on_them(a.fx, near(p.global_position, a.r))
func _op_zone(a: Dictionary, c: Dictionary) -> void:
	var r: float = a.r; var at: Vector3 = c.at; var z := {r = r, t = float(a.t), a = a, tick = 0.0, who = {}, at = at}; if a.has("mine"): z.mine = a.mine
	if a.get("lob", false): lob(p.eye(), at, "", .3, func(q: Vector3) -> void: Fx.burst(world(), q, a.col, 20); Sfx.play("act_water", q); z.n = _disc(q, r, a.col, .4); z.at = q; zones.append(z)); return
	z.n = _disc(at, r, a.col, .3 if not a.get("chalk", false) else .1, a.get("chalk", false)); if a.get("mesh", "") != "": var m := Dyn.new(a.mesh); m.zone = p.level.zone_at(at); z.n.add_child(m); m.position.y = .02
	if a.has("tea"): for s in [-1, 1]: var cup := MeshInstance3D.new(); cup.mesh = CharacterModel.gear_mesh("w_mug"); cup.material_override = _solid("#e8dcc8"); z.n.add_child(cup); cup.position = Vector3(.12 * s, .62, 0)
	if a.get("beam", false):
		var b := MeshInstance3D.new(); var q := CylinderMesh.new(); q.top_radius = .5; q.bottom_radius = r; q.height = 11.0; q.cap_top = false; q.cap_bottom = false; q.radial_segments = 16; q.rings = 1; b.mesh = q; b.material_override = Fx._mat(a.col, .16); b.position.y = 5.5; z.n.add_child(b); var s := Dyn.new("p_saucer"); s.scale = Vector3.ONE * 9.0; s.position.y = 11.0; z.n.add_child(s); z.top = s
	zones.append(z)
func _solid(c: String) -> ShaderMaterial: var m := Lib.new_actor_mat(); m.set_shader_parameter("amb", Vector3(.9, .9, 1.0)); m.set_shader_parameter("tint", Color(c)); return m
func _disc(at: Vector3, r: float, col: String, al: float, chalk := false) -> Node3D:
	var n := Node3D.new(); world().add_child(n); n.global_position = at; var d := MeshInstance3D.new(); var e := CylinderMesh.new(); e.top_radius = r; e.bottom_radius = r; e.height = .02; e.radial_segments = 28; d.mesh = e; d.material_override = Fx._mat(col, al); d.position.y = .05; n.add_child(d); if not chalk: return n
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); for i in 40:
		var a := TAU * i / 40; var b := TAU * (i + .9) / 40; var w := .04 + .02 * sin(i * 5.0); for v: Array in [[a, 0], [b, 0], [b, 1], [a, 0], [b, 1], [a, 1]]: im.surface_add_vertex(Vector3(cos(v[0]), 0, sin(v[0])) * (r - w * v[1]) + Vector3(0, .07, 0))
	for i in 5: # the star inside, drawn by somebody in a hurry
		var a := Vector3(cos(TAU * i / 5), 0, sin(TAU * i / 5)) * (r - .08); var b := Vector3(cos(TAU * (i + 2) / 5), 0, sin(TAU * (i + 2) / 5)) * (r - .08); var s := (b - a).cross(Vector3.UP).normalized() * .025; for v: Vector3 in [a - s, a + s, b + s, a - s, b + s, b - s]: im.surface_add_vertex(v + Vector3(0, .07, 0))
	im.surface_end(); var m := MeshInstance3D.new(); m.mesh = im; m.material_override = Fx._mat("#efe8d8"); n.add_child(m); return n
func _in(z: Dictionary, q: Vector3) -> bool: return is_instance_valid(z.get("n")) and Vector2(q.x - z.n.global_position.x, q.z - z.n.global_position.z).length() < z.r and absf(q.y - z.n.global_position.y) < 3.0
func _op_wall(a: Dictionary, c: Dictionary) -> void:
	var at: Vector3 = c.at; var y := p.yaw; var A := [[at, y]] if not a.get("room", false) else range(4).map(func(i: int) -> Array: return [at + Vector3(0, 0, -1.7).rotated(Vector3.UP, y + i * PI / 2), y + i * PI / 2])
	for q: Array in A:
		var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var s := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = Vector3(a.w, a.h, .14); s.shape = x; s.position.y = float(a.h) / 2; b.add_child(s); var k := Kit.new("tmp"); for j in [-1, 1]: k.panel(Vector3(0, float(a.h) / 2, .07 * j), a.w, a.h, 0 if j < 0 else 180, "wallpaper_rose" if Lib.world_layers.has("wallpaper_rose") else "plaster", Color("#d8c8e0"))
		k.block(Vector3(0, float(a.h) / 2, 0), Vector3(a.w, a.h, .13), "wood_dark", Color("#c0b0c8"), 1, false); var d := Dyn.new(); d.mesh = Dyn.from_kit(k); k.free(); d.zone = p.level.zone_at(q[0]); b.add_child(d); world().add_child(b); b.global_position = q[0]; b.rotation.y = q[1]; walls.append([b, float(a.t)])
		for f: NPC in near(q[0], 1.0): afflict(f, "shove", .2, {v = f.fwd() * -4.0})
func _op_haunt(a: Dictionary, _c: Dictionary) -> void:
	haunt = {t = float(a.t), a = a, tick = .6, zone = p.zone.get_slice("_", 0), doors = []}; if L.dark_t <= 0: L._c_dark()
	for d: Door in p.level.doors.values(): if d.zones.any(func(z: String) -> bool: return z.begins_with(haunt.zone + "_")) and not d.locked: d.target = 0.0; d.locked = true; haunt.doors.append(d)
# ---- what can be done to you
func _op_self(a: Dictionary, c: Dictionary) -> void:
	var t: float = N(a, "t", 1.0, c); on[a.id] = {t = t, a = a, tick = 0.0, ab = c.get("ab"), tag = a.get("tie", "")}
	if a.get("clip", "") != "": p.model.play(a.clip); on[a.id].clip = a.clip
	if a.has("light"): var z := _disc(p.global_position, 1.4, a.light, .35); zones.append({n = z, r = 1.4, t = t, a = {}, tick = 0.0, carry = true, who = {}, tie = a.id})
	if "low" in a.get("flags", []) and p.crouching: p._crouch(false)
	_dress()
func _op_heal(a: Dictionary, _c: Dictionary) -> void: p.hp = minf(p.hp + float(a.hp) * Kinds.m("heal") * (2.0 if Kinds.has("comfort") else 1.0), p.max_hp); Fx.ring(world(), p.global_position, "#d8e0b8", 1.2)
func _op_gain(a: Dictionary, _c: Dictionary) -> void: gain(a.x)
func _op_say(a: Dictionary, _c: Dictionary) -> void: Game.said.emit("You", a.t[randi() % a.t.size()], 2.6)
func _op_trail(_a: Dictionary, _c: Dictionary) -> void: pass # carried, not used: see _tracks
func _op_leap(a: Dictionary, c: Dictionary) -> void:
	var v := p.stick(); var w := Vector3(v.x, 0, v.y).rotated(Vector3.UP, p.yaw) if v.length() > .3 else _look(); if p.climb.up: p.climb.let_go()
	p._crouch(false); p.mant = {v = w * float(N(a, "v", 6.0, c)), land = a.get("land", {}), quiet = a.get("quiet", false), wall = a.get("wall", false)}; p.velocity = Vector3(p.mant.v.x, N(a, "up", 6.0, c), p.mant.v.z); p.set_state("leap"); p.model.play("leap")
func _op_dash(a: Dictionary, _c: Dictionary) -> void:
	var w := _look(); if a.get("back", false): w = -w
	if a.get("aimed", false): w = -p.cam.global_basis.z; if w.y < .12 and p.is_on_floor(): w.y = maxf(w.y, .1); w = w.normalized()
	if p.climb.up: p.climb.let_go()
	p.dash = {v = w * float(a.v), t = float(a.t), a = a, hit = []}; p.set_state("dash"); if not a.get("back", false): p.facing = atan2(-w.x, -w.z)
func _can_blink(a: Dictionary, c: Dictionary) -> String: c.to = _landing(a, c); return "" if c.to != Vector3.INF else "There is no room there"
func _landing(a: Dictionary, c: Dictionary) -> Vector3:
	if a.to == "behind": return _spot(c.one.global_position - c.one.fwd() * .95) if _spot(c.one.global_position - c.one.fwd() * .95) != Vector3.INF else _spot(c.one.global_position - c.one.fwd() * .7)
	var o := p.global_position; var f := _look(); var r := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * .9, o + Vector3.UP * .9 + f * (float(a.d) + .4), 3)); var d: float = a.d if r.is_empty() else (r.position - o - Vector3.UP * .9).length() - .4
	while d > .8:
		var q := _spot(o + f * d); if q != Vector3.INF: return q
		d -= .5
	return Vector3.INF
func _spot(q: Vector3) -> Vector3: var y := p._down(q + Vector3.UP * .1, q.y); return Vector3(q.x, y + .04, q.z) if not is_nan(y) and absf(y - q.y) < 1.3 and p._fits(Vector3(q.x, y + .04, q.z), 1.6) else Vector3.INF
func _op_blink(a: Dictionary, c: Dictionary) -> void:
	var o := p.global_position; Fx.burst(world(), p.chest(), "#403058", 18); var y := p.yaw; if a.to == "behind": y = c.one.facing
	c.was = o; p.place(c.to, y); p._dist = 1.0; Fx.burst(world(), p.chest(), "#403058", 18); if a.has("fx"): var d := (c.to - o) as Vector3; on_them(a.fx, L.foes(d.length() + 1.0).filter(func(f: NPC) -> bool: var v := f.global_position - o; var u := v.dot(d.normalized()); return u > 0 and u < d.length() and (v - d.normalized() * u).length() < 1.1))
func _can_rewind(a: Dictionary, _c: Dictionary) -> String: return "" if hist.size() > 8 else "Nothing to go back to yet"
func _op_rewind(a: Dictionary, _c: Dictionary) -> void:
	var i := maxi(hist.size() - int(float(a.t) / .2), 0); var q: Array = hist[i]; var lost: float = maxf(float(q[1]) - p.hp, 0); Fx.burst(world(), p.chest(), "#8070c0", 20); p.place(q[0], q[2]); p.hp = maxf(p.hp, q[1]); p.posture = 0; p.set_state("move"); p.model.stop(); Fx.burst(world(), p.chest(), "#8070c0", 20); hist.clear()
	if a.get("back", false) and lost > 0: on_them([{op = "hurt", dmg = lost, post = 40}], L.foes(16.0).filter(func(f: NPC) -> bool: return f.mind == "chase").slice(0, 1))
func _can_climb(_a: Dictionary, _c: Dictionary) -> String: return "" if p.climb.can() else "There is no wall in front of you"
func _op_climb(a: Dictionary, _c: Dictionary) -> void: p.climb.start(float(a.drain), a.get("drop", {}))
func _can_grapple(a: Dictionary, c: Dictionary) -> String:
	var r := p.ray(1 | 2 | Kit.ROOF | (8 if a.get("foe", false) else 0), (c.ab as Ability).reach + 2.5); if r.collider == null: return "Nothing to bite on"
	c.hit = r; if r.collider is NPC: return ""
	var n: Vector3 = r.normal; var q: Vector3 = r.position; var to := Vector3.INF; if n.y > .6: to = _spot(q)
	else:
		var y := p._down(q - Vector3(n.x, 0, n.z).normalized() * .45, q.y); if not is_nan(y) and y - q.y < 1.9: to = _spot(Vector3(q.x, y, q.z) - Vector3(n.x, 0, n.z).normalized() * .5) # just over the top
		if to == Vector3.INF: to = q + n * .45 - Vector3.UP * .9; c.loose = true
	c.to = to; return "" if to != Vector3.INF else "No room to land there"
func _op_grapple(a: Dictionary, c: Dictionary) -> void:
	Fx.bolt(world(), p.model.hand_pos(), c.hit.position, "#b0a890"); Sfx.play("place", c.hit.position); if c.hit.collider is NPC: on_them([{op = "pull", to = 1.2}, {op = "hurt", dmg = 6, post = 30}], [c.hit.collider]); return
	if a.get("roof", false) and c.to.y > p.global_position.y + 2: cd[c.ab.id] = 0.0
	if p.climb.up: p.climb.let_go()
	var d: float = p.global_position.distance_to(c.to); p.dash = {v = Vector3.ZERO, t = d / float(a.v), a = {}, hit = [], from = p.global_position, to = c.to, T = d / float(a.v)}; p.set_state("dash"); p.model.play("leap")
func _can_anchor(_a: Dictionary, _c: Dictionary) -> String: return "" if p.is_on_floor() else NEEDS.floor
func _op_anchor(a: Dictionary, _c: Dictionary) -> void: _lay(p.global_position, p.yaw, float(a.t))
func _lay(at: Vector3, y: float, t: float) -> void:
	if card.size() and is_instance_valid(card.n): card.n.queue_free()
	var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.3, .44); n.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = Lib.icon("ab_cards"); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_color = Color(.8, .75, .7); n.material_override = m; world().add_child(n); n.global_position = at + Vector3.UP * .04; n.rotation = Vector3(-PI / 2, y, 0); card = {p = at, y = y, t = t, n = n}
func _go_card(a: Ability) -> bool:
	var at: Vector3 = card.p; var o := p.global_position; var y0 := p.yaw; if not p._fits(at, 1.6): return _no("Somebody is standing on it")
	Fx.burst(world(), p.chest(), "#efe8d8", 18); p.place(at, card.y); Fx.burst(world(), p.chest(), "#efe8d8", 18); Sfx.play("paper", at); var A: Dictionary = a.effects[0].args; if A.has("fall"): on_them(A.fall, near(o, 2.2), o); Fx.burst(world(), o + Vector3.UP * .5, "#807060", 24); Sfx.play("stagger", o)
	pay(a.cost); if A.get("keep", false): _lay(o, y0, card.t)
	else: card.n.queue_free(); card = {}; cd[a.id] = 8.0
	_taught(a, {foes = []}); _watched(a); Game.changed.emit(); return true
# ---- help, one way or another
func _pal(role: String) -> Pal:
	for q: Pal in pals: if q.role == role and is_instance_valid(q): return q
	return null
func _op_pal(a: Dictionary, c: Dictionary) -> void:
	if a.role == "turret": var A := pals.filter(func(q: Pal) -> bool: return q.role == "turret"); while A.size() >= int(a.get("max", 1)): (A.pop_front() as Pal).leave()
	var n := int(a.get("n", 1)); for i in n:
		var q = Pal.new(); pals.append(q); world().add_child(q); var at := p.global_position
		match a.role:
			"sister": at = p.global_position + Vector3(cos(TAU * i / n + p.yaw), 0, sin(TAU * i / n + p.yaw)) * 1.8
			"run": at = p.global_position + _look() * (-1.6 - .6 * (i % 2)) + _look().cross(Vector3.UP) * ((i - (n - 1) / 2.0) * .9)
			"turret": at = p.global_position + _look() * 1.0
			"toy": at = c.at + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * (.9 if n > 1 else 0.0)
			"fight", "look", "decoy": at = p.global_position + _look().cross(Vector3.UP) * (.9 if i % 2 else -.9) - _look() * (.4 + .5 * (i / 2))
			"swarm": at = p.global_position + Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)) * .9
			"body": at = c.get("was", p.global_position)
		var s := _spot(at); q.begin(self, a, s if s != Vector3.INF else p.global_position, i, c)
func _can_order(_a: Dictionary, _c: Dictionary) -> String: return "" if pals.any(func(q: Pal) -> bool: return q.staff()) else MISS.pal
func _op_order(a: Dictionary, c: Dictionary) -> void: for q: Pal in pals: if q.staff(): q.told(c.one, c.at); q.t += float(a.get("more", 0.0)); if a.has("t"): q.hot = [float(a.t), float(a.dmg)]
func _can_trade(a: Dictionary, c: Dictionary) -> String:
	var best := 9.0; c.with = null; var z := -p.cam.global_basis.z; var A: Array = pals.filter(func(q: Pal) -> bool: return q.staff()); if a.get("foes", false): A = A + L.foes(30.0).filter(func(f: NPC) -> bool: return not stiff(f))
	for q: Node3D in A: var x := z.angle_to(q.global_position + Vector3.UP - p.cam.global_position); if x < best: best = x; c.with = q
	return "" if c.with else MISS.pal
func _op_trade(a: Dictionary, c: Dictionary) -> void:
	var o := p.global_position; var q: Node3D = c.with; var at := q.global_position; Fx.burst(world(), p.chest(), "#8a70c0", 18); Fx.burst(world(), at + Vector3.UP, "#8a70c0", 18); q.global_position = o; p.place(at + Vector3.UP * .03, p.yaw); if q is Pal: q.path = PackedVector3Array()
	if a.get("smoke", false): for x: Vector3 in [o, at]: Fx.burst(world(), x + Vector3.UP, "#706880", 30); on_them([{op = "blind", t = 2.5}], near(x, 5.0), x)
func _can_raise(_a: Dictionary, c: Dictionary) -> String: return "" if c.get("dead", []).size() else MISS.dead
func _op_raise(a: Dictionary, c: Dictionary) -> void:
	for b: NPC in (c.dead as Array).slice(0, int(a.get("n", 1))): b.set_meta("spent", true); b.visible = false; var q = Pal.new(); pals.append(q); world().add_child(q); q.begin(self, {role = "fight", mesh = b.model.recipe, t = a.t, dmg = a.dmg, post = a.post, every = 1.3, speed = 3.2, ghost = true}, b.global_position + Vector3.UP * .03, 0, c); Fx.ring(world(), b.global_position, "#c8d0b0", 2.0)
func _can_thread(a: Dictionary, c: Dictionary) -> String:
	var best := 1.1; c.to = Vector3.INF; var z := -p.cam.global_basis.z; var A: Array = p.level.dummies.map(func(q: Array) -> Array: return [q[0], float(q[1]), null]); for q: Pal in pals: if q.role in ["body", "sister"]: A.append([q.global_position, q.model.rotation.y if q.model else 0.0, q])
	for q: Array in A: var x := (q[0] as Vector3).distance_to(p.global_position); var w := z.angle_to(q[0] + Vector3.UP - p.cam.global_position); if x > 1.0 and x < float(a.r) and w < best: best = w; c.to = q[0]; c.y = q[1]; c.body = q[2]
	return "" if c.to != Vector3.INF or a.get("spare", false) else "No other body near enough"
func _op_thread(a: Dictionary, c: Dictionary) -> void:
	var o := p.global_position; run("pal", {role = "body", mesh = "me", t = 60.0}, {foes = [], at = o, one = null, k = 1.0}); if c.to == Vector3.INF: Game.tell("A spare, set down", "receiver"); return
	if a.has("drop"): on_them(a.drop, near(o, 3.0).slice(0, 1), o)
	Fx.burst(world(), p.chest(), "#e8c0c8", 16); if c.body: c.body.leave()
	var s := _spot(c.to); if s == Vector3.INF: for i in 8: s = _spot(c.to + Vector3(cos(i * .8), 0, sin(i * .8)) * .75); if s != Vector3.INF: break
	if s == Vector3.INF: s = o
	p.place(s, c.y); Fx.burst(world(), p.chest(), "#e8c0c8", 16); Sfx.play("cloth", s); for f: NPC in L.foes(40.0): if f.mind == "chase" and not stiff(f): f.sees = false; f.last_seen = o; f.seen_t = 1.0
func _can_glass(a: Dictionary, c: Dictionary) -> String:
	var best := 1.3; c.to = Vector3.INF; var z := -p.cam.global_basis.z; for q: Array in p.level.sets + p.level.glass:
		var v := (q[0] as Vector3) - p.global_position; if v.length() < 2.6 or v.length() > float(a.r) or z.angle_to(q[0] - p.cam.global_position) > best: continue
		if q[1] != "out" and not (Game.s.town.get("been", {}) as Dictionary).has(q[1]) and p.level.zone_at(p.global_position) != q[1]: continue
		var s := _beside(q[0], q[1]); if s != Vector3.INF: best = z.angle_to(q[0] - p.cam.global_position); c.to = s
	return "" if c.to != Vector3.INF else "No other glass you know of that way"
func _beside(q: Vector3, z: String) -> Vector3:
	for r: float in [.8, 1.1, 1.4]: for i in 10:
		var s := _spot(Vector3(q.x + cos(i * .63) * r, q.y - .5, q.z + sin(i * .63) * r)); if s != Vector3.INF and p.level.zone_at(s) == z: return s
	return Vector3.INF
func _op_glass(_a: Dictionary, c: Dictionary) -> void: Fx.burst(world(), p.chest(), "#c0d8e8", 24); p.place(c.to, p.yaw); Fx.burst(world(), p.chest(), "#c0d8e8", 24); Sfx.play("tune_white", p.chest()); c.foes = L.foes(5.0)
func _can_parts(_a: Dictionary, c: Dictionary) -> String: c.dead = bodies(3.0); return "" if c.dead.size() or Game.count("nails") >= 4 else "Nobody spare, and fewer than four nails"
func _op_parts(a: Dictionary, c: Dictionary) -> void:
	if c.dead.size(): c.dead[0].set_meta("spent", true); Fx.burst(world(), c.dead[0].global_position + Vector3.UP * .3, "#808890", 16)
	else: Game.take("nails", 4)
	p.hp = minf(p.hp + float(a.hp), p.max_hp); if a.has("buff"): on["parts"] = {t = float(a.buff), a = {mods = {dmg = 1.2}}, tick = 0.0}
func _can_eat(_a: Dictionary, c: Dictionary) -> String: c.dead = bodies(2.6); return "" if c.dead.size() or Game.count("mints") > 0 else "Nothing here you could face"
func _op_eat(a: Dictionary, c: Dictionary) -> void:
	if c.dead.size(): c.dead[0].set_meta("spent", true); Fx.burst(world(), c.dead[0].global_position + Vector3.UP * .3, "#803040", 20); Game.rep("fear", 1)
	else: Game.take("mints")
	gain(a.gain); p.hp = minf(p.hp + float(a.hp), p.max_hp); if a.has("buff"): on["eaten"] = {t = float(a.buff), a = {mods = {dmg = 1.25}}, tick = 0.0}
func _can_ride(_a: Dictionary, c: Dictionary) -> String: return "" if not stiff(c.one) and not c.one.kind in ["watch"] and not c.one.duel else "That one is taken"
func _op_ride(a: Dictionary, c: Dictionary) -> void:
	var f: NPC = c.one; rode = {f = f, t = float(a.t), a = a}; f.visible = false; f.frozen = true; f.collision_layer = 0; f.sees = false; Fx.burst(world(), f.chest(), "#a0b0d8", 24); p.place(f.global_position, f.facing); p.model.set_recipe(f.model.recipe); p.set_weapon(Game.s.weapon); W.face_of = f.title; for q: NPC in L.foes(30.0): if q != f: q.sees = false; q.susp = 0; q.set_mind("routine")
func _step_out() -> void:
	var f: Variant = rode.f; var a: Dictionary = rode.a; rode = {}; W.face_of = ""; p.apply_look(); Fx.burst(world(), p.chest(), "#a0b0d8", 24); if not is_instance_valid(f): return
	f.visible = true; f.frozen = false; f.collision_layer = 8; f.global_position = p.global_position + _look() * .7; f.velocity = Vector3.ZERO; if a.has("sleep"): on_them([{op = "sleep", t = a.sleep, forget = true}], [f])
	else: f.posture_hit(400, false); f.susp = .9
func _op_chain(a: Dictionary, c: Dictionary) -> void:
	var f: NPC = c.one; var from := p.model.hand_pos(); var x: float = a.dmg; var done := []
	for i in int(a.n):
		if f == null: break
		done.append(f); var to := f.chest(); lob(from, to, "lens_button", .1, func(_q: Vector3) -> void: Sfx.play("coin", to), 26.0); on_them([{op = "hurt", dmg = x, post = a.post}] + ([{op = "hold", t = a.hold}] if a.has("hold") else []), [f]); x *= .8; from = to
		var N2 := near(f.global_position, a.r).filter(func(q: NPC) -> bool: return not q in done); f = N2[0] if N2.size() else null
func _op_bolt(a: Dictionary, c: Dictionary) -> void: if c.one: Fx.bolt(world(), p.model.hand_pos(), c.one.chest(), a.col)
## an arm, or something like one, that goes out and comes back
func _op_limb(a: Dictionary, c: Dictionary) -> void:
	var to: Vector3 = c.one.chest() if c.one else p.chest() + _look() * (c.ab as Ability).reach; var m := MeshInstance3D.new(); var q := CylinderMesh.new(); q.top_radius = .07; q.bottom_radius = .05; q.height = 1.0; q.radial_segments = 7; q.rings = 1; m.mesh = q; m.material_override = _solid(a.col); world().add_child(m); var fist := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .13; s.height = .24; s.radial_segments = 8; s.rings = 4; fist.mesh = s; fist.material_override = m.material_override; world().add_child(fist)
	var tw := m.create_tween(); tw.tween_method(func(u: float) -> void: _stretch(m, fist, p.model.hand_pos(), p.model.hand_pos().lerp(to, sin(u * PI))), 0.0, 1.0, .36); tw.tween_callback(func() -> void: m.queue_free(); fist.queue_free())
func _stretch(m: Node3D, fist: Node3D, a: Vector3, b: Vector3) -> void:
	var v := b - a; if v.length() < .05: v = Vector3.UP * .05
	var y := v.normalized(); var x := y.cross(Vector3.UP if absf(y.y) < .95 else Vector3.RIGHT).normalized(); m.global_transform = Transform3D(Basis(x, y * v.length(), x.cross(y)), (a + b) / 2); fist.global_position = b
func _op_throw(a: Dictionary, c: Dictionary) -> void:
	var r := p.ray(1 | 2 | 8 | Kit.ROOF, (c.ab as Ability).reach); if not r.collider is NPC: var A := _ahead((c.ab as Ability).reach, 5.0); if A.size(): r = {collider = A[0], position = A[0].chest()} # near enough
	var to: Vector3 = r.position; var mesh: String = a.mesh if a.mesh != "held" else Game.WEAPONS[Game.s.weapon].mesh; if a.mesh == "held": p.model.set_held(""); L.get_tree().create_timer(2.0, false).timeout.connect(func() -> void: if is_instance_valid(p): p.set_weapon(Game.s.weapon))
	var f: NPC = r.collider if r.collider is NPC else null; var fw: WeakRef = weakref(f) if f else null; lob(p.model.hand_pos(), to, mesh, float(a.get("s", 1.0)), func(q: Vector3) -> void:
		Fx.burst(world(), q, "#b0a090", 10); var g: NPC = fw.get_ref() if fw else null; Sfx.play("hit_heavy" if g else "place", q); if float(a.noise) > 0: Game.make_noise(q, a.noise, "coin", p)
		var F := [g] if g and not g.dead else near(q - Vector3.UP * .8, .9).slice(0, 1); on_them([{op = "hurt", dmg = float(a.dmg) * (1.5 if Kinds.has("handy") else 1.0), post = a.post, unseen = a.get("unseen", 1.0)}] + a.get("then", []), F), 30.0)
func lob(from: Vector3, to: Vector3, mesh: String, s: float, done: Callable, speed := 13.0) -> void:
	var m: MeshInstance3D; if mesh != "" and Lib.has_mesh("props/" + mesh): m = Dyn.new(mesh); m.zone = p.zone
	else: m = MeshInstance3D.new(); m.mesh = CharacterModel.gear_mesh(mesh) if mesh != "" else _blob(); m.material_override = _solid("#b8b0a0" if mesh != "" else "#90a030")
	m.scale = Vector3.ONE * s; world().add_child(m); m.global_position = from; var T := clampf(from.distance_to(to) / speed, .06, 1.2); var tw := m.create_tween(); tw.tween_method(func(u: float) -> void: m.global_position = from.lerp(to, u) + Vector3.UP * sin(u * PI) * T * .9; m.rotation = Vector3(u * 11, u * 7, 0), 0.0, 1.0, T); tw.tween_callback(func() -> void: done.call(to); m.queue_free())
func _blob() -> Mesh: var s := SphereMesh.new(); s.radius = .3; s.height = .6; s.radial_segments = 7; s.rings = 4; return s
func _op_chant(a: Dictionary, _c: Dictionary) -> void: chant = {t = 0.0, n = 0, r = float(a.r), firm = a.get("firm", false), twice = a.get("twice", false)}; Game.said.emit("You", "Page one.", 1.0)
func _verse(i: int) -> void:
	var F := near(p.global_position, chant.r); Fx.ring(world(), p.global_position, ["#e8d080", "#e06030", "#c0a080", "#403060"][i % 4], chant.r); Sfx.play(["bell_toll", "fork_bolt", "stagger", "hush"][i % 4], p.chest())
	match i % 4:
		0: on_them([{op = "hold", t = 2.0, clip = "kneel"}], F); if Kinds.has("falsegod"): gain(4.0 * F.size())
		1: on_them([{op = "hurt", dmg = 16, post = 20}, {op = "bleed", x = 12.0}], F)
		2: L._c_loose()
		3: _op_dark({}, {}); on_them([{op = "fear", t = 7.0}], F)
	Game.said.emit("You", ["Kneel, and be entered.", "It is written that they burned.", "The household shall rise.", "And they went out, and did not come back."][i % 4], 1.6)
# ---- the other end of a blow
## true: it never happened
func harm(h: Dictionary) -> bool:
	var f: NPC = h.from as NPC if h.get("from") is NPC and is_instance_valid(h.from) else null
	if chant.size() and not chant.firm: drop()
	if hold.size() and hold.a.mode == "charged": drop()
	if flag("nohurt"):
		if f and on.has("shutter"): f.receive({dmg = on.shutter.a.thorns, post = 14.0, from = p, kind = "mirror"}); Sfx.play("block", p.chest())
		if f and on.has("outline"): f.posture_hit(on.outline.a.stumble, false); if on.outline.a.has("chill"): on_them(on.outline.a.chill, [f])
		return true
	if flag("doll") and f and on.has("pose"):
		var a: Dictionary = on.pose.a; Sfx.play("shell", p.chest()); on_them([{op = "fear", t = 5.0}] if a.get("flee", false) else [{op = "hold", t = a.scare, clip = "hit_f"}], [f]); return true
	if flag("noshot") and h.get("kind", "") in ["shot", "ball", "law"]: Fx.burst(world(), p.chest(), "#60c8c0", 8); return true
	if on.has("lid") and f and rad_to_deg(p.fwd().angle_to(Vector3(f.global_position.x - p.global_position.x, 0, f.global_position.z - p.global_position.z))) < 85:
		var a: Dictionary = on.lid.a; f.posture_hit(float(a.ring) * (1.5 if Kinds.has("handy") else 1.0), false); Sfx.play("shell", p.chest()); Game.make_noise(p.global_position, 9, "fight", p); if a.has("shove"): on_them([{op = "push", v = a.shove}], [f])
		return true
	if flag("fallguy"):
		var s: Pal = null; for q: Pal in pals: if q.staff() and q.global_position.distance_to(p.global_position) < 12: s = q; break
		var g: NPC = null; if s == null: for x: NPC in L.foes(6.0): if x != f: g = x; break
		if s: s.leave(); Fx.bolt(world(), p.chest(), s.global_position + Vector3.UP, "#8a70c0")
		elif g: g.receive({dmg = h.dmg * 1.3, post = 40.0, from = p, kind = "mirror"}); Fx.bolt(world(), p.chest(), g.chest(), "#8a70c0")
		if s or g:
			if on.fallguy.a.has("unseen"): on["slip"] = {t = float(on.fallguy.a.unseen), a = {flags = ["unseen"]}, tick = 0.0}
			return true
	for q: Pal in pals: if q.a.get("block", false): q.leave(); Fx.burst(world(), p.chest(), "#c0c8d0", 12); return true
	if link.get("back", 0.0) > 0 and is_instance_valid(link.f) and not link.f.dead and link.f != f: link.f.receive({dmg = h.dmg * link.back, post = 10.0, from = p, kind = "mirror"})
	match Kinds.id():
		"plush":
			var soft := on.has("stuffing"); var part: float = 1.0 if soft else .33; if h.get("kind", "") == "shot" or (f and f.cfg.get("w", "") in ["w_knife", "w_shears"]): h.dmg *= 1.25
			var take: float = minf(h.dmg * part, gauge / (float(on.stuffing.a.get("rate", 1.0)) if soft else 1.0)); h.dmg -= take; gauge = maxf(gauge - take * (float(on.stuffing.a.get("rate", 1.0)) if soft else 1.0), 0); Fx.burst(world(), p.chest(), "#efe8d8", 10)
			if soft and f: on_them([{op = "push", v = on.stuffing.a.shove}], [f]); if on.stuffing.a.has("thorns"): f.receive({dmg = on.stuffing.a.thorns, post = 6.0, from = p, kind = "mirror"})
			if soft and h.dmg <= .5: return true
		"doll": if h.get("heavy", false) and gauge >= 1 and randf() < .5: gauge -= 1; Game.tell("Something came off", "warn")
		"dream": gauge = maxf(gauge - 25, 0)
		"human": gain(h.dmg * .8)
		"animatronic": if h.get("kind", "") == "shot": h.dmg *= .5
		"apparition": if p.expo > .85: h.dmg *= 1.2
	return false
## before a blow of yours lands
func on_hit(f: NPC, h: Dictionary) -> void:
	if h.kind == "mirror": return
	var v := suffers(f, "vuln"); if v.size(): h.dmg *= float(v.x)
	if suffers(f, "sleep").size(): h.dmg *= 2.0; _wake(f)
	if h.kind == "melee":
		if Kinds.id() == "slasher" and f.hp < f.max_hp * .33: h.dmg *= 1.5
		var a := Book.ab("tracks") if "tracks" in Book.slots() else null; if a and a.effects[0].args.has("dmg") and f.has_meta("tracked") and f.mind in ["routine", "look", "search"]: h.dmg *= float(a.effects[0].args.dmg); f.remove_meta("tracked")
	if link.size() and is_instance_valid(link.f) and link.f != f and not link.f.dead: link.f.receive({dmg = h.dmg * link.k, post = h.get("post", 0.0) * link.k, from = p, kind = "mirror"}); Fx.bolt(world(), f.chest(), link.f.chest(), "#e0c090")
## after it has
func landed(f: NPC, _x: float) -> void:
	if f.dead: _felled(f)
	if Kinds.id() == "mutant": gain(7)
	elif Kinds.id() == "human": gain(4)
func _felled(f: NPC) -> void:
	if f.has_meta("counted"): return
	f.set_meta("counted", true); Book.learn(4); if Kinds.id() == "slasher": gain(25)
	if on.has("reel"): on.reel.t += float(on.reel.a.kill); if on.reel.a.get("dread", false): on_them([{op = "fear", t = 4.0}], L.foes(16.0))
func _wake(f: NPC) -> void: for q: Dictionary in aff: if q.f == f and q.k == "sleep": q.t = 0.0
# ---- what is on you, on them, and on the floor
func end(k: String) -> void:
	if not on.has(k): return
	var q: Dictionary = on[k]; var a: Dictionary = q.a; if float(a.get("h", 9.0)) < 1.5 and not forced and not p._fits(p.global_position + Vector3.UP * .05, .95, .24): # nowhere to grow back into: wait until there is
		if not q.has("told"): q.told = true; Game.tell("No room to be your own size here", "warn")
		q.t = .3; return
	on.erase(k); if q.get("clip", "") != "" and p.model.clip == q.clip: p.model.stop()
	if a.get("vent", false): var x := gauge * .45 * float(a.vent if a.vent is float else 1.0); gauge = 0; on_them([{op = "hurt", dmg = x, post = x + 20}, {op = "push", v = 5.0}], near(p.global_position, 4.0)); Fx.ring(world(), p.global_position, "#e06030", 4.0); Sfx.play("fork_bolt", p.chest())
	if a.has("end"): many(a.end, {foes = L.foes(3.0), at = p.global_position, one = null, k = 1.0, sum = 0})
	if q.get("tag", "") != "" and _pal(q.tag): _pal(q.tag).leave()
	for z: Dictionary in zones: if z.get("tie", "") == k: z.t = 0.0
	_dress(); if q.get("ab") and q.ab.mode in ["toggle", "form"] and a.t >= 900: cd[q.ab.id] = q.ab.wait
## how all of it makes you look
func _dress() -> void:
	var s := 1.0; var sq := 1.0; var hide := false; var tint := Color(0, 0, 0, 0); var gh := Vector4(1, 1, 1, 0); p.form = {}
	for q: Dictionary in on.values():
		var a: Dictionary = q.a; var z: float = a.get("size", 1.0); if z > 1.3: var cl := p.level.ceiling(p.global_position + Vector3.UP * .5); if cl != INF: z = clampf((cl - p.global_position.y - .15) / maxf(p.model.height() + .1, 1.0), 1.05, z)
		s *= z; sq *= a.get("squash", 1.0); hide = hide or "hide" in a.get("flags", []); if a.get("tint", "") != "": tint = Color(Color(a.tint), .45)
		if a.has("h"): p.form = {h = a.h, r = a.r}
		if a.has("ghost"): gh = Vector4(a.ghost[0], a.ghost[1], a.ghost[2], 1)
	p.model.scale = Vector3(s * (1.0 if sq == 1.0 else 1.25), s * sq, s * (1.0 if sq == 1.0 else 1.25)); p.model.visible = not hide; p.model.set_flash(tint); p.model.mat.set_shader_parameter("ghost", gh if L.shadow_t <= 0 else Vector4(.03, .02, .06, 1)); p.big = s; p.resize(); p.model.nohead(flag("nohead"))
	if flag("stain") or on.has("floor"):
		if not zones.any(func(z: Dictionary) -> bool: return z.get("tie", "") == "stain"): zones.append({n = _disc(p.global_position, .55, "#100818" if flag("stain") else "#6a5040", .75), r = .55, t = 99.0, a = {}, tick = 0.0, carry = true, who = {}, tie = "stain"})
	else: for z: Dictionary in zones: if z.get("tie", "") == "stain": z.t = 0.0
	p.model.set_held2("w_potlid" if on.has("lid") else "")
func refit() -> void: # called when the slots change
	var S := Book.slots(); for k: String in on.keys(): if on.has(k) and on[k].get("ab") and on[k].ab.mode in ["toggle", "form"] and not on[k].ab.id in S: end(k)
	if _cls != Kinds.id():
		if _cls != "": Kinds.kin().gauge[_cls] = gauge; forced = true; for k: String in on.keys(): end(k)
		forced = false
		_cls = Kinds.id(); gauge = clampf(float(Kinds.kin().gauge.get(_cls, G().start)), 0, top())
var forced := false; var _room := ""
func clear() -> void:
	forced = true
	for k: String in on.keys(): on[k].a = on[k].a.duplicate(); on[k].a.erase("end"); end(k)
	for q: Pal in pals.duplicate(): if is_instance_valid(q): q.queue_free()
	pals.clear(); for z: Dictionary in zones: if is_instance_valid(z.get("n")): z.n.queue_free()
	zones.clear(); for q: Array in walls: if is_instance_valid(q[0]): q[0].queue_free()
	walls.clear(); for q: Dictionary in aff: _over(q, true)
	aff.clear(); cd.clear(); hold = {}; link = {}; chant = {}; haunt_end(); shut = 0; if card.size() and is_instance_valid(card.n): card.n.queue_free()
	card = {}; if rode.size(): _step_out()
	forced = false
	if p.climb.up: p.climb.let_go()
func _tick_gauge(d: float) -> void:
	var c := Kinds.id(); var sp := Vector2(p.velocity.x, p.velocity.z).length(); still = still + d if sp < .15 and p.state in ["move", "limp"] else 0.0; var x := 0.0
	match c:
		"human":
			var seen := L.foes(20.0).any(func(f: NPC) -> bool: return f.sees or f.mind == "chase"); var rest: float = 50.0 if Kinds.has("handy") else 30.0; x = 4.0 if seen else clampf(rest - gauge, -2.0, 2.0)
		"slasher":
			var near_ := L.foes(16.0).any(func(f: NPC) -> bool: return not f.sees and f.mind != "chase"); x = -5.0 if p.sprinting else (7.0 if near_ else -.4)
		"doll": x = (.22 if still > 1.0 else .06) * (2.0 if Kinds.has("porcelain") else 1.0)
		"animatronic":
			x = 0.0 if Kinds.has("clockwork") else (-1.4 if p.sprinting else (-.45 if sp > .3 else 0.0)); if still > .5 and _plug(2.2) != Vector3.INF: x = 9.0
		"plush": x = 1.2 if sp > .3 else 3.0; if still > .5 and _soft(): x = 12.0
		"alien":
			var night: bool = Game.s.hour > 19.0 or Game.s.hour < 6.0; x = 5.0 if p.zone == "out" and (night or Kinds.has("entity")) else (.8 if p.zone != "out" else -.3); for q: Array in p.level.sets: if (q[0] as Vector3).distance_to(p.global_position) < 5.0: x = maxf(x, 4.0); break
		"mastermind": x = 1.8; for n: NPC in get_tree().get_nodes_in_group("res"): if not n.dead and n.global_position.distance_to(p.global_position) < 8: x = 5.0; break
		"cyborg":
			if on.has("redline"): x = 0.0
			else: x = -8.0 * (2.0 if Kinds.has("radiator") else 1.0)
			if gauge >= top() and shut <= 0 and not flag("cool"): shut = 5.0; Sfx.play("stagger", p.chest()); Game.make_noise(p.global_position, 14, "alarm", p); Game.tell("Overheated", "warn"); drop()
		"dream": x = -5.0 if p.sprinting else (6.0 if still > .5 else (4.0 if p.crouching else (1.5 if sp < 2.0 else -.4)))
		"apparition":
			var seen := (L.foes(20.0) + get_tree().get_nodes_in_group("res")).any(func(f: NPC) -> bool: return not f.dead and f.global_position.distance_to(p.global_position) < 14 and (f.sees or f.mind in ["chase", "flee"] or suffers(f, "fear").size() > 0)); x = 6.0 if seen else (1.6 if p.expo < .35 else (-1.5 if p.expo > .88 else .3))
		"mutant":
			x = -.5; if p.hp < p.max_hp and gauge > 1: var r := (2.4 if Kinds.has("regrowth") else 1.2); p.hp = minf(p.hp + r * d, p.max_hp); x = -2.0
		"occultist":
			x = -1.1; if gauge >= top(): gauge = 0; var due := p.max_hp * .33; p.hp = maxf(p.hp - due, 1.0); p.tint_hurt = 1.0; Game.tell("What you owed has been collected", "warn"); Sfx.play("bell_toll", p.chest()); Fx.burst(world(), p.chest(), "#c0a050", 24)
	if x > 0 and not G().get("fill", false): x *= Attire.mod("gauge") * (1.1 if Legend.on("strange", 35) else 1.0)
	gauge = clampf(gauge + x * d, 0, maxf(room_left(), 0)); shut = maxf(shut - d, 0); Kinds.kin().gauge[c] = gauge
	worn = {}; match c:
		"doll": worn.speed = 1.0 - .05 * maxf(top() - ceilf(gauge - .01), 0)
		"animatronic": if gauge < 1: worn.speed = .62
		"mutant": if gauge < 1: worn.speed = .88; worn.heal = .5
		"plush": if gauge < 1: worn.dmg = .6
		"cyborg": if shut > 0: worn.speed = .7; worn.noise = 1.8
func _soft() -> bool:
	for q: Array in p.level.seats + p.level.beds: if (q[0] as Vector3).distance_to(p.global_position) < 1.5: return true
	return false
func _physics_process(d: float) -> void:
	if p == null or p.level == null or not is_inside_tree(): return
	if _cls == "": refit()
	if p.big > 1.05 and p.zone != _room: _dress() # as big as this room will take
	_room = p.zone
	for k: String in cd: cd[k] = maxf(cd[k] - d, 0)
	_tick_gauge(d); _ht += d; if _ht > .2: _ht = 0; hist.append([p.global_position, p.hp, p.yaw]); if hist.size() > 42: hist.pop_front()
	if p.dead: if on.size() or pals.size(): clear()
	if p.dead: return
	_hold(d); _mine(d); _theirs(d); _places(d); _tracks(d)
	for q: Pal in pals.duplicate(): if not is_instance_valid(q) or q.is_queued_for_deletion(): pals.erase(q)
	if card.size(): card.t -= d; if card.t <= 0: if is_instance_valid(card.n): card.n.queue_free()
	if card.size() and card.t <= 0: card = {}
	if link.size(): link.t -= d; if link.t <= 0 or not is_instance_valid(link.f) or link.f.dead: link = {}
	if rode.size(): rode.t -= d; if is_instance_valid(rode.f): rode.f.global_position = p.global_position
	if rode.size() and (rode.t <= 0 or p.state == "attack"): _step_out()
	if haunt.size(): _haunting(d)
func _hold(d: float) -> void:
	if hold.is_empty(): return
	hold.t += d; var a: Ability = hold.a; if p.state in ["stagger", "hit"]: drop(); return
	if a.mode == "charged": if hold.t >= a.time and a.id == "talk": let_go()
	if hold.is_empty() or a.mode != "sustained": return
	pay(a.cost * d); if hold.t >= a.time or (not afford(a.cost * d) and not flag("cool")) or shut > 0: var b := a; hold = {}; _end_hold(b); return
	if chant.size(): chant.t += d; if int(chant.t) > chant.n - 1 and chant.n < (8 if chant.twice else 4): _verse(chant.n); chant.n += 1
func _mine(d: float) -> void:
	for k: String in on.keys():
		if not on.has(k): continue
		var q: Dictionary = on[k]; var a: Dictionary = q.a; if a.get("t", 0) is float or a.get("t", 0) is int: if float(a.get("t", 0)) < 900 or hold.is_empty(): q.t -= d if float(a.get("t", 0)) < 900 or q.has("told") else 0.0
		if q.get("ab") and q.ab.mode in ["toggle", "form"] and float(a.t) >= 900 and not G().get("whole", false): pay(q.ab.cost * d); if not afford(.1) and not q.has("told"): end(k); Game.tell("Out of " + str(G().n).to_lower(), "warn"); continue
		if a.has("near"): on_them(a.near.fx, near(p.global_position, a.near.r))
		if a.has("heal"): p.hp = minf(p.hp + float(a.heal) * d, p.max_hp)
		if a.has("beam"): on_them(a.beam.fx, L.foes(a.beam.reach).filter(func(f: NPC) -> bool: return rad_to_deg(_look().angle_to(Vector3(f.global_position.x - p.global_position.x, 0, f.global_position.z - p.global_position.z))) < a.beam.arc and p.clear_to(f.chest()) and rad_to_deg(f.fwd().angle_to(p.global_position - f.global_position)) < 95))
		if a.has("saw"):
			q.tick -= d; if p.model.clip != "aim": p.model.play("aim")
			if q.tick <= 0: q.tick = a.saw.every; var F := L.foes(a.saw.reach + .3).filter(func(f: NPC) -> bool: return rad_to_deg(p.fwd().angle_to(f.global_position - p.global_position)) < a.saw.arc); on_them(a.saw.fx, F); Game.make_noise(p.global_position, a.saw.noise, "fight", p); Sfx.play("breaker", p.chest(), -8, 1.6); if F.size(): Fx.burst(world(), F[0].chest(), "#e0a060", 8); p.shake = maxf(p.shake, .25)
		if a.has("stomp"): var sp := Vector2(p.velocity.x, p.velocity.z).length(); q.tick += sp * d; if q.tick > 1.6: q.tick = 0; on_them(a.stomp.fx, near(p.global_position, a.stomp.r)); p.shake = maxf(p.shake, .45); Sfx.play("step_bell_1", p.global_position)
		if k == "pose" and p.stick().length() > .3: end(k); continue
		if "still" in a.get("flags", []) and q.get("clip", "") != "" and p.model.clip == "": p.model.play(q.clip)
		if "dark" in a.get("flags", []) and LightField.exposure(p.global_position + Vector3.UP * .3, p.zone) > 1.05: end(k); Game.tell("Too bright", "warn"); continue
		if q.t <= 0: end(k)
	if flag("slip"): _under_door()
func _under_door() -> void:
	var v := p.stick(); if v.length() < .3: return
	var w := Vector3(v.x, 0, v.y).rotated(Vector3.UP, p.yaw).normalized()
	for q: Door in p.level.doors.values():
		if q.is_open() or q.center().distance_to(p.global_position + Vector3.UP) > .95 or w.dot((q.center() - p.global_position - Vector3.UP).normalized()) < .2: continue
		var n := (Vector3.RIGHT if q.axis_x else Vector3.BACK).rotated(Vector3.UP, q.yaw0); if n.dot(w) < 0: n = -n
		var c := q.center() - Vector3.UP; var y := p._down(c + n * .6, c.y); var at := Vector3(c.x + n.x * .6, y + .04, c.z + n.z * .6); if is_nan(y) or not p._fits(at, .45, .18): continue
		if q.locked and not (Game.s.town.get("been", {}) as Dictionary).has(p.level.zone_at(at)): Game.tell("Something is blocking the gap", "warn"); return
		p.place(at, p.yaw); Sfx.play("cloth", at); return
func _over(q: Dictionary, quick := false) -> void:
	if not is_instance_valid(q.f): return
	var f: NPC = q.f; match q.k:
		"eye": if is_instance_valid(q.n): q.n.queue_free()
		"slow": f.slow = 1.0
		"fear": if not f.dead and f.mind == "flee": f.set_mind("search" if f.hostile else "routine"); f.goal = f.global_position; f.susp = .3
		"sleep":
			if not f.dead and f.state == "held": f.set_state("move"); f.model.stop()
			if q.get("forget", false): f.susp = 0; f.set_mind("routine")
		"lift":
			f.velocity.y = -9.0; if not quick and not f.dead: f.receive({dmg = float(q.dmg), post = 60.0, from = p, kind = "power"}); landed(f, 0); Fx.burst(world(), f.global_position, "#b0a898", 14); Sfx.play("stagger", f.global_position)
		"gone":
			f.visible = true; f.frozen = false; f.collision_layer = 8; if quick: return
			if float(q.far) > 0: var at := _far(f.global_position, q.far); if at != Vector3.INF: f.global_position = at
			Fx.burst(world(), f.chest(), "#a0f0e0", 24); f.susp = 0; f.sees = false; f.seen_t = 9; f.set_mind("routine"); f.say(["...what time is it?", "I had a sandwich.", "There was a light."][randi() % 3]); f.receive({dmg = float(q.dmg), post = 0.0, from = null, kind = "power"}); if not f.dead: f.susp = 0; f.set_mind("routine")
		"brawl": if not f.dead and f.state in ["held", "attack"]: f.set_state("move"); f.model.stop()
		"leave": if not f.dead and not quick: Fx.burst(world(), f.chest(), "#c0a050", 10); f.dead = true; f.visible = false; f.set_meta("spent", true); f.remove_from_group("foe"); f.collision_layer = 0; f.died.emit(f)
func _theirs(d: float) -> void:
	for q: Dictionary in aff.duplicate():
		q.t -= d; if not is_instance_valid(q.f): aff.erase(q); continue
		var f: NPC = q.f; if q.t <= 0 or f.dead: aff.erase(q); _over(q, f.dead); continue
		match q.k:
			"slow": f.slow = minf(f.slow, q.x)
			"fear":
				if f.state == "move": if f.mind != "flee" or f.mt > 7: f.set_mind("flee"); f.mt = 0; f.goal = _far(f.global_position + (f.global_position - p.global_position).normalized() * 6, 6.0); f.repath = 0; if f.goal == Vector3.INF: f.goal = f.global_position
			"leave": if f.state == "move": if f.mind != "flee" or f.mt > 7: f.set_mind("flee"); f.mt = 0; f.goal = _far(f.global_position, 26.0); f.repath = 0; if f.goal == Vector3.INF: f.goal = f.home
			"shove": _shift(f, q.v * d); if f.state == "move": f.velocity = Vector3.ZERO
			"sleep": if f.state != "held": _stand(f, q.t, "down")
			"lift":
				if f.state != "held": _stand(f, q.t + .2, "hit_f")
				f.velocity.y = clampf((float(q.y) - f.global_position.y) * 5.0, -4.0, 6.0); if q.get("follow", false): var at := W._aimed(14.0); var v := at - f.global_position; v.y = 0; _shift(f, v.limit_length(5.0) * d)
			"brawl":
				if not is_instance_valid(q.with) or q.with.dead: q.t = 0; continue
				if f.state in ["stagger", "hit"]: continue
				if f.state != "held": _stand(f, q.t, "")
				f.held_t = f.st + .3; var v: Vector3 = q.with.global_position - f.global_position; v.y = 0; f.facing = atan2(-v.x, -v.z); f.model.rotation.y = f.facing; f.sees = false; if v.length() > 1.3: f.move_and_collide(v.normalized() * 3.4 * d); f.model.speed = 3.4; continue
				f.model.speed = 0; q.n -= d; if q.n <= 0: q.n = 1.1; f.model.play(["light1", "light2"][randi() % 2], .8); q.with.hp = maxf(q.with.hp - float(q.dmg), 0.5); q.with.posture_hit(9, false); Sfx.play("hit", q.with.chest(), -4); Fx.burst(world(), q.with.chest(), "#e8c890", 6); if q.with.hp <= .5: q.with.receive({dmg = 5.0, post = 0.0, from = null, kind = "power"})
	# blindness is asked about by NPC._sight through blind()
func blind(f: NPC) -> bool: return suffers(f, "blind").size() > 0 or suffers(f, "sleep").size() > 0
func _places(d: float) -> void:
	for q: Array in walls.duplicate(): q[1] -= d; if q[1] <= 0: walls.erase(q); if is_instance_valid(q[0]): Fx.burst(world(), q[0].global_position + Vector3.UP, "#d8c8e0", 24); q[0].queue_free()
	for z: Dictionary in zones.duplicate():
		z.t -= d; if not is_instance_valid(z.n): zones.erase(z); continue
		var a: Dictionary = z.a; if z.get("carry", false): z.n.global_position = p.global_position; if z.t <= 0: z.n.queue_free(); zones.erase(z)
		if z.get("carry", false): continue
		if a.get("follow", false): var to := W._aimed(26.0); z.n.global_position = z.n.global_position.move_toward(to, 7.0 * d); if z.has("top"): z.top.rotation.y += d * 2
		var at: Vector3 = z.n.global_position; var F := near(at, z.r)
		if a.has("mine") and _in(z, p.global_position): p.hp = minf(p.hp + float(a.mine.get("heal", 0.0)) * d, p.max_hp)
		if a.has("suck"): for f: NPC in near(at, float(z.r) + .8): if not stiff(f): _stand(f, .3, "") if f.state != "held" else null; f.held_t = f.st + .3; var v := at - f.global_position; v.y = 0; if v.length() > .5: f.move_and_collide(v.normalized() * float(a.suck) * d)
		if a.get("wall", false): for f: NPC in near(at, float(z.r) + .35): if not stiff(f): var v := f.global_position - at; v.y = 0; f.move_and_collide((v.normalized() if v.length() > .05 else Vector3.RIGHT) * 5.0 * d); if f.state == "attack": f.set_state("move"); f.model.stop()
		if a.has("tea"): _tea(z, a, at)
		if a.has("fx"):
			z.tick -= d
			if z.tick <= 0:
				z.tick = a.get("every", .25); var before := _sum(F); on_them(_scaled(a.fx, z.tick), F, at)
				if a.has("drink"): var got := before - _sum(F); p.hp = minf(p.hp + got * float(a.drink), p.max_hp); gain(got)
		if z.t <= 0:
			if a.has("end"): on_them(a.end, near(at, z.r), at)
			Fx.burst(world(), at + Vector3.UP * .2, a.get("col", "#ffffff"), 14); z.n.queue_free(); zones.erase(z)
func _sum(F: Array) -> float:
	var x := 0.0; for f: Variant in F: if is_instance_valid(f): x += f.hp
	return x
func _scaled(fx: Array, every: float) -> Array: # `lean` is by the second, and a zone only ticks now and then
	var out := []
	for e: Dictionary in fx:
		var o := e.duplicate(); if e.op == "lean": o.x = float(e.x) * every / get_physics_process_delta_time()
		out.append(o)
	return out
func _tea(z: Dictionary, a: Dictionary, at: Vector3) -> void:
	for f: NPC in near(at, a.call):
		var k := f.get_instance_id(); if stiff(f) or z.who.has(k) or f.mind in ["chase", "fight"] or f.state != "move": continue
		if f.global_position.distance_to(at) > 1.35:
			if f.mind != "search" or f.goal.distance_to(at) > .5: f.set_mind("search"); f.goal = at; f.repath = 0; f.susp = .3
		else: z.who[k] = 1; _stand(f, a.tea, "sit"); f.turn_to(f.look_yaw(at), 1.0, 99); f.susp = 0; Sfx.play("pins", at, -10, 2.0); if a.has("after"): on_them(a.after, [f])
func haunt_end() -> void:
	if haunt.is_empty(): return
	for q: Door in haunt.doors: if is_instance_valid(q): q.locked = false
	haunt = {}
func _haunting(d: float) -> void:
	haunt.t -= d; haunt.tick -= d; var a: Dictionary = haunt.a; if a.has("heal"): p.hp = minf(p.hp + float(a.heal) * d, p.max_hp)
	if haunt.tick <= 0:
		haunt.tick = a.every; var F := get_tree().get_nodes_in_group("foe").filter(func(f: NPC) -> bool: return not f.dead and (f.zone as String).begins_with(haunt.zone + "_")); var fresh := F.filter(func(f: NPC) -> bool: return f.state != "held"); if fresh.size(): F = fresh
		if F.size(): var f: NPC = F[randi() % F.size()]; on_them([{op = "hold", t = a.hold, clip = "hushed"}, {op = "hurt", dmg = a.dmg, post = 25}], [f]); Fx.ring(world(), f.global_position, "#a0b0d8", 1.6); Sfx.play("die_watch", f.chest(), -4)
	if haunt.t <= 0 or p.zone.get_slice("_", 0) != haunt.zone: haunt_end()
## footprints: where people have just been
func _tracks(d: float) -> void:
	var a := Book.ab("tracks") if "tracks" in Book.slots() else null
	for q: Array in trail.duplicate(): q[1] -= d; if q[1] <= 0 or a == null: trail.erase(q); if is_instance_valid(q[0]): q[0].queue_free()
	if a == null: return
	_tt -= d; if _tt > 0: return
	_tt = .45; var r: float = a.effects[0].args.r; for f: NPC in get_tree().get_nodes_in_group("foe") + get_tree().get_nodes_in_group("res"):
		if f.dead or f.model.speed < .2 or f.global_position.distance_to(p.global_position) > r or trail.size() > 90: continue
		if f.is_in_group("foe"): f.set_meta("tracked", true)
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.13, .3); m.mesh = q; var mt := Fx._mat("#ff7050" if f.is_in_group("foe") else "#80b0a0", .8).duplicate() as StandardMaterial3D; mt.no_depth_test = true; m.material_override = mt; world().add_child(m); var s := .1 if int(f.get_meta("foot", 0)) % 2 else -.1; f.set_meta("foot", int(f.get_meta("foot", 0)) + 1); m.global_position = f.global_position + Vector3(0, .04, 0) + f.fwd().cross(Vector3.UP) * s; m.rotation = Vector3(-PI / 2, f.facing, 0); trail.append([m, 6.0])
func _exit_tree() -> void: haunt_end()
