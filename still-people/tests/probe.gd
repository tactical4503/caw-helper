extends Node3D
func _ready() -> void:
	var l := Level.new(); add_child(l); l.build(); for i in 4: await get_tree().physics_frame
	var sp := get_world_3d().direct_space_state
	for i in 14:
		var z := 67.8 + i * .2; var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(-20.1, 2.0, z), Vector3(-20.1, -3, z), 1)); print("z %.2f floor %s" % [z, r.get("position", "none")])
	var q := PhysicsRayQueryParameters3D.create(Vector3(-20.1, 1.2, 67), Vector3(-20.1, 1.2, 74), 1); print("through door hits ", sp.intersect_ray(q).get("position"))
	print("kid bodies ", l.kits["k_c1"].body.get_child_count(), " parent ", l.kits["k_c1"].body.get_parent()); get_tree().quit()
