class_name Batcher
extends RefCounted
## Collects static meshes by material and commits one MeshInstance3D per
## material. The court is built from hundreds of modular pieces; merging them
## keeps draw calls in the low dozens, which matters on integrated graphics.
## Materials are world-space triplanar, so merged pieces never show seams.

var _tools: Dictionary = {}  # material -> SurfaceTool
var _shadows: Dictionary = {}


func add(mesh: Mesh, xf: Transform3D, material: Material, cast_shadow := true) -> void:
	if not _tools.has(material):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tools[material] = st
		_shadows[material] = cast_shadow
	var tool: SurfaceTool = _tools[material]
	for surface in mesh.get_surface_count():
		tool.append_from(mesh, surface, xf)


func commit(parent: Node, name_prefix := "batch") -> Array:
	var out: Array = []
	var i := 0
	for material in _tools:
		var st: SurfaceTool = _tools[material]
		var mesh := st.commit()
		var mi := MeshInstance3D.new()
		mi.name = "%s_%d" % [name_prefix, i]
		mi.mesh = mesh
		mi.material_override = material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _shadows[material] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		out.append(mi)
		i += 1
	_tools.clear()
	return out
