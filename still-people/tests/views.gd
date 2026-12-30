extends "res://tests/story.gd"
## The same cameras every time, so one town can be laid beside another. views.tscn <dir> <hour> [map]
## Prints what each view costs and how many people can be seen in it. "map" draws the whole town from above instead.
const CAMS := {alder_w = [-52, 1.7, 1, -20, 1.5, -3], alder_mid = [0, 1.7, 1, -30, 1.5, -3], alder_e = [50, 1.7, 0, 10, 1.5, -3], jubilee = [44, 2, 1, 76, 3, 0], orchard_w = [-52, 1.7, 56, -10, 1.5, 56], orchard_e = [48, 1.7, 56, 0, 1.5, 56], orchard_mid = [0, 1.7, 56, 40, 2, 60], air = [0, 40, 118, 0, 0, 30], commons = [-30, 1.7, 88, -8, 1.5, 76], channel = [48, 1.7, -40, 74, 2, -58], outskirts = [-80, 1.7, 0, -118, 3, -10]}
func start(h: float) -> void:
	await boot(); ui = main.ui; ui.auto = true; Game.slot = 1; Game.erase(1); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Second Shift"]; await main.new_game(); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}
	for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.hour = h; st.go("free"); await secs(.5); ui.hud.visible = false; p.visible = false; p.cam_free = true
func seen(from: Vector3) -> int:
	var k := 0; for n: Node in get_tree().get_nodes_in_group("res") + get_tree().get_nodes_in_group("foe"): if n is NPC and n.zone == "out" and n.global_position.distance_to(from) < 60 and p.cam.is_position_in_frustum(n.global_position + Vector3.UP): k += 1
	return k
func _ready() -> void:
	args = OS.get_cmdline_user_args(); await start(float(args[1])); var l: Level = main.level
	if args.size() > 2:
		RenderingServer.global_shader_parameter_set("sp_fog", Vector4(.4, .4, .4, 9000)); for k: Kit in l.kits.values(): k.mi.visibility_range_end = 0
		p.cam.projection = Camera3D.PROJECTION_ORTHOGONAL; p.cam.far = 400; var X := [-150.0, 150.0, -114.0, 126.0]; p.cam.size = X[3] - X[2]; p.cam.global_position = Vector3((X[0] + X[1]) / 2, 150, (X[2] + X[3]) / 2); p.cam.global_rotation = Vector3(-PI / 2, 0, 0); l.sky.visible = false; await secs(.3); await shot("map"); finish(); return
	for n: String in CAMS:
		var q: Array = CAMS[n]; p.place(Vector3(q[0], .1, q[2]), 0); p.cam.fov = 68; p.cam.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5])); await secs(4.0); p.cam.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[4], q[5])); await shot(n)
		print("VIEW %-12s draws %4d  triangles %6d  people %d" % [n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), seen(p.cam.global_position)])
	finish()
