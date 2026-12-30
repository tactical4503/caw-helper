class_name Pal
extends Node3D
## Somebody or something that is on your side for a while. One body, and a role that says what it does with its time.
var pw: Powers; var p: Player; var role := ""; var a := {}; var t := 20.0; var i := 0; var model: CharacterModel; var prop: Node3D; var keep := 0.0; var path := PackedVector3Array(); var pi_ := 0; var rep := 0.0; var tick := 0.0; var foe: NPC; var post := Vector3.INF; var hot := [0.0, 1.0]; var hold := 0.0; var done := false; var item: Usable; var zone := "out"; var dead := false; var dir := Vector3.FORWARD; var said := false; var bob := randf() * 6
func begin(w: Powers, args: Dictionary, at: Vector3, n: int, c: Dictionary) -> void:
	pw = w; p = w.p; a = args; role = a.role; i = n; t = float(a.get("t", 15.0)) * (1.5 if Kinds.has("brood") and role in ["swarm", "limb"] else 1.0); keep = float(a.get("keep", 0)); global_position = at; dir = pw._look(); var m: Variant = a.get("mesh", ""); zone = p.level.zone_at(at)
	if m is Dictionary or m == "me" or Recipe.presets().has(m):
		model = CharacterModel.new(); add_child(model); model.can_far = true; model.set_recipe(m if m is Dictionary else (p.model.recipe if str(m) == "me" else Recipe.presets()[m])); model.zone = zone; model.rotation.y = p.facing; model.step_rate = 15
		if a.get("ghost", false): model.mat.set_shader_parameter("ghost", Vector4(.55, .6, .5, 1))
		if role == "fight": model.set_held("w_pin" if n % 2 else "w_bat")
		if role == "body": model.set_base("sit" if false else ""); if a.get("decoy", false): add_to_group("echo")
	else: _thing(str(m))
	match role:
		"head": global_position = at + pw._look() * .5; prop.position.y = .02
		"decoy": post = c.at if c.at.distance_to(p.global_position) > 1.0 else at + pw._look() * float(a.get("ahead", 6.0)); add_to_group("echo")
		"look": post = c.at if (c.ab as Ability).aim == "point" else at
		"toy": add_to_group("echo")
	Fx.burst(get_parent(), global_position + Vector3.UP * .6, Book.cls(Kinds.id()).tint, 12)
func _thing(m: String) -> void:
	if m == "head": # yours, set down
		var h := CharacterModel.new(); add_child(h); h.set_recipe(p.model.recipe); h.only_head(); h.position.y = -h.joints[4].y + .02; h.rotation.y = p.facing; h.zone = zone; prop = Node3D.new(); add_child(prop); model = null; return
	if m == "limb": prop = Node3D.new(); add_child(prop); return
	if Lib.has_mesh("props/" + m): var d := Dyn.new(m); d.zone = zone; prop = d
	else: var d := MeshInstance3D.new(); d.mesh = CharacterModel.gear_mesh(m); d.material_override = pw._solid("#d8b090"); prop = d
	prop.scale = Vector3.ONE * float(a.get("s", 1.0)); add_child(prop)
func staff() -> bool: return role in ["fight", "look", "decoy"] and not a.get("ghost", false)
func chest() -> Vector3: return global_position + Vector3.UP * (1.1 if model else .25)
func told(f: NPC, at: Vector3) -> void:
	foe = f; post = Vector3.INF if f and role == "fight" else at; rep = 0; if model: model.play("wave")
func leave() -> void:
	if done: return
	done = true; if a.has("pop"): Fx.ring(get_parent(), global_position, "#e0a040", a.pop.r); Sfx.play("shell", global_position); pw.many(a.pop.fx, {foes = pw.near(global_position, a.pop.r), at = global_position, one = null, k = 1.0, sum = 0, blast = true})
	if role in ["grab", "head"]: pw.gain(1)
	Fx.burst(get_parent(), global_position + Vector3.UP * .6, Book.cls(Kinds.id()).tint, 14); pw.pals.erase(self); queue_free()
## walk there, round corners
func walk(to: Vector3, sp: float, d: float) -> bool:
	if Vector2(to.x - global_position.x, to.z - global_position.z).length() < .35: _still(); return true
	rep -= d; if rep <= 0 or path.is_empty(): rep = .5; path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, to, true); pi_ = 0
	while pi_ < path.size() and Vector2(path[pi_].x - global_position.x, path[pi_].z - global_position.z).length() < .22: pi_ += 1
	if pi_ >= path.size(): _still(); return true
	var v := path[pi_] - global_position; global_position.y = move_toward(global_position.y, path[pi_].y, 6 * d + absf(v.y) * d * 4); v.y = 0; global_position += v.normalized() * minf(sp * d, v.length()); _face(v, d); if model: model.speed = sp; model.move = Vector2(0, 1)
	elif prop: prop.position.y = absf(sin(bob * 3)) * .07
	for q: Door in p.level.doors.values(): if q.center().distance_to(global_position + Vector3.UP) < 1.1 and not q.is_open() and not q.locked: q.push(global_position)
	return false
func _still() -> void: if model: model.speed = 0
func _face(v: Vector3, d: float) -> void:
	if v.length() < .01: return
	var y := atan2(-v.x, -v.z); var q: Node3D = model if model else prop; q.rotation.y = lerp_angle(q.rotation.y, y, minf(1, d * 10))
func nearest(r: float, from := Vector3.INF) -> NPC:
	var b: NPC = null; var bd := r; var o := global_position if from == Vector3.INF else from
	for f: NPC in get_tree().get_nodes_in_group("foe"): if not f.dead and f.hostile and not f.frozen and f.global_position.distance_to(o) < bd and absf(f.global_position.y - o.y) < 2.5: bd = f.global_position.distance_to(o); b = f
	return b
func strike(f: NPC) -> void:
	var x = float(a.get("dmg", 6.0)) * (hot[1] if hot[0] > 0 else 1.0); var was := f.hp; f.receive({dmg = x, post = a.get("post", 10.0), from = p, kind = "power", pal = true}); Fx.burst(get_parent(), f.chest(), "#e8c890", 6); if a.has("push"): pw.afflict(f, "shove", .25, {v = (f.global_position - global_position).normalized() * float(a.push)})
	if a.has("fx"): pw.on_them(a.fx, [f])
	if a.has("drink"): var got := (was - f.hp) * float(a.drink); p.hp = minf(p.hp + got, p.max_hp)
	pw.landed(f, x)
func _physics_process(d: float) -> void:
	if done or not is_instance_valid(p): return
	t -= d; bob += d; tick -= d; hot[0] -= d; if t <= 0: leave(); return
	if foe and (not is_instance_valid(foe) or foe.dead): foe = null
	if model and Engine.get_physics_frames() % 20 == 0: zone = p.level.zone_at(global_position); model.zone = zone
	call("_" + role, d)
func _fight(d: float) -> void:
	if foe == null: foe = nearest(13.0) if post == Vector3.INF else nearest(6.0, post)
	if foe == null: walk(post if post != Vector3.INF else p.global_position - pw._look() * (1.6 + .5 * i) + pw._look().cross(Vector3.UP) * (1.1 if i % 2 else -1.1), a.speed if p.global_position.distance_to(global_position) > 3 else 2.2, d); return
	var v := foe.global_position - global_position; v.y = 0; if v.length() > 1.45: walk(foe.global_position, a.speed, d); return
	_still(); _face(v, d); if tick <= 0: tick = a.every; model.play(["light1", "light2", "heavy"][randi() % 3]); Sfx.play("swing", chest()); var f := foe; get_tree().create_timer(.2, false).timeout.connect(func() -> void: if is_instance_valid(f) and not f.dead and is_inside_tree(): strike(f))
func _look(d: float) -> void:
	if not walk(post, 4.4, d): return
	model.set_base("peer"); if tick > 0: return
	tick = .5; for f: NPC in pw.near(global_position, a.r): pw._eye(f, 1.2); if a.get("shoo", false) and not said and f.mind != "chase": Sfx.play("vox_reed_1", chest(), 4); pw.on_them([{op = "fear", t = 4.0}], pw.near(global_position, 9.0)); said = true
func _decoy(d: float) -> void:
	if not walk(post, a.speed, d): return
	model.set_base("talk"); if tick <= 0: tick = 1.6; Game.make_noise(global_position, a.noise, "coin", p); if not said: said = true; Sfx.play("stagger", global_position); Game.said.emit("Stagehand", "It was like that when I got here.", 2.5)
	for o: NPC in pw.near(global_position, a.noise): if o.mind == "search": o.susp = minf(o.susp, .6) # it was only somebody dropping something
	var f := nearest(1.7); if f and a.has("trap") and not a.get("sprung", false): a = a.duplicate(); a.sprung = true; pw.run("vanish", {t = a.trap, dmg = 6.0}, {foes = [f], one = f, k = 1.0})
	elif f and f.state == "move" and f.mind != "chase": pw._stand(f, .5, ""); f.turn_to(f.look_yaw(global_position), d, 6)
func _grab(d: float) -> void:
	if hold > 0:
		hold -= d; if not is_instance_valid(foe) or foe == null or foe.dead: hold = 0; return
		global_position = foe.global_position + Vector3.UP * .1; if foe.state != "held": pw._stand(foe, hold, "")
		if a.has("dmg") and tick <= 0: tick = .5; pw.on_them([{op = "hurt", dmg = float(a.dmg) * .5, post = 4, quiet = true}], [foe])
		if hold <= 0: said = true
		return
	if said or (item == null and foe == null and not _seek()):
		if walk(p.global_position, a.speed, d) or global_position.distance_to(p.global_position) < .8: leave()
	elif item:
		if not is_instance_valid(item) or not item.on: said = true
		elif walk(item.global_position, a.speed, d) or global_position.distance_to(item.global_position) < .8: item.use(); said = true
	elif foe:
		if walk(foe.global_position, a.speed, d) or global_position.distance_to(foe.global_position) < .7: hold = a.hold; pw._stand(foe, a.hold, ""); Sfx.play("held", foe.chest())
func _seek() -> bool:
	for f: NPC in pw.near(global_position, 14.0): if not pw.stiff(f) and f.state != "held" and not pw.pals.any(func(q: Pal) -> bool: return q != self and q.foe == f): foe = f; return true
	var bd := 11.0; for u: Usable in get_tree().get_nodes_in_group("usable"): if u.once and u.on and u.vis and u.ok() and not u.major and u.global_position.distance_to(global_position) < bd and absf(u.global_position.y - global_position.y) < 1.6: bd = u.global_position.distance_to(global_position); item = u
	return item != null
func _head(_d: float) -> void:
	if tick <= 0: tick = .5; for f: NPC in pw.near(global_position, a.r): pw._eye(f, 1.1)
	if a.has("bite") and not said: var f := nearest(1.3); if f: said = true; pw._stand(f, a.bite, "hushed"); Sfx.play("shell", global_position)
func _body(d: float) -> void:
	if a.get("decoy", false):
		if tick <= 0: tick = 1.4; Game.make_noise(global_position, 6, "echo", self)
		if nearest(1.1): hold += d; if a.has("pop") or hold > 2.6: leave() # it takes them a while to notice
## they only move when nobody is looking
func _sister(d: float) -> void:
	var cam := p.cam; var v := global_position + Vector3.UP - cam.global_position; var seen := rad_to_deg((-cam.global_basis.z).angle_to(v)) < 40.0 and v.length() < 30 and p.clear_to(chest(), cam.global_position)
	if foe == null: foe = nearest(18.0)
	if seen: model.speed = 0; model.set_process(false); return
	model.set_process(true); if foe == null: return
	if foe.global_position.distance_to(global_position) > 1.2: walk(foe.global_position, a.speed, d); return
	_still(); if tick <= 0: tick = 1.3; model.play("light1"); Sfx.play("shell", chest()); strike(foe)
func _orbit(d: float) -> void:
	var w := bob * 2.2 + TAU * i / maxi(1, int(a.get("n", 1))); global_position = p.global_position + Vector3(cos(w) * 1.1, 1.5 + .12 * sin(bob * 3), sin(w) * 1.1); prop.rotation.y += d * 5
	if tick <= 0: tick = a.every; var f := nearest(a.r); if f and f.clear_to(global_position): Fx.bolt(get_parent(), global_position, f.chest(), "#60c8c0"); Sfx.play("fork_tap", global_position); strike(f)
func _turret(d: float) -> void:
	var f := nearest(a.r); if f == null: prop.rotation.y += sin(bob) * d; return
	_face(f.global_position - global_position, d); if tick <= 0: tick = a.every; if f.clear_to(global_position + Vector3.UP * .9): Fx.bolt(get_parent(), global_position + Vector3.UP * .85, f.chest(), "#d8d0c0"); Sfx.play("hit_1", global_position, 0, 1.7); Game.make_noise(global_position, 10, "fork", p); strike(f)
func _toy(_d: float) -> void:
	prop.rotation.y = sin(bob * 5) * .5; prop.position.y = absf(sin(bob * 6)) * .04; if tick <= 0: tick = 1.5; Game.make_noise(global_position, a.noise, "coin", p); Sfx.play("tune_brass", global_position, -6, 1.5)
	if t > .4 and nearest(1.1): t = .35
func _run(d: float) -> void:
	var q := global_position + dir * float(a.speed) * d; var y := p._down(q, global_position.y); if is_nan(y) or absf(y - global_position.y) > .9: leave(); return
	if not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * .5, q + Vector3.UP * .5 + dir * .3, 1)).is_empty(): leave(); return
	global_position = Vector3(q.x, y, q.z); prop.rotation.y = atan2(-dir.x, -dir.z); prop.position.y = absf(sin(bob * 11 + i)) * .16
	for f: NPC in pw.near(global_position, .95): if f.get_meta("flock", 0) != int(p.get_instance_id() + int(Time.get_ticks_msec() / 2600)): f.set_meta("flock", int(p.get_instance_id() + int(Time.get_ticks_msec() / 2600))); strike(f)
func _swarm(d: float) -> void:
	if foe == null: foe = nearest(16.0)
	if foe == null: walk(p.global_position + Vector3(cos(i * 1.0 + bob * .4), 0, sin(i * 1.0 + bob * .4)) * 1.3, 3.0, d); return
	if foe.global_position.distance_to(global_position) > .85: walk(foe.global_position, float(a.speed) * (1 + .08 * (i % 3)), d); return
	if tick <= 0: tick = a.every; strike(foe)
## extra arms: they stay on your back and see to whoever is nearest
func _limb(_d: float) -> void:
	global_position = p.global_position; if tick <= 0 and bob > i * .4:
		tick = a.every; var f := nearest(a.r); if f: pw._op_limb({col = "#a05060"}, {one = f}); Sfx.play("swing", p.chest()); strike(f)
