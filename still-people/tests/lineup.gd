extends Node3D
## Contact sheets of the cast. args: outdir, then recipe ids.
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var ids: Array = Array(a.slice(1)) if a.size() > 1 else Folk.all().keys() + ["footman", "keeper", "guest1", "guest2", "guest3", "dolly"]; LightField.default_amb = Color(.45, .42, .46); var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color("#3a3040"); add_child(we)
	LightField.add(Vector3(-2, 3, 4), "#ffe0c0", 14, 1.2, ["out"]); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 2.7; add_child(c); c.current = true; var page := 0; Engine.physics_ticks_per_second = 30
	while page * 7 < ids.size():
		var M := []; for i in 7:
			var k := page * 7 + i; if k >= ids.size(): break
			var m := CharacterModel.new(); add_child(m); m.set_recipe(Cast.get_(ids[k])); m.position = Vector3((i - 3) * 1.1, 0, 0); m.rotation.y = PI - .25; M.append(m)
		c.position = Vector3(0, 1.12, 8); for i in 20: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/cast%d.png" % [a[0], page]); for m: Node in M: m.queue_free()
		page += 1
	get_tree().quit()
