class_name Newsroom
extends Node3D
## WTS, Studio A. One set, one desk, one logo, from the approved reference. Every broadcast is shot here. He faces -z; the camera sits at -z.
var rings: Array[Node3D] = []; var logo := Node3D.new(); var title: Node3D; const FONT := preload("res://assets/fonts/barlow-semi-condensed-latin-600-normal.woff2")
static func mat(c: String) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = Color(c); m.roughness = .7; return m
static func words(s: String, size: float, deep: float, c: String) -> MeshInstance3D: # cut letters, facing the camera
	var n := MeshInstance3D.new(); var t := TextMesh.new(); t.font = FONT; t.text = s; t.font_size = 64; t.pixel_size = size / 64.0; t.depth = deep; t.curve_step = 4.0; n.mesh = t; n.material_override = mat(c); n.rotation.y = PI; return n
func box(c: Vector3, s: Vector3, col: String) -> MeshInstance3D: var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = s; n.mesh = b; n.material_override = mat(col); n.position = c; add_child(n); return n
func _init() -> void:
	box(Vector3(0, 1.6, 1.10), Vector3(2.9, 3.4, .1), "#0c4656"); for i in 4: box(Vector3(0, .60 - i * .068, 1.03), Vector3(2.7, .062, .03), ["#efe6d2", "#dcb878", "#dc6c30", "#a83414"][i])
	House9.piece(self, func(k: Kit) -> void:
		for s: float in [-1.0, 1.0]:
			for i in 7: k.block(Vector3(s * (1.34 + i * .15), 1.6, .98 - .02 * float(i % 2)), Vector3(.142, 3.4, .10), "wood_dark", Color("#ffd0a0"), .8, false)
		k.block(Vector3(0, .62, -.50), Vector3(3.2, .07, .62), "wood_dark", Color("#ffcca0"), .7, false); k.block(Vector3(0, .30, -.76), Vector3(3.1, .58, .05), "wood_dark", Color("#f0b080"), .7, false), .35)
	box(Vector3(.27, .658, -.60), Vector3(.24, .004, .30), "#f0e8d4").rotation.y = .05; box(Vector3(.29, .662, -.585), Vector3(.235, .004, .29), "#f6eedc").rotation.y = -.06
	for q: Array in [[Vector3(-.10, .672, -.58), .058, .058, .03, "#1c181c"], [Vector3(-.075, .80, -.565), .009, .009, .26, "#a8a098"], [Vector3(-.045, .945, -.555), .033, .036, .10, "#201c20"]]:
		var n := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = q[1]; c.bottom_radius = q[2]; c.height = q[3]; c.radial_segments = 9; c.rings = 1; n.mesh = c; n.material_override = mat(q[4]); n.position = q[0]; if q[3] > .05: n.rotation.z = -.24 if q[3] > .2 else .5
		add_child(n)
	add_child(logo); logo.position = Vector3(-.55, 1.36, 1.03); for i in 4:
		var n := Node3D.new(); var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = [.325, .295, .265, .24][i]; c.bottom_radius = c.top_radius; c.height = .03; c.radial_segments = 28; c.rings = 1; m.mesh = c; m.rotation.x = PI / 2; m.material_override = mat(["#e8b878", "#b84c1c", "#f0e8d6", "#0f5c6c"][i]); n.position.z = -.016 * i; n.add_child(m); logo.add_child(n); rings.append(n)
	var w := words("WTS", .23, .03, "#f6efe0"); w.position = Vector3(0, 0, -.085); logo.add_child(w); rings.append(w); title = words("THE  WELLER  REPORT", .085, .012, "#efe6d2"); title.position = Vector3(-.57, .925, 1.03); add_child(title)
