extends Harness
## People near and far, side by side: whole bodies above, the across-the-road ones below. lod.tscn <dir>
func _ready() -> void:
	args = OS.get_cmdline_user_args(); dir = args[0]; var root := Node3D.new(); add_child(root); var cam := Camera3D.new(); root.add_child(cam); cam.position = Vector3(0, 1.1, 8); cam.fov = 40; var i := 0; var us := 0; var V := [0, 0, 0, 0]
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("#707884"); root.add_child(env)
	for id: String in Locals.all().keys().slice(0, 7): for far in 2:
		var m := CharacterModel.new(); root.add_child(m); m.external_light = true; m.rim = .9; var u := Time.get_ticks_usec(); m.set_recipe(Locals.recipe(id)); us += Time.get_ticks_usec() - u; m.position = Vector3((i % 7) * 1.15 - 3.45, 1.2 if far == 0 else -.9, 0); m.apply_light([Vector3(2, 3, 5), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO], [Vector3.ONE * .2, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO], Vector3.ONE * .5)
		m.distant(far == 1); var A := (m.mi.mesh as ArrayMesh).surface_get_arrays(0); V[far * 2] += A[0].size(); V[far * 2 + 1] += (A[Mesh.ARRAY_INDEX].size() if A[Mesh.ARRAY_INDEX] else A[0].size()) / 3; if far: i += 1
	await secs(1); await shot("lod"); print("near points ", V[0] / 7, " tris ", V[1] / 7, "   far points ", V[2] / 7, " tris ", V[3] / 7, "   sewing ms each ", us / 14000.0); get_tree().quit()
