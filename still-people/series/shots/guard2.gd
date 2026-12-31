extends Node
## Study sheet for the second crossing guard. Same views as shots/guard, plus pair: both versions together.
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var mode := a[1]; var S := SubViewport.new(); var tall := mode == "road"; S.size = {turn = Vector2i(1400, 620), line = Vector2i(1100, 700), shape = Vector2i(1100, 700), pair = Vector2i(1000, 760), road = Vector2i(270, 480), face = Vector2i(600, 600)}[mode]; S.own_world_3d = true; S.positional_shadow_atlas_size = 4096; S.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(S); var w := Node3D.new(); S.add_child(w)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("#8fbfd6") if tall else Color("#efe6d6" if mode == "shape" else "#8a8478"); env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX; w.add_child(env); var c := Camera3D.new(); w.add_child(c); c.current = true; c.near = .02
	if tall:
		var st := Street78.new(); w.add_child(st); st.act(0.0); for n: Node3D in [st.man, st.hose, st.water]: n.visible = false
		House9.piece(st, func(k: Kit) -> void: k.block(Vector3(0, -.47, 17.6), Vector3(80, .1, .16), "concrete", Color("#c8b8a0"), .5, false)); var sun := DirectionalLight3D.new(); w.add_child(sun); sun.look_at_from_position(Vector3(-6, 11, -7), Vector3.ZERO); sun.light_color = Color("#fff4dc"); sun.light_energy = 1.9; sun.shadow_enabled = true; sun.directional_shadow_max_distance = 40; sun.shadow_bias = .05; sun.shadow_normal_bias = 1.2
		var m := Actor3.new(Guard2.new()); w.add_child(m); var at := Vector3(0, -.5, 14.1); m.position = at; m.rotation.y = 0.0; var P := Guard2.rest(m); P.head = Vector3(-6, 0, 5)
		P.hand_r = {p = Vector3(.19, 1.10, -.43), f = Vector3(.04, 1, .05), n = Vector3(.05, 0, -1), pole = Vector3(.9, -1, .3), fist = Actor3.fist("flat", "open", .28)}; P.hand_l = {p = Vector3(-.40, .92, -.10), f = Vector3(-1, -.15, -.15), n = Vector3(0, 0, -1), pole = Vector3(-.4, -1, .5), fist = "relax"}; m.pose(P)
		Cine.ambient(Vector3(.40, .42, .44), Vector3(.10, .12, .16)); c.position = at + Vector3(-.10, 1.50, -1.62); c.fov = 74; c.look_at(at + Vector3(.02, 1.10, 0))
	else:
		var fl := MeshInstance3D.new(); fl.mesh = PlaneMesh.new(); (fl.mesh as PlaneMesh).size = Vector2(30, 30); var fm := StandardMaterial3D.new(); fm.albedo_color = Color("#efe6d6" if mode == "shape" else "#807a6e"); fl.material_override = fm; w.add_child(fl)
		if mode in ["turn", "face"]:
			var Y := [180, 215, 270, 0] if mode == "turn" else [195]
			for i in Y.size(): var m := Actor3.new(Guard2.new()); w.add_child(m); m.position.x = (i - (Y.size() - 1) / 2.0) * 1.15; m.rotation_degrees.y = Y[i]; m.pose(Guard2.rest(m)); if i == 0: print("tris ", m.mi.mesh.surface_get_array_len(0) / 3, " head ", m.J[4].y)
			c.position = Vector3(0, 1.0, 6.4); c.fov = 20; c.look_at(Vector3(0, .84, 0))
			if mode == "face": c.position = Vector3(0, 1.55, 1.5); c.fov = 24; c.look_at(Vector3(0, 1.42, 0))
		else:
			var L := [Person.new("hollis"), Guard2.new(), Wireman.new()] if mode != "pair" else [Guard.new(), Guard2.new()]
			for i in L.size():
				var m := Actor3.new(L[i]); w.add_child(m); m.position.x = ([-1.05, .0, 1.35] if mode != "pair" else [-.55, .55])[i]; m.rotation_degrees.y = 180 if mode != "pair" else 200; m.pose(Guard.rest(m) if mode == "pair" and i == 0 else {hips = m.J[0]} if i == 0 else (Guard2.rest(m) if i == 1 else {hips = m.J[0], spine = Vector3(8, 0, 0), chest = Vector3(10, 0, 0), neck = Vector3(6, 0, 0), head = Vector3(-18, 0, 12)}))
				if i == 2:
					var X := Wires.new(); m.add_child(X); var wb: Wireman = L[2]; for h: Array in wb.hair: X.add(m.transform * m.G[4] * (h[0] as Vector3), m.transform.basis * m.G[4].basis * h[1], h[2], h[3], 9, .2)
					X.balls = Wireman.balls(m); var q := wb.hair.map(func(h: Array) -> Array: return [m.transform * m.G[4] * (h[0] as Vector3), m.transform.basis * m.G[4].basis * h[1]])
					for t in 40: X.step(q, 1 / 24.0, 4)
					X.draw()
			c.position = Vector3(.15, 1.25, 8.6); c.fov = 20; c.look_at(Vector3(.15, 1.2, 0))
			if mode == "pair": c.position = Vector3(0, 1.2, 6); c.fov = 18; c.look_at(Vector3(0, .86, 0))
		if mode == "shape": Cine.ambient(Vector3.ZERO); var k := DirectionalLight3D.new(); w.add_child(k); k.rotation_degrees.x = -90; k.light_cull_mask = 2; fl.layers = 2; fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		else: Cine.ambient(Vector3(.42, .40, .42)); var k2 := Cine.spot(w, Vector3(-3, 4.5, 6), Vector3(0, 1, 0), "#fff0d8", 9, 18, 26); k2.shadow_bias = .5; k2.shadow_normal_bias = 9.0; Cine.omni(w, Vector3(4, 2, 5), "#c0d0ff", 2.0, 12, false)
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; S.get_texture().get_image().save_png(a[0]); print("saved"); get_tree().quit()
