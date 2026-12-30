extends Node3D
# Bakes assets/nav.res from the level's static colliders and checks that every room can reach every other room.
func _ready() -> void:
	var l := Level.new(); add_child(l); l.build(); await get_tree().physics_frame
	var n := NavigationMesh.new(); n.cell_size = .125; n.cell_height = .1; n.agent_radius = .25; n.agent_height = 1.6; n.agent_max_climb = .25; n.agent_max_slope = 46; n.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS; n.geometry_collision_mask = 1; n.region_min_size = 40; n.filter_baking_aabb = AABB(Vector3(-124, -3.2, -110), Vector3(250, 12, 410))
	var g := NavigationMeshSourceGeometryData3D.new(); var t := Time.get_ticks_msec(); NavigationServer3D.parse_source_geometry_data(n, g, l); NavigationServer3D.bake_from_source_geometry_data(n, g); print("bake ms ", Time.get_ticks_msec() - t, " polys ", n.get_polygon_count()); ResourceSaver.save(n, "res://assets/nav.res", ResourceSaver.FLAG_COMPRESS)
	var map := get_world_3d().navigation_map; NavigationServer3D.map_set_cell_size(map, .125); NavigationServer3D.map_set_cell_height(map, .1); l.nav.navigation_mesh = n; while NavigationServer3D.map_get_iteration_id(map) < 2: await get_tree().physics_frame
	for i in 20: await get_tree().physics_frame
	var bad := 0
	for m: String in l.marks:
		if m.begins_with("pen_") or m.begins_with("stu_") or m.begins_with("low_") or m.contains("_x") and m.right(1).is_valid_int(): continue # the prison is an island; _x marks are window ledges, for climbing
		var p: Vector3 = l.mark(m); var q := NavigationPathQueryParameters3D.new(); q.map = map; q.start_position = l.mark("alder_w"); q.target_position = p; q.path_search_max_polygons = 0; var o := NavigationPathQueryResult3D.new(); NavigationServer3D.query_path(q, o); var path := o.path; var e: Vector3 = path[-1] if path.size() else Vector3.INF; var d := Vector2(e.x - p.x, e.z - p.z).length()
		if d > 1.3 or absf(e.y - p.y) > 2.2: bad += 1; print("UNREACHED ", m, " ", p, " got ", e)
	print("marks ", l.marks.size(), " unreachable ", bad); var W := Walks.make(get_world_3d()); ResourceSaver.save(W.pack(), "res://assets/walks.res", ResourceSaver.FLAG_COMPRESS); print("footways ", W.n); get_tree().quit()
