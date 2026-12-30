extends Node3D
## One person on every kind of seat and bed, seen from the front left. seats.tscn <dir>
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); LightField.default_amb = Color(.6, .58, .6); var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color("#3a3040"); add_child(we)
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 60; var i := 0; var fl: float = 0.0
	for k: String in ["chair", "armchair", "sofa", "rocker", "stool", "bed", "bunk"]:
		var d := Dyn.new(k); add_child(d); d.position = Vector3(i * 4.0, 0, 0); var m := CharacterModel.new(); add_child(m); m.set_recipe(Cast.get_("finch" if i % 2 else "ray"))
		if k in ["bed", "bunk"]:
			for s: float in [-.33, .33]:
				if s > 0: m = CharacterModel.new(); add_child(m); m.set_recipe(Cast.get_("nadine"))
				NPC.lie(m, 0.0, k == "bunk", s); m.position += d.position + Vector3(0, NPC.LIE_H, 0)
		else: m.rotation.y = NPC.SIT_YAW; m.position = d.position + Vector3(0, Home.SEAT_H.get(k, .42) - .44, 0) + NPC.sit_off(NPC.SIT_YAW); m.set_base("sit")
		for q in 30: await get_tree().process_frame
		c.look_at_from_position(d.position + Vector3(-1.0, 1.5, -1.9), d.position + Vector3(0, .6, 0)); for q in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%d_%s.png" % [a[0], i, k]); i += 1
	for k: String in ["ellery", "finch", "nadine", "yolanda", "bea", "mercy"]:
		for sp: float in [0.0, 1.4, 4.2]:
			var m := CharacterModel.new(); add_child(m); m.set_recipe(Cast.get_(k)); m.speed = sp; m.move = Vector2(0, sp); m.position = Vector3(i * 4.0, 0, 0); for q in 38: await get_tree().process_frame
			c.look_at_from_position(m.position + Vector3(-2.1, 1.3, -1.7), m.position + Vector3(0, .85, 0)); for q in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/w%02d_%s.png" % [a[0], i, k]); i += 1
	print("DONE %f" % fl); get_tree().quit()
