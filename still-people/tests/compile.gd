extends Node
func _ready() -> void:
	var bad := 0; var n := 0
	for f in _scan("res://scripts") + _scan("res://tests"):
		n += 1; var s: GDScript = load(f)
		if s == null or not s.can_instantiate(): bad += 1; print("ERROR failed ", f)
	print("OK ", n - bad, "/", n, " scripts compile"); get_tree().quit(1 if bad else 0)
func _scan(d: String) -> Array:
	var o := []; for f in DirAccess.get_files_at(d): if f.ends_with(".gd"): o.append(d + "/" + f)
	for x in DirAccess.get_directories_at(d): o.append_array(_scan(d + "/" + x))
	return o
