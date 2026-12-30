extends "res://tests/views.gd"
## What is under, over and around a named place. probe.tscn <dir> <mark> ...
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(11.0); var sp := p.get_world_3d().direct_space_state
	for m: String in args.slice(1):
		var c = main.level.mark(m); var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3.UP * 1.9, c + Vector3.DOWN * 2, 1)); print("PROBE %s at %s floor %s" % [m, c.snappedf(.01), h.get("position", "none")])
		for y: float in [.35, .9]:
			var o := ""; for k in 12: var v := Vector3(sin(k * TAU / 12), 0, cos(k * TAU / 12)); var q := sp.intersect_ray(PhysicsRayQueryParameters3D.create(c + Vector3.UP * y, c + Vector3.UP * y + v * 3.0, 1)); o += "%.1f " % (c + Vector3.UP * y).distance_to(q.position) if q.size() else "-- "
			print("   y %.2f clear %s" % [y, o])
		if DisplayServer.get_name() != "headless": p.cam.fov = 80; p.place(c, 0); main.level.follow(c); for k in 4: p.cam.look_at_from_position(c + Vector3.UP * 1.5, c + Vector3.UP * 1.1 + Vector3(sin(k * PI / 2), 0, cos(k * PI / 2))); await secs(.4); p.cam.look_at_from_position(c + Vector3.UP * 1.5, c + Vector3.UP * 1.1 + Vector3(sin(k * PI / 2), 0, cos(k * PI / 2))); await shot("%s_%d" % [m, k])
	finish()
