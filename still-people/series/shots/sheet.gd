extends Node
## Character sheets. series/tools/run.sh 40 res://series/shots/sheet.tscn out.png <name> [face yaw]
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var who := a[1]; var big := who == "wireman"; var S := SubViewport.new(); S.size = Vector2i(1300, 700) if a.size() < 3 else Vector2i(700, 700); S.own_world_3d = true; S.positional_shadow_atlas_size = 4096; S.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(S); var w := Node3D.new(); S.add_child(w)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("#8a8478"); env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX; w.add_child(env); var c := Camera3D.new(); w.add_child(c); c.fov = 26; var W := []
	var fl := MeshInstance3D.new(); fl.mesh = PlaneMesh.new(); (fl.mesh as PlaneMesh).size = Vector2(30, 30); var fm := StandardMaterial3D.new(); fm.albedo_color = Color("#807a6e"); fl.material_override = fm; w.add_child(fl); var yaws := [180, 215, 270, 0] if a.size() < 3 else [int(a[3]) if a.size() > 3 else 195]
	for i in yaws.size():
		var b: BodyBuilder = Wireman.new() if big else Person.new(who); var m := Actor3.new(b); w.add_child(m); m.position.x = (i - (yaws.size() - 1) / 2.0) * (1.75 if big else 1.0); m.rotation_degrees.y = yaws[i]; W.append(m)
		if big:
			m.pose({hips = m.J[0], spine = Vector3(8, 0, 0), chest = Vector3(10, 0, 0), neck = Vector3(6, 0, 0), head = Vector3(-18, 0, 12)}); var X := Wires.new(); m.add_child(X); var wb: Wireman = b; var roots := []
			for h: Array in wb.hair: X.add(m.transform * m.G[4] * (h[0] as Vector3), m.transform.basis * m.G[4].basis * h[1], h[2], h[3], 9, .2)
			for h: Array in wb.trail: X.add(m.transform * m.G[h[0]] * (h[1] as Vector3), m.transform.basis * m.G[h[0]].basis * h[2], h[3], h[4], 18)
			X.balls = Wireman.balls(m)
			for t in 40:
				roots = []; for h: Array in wb.hair: roots.append([m.transform * m.G[4] * (h[0] as Vector3), m.transform.basis * m.G[4].basis * h[1]])
				for h: Array in wb.trail: roots.append([m.transform * m.G[h[0]] * (h[1] as Vector3), m.transform.basis * m.G[h[0]].basis * h[2]])
				X.step(roots, 1 / 24.0, 4)
			X.draw()
		else:
			m.pose({hips = m.J[0]}); if (b as Person).glasses_mesh: var g := MeshInstance3D.new(); g.mesh = (b as Person).glasses_mesh; g.material_override = m.mat; m.add_child(g); g.position = b.head_c
	var H: float = W[0].J[4].y; Cine.ambient(Vector3(.42, .40, .42)); Cine.spot(w, Vector3(-3, 4.5, 6), Vector3(0, 1, 0), "#fff0d8", 9, 18, 42); Cine.omni(w, Vector3(4, 2, 5), "#c0d0ff", 2.0, 12, false)
	c.position = Vector3(0, H * .62, 9.6 if big else 6.2); c.look_at(Vector3(0, H * .58, 0)); if a.size() > 2: c.position = Vector3(0, H + .1, 3.2 if big else 1.5); c.look_at(Vector3(0, H + (-.1 if big else .08), 0))
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; S.get_texture().get_image().save_png(a[0]); print("tris ", W[0].mi.mesh.surface_get_array_len(0) / 3, " H ", H); get_tree().quit()
