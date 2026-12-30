extends Node3D
# What stands at a named place: nav_probe.tscn -- mark [mark ...] prints every solid within half a metre of it.
func _ready() -> void:
	var l := Level.new(); add_child(l); l.build(); for i in 3: await get_tree().physics_frame
	var map := get_world_3d().navigation_map
	for id: String in OS.get_cmdline_user_args():
		var c := l.mark(id) if l.marks.has(id) else str_to_var("Vector3(%s)" % id) as Vector3; var q := PhysicsShapeQueryParameters3D.new(); var s := BoxShape3D.new(); s.size = Vector3(1, 1.4, 1); q.shape = s; q.transform = Transform3D(Basis.IDENTITY, c + Vector3.UP * .8); q.collision_mask = 1; var o := []
		for h in get_world_3d().direct_space_state.intersect_shape(q): var S: CollisionShape3D = (h.collider as CollisionObject3D).shape_owner_get_owner((h.collider as CollisionObject3D).shape_find_owner(h.shape)); o.append([(h.collider as Node).get_parent().name, S.shape.size if S.shape is BoxShape3D else S.shape.get_class(), S.global_position.snappedf(.01)])
		print(id, " ", c, " mesh ", NavigationServer3D.map_get_closest_point(map, c), " ", o)
	get_tree().quit()
