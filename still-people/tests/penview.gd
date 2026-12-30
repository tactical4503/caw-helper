extends "res://tests/doors.gd"
## pictures of Weller County Correctional, room by room. penview.tscn <dir>
func _ready() -> void:
	await start(2.0); ui.hud.visible = false; main.level.set_time("night"); p.place(main.level.mark("pen_mid") + Vector3.UP * .1, 0); p.cam_free = true; await secs(1.0); p.visible = false
	for q: Array in [["west", "mid", 2.2], ["mid", "west", 2.2], ["cell", "bed", 1.6], ["dell", "n40", 1.6], ["g_in", "key", 1.8], ["g_in", "file", 1.7], ["boyd", "file", 1.8], ["plate", "stand", 1.5], ["ines", "box12", 1.7], ["box12", "ines", 1.7], ["ines2", "grate", 1.8], ["grate", "dell2", 1.6], ["pipe", "sump", 1.5], ["sump", "ledge", 1.6], ["out", "ledge", 2.0], ["cot", "n38", 1.5]]:
		var a: Vector3 = main.level.mark("pen_" + q[0]); var b: Vector3 = main.level.mark("pen_" + q[1]); a.y = q[2] if a.y < 2 else a.y + 1.6; b.y = 1.2 if b.y < 2 else b.y; if q[0] == "out": b += Vector3(-2, 0, -5)
		p.global_position = main.level.mark("pen_" + q[0]); p.zone = main.level.zone_at(p.global_position); p.cam.fov = 75; p.cam.look_at_from_position(a, b); main.level.follow(a); await secs(.35); p.cam.look_at_from_position(a, b); await shot(q[0] + "_" + q[1]); print(q[0], " ", p.zone, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	finish()
