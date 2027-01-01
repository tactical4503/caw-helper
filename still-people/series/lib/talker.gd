class_name Talker
extends Actor3
## An actor whose mouth and eyelids are their own pieces. Call face() after pose().
var who: Person; var mouth := MeshInstance3D.new(); var lids := MeshInstance3D.new(); var specs := MeshInstance3D.new()
func _init(p: Person) -> void:
	who = p; super._init(p); for q: Array in [[mouth, p.mouth_mesh], [lids, p.lid_mesh], [specs, p.glasses_mesh]]:
		var m: MeshInstance3D = q[0]; if q[1] == null: continue
		m.mesh = q[1]; m.material_override = mat; add_child(m)
func face(open := 0.0, shut := false) -> void:
	var H := G[4] * Transform3D(Basis.IDENTITY, who.head_c - J[4]); mouth.visible = open > .06; mouth.transform = H * Transform3D(Basis.IDENTITY.scaled(Vector3(1.0 - .22 * open, maxf(open * 1.15, .001), 1)), who.face_at(0, -.072, .010)); lids.visible = shut; lids.transform = H; specs.transform = H
