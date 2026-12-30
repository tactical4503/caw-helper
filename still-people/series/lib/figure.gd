class_name Figure
extends BodyBuilder
## Shared modelling tools for the series cast: flat facets, solid colours, the look of the approved reference sheets.
var flat := .12; var mottle: Array = []; var sutures := []
func paint(c: String, gloss := 0.0, layer := "plain") -> void: mottle = []; style(layer, c, null, 0.0, gloss)
func tri(p: Array, uv: Array, bw: Array, ctr: Variant, smooth := .5) -> void: super.tri(p, uv, bw, ctr, smooth * flat / .5)
func vert(p: Vector3, n: Vector3, uv: Vector2, b0: int, b1: int, w: float) -> void:
	if mottle.size(): # bruised, yellowed, veined: colour lives in the vertices
		var a := sin(p.x * 13.0 + sin(p.y * 9.0) * 2.0) * sin(p.y * 11.0 + p.z * 7.0); var d := sin(p.x * 31.0 + p.z * 17.0) * sin(p.y * 27.0 + 1.3); var c: Color = (mottle[0] as Color).lerp(mottle[1], clampf(a * .5 + .25, 0, .6)).lerp(mottle[2], clampf(d * .45, 0, .45)); _s.c1 = c
	super.vert(p, n, uv, b0, b1, w)
func lump(c: Vector3, rad: Vector3, bs: Basis, w: Array, n := 8, m := 5) -> void:
	var R := []
	for j in m + 1:
		var v := PI * (j + .02) / (m + .04); var P := range(n).map(func(i: int) -> Vector3: return c + bs * (Vector3(sin(v) * sin(ang(i + .5, n)), cos(v), -sin(v) * cos(ang(i + .5, n))) * rad))
		R.append(ring(P, w, float(j) / m))
	loft(R, 1.0, true, 3, .5)
func box(c: Vector3, s: Vector3, w: Array, bs := Basis.IDENTITY) -> void:
	var h := s / 2
	for f: Array in [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.UP, Vector3.BACK, Vector3.RIGHT], [Vector3.BACK, Vector3.RIGHT, Vector3.UP]]:
		for g: float in [-1.0, 1.0]:
			var n: Vector3 = f[2] * g; var q := [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(func(k2: Array) -> Vector3: return c + bs * ((f[0] * k2[0] + f[1] * k2[1] + n) * h)); face4(q, bs * n, w)
func face4(q: Array, n: Vector3, w: Array) -> void: # any quad, seen from the side n points to
	for t: Array in [[0, 1, 2], [0, 2, 3]]:
		var p := t.map(func(i: int) -> Vector3: return q[i]); if (p[2] - p[0] as Vector3).cross(p[1] - p[0]).dot(n) < 0: p = [p[0], p[2], p[1]]
		super.tri(p, [Vector2(.2, .2), Vector2(.3, .2), Vector2(.3, .3)], [w, w, w], p[0] - n, 0)
func disc(c: Vector3, rx: float, ry: float, w: Array, bs := Basis.IDENTITY, n := 8) -> void:
	for i in n: super.tri([c, c + bs * Vector3(sin(ang(i + 1, n)) * rx, cos(ang(i + 1, n)) * ry, 0), c + bs * Vector3(sin(ang(i, n)) * rx, cos(ang(i, n)) * ry, 0)], [Vector2(.5, .5), Vector2(.6, .5), Vector2(.5, .6)], [w, w, w], c + bs * Vector3(0, 0, .3), 0)
func tube(P: Array, rad: float, w: Variant, n := 5) -> void: # through a list of points
	var last := []; var x := Vector3.ZERO
	for i in P.size():
		var d: Vector3 = ((P[mini(i + 1, P.size() - 1)] as Vector3) - P[maxi(i - 1, 0)]).normalized(); if i == 0: x = d.cross(Vector3(.31, .22, .9)).normalized()
		x = (x - d * x.dot(d)).normalized(); var z := d.cross(x); var cur := range(n).map(func(j: int) -> Vector3: return P[i] + (x * cos(ang(j, n)) + z * sin(ang(j, n))) * rad)
		if i > 0:
			for j in n: var q := (j + 1) % n; var W: Array = w if not w[0] is Array else w[i]; var W0: Array = w if not w[0] is Array else w[i - 1]; super.tri([last[j], last[q], cur[q]], [Vector2.ZERO, Vector2(.1, 0), Vector2(.1, .1)], [W0, W0, W], [P[i - 1], P[i - 1], P[i]], .7); super.tri([last[j], cur[q], cur[j]], [Vector2.ZERO, Vector2(.1, .1), Vector2(0, .1)], [W0, W, W], [P[i - 1], P[i], P[i]], .7)
		last = cur
func rod(a: Vector3, b: Vector3, rad: float, w: Array) -> void: tube([a, (a + b) / 2, b], rad, w, 4)
func arc(a: Vector3, b: Vector3, out: Vector3, n := 7) -> Array: return range(n).map(func(i: int) -> Vector3: var u := float(i) / (n - 1); return a.lerp(b, u) + out * sin(u * PI))
