class_name Climb
extends Node
## Walking on what is not the floor. The body lines up with whatever it is standing on; the camera stays the right way up.
## up -> stick to the surface along `n`. Wall to ceiling, ceiling to wall, over the top and down to the floor are all the same step: feel ahead, turn, go on.
const GAP := .3
var p: Player; var up := false; var n := Vector3.BACK; var drain := 3.0; var drop := {}; var t := 0.0; var B := Basis.IDENTITY; var turn := 1.0
func _init(pl: Player) -> void: p = pl; name = "Climb"
## ceilings are drawn but not solid, so they are looked up
func _cast(a: Vector3, b: Vector3) -> Dictionary:
	var r := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1 | Kit.ROOF)); if b.y <= a.y: return r
	var y := p.level.ceiling(Vector3(a.x, a.y - .5, a.z)); if y == INF or a.y > y or b.y < y: return r
	var q := a.lerp(b, (y - a.y) / (b.y - a.y)); return r if r.size() and r.position.distance_to(a) < q.distance_to(a) else {position = q, normal = Vector3.DOWN}
func can() -> bool: return up or not _wall().is_empty()
func _wall() -> Dictionary:
	for y: float in [1.0, .6, 1.5]:
		var r := _cast(p.global_position + Vector3.UP * y, p.global_position + Vector3.UP * y + pl_fwd() * 1.15); if r.size() and absf(r.normal.y) < .35: return r
	return {}
func pl_fwd() -> Vector3: return Vector3(-sin(p.yaw), 0, -cos(p.yaw))
func start(x: float, dr := {}) -> void:
	var r := _wall(); if r.is_empty(): return
	drain = x; drop = dr; t = 0; up = true; n = r.normal; p.velocity = Vector3.ZERO; p._crouch(false); p.set_state("climb"); p.model.stop(); p.model.set_base(""); p.blocking = false; p.cs.disabled = true; var f: Vector3 = r.position + n * GAP; p.global_position = Vector3(f.x, maxf(p.global_position.y + .35, f.y - .4), f.z); B = _basis(Vector3.UP); Sfx.play("cloth", p.chest())
## where the body points: up is away from the surface, forward is the way it is going
func _basis(ahead: Vector3) -> Basis:
	var z := -(ahead - n * ahead.dot(n)); if z.length() < .05: z = Vector3.UP if absf(n.y) < .9 else pl_fwd()
	z = z.normalized(); return Basis(n.cross(z).normalized(), n, z)
func let_go(push := false) -> void:
	if not up: return
	var high := p.global_position.y - _floor(); up = false; p.cs.disabled = false; p.model.transform.basis = Basis.IDENTITY.scaled(Vector3.ONE * p.big); p.model.position = Vector3.ZERO; if push: p.velocity = (n * 3.6 + Vector3.UP * (3.4 if n.y > -.5 else 0.0)); p.mant = {v = n * Vector3(1, 0, 1) * 3.6}
	else: p.mant = {v = Vector3.ZERO}; p.velocity = Vector3.ZERO
	_clear(); p.set_state("leap"); p.model.play("leap"); if drop.size() and high > 1.5: p.mant.land = drop
	p.facing = p.yaw; p.model.rotation.y = p.facing
func _floor() -> float: var r := _cast(p.global_position, p.global_position + Vector3.DOWN * 30); return r.position.y if r.size() else p.global_position.y
## never leave the body half in a wall
func _clear() -> void:
	var o := p.global_position + n * .12; if n.y < -.5: var r := _cast(p.global_position, p.global_position + Vector3.DOWN * 1.9); o = p.global_position + Vector3.DOWN * (1.75 if r.is_empty() else maxf((p.global_position - r.position).y - .05, 0))
	for k: Vector3 in [Vector3.ZERO, n * .2, n * .4, Vector3.DOWN * .4, n * .3 + Vector3.DOWN * .8, Vector3.DOWN * 1.2]: if p._fits(o + k, 1.6): p.global_position = o + k; return
	if p.safe_at != Vector3.INF: p.place(p.safe_at + Vector3.UP * .1, p.yaw)
func tick(d: float) -> void:
	t += d; turn = minf(turn + d * 6, 1.0); var pw := p.laws.pw; pw.gauge = maxf(pw.gauge - drain * (.5 if Kinds.has("grip") else 1.0) * d, 0); if pw.gauge <= 0: Game.tell("Out of " + str(pw.G().n).to_lower(), "warn"); let_go(); return
	if p.pressed("jump") and t > .25: let_go(true); return
	if p.pressed("crouch") and t > .25: let_go(); return
	var v := p.stick(); var mag := minf(v.length(), 1.0); var ahead: Vector3; var right := Vector3.RIGHT.rotated(Vector3.UP, p.yaw)
	if absf(n.y) < .7: ahead = Vector3.UP * -v.y + n.cross(Vector3.UP).normalized() * -v.x * (1.0 if n.cross(Vector3.UP).dot(right) < 0 else -1.0) # on a wall, forward is up
	else: ahead = Vector3(v.x, 0, v.y).rotated(Vector3.UP, p.yaw)
	ahead = ahead - n * ahead.dot(n); var o := p.global_position; var moved := false
	if mag > .1 and ahead.length() > .05:
		ahead = ahead.normalized(); var step := ahead * 2.6 * (1.5 if Kinds.has("grip") else 1.0) * mag * d; var hit := _cast(o, o + ahead * (GAP + .12))
		if hit.size(): _onto(hit, ahead)
		else:
			var q := o + step; var under := _cast(q, q - n * (GAP + .45)); if under.size(): p.global_position = under.position + under.normal * GAP; _face(under.normal); moved = true
			else: # the surface has run out: feel back round the edge
				var e := q + ahead * .35 - n * (GAP + .3); var r := _cast(e, e - ahead * .8); if r.size() and r.normal.dot(n) < .7: _over_edge(r, ahead)
		B = B.slerp(_basis(ahead), minf(1, d * 12)).orthonormalized()
	if not up: return
	if absf(n.y) < .7 and v.y > .3 and p.global_position.y - _floor() < .5: _step_down(); return
	if n.y > .7: _step_down(); return
	p.velocity = Vector3.ZERO; p.model.speed = 2.0 * mag if moved else 0.0; p.model.move = Vector2(0, 1); p.model.crouch = .9; p.model.transform.basis = B.scaled(Vector3.ONE * p.big); p.model.position = -n * GAP; p.facing = p.yaw
func _face(m: Vector3) -> void: if m.dot(n) < .98: n = m.normalized()
func _onto(hit: Dictionary, ahead: Vector3) -> void:
	var m: Vector3 = hit.normal; if m.dot(n) > .95: return
	n = m.normalized(); p.global_position = hit.position + n * GAP; turn = 0; Sfx.play("cloth", p.chest(), -8); if n.y > .7: _step_down()
func _over_edge(r: Dictionary, _ahead: Vector3) -> void:
	var m: Vector3 = r.normal; if m.y > .6: # over the top and onto your feet
		var at := Vector3(r.position.x, r.position.y + .04, r.position.z) - n * .35; for k: float in [0.0, .25, -.2]: if p._fits(at - n * k, 1.6): n = Vector3.UP; p.global_position = at - n * 0; _stand(at); return
		return
	n = m.normalized(); p.global_position = r.position + n * GAP; turn = 0
func _step_down() -> void:
	var y := _floor(); for k: Vector3 in [Vector3.ZERO, n * .3, n * .5, -n * .2]: var at := Vector3(p.global_position.x, y + .04, p.global_position.z) + k * Vector3(1, 0, 1); if p._fits(at, 1.6): _stand(at); return
	let_go()
func _stand(at: Vector3) -> void: up = false; p.cs.disabled = false; p.model.transform.basis = Basis.IDENTITY.scaled(Vector3.ONE * p.big); p.model.position = Vector3.ZERO; p.model.crouch = 0; p.global_position = at; p.velocity = Vector3.ZERO; p.facing = p.yaw; p.model.rotation.y = p.yaw; p.set_state("move")
