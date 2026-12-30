class_name Gait
## Walking that does not skate: the planted foot stays where it was put. d = metres walked so far, L = step length.
static func foot(at: Vector3, b: Basis, s: int, ankle: float, d: float, L: float, wide := .10, on := 1.0) -> Dictionary:
	var c := fposmod(d / (2 * L) + (0.0 if s < 0 else .5), 1.0); var z := 0.0; var up := 0.0; var toe := 0.0
	if c < .5: z = lerpf(-L / 2, L / 2, c * 2); toe = -.45 * smoothstep(.38, .5, c)
	else: var u := (c - .5) * 2; z = lerpf(L / 2, -L / 2, u * u * (3 - 2 * u)); up = sin(u * PI) * .07; toe = lerpf(-.45, .25, u)
	return {p = at + b * Vector3(s * wide, ankle + up * on + maxf(-toe, 0) * .06 * on, z * on), b = b * Basis(Vector3.RIGHT, toe * on)}
## a whole person walking: at = point on the ground under them
static func walk(A: Actor3, at: Vector3, yaw: float, d: float, L := .58, on := 1.0) -> Dictionary:
	var b := Basis(Vector3.UP, yaw); var ph := d / L * PI; var J := A.J
	var arm := func(s: int) -> Dictionary: return {p = at + b * Vector3(s * .25, J[7].y + .03, -.03 + sin(ph) * .13 * -s * on), f = b * Vector3(0, -1, -.15), n = b * Vector3(-s, 0, 0), fist = "relax"}
	return {hips = at + b * Vector3(sin(ph) * .012 * on, J[0].y - .018 - .012 * cos(2 * ph) * on, 0), hb = b * Actor3.eul(Vector3(0, sin(ph) * 4 * on, 0)), spine = Vector3(2, -sin(ph) * 3 * on, 0), chest = Vector3(1, -sin(ph) * 4 * on, 0), foot_l = foot(at, b, -1, J[13].y, d, L, .09, on), foot_r = foot(at, b, 1, J[13].y, d, L, .09, on), hand_l = arm.call(-1), hand_r = arm.call(1)}
## distance along keys [[t, Vector3], ...] at time t
static func dist(K: Array, t: float) -> float:
	var o := 0.0; var last: Vector3 = Cine.key(0.0, K); var q := 0.0
	while q < t: q = minf(q + 1.0 / 24, t); var p: Vector3 = Cine.key(q, K); o += Vector2(p.x - last.x, p.z - last.z).length(); last = p
	return o
