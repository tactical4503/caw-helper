class_name Player
extends Fighter
## Third-person controller: camera, movement, stealth, melee, fork, coin and Replay.
var cam := Camera3D.new(); var pitch := -.12; var side := 1.0; var _side := 1.0; var dist := 2.2; var _dist := 2.2; var crouching := false; var level: Level; var control := true; var lock: Fighter = null; var aim := 0.0; var aiming := false; var lean := 0.0; var buf := ""; var buf_t := 0.0; var chain := 0; var charge := 0.0; var charging := false; var charges := 3; var charge_regen := 0.0; var hold := 0.0; var shake := 0.0; var kick := Vector2.ZERO; var expo := 0.0; var focus: Node = null; var ease_t := 0.0; var used_ease := false; var last_step_r := 0.0; var bot := {}; var _look := Vector2.ZERO; var _rec: Array = []; var _rec_t := 0.0; var echo_cd := 0.0; var echo: Node3D = null; var mant := {}; var _blk := false; var cam_free := false; var sprinting := false; var tint_hurt := 0.0; var still := 0.0; var laws: Laws; var climb: Climb; var dash := {}; var form := {}; var big := 1.0; var pad_t := 0.0; var pad_used := false; var safe_t := 0.0; var safe_at := Vector3.INF; var safe_was := Vector3.INF; var _b := 0.0
var moves: Moves; var deaf := 0
func _init() -> void: super(); collision_mask |= Kit.ROOF; team = "kit"; collision_layer = 4; max_posture = 70; name = "Player"; model.rim = .16
func _ready() -> void: laws = Laws.new(self); climb = Climb.new(self); add_child(climb); moves = Moves.new(self); add_child(moves); add_child(laws); add_child(cam); cam.top_level = true; cam.fov = 62; cam.near = .06; cam.far = 260; model.footstep.connect(_step); refresh()
func refresh() -> void: max_stam = 100 + 4 * Game.skill("nerve"); stam = minf(stam, max_stam); set_weapon(Game.s.weapon)
func apply_look() -> void:
	var r: Dictionary = Game.s.recipe if not Game.s.recipe.is_empty() else Recipe.presets()["Low Star"]
	if Game.s.mods.has("heads") or Game.s.mods.has("small"): r = r.duplicate(true); if Game.s.mods.has("heads"): r.body.head = 2.6
	if Game.s.mods.has("small"): r.body.height = -1.0
	if Game.s.equip == "leaguecoat": r = r.duplicate(true); r.slots.outer = Recipe.part("jacket", "#8a1f2b", "#e8d8b0", "patent", {fit = .1}); r.slots.badge = Recipe.part("badge_pin", "#e8d8b0"); r.slots.erase("back")
	Kinds.sync(); Attire.wear(r, Kinds.id()); model.set_recipe(r); set_weapon(Game.s.weapon); side = float(Cfg.v.cam_side)
func set_weapon(w: String) -> void:
	Game.s.weapon = w; parry_win = .17 * Game.arm(w).get("parry", 1.0); guard_cost = Game.arm(w).get("guard", 1.0); if model.joints.size(): model.set_held(Game.WEAPONS[w].mesh if not aiming else Game.RANGED[Game.s.ranged].mesh, false, {c1 = Game.TUNE_COL[Game.s.tuning]})
func place(p: Vector3, y: float) -> void: global_position = p; _peak = -INF; yaw = y; facing = y; model.rotation.y = y; velocity = Vector3.ZERO; reset_physics_interpolation(); _dist = .5
# ---- input layer: real devices or the test bot, same code path
## On a pad the shoulder button turns the face buttons and triggers into the seven powers. A tap of it is still the lock.
func layer() -> bool: return bot.is_empty() and Input.is_action_pressed("pad_powers")
func pressed(a: String) -> bool:
	if not bot.is_empty(): return bot.get(a, 0) == 2
	if Engine.get_physics_frames() < deaf: return false # the press that closed a menu is not also a jump
	if a.begins_with("pow"): return Input.is_action_just_pressed(a) or (layer() and Input.is_action_just_pressed("pad_" + a))
	return Input.is_action_just_pressed(a) and not (a in Cfg.SHARED and layer())
func held(a: String) -> bool:
	if not bot.is_empty(): return bot.get(a, 0) > 0
	if a.begins_with("pow"): return Input.is_action_pressed(a) or (layer() and Input.is_action_pressed("pad_" + a))
	return Input.is_action_pressed(a) and not (a in Cfg.SHARED and layer())
func released(a: String) -> bool: return bot.get(a, 0) == -1 if not bot.is_empty() else Input.is_action_just_released(a)
func stick() -> Vector2: return bot.get("stick", Vector2.ZERO) if not bot.is_empty() else Input.get_vector("move_l", "move_r", "move_f", "move_b")
func mouse(rel: Vector2) -> void: _look += rel * .0024 * Cfg.v.sens * (1.0 - .45 * aim)
func _process(d: float) -> void: camera(d)
func _physics_process(d: float) -> void:
	if is_on_floor() and state == "move" and not dead: safe_t += d; if safe_t > 1.0: safe_t = 0; safe_at = safe_was; safe_was = global_position
	if global_position.y < -14.0 and safe_at != Vector3.INF: place(safe_at + Vector3.UP * .1, yaw) # should never happen; if it does, it costs you nothing
	tick(d); zone = level.zone_at(global_position) if level else "out"; model.zone = zone; tint_hurt = maxf(tint_hurt - d * 2, 0); echo_cd = maxf(echo_cd - d, 0)
	if charges < 3: charge_regen += d; if charge_regen > 18: charge_regen = 0; charges += 1; Game.changed.emit()
	expo = lerpf(expo, _exposure(), d * 5); _record(d)
	if dead: gravity(d); velocity.x = 0; velocity.z = 0; move_and_slide(); return
	if not control:
		model.speed = 0; model.lean = 0; blocking = false; aiming = false; aim = move_toward(aim, 0, d * 6); gravity(d); velocity.x = move_toward(velocity.x, 0, d * 20); velocity.z = move_toward(velocity.z, 0, d * 20); move_and_slide(); if state in ["attack", "charge"]: set_state("move"); model.stop(); charging = false
		if climb.up: climb.let_go()
	else: _drive(d)
func _exposure() -> float:
	var e = LightField.exposure(global_position + Vector3.UP, zone); if crouching: e *= .62
	if zone == "out" and crouching and level: for h: Array in level.hides: if h[1] == "out" and h[0].distance_to(global_position) < 1.5: e *= .25; break
	if moves.prone: e *= .55
	if e < .45 and Game.kept("nightlight"): e *= .65
	if laws and (laws.shadow_t > 0 or laws.own.unseen() or laws.pw.unseen()): return .03
	return clampf(e * Kinds.m("expo") + (.18 if sprinting else 0.0), .04, 1)
func _drive(d: float) -> void:
	var pw := laws.pw; var stuck := pw.flag("still") and not pw.flag("walk"); var low := pw.flag("low")
	if climb.up and state != "climb": climb.let_go()
	if layer(): pad_t += d; pad_used = pad_used or Powers.ACTS.any(func(a: String) -> bool: return pressed(a))
	else:
		if pad_t > 0 and pad_t < .25 and not pad_used: _toggle_lock()
		pad_t = 0; pad_used = false
	pw.drive(d)
	if state == "climb": climb.tick(d); return
	if state == "hang": moves.hanging(d); return
	if state == "hide": moves.hiding(d); return
	if state == "dash": _dashing(d); return
	for a in ["light", "jump", "block"]: if pressed(a): buf = a; buf_t = .14
	buf_t -= d; if buf_t <= 0: buf = ""
	if pressed("crouch") and not low and not stuck:
		if moves.prone: pass
		elif sprinting and is_on_floor() and stam > 8: _slide()
		elif state != "slide" or st > .25: _crouch(not crouching)
	if Cfg.v.crouch_hold and not held("crouch") and crouching and not moves.prone: _crouch(false)
	moves.tick(d); if state != "move" and state in ["hide", "hang"]: return
	if pressed("shoulder"): side = -side
	if pressed("lock"): _toggle_lock()
	var dpad := Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_UP) or Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_DOWN) # on a pad the same buttons serve the instrument while it is raised
	if pressed("weapon") and not (dpad and aiming): _cycle_weapon()
	if pressed("gear") and (not dpad or aiming): _cycle_gear()
	if pressed("tuning") and Game.has("fork") and Game.s.ranged == "fork" and (not dpad or aiming): Game.s.tuning = Game.TUNINGS[(Game.TUNINGS.find(Game.s.tuning) + 1) % 3]; set_weapon(Game.s.weapon); Sfx.play("tune_" + Game.s.tuning); Game.changed.emit()
	if pressed("mint") and state == "move" and hp < max_hp and Game.take("mints"): hp = minf(hp + 45 * Kinds.m("heal"), max_hp); model.play("use"); set_state("use"); Sfx.play("mint")
	if pressed("coin") and state == "move": _coin()
	lean = lerpf(lean, (side if held("peek") and state == "move" else 0.0), d * 9); model.lean = lean
	if lock and (lock.dead or lock.global_position.distance_to(global_position) > 13): lock = null
	var was := aiming; aiming = held("aim") and Game.has(Game.s.ranged) and not pw.flag("nohit") and laws.shadow_t <= 0 and state in ["move", "aim", "shoot"]; if aiming != was: set_weapon(Game.s.weapon); Sfx.play("fork_up" if aiming else "cloth")
	aim = move_toward(aim, 1.0 if aiming else 0.0, d * 7)
	if Cfg.v.block_toggle:
		if pressed("block"): _blk = not _blk
	else: _blk = held("block")
	var v := stick() if not stuck else Vector2.ZERO; var mag := minf(v.length(), 1.0); var wish := Vector3(v.x, 0, v.y).rotated(Vector3.UP, yaw); var target := Vector3.ZERO; var acc := 30.0
	sprinting = held("sprint") and mag > .5 and state == "move" and stam > 2 and not aiming and not blocking and not low and not pw.flag("walk")
	if state != "move" or not _blk: blocking = false
	match state:
		"move":
			if sprinting and crouching: _crouch(false)
			var sp := 5.7 if sprinting else ((3.0 if Kinds.id() == "doll" else 1.75) if crouching else (1.5 if held("walk") or aiming else 3.5)); if blocking: sp = 1.7
			if moves.prone: sp = .85 * moves.low()
			sp *= Kinds.m("speed")
			target = wish * sp; if sprinting: spend(9 * d * (1.4 if Kinds.id() == "slasher" else 1.0)); _barge(); stam_wait = .35
			if _blk and not aiming:
				if not blocking: blocking = true; guard_time = 0.0; model.play("block")
			elif model.clip == "block": model.stop()
			var a := facing
			if aiming or blocking: a = yaw if lock == null else look_yaw(lock.global_position)
			elif lock and not sprinting: a = look_yaw(lock.global_position)
			elif mag > .1: a = atan2(-wish.x, -wish.z)
			_idle(d, mag > .1 or crouching or aiming or blocking or lock != null)
			turn_to(a, d, 16 if aiming or blocking else 12)
			if aiming:
				_aim(d); if model.clip == "": model.play("aim")
			elif model.clip == "aim": model.stop()
			if not aiming: _actions(d)
			if state == "move" and pw.flag("vault") and mag > .5 and is_on_wall(): _ledge()
		"attack":
			run_attack(); if state != "attack": return
			var r: float = atk.rate; var t := st * r; target = fwd() * (atk.step if t < atk.t1 else 0.0); if t < atk.t0 * .7: var tg := _best(); if tg: turn_to(look_yaw(tg.global_position), d, 16)
			if t > atk.t1 + .05:
				if buf == "light" and chain < 3 and not atk.get("heavy", false): _light()
				elif buf == "jump": _dodge(wish, mag)
				elif buf == "block" and t > atk.t1 + .1: model.stop(); set_state("move")
			if state == "attack" and t > Clips.length(atk.clip): set_state("move"); chain = 0
		"charge":
			charge = minf(charge + d / .9, 1.0); target = wish * 1.0; var tg := _best(); turn_to(look_yaw(tg.global_position) if tg else yaw, d, 9); if buf == "jump": charging = false; _dodge(wish, mag)
			elif not held("heavy") and st > .12: _heavy()
		"dodge": target = mant.dir * lerpf(7.6, 1.5, clampf(st / .36, 0, 1)); acc = 90; if st > .42: set_state("move")
		"hit": target = -fwd() * (2.2 if st < .12 else 0.0); if st > .3: set_state("move")
		"blockhit", "parry": if st > .24: set_state("move"); if _blk: blocking = true; guard_time = .3; model.play("block")
		"stagger": if st > float(atk.get("dur", 1.0)): set_state("move"); atk = {}
		"use", "throw": target = wish * 1.2; if st > .45: set_state("move")
		"shoot": if st > .26: set_state("move")
		"mantle": _mantling(d); return
		"leap":
			var lt = laws.own.on("light"); target = wish * 5.0 if lt else mant.v; acc = 9.0 if lt else 3.0
			if st > .12 and is_on_floor(): _landed()
			elif mant.get("wall", false) and st > .1 and is_on_wall() and climb.can(): climb.start(3.0)
			elif laws.own.on("light") and Kinds.has("entity") and not laws.own.kicked and pressed("jump") and st > .2: laws.own.kicked = true; velocity.y = 5.0; Fx.burst(get_parent(), global_position, "#c8e8f0", 12)
			elif buf == "jump" and st > .15 and (_ledge() or moves.grab()): buf = ""; return
		"slide":
			target = mant.dir * lerpf(7.4, 2.2, clampf(st / .7, 0, 1)); acc = 60; if st > .7 or get_real_velocity().length() < .6 and st > .15: set_state("move"); model.stop()
		"limp":
			target = wish * .7 if Kinds.has("marionette") else Vector3.ZERO; if st > .5 and ((mag > .4 and not Kinds.has("marionette")) or pressed("jump") or pressed("light") or pressed("interact")): set_state("move"); model.stop(); buf = ""
	velocity.x = move_toward(velocity.x, target.x, acc * d); velocity.z = move_toward(velocity.z, target.z, acc * d); gravity(d); _headroom(); move_and_slide(); step_up(target, d); _fall()
	var hv := Vector2(velocity.x, velocity.z); model.speed = hv.length() if get_real_velocity().length() > .15 else 0.0; model.crouch = (.3 if moves.prone else 1.0) if crouching else 0.0; moves.pose(d); var lv := velocity.rotated(Vector3.UP, -facing); model.move = Vector2(lv.x, -lv.z); model.look = Vector2(rad_to_deg(pitch) * (.8 if aiming else .35), clampf(rad_to_deg(wrapf(yaw - facing, -PI, PI)), -60, 60) if not aiming else 0.0)
	if global_position.y < -12: place(Vector3(global_position.x, .5, -8), yaw)
func _landed() -> void:
	var m := mant; set_state("move"); model.stop(); if not m.get("quiet", false): Sfx.play("mantle", global_position, -6); Game.make_noise(global_position, 6.0 if not laws.own.on("light") else 1.5, "step", self)
	var L: Dictionary = m.get("land", {}); if L.size(): laws.pw.on_them(L.fx, laws.pw.near(global_position, L.r)); Fx.ring(get_parent(), global_position, "#c0b0a0", L.r); shake = .7
## carried along: in a line, or to an exact spot on the end of a wire
func _dashing(d: float) -> void:
	dash.t -= d; if dash.has("to"):
		var u := clampf(1.0 - dash.t / dash.T, 0, 1); global_position = (dash.from as Vector3).lerp(dash.to, u) + Vector3.UP * sin(u * PI) * .4; velocity = Vector3.ZERO; if u >= 1: mant = {v = Vector3.ZERO}; set_state("leap"); st = .1
		return
	var a: Dictionary = dash.a; velocity = dash.v; model.speed = velocity.length(); model.move = Vector2(0, 1); if is_on_floor() and velocity.y <= 0: velocity.y = -.5
	if a.get("doors", false): for q: Door in level.doors.values(): if q.center().distance_to(global_position + Vector3.UP) < 1.6 and not q.is_open() and not q.locked: q.push(global_position)
	var was := global_position; _headroom(); move_and_slide(); step_up(dash.v, d)
	if a.has("fx"): for f: NPC in laws.pw.near(global_position, 1.2): if not f in dash.hit: dash.hit.append(f); laws.pw.on_them(a.fx, [f])
	if dash.t > 0 and (st < .06 or was.distance_to(global_position) > (dash.v as Vector3).length() * d * .25): return
	if a.has("end"): laws.pw.many(a.end, {foes = [], at = global_position, one = null, k = 1.0, sum = 0})
	model.stop(); velocity *= .3; if is_on_floor(): set_state("move")
	else: mant = {v = velocity}; set_state("leap"); model.play("leap")
func _crouch(on: bool) -> void:
	if not on and test_ceiling(): return
	crouching = on; resize(); Sfx.play("cloth", chest(), -10)
## the space you take up: standing, folded, or whatever a power has made of you
func resize() -> void:
	var h: float = form.get("h", .5 if moves and moves.prone else .92 if crouching else 1.65); shape.radius = form.get("r", .25 if moves and moves.prone else .27); shape.height = maxf(h, shape.radius * 2 + .01); cs.position.y = h / 2 + .015
func _mid() -> float: return float(form.h) * .7 if form.has("h") else 0.0
func chest() -> Vector3: return global_position + climb.n * .35 if climb.up else (global_position + Vector3.UP * _mid() if form.has("h") else super())
func eye() -> Vector3: return global_position + climb.n * .5 if climb.up else (global_position + Vector3.UP * (_mid() + .1) if form.has("h") else super())
func posture_hit(x: float, parry: bool) -> bool: return super(x * (.35 if laws.pw.noflinch() else 1.0), parry)
func test_ceiling() -> bool: return not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3(0, .5, 0), global_position + Vector3(0, 1.7, 0), 1)).is_empty()
func _actions(_d: float) -> void:
	if (laws.shadow_t > 0 or laws.own.on("vow") or laws.pw.flag("nohit")) and buf != "jump": return
	if laws.pw.flag("still") or laws.pw.flag("low") or moves.prone: return
	if buf == "light" and stam > 4: chain = 0; _light(); return
	if pressed("heavy") and stam > 10: set_state("charge"); charge = 0; charging = true; model.play("charge"); blocking = false; return
	if buf == "jump": buf = ""; if not _try_mantle() and not _leap(): var v := stick(); _dodge(Vector3(v.x, 0, v.y).rotated(Vector3.UP, yaw), v.length())
## off a run, a jump is a jump: far enough for a ditch, a gap in a fence or the space between two porches
func _leap() -> bool:
	var lt = laws.own.on("light"); if not is_on_floor() or not (sprinting or lt): return false
	var v := stick(); var w := Vector3(v.x, 0, v.y).rotated(Vector3.UP, yaw); if stam < 8: return false
	spend(12); _crouch(false); mant = {v = w * (6.2 if not lt else 5.0)}; velocity.y = (5.4 if Kinds.id() != "cyborg" else 6.3) if not lt else 7.4; velocity.x = mant.v.x; velocity.z = mant.v.z; set_state("leap"); model.play("leap"); Sfx.play("dodge", chest(), -6); return true
func _slide() -> void: spend(10); _crouch(true); mant = {dir = fwd()}; set_state("slide"); model.play("slide"); Sfx.play("cloth", chest(), 0, .7); Game.make_noise(global_position, 4, "step", self)
func gravity(d: float) -> void: velocity.y = -.5 if is_on_floor() and velocity.y <= 0 else maxf(velocity.y - GRAV * Game.mod("grav") * laws.own.grav * d, -1.6 if laws.own.on("light") else -40.0)
func spend(x: float) -> void: super(x * Kinds.m("breath"))
func _w() -> Dictionary: return Game.arm(Game.s.weapon)
func _light() -> void:
	buf = ""; if stam < 4: return
	var w := _w(); chain += 1; spend(12); var i := chain; begin_attack({arm = w, last = i == 3, clip = "light%d" % i, rate = w.spd, t0 = [.13, .13, .17][i - 1], t1 = [.23, .23, .26][i - 1], rng = w.rng * Kinds.m("reach"), arc = w.arc, dmg = [12, 12, 17][i - 1] * w.dmg * Kinds.m("dmg"), post = [9, 9, 16][i - 1] * w.post * _force(), step = [1.6, 1.6, 2.4][i - 1]}); blocking = false
func _force() -> float: return Kinds.m("post") * (1.15 if Legend.on("fear", 30) else 1.0) + .05 * Game.skill("force")
func _heavy() -> void:
	charging = false; var w := _w(); spend(28); var rip := guard_hit < .45 + charge; var k := (1.0 + .7 * charge) * (1.0 if stam > 0 else .7); begin_attack({arm = w, last = true, unblock = w.get("cleave", false), clip = "heavy", rate = w.spd, t0 = .13, t1 = .26, rng = w.rng * Kinds.m("reach") + .2, arc = w.arc + 10, dmg = 26 * w.dmg * k * Kinds.m("dmg"), post = 26 * w.post * k * _force() * (2.0 if rip else 1.0), step = 3.0, heavy = true}); charge = 0
func _dodge(w: Vector3, mag: float) -> void:
	buf = ""; if stam < 6: return
	spend(22); set_state("dodge"); iframe = .3; mant = {dir = (w.normalized() if mag > .2 else -fwd())}; model.play("dodge"); Sfx.play("dodge", chest(), -6); if lock == null and mag > .2: facing = atan2(-w.x, -w.z)
func targets() -> Array: return get_tree().get_nodes_in_group("foe")
func _best() -> Fighter:
	if lock: return lock
	var b: Fighter = null; var bd := 3.4
	for f: Fighter in targets():
		if f.dead or not f.get("hostile"): continue
		var v := f.global_position - global_position; v.y = 0; if v.length() < bd and absf(wrapf(look_yaw(f.global_position) - yaw, -PI, PI)) < 1.5: bd = v.length(); b = f
	return b
func on_swing() -> void: if not laws.own.silent(): Game.make_noise(global_position, 3.0, "swing", self)
func on_land(f: Fighter, r: String) -> void:
	if atk.get("last", false) and atk.arm.has("throw") and r in ["hit", "break"]: f.velocity = fwd() * atk.arm.throw * (1.0 if f.get("kind") != "alma" else .2); f.move_and_slide()
	if r in ["hit", "break"]: _fitted(f)
	Game.stop(.07 if atk.get("heavy", false) else .04); shake = maxf(shake, .5 if atk.get("heavy", false) else .25); if not laws.own.silent(): Game.make_noise(global_position, _w().noise, "fight", self)
	Fx.burst(get_parent(), f.chest(), "#e8c890" if r == "hit" else "#c0d0e0", 9)
func receive(h: Dictionary) -> String:
	if not control and state != "dead": return "none"
	if laws.returned(h) or laws.own.harm(h) or laws.pw.harm(h): return "none"
	if h.from is NPC and h.from.duel: h.dmg = minf(h.dmg, maxf(hp - 1.0, 0)) # nobody dies of an argument
	h.dmg *= (1.0 - .5 * Cfg.v.assist) * Game.mod("harm") * (1.0 - float(Attire.fx.get("armour", 0.0))) * (.9 if Legend.on("notoriety", 70) else 1.0); var r := super(h); if r in ["hit", "kill", "break"]: shake = 1.0; tint_hurt = 1.0; charging = false; Game.stop(.05); lean = 0; Fx.burst(get_parent(), chest(), "#c84030", 10)
	elif r == "parry": if Game.kept("shavemirror") and h.from is Fighter: h.from._stagger(1.6)
	if r == "parry": Game.stop(.1); shake = .4; stam = minf(stam + 25, max_stam); Fx.burst(get_parent(), chest() + fwd() * .5, "#fff0c0", 14)
	elif r == "block": shake = .4; Fx.burst(get_parent(), chest() + fwd() * .5, "#c0c8d0", 6)
	return r
## what the fitting on the weapon does when a blow lands
func _fitted(f: Fighter) -> void:
	var a: Dictionary = atk.get("arm", {}); if a.has("breath"): stam = minf(stam + a.breath, max_stam)
	if a.has("bleed") and f is NPC: f.set_meta("bleed", a.bleed)
	if a.has("slip") and f is NPC and f.kind != "alma": f.set_meta("wet", a.slip)
	if a.has("pull") and atk.get("last", false) and f.get("kind") != "alma": var v := global_position + fwd() * 1.0 - f.global_position; v.y = 0; f.move_and_collide(v); f.posture_hit(14, false)
	if a.has("ring") and atk.get("last", false): Sfx.play("bell_toll", chest(), -6, 2.2); Fx.ring(get_parent(), global_position, "#e8c878", 6); for n: NPC in laws.foes(6.0): if n != f and n.kind != "alma" and n.state == "move": n.held_t = 1.1; n.set_state("held"); n.model.stop()
func can_flinch(_h: Dictionary) -> bool: return not (laws.own.on("wound") and Kinds.has("construct")) and not laws.pw.noflinch()
func _toggle_lock() -> void:
	if lock: lock = null; return
	var best := 99.0
	for f: Fighter in targets():
		if f.dead or not f.visible: continue
		var v := f.global_position - global_position; var a := absf(wrapf(look_yaw(f.global_position) - yaw, -PI, PI)); var sc := v.length() * .5 + a * 6; if v.length() < 12 and a < 1.2 and sc < best and clear_to(f.chest()): best = sc; lock = f
func _cycle_weapon() -> void:
	var o := Game.WEAPONS.keys().filter(func(k: String) -> bool: return Game.has(k)); set_weapon(o[(o.find(Game.s.weapon) + 1) % o.size()]); Sfx.play("cloth"); Game.changed.emit()
func _cycle_gear() -> void:
	var o := Game.RANGED.keys().filter(func(k: String) -> bool: return Game.has(k)); if o.is_empty(): return
	Game.s.ranged = o[(o.find(Game.s.ranged) + 1) % o.size()]; hold = 0; set_weapon(Game.s.weapon); Sfx.play("cloth"); Game.changed.emit(); Game.tell(Game.ITEMS[Game.s.ranged].n)
# ---- instruments
func _fire() -> void:
	var k: String = Game.s.ranged; var ammo: String = Game.RANGED[k].ammo; if ammo != "" and not Game.take(ammo): Sfx.play("empty"); Game.tell("Out of " + Game.ITEMS[ammo].n.to_lower(), "warn"); return
	var r := ray(); var muzzle := model.hand_pos() + fwd() * .25; var c: Object = r.collider; model.play("shoot"); set_state("shoot"); shake = .5
	match k:
		"nailer":
			Sfx.play("hit_1", chest(), 2, 1.7); Fx.bolt(get_parent(), muzzle, r.position, "#d8d0c0"); Game.make_noise(global_position, 15, "fork", self); if c is NPC: c.receive({dmg = 24.0, post = 14.0, from = self, kind = "shot"})
		"flare":
			Sfx.play("fork_bolt", chest(), 0, .6); Fx.bolt(get_parent(), muzzle, r.position, "#ff6038"); Game.make_noise(r.position, 12, "coin", self); if c is NPC: c.receive({dmg = 10.0, post = 40.0, from = self, kind = "shot"})
			var f := Flare.new(); get_parent().add_child(f); f.global_position = r.position + r.normal * .2; f.owner_p = self
		"camera":
			Sfx.play("neon_tick", chest(), 4); Fx.ring(get_parent(), chest() + fwd() * 1.2, "#ffffff", 5.0); var seen := 0
			for n: Node in get_tree().get_nodes_in_group("foe") + get_tree().get_nodes_in_group("res"):
				if n.dead or n.global_position.distance_to(global_position) > 9 or absf(wrapf(look_yaw(n.global_position) - yaw, -PI, PI)) > .75 or not clear_to(n.chest()): continue
				seen += 1; if n.hostile and rad_to_deg(n.fwd().angle_to(global_position - n.global_position)) < 80 and n.kind != "alma": n.held_t = 2.6; n.set_state("held"); n.model.stop(); n.susp *= .4
				Game.s.town.photos = (Game.s.town.get("photos", []) as Array).filter(func(x: String) -> bool: return x != n.title) + [n.title]
			if seen: Game.tell("Developed: %d in the picture" % seen)
		"remote":
			var best := INF; var at := Vector3.INF; for q: Array in level.sets: var w: float = (q[0] as Vector3).distance_to(r.position); if w < best and w < 7.0: best = w; at = q[0]
			if at == Vector3.INF: Sfx.play("empty"); Game.tell("Nothing here is listening"); return
			Sfx.play("vox_radio", at, 6); Game.make_noise(at, 12, "coin", self); Fx.ring(get_parent(), at - Vector3.UP * .4, "#80c8d8", 2.5); level.chatter = [at, 6.0]
	Game.changed.emit()
# ---- fork
func ray(mask := 1 | 2 | 8 | Kit.ROOF, L := 24.0) -> Dictionary:
	var o := cam.global_position; var dr := -cam.global_basis.z; o += dr * maxf(0.0, (chest() - o).dot(dr)); var q := PhysicsRayQueryParameters3D.create(o, o + dr * L, mask, [get_rid()]); var r := get_world_3d().direct_space_state.intersect_ray(q); if r.is_empty(): r = {position = o + dr * L, collider = null, normal = -dr}
	return r
func _aim(d: float) -> void:
	if Game.s.ranged != "fork":
		if held("light"): hold += d
		elif hold > 0: hold = 0; _fire()
		return
	if held("light"):
		hold += d; if hold > .1 and hold - d <= .1: Sfx.play("fork_hum", chest())
	elif hold > 0:
		var r := ray(); var muzzle := model.hand_pos() + fwd() * .3; var col: String = Game.TUNE_COL[Game.s.tuning]
		if hold >= .6 and charges > 0:
			charges -= 1; charge_regen = 0; Sfx.play("fork_bolt", chest()); Fx.bolt(get_parent(), muzzle, r.position, col); Game.make_noise(global_position, 9, "fork", self); shake = .5; model.play("shoot"); set_state("shoot"); var c: Object = r.collider
			if c is Fighter: c.fork(Game.s.tuning, self); Game.stop(.05)
			elif Game.s.tuning == "blue" and echo and is_instance_valid(echo) and echo.global_position.distance_to(r.position) < 4: echo.freeze()
		elif hold < .6: Sfx.play("fork_tap", r.position); Fx.ring(get_parent(), r.position, col, 2.4); Game.make_noise(r.position, 9, "tone", self)
		else: Sfx.play("empty")
		hold = 0; Game.changed.emit()
func _coin() -> void:
	if not Game.take("coin"): Sfx.play("empty"); return
	if Kinds.id() == "occultist": laws.pw.gauge = maxf(laws.pw.gauge - 10, 0) # one off the account
	model.play("throw"); set_state("throw"); var r := ray(1 | 2, 13.0); var p: Vector3 = r.position + r.normal * .1; await get_tree().create_timer(.18).timeout; if not is_inside_tree(): return
	Fx.coin(get_parent(), model.at_l.global_position, p, func(q: Vector3) -> void: Sfx.play("coin", q); Game.make_noise(q, 22 if Game.kept("dialring") else 11, "coin", self); if Game.kept("dialring"): Game.give("coin", 1, true); Fx.ring(get_parent(), q, "#e8c878", 1.6))
# ---- Replay: your last seconds, played back by something that is not you
func rec_len() -> float: return 3.0 + .3 * Game.skill("recall")
func _record(d: float) -> void:
	_rec_t += d; if _rec_t < .05: return
	_rec_t = 0; _rec.append([global_position, facing, model.speed, model.crouch, model.clip, model.clip_t, model.move, state == "attack"]); while _rec.size() > rec_len() * 20: _rec.pop_front()
func replay() -> bool:
	if echo_cd > 0 or _rec.size() < 30: return false
	echo_cd = 6.9; if echo and is_instance_valid(echo): echo.queue_free()
	echo = Echo.new(); echo.setup(_rec.duplicate(), self); get_parent().add_child(echo); Sfx.play("replay", chest()); return true
func fork(_t: String, _f: Node) -> void: pass
# ---- mantle and vault
func _try_mantle() -> bool: return _ledge() or _try_duck() or moves.grab()
func _ledge() -> bool:
	var sp := get_world_3d().direct_space_state; var o := global_position; var f := fwd(); var hit := {}
	for h: float in [.4, .8, 1.2]: hit = sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, h, 0), o + Vector3(0, h, 0) + f * .95, 1)); if not hit.is_empty(): break
	if hit.is_empty() or absf(hit.normal.y) > .4: return false
	var n: Vector3 = Vector3(hit.normal.x, 0, hit.normal.z).normalized(); var top := _down(hit.position - n * .1, o.y); if is_nan(top) or top - o.y < .35 or top - o.y > 1.75: return false
	var dest := Vector3.INF; var cr := false
	for q: float in [.5, .85, 1.2]:
		var c: Vector3 = hit.position - n * q; var g := _down(c, o.y); if is_nan(g): continue
		var p := Vector3(c.x, g + .03, c.z)
		if _fits(p, .95) and _fits(Vector3(hit.position.x - n.x * .1, top + .05, hit.position.z - n.z * .1), .75, .2): dest = p; cr = not _fits(p, 1.68); if g < top - .2 or q >= .5: break
	if dest == Vector3.INF: return false
	mant = {a = o, b = dest, top = top}; set_state("mantle"); model.play("mantle"); Sfx.play("mantle", chest()); Game.make_noise(o, 4, "step", self); blocking = false; if cr: _crouch(true)
	return true
func _try_duck() -> bool: # a gap at waist height with a wall above it: go through folded up
	var o := global_position; var f := fwd(); var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3(0, 1.45, 0), o + Vector3(0, 1.45, 0) + f * 1.1, 1)); if r.is_empty() or absf(r.normal.y) > .4: return false
	var n: Vector3 = Vector3(r.normal.x, 0, r.normal.z).normalized(); var sill := _down(r.position - n * .1, o.y - .9); if is_nan(sill): sill = o.y
	for q: float in [.65, .95]:
		var c: Vector3 = r.position - n * q; var g := _down(c, o.y - .9); if is_nan(g): continue
		var p := Vector3(c.x, g + .03, c.z)
		if _fits(p, .95): mant = {a = o, b = p, top = maxf(sill, o.y)}; set_state("mantle"); model.play("mantle"); Sfx.play("mantle", chest()); Game.make_noise(o, 4, "step", self); blocking = false; _crouch(true); return true
	return false
## ceilings are not solid, so nothing that goes up may go through one
func _headroom() -> void: if velocity.y > 0 and zone != "out": var c := level.ceiling(global_position + Vector3.UP * .1); if global_position.y + shape.height + .1 > c: velocity.y = 0
## stage doors: some people do not stop for them
func _barge() -> void: if Kinds.id() == "animatronic": for q: Door in level.doors.values(): if not q.is_open() and not q.locked and q.center().distance_to(global_position + Vector3.UP) < 1.5: q.push(global_position); Sfx.play("door_open", global_position)
## how far you came down. Up to a porch roof is free
var _peak := -INF
func _fall() -> void:
	var y := global_position.y; if not is_on_floor() and not climb.up: _peak = maxf(_peak, y); return
	var h := _peak - y; _peak = -INF; if h < 4.2 or climb.up or Kinds.id() in ["plush", "doll", "alien", "dream"] or laws.own.on("light") or mant.get("land", {}).size() or mant.get("quiet", false): return
	hp = maxf(hp - (h - 4.0) * 9.0, 1.0); tint_hurt = 1.0; shake = .6; Sfx.play("hit_heavy", chest()); Game.make_noise(global_position, 9, "step", self); if h > 6.0: _stagger(1.0)
func _down(c: Vector3, y: float) -> float: var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(c.x, y + 1.95, c.z), Vector3(c.x, y - 1.6, c.z), 1 | Kit.ROOF)); return r.position.y if not r.is_empty() else NAN
func _fits(p: Vector3, h: float, r := .26) -> bool: var c := CapsuleShape3D.new(); c.radius = r; c.height = maxf(h, r * 2 + .01); var q := PhysicsShapeQueryParameters3D.new(); q.shape = c; q.transform.origin = p + Vector3(0, h / 2 + .02, 0); q.collision_mask = 3 | Kit.ROOF; return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func _mantling(_d: float) -> void:
	var u := clampf(st / .55, 0, 1); var y: float = lerpf(mant.a.y, mant.top + .05, minf(u * 1.8, 1)) if u < .6 else lerpf(mant.top + .05, mant.b.y, (u - .6) / .4); var h: Vector3 = (mant.a as Vector3).lerp(mant.b, smoothstep(.3, 1.0, u)); global_position = Vector3(h.x, y, h.z); velocity = Vector3.ZERO
	if u >= 1: set_state("move"); global_position = mant.b
func _step(k: float) -> void:
	if level == null or laws.shadow_t > 0 or laws.own.silent() or laws.pw.flag("silent"): return
	var sf = level.surface_at(global_position); var m: float = {carpet = .45, grass = .55, lino = .85, wood = 1.0, concrete = .9, asphalt = .8, gravel = 1.2}.get(sf, .8); var r = (1.5 if crouching else (3.0 if k < .35 else (6.5 if not sprinting else 11.0))) * m * Kinds.m("noise") * (.5 if moves.prone else 1.0); r *= .35 if Kinds.id() == "slasher" and not sprinting else 1.0; if Kinds.id() == "apparition" and crouching: return
	last_step_r = r; Sfx.play("step_" + sf, global_position, lerpf(-22, -5, clampf(r / 9, 0, 1))); Game.make_noise(global_position, r, "step", self)
## after a few quiet seconds the look's Personality shows: its idle plays until anything happens
func _idle(d: float, busy: bool) -> void: still = 0.0 if busy else still + d; model.set_base(CharacterModel.IDLES.get(Game.s.recipe.get("persona", {}).get("nature", "plain"), "") if still > 3.0 else "")
# ---- camera
func camera(d: float) -> void:
	if cam_free and not moves._own_cam: return
	if not bot.is_empty(): _look += bot.get("look", Vector2.ZERO) * d
	var pl := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); if pl.length() > .15: _look += pl * pl.length() * d * 2.9 * Cfg.v.pad_sens * (1 - .4 * aim)
	if control or dead: yaw -= _look.x; pitch = clampf(pitch - _look.y * (-1 if Cfg.v.invert_y else 1), -1.15, 1.0)
	_quiet = 0.0 if _look.length() > .0004 or aiming or lock else _quiet + d; if Cfg.v.recentre and _quiet > 1.6 and control and Vector2(velocity.x, velocity.z).length() > 1.2 and bot.is_empty(): var df := angle_difference(yaw, facing); if absf(df) < 2.5: yaw += df * (1 - exp(-.9 * d)); pitch = lerpf(pitch, -.12, 1 - exp(-.7 * d)) # comes round behind you, slowly, once you have let go of it
	_look = Vector2.ZERO; if moves._own_cam: moves.view(d); return
	if lock and not dead:
		var from := cam.global_position if aim > .3 else global_position + Vector3.UP * 1.5
		var t := lock.chest() - from; yaw = lerp_angle(yaw, atan2(-t.x, -t.z), 1 - exp(-9 * d)); pitch = lerpf(pitch, clampf(atan2(t.y, Vector2(t.x, t.z).length()) - .1 * (1 - aim), -.6, .4), 1 - exp(-6 * d))
	_side = lerpf(_side, side, 1 - exp(-10 * d)); shake = maxf(shake - d * 3.2, 0); var hgt := (1.0 if crouching else 1.52) * (model.height() / 1.78 if model.bb else 1.0) * (1 + (big - 1) * .7); if form.has("h"): hgt = float(form.h) + .35
	if moves.prone: hgt = .62
	if climb.up: hgt = 0.0
	var a := smoothstep(0, 1, aim); var piv := global_position + Vector3(0, lerpf(hgt, hgt + .04, a), 0) + (climb.n * .75 if climb.up else Vector3.ZERO); var b := Basis.from_euler(Vector3(pitch, yaw, 0)); var sp := get_world_3d().direct_space_state; var inside := zone != "out"
	# the bigger they are, hats and shoulders and all, the further back and to the side
	var R := model.reach * big; var tall := clampf(R.x - 1.95, -.6, 1.6); var broad := clampf(R.y - .36, 0, .8); var headw := clampf(R.z - .15, 0, .5); if form.has("h"): tall = 0; broad = 0; headw = 0
	var room := .4 if inside else .54; var sx := _side * (lerpf(room, .54, a) + broad * .4 + headw * .75) + lean * .5; var o1 := _cast(sp, piv, piv + b.x * sx, .13); var fight := lock != null or combat
	var goal := lerpf((1.8 if inside else 2.5) * float(Cfg.v.cam_dist) + tall * (.55 if tall > 0 else .8) + broad * .9 + headw * .5, 1.0 + broad * .6 + headw * .6, a) + (.45 if fight else 0.0) + (.5 if climb.up else 0.0) + (.22 if sprinting and not Cfg.v.still else 0.0); _want = goal if _want <= 0 else lerpf(_want, goal, 1 - exp(-4 * d))
	var end := _cast(sp, o1, o1 + b.z * _want + Vector3(0, .1 + maxf(tall, 0) * .12, 0), .14); var top = level.ceiling(o1) - .16 if level else INF; if end.y > top and o1.y < top: end = o1 + (end - o1) * (top - o1.y) / (end.y - o1.y)
	var got := o1.distance_to(end); _dist = got if got < _dist else lerpf(_dist, got, 1 - exp(-5 * d)) # in at once, out gently
	cam.global_position = o1 + (end - o1).normalized() * _dist if got > .02 else o1; var sh = 0.0 if Cfg.v.still else shake * shake * .035 * Cfg.v.shake; cam.global_basis = b * Basis.from_euler(Vector3(randf_range(-sh, sh), randf_range(-sh, sh), randf_range(-sh, sh) - lean * .05))
	# pressed against a wall: look over the shoulder rather than through the head
	var near_ := clampf(1.0 - cam.global_position.distance_to(global_position + Vector3(0, hgt, 0)) / maxf(.95 + R.z + broad * .5, .5), 0, 1); _tight = lerpf(_tight, near_, 1 - exp(-10 * d)); cam.fov = lerpf(Cfg.v.fov + (4.0 if sprinting and not Cfg.v.still else 0.0) + 8.0 * _tight, 46, a); model.set_fade(1.0 if near_ > .4 else clampf(near_ * 2.2, 0, .85)); _clear(sp, d); if level: level.follow(cam.global_position)
var combat := false; var _quiet := 0.0; var _want := 0.0; var _tight := 0.0; var _veiled := {}; var _vt := 0.0
## people standing between you and yourself thin out until they move
func _clear(_sp: PhysicsDirectSpaceState3D, d: float) -> void:
	_vt -= d; if _vt > 0: return
	_vt = .06; var on := {}; if Cfg.v.clear_view and not dead:
		var a := cam.global_position; var b := chest(); var ab := b - a; var L := maxf(ab.length_squared(), .01)
		for g: String in ["foe", "res"]: for f: Node3D in get_tree().get_nodes_in_group(g):
			if f == lock or absf(f.global_position.x - a.x) > 3 or absf(f.global_position.z - a.z) > 3 or not (f is Fighter): continue
			var m: CharacterModel = f.model; var c := f.global_position + Vector3.UP * clampf(a.y - f.global_position.y, .3, maxf(m.reach.x, .5)); var u := clampf((c - a).dot(ab) / L, 0, .82); var off := (a + ab * u).distance_to(c); if off < m.reach.y + .16: on[f] = .72 if a.distance_to(c) > .7 else .95
	for f: Variant in _veiled.keys(): if not is_instance_valid(f): _veiled.erase(f)
	for f: Node3D in on: _veiled[f] = move_toward(_veiled.get(f, 0.0), on[f], .2)
	for f: Node3D in _veiled.keys():
		if not on.has(f): _veiled[f] = move_toward(_veiled[f], 0.0, .12)
		(f as Fighter).model.veil(_veiled[f]); if _veiled[f] <= 0: _veiled.erase(f)
var _sh: SphereShape3D
func _cast(sp: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, r: float) -> Vector3:
	if _sh == null: _sh = SphereShape3D.new()
	_sh.radius = r; var q := PhysicsShapeQueryParameters3D.new(); q.shape = _sh; q.transform.origin = a; q.motion = b - a; q.collision_mask = 3; var f: float = sp.cast_motion(q)[0]; var L := a.distance_to(b); if L < .001: return a
	var dr := (b - a) / L; var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(a, b + dr * r, 3)) # the sweep ignores what it already touches, a ray does not
	if not h.is_empty(): f = minf(f, maxf(0.0, a.distance_to(h.position) - r - .02) / L)
	return a + (b - a) * f
