extends Node3D
## Contact sheet of world props: shelf <folder> <first> <count>
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var names := "toilet tub vanity grand_clock fireplace piano rocker porch_swing grill veg_bed bean_poles pumpkin jack wheelbarrow swing_set doghouse woodpile bench picnic dining chandelier mirror_tall mannequin sewing easel toy_shelf bunk china flower_pot hang_basket plant trunk organ_tv ice_machine stone_post bicycle rake".split(" "); LightField.clear(); LightField.ambient["out"] = Color(.35, .33, .4); LightField.sun_dir = Vector3(-.5, .7, -.6).normalized(); LightField.sun_col = Color(.8, .7, .6); var k := Kit.new("out")
	for i in names.size(): var x := (i % 8) * 3.2; var z := (i / 8) * 3.6; k.prop(names[i], Vector3(x, 2.4 if names[i] in ["chandelier", "hang_basket"] else 0.0, z), 25)
	k.grid(Vector3(-3, 0, -3), Vector3(30, 0, 0), Vector3(0, 0, 24), Vector3.UP, "lawn", Color.WHITE); add_child(k); k.bake(); k.commit(); var c := Camera3D.new(); add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 19; c.position = Vector3(11, 16, -14); c.look_at(Vector3(11, .6, 7)); c.make_current()
	for i in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(a[0] + "/shelf.png"); get_tree().quit()
