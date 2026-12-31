class_name Kitchen9
extends Node3D
## The kitchen of number nine, x .95..4.35, z -6.2..-1.6. Window over the sink to the side yard, window to the street, cellar door on the right.
var toaster := Node3D.new(); var letter: MeshInstance3D; var chrome: MeshInstance3D; var pendant := Node3D.new(); var bulb: StandardMaterial3D; var cellar := Node3D.new(); var knob := Node3D.new(); var eggs := Node3D.new(); var spat := Node3D.new(); var coil := Node3D.new(); var flame: StandardMaterial3D
static var loose := false # true: the refrigerator is a thing with doors, built by Fridge9, not a block
const PAPER := Color("#d8d0a0")
static func plain(c: String, rough := .8, glow := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = Color(c); m.roughness = rough; if glow > 0: m.emission_enabled = true; m.emission = Color(c); m.emission_energy_multiplier = glow
	return m
static func shape(par: Node, mesh: Mesh, m: Material, p: Vector3, r := Vector3.ZERO) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = mesh; n.material_override = m; n.position = p; n.rotation = r; par.add_child(n); return n
static func cyl(r0: float, r1: float, h: float, n := 12) -> CylinderMesh: var c := CylinderMesh.new(); c.top_radius = r0; c.bottom_radius = r1; c.height = h; c.radial_segments = n; c.rings = 1; return c
static func bx(s: Vector3) -> BoxMesh: var b := BoxMesh.new(); b.size = s; return b
static func ball(r: float, h: float, n := 10) -> SphereMesh: var b := SphereMesh.new(); b.radius = r; b.height = h; b.radial_segments = n; b.rings = n / 2; return b
func _init() -> void:
	var north := Kit.Op.new("z", -6.25, 3.62, 1.10, 1.08, 1.98); var south := Kit.Op.new("z", -1.55, 2.65, 1.30, .95, 2.05); var east := Kit.Op.new("x", 4.4, -3.9, .86, 0, 2.05)
	House9.piece(self, func(k: Kit) -> void:
		var B := [["paper_fruit", PAPER, 9.0, .8]]
		k.wall("x", .95, .85, -6.2, -1.6, 0, 2.45, 1, B, [Kit.Op.new("x", .85, -5.2, 1.0)], Callable(), "", false); k.wall("z", -6.2, -6.3, .95, 4.35, 0, 2.45, 1, B, [north], Callable(), "", false); k.wall("z", -1.6, -1.5, .95, 4.35, 0, 2.45, -1, B, [south], Callable(), "", false); k.wall("x", 4.35, 4.45, -6.2, -1.6, 0, 2.45, -1, B, [east], Callable(), "", false)
		k.grid(Vector3(.95, 0, -6.2), Vector3(3.4, 0, 0), Vector3(0, 0, 4.6), Vector3.UP, "lino", Color("#c8b890"), .6, .5); k.grid(Vector3(.95, 2.45, -6.2), Vector3(3.4, 0, 0), Vector3(0, 0, 4.6), Vector3.DOWN, "white", Color("#c0b498"), .5, .8)
		var G := Color("#c0904c"); var G2 := Color("#a87c40"); var CH := Color("#c8c4b8"); var BK := Color("#241c1a") # harvest gold, 1974 catalogue
		for q: Array in [[Vector3(1.45, .90, -5.86), Vector3(.74, 1.76, .60), G2], [Vector3(1.45, .60, -5.53), Vector3(.73, 1.10, .06), G], [Vector3(1.45, 1.47, -5.53), Vector3(.73, .60, .06), G], [Vector3(1.13, .92, -5.475), Vector3(.03, .34, .05), CH], [Vector3(1.13, 1.32, -5.475), Vector3(.03, .22, .05), CH], [Vector3(1.66, 1.68, -5.495), Vector3(.16, .03, .012), CH], [Vector3(1.45, .03, -5.80), Vector3(.70, .06, .56), BK],
			[Vector3(2.40, .47, -5.86), Vector3(.74, .88, .60), G2], [Vector3(2.40, .42, -5.54), Vector3(.72, .56, .05), G], [Vector3(2.40, .45, -5.512), Vector3(.40, .24, .012), BK], [Vector3(2.40, .665, -5.48), Vector3(.58, .025, .03), CH], [Vector3(2.40, .83, -5.54), Vector3(.72, .13, .06), G], [Vector3(2.40, .918, -5.86), Vector3(.75, .02, .62), G], [Vector3(2.40, 1.06, -6.13), Vector3(.74, .26, .08), G], [Vector3(2.40, 1.08, -6.085), Vector3(.30, .12, .012), BK], [Vector3(2.40, 1.085, -6.078), Vector3(.10, .05, .006), Color("#e8dcc0")],
			[Vector3(3.84, .45, -5.88), Vector3(1.02, .90, .60), Color("#e0d0a8")], [Vector3(3.84, .925, -5.87), Vector3(1.02, .03, .64), Color("#d88a48")], [Vector3(3.68, .943, -5.86), Vector3(.56, .008, .44), CH], [Vector3(3.68, .948, -5.85), Vector3(.48, .004, .36), Color("#6a665e")], [Vector3(3.68, 1.03, -6.08), Vector3(.03, .18, .03), CH], [Vector3(3.68, 1.12, -6.00), Vector3(.026, .026, .17), CH]]: if not (loose and q[0].x < 1.9): k.block(q[0], q[1], "white", q[2], .8, false)
		for x: float in [2.14, 2.29, 2.51, 2.66]: if x != 2.29: k.block(Vector3(x, .865, -5.50), Vector3(.04, .04, .03), "white", BK, 1, false)
		k.block(Vector3(3.05, .46, -5.88), Vector3(.55, .92, .60), "white", Color("#e0d0a8"), 1.0, false); k.block(Vector3(3.05, .925, -5.87), Vector3(.56, .03, .64), "wood", Color("#c89868"), .8, false)
		for q: Array in [[3.62, 2.01, 1.26, .07], [3.62, 1.05, 1.26, .06]]: k.block(Vector3(q[0], q[1], -6.19), Vector3(q[2], q[3], .06), "wood", Color("#e8d8b0"), .8, false) # window trim
		for x: float in [3.04, 4.20, 3.62]: k.block(Vector3(x, 1.53, -6.20), Vector3(.05 if x != 3.62 else .03, .92, .05), "wood", Color("#e8d8b0"), .8, false)
		for x: float in [3.12, 4.12]: k.block(Vector3(x, 1.72, -6.13), Vector3(.17, .58, .03), "curtain", Color("#e0a050"), 1.2, false)
		k.block(Vector3(3.62, 2.0, -6.13), Vector3(1.2, .16, .04), "curtain", Color("#e0a050"), 1.2, false)
		for q: Array in [[2.65, 2.08, 1.44, .07], [2.65, .93, 1.44, .06]]: k.block(Vector3(q[0], q[1], -1.61), Vector3(q[2], q[3], .06), "wood", Color("#e8d8b0"), .8, false)
		for x: float in [2.0, 2.65, 3.3]: k.block(Vector3(x, 1.5, -1.58), Vector3(.05 if x != 2.65 else .035, 1.1, .05), "wood", Color("#e8d8b0"), .8, false)
		for z: float in [-4.36, -3.44]: k.block(Vector3(4.34, 1.03, z), Vector3(.05, 2.06, .08), "wood_dark", House9.DARK, .8, false)
		k.block(Vector3(4.34, 2.09, -3.9), Vector3(.05, .08, 1.0), "wood_dark", House9.DARK, .8, false)
		k.block(Vector3(2.62, 1.62, -6.12), Vector3(.72, .03, .17), "wood", Color("#c89868"), .8, false) # the shelf somebody straightened
		for i in 5: k.block(Vector3(2.35 + i * .125, 1.70 + .015 * (i % 2), -6.12), Vector3(.09, .13 + .03 * (i % 2), .09), "white", [Color("#c84818"), Color("#d8a030"), Color("#2f6a68"), Color("#e0d0a8"), Color("#8a3a18")][i], .8, false)
		k.prop("table", Vector3(3.05, 0, -2.35), 0, {col = false}); k.prop("chair", Vector3(2.7, 0, -3.0), 170, {col = false}); k.prop("chair", Vector3(3.4, 0, -1.95), 10, {col = false}); k.block(Vector3(3.15, .775, -2.3), Vector3(.30, .012, .22), "newspaper", Color("#d8ccb0"), 2, false, 14), .12)
	# hanging lamp over the table
	pendant.position = Vector3(3.3, 2.44, -2.4); add_child(pendant); shape(pendant, cyl(.006, .006, .70, 5), plain("#3a2a20"), Vector3(0, -.35, 0)); shape(pendant, cyl(.06, .21, .17), plain("#c85a20"), Vector3(0, -.76, 0)); bulb = plain("#fff0c8"); bulb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; shape(pendant, ball(.065, .13), bulb, Vector3(0, -.86, 0))
	for n: MeshInstance3D in pendant.find_children("*", "MeshInstance3D", true, false): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# cellar door, hinged on the far side
	cellar.position = Vector3(4.36, 0, -4.32); add_child(cellar); House9.piece(cellar, func(k: Kit) -> void: k.grid(Vector3(-.012, 2.04, 0), Vector3(0, 0, .84), Vector3(0, -2.04, 0), Vector3(-1, 0, 0), "door_plain", Color("#c8a878"), 1, 4, 0, Callable(), Vector2.ZERO, true); k.block(Vector3(.012, 1.02, .42), Vector3(.03, 2.04, .84), "wood", Color("#a88050"), .8, false))
	shape(cellar, ball(.03, .055), plain("#a8823c", .35), Vector3(-.05, 1.0, .76))
	# pan, eggs, spatula
	eggs.position = Vector3(2.30, .955, -5.74); add_child(eggs); shape(eggs, cyl(.135, .115, .035, 16), plain("#1c1818", .5), Vector3.ZERO); shape(eggs, cyl(.122, .122, .004, 16), plain("#2c2420", .3), Vector3(0, .0165, 0)); shape(eggs, bx(Vector3(.028, .016, .20)), plain("#1a1414"), Vector3(-.06, .015, .215), Vector3(.10, -.25, 0))
	for q: Array in [[-.045, -.02, .06], [.045, .03, .056]]: shape(eggs, cyl(q[2], q[2] * 1.08, .008, 9), plain("#f4ecd8", .4), Vector3(q[0], .0215, q[1])); shape(eggs, ball(.024, .026, 9), plain("#f0a018", .25), Vector3(q[0] + .006, .027, q[1]))
	for q: Vector3 in [Vector3(2.22, .931, -5.72), Vector3(2.58, .931, -5.72), Vector3(2.22, .931, -5.98), Vector3(2.58, .931, -5.98)]:
		if q.x > 2.5 or q.z < -5.9: shape(self, cyl(.10, .10, .006, 12), plain("#1c1816", .6), q); shape(self, cyl(.05, .05, .009, 10), plain("#3a3430", .6), q)
	flame = plain("#4a80ff", 1, 2); shape(self, cyl(.09, .09, .008), flame, Vector3(2.30, .934, -5.74)); add_child(spat); shape(spat, bx(Vector3(.012, .012, .20)), plain("#4a2a18"), Vector3(0, 0, -.02)); shape(spat, bx(Vector3(.075, .004, .085)), plain("#a8a49c", .3), Vector3(0, -.008, -.16))
	knob.position = Vector3(2.29, .865, -5.50); add_child(knob); shape(knob, cyl(.024, .026, .026, 9), plain("#241c1a", .4), Vector3.ZERO, Vector3(PI / 2, 0, 0)); shape(knob, bx(Vector3(.008, .04, .014)), plain("#e8dcc0"), Vector3(0, 0, .016))
	# the toaster, and her letter standing on it
	toaster.position = Vector3(3.05, .94, -5.80); toaster.rotation.y = -.20; add_child(toaster); var ch := plain("#b8b4ac", .25); ch.metallic = .5; shape(toaster, bx(Vector3(.30, .175, .165)), ch, Vector3(0, .105, 0)); shape(toaster, bx(Vector3(.31, .03, .175)), plain("#1c1414"), Vector3(0, .016, 0)); shape(toaster, bx(Vector3(.02, .05, .035)), plain("#1c1414"), Vector3(.158, .11, 0))
	for z: float in [-.032, .032]: shape(toaster, bx(Vector3(.23, .004, .022)), plain("#0c0a0a"), Vector3(0, .194, z))
	var q := QuadMesh.new(); q.size = Vector2(.285, .155); chrome = shape(toaster, q, null, Vector3(0, .108, .0836)); q = QuadMesh.new(); q.size = Vector2(.205, .25); var lm := StandardMaterial3D.new(); lm.albedo_texture = ImageTexture.create_from_image(note()); lm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; lm.cull_mode = BaseMaterial3D.CULL_DISABLED; lm.roughness = .9; letter = shape(toaster, q, lm, Vector3(-.01, .315, -.02), Vector3(-.16, 0, .03))
	add_child(coil); coil.visible = false; coil.position = Vector3(2.86, .955, -5.68); for i in 4: var tm := TorusMesh.new(); tm.inner_radius = .014; tm.outer_radius = .023; tm.rings = 10; tm.ring_segments = 5; shape(coil, tm, plain("#1f8a3a", .4), Vector3(0, .008 + i * .010, 0))
## the part of the letter that shows. A seven year old wrote it.
const FACE := {A = "0,4 1,0 2,4|.5,2.6 1.5,2.6", B = "0,0 0,4 1.6,3.6 1.7,2.4 0,2 1.4,1.5 1.4,.3 0,0", D = "0,0 0,4 1.4,3.6 2,2 1.4,.4 0,0", E = "2,0 0,0 0,4 2,4|0,2 1.5,2", F = "2,0 0,0 0,4|0,2 1.4,2", G = "2,.6 1,0 0,1 0,3 1,4 2,3.4 2,2.2 1.2,2.2", H = "0,0 0,4|2,0 2,4|0,2 2,2", I = "1,0 1,4", J = "2,0 2,3.2 1.2,4 .2,3.4", L = "0,0 0,4 2,4", N = "0,4 0,0 2,4 2,0", O = "1,0 0,1 0,3 1,4 2,3 2,1 1,0", P = "0,4 0,0 1.8,.4 1.8,1.8 0,2.1", R = "0,4 0,0 1.8,.4 1.8,1.7 0,2 2,4", S = "2,.5 1,0 .1,.8 1.9,2.8 1,4 0,3.4", T = "0,0 2,0|1,0 1,4", U = "0,0 0,3 1,4 2,3 2,0", V = "0,0 1,4 2,0", X = "0,0 2,4|2,0 0,4", Y = "0,0 1,2 2,0|1,2 1,4"}
static func note() -> Image:
	var im := Image.create(164, 200, false, Image.FORMAT_RGB8); im.fill(Color("#f2e6c4")); for y in range(26, 200, 26): im.fill_rect(Rect2i(0, y, 164, 1), Color("#b8c8c8"))
	im.fill_rect(Rect2i(0, 0, 164, 3), Color("#c8b890")); var L := ["YOU DO NOT", "HAVE TO BRING", "A PRESENT", "JUST FIX IT", "", "LOVE DOT"]; var n := 0
	for r in L.size():
		var x := 9.0 + 4 * House9._r(r); for c: String in L[r]:
			n += 1; if FACE.has(c):
				var s := 3.7 + .5 * House9._r(n); var oy := 9 + r * 31 + 4 * House9._r(n + 50); for line: String in FACE[c].split("|"):
					var P := Array(line.split(" ")).map(func(q: String) -> Vector2: var a := q.split_floats(","); return Vector2(x + a[0] * s + (House9._r(n + int(a[1] * 3)) - .5), oy + a[1] * 4.6)); for i in P.size() - 1: for j in 24: var v: Vector2 = (P[i] as Vector2).lerp(P[i + 1], j / 23.0); im.fill_rect(Rect2i(int(v.x), int(v.y), 2, 2), Color("#b8341c") if r == 5 else Color("#28406a"))
			x += (11.6 if c != "I" else 9.0) if c != " " else 7.5
	return im
## what is outside its two windows: next door on one side, the street on the other. Its own light, so none of it leaks indoors.
static func sunlight(w: Node) -> SpotLight3D: return Cine.spot(w, Vector3(.9, 3.6, -10.4), Vector3(3.75, 1.45, -6.2), "#ffbe70", 22, 13, 15)
static func yard(w: Node, street := true) -> Node3D:
	var n0 := Cine.mats.size(); var out := Node3D.new(); w.add_child(out); if street: var S2 := Street78.new(); out.add_child(S2); S2.act(0)
	House9.piece(out, func(k: Kit) -> void:
		k.grid(Vector3(-8, -.12, -30), Vector3(30, 0, 0), Vector3(0, 0, 23.7), Vector3.UP, "lawn", Color("#d8d090"), .35, 3); k.shell(-1, 12, -20, -13, -.1, 3.0, "siding", Color("#d8ecd0"), .5, []); k.gable(-1, 12, -20, -13, 3.0, 2.0, "shingle", Color("#a08878"), "siding", Color("#d8ecd0"), .6)
		k.panel(Vector3(5.2, .9, -12.9), 1.5, 1.2, 180, "win_dark", Color("#f0d8b0")); k.panel(Vector3(8.4, .9, -12.9), 1.5, 1.2, 180, "win_lit", Color("#f0d8b0")); k.prop("hedge", Vector3(6.6, -.1, -12.2), 0, {col = false}); k.prop("tree", Vector3(2.4, -.1, -11.4), 40, {col = false}); k.prop("laundry_line", Vector3(9.4, -.1, -10.4), 0, {col = false}))
	for q: Array in [[Vector3(6, 6, -34), 0.0], [Vector3(6, 6, 44), PI]]:
		if not street: continue
		var sky := QuadMesh.new(); sky.size = Vector2(110, 44); var m := plain("#ffcf8c", 1); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; shape(out, sky, m, q[0], Vector3(0, q[1], 0))
	for m: MeshInstance3D in out.find_children("*", "MeshInstance3D", true, false): m.layers = 64; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Cine.ambient(Vector3(.42, .33, .26), Vector3.ZERO, Cine.mats.slice(n0)); var a := Cine.omni(w, Vector3(3, 7, -9.5), "#ffc880", 4.5, 22, false); a.omni_attenuation = .5; a.light_cull_mask = 64; if street: var b := Cine.omni(w, Vector3(0, 9, 12), "#ffc880", 6, 40, false); b.omni_attenuation = .4; b.light_cull_mask = 64
	return out
