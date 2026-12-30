extends "res://tests/views.gd"
## What a view is made of: draws and triangles by kind of thing. weigh.tscn <dir> <hour> [view...]
func tri(m: Mesh) -> int:
	var t := 0; if m == null: return 0
	for i in m.get_surface_count(): var x := (m as ArrayMesh).surface_get_array_index_len(i) if m is ArrayMesh else 0; t += x / 3 if x > 0 else ((m as ArrayMesh).surface_get_array_len(i) / 3 if m is ArrayMesh else 0)
	return t
func what(n: Node) -> String:
	var k := n
	while k and k != main:
		if k is Kit: return "world_out" if (k as Kit).zone == "out" else "world_in"
		if k is NPC: return "people"
		if k is Player: return "player"
		if k is Door: return "door"
		if k is Usable: return "usable"
		k = k.get_parent()
	if n is Dyn: return "dyn:" + (String(n.get_parent().get_script().resource_path.get_file()) if n.get_parent() and n.get_parent().get_script() else "") + str(n.name).left(8)
	return "other:" + String(n.get_parent().name).left(12) + "/" + String(n.name).left(12)
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(float(args[1])); var l: Level = main.level; var list: Array = Array(args.slice(2)) if args.size() > 2 else ["alder_w", "alder_e", "orchard_w"]
	for n: String in list:
		var q: Array = CAMS[n]; p.place(Vector3(q[0], .1, q[2]), 0); p.cam.fov = 68; p.cam.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5])); await secs(4.0); p.cam.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5])); await shot(n)
		var F := p.cam.get_frustum(); var d := {}; for g: GeometryInstance3D in main.find_children("*", "GeometryInstance3D", true, false):
			if not g.is_visible_in_tree() or not g is MeshInstance3D or g.mesh == null: continue
			var b := g.global_transform * g.get_aabb(); var c := b.get_center(); var dist := c.distance_to(p.cam.global_position); if g.visibility_range_end > 0 and dist > g.visibility_range_end: continue
			var vis := true; for f: Plane in F: var e := b.get_support(-f.normal); if f.distance_to(e) > 0: vis = false
			if not vis: continue
			var w := what(g); if not d.has(w): d[w] = [0, 0, 0]
			d[w][0] += 1; d[w][1] += g.mesh.get_surface_count(); d[w][2] += tri(g.mesh)
		print("VIEW ", n, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); var ks := d.keys(); ks.sort_custom(func(a: String, b: String) -> bool: return d[a][2] > d[b][2]); for k: String in ks: print("   %-32s nodes %3d surfaces %3d tris %d" % [k, d[k][0], d[k][1], d[k][2]])
	finish()
