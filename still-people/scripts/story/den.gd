class_name Den
extends Node
## Places that are yours. Somewhere to sleep, change, keep things, and put a chair exactly where you want it and find it there tomorrow.
const D := {
	court = {n = "Number three, Sycamore Court", flag = "den_court", zone = "k_c3", bed = "k_c3_bed", robe = "k_c3_sink", book = "k_c3_sit", say = "Two rooms and a door that locks from both sides."},
	tree = {n = "The treehouse", flag = "den_tree", zone = "t_house", bed = "tree", robe = "tree", book = "tree", say = "You have to be small or sorry.", add = true},
	attic = {n = "The Harkers' attic", flag = "den_attic", zone = "h_attic", bed = "h_attic", robe = "h_attic", book = "h_attic", say = "Somebody else's boxes, and none of them are labelled.", add = true},
	cellar = {n = "The Ellery picture house", flag = "den_cellar", zone = "e_und", bed = "e_und", robe = "e_screen", book = "e_und", say = "Eight seats, one screen. It shows you asleep.", add = true}}
const DECOR := {rocker = {n = "Rocking chair", m = "rocker"}, mannequin = {n = "Dressmaker's dummy", m = "mannequin", use = "outfit"}, grand_clock = {n = "Long-case clock", m = "grand_clock"}, tv_set = {n = "Television", m = "tv_set", use = "tv"}, trunk = {n = "Trunk", m = "trunk", use = "chest"}, plant = {n = "Plant", m = "plant"}, mirror_tall = {n = "Tall mirror", m = "mirror_tall", use = "robe"}, toy_shelf = {n = "Shelf of toys", m = "toy_shelf"}, hook = {n = "Mask stand", m = "stool", use = "mask"}, table_lamp = {n = "Lamp", m = "table_lamp"}, armchair = {n = "Armchair", m = "armchair", use = "rest"}, radio = {n = "Radio", m = "radio", use = "radio"}, jack = {n = "Jack-o'-lantern", m = "jack"}, crate = {n = "Crate", m = "crate"}, easel = {n = "Easel", m = "easel"}}
var town: Town; var made: Array = []; var ghost: Dyn; var g_id := ""; var g_yaw := 0.0; var g_den := ""; var g_ok := false
func st() -> Story: return town.st
func h(id: String) -> Dictionary: # one den's saved state
	if not Game.s.home.has(id): Game.s.home[id] = {items = [], chest = {}}
	return Game.s.home[id]
func own() -> Dictionary:
	if not Game.s.town.has("decor"): Game.s.town.decor = {armchair = 1, table_lamp = 1, crate = 2, radio = 1, hook = 1, trunk = 1}
	return Game.s.town.decor
func gain(k: String) -> void: own()[k] = int(own().get(k, 0)) + 1; Game.tell(DECOR[k].n + ", for the house")
func here() -> String:
	for id: String in D: if Game.flag(D[id].flag) and town.p.zone.begins_with(D[id].zone): return id
	return ""
func setup() -> void:
	for n: Node in made: if is_instance_valid(n): n.queue_free()
	made = []; for id: String in D: if Game.flag(D[id].flag): _den(id)
func _spot(q: Dictionary, k: String, off: Vector3) -> Vector3:
	var a: Vector3 = town.level.mark(q[k]); return a + (off if q.get("add", false) else Vector3.ZERO)
func _den(id: String) -> void:
	var q: Dictionary = D[id]; var S := st(); made.append(S.add(_spot(q, "robe", Vector3(1.1, 0, -.9)), "Work on what you carry", func() -> void: S.ui.bench(), "crate", {s = .7})); made.append(S.add(_spot(q, "bed", Vector3(.9, 0, .5)), "Sleep", func() -> void: sleep_menu(id), "trunk" if q.get("add", false) else "", {s = .9})); made.append(S.add(_spot(q, "robe", Vector3(-.9, 0, .6)), "Change your look", func() -> void: S.ui.creator())); made.append(S.add(_spot(q, "book", Vector3(-.2, .0, -.8)) + Vector3.UP * (.0 if q.get("add", false) else .0), "The house book", func() -> void: S.ui.den_page(id), "crate" if q.get("add", false) else "", {s = .6}))
	for i in (h(id).items as Array).size(): _item(id, h(id).items[i])
func _item(id: String, q: Dictionary) -> void:
	var L := town.level; var n := StaticBody3D.new(); n.collision_layer = 1; n.collision_mask = 0; var c: Dictionary = DECOR[q.k]; var m := Dyn.new(c.m); m.zone = D[id].zone; n.add_child(m); var bb := m.mesh.get_aabb(); var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = bb.size.max(Vector3.ONE * .1); cs.shape = b; cs.position = bb.get_center(); n.add_child(cs); L.add_child(n); n.position = Vector3(q.p[0], q.p[1], q.p[2]); n.rotation.y = q.p[3]; made.append(n)
	var lab := func() -> String: return "Take back the %s" % (c.n as String).to_lower() if town.st.ui.where == "" and Input.is_action_pressed("walk") else {outfit = "Dress it as you are", mask = "Leave your mask on it", tv = "Watch for a minute", radio = "Listen", chest = "Open the trunk", robe = "Change your look", rest = "Sit for an hour"}.get(c.get("use", ""), "%s. (Hold %s to pick it up)" % [c.n, Cfg.label("walk")])
	var u := st().add(n.position + Vector3.UP * .1, lab, func() -> void: _use(id, q, c), "", {r = 1.3}); made.append(u)
	if q.has("look"):
		if c.use == "outfit":
			var x := CharacterModel.new(); n.add_child(x); var r: Dictionary = (q.look as Dictionary).duplicate(true); r.slots.erase("hair"); r.skin = "#b8a898"; x.set_recipe(r); x.zone = D[id].zone; m.visible = false; x.step_rate = 1; x.set_process(false); x.light(1)
		elif c.use == "mask":
			var x := CharacterModel.new(); n.add_child(x); x.set_recipe(Recipe.just_mask(q.look)); x.zone = D[id].zone; x.position.y = -.95; x.set_process(false); x.light(1); m.visible = true
func _use(id: String, q: Dictionary, c: Dictionary) -> void:
	if Input.is_action_pressed("walk"): h(id).items.erase(q); own()[q.k] = int(own().get(q.k, 0)) + 1; Sfx.play("cloth"); setup(); return
	match c.get("use", ""):
		"outfit": q.look = Game.s.recipe.duplicate(true); Sfx.play("cloth"); setup()
		"mask":
			if Recipe.has_mask(Game.s.recipe): q.look = Game.s.recipe.duplicate(true); Sfx.play("cloth"); setup()
			else: Game.tell("You aren't wearing one")
		"tv": town.tv()
		"radio": town.radio()
		"chest": st().ui.chest_page(id)
		"robe": st().ui.creator()
		"rest": await st().ui.fade_to(1, .4); town.pass_time(1.0); town.p.hp = minf(town.p.hp + 30, town.p.max_hp); await st().ui.fade_to(0, .6); Game.tell("It is %s" % Town.clock(town.hour()))
func sleep_menu(id: String) -> void:
	if not town.roam(): await st().words([["", "Not with that ringing in your ears. Not tonight."]]); return
	var S := st(); S.talking = true; S.p.control = false; var o := [["Until morning", 7.0], ["Until noon", 12.0], ["Until evening", 17.5], ["Until late", 23.4], ["Until three", 26.9]]; var c = await S.ui.choose("", "It is %s. When should you wake?" % Town.clock(town.hour()), o.map(func(q: Array) -> String: return "%s (%s)" % [q[0], Town.clock(q[1])]) + ["Stay up"]); S.ui.end_talk()
	if c < o.size():
		await S.ui.fade_to(1, .9); var dh := fposmod(o[c][1] - town.hour(), 24.0); if dh < .2: dh += 24
		town.pass_time(dh); S.p.hp = S.p.max_hp; S.p.charges = 3; Game.s.town.woke = id; S.talking = false; S.p.control = true; S.setup(); S.p.place(town.level.mark(D[id].bed), 0); if Game.s.day > 1 and randi() % 3 == 0: await S.words([["", ["You dream of a street with one house on it. All the lights are on. You are in every window, doing different things.", "You dream you are being introduced. The name is set as large as the screen allows.", "You dream of a bus. It stops."][randi() % 3]]])
		S.ui.saved(Game.save()); await S.ui.fade_to(0, .8)
	S.talking = false; S.p.control = true
# ---- furniture, by hand
func begin(id: String, k: String) -> void:
	g_id = k; g_den = id; ghost = Dyn.new(DECOR[k].m); ghost.zone = D[id].zone; town.level.add_child(ghost); g_yaw = town.p.facing + PI; town.p.control = true; st().ui.hint("Walk to where the %s goes. %s sets it down, %s and %s turn it, %s puts it back." % [(DECOR[k].n as String).to_lower(), Cfg.label("interact"), Cfg.label("peek"), Cfg.label("shoulder"), Cfg.label("crouch")])
func _physics_process(d: float) -> void:
	if ghost == null or not is_instance_valid(ghost): return
	var p = town.p; var at = p.global_position + Vector3(-sin(p.yaw), 0, -cos(p.yaw)) * 1.5; if Input.is_action_pressed("peek"): g_yaw += d * 2
	if Input.is_action_pressed("shoulder"): g_yaw -= d * 2
	var y = p._down(at, p.global_position.y); if not is_nan(y): at.y = y
	ghost.global_position = at; ghost.rotation.y = g_yaw; var bb := ghost.mesh.get_aabb(); var b := BoxShape3D.new(); b.size = (bb.size * .9).max(Vector3.ONE * .05); var q := PhysicsShapeQueryParameters3D.new(); q.shape = b; q.transform = Transform3D(Basis(Vector3.UP, g_yaw), at + Vector3.UP * .06 + bb.get_center().rotated(Vector3.UP, g_yaw)); q.collision_mask = 1
	g_ok = not is_nan(y) and absf(y - p.global_position.y) < .5 and town.level.zone_at(at) == D[g_den].zone and p.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty(); ghost.glow(1.0 if g_ok else 0.0); ghost.visible = g_ok or Engine.get_physics_frames() % 20 < 12
	if Input.is_action_just_pressed("crouch"): cancel()
	elif Input.is_action_just_pressed("interact"):
		if g_ok: put()
		else: Sfx.play("empty")
func put() -> void: h(g_den).items.append({k = g_id, p = [ghost.global_position.x, ghost.global_position.y, ghost.global_position.z, g_yaw]}); own()[g_id] = int(own()[g_id]) - 1; Sfx.play("place"); cancel(); setup(); Game.save()
func cancel() -> void:
	if ghost: ghost.queue_free()
	ghost = null
