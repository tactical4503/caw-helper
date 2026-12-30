class_name WalkMap
extends Resource
## The town's footways, worked out beforehand by tools/bake_nav.gd so that nobody waits for them.
@export var at := PackedVector3Array(); @export var weight := PackedFloat32Array(); @export var joins := PackedInt32Array()
