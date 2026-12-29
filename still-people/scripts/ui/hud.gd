class_name Hud
extends Control
## Only what you need, drawn by hand: two stepped bars, three mints, an eyelid, a bracket.
var prompt := ""; var prompt2 := ""; var toasts: Array = []; var caps: Array = []; var boss: NPC = null; var goal := ""; var goal_t := 0.0; var muted := false; var t := 0.0; var lid := 0.0; var pursuit := 0.0; var intro := 0.0; var place_name := ""; var place_t := 0.0; var _z := ""; var shell: Shell
const PLACES := {out = "Alder Street", o_front = "Address Office", o_back = "Fitting room", a_liv = "Number nine", b_foyer = "Number nine", c_liv = "Number nine", j_lobby = "Jubilee Lanes", j_hall = "Lanes one to six", j_off = "Manager", j_pins = "Pin corridor", j_serv = "Service", j_bar = "The Eleventh Pin", j_lock = "Lockers"}
func _ready() -> void:
	Ui.full(self); mouse_filter = MOUSE_FILTER_IGNORE; Game.toast.connect(func(x: String, i: String) -> void: toasts.append([x, i, 3.2]); if toasts.size() > 4: toasts.pop_front()); Game.said.connect(func(w: String, x: String, d: float) -> void: if Cfg.v.captions: caps.append([w, x, d]); if caps.size() > 3: caps.pop_front())
func objective(x: String) -> void: if x != goal: goal = x; goal_t = 9.0
func _process(d: float) -> void:
	t += d; goal_t = maxf(goal_t - d, 0); place_t = maxf(place_t - d, 0); for q: Array in toasts: q[2] -= d
	toasts = toasts.filter(func(q: Array) -> bool: return q[2] > 0); for q: Array in caps: q[2] -= d
	caps = caps.filter(func(q: Array) -> bool: return q[2] > 0); var p = Game.player as Player; var s := 0.0; var ch := false
	if p and not muted:
		for f: Node in get_tree().get_nodes_in_group("foe"): s = maxf(s, f.susp if f.mind != "chase" else 0.0); ch = ch or f.mind == "chase"
		if p.zone != _z: _z = p.zone; var n: String = PLACES.get(_z, ""); if n != "" and n != place_name: place_name = n; place_t = 3.0
	lid = lerpf(lid, s, d * 8); pursuit = move_toward(pursuit, 1.0 if ch else 0.0, d * 3); queue_redraw()
func _txt(p: Vector2, s: String, sz: int, c: Color, f: Font = null, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	f = f if f else Ui.bold; sz = Ui.fs(sz); draw_string_outline(f, p, s, al, w, sz, 5, Color(.05, .04, .07, .85)); draw_string(f, p, s, al, w, sz, c)
func _draw() -> void:
	var p = Game.player as Player; var W := size.x; var H := size.y; var y := H - 118.0
	for q: Array in caps: var a := clampf(q[2] * 3, 0, 1); var ln: String = "%s:  %s" % [q[0], q[1]]; var tw = Ui.body.get_string_size(ln, 0, -1, Ui.fs(17)).x; draw_rect(Rect2(W / 2 - tw / 2 - 10, y - 18, tw + 20, 25), Color(.07, .06, .09, .78 * a)); draw_string(Ui.body, Vector2(W / 2 - tw / 2, y), ln, 0, -1, Ui.fs(17), Color(Ui.PAPER, a)); y -= 28
	var ty := 60.0
	for q: Array in toasts:
		var a := clampf(q[2] * 2, 0, 1); var tw = Ui.bold.get_string_size(q[0], 0, -1, Ui.fs(16)).x + (44 if q[1] != "" else 18); draw_rect(Rect2(W - tw - 20, ty, tw, 32), Color(Ui.PAPER, a)); draw_rect(Rect2(W - tw - 20, ty, 4, 32), Color(Ui.ORANGE, a)); if q[1] != "": draw_texture_rect(Lib.icon(q[1]), Rect2(W - tw - 13, ty + 2, 28, 28), false, Color(1, 1, 1, a))
		draw_string(Ui.bold, Vector2(W - tw + (22 if q[1] != "" else -6), ty + 22), q[0], 0, -1, Ui.fs(16), Color(Ui.INK, a)); ty += 38
	if p == null or muted or main_talk(): return
	_bars(p, 26, H - 54); var x := W - 34.0
	for i in 3: draw_texture_rect(Lib.icon("mints"), Rect2(x - i * 30 - 26, H - 62, 32, 32), false, Color.WHITE if Game.count("mints") > i else Color(.1, .1, .14, .55))
	draw_texture_rect(Lib.icon(Game.s.weapon if Lib.icon_names.has(Game.s.weapon) else "ruler"), Rect2(x - 150, H - 66, 40, 40), false) if Game.s.weapon in ["ruler", "folding"] else _txt(Vector2(x - 176, H - 38), Game.ITEMS[Game.s.weapon].n, 15, Ui.PAPER)
	if Game.has("fork"): var fc := Color(Game.TUNE_COL[Game.s.tuning]); draw_texture_rect(Lib.icon("fork"), Rect2(x - 92, H - 106, 32, 32), false, fc.lerp(Color.WHITE, .3)); for i in 3: draw_rect(Rect2(x - 54 + i * 16, H - 96, 11, 13), Color(.05, .05, .08, .8)); draw_rect(Rect2(x - 53 + i * 16, H - 95, 9, 11), fc if p.charges > i else Color(.2, .2, .24)) 
	if Game.count("coin") > 0: draw_texture_rect(Lib.icon("coin"), Rect2(x - 26, H - 140, 26, 26), false); _txt(Vector2(x - 46, H - 121), str(Game.count("coin")), 16, Ui.PAPER)
	if Game.flag("replay"): var r = 1.0 - p.echo_cd / 7.0; draw_arc(Vector2(x - 140, H - 88), 11, -PI / 2, -PI / 2 + TAU * r, 20, Color("#8898ff"), 4); _txt(Vector2(x - 145, H - 82), Cfg.label("ability"), 14, Ui.PAPER)
	if lid > .02 or pursuit > .02: _eye(Vector2(W / 2, 42), lid)
	if pursuit > .01: for sx in [-1, 1]: var bx: float = W / 2 + sx * lerpf(150, 74, pursuit); draw_polyline([Vector2(bx - sx * 14, 24), Vector2(bx, 24), Vector2(bx, 60), Vector2(bx - sx * 14, 60)], Color(Ui.ORANGE, pursuit * (.7 + .3 * sin(t * 9))), 4)
	var ex = p.expo; draw_circle(Vector2(38, H - 78), 8, Color(.05, .05, .08, .8)); draw_circle(Vector2(38, H - 78), 6, Color("#f0d890").lerp(Color("#20243c"), 1 - ex)); var nz := clampf(p.last_step_r / 10.0, 0, 1) if p.model.speed > .2 else 0.0; for i in 4: draw_rect(Rect2(52 + i * 7, H - 78 + 6 - i * 3, 4, 3 + i * 3), Color("#e8dcc0") if nz * 4 > i + .3 else Color(.12, .12, .16, .7))
	if p.aiming or p.lock: _reticle(p)
	if prompt != "": var kw := _key(Vector2(W / 2 - 4, H * .66), Cfg.label("interact"), true); _txt(Vector2(W / 2 + 8, H * .66 + 6), prompt, 18, Ui.PAPER); if prompt2 != "": _txt(Vector2(W / 2 + 8, H * .66 + 26), prompt2, 14, Ui.MINT)
	if goal_t > 0 and goal != "": var a := clampf(goal_t, 0, 1); var gw := minf(Ui.body.get_multiline_string_size(goal, 0, 330, Ui.fs(16)).x + 26, 360); var gh = Ui.body.get_multiline_string_size(goal, 0, 330, Ui.fs(16)).y + 14; draw_rect(Rect2(24, 24, gw, gh), Color(Ui.PAPER, .94 * a)); draw_rect(Rect2(24, 24, 4, gh), Color(Ui.MINT, a)); draw_multiline_string(Ui.body, Vector2(38, 24 + 5 + Ui.fs(16)), goal, 0, 330, Ui.fs(16), -1, Color(Ui.INK, a))
	if place_t > 0: _txt(Vector2(26, H - 104), place_name, 26, Color(Ui.PAPER, clampf(place_t, 0, 1)), Ui.big)
	if boss and is_instance_valid(boss) and not boss.dead and boss.hostile and boss.mind == "chase":
		var bw := 360.0; var o := Vector2(W / 2 - bw / 2, H - 58); _txt(o - Vector2(0, 6), "Alma Voss", 24, Ui.PAPER, Ui.big); _seg(o, bw, 10, boss.hp / boss.max_hp, 24, Color("#c8452c")); if boss.shell > 0: _seg(o + Vector2(0, 13), bw, 5, boss.shell / 100.0, 24, Color("#d8a040"))
		_seg(o + Vector2(0, 21), bw, 4, boss.posture / boss.max_posture, 1, Color("#efe8cf"))
	if p.tint_hurt > 0: draw_rect(Rect2(0, 0, W, H), Color(.7, .1, .05, .22 * p.tint_hurt * Cfg.v.flash))
	if p.hp < 30 and not p.dead: for i in 6: draw_rect(Rect2(i * 5, i * 5, W - i * 10, H - i * 10), Color(.6, .08, .04, .1 * (1 + .5 * sin(t * 5)) * Cfg.v.flash), false, 5)
	if Game.rehearsal: _txt(Vector2(W / 2 - 100, 24), "REHEARSAL. NOTHING HERE HAPPENS.", 17, Color("#b8c4ff"), Ui.mono)
func main_talk() -> bool: return shell != null and shell.dlg.visible
func _seg(o: Vector2, w: float, h: float, v: float, n: int, c: Color) -> void:
	draw_rect(Rect2(o - Vector2(2, 2), Vector2(w + 4, h + 4)), Color(.06, .05, .08, .85)); var sw := w / n
	for i in n: var f := clampf(v * n - i, 0, 1); if f > 0: draw_rect(Rect2(o.x + i * sw, o.y, maxf((sw - (1.5 if n > 1 else 0.0)) * f, 1), h), c)
func _bars(p: Player, x: float, y: float) -> void:
	_seg(Vector2(x, y), 190, 12, p.hp / p.max_hp, 10, Color("#c8452c") if p.hp > 30 or fmod(t, .6) < .4 else Color("#ff9060")); _seg(Vector2(x, y + 18), 190 * p.max_stam / 100.0, 7, p.stam / p.max_stam, 10, Ui.MINT if p.stam > 12 else Color("#e8a838"))
	if p.posture > 4: _seg(Vector2(x, y + 29), 190, 3, p.posture / p.max_posture, 1, Ui.PAPER)
func _eye(c: Vector2, v: float) -> void:
	var o := maxf(v, pursuit); var h := lerpf(1.5, 15, o); var up := PackedVector2Array(); var dn := PackedVector2Array()
	for i in 13: var u := i / 12.0; var q := sin(u * PI); up.append(c + Vector2(lerpf(-34, 34, u), -q * h)); dn.append(c + Vector2(lerpf(34, -34, u), q * h * .8))
	var P := up.duplicate(); P.append_array(dn); if h > 3: draw_colored_polygon(P, Color("#efe8cf") if pursuit < .5 else Color("#ffd8b0")); var r := minf(h * .8, 9); draw_circle(c, r, Ui.ORANGE if o > .95 else Color("#2f6f5c")); draw_circle(c, r * .45, Ui.INK)
	P.append(up[0]); draw_polyline(P, Color(.05, .04, .07), 3)
func _key(at: Vector2, k: String, right := false) -> float:
	var w := maxf(Ui.mono.get_string_size(k, 0, -1, 20).x + 12, 24); var o := at - Vector2(w if right else 0.0, 14); draw_rect(Rect2(o, Vector2(w, 26)), Ui.INK); draw_rect(Rect2(o + Vector2(2, 2), Vector2(w - 4, 20)), Ui.PAPER); draw_string(Ui.mono, o + Vector2(6, 18), k, 0, -1, 20, Ui.INK); return w
func _reticle(p: Player) -> void:
	var c := size / 2
	if p.aiming:
		var k := clampf(p.hold / .6, 0, 1); var col := Color(Game.TUNE_COL[Game.s.tuning]); for a in 4: var d := Vector2.from_angle(a * PI / 2 + PI / 4); draw_line(c + d * lerpf(18, 7, k), c + d * lerpf(26, 13, k), Color(.05, .05, .08), 5); draw_line(c + d * lerpf(18, 7, k), c + d * lerpf(26, 13, k), col if k < 1 else Color.WHITE, 2.5)
		draw_circle(c, 2, col); return
	if p.lock and is_instance_valid(p.lock): var q = p.cam.unproject_position(p.lock.chest()) * size / Vector2(p.cam.get_viewport().size); draw_arc(q, 13, t * 2, t * 2 + 4.6, 16, Color(.05, .04, .07), 5); draw_arc(q, 13, t * 2, t * 2 + 4.6, 16, Ui.ORANGE, 2.5); var f = p.lock; _seg(q + Vector2(-22, 22), 44, 4, f.hp / f.max_hp, 6, Color("#c8452c")); _seg(q + Vector2(-22, 29), 44, 3, f.posture / f.max_posture, 1, Ui.PAPER)
