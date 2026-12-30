class_name Tricks
extends RefCounted
## What each rival does that nobody else does. Every one is announced by the throw it comes from, and every one can be answered.
static func go(n: NPC, k: String) -> void:
	var p := n.pl(); var w := n.get_parent()
	match k:
		"rain": # Mercy: a downpour where you were standing. Move.
			var at := p.global_position; Fx.ring(w, at, "#7898d8", 2.4); Sfx.play("hush", at); await n.get_tree().create_timer(.75).timeout; if not is_instance_valid(n) or n.dead: return
			for i in 10: var o := Vector3(randf_range(-1.6, 1.6), 0, randf_range(-1.6, 1.6)); Fx.bolt(w, at + o + Vector3.UP * 5, at + o, "#88a8e8")
			Sfx.play("stagger", at); if is_instance_valid(p) and Vector2(p.global_position.x - at.x, p.global_position.z - at.z).length() < 2.0: p.receive({dmg = 14.0, post = 24.0, from = n, kind = "law", unblock = true})
		"haul": # Dolores: the thread goes tight and you go with it. A raised guard cuts it.
			if not n.clear_to(p.chest(), n.chest()): return
			Fx.bolt(w, n.model.hand_pos(), p.chest(), "#d8d8d8"); Sfx.play("cloth", p.chest(), 4); if p.blocking or p.iframe > 0: return
			var v := n.global_position - p.global_position; v.y = 0; for i in 10: p.move_and_collide(v.normalized() * minf(.32, v.length() / 14.0)); await n.get_tree().physics_frame
			p.receive({dmg = 5.0, post = 18.0, from = n, kind = "law"})
		"shade": # Augusta: steps out of the light and into the space behind you
			Fx.burst(w, n.chest(), "#401830", 20); n.model.visible = false; await n.get_tree().create_timer(.5).timeout; if not is_instance_valid(n) or n.dead: return
			var q := n._near(p.global_position - p.fwd() * 1.6, .2); if absf(q.y - p.global_position.y) < .6: n.global_position = q + Vector3.UP * .05
			n.model.visible = true; n.facing = n.look_yaw(p.global_position); Fx.burst(w, n.chest(), "#401830", 20); Sfx.play("hush", n.chest()); n.cool["heavy"] = 0.0
		"dash": # Penny: is simply already there
			for i in 12:
				if not is_instance_valid(n) or n.dead: return
				var v := p.global_position - n.global_position; v.y = 0; if v.length() < 1.3: break
				n.move_and_collide(v.normalized() * .42); n.facing = n.look_yaw(p.global_position); if i % 3 == 0: Fx.burst(w, n.chest(), "#e8c040", 4); Sfx.play("coin", n.chest(), -4)
				await n.get_tree().physics_frame
			if is_instance_valid(n) and n.global_position.distance_to(p.global_position) < 1.7: p.receive({dmg = 12.0, post = 18.0, from = n, kind = "melee"})
		"static": # Channel Nine: snow. Look away or close the distance.
			Fx.ring(w, n.global_position, "#c0d0d8", 7.0); Sfx.play("vox_radio", n.chest(), 5); if n.global_position.distance_to(p.global_position) < 7 and rad_to_deg(p.fwd().angle_to(n.global_position - p.global_position)) < 70 and not p.blocking: p.receive({dmg = 6.0, post = 34.0, from = n, kind = "law", unblock = true}); p.tint_hurt = 1.0
		"mirror": # Billie: for two seconds she has already seen it
			n.iframe = 2.0; n.model.set_flash(Color(.8, .9, 1, .5)); Sfx.play("tune_white", n.chest()); await n.get_tree().create_timer(2.0).timeout; if is_instance_valid(n): n.model.set_flash(Color(0, 0, 0, 0))
