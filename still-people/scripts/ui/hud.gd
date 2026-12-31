class_name Hud
extends Control
## The world's overlay, in fixed regions. Each region has one job and nothing else may draw there:
##   top left = objective   top right = news   top centre = who is looking, then who you are fighting   lower centre = speech
##   bottom left = your body   bottom right = your hands   left of centre = where you are   beside the object = the prompt
## Everything sits on a solid plate. The world can be any brightness; the words cannot.
var prompt := ""; var prompt2 := ""; var prompt_at := Vector3.INF; var news := Notices.new(); var caps: Array = []; var boss: NPC = null; var goal := ""; var goal_t := 0.0; var muted := false; var t := 0.0; var lid := 0.0; var pursuit := 0.0; var heat := 0.0; var vis := 1.0; var place := ""; var place_t := 0.0; var place_big := false; var _z := ""; var shell: Shell; var _hp := 100.0; var _tool := ""; var tool_t := 0.0; var pr := Vector2.ZERO; var marks := {}; var _low := 84.0; var _was := PackedFloat32Array([1, 1, 1, 1, 1, 1, 1]); var _pop := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0]); var _done := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0]); var _said := ""; var _said_t := 0.0; var _no := -1; var _no_t := 0.0
const PLATE := Color("#181819ee"); const M := 28.0
const PLACES := {stu_wait = "Green room", stu_set = "Studio B", stu_gal = "Gallery", stu_plant = "Plant", low_wait = "Lost Property", low_draw = "Drawers", low_blan = "Blankets", low_ledg = "Ledgers", low_desk = "The Attendant", pen_c41 = "Cell forty-one", pen_c40 = "Cell forty", pen_c38 = "Cell thirty-eight", pen_c37 = "Linen", pen_block = "East block", pen_guard = "Officers", pen_intake = "Intake", pen_prop = "Property", pen_wash = "Laundry", pen_drain = "The drain", pen_sump = "The wet end", out = "Alder Street", o_front = "Address Office", o_back = "Fitting room", a_liv = "Number nine", b_foyer = "Number nine", c_liv = "Number nine", j_lobby = "Jubilee Lanes", j_hall = "Lanes one to six", j_off = "Manager", j_pins = "Pin corridor", j_serv = "Service", j_bar = "The Eleventh Pin", j_lock = "Lockers", f_liv = "Finch", h_hall = "Harker", r_liv = "Reyes", e_foy = "The Ellery house", e_und = "The picture house", k_c3 = "Number three", t_house = "The treehouse", e_nur = "Nursery", h_attic = "Attic", h_cel = "Cellar", s_in = "Shed", diner_in = "The Bellflower Diner", mart_in = "Sav-Mor", suds_in = "Suds", hall_in = "Union Hall", tv_in = "Channel Nine", mill_in = "The mill", auto_in = "Hale Auto"}
const SUBS := {low_wait = "Underneath", stu_set = "Weller Television", pen_c41 = "Weller County Correctional", out = "Carbon Hill, Ohio", o_front = "Registry of residents", a_liv = "The mint door", b_foyer = "The violet door", c_liv = "The orange door", j_lobby = "League night. Always."}
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; Game.notice.connect(func(k: String, x: String, i := "", n := 1) -> void: news.push(k, x, i, n)); Game.said.connect(func(w: String, x: String, d: float) -> void: if Cfg.v.captions: caps.append([w, x, d]); if caps.size() > 3: caps.pop_front())
func objective(x: String) -> void: if x != goal: goal = x; goal_t = 10.0; if x != "": Sfx.play("ui_note", null, -10)
func fighting() -> bool: return pursuit > .1
## the name of a new place has the screen to itself
func arriving() -> bool: return place_big and place_t > 0
func _process(d: float) -> void:
	var k: float = minf(Cfg.v.hud_scale, 1.7 / Cfg.v.text); scale = Vector2(k, k); position = Vector2.ZERO; size = get_parent_control().size / k
	t += d; var busy := fighting() or talking() or arriving(); if not talking() and not fighting(): place_t = maxf(place_t - d, 0); if not arriving(): goal_t = maxf(goal_t - d, 0)
	news.tick(d, busy); for q: Array in caps: q[2] -= d
	caps = caps.filter(func(q: Array) -> bool: return q[2] > 0); var p = Game.player as Player; var s := 0.0; var ch := false
	if p and not muted:
		for f: Node in get_tree().get_nodes_in_group("foe"): s = maxf(s, f.susp if f.mind != "chase" else 0.0); ch = ch or f.mind == "chase"
		st_t -= d; if p.zone != _z or (_z == "out" and st_t <= 0): _sign(p)
		if p.hp < _hp - .5 or p.aiming or p.lock or ch or prompt != "" or p.stam < p.max_stam * .5: heat = 6.0
		_hp = p.hp; var tl := "%s%s%d%d%d%s" % [Game.s.weapon, Game.s.tuning, p.charges, Game.count("coin"), Game.count("mints"), Book.slots()]; if tl != _tool: _tool = tl; tool_t = 6.0
		_slots(p, d)
	heat = maxf(heat - d, 0); tool_t = maxf(tool_t - d, 0); _said_t = maxf(_said_t - d, 0); _no_t = maxf(_no_t - d, 0); lid = lerpf(lid, s, minf(d * 8, 1)); pursuit = move_toward(pursuit, 1.0 if ch else 0.0, d * 3); vis = 1.0 if heat > 0 or tool_t > 0 else move_toward(vis, 0.0, d * .8); queue_redraw() # comes back at once, leaves slowly
## what each slot is doing: a flash when it is used, a pulse and a click when it is ready again
func _slots(p: Player, d: float) -> void:
	var pw := p.laws.pw; var S := Book.slots(); for i in 7:
		_pop[i] = maxf(_pop[i] - d * 3, 0); _done[i] = maxf(_done[i] - d * 2, 0); if S[i] == "": _was[i] = 1; continue
		var q := pw.share(S[i]); if q < 1 and _was[i] >= 1: _pop[i] = 1; _said = Book.ab(S[i]).title; _said_t = 1.6; heat = 6.0
		elif q >= 1 and _was[i] < 1: _done[i] = 1; heat = maxf(heat, 3.0); Sfx.play("ui_ready", null, -6)
		_was[i] = q
		if p.control and p.pressed(Powers.ACTS[i]) and (q < 1 or not pw.afford(Book.ab(S[i]).cost)): _no = i; _no_t = .5; heat = 6.0
var st_t := 0.0
func _sign(p: Player) -> void: # the name of the room, or of the street you have turned into
	st_t = .8; var was := _z; _z = p.zone; var n: String = PLACES.get(_z, "")
	if _z == "out": n = Plan.sign_at(p.global_position); n = place if n == "" and was == "out" else n
	if n == "" or n == place or fighting(): return
	place = n; place_big = not Game.flag("seen_" + _z) and SUBS.has(_z); place_t = 3.6 if place_big else 2.4; if place_big: Game.s.flags["seen_" + _z] = true; Sfx.play("place", null, -6)
func talking() -> bool: return shell != null and (shell.talk.visible or shell.intro.visible)
# ---- drawing helpers
func _txt(p: Vector2, s: String, role: String, c := Color.TRANSPARENT, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, sz := 0, a := 1.0, line := 0) -> void:
	var r: Array = Ui.ROLE[role]; var f = Ui.font(role); var z = Ui.fs(sz if sz else r[1]); if r[4]: s = s.to_upper()
	c = Color(r[3] if c.a == 0 else c, (1.0 if c.a == 0 else c.a) * a); if line > 0: draw_string_outline(f, p, s, al, w, z, line, Color(Ui.INK, .9 * c.a))
	draw_string(f, p, s, al, w, z, c)
func _w(s: String, role: String, sz := 0) -> float: var r: Array = Ui.ROLE[role]; return Ui.font(role).get_string_size(s.to_upper() if r[4] else s, 0, -1, Ui.fs(sz if sz else r[1])).x
## the plate everything stands on: solid board, one corner cut, a lit edge down the side that says what sort it is
func _plate(r: Rect2, a := 1.0, c := Color.TRANSPARENT, n := 10.0) -> void:
	var P := PackedVector2Array([r.position, r.position + Vector2(r.size.x - n, 0), r.position + Vector2(r.size.x, n), r.end, r.position + Vector2(0, r.size.y)]); draw_colored_polygon(P, Color(PLATE, PLATE.a * a)); P.append(P[0]); draw_polyline(P, Color(Ui.BONE, .22 * a), 1); if c.a > 0: draw_rect(Rect2(r.position, Vector2(4, r.size.y)), Color(c, c.a * a))
func _mark(n: String, r: Rect2) -> void: marks[n] = r
## one shape for each sort of thing, so that none of them has to be told by its colour
func glyph(k: String, c: Vector2, s: float, col: Color) -> void:
	match k:
		"warn": draw_colored_polygon([c + Vector2(0, -s), c + Vector2(s, s * .8), c + Vector2(-s, s * .8)], col); draw_rect(Rect2(c + Vector2(-1.5, -s * .4), Vector2(3, s * .65)), Ui.INK); draw_rect(Rect2(c + Vector2(-1.5, s * .42), Vector2(3, 3)), Ui.INK)
		"goal": draw_colored_polygon([c + Vector2(-s * .7, -s), c + Vector2(s, 0), c + Vector2(-s * .7, s)], col)
		"phone": draw_arc(c + Vector2(0, s * .5), s * .85, PI * 1.1, PI * 1.9, 10, col, 4); for x in [-1, 1]: draw_rect(Rect2(c + Vector2(x * s * .8 - 4, 0), Vector2(8, 7)), col)
		"star":
			var P := PackedVector2Array(); for i in 10: P.append(c + Vector2.from_angle(-PI / 2 + i * PI / 5) * (s if i % 2 == 0 else s * .45))
			draw_colored_polygon(P, col)
		"eye":
			var P := PackedVector2Array(); for i in 9: P.append(c + Vector2(lerpf(-s, s, i / 8.0), -sin(i / 8.0 * PI) * s * .65))
			for j in range(7, 0, -1): P.append(c + Vector2(lerpf(-s, s, j / 8.0), sin(j / 8.0 * PI) * s * .65))
			draw_colored_polygon(P, col); draw_circle(c, s * .32, Ui.INK)
		"file": draw_rect(Rect2(c - Vector2(s, s * .6), Vector2(s * 2, s * 1.4)), col); draw_rect(Rect2(c - Vector2(s, s * .9), Vector2(s * .9, 5)), col); draw_rect(Rect2(c - Vector2(s * .6, 0), Vector2(s * 1.2, 2)), Ui.INK)
		"lens": draw_arc(c - Vector2(s, s) * .2, s * .65, 0, TAU, 16, col, 3); draw_line(c + Vector2(s, s) * .3, c + Vector2(s, s) * .9, col, 4)
		"box": draw_rect(Rect2(c - Vector2(s, s * .4), Vector2(s * 2, s * 1.2)), col); draw_rect(Rect2(c - Vector2(s, s * .9), Vector2(s * 2, s * .4)), col); draw_rect(Rect2(c - Vector2(2, s * .4), Vector2(4, s * .5)), Ui.INK)
		"clock": draw_arc(c, s * .85, 0, TAU, 18, col, 3); draw_line(c, c + Vector2(0, -s * .55), col, 2.5); draw_line(c, c + Vector2(s * .4, 0), col, 2.5)
		"heart": draw_circle(c + Vector2(-s * .42, -s * .25), s * .5, col); draw_circle(c + Vector2(s * .42, -s * .25), s * .5, col); draw_colored_polygon([c + Vector2(-s * .88, -s * .02), c + Vector2(s * .88, -s * .02), c + Vector2(0, s * .95)], col)
		"boot": draw_rect(Rect2(c + Vector2(-s * .6, -s), Vector2(s * .75, s * 1.5)), col); draw_rect(Rect2(c + Vector2(-s * .6, s * .15), Vector2(s * 1.5, s * .55)), col); draw_rect(Rect2(c + Vector2(-s * .6, s * .8), Vector2(s * 1.5, 2)), col)
		"dot": draw_circle(c, s * .4, col)
func _draw() -> void:
	marks.clear(); var p = Game.player as Player; var W := size.x; var H := size.y
	if talking(): return
	if p == null or muted: _news(W, H); return
	var mode := int(Cfg.v.hud_calm); var rest: float = [0.0, .62, 1.0][mode]; var a := maxf(vis, rest); if p.tint_hurt > 0: draw_rect(Rect2(0, 0, W, H), Color(.7, .1, .05, .22 * p.tint_hurt * Cfg.v.flash))
	if p.hp < 30 and not p.dead: for i in 6: draw_rect(Rect2(i * 5, i * 5, W - i * 10, H - i * 10), Color(.6, .08, .04, .1 * (1 + .5 * sin(t * 5)) * Cfg.v.flash), false, 5)
	if Cfg.v.hud_body: _body(p, H, maxf(a, 1.0 if p.hp < p.max_hp * .5 else 0.0))
	if Cfg.v.hud_hands: _hands(p, W, H, a)
	_goal(); _news(W, H); _watch(W); if boss and is_instance_valid(boss) and not boss.dead and boss.hostile and boss.mind == "chase": _boss(W)
	_speech(W, H); _place(W, H); _threats(p, W, H)
	if p.aiming or p.lock: _reticle(p)
	elif Cfg.v.hud_dot and prompt != "": draw_circle(size / 2, 2.5, Color(Ui.INK, .7)); draw_circle(size / 2, 1.5, Color(Ui.BONE, .9))
	if prompt != "": _prompt(p, W, H)
	if Game.rehearsal: var x := "Rehearsal. Nothing here is kept."; _txt(Vector2(W / 2 - _w(x, "tiny") / 2, H - 12), x, "tiny", Ui.VIOLET, 0, -1, 0, 1, 5)
# ---- top left: one thing to do. The folder has the rest
func _goal() -> void:
	var mode: int = Cfg.v.hud_goal; if goal == "" or mode == 2 or arriving(): return
	var a := (clampf(goal_t, 0, 1) if mode == 0 else 1.0) * (1.0 - pursuit); if a <= .01: return
	var f = Ui.font("note"); var z = Ui.fs(18); var s := brief(goal); var tw: float = minf(330.0, f.get_string_size(s, 0, -1, z).x + 2); var h = f.get_multiline_string_size(s, 0, tw, z).y; var R := Rect2(M, M - 4, tw + 34, h + Ui.fs(16) + 18); _plate(R, a, Ui.SODIUM); _txt(R.position + Vector2(18, Ui.fs(16) + 4), "Now", "label", Ui.TAN, 0, -1, 0, a)
	var more := "%s  more" % Cfg.label("journal"); if s != goal: _txt(R.position + Vector2(0, Ui.fs(16) + 4), more, "label", Ui.ASH, HORIZONTAL_ALIGNMENT_RIGHT, R.size.x - 14, 0, a)
	draw_multiline_string(f, R.position + Vector2(18, Ui.fs(16) + 9 + f.get_ascent(z)), s, 0, tw, z, -1, Color(Ui.BONE, a)); _mark("goal", R)
## the first sentence, or as much of it as a glance can take. Counts in brackets are kept
static func brief(x: String) -> String:
	var cnt := ""; var o := x.rfind("("); if o > 0 and x.ends_with(")") and x.length() - o < 40 and x.substr(o + 1, 1).is_valid_int(): cnt = " " + x.substr(o); x = x.substr(0, o).strip_edges()
	var e := x.find(". "); var s := x.substr(0, e + 1) if e > 12 and x.length() > 72 else x; if s.length() > 92: s = s.substr(0, s.rfind(" ", 88)) + "…"
	if cnt.length() > 16: cnt = cnt.get_slice(",", 0) + ")"
	return s + cnt
# ---- top right
func _news(W: float, H: float) -> void:
	if not Cfg.v.hud_news or arriving(): return
	var y := M - 4; var mw := minf(316.0, W * .3); for q: Dictionary in news.live:
		if y > H * .42: break
		var a := clampf(minf(q.t * 2, q.age * 6), 0, 1); var K: Array = Notices.KIND[q.kind]; var s := Notices.line(q); var pic: bool = q.icon != "" and Lib.icon_names.has(q.icon); var f := Ui.font("note"); var z := Ui.fs(17); var ts := f.get_multiline_string_size(s, 0, mw, z, 3); var hw: float = _w(K[1], "label") if K[1] != "" else 0.0; var hh := Ui.fs(16) + 4.0 if K[1] != "" else 0.0; var w := maxf(ts.x, hw) + 58; var h := maxf(ts.y + hh + 14, 42); var R := Rect2(W - M - w + (0.0 if Cfg.v.still else (1 - a) * 24), y, w, h)
		_plate(R, a, K[2]); if q.pop > 0: draw_rect(R, Color(K[2], .16 * q.pop * a))
		if pic: draw_texture_rect(Lib.icon(q.icon), Rect2(R.position + Vector2(9, h / 2 - 17), Vector2(34, 34)), false, Color(1, 1, 1, a))
		else: glyph(K[3], R.position + Vector2(26, h / 2), 9, Color(K[2], a))
		if K[1] != "": _txt(R.position + Vector2(48, Ui.fs(16) + 3), K[1], "label", K[2], 0, -1, 0, a)
		draw_multiline_string(f, R.position + Vector2(48, hh + 6 + f.get_ascent(z)), s, 0, mw, z, 3, Color(Ui.BONE, a)); _mark("news%d" % int(y), R); y += h + 8
# ---- top centre: an eyelid
func _watch(W: float) -> void:
	if lid <= .02 and pursuit <= .02: return
	var c := Vector2(W / 2, 40); var o := maxf(lid, pursuit); var h := lerpf(1.0, 14, o); var up := PackedVector2Array(); var dn := PackedVector2Array(); for i in 13: var u := i / 12.0; var q := sin(u * PI); up.append(c + Vector2(lerpf(-34, 34, u), -q * h)); dn.append(c + Vector2(lerpf(34, -34, u), q * h * .8))
	var P := up.duplicate(); P.append_array(dn); if h > 3: draw_colored_polygon(P, Ui.BONE); var r := minf(h * .8, 9); draw_circle(c, r, Ui.STAMP if o > .95 else Ui.CRT); draw_circle(c, r * .45, Ui.INK)
	P.append(up[0]); draw_polyline(P, Ui.INK, 6); draw_polyline(P, Ui.ALERT if pursuit > .5 else Ui.BONE, 2); _mark("eye", Rect2(W / 2 - 36, 24, 72, 32))
	if pursuit > .01: for sx in [-1, 1]: var bx: float = W / 2 + sx * lerpf(130, 54, pursuit); draw_line(Vector2(bx, 26), Vector2(bx, 54), Color(Ui.ALERT, pursuit), 3)
# ---- bottom left: health in blocks, breath in one run, and the third in the shape your kind keeps it
func _bar(at: Vector2, w: float, h: float, v: float, c: Color, a: float, kind: String) -> void:
	draw_rect(Rect2(at, Vector2(w, h)), Color(Ui.INK, a)); match kind:
		"blocks": for i in 10: var q := clampf(v * 10 - i, 0, 1); draw_rect(Rect2(at + Vector2(i * w / 10 + 1, 1), Vector2((w / 10 - 2) * q, h - 2)), Color(c, a)); draw_rect(Rect2(at + Vector2(i * w / 10 + 1, 1), Vector2(w / 10 - 2, h - 2)), Color(c, .3 * a), false, 1)
		"run": draw_rect(Rect2(at + Vector2(1, 1), Vector2((w - 2) * v, h - 2)), Color(c, a))
		"hatch": draw_rect(Rect2(at + Vector2(1, 1), Vector2((w - 2) * v, h - 2)), Color(c, a)); for i in int(w / 12): if (i + 1) * 12 < w * v: draw_line(at + Vector2(i * 12 + 12, 1), at + Vector2(i * 12 + 6, h - 1), Color(Ui.INK, .55 * a), 2)
	draw_rect(Rect2(at, Vector2(w, h)), Color(Ui.BONE, .45 * a), false, 1)
func _body(p: Player, H: float, a: float) -> void:
	if a <= .01: return
	var pw := p.laws.pw; var G := pw.G(); var k := Cfg.v.text as float; var h := 92.0 * maxf(k, 1); var R := Rect2(M, H - M - h + 6, 300, h); var x := R.position.x + 44; var w := 178.0; var row := h / 3; var v := clampf(p.hp / p.max_hp, 0, 1); var low := v < .3; var c := Ui.BONE if not low else (Ui.ALERT if fmod(t, .7) < .45 or Cfg.v.flash < .2 else Color("#ffc2b5")); _plate(R, a, Ui.ALERT if low else Ui.BONE)
	var gc := Color(Book.cls(Kinds.id()).tint).lightened(.25); var bad: bool = (G.get("fill", false) and pw.gauge > pw.top() * .8) or pw.shut > 0; if bad: gc = Ui.ALERT
	for i in 3:
		var y := R.position.y + row * i + row / 2; var g: String = ["heart", "boot", ""][i]; var ic: Color = [c, Ui.OLIVE, gc][i]; if g != "": glyph(g, Vector2(R.position.x + 24, y), 9, Color(ic, a))
		else: var d := 9.0; draw_colored_polygon([Vector2(R.position.x + 24, y - d), Vector2(R.position.x + 24 + d, y), Vector2(R.position.x + 24, y + d), Vector2(R.position.x + 24 - d, y)], Color(gc, a))
		if i == 0: _bar(Vector2(x, y - 7), w, 14, v, c, a, "blocks")
		elif i == 1: _bar(Vector2(x, y - 5), w * minf(p.max_stam / 100.0, 1.0), 10, p.stam / p.max_stam, Ui.OLIVE if p.stam > 12 else Ui.ALERT, a, "run")
		else:
			if G.get("whole", false): var n := int(pw.top()); for j in n: var s := w / n; var rr := Rect2(x + j * s, y - 6, s - 4, 12); draw_rect(rr, Color(Ui.INK, a)); draw_rect(Rect2(rr.position, Vector2(rr.size.x * clampf(pw.gauge - j, 0, 1), 12)), Color(gc, a)); draw_rect(rr, Color(gc, .8 * a), false, 1)
			else: _bar(Vector2(x, y - 6), w, 12, clampf(pw.gauge / pw.top(), 0, 1), gc, a, "hatch"); if pw.kept() > 0: var s := w * pw.kept() / pw.top(); draw_rect(Rect2(x + w - s, y - 6, s, 12), Color(Ui.ASH, .7 * a))
		var num: String = [str(ceili(p.hp)), str(int(p.stam)), str(int(pw.gauge))][i]; _txt(Vector2(x + w + 8, y + Ui.fs(17) * .36), num, "stat", c if i == 0 else (Ui.BONE if i == 1 else gc), HORIZONTAL_ALIGNMENT_RIGHT, 58, 18 if i == 0 else 16, a)
	if p.posture > 4: draw_rect(Rect2(x, R.position.y + 3, w * p.posture / p.max_posture, 3), Color(Ui.VIOLET, a))
	_mark("body", R); _chips(p, R.position.y - 8, a, G, bad)
## what is acting on you, in words: heat, light and noise while you hide, and anything you have put on yourself
func _chips(p: Player, y: float, a: float, G: Dictionary, bad: bool) -> void:
	var pw := p.laws.pw; var L := []; if pw.shut > 0: L.append(["Overheated  %d" % ceili(pw.shut), Ui.ALERT, "warn"])
	elif bad: L.append(["%s nearly full" % G.n, Ui.ALERT, "warn"])
	if p.hp < p.max_hp * .3: L.append(["Badly hurt", Ui.ALERT, "warn"])
	if Game.s.equip != "": L.append(["Disguised", Ui.VIOLET, "eye"])
	for q: Dictionary in pw.on.values(): if q.a.get("title", "") != "" and L.size() < 4: L.append([q.a.title + ("  %d" % ceili(q.t) if q.t > 0 and q.t < 99 else ""), Ui.SODIUM, "clock"])
	if Cfg.v.hud_sense and (p.crouching or lid > .05): var nz := clampf(p.last_step_r / 10.0, 0, 1) if p.model.speed > .2 else 0.0; L.append(["In the light" if p.expo > .6 else ("Half lit" if p.expo > .3 else "In the dark"), Ui.PHONE, "eye"]); L.append([["Silent", "Quiet", "Heard nearby", "Loud"][int(clampf(ceilf(nz * 3), 0, 3))], Ui.PHONE, "dot"])
	var z := Ui.fs(16); var hh := z + 10.0; var x := M; for i in L.size():
		var q: Array = L[i]; var w := _w(q[0], "stat") + 36; if x + w > M + 340: x = M; y -= hh + 4
		var r := Rect2(x, y - hh, w, hh); _plate(r, maxf(a, .9), q[1], 6); glyph(q[2], r.position + Vector2(17, hh / 2), 6, q[1]); _txt(r.position + Vector2(28, hh / 2 + z * .36), q[0], "stat"); x += w + 4
	if L.size(): _mark("chips", Rect2(M, y - hh, 340, hh * (1 + int(L.size() > 2))))
# ---- bottom right: what you are holding, then seven slots: four, two, one
const PADS := ["A", "X", "Y", "B", "LB", "LT", "RT"]
func _hands(p: Player, W: float, H: float, a: float) -> void:
	if a <= .01: return
	var k := maxf(Cfg.v.text, 1.0) as float; var z := 54.0; var zu := 66.0; var g := 5.0; var tot := 6 * z + zu + 4 * g + 26; var x := W - M - tot; var x0 := x; var base := H - M + 4; var kh := Ui.fs(15) + 10.0; var y := base - kh * .5 - z; var pad := p.layer(); var pw := p.laws.pw; var S := Book.slots()
	for i in 7:
		var big := i == 6; var s := zu if big else z; if i in [4, 6]: x += 11
		var R := Rect2(x, y - (s - z), s, s); x += s + g; var key: String = PADS[i] if pad else Cfg.label(Powers.ACTS[i]).left(3); var id: String = S[i]; var shape := _shape(R, big)
		if id == "": draw_colored_polygon(shape, Color(PLATE, .6 * a)); _dash(R, Color(Ui.BONE, .4 * a)); Ui.draw_key(self, Vector2(R.get_center().x - Ui.key_w(key, Ui.fs(15)) / 2, base - kh + 2), key, Ui.fs(15), Color(Ui.ASH, .6 * a)); continue
		var b := Book.ab(id); var q := pw.share(id); var poor := not (pw.afford(b.cost) and pw.shut <= 0 and (b.law == "" or p.stam >= p.laws.cost(b.law))); var live = pw.on.has(pw._mark(b)) or pw.hold.get("i", -1) == i or (id == "cards" and pw.card.size() > 0); var ok := q >= 1 and not poor
		draw_colored_polygon(shape, Color(Ui.NIGHT, a)); draw_texture_rect(Lib.icon(b.icon), R.grow(-4), false, Color(1, 1, 1, a) if ok or live else Color(.42, .42, .44, a))
		if q < 1: draw_rect(Rect2(R.position + Vector2(3, 3), Vector2(s - 6, (s - 6) * (1 - q))), Color(Ui.INK, .72 * a)); draw_rect(Rect2(R.position + Vector2(3, 3 + (s - 6) * (1 - q)), Vector2(s - 6, 2)), Color(Ui.BONE, a)); var left := pw.ready_in(id); _txt(R.position + Vector2(0, s / 2 + Ui.fs(24) * .36), str(ceili(left)) if left > 1 else "%.1f" % left, "item", Ui.BONE, HORIZONTAL_ALIGNMENT_CENTER, s, 24, a, 7)
		elif poor: _lack(R, a) # ready, but there is nothing to pay for it with
		var ec := Color(Ui.BONE, .6 * a); var ew := 1.5; if live: ec = Color(Ui.SODIUM, a); ew = 3.5
		elif poor: ec = Color(Ui.ALERT, .8 * a)
		elif big and ok: ec = Color(Ui.SODIUM, a); ew = 2.5
		var ring := shape.duplicate(); ring.append(shape[0]); draw_polyline(ring, Color(Ui.INK, a), ew + 3); draw_polyline(ring, ec, ew); if big: for sx in [-1, 1]: draw_line(R.get_center() + Vector2(sx * 9, -s / 2 - 5), R.get_center() + Vector2(sx * 3, -s / 2 - 5), ec, 3)
		if _pop[i] > 0: draw_colored_polygon(shape, Color(Ui.BONE, .75 * _pop[i] * a))
		if _done[i] > 0: var gr := (1 - _done[i]) * (0.0 if Cfg.v.still else 9.0); draw_rect(R.grow(3 + gr), Color(Ui.SODIUM, _done[i] * a), false, 2.5)
		if _no == i and _no_t > 0: draw_line(R.position + Vector2(8, 8), R.end - Vector2(8, 8), Color(Ui.ALERT, _no_t * 2), 5); draw_line(R.position + Vector2(s - 8, 8), R.position + Vector2(8, s - 8), Color(Ui.ALERT, _no_t * 2), 5)
		if pw.hold.get("i", -1) == i and b.time > 0: draw_rect(Rect2(R.position + Vector2(0, -9), Vector2(s, 5)), Color(Ui.INK, a)); draw_rect(Rect2(R.position + Vector2(1, -8), Vector2((s - 2) * clampf(pw.hold.t / b.time, 0, 1), 3)), Color(Ui.SODIUM, a))
		Ui.draw_key(self, Vector2(R.get_center().x - Ui.key_w(key, Ui.fs(15)) / 2, base - kh + 2), key, Ui.fs(15), Color(Ui.SODIUM if pad else Ui.BONE, a), Ui.NIGHT)
	_mark("powers", Rect2(x0, y - (zu - z), tot, base - y + zu - z)); var top := y - (zu - z) - 8; if _said_t > 0: var w := _w(_said, "item") + 28; var r := Rect2(W - M - w, top - 32 * k, w, 30 * k); _plate(r, minf(_said_t * 3, 1), Ui.SODIUM); _txt(r.position + Vector2(17, 21 * k), _said, "item", Color.TRANSPARENT, 0, -1, 0, minf(_said_t * 3, 1)); _mark("held", r); return
	_held(p, W, top, a, k)
func _shape(R: Rect2, big: bool) -> PackedVector2Array: # the last one has every corner cut: it is not like the others
	var n := 14.0 if big else 9.0; var o := R.position; var s := R.size.x; return PackedVector2Array([o + Vector2(n, 0), o + Vector2(s - n, 0), o + Vector2(s, n), o + Vector2(s, s - n), o + Vector2(s - n, s), o + Vector2(n, s), o + Vector2(0, s - n), o + Vector2(0, n)]) if big else PackedVector2Array([o, o + Vector2(s - n, 0), o + Vector2(s, n), o + Vector2(s, s), o + Vector2(0, s)])
func _dash(R: Rect2, c: Color) -> void: for i in 4: var u := (i + .25) * R.size.x / 4; var l := R.size.x / 8; draw_line(R.position + Vector2(u, 0), R.position + Vector2(u + l, 0), c, 1.5); draw_line(R.position + Vector2(u, R.size.y), R.position + Vector2(u + l, R.size.y), c, 1.5); draw_line(R.position + Vector2(0, u), R.position + Vector2(0, u + l), c, 1.5); draw_line(R.position + Vector2(R.size.x, u), R.position + Vector2(R.size.x, u + l), c, 1.5)
func _lack(R: Rect2, a: float) -> void: var c := R.position + Vector2(13, 14); draw_circle(c, 9, Color(Ui.INK, a)); draw_arc(c, 7, 0, TAU, 14, Color(Ui.ALERT, a), 2.5); draw_line(c - Vector2(5, 5), c + Vector2(5, 5), Color(Ui.ALERT, a), 2.5)
## the weapon by its own picture and name; then anything small, each with how many
func _held(p: Player, W: float, bottom: float, a: float, k: float) -> void:
	var h := 44.0 * k; var wp: String = Game.s.weapon; var cells: Array = []; var rg: String = Game.s.ranged
	if rg != "fork" and Game.has(rg): var am: String = Game.RANGED[rg].ammo; cells.append([rg, str(Game.count(am)) if am != "" else "", am != "" and Game.count(am) == 0])
	elif Game.has("fork"): cells.append(["fork", "%d" % p.charges, p.charges == 0])
	if Game.count("coin") > 0: cells.append(["coin", str(Game.count("coin")), false])
	if Game.count("mints") > 0: cells.append(["mints", str(Game.count("mints")), false])
	var nm: String = Game.ITEMS[wp].n; var w := 64.0 + _w(nm, "item", 17); for q: Array in cells: w += 38 + (_w(q[1], "stat") + 10 if q[1] != "" else 0.0)
	var R := Rect2(W - M - w, bottom - h, w, h); _plate(R, a, Ui.TAN); var tx: Texture2D = shell.main.item_pics.get(Game.WEAPONS[wp].mesh) if shell and not Lib.icon_names.has(wp) else Lib.icon(wp); var cy := h / 2; if tx: draw_texture_rect(tx, Rect2(R.position + Vector2(10, cy - 19), Vector2(38, 38)), false, Color(1.25, 1.25, 1.25, a))
	_txt(R.position + Vector2(52, cy + Ui.fs(17) * .36), nm, "item", Color.TRANSPARENT, 0, -1, 17, a); var x := R.position.x + 64 + _w(nm, "item", 17)
	for q: Array in cells:
		draw_line(Vector2(x - 6, R.position.y + 8), Vector2(x - 6, R.end.y - 8), Color(Ui.BONE, .25 * a), 1); var col := Color.WHITE if q[0] != "fork" else Color(Game.TUNE_COL[Game.s.tuning]).lerp(Color.WHITE, .3); draw_texture_rect(Lib.icon(q[0]), Rect2(x, R.position.y + cy - 15, 30, 30), false, Color(col, a * (.45 if q[2] else 1.0))); x += 34
		if q[1] != "": _txt(Vector2(x, R.position.y + cy + Ui.fs(16) * .36), q[1], "stat", Ui.ALERT if q[2] else Ui.BONE, 0, -1, 0, a); x += _w(q[1], "stat") + 10
		x += 4
	_mark("held", R)
# ---- lower centre: what somebody just said
func _speech(W: float, H: float) -> void:
	_low = 84.0; for n: String in marks: if n == "goal" or n == "boss" or n.begins_with("news"): _low = maxf(_low, marks[n].end.y)
	var f = Ui.font("speech"); var z = Ui.fs(20 * Cfg.v.sub); var mid := W / 2; var lx: float = marks.body.end.x + 14 if marks.has("body") else M; var rx: float = minf(marks.powers.position.x if marks.has("powers") else W - M, marks.held.position.x if marks.has("held") else W - M) - 14; if marks.has("powers") or marks.has("body"): mid = (lx + rx) / 2
	var mw := clampf(rx - lx - 32, 340.0, 620.0); var y := H - 22.0; for n: String in ["body", "chips", "held", "powers"]: if marks.has(n) and marks[n].intersects(Rect2(mid - mw / 2 - 20, y - 60, mw + 40, 90)): y = minf(y, marks[n].position.y - 14)
	for i in range(caps.size() - 1, -1, -1):
		var q: Array = caps[i]; var a := clampf(q[2] * 3, 0, 1); var id := People.id_of(q[0]); var c = Color(People.D[id].col).lightened(.15) if id != "" else Ui.TAN; var ts = f.get_multiline_string_size(q[1], 1, mw, z); var nh := Ui.fs(17) + 4.0 if q[0] != "" else 0.0; var tw := maxf(ts.x, _w(q[0], "label") if q[0] != "" else 0.0); var R := Rect2(mid - tw / 2 - 16, y - ts.y - nh - 12, tw + 32, ts.y + nh + 12); if R.position.y < _low + 60 and i < caps.size() - 1: break
		_plate(R, .92 * a, Color.TRANSPARENT, 8); if q[0] != "": _txt(R.position + Vector2(0, Ui.fs(16) + 4), q[0], "label", c, HORIZONTAL_ALIGNMENT_CENTER, R.size.x, 0, a)
		draw_multiline_string(f, Vector2(mid - mw / 2, R.position.y + nh + 6 + f.get_ascent(z)), q[1], 1, mw, z, -1, Color(Ui.BONE, a)); _mark("speech%d" % i, R); y = R.position.y - 6
# ---- places: large once, for somewhere that matters. Left of centre, clear of you and of your hands
func _place(W: float, H: float) -> void:
	if place_t <= 0 or fighting(): return
	var a := clampf(minf(((3.6 if place_big else 2.4) - place_t) * 3, place_t * 1.5), 0, 1)
	if not place_big: var w := _w(place, "sub") + 34; var hh = 40.0 * Cfg.v.text; var y = (marks.chips.position.y if marks.has("chips") else (marks.body.position.y if marks.has("body") else H - M)) - hh - 8; var R := Rect2(M, y, w, hh); _plate(R, a, Ui.TAN); _txt(R.position + Vector2(17, hh * .5 + Ui.fs(21) * .36), place, "sub", Color.TRANSPARENT, 0, -1, 0, a); _mark("place", R); return
	var q := 3.6 - place_t; var f: Font = Ui.caps; var up := place.to_upper(); var z := Ui.fs(92); var room := minf(W * .36, 440.0); var full := 0.0; for c in up: full += f.get_string_size(c, 0, -1, z).x + 6
	if full > room: z = int(z * room / full)
	var o := Vector2(M + 12, H * .5); var x := o.x; draw_polygon(PackedVector2Array([Vector2(0, o.y - z * 1.02), Vector2(room + 40, o.y - z * 1.02), Vector2(room + 40, o.y + 50), Vector2(0, o.y + 50)]), PackedColorArray([Color(Ui.INK, .82 * a), Color(Ui.INK, 0), Color(Ui.INK, 0), Color(Ui.INK, .82 * a)]))
	for i in up.length(): var g := 1.0 if Cfg.v.still else clampf(q * 6 - i * .2, 0, 1); draw_string(f, Vector2(x, o.y + (1 - g) * 12), up[i], 0, -1, z, Color(Ui.BONE, a * g)); x += f.get_string_size(up[i], 0, -1, z).x + 6
	draw_rect(Rect2(o + Vector2(0, 12), Vector2((x - o.x) * clampf(q * 1.8, 0, 1), 3)), Color(Ui.STAMP, a)); _txt(o + Vector2(0, 40), SUBS.get(_z, "Carbon Hill"), "sub", Ui.TAN, 0, -1, 18, a * clampf(q * 2 - .6, 0, 1)); _mark("place", Rect2(o.x, o.y - z * .9, x - o.x, z + 50))
# ---- beside the object, never across you or anybody's face
func _onscreen(p: Player, w: Vector3) -> Vector2: return p.cam.unproject_position(w) * size / Vector2(p.cam.get_viewport().size)
func _bodies(p: Player) -> Array[Rect2]:
	var o: Array[Rect2] = []; if p.model.visible: var hd := _onscreen(p, p.model.head_pos() + Vector3.UP * .22); var ft := _onscreen(p, p.global_position); var w := maxf(absf(ft.y - hd.y) * .2, 26); o.append(Rect2(minf(hd.x, ft.x) - w, hd.y - 8, absf(hd.x - ft.x) + w * 2, maxf(ft.y - hd.y, 20)))
	for n: Node in get_tree().get_nodes_in_group("npc") + get_tree().get_nodes_in_group("foe"):
		if not n is NPC or not n.model.visible or n.global_position.distance_to(p.cam.global_position) > 9 or p.cam.is_position_behind(n.chest()): continue
		var h2 := _onscreen(p, n.model.head_pos()); var r := clampf(size.y * .22 / maxf(n.global_position.distance_to(p.cam.global_position), .5), 14, 110); o.append(Rect2(h2 - Vector2(r, r), Vector2(r, r) * 2))
	return o
func _prompt(p: Player, W: float, H: float) -> void:
	var seen := prompt_at != Vector3.INF and not p.cam.is_position_behind(prompt_at); var q := _onscreen(p, prompt_at) if seen else Vector2(W * .62, H * .6); var f = Ui.font("note"); var z = Ui.fs(19); var ks := Ui.fs(18); var kw := Ui.key_w(Cfg.label("interact"), ks); var mw := 300.0; var ts: Vector2 = f.get_multiline_string_size(prompt, 0, mw, z, 3); var w := kw + ts.x + 38; var h := ts.y + 16; if prompt2 != "": w = maxf(w, _w(prompt2, "small") + kw + 38); h += Ui.fs(18)
	h = maxf(h, ks + 20.0); var block := _bodies(p); for n: String in marks: if n != "eye": block.append((marks[n] as Rect2).grow(6))
	var area := Rect2(M, 70, W - M * 2, H - 100); var best := Vector2(W * .5 - w / 2, H * .7); var low := 1e9 # try beside it, then the other side, then above, then below; keep the nearest that covers nobody
	for c: Vector2 in [Vector2(26, -h / 2), Vector2(-w - 26, -h / 2), Vector2(-w / 2, -h - 26), Vector2(-w / 2, 30), Vector2(60, -h - 40), Vector2(-w - 60, -h - 40), Vector2(120, -h / 2), Vector2(-w - 120, -h / 2), Vector2(200, 0), Vector2(-w - 200, 0)]:
		var o := (q + c).clamp(area.position, area.end - Vector2(w, h)); var r := Rect2(o, Vector2(w, h)); var cost := (r.get_center() - q).length(); for b: Rect2 in block: if b.intersects(r): cost += 600 + b.intersection(r).get_area() * .2
		if cost < low - (90.0 if o.distance_to(pr) > 30 else 0.0): low = cost; best = o
	if low > 600: # crowded: take the nearest clear patch anywhere
		for gx in 14: for gy in 12:
			var o := (area.position + (area.size - Vector2(w, h)) * Vector2(gx / 13.0, gy / 11.0)); var r := Rect2(o, Vector2(w, h)); if block.any(func(b: Rect2) -> bool: return b.intersects(r)): continue
			if (r.get_center() - q).length() < low: low = (r.get_center() - q).length(); best = o
	pr = best if pr == Vector2.ZERO or pr.distance_to(best) > 220 or Cfg.v.still else pr.lerp(best, .3); var R := Rect2(pr.round(), Vector2(w, h)); var near := Vector2(clampf(q.x, R.position.x, R.end.x), clampf(q.y, R.position.y, R.end.y))
	if seen and near.distance_to(q) < 260 and Rect2(0, 0, W, H).has_point(q): draw_line(near, q, Color(Ui.INK, .8), 4); draw_line(near, q, Ui.SODIUM, 1.5); draw_circle(q, 6, Ui.INK); draw_circle(q, 4, Ui.SODIUM)
	_plate(R, 1, Ui.SODIUM); Ui.draw_key(self, R.position + Vector2(14, 9), Cfg.label("interact"), ks, Ui.SODIUM); draw_multiline_string(f, R.position + Vector2(kw + 24, 8 + f.get_ascent(z)), prompt, 0, mw, z, 3, Ui.BONE); if prompt2 != "": _txt(R.position + Vector2(kw + 24, ts.y + 6 + Ui.fs(16)), prompt2, "small")
	_mark("prompt", R)
# ---- the fight
func _threats(p: Player, W: float, H: float) -> void:
	if not Cfg.v.hud_threat: return
	for f: Node in get_tree().get_nodes_in_group("foe"):
		if f.dead or f.mind != "chase": continue
		var loc: Vector3 = p.cam.global_transform.affine_inverse() * f.chest(); var on: bool = loc.z < 0 and absf(loc.x) < -loc.z * .95; if on: continue
		var hot: bool = f.state == "attack"; var ang := atan2(loc.x, -loc.z) - PI / 2; var c := Vector2(W, H) / 2; var R := Vector2(W * .4, H * .38); var o := c + Vector2.from_angle(ang) * R; var n := (o - c).normalized(); var s := 13.0 if hot else 8.0; draw_colored_polygon(PackedVector2Array([o + n * s, o + n.orthogonal() * s * .8 - n * s * .3, o - n.orthogonal() * s * .8 - n * s * .3]), Color(Ui.ALERT, 1.0 if hot else .6)); if hot: _txt(o - n * 30 - Vector2(4, -6), "!", "warn", Ui.ALERT, 0, -1, 26, 1, 6)
func _boss(W: float) -> void:
	var w := minf(430.0, W * .36); var P: Dictionary = {n = boss.title, t = ""} if boss.has_meta("own") else People.get_(boss.get_meta("id", "alma")); var y := 62.0; var R := Rect2(W / 2 - w / 2 - 16, y, w + 32, 84); _plate(R, 1, Ui.STAMP); var o := R.position + Vector2(16, 0); var z := 40; while _w(P.n, "boss", z) > w and z > 24: z -= 2
	_txt(o + Vector2(0, 44), P.n, "boss", Color.TRANSPARENT, 0, -1, roundi(z / Cfg.v.text)); if _w(P.n, "boss", z) + _w(P.t, "small") < w - 10: _txt(o + Vector2(0, 42), P.t, "small", Ui.TAN, HORIZONTAL_ALIGNMENT_RIGHT, w)
	var b := o + Vector2(0, 54); _bar(b, w, 12, clampf(boss.hp / boss.max_hp, 0, 1), Color("#d3483d"), 1, "blocks")
	if boss.shell > 0: for i in 10: var v := clampf(boss.shell / 10.0 - i, 0, 1); draw_rect(Rect2(b.x + i * w / 10, b.y + 14, w / 10 - 2, 5), Color(Ui.INK, .8)); draw_rect(Rect2(b.x + i * w / 10, b.y + 14, (w / 10 - 2) * v, 5), Ui.SODIUM)
	var ps := w * clampf(boss.posture / boss.max_posture, 0, 1); draw_rect(Rect2(W / 2 - ps / 2, b.y + 21, ps, 3), Ui.BONE); _mark("boss", R)
func _reticle(p: Player) -> void:
	var c := size / 2
	if p.aiming:
		var k := clampf(p.hold / .6, 0, 1); var col := Color(Game.TUNE_COL[Game.s.tuning]); for a in 4: var d := Vector2.from_angle(a * PI / 2 + PI / 4); draw_line(c + d * lerpf(22, 8, k), c + d * lerpf(32, 16, k), Ui.INK, 6); draw_line(c + d * lerpf(22, 8, k), c + d * lerpf(32, 16, k), col if k < 1 else Color.WHITE, 3)
		draw_circle(c, 3.5, Ui.INK); draw_circle(c, 2, col); return
	if not is_instance_valid(p.lock): return
	var f = p.lock; if p.cam.is_position_behind(f.chest()): return
	var q := _onscreen(p, f.chest()); for i in 4: var d := Vector2.from_angle(i * PI / 2 + PI / 4); var e := d.orthogonal() * 6; for s: Array in [[Ui.INK, 7], [Ui.BONE, 2.5]]: draw_polyline([q + d * 22 + e, q + d * 28, q + d * 22 - e], s[0], s[1])
	if f == boss: return
	var o: Vector2 = q + Vector2(-34, 40); _bar(o, 68, 9, clampf(f.hp / f.max_hp, 0, 1), Color("#d3483d"), 1, "run"); draw_rect(Rect2(o + Vector2(0, 11), Vector2(68, 5)), Ui.INK); draw_rect(Rect2(o + Vector2(1, 12), Vector2(66 * clampf(f.posture / f.max_posture, 0, 1), 3)), Ui.BONE)
