class_name Phone9
extends Node3D
## The kitchen telephone: cream, on the wall by the cellar door, on a cord long enough to reach the stove.
var recv := Node3D.new(); var cord := Wires.new(); const AT := Vector3(4.33, 1.42, -3.16)
func _init() -> void:
	House9.piece(self, func(k: Kit) -> void:
		k.block(AT + Vector3(-.035, 0, 0), Vector3(.07, .30, .17), "white", Color("#d8c8a0"), .5, false); k.block(AT + Vector3(-.075, .125, -.03), Vector3(.04, .03, .07), "white", Color("#c8b488"), .5, false)
		for i in 9: k.block(AT + Vector3(-.073, .04 - (i / 3) * .035, .015 + (i % 3) * .026), Vector3(.012, .022, .018), "white", Color("#4a4038"), .5, false))
	add_child(recv); var c := Kitchen9.plain("#e4d6b0", .5); Kitchen9.shape(recv, Kitchen9.bx(Vector3(.038, .17, .034)), c, Vector3.ZERO); for s: float in [-1.0, 1.0]: Kitchen9.shape(recv, Kitchen9.cyl(.030, .026, .040, 10), c, Vector3(0, s * .088, -.020), Vector3(PI / 2, 0, 0))
	cord.mat.set_shader_parameter("col", Color("#d0bc8c")); var r := Wires.Rope.new(); r.fray = false; r.rad = .0045; cord.R.append(r); add_child(cord); home()
func home() -> void: recv.global_transform = Transform3D(Basis(Vector3.UP, PI / 2), AT + Vector3(-.098, .02, -.045)) if recv.is_inside_tree() else Transform3D(Basis(Vector3.UP, PI / 2), AT + Vector3(-.098, .02, -.045))
func reach(t: float) -> void: # the cord hangs between the wall and wherever the receiver is
	var a := AT + Vector3(-.03, -.16, 0); var b := recv.position - recv.basis.y * .10; var d := Vector2(b.x - a.x, b.z - a.z).length(); var P := PackedVector3Array(); var n := 230; var b1 := b - Vector3(0, .55, 0); var x := (b - a).normalized().cross(Vector3.UP).normalized(); if d < .3: x = Vector3(0, 0, 1)
	var sag := maxf(.20, .62 - d * .10); for i in n: var u := i / (n - 1.0); var q := a * (1 - u) * (1 - u) * (1 - u) + (a - Vector3(0, sag * 1.5, 0)) * 3 * u * (1 - u) * (1 - u) + (b1 - Vector3(0, .15, 0)) * 3 * u * u * (1 - u) + b * u * u * u + x * .02 * sin(u * 5 + t); var w := u * TAU * 42; P.append(q + (x * cos(w) + Vector3.UP * sin(w)) * .014)
	cord.R[0].p = P
