extends SceneTree
## Compile every series script and leave. godot --headless --path . -s series/tools/check.gd
func _init() -> void:
	for d in ["lib", "shots"]:
		for f in DirAccess.get_files_at("res://series/" + d): if f.ends_with(".gd"): var s := load("res://series/%s/%s" % [d, f]) as GDScript; if s == null or not s.can_instantiate(): print("BAD ", f)
	quit()
