extends "res://tests/doors.gd"
## pictures of the places with no road to them, spot by spot. penview.tscn <dir> [pen|below]
func _ready() -> void:
	await start(2.0); ui.hud.visible = false; main.level.set_time("night"); p.place(main.level.mark("pen_mid") + Vector3.UP * .1, 0); p.cam_free = true; await secs(1.0); p.visible = false
	if args.size() > 1 and args[1] == "below":
		for q: Array in [["stu_in", "stu_rest", 1.7], ["stu_w2", "stu_host", 1.7], ["stu_w1", "stu_w3", 2.4], ["stu_w5", "stu_w4", 1.7], ["stu_rest", "stu_in", 1.7], ["stu_tape", "stu_patch", 1.7], ["stu_back", "stu_fuse", 1.7], ["low_in", "low_window", 1.9], ["low_window", "low_rules", 1.9], ["low_dp3", "low_d3", 2.2], ["low_d3", "low_dp3", 2.2], ["low_bp1", "low_b1", 1.8], ["low_bp2", "low_bp1", 1.8], ["low_lp1", "low_l1", 1.9], ["low_dk", "low_att", 2.0], ["low_att", "low_dk", 2.0]]:
			var a: Vector3 = main.level.mark(q[0]); var b: Vector3 = main.level.mark(q[1]); p.global_position = a; p.zone = main.level.zone_at(a); a.y = q[2]; b.y = 1.3; if a.distance_to(b) < 3.5: a += (a - b).normalized() * .9
			p.cam.fov = 75; main.level.follow(a); await secs(.35); p.cam.look_at_from_position(a, b); await shot(q[0] + "_"); print(q[0], " ", p.zone, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		finish(); return
	for q: Array in [["west", "mid", 2.2], ["mid", "west", 2.2], ["cell", "bed", 1.6], ["dell", "n40", 1.6], ["g_in", "key", 1.8], ["g_in", "file", 1.7], ["boyd", "file", 1.8], ["plate", "stand", 1.5], ["ines", "box12", 1.7], ["box12", "ines", 1.7], ["ines2", "grate", 1.8], ["grate", "dell2", 1.6], ["pipe", "sump", 1.5], ["sump", "ledge", 1.6], ["out", "ledge", 2.0], ["cot", "n38", 1.5]]:
		var a: Vector3 = main.level.mark("pen_" + q[0]); var b: Vector3 = main.level.mark("pen_" + q[1]); a.y = q[2] if a.y < 2 else a.y + 1.6; b.y = 1.2 if b.y < 2 else b.y; if q[0] == "out": b += Vector3(-2, 0, -5)
		p.global_position = main.level.mark("pen_" + q[0]); p.zone = main.level.zone_at(p.global_position); p.cam.fov = 75; p.cam.look_at_from_position(a, b); main.level.follow(a); await secs(.35); p.cam.look_at_from_position(a, b); await shot(q[0] + "_" + q[1]); print(q[0], " ", p.zone, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	finish()
