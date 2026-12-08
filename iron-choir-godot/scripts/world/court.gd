class_name Court
extends Node3D
## THE LOWER TRANSMISSION COURT: a monumental communications complex in the
## middle of the city, built around movement.
##
## Layout (metres; north is -Z, the player starts at the south facing north):
##   Ground    The plaza, y 0: a broad combat court framed by gothic arcades,
##             four monumental lamp pillars and a balustrade over the city.
##   Level 1   West walkway (y 4.5) reached by the long west ramp; East Watch
##             (y 4.2) reached by the stepping blocks; the East Gantry beyond
##             a jumpable gap.
##   Level 2   The Bastion terrace (y 6) across the north, reached by the grand
##             stair, the west walkway, the east gantry or the wall-jump shaft.
##   Level 3   The relay platform and west tower (y 12) joined by the high
##             bridge in front of the Face; drop back to the terrace or plaza.
## Landmarks: the stone Face on the relay hall, its mast and dishes, the
## banners, the lamp pillars, and the city falling away to the south.

const PLAZA_Y := 0.0
const TERRACE_Y := 6.0
const HIGH_Y := 12.0
const WEST_Y := 4.5
const EAST_Y := 4.2

var batch := Batcher.new()
var bodies: Node3D
var lamps: Array[Vector3] = []
var banners: Array = []
var nav_region: NavigationRegion3D

# Shared materials.
var m_stone: StandardMaterial3D
var m_concrete: StandardMaterial3D
var m_dark: StandardMaterial3D
var m_metal: StandardMaterial3D
var m_trim: StandardMaterial3D
var m_rail: StandardMaterial3D
var m_amber: StandardMaterial3D
var m_red: StandardMaterial3D
var m_cyan: StandardMaterial3D
var m_chevron: StandardMaterial3D


func _ready() -> void:
	nav_region = NavigationRegion3D.new()
	nav_region.name = "Navigation"
	add_child(nav_region)
	bodies = Node3D.new()
	bodies.name = "Collision"
	nav_region.add_child(bodies)
	m_stone = Kit.stone()
	m_concrete = Kit.concrete()
	m_dark = Kit.dark_concrete()
	m_metal = Kit.metal_plate()
	m_trim = Kit.mat("trim", Color(0.12, 0.11, 0.13), 0.5, 0.6)
	m_rail = Kit.mat("rail", Color(0.07, 0.065, 0.075), 0.45, 0.7)
	m_amber = Kit.emissive("amber", Color(1.0, 0.62, 0.28), 3.2)
	m_red = Kit.emissive("red", Color(1.0, 0.12, 0.08), 4.0)
	m_cyan = Kit.emissive("cyan", Color(0.55, 0.85, 1.0), 2.2)
	m_chevron = Kit.emissive("chevron", Color(1.0, 0.55, 0.15), 1.4)
	_plaza()
	_bastion()
	_west_route()
	_east_route()
	_high_level()
	_relay_hall()
	_props()
	batch.commit(self, "court")
	_bake_navigation()


# --- Building blocks -----------------------------------------------------------------------

func _collider(center: Vector3, size: Vector3, basis := Basis(), group := "") -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.transform = Transform3D(basis, center)
	body.collision_layer = 1
	body.collision_mask = 0
	if group != "":
		body.add_to_group(group)
	bodies.add_child(body)
	return body


## A solid box: drawn (batched) and collidable.
func block(center: Vector3, size: Vector3, mat: Material, collide := true, basis := Basis(), group := "") -> void:
	batch.add(Kit.box(size), Transform3D(basis, center), mat)
	if collide:
		_collider(center, size, basis, group)


## A slab given by its extents and top height.
func slab(x0: float, x1: float, z0: float, z1: float, top: float, thick: float, mat: Material) -> void:
	block(Vector3((x0 + x1) * 0.5, top - thick * 0.5, (z0 + z1) * 0.5), Vector3(absf(x1 - x0), thick, absf(z1 - z0)), mat)


## Steps along Z from (z0, y0) to (z1, y1), with one smooth collision ramp
## under them so walking up never snags.
func stairs(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, mat: Material, step_h := 0.3) -> void:
	var n := int(round(absf(y1 - y0) / step_h))
	var run := (z1 - z0) / n
	var rise := (y1 - y0) / n
	for i in n:
		var top := y0 + rise * (i + 1)
		var za := z0 + run * i
		var zb := za + run
		var h := top - minf(y0, y1) + 0.3
		batch.add(Kit.box(Vector3(x1 - x0, h, absf(run))), Transform3D(Basis(), Vector3((x0 + x1) * 0.5, top - h * 0.5, (za + zb) * 0.5)), mat)
	# Collision ramp from the lip of the first step to the lip of the last.
	var length := Vector2(z1 - z0, y1 - y0).length()
	var angle := atan2(y1 - y0, absf(z1 - z0))
	var dir := signf(z1 - z0)
	# Rotating about +X by a positive angle lowers the +Z end.
	var b := Basis(Vector3.RIGHT, -angle * dir)
	var center := Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5 - 0.15, (z0 + z1) * 0.5)
	_collider(center, Vector3(x1 - x0, 0.3, length), b)


## A sloped deck along Z.
func ramp(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, mat: Material, thick := 0.6) -> void:
	var length := Vector2(z1 - z0, y1 - y0).length()
	var angle := atan2(y1 - y0, absf(z1 - z0))
	var dir := signf(z1 - z0)
	# Rotating about +X by a positive angle lowers the +Z end.
	var b := Basis(Vector3.RIGHT, -angle * dir)
	var center := Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5 - thick * 0.5 * cos(angle), (z0 + z1) * 0.5)
	block(center, Vector3(x1 - x0, thick, length), mat, true, b)


## Railing from a to b (feet points): posts, top rail, mid rail and an
## invisible barrier so nobody tumbles off by accident.
func railing(a: Vector3, b: Vector3, height := 1.05, barrier := true) -> void:
	var d := b - a
	var len := d.length()
	var yaw := atan2(d.x, d.z)
	var basis := Basis(Vector3.UP, yaw)
	var posts := maxi(int(len / 1.6), 1)
	for i in posts + 1:
		var p := a + d * (float(i) / posts)
		batch.add(Kit.box(Vector3(0.07, height, 0.07)), Transform3D(basis, p + Vector3.UP * height * 0.5), m_rail)
	batch.add(Kit.box(Vector3(0.09, 0.07, len)), Transform3D(basis, (a + b) * 0.5 + Vector3.UP * height), m_rail)
	batch.add(Kit.box(Vector3(0.04, 0.04, len)), Transform3D(basis, (a + b) * 0.5 + Vector3.UP * height * 0.5), m_rail)
	if barrier:
		_collider((a + b) * 0.5 + Vector3.UP * 0.9, Vector3(0.12, 1.8, len), basis)


## Stone balustrade: a solid parapet with a capping stone.
func parapet(a: Vector3, b: Vector3, height := 1.0) -> void:
	var d := b - a
	var basis := Basis(Vector3.UP, atan2(d.x, d.z))
	block((a + b) * 0.5 + Vector3.UP * height * 0.5, Vector3(0.45, height, d.length()), m_concrete, true, basis)
	batch.add(Kit.box(Vector3(0.6, 0.14, d.length() + 0.1)), Transform3D(basis, (a + b) * 0.5 + Vector3.UP * (height + 0.07)), m_dark)
	_collider((a + b) * 0.5 + Vector3.UP * 1.2, Vector3(0.45, 2.4, d.length()), basis)


## Monumental square pillar with a stepped plinth, a chamfered shaft, a
## capital and a caged sodium lamp.
func pillar(base: Vector3, height: float, width := 2.2, lamp := true) -> void:
	block(base + Vector3.UP * 0.6, Vector3(width + 1.0, 1.2, width + 1.0), m_dark)
	block(base + Vector3.UP * 1.35, Vector3(width + 0.5, 0.3, width + 0.5), m_concrete)
	block(base + Vector3.UP * (1.5 + height * 0.5), Vector3(width, height, width), m_concrete)
	# Chamfer strips on the corners and recessed vertical grooves.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			batch.add(Kit.box(Vector3(0.25, height, 0.25)), Transform3D(Basis(Vector3.UP, PI / 4.0), base + Vector3(sx * width * 0.5, 1.5 + height * 0.5, sz * width * 0.5)), m_dark)
	var top := base + Vector3.UP * (1.5 + height)
	block(top + Vector3.UP * 0.4, Vector3(width + 0.8, 0.8, width + 0.8), m_dark)
	block(top + Vector3.UP * 1.3, Vector3(width + 0.3, 1.0, width + 0.3), m_concrete)
	# A pointed finial.
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = width * 0.55
	cone.height = width * 1.8
	cone.radial_segments = 4
	batch.add(cone, Transform3D(Basis(Vector3.UP, PI / 4.0), top + Vector3.UP * (1.8 + width * 0.9)), m_dark)
	if lamp:
		for side in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
			var p: Vector3 = base + Vector3.UP * 4.2 + side * (width * 0.5 + 0.35)
			lamp_cage(p, side)


## A caged sodium lamp on a bracket. Registers a light position.
func lamp_cage(p: Vector3, out: Vector3) -> void:
	var basis := Basis(Vector3.UP, atan2(out.x, out.z))
	batch.add(Kit.box(Vector3(0.12, 0.12, 0.5)), Transform3D(basis, p - out * 0.2), m_rail)
	batch.add(Kit.box(Vector3(0.36, 0.5, 0.36)), Transform3D(basis, p + out * 0.1), m_amber, false)
	for k in 4:
		var a := k * PI / 2.0 + PI / 4.0
		var off := Vector3(cos(a), 0, sin(a)) * 0.22
		batch.add(Kit.box(Vector3(0.04, 0.62, 0.04)), Transform3D(Basis(), p + out * 0.1 + off), m_rail)
	batch.add(Kit.box(Vector3(0.5, 0.06, 0.5)), Transform3D(basis, p + out * 0.1 + Vector3.UP * 0.31), m_rail)
	batch.add(Kit.box(Vector3(0.5, 0.06, 0.5)), Transform3D(basis, p + out * 0.1 - Vector3.UP * 0.31), m_rail)
	lamps.append(p + out * 0.1)


## A wall of pointed gothic arches along a line, `bays` bays, with deep
## recessed panels inside each arch. Built from U-shaped extruded frames.
func arcade(a: Vector3, b: Vector3, height: float, bays: int, depth := 1.6, open := false) -> void:
	var d := b - a
	var len := d.length()
	var along := d / len
	var basis := Basis(Vector3.UP, atan2(d.x, d.z) - PI / 2.0)
	var bay := len / bays
	var pier := 0.9
	var span := bay - pier
	var spring := height * 0.55
	for i in bays:
		var c := a + along * (bay * (i + 0.5))
		# U-shaped frame: piers and a pointed arch head.
		var poly := PackedVector2Array()
		var hw := bay * 0.5
		poly.append(Vector2(-hw, 0))
		poly.append(Vector2(-span * 0.5, 0))
		poly.append(Vector2(-span * 0.5, spring))
		var steps := 10
		var r := span * 0.85
		# Pointed arch: each half is an arc centred on the far side of the opening.
		var cx := -span * 0.5 + r
		var apex_y := spring + sqrt(maxf(r * r - cx * cx, 0.0))
		var half: Array = []
		for k in range(1, steps + 1):
			var x := lerpf(-span * 0.5, 0.0, float(k) / steps)
			half.append(Vector2(x, spring + sqrt(maxf(r * r - (x - cx) * (x - cx), 0.0))))
		for q in half:
			poly.append(q)
		for k in range(half.size() - 2, -1, -1):
			var q: Vector2 = half[k]
			poly.append(Vector2(-q.x, q.y))
		poly.append(Vector2(span * 0.5, spring))
		poly.append(Vector2(span * 0.5, 0))
		poly.append(Vector2(hw, 0))
		poly.append(Vector2(hw, height))
		poly.append(Vector2(-hw, height))
		poly.reverse()
		var mesh := Kit.extrude(poly, depth, 0.05)
		batch.add(mesh, Transform3D(basis, c), m_concrete)
		# Recessed back panel and a slit window with a faint glow.
		if not open:
			var back_n := basis * Vector3(0, 0, -1)
			batch.add(Kit.box(Vector3(span, apex_y, 0.3)), Transform3D(basis, c + back_n * (depth * 0.5 + 0.6) + Vector3.UP * apex_y * 0.5), m_dark)
			batch.add(Kit.box(Vector3(0.35, apex_y * 0.55, 0.05)), Transform3D(basis, c + back_n * (depth * 0.5 + 0.43) + Vector3.UP * apex_y * 0.48), m_amber if (i % 3) == 1 else m_trim, false)
	# Cornice and collision.
	block((a + b) * 0.5 + Vector3.UP * (height + 0.35), Vector3(len + 0.6, 0.7, depth + 0.8), m_dark, false, Basis(Vector3.UP, atan2(d.x, d.z) - PI / 2.0))
	if not open:
		_collider((a + b) * 0.5 + Vector3.UP * height * 0.5, Vector3(len, height, depth + 1.2), Basis(Vector3.UP, atan2(d.x, d.z) - PI / 2.0))


func banner(top: Vector3, width: float, length: float, facing_yaw: float) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(width, length)
	quad.subdivide_depth = 8
	quad.subdivide_width = 2
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.material_override = Atmosphere.banner_material()
	mi.transform = Transform3D(Basis(Vector3.UP, facing_yaw), top - Vector3.UP * length * 0.5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	banners.append(mi)
	# Hanging rod.
	batch.add(Kit.box(Vector3(width + 0.3, 0.1, 0.1)), Transform3D(Basis(Vector3.UP, facing_yaw), top + Vector3.UP * 0.05), m_trim)


func warning_light(p: Vector3) -> void:
	batch.add(Kit.box(Vector3(0.18, 0.18, 0.18)), Transform3D(Basis(), p), m_red, false)


func sign_text(text: String, at: Vector3, yaw: float, size: float, color: Color, vertical := false, glow := 3.0) -> Label3D:
	var l := Label3D.new()
	l.text = text if not vertical else "\n".join(text.split(""))
	l.font = load("res://assets/fonts/NotoSerifJP-Bold-subset.otf")
	l.font_size = 128
	l.pixel_size = size / 128.0
	l.modulate = color * glow
	l.modulate.a = 1.0
	l.outline_size = 0
	l.shaded = false
	l.double_sided = false
	l.line_spacing = -16.0
	l.transform = Transform3D(Basis(Vector3.UP, yaw), at)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(l)
	return l


func painted_text(text: String, at: Vector3, yaw: float, size: float, alpha := 0.55, flat := false) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = load("res://assets/fonts/NotoSerifJP-Bold-subset.otf")
	l.font_size = 128
	l.pixel_size = size / 128.0
	l.modulate = Color(0.82, 0.8, 0.78, alpha)
	l.shaded = true
	l.double_sided = false
	l.outline_size = 0
	var b := Basis(Vector3.UP, yaw)
	if flat:
		b = b * Basis(Vector3.RIGHT, -PI / 2.0)
	l.transform = Transform3D(b, at)
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(l)
	return l


## Hazard chevrons marking a wall-jump surface.
func chevrons(center: Vector3, normal: Vector3, height: float) -> void:
	var yaw := atan2(normal.x, normal.z)
	var basis := Basis(Vector3.UP, yaw)
	var n := int(height / 0.9)
	for i in n:
		var y := center.y - height * 0.5 + 0.45 + i * 0.9
		for s in [-1.0, 1.0]:
			var b := basis * Basis(Vector3.FORWARD, s * 0.7)
			batch.add(Kit.box(Vector3(0.5, 0.09, 0.03)), Transform3D(b, Vector3(center.x, y, center.z) + basis * Vector3(s * 0.18, 0, 0) + normal * 0.02), m_chevron, false)


# --- Sections --------------------------------------------------------------------------------

func _plaza() -> void:
	# The court floor.
	slab(-24, 24, -16, 26, PLAZA_Y, 1.0, m_stone)
	# A recessed central medallion: a darker ring of stone set into the floor.
	var ring := Kit.lathe(PackedVector2Array([Vector2(5.0, 0.0), Vector2(5.0, 0.02), Vector2(5.6, 0.02), Vector2(5.6, 0.0)]), 48)
	batch.add(ring, Transform3D(Basis(), Vector3(0, 0.0, 4)), m_dark, false)
	var ring2 := Kit.lathe(PackedVector2Array([Vector2(1.2, 0.0), Vector2(1.2, 0.02), Vector2(1.5, 0.02), Vector2(1.5, 0.0)]), 32)
	batch.add(ring2, Transform3D(Basis(), Vector3(0, 0.0, 4)), m_dark, false)
	for k in 8:
		var a := k * PI / 4.0
		batch.add(Kit.box(Vector3(0.12, 0.02, 3.4)), Transform3D(Basis(Vector3.UP, a), Vector3(0, 0.01, 4) + Vector3(sin(a), 0, cos(a)) * 3.3), m_dark, false)
	painted_text("訓練区域", Vector3(-2.5, 0.025, 12.0), 0.0, 2.2, 0.32, true)

	# South balustrade over the drop to the city.
	parapet(Vector3(-24, 0, 26), Vector3(-3, 0, 26))
	parapet(Vector3(3, 0, 26), Vector3(24, 0, 26))
	# The gap is a viewing bay with its own railing set further out.
	slab(-3, 3, 26, 29, PLAZA_Y, 1.0, m_stone)
	railing(Vector3(-3, 0, 29), Vector3(3, 0, 29))
	railing(Vector3(-3, 0, 26.2), Vector3(-3, 0, 29))
	railing(Vector3(3, 0, 26.2), Vector3(3, 0, 29))
	# Undercroft below the plaza: the platform stands on huge legs over the drop.
	for x in [-22.0, -8.0, 8.0, 22.0]:
		block(Vector3(x, -22, 24), Vector3(4, 43, 4), m_dark, false)
	block(Vector3(0, -2.5, 25), Vector3(50, 4, 3), m_dark, false)

	# East and west arcades framing the court.
	arcade(Vector3(-25.5, 0, 26), Vector3(-25.5, 0, -16), 11.0, 6)
	arcade(Vector3(25.5, 0, -16), Vector3(25.5, 0, 26), 11.0, 6)

	# Four lamp pillars.
	for p in [Vector3(-12, 0, 18), Vector3(12, 0, 18), Vector3(-12, 0, -2), Vector3(12, 0, -2)]:
		pillar(p, 9.0)


func _bastion() -> void:
	# Terrace across the north, y 6, z -16 .. -42.
	slab(-26, 26, -42, -16, TERRACE_Y, 6.0, m_stone)
	# Its south face: a wall of deep recesses and buttresses rising from the plaza.
	for i in 9:
		var x := -24.0 + i * 6.0
		if absf(x) < 5.5:
			continue
		block(Vector3(x, 3.0, -15.6), Vector3(1.4, 6.0, 1.2), m_dark)
		block(Vector3(x, 6.6, -15.6), Vector3(1.6, 1.2, 1.4), m_concrete, false)
	for i in 8:
		var x := -21.0 + i * 6.0
		if absf(x) < 6.0:
			continue
		batch.add(Kit.box(Vector3(3.2, 4.2, 0.4)), Transform3D(Basis(), Vector3(x, 2.6, -15.8)), m_dark)
		batch.add(Kit.box(Vector3(0.5, 2.2, 0.06)), Transform3D(Basis(), Vector3(x, 2.4, -15.55)), m_amber if i % 2 == 0 else m_trim, false)
	painted_text("CED 07", Vector3(17.5, 3.2, -15.9), 0.0, 3.0, 0.42)
	painted_text("CED 07", Vector3(-17.5, 3.2, -15.9), 0.0, 3.0, 0.42)
	# Grand stair, z -6 (plaza) up to z -16 (terrace), flanked by balustrades.
	stairs(-4.5, 4.5, -5.0, -16.0, PLAZA_Y, TERRACE_Y, m_stone)
	for sx in [-5.1, 5.1]:
		block(Vector3(sx, 3.0, -10.5), Vector3(1.2, 6.0, 11.0), m_concrete, false)
		# Sloped capping following the stair.
		var b := Basis(Vector3.RIGHT, atan2(TERRACE_Y, 11.0))
		block(Vector3(sx, 3.4, -10.5), Vector3(1.4, 0.3, 12.6), m_dark, false, b)
		_collider(Vector3(sx, 4.0, -10.5), Vector3(1.2, 8.0, 11.0))
		lamp_cage(Vector3(sx, 2.3, -5.6), Vector3(0, 0, 1))
	# Terrace parapets, with deliberate gaps: drop-down shortcuts to the plaza.
	# (x -24.5 .. -19.5 is left open for the west walkway's stair.)
	parapet(Vector3(-26, TERRACE_Y, -16), Vector3(-24.6, TERRACE_Y, -16))
	parapet(Vector3(-14, TERRACE_Y, -16), Vector3(-5.6, TERRACE_Y, -16))
	parapet(Vector3(5.6, TERRACE_Y, -16), Vector3(9.5, TERRACE_Y, -16))
	parapet(Vector3(14, TERRACE_Y, -16), Vector3(18, TERRACE_Y, -16))
	# Gap at x -24.6..-14 is where the west walkway meets the terrace; gap at
	# 9.5..14 is the wall-jump shaft's top and a drop-down shortcut; 18..26 is
	# where the east gantry ramp arrives.
	banner(Vector3(-11.0, TERRACE_Y - 0.4, -15.4), 2.2, 5.0, 0.0)
	banner(Vector3(11.0, TERRACE_Y - 0.4, -15.4), 2.2, 5.0, 0.0)
	# Ventilation stacks and service housings on the terrace: cover and landmarks.
	for p in [Vector3(-18, TERRACE_Y, -26), Vector3(20, TERRACE_Y, -24)]:
		vent_stack(p)
	block(Vector3(-6, TERRACE_Y + 0.9, -24), Vector3(3.0, 1.8, 2.0), m_metal)
	block(Vector3(6.5, TERRACE_Y + 0.7, -22), Vector3(2.0, 1.4, 2.0), m_metal)


func vent_stack(p: Vector3) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.4
	cyl.bottom_radius = 1.6
	cyl.height = 5.0
	cyl.radial_segments = 16
	batch.add(cyl, Transform3D(Basis(), p + Vector3.UP * 2.5), m_metal)
	_collider(p + Vector3.UP * 2.5, Vector3(2.8, 5.0, 2.8))
	for i in 5:
		var ring := CylinderMesh.new()
		ring.top_radius = 1.65
		ring.bottom_radius = 1.65
		ring.height = 0.18
		ring.radial_segments = 16
		batch.add(ring, Transform3D(Basis(), p + Vector3.UP * (0.6 + i * 1.0)), m_rail)
	var cap := CylinderMesh.new()
	cap.top_radius = 0.6
	cap.bottom_radius = 1.5
	cap.height = 0.8
	cap.radial_segments = 16
	batch.add(cap, Transform3D(Basis(), p + Vector3.UP * 5.4), m_dark)
	warning_light(p + Vector3.UP * 5.9)


func _west_route() -> void:
	# Long ramp up the west side: plaza (z 22) to the walkway (z 4).
	ramp(-23.5, -19.5, 22.0, 4.0, PLAZA_Y, WEST_Y, m_stone)
	railing(Vector3(-19.4, 0.0, 22.0), Vector3(-19.4, WEST_Y, 4.0), 1.05, false)
	# The ramp's inner side wall (so it reads as a structure, not a plank).
	var wall_b := Basis(Vector3.RIGHT, atan2(WEST_Y, 18.0))
	block(Vector3(-19.4, WEST_Y * 0.5 - 1.2, 13.0), Vector3(0.4, 2.0, 18.6), m_dark, false, wall_b)
	# Walkway deck on piers.
	slab(-24.5, -18.5, -16, 4.0, WEST_Y, 0.7, m_metal)
	for z in [2.0, -4.0, -10.0]:
		block(Vector3(-21.5, WEST_Y * 0.5 - 0.35, z), Vector3(1.2, WEST_Y - 0.7, 1.2), m_concrete)
	railing(Vector3(-18.5, WEST_Y, 4.0), Vector3(-18.5, WEST_Y, -15.5))
	# Short stair from the walkway up to the terrace.
	stairs(-24.5, -19.5, -12.0, -16.0, WEST_Y, TERRACE_Y, m_stone)
	lamp_cage(Vector3(-18.7, WEST_Y + 2.4, -6.0), Vector3(1, 0, 0))
	banner(Vector3(-25.0, 10.0, -4.0), 2.0, 6.5, PI / 2.0)
	banner(Vector3(-25.0, 10.0, 10.0), 2.0, 6.5, PI / 2.0)
	sign_text("鉄の聖歌隊", Vector3(-24.6, 9.5, 17.0), PI / 2.0, 1.3, Color(1.0, 0.2, 0.15), true, 2.2)


func _east_route() -> void:
	# Stepping blocks: a jump, a jump, then a ledge to climb.
	block(Vector3(15.0, 0.6, 9.0), Vector3(3.0, 1.2, 3.0), m_metal)
	block(Vector3(18.5, 1.2, 6.0), Vector3(3.0, 2.4, 3.0), m_metal)
	# East Watch: a raised platform on legs with a guard booth.
	slab(19.0, 24.5, -4.5, 2.0, EAST_Y, 0.6, m_metal)
	block(Vector3(21.75, EAST_Y * 0.5 - 0.3, -1.25), Vector3(5.5, EAST_Y - 0.6, 6.5), m_dark)
	railing(Vector3(24.5, EAST_Y, 2.0), Vector3(24.5, EAST_Y, -4.5))
	block(Vector3(23.2, EAST_Y + 1.4, 0.8), Vector3(2.2, 2.8, 2.2), m_dark)
	batch.add(Kit.box(Vector3(1.4, 0.6, 0.05)), Transform3D(Basis(), Vector3(23.2, EAST_Y + 2.0, -0.33)), m_cyan, false)
	lamp_cage(Vector3(19.1, EAST_Y + 2.6, -1.0), Vector3(-1, 0, 0))
	# The gap (z -4.5 .. -8): jump it to reach the East Gantry.
	slab(19.0, 24.5, -14.0, -8.0, EAST_Y, 0.5, m_metal)
	for z in [-9.0, -13.0]:
		block(Vector3(21.75, EAST_Y * 0.5 - 0.25, z), Vector3(1.0, EAST_Y - 0.5, 1.0), m_concrete)
	railing(Vector3(24.5, EAST_Y, -8.0), Vector3(24.5, EAST_Y, -14.0))
	# Gantry ramp up to the terrace.
	ramp(19.5, 24.0, -14.0, -16.0, EAST_Y, TERRACE_Y, m_metal, 0.5)
	warning_light(Vector3(19.0, EAST_Y + 0.15, -4.4))
	warning_light(Vector3(19.0, EAST_Y + 0.15, -8.1))
	# Wall-jump shaft against the terrace face: two marked walls 2.4 m apart.
	block(Vector3(10.0, 3.0, -13.0), Vector3(0.8, 6.0, 4.0), m_metal, true, Basis(), "wall_jump")
	block(Vector3(13.2, 3.0, -13.0), Vector3(0.8, 6.0, 4.0), m_metal, true, Basis(), "wall_jump")
	chevrons(Vector3(10.42, 3.0, -13.0), Vector3(1, 0, 0), 5.5)
	chevrons(Vector3(12.78, 3.0, -13.0), Vector3(-1, 0, 0), 5.5)
	sign_text("非常口", Vector3(11.6, 6.8, -11.0), 0.0, 0.7, Color(1.0, 0.6, 0.2), false, 2.0)
	sign_text("放送中", Vector3(25.0, 9.0, 12.0), -PI / 2.0, 1.2, Color(1.0, 0.18, 0.12), true, 2.2)


func _high_level() -> void:
	# Relay platform (east), y 12, reached by a stair from the terrace.
	stairs(14.0, 17.0, -18.0, -28.0, TERRACE_Y, HIGH_Y, m_metal)
	railing(Vector3(17.1, TERRACE_Y, -18.0), Vector3(17.1, HIGH_Y, -28.0), 1.05, false)
	slab(10.0, 18.0, -36.0, -28.0, HIGH_Y, 0.8, m_metal)
	for p in [Vector3(10.6, 0, -28.6), Vector3(17.4, 0, -28.6), Vector3(10.6, 0, -35.4), Vector3(17.4, 0, -35.4)]:
		block(Vector3(p.x, (TERRACE_Y + HIGH_Y - 0.8) * 0.5, p.z), Vector3(1.0, HIGH_Y - 0.8 - TERRACE_Y, 1.0), m_concrete)
	railing(Vector3(18.0, HIGH_Y, -28.0), Vector3(18.0, HIGH_Y, -36.0))
	railing(Vector3(10.0, HIGH_Y, -36.0), Vector3(18.0, HIGH_Y, -36.0))
	dish(Vector3(15.5, HIGH_Y, -34.0), 2.2, deg_to_rad(200.0), deg_to_rad(35.0))
	lamp_cage(Vector3(10.2, HIGH_Y + 2.0, -29.0), Vector3(0, 0, 1))
	# High bridge west, in front of the Face.
	slab(-14.0, 10.0, -33.2, -30.8, HIGH_Y, 0.5, m_metal)
	railing(Vector3(-14.0, HIGH_Y, -30.8), Vector3(10.0, HIGH_Y, -30.8))
	railing(Vector3(-14.0, HIGH_Y, -33.2), Vector3(10.0, HIGH_Y, -33.2))
	# Truss under the bridge.
	for i in 9:
		var x := -12.0 + i * 3.0
		batch.add(Kit.box(Vector3(0.15, 1.4, 0.15)), Transform3D(Basis(Vector3.FORWARD, 0.6 if i % 2 == 0 else -0.6), Vector3(x, HIGH_Y - 0.9, -30.9)), m_rail)
		batch.add(Kit.box(Vector3(0.15, 1.4, 0.15)), Transform3D(Basis(Vector3.FORWARD, 0.6 if i % 2 == 0 else -0.6), Vector3(x, HIGH_Y - 0.9, -33.1)), m_rail)
	batch.add(Kit.box(Vector3(24, 0.15, 0.15)), Transform3D(Basis(), Vector3(-2, HIGH_Y - 1.6, -30.9)), m_rail)
	batch.add(Kit.box(Vector3(24, 0.15, 0.15)), Transform3D(Basis(), Vector3(-2, HIGH_Y - 1.6, -33.1)), m_rail)
	# West tower top, y 12, on a solid shaft standing on the terrace.
	slab(-22.0, -14.0, -36.0, -28.0, HIGH_Y, 0.8, m_metal)
	block(Vector3(-18.0, (TERRACE_Y + HIGH_Y - 0.8) * 0.5, -32.0), Vector3(5.0, HIGH_Y - 0.8 - TERRACE_Y, 5.0), m_concrete)
	railing(Vector3(-22.0, HIGH_Y, -36.0), Vector3(-14.0, HIGH_Y, -36.0))
	railing(Vector3(-22.0, HIGH_Y, -28.0), Vector3(-22.0, HIGH_Y, -36.0))
	# The south edge of the west tower is open: drop down to the terrace.
	block(Vector3(-20.5, HIGH_Y + 1.6, -34.5), Vector3(2.2, 3.2, 2.2), m_dark)
	warning_light(Vector3(-20.5, HIGH_Y + 3.35, -34.5))
	dish(Vector3(-16.0, HIGH_Y, -35.0), 1.6, deg_to_rad(150.0), deg_to_rad(25.0))


func dish(base: Vector3, radius: float, yaw: float, tilt: float) -> void:
	block(base + Vector3.UP * 0.9, Vector3(0.5, 1.8, 0.5), m_rail)
	var prof := PackedVector2Array()
	for i in 9:
		var r := radius * i / 8.0
		prof.append(Vector2(r, r * r / (4.0 * radius * 0.55)))
	var bowl := Kit.lathe(prof, 24)
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI / 2.0 - tilt)
	var center := base + Vector3.UP * (1.8 + radius * 0.6)
	var m := Kit.mat("dish", Color(0.55, 0.55, 0.58), 0.45, 0.3)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	batch.add(bowl, Transform3D(b, center), m)
	batch.add(Kit.box(Vector3(0.06, 0.06, radius * 1.1)), Transform3D(b * Basis(Vector3.RIGHT, -PI / 2.0), center + b * Vector3(0, radius * 0.55, 0)), m_rail)


## The relay hall: the monumental building behind the terrace, with the
## stone Face set into its facade, banners either side, ribbed walls and the
## transmission mast on its roof.
func _relay_hall() -> void:
	var front := -42.0
	var top := 40.0
	block(Vector3(0, (TERRACE_Y + top) * 0.5, front - 14.0), Vector3(30, top - TERRACE_Y, 28), m_concrete)
	# Ribs.
	for i in 11:
		var x := -15.0 + i * 3.0
		if absf(x) < 7.0:
			continue
		block(Vector3(x, (TERRACE_Y + top) * 0.5, front + 0.4), Vector3(0.9, top - TERRACE_Y, 0.8), m_dark, false)
	# The niche around the Face, and the Face.
	block(Vector3(0, 7.5, front + 0.3), Vector3(14.0, 3.0, 0.6), m_dark, false)
	for sx in [-6.6, 6.6]:
		block(Vector3(sx, 20.0, front + 0.6), Vector3(1.4, 26.0, 1.2), m_dark, false)
	block(Vector3(0, 33.5, front + 0.6), Vector3(14.6, 1.6, 1.2), m_dark, false)
	var face := face_relief(12.0, 16.0, 3.4)
	batch.add(face, Transform3D(Basis(), Vector3(0, 21.0, front)), Kit.concrete(Color(0.86, 0.84, 0.88), "face_stone"))
	# Uplights for the Face.
	lamps.append(Vector3(-4.0, 8.6, front + 2.5))
	lamps.append(Vector3(4.0, 8.6, front + 2.5))
	block(Vector3(-4.0, 8.4, front + 2.4), Vector3(0.8, 0.5, 0.8), m_amber, false)
	block(Vector3(4.0, 8.4, front + 2.4), Vector3(0.8, 0.5, 0.8), m_amber, false)
	banner(Vector3(-9.6, 31.0, front + 0.9), 3.0, 14.0, 0.0)
	banner(Vector3(9.6, 31.0, front + 0.9), 3.0, 14.0, 0.0)
	# Crown: crenellations and the mast.
	for i in 10:
		block(Vector3(-13.5 + i * 3.0, top + 0.8, front - 0.5), Vector3(1.6, 1.6, 1.0), m_dark, false)
	var mast_base := Vector3(0, top, front - 14.0)
	for i in 4:
		var h := 6.0 + i * 6.0
		var w := 3.0 - i * 0.6
		block(mast_base + Vector3.UP * (h - 3.0), Vector3(w, 6.0, w), m_metal, false)
	block(mast_base + Vector3.UP * 30.0, Vector3(0.4, 12.0, 0.4), m_rail, false)
	warning_light(mast_base + Vector3.UP * 36.2)
	warning_light(mast_base + Vector3(1.0, 18.0, 1.0))
	warning_light(mast_base + Vector3(-1.0, 18.0, -1.0))
	dish(mast_base + Vector3(3.5, 0.0, 5.0), 3.0, deg_to_rad(20.0), deg_to_rad(20.0))
	dish(mast_base + Vector3(-4.0, 0.0, 4.0), 2.4, deg_to_rad(-30.0), deg_to_rad(40.0))
	sign_text("第七送信局", Vector3(-12.6, 24.0, front + 1.0), 0.0, 1.5, Color(1.0, 0.25, 0.15), true, 1.8)
	# Flanking towers either side of the hall (scenery beyond the terrace).
	for sx in [-1.0, 1.0]:
		block(Vector3(sx * 26.0, 25.0, -50.0), Vector3(10.0, 50.0, 12.0), m_concrete, false)
		block(Vector3(sx * 26.0, 52.0, -50.0), Vector3(7.0, 4.0, 9.0), m_dark, false)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 3.6
		cone.height = 14.0
		cone.radial_segments = 4
		batch.add(cone, Transform3D(Basis(Vector3.UP, PI / 4.0), Vector3(sx * 26.0, 61.0, -50.0)), m_dark)
		warning_light(Vector3(sx * 26.0, 68.2, -50.0))


## The Face: a serene stone face with closed eyes, sculpted as a height field.
func face_relief(width: float, height: float, depth: float) -> ArrayMesh:
	var cols := 56
	var rows := 72
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var g := func(u: float, v: float, cu: float, cv: float, su: float, sv: float) -> float:
		return exp(-((u - cu) * (u - cu)) / (2.0 * su * su) - ((v - cv) * (v - cv)) / (2.0 * sv * sv))
	var h := func(u: float, v: float) -> float:
		# u across (-1..1), v up (-1..1).
		var e := 1.0 - (u / 0.82) * (u / 0.82) - (v / 1.0) * (v / 1.0)
		var dome := sqrt(maxf(e, 0.0)) * 0.55
		var z := dome
		var au := absf(u)
		z += 0.1 * g.call(u, v, 0.0, 0.34, 0.6, 0.06)            # brow
		z -= 0.12 * g.call(au, v, 0.33, 0.17, 0.13, 0.07)       # eye sockets
		z += 0.07 * g.call(au, v, 0.33, 0.16, 0.11, 0.035)      # closed lids
		z -= 0.03 * g.call(au, v, 0.33, 0.135, 0.12, 0.008)     # lash line
		z += 0.2 * g.call(u, v, 0.0, -0.02, 0.07, 0.22)         # nose bridge
		z += 0.12 * g.call(u, v, 0.0, -0.26, 0.1, 0.07)         # nose tip
		z += 0.05 * g.call(au, v, 0.1, -0.3, 0.05, 0.04)        # nostril wings
		z += 0.06 * g.call(au, v, 0.45, -0.12, 0.14, 0.16)      # cheekbones
		z += 0.06 * g.call(u, v, 0.0, -0.49, 0.2, 0.04)         # upper lip
		z -= 0.035 * g.call(u, v, 0.0, -0.545, 0.2, 0.012)      # mouth line
		z += 0.07 * g.call(u, v, 0.0, -0.6, 0.17, 0.045)        # lower lip
		z += 0.08 * g.call(u, v, 0.0, -0.82, 0.22, 0.09)        # chin
		z -= 0.04 * g.call(u, v, 0.0, -0.4, 0.05, 0.04)         # philtrum
		# A weathered crack down one side.
		z -= 0.02 * g.call(u, v, 0.55 + v * 0.08, 0.1, 0.01, 0.6)
		return z * (1.0 if e > -0.05 else 0.0)
	var pts: Array = []
	for r in rows + 1:
		var row: Array = []
		var v := lerpf(-1.08, 1.08, float(r) / rows)
		for c in cols + 1:
			var u := lerpf(-0.95, 0.95, float(c) / cols)
			var z: float = h.call(u, v)
			row.append(Vector3(u * width * 0.5, v * height * 0.5, z * depth))
		pts.append(row)
	for r in rows:
		for c in cols:
			Kit._quad(st, pts[r][c], pts[r + 1][c], pts[r + 1][c + 1], pts[r][c + 1])
	st.generate_normals()
	return st.commit()


func _props() -> void:
	# Cargo and service crates on the plaza: cover, and high ground for combat.
	for p in [Vector3(-8.5, 0, 9.0), Vector3(-9.6, 0, 7.6), Vector3(8.0, 0, -9.0)]:
		block(p + Vector3.UP * 0.6, Vector3(1.2, 1.2, 1.2), m_metal)
	block(Vector3(-15.0, 0.75, -9.0), Vector3(3.0, 1.5, 1.6), m_metal)
	block(Vector3(-15.0, 2.1, -9.0), Vector3(1.6, 1.2, 1.6), m_metal)
	# Low stone benches.
	for p in [Vector3(-6.0, 0, 20.5), Vector3(6.0, 0, 20.5)]:
		block(p + Vector3.UP * 0.25, Vector3(3.2, 0.5, 0.8), m_concrete)
	# Hanging cables between the lamp pillars and the arcades.
	cable(Vector3(-12, 13.2, 18), Vector3(12, 13.2, 18), 2.4)
	cable(Vector3(-12, 13.2, -2), Vector3(12, 13.2, -2), 2.4)
	cable(Vector3(-12, 12.6, 18), Vector3(-12, 12.6, -2), 1.6)
	cable(Vector3(12, 12.6, 18), Vector3(12, 12.6, -2), 1.6)
	cable(Vector3(-25.5, 11.0, 6), Vector3(-12, 12.6, 8), 1.4)
	cable(Vector3(25.5, 11.0, 6), Vector3(12, 12.6, 8), 1.4)
	cable(Vector3(-12, 13.0, -2), Vector3(-6.6, 30.0, -41.0), 3.0)
	cable(Vector3(12, 13.0, -2), Vector3(6.6, 30.0, -41.0), 3.0)
	# Guide lights along the traversal route: small amber floor studs.
	var route := [
		Vector3(-21.5, 0.02, 21.5), Vector3(-21.5, WEST_Y * 0.25, 17.5), Vector3(-21.5, WEST_Y * 0.5, 13.0),
		Vector3(-21.5, WEST_Y * 0.75, 8.5), Vector3(-21.5, WEST_Y + 0.02, 0.0), Vector3(-21.5, WEST_Y + 0.02, -8.0),
		Vector3(15.0, 1.22, 9.0), Vector3(18.5, 2.42, 6.0), Vector3(21.0, EAST_Y + 0.02, -3.8), Vector3(21.0, EAST_Y + 0.02, -8.6),
	]
	for p in route:
		batch.add(Kit.box(Vector3(0.3, 0.04, 0.3)), Transform3D(Basis(), p), m_amber, false)


## A sagging cable from a to b, as a thin tube along a catenary-like curve.
func cable(a: Vector3, b: Vector3, sag: float) -> void:
	var n := 14
	var prev := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)
		var d := p - prev
		batch.add(Kit.limb(d.length(), 0.03, 0.03, 1.0, 5, 1), Transform3D(Kit.basis_y(d, Vector3.UP if absf(d.normalized().y) < 0.9 else Vector3.FORWARD), prev), m_rail, false)
		prev = p


func _bake_navigation() -> void:
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	nm.agent_radius = 0.5
	nm.agent_height = 2.0
	nm.agent_max_climb = 0.5
	nm.agent_max_slope = 46.0
	nm.region_min_size = 4.0
	nm.filter_baking_aabb = AABB(Vector3(-27, -1, -44), Vector3(54, 16, 75))
	NavigationServer3D.map_set_cell_size(get_world_3d().navigation_map, 0.25)
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map, 0.25)
	nav_region.navigation_mesh = nm
	nav_region.bake_navigation_mesh(false)
