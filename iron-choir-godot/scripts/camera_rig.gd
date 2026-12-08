class_name CameraRig
extends Node3D
## Third-person camera behind Marcus.
## - Orbit with the mouse or right stick; follow with separate horizontal and
##   vertical smoothing so stairs and jumps don't bob the view.
## - Sphere-cast collision pulls the camera in front of walls quickly and lets
##   it ease back out.
## - Lock-on frames Marcus and the target from behind Marcus.
## - Pulls back a little in combat and when falling, so landings and enemies
##   stay in view. No cinematic cuts during play.

const PIVOT_HEIGHT := 1.6
const SHOULDER := 0.42
const BASE_DIST := 4.4
const COMBAT_DIST := 5.2
const MIN_PITCH := deg_to_rad(-62.0)
const MAX_PITCH := deg_to_rad(38.0)

var marcus: Marcus
var cam: Camera3D
var yaw := PI
var pitch := deg_to_rad(-10.0)
var dist := BASE_DIST
var _dist_actual := BASE_DIST
var _pivot := Vector3.ZERO
var _shake := 0.0
var _recenter := 0.0
var mouse_sens := 0.0024
var stick_sens := 2.6
var in_combat := false
var _probe := SphereShape3D.new()


func _ready() -> void:
	top_level = true
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.near = 0.08
	cam.far = 900.0
	add_child(cam)
	cam.make_current()
	_probe.radius = 0.25
	if marcus != null:
		yaw = marcus.yaw
		_pivot = marcus.global_position + Vector3.UP * PIVOT_HEIGHT


func shake(amount: float) -> void:
	_shake = clampf(_shake + amount, 0.0, 1.0)


func recenter() -> void:
	_recenter = 0.35


func forward() -> Vector3:
	return CMath.dir_of(yaw)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var m := event as InputEventMouseMotion
		if marcus != null and marcus.target != null:
			# Flicking while locked switches targets.
			if absf(m.relative.x) > 40.0:
				marcus.switch_target(forward(), signf(m.relative.x))
			return
		yaw -= m.relative.x * mouse_sens
		pitch = clampf(pitch - m.relative.y * mouse_sens, MIN_PITCH, MAX_PITCH)


var _stick_flick_ready := true


func _process(delta: float) -> void:
	if marcus == null:
		return
	delta = minf(delta, 0.05)
	var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if marcus.target != null:
		if absf(look.x) > 0.75 and _stick_flick_ready:
			marcus.switch_target(forward(), signf(look.x))
			_stick_flick_ready = false
		elif absf(look.x) < 0.3:
			_stick_flick_ready = true
	else:
		yaw -= look.x * stick_sens * delta
		pitch = clampf(pitch - look.y * stick_sens * 0.7 * delta, MIN_PITCH, MAX_PITCH)

	# Pivot follow.
	var goal := marcus.global_position + Vector3.UP * PIVOT_HEIGHT
	var hk := 1.0 - exp(-18.0 * delta)
	var vk := 1.0 - exp(-(6.0 if marcus.state == Marcus.State.AIR else 10.0) * delta)
	_pivot.x = lerpf(_pivot.x, goal.x, hk)
	_pivot.z = lerpf(_pivot.z, goal.z, hk)
	_pivot.y = lerpf(_pivot.y, goal.y, vk)
	if _pivot.distance_to(goal) > 6.0:
		_pivot = goal

	# Lock-on framing: swing round behind Marcus toward the target.
	if marcus.target != null:
		var tp: Vector3 = (marcus.target as Enemy).lock_point() if marcus.target is Enemy else marcus.target.global_position
		var to := tp - _pivot
		var want_yaw := CMath.yaw_of(Vector3(to.x, 0.0, to.z))
		yaw = CMath.turn_toward(yaw, want_yaw, 4.5 * delta * maxf(absf(CMath.angle_diff(yaw, want_yaw)), 0.3))
		var flat := Vector2(to.x, to.z).length()
		var want_pitch := clampf(-atan2(-to.y + 0.6, flat) - deg_to_rad(10.0), MIN_PITCH, deg_to_rad(10.0))
		pitch = lerpf(pitch, want_pitch, 1.0 - exp(-4.0 * delta))
	elif _recenter > 0.0:
		_recenter -= delta
		yaw = CMath.turn_toward(yaw, marcus.yaw, 10.0 * delta)
		pitch = lerpf(pitch, deg_to_rad(-12.0), 1.0 - exp(-8.0 * delta))

	# Distance.
	var want := COMBAT_DIST if in_combat or marcus.target != null else BASE_DIST
	if marcus.state == Marcus.State.AIR and marcus.velocity.y < -6.0:
		want += 0.9
	dist = lerpf(dist, want, 1.0 - exp(-2.5 * delta))

	var back := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -pitch)
	var dir_back := back * Vector3(0, 0, -1)
	var right := Vector3(-cos(yaw), 0.0, sin(yaw))
	var origin := _pivot + right * SHOULDER
	var desired := origin + dir_back * dist

	# Collision: sweep a small sphere out from the pivot.
	var space := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _probe
	q.transform = Transform3D(Basis(), _pivot)
	q.motion = desired - _pivot
	q.collision_mask = 1
	var frac := space.cast_motion(q)
	var allowed := (desired - _pivot).length() * (frac[0] if frac.size() > 0 else 1.0)
	var full := (desired - _pivot).length()
	var target_len := clampf(allowed, 0.4, full)
	if target_len < _dist_actual:
		_dist_actual = target_len
	else:
		_dist_actual = lerpf(_dist_actual, target_len, 1.0 - exp(-3.0 * delta))
	var cam_pos := _pivot + (desired - _pivot).normalized() * _dist_actual

	# Shake.
	_shake = maxf(_shake - delta * 2.2, 0.0)
	var s := _shake * _shake
	var t := Time.get_ticks_msec() * 0.001
	var jitter := Vector3(sin(t * 47.0), sin(t * 59.0 + 1.3), 0.0) * s * 0.12

	var look_at_point := origin + dir_back * -6.0 + Vector3.UP * 0.1
	cam.global_position = cam_pos + jitter
	cam.look_at(look_at_point, Vector3.UP)
	marcus.cam_yaw = yaw
