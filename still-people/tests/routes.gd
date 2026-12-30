extends "res://tests/views.gd"
## Can you get from every building to every other, on foot and by the pavements? routes.tscn <dir>
func _ready() -> void:
	args = ["x", "11"]; await start(11.0); var C: Crowd = st.town.crowd; while not C.ready_: await get_tree().process_frame
	var L: Level = main.level; var D := []; for id: String in Plan.LOTS: for q: String in ["_hall", "_in", "_porch", "_step"]: if L.marks.has(id + q): D.append(id + q); break
	for q: String in ["pool", "play1", "com_picnic", "scrap", "sub_gate", "watch_mill", "tree", "f_porch", "h_porch", "r_porch", "e_porch", "j_lobby", "k_lot", "corner_w", "dawn_bus", "a_front", "office_board"]: if L.marks.has(q): D.append(q)
	var map := p.get_world_3d().navigation_map; var bad := []; var n := 0; var longest := 0.0; var pave := 0; var t := Time.get_ticks_msec()
	for i in D.size(): for j in range(i + 1, D.size()):
		var a := L.mark(D[i]); var b := L.mark(D[j]); var w := full(map, a, b); n += 1; var e := w[-1] if w.size() else Vector3.INF; if Vector2(e.x - b.x, e.z - b.z).length() > 1.3 or absf(e.y - b.y) > 2.2: bad.append("%s-%s" % [D[i], D[j]])
		longest = maxf(longest, Walks.long(w)); if (i * 7 + j) % 5 != 0: continue
		var W := C.W.route(a, b, 0.0); if W.size() > 1 and W[-1].distance_to(b) < 1.5: pave += 1
		else: bad.append("walk %s-%s" % [D[i], D[j]])
	ok(bad.is_empty(), "%d places, %d pairs, none cut off, longest walk %.0f m (%.0f s): %s" % [D.size(), n, longest, longest / 2.9, bad.slice(0, 8)]); print("pavement routes checked: %d in %d ms" % [pave, Time.get_ticks_msec() - t]); var sp := p.get_world_3d().direct_space_state
	for c: Vector3 in [Vector3(-22, 0, -54), Vector3(42, 0, 4), Vector3(43, 0, 4)]: for y: float in [.15, .6, 1.2]: for k in 12: var v := Vector3(sin(k * .5236), 0, cos(k * .5236)); var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3.UP * y, c + v * 1.6 + Vector3.UP * y, 1)); if h.size(): print("NEAR ", c, " y ", y, " hit ", (h.position as Vector3).snappedf(.05))
	finish()
## the ordinary call gives up after 4096 polygons, which is most of the way across town; nobody in the game asks it for that much at once
func full(map: RID, a: Vector3, b: Vector3) -> PackedVector3Array:
	var q := NavigationPathQueryParameters3D.new(); q.map = map; q.start_position = a; q.target_position = b; q.path_search_max_polygons = 0; var o := NavigationPathQueryResult3D.new(); NavigationServer3D.query_path(q, o); return o.path
