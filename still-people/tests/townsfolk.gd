extends Node3D
## Everybody who lives here, side by side, then everything they do with their hands. townsfolk.tscn <dir>
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var c := Camera3D.new(); add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; var i := 0; var t := Time.get_ticks_msec(); var tris := 0
	for q: Array in Locals.P: var m := _one(q[0], Vector3((i % 18) * .95, -(i / 18) * 2.15, 0)); tris += m.tris; i += 1
	print("%d people in %d ms, %d triangles each on average" % [i, Time.get_ticks_msec() - t, tris / i])
	c.size = 11.0; c.look_at_from_position(Vector3(8.1, -3.3, -20), Vector3(8.1, -3.3, 0)); await _snap(a[0], "folk")
	for n in get_children(): if n is CharacterModel: n.queue_free()
	i = 0
	for q: Array in [["walt", "wash", "w_cloth"], ["peg", "garden", ""], ["irma", "water", "w_can"], ["yuri", "sweep", "w_broom"], ["frank", "sweep", "w_rake"], ["renee", "", "w_bag"], ["shelly", "carry", "w_sack"], ["harold", "read", "w_post"], ["dale", "drink", "w_mug"], ["grant", "tend", "w_spat"], ["mort", "read", "w_news"], ["marcus", "hoop", "w_hoopball"], ["samuel", "", "w_case"], ["ramon", "carry", "w_box"], ["meilin", "read", "w_book"], ["bo", "dance", ""], ["tobi", "cheer", ""], ["clyde", "peer", "w_torch"], ["ada", "wave", ""], ["gil", "row", ""]]:
		var m := _one(q[0], Vector3((i % 10) * 1.3, -(i / 10) * 2.3, 0)); m.rotation.y = .6 if i % 2 else -.6
		if q[2] != "": m.set_held(q[2])
		if q[1] == "carry": m.play("carry")
		elif q[1] == "wave": m.play("wave")
		else: m.set_base(q[1])
		i += 1
	c.size = 5.2; c.look_at_from_position(Vector3(5.8, -.2, -20), Vector3(5.8, -.2, 0)); for k in 24: await get_tree().process_frame
	await _snap(a[0], "doing"); print("DONE"); get_tree().quit()
func _one(id: String, p: Vector3) -> CharacterModel:
	var m := CharacterModel.new(); m.external_light = true; add_child(m); m.set_recipe(Locals.recipe(id)); m.position = p; m.sh.visible = false; m.apply_light([p + Vector3(2, 3, -5), p + Vector3(-3, 2, -4), Vector3.ZERO, Vector3.ZERO], [Vector3.ONE * 2.5, Vector3.ONE * 1.2, Vector3.ZERO, Vector3.ZERO], Vector3.ONE * .5); return m
func _snap(d: String, n: String) -> void:
	for q in 10: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [d, n])
