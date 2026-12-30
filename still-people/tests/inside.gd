extends "res://tests/views.gd"
## Goes indoors at a given hour and photographs whoever is home, from the corner of the room they are in. inside.tscn <dir> <hour> <pictures>
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(float(args[1])); var C: Crowd = st.town.crowd; p.max_hp = 9999; p.hp = 9999
	while not C.ready_: await get_tree().process_frame
	C.settle(); var by := {}; var idle := []; var using := 0
	for id: String in C.R:
		var r: Dictionary = C.R[id]; if r.zone == "out" or r.zone == "" or not r.at or r.i < 0 or r.pos.y < -50: continue
		var clip := str(r.plan[r.i].sp[r.k][1]); if clip in ["", "idle", "stand"]: idle.append(id)
		else: using += 1
		if not by.has(r.zone): by[r.zone] = []
		by[r.zone].append(id)
	print("INDOORS rooms in use %d, people doing something %d, just standing %d %s" % [by.size(), using, idle.size(), idle.slice(0, 12)]); var n := 0
	var Z := by.keys(); Z.sort(); seed(7); Z.shuffle(); if args.size() > 3: Z = Array(args.slice(3)).filter(func(z: String) -> bool: return by.has(z))
	else: Z.sort_custom(func(a: String, b: String) -> bool: return by[a].size() > by[b].size())
	for z: String in Z:
		if n >= int(args[2]): break
		var r: Dictionary = C.R[by[z][0]]; var at: Vector3 = r.pos; var best := at; var far := 0.0; var sp := p.get_world_3d().direct_space_state
		for k in 16: var v := Vector3(sin(k * TAU / 16), 0, cos(k * TAU / 16)); var a := at + Vector3.UP * 1.9; var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + v * 6.0, 1)); var e: Vector3 = h.position - v * .3 if h.size() else a + v * 6.0; if main.level.zone_at(e) == z and e.distance_to(a) > far: far = e.distance_to(a); best = e
		if far < 1.6: continue
		p.place(Vector3(best.x, at.y + .05, best.z), 0); main.level.follow(best); C.settle(); p.cam.fov = 74; p.cam.look_at_from_position(best, at + Vector3.UP * .7); await secs(2.5); p.cam.look_at_from_position(best, at + Vector3.UP * .7); await shot("%02d_%s" % [n, z]); n += 1; var W := []; for id: String in by[z]: W.append("%s:%s" % [id, C.R[id].plan[C.R[id].i].sp[C.R[id].k][1]])
		print("ROOM %s %s" % [z, W])
	finish()
