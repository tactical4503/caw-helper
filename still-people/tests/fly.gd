extends Node3D
# screenshots of the level: out_dir group
const V := {
	street = [[-56, 2.2, 3, -20, 1.5, -4], [-46, 1.7, -2, -46, 2.2, -10], [-26, 1.7, 1, -26, 1.6, -12], [-6, 1.7, 2, -6, 2, -12], [40, 3, 3, 0, 1, -6], [56, 1.7, 0, 78, 3, 0], [16, 1.7, 2, 16, 1.6, -12], [-15, 1.7, 0, -15, 1.5, 12], [70, 2, -24, 100, 1, -14]],
	rooms = [[-42, 1.8, -9.8, -49, 1.0, -14], [-41.8, 1.8, -15, -48, 1, -18], [-25.4, 1.7, -15.6, -32, .8, -11.8], [-20, 1.7, -15.8, -23, .9, -11.5], [-32, 1.7, -16.9, -20, 1.3, -16.9], [-28, 1.7, -18, -32, .8, -21], [9.8, 1.7, -15.8, 16, .9, -11.3], [-6.2, 1.8, -11.4, -6, 1.0, -17], [-5, 3.2, -17.4, -12, 2.2, -20.6]],
	split = [[-8, 3.1, -16.6, -12, 2.2, -11.6], [-5, .6, -17.5, -12, -.6, -20.6], [-8, .6, -16.5, -12, -.6, -11.5], [.2, 1.7, -16.6, -4, .6, -12], [-23.6, 1.7, -20.6, -20, .8, -18], [-32, 1.7, -20.5, -26, .8, -18], [5, 6, -34, 0, 0, -20], [-60, 30, -45, 0, 0, -10], [50, 24, 24, 90, 0, -4]],
	jub = [[76.6, 1.8, -4.4, 80, 1.2, 4], [81.6, 1.8, 5.6, 77, 1, 12], [81.6, 1.8, -5.6, 77, 1, -12], [82.6, 1.9, 2.5, 100, 1.4, -1], [103, 2, 7, 84, 1.4, -3], [82.8, 1.8, -8.6, 91, 1.2, -12], [92.6, 1.8, -8.6, 104, 1.0, -12.6], [107.2, 1.8, -7, 107, 1.0, 12], [82.8, 1.8, 8.6, 88.6, 1, 12]]}
func _ready() -> void: _go()
func _go() -> void:
	var a := OS.get_cmdline_user_args(); get_window().size = Vector2i(640, 360); var t := Time.get_ticks_msec(); var l := Level.new(); add_child(l); l.build(); print("build ms ", Time.get_ticks_msec() - t); if a.size() > 2: l.set_time(a[2])
	var cam := Camera3D.new(); cam.fov = 68; cam.near = .08; cam.far = 300; add_child(cam); var tr := 0; for k: Kit in l.kits.values(): tr += k.tris
	print("world tris ", tr, " kits ", l.kits.size()); var i := 0
	for q: Array in V[a[1]]:
		cam.position = Vector3(q[0], q[1], q[2]); cam.look_at(Vector3(q[3], q[4], q[5])); l.follow(cam.position); var m := CharacterModel.new(); m.set_recipe(Recipe.presets().values()[i % 8]); add_child(m); var f := -cam.basis.z; f.y = 0; m.position = cam.position + f.normalized() * 3.2 + cam.basis.x * .9; m.position.y = maxf(q[1] - 1.7, -1.2); m.zone = l.zone_at(m.position + Vector3.UP); m.rotation.y = i; if q[1] > 4: m.visible = false
		for n in 4: await get_tree().process_frame
		var im := get_viewport().get_texture().get_image(); im.save_png("%s/%s_%d.png" % [a[0], a[1], i]); if i == 4: print("draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " prims ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		m.queue_free(); i += 1
	get_tree().quit()
