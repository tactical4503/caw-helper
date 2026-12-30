class_name House9
extends Node3D
## 9 Linden Court, the front hall. x -.85...85, front door at z 0, the far wall at z -6.2; kitchen through the right-hand door, television room through the left.
var mats := {}; var door := Node3D.new(); var lamp := Node3D.new(); var jamb: Array[Node3D] = []; var bits := []; var phone_cord: Wires; var table := Node3D.new(); var tlamp := Node3D.new(); var solids: Array[AABB] = []; var tv_glow: MeshInstance3D
const PAPER := Color("#dcc488"); const DARK := Color("#a07058")
static func piece(par: Node3D, fn: Callable, sheen := 0.0) -> MeshInstance3D: # anything built with the game's own kit, as one loose object
	var k := Kit.new("out"); fn.call(k); for B: Kit.Buf in k.bufs: B.G.resize(B.P.size())
	k.commit(); var m := k.mi; k.remove_child(m); k.free(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; m.material_override = Cine.world_mat(sheen); m.extra_cull_margin = 4; par.add_child(m); return m
func _wall(k: Kit, ax: String, at: float, lo: float, hi: float, sgn: float, ops: Array, y1 := 2.45) -> void:
	k.wall(ax, at, at - sgn * .1, lo, hi, 0, y1, sgn, [["paper_fruit", PAPER, 9.0, 1.15]], ops, Callable(), "wood_dark", false)
var kit9: Kitchen9; var tv := Node3D.new()
func _init(full := false) -> void: # full: the kitchen he lives in, not only the slice of it seen from the hall
	var kd := Kit.Op.new("x", .95, -5.2, 1.0); var td := Kit.Op.new("x", -.95, -5.25, .95); var fd := Kit.Op.new("z", .1, 0.0, .94, 0, 2.08)
	piece(self, func(k: Kit) -> void:
		_wall(k, "x", .85, -6.2, 0, -1, [kd]); _wall(k, "x", -.85, -6.2, 0, 1, [td]); _wall(k, "z", -6.2, -.85, .85, 1, []); _wall(k, "z", 0, -.85, .85, -1, [fd])
		k.grid(Vector3(-.85, 0, -6.2), Vector3(1.7, 0, 0), Vector3(0, 0, 6.2), Vector3.UP, "carpet_beige", Color("#c8a08a"), .9, .5); k.grid(Vector3(-.85, 2.45, -6.2), Vector3(1.7, 0, 0), Vector3(0, 0, 6.2), Vector3.DOWN, "white", Color("#b8a080"), .5, .6)
		for s: float in [-1.0, 1.0]: # skirting, picture rail, crown
			for q: Array in [[-6.2, -5.72], [-4.68, 0.0]]:
				k.block(Vector3(s * .838, .08, (q[0] + q[1]) / 2), Vector3(.03, .16, q[1] - q[0]), "wood_dark", DARK, .8, false)
			k.block(Vector3(s * .82, 2.40, -3.1), Vector3(.06, .1, 6.2), "wood_dark", DARK, .8, false)
		k.block(Vector3(0, .08, -6.188), Vector3(1.7, .16, .03), "wood_dark", DARK, .8, false); k.block(Vector3(0, 2.40, -6.17), Vector3(1.7, .1, .06), "wood_dark", DARK, .8, false); k.block(Vector3(0, 2.40, -.03), Vector3(1.7, .1, .06), "wood_dark", DARK, .8, false))
	# pictures
	piece(self, func(k: Kit) -> void:
		for q: Array in [[-1, -1.75, 1.5, .34, .44, 0], [-1, -2.55, 1.22, .24, .32, 1], [1, -2.9, 1.55, .40, .52, 2], [1, -2.1, 1.25, .24, .30, 1], [1, -3.75, 1.42, .28, .36, 0], [-1, -3.9, 1.5, .34, .44, 2]]:
			var s: float = q[0]; var c := Vector3(s * .835, q[2], q[1]); k.block(c, Vector3(.03, q[4], q[3]), "wood_dark", Color("#6a4030"), .8, false); var uv: Rect2 = [Rect2(.63, .08, .32, .38), Rect2(.05, .6, .19, .32), Rect2(.1, .08, .42, .42)][q[5]]
			var B: Kit.Buf = k.bufs[0]; var i := B.P.size(); var n := Vector3(-s, 0, 0); var hz: float = q[3] / 2 - .035; var hy: float = q[4] / 2 - .035; for v: Array in [[-1, 1], [1, 1], [1, -1], [-1, -1]]: B.P.append(c + Vector3(-s * .0165, v[1] * hy, v[0] * hz * s)); B.N.append(n); B.U.append(Vector2(uv.position.x + uv.size.x * (v[0] * .5 + .5), uv.position.y + uv.size.y * (.5 - v[1] * .5))); B.L.append(Vector2(Lib.wl("portraits"), 0)); B.C.append(Color("#c8b8a0"))
			B.I.append_array(PackedInt32Array([i, i + 1, i + 2, i, i + 2, i + 3])))
	# the wall telephone from the reference
	piece(self, func(k: Kit) -> void:
		k.block(Vector3(-.80, 1.42, -1.15), Vector3(.09, .30, .17), "white", Color("#d8c8a0"), .5, false); k.block(Vector3(-.735, 1.42, -1.215), Vector3(.05, .27, .055), "white", Color("#e0d0a8"), .5, false); for y: float in [1.30, 1.54]: k.block(Vector3(-.745, y, -1.215), Vector3(.075, .06, .07), "white", Color("#e0d0a8"), .5, false)
		for i in 9: k.block(Vector3(-.752, 1.46 - (i / 3) * .035, -1.155 + (i % 3) * .03), Vector3(.012, .022, .02), "white", Color("#4a4038"), .5, false))
	var cord := MeshInstance3D.new(); add_child(cord); var im := ImmediateMesh.new(); cord.mesh = im; var cm := StandardMaterial3D.new(); cm.albedo_color = Color("#c8b488"); cm.cull_mode = BaseMaterial3D.CULL_DISABLED; cord.material_override = cm; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); for i in 260: var u := i / 259.0; var c := Vector3(-.76 , 1.28 - .55 * sin(u * PI), -1.215 + .085 * u); var a := u * TAU * 32; var o := Vector3(cos(a), .15, sin(a)) * .013; im.surface_add_vertex(c + o); im.surface_add_vertex(c + o + Vector3(0, .006, 0))
	im.surface_end()
	# front door: slab, lens, chain, knob
	add_child(door); piece(door, func(k: Kit) -> void: k.block(Vector3(0, 1.04, .035), Vector3(.94, 2.08, .05), "wood_dark", Color("#b07858"), .5, false); k.grid(Vector3(-.46, 2.07, .004), Vector3(.92, 0, 0), Vector3(0, -2.06, 0), Vector3(0, 0, -1), "door", Color("#d8b098"), 1, 4, 0, Callable(), Vector2.ZERO, true); k.block(Vector3(-.36, 1.45, .0), Vector3(.10, .035, .02), "metal", Color("#c0a468"), 1, false); k.block(Vector3(-.505, 1.45, -.012), Vector3(.05, .06, .03), "metal", Color("#c0a468"), 1, false); k.block(Vector3(-.36, 1.0, .0), Vector3(.075, .20, .012), "metal", Color("#a88c50"), 1, false))
	var kn := MeshInstance3D.new(); kn.mesh = SphereMesh.new(); kn.mesh.radius = .033; kn.mesh.height = .058; kn.mesh.radial_segments = 10; kn.mesh.rings = 5; var km := StandardMaterial3D.new(); km.albedo_color = Color("#a8823c"); km.metallic = .3; km.roughness = .35; kn.material_override = km; kn.position = Vector3(-.36, 1.0, -.06); door.add_child(kn); var sh := MeshInstance3D.new(); sh.mesh = CylinderMesh.new(); sh.mesh.top_radius = .012; sh.mesh.bottom_radius = .014; sh.mesh.height = .055; sh.rotation.x = PI / 2; sh.position = Vector3(-.36, 1.0, -.025); sh.material_override = km; door.add_child(sh)
	var tor := TorusMesh.new(); tor.inner_radius = .006; tor.outer_radius = .012; tor.rings = 8; tor.ring_segments = 5; for i in 8: var l := MeshInstance3D.new(); l.mesh = tor; l.material_override = km; l.position = Vector3(-.36 - .018 * i, 1.45 - .035 * sin(i / 7.0 * PI), -.02); l.rotation = Vector3(PI / 2 * (i % 2), 0, .3); door.add_child(l)
	# ceiling lamp on a short chain, glass bowl
	lamp.position = Vector3(0, 2.44, -3.15); add_child(lamp); piece(lamp, func(k: Kit) -> void: k.block(Vector3(0, -.03, 0), Vector3(.30, .05, .30), "wood_dark", Color("#c08a58"), 1, false, 45); k.block(Vector3(0, -.03, 0), Vector3(.30, .052, .30), "wood_dark", Color("#c08a58"), 1, false); k.block(Vector3(0, -.235, 0), Vector3(.03, .04, .03), "metal", Color("#a07840"), 1, false))
	var gl := MeshInstance3D.new(); gl.name = "bowl"; gl.mesh = SphereMesh.new(); gl.mesh.radius = .165; gl.mesh.height = .27; gl.mesh.is_hemisphere = false; gl.mesh.radial_segments = 12; gl.mesh.rings = 6; gl.position = Vector3(0, -.09, 0); var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.albedo_color = Color("#4a4234"); gl.material_override = gm; gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lamp.add_child(gl); mats.bowl = gm
	piece(self, func(k: Kit) -> void:
		for x in [-.845, .845]: k.block(Vector3(x, 1.22, -.01), Vector3(.05, 2.46, .06), "wood_dark", Color("#a07058"), .5, false))
	# kitchen door frame in loose pieces, so he can break it
	for q: Array in [[Vector3(.84, 1.03, -4.65), Vector3(.05, 2.06, .10)], [Vector3(.84, 1.03, -5.75), Vector3(.05, 2.06, .10)], [Vector3(.84, 2.11, -5.2), Vector3(.05, .11, 1.2)]]: var n := Node3D.new(); n.position = q[0]; add_child(n); piece(n, func(k: Kit) -> void: k.block(Vector3.ZERO, q[1], "wood_dark", DARK, .8, false)); jamb.append(n)
	piece(self, func(k: Kit) -> void: for q: Array in [[Vector3(-.84, 1.03, -4.73), Vector3(.05, 2.06, .10)], [Vector3(-.84, 1.03, -5.77), Vector3(.05, 2.06, .10)], [Vector3(-.84, 2.11, -5.25), Vector3(.05, .11, 1.14)], [Vector3(-.52, 1.06, -.015), Vector3(.10, 2.12, .04)], [Vector3(.52, 1.06, -.015), Vector3(.10, 2.12, .04)], [Vector3(0, 2.13, -.015), Vector3(1.14, .10, .04)]]: k.block(q[0], q[1], "wood_dark", DARK, .8, false))
	# small table by the door, and its lamp
	table.position = Vector3(.60, 0, -.95); add_child(table); piece(table, func(k: Kit) -> void: k.block(Vector3(0, .68, 0), Vector3(.40, .035, .52), "wood", Color("#a06a48"), .8, false); k.block(Vector3(0, .60, 0), Vector3(.36, .12, .46), "wood", Color("#8a5a3c"), .8, false); for x: float in [-.16, .16]: for z: float in [-.21, .21]: k.block(Vector3(x, .28, z), Vector3(.035, .56, .035), "wood", Color("#8a5a3c"), .8, false))
	tlamp.position = Vector3(.62, .70, -1.05); add_child(tlamp); piece(tlamp, func(k: Kit) -> void: k.prop("table_lamp", Vector3.ZERO, 0, {col = false}))
	piece(table, func(k: Kit) -> void: k.block(Vector3(-.03, .705, .10), Vector3(.22, .012, .14), "paper", Color("#e8dcc0"), 2, false); k.block(Vector3(.02, .715, .13), Vector3(.20, .01, .12), "white", Color("#c8b890"), 2, false))
	if full: kit9 = Kitchen9.new(); add_child(kit9); piece(self, func(k: Kit) -> void: k.grid(Vector3(-4, 2.45, -7.2), Vector3(3.05, 0, 0), Vector3(0, 0, 3.8), Vector3.DOWN, "white", Color("#8088a0"), .5, .8); k.block(Vector3(-2.5, 1.3, -7.3), Vector3(3.4, 2.7, .08), "white", Color("#080808"), 1, false))
	else: _kitchen(kd)
	_tv(td); add_child(tv); tv.position = Vector3(-3.35, 0, -5.25) if full else Vector3(-2.2, 0, -6.4); tv.rotation.y = -PI / 2 if full else deg_to_rad(215)
	piece(tv, func(k: Kit) -> void: k.prop("tv_set", Vector3.ZERO, 0, {col = false}))
	solids = [AABB(Vector3(.85, 0, -4.7), Vector3(.1, 2.5, 4.7)), AABB(Vector3(.85, 0, -6.4), Vector3(.1, 2.5, .7)), AABB(Vector3(.85, 2.05, -5.7), Vector3(.1, .4, 1.0)), AABB(Vector3(-1.0, 0, -4.77), Vector3(.15, 2.5, 4.8)), AABB(Vector3(-1.0, 0, -6.4), Vector3(.15, 2.5, .7)), AABB(Vector3(-1, 0, -6.4), Vector3(2, 2.5, .2)), AABB(Vector3(-1, 2.45, -6.4), Vector3(6, .3, 6.5))]
	for i in 26: var s := Vector3(.012 + .02 * _r(i), .03 + .14 * _r(i + 40), .01 + .012 * _r(i + 80)) if i < 17 else Vector3.ONE * (.012 + .02 * _r(i)); var n := Node3D.new(); add_child(n); n.visible = false; piece(n, func(k: Kit) -> void: k.block(Vector3.ZERO, s, "wood" if i < 17 else "white", Color("#c89870") if i < 17 else Color("#d8ccb0"), 1, false)); bits.append(n)
static func _r(i: int) -> float: var g := sin(i * 127.1 + 11.7) * 43758.5; return g - floorf(g)
func _kitchen(kd: Kit.Op) -> void:
	piece(self, func(k: Kit) -> void:
		k.wall("x", .95, .85, -6.2, -1.6, 0, 2.45, 1, [["paper_fruit", Color("#d8d0a0"), 9.0, .8]], [Kit.Op.new("x", .85, -5.2, 1.0)], Callable(), "", false); k.grid(Vector3(.95, 0, -6.2), Vector3(3.4, 0, 0), Vector3(0, 0, 4.6), Vector3.UP, "lino", Color("#c8b890"), .6, .5); k.grid(Vector3(.95, 2.45, -6.2), Vector3(3.4, 0, 0), Vector3(0, 0, 4.6), Vector3.DOWN, "white", Color("#a09880"), .5, .8)
		k.grid(Vector3(.95, 2.45, -6.2), Vector3(3.4, 0, 0), Vector3(0, -2.45, 0), Vector3(0, 0, 1), "paper_fruit", Color("#d8d0a0"), .8, .8); k.grid(Vector3(4.35, 2.45, -6.2), Vector3(0, 0, 4.6), Vector3(0, -2.45, 0), Vector3(-1, 0, 0), "paper_fruit", Color("#d8d0a0"), .8, .8)
		k.prop("fridge", Vector3(1.45, 0, -5.85), 180, {col = false}); k.prop("stove", Vector3(2.4, 0, -5.85), 180, {col = false}))
func _tv(td: Kit.Op) -> void:
	piece(self, func(k: Kit) -> void:
		k.wall("x", -.95, -.85, -7.2, -3.4, 0, 2.45, -1, [["paper_blue", Color("#7a8098"), 9.0, .8]], [td], Callable(), "", false); k.grid(Vector3(-4, 0, -7.2), Vector3(3.05, 0, 0), Vector3(0, 0, 3.8), Vector3.UP, "carpet_beige", Color("#707088"), .8, .8); k.grid(Vector3(-4, 2.45, -7.2), Vector3(3.05, 0, 0), Vector3(0, -2.45, 0), Vector3(0, 0, 1), "paper_blue", Color("#7a8098"), .8, .8); k.grid(Vector3(-4, 2.45, -7.2), Vector3(0, 0, 3.8), Vector3(0, -2.45, 0), Vector3(1, 0, 0), "paper_blue", Color("#7a8098"), .8, .8))
