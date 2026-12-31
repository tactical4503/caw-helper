class_name Fridge9
extends Node3D
## The gold refrigerator, with doors that open, a handle on one screw, a magnet, and a tray of ice that is not ice. Same size and colours as the block it replaces.
var inn := Node3D.new(); var up := Node3D.new(); var grip := Node3D.new(); var magnet := Node3D.new(); var tray := Node3D.new(); var bulb: StandardMaterial3D; var lamp: OmniLight3D; var drops: Array[MeshInstance3D] = []
const G := Color("#c0904c"); const G2 := Color("#a87c40"); const CH := Color("#c8c4b8"); const BK := Color("#241c1a"); const IN := Color("#e4e2d4")
func _init() -> void:
	House9.piece(self, func(k: Kit) -> void:
		for q: Array in [[Vector3(1.45, .60, -5.86), Vector3(.74, 1.16, .60), G2], [Vector3(1.45, .60, -5.53), Vector3(.73, 1.10, .06), G], [Vector3(1.13, .92, -5.475), Vector3(.03, .34, .05), CH], [Vector3(1.45, .03, -5.80), Vector3(.70, .06, .56), BK],
			[Vector3(1.095, 1.48, -5.86), Vector3(.03, .60, .60), G2], [Vector3(1.805, 1.48, -5.86), Vector3(.03, .60, .60), G2], [Vector3(1.45, 1.765, -5.86), Vector3(.74, .03, .60), G2], [Vector3(1.45, .61, -5.5), Vector3(.7, .02, .02), BK]]: k.block(q[0], q[1], "white", q[2], .8, false))
	add_child(inn); House9.piece(inn, func(k: Kit) -> void:
		for q: Array in [[Vector3(1.45, 1.48, -6.14), Vector3(.70, .56, .03), IN],
			[Vector3(1.45, 1.192, -5.86), Vector3(.68, .02, .56), IN], [Vector3(1.114, 1.47, -5.85), Vector3(.012, .55, .56), IN], [Vector3(1.786, 1.47, -5.85), Vector3(.012, .55, .56), IN], [Vector3(1.45, 1.744, -5.85), Vector3(.68, .012, .56), IN],
			[Vector3(1.63, 1.265, -5.92), Vector3(.20, .12, .16), Color("#4a7a48")], [Vector3(1.63, 1.265, -5.838), Vector3(.12, .06, .006), Color("#e8dcc0")], [Vector3(1.66, 1.36, -5.94), Vector3(.17, .07, .14), Color("#b84c2c")]]: k.block(q[0], q[1], "white", q[2], .8, false))
	up.position = Vector3(1.815, 0, -5.56); add_child(up); House9.piece(up, func(k: Kit) -> void:
		for q: Array in [[Vector3(-.365, 1.47, .03), Vector3(.73, .60, .06), G], [Vector3(-.365, 1.47, -.006), Vector3(.66, .53, .012), IN], [Vector3(-.155, 1.68, .065), Vector3(.16, .03, .012), CH]]: k.block(q[0], q[1], "white", q[2], .8, false)
		for y: float in [1.18, 1.76]: k.block(Vector3(-.365, y, -.004), Vector3(.72, .014, .02), "white", Color("#6a665e"), .8, false))
	grip.position = Vector3(-.655, 1.47, .068); up.add_child(grip); var ch := Kitchen9.plain("#d8d4c8", .3); ch.metallic = .35; Kitchen9.shape(grip, Kitchen9.bx(Vector3(.030, .25, .026)), ch, Vector3(0, -.10, .030)); for y: float in [0.0, -.20]: Kitchen9.shape(grip, Kitchen9.bx(Vector3(.034, .034, .036)), ch, Vector3(0, y, .010))
	Kitchen9.shape(up, Kitchen9.bx(Vector3(.022, .022, .004)), Kitchen9.plain("#2a2018"), Vector3(-.655, 1.27, .062)) # the hole where the second screw was
	magnet.position = Vector3(-.50, 1.45, .066); up.add_child(magnet); var red := Kitchen9.plain("#d02a1c", .35); for x: float in [-.021, .021]: Kitchen9.shape(magnet, Kitchen9.ball(.021, .026), red, Vector3(x, -.012 + .006 * signf(x), .004))
	for x: float in [-.021, .021]: Kitchen9.shape(magnet, Kitchen9.bx(Vector3(.005, .042, .005)), Kitchen9.plain("#2f6a34"), Vector3(x * .55, .022, .004), Vector3(0, 0, -.45 * signf(x)))
	bulb = Kitchen9.plain("#fff4d8"); bulb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; Kitchen9.shape(self, Kitchen9.ball(.026, .05), bulb, Vector3(1.30, 1.70, -6.05)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lamp = Cine.omni(self, Vector3(1.38, 1.64, -5.78), "#fff0cc", 0, 1.3, false)
	add_child(tray); var al := Kitchen9.plain("#b4b8b8", .3); al.metallic = .3; for q: Array in [[Vector3(0, -.018, 0), Vector3(.13, .005, .27)], [Vector3(-.065, 0, 0), Vector3(.005, .036, .27)], [Vector3(.065, 0, 0), Vector3(.005, .036, .27)], [Vector3(0, 0, .135), Vector3(.13, .036, .005)], [Vector3(0, 0, -.135), Vector3(.13, .036, .005)], [Vector3(0, .004, 0), Vector3(.004, .028, .27)]]: Kitchen9.shape(tray, Kitchen9.bx(q[1]), al, q[0])
	var ice := Kitchen9.plain("#a8dcec", .12); for i in 10: Kitchen9.shape(tray, Kitchen9.bx(Vector3(.036, .016, .030)), ice, Vector3(-.033 + .066 * (i % 2), .002, -.105 + .052 * (i / 2)), Vector3(.12 * sin(i * 3.0), .3 * sin(i * 5.0), 0))
	Kitchen9.shape(tray, Kitchen9.bx(Vector3(.124, .004, .264)), Kitchen9.plain("#7ab4cc", .1), Vector3(0, -.002, 0)); for i in 6: drops.append(Kitchen9.shape(self, Kitchen9.ball(.0065, .020, 6), Kitchen9.plain("#c8f0fc", .1, .25), Vector3(0, -9, 0)))
## how hard the door is being hit from the inside at t. H = the moment of each hit
static func hit(t: float, H: Array) -> float: # each jump starts on the drawn frame nearest its sound, or at 24 a second it can fall between two and never be seen
	var o := 0.0; for h: float in H:
		var d := t - roundf(h * 24) / 24; if d >= -.001: o += exp(-d * 9) * cos(d * 28)
	return o
func knock(t: float, H: Array) -> void: var q := hit(t, H); grip.rotation = Vector3(-.10 * absf(q), 0, .20 * q); grip.position.z = .068 + .020 * absf(q); magnet.position = Vector3(-.50, 1.45 + .012 * q, .066 + .010 * absf(q)); magnet.rotation.z = .5 * q
