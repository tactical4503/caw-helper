extends "res://tests/views.gd"
## Where everybody is, hour by hour, without waiting for the hours. census.tscn <dir> <day>
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(9.0); var C: Crowd = st.town.crowd; for i in 300: if not C.ready_: await get_tree().process_frame
	p.place(Vector3(0, .1, -100), 0); Game.s.day = int(args[1]); var t := Time.get_ticks_usec(); Walks.make(main.level.get_world_3d()); print("walks: %d points in %.0f ms" % [C.W.n, (Time.get_ticks_usec() - t) / 1000.0])
	var D := Plan.DISTRICTS.keys(); print("hour  out move away | " + " ".join(D.map(func(d: String) -> String: return d.lpad(8)))); var L: Level = main.level
	for h in range(6, 25):
		Game.s.hour = fposmod(h + .3, 24); if h == 24: Game.s.day += 1
		t = Time.get_ticks_usec(); C.settle(); var ms := (Time.get_ticks_usec() - t) / 1000.0; var c := {}; var out_ := 0; var mv := 0; var aw := 0
		for id: String in C.R:
			var r: Dictionary = C.R[id]; if r.gone: aw += 1; continue
			if r.zone == "out" and not (r.at and C.stop_of(id).get("zz", false)): out_ += 1; mv += 0 if r.at else 1; var d := Plan.district(r.pos); c[d] = c.get(d, 0) + 1
		print("%4d %4d %4d %4d | %s   %.0f ms" % [h, out_, mv, aw, " ".join(D.map(func(d: String) -> String: return str(c.get(d, 0)).lpad(8))), ms])
	print(C.log)
	for id: String in ["walt", "marcus", "harold", "mai", "clyde", "renee"]: print(id, " ", C.R[id].plan.map(func(s: Dictionary) -> String: return "%s %s" % [Town.clock(s.h), s.sp[0][0] + ":" + s.sp[0][1]]))
	finish()
