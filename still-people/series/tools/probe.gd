extends Node
func _ready() -> void:
	for f in OS.get_cmdline_user_args(): var s = load(f); print(f, " ", s != null and s.can_instantiate())
	get_tree().quit()
