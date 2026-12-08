extends SceneTree
## Loads main.tscn, lets it settle, then saves the gameplay view and a few
## survey views of the court, and prints frame time and render counts.
##   godot --path . --resolution 1280x720 -s tests/capture_scene.gd -- out_prefix
## Frame times measured under software rendering (llvmpipe) are not
## representative of real GPUs.

const VIEWS := [
	# name, camera position, look-at point (null = gameplay camera)
	["gameplay", null, null],
	["plaza_north", Vector3(0, 3.2, 24), Vector3(0, 6, -20)],
	["east_route", Vector3(8, 4.5, 14), Vector3(20, 3, -6)],
	["terrace", Vector3(-6, 9.5, -14), Vector3(6, 12, -36)],
	["overview", Vector3(-30, 22, 34), Vector3(2, 2, -10)],
	["marcus_front", Vector3(0.9, 1.6, 11.6), Vector3(0, 1.2, 14)],
	["marcus_back", Vector3(0.7, 1.5, 16.4), Vector3(0, 1.0, 14)],
	["dummy", Vector3(0.0, 1.4, 11.6), Vector3(1.6, 1.0, 9.2)],
]

var game: Node
var frame := 0
var view := 0
var prefix := "shots/tmp/scene"
var survey_cam: Camera3D
var times: Array[float] = []
var _last := 0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		prefix = args[0]
	game = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	_last = Time.get_ticks_usec()


func _process(_delta: float) -> bool:
	frame += 1
	var now := Time.get_ticks_usec()
	if frame > 30:
		times.append((now - _last) / 1000.0)
	_last = now
	if frame == 90:
		_shot()
	return view >= VIEWS.size()


func _shot() -> void:
	await RenderingServer.frame_post_draw
	while view < VIEWS.size():
		var v: Array = VIEWS[view]
		if v[1] != null:
			if survey_cam == null:
				survey_cam = Camera3D.new()
				survey_cam.fov = 60.0
				survey_cam.far = 900.0
				root.add_child(survey_cam)
			survey_cam.global_position = v[1]
			survey_cam.look_at(v[2], Vector3.UP)
			survey_cam.make_current()
			var hud := game.get("hud") as CanvasLayer
			if hud != null:
				hud.visible = false
			for i in 4:
				await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		var path := "%s_%s.png" % [prefix, v[0]]
		img.save_png(path)
		if v[1] == null:
			var hud0: Variant = game.get("hud")
			if hud0 != null:
				(hud0.portrait_vp as SubViewport).get_texture().get_image().save_png("%s_portrait.png" % prefix)
			times.sort()
			var med := times[times.size() / 2] if times.size() > 0 else 0.0
			print("STATS frames=%d median_frame_ms=%.1f draw_calls=%d objects=%d primitives=%d" % [
				times.size(), med,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
		print("saved ", path)
		view += 1
