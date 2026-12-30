extends SceneTree
## Writes the town plan as data and complains about anything that overlaps.  godot --headless --script res://tools/plan_dump.gd -- out.json
func _init() -> void:
	var o := {roads = {}, paths = {}, lots = {}, areas = Plan.AREAS, districts = Plan.DISTRICTS}; var bad := 0
	for id: String in Plan.ROADS: o.roads[id] = {n = Plan.ROADS[id].n, h = Plan.ROADS[id].h, s = Plan.ROADS[id].s, bulb = Plan.ROADS[id].get("bulb", 0), pts = Array(Plan.line(id)).map(func(v: Vector2) -> Array: return [v.x, v.y])}
	for id: String in Plan.PATHS: o.paths[id] = {w = Plan.PATHS[id].w, pts = Array(Plan.line(id)).map(func(v: Vector2) -> Array: return [v.x, v.y])}
	var K := Plan.LOTS.keys()
	for id: String in K:
		var c := Plan.corners(id); o.lots[id] = {c = Array(c).map(func(v: Vector2) -> Array: return [v.x, v.y]), no = Plan.LOTS[id].get("no", ""), k = Plan.LOTS[id].get("k", "ref"), st = Plan.LOTS[id].get("st", "")}
		for r: String in Plan.ROADS:
			var w: float = Plan.ROADS[r].h + Plan.ROADS[r].s; var worst := INF; for i in 4: for j in 9: var p := c[i].lerp(c[(i + 1) % 4], j / 8.0); worst = minf(worst, Plan.near(r, p)[2]); if Plan.ROADS[r].has("bulb"): worst = minf(worst, p.distance_to(Plan.line(r)[-1]) - Plan.ROADS[r].bulb + Plan.ROADS[r].h)
			if worst < w: bad += 1; print("ON ROAD  ", id, " ", r, " by ", snappedf(w - worst, .1))
		for r: String in Plan.PATHS:
			for v in Plan.line(r): if Geometry2D.is_point_in_polygon(v, Plan.corners(id, .8)): bad += 1; print("ON PATH  ", id, " ", r); break
		for q: String in K: if q > id and Geometry2D.intersect_polygons(Plan.corners(id, .9), Plan.corners(q, .9)).size(): bad += 1; print("TOO CLOSE ", id, " ", q)
	print("plan: ", K.size(), " plots, ", bad, " problems"); var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE); f.store_string(JSON.stringify(o)); f.close(); quit()
