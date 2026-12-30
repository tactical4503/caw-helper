class_name Cellar9
extends Node3D
## Under number nine. Stairs down from the kitchen, the board on the north wall, a hatch to the yard at the far end.
const Y0 := -2.45; const X0 := 4.45; const X1 := 11.2; const Z0 := -6.1; const Z1 := -2.6
var bulbs: Array[OmniLight3D] = []; var glass: Array[StandardMaterial3D] = []; var handle := Node3D.new(); var leaf: Array[Node3D] = []; var net := Wires.new()
func _init() -> void:
	House9.piece(self, func(k: Kit) -> void:
		var B := [["brick", Color("#8c9088"), 9.0, .55]]; var hatch := Kit.Op.new("x", X1 + .1, -3.9, 1.3, Y0, 0.0)
		k.wall("z", Z0, Z0 - .1, X0, X1, Y0, -.05, 1, B, [], Callable(), "", false); k.wall("z", Z1, Z1 + .1, X0, X1, Y0, -.05, -1, B, [], Callable(), "", false); k.wall("x", X0, X0 - .1, Z0, Z1, Y0, -.05, 1, B, [], Callable(), "", false); k.wall("x", X1, X1 + .1, Z0, Z1, Y0, -.05, -1, B, [hatch], Callable(), "", false)
		k.grid(Vector3(X0, Y0, Z0), Vector3(X1 - X0, 0, 0), Vector3(0, 0, Z1 - Z0), Vector3.UP, "concrete", Color("#a09488"), .5, .5)
		for q: Array in [[X0, X1, Z0, -4.38], [X0, X1, -3.42, Z1], [6.9, X1, -4.38, -3.42]]: k.grid(Vector3(q[0], -.05, q[2]), Vector3(q[1] - q[0], 0, 0), Vector3(0, 0, q[3] - q[2]), Vector3.DOWN, "wood_dark", Color("#6a5444"), .6, .5)
		for i in 9: var x := 7.1 + i * .48; k.block(Vector3(x, -.15, -4.35), Vector3(.06, .2, 3.5), "wood_dark", Color("#8a6a50"), .8, false)
		# the stairwell above the ceiling, then the treads
		for z: float in [-4.40, -3.40]: var s := signf(z + 3.9); k.grid(Vector3(X0 - .1, 2.4, z), Vector3(2.6, 0, 0), Vector3(0, -2.6, 0), Vector3(0, 0, -s), "plaster", Color("#b0a088"), .6, .5)
		k.grid(Vector3(6.95, 2.4, -4.4), Vector3(0, 0, 1), Vector3(0, -2.6, 0), Vector3(-1, 0, 0), "plaster", Color("#a09078"), .6, .5); k.grid(Vector3(X0 - .1, 2.4, -4.4), Vector3(2.6, 0, 0), Vector3(0, 0, 1), Vector3.DOWN, "plaster", Color("#a09078"), .6, .5)
		for i in 11: var y := -(i + 1) * 2.45 / 12; var x := X0 + .12 + i * .245; k.block(Vector3(x, y - .02, -3.9), Vector3(.27, .04, .94), "wood", Color("#a07850"), .9, false); k.block(Vector3(x - .11, y + .09, -3.9), Vector3(.02, .17, .92), "wood_dark", Color("#5a4434"), .9, false)
		var a := Vector3(X0, .75, -4.33); var b := Vector3(X0 + 2.7, -1.55, -4.33)
		for i in 9: k.block(a.lerp(b, (i + .5) / 9), Vector3(.34, .06, .05), "wood", Color("#b08858"), .9, false)
		k.block(Vector3(X0 + 2.72, -1.95, -4.33), Vector3(.08, 1.0, .08), "wood", Color("#a07850"), .9, false)
		k.prop("furnace", Vector3(5.6, Y0, -5.55), 180, {col = false}); k.prop("washer", Vector3(10.1, Y0, -5.7), 180, {col = false}); k.prop("boxes", Vector3(6.3, Y0, -3.0), 0, {col = false}); k.prop("workbench", Vector3(9.4, Y0, -2.95), 0, {col = false})
		# the board
		k.block(Vector3(8.6, -.95, -6.02), Vector3(.62, .86, .12), "metal", Color("#7a8078"), 1, false); k.block(Vector3(8.6, -.95, -5.955), Vector3(.52, .76, .02), "metal", Color("#4a4e4a"), 1, false)
		for i in 5: for s: float in [-.12, .12]: k.block(Vector3(8.6 + s, -.98 - i * .062, -5.935), Vector3(.15, .042, .03), "white", Color("#1c1818"), 1, false); k.block(Vector3(8.6 + s * .7, -.98 - i * .062, -5.918), Vector3(.03, .022, .02), "white", Color("#c8c0a8"), 1, false)
		k.block(Vector3(8.45, -.70, -5.935), Vector3(.13, .05, .01), "white", Color("#c8b890"), 1, false); k.block(Vector3(8.98, -.95, -5.80), Vector3(.02, .84, .56), "metal", Color("#868c84"), 1, false)
		# out: concrete steps under two leaning doors
		for i in 8: k.block(Vector3(X1 + .14 + i * .25, Y0 + (i + 1) * .125, -3.9), Vector3(.26, (i + 1) * .25, 1.3), "concrete", Color("#b0a494"), .6, false)
		for z: float in [-4.56, -3.24]: k.block(Vector3(X1 + 1.1, -1.1, z), Vector3(2.4, 2.8, .1), "brick", Color("#8c9088"), .6, false))
	handle.position = Vector3(8.6, -.78, -5.93); add_child(handle); Kitchen9.shape(handle, Kitchen9.bx(Vector3(.05, .05, .05)), Kitchen9.plain("#3a3c3a", .5), Vector3.ZERO); Kitchen9.shape(handle, Kitchen9.bx(Vector3(.034, .16, .034)), Kitchen9.plain("#6a1c14", .5), Vector3(0, .07, .045), Vector3(.45, 0, 0))
	for s: int in [-1, 1]:
		var n := Node3D.new(); n.position = Vector3(X1 + 1.15, .02, -3.9 + s * .66); n.rotation.z = -.42; add_child(n); leaf.append(n); House9.piece(n, func(k: Kit) -> void: k.block(Vector3(0, 0, -s * .33), Vector3(2.5, .05, .655), "metal", Color("#6a7a70"), .8, false); k.block(Vector3(.2, -.04, -s * .33), Vector3(.1, .04, .6), "wood", Color("#8a6a48"), .8, false); k.block(Vector3(-.8, -.04, -s * .33), Vector3(.1, .04, .6), "wood", Color("#8a6a48"), .8, false))
	for p: Vector3 in [Vector3(6.6, -.42, -5.0), Vector3(8.7, -.40, -4.75), Vector3(10.2, -.42, -4.1)]:
		var m := Kitchen9.plain("#fff0c8"); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; glass.append(m); Kitchen9.shape(self, Kitchen9.cyl(.006, .006, .3, 5), Kitchen9.plain("#1c1614"), p + Vector3(0, .20, 0)); Kitchen9.shape(self, Kitchen9.cyl(.02, .024, .05, 7), Kitchen9.plain("#2a2420"), p + Vector3(0, .055, 0)); Kitchen9.shape(self, Kitchen9.ball(.036, .085), m, p).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# what has been added to the board since it was put in
	add_child(net); for i in 9:
		var r := Wires.Rope.new(); r.fray = false; r.rad = .009 + .006 * House9._r(i + 4); r.tag = House9._r(i); var P := PackedVector3Array(); var a := Vector3(8.36 + i * .06, -.52, -5.99); var u := a + Vector3(.02 * sin(i * 2.0), .32, .03); var e := [Vector3(4.5, -.12, -5.9 + i * .1), Vector3(6.7, -.12, -4.5 - i * .06), Vector3(11.1, -.14, -5.8 + i * .12)][i % 3] as Vector3; for j in 22: var q := j / 21.0; P.append(a.lerp(u, q * 5) if q < .2 else u.lerp(e, (q - .2) / .8) + Vector3(0, -.10 * absf(sin((q - .2) * 13 + i)), .06 * sin(q * 9 + i)))
		r.p = P; net.R.append(r)
func lights(w: Node) -> void:
	for p: Vector3 in [Vector3(6.6, -.50, -5.0), Vector3(8.7, -.48, -4.75), Vector3(10.2, -.50, -4.1)]: var l := Cine.omni(w, p, "#ffd090", 0, 4.6); l.shadow_caster_mask = 1 | 8; bulbs.append(l)
func bright(e: float) -> void: # 1 is an ordinary bulb. He has seen 1.
	for i in 3: bulbs[i].light_energy = 1.25 * e; bulbs[i].light_color = Color("#ffc880").lerp(Color("#fff4e0"), clampf((e - 1) / 1.6, 0, 1)); bulbs[i].omni_range = 4.6 + 1.2 * clampf(e - 1, 0, 1); glass[i].albedo_color = Color("#241c18").lerp(Color("#fff0c8"), clampf(e * 1.6, 0, 1))
