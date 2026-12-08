class_name CombatData
## Every action Marcus can perform, as data: length, input and cancel windows,
## invincibility, hits, charge window, turning rules, root motion and the path
## of THE LAST WORD through the action.
##
## The structure follows the ELDEN-RING-Combat-Rewrite sandbox (MIT): actions
## are timed in 30 fps animation frames and stepped by a 60 Hz simulation, the
## next input waits in a single buffer slot (newest press wins), each kind of
## input has its own earliest cancel frame, and an attack only lands when the
## blade itself sweeps through the target. The numbers here are IRON CHOIR's
## own, tuned for a colossal two-handed sword; none come from that game.
##
## Sword keys are [frame, right, up, forward, yaw, pitch, hands]:
## the grip position in character space (metres, feet at the origin), the
## blade direction (degrees: yaw toward the right, pitch up) and how many
## hands are on the grip. The rig and the hit test both read these keys, so
## the blade that is drawn is the blade that hits.

const ANIM_FPS := 30.0
const TICK_HZ := 60
const DT := 1.0 / 60.0
const DF := ANIM_FPS * DT  # animation frames per tick

# --- Character --------------------------------------------------------------
const MAX_HP := 115.0
const MAX_STAMINA := 100.0
const STAMINA_REGEN := 45.0
const GUARD_REGEN_MULT := 0.5
const SPRINT_DRAIN := 11.0
const GUARD_STAMINA_TAKEN := 0.55
const ROLL_COST := 14.0
const BACKSTEP_COST := 9.0
const JUMP_COST := 8.0
const FLASK_CHARGES := 3
const FLASK_HEAL := 48.0

# --- Locomotion ---------------------------------------------------------------
const WALK_SPEED := 2.3
const RUN_SPEED := 6.0
const RUN_SIDE_SPEED := 4.6
const RUN_BACK_SPEED := 4.0
const SPRINT_SPEED := 8.6
const ACCEL := 30.0
const DECEL := 36.0
const AIR_ACCEL := 14.0
const WALK_TILT := 0.55
const STICK_DEADZONE := 0.12
const TURN_RUN := 900.0
const TURN_SPRINT := 420.0
const TURN_LOCKED := 720.0
const TURN_ACTION_DEFAULT := 360.0
## The dodge button rolls on release, and only for a press shorter than this
## many frames. Held longer, it sprints.
const SPRINT_HOLD_FRAMES := 9.0

# --- Air ------------------------------------------------------------------------
const GRAVITY := 22.0
const TERMINAL_VELOCITY := 40.0
const JUMP_VELOCITY := 8.0
const COYOTE_TIME := 0.12
const WALL_JUMP_UP := 7.6
const WALL_JUMP_OUT := 6.4
## Feet above the ground at which a low sweep passes underneath.
const JUMP_CLEARANCE := 0.35
const FALL_HEAVY_LANDING := 7.0
const FALL_DAMAGE_START := 13.0
const FALL_DEATH := 22.0
const PLUNGE_SPEED := 18.0
const MANTLE_MIN := 0.7
const MANTLE_MAX := 2.3

# --- Combat ---------------------------------------------------------------------
const WEAPON_ATTACK := 100.0
const GUARD_COUNTER_WINDOW := 20.0
const GUARD_RAISE_FRAMES := 4.0
const GUARD_ARC_DEG := 80.0
const LOCK_ON_RANGE := 18.0
const LOCK_BREAK_RANGE := 26.0
## Blade from guard to tip, and the part of it that cuts.
const BLADE_LENGTH := 1.72
const BLADE_CUT_FROM := 0.32
const SWEEP_STEPS := 5
const GADGET_SEGMENTS := 4
const GADGET_PER_HIT := 0.34
const GADGET_RADIUS := 5.5

const NEVER := 9999.0

enum Hurt { SMALL, MIDDLE, LARGE, KNOCKDOWN }

# Ready stance: the blade held low and forward in the right hand, as in the
# key art.
const READY := [0, 0.34, 0.98, 0.3, 28.0, -42.0, 1]


static func _cancel(light: float, heavy: float, dodge: float, jump: float, guard: float, move: float) -> Dictionary:
	return {"light": light, "heavy": heavy, "dodge": dodge, "jump": jump, "guard": guard, "move": move, "gadget": maxf(dodge, 0.0)}


static func _hit(from: float, to: float, mv: float, stop: float, radius: float, stamina: float, poise: float, level: int) -> Dictionary:
	return {"from": from, "to": to, "mv": mv, "stop": stop, "radius": radius, "stamina": stamina, "poise": poise, "level": level}


static var _table: Dictionary = {}


static func get_action(id: String) -> Dictionary:
	if _table.is_empty():
		_build()
	return _table[id]


static func has_action(id: String) -> bool:
	if _table.is_empty():
		_build()
	return _table.has(id)


static func all_ids() -> Array:
	if _table.is_empty():
		_build()
	return _table.keys()


static func _add(id: String, d: Dictionary) -> void:
	var base := {
		"id": id, "total": 30.0, "input_from": 0.0, "input_dodge_from": 0.0,
		"cancel": _cancel(NEVER, NEVER, NEVER, NEVER, NEVER, NEVER),
		"iframes": [0.0, 0.0], "hits": [], "charge": [], "no_turn": [], "turn": [],
		"motion": [], "sword": [], "body": id, "airborne": false, "exit_speed": 0.0,
	}
	for k in d:
		base[k] = d[k]
	_table[id] = base


static func _build() -> void:
	# --- Evasion ------------------------------------------------------------------
	_add("roll", {
		"total": 27.0, "input_from": 6.0, "input_dodge_from": 10.0,
		"cancel": _cancel(17.0, 17.0, 19.0, 19.0, 19.0, 21.0),
		"iframes": [2.0, 15.0], "no_turn": [[2.0, 27.0]],
		"motion": [[0, 0.0, 0.0], [3, 0.5, 0.0], [12, 3.0, 0.0], [18, 3.7, 0.0], [27, 3.9, 0.0]],
		"sword": [[0, 0.2, 1.05, 0.25, 10.0, 70.0, 1], [27, 0.3, 1.0, 0.25, 25.0, -40.0, 1]],
		"exit_speed": RUN_SPEED,
	})
	_add("backstep", {
		"total": 21.0, "input_from": 5.0, "input_dodge_from": 8.0,
		"cancel": _cancel(12.0, 12.0, 14.0, 14.0, 14.0, 16.0),
		"iframes": [1.0, 9.0], "no_turn": [[0.0, 21.0]],
		"motion": [[0, 0.0, 0.0], [4, -1.0, 0.0], [10, -2.1, 0.0], [21, -2.3, 0.0]],
		"sword": [[0, 0.3, 1.1, 0.25, 30.0, -20.0, 2], [21, 0.34, 0.98, 0.3, 28.0, -42.0, 1]],
	})
	_add("sprint_stop", {
		"total": 15.0, "input_from": 0.0,
		"cancel": _cancel(6.0, 6.0, 4.0, 4.0, 6.0, 10.0),
		"motion": [[0, 0.0, 0.0], [6, 0.9, 0.0], [15, 1.1, 0.0]],
		"sword": [[0, 0.35, 0.95, -0.1, 160.0, -35.0, 1], [15, 0.34, 0.98, 0.3, 28.0, -42.0, 1]],
	})

	# --- Landing --------------------------------------------------------------------
	_add("land_light", {
		"total": 8.0, "cancel": _cancel(1.0, 1.0, 1.0, 1.0, 1.0, 2.0),
		"sword": [READY, [8] + READY.slice(1)], "exit_speed": RUN_SPEED,
	})
	_add("land_heavy", {
		"total": 26.0, "cancel": _cancel(14.0, 14.0, 10.0, 16.0, 14.0, 20.0),
		"sword": [[0, 0.4, 0.7, 0.35, 30.0, -70.0, 1], [26] + READY.slice(1)],
	})

	# --- Light chain: a forehand diagonal, a rising backhand, an overhead slam --------
	_add("light1", {
		"total": 40.0, "input_from": 7.0, "input_dodge_from": 7.0,
		"cancel": _cancel(22.0, 24.0, 19.0, 28.0, 28.0, 31.0),
		"hits": [_hit(12.5, 18.0, 1.0, 0.07, 0.16, 16.0, 22.0, Hurt.SMALL)],
		"no_turn": [[11.0, 22.0]], "turn": [[0.0, 11.0, 600.0]],
		"motion": [[0, 0.0, 0.0], [8, 0.1, 0.0], [16, 0.9, 0.0], [24, 1.05, 0.0]],
		"sword": [
			READY,
			[8, 0.48, 1.52, 0.0, 120.0, 38.0, 2],
			[12.5, 0.42, 1.38, 0.42, 62.0, 12.0, 2],
			[15.2, 0.02, 1.18, 0.62, 2.0, -4.0, 2],
			[18, -0.38, 0.95, 0.45, -66.0, -22.0, 2],
			[27, -0.36, 0.86, 0.3, -84.0, -40.0, 2],
			[40, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})
	_add("light2", {
		"total": 42.0, "input_from": 7.0, "input_dodge_from": 7.0,
		"cancel": _cancel(23.0, 25.0, 20.0, 29.0, 29.0, 32.0),
		"hits": [_hit(13.0, 19.0, 1.05, 0.07, 0.16, 16.0, 22.0, Hurt.SMALL)],
		"no_turn": [[12.0, 23.0]], "turn": [[0.0, 12.0, 600.0]],
		"motion": [[0, 0.0, 0.0], [8, 0.1, 0.0], [17, 1.0, 0.0], [26, 1.15, 0.0]],
		"sword": [
			[0, -0.36, 0.86, 0.3, -84.0, -40.0, 2],
			[8, -0.46, 1.0, 0.12, -122.0, -2.0, 2],
			[13, -0.32, 1.18, 0.5, -52.0, 6.0, 2],
			[16, 0.04, 1.3, 0.62, 0.0, 12.0, 2],
			[19, 0.44, 1.46, 0.36, 70.0, 26.0, 2],
			[28, 0.5, 1.5, 0.08, 112.0, 40.0, 2],
			[42, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})
	_add("light3", {
		"total": 54.0, "input_from": 9.0, "input_dodge_from": 9.0,
		"cancel": _cancel(34.0, 36.0, 28.0, 38.0, 36.0, 42.0),
		"hits": [_hit(18.0, 24.5, 1.35, 0.12, 0.2, 22.0, 40.0, Hurt.MIDDLE)],
		"no_turn": [[15.0, 34.0]], "turn": [[0.0, 15.0, 540.0]],
		"motion": [[0, 0.0, 0.0], [10, 0.15, 0.0], [21, 1.2, 0.0], [30, 1.3, 0.0]],
		"sword": [
			[0, 0.5, 1.5, 0.08, 112.0, 40.0, 2],
			[11, 0.14, 1.86, -0.06, 0.0, 122.0, 2],
			[18, 0.06, 1.78, 0.3, 0.0, 74.0, 2],
			[21, 0.0, 1.32, 0.66, 0.0, 2.0, 2],
			[24.5, 0.0, 0.78, 0.62, 0.0, -56.0, 2],
			[38, 0.02, 0.76, 0.6, 0.0, -58.0, 2],
			[54, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})

	# --- Heavy: hold to wind up, release in the window for the quick swing, hold
	# through it for the charged one. -------------------------------------------------
	var windup := [14, 0.52, 1.32, -0.2, 150.0, 10.0, 2]
	_add("heavy_charge", {
		"total": 64.0, "input_from": 40.0, "input_dodge_from": 40.0,
		"cancel": _cancel(48.0, 50.0, 44.0, 52.0, 50.0, 54.0),
		"charge": [12.0, 30.0],
		"hits": [_hit(34.0, 41.0, 2.3, 0.16, 0.24, 30.0, 70.0, Hurt.LARGE)],
		"no_turn": [[32.0, 50.0]], "turn": [[0.0, 32.0, 420.0]],
		"motion": [[0, 0.0, 0.0], [14, -0.1, 0.0], [30, -0.1, 0.0], [37, 1.4, 0.0], [46, 1.6, 0.0]],
		"sword": [
			READY,
			windup,
			[30, 0.54, 1.34, -0.24, 156.0, 12.0, 2],
			[34, 0.42, 1.22, 0.42, 58.0, 2.0, 2],
			[37.5, 0.0, 1.12, 0.72, 0.0, -2.0, 2],
			[41, -0.5, 1.08, 0.32, -92.0, -6.0, 2],
			[52, -0.42, 1.0, 0.0, -140.0, -24.0, 2],
			[64, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})
	_add("heavy", {
		"total": 46.0, "input_from": 20.0, "input_dodge_from": 20.0,
		"cancel": _cancel(28.0, 30.0, 24.0, 32.0, 30.0, 34.0),
		"hits": [_hit(5.0, 12.0, 1.6, 0.12, 0.22, 24.0, 50.0, Hurt.MIDDLE)],
		"no_turn": [[3.0, 28.0]],
		"motion": [[0, 0.0, 0.0], [5, 0.3, 0.0], [10, 1.2, 0.0], [18, 1.3, 0.0]],
		"sword": [
			[0] + windup.slice(1),  # starts from the charge pose, re-timed to frame 0
			[5, 0.42, 1.22, 0.42, 58.0, 2.0, 2],
			[8.5, 0.0, 1.12, 0.72, 0.0, -2.0, 2],
			[12, -0.5, 1.08, 0.32, -92.0, -6.0, 2],
			[24, -0.42, 1.0, 0.0, -140.0, -24.0, 2],
			[46, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})

	# --- Situational attacks ------------------------------------------------------------
	_add("run_attack", {
		"total": 38.0, "input_from": 8.0, "input_dodge_from": 8.0,
		"cancel": _cancel(24.0, 26.0, 20.0, 28.0, 28.0, 30.0),
		"hits": [_hit(8.0, 13.5, 1.15, 0.08, 0.18, 20.0, 30.0, Hurt.MIDDLE)],
		"no_turn": [[6.0, 24.0]],
		"motion": [[0, 0.0, 0.0], [8, 1.6, 0.0], [14, 2.5, 0.0], [24, 2.7, 0.0]],
		"sword": [
			[0, 0.35, 0.95, -0.1, 160.0, -35.0, 1],
			[5, 0.46, 1.26, -0.08, 104.0, 10.0, 2],
			[8, 0.3, 1.2, 0.42, 46.0, 2.0, 2],
			[10.7, 0.0, 1.15, 0.72, 0.0, 0.0, 2],
			[13.5, -0.4, 1.0, 0.48, -62.0, -10.0, 2],
			[24, -0.4, 0.9, 0.3, -92.0, -32.0, 2],
			[38, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})
	_add("roll_attack", {
		"total": 34.0, "input_from": 6.0, "input_dodge_from": 6.0,
		"cancel": _cancel(18.0, 20.0, 15.0, 22.0, 22.0, 24.0),
		"hits": [_hit(7.0, 11.5, 0.9, 0.06, 0.16, 14.0, 20.0, Hurt.SMALL)],
		"no_turn": [[5.0, 18.0]],
		"motion": [[0, 0.0, 0.0], [8, 0.9, 0.0], [16, 1.1, 0.0]],
		"sword": [
			[0, 0.36, 0.7, 0.2, 40.0, -62.0, 2],
			[7, 0.2, 0.9, 0.52, 20.0, -20.0, 2],
			[9.2, 0.0, 1.3, 0.62, 0.0, 30.0, 2],
			[11.5, -0.18, 1.72, 0.32, -20.0, 80.0, 2],
			[22, -0.1, 1.6, 0.2, -10.0, 70.0, 2],
			[34, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})
	_add("guard_counter", {
		"total": 44.0, "input_from": 14.0, "input_dodge_from": 14.0,
		"cancel": _cancel(30.0, 30.0, 24.0, 32.0, 30.0, 34.0),
		"hits": [_hit(10.0, 15.5, 1.9, 0.14, 0.22, 20.0, 80.0, Hurt.LARGE)],
		"no_turn": [[8.0, 30.0]],
		"motion": [[0, 0.0, 0.0], [10, 0.6, 0.0], [15, 1.1, 0.0]],
		"sword": [
			[0, 0.1, 1.25, 0.35, -85.0, 15.0, 2],
			[6, 0.12, 1.86, -0.04, 0.0, 120.0, 2],
			[10, 0.05, 1.72, 0.34, 0.0, 70.0, 2],
			[12.6, 0.0, 1.3, 0.66, 0.0, 0.0, 2],
			[15.5, 0.0, 0.78, 0.62, 0.0, -56.0, 2],
			[28, 0.02, 0.76, 0.6, 0.0, -58.0, 2],
			[44, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})
	# Landing from a plunge: the blade hits the floor and the floor rings.
	_add("plunge_land", {
		"total": 30.0, "cancel": _cancel(18.0, 20.0, 14.0, 20.0, 20.0, 22.0),
		"hits": [_hit(0.0, 5.0, 1.5, 0.12, 0.6, 0.0, 45.0, Hurt.MIDDLE)],
		"no_turn": [[0.0, 30.0]],
		"sword": [
			[0, 0.0, 1.2, 0.62, 0.0, 0.0, 2],
			[3, 0.0, 0.72, 0.66, 0.0, -62.0, 2],
			[18, 0.0, 0.72, 0.64, 0.0, -64.0, 2],
			[30, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})

	# --- Items and the gadget -----------------------------------------------------------
	_add("flask", {
		"total": 46.0, "cancel": _cancel(40.0, 40.0, 32.0, 40.0, 40.0, 40.0),
		"turn": [[0.0, 46.0, 180.0]],
		"sword": [READY, [46] + READY.slice(1)],
	})
	# DEAD FREQUENCY: the blade is driven into the floor and a pulse rings out.
	_add("gadget", {
		"total": 36.0, "cancel": _cancel(26.0, 26.0, 22.0, 28.0, 26.0, 30.0),
		"iframes": [4.0, 14.0], "no_turn": [[0.0, 36.0]],
		"sword": [
			READY,
			[7, 0.1, 1.7, 0.3, 0.0, 70.0, 2],
			[11, 0.05, 1.05, 0.55, 0.0, -84.0, 2],
			[26, 0.05, 1.05, 0.55, 0.0, -84.0, 2],
			[36, 0.34, 0.98, 0.3, 28.0, -42.0, 1],
		],
	})

	# --- Being hit ------------------------------------------------------------------------
	_add("guard_hit", {
		"total": 16.0, "input_from": 4.0, "cancel": _cancel(10.0, 4.0, 8.0, 10.0, 0.0, 12.0),
		"no_turn": [[0.0, 16.0]],
		"motion": [[0, 0.0, 0.0], [6, -0.45, 0.0], [16, -0.5, 0.0]],
		"sword": [[0, 0.1, 1.25, 0.28, -85.0, 15.0, 2], [16, 0.1, 1.25, 0.35, -85.0, 15.0, 2]],
	})
	_add("guard_break", {
		"total": 52.0, "input_from": 40.0, "cancel": _cancel(44.0, 44.0, 40.0, 46.0, 46.0, 46.0),
		"no_turn": [[0.0, 52.0]],
		"motion": [[0, 0.0, 0.0], [10, -0.9, 0.0], [52, -1.0, 0.0]],
		"sword": [[0, 0.5, 1.5, 0.0, 60.0, 50.0, 1], [30, 0.45, 0.9, 0.2, 40.0, -50.0, 1], [52] + READY.slice(1)],
	})
	var hurt_len := {Hurt.SMALL: 14.0, Hurt.MIDDLE: 26.0, Hurt.LARGE: 42.0, Hurt.KNOCKDOWN: 76.0}
	var hurt_push := {Hurt.SMALL: 0.25, Hurt.MIDDLE: 0.7, Hurt.LARGE: 1.5, Hurt.KNOCKDOWN: 3.2}
	for level in hurt_len:
		var total: float = hurt_len[level]
		var push: float = hurt_push[level]
		var d := {
			"total": total, "input_from": total * 0.5,
			"cancel": _cancel(total * 0.85, total * 0.85, total * 0.7, total * 0.85, total * 0.8, total * 0.9),
			"no_turn": [[0.0, total]],
			"motion": [[0, 0.0, 0.0], [minf(10.0, total * 0.5), -push, 0.0], [total, -push * 1.05, 0.0]],
			"sword": [[0, 0.4, 1.2, 0.1, 60.0, 20.0, 1], [total * 0.6, 0.4, 0.9, 0.2, 40.0, -50.0, 1], [total] + READY.slice(1)],
			"level": level,
		}
		if level == Hurt.KNOCKDOWN:
			# Down on the floor: invincible while down, and a roll gets you up early.
			d["iframes"] = [6.0, 58.0]
			d["cancel"] = _cancel(70.0, 70.0, 44.0, 70.0, 70.0, 72.0)
		_add("hurt_%d" % level, d)


# --- Lookups -----------------------------------------------------------------------------

## Cumulative [forward, right] root motion at `frame`.
static func motion_at(action: Dictionary, frame: float) -> Vector2:
	var keys: Array = action["motion"]
	if keys.is_empty():
		return Vector2.ZERO
	if frame <= keys[0][0]:
		return Vector2(keys[0][1], keys[0][2])
	for i in range(1, keys.size()):
		var b: Array = keys[i]
		if frame <= b[0]:
			var a: Array = keys[i - 1]
			var t: float = (frame - a[0]) / maxf(b[0] - a[0], 1e-4)
			t = t * t * (3.0 - 2.0 * t)
			return Vector2(lerpf(a[1], b[1], t), lerpf(a[2], b[2], t))
	var last: Array = keys[keys.size() - 1]
	return Vector2(last[1], last[2])


static func can_turn(action: Dictionary, frame: float) -> bool:
	for w in action["no_turn"]:
		if frame >= w[0] and frame < w[1]:
			return false
	return true


static func turn_rate(action: Dictionary, frame: float) -> float:
	for w in action["turn"]:
		if frame >= w[0] and frame < w[1]:
			return w[2]
	return TURN_ACTION_DEFAULT


## The sword's grip (node-local, feet at origin, facing +Z), blade direction and
## hand count at `frame`, interpolated through the action's keys.
## Returns [grip: Vector3, dir: Vector3, hands: float].
static func sword_at(action: Dictionary, frame: float) -> Array:
	var keys: Array = action["sword"]
	if keys.is_empty():
		keys = [READY]
	if frame <= keys[0][0] or keys.size() == 1:
		return _key_pose(keys[0])
	for i in range(1, keys.size()):
		var b: Array = keys[i]
		if frame <= b[0]:
			var a: Array = keys[i - 1]
			var t: float = (frame - a[0]) / maxf(b[0] - a[0], 1e-4)
			# Catmull-Rom through the neighbouring grips keeps arcs round.
			var p0: Vector3 = _grip(keys[maxi(i - 2, 0)])
			var p1: Vector3 = _grip(a)
			var p2: Vector3 = _grip(b)
			var p3: Vector3 = _grip(keys[mini(i + 1, keys.size() - 1)])
			var grip := _catmull(p0, p1, p2, p3, t)
			var da := CMath.cs_dir(a[4], a[5])
			var db := CMath.cs_dir(b[4], b[5])
			var dir := da.slerp(db, t) if da.dot(db) > -0.98 else da.lerp(db, t).normalized()
			return [grip, dir.normalized(), lerpf(float(a[6]), float(b[6]), t)]
	return _key_pose(keys[keys.size() - 1])


static func _grip(k: Array) -> Vector3:
	return CMath.cs(k[1], k[2], k[3])


static func _key_pose(k: Array) -> Array:
	return [_grip(k), CMath.cs_dir(k[4], k[5]), float(k[6])]


static func _catmull(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


## The cutting part of the blade at `frame`, as two node-local points.
static func blade_segment(action: Dictionary, frame: float) -> Array:
	var pose := sword_at(action, frame)
	var grip: Vector3 = pose[0]
	var dir: Vector3 = pose[1]
	return [grip + dir * BLADE_CUT_FROM, grip + dir * BLADE_LENGTH]
