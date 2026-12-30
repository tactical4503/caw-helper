class_name Take
extends Node
## Runs one continuous take a frame at a time and writes PNGs. Nothing reads the clock, so any frame can be rendered again on its own.
## A frame already on disk is left alone, so a stopped render picks up where it was. [first] = 360 draws nothing and writes tracks.json for the sound mix.
## args: <out dir> <fmt 43|916> [first] [last] [every] [quality 1..]     quality 1 = the game's own pixel size, for preview and master alike
var fps := 24.0; var frames := 360; var post := SubViewport.new(); var vp := SubViewport.new(); var view := TextureRect.new(); var mat := ShaderMaterial.new(); var cam := Camera3D.new(); var env := Environment.new(); var tall := false; var tracks := {cam = [], fwd = [], wm = []}
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var out := a[0]; tall = a[1] == "916"; var first := int(a[2]) if a.size() > 2 else 0; var last := int(a[3]) if a.size() > 3 else frames - 1; var every := int(a[4]) if a.size() > 4 else 1; DirAccess.make_dir_recursive_absolute(out); var sz := Vector2i(270, 480) if tall else Vector2i(480, 360)
	post.size = sz; vp.size = sz; vp.own_world_3d = true; vp.positional_shadow_atlas_size = 4096; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; post.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(post); post.add_child(vp); view.size = sz; view.texture = vp.get_texture(); mat.shader = preload("res://series/shaders/cine_screen.gdshader"); view.material = mat; post.add_child(view)
	var we := WorldEnvironment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.BLACK; env.tonemap_mode = Environment.TONE_MAPPER_AGX; we.environment = env; vp.add_child(we); vp.add_child(cam); cam.near = .012; cam.far = 90; cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.current = true
	RenderingServer.render_loop_enabled = false; build(vp) # nothing is drawn until a frame is wanted; needs --fixed-fps
	var warm := false
	for f in last + 1:
		pose(f / fps, 1.0 / fps, f); tracks.cam.append([cam.position.x, cam.position.y, cam.position.z]); var d := -cam.basis.z; tracks.fwd.append([d.x, d.y, d.z]); var w := heard(); tracks.wm.append([w.x, w.y, w.z])
		if f < first or (f - first) % every != 0: continue
		if every == 1 and FileAccess.file_exists("%s/%04d.png" % [out, f]): continue
		detail(f / fps); mat.set_shader_parameter("seed", float(f % 97) * 1.7); RenderingServer.render_loop_enabled = true; for i in (1 if warm else 3): await RenderingServer.frame_post_draw
		warm = true; post.get_texture().get_image().save_png("%s/%04d.png" % [out, f]); RenderingServer.render_loop_enabled = false
	if first >= frames: var j := FileAccess.open(out + "/tracks.json", FileAccess.WRITE); j.store_string(JSON.stringify(tracks)); j.close()
	print("done ", out); get_tree().quit()
func build(_w: Node) -> void: pass
func pose(_t: float, _d: float, _f: int) -> void: pass
func detail(_t: float) -> void: pass
func heard() -> Vector3: return Vector3.ZERO
