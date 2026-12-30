extends "res://tests/views.gd"
## Goes for a walk with the camera on: a picture every few seconds, behind the player, of whatever is there. stroll.tscn <dir> <hour> <pictures> [from mark] [to mark] ...
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(float(args[1])); var C: Crowd = st.town.crowd; p.visible = true; p.cam_free = false; p.max_hp = 9999; p.hp = 9999
	while not C.ready_: await get_tree().process_frame
	C.settle(); var T: PackedStringArray = args.slice(3); var L: Level = main.level; p.place(L.mark(T[0]) + Vector3.UP * .05, 0); C.settle(); var ti := 0; var way := PackedVector3Array(); var k := 0; var n := 0; var t := 0.0; RenderingServer.render_loop_enabled = false # needs --fixed-fps; no GPU particles in the game
	while n < int(args[2]):
		if k >= way.size():
			ti += 1; if ti >= T.size(): break
			way = C.W.route(p.global_position, L.mark(T[ti])); k = 1
		else:
			var v := way[k] - p.global_position; v.y = 0; if v.length() < .8: k += 1
			else: var y := atan2(-v.x, -v.z); p.yaw = lerp_angle(p.yaw, y, .08); p.bot = {stick = Vector2(0, -1).rotated(p.yaw - y)}
		await get_tree().physics_frame; t += 1.0 / 60; if t < 6.0: continue
		t = 0; RenderingServer.render_loop_enabled = true; for i in 5: await get_tree().process_frame
		await shot("%02d" % n); n += 1; RenderingServer.render_loop_enabled = false
	RenderingServer.render_loop_enabled = true; finish()
