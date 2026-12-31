class_name Thumbs
extends Node
## Photographs a Recipe with the real character model. Small ones line the booth; large ones are the portraits in the files.
var px := Vector2i(64, 64); var ball := MeshInstance3D.new(); var vp := SubViewport.new(); var cam := Camera3D.new(); var m := CharacterModel.new(); var q: Array = []; var cache := {}; var cur: Array = []; var wait := 0; var shot_at := 0
const V := {bust = [1.5, 1.78, .42], full = [.93, 3.9, .35], face = [1.6, 1.0, .35], torso = [1.2, 1.7, .35], legs = [.55, 2.1, .35], feet = [.14, 1.2, .8], hands = [.92, 1.15, 1.45], tall = [1.6, 1.35, .35], back = [1.2, 1.7, 3.3], ring_l = [.8, .5, -1.35], ring_r = [.8, .5, 1.35]}
func _ready() -> void: vp.size = px; vp.own_world_3d = true; vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp); vp.add_child(cam); vp.add_child(m); vp.add_child(ball); ball.visible = false; ball.material_override = m.mat; ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.set_process(false); m.external_light = true; cam.fov = 32; m.apply_light([Vector3(-1.6, 2.4, -2.4), Vector3(2, 1.8, -1.2), Vector3(0, 2.6, 2.6), Vector3.ZERO], [Vector3(1.25, 1.14, 1.0), Vector3(.34, .44, .52), Vector3(.8, .45, .36), Vector3.ZERO], Vector3(.38, .36, .39))
func clear() -> void: q.clear()
func want(t: TextureRect, r: Dictionary, v: String) -> void:
	var k := v + str(hash(JSON.stringify([r.body, r.face, r.skin, r.hair_c, r.slots, r.get("skin_t", ""), r.get("skin2", ""), r.get("nails", ""), r.get("iris_l", ""), r.get("iris_r", ""), r.eye_l, r.eye_r, r.get("paint", ""), r.get("marks", ""), r.get("lid", ""), r.get("lip", "")]))); if cache.has(k): t.texture = cache[k]
	else: q.append([t, r, v, k])
## a ball of whatever it is made of, for choosing by eye
func want_ball(t: TextureRect, p: Dictionary) -> void:
	var k := "ball" + str(hash(JSON.stringify(p))); if cache.has(k): t.texture = cache[k]
	else: q.append([t, p, "ball", k])
static func sphere(p: Dictionary) -> ArrayMesh:
	var g := BodyBuilder.new(Recipe.blank()); g.style_slot(p, "cloth"); var R := []
	for i in 11:
		var a := PI * (i + .04) / 10.08; var P := []; for j in 18: P.append(Vector3(sin(g.ang(j, 18)) * sin(a), cos(a), -cos(g.ang(j, 18)) * sin(a)) * .2)
		R.append(g.ring(P, [0, 0, 1.0], i * .14))
	g.loft(R, 2.6, true, 0, 1.0); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = g.V; a[Mesh.ARRAY_NORMAL] = g.N; a[Mesh.ARRAY_TEX_UV] = g.U; a[Mesh.ARRAY_TEX_UV2] = g.U2; a[Mesh.ARRAY_COLOR] = g.C; a[Mesh.ARRAY_CUSTOM0] = g.C0; a[Mesh.ARRAY_CUSTOM1] = g.C1; a[Mesh.ARRAY_CUSTOM2] = g.C2
	var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, BodyBuilder.FMT); return o
func _process(_d: float) -> void:
	m.set_process(false)
	if wait > 0:
		if Engine.get_frames_drawn() < shot_at + 2: return
		wait = 0; if true: var im := ImageTexture.create_from_image(vp.get_texture().get_image()); cache[cur[3]] = im; if is_instance_valid(cur[0]): cur[0].texture = im
		if cache.size() > 400: cache.clear()
		return
	while q.size():
		cur = q.pop_front(); if not is_instance_valid(cur[0]) or not cur[0].is_inside_tree(): continue
		ball.visible = cur[2] == "ball"; m.visible = not ball.visible; if ball.visible: ball.mesh = sphere(cur[1]); cam.position = Vector3(0, .06, -.86); cam.look_at(Vector3.ZERO); vp.render_target_update_mode = SubViewport.UPDATE_ONCE; wait = 1; shot_at = Engine.get_frames_drawn(); return
		m.set_recipe(cur[1]); m.mat.set_shader_parameter("black", 0.0); m.rotation.y = V[cur[2]][2]; var s := m.height() / 1.78; cam.position = Vector3(0, V[cur[2]][0] * s, -V[cur[2]][1] * lerpf(1, s, .6)); cam.look_at(Vector3(0, V[cur[2]][0] * s, 0)); if cur[2] in ["full", "face", "tall"]: _fit(cur[2])
		m.hand_l = ""; m.hand_r = ""; if (cur[2] as String).begins_with("ring_"): _hand(cur[2] == "ring_l")
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE; wait = 1; shot_at = Engine.get_frames_drawn(); return
func _fit(v: String) -> void: # nobody loses a hat or a horn to the edge of the picture
	var s := FitStage.span(m.bb); var r := FitStage.room_for(s, "full" if v == "full" else "head"); var h: float = (r[1] - r[0]) / 2; var dd := maxf(h, r[2]) / tan(deg_to_rad(cam.fov / 2)) * 1.06 + .15; var y: float = (r[0] + r[1]) / 2; cam.position = Vector3(0, y, -dd); cam.look_at(Vector3(0, y, 0))
func _hand(left: bool) -> void: # close enough to see one ring
	if left: m.hand_l = "open"
	else: m.hand_r = "open"
	for i in 14: m.animate(.05)
	var c: Vector3 = m.transform * m.sk.get_bone_global_pose(BodyBuilder.HAND_L if left else BodyBuilder.HAND_R).origin + Vector3(0, -.09, 0); cam.position = c + Vector3(0, .1, -.42); cam.look_at(c)
