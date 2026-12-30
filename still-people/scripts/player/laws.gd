class_name Laws
extends Node
## Borrowed laws. The Receiver lends exceptions to how things work; each has a price in breath, a wait, and a rule it will not break.
const LENT := {
	replay = {n = "Replay", icon = "law_replay", cost = 30, cd = 7.0, d = "Your last few seconds walk again without you. People follow the footsteps.", rule = "It can only do what you just did."},
	tilt = {n = "Tilt", icon = "law_tilt", cost = 40, cd = 14.0, d = "For three seconds the floor slopes the way you are looking. Everyone but you slides. Walls hurt.", rule = "Not on stairs, and never upwards."},
	standin = {n = "Stand-in", icon = "law_standin", cost = 25, cd = 12.0, d = "Leave a paper likeness standing where you were. It is convincing until touched.", rule = "It cannot speak for you."},
	swap = {n = "Two Places", icon = "law_swap", cost = 35, cd = 6.0, d = "Be over there instead, up to nine metres, if you could have walked it.", rule = "Only where you can see, and only onto a floor."},
	loose = {n = "Loose Things", icon = "law_loose", cost = 45, cd = 16.0, d = "Three household objects lose patience and go for whoever is nearest to you.", rule = "Indoors they are faster. They are at home."},
	dark = {n = "Brownout", icon = "law_dark", cost = 30, cd = 20.0, d = "The lights in this room, or the nearest few street lamps, go out for ten seconds.", rule = "Not candles. Candles were here first."},
	mirrored = {n = "Returned to Sender", icon = "law_mirrored", cost = 35, cd = 18.0, d = "For six seconds, what is done to you happens to them.", rule = "Only what they mean to do."},
	shadow = {n = "Long Shadow", icon = "law_shadow", cost = 30, cd = 18.0, d = "Become your own shadow for six seconds: nearly unseen, soundless, and unable to hit anything.", rule = "Bright light ends it."},
	sleep = {n = "Sleepwalk", icon = "law_sleep", cost = 20, cd = 15.0, d = "Dream the building. For eight seconds you see where everyone is, through the walls.", rule = "They dream you back: they grow a little uneasy."},
	door = {n = "The Same Door", icon = "law_door", cost = 50, cd = 25.0, d = "Use it beside a door to remember that door. Use it anywhere else to walk out of it.", rule = "It must be a door you have opened."},
	moth = {n = "Newsprint Moth", icon = "law_moth", cost = 25, cd = 14.0, d = "Fold a moth out of today's paper. It rattles around ahead of you and people chase the noise.", rule = "Rain gets it in the end."},
	watchstop = {n = "Twenty to Ten", icon = "law_watchstop", cost = 60, cd = 30.0, d = "It is twenty to ten for everyone else within eight metres, for three seconds.", rule = "The bell at Jubilee keeps its own time."}}
static var D := _all()
static func _all() -> Dictionary:
	var d := LENT.duplicate(true); for k: String in Kinds.LAWS: d[k] = (Kinds.LAWS[k] as Dictionary).duplicate(); d[k].icon = "law_" + k
	return d
var own: Kinds; var p: Player; var cd := {}; var tilt_t := 0.0; var tilt_v := Vector3.ZERO; var mirror_t := 0.0; var shadow_t := 0.0; var dream_t := 0.0; var door_at := {}; var _eyes: Array = []; var _loose: Array = []; var moth: MeshInstance3D; var moth_t := 0.0; var moth_v := Vector3.ZERO; var dark_t := 0.0; var _dark: Array = []; var _dz: Array = []; var stand: Echo
func _init(pl: Player) -> void: p = pl; name = "Laws"; own = Kinds.new(pl, self); add_child(own)
func ready_in(k: String) -> float: return cd.get(k, 0.0)
func cost(k: String) -> float: return D[k].cost * (.67 if Game.kept("watch") else 1.0) * Game.mod("law_cost")
func cast(k: String) -> bool:
	if k == "call" and own.bell.has("n"): return own.answer()
	if k == "" or not Game.s.laws.has(k) or ready_in(k) > 0 or p.stam < cost(k) or shadow_t > 0: return _no()
	if not (own.call("_c_" + k) if Kinds.LAWS.has(k) else call("_c_" + k)): return _no()
	for q: String in [Kinds.id(), Kinds.half()]: if q != "" and Kinds.D[q].law == k: Kinds.kin().used[q] = Kinds.uses(q) + 1; if Kinds.uses(q) == Kinds.USES: Game.tell("Something in you is ready to change", "skill")
	p.spend(cost(k)); cd[k] = float(D[k].cd) * Game.mod("law_wait") if k != "call" else 1.0; Game.s.town["used_" + k] = int(Game.s.town.get("used_" + k, 0)) + 1; Game.changed.emit(); return true
func _no() -> bool: Sfx.play("empty"); return false
func world() -> Node: return p.get_parent()
func foes(r: float) -> Array: return get_tree().get_nodes_in_group("foe").filter(func(f: Fighter) -> bool: return not f.dead and f.global_position.distance_to(p.global_position) < r)
func _c_replay() -> bool: return p.replay()
func _c_tilt() -> bool: tilt_t = 3.0; tilt_v = p.fwd() * 6.0; Sfx.play("hush", p.chest()); p.shake = .8; return true
func _c_standin() -> bool:
	if stand and is_instance_valid(stand): stand.queue_free()
	stand = Echo.new(); stand.setup([], p); stand.still = 9.0; world().add_child(stand); stand.global_position = p.global_position; stand.model.rotation.y = p.facing; stand.zone = p.zone; stand.model.zone = p.zone; stand.model.mat.set_shader_parameter("ghost", Vector4(1, 1, 1, 0)); Sfx.play("paper", p.chest()); return true
func _c_swap() -> bool:
	var r = p.ray(3, 9.0 + (p.chest() - p.cam.global_position).length() * .2); var q: Vector3 = r.position + (r.normal as Vector3) * .45; var y = p._down(q, q.y); if is_nan(y): return false
	q.y = y + .04; if not p._fits(q, 1.6) or q.distance_to(p.global_position) > 10.5: return false
	var path := NavigationServer3D.map_get_path(p.get_world_3d().navigation_map, p.global_position, q, true); if path.size() == 0 or path[-1].distance_to(q) > 1.2: return false
	Fx.burst(world(), p.chest(), "#e8c878", 18); Game.make_noise(p.global_position, 5, "echo", p); var y0 = p.yaw; p.place(q, y0); Fx.burst(world(), p.chest(), "#e8c878", 18); Sfx.play("coin", q); return true
func _c_loose() -> bool:
	var F := foes(11.0); if F.is_empty(): return false
	for i in 3: var m := Dyn.new(["chair", "table_lamp", "box"][i]); m.zone = p.zone; world().add_child(m); m.global_position = p.global_position + Vector3(cos(i * 2.1), .6, sin(i * 2.1)) * 1.1; _loose.append([m, F[i % F.size()], -.35 * i, m.global_position]) # rise, wait, go
	Sfx.play("stagger", p.chest()); return true
func _c_dark() -> bool:
	if dark_t > 0: return false
	var L: Array = LightField.in_zone(p.zone).filter(func(l: LightField.L) -> bool: return l.pos.distance_to(p.global_position) < (12.0 if p.zone == "out" else 30.0)); if L.is_empty(): return false
	_dark = L; _dz = []; for l: LightField.L in L: l.on = false; for z: String in l.zones: if not _dz.has(z): _dz.append(z)
	dark_t = 10.0; Sfx.play("breaker", p.chest()); _relit(); return true
func _relit() -> void:
	LightField._by = {}; var K := []; for n: String in p.level.kits: var k: Kit = p.level.kits[n]; if _dz.has(k.zone) and (k.zone != "out" or _near_kit(k)): K.append(n)
	p.level.rebake(K)
func _near_kit(k: Kit) -> bool: var b := k.mi.get_aabb(); return p.global_position.distance_to(p.global_position.clamp(b.position, b.end)) < 14.0
func _c_mirrored() -> bool: mirror_t = 6.0; p.model.set_flash(Color(.7, .8, 1, .3)); Sfx.play("tune_white", p.chest()); return true
func _c_shadow() -> bool:
	if LightField.exposure(p.global_position + Vector3.UP, p.zone) > .92: Game.tell("Too bright here to be a shadow", "warn"); return false
	shadow_t = 6.0; p.model.mat.set_shader_parameter("ghost", Vector4(.03, .02, .06, 1)); Sfx.play("hush", p.chest()); return true
func _c_sleep() -> bool:
	dream_t = 8.0; for f: Fighter in get_tree().get_nodes_in_group("foe") + get_tree().get_nodes_in_group("res"):
		if f.dead: continue
		var e := Label3D.new(); e.text = "◉"; e.no_depth_test = true; e.fixed_size = true; e.pixel_size = .0016; e.font_size = 34; e.modulate = Color("#ff7050") if f.is_in_group("foe") else Color("#a8e0c8"); e.billboard = BaseMaterial3D.BILLBOARD_ENABLED; f.add_child(e); e.position = Vector3(0, 1.5, 0); _eyes.append(e); if f.is_in_group("foe"): f.susp = minf(f.susp + .08, .3)
	Sfx.play("tune_blue", p.chest()); return true
func _c_door() -> bool:
	for id: String in p.level.doors:
		var d: Door = p.level.doors[id]; if d.center().distance_to(p.global_position + Vector3.UP) < 1.7 and not d.locked: door_at = {p = p.global_position, y = p.yaw, n = d.title}; Game.tell("Remembered: " + str(d.title).to_lower()); Sfx.play("door_ease", p.chest()); return true
	if door_at.is_empty(): return false
	Fx.burst(world(), p.chest(), "#ffc878", 24); p.place(door_at.p, door_at.y); Sfx.play("door_open", p.chest()); Fx.burst(world(), p.chest(), "#ffc878", 24); door_at = {}; return true
func _c_moth() -> bool:
	if moth and is_instance_valid(moth): moth.queue_free()
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); for s in [-1, 1]: for v: Vector3 in [Vector3.ZERO, Vector3(s * .16, .07, -.1), Vector3(s * .13, .05, .1), Vector3(0, 0, .03), Vector3(0, 0, -.06), Vector3(s * .16, .07, -.1)]: im.surface_add_vertex(v)
	im.surface_end(); moth = MeshInstance3D.new(); moth.mesh = im; moth.material_override = Fx._mat("#d8ccae"); world().add_child(moth); moth.global_position = p.chest() + p.fwd() * .5; moth_v = p.fwd() * 4.0; moth_t = 9.0; Sfx.play("paper", p.chest()); return true
func _c_watchstop() -> bool:
	var F := foes(8.0); for f: NPC in F: if f.kind != "alma": f.held_t = 3.0; f.set_state("held"); f.model.stop()
	Fx.ring(world(), p.global_position, "#d8c078", 8.0); Sfx.play("held", p.chest()); return true
## the player asks this before being hurt
func returned(h: Dictionary) -> bool:
	if mirror_t <= 0 or not (h.from is Fighter): return false
	h.from.receive({dmg = h.dmg, post = h.get("post", 10.0) + 15.0, from = p, kind = "mirror"}); Fx.bolt(world(), p.chest(), h.from.chest(), "#c8d8ff"); return true
func _physics_process(d: float) -> void:
	for k: String in cd: cd[k] = maxf(0, cd[k] - d)
	if tilt_t > 0:
		tilt_t -= d; p.shake = maxf(p.shake, .25)
		for f: NPC in foes(10.0):
			if f.kind == "alma": continue
			if f.state != "held": f.held_t = .3; f.set_state("held"); f.model.stop()
			f.held_t = f.st + .25; var was = f.global_position; f.move_and_collide(tilt_v * d); if was.distance_to(f.global_position) < tilt_v.length() * d * .35 and f.get_meta("bump", 0.0) < Time.get_ticks_msec() - 900.0: f.set_meta("bump", Time.get_ticks_msec()); f.receive({dmg = 14.0, post = 22.0, from = p, kind = "law"})
	if mirror_t > 0: mirror_t -= d; if mirror_t <= 0: p.model.set_flash(Color(0, 0, 0, 0))
	if shadow_t > 0:
		shadow_t -= d; if LightField.exposure(p.global_position + Vector3.UP, p.zone) > .97: shadow_t = 0
		if shadow_t <= 0: shadow_t = 0; p.model.mat.set_shader_parameter("ghost", Vector4(1, 1, 1, 0)); Fx.burst(world(), p.chest(), "#302040", 14)
	if dream_t > 0:
		dream_t -= d; if dream_t <= 0: for e: Variant in _eyes: if is_instance_valid(e): e.queue_free()
		if dream_t <= 0: _eyes.clear()
	if dark_t > 0:
		dark_t -= d; if dark_t <= 0: _lights_back()
	for q: Array in _loose:
		if not is_instance_valid(q[0]): continue
		q[2] += d; var m: Dyn = q[0]; if q[2] < .8: m.global_position = (q[3] as Vector3) + Vector3.UP * clampf(q[2], 0, .8) * .9; m.rotation += Vector3(d * 2, d * 3, 0); continue
		if not is_instance_valid(q[1]) or q[1].dead or q[2] > 5: Fx.burst(world(), m.global_position, "#c0a080", 8); m.queue_free(); continue
		var v: Vector3 = q[1].chest() - m.global_position; m.global_position += v.normalized() * d * (11.0 if p.zone != "out" else 8.0); m.rotation += Vector3(d * 9, d * 7, 0); if v.length() < .5: q[1].receive({dmg = 13.0, post = 26.0, from = p, kind = "law"}); Fx.burst(world(), m.global_position, "#c0a080", 14); m.queue_free()
	_loose = _loose.filter(func(q: Array) -> bool: return is_instance_valid(q[0]) and not q[0].is_queued_for_deletion())
	if moth and is_instance_valid(moth):
		moth_t -= d * (1.6 if p.level.time == "night" and p.level.zone_at(moth.global_position) == "out" else 1.0); var n := moth.global_position + moth_v * d; var hit = p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(moth.global_position, n + moth_v.normalized() * .3, 1)); if not hit.is_empty(): moth_v = moth_v.bounce(hit.normal); moth_v.y = clampf(moth_v.y, -.6, .6)
		else: moth.global_position = n
		moth_v = moth_v.rotated(Vector3.UP, sin(moth_t * 5) * d * 2); moth.look_at(moth.global_position + moth_v + Vector3(0, .001, .001)); moth.scale.x = .6 + .5 * absf(sin(moth_t * 24)); if int(moth_t * 2) != int((moth_t + d) * 2): Game.make_noise(moth.global_position, 8, "coin", p)
		if moth_t <= 0: Fx.burst(world(), moth.global_position, "#d8ccae", 10); moth.queue_free()
func _lights_back() -> void:
	dark_t = 0; for l: LightField.L in _dark: l.on = true
	_dark = []; _relit()
func _exit_tree() -> void:
	for l: LightField.L in _dark: l.on = true
	LightField._by = {}
