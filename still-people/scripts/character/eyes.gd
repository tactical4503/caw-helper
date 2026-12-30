class_name Eyes
## Any painted eye can have another pupil and another surface. The painted lids, and every original eye, are never touched:
## leaving iris_l / iris_r out of a recipe draws exactly what was painted.
const PUPILS := {none = 0, round = 1, slit = 2, bar = 3, clover = 4, star = 5, cross = 6, spiral = 7, heart = 8, ring = 9, pair = 10, keyhole = 11, square = 12, pinprick = 13, blown = 14, triple = 15, diamond = 16, crescent = 17, shutters = 18, aperture = 19}
const SURF := {solid = 1, clouded = 2, lit = 3, mirror = 4, static_ = 5, machine = 6}
const NAMES := {"": "As painted", "none": "No pupil", "round": "Round", "slit": "Cat", "bar": "Goat", "clover": "Four points", "star": "Star", "cross": "Cross", "spiral": "Spiral", "heart": "Heart", "ring": "Ring", "pair": "Double", "keyhole": "Keyhole", "square": "Square", "pinprick": "Pinprick", "blown": "Blown", "triple": "Triple", "diamond": "Diamond", "crescent": "Crescent", "shutters": "Shutters", "aperture": "Aperture", "solid": "One colour", "clouded": "Clouded", "lit": "Glowing", "mirror": "Mirrored", "static_": "Static", "machine": "Glass lens"}
static func dress(b: BodyBuilder, eye: String, q: Dictionary) -> void:
	var c: Array = Lib.eyes.get(eye, [.5, .5, .15]); var h := Color(q.get("c3", "#050406")); var sz: float = q.get("size", 1.0); var pz: float = q.get("psize", 1.0)
	b._s.x = [h.r8, h.g8, h.b8, PUPILS.get(q.get("pupil", "round"), 1) + 32 * SURF.get(q.get("surf", ""), 0)]; b._s.y = [roundi(c[0] * 255), roundi(c[1] * 255), roundi(c[2] * 255), clampi(roundi(sz / 2.5 * 255), 1, 255)]; b._s.c1.a = clampf(pz * sz / 2.5, .02, 1)
static func sanitize(d: Variant) -> Dictionary:
	var q := {}; if not d is Dictionary: return q
	if PUPILS.has(d.get("pupil", "")): q.pupil = d.pupil
	if SURF.has(d.get("surf", "")): q.surf = d.surf
	if Color.html_is_valid(str(d.get("c3", ""))): q.c3 = str(d.c3)
	for k: String in ["size", "psize"]: if d.has(k): q[k] = clampf(float(d[k]), .3, 2.4)
	return q
