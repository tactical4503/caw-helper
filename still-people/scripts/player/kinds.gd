class_name Kinds
extends Node
## The older laws at work, and the questions other systems ask about your class. What the classes are is in data/classes; Book reads it.
## What the sixteen kinds of the older versions are called now.
const WAS := {killer = "slasher", hunter = "slasher", deity = "occultist", saint = "occultist", mechanical = "animatronic", entertainer = "mastermind", host = "mastermind", phantom = "apparition", nobody = "apparition", witness = "dream", dreamer = "dream", broadcast = "cyborg", collector = "mutant"}
const LAWS := {
	wind = {n = "Second Wind", cost = 0, cd = 40.0, d = "Get all your breath back, and mend for five seconds.", rule = "Not while you are being hit."},
	mark = {n = "The Mark", cost = 15, cd = 10.0, d = "Put a cross on someone. Your next blow on them does double and goes through a raised guard.", rule = "You have to see them to mark them."},
	"light" = {n = "Light Body", cost = 30, cd = 16.0, d = "Weigh almost nothing for seven seconds. Jump onto a porch roof. Come down like paper.", rule = "The wind takes you while you are up."},
	kneel = {n = "Kneel", cost = 40, cd = 20.0, d = "Everyone within six metres goes down on their knees for two and a half seconds.", rule = "Not anyone who has already met a god."},
	wound = {n = "Wound Spring", cost = 25, cd = 20.0, d = "For ten seconds blows do a quarter of their harm and the rest is stored. Your next heavy blow lets it all go.", rule = "Unspent, it runs down."},
	applause = {n = "Applause", cost = 30, cd = 18.0, d = "A spotlight comes on where you are looking and somebody starts clapping. People go to see for whom.", rule = "The show is five seconds."},
	thin = {n = "Through the Wallpaper", cost = 35, cd = 10.0, d = "Walk through the wall in front of you.", rule = "Only outdoors, or into rooms you have already stood in."},
	snare = {n = "Snare", cost = 20, cd = 6.0, d = "Leave a wire across the floor. Whoever finds it is held for five seconds, and you hear about it.", rule = "One wire. Laying another takes the first one up."},
	look = {n = "Look Away", cost = 25, cd = 16.0, d = "For eight seconds, one person cannot move while you are looking at them.", rule = "You will want to blink."},
	airwave = {n = "False Signal", cost = 30, cd = 22.0, d = "Every television and radio within twenty-five metres comes on and says your name wrong.", rule = "It needs something to come out of."},
	nap = {n = "Spare Room", cost = 40, cd = 22.0, d = "Put down four metres of somebody's bedroom. Everyone else in it moves as if under blankets.", rule = "It is gone in nine seconds, like any room at night."},
	passenger = {n = "Second Shadow", cost = 35, cd = 20.0, d = "Your shadow gets up, finds the nearest person after you, and holds on for five seconds.", rule = "It needs you to be someone's problem."},
	vow = {n = "Vow", cost = 30, cd = 24.0, d = "For six seconds you cannot be hurt.", rule = "And cannot hurt."},
	limp = {n = "Go Limp", cost = 15, cd = 8.0, d = "Fall down. While you stay down you are an object, and people stop looking for objects.", rule = "Not while somebody has their eyes on you, closer than five metres."},
	fetch = {n = "Fetch", cost = 15, cd = 5.0, d = "The nearest small thing you can see comes to your hand. So do the pockets of anyone who has not noticed you.", rule = "Nothing nailed down."},
	borrow = {n = "Borrowed Face", cost = 35, cd = 30.0, d = "Look exactly like the nearest person for thirty seconds. Nobody suspects them.", rule = "It comes off when you hit someone."},
	call = {n = "The Call", cost = 30, cd = 20.0, d = "A telephone starts to ring where you are looking. Somebody always answers. Use it again and it is you, standing there.", rule = "It rings nine times."},
	hush = {n = "Folded Quiet", cost = 25, cd = 20.0, d = "For ten seconds nothing you do makes a sound.", rule = "You will not hear them either."}}
var p: Player; var L: Laws; var busy := {}; var grav := 1.0; var stored := 0.0; var let_go := -999; var marked: NPC; var _tag: Label3D; var wires: Array = []; var gaze: Array = []; var room := {}; var spot := {}; var pals: Array = []; var blows := 0; var bell := {}; var face_of := ""; var kicked := false; var ghosted := 0.0; var first := true
func _init(pl: Player, l: Laws) -> void: p = pl; L = l; name = "Kinds"
# ---- who you are
static func now(k: String) -> String: return k if Book.is_cls(k) else str(WAS.get(k, "human"))
static func kin() -> Dictionary:
	var K: Variant = Game.s.get("kin"); if not K is Dictionary: K = {}; Game.s.kin = K
	if not K.has("path"): _bring_over(K)
	return K
## a file from before there were classes: what you had grown into comes along
static func _bring_over(K: Dictionary) -> void:
	var evo: Dictionary = K.get("evo", {}); var got: Array = K.get("got", []); var used: Dictionary = K.get("used", {}); K.path = {}; K.xp = {}; K.up = {}; K.slots = {}; K.sets = {}; K.gauge = {}; K.got = []
	for q: String in used: var c := now(q); K.xp[c] = int(K.xp.get(c, 0)) + int(used[q]) * 6
	for e: String in got: for c: String in Book.ORDER: for P: Dictionary in Book.cls(c).paths: if P.evos.has(e) and not K.got.has(P.id): K.got.append(P.id)
	for q: String in evo: var c := now(q); for P: Dictionary in Book.cls(c).paths: if P.evos.has(evo[q]): K.path[c] = P.id; K.xp[c] = maxi(int(K.xp.get(c, 0)), Book.need(3))
	K.half = now(K.half) if K.get("half", "") != "" else ""; K.erase("evo"); K.erase("used")
static func id() -> String: return now(Game.s.recipe.get("persona", {}).get("kind", "human"))
static func half() -> String: var h: String = kin().half; return h if h != "" and h != id() else ""
static func path(c := id()) -> Dictionary:
	var w: String = kin().path.get(c, ""); if w == "": return {}
	for P: Dictionary in Book.cls(c).paths: if P.id == w: return P
	return {}
## what a standing rule comes to for you: your own class in full, the other half at half strength, and whatever is on you just now
static func m(k: String) -> float:
	var h := half(); var x: float = float(Book.cls(id()).mods.get(k, 1.0)) * float(path().get("mods", {}).get(k, 1.0)) * (lerpf(1.0, float(Book.cls(h).mods.get(k, 1.0)), .5) if h != "" else 1.0)
	x *= Past.m(k) * Attire.mod(k); if k == "expo" and Legend.on("strange", 70) and (float(Game.s.hour) > 20 or float(Game.s.hour) < 6): x *= .82
	var p = Game.player as Player; return x * p.laws.pw.mod(k) if p and is_instance_valid(p) and p.laws else x
static func own() -> Array:
	var a := []; for q: Ability in Book.all().values(): if q.law != "" and q.classes.size() and Book.mine(q) and Book.why_not(q.id) == "": a.append(q.law)
	return a
static func has(e: String) -> bool: return path().get("evos", []).has(e) or (half() != "" and path(half()).get("evos", []).has(e))
static func title() -> String: var P := path(); var h := half(); return (str(P.n) if P.size() else Book.cls(id()).title) + ((", half " + Book.cls(h).title.to_lower()) if h != "" else "")
## the first way to go comes at rank 3, the second at 6, the third at 9. "" when it can be taken, otherwise why not
static func why_not(k: String, e: String) -> String:
	if kin().got.has(e): return ""
	var n := 0; for P: Dictionary in Book.cls(k).paths: if kin().got.has(P.id): n += 1
	if Book.rank(k) < 3 * (n + 1): return "%s rank %d" % [Book.cls(k).title, 3 * (n + 1)]
	return "" if Game.s.points > 0 else "A skill point"
static func become(k: String, e: String) -> bool:
	if why_not(k, e) != "": return false
	if not kin().got.has(e):
		Game.s.points -= 1; kin().got.append(e); for P: Dictionary in Book.cls(k).paths: if P.id == e: Game.note("I am turning into something: %s." % P.n)
	if kin().path.get(k, "") == e: kin().path.erase(k)
	else: kin().path[k] = e
	Game.changed.emit(); return true
static func can_half() -> bool: return Book.rank() >= 4 or kin().got.size() >= 2
static func take_half(k: String) -> void:
	if not can_half(): return
	kin().half = "" if kin().half == k else k; sync(); Game.changed.emit()
## laws that come with the class sit beside the borrowed ones, and the slots are put right
static func sync() -> void:
	var A: Array = Game.s.laws; var mine := own(); for q: Ability in Book.all().values(): if q.law != "" and q.classes.size() and A.has(q.law) and not mine.has(q.law): A.erase(q.law)
	for l: String in mine: if not A.has(l): A.append(l)
	Book.fill()
# ---- what other systems ask
func on(k: String) -> bool: return busy.get(k, 0.0) > 0
func unseen() -> bool: return p.state == "limp" or ghosted > 0
func silent() -> bool: return on("hush") or ghosted > 0 or (has("slow") and p.held("walk"))
func passing() -> bool: return on("borrow")
func harm(h: Dictionary) -> bool:
	# true: it never happened
	if on("vow"):
		blows += 1; Fx.burst(L.world(), p.chest(), "#f0e8c0", 6); Sfx.play("block", p.chest()); if has("protector") and h.from is Fighter and is_instance_valid(h.from): h.from.receive({dmg = h.dmg, post = h.get("post", 10.0) + 20.0, from = p, kind = "mirror"})
		return true
	if on("wound"): stored += h.dmg; h.dmg *= .25; h.post = h.get("post", 0.0) * .4
	if on("wind"): busy.wind = 0.0
	if h.dmg >= p.hp and has("revenant") and int(kin().get("back", 0)) != int(Game.s.day): kin().back = int(Game.s.day); h.dmg = 0.0; h.post = 0.0; p.hp = 45; p.iframe = 1.6; Fx.ring(L.world(), p.global_position, "#c8d0b0", 4); Game.tell("Not yet", "receiver"); for f: NPC in L.foes(4.0): f.posture_hit(60, false)
	return false
## before a blow of yours lands on someone
func on_hit(f: NPC, h: Dictionary) -> void:
	if h.kind != "melee": return
	if f == marked and is_instance_valid(marked): h.dmg *= 2.0; h.unblock = true; h.heavy = true; _unmark(); Fx.burst(L.world(), f.chest(), "#e03030", 16); if has("butcher") and f.hp - h.dmg <= 0: p.stam = p.max_stam; var n := _near_foe(14.0, f); if n: _mark(n)
	if on("borrow"):
		if has("undefined") and first: first = false
		else: busy.borrow = 0.0; _faceoff()
	if on("wound") and p.atk.get("heavy", false) and stored > 0 and Time.get_ticks_msec() - let_go > 350: # one swing lets go once, however many it lands on
		let_go = Time.get_ticks_msec()
		var x := stored * 1.3 + 12.0; stored = stored * .5 if has("clockwork") else 0.0; if stored < 4: busy.wound = 0.0; p.model.set_flash(Color(0, 0, 0, 0))
		Fx.ring(L.world(), p.global_position, "#e0a040", 4.0); Sfx.play("bell_toll", p.chest(), -4, 1.6); h.dmg += x; h.post += x; for q: NPC in L.foes(4.0): if q != f: q.receive({dmg = x * .6, post = x, from = p, kind = "law"})
func _near_foe(r: float, but: NPC = null) -> NPC:
	var b: NPC = null; var bd := r; for f: NPC in L.foes(r): if f != but and f.hostile and f.global_position.distance_to(p.global_position) < bd: bd = f.global_position.distance_to(p.global_position); b = f
	return b
func _ahead(r: float, deg := 28.0) -> Array:
	var c := p.cam.global_position; var z := -p.cam.global_basis.z; return L.foes(r).filter(func(f: NPC) -> bool: return rad_to_deg(z.angle_to(f.chest() - c)) < deg and p.clear_to(f.chest())) if p.cam else []
func _aimed(reach := 12.0) -> Vector3: var r := p.ray(1 | 2, reach); var q: Vector3 = r.position + (r.normal as Vector3) * .4; var y := p._down(q, q.y); return Vector3(q.x, y if not is_nan(y) else p.global_position.y, q.z)
# ---- the powers
func _c_wind() -> bool:
	p.stam = p.max_stam; p.posture = 0; busy.wind = 5.0; Sfx.play("mint", p.chest()); Fx.ring(L.world(), p.global_position, "#d8e0b8", 1.4); if has("neighbor"): for f: NPC in L.foes(12.0): if f.mind in ["search", "look"]: f.susp = 0; f.set_mind("routine"); f.bark("lost")
	return true
func _c_mark() -> bool:
	var A := _ahead(18.0); var f: NPC = p.lock as NPC if p.lock is NPC else null; if f == null: for q: NPC in A: if f == null or q.global_position.distance_to(p.global_position) < f.global_position.distance_to(p.global_position): f = q
	if f == null: return false
	_mark(f); return true
func _mark(f: NPC) -> void:
	_unmark(); marked = f; _tag = Label3D.new(); _tag.text = "✕"; _tag.no_depth_test = true; _tag.fixed_size = true; _tag.pixel_size = .0018; _tag.font_size = 40; _tag.modulate = Color("#e03030"); _tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED; f.add_child(_tag); _tag.position = Vector3(0, 2.15, 0); Sfx.play("paper", f.chest())
func _unmark() -> void:
	marked = null; if _tag and is_instance_valid(_tag): _tag.queue_free()
	_tag = null
func _c_light() -> bool:
	busy.light = 7.0; kicked = false; Sfx.play("hush", p.chest(), 0, 1.5); Fx.burst(L.world(), p.global_position, "#c8e8f0", 16); if has("visitor"): for f: NPC in L.foes(4.0): if f.kind != "alma": f.held_t = 1.6; f.set_state("held"); f.model.stop(); f.velocity.y = 9.0; f.set_meta("up", 1.6)
	return true
func _c_kneel() -> bool:
	var F := L.foes(6.0).filter(func(f: NPC) -> bool: return f.kind != "alma"); if F.is_empty(): return false
	for f: NPC in F: f.held_t = 2.5; f.set_state("held"); f.model.play("kneel"); f.blocking = false; if has("falsegod"): p.stam = minf(p.stam + 30, p.max_stam)
	if has("household"): busy.forgive = 2.4
	Fx.ring(L.world(), p.global_position, "#e8d080", 6.0); Sfx.play("bell_toll", p.chest(), -2, .7); p.model.play("hush"); return true
func _c_wound() -> bool: busy.wound = 10.0; stored = 0; p.model.set_flash(Color(.9, .7, .3, .22)); Sfx.play("neon_tick", p.chest(), 2); return true
func _c_applause() -> bool:
	var at := _aimed(16.0); if spot.has("n") and is_instance_valid(spot.n): spot.n.queue_free()
	var n := Node3D.new(); L.world().add_child(n); n.global_position = at; var c := MeshInstance3D.new(); var q := CylinderMesh.new(); q.top_radius = .15; q.bottom_radius = 1.25; q.height = 5.0; q.cap_top = false; q.cap_bottom = false; q.radial_segments = 14; q.rings = 1; c.mesh = q; c.material_override = Fx._mat("#fff0c0", .16); c.position.y = 2.5; n.add_child(c); var d := MeshInstance3D.new(); var e := CylinderMesh.new(); e.top_radius = 1.25; e.bottom_radius = 1.25; e.height = .02; e.radial_segments = 14; d.mesh = e; d.material_override = Fx._mat("#fff0c0", .35); d.position.y = .03; n.add_child(d)
	if has("illusion"): var x := CharacterModel.new(); n.add_child(x); x.set_recipe(p.model.recipe); x.zone = p.level.zone_at(at); x.rotation.y = p.facing + PI; x.set_base("talk")
	spot = {n = n, t = 5.0, hit = false}; Sfx.play("neon_tick", at, 4); return true
func _c_thin() -> bool:
	var o := p.global_position; var f := p.fwd(); var sp := p.get_world_3d().direct_space_state; var hit := {}; for h: float in [.5, 1.1]: hit = sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * h, o + Vector3.UP * h + f * 1.3, 1)); if not hit.is_empty(): break
	if hit.is_empty(): return false
	for i in 14:
		var c: Vector3 = Vector3(hit.position.x, o.y, hit.position.z) + f * (.45 + i * .22); var y := p._down(c, o.y - .9); if is_nan(y) or absf(y - o.y) > 1.2: continue
		var at := Vector3(c.x, y + .04, c.z); if not p._fits(at, 1.6): continue
		var z := p.level.zone_at(at); if z == p.zone and z != "out" and i < 2: continue
		if z != "out" and not (Game.s.town.get("been", {}) as Dictionary).has(z): Game.tell("You do not know what is in there", "warn"); return false
		var nv := NavigationServer3D.map_get_closest_point(p.get_world_3d().navigation_map, at); if nv.distance_to(at) > 1.0: continue
		Fx.burst(L.world(), p.chest(), "#b8b0d0", 20); var yw := p.yaw; p.place(at, yw); Fx.burst(L.world(), p.chest(), "#b8b0d0", 20); Sfx.play("paper", at); Sfx.play("hush", at); if has("deadair"): ghosted = 4.0
		if has("poltergeist"): L._c_loose()
		return true
	return false
func _c_snare() -> bool:
	while wires.size() >= (3 if has("trapper") else 1): var w: Variant = wires.pop_front(); if is_instance_valid(w): w.queue_free()
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); for i in 18:
		var a := TAU * i / 18; var b := TAU * (i + 1) / 18; for v: Array in [[a, .42], [b, .42], [b, .47], [a, .42], [b, .47], [a, .47]]: im.surface_add_vertex(Vector3(cos(v[0]) * v[1], .03 + .02 * sin(v[0] * 3), sin(v[0]) * v[1]))
	im.surface_end(); var m := MeshInstance3D.new(); m.mesh = im; m.material_override = Fx._mat("#b8a878"); L.world().add_child(m); var at := p.global_position + p.fwd() * .9; var y := p._down(at, at.y); m.global_position = Vector3(at.x, (y if not is_nan(y) else at.y) + .01, at.z); wires.append(m); Sfx.play("place", at); p.model.play("use"); return true
func _c_look() -> bool:
	gaze = _ahead(16.0, 34.0); gaze = gaze.filter(func(f: NPC) -> bool: return f.kind != "alma"); if gaze.is_empty(): return false
	if not has("unblinking"): gaze.sort_custom(func(a: NPC, b: NPC) -> bool: return a.global_position.distance_to(p.global_position) < b.global_position.distance_to(p.global_position)); gaze = [gaze[0]]
	busy.look = 8.0; Sfx.play("held", p.chest()); return true
func _c_airwave() -> bool:
	var n := 0; for q: Array in p.level.sets: if (q[0] as Vector3).distance_to(p.global_position) < 25.0:
		n += 1; Sfx.play("vox_radio", q[0], 6); Game.make_noise(q[0], 14, "coin", p); Fx.ring(L.world(), (q[0] as Vector3) - Vector3.UP * .4, "#80c8d8", 3.0); p.level.chatter = [q[0], 7.0]
	if n == 0: Game.tell("Nothing near here has a speaker"); return false
	if has("deadfreq"): busy.freq = 7.0
	if has("rerun") and Game.s.witnesses.size(): var w: Dictionary = Game.s.witnesses.pop_back(); Game.s.sightings[w.look] = maxi(0, int(Game.s.sightings.get(w.look, 1)) - 1); Game.tell("%s saw it on television" % w.who, "witness")
	return true
func _c_nap() -> bool:
	if room.has("n") and is_instance_valid(room.n): room.n.queue_free()
	var big := has("architect"); var at := _aimed(12.0) if big else p.global_position; var r := 5.2 if big else 4.0; var n := Node3D.new(); L.world().add_child(n); n.global_position = at; var d := MeshInstance3D.new(); var e := CylinderMesh.new(); e.top_radius = r; e.bottom_radius = r; e.height = .02; e.radial_segments = 28; d.mesh = e; d.material_override = Fx._mat("#8070c0", .3); d.position.y = .05; n.add_child(d)
	for q: Array in [["bed", -.55, 0.0], ["table_lamp", .5, .8]]:
		if Lib.has_mesh("props/" + q[0]): var m := Dyn.new(q[0]); m.zone = p.zone; n.add_child(m); m.position = Vector3(r * float(q[1]), .02, r * float(q[2]) * .6)
	room = {n = n, t = 9.0, r = r, who = {}}; Sfx.play("tune_blue", at); return true
func _c_passenger() -> bool:
	var t := _near_foe(16.0); if t == null: return false
	for i in (2 if has("dual") else 1):
		if i == 1: t = _near_foe(16.0, t); if t == null: break
		var s := CharacterModel.new(); L.world().add_child(s); s.set_recipe(p.model.recipe); s.mat.set_shader_parameter("ghost", Vector4(.03, .02, .06, 1)); s.global_position = p.global_position; s.zone = p.zone; pals.append({n = s, f = t, t = 9.0, hold = 0.0})
	Sfx.play("hush", p.chest(), 0, .7); return true
func _c_vow() -> bool: busy.vow = 6.0; blows = 0; p.model.set_flash(Color(1, .95, .7, .28)); Sfx.play("tune_white", p.chest()); return true
func _c_limp() -> bool:
	if p.state != "move" or not p.is_on_floor(): return false
	for f: NPC in L.foes(5.0): if f.sees and f.mind in ["chase", "fight"]: return false
	p.set_state("limp"); p.model.stop(); p.model.set_base(""); p.model.play("down"); p.blocking = false; p.crouching = false; Sfx.play("cloth", p.chest()); for f: NPC in L.foes(30.0): if f.mind in ["chase", "fight"]: f.seen_t = 2.6; f.sees = false; f.susp = .5
	first = true; return true
func _c_fetch() -> bool:
	var n := 0; for i in (2 if has("magpie") else 1):
		var b: Usable = null; var bd := 12.0
		for u: Usable in p.get_tree().get_nodes_in_group("usable"): if u.once and u.vis and u.ok() and not u.major: var q := u.global_position.distance_to(p.global_position); if q < bd and p.clear_to(u.global_position + Vector3.UP * .25, p.eye(), 1): bd = q; b = u
		if b: n += 1; Fx.bolt(L.world(), b.global_position + Vector3.UP * .2, p.model.hand_pos(), "#d8c078"); b.use()
	for f: NPC in L.foes(7.0) + p.get_tree().get_nodes_in_group("res").filter(func(r: NPC) -> bool: return not r.dead and r.global_position.distance_to(p.global_position) < 7.0):
		if f.kind == "alma" or f.has_meta("robbed") or f.has_meta("kid") or not p.clear_to(f.chest()): continue
		if f.mind in ["chase", "fight"]:
			if has("curator"): f.posture_hit(55, false); Fx.bolt(L.world(), f.chest(), p.model.hand_pos(), "#d8c078"); n += 1; break
			continue
		f.set_meta("robbed", true); Game.give(["coin", "coin", "mints", "film", "nails"][randi() % 5], 1 + randi() % 2); Fx.bolt(L.world(), f.chest(), p.model.hand_pos(), "#d8c078"); n += 1; if not has("magpie") or n >= 2: break
	if n: Sfx.play("pickup", p.chest())
	return n > 0
func _c_borrow() -> bool:
	var b: NPC = null; var bd := 9.0; for f: NPC in p.get_tree().get_nodes_in_group("res") + L.foes(9.0): if not f.dead and not f.has_meta("kid") and f.kind != "alma" and f.global_position.distance_to(p.global_position) < bd: bd = f.global_position.distance_to(p.global_position); b = f
	if b == null: return false
	Fx.burst(L.world(), p.eye(), "#e8dcc0", 20); p.model.set_recipe(b.model.recipe); p.set_weapon(Game.s.weapon); busy.borrow = 30.0; first = true; face_of = b.title; for f: NPC in L.foes(20.0): if not f.sees: f.susp = 0; f.set_mind("routine")
	Sfx.play("paper", p.chest()); Game.tell("You look like " + b.title); return true
func _faceoff() -> void: face_of = ""; Fx.burst(L.world(), p.eye(), "#e8dcc0", 20); Sfx.play("paper", p.chest()); p.apply_look()
func _c_call() -> bool:
	var at := _aimed(14.0); var n := Dyn.new("phone_desk"); n.zone = p.level.zone_at(at); L.world().add_child(n); n.global_position = at; bell = {n = n, t = 12.0, ring = 0.0, at = at}; L.cd.call = 1.0; return true
func _c_hush() -> bool: busy.hush = 10.0; Sfx.play("hush", p.chest()); p.model.play("hush"); return true
## The second half of The Call: pick up from here, and be there.
func answer() -> bool:
	if not bell.has("n") or not is_instance_valid(bell.n): return false
	var at: Vector3 = bell.at; var ok := false; for i in 9:
		var q := at + (Vector3(cos(i * .8), 0, sin(i * .8)) * .75 if i else Vector3.ZERO); var y := p._down(q, q.y); if is_nan(y): continue
		var path := NavigationServer3D.map_get_path(p.get_world_3d().navigation_map, p.global_position, Vector3(q.x, y, q.z), true); if path.size() and path[-1].distance_to(Vector3(q.x, y, q.z)) < 1.0 and p._fits(Vector3(q.x, y + .04, q.z), 1.6): Fx.burst(L.world(), p.chest(), "#80c8d8", 18); p.place(Vector3(q.x, y + .04, q.z), p.yaw); Fx.burst(L.world(), p.chest(), "#80c8d8", 18); ok = true; break
	bell.n.queue_free(); bell = {}; L.cd.call = 20.0; Sfx.play("coin", p.chest()); return ok
func _physics_process(d: float) -> void:
	ghosted = maxf(ghosted - d, 0); grav = .32 if on("light") else 1.0; if p.level and p.zone != "": if not Game.s.town.has("been"): Game.s.town.been = {}
	if p.level: Game.s.town.been[p.zone] = 1
	for k: String in busy.keys():
		if busy[k] <= 0: continue
		busy[k] -= d; if busy[k] > 0: continue
		match k:
			"vow": p.model.set_flash(Color(0, 0, 0, 0)); if has("martyr"): p.hp = minf(p.hp + blows * 12, p.max_hp)
			"wound": stored = 0; p.model.set_flash(Color(0, 0, 0, 0))
			"borrow": _faceoff()
			"forgive": for f: NPC in L.foes(8.0): f.susp = 0; f.set_mind("routine")
			"look":
				if has("testimony"): for f: Variant in gaze: if is_instance_valid(f) and not f.dead: f.posture_hit(200, false)
				gaze = []
	if on("wind"): p.hp = minf(p.hp + 6 * d, p.max_hp)
	if marked != null and (not is_instance_valid(marked) or marked.dead): _unmark()
	if on("look"):
		var z := -p.cam.global_basis.z; for f: Variant in gaze:
			if not is_instance_valid(f) or f.dead: continue
			if rad_to_deg(z.angle_to((f as NPC).chest() - p.cam.global_position)) < 38 and p.clear_to(f.chest()): if f.state != "held": f.set_state("held"); f.model.stop()
			if f.state == "held": f.held_t = f.st + (.15 if rad_to_deg(z.angle_to((f as NPC).chest() - p.cam.global_position)) < 38 and p.clear_to(f.chest()) else -.01)
	if on("freq"): for q: Array in p.level.sets: for f: NPC in L.foes(27.0): if (q[0] as Vector3).distance_to(f.global_position) < 3.5: f.posture_hit(26 * d, false)
	for f: NPC in L.foes(8.0): if f.get_meta("up", 0.0) > 0: f.set_meta("up", f.get_meta("up") - d); if f.get_meta("up") <= 0: f.velocity.y = -9; f.receive({dmg = 12.0, post = 60.0, from = p, kind = "law"})
	for w: Variant in wires.duplicate():
		if not is_instance_valid(w): wires.erase(w); continue
		for f: NPC in p.get_tree().get_nodes_in_group("foe"):
			if f.dead or f.kind == "alma" or f.global_position.distance_to(w.global_position) > .75: continue
			f.held_t = 5.0; f.set_state("held"); f.model.stop(); f.susp = minf(f.susp, .6); Sfx.play("held", f.chest()); Fx.ring(L.world(), f.global_position, "#d8c078", 1.4); Game.tell("Something is in the wire"); wires.erase(w); w.queue_free(); if has("bloodhound"): L._c_sleep()
			break
	if spot.has("n") and is_instance_valid(spot.n):
		var was: float = spot.t; spot.t -= d; if int(was * 1.4) != int(spot.t * 1.4): Game.make_noise(spot.n.global_position, 20, "coin", p); Sfx.play("pins", spot.n.global_position, -12, 1.8)
		if has("ringmaster") and not spot.hit: for f: NPC in L.foes(40.0): if f.kind != "alma" and f.global_position.distance_to(spot.n.global_position) < 1.4: spot.hit = true; f.held_t = 5.0; f.set_state("held"); f.model.stop(); break
		if spot.t <= 0: spot.n.queue_free(); spot = {}
	for f: NPC in p.get_tree().get_nodes_in_group("foe"): f.slow = 1.0
	if room.has("n") and is_instance_valid(room.n):
		room.t -= d; for f: NPC in L.foes(30.0): if f.global_position.distance_to(room.n.global_position) < room.r and f.kind != "alma":
			f.slow = .3; var k := f.get_instance_id(); room.who[k] = float(room.who.get(k, 0.0)) + d; if has("sleepwalker") and room.who[k] > 3.0: room.who[k] = -99.0; f.held_t = 7.0; f.set_state("held"); f.model.play("down"); f.susp = 0; f.mind = "routine"
		if room.t <= 0: room.n.queue_free(); room = {}
	for q: Dictionary in pals:
		q.t -= d; if not is_instance_valid(q.f) or q.f.dead or q.t <= 0: Fx.burst(L.world(), q.n.global_position + Vector3.UP, "#302040", 14); q.n.queue_free(); q.t = 0; continue
		var v: Vector3 = q.f.global_position - q.n.global_position; if v.length() > .7: q.n.global_position += v.normalized() * d * 6.5; q.n.rotation.y = atan2(-v.x, -v.z); q.n.speed = 5.0; continue
		q.n.speed = 0; if q.hold == 0: q.f.held_t = 5.0; q.f.set_state("held"); q.f.model.stop(); q.t = 5.0
		q.hold += d; if fmod(q.hold, 1.0) < d: q.f.hp = maxf(q.f.hp - 4.0, 1.0); if has("symbiote"): p.hp = minf(p.hp + 4, p.max_hp)
	pals = pals.filter(func(q: Dictionary) -> bool: return q.t > 0)
	if bell.has("n") and is_instance_valid(bell.n):
		bell.t -= d; bell.ring -= d; if bell.ring <= 0: bell.ring = 1.33; Sfx.play("phone_ring", bell.at, 4); Game.make_noise(bell.at, 20, "coin", p); Fx.ring(L.world(), bell.at, "#80c8d8", 1.2)
		if bell.t <= 0: bell.n.queue_free(); bell = {}
	if p.state == "limp" and has("porcelain") and first: var f := _near_foe(1.8); if f: first = false; f.posture_hit(200, false); Sfx.play("shell", p.chest())
