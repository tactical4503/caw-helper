class_name Dyn
extends MeshInstance3D
## A single movable prop. Mesh built from the same Blender parts, cached per id.
static var cache := {}
var m := ShaderMaterial.new(); var zone := "out"; var _t := 0.0; var fixed := false
func _init(id := "", tint := Color.WHITE) -> void:
	m.shader = preload("res://shaders/dyn.gdshader"); m.set_shader_parameter("tex", Lib.world_tex); material_override = m; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if id != "": mesh = make(id, tint)
static func make(id: String, tint := Color.WHITE) -> ArrayMesh:
	var k := id + tint.to_html()
	if not cache.has(k) and id.begins_with("sheet_"): # loose papers and a tin: small things built on the spot
		var z = Kit.new("tmp"); var ly := id.trim_prefix("sheet_")
		if ly == "tins": z.block(Vector3(0, .035, 0), Vector3(.13, .07, .09), "tins", tint, 8, false)
		else:
			for i in 3: var a := Vector3.RIGHT.rotated(Vector3.UP, (i - 1) * .35) * .2; var d := Vector3.BACK.rotated(Vector3.UP, (i - 1) * .35) * .14; z.grid(Vector3(.05 * (i - 1), .012 + i * .006, .02 * i) - a / 2 - d / 2, a, d, Vector3.UP, ly, tint, .5, 1.0, 0, Callable(), Vector2.ZERO, true)
		cache[k] = from_kit(z); z.free()
	if not cache.has(k): var q = Kit.new("tmp"); q.prop(id, Vector3.ZERO, 0, {c = tint.to_html(false), col = false}); cache[k] = from_kit(q); q.free()
	return cache[k]
static func from_kit(q: Kit) -> ArrayMesh:
	var B: Kit.Buf = q.bufs[0]; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = B.P; a[Mesh.ARRAY_NORMAL] = B.N; a[Mesh.ARRAY_TEX_UV] = B.U; a[Mesh.ARRAY_TEX_UV2] = B.L; a[Mesh.ARRAY_COLOR] = B.C; a[Mesh.ARRAY_INDEX] = B.I
	var x := ArrayMesh.new(); x.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); q.body.free(); q.mi.free(); return x
func _ready() -> void: # a tin on a step is nothing at all from fifty metres
	if visibility_range_end <= 0 and mesh: visibility_range_end = clampf(mesh.get_aabb().get_longest_axis_size() * scale.x * 42.0, 20.0, 80.0)
func relight() -> void:
	var g = LightField.gather(global_position + Vector3.UP * .5, zone); var s: Vector3 = g.amb
	for c: Vector3 in g.col: s += c * .75
	m.set_shader_parameter("dl", s)
func _process(d: float) -> void:
	if fixed: set_process(false)
	_t -= d
	if _t <= 0: _t = .3 + randf() * .1; relight()
func glow(x: float) -> void: m.set_shader_parameter("glow", x)
