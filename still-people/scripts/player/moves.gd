class_name Moves
extends Node
## The low, the high and the out of sight: lying flat, hanging off an edge, and getting under or into the furniture.
## Crouch held (or tapped twice) lies you flat. Jump at an edge too high to climb takes hold of it. Beds and wardrobes offer themselves.
var p: Player; var prone := false; var hid := {}; var hang := {}; var _down_t := 0.0; var _tap := 9.0; var nook: Usable; var _look := 0.0; var _own_cam := false
func _init(pl: Player) -> void: p = pl; name = "Moves"
func _ready() -> void: nook = Usable.new().setup(Vector3.ZERO, "", _enter, "out", "", {r = 1.7, minor = true}); nook.on = false; nook.top_level = true; add_child(nook)
## small people and soft people are at home down there
func low() -> float: return {doll = 2.2, plush = 1.9, alien = 1.7, mutant = 1.8, animatronic = .7}.get(Kinds.id(), 1.0)
func reach() -> float: return 2.75 + (p.model.height() / maxf(p.big, .1) - 1.78) * .8 + (.4 if Kinds.has("grip") else 0.0) + (.35 if p.laws.own.on("light") else 0.0)
# ---------------------------------------------------------------- flat on the floor
func tick(d: float) -> void:
	_tap += d; _nooks(d); if p.state != "move" or p.form.has("h"):
		if prone and p.state != "move": stand()
		return
	if p.pressed("crouch"):
		if prone: stand(true); _down_t = -9.0
		elif _tap < .32: lie()
		else: _tap = 0.0; _down_t = 0.0
	elif p.held("crouch") and p.crouching and not prone and not Cfg.v.crouch_hold: _down_t += d; if _down_t > .38: lie()
	if prone and (p.pressed("jump") or p.pressed("light") or p.pressed("heavy") or p.sprinting): p.buf = ""; stand(true)
func lie() -> void:
	if not p.is_on_floor() or p.laws.pw.flag("low"): return
	if not p.crouching: p._crouch(true)
	prone = true; _down_t = -9.0; p.resize(); Sfx.play("cloth", p.chest(), -6)
func stand(crouched := false) -> bool:
	if not prone: return true
	if not p._fits(p.global_position, .9, .24): return false
	prone = false; p.resize(); p.model.rotation.x = 0; p.model.position = Vector3.ZERO; if not crouched: p._crouch(false)
	return true
func pose(d: float) -> void: # lie the standing body down, a bit at a time
	var a: float = -1.42 if prone else 0.0; if absf(p.model.rotation.x - a) < .004 and not prone: return
	p.model.rotation.x = move_toward(p.model.rotation.x, a, d * 5.0); var u: float = p.model.rotation.x / -1.42; p.model.position = Vector3(sin(p.facing), 0, cos(p.facing)) * p.model.height() * .5 * u + Vector3.UP * .15 * u; if u <= 0.0: p.model.rotation.x = 0.0; p.model.position = Vector3.ZERO
# ---------------------------------------------------------------- hanging
func grab() -> bool:
	if p.form.has("h") or p.stam < 8: return false
	var o := p.global_position; var f := p.fwd(); if p.stick().length() > .3: f = Vector3(p.stick().x, 0, p.stick().y).rotated(Vector3.UP, p.yaw).normalized()
	for q: float in [.35, .6, .85, 1.1]:
		var t := _top(o + f * q, o.y); if is_nan(t): continue
		if t - o.y < 1.6: return false
		var g := o + f * (q - .42); g.y = t - 1.86; if not p._fits(g, 1.2): return false
		hang = {top = t, f = f, off = .42}; _hold(g); return true
	return false
func _hold(g: Vector3) -> void:
	p.set_state("hang"); p.velocity = Vector3.ZERO; p.global_position = g; p.facing = atan2(-hang.f.x, -hang.f.z); p.model.rotation.y = p.facing; if p.crouching: p._crouch(false)
	p.model.play("mantle", 0.0); p.model.clip_t = .16; p.blocking = false; Sfx.play("mantle", p.chest(), -4); Game.make_noise(g, 4, "step", p)
func _top(c: Vector3, y: float) -> float:
	var r := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(c.x, y + reach(), c.z), Vector3(c.x, y + 1.5, c.z), 1 | Kit.ROOF)); return r.position.y if r.size() and r.normal.y > .55 else NAN
func hanging(d: float) -> void:
	p.velocity = Vector3.ZERO; p.model.speed = 0.0; var v := p.stick().rotated(-wrapf(p.yaw - p.facing, -PI, PI)); if not Kinds.has("grip"): p.spend(7.0 * d); p.stam_wait = .4
	if p.st > .25 and (p.pressed("crouch") or v.y > .6): _drop(); return
	if p.stam <= 1.0: Game.tell("Your fingers have had enough", "warn"); _drop(); return
	if p.st > .22 and (p.pressed("jump") or v.y < -.6): if _up(): return
	if absf(v.x) > .3: # hand over hand
		var side: Vector3 = (hang.f as Vector3).cross(Vector3.UP) * signf(v.x) * d * 1.15; var g := p.global_position + side; var t := _top(g + hang.f * (hang.off + .06), g.y - .6); if not is_nan(t) and absf(t - hang.top) < .22 and p._fits(Vector3(g.x, t - 1.86, g.z), 1.2): g.y = t - 1.86; hang.top = t; p.global_position = g; p.model.clip_t = .16 + sin(Time.get_ticks_msec() * .009) * .04
func _up() -> bool:
	for q: float in [.45, .75, 1.05, 1.4]:
		var c: Vector3 = p.global_position + hang.f * (hang.off + q); var t := _top(c, hang.top - 2.2); if is_nan(t) or absf(t - hang.top) > .9: continue
		c.y = t + .04; if not p._fits(c, .92): continue
		p.mant = {a = p.global_position, b = c, top = maxf(hang.top, t)}; hang = {}; p.set_state("mantle"); p.model.play("mantle"); Sfx.play("mantle", p.chest()); if not p._fits(c, 1.68): p._crouch(true)
		return true
	return false
func _drop() -> void: hang = {}; p.model.stop(); p.mant = {v = Vector3.ZERO}; p.set_state("leap")
# ---------------------------------------------------------------- under the bed, in the wardrobe
var _n_t := 0.0
func _nooks(d: float) -> void:
	_n_t -= d; if _n_t > 0: return
	_n_t = .25; nook.on = false; if p.zone == "out" or p.level == null or hid.size() or p.level.indoors.is_empty() and p.level.beds.is_empty(): return
	var best := 1.9; for K: Array in [[p.level.beds, "bed"], [p.level.robes, "robe"]]:
		for q: Array in K[0]:
			if q[2] != p.zone: continue
			var r := p.global_position.distance_to(q[0]); if r > best: continue
			best = r; nook.on = true; nook.global_position = q[0] + Vector3.UP * (.35 if K[1] == "bed" else 1.0); nook.text = "Get under the bed" if K[1] == "bed" else "Get in the wardrobe"; nook.set_meta("q", [K[1], q[0], q[1], p.global_position])
func _enter() -> void:
	var q: Array = nook.get_meta("q"); var seen := false; for n: Node in p.get_tree().get_nodes_in_group("foe") + p.get_tree().get_nodes_in_group("res"): if n is NPC and not n.dead and n.hostile and n._sight(p, 15.0, 100): seen = true
	stand(); hid = {k = q[0], back = p.global_position, seen = seen, t = 0.0, yaw = p.yaw + PI}; nook.on = false; p.velocity = Vector3.ZERO; p.set_state("hide"); p.blocking = false; p.model.visible = false; p.crouching = true; p.resize(); p.cam_free = true; _own_cam = true
	var c: Vector3 = q[1]; var out: Vector3 = p.global_position - c; out.y = 0; out = out.normalized() if out.length() > .1 else Vector3.BACK
	if q[0] == "robe": out = Vector3(0, 0, -1).rotated(Vector3.UP, q[2]); c.y += 1.45; hid.eye = c + out * .42; Sfx.play("door_ease", c, -10)
	else: c.y += .2; hid.eye = c + out * .62; Sfx.play("cloth", c, -6)
	hid.yaw = atan2(-out.x, -out.z); hid.mid = hid.yaw; Game.make_noise(p.global_position, 2.0, "step", p); if not Game.flag("h_hide"): p.get_tree().create_timer(.6, false).timeout.connect(func() -> void: Game.setf("h_hide"); Game.tell("Nobody can see you here, if nobody saw you get in", "note"))
func hiding(d: float) -> void:
	hid.t += d; p.velocity = Vector3.ZERO; p.model.speed = 0.0; if hid.seen and hid.t > 1.5: Game.tell("They watched you get in", "warn"); leave(); p._stagger(.7); return
	if hid.t > .5 and p.pressed("light") and Under.open(): Under.through(p); return
	if hid.t > .35 and (p.pressed("interact") or p.pressed("jump") or p.pressed("crouch") or p.pressed("light")): leave(); Under.came_out(p)
func leave() -> void:
	if hid.is_empty(): return
	var b: Vector3 = hid.back; var bed: bool = hid.k == "bed"; hid = {}; p.model.visible = true; p.cam_free = false; _own_cam = false; p.global_position = b; p.set_state("move"); p.crouching = false; p.resize(); if not p._fits(b, 1.62): p._crouch(true)
	Sfx.play("cloth" if bed else "door_ease", b, -8)
func view(d: float) -> void: # looking out through the gap
	if not _own_cam: return
	if hid.is_empty() or p.dead: p.cam_free = false; _own_cam = false; p.model.visible = true; return
	hid.yaw = clampf(hid.yaw + wrapf(p.yaw - hid.get("was", p.yaw), -PI, PI), hid.mid - .95, hid.mid + .95); hid.was = p.yaw; p.pitch = clampf(p.pitch, -.25, .35); var e: Vector3 = hid.eye; p.cam.global_transform = Transform3D(Basis.from_euler(Vector3(p.pitch, hid.yaw, 0)), e); p.cam.fov = lerpf(p.cam.fov, 58.0, minf(d * 8, 1)); p.level.follow(e)
