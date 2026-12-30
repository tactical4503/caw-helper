class_name Hud
extends Control
## The world's overlay, in fixed regions. Each region has one job and nothing else may draw there:
##   top left = objective   top right = news   top centre = who is looking   lower centre = speech, then the fight
##   bottom left = your body   bottom right = your hands   on the object = the prompt
var prompt := ""; var prompt2 := ""; var prompt_at := Vector3.INF; var news := Notices.new(); var caps: Array = []; var boss: NPC = null; var goal := ""; var goal_t := 0.0; var muted := false; var t := 0.0; var lid := 0.0; var pursuit := 0.0; var heat := 0.0; var vis := 0.0; var place := ""; var place_t := 0.0; var place_big := false; var _z := ""; var shell: Shell; var _hp := 100.0; var _tool := ""; var tool_t := 0.0; var pr := Vector2.ZERO; var marks := {}; var _top := 390.0; var _low := 84.0
const PLACES := {stu_wait = "Green room", stu_set = "Studio B", stu_gal = "Gallery", stu_plant = "Plant", low_wait = "Lost Property", low_draw = "Drawers", low_blan = "Blankets", low_ledg = "Ledgers", low_desk = "The Attendant", pen_c41 = "Cell forty-one", pen_c40 = "Cell forty", pen_c38 = "Cell thirty-eight", pen_c37 = "Linen", pen_block = "East block", pen_guard = "Officers", pen_intake = "Intake", pen_prop = "Property", pen_wash = "Laundry", pen_drain = "The drain", pen_sump = "The wet end", out = "Alder Street", o_front = "Address Office", o_back = "Fitting room", a_liv = "Number nine", b_foyer = "Number nine", c_liv = "Number nine", j_lobby = "Jubilee Lanes", j_hall = "Lanes one to six", j_off = "Manager", j_pins = "Pin corridor", j_serv = "Service", j_bar = "The Eleventh Pin", j_lock = "Lockers", f_liv = "Finch", h_hall = "Harker", r_liv = "Reyes", e_foy = "The Ellery house", e_und = "The picture house", k_c3 = "Number three", t_house = "The treehouse", e_nur = "Nursery", h_attic = "Attic", h_cel = "Cellar", s_in = "Shed", diner_in = "The Bellflower Diner", mart_in = "Sav-Mor", suds_in = "Suds", hall_in = "Union Hall", tv_in = "Channel Nine", mill_in = "The mill", auto_in = "Hale Auto"}
const SUBS := {low_wait = "Underneath", stu_set = "Weller Television", pen_c41 = "Weller County Correctional", out = "Carbon Hill, Ohio", o_front = "Registry of residents", a_liv = "The mint door", b_foyer = "The violet door", c_liv = "The orange door", j_lobby = "League night. Always."}
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; Game.notice.connect(news.push); Game.said.connect(func(w: String, x: String, d: float) -> void: if Cfg.v.captions: caps.append([w, x, d]); if caps.size() > 3: caps.pop_front())
func objective(x: String) -> void: if x != goal: goal = x; goal_t = 9.0; if x != "": Sfx.play("ui_note", null, -10)
func fighting() -> bool: return pursuit > .1
func _process(d: float) -> void:
	var k: float = minf(Cfg.v.hud_scale, 1.6 / Cfg.v.text); scale = Vector2(k, k); position = Vector2.ZERO; size = get_parent_control().size / k
	t += d; var busy := fighting() or talking(); if not busy: goal_t = maxf(goal_t - d, 0); place_t = maxf(place_t - d, 0)
	news.tick(d, busy); for q: Array in caps: q[2] -= d
	caps = caps.filter(func(q: Array) -> bool: return q[2] > 0); var p = Game.player as Player; var s := 0.0; var ch := false
	if p and not muted:
		for f: Node in get_tree().get_nodes_in_group("foe"): s = maxf(s, f.susp if f.mind != "chase" else 0.0); ch = ch or f.mind == "chase"
		st_t -= d; if p.zone != _z or (_z == "out" and st_t <= 0): _sign(p)
		if p.hp < _hp - .5 or p.aiming or p.lock or ch: heat = 3.5
		_hp = p.hp; var tl := "%s%s%d%d%d" % [Game.s.weapon, Game.s.tuning, p.charges, Game.count("coin"), Game.count("mints")]; if tl != _tool: _tool = tl; tool_t = 4.0
	heat = maxf(heat - d, 0); tool_t = maxf(tool_t - d, 0); lid = lerpf(lid, s, minf(d * 8, 1)); pursuit = move_toward(pursuit, 1.0 if ch else 0.0, d * 3); vis = move_toward(vis, 1.0 if heat > 0 else 0.0, d * 4); queue_redraw()
var st_t := 0.0
func _sign(p: Player) -> void: # the name of the room, or of the street you have turned into
	st_t = .8; var was := _z; _z = p.zone; var n: String = PLACES.get(_z, "")
	if _z == "out": n = Plan.sign_at(p.global_position); n = place if n == "" and was == "out" else n
	if n == "" or n == place or fighting(): return
	place = n; place_big = not Game.flag("seen_" + _z) and SUBS.has(_z); place_t = 4.2 if place_big else 2.4; if place_big: Game.s.flags["seen_" + _z] = true; Sfx.play("place", null, -6)
func talking() -> bool: return shell != null and (shell.talk.visible or shell.intro.visible)
# ---- drawing helpers
func _txt(p: Vector2, s: String, role: String, c := Color.TRANSPARENT, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, sz := 0, a := 1.0) -> void:
	var r: Array = Ui.ROLE[role]; var f = Ui.font(role); var z = Ui.fs(sz if sz else r[1]); if r[4]: s = s.to_upper()
	c = Color(r[3] if c.a == 0 else c, (1.0 if c.a == 0 else c.a) * a); draw_string_outline(f, p, s, al, w, z, 5, Color(.03, .02, .05, .85 * c.a)); draw_string(f, p, s, al, w, z, c)
func _w(s: String, role: String, sz := 0) -> float: var r: Array = Ui.ROLE[role]; return Ui.font(role).get_string_size(s.to_upper() if r[4] else s, 0, -1, Ui.fs(sz if sz else r[1])).x
## darkness that fades at both ends, so text sits on the scene without a box
func _burn(r: Rect2, a: float) -> void:
	var c := Color(Ui.INK, a); var z := Color(Ui.INK, 0); var m := r.size.x * .22; for q: Array in [[0.0, m, z, c], [m, r.size.x - m, c, c], [r.size.x - m, r.size.x, c, z]]: draw_polygon(PackedVector2Array([r.position + Vector2(q[0], 0), r.position + Vector2(q[1], 0), r.position + Vector2(q[1], r.size.y), r.position + Vector2(q[0], r.size.y)]), PackedColorArray([q[2], q[3], q[3], q[2]]))
func _mark(n: String, r: Rect2) -> void: marks[n] = r
func _draw() -> void:
	marks.clear(); var p = Game.player as Player; var W := size.x; var H := size.y; if not talking(): _news(W, H)
	if p == null or muted: return
	if talking(): return
	var calm: float = [0.0, .4, 1.0][int(Cfg.v.hud_calm)]; _body(p, H, maxf(vis, 1.0 if p.hp < p.max_hp * .5 else calm)); _hands(p, W, H, maxf(maxf(vis, calm), clampf(tool_t, 0, 1))); _powers(p, W, H, maxf(maxf(vis, calm), clampf(tool_t, 0, 1))); _goal(); _speech(W, H); _place(H); _watch(W); _threats(p, W, H)
	if p.aiming or p.lock: _reticle(p)
	if prompt != "": _prompt(p, W, H)
	if boss and is_instance_valid(boss) and not boss.dead and boss.hostile and boss.mind == "chase": _boss(W, H)
	if p.tint_hurt > 0: draw_rect(Rect2(0, 0, W, H), Color(.7, .1, .05, .22 * p.tint_hurt * Cfg.v.flash))
	if p.hp < 30 and not p.dead: for i in 6: draw_rect(Rect2(i * 5, i * 5, W - i * 10, H - i * 10), Color(.6, .08, .04, .1 * (1 + .5 * sin(t * 5)) * Cfg.v.flash), false, 5)
	if Game.rehearsal: var x := "Rehearsal. Nothing here is kept."; _txt(Vector2(W / 2 - _w(x, "tiny", 14) / 2, H - 10), x, "tiny", Ui.VIOLET, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
# ---- top left
func _goal() -> void:
	var mode: int = Cfg.v.hud_goal; if goal == "" or mode == 2: return
	var a := (clampf(goal_t, 0, 1) if mode == 0 else 1.0) * (1.0 - pursuit); if a <= .01: return
	var f = Ui.font("note"); var z = Ui.fs(17); var h = f.get_multiline_string_size(goal, 0, 300, z).y; draw_rect(Rect2(26, 27, 3, h - 2), Color(Ui.SODIUM, a)); draw_multiline_string_outline(f, Vector2(38, 26 + f.get_ascent(z)), goal, 0, 300, z, -1, 5, Color(.03, .02, .05, .85 * a)); draw_multiline_string(f, Vector2(38, 26 + f.get_ascent(z)), goal, 0, 300, z, -1, Color(Ui.BONE, a)); _mark("goal", Rect2(24, 24, 316, h + 4))
# ---- top right
func _news(W: float, H := 540.0) -> void:
	if not Cfg.v.hud_news: return
	var y := 26.0; for q: Dictionary in news.live:
		if y > H * (.22 if prompt != "" else .6): break # never down into the middle of the view
		var a := clampf(minf(q.t * 2, q.age * 5), 0, 1); var K: Array = Notices.KIND[q.kind]; var s := Notices.line(q); var pic: bool = q.icon != "" and Lib.icon_names.has(q.icon); var f := Ui.font("note"); var z := Ui.fs(16); var ts := f.get_multiline_string_size(s, 0, 250, z, 3); var x := W - 28 + (1 - a) * 18; var ix := 40.0 if pic else 0.0; var x0 := x - ts.x - ix; var hh := Ui.fs(14) + 2.0 if K[1] != "" else 0.0; var h := ts.y + hh + 2
		_burn(Rect2(x0 - 50, y - 3, ts.x + ix + 74, h + 4), .5 * a); if K[1] != "": _txt(Vector2(x0, y + Ui.fs(12)), K[1], "tiny", Color(K[2], .95), 0, -1, 14, a)
		if q.kind != "note": draw_line(Vector2(x0, y + h), Vector2(x, y + h), Color(K[2], (.5 + .5 * q.pop) * a), 1.0 + q.pop)
		var o := Vector2(x0, y + hh + f.get_ascent(z)); draw_multiline_string_outline(f, o, s, 0, 250, z, 3, 5, Color(.03, .02, .05, .85 * a)); draw_multiline_string(f, o, s, 0, 250, z, 3, Color(Ui.STAMP.lightened(.2) if q.kind == "warn" else Ui.BONE, a)); if pic: draw_texture_rect(Lib.icon(q.icon), Rect2(x - 34, y, 34, 34), false, Color(1, 1, 1, a))
		_mark("news%d" % int(y), Rect2(x0, y - 2, ts.x + ix, h + 4)); y += h + 9
# ---- top centre: an eyelid
func _watch(W: float) -> void:
	if lid <= .02 and pursuit <= .02: return
	var c := Vector2(W / 2, 40); var o := maxf(lid, pursuit); var h := lerpf(1.0, 13, o); var up := PackedVector2Array(); var dn := PackedVector2Array(); for i in 13: var u := i / 12.0; var q := sin(u * PI); up.append(c + Vector2(lerpf(-32, 32, u), -q * h)); dn.append(c + Vector2(lerpf(32, -32, u), q * h * .8))
	var P := up.duplicate(); P.append_array(dn); if h > 3: draw_colored_polygon(P, Ui.BONE if pursuit < .5 else Color("#ffc0a0")); var r := minf(h * .8, 8); draw_circle(c, r, Ui.STAMP if o > .95 else Color("#4a4166")); draw_circle(c, r * .45, Ui.INK)
	P.append(up[0]); draw_polyline(P, Ui.INK, 5); draw_polyline(P, Ui.STAMP if pursuit > .5 else Ui.BONE, 1.5); _mark("eye", Rect2(W / 2 - 34, 24, 68, 32))
	if pursuit > .01: for sx in [-1, 1]: var bx: float = W / 2 + sx * lerpf(130, 52, pursuit); draw_line(Vector2(bx, 28), Vector2(bx, 52), Color(Ui.STAMP, pursuit), 2)
# ---- bottom left: a ruler for your health, a line for your breath
func _body(p: Player, H: float, a: float) -> void:
	if a <= .01: return
	var x := 28.0; var y := H - 44; var w := 190.0; var v := clampf(p.hp / p.max_hp, 0, 1); var c = Ui.BONE if p.hp > 30 else (Ui.STAMP if fmod(t, .6) < .4 else Color("#ff9060"))
	draw_rect(Rect2(x - 3, y - 3, w + 6, 14), Color(Ui.INK, .7 * a)); draw_rect(Rect2(x, y, w * v, 8), Color(c, a)); for i in 21: draw_rect(Rect2(x + i * w / 20 - (1 if i == 20 else 0), y + 8, 1, 6 if i % 5 == 0 else 3), Color(Ui.BONE, .7 * a)); if i % 5 == 0 and i > 0 and i < 20: draw_rect(Rect2(x + i * w / 20, y, 1, 8), Color(Ui.INK, .8 * a))
	_txt(Vector2(x + w + 10, y + 11), str(ceili(p.hp)), "stat", c, 0, -1, 18, a); var sw = w * p.max_stam / 100.0; draw_rect(Rect2(x - 1, y + 18, sw + 2, 5), Color(Ui.INK, .7 * a)); draw_rect(Rect2(x, y + 19, sw * p.stam / p.max_stam, 3), Color(Ui.SODIUM if p.stam > 12 else Ui.STAMP, a))
	if p.posture > 4: draw_rect(Rect2(x, y - 9, w * p.posture / p.max_posture, 3), Color(Ui.VIOLET, a))
	_mark("body", Rect2(x - 3, y - 10, w + 50, 38)); if not Cfg.v.hud_sense or not (p.crouching or lid > .05): return
	var nz := clampf(p.last_step_r / 10.0, 0, 1) if p.model.speed > .2 else 0.0; var o := Vector2(x + 7, y - 24); draw_circle(o, 8, Color(Ui.INK, .8)); draw_circle(o, 6, Color("#f0d890").lerp(Color("#20243c"), 1 - p.expo)); draw_arc(o, 8, 0, TAU, 18, Ui.ASH, 1); for i in 5: draw_rect(Rect2(x + 24 + i * 6, y - 18 - i * 3, 3, 3 + i * 3), Ui.BONE if nz * 5 > i + .3 else Color(Ui.ASH, .35))
	_txt(Vector2(x + 60, y - 18), "In the light" if p.expo > .6 else ("Half lit" if p.expo > .3 else "In the dark"), "small", Color.TRANSPARENT, 0, -1, 15)
# ---- bottom right: one cell per thing in hand
func _hands(p: Player, W: float, H: float, a: float) -> void:
	if a <= .01: return
	var x := W - 28.0; var y := H - 30; var x1 := x; var col := Color(1, 1, 1, a); var cells: Array = []
	if Game.count("mints") > 0: cells.append(["mints", str(Game.count("mints")), Ui.BONE])
	if Game.count("coin") > 0: cells.append(["coin", str(Game.count("coin")), Ui.BONE])
	var rg: String = Game.s.ranged; if rg != "fork" and Game.has(rg): var am: String = Game.RANGED[rg].ammo; cells.append([rg, str(Game.count(am)) if am != "" else "", Ui.BONE if am == "" or Game.count(am) > 0 else Ui.STAMP])
	elif Game.has("fork"): cells.append(["fork", "", Color(Game.TUNE_COL[Game.s.tuning])])
	for q: Array in cells:
		x -= 40; draw_texture_rect(Lib.icon(q[0]), Rect2(x + 2, y - 36, 32, 32), false, col if q[0] != "fork" else Color(q[2].lerp(Color.WHITE, .35), a)); if q[1] != "": _txt(Vector2(x + 24, y - 4), q[1], "stat", q[2], 0, -1, 15, a)
		if q[0] == "fork": for i in 3: draw_rect(Rect2(x + 4 + i * 10, y - 4, 7, 4), Color(Ui.INK, .8 * a)); draw_rect(Rect2(x + 4 + i * 10, y - 4, 7, 3), Color(q[2] if p.charges > i else Ui.ASH.darkened(.5), a))
	x -= 46; var wp: String = Game.s.weapon; var tx: Texture2D = shell.main.item_pics.get(Game.WEAPONS[wp].mesh) if shell and not Lib.icon_names.has(wp) else Lib.icon(wp); if tx: draw_texture_rect(tx, Rect2(x, y - 40, 40, 40), false, col)
	draw_line(Vector2(x, y + 4), Vector2(x1, y + 4), Color(Ui.BONE, .4 * a)); _txt(Vector2(x1 - 220, y + 4 + Ui.fs(15)), Game.ITEMS[wp].n, "small", Color.TRANSPARENT, HORIZONTAL_ALIGNMENT_RIGHT, 220, 15, a); _mark("hands", Rect2(x, y - 40, x1 - x, 62))
## just above: the seven powers, four and then three. A slot fills from the bottom while it is waiting, and goes grey when it cannot be paid for.
const PADS := ["A", "X", "Y", "B", "LB", "LT", "RT"]
func _powers(p: Player, W: float, H: float, a: float) -> void:
	if a <= .01 or (W < 940 and caps.size() and not fighting()): return # very large text: whoever is talking has the space
	var pw := p.laws.pw; var S := Book.slots(); var z := 34.0; var x := W - 28.0 - 7 * (z + 5) - 10 + 5; var x0 := x; var y := H - 134.0; var pad := p.layer()
	for i in 7:
		if i == 4: x += 10
		var R := Rect2(x, y, z, z); draw_rect(R.grow(2), Color(Ui.INK, .72 * a)); x += z + 5; var k: String = S[i]; if k == "": draw_rect(R, Color(Ui.ASH, .16 * a)); continue
		var b := Book.ab(k); var q := pw.share(k); var ok := q >= 1 and pw.afford(b.cost) and pw.shut <= 0 and (b.law == "" or p.stam >= p.laws.cost(b.law)); var live = pw.on.has(pw._mark(b)) or pw.hold.get("i", -1) == i or (k == "cards" and pw.card.size() > 0)
		var tx := Lib.icon(b.icon); draw_texture_rect(tx, R, false, Color(1, 1, 1, a) if ok or live else Color(.36, .34, .4, a)); if q < 1: var h := z * q; draw_rect(Rect2(R.position + Vector2(0, z - h), Vector2(z, h)), Color(Ui.BONE, .14 * a)); draw_rect(Rect2(R.position + Vector2(0, z - h), Vector2(z, 1)), Color(Ui.BONE, .7 * a))
		if live: draw_rect(R.grow(1), Color(Ui.SODIUM, a), false, 2)
		if pw.hold.get("i", -1) == i and b.time > 0: draw_rect(Rect2(R.position + Vector2(0, -6), Vector2(z * clampf(pw.hold.t / b.time, 0, 1), 3)), Color(Ui.SODIUM, a))
		var n: String = PADS[i] if pad else Cfg.label(Powers.ACTS[i]).left(3); _txt(Vector2(R.position.x, y + z + 14), n, "tiny", Ui.SODIUM if pad else Ui.BONE, HORIZONTAL_ALIGNMENT_CENTER, z, 13, a)
	_mark("powers", Rect2(x0 - 2, y - 2, W - 28 - x0, z + 20)); var G := pw.G(); var w := 190.0; var gx := 28.0; var gy := H - 16.0; var c := Color(Book.cls(Kinds.id()).tint).lightened(.15); var bad: bool = (G.get("fill", false) and pw.gauge > pw.top() * .8) or pw.shut > 0; if bad: c = Ui.STAMP.lightened(.2)
	draw_rect(Rect2(gx - 1, gy, w + 2, 6), Color(Ui.INK, .75 * a)); if G.get("whole", false): for i in int(pw.top()): var s := w / pw.top(); draw_rect(Rect2(gx + i * s, gy + 1, (s - 3) * clampf(pw.gauge - i, 0, 1), 4), Color(c, a))
	else: draw_rect(Rect2(gx, gy + 1, w * clampf(pw.gauge / pw.top(), 0, 1), 4), Color(c, a)); if pw.kept() > 0: var s := w * pw.kept() / pw.top(); draw_rect(Rect2(gx + w - s, gy + 1, s, 4), Color(Ui.ASH, .6 * a))
	_txt(Vector2(gx + w + 10, gy + 7), "Overheated" if pw.shut > 0 else G.n, "tiny", Color(c, 1), 0, -1, 14, a)
# ---- lower centre: subtitles, no box
func _speech(W: float, H: float) -> void:
	_top = H * .72; _low = 84.0; for n: String in marks: if n == "goal" or n.begins_with("news"): _low = maxf(_low, marks[n].end.y)
	var y := H - (118.0 if boss and is_instance_valid(boss) and boss.mind == "chase" and not boss.dead else (84.0 if W > 1250 or (W < 940 and not fighting()) else 146.0)); var f = Ui.font("speech"); var z = Ui.fs(19 * Cfg.v.sub); var mw := clampf(W - 2 * 336.0, 520.0, 620.0)
	for i in range(caps.size() - 1, -1, -1):
		var q: Array = caps[i]; var a := clampf(q[2] * 3, 0, 1); var id := People.id_of(q[0]); var c = Color(People.D[id].col) if id != "" else Ui.ASH; var h = f.get_multiline_string_size(q[1], 1, mw, z).y; y -= h; var o := Vector2(W / 2 - mw / 2, y)
		var tw = f.get_multiline_string_size(q[1], 1, mw, z).x; _burn(Rect2(W / 2 - tw / 2 - 50, y - (Ui.fs(15) + 4 if q[0] != "" else 0), tw + 100, h + Ui.fs(15) + 6), .62 * a); draw_multiline_string_outline(f, o + Vector2(0, f.get_ascent(z)), q[1], 1, mw, z, -1, 5, Color(.03, .02, .05, .85 * a)); draw_multiline_string(f, o + Vector2(0, f.get_ascent(z)), q[1], 1, mw, z, -1, Color(Ui.BONE, a))
		_mark("speech%d" % i, Rect2(W / 2 - tw / 2, y - Ui.fs(15) - 2, tw, h + Ui.fs(15))); if q[0] != "": _txt(Vector2(W / 2 - _w(q[0], "label") / 2, y - 1), q[0], "label", c, 0, -1, 0, a)
		y -= Ui.fs(15) + 10; _top = minf(_top, y - Ui.fs(34))
# ---- places
func _place(H: float) -> void:
	if place_t <= 0 or fighting(): return
	var o := Vector2(30, H - (118 if p_low() else 92)); if not place_big: _txt(o, place, "sub", Color.TRANSPARENT, 0, -1, 24, clampf(place_t, 0, 1)); _mark("place", Rect2(o.x, o.y - 24, _w(place, "sub", 24), 30)); return
	var q := 4.2 - place_t; var a := clampf(minf(q * 2, place_t), 0, 1); var f: Font = Ui.caps; var z = Ui.fs(84); var x := o.x; var up := place.to_upper(); for i in up.length():
		var g := clampf(q * 5 - i * .22, 0, 1); var cw := f.get_string_size(up[i], 0, -1, z).x; draw_string_outline(f, Vector2(x, o.y + (1 - g) * 14), up[i], 0, -1, z, 6, Color(.03, .02, .05, .7 * a * g)); draw_string(f, Vector2(x, o.y + (1 - g) * 14), up[i], 0, -1, z, Color(Ui.BONE, a * g)); x += cw + 6
	draw_line(o + Vector2(0, 10), o + Vector2((x - o.x) * clampf(q * 1.6, 0, 1), 10), Color(Ui.STAMP, a), 2); _txt(o + Vector2(0, 28), "%s  /  %s" % [SUBS.get(_z, "Carbon Hill"), {dusk = "October 31, 1998, dusk", night = "October 31, 1998, late", dawn = "November 1, 1998, morning"}.get(Game.s.time, "1998")], "tiny", Ui.BONE, 0, -1, 14, a * clampf(q * 2 - 1, 0, 1)); _mark("place", Rect2(o.x, o.y - z * .9, x - o.x, z + 30))
func p_low() -> bool: return Game.player is Player and Cfg.v.hud_sense and (Game.player.crouching or lid > .05) # the light and noise reading sits just above the bars
# ---- on the object
func _prompt(p: Player, W: float, H: float) -> void:
	var q := Vector2(W / 2, H * .62); if prompt_at != Vector3.INF and not p.cam.is_position_behind(prompt_at): q = p.cam.unproject_position(prompt_at) * size / Vector2(p.cam.get_viewport().size)
	q = Vector2(clampf(q.x, W * .18, W * .72), clampf(q.y, minf(_low + 26, _top), _top)); pr = q if pr == Vector2.ZERO or pr.distance_to(q) > 260 else pr.lerp(q, .3); q = pr.round()
	draw_arc(q, 4 + sin(t * 4), 0, TAU, 14, Ui.INK, 4); draw_arc(q, 4 + sin(t * 4), 0, TAU, 14, Ui.SODIUM, 1.6); draw_line(q + Vector2(6, 0), q + Vector2(24, 0), Color(Ui.SODIUM, .8), 1); var kw := _key(q + Vector2(26, 0), Cfg.label("interact")); var o := q + Vector2(34 + kw, 6); var mw := minf(W - o.x - 24, 330); var f = Ui.font("note"); var z = Ui.fs(17)
	for n: String in marks: if n.begins_with("news") and marks[n].end.y > q.y - 18: mw = clampf(marks[n].position.x - o.x - 12, 150, mw) # beside the news, not across it
	var h = f.get_multiline_string_size(prompt, 0, mw, z).y; draw_multiline_string_outline(f, o, prompt, 0, mw, z, 3, 6, Color(.03, .02, .05, .9)); draw_multiline_string(f, o, prompt, 0, mw, z, 3, Ui.BONE); if prompt2 != "": _txt(o + Vector2(0, h - 2), prompt2, "small", Ui.ASH.lightened(.2))
	_mark("prompt", Rect2(q + Vector2(26, -14), Vector2(kw + 8 + minf(_w(prompt, "note", 17), mw), h + 8)))
func _key(at: Vector2, k: String) -> float:
	var z = Ui.fs(16); var w := maxf(Ui.mono.get_string_size(k, 0, -1, z).x + 12, 24); var h = z + 8.0; draw_rect(Rect2(at - Vector2(1, h / 2 + 1), Vector2(w + 2, h + 3)), Ui.INK); draw_rect(Rect2(at - Vector2(0, h / 2), Vector2(w, h)), Ui.BONE); draw_rect(Rect2(at + Vector2(0, h / 2 - 2), Vector2(w, 2)), Ui.ASH); draw_string(Ui.mono, at + Vector2((w - Ui.mono.get_string_size(k, 0, -1, z).x) / 2, z * .36), k, 0, -1, z, Ui.INK); return w
# ---- the fight
func _threats(p: Player, W: float, H: float) -> void:
	if not Cfg.v.hud_threat: return
	for f: Node in get_tree().get_nodes_in_group("foe"):
		if f.dead or f.mind != "chase": continue
		var loc: Vector3 = p.cam.global_transform.affine_inverse() * f.chest(); var on: bool = loc.z < 0 and absf(loc.x) < -loc.z * .95; if on: continue
		var hot: bool = f.state == "attack"; var ang := atan2(loc.x, -loc.z) - PI / 2; var c := Vector2(W, H) / 2; var R := Vector2(W * .4, H * .38); var o := c + Vector2.from_angle(ang) * R; var n := (o - c).normalized(); var s := 13.0 if hot else 8.0; draw_colored_polygon(PackedVector2Array([o + n * s, o + n.orthogonal() * s * .8 - n * s * .3, o - n.orthogonal() * s * .8 - n * s * .3]), Color(Ui.STAMP, 1.0 if hot else .5)); if hot: _txt(o - n * 30 - Vector2(4, -6), "!", "warn", Ui.STAMP, 0, -1, 24)
func _boss(W: float, H: float) -> void:
	var w := 430.0; var o := Vector2(W / 2 - w / 2, H - 40); var P: Dictionary = {n = boss.title, t = ""} if boss.has_meta("own") else People.get_(boss.get_meta("id", "alma")); var z := 44; _burn(Rect2(o - Vector2(60, 46), Vector2(w + 120, 80)), .55); _txt(o + Vector2(-2, -8), P.n, "boss", Color.TRANSPARENT, 0, -1, z); _txt(o + Vector2(0, -10), P.t, "tiny", Ui.SODIUM, HORIZONTAL_ALIGNMENT_RIGHT, w, 14)
	draw_rect(Rect2(o, Vector2(w, 7)), Color(Ui.INK, .9)); draw_rect(Rect2(o, Vector2(w * clampf(boss.hp / boss.max_hp, 0, 1), 7)), Ui.STAMP); for i in range(1, 10): draw_rect(Rect2(o.x + i * w / 10, o.y, 1, 7), Color(Ui.INK, .7))
	if boss.shell > 0: for i in 10: var v := clampf(boss.shell / 10.0 - i, 0, 1); draw_rect(Rect2(o.x + i * w / 10, o.y + 10, w / 10 - 2, 4), Color(Ui.INK, .8)); draw_rect(Rect2(o.x + i * w / 10, o.y + 10, (w / 10 - 2) * v, 4), Color("#d8a040"))
	var ps := w * clampf(boss.posture / boss.max_posture, 0, 1); draw_rect(Rect2(W / 2 - ps / 2, o.y + 17, ps, 3), Ui.BONE); _mark("boss", Rect2(o - Vector2(0, 40), Vector2(w, 62)))
func _reticle(p: Player) -> void:
	var c := size / 2
	if p.aiming:
		var k := clampf(p.hold / .6, 0, 1); var col := Color(Game.TUNE_COL[Game.s.tuning]); for a in 4: var d := Vector2.from_angle(a * PI / 2 + PI / 4); draw_line(c + d * lerpf(18, 7, k), c + d * lerpf(26, 13, k), Ui.INK, 5); draw_line(c + d * lerpf(18, 7, k), c + d * lerpf(26, 13, k), col if k < 1 else Color.WHITE, 2.5)
		draw_circle(c, 2, col); return
	if not is_instance_valid(p.lock): return
	var f = p.lock; if p.cam.is_position_behind(f.chest()): return
	var q = p.cam.unproject_position(f.chest()) * size / Vector2(p.cam.get_viewport().size); for i in 4: var d := Vector2.from_angle(i * PI / 2 + PI / 4); var e := d.orthogonal() * 4; draw_polyline([q + d * 17 + e, q + d * 21, q + d * 17 - e], Ui.INK, 5); draw_polyline([q + d * 17 + e, q + d * 21, q + d * 17 - e], Ui.STAMP, 2)
	if f == boss: return
	var o: Vector2 = q + Vector2(-26, 30); draw_rect(Rect2(o - Vector2(1, 1), Vector2(54, 11)), Color(Ui.INK, .85)); draw_rect(Rect2(o, Vector2(52 * clampf(f.hp / f.max_hp, 0, 1), 4)), Ui.STAMP); draw_rect(Rect2(o + Vector2(0, 6), Vector2(52 * clampf(f.posture / f.max_posture, 0, 1), 3)), Ui.BONE)
