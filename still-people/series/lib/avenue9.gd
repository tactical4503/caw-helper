class_name Avenue9
extends Node3D
## Ashland Avenue at noon, rough. The road runs along x. Near kerb z 10.6, far kerb z 16.8. The view is up the road, towards -x.
var flag: MeshInstance3D; var spray := Wires.new(); var car: Node3D
func _init() -> void:
	House9.piece(self, func(k: Kit) -> void:
		k.grid(Vector3(-90, -.5, 10.6), Vector3(130, 0, 0), Vector3(0, 0, 6.2), Vector3.UP, "asphalt", Color("#c4bab4"), .3, 5); k.grid(Vector3(-90, -.44, 8.8), Vector3(130, 0, 0), Vector3(0, 0, 1.8), Vector3.UP, "sidewalk", Color("#e4d8c4"), .5, 5); k.grid(Vector3(-90, -.44, 16.8), Vector3(130, 0, 0), Vector3(0, 0, 1.8), Vector3.UP, "sidewalk", Color("#e4d8c4"), .5, 5)
		k.block(Vector3(-25, -.49, 10.6), Vector3(130, .12, .16), "concrete", Color("#e8e0d0"), .5, false); k.block(Vector3(-25, -.49, 16.8), Vector3(130, .12, .16), "concrete", Color("#e8e0d0"), .5, false)
		k.grid(Vector3(-90, -.45, 18.6), Vector3(130, 0, 0), Vector3(0, 0, 30), Vector3.UP, "lawn", Color("#c8d090"), .35, 6); k.grid(Vector3(-90, -.45, -20), Vector3(130, 0, 0), Vector3(0, 0, 28.8), Vector3.UP, "lawn", Color("#c8d090"), .35, 6)
		for i in 7: k.grid(Vector3(-3.6, -.492, 10.85 + i * .86), Vector3(2.6, 0, 0), Vector3(0, 0, .42), Vector3.UP, "white", Color("#a49e90"), .5, 1)
		var T := ["siding_blue", "siding_cream", "siding_ochre", "siding_blue", "siding_cream", "siding_ochre"]
		for i in 6:
			var x := -13.0 - i * 13.0; var L: String = T[i]; k.shell(x - 5, x + 5, 23, 30, -.45, 2.6, L, Color("#e8e4d4"), .5, []); k.gable(x - 5, x + 5, 23, 30, 2.6, 2.1, "shingle", Color("#a89484"), L, Color("#e8e4d4"), .6)
			for q: float in [-3.0, 2.8]: k.panel(Vector3(x + q, .6, 22.86), 1.7, 1.25, 0, "win_dark", Color("#c8d4dc"))
			k.panel(Vector3(x - .2, -.4, 22.86), .95, 2.1, 0, "door_green", Color("#e0d8c8")); k.shell(x - 5, x + 5, -1, 4.5, -.45, 2.6, T[(i + 2) % 6], Color("#e8e4d4"), .5, []); k.gable(x - 5, x + 5, -1, 4.5, 2.6, 2.1, "shingle", Color("#a89484"), "siding_cream", Color("#e8e4d4"), .6)
			k.prop("tree", Vector3(x + 6.5, -.45, 20.4), i * 50.0, {col = false}); k.prop("tree", Vector3(x + 5.0, -.45, 6.6), i * 70.0, {col = false}); k.prop("power_pole", Vector3(x + 4, -.45, 18.3), 0, {col = false}))
	car = Node3D.new(); add_child(car); House9.piece(car, func(k: Kit) -> void: k.prop("car", Vector3.ZERO, 0, {col = false, c = Color("#e8b070")}), .3)
	House9.piece(self, func(k: Kit) -> void: k.block(Vector3(-15, 1.9, 19.4), Vector3(.09, 4.8, .09), "white", Color("#d8d8d0"), .5, false))
	flag = MeshInstance3D.new(); add_child(flag); var fm := StandardMaterial3D.new(); fm.albedo_color = Color("#e07028"); fm.cull_mode = BaseMaterial3D.CULL_DISABLED; flag.material_override = fm
	add_child(spray); spray.mat.set_shader_parameter("col", Color("#e8f4f8")); spray.mat.set_shader_parameter("amb", Vector3(.8, .8, .85)); for i in 3: var r := Wires.Rope.new(); r.fray = false; r.rad = .035; spray.R.append(r)
func act(t: float) -> void: # only what is not alive: water and cloth
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := func(i: int, j: int) -> Vector3: var u := i / 8.0; return Vector3(-15 + u * 1.9, 4.1 - j * 1.15 - u * .12, 19.4 + sin(u * 7.0 - t * 6.5) * .22 * u)
	for i in 8: for q: Array in [[i, 0], [i + 1, 0], [i + 1, 1], [i, 0], [i + 1, 1], [i, 1]]: st.add_vertex(P.call(q[0], q[1]))
	st.generate_normals(); flag.mesh = st.commit()
	var a := sin(t * 1.5) * .8; for i in 3: var W := PackedVector3Array(); for j in 12: var u := j / 11.0; var b := a + (i - 1) * .16; W.append(Vector3(-11.0, -.38, 20.2) + Vector3(sin(b) * u * 2.6, 2.7 * u - 2.9 * u * u + .02 * sin(t * 21 + j * 2 + i), -cos(b) * u * 1.0)); spray.R[i].p = W
	spray.draw()
