class_name Fx
extends RefCounted
## Tiny hand-made effects: chunky quads, no particle systems, no fill-rate surprises.
static var _box: BoxMesh; static var _mats := {}
## shared: nobody may recolour one of these afterwards
static func _mat(c: String, a := 1.0) -> StandardMaterial3D:
	var key := c + str(a); if _mats.has(key): return _mats[key]
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(c, a); m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if a < 1: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mats[key] = m; return m
## The first time a graphics card meets a new kind of effect it stops to think. Better behind the black, before the first blow, than during it.
static func warm(p: Node, at: Vector3) -> void:
	burst(p, at, "#ffffff", 2); bolt(p, at, at + Vector3(.1, .1, 0), "#ffffff"); ring(p, at, "#ffffff", .1); var m := MeshInstance3D.new(); m.mesh = BoxMesh.new(); m.scale = Vector3.ONE * .02; m.material_override = _mat("#ffffff", .3); p.add_child(m); m.global_position = at; m.create_tween().tween_callback(m.queue_free).set_delay(.3)
static func burst(p: Node, at: Vector3, col: String, n: int) -> void:
	var b := Burst.new(); b.setup(at, col, n); p.add_child(b)
class Burst extends Node3D:
	var v: Array = []; var t := 0.0; var mm := MultiMesh.new()
	func setup(at: Vector3, col: String, n: int) -> void:
		if Fx._box == null: Fx._box = BoxMesh.new(); Fx._box.size = Vector3(.035, .035, .035)
		mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Fx._box; mm.instance_count = n; var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = Fx._mat(col); add_child(i); position = at
		for k in n: v.append([Vector3.ZERO, Vector3(randf_range(-1, 1), randf_range(0, 1.4), randf_range(-1, 1)) * randf_range(1.2, 3.0)]); mm.set_instance_transform(k, Transform3D())
	func _process(d: float) -> void:
		t += d; if t > .5: queue_free(); return
		for k in v.size(): v[k][1].y -= 9 * d; v[k][0] += v[k][1] * d; mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * (1.4 - t * 2.4)), v[k][0]))
static func bolt(p: Node, a: Vector3, b: Vector3, col: String) -> void:
	var im := ImmediateMesh.new(); var m := MeshInstance3D.new(); m.mesh = im; m.material_override = _mat(col); p.add_child(m); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var d := (b - a); var s := d.cross(Vector3.UP).normalized(); var q := a; var n := maxi(3, int(d.length() / .8))
	for i in range(1, n + 1):
		var e := a + d * (float(i) / n) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .09 if i < n else Vector3.ZERO)
		for w: Vector3 in [s * .022, Vector3.UP * .022]: for x: Vector3 in [q - w, q + w, e + w, q - w, e + w, e - w]: im.surface_add_vertex(x)
		q = e
	im.surface_end(); burst(p, b, col, 10); var tw := m.create_tween(); tw.tween_interval(.11); tw.tween_callback(m.queue_free)
static func ring(p: Node, at: Vector3, col: String, r: float) -> void:
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP); for i in 25: im.surface_add_vertex(Vector3(cos(TAU * i / 24), 0, sin(TAU * i / 24)))
	im.surface_end(); var m := MeshInstance3D.new(); m.mesh = im; m.material_override = _mat(col); p.add_child(m); m.global_position = at + Vector3(0, .05, 0); m.scale = Vector3.ONE * .1; var tw := m.create_tween(); tw.tween_property(m, "scale", Vector3.ONE * r, .45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); tw.tween_callback(m.queue_free)
static func coin(p: Node, a: Vector3, b: Vector3, done: Callable) -> void:
	var m := MeshInstance3D.new(); m.mesh = CharacterModel.gear_mesh("w_coin"); m.material_override = _mat("#e8c878"); p.add_child(m); m.global_position = a; var tw := m.create_tween(); var L := clampf(a.distance_to(b) / 14.0, .12, .8); tw.tween_method(func(u: float) -> void: m.global_position = a.lerp(b, u) + Vector3(0, sin(u * PI) * L * 1.1, 0); m.rotation = Vector3(u * 14, u * 5, 0), 0.0, 1.0, L); tw.tween_callback(func() -> void: done.call(b)); tw.tween_interval(3.0); tw.tween_callback(m.queue_free)
