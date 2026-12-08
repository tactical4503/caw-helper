class_name Marcus
extends CharacterBody3D
## Marcus Vane: movement, traversal and combat.
##
## The combat state machine is a port of the ELDEN-RING-Combat-Rewrite
## sandbox (MIT): GROUND / ACT / AIR / DEAD states stepped at a fixed 60 Hz,
## one input buffer slot where the newest press wins, per-input cancel frames,
## invincibility windows, hit-stop on both sides of a blow, a roll that comes
## out when the dodge button is released (held, it sprints), guard with a
## raise delay, guard break and guard counters, four hurt levels, charge
## windows on heavies and lock-on strafing. Traversal is IRON CHOIR's own:
## physics jumps with coyote time, ledge mantling, wall jumps on marked
## panels and a plunging attack from the air.
## All timing data is in CombatData.

signal hit_landed(at: Vector3, strength: float)
signal took_hit(result: String, amount: float)
signal died
signal respawned
signal gadget_pulse(at: Vector3)
signal healed(amount: float)
signal landed(strength: float)
signal swung(action_id: String)
signal stepped(strength: float)
signal logged(text: String)

enum State { GROUND, ACT, AIR, MANTLE, DEAD }
enum Req { NONE, LIGHT, HEAVY, DODGE, JUMP, GADGET, FLASK }

const RADIUS := 0.38
const HEIGHT := 1.86

# --- Input ------------------------------------------------------------------------
class BtnState:
	var held := false
	var pressed := false
	var released := false

	func feed(down: bool) -> void:
		pressed = down and not held
		released = held and not down
		held = down


class Frame:
	var mv := Vector2.ZERO  # x right, y forward, camera-relative
	var walk := false
	var dodge := BtnState.new()
	var jump := BtnState.new()
	var light := BtnState.new()
	var heavy := BtnState.new()
	var guard := BtnState.new()
	var gadget := BtnState.new()
	var flask := BtnState.new()


var inp := Frame.new()
## When set, called every tick with `inp` to fill it instead of the devices
## (the traversal and combat tests drive Marcus through this).
var input_driver: Callable
var input_enabled := true
var cam_yaw := 0.0

# --- State --------------------------------------------------------------------------
var state: State = State.GROUND
var yaw := 0.0
var hp := CombatData.MAX_HP
var stamina := CombatData.MAX_STAMINA
var flasks := CombatData.FLASK_CHARGES
var gadget_charge := 2.0  # in segments
var speed := 0.0
var move_dir := Vector3.FORWARD
var sprinting := false
var guarding := false
var guard_t := 0.0
var guard_counter := 0.0
var buffer: Req = Req.NONE
var hit_stop := 0.0
var in_combat := false
var target: Node3D = null

# The action in progress.
var act_id := ""
var act: Dictionary = {}
var act_f := 0.0
var act_landed := 0
var act_paid := 0
## Rolls toward a direction other than facing (locked on) rotate root motion.
var act_motion_yaw := 0.0
var act_prev_motion := Vector2.ZERO
var hurt_dir := Vector3.ZERO

# Air.
var jumped := false
var air_time := 0.0
var peak := 0.0
var plunging := false
var plunge_hang := 0.0
var coyote := 0.0
var air_jump_buffer := 0.0
var wall_jump_cooldown := 0.0
var last_wall_normal := Vector3.ZERO
var air_speed := CombatData.RUN_SPEED
var air_attack_used := false

# Mantle.
var mantle_from := Vector3.ZERO
var mantle_to := Vector3.ZERO
var mantle_t := 0.0
const MANTLE_TIME := 0.42

var dodge_hold := 0.0
var dodge_armed := false
var sprint_spent := false
var dead_t := 0.0
var spawn_point := Vector3.ZERO
var spawn_yaw := 0.0
## Blade ends (world space) at the end of the last tick, for sweeps.
var _blade_prev: Array = []
var _footstep_phase := 0.0
## Bumped for every new swing so an enemy is hit once per swing.
var swing_serial := 0


func _ready() -> void:
	add_to_group("player")
	var shape := CapsuleShape3D.new()
	shape.radius = RADIUS
	shape.height = HEIGHT
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = HEIGHT * 0.5
	add_child(col)
	floor_snap_length = 0.45
	floor_max_angle = deg_to_rad(47.0)
	floor_constant_speed = true
	wall_min_slide_angle = deg_to_rad(10.0)
	safe_margin = 0.02
	collision_layer = 2
	collision_mask = 1 | 4
	spawn_point = global_position
	spawn_yaw = yaw
	rotation.y = yaw


# --- Queries ----------------------------------------------------------------------------

func facing() -> Vector3:
	return CMath.dir_of(yaw)


func right() -> Vector3:
	return Vector3(-cos(yaw), 0.0, sin(yaw))


func is_dead() -> bool:
	return state == State.DEAD


func airborne() -> bool:
	return state == State.AIR


func invincible() -> bool:
	if state == State.DEAD or state == State.MANTLE:
		return state == State.DEAD
	if state == State.ACT:
		var w: Array = act["iframes"]
		return act_f >= w[0] and act_f < w[1]
	return false


func guard_up() -> bool:
	return guarding and guard_t >= CombatData.GUARD_RAISE_FRAMES


func guard_counter_ready() -> bool:
	return guard_counter > 0.0


func feet_height_above_ground() -> float:
	if state != State.AIR:
		return 0.0
	var hit := _ray(global_position + Vector3.UP * 0.1, global_position + Vector3.DOWN * 4.0)
	if hit.is_empty():
		return 4.0
	return global_position.y - hit.position.y


# --- Main loop ------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	_read_input()
	step()


func _read_input() -> void:
	if input_driver.is_valid():
		input_driver.call(inp)
		return
	if not input_enabled:
		for b in [inp.dodge, inp.jump, inp.light, inp.heavy, inp.guard, inp.gadget, inp.flask]:
			b.feed(false)
		inp.mv = Vector2.ZERO
		return
	inp.mv = Input.get_vector("move_left", "move_right", "move_back", "move_forward")
	inp.walk = Input.is_action_pressed("walk")
	inp.dodge.feed(Input.is_action_pressed("dodge"))
	inp.jump.feed(Input.is_action_pressed("jump"))
	inp.light.feed(Input.is_action_pressed("attack_light"))
	inp.heavy.feed(Input.is_action_pressed("attack_heavy"))
	inp.guard.feed(Input.is_action_pressed("guard"))
	inp.gadget.feed(Input.is_action_pressed("gadget"))
	inp.flask.feed(Input.is_action_pressed("flask"))


func wish() -> Vector3:
	if inp.mv.length() < CombatData.STICK_DEADZONE:
		return Vector3.ZERO
	var f := CMath.dir_of(cam_yaw)
	# With yaw 0 facing +Z, the camera's right is -X.
	var r := Vector3(-cos(cam_yaw), 0.0, sin(cam_yaw))
	return (f * inp.mv.y + r * inp.mv.x).normalized()


func tilt() -> float:
	return minf(inp.mv.length(), 1.0)


func step() -> void:
	const DT := CombatData.DT
	const DF := CombatData.DF
	if state == State.DEAD:
		dead_t += DT
		velocity = Vector3.ZERO
		if dead_t >= 3.6:
			respawn()
		return
	_read_buttons()
	if hit_stop > 0.0:
		hit_stop -= DT
		return
	guard_counter = maxf(guard_counter - DF, 0.0)
	wall_jump_cooldown = maxf(wall_jump_cooldown - DT, 0.0)

	var regen := false
	match state:
		State.GROUND:
			regen = _ground()
		State.ACT:
			regen = _act()
		State.AIR:
			_air()
		State.MANTLE:
			_mantle()
	if regen:
		var mult := CombatData.GUARD_REGEN_MULT if guarding else 1.0
		stamina = minf(stamina + CombatData.STAMINA_REGEN * mult * DT, CombatData.MAX_STAMINA)
	rotation.y = yaw
	_attacks()
	_validate_target()


func _read_buttons() -> void:
	var listening := true
	var listening_dodge := true
	if state == State.ACT:
		listening = act_f >= act["input_from"]
		listening_dodge = act_f >= act["input_dodge_from"]
	if inp.dodge.pressed:
		dodge_hold = 0.0
		dodge_armed = true
	if inp.dodge.held:
		dodge_hold += CombatData.DF
	if inp.dodge.released:
		if dodge_armed and dodge_hold < CombatData.SPRINT_HOLD_FRAMES and listening_dodge:
			buffer = Req.DODGE
		dodge_armed = false
		dodge_hold = 0.0
		sprint_spent = false
	if listening:
		if inp.jump.pressed:
			buffer = Req.JUMP
			air_jump_buffer = 0.14
		if inp.flask.pressed:
			buffer = Req.FLASK
		if inp.gadget.pressed:
			buffer = Req.GADGET
		if inp.heavy.pressed:
			buffer = Req.HEAVY
		if inp.light.pressed:
			buffer = Req.LIGHT
	elif inp.jump.pressed:
		air_jump_buffer = 0.14


func _sprint_held() -> bool:
	return inp.dodge.held and dodge_hold >= CombatData.SPRINT_HOLD_FRAMES


# --- Ground -------------------------------------------------------------------------------------

func _ground() -> bool:
	const DT := CombatData.DT
	var w := wish()
	if buffer != Req.NONE:
		var req := buffer
		buffer = Req.NONE
		if _start_from_neutral(req, w):
			return false

	var was_sprinting := sprinting
	sprinting = _sprint_held() and w != Vector3.ZERO and not sprint_spent and stamina > 0.0
	if sprinting and in_combat:
		stamina -= CombatData.SPRINT_DRAIN * DT
		if stamina <= 0.0:
			stamina = 0.0
			sprinting = false
			sprint_spent = true
	if was_sprinting and w == Vector3.ZERO and speed > CombatData.RUN_SPEED + 0.5:
		start("sprint_stop")
		return true

	if inp.guard.held and not sprinting:
		guarding = true
		guard_t += CombatData.DF
	else:
		guarding = false
		guard_t = 0.0

	var locked := target != null and not sprinting
	var target_speed := 0.0
	if w != Vector3.ZERO:
		if sprinting:
			target_speed = CombatData.SPRINT_SPEED
		elif inp.walk or tilt() < CombatData.WALK_TILT or guarding:
			target_speed = CombatData.WALK_SPEED
		elif locked:
			var along := w.dot(facing())
			if along > cos(PI / 4.0):
				target_speed = CombatData.RUN_SPEED
			elif along < -cos(PI / 4.0):
				target_speed = CombatData.RUN_BACK_SPEED
			else:
				target_speed = CombatData.RUN_SIDE_SPEED
		else:
			target_speed = CombatData.RUN_SPEED
	var rate := CombatData.ACCEL if target_speed > speed else CombatData.DECEL
	speed = CMath.approach(speed, target_speed, rate * DT)

	if locked:
		var goal := _yaw_to(target.global_position)
		yaw = CMath.turn_toward(yaw, goal, deg_to_rad(CombatData.TURN_LOCKED) * DT)
		if w != Vector3.ZERO:
			move_dir = w
	elif w != Vector3.ZERO:
		var turn := CombatData.TURN_SPRINT if sprinting else CombatData.TURN_RUN
		# Turning from a standstill is immediate enough to feel responsive.
		if speed < 1.0:
			turn *= 2.0
		yaw = CMath.turn_toward(yaw, CMath.yaw_of(w), deg_to_rad(turn) * DT)
		move_dir = facing()

	_move(move_dir * speed)
	if not is_on_floor():
		coyote += DT
		if coyote > CombatData.COYOTE_TIME:
			_enter_air(false)
	else:
		coyote = 0.0
		_footsteps()
	return not sprinting


func _start_from_neutral(req: Req, w: Vector3) -> bool:
	match req:
		Req.DODGE:
			if stamina > 0.0:
				_start_dodge(w)
				return true
		Req.JUMP:
			if _try_mantle(false):
				return true
			_start_jump(w)
			return true
		Req.FLASK:
			if flasks > 0:
				start("flask")
				return true
		Req.GADGET:
			if gadget_charge >= 2.0:
				start("gadget")
				return true
		Req.LIGHT:
			if stamina > 0.0:
				start("run_attack" if sprinting else "light1")
				return true
		Req.HEAVY:
			if stamina > 0.0:
				start("guard_counter" if guard_counter_ready() else "heavy_charge")
				return true
	return false


func _footsteps() -> void:
	if speed < 0.5:
		_footstep_phase = 0.0
		return
	var stride := 1.55 if speed < 7.0 else 2.1
	_footstep_phase += speed * CombatData.DT / stride
	if _footstep_phase >= 0.5:
		_footstep_phase -= 0.5
		stepped.emit(clampf(speed / CombatData.SPRINT_SPEED, 0.2, 1.0))


func _move(horizontal: Vector3) -> void:
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	velocity.y = -2.0 if is_on_floor() else maxf(velocity.y - CombatData.GRAVITY * CombatData.DT, -CombatData.TERMINAL_VELOCITY)
	move_and_slide()


func _yaw_to(p: Vector3) -> float:
	var to := p - global_position
	to.y = 0.0
	if to.length() < 0.01:
		return yaw
	return CMath.yaw_of(to)


# --- Actions ---------------------------------------------------------------------------------------

func start(id: String, motion_yaw := 0.0) -> void:
	act_id = id
	act = CombatData.get_action(id)
	act_f = 0.0
	act_landed = 0
	act_paid = 0
	act_motion_yaw = motion_yaw
	act_prev_motion = Vector2.ZERO
	_blade_prev = []
	swing_serial += 1
	state = State.ACT
	sprinting = false
	guarding = false
	guard_t = 0.0
	match id:
		"roll":
			stamina -= CombatData.ROLL_COST
		"backstep":
			stamina -= CombatData.BACKSTEP_COST
	if not act["hits"].is_empty():
		swung.emit(id)


func _spend(amount: float) -> void:
	stamina = maxf(stamina - amount, -20.0)


func _start_dodge(w: Vector3) -> void:
	if w == Vector3.ZERO:
		start("backstep")
		return
	if target != null:
		# Locked on: roll toward the stick but keep facing the target.
		start("roll", CMath.angle_diff(yaw, CMath.yaw_of(w)))
	else:
		yaw = CMath.yaw_of(w)
		move_dir = w
		start("roll")


func _start_jump(w: Vector3) -> void:
	if in_combat:
		_spend(CombatData.JUMP_COST)
	var h := w * maxf(speed, CombatData.WALK_SPEED if w != Vector3.ZERO else 0.0)
	if sprinting:
		h = w * CombatData.SPRINT_SPEED
	if w != Vector3.ZERO and target == null:
		yaw = CMath.yaw_of(w)
	velocity = Vector3(h.x, CombatData.JUMP_VELOCITY, h.z)
	air_speed = maxf(h.length(), CombatData.RUN_SPEED)
	_enter_air(true)


func _act() -> bool:
	const DT := CombatData.DT
	const DF := CombatData.DF
	var w := wish()

	# Letting go inside the charge window swaps to the quick heavy.
	var charge: Array = act["charge"]
	if not charge.is_empty() and act_f >= charge[0] and act_f < charge[1] and not inp.heavy.held:
		start("heavy")
		return false

	act_f += DF
	var hits: Array = act["hits"]
	for i in hits.size():
		var hit: Dictionary = hits[i]
		if act_paid & (1 << i) == 0 and act_f >= hit["from"]:
			_spend(hit["stamina"])
			act_paid |= 1 << i

	if act_id == "flask" and act_f >= 26.0 and act_paid & 0x100 == 0:
		act_paid |= 0x100
		flasks -= 1
		var before := hp
		hp = minf(hp + CombatData.FLASK_HEAL, CombatData.MAX_HP)
		healed.emit(hp - before)
	if act_id == "gadget" and act_f >= 11.0 and act_paid & 0x200 == 0:
		act_paid |= 0x200
		gadget_charge -= 2.0
		_pulse()

	var fixed := target != null and (act_id == "roll" or act_id == "backstep")
	if CombatData.can_turn(act, act_f) and not fixed:
		var goal := yaw
		var has_goal := false
		if target != null:
			goal = _yaw_to(target.global_position)
			has_goal = true
		elif w != Vector3.ZERO:
			goal = CMath.yaw_of(w)
			has_goal = true
		if has_goal:
			yaw = CMath.turn_toward(yaw, goal, deg_to_rad(CombatData.turn_rate(act, act_f)) * DT)

	var m := CombatData.motion_at(act, act_f)
	var dm := m - act_prev_motion
	act_prev_motion = m
	var my := yaw + act_motion_yaw
	var fwd := CMath.dir_of(my)
	var rgt := Vector3(-cos(my), 0.0, sin(my))
	var step_v := (fwd * dm.x + rgt * dm.y) / DT
	# Root motion should not shove Marcus through an enemy he is hitting.
	if target != null and dm.x > 0.0 and global_position.distance_to(target.global_position) < 1.5:
		step_v *= 0.2
	_move(step_v)
	if not is_on_floor() and not _floor_below(0.6):
		_enter_air(false)
		return false

	if buffer != Req.NONE:
		var c: Dictionary = act["cancel"]
		var key := ""
		match buffer:
			Req.LIGHT: key = "light"
			Req.HEAVY: key = "heavy"
			Req.DODGE: key = "dodge"
			Req.JUMP: key = "jump"
			Req.GADGET: key = "gadget"
			Req.FLASK: key = "light"
		if act_f >= c[key]:
			var req := buffer
			buffer = Req.NONE
			if _chain(req, w):
				return false

	var c2: Dictionary = act["cancel"]
	var regen: bool = act_f >= c2["move"]
	if inp.guard.held and act_f >= c2["guard"]:
		state = State.GROUND
		speed = 0.0
	elif w != Vector3.ZERO and act_f >= c2["move"]:
		state = State.GROUND
		move_dir = w
		speed = act["exit_speed"]
	elif act_f >= act["total"]:
		state = State.GROUND
		speed = 0.0
	return regen


func _chain(req: Req, w: Vector3) -> bool:
	match req:
		Req.DODGE:
			if stamina > 0.0:
				_start_dodge(w)
				return true
		Req.JUMP:
			if _try_mantle(false):
				return true
			_start_jump(w)
			return true
		Req.LIGHT:
			if stamina <= 0.0:
				return false
			var next := "light1"
			match act_id:
				"light1": next = "light2"
				"light2": next = "light3"
				"roll", "backstep": next = "roll_attack"
			start(next)
			return true
		Req.HEAVY:
			if stamina <= 0.0:
				return false
			start("guard_counter" if guard_counter_ready() else "heavy_charge")
			return true
		Req.GADGET:
			if gadget_charge >= 2.0:
				start("gadget")
				return true
		Req.FLASK:
			if flasks > 0:
				start("flask")
				return true
	return false


func _floor_below(dist: float) -> bool:
	return not _ray(global_position + Vector3.UP * 0.2, global_position + Vector3.DOWN * dist).is_empty()


# --- Air ---------------------------------------------------------------------------------------------

func _enter_air(from_jump: bool) -> void:
	if state != State.AIR:
		peak = global_position.y
		air_attack_used = false
	state = State.AIR
	jumped = from_jump
	air_time = 0.0
	plunging = false
	plunge_hang = 0.0
	sprinting = false
	guarding = false
	if not from_jump:
		air_speed = maxf(Vector2(velocity.x, velocity.z).length(), CombatData.RUN_SPEED)
		velocity.y = minf(velocity.y, 0.0)


func _air() -> void:
	const DT := CombatData.DT
	air_time += DT
	air_jump_buffer = maxf(air_jump_buffer - DT, 0.0)
	peak = maxf(peak, global_position.y)
	var w := wish()

	# A late jump just after walking off a ledge still counts.
	if not jumped and air_time <= CombatData.COYOTE_TIME and buffer == Req.JUMP:
		buffer = Req.NONE
		_start_jump(w)
		return

	if plunging:
		plunge_hang -= DT
		if plunge_hang > 0.0:
			velocity = Vector3(velocity.x * 0.9, maxf(velocity.y * 0.5, 0.5), velocity.z * 0.9)
		else:
			velocity = Vector3(velocity.x * 0.96, -CombatData.PLUNGE_SPEED, velocity.z * 0.96)
		move_and_slide()
		if is_on_floor():
			_land()
		return

	if buffer == Req.LIGHT or buffer == Req.HEAVY:
		buffer = Req.NONE
		if not air_attack_used and feet_height_above_ground() > 1.0:
			air_attack_used = true
			plunging = true
			plunge_hang = 0.12
			_blade_prev = []
			swing_serial += 1
			swung.emit("plunge")
	elif buffer == Req.DODGE or buffer == Req.GADGET or buffer == Req.FLASK:
		buffer = Req.NONE

	# Jump presses in the air: wall jump, mantle, or remembered until landing.
	if air_jump_buffer > 0.0:
		if _try_wall_jump():
			air_jump_buffer = 0.0
			buffer = Req.NONE
		elif _try_mantle(true):
			air_jump_buffer = 0.0
			buffer = Req.NONE
			return
	if buffer == Req.JUMP:
		buffer = Req.NONE

	# Steering.
	var hv := Vector2(velocity.x, velocity.z)
	if w != Vector3.ZERO:
		var goal := Vector2(w.x, w.z) * air_speed
		hv = hv.move_toward(goal, CombatData.AIR_ACCEL * DT)
		if target == null:
			yaw = CMath.turn_toward(yaw, CMath.yaw_of(w), deg_to_rad(540.0) * DT)
	if target != null:
		yaw = CMath.turn_toward(yaw, _yaw_to(target.global_position), deg_to_rad(CombatData.TURN_LOCKED) * DT)
	velocity.x = hv.x
	velocity.z = hv.y
	velocity.y = maxf(velocity.y - CombatData.GRAVITY * DT, -CombatData.TERMINAL_VELOCITY)
	move_and_slide()
	# Holding toward a ledge while falling past it grabs it.
	if velocity.y < 0.0 and w != Vector3.ZERO and _try_mantle(true, true):
		return
	if is_on_floor() and velocity.y <= 0.0:
		_land()


func _land() -> void:
	var drop := peak - global_position.y
	velocity.y = 0.0
	var hv := Vector2(velocity.x, velocity.z)
	speed = hv.length()
	if speed > 0.1:
		move_dir = Vector3(hv.x, 0.0, hv.y).normalized()
	if plunging:
		plunging = false
		start("plunge_land")
		landed.emit(1.0)
		return
	if drop >= CombatData.FALL_DEATH:
		landed.emit(1.0)
		_take_damage(hp + 1.0)
		return
	if drop >= CombatData.FALL_DAMAGE_START:
		var share := (drop - CombatData.FALL_DAMAGE_START) / (CombatData.FALL_DEATH - CombatData.FALL_DAMAGE_START)
		_take_damage(CombatData.MAX_HP * lerpf(0.2, 0.8, share))
		if state == State.DEAD:
			return
	if drop >= CombatData.FALL_HEAVY_LANDING:
		start("land_heavy")
		landed.emit(0.8)
	elif drop > 0.6:
		start("land_light")
		landed.emit(0.35)
	else:
		state = State.GROUND
		landed.emit(0.15)
	# A jump pressed just before touching down comes out on landing.
	if air_jump_buffer > 0.0:
		air_jump_buffer = 0.0
		buffer = Req.JUMP


func _try_wall_jump() -> bool:
	if wall_jump_cooldown > 0.0 or air_time < 0.08:
		return false
	var origin := global_position + Vector3.UP * 1.0
	for d in [facing(), -facing(), right(), -right()]:
		var hit := _ray(origin, origin + d * (RADIUS + 0.45))
		if hit.is_empty():
			continue
		var n: Vector3 = hit.normal
		if absf(n.y) > 0.3:
			continue
		var col: Object = hit.collider
		if not (col is Node and (col as Node).is_in_group("wall_jump")):
			continue
		n.y = 0.0
		n = n.normalized()
		if last_wall_normal.dot(n) > 0.9 and air_time < 0.5:
			continue
		velocity = n * CombatData.WALL_JUMP_OUT + Vector3.UP * CombatData.WALL_JUMP_UP
		yaw = CMath.yaw_of(n)
		air_speed = CombatData.RUN_SPEED
		last_wall_normal = n
		wall_jump_cooldown = 0.22
		peak = global_position.y
		air_time = 0.0
		jumped = true
		landed.emit(0.3)
		return true
	return false


## Climbs onto a ledge in front of Marcus if its top is within reach.
func _try_mantle(in_air: bool, grab_only := false) -> bool:
	var dir := facing()
	var w := wish()
	if w != Vector3.ZERO:
		dir = w
	var origin := global_position + Vector3.UP * 0.55
	var wall := _ray(origin, origin + dir * (RADIUS + 0.7))
	if wall.is_empty():
		# The wall may start above the knees (a waist-high block).
		origin = global_position + Vector3.UP * 1.2
		wall = _ray(origin, origin + dir * (RADIUS + 0.7))
		if wall.is_empty():
			return false
	var n: Vector3 = wall.normal
	if absf(n.y) > 0.35:
		return false
	var flat := Vector3(-n.x, 0.0, -n.z).normalized()
	var top_from: Vector3 = wall.position + flat * 0.4 + Vector3.UP * (CombatData.MANTLE_MAX + 0.5)
	top_from.y = global_position.y + CombatData.MANTLE_MAX + 0.4
	var top := _ray(top_from, top_from + Vector3.DOWN * (CombatData.MANTLE_MAX + 1.0))
	if top.is_empty() or top.normal.y < 0.75:
		return false
	var rise: float = top.position.y - global_position.y
	var lo := -0.2 if in_air else CombatData.MANTLE_MIN
	var hi := 1.7 if in_air else CombatData.MANTLE_MAX
	if grab_only:
		lo = 0.3
		hi = 1.5
	if rise < lo or rise > hi:
		return false
	# Room to stand at the top.
	var head := _ray(top.position + Vector3.UP * 0.1, top.position + Vector3.UP * 1.8)
	if not head.is_empty():
		return false
	mantle_from = global_position
	mantle_to = top.position + flat * 0.25 + Vector3.UP * 0.02
	mantle_t = 0.0
	yaw = CMath.yaw_of(flat)
	state = State.MANTLE
	velocity = Vector3.ZERO
	plunging = false
	landed.emit(0.25)
	return true


func _mantle() -> void:
	mantle_t += CombatData.DT / MANTLE_TIME
	var t := minf(mantle_t, 1.0)
	# Up first, then over the lip.
	var up_t := minf(t / 0.6, 1.0)
	var over_t := clampf((t - 0.45) / 0.55, 0.0, 1.0)
	up_t = 1.0 - pow(1.0 - up_t, 2.0)
	var p := mantle_from
	p.y = lerpf(mantle_from.y, mantle_to.y, up_t)
	var flat_from := Vector3(mantle_from.x, 0.0, mantle_from.z)
	var flat_to := Vector3(mantle_to.x, 0.0, mantle_to.z)
	var f := flat_from.lerp(flat_to, over_t * over_t * (3.0 - 2.0 * over_t))
	global_position = Vector3(f.x, p.y, f.z)
	if t >= 1.0:
		global_position = mantle_to
		state = State.GROUND
		speed = 0.0
		velocity = Vector3.ZERO
		peak = global_position.y


func mantle_progress() -> float:
	return clampf(mantle_t, 0.0, 1.0)


# --- Offence ----------------------------------------------------------------------------------------

## The blade segment (world space) this tick if a hit window is open.
func _live_hit() -> Dictionary:
	if plunging and plunge_hang <= 0.0:
		return {"mv": 1.1, "stop": 0.08, "radius": 0.2, "poise": 30.0, "level": CombatData.Hurt.MIDDLE, "index": 30}
	if state != State.ACT:
		return {}
	var hits: Array = act["hits"]
	for i in hits.size():
		var h: Dictionary = hits[i]
		if act_f >= h["from"] and act_f < h["to"] and act_landed & (1 << i) == 0:
			var out := h.duplicate()
			out["index"] = i
			return out
	return {}


func blade_world(frame: float) -> Array:
	var pose: Array
	if plunging:
		pose = [CMath.cs(0.0, 1.4, 0.4), CMath.cs_dir(0.0, -80.0), 2.0]
	else:
		pose = CombatData.sword_at(act, frame)
	var grip: Vector3 = pose[0]
	var dir: Vector3 = pose[1]
	return [to_global(grip + dir * CombatData.BLADE_CUT_FROM), to_global(grip + dir * CombatData.BLADE_LENGTH)]


func _attacks() -> void:
	var hit := _live_hit()
	if hit.is_empty():
		_blade_prev = []
		return
	var now := blade_world(act_f)
	var sweep: Array = []
	if _blade_prev.is_empty():
		sweep = [now]
	else:
		for i in CombatData.SWEEP_STEPS:
			var t := float(i) / float(CombatData.SWEEP_STEPS - 1)
			sweep.append([(_blade_prev[0] as Vector3).lerp(now[0], t), (_blade_prev[1] as Vector3).lerp(now[1], t)])
	_blade_prev = now
	for e in get_tree().get_nodes_in_group("enemies"):
		var enemy := e as Enemy
		var key := "%d:%d" % [swing_serial, int(hit["index"])]
		if enemy == null or not enemy.alive() or enemy.last_hit_key == key:
			continue
		var contact: Variant = enemy.blade_contact(sweep, hit["radius"])
		if contact == null:
			continue
		var damage: float = CombatData.WEAPON_ATTACK * hit["mv"]
		var from := global_position
		enemy.last_hit_key = key
		var outcome := enemy.take_hit(damage, hit["poise"], hit["level"], from)
		if not plunging:
			act_landed |= 1 << int(hit["index"])
		var stop: float = hit["stop"]
		hit_stop = stop
		enemy.hit_stop = stop
		gadget_charge = minf(gadget_charge + CombatData.GADGET_PER_HIT, float(CombatData.GADGET_SEGMENTS))
		hit_landed.emit(contact as Vector3, clampf(float(hit["mv"]) / 2.0, 0.3, 1.0))
		if outcome != "":
			logged.emit(outcome)


func _pulse() -> void:
	gadget_pulse.emit(global_position)
	for e in get_tree().get_nodes_in_group("enemies"):
		var enemy := e as Enemy
		if enemy == null or not enemy.alive():
			continue
		var d := enemy.global_position.distance_to(global_position)
		if d <= CombatData.GADGET_RADIUS and absf(enemy.global_position.y - global_position.y) < 2.5:
			var outcome := enemy.take_hit(60.0, 999.0, CombatData.Hurt.LARGE, global_position)
			enemy.hit_stop = 0.1
			logged.emit("Dead Frequency" + (" - " + outcome if outcome != "" else ""))


# --- Defence -------------------------------------------------------------------------------------------

## An enemy's strike reaching Marcus. `info`: damage, stamina, from, low, level.
func receive_hit(info: Dictionary) -> String:
	if state == State.DEAD:
		return "ignored"
	if invincible():
		return "dodged"
	if info.get("low", false) and feet_height_above_ground() > CombatData.JUMP_CLEARANCE:
		return "jumped"
	var from: Vector3 = info["from"]
	var to_attacker := from - global_position
	to_attacker.y = 0.0
	var front := to_attacker.normalized().dot(facing()) >= cos(deg_to_rad(CombatData.GUARD_ARC_DEG))
	if state == State.GROUND and guard_up() and front:
		stamina -= info["stamina"] * CombatData.GUARD_STAMINA_TAKEN
		hp -= info["damage"] * 0.1
		if stamina <= 0.0:
			stamina = 0.0
			start("guard_break")
			took_hit.emit("guard_broken", 0.0)
			return "guard_broken"
		start("guard_hit")
		guard_counter = CombatData.GUARD_COUNTER_WINDOW + CombatData.get_action("guard_hit")["total"]
		took_hit.emit("blocked", 0.0)
		return "blocked"
	_take_damage(info["damage"])
	if state == State.DEAD:
		return "killed"
	var level: int = info["level"]
	if state == State.AIR:
		level = maxi(level, CombatData.Hurt.MIDDLE)
	# Face the blow so the stagger animations read the right way.
	hurt_dir = -to_attacker.normalized()
	if to_attacker.length() > 0.01:
		yaw = CMath.yaw_of(to_attacker)
	plunging = false
	start("hurt_%d" % level)
	took_hit.emit("hit", info["damage"])
	return "hit"


func _take_damage(amount: float) -> void:
	hp -= amount
	if hp <= 0.0:
		hp = 0.0
		state = State.DEAD
		dead_t = 0.0
		target = null
		velocity = Vector3.ZERO
		died.emit()


func respawn() -> void:
	global_position = spawn_point
	yaw = spawn_yaw
	rotation.y = yaw
	hp = CombatData.MAX_HP
	stamina = CombatData.MAX_STAMINA
	flasks = CombatData.FLASK_CHARGES
	state = State.GROUND
	speed = 0.0
	velocity = Vector3.ZERO
	buffer = Req.NONE
	target = null
	respawned.emit()


# --- Lock-on ----------------------------------------------------------------------------------------------

func toggle_lock(camera_forward: Vector3) -> void:
	if target != null:
		target = null
		return
	target = _best_target(camera_forward, null)


## Picks the enemy nearest the centre of view; `side` > 0 picks the nearest
## one to the right of the current target instead, < 0 to the left.
func _best_target(camera_forward: Vector3, exclude: Node3D, side := 0.0) -> Node3D:
	var best: Node3D = null
	var best_score := INF
	var cf := Vector3(camera_forward.x, 0.0, camera_forward.z).normalized()
	var cr := Vector3(-cf.z, 0.0, cf.x)
	for e in get_tree().get_nodes_in_group("enemies"):
		var enemy := e as Enemy
		if enemy == null or not enemy.alive() or enemy == exclude:
			continue
		var to := enemy.global_position - global_position
		var d := to.length()
		if d > CombatData.LOCK_ON_RANGE or d < 0.01:
			continue
		var flat := Vector3(to.x, 0.0, to.z).normalized()
		var ang := acos(clampf(flat.dot(cf), -1.0, 1.0))
		if side == 0.0 and ang > deg_to_rad(80.0):
			continue
		var score := ang * 6.0 + d * 0.15
		if side != 0.0:
			# Right of the camera is -cr in this yaw convention.
			var lateral := -flat.dot(cr)
			if signf(lateral) != signf(side):
				continue
			score = absf(lateral) * 2.0 + d * 0.1
		if score < best_score:
			best_score = score
			best = enemy
	return best


func switch_target(camera_forward: Vector3, side: float) -> void:
	if target == null:
		return
	var next := _best_target(camera_forward, target, side)
	if next != null:
		target = next


func _validate_target() -> void:
	if target == null:
		return
	var enemy := target as Enemy
	if enemy == null or not enemy.alive() or global_position.distance_to(target.global_position) > CombatData.LOCK_BREAK_RANGE:
		target = null


# --- Utilities ---------------------------------------------------------------------------------------------

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	q.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)
