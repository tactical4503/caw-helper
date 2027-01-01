class_name Quiet
extends Node
## The things that are only slightly wrong. After dark, once a day each, never two together, and nothing jumps out.
##   the television is showing the room you are in   ·   a door that was not there, until you look away
##   a figure in Studio B, dressed as you   ·   somebody remembers a conversation they were not at
const GAP := 75.0
var town: Town; var t := 0.0; var gap := 12.0; var near := 0.0; var vp: SubViewport; var cam: Camera3D; var scr: MeshInstance3D; var left := 0.0; var tick := 0.0; var room: Array = []
var door: Node3D; var seen := false; var still := 0.0; var where := ""; var copies: Array = []; var away := 0.0
func setup(tw: Town) -> void:
	town = tw; _off(); _shut(); for x: Variant in copies: if is_instance_valid(x): x.queue_free()
	copies = []; gap = 12.0; near = 0; still = 0
func dark() -> bool: var h := town.hour(); return h > 18.5 or h < 5.0
func due(k: String) -> bool: return int(town.mem().get("q_" + k, -9)) != town.crowd.today()
func mark(k: String) -> void: town.mem()["q_" + k] = town.crowd.today(); gap = GAP
func sees(q: Vector3, wide := 48.0) -> bool: var c := town.p.cam; return rad_to_deg((-c.global_basis.z).angle_to(q - c.global_position)) < wide
func free_() -> bool: return town.roam() and not town.st.talking and town.p.control and not town.supper.on and town.p.zone != "out" and not Game.rehearsal
func _process(d: float) -> void:
	if town == null or town.p == null or not is_instance_valid(town.p) or town.p.cam == null or get_tree().paused: return
	_run(d); gap -= d; t -= d; if t > 0: return
	t = .25; if free_(): _studio(.25)
	if not free_() or not dark() or gap > 0 or left > 0 or door != null: near = 0; still = 0; return
	if due("tv"): _tv(.25)
	if due("door") and left <= 0: _door(.25)
# ---- channel nine, live
func _tv(d: float) -> void:
	for q: Array in town.level.sets:
		if q.size() < 5 or q[1] != town.p.zone or (q[0] as Vector3).distance_to(town.p.global_position) > 4.2 or not sees(q[0]): continue
		near += d; if near >= 2.0: near = 0; show_(q)
		return
	near = 0
func show_(q: Array) -> void:
	room = town.level.room_at(town.p.global_position + Vector3.UP * .3); if room.is_empty(): return
	mark("tv"); left = 14.0; vp = SubViewport.new(); vp.size = Vector2i(112, 84); vp.world_3d = town.p.get_world_3d(); vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.msaa_3d = Viewport.MSAA_DISABLED; add_child(vp); cam = Camera3D.new(); cam.fov = 82; cam.near = .1; cam.far = 30; vp.add_child(cam); cam.current = true
	scr = MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(q[3], q[4]); scr.mesh = m; var s := ShaderMaterial.new(); s.shader = preload("res://shaders/tube.gdshader"); s.set_shader_parameter("tex", vp.get_texture()); scr.material_override = s; scr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; town.level.add_child(scr)
	scr.global_transform = Transform3D(Basis(Vector3.UP, q[2]), q[0] + Vector3(sin(q[2]), 0, cos(q[2])) * .012); Sfx.play("neon_tick", q[0], -10); _corner(); tick = 0
func _corner() -> void: # from up in whichever corner is furthest from you
	var T := (room[8] as Transform3D).affine_inverse(); var best := Vector3.ZERO; var far := -1.0; var top: float = minf(room[6], room[5] + 3.4) - .3
	for x: float in [room[1] + .35, room[2] - .35]: for z: float in [room[3] + .35, room[4] - .35]: var c := T * Vector3(x, 0, z); c.y = top; if c.distance_to(town.p.global_position) > far and (scr == null or c.distance_to(scr.global_position) > 1.6): far = c.distance_to(town.p.global_position); best = c
	cam.global_position = best; cam.look_at(town.p.global_position + Vector3.UP * .9)
func _off() -> void:
	left = 0; if is_instance_valid(vp): vp.queue_free()
	if is_instance_valid(scr): scr.queue_free()
	vp = null; scr = null; cam = null
func _run(d: float) -> void:
	if left > 0:
		var was := left; left -= d; tick -= d
		if left <= 0 or town.p.zone != room[0]: _off(); Sfx.play("neon_tick", town.p.global_position, -16)
		elif tick <= 0: tick = .16; cam.look_at(town.p.global_position + Vector3.UP * .9); vp.render_target_update_mode = SubViewport.UPDATE_ONCE; scr.material_override.set_shader_parameter("t", left)
		if was > 9.0 and left <= 9.0: Game.said.emit("Television", _line(), 5.0)
	if door != null and is_instance_valid(door):
		var s := sees(door.global_position + Vector3.UP); if s: seen = true
		if (seen and not s) or town.p.zone != where or door.global_position.distance_to(town.p.global_position) < .95: _shut()
## said to nobody in particular, and always true
func _line() -> String:
	var A := []; var tr: Array = Recipe.traits(Game.s.recipe); if tr.size(): A.append("This viewer is wearing %s. Good evening." % tr[0])
	if Game.count("coin") > 0: A.append("This viewer has %d coin%s, and has not said so." % [Game.count("coin"), "" if Game.count("coin") == 1 else "s"])
	A.append("This viewer has %s about them. We did not ask." % (Game.ITEMS[Game.s.weapon].n as String).to_lower()); return A[randi() % A.size()]
# ---- one door too many
func _door(d: float) -> void:
	var p := town.p; still = still + d if p.velocity.length() < 2.5 else 0.0; if still < 3.0 or fmod(still, 1.0) > .3: return
	var D: Array = town.level.doors.values().filter(func(x: Door) -> bool: return is_instance_valid(x) and x.vis.mesh != null and x.center().distance_to(p.global_position) < 14.0); if D.is_empty(): return
	var back := p.cam.global_basis.z; var sp := p.get_world_3d().direct_space_state
	for k: float in [0.0, .5, -.5, 1.0, -1.0]:
		var dir := Vector3(back.x, 0, back.z).normalized().rotated(Vector3.UP, k); var side := dir.cross(Vector3.UP); var N := []
		for off: Array in [[0.0, 1.0], [-.62, .3], [.62, .3], [-.62, 1.95], [.62, 1.95]]: # a clear stretch of one flat wall, the size of a door
			var a: Vector3 = p.global_position + Vector3.UP * float(off[1]); var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + dir * 7.0 + side * float(off[0]), 1)); if h.is_empty() or absf(h.normal.y) > .1 or not h.collider is StaticBody3D or h.collider is Door: break
			N.append(h)
		if N.size() < 5 or N.any(func(h: Dictionary) -> bool: return h.normal.dot(N[0].normal) < .99 or absf((h.position - N[0].position).dot(N[0].normal)) > .04): continue
		var at: Vector3 = N[0].position; if at.distance_to(p.global_position) < 2.2 or town.level.zone_at(at + N[0].normal * .3 - Vector3.UP * .5) != p.zone or town.level.zone_at(at - N[0].normal * .6 - Vector3.UP * .5) == "out" or sees(at, 62): continue # never in an outside wall: there are windows in those
		if D.any(func(x: Door) -> bool: return x.center().distance_to(at) < 1.6): continue
		hang(at, N[0].normal, D[0]); return
func hang(at: Vector3, n: Vector3, like: Door) -> void:
	mark("door"); seen = false; where = town.p.zone; door = Node3D.new(); town.level.add_child(door); var bb := like.vis.mesh.get_aabb(); door.global_transform = Transform3D(Basis(Vector3.UP, atan2(n.x, n.z)), Vector3(at.x, town.p.global_position.y, at.z) + n * .035)
	var v := Dyn.new(); v.mesh = like.vis.mesh; v.zone = where; door.add_child(v); if bb.size.z > bb.size.x: v.rotation.y = PI / 2
	var c := v.basis * bb.get_center(); v.position = Vector3(-c.x, -bb.position.y, -c.z)
	var w := maxf(bb.size.x, bb.size.z); var k := Kit.new("tmp"); for q: Array in [[Vector3(-w / 2 - .06, bb.size.y / 2, 0), Vector3(.12, bb.size.y + .1, .1)], [Vector3(w / 2 + .06, bb.size.y / 2, 0), Vector3(.12, bb.size.y + .1, .1)], [Vector3(0, bb.size.y + .07, 0), Vector3(w + .24, .12, .1)]]: k.block(q[0], q[1], "wood_dark", Color.WHITE, 8, false)
	var f := Dyn.new(); f.mesh = Dyn.from_kit(k); k.free(); f.zone = where; door.add_child(f)
func _shut() -> void:
	if is_instance_valid(door): door.queue_free()
	door = null; seen = false
# ---- Studio B likes to be ready for its guests
func _studio(d: float) -> void:
	if town.p.zone != "stu_set" or not dark(): away = 0; return
	copies = copies.filter(func(x: Variant) -> bool: return is_instance_valid(x)); for x: CharacterModel in copies: if not sees(x.global_position + Vector3.UP, 60): var v := town.p.global_position - x.global_position; x.rotation.y = atan2(-v.x, -v.z) # only ever between looks
	if copies.size() >= 3: return
	var free: Array = SPOTS.map(func(q: Vector2) -> Vector3: return stu(q.x, q.y)).filter(func(v: Vector3) -> bool: return not sees(v + Vector3.UP, 62) and v.distance_to(town.p.global_position) > 4.0 and copies.all(func(x: CharacterModel) -> bool: return x.global_position.distance_to(v) > 1.0))
	if free.is_empty(): away = 0; return
	away += d; if away < 7.0: return
	away = 0; copy(free[0])
func stu(u: float, w: float) -> Vector3: # a spot on the studio floor, read off two marks that are already on it
	var L := town.level; return L.mark("stu_seat") + Vector3(u - SEAT.x, 0, -(w - SEAT.y))
const SPOTS := [Vector2(6.0, 12.4), Vector2(16.6, 12.6), Vector2(18.6, 8.6), Vector2(7.4, 2.4), Vector2(17.4, 1.8)]
const SEAT := Vector2(10.8, 7.6)
func copy(at: Vector3) -> void:
	var x := CharacterModel.new(); town.level.add_child(x); var r: Dictionary = Game.s.recipe.duplicate(true); r.slots.erase("hair"); r.skin = "#b8a898"; x.set_recipe(r); x.zone = "stu_set"; x.global_position = at; var v := town.p.global_position - at; x.rotation.y = atan2(-v.x, -v.z); x.step_rate = 1; x.set_process(false); x.light(1); copies.append(x)
# ---- "you said"
func note(who: String, asked: String) -> void: town.mem().asked_of = [who, asked]
func recall(id: String) -> String: # they were not there
	var q: Array = town.mem().get("asked_of", []); if q.is_empty() or q[0] == id or not dark() or not due("said") or not Locals.all().has(q[0]): return ""
	mark("said"); return "%s I wasn't there. I don't know why I know that." % {plans = "You asked %s where they were off to.", tale = "You asked %s if they'd heard anything.", me = "You asked %s what people say about you."}[q[1]] % Locals.all()[q[0]].n
