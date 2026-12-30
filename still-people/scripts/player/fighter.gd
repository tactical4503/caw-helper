class_name Fighter
extends CharacterBody3D
## Shared body for anyone who can hit or be hit. Hits are arc tests at authored times, so what you see is what lands.
signal died(who: Fighter)
signal struck(result: String, h: Dictionary)
var model := CharacterModel.new(); var hp := 100.0; var max_hp := 100.0; var stam := 100.0; var max_stam := 100.0; var posture := 0.0; var max_posture := 60.0; var zone := "out"; var yaw := 0.0; var facing := 0.0
var blocking := false; var guard_time := 0.0; var iframe := 0.0; var state := "move"; var st := 0.0; var dead := false; var guard_hit := 9.0; var parry_win := .17; var guard_cost := 1.0; var team := "foe"; var radius := .3; var tall := 1.75; var atk := {}; var hit_set: Array = []; var shape := CapsuleShape3D.new(); var cs := CollisionShape3D.new(); var stam_wait := 0.0; var post_wait := 0.0
const GRAV := 16.0
func _init() -> void: shape.radius = .27; shape.height = 1.65; cs.shape = shape; cs.position.y = .84; add_child(cs); add_child(model); collision_mask = 1 | 2; floor_snap_length = .35; floor_max_angle = deg_to_rad(50); safe_margin = .02
func eye() -> Vector3: return global_position + Vector3(0, 1.0 if model.crouch > .5 else 1.55, 0)
func chest() -> Vector3: return global_position + Vector3(0, .7 if model.crouch > .5 else 1.15, 0)
func fwd() -> Vector3: return Vector3(-sin(facing), 0, -cos(facing))
func set_state(x: String) -> void: state = x; st = 0.0
func turn_to(a: float, d: float, sp := 12.0) -> void: facing = lerp_angle(facing, a, 1.0 - exp(-sp * d)); model.rotation.y = facing
func look_yaw(p: Vector3) -> float: return atan2(-(p.x - global_position.x), -(p.z - global_position.z))
func clear_to(p: Vector3, from: Variant = null, mask := 3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from if from != null else eye(), p, mask); return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
func tick(d: float) -> void:
	st += d; iframe = maxf(iframe - d, 0); guard_hit += d; guard_time = guard_time + d if blocking else 0.0; stam_wait -= d; post_wait -= d
	if stam_wait <= 0: stam = minf(stam + 24 * d * (Kinds.m("regen") if team == "kit" else 1.0), max_stam)
	if post_wait <= 0: posture = maxf(posture - 14 * d, 0)
func spend(x: float) -> void: stam = maxf(stam - x, 0); stam_wait = .55
func begin_attack(a: Dictionary) -> void: atk = a; hit_set = []; set_state("attack"); model.play(a.clip, a.get("rate", 1.0))
func run_attack() -> void:
	var r: float = atk.get("rate", 1.0); var t := st * r
	if t >= atk.t0 and t <= atk.t1 + .02:
		if not atk.get("swung", false): atk.swung = true; Sfx.play("swing_heavy" if atk.get("heavy", false) else "swing", chest()); on_swing()
		for f: Fighter in targets():
			if f in hit_set or f.dead: continue
			var v := f.global_position - global_position; var dy := absf(v.y); v.y = 0; var q := v.length()
			if q < atk.rng + f.radius and dy < 1.6 and (q < .6 or rad_to_deg(fwd().angle_to(v)) < atk.arc) and clear_to(f.chest(), chest()):
				hit_set.append(f); var res := f.receive({dmg = atk.dmg, post = atk.post, from = self, heavy = atk.get("heavy", false), unblock = atk.get("unblock", false), arm = atk.get("arm", {}), kind = "melee"}); on_land(f, res); if state != "attack": return # parried: the swing is over
func targets() -> Array: return []
func on_swing() -> void: pass
func on_land(_f: Fighter, _r: String) -> void: pass
func receive(h: Dictionary) -> String:
	if dead: return "none"
	if iframe > 0: struck.emit("dodge", h); return "dodge"
	var src: Vector3 = h.from.global_position if h.from else global_position; var ang := rad_to_deg(fwd().angle_to(Vector3(src.x - global_position.x, 0, src.z - global_position.z)))
	if blocking and ang < 80 and not h.get("unblock", false):
		guard_hit = 0.0
		if guard_time < parry_win and h.kind == "melee":
			model.play("parry"); Sfx.play("parry", chest()); set_state("parry"); h.from.posture_hit(38.0, true); struck.emit("parry", h); return "parry"
		spend(minf(h.dmg * .9 * guard_cost, 30.0)); Sfx.play("block", chest())
		if stam <= 0: _stagger(1.0); struck.emit("break", h); return "break"
		model.play("blockhit"); set_state("blockhit"); struck.emit("block", h); return "block"
	hp -= h.dmg; Sfx.play(h.get("sfx", "hit_heavy" if h.get("heavy", false) else "hit"), chest())
	if hp <= 0: hp = 0; dead = true; blocking = false; set_state("dead"); struck.emit("kill", h); on_death(h); died.emit(self); return "kill"
	var broke := posture_hit(h.post, false); struck.emit("hit", h)
	if not broke and can_flinch(h): var side := wrapf(look_yaw(src) - facing, -PI, PI); model.play("hit_f" if absf(side) < .8 else "hit_b" if absf(side) > 2.4 else "hit_l" if side > 0 else "hit_r"); set_state("hit")
	return "hit"
func posture_hit(x: float, _parry: bool) -> bool:
	posture += x; post_wait = 1.2
	if posture >= max_posture: posture = 0; _stagger(1.4); return true
	return false
func _stagger(t: float) -> void: model.play("stagger", 1.4 / t); atk = {}; set_state("stagger"); atk = {dur = t}; Sfx.play("stagger", chest())
func can_flinch(_h: Dictionary) -> bool: return true
func on_death(_h: Dictionary) -> void: model.play("down")
## A kerb, a doorstep, a pavement edge: anything up to shin height is walked over, not walked into.
func step_up(want: Vector3, d: float) -> void:
	want.y = 0; if want.length() < .3 or not is_on_wall() or not is_on_floor(): return
	var up := Vector3.UP * .34; if get_wall_normal().dot(want) > -.1 or test_move(global_transform, up): return
	var T := global_transform.translated(up); for far: float in [maxf(want.length() * d, .06), .16, .26]: # a longer stride when the edge is a corner
		var v := want.normalized() * far; if test_move(T, v): return
		var hit := KinematicCollision3D.new(); if not test_move(T.translated(v), -up, hit) or hit.get_normal().y < .7: continue
		var y: float = .34 + hit.get_travel().y; if y > .015 and y < .32: global_position += v + Vector3.UP * (y + .005); velocity.x = want.x; velocity.z = want.z; return
func gravity(d: float) -> void: velocity.y = -.5 if is_on_floor() and velocity.y <= 0 else velocity.y - GRAV * float(Game.s.mods.get("grav", 1.0)) * d
