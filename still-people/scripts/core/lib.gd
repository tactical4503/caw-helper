extends Node
## Shared art library: texture arrays, shaders, icons and every mesh exported from Blender.
var world_layers := {}
var actor_layers := {}
var world_tex: Texture2DArray
var actor_tex: Texture2DArray
var sh_world: Shader = preload("res://shaders/world.gdshader")
var sh_actor: Shader = preload("res://shaders/actor.gdshader")
var sh_shadow: Shader = preload("res://shaders/shadow.gdshader")
var world_mat: ShaderMaterial
var icons: Texture2D = preload("res://assets/tex/icons.png")
var icon_names: Array = []; var card_names: Array = []; var cards: Texture2D = preload("res://assets/tex/cards.png")
var eyes := {}                       # where each painted iris sits
var _ink: Image; var _cov := {}      # the actor sheet on the CPU, for shapes that need to know where they are solid
var _meshes := {}   # "gear/hat_cone" -> Array[Dictionary]

func _init() -> void:
	world_layers = _names("world"); actor_layers = _names("actor")
	icon_names = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tex/icons.json")); card_names = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tex/cards.json")); icon_names.append_array(card_names)
	world_tex = _array(preload("res://assets/tex/world.png"), world_layers.size())
	actor_tex = _array(preload("res://assets/tex/actor.png"), actor_layers.size())
	world_mat = new_world_mat()
	eyes = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tex/eyes.json"))
	for f in ["gear", "props"]: _load_glb(f)

func _names(n: String) -> Dictionary:
	var d := {}
	for x: String in JSON.parse_string(FileAccess.get_file_as_string("res://assets/tex/%s.json" % n)): d[x] = d.size()
	return d

func _array(t: Texture2D, n: int) -> Texture2DArray:
	var im := t.get_image()
	if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	var out: Array[Image] = []
	for i in n:
		var c := im.get_region(Rect2i((i % 8) * 128, (i / 8) * 128, 128, 128)); c.generate_mipmaps(); out.append(c)
	var a := Texture2DArray.new(); a.create_from_images(out); return a

var _small: ShaderMaterial
func small_mat() -> ShaderMaterial:
	if _small == null: _small = new_world_mat(); _small.set_shader_parameter("vanish", Kit.VANISH)
	return _small
func new_world_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = sh_world; m.set_shader_parameter("tex", world_tex); return m
func new_actor_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = sh_actor; m.set_shader_parameter("tex", actor_tex); return m

func solid(n: String, u: float, v: float) -> bool:
	if _ink == null: _ink = (preload("res://assets/tex/actor.png") as Texture2D).get_image(); if _ink.is_compressed(): _ink.decompress()
	var i := al(n); return _ink.get_pixel((i % 8) * 128 + clampi(int(u * 128), 0, 127), (i / 8) * 128 + clampi(int(v * 128), 0, 127)).a > .5
## which of 8 by 8 cells of a shape hold anything at all
func cover(n: String) -> PackedByteArray:
	if _cov.has(n): return _cov[n]
	var o := PackedByteArray(); o.resize(64); for j in 128: for i in 128: if solid(n, (i + .5) / 128, (j + .5) / 128): o[j / 16 * 8 + i / 16] = 1
	_cov[n] = o; return o

func icon(n: String) -> AtlasTexture:
	var a := AtlasTexture.new(); var c := card_names.find(n); if c >= 0: a.atlas = cards; a.region = Rect2((c % 16) * 96, (c / 16) * 96, 96, 96); return a
	if not icon_names.has(n): push_error("missing picture " + n)
	a.atlas = icons; a.region = Rect2(maxi(icon_names.find(n), 0) * 64, 0, 64, 64); return a

func wl(n: String) -> int:
	if not world_layers.has(n): push_error("missing world layer " + n)
	return world_layers.get(n, 0)
func al(n: String) -> int:
	if not actor_layers.has(n): push_error("missing actor layer " + n)
	return actor_layers.get(n, 0)

func has_mesh(key: String) -> bool: return _meshes.has(key)
func mesh_names(prefix: String) -> Array: return _meshes.keys().filter(func(k: String) -> bool: return k.begins_with(prefix))

## Surfaces as de-indexed triangles: {layer:String, color:String, fit:bool, emit:bool, v, n, uv}
func surfaces(key: String) -> Array:
	if not _meshes.has(key): push_error("missing mesh " + key); return []
	return _meshes[key]

func _load_glb(file: String) -> void:
	var root: Node = (load("res://assets/models/%s.glb" % file) as PackedScene).instantiate()
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var out := []
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s); var tag := mat.resource_name if mat else "white|#ffffff"
			var bits := tag.split("|"); var arr := mi.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var NN: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]; var U: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]; var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array()
			for i in I: v.append(V[i]); n.append(NN[i]); uv.append(U[i])
			var col := bits[1] if bits.size() > 1 else "#ffffff"
			out.append({layer = bits[0].trim_suffix("!"), fit = bits[0].ends_with("!"), color = col.trim_suffix("*"), emit = col.ends_with("*"), v = v, n = n, uv = uv})
		_meshes[file + "/" + mi.name] = out
	root.free()
