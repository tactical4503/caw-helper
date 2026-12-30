class_name Flare
extends Node3D
## A burning flare: bright enough to read by, and the altered keep out of it.
var t := 9.0; var owner_p: Player; var m := MeshInstance3D.new()
func _ready() -> void:
	var q := BoxMesh.new(); q.size = Vector3(.05, .16, .05); m.mesh = q; m.material_override = Fx._mat("#ff7040"); add_child(m)
func _physics_process(d: float) -> void:
	t -= d; m.scale = Vector3.ONE * (1.0 + .5 * absf(sin(t * 31))); if int(t * 8) != int((t + d) * 8): Fx.burst(get_parent(), global_position + Vector3.UP * .1, "#ff8050", 2)
	for f: NPC in get_tree().get_nodes_in_group("foe"):
		var v := f.global_position - global_position; v.y = 0
		if f.dead or f.kind == "alma" or v.length() > 3.2 or not Recipe.has_mask(f.model.recipe): continue
		f.velocity += v.normalized() * 34 * d; f.susp = minf(f.susp, .8)
	if t <= 0: queue_free()
