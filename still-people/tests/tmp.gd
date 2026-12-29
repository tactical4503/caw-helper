extends Node
func _ready() -> void:
	print(Lib.mesh_names("").filter(func(k): return not k.begins_with("gear/"))); print(Lib.mesh_names("gear/w_"), Lib.mesh_names("gear/acc")); for id in ["acc_ticketroll", "tape_deck", "parcel", "w_folding2", "w_shears", "w_fork", "ball", "w_wrench", "w_pin", "bus"]: var m := Dyn.make(id); print(id, " ", m.get_aabb().size)
	get_tree().quit()
