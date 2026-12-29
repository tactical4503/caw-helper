extends Harness
## The approved human faces are frozen. This compares every face part, at rest and at both slider ends, with the record in tests/faces.json.
## Only run with "record" after the owner has approved a change to the faces.
func h(r: Dictionary) -> String:
	var m := CharacterModel.new(); add_child(m); m.set_recipe(Recipe.sanitize(r)); var a := m.mi.mesh.surface_get_arrays(0); var V: PackedVector3Array = a[0]; var B: PackedInt32Array = a[Mesh.ARRAY_BONES]; var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var o := m.joints[BodyBuilder.HEAD]; var t := PackedStringArray(); var per := B.size() / V.size()
	for i in V.size(): if B[i * per] in [BodyBuilder.HEAD, BodyBuilder.JAW]: t.append("%.4f %.4f %.4f %.4f %.4f" % [V[i].x - o.x, V[i].y - o.y, V[i].z - o.z, U[i].x, U[i].y])
	m.free(); return "%d:%s" % [t.size(), "\n".join(t).md5_text()]
func _ready() -> void:
	await boot(); var out := {}; var base := Recipe.blank()
	for e: String in Recipe.EYES: var r := base.duplicate(true); r.face.eye_l = e; r.face.eye_r = e; out["eye " + e] = h(r)
	for e: String in Recipe.MOUTHS: var r := base.duplicate(true); r.face.mouth = e; out["mouth " + e] = h(r)
	for s: String in Recipe.SKINS: var r := base.duplicate(true); r.skin = s; out["skin " + s] = h(r)
	for k: String in Recipe.FACE: for x: float in [-1.0, 1.0]: var r := base.duplicate(true); r.face[k] = x; out["%s %d" % [k, x]] = h(r)
	for k: String in Recipe.presets():
		var r: Dictionary = Recipe.presets()[k]; r = r.duplicate(true); for s: String in Recipe.MASK_SLOTS + ["hat"]: r.slots.erase(s)
		out["preset " + k] = h(r)
	var T := DirAccess.open("res://assets/tex"); for f: String in T.get_files(): if not f.ends_with(".import") and ("skin" in f or "face" in f or "eye" in f or "mouth" in f or "actor" in f): out["file " + f] = FileAccess.get_md5("res://assets/tex/" + f)
	if args.size() > 1 and args[1] == "record": var w := FileAccess.open("res://tests/faces.json", FileAccess.WRITE); w.store_string(JSON.stringify(out, "\t")); w.close(); print("recorded ", out.size())
	var was: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/faces.json")); var bad := []; for k: String in was: if out.get(k) != was[k]: bad.append(k)
	ok(bad.is_empty(), "%d approved face parts unchanged %s" % [was.size(), bad]); finish()
