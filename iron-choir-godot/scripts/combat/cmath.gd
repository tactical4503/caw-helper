class_name CMath
## Small math helpers shared by the combat simulation.
## Ported from the ELDEN-RING-Combat-Rewrite sandbox (MIT, Funny-Bones and
## contributors): yaw 0 faces +Z and positive yaw turns toward +X.


static func dir_of(yaw: float) -> Vector3:
	return Vector3(sin(yaw), 0.0, cos(yaw))


static func yaw_of(dir: Vector3) -> float:
	return atan2(dir.x, dir.z)


static func angle_diff(from: float, to: float) -> float:
	return fposmod(to - from + PI, TAU) - PI


static func turn_toward(yaw: float, goal: float, max_step: float) -> float:
	return yaw + clampf(angle_diff(yaw, goal), -max_step, max_step)


static func approach(value: float, goal: float, max_step: float) -> float:
	return value + clampf(goal - value, -max_step, max_step)


## Shortest distance between the segments a-b and c-d.
static func segment_distance(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> float:
	var u := b - a
	var v := d - c
	var w := a - c
	var uu := u.dot(u)
	var uv := u.dot(v)
	var vv := v.dot(v)
	var uw := u.dot(w)
	var vw := v.dot(w)
	var denom := uu * vv - uv * uv
	var s := clampf((uv * vw - vv * uw) / denom, 0.0, 1.0) if denom > 1e-8 else 0.0
	var t := clampf((uv * s + vw) / vv, 0.0, 1.0) if vv > 1e-8 else 0.0
	if uu > 1e-8:
		s = clampf((uv * t - uw) / uu, 0.0, 1.0)
	return (a + u * s).distance_to(c + v * t)


## Character space used by every pose and hit table: x = the character's
## right, y = up, z = forward. Converts to the local space of a node whose
## forward is +Z (whose right is therefore -X).
static func cs(right: float, up: float, fwd: float) -> Vector3:
	return Vector3(-right, up, fwd)


## A direction from yaw (degrees, toward the character's right) and pitch
## (degrees, up), in node-local space as above.
static func cs_dir(yaw_deg: float, pitch_deg: float) -> Vector3:
	var y := deg_to_rad(yaw_deg)
	var p := deg_to_rad(pitch_deg)
	return Vector3(-cos(p) * sin(y), sin(p), cos(p) * cos(y)).normalized()
