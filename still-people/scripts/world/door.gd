class_name Door
extends AnimatableBody3D
## Swings away from whoever uses it. Tap = normal, hold = ease it open quietly and look through the gap.
signal opened(door: Door)
var width := 1.0; var ang := 0.0; var target := 0.0: set = _aim_at; var locked := false; var lock_text := "Locked"; var axis_x := false; var zones: Array = []; var vis: Dyn; var title := "Door"; var quiet := false; var speed := 5.0; var _auto := 0.0; var key := ""; var yaw0 := 0.0; var own := false # own: only the people who live here can open it
func setup(ax: String, at: float, mid: float, w: float, y: float, h: float, layer: String, tint: Color, zs: Array) -> Door:
	width = w - .04; axis_x = ax == "x"; zones = zs; var hinge := mid - w / 2 + .02; position = Vector3(at, y, hinge) if axis_x else Vector3(hinge, y, at); collision_layer = 2; collision_mask = 0; sync_to_physics = false
	var k = Kit.new("tmp"); var c := Vector3(width / 2, h / 2, 0)
	for s in [-1, 1]: k.panel(c + Vector3(0, 0, .03 * s), width, h, 0 if s < 0 else 180, layer, tint)
	k.block(c, Vector3(width, h, .055), "wood_dark", Color("#7a6a58"), .5, false)
	for s in [-1, 1]: k.block(Vector3(width - .09, h * .46, .06 * s), Vector3(.05, .05, .07), "metal", Color("#c8a860"), 1, false)
	vis = Dyn.new(); vis.mesh = Dyn.from_kit(k); k.free(); vis.zone = zs[0]; add_child(vis); var cs := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(width, h, .07); cs.shape = b; cs.position = c; add_child(cs); rotation.y = _base(); set_physics_process(false); return self
func _aim_at(x: float) -> void: target = x; set_physics_process(true)
func _base() -> float: return yaw0 + (-PI / 2 if axis_x else 0.0)
func center() -> Vector3: return position + Vector3(width / 2, 1.0, 0).rotated(Vector3.UP, _base())
func turn(M: Transform3D) -> void: position = M * position; yaw0 = M.basis.get_euler().y; rotation.y = _base() + ang
func is_open() -> bool: return absf(ang) > .5
func use(from: Vector3, ease := false, mine := false) -> bool:
	if locked and not mine: Sfx.play("locked", center()); return false
	if is_open() and not ease: target = 0.0; quiet = false; Sfx.play("door_close", center(), -4); return true
	var l := global_transform.affine_inverse() * from if absf(ang) < .05 else Vector3.ZERO; var side: float = signf(l.z) if l.z != 0 else signf(target if target != 0 else 1.0); target = side * (deg_to_rad(28) if ease else deg_to_rad(100)); quiet = ease; speed = 1.1 if ease else 5.0
	Sfx.play("door_ease" if ease else "door_open", center(), -14 if ease else 0); opened.emit(self); return true
func push(from: Vector3) -> void: # NPCs
	if absf(target) < 1.0 and (own or not locked): use(from, false, own)
	_auto = 2.6; set_physics_process(true)
func _physics_process(d: float) -> void:
	if _auto > 0: _auto -= d; if _auto <= 0: target = 0.0
	if absf(ang - target) < .002:
		if _auto <= 0: set_physics_process(false)
		return
	ang = move_toward(ang, target, d * speed); rotation.y = _base() + ang; if own: collision_layer = 0 if absf(ang) > 1.6 else 2 # folded back against the wall, out of the way
