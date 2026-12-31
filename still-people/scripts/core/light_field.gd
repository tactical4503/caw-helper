class_name LightField
## The game's only lighting model. Static rooms bake it per vertex; moving things sample it; stealth reads it.
## Lights belong to zones (rooms), so nothing leaks through walls and nothing costs the GPU.
class L:
	var pos: Vector3; var col: Color; var r: float; var zones: Array; var on := true; var group := ""; var power := 1.0; var flicker := 0.0
static var lights: Array[L] = []
static var _none: Array[L] = []
static var ambient := {}            # zone -> Color (linear)
static var sun_dir := Vector3(-0.5, 0.7, 0.45); static var sun_col := Color(0, 0, 0)
static var default_amb := Color(0.1, 0.09, 0.14)

static var _by := {}               # zone -> lit lights, rebuilt after any change
static func clear() -> void: lights.clear(); ambient.clear(); _by = {}
static func add(pos: Vector3, hex: String, r: float, power: float, zones: Array, group := "") -> L:
	var l := L.new(); l.pos = pos; l.col = soft(hex); l.r = r * 1.15; l.power = power * 2.1; l.zones = zones; l.group = group; lights.append(l); _by = {}; return l
## artist colour -> light colour: keeps hue but never crushes the other channels to black
static func soft(hex: String) -> Color: var a := Color(hex); var q := a.srgb_to_linear(); return q.lerp(a, .5)
static func set_group(g: String, on: bool) -> void:
	for l in lights:
		if l.group == g: l.on = on
	_by = {}
static func set_out(on: bool) -> void: # lamps nobody would leave burning at noon
	for l in lights:
		if l.group == "" and l.zones.size() == 1 and l.zones[0] == "out": l.on = on
	_by = {}
static func in_zone(zone: String) -> Array[L]:
	if _by.is_empty() and lights.size():
		var d := {}
		for l in lights:
			if not l.on: continue
			for z: String in l.zones:
				if not d.has(z): var e: Array[L] = []; d[z] = e
				d[z].append(l)
		_by = d
	var o: Array[L] = _by.get(zone, _none); return o.duplicate()
static func amb(zone: String) -> Color: return ambient.get(zone, default_amb)
static func bake_point(p: Vector3, n: Vector3, zone: String, set_: Array[L]) -> Vector3:
	var a := amb(zone); var k := 0.84 + 0.18 * n.y + (0.0 if zone == "out" else 0.10 * n.x - 0.07 * n.z); var o := Vector3(a.r, a.g, a.b) * k # walls that face different ways are never quite the same tone
	if zone == "out":
		var s := maxf(n.dot(sun_dir), 0.0); o += Vector3(sun_col.r, sun_col.g, sun_col.b) * s
	for l in set_:
		var d := l.pos - p; var q := d.length()
		if q < l.r:
			var f := 1.0 - q / l.r; f = pow(f, 1.7) * l.power * maxf(n.dot(d / maxf(q, 0.01)) * 0.75 + 0.25, 0.0); o += Vector3(l.col.r, l.col.g, l.col.b) * f
	return ease_(o)
## One lamp may colour a room but not drown it, and nothing is lit past what the picture can hold.
static func ease_(o: Vector3) -> Vector3:
	var g := o.dot(Vector3(.30, .55, .15)); o = o.lerp(Vector3(g * .97, g, g * 1.06), .08); var t := maxf(o.x, maxf(o.y, o.z)); if t > .95: o *= (.95 + (t - .95) / (1.0 + (t - .95) * 1.5)) / t
	return o
## strongest four lights at a point, for the actor shader
static func gather(p: Vector3, zone: String) -> Dictionary:
	var best := []
	for l in in_zone(zone):
		var q := l.pos.distance_to(p)
		if q < l.r: var f := pow(1.0 - q / l.r, 1.7) * l.power * .85; best.append([f * l.col.get_luminance() + f * 0.2, l, f])
	best.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var pos: Array[Vector3] = []; var col: Array[Vector3] = []
	for i in 4:
		if i < best.size(): var l: L = best[i][1]; pos.append(l.pos); var f: float = best[i][2]; col.append(Vector3(l.col.r, l.col.g, l.col.b) * f)
		else: pos.append(p + Vector3.UP * 5.0); col.append(Vector3.ZERO)
	var a := amb(zone); var av := Vector3(a.r, a.g, a.b)
	if zone == "out": pos[3] = p + sun_dir * 30.0; col[3] = Vector3(sun_col.r, sun_col.g, sun_col.b)
	return {pos = pos, col = col, amb = av}
## 0 (pitch dark) .. 1 (fully exposed)
static func exposure(p: Vector3, zone: String) -> float:
	var g := gather(p, zone); var s: float = (g.amb as Vector3).dot(Vector3(0.3, 0.5, 0.2))
	for c: Vector3 in g.col: s += c.dot(Vector3(0.35, 0.5, 0.25)) * 0.8
	return clampf((s - .12) * 1.15, 0.0, 1.0)
