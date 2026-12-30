extends "res://tests/views.gd"
## Stands in every upstairs room and flat and takes a picture. rooms.tscn <dir> [which address prefix]
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(19.0); var L: Level = main.level; var Z := L.indoors.keys().filter(func(z: String) -> bool: return args.size() < 2 or Array(args.slice(1)).any(func(a: String) -> bool: return z.begins_with(a)))
	for z: String in Z:
		var r: Array = L.rects.filter(func(q: Array) -> bool: return q[0] == z)[0]; var T: Transform3D = (r[8] as Transform3D).affine_inverse(); var a := T * Vector3(r[1] + .25, r[5] + 2.2, r[3] + .25); var b := T * Vector3(r[2] - .4, r[5] + .4, r[4] - .4)
		p.place(L.marks[z][0] + Vector3.UP * .05, 0); L.follow(p.global_position); await secs(.8); p.cam.fov = 80; p.cam.look_at_from_position(a, b); await shot(z); print("ROOM %s draws %d" % [z, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	finish()
