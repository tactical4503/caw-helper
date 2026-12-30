class_name Cabinet
extends Control
## LAST BUS HOME. One coin. Catch the passengers, leave the hats. It gets faster, and after a while so do they.
signal over(n: int)
const NOBODY := 4000; const W := 96; const H := 112; const TOP := 14
var best := 0; var score := 0; var lives := 3; var x := 48.0; var t := 0.0; var things: Array = []; var next := .5; var run := 0; var dead := 0.0; var flash := 0.0; var done_ := false; var font := ThemeDB.fallback_font; var bot := 0.0
func _init() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; focus_mode = Control.FOCUS_ALL; clip_contents = true
func leave() -> void: if not done_: done_ = true; over.emit(score)
func _process(d: float) -> void:
	d = minf(d, .05); if dead > 0:
		dead -= d; if dead <= 0: leave()
	if dead > 0 or done_: queue_redraw(); return
	t += d; flash = maxf(0, flash - d * 3); var dir := Input.get_axis("move_l", "move_r"); if absf(dir) < .2: dir = Input.get_axis("ui_left", "ui_right")
	if bot != 0.0: dir = bot
	x = clampf(x + dir * 78 * d, 8, W - 8); next -= d; var sp := 26.0 + minf(t, 90) * .62
	if next <= 0: next = maxf(.26, .95 - t * .009); things.append({x = randf_range(7, W - 7), y = float(TOP), bad = randf() < minf(.2 + t * .004, .5), w = randf() * TAU, sway = minf(t * .12, 9.0) * float(randf() < .5), c = [Color("#e8c070"), Color("#78c0b8"), Color("#e08078"), Color("#a898d8")][randi() % 4]})
	for q: Dictionary in things.duplicate():
		q.y += sp * d; q.w += d * 3
		if q.y > H - 16 and q.y < H - 7 and absf(q.x + sin(q.w) * q.sway - x) < 11:
			things.erase(q); if q.bad: _lose()
			else: run += 1; score += 20 + mini(run, 20) * 5; Sfx.play("ui_move", null, -4, 1.0 + minf(run, 16) * .05)
		elif q.y > H - 4:
			things.erase(q); if not q.bad: run = 0
	queue_redraw()
func _lose() -> void:
	lives -= 1; run = 0; flash = 1; Sfx.play("ui_back"); if lives <= 0: dead = 2.6; Sfx.play("sting", null, -8)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0a0810")); var k := floorf(minf(size.x / (W + 40), size.y / (H + 16))); var o := (size - Vector2(W, H) * k) / 2
	var R := func(a: float, b: float, w: float, h: float, c: Color) -> void: draw_rect(Rect2(o + Vector2(roundf(a), roundf(b)) * k, Vector2(w, h) * k), c)
	var T := func(s: String, a: float, b: float, z: float, c: Color) -> void: draw_string(font, o + Vector2(a, b) * k, s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k), c)
	R.call(-9, -7, W + 18, H + 14, Color("#5a1c24")); R.call(-6, -4, W + 12, H + 8, Color("#1a1418")); R.call(0, 0, W, H, Color("#141a38").lerp(Color("#7a2020"), flash))
	for i in 9:
		var hh := 14 + (i * 37) % 23; R.call(i * 11, H - 12 - hh, 10, hh, Color("#0e1228")); for j in 3: if (i * 7 + j * 5) % 3 == 0: R.call(i * 11 + 2 + j * 3, H - 8 - hh + j * 4, 1, 2, Color("#e8c060"))
	R.call(0, H - 5, W, 5, Color("#38303c")); for i in 6: R.call(fposmod(i * 18 - t * 30, 108) - 6, H - 3, 8, 1, Color("#c8b060"))
	for q: Dictionary in things:
		var a: float = q.x + sin(q.w) * q.sway
		if q.bad: R.call(a - 5, q.y + 2, 10, 2, Color("#100810")); R.call(a - 3, q.y - 3, 6, 5, Color("#241824")); R.call(a - 3, q.y, 6, 1, Color("#c03830"))
		else: R.call(a - 1.5, q.y - 5, 3, 3, Color("#f0d0a8")); R.call(a - 2, q.y - 2, 4, 5, q.c); R.call(a - 2, q.y + 3, 1, 2, Color("#303048")); R.call(a + 1, q.y + 3, 1, 2, Color("#303048"))
	R.call(x - 10, H - 15, 20, 9, Color("#d8a030")); R.call(x - 8, H - 13, 4, 3, Color("#a8e0e0")); R.call(x - 2, H - 13, 4, 3, Color("#a8e0e0")); R.call(x + 4, H - 13, 4, 3, Color("#a8e0e0")); R.call(x - 7, H - 6, 3, 3, Color("#181018")); R.call(x + 4, H - 6, 3, 3, Color("#181018"))
	T.call("%05d" % score, 3, 9, 8, Color("#f0e8d0")); T.call("HI %05d" % maxi(best, NOBODY), 38, 9, 6, Color("#e08078")); for i in lives: R.call(W - 6 - i * 6, 4, 4, 4, Color("#d8a030"))
	if t < 5: T.call("LAST BUS HOME", 14, 44, 9, Color("#f0c050")); T.call("catch people. not hats.", 14, 54, 6, Color("#a8e0e0")); T.call("left / right", 32, 63, 6, Color("#a8e0e0"))
	if dead > 0: T.call("DEPOT", 28, 50, 12, Color("#e05040")); T.call("MR NOBODY SAYS HELLO" if score < NOBODY else "WELL PLAYED", 14 if score < NOBODY else 28, 61, 6, Color("#f0e8d0"))
	for i in range(0, H, 2): draw_rect(Rect2(o + Vector2(0, i * k), Vector2(W * k, k * .5)), Color(0, 0, 0, .18))
