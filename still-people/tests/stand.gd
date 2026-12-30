extends Node3D
## What a mask stand and a dressmaker's dummy really show, three masks each. stand.tscn <dir>
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var c := Camera3D.new(); add_child(c); c.fov = 40; var P: Dictionary = Recipe.presets(); var i := 0
	for k: String in ["Low Star", "Second Shift", "Visitor"]:
		var st := Dyn.new("mask_stand" if "mask_stand" in Den.DECOR.values().map(func(q: Dictionary) -> String: return q.m) else str(Den.DECOR.values().filter(func(q: Dictionary) -> bool: return q.get("use", "") == "mask")[0].m)); add_child(st); st.position.x = i * 1.2
		var m := CharacterModel.new(); m.external_light = true; add_child(m); m.set_recipe(Recipe.just_mask(P[k])); m.position = Vector3(i * 1.2, -.95, 0); m.set_process(false); m.apply_light([Vector3(2, 3, -5), Vector3(-3, 2, -4), Vector3.ZERO, Vector3.ZERO], [Vector3.ONE * 2.5, Vector3.ONE * 1.2, Vector3.ZERO, Vector3.ZERO], Vector3.ONE * .5); i += 1
	c.look_at_from_position(Vector3(.4, 1.1, -3.6), Vector3(1.2, .55, 0)); for q in 10: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(a[0] + "/stand.png"); print("DONE"); get_tree().quit()
