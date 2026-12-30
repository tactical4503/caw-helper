class_name Echo
extends Node3D
## The Replay. It walks where you walked, sounds like you, and hits with half your conviction.
var model := CharacterModel.new(); var rec: Array = []; var t := 0.0; var owner_p: Player; var frozen := 0.0; var _swung := false; var still := 0.0; var zone := "out"; var dead := false
func setup(r: Array, p: Player) -> void:
	rec = r; owner_p = p; add_child(model); model.set_recipe(p.model.recipe); model.set_held(Game.WEAPONS[Game.s.weapon].mesh); model.mat.set_shader_parameter("ghost", Vector4(.42, .5, 1.1, 1)); model.sh.visible = false; model.footstep.connect(func(k: float) -> void: Sfx.play("step_wood", global_position, -10); Game.make_noise(global_position, 4 + 6 * k, "echo", self)); add_to_group("echo")
func freeze() -> void: frozen = 4.0; Sfx.play("tune_blue", global_position)
func chest() -> Vector3: return global_position + Vector3.UP * 1.1
func _physics_process(d: float) -> void:
	if frozen > 0:
		frozen -= d; model.speed = 0; if Engine.get_physics_frames() % 40 == 0: Game.make_noise(global_position, 7, "echo", self)
		return
	if still > 0: # a likeness that only stands there
		still -= d; model.speed = 0; if Engine.get_physics_frames() % 90 == 0: Game.make_noise(global_position, 5, "echo", self)
		for f: Fighter in get_tree().get_nodes_in_group("foe"): if not f.dead and f.global_position.distance_to(global_position) < 1.0: still = 0
		if still <= 0: Sfx.play("paper", global_position); Fx.burst(get_parent(), chest(), "#e8dcc0", 20); queue_free()
		return
	t += d; var i := int(t * 20); if i >= rec.size() - 1: Fx.burst(get_parent(), chest(), "#7a90ff", 12); queue_free(); return
	var a: Array = rec[i]; var b: Array = rec[i + 1]; var u := t * 20 - i; global_position = (a[0] as Vector3).lerp(b[0], u); model.rotation.y = lerp_angle(a[1], b[1], u); model.speed = a[2]; model.crouch = a[3]; model.move = a[6]; model.zone = owner_p.zone; zone = owner_p.zone; model.set_fade(clampf((t * 20 - rec.size() + 14) / 14.0, 0, 1))
	if a[4] != "" and model.clip != a[4]: model.play(a[4]); model.clip_t = a[5]
	if a[7] and not _swung: _swung = true; Game.make_noise(global_position, 9, "fight", self); _hit.call_deferred()
	elif not a[7]: _swung = false
func _hit() -> void:
	await get_tree().create_timer(.15).timeout; if not is_inside_tree(): return
	for f: Fighter in get_tree().get_nodes_in_group("foe"): if not f.dead and f.global_position.distance_to(global_position) < 2.3: f.receive({dmg = 7.0, post = 12.0, from = self, kind = "echo"}); Fx.burst(get_parent(), f.chest(), "#7a90ff", 8)
func posture_hit(_a: float, _b: bool) -> bool: return false
