class_name NPC
extends Fighter
## Everyone who is not Kit. Residents follow routines and remember; altered tenants perceive, search, fight.
## Senses are honest: light on the player, distance, angle, walls, doors and noise all count, and every state is legible from behaviour.
signal spotted(n: NPC)
signal talked(n: NPC)
const KIND := {
	res = {hp = 40, post = 30, walk = 1.15, run = 3.6, atk = []},
	foot = {hp = 58, post = 44, walk = 1.3, run = 3.8, sight = 13.0, human = true, guard = .45, w = "w_ruler", atk = [{clip = "light1", t0 = .24, t1 = .36, rate = .6, rng = 1.9, arc = 60, dmg = 10, post = 14, near = 0.0, far = 1.9, step = 2.4}, {clip = "heavy", t0 = .5, t1 = .64, rate = .85, rng = 1.9, arc = 50, dmg = 19, post = 30, heavy = true, near = 0.0, far = 1.8, cd = 4.0}]},
	keep = {hp = 50, post = 34, walk = 1.2, run = 3.4, sight = 17.0, human = true, guard = .1, keep = 6.5, w = "w_nailer", atk = [{clip = "shoot", t0 = .5, t1 = .54, rate = .5, rng = 0.0, arc = 0, dmg = 13, post = 12, near = 2.6, far = 13.0, shot = true, cd = 2.0}, {clip = "light1", t0 = .24, t1 = .36, rate = .7, rng = 1.5, arc = 60, dmg = 8, post = 12, near = 0.0, far = 1.5}]},
	rival = {hp = 120, post = 70, walk = 1.3, run = 4.2, sight = 20.0, human = true, guard = .4, w = "", atk = [{clip = "light1", t0 = .24, t1 = .36, rate = .8, rng = 1.9, arc = 60, dmg = 11, post = 14, near = 0.0, far = 1.9, step = 2.6}, {clip = "light2", t0 = .24, t1 = .36, rate = .75, rng = 1.9, arc = 65, dmg = 12, post = 16, near = 0.0, far = 1.9, step = 2.2}, {clip = "heavy", t0 = .5, t1 = .64, rate = .9, rng = 2.0, arc = 55, dmg = 20, post = 34, heavy = true, near = 0.0, far = 2.0, cd = 3.5}, {clip = "throw", t0 = .4, t1 = .5, rate = .8, rng = 0.0, arc = 0, dmg = 0, post = 0, near = 2.4, far = 11.0, trick = true, cd = 5.5}]},
	coat = {hp = 78, post = 52, walk = 1.0, run = 3.1, sight = 13.0, atk = [{clip = "coat_swing", t0 = .6, t1 = .72, rng = 2.1, arc = 70, dmg = 17, post = 24, near = 0.0, far = 2.2}, {clip = "coat_slam", t0 = .74, t1 = .86, rng = 1.9, arc = 45, dmg = 27, post = 40, heavy = true, near = 0.0, far = 1.9}]},
	pin = {hp = 44, post = 34, walk = 1.5, run = 3.9, sight = 11.0, atk = [{clip = "pin_jab", t0 = .42, t1 = .54, rng = 1.5, arc = 50, dmg = 13, post = 16, near = 0.0, far = 1.6, step = 4.0}]},
	watch = {hp = 34, post = 24, walk = .9, run = 2.2, sight = 24.0, atk = [{clip = "pin_jab", t0 = .42, t1 = .54, rng = 1.4, arc = 50, dmg = 9, post = 10, near = 0.0, far = 1.4, step = 2.0}]},
	alma = {hp = 230, post = 120, walk = 1.0, run = 2.7, sight = 14.0, atk = [{clip = "bell_sweep", t0 = .8, t1 = .94, rng = 2.9, arc = 85, dmg = 22, post = 30, near = 0.0, far = 3.0}, {clip = "bell_toll", t0 = .98, t1 = 1.08, rng = 4.6, arc = 180, dmg = 26, post = 40, unblock = true, heavy = true, near = 0.0, far = 3.6, cd = 7.0}, {clip = "bell_roll", t0 = .8, t1 = .84, rng = 0.0, arc = 0, dmg = 20, post = 24, near = 4.2, far = 16.0, ball = true, cd = 3.2}]}}
static var token := 0.0
var slow := 1.0
var bed_side := 0.0; var kind := "res"; var id := ""; var title := ""; var hostile := false; var cfg := {}; var level: Level; var mind := "routine"; var mt := 0.0; var susp := 0.0; var goal := Vector3.INF; var path := PackedVector3Array(); var pi_ := 0; var repath := 0.0; var routine: Array = []; var ri := 0; var rt := 0.0; var last_seen := Vector3.ZERO; var seen_t := 99.0; var talk_label := ""; var on_talk := Callable(); var on_white := Callable(); var cool := {}; var strafe := 1.0; var held_t := 0.0; var guard_zone: Array = []; var home := Vector3.ZERO; var home_yaw := 0.0; var sees := false; var speech := ""; var speech_t := 0.0; var stuck := 0.0; var phase := 1; var shell := 0.0; var frozen := false; var alarm := false; var calm_group := ""; var bark_cd := 0.0; var witness_cd := 0.0; var think := randf() * .1; var scripted := false; var pers := 0; var squad := ""; var seat: Array = []; var retreats := 1; var duel := false; var trick := ""; var guard_t := 0.0; var phone_t := -1.0; var ally := false
func make(k: String, i: String, r: Dictionary, p: Vector3, y: float, l: Level) -> NPC:
	kind = k; id = i; title = r.get("name", i); cfg = KIND[k]; level = l; hostile = k != "res"; hp = cfg.hp; max_hp = hp; max_posture = cfg.post; collision_layer = 8; collision_mask = 1; if k == "alma": shell = 100; radius = .4
	model.can_far = true; model.set_recipe(r); position = p; facing = y; home = p; home_yaw = y; model.rotation.y = y; model.step_rate = 15 if k == "res" else 24; if cfg.get("w", "") != "": model.set_held(cfg.w)
	add_to_group("foe" if hostile else "res")
	return self
func _ready() -> void:
	Game.noise.connect(_hear); model.footstep.connect(func(s: float) -> void: Sfx.play("step_" + ("bell" if kind == "alma" else "wood" if zone != "out" else "asphalt"), global_position, -14 + s * 6)); struck.connect(_struck)
func pl() -> Player: return Game.player
func say(t: String, dur := 2.6) -> void:
	if bark_cd > 0 and dur < 3: return
	bark_cd = 4.0; model.talking = 1.0; speech_t = dur; Sfx.voice(id, t, global_position)
	if pl() and global_position.distance_to(pl().global_position) < 14: Game.said.emit(title, t, dur)
func set_mind(m: String) -> void:
	if mind == m: return
	mind = m; mt = 0; if m != "routine": model.set_base("")
func _physics_process(d: float) -> void:
	if not Clockwork.on: _tick(d); return
	var u := Time.get_ticks_usec(); _tick(d); Clockwork.add("npc_lite" if lite else "npc_full", u)
func _tick(d: float) -> void:
	tick(d); mt += d; bark_cd -= d; witness_cd -= d; speech_t -= d; if speech_t <= 0: model.talking = 0
	if lite and not dead and not frozen and mind == "routine" and state == "move" and not scripted and seat.is_empty(): _glide(d); return # before the every-sixth-frame rule below: they have places to be
	var p = pl(); if p == null: return
	var far := global_position.distance_to(p.global_position); var tick_ok := far < 26 or (Engine.get_physics_frames() + get_instance_id()) % 6 == 0; visible = visible
	if dead: gravity(d); velocity.x = move_toward(velocity.x, 0, d * 8); velocity.z = move_toward(velocity.z, 0, d * 8); if not is_on_floor(): move_and_slide()
	if dead or not tick_ok: return
	if frozen: model.speed = 0; return
	if seat.size() and (mind != "routine" or state != "move" or scripted): stand()
	if seat.size(): _routine(d); return
	zone = level.zone_at(global_position); model.zone = zone; think -= d
	if think <= 0: think = .1; _sense(.1)
	for k: String in cool: cool[k] -= d
	if has_meta("bleed"):
		var bl: float = get_meta("bleed") - d * 2.3; hp = maxf(hp - d * 2.3, 1.0); set_meta("bleed", bl)
		if bl <= 0: remove_meta("bleed")
	if has_meta("wet"):
		set_meta("wet", float(get_meta("wet")) - d); if get_meta("wet") <= 0: remove_meta("wet")
	var want := Vector3.ZERO
	match state:
		"attack": _attacking(d); want = Vector3.ZERO if state != "attack" or st * atk.get("rate", 1.0) < atk.t0 - .06 or st > atk.t1 else fwd() * atk.get("step", 1.2)
		"hit": want = -fwd() * (1.8 if st < .12 else 0.0); if st > .34: set_state("move")
		"stagger": if st > float(atk.get("dur", 1.4)): set_state("move"); atk = {}
		"held": model.lean = sin(st * 40) * .15; if st > held_t: set_state("move"); model.lean = 0; model.stop()
		"parry", "blockhit": set_state("move")
		"move": want = _mind(d) * slow * (.5 if has_meta("wet") else 1.0)
	velocity.x = move_toward(velocity.x, want.x, 18 * d); velocity.z = move_toward(velocity.z, want.z, 18 * d); gravity(d)
	if want.length() > .05 or velocity.length() > .6 or not is_on_floor(): move_and_slide(); step_up(want, d); _doors()
	if hostile and pl() and seat.is_empty(): # elbow room: two bodies never share a spot
		var gap := global_position - pl().global_position; if absf(gap.y) < 1.2: gap.y = 0; if gap.length() < .68: move_and_collide((gap.normalized() if gap.length() > .01 else -fwd()) * minf(.68 - gap.length(), 2.5 * d))
	var hv := Vector2(velocity.x, velocity.z).length(); model.speed = hv if want.length() > .05 or state != "move" else 0.0; var lv := velocity.rotated(Vector3.UP, -facing); model.move = Vector2(lv.x, -lv.z)
# ---- senses
func disguised() -> bool: return Game.s.equip == "leaguecoat" and level.zone_at(pl().global_position).begins_with("j_") and calm_group == "league"
func _sense(d: float) -> void:
	var p = pl(); sees = false; seen_t += d
	if not hostile:
		if witness_cd <= 0 and p.state in ["attack", "charge"] and not p.dead and _sight(p, 13.0, 70): witness_cd = 12; Game.witness(title, "fighting"); say(["Oh. Oh no.", "I didn't see that. I did, though.", "Not on this street."][randi() % 3])
		return
	if state == "held" or scripted: return
	var rng: float = lerpf(3.2, cfg.sight, p.expo); var cone := 62.0 if mind == "routine" else 100.0; var tgt: Node3D = null
	if not p.dead and p.control and not p.laws.own.unseen() and not p.laws.pw.unseen() and global_position.distance_to(p.global_position) < p.laws.pw.looks_like() and _sight(p, rng, cone): tgt = p
	for e: Node in get_tree().get_nodes_in_group("echo"): if _sight(e, 13.0, 100) and (tgt == null or e.global_position.distance_to(global_position) < p.global_position.distance_to(global_position)): tgt = e
	if tgt:
		var q := tgt.global_position.distance_to(global_position); var gain = ((1.0 - q / (rng + 2.0)) * 2.6 + .25) * (Kinds.m("susp") * (.7 if Legend.on("mystery", 60) else 1.0) if tgt == p else 1.0)
		if tgt == p and p.laws.own.passing() and not p.state in ["attack", "charge"]: gain = 0
		if tgt == p and disguised(): gain *= 0.0 if not (p.state in ["attack", "charge"] or (p.zone in ["j_off", "j_pins", "j_serv"] and q < 7)) else .8; if p.state in ["attack", "charge"]: gain = 3
		if tgt == p and mind in ["chase", "fight"] and not p.laws.own.passing(): gain = 5
		susp = minf(susp + gain * d, 1.0); if gain > 0: last_seen = tgt.global_position; sees = tgt == p; seen_t = 0
		if susp >= 1.0 and mind != "chase": _alert(tgt)
		elif susp > .35 and mind == "routine": set_mind("look"); last_seen = tgt.global_position; bark("notice")
	else: susp = maxf(susp - d * (.09 if mind != "routine" else .22), 0.0)
func _sight(t: Node3D, rng: float, cone: float) -> bool:
	if pl() and (pl().laws.pw.blind(self) or t == pl() and pl().moves.hid.size() > 0): return false
	var v := t.global_position - global_position; if v.length() > rng or absf(v.y) > 3.2: return false
	v.y = 0; if v.length() > 1.1 and rad_to_deg(fwd().angle_to(v)) > cone: return false
	return clear_to(t.chest()) or (t is Player and clear_to(t.eye()))
func _hear(at: Vector3, r: float, k: String, who: Node) -> void:
	if dead or who == self or scripted or state == "held" or frozen: return
	var q := at.distance_to(global_position); if q > r * 1.6: return
	var eff := r; if zone != level.zone_at(at) and not clear_to(at + Vector3.UP * .5): eff *= .55
	if q > eff: return
	if not hostile: if k == "coin" and mind == "routine" and not talk_label == "": set_mind("look"); last_seen = at
	if not hostile: return
	if mind in ["chase", "fight"]: return
	if disguised() and k in ["step", "echo"]: return
	var add: float = {coin = .5, tone = .6, fight = .8, fork = .7, echo = .45, step = .32, swing = .3, alarm = 1.0}.get(k, .3); if k == "step": add *= clampf(r / 6.0, .6, 2.2)
	susp = minf(susp + add * (1.2 - q / eff), .97 if k != "alarm" else 1.0); last_seen = at
	if susp > .3 or k in ["coin", "tone", "alarm"]: set_mind("search"); goal = at; repath = 0; bark("hear")
func _alert(t: Node3D) -> void:
	set_mind("chase"); last_seen = t.global_position; alarm = true; bark("alert"); Sfx.play("alert", global_position); spotted.emit(self); if t is Player: Game.s.flags.spotted = true
	if squad != "": for n: NPC in get_tree().get_nodes_in_group("foe"): if n != self and n.squad == squad and not n.dead and n.global_position.distance_to(global_position) < 16 and n.mind != "chase": n.last_seen = last_seen; n.susp = .9; n.goal = _near(last_seen, 3); n.repath = 0; n.set_mind("search") # told, not psychic: they come to look
	if kind == "watch" or kind == "pin": Game.make_noise(global_position, 16.0 if kind == "watch" else 8.0, "alarm", self)
func bark(k: String) -> void:
	var L := {foot = {notice = ["Was that the door?", "Sir? The guests are this way."], hear = ["One moment. There is someone on the stairs.", "Something fell. Something was dropped."], alert = ["Uninvited! In here!", "You are not on the list!"], lost = ["They have gone to powder their nose.", "Nothing. Back to the soup."]}, keep = {notice = ["Fox?"], hear = ["That was no fox."], alert = ["Got them! By me, by me!"], lost = ["Fox."]}, rival = {notice = ["There you are."], hear = ["I heard that."], alert = ["Well, then."], lost = ["Rude."]}, coat = {notice = ["Is that the coat stand?", "Hello? I'm home. I'm already home."], hear = ["That's my floorboard.", "Who paid?"], alert = ["You're not on the lease!", "Take your arms out of my sleeves!"], lost = ["Must have been me.", "Vacant. Good."]}, pin = {notice = ["Lane?"], hear = ["Set. Set."], alert = ["FOUL! FOUL!"], lost = ["Reset."]}, watch = {notice = ["I see a shape."], hear = ["Something under the street light."], alert = ["HERE! IT'S HERE! WRITE IT DOWN!"], lost = ["It wasn't wearing a face I know."]}, alma = {notice = ["Shoes. You need shoes."], hear = ["Is that Thursday?"], alert = ["THE LANES ARE CLOSED UNTIL THEY COME BACK."], lost = ["They'll be back. They signed in."]}}
	if L.has(kind): var a: Array = L[kind][k]; say(a[randi() % a.size()])
# ---- mind
func _mind(d: float) -> Vector3:
	match mind:
		"routine": return _routine(d)
		"look":
			turn_to(look_yaw(last_seen), d, 5); if mt > 1.6: set_mind("search" if susp > .3 and hostile else "routine"); goal = last_seen; repath = 0
			return Vector3.ZERO
		"search":
			if not hostile: set_mind("routine")
			if goal.distance_to(global_position) > 1.1 and mt < 14: return go(goal, cfg.walk * 1.35, d)
			facing += sin(mt * 1.4) * d * 1.5; model.rotation.y = facing; rt += d
			if rt > 3.4:
				rt = 0
				if susp < .25 or mt > 16: set_mind("routine"); bark("lost")
				else: goal = _near(last_seen, 4.0); repath = 0
			return Vector3.ZERO
		"chase", "fight": return _fight(d)
		"flee": if goal.distance_to(global_position) < 1.2 or mt > 9: set_mind("routine"); return Vector3.ZERO
	return go(goal, cfg.run, d) if mind == "flee" else Vector3.ZERO
## Where the town has sent them: a line of points to follow before settling to whatever they came to do. lite: too far off to need feet.
var leg := PackedVector3Array(); var lk := 0; var pace := 1.15; var lite := false: set = _lite; var _gy := 0.0; var _gt := 0.0; var on_step := Callable()
func _lite(on: bool) -> void:
	if lite == on: return
	lite = on; collision_layer = 0 if on or seat.size() else 8; _gy = global_position.y
	if not on: velocity = Vector3.ZERO; repath = 0; path = PackedVector3Array(); if seat.is_empty(): global_position.y += .04
func _glide(d: float) -> void:
	zone = level.zone_at(global_position); model.zone = zone; var to := Vector3.INF
	while lk < leg.size() and Vector2(leg[lk].x - global_position.x, leg[lk].z - global_position.z).length() < .3: lk += 1
	if lk < leg.size(): to = leg[lk]
	elif routine.size(): leg.clear(); var r: Dictionary = routine[ri % routine.size()]; if not r.get("_at", false) and Vector2(r.p.x - global_position.x, r.p.z - global_position.z).length() > .3: to = r.p
	if to == Vector3.INF: model.speed = 0; velocity = Vector3.ZERO; _routine(d); return
	var v := to - global_position; v.y = 0; v = v.normalized() * pace; velocity = v; turn_to(atan2(-v.x, -v.z), d, 7); model.set_base(""); model.speed = pace; model.move = Vector2(0, 1); _gt -= d
	if _gt <= 0: _gt = .2; var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * .8, global_position + Vector3.DOWN * 1.4, 1)); _gy = h.position.y if h.size() else to.y; _doors()
	global_position += v * d; global_position.y = move_toward(global_position.y, _gy, d * 2.2)
func _routine(d: float) -> Vector3:
	if leg.size():
		while lk < leg.size() and Vector2(leg[lk].x - global_position.x, leg[lk].z - global_position.z).length() < .75: lk += 1
		if lk < leg.size(): model.set_base(""); return go(leg[lk], pace, d)
		leg.clear()
	if routine.is_empty():
		if home.distance_to(global_position) > .5: return go(home, cfg.walk, d)
		turn_to(home_yaw, d, 4); return Vector3.ZERO
	var r: Dictionary = routine[ri % routine.size()]; var p: Vector3 = r.p
	if Vector2(p.x - global_position.x, p.z - global_position.z).length() > .45 and not r.get("_at", false): model.set_base(""); return go(p, pace if r.has("local") else cfg.walk, d)
	if not r.get("_at", false) and r.get("clip", "") in ["sit", "bed"] and seat.is_empty(): _sit(r)
	r._at = true; rt += d; if r.has("yaw") and seat.is_empty(): turn_to(r.yaw, d, 5)
	if seat.is_empty(): model.set_base(r.get("clip", "") if not r.get("clip", "") in ["sit", "bed"] else "")
	if rt > r.get("dur", 6.0) and routine.size() > 1: stand()
	if rt > r.get("dur", 6.0) and routine.size() > 1: rt = 0; r._at = false; ri += 1; model.set_base("")
	return Vector3.ZERO
## Take the nearest real chair or bed to where the day says to be. The way back up is where they stood.
func _sit(r: Dictionary) -> void:
	var L: Array = level.seats if r.clip == "sit" else level.beds; var best := 2.3; var hit := []
	var down := {}; for n: NPC in get_tree().get_nodes_in_group("res"): if n != self and n.seat.size(): var c := (n.seat[0] as Vector3).snappedf(.05); down[c] = down.get(c, []) + [n]
	for q: Array in L:
		var v: Vector3 = q[0] - global_position; if absf(v.y) < .8 and Vector2(v.x, v.z).length() < best and q[2] == level.zone_at(global_position) and down.get((q[0] as Vector3).snappedf(.05), []).size() < (2 if r.clip == "bed" else 1): best = Vector2(v.x, v.z).length(); hit = q
	if hit.is_empty(): return
	var mates: Array = down.get((hit[0] as Vector3).snappedf(.05), [])
	var side: float = -.33; if mates.size() and mates[0].model.position.length() > 0 and mates[0].bed_side < 0: side = .33
	bed_side = side
	seat = hit + [global_position]; velocity = Vector3.ZERO; model.speed = 0; collision_layer = 0
	if r.clip == "sit": facing = float(hit[1]) + SIT_YAW; global_position = hit[0] + Vector3(0, float(hit[3]) - .44, 0) + sit_off(facing); model.rotation.y = facing; model.set_base("sit")
	else: global_position = hit[0] + Vector3(0, LIE_H, 0); model.set_base(""); lie(model, hit[1], hit[3], side); model.sh.visible = false
const SIT_YAW := 0.0
const LIE_H := .55
static func sit_off(yaw: float) -> Vector3: return Vector3(0, 0, -.1).rotated(Vector3.UP, yaw)
static func lie(m: CharacterModel, yaw: float, bunk: bool, side: float) -> void: m.rotation = Vector3(PI / 2, yaw, 0); m.position = Vector3(0.0 if bunk else side, (.05 if side < 0 else 1.0) if bunk else 0.0, -.85).rotated(Vector3.UP, yaw)
func stand() -> void:
	if seat.is_empty(): return
	global_position = seat[-1]; seat = []; collision_layer = 8; model.position = Vector3.ZERO; model.rotation = Vector3(0, facing, 0); model.sh.visible = true; model.set_base("")
func _near(p: Vector3, r: float) -> Vector3: return NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, p + Vector3(randf_range(-r, r), 0, randf_range(-r, r)))
func go(to: Vector3, sp: float, d: float) -> Vector3:
	repath -= d
	if repath <= 0 or path.is_empty(): repath = .5; path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, to, true); pi_ = 1
	while pi_ < path.size() and Vector2(path[pi_].x - global_position.x, path[pi_].z - global_position.z).length() < .28: pi_ += 1
	if pi_ >= path.size(): return Vector3.ZERO
	var v := path[pi_] - global_position; v.y = 0; if v.length() < .02: return Vector3.ZERO
	v = v.normalized()
	for g: String in ["foe", "res"]: for o: Fighter in get_tree().get_nodes_in_group(g): if o != self and not o.dead: var q := global_position - o.global_position; q.y = 0; if q.length() < .75 and q.length() > .01: v += q.normalized() * (.75 - q.length()) * 1.4
	turn_to(atan2(-v.x, -v.z), d, 7); stuck = stuck + d if get_real_velocity().length() < sp * .2 else 0.0; if stuck > 1.2: stuck = 0; repath = 0; v = v.rotated(Vector3.UP, 1.2 * strafe); strafe = -strafe
	return v.limit_length(1.0) * sp
func _doors() -> void:
	for q: Door in level.doors.values():
		if absf(q.position.x - global_position.x) > 2 or absf(q.position.z - global_position.z) > 2 or absf(q.position.y - global_position.y) > .8: continue
		if q.center().distance_to(global_position + Vector3.UP) < 1.25: var v = q.center() - global_position; v.y = 0; if velocity.normalized().dot(v.normalized()) > .2 or absf(q.ang) > .4: q.locked = q.own; q.push(global_position)
func _fight(d: float) -> Vector3:
	var p = pl(); var v = p.global_position - global_position; v.y = 0; var q = v.length(); token -= d / maxi(1, get_tree().get_nodes_in_group("foe").size())
	if p.dead: set_mind("routine"); susp = 0; return Vector3.ZERO
	if not sees and seen_t > .8:
		if last_seen.distance_to(global_position) > 1.0 and seen_t < 9: return go(last_seen, cfg.run, d)
		if seen_t > 2.5: susp = .6; set_mind("search"); goal = _near(last_seen, 5); rt = 0; return Vector3.ZERO
	if sees: last_seen = p.global_position
	if guard_zone.size() and seen_t < 1 and not guard_zone.has(p.zone) and q > 4: if home.distance_to(global_position) > 8: susp = .4; set_mind("routine"); return Vector3.ZERO
	var best := {}
	for a: Dictionary in cfg.atk: if (trick != "" or not a.get("trick", false)) and q >= a.near and q <= a.far + (.35 if not a.get("ball", false) else 0.0) and cool.get(a.clip, 0.0) <= 0 and (best.is_empty() or randf() < .5): best = a
	turn_to(look_yaw(p.global_position), d, 6)
	if token <= 0 and not best.is_empty() and sees and mt > .5: token = 1.0 if kind != "alma" else (.9 if phase == 1 else .45); _start(best); return Vector3.ZERO
	if cfg.get("human", false): var hv := _human(d, p, v, q); if hv != Vector3.INF: return hv
	var stop: float = 1.7 if kind != "alma" else 2.3
	if q > stop + .5: return go(p.global_position, cfg.run if q > 3 else cfg.walk * 1.7, d)
	if fmod(mt, 3.1) < .02: strafe = -strafe if randf() < .6 else strafe
	var r = v.normalized().rotated(Vector3.UP, PI / 2) * strafe * .8; if q < stop - .5: r -= v.normalized()
	return r
## People fight like people: they cover up, spread out, shoot from where you are not, and go for help when it is going badly.
func _human(d: float, p: Player, v: Vector3, q: float) -> Vector3:
	guard_t -= d; blocking = guard_t > 0 and state == "move"; model.set_base("block" if blocking else "")
	if p.state == "attack" and q < 2.6 and guard_t < -.5 and p.st < .1: guard_t = .55 if randf() < cfg.get("guard", 0.0) else -.2
	if hp < max_hp * .35 and retreats > 0 and squad != "" and not duel:
		var mates := get_tree().get_nodes_in_group("foe").filter(func(n: NPC) -> bool: return n != self and n.squad == squad and not n.dead)
		if mates.size(): retreats -= 1; say("Take over! I need a minute!", 2.5); mates[0].hostile_wake(p.global_position); goal = _near(global_position - v.normalized() * 8, 2); set_mind("flee"); post_wait = 0; return Vector3.ZERO
	if cfg.has("keep"):
		if q < cfg.keep * .55: return go(_near(global_position - v.normalized() * 4, 1.0), cfg.walk * 1.7, d) if fmod(mt, 2.0) < 1.4 else Vector3.ZERO
		if q < cfg.keep * 1.4 and sees: return v.normalized().rotated(Vector3.UP, PI / 2) * strafe * .7
		return Vector3.INF
	if squad != "" and q < 7 and q > 2.3: # come round the side somebody else is not on
		var mates := get_tree().get_nodes_in_group("foe").filter(func(n: NPC) -> bool: return n.squad == squad and not n.dead and n.mind == "chase"); var i := mates.find(self); if i > 0: var at := p.global_position + (-v.normalized()).rotated(Vector3.UP, (1.5 if i % 2 else -1.5)) * 2.0; return go(at, cfg.run, d)
	return Vector3.INF
func _start(a: Dictionary) -> void:
	guard_t = 0; blocking = false
	if a.get("trick", false) and trick == "": return
	if has_meta("wet"): # one foot goes from under them as they swing
		remove_meta("wet"); _stagger(1.3); Fx.burst(get_parent(), global_position + Vector3.UP * .1, "#b0c8d8", 12); return
	var b := a.duplicate(); b.rate = float(a.get("rate", 1.0)) * (1.0 if phase == 1 else 1.18); b.rate *= 1.0 - .18 * Cfg.v.assist; begin_attack(b); cool[a.clip] = a.get("cd", 1.2); Sfx.play("tell_" + (kind if not cfg.get("human", false) else "coat"), chest(), -2 if not cfg.get("human", false) else -8)
func _attacking(d: float) -> void:
	var t: float = st * atk.rate; if t < atk.t0 * .72: turn_to(look_yaw(pl().global_position), d, 7)
	model.set_flash(Color(1, .72, .25, .35) if t > atk.t0 - .2 and t < atk.t0 - .08 else Color(0, 0, 0, 0)); if atk.get("unblock", false) and t > atk.t0 - .3 and t < atk.t0 - .06: model.set_flash(Color(.9, .1, .1, .45))
	if atk.get("ball", false):
		if t >= atk.t0 and not atk.get("swung", false): atk.swung = true; var b := Roller.new(); get_parent().add_child(b); b.go(global_position + fwd() * .9 + Vector3.UP * .16, fwd(), self, atk.dmg)
	elif atk.get("shot", false):
		if t >= atk.t0 and not atk.get("swung", false):
			atk.swung = true; var p := pl(); var to: Vector3 = p.chest() + Vector3(randf_range(-.25, .25), randf_range(-.1, .2), randf_range(-.25, .25)); Sfx.play("hit_1", chest(), 2, 1.7); Fx.bolt(get_parent(), model.hand_pos(), to, "#d8d0c0"); Game.make_noise(global_position, 12, "alarm", self); if clear_to(p.chest(), chest()) and p.global_position.distance_to(global_position) < 14 and rad_to_deg(fwd().angle_to(p.global_position - global_position)) < 25: p.receive({dmg = atk.dmg, post = atk.post, from = self, kind = "shot"})
	elif atk.get("trick", false):
		if t >= atk.t0 and not atk.get("swung", false): atk.swung = true; Tricks.go(self, trick)
	else: run_attack()
	if atk.has("clip") and state == "attack" and t > Clips.length(atk.clip): set_state("move"); model.set_flash(Color(0, 0, 0, 0))
func on_swing() -> void: if atk.clip == "bell_toll": Sfx.play("bell_toll", chest(), 4); Fx.ring(get_parent(), global_position, "#e0a040", 4.8); Game.make_noise(global_position, 14, "bell", self); if pl().global_position.distance_to(global_position) < 9: pl().shake = maxf(pl().shake, .6)
func targets() -> Array: return [pl()]
func can_flinch(h: Dictionary) -> bool: return kind != "alma" and not (state == "attack" and st * atk.get("rate", 1.0) > atk.get("t0", 1) * .6 and not h.get("heavy", false))
func receive(h: Dictionary) -> String:
	if has_meta("kid"): return "none" # not here, not ever
	if not hostile and h.from is Player: hostile_hit(); return "none"
	if h.from is Player: pl().laws.own.on_hit(self, h); pl().laws.pw.on_hit(self, h)
	if h.kind == "melee" and mind in ["routine", "look"] and hostile: h.dmg *= 2.2; h.post *= 2.0
	if dead: return "none"
	if h.get("arm", {}).get("shell", 0.0) > 0 and Recipe.has_mask(model.recipe): h.dmg *= 1.5; h.post *= h.arm.shell
	if h.get("arm", {}).get("surprise", 0.0) > 0 and mind in ["routine", "look"]: h.dmg *= h.arm.surprise
	if duel and hp - h.dmg <= 1: hp = 1; yield_(); return "hit"
	if kind == "alma": if shell > 0: h.dmg *= .45; shell -= h.dmg * .8; if shell <= 0: Sfx.play("shell", chest()); Fx.burst(get_parent(), eye(), "#e0a040", 24); say("Oh. It's bright in here.", 3)
	var r := super(h); if h.from is Player and r in ["hit", "break", "kill"] and not h.kind in ["power", "mirror"]: pl().laws.pw.landed(self, h.dmg)
	return r
signal yielded(n: NPC)
func yield_() -> void: if duel: duel = false; blocking = false; frozen = true; hostile = false; model.play("kneel"); Sfx.play("stagger", chest()); remove_from_group("foe"); add_to_group("res"); yielded.emit(self)
func hostile_hit() -> void: if mind != "flee": set_mind("flee"); goal = _near(global_position + (global_position - pl().global_position).normalized() * 9, 2); say("Get OFF me! Who ARE you?", 3); Game.witness(title, "hit me"); Game.rep("trust", -1); Game.rep("fear", 1)
func _struck(r: String, h: Dictionary) -> void:
	model.set_flash(Color(0, 0, 0, 0)); if r in ["hit", "break"]: susp = 1; if mind != "chase" and h.from: last_seen = h.from.global_position; seen_t = 0; _alert(pl())
	if kind == "alma" and phase == 1 and hp < max_hp * .5: phase = 2; say("AGAIN. FROM THE TOP. EVERYONE.", 3)
func on_death(h: Dictionary) -> void:
	super(h); Sfx.play("die_" + (kind if not cfg.get("human", false) else "coat"), chest(), 0.0 if not cfg.get("human", false) else -8.0); collision_layer = 0; blocking = false; model.set_flash(Color(0, 0, 0, 0)); Game.make_noise(global_position, 8, "fight", self); remove_from_group("foe"); model.step_rate = 0
func fork(t: String, _by: Node) -> void:
	match t:
		"blue": held_t = 2.8 if kind != "alma" else 1.3; set_state("held"); model.stop(); Sfx.play("held", chest()); if mind == "routine": susp = .5
		"brass":
			var h := {dmg = 9.0, post = 30.0, from = pl(), kind = "fork", sfx = "shell"}
			if kind == "alma" and shell > 0:
				shell -= 40; h.post = 45.0
				if shell <= 0: Fx.burst(get_parent(), eye(), "#e0a040", 24); Sfx.play("shell", chest())
			receive(h)
		"white":
			held_t = 2.0; set_state("held"); model.stop()
			if on_white.is_valid(): on_white.call(self)
			elif hostile: say(["...is it still ninety-one?", "I had a daughter. I had a coat.", "Please don't report me."][randi() % 3], 3.2)
	if hostile and mind == "routine": last_seen = pl().global_position; set_mind("search"); goal = last_seen
	elif not hostile and t == "brass": hostile_hit()
func hostile_wake(at: Vector3) -> void: if hostile and not dead and mind != "chase": set_mind("search"); goal = at; last_seen = at; susp = maxf(susp, .4); repath = 0
func quietable() -> bool: return hostile and not dead and kind != "alma" and (state in ["stagger", "held"] or (mind in ["routine", "look", "search"] and rad_to_deg(fwd().angle_to(pl().global_position - global_position)) > 100))
func quiet_down() -> void: frozen = false; scripted = true; model.play("hushed"); dead = true; hp = 0; Sfx.play("hush", chest()); remove_from_group("foe"); collision_layer = 0; died.emit(self); await get_tree().create_timer(1.45).timeout; if is_inside_tree(): model.play("down")
class Roller extends Node3D:
	var v := Vector3.ZERO; var t := 0.0; var src: NPC; var dmg := 20.0; var m := Dyn.new("ball", Color("#c04848")); var hit := false
	func go(p: Vector3, dr: Vector3, s: NPC, x: float) -> void: add_child(m); m.position.y = -.1; global_position = p; v = dr * 11.5; src = s; dmg = x; m.zone = s.zone; Sfx.play("roll", p)
	func _physics_process(d: float) -> void:
		t += d; var q := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, global_position + v * d * 1.6, 3)); if not q.is_empty() or t > 2.4: Sfx.play("pins", global_position); Fx.burst(get_parent(), global_position, "#c04848", 8); queue_free(); return
		global_position += v * d; m.rotation.x -= d * 20; var p = Game.player as Player
		if not hit and p and p.global_position.distance_to(global_position) < .62 and p.state != "mantle": hit = true; var w := src if is_instance_valid(src) else null; if w: if p.receive({dmg = dmg, post = 24.0, from = w, kind = "ball"}) != "dodge": t = 9
