extends Node
## Character sheets. godot res://series/shots/sheet.tscn -- out.png hollis|hal|wireman|lineman
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var who := a[1]; var S := SubViewport.new(); S.size = Vector2i(1200, 640) if a.size() < 3 else Vector2i(700, 700); S.own_world_3d = true; S.positional_shadow_atlas_size = 4096; S.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(S); var w := Node3D.new(); S.add_child(w)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("#2a2420"); w.add_child(env); var c := Camera3D.new(); w.add_child(c); c.fov = 26; var W := []
	var fl := MeshInstance3D.new(); fl.mesh = PlaneMesh.new(); (fl.mesh as PlaneMesh).size = Vector2(20, 20); var fm := StandardMaterial3D.new(); fm.albedo_color = Color("#4a4038"); fl.material_override = fm; w.add_child(fl)
	var yaws := [200, 90, 0, 160] if a.size() < 3 else [int(a[3]) if a.size() > 3 else 195]
	for i in yaws.size():
		var m: Actor3 = Actor3.new({}, Wireman.new()) if who == "wireman" else Actor3.new({hollis = Cast70.hollis(), hal = Cast70.hal(), lineman = Cast70.lineman()}[who]); w.add_child(m); var x := (i - (yaws.size() - 1) / 2.0) * (1.5 if who == "wireman" else 1.0); m.position.x = x; m.rotation_degrees.y = yaws[i]; W.append(m)
		var hip := m.J[0]; if who == "wireman": m.pose({hips = hip, spine = Vector3(6, 0, 0), chest = Vector3(8, 0, 0), neck = Vector3(4, 0, 0), head = Vector3(-10, 0, 0)})
		else: m.pose({hips = hip})
	var H: float = W[0].J[4].y; Cine.ambient(Vector3(.16, .15, .18)); Cine.spot(w, Vector3(-3, 4, 5), Vector3(0, 1, 0), "#ffd8a8", 7, 14, 40); Cine.spot(w, Vector3(4, 3, -4), Vector3(0, 1.2, 0), "#90b8ff", 6, 14, 45); Cine.omni(w, Vector3(2, 1, 4), "#a8c0b0", 1.2, 8, false)
	c.position = Vector3(0, H * .62, 8.6 if who == "wireman" else 6); c.look_at(Vector3(0, H * .58, 0)); if a.size() > 2: c.position = Vector3(0, H + .12, 1.9 if who == "wireman" else 1.5); c.look_at(Vector3(0, H + .08, 0))
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; S.get_texture().get_image().save_png(a[0]); print("tris ", W[0].mi.mesh.surface_get_array_len(0) / 3, " H ", H); get_tree().quit()
