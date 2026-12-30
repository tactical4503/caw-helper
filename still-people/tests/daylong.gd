extends "res://tests/views.gd"
## Walk the town at an ordinary pace while its day goes by, and keep the books. daylong.tscn <dir> <from hour> <hours> [day]
## Counts people outdoors, indoors, on their way, in sight; anybody who appears or vanishes in view; anybody stuck; and what a frame costs.
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(float(args[1])); Game.s.day = int(args[3]) if args.size() > 3 else 2; var C: Crowd = st.town.crowd; p.visible = true; p.cam_free = false; p.max_hp = 9999; p.hp = 9999
	while not C.ready_: await get_tree().process_frame
	C.settle(); var T := ["alder_m", "birch_m", "jub_m", "pin_w", "chan_w", "birch_w", "mill_s", "com_s", "play1", "orchard_n", "court_n", "corner_e", "alder_w", "quarry_w"]; var ti := int(args[1]) % T.size(); var way := PackedVector3Array(); var k := 0; var end: float = float(args[2]) / Town.RATE; var t := 0.0; var row := 0.0; var still_ := 0.0; var was := Vector3.INF
	p.place(level_at(T[ti]), 0); C.log = {spawn_seen = 0, gone_seen = 0, stuck = 0, late = 0, arrive = 0, legs = 0, nopath = 0, hop = 0}; var worst := 0.0; var sum := 0.0; var fr := 0; var mem0 := OS.get_static_memory_usage(); var near_max := 0; var insee := []; var nears := []; var slow := []; var spots := {}; var act := {}
	print(" time  where      outdoors walking  indoors away | bodies inview | ms/tick | MB, nodes, orphans")
	Clockwork.on = true; var wall := Time.get_ticks_msec()
	while t < end:
		if k >= way.size(): ti = (ti + 5) % T.size(); way = C.W.route(p.global_position, level_at(T[ti])); k = 1
		else:
			var v := way[k] - p.global_position; v.y = 0; if v.length() < .8: k += 1
			else: p.yaw = lerp_angle(p.yaw, atan2(-v.x, -v.z), .1); p.bot = {stick = Vector2(0, -1).rotated(p.yaw - atan2(-v.x, -v.z))}
			if main.focus is Door and not main.focus.is_open() and not main.focus.locked: main.focus.use(p.global_position)
		var u := Time.get_ticks_usec(); await get_tree().physics_frame; var ms := Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000 + Performance.get_monitor(Performance.TIME_PROCESS) * 1000; sum += ms; fr += 1; worst = maxf(worst, ms); if u < 0: pass
		var span := (Time.get_ticks_usec() - u) / 1000.0; if span > 25: slow.append("%.0f ms at %s: %s" % [span, Town.clock(st.town.hour()), Clockwork.big]) 
		Clockwork.big = {}; t += 1.0 / 60; row -= 1.0 / 60; if p.global_position.distance_to(was) > .6: was = p.global_position; still_ = 0
		still_ += 1.0 / 60; if still_ > 4: still_ = 0; k += 2; p.place(NavigationServer3D.map_get_closest_point(C.W.map, way[mini(k, way.size() - 1)]), p.yaw); spots["player " + str(was.snappedf(1))] = 1
		if row > 0: continue
		row = 5.0; var o := 0; var w := 0; var i := 0; var a := 0; var b := 0; for id: String in C.R:
			var r: Dictionary = C.R[id]; if r.gone: a += 1; continue
			if r.n: b += 1; if r.n.model.visible and r.n.zone == "out" and r.stuck > 2: spots["%s near %s" % [id, r.pos.snappedf(1)]] = 1
			if not r.at: w += 1
			else: var s: Dictionary = C.stop_of(id); if s.size(): var c: String = s.sp[r.k][1]; act[c] = act.get(c, 0) + 1
			if r.zone == "out": o += 1
			else: i += 1
		var se := 0; var nearby := 0; for id: String in C.R:
			var r: Dictionary = C.R[id]; if r.zone != "out" or r.gone or r.pos.distance_to(p.global_position) > 60: continue
			nearby += 1; if r.n and (p.cam.is_position_in_frustum(r.pos + Vector3.UP * 1.5) or p.cam.is_position_in_frustum(r.pos + Vector3.UP * .8)) and not C._unseen(r.pos): se += 1
		nears.append(nearby); insee.append(se); near_max = maxi(near_max, b)
		if insee.size() % 4 == 1: print("%5s  %-10s %7d %7d %8d %4d | %6d %6d | %.2f (worst %.1f) | %.1f %d %d" % [Town.clock(st.town.hour()), Plan.district(p.global_position), o, w, i, a, b, se, sum / fr, worst, OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]); sum = 0; fr = 0; worst = 0
	insee.sort(); nears.sort(); print("outdoors within 60 m: least %d, middle %d, most %d" % [nears[0], nears[nears.size() / 2], nears[-1]]); print("in view: least %d, middle %d, most %d; bodies at once: %d" % [insee[0], insee[insee.size() / 2], insee[-1], near_max]); print("books ", C.log); print("doing ", act); for q: String in Clockwork.t: print("cost %-14s %7.2f ms/s of play, %6d calls, %7.0f us each" % [q, Clockwork.t[q] / 1000.0 / t, Clockwork.c[q], float(Clockwork.t[q]) / Clockwork.c[q]])
	print("whole: %.1f ms per second of play (one core, no drawing)" % [(Time.get_ticks_msec() - wall) / t]); print("SLOW frames over 25 ms: ", slow.size()); for q: String in slow.slice(0, 14): print("SLOW ", q)
	print("trouble ", spots.keys()); print("memory %+.1f MB" % [(OS.get_static_memory_usage() - mem0) / 1048576.0]); finish()
func level_at(m: String) -> Vector3: return main.level.mark(m) + Vector3.UP * .05
