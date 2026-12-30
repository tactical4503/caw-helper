class_name FitStage
extends SubViewportContainer
## The fitting stage: the same character model the game uses, lit and animated on demand.
const LIGHTS := {"Booth": [[[-1.6, 2.4, -2.4], [1.25, 1.12, .98]], [[2, 1.8, -1.2], [.28, .4, .5]], [[0, 2.6, 2.6], [.8, .36, .28]], [.36, .34, .38]], "Alder dusk": [[[-3, 1.6, -1.5], [1.5, .75, .4]], [[2, 2.4, 1], [.35, .25, .5]], [[0, 0, 0], [0, 0, 0]], [.3, .24, .32]], "Jubilee": [[[1.5, 2.4, -1.8], [1.4, .5, .25]], [[-2, 1.6, -1], [.2, .55, .6]], [[0, 2.8, 2], [.8, .7, .3]], [.2, .16, .24]], "Night": [[[2, 3, -1.5], [.5, .62, 1.0]], [[-2, 1, 1], [.15, .2, .4]], [[0, 0, 0], [0, 0, 0]], [.14, .15, .24]], "Neutral": [[[0, 2, -3], [.7, .7, .7]], [[0, 0, 0], [0, 0, 0]], [[0, 0, 0], [0, 0, 0]], [.6, .6, .6]]}
const ACTS := ["Stand", "Walk", "Sprint", "Crouch", "Light attack", "Heavy attack", "Guard", "Dodge", "Aim fork", "Bowl"]
## how far off: beside you, across a room, and where most people will be when they first see you
const FAR := {"Up close" = 1.0, "Across a room" = 1.7, "Across the street" = 3.4}
const VIEWS := {full = [.95, 3.5], head = [1.62, 1.15], torso = [1.2, 1.9], legs = [.55, 2.1], feet = [.18, 1.35], hands = [.95, 1.7], back = [1.2, 2.1], ring_l = [.8, .62], ring_r = [.8, .62]}
var vp := SubViewport.new(); var cam := Camera3D.new(); var m := CharacterModel.new(); var turn := .35; var tilt := .05; var zoom := 1.0; var view := "full"; var act := "Stand"; var _t := 0.0; var _x := 0.0; var _was := ""; var _h := .95; var _d := 3.5; var _k := 0.0; var busy := false; var m2: CharacterModel; var env: Environment; var _black := false; var _lit := "Booth"; var far := 1.0; var _far := 1.0
func _init() -> void:
	stretch = true; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; focus_mode = FOCUS_ALL; mouse_filter = MOUSE_FILTER_STOP; clip_contents = true; add_child(vp); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; vp.handle_input_locally = false; vp.add_child(cam); vp.add_child(m); cam.fov = 34; cam.near = .05; m.external_light = true; m.position = Vector3.ZERO
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("#2b2436"); env = e.environment; vp.add_child(e); booth = _booth(); vp.add_child(booth)
var booth: Node3D
## nothing but the shape against a street lamp
func outline(on: bool) -> void:
	_black = on; booth.visible = not on and far < 1.5; if road: road.visible = not on and far > 1.5
	env.background_color = Color("#d8a860") if on else Color("#2b2436"); for x: CharacterModel in [m, m2]: if x: x.mat.set_shader_parameter("black", 1.0 if on else 0.0); x.sh.visible = not on
## a second figure wearing what you had on, to judge one outfit against another
func beside(r: Dictionary) -> void:
	if m2: m2.queue_free(); m2 = null
	if r.is_empty(): return
	m2 = CharacterModel.new(); m2.external_light = true; vp.add_child(m2); m2.set_recipe(r); m2.position.x = .48; set_light(_lit); outline(_black)
func _booth() -> Node3D:
	# the booth: curtain, boards, platform
	var k := Kit.new("booth"); k.grid(Vector3(-3, 0, -3), Vector3(6, 0, 0), Vector3(0, 0, 6), Vector3.UP, "hardwood", Color("#8a6a58"), .6); k.panel(Vector3(0, 1.8, 1.9), 6, 3.6, 0, "curtain", Color("#9a5a4a")); k.block(Vector3(0, -.06, 0), Vector3(1.5, .12, 1.5), "wood_dark", Color("#a08060"), .6, false)
	var q := MeshInstance3D.new(); q.mesh = Dyn.from_kit(k); k.free(); var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/dyn.gdshader"); sm.set_shader_parameter("tex", Lib.world_tex); sm.set_shader_parameter("dl", Vector3(1.0, .88, .9)); q.material_override = sm; return q
## a stretch of road and a wall, for judging a shape from the far pavement
var road: Node3D
func set_far(x: float) -> void:
	far = x; if x > 1.5 and road == null: road = _road(); vp.add_child(road)
	if road: road.visible = x > 1.5 and not _black
	booth.visible = x < 1.5 and not _black
func _road() -> Node3D:
	var k := Kit.new("road"); k.grid(Vector3(-14, 0, -14), Vector3(28, 0, 0), Vector3(0, 0, 17), Vector3.UP, "asphalt", Color("#8a8078"), 1.0); k.panel(Vector3(0, 3, 2.6), 28, 6, 0, "brick", Color("#a08070"))
	var q := MeshInstance3D.new(); q.mesh = Dyn.from_kit(k); k.free(); q.material_override = (booth as MeshInstance3D).material_override; return q
func set_light(n: String) -> void:
	var L: Array = LIGHTS[n]; _lit = n; for q: CharacterModel in [m, m2]: if q: q.apply_light([_v(L[0][0]), _v(L[1][0]), _v(L[2][0]), Vector3.ZERO], [_v(L[0][1]), _v(L[1][1]), _v(L[2][1]), Vector3.ZERO], _v(L[3]))
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & 1: turn += e.relative.x * .012; tilt = clampf(tilt + e.relative.y * .006, -.5, .9)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [4, 5]: zoom = clampf(zoom * (.92 if e.button_index == 4 else 1.08), .55, 1.5); accept_event()
func _process(d: float) -> void:
	if not is_visible_in_tree(): return
	var rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X); var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y); if absf(rx) > .2: turn += rx * d * 3
	if absf(ry) > .3: zoom = clampf(zoom + ry * d, .55, 1.5)
	var sc := m.height() / 1.78 if m.bb else 1.0; _h = lerpf(_h, (VIEWS[view][0] if far < 1.5 else .95) * sc, minf(d * 7, 1)); _d = lerpf(_d, (VIEWS[view][1] if far < 1.5 else 3.5) * lerpf(1, sc, .7), minf(d * 7, 1)); _far = lerpf(_far, far, minf(d * 5, 1)); var dd := _d * zoom * _far * (1.25 if m2 else 1.0); var tx := 0.0; m.position.x = lerpf(m.position.x, -.48 if m2 else 0.0, minf(d * 7, 1))
	if view != _was: # turn round once when the section needs it; after that the mouse has it
		turn = {back = PI + .3, ring_l = -1.35, ring_r = 1.35}.get(view, .35 if _was in ["back", "ring_l", "ring_r"] else turn); _was = view; m.hand_l = "open" if view == "ring_l" else ""; m.hand_r = "open" if view == "ring_r" else ""
	if view.begins_with("ring_") and m.bb: var c: Vector3 = m.transform * m.sk.get_bone_global_pose(BodyBuilder.HAND_L if view == "ring_l" else BodyBuilder.HAND_R).origin; tx = c.x; dd -= c.z; _h = lerpf(_h, c.y - .1, .3)
	_x = lerpf(_x, tx, minf(d * 7, 1)); cam.position = Vector3(_x, _h + sin(tilt) * dd, -cos(tilt) * dd); cam.look_at(Vector3(_x, _h, 0)); m.rotation.y = turn; if m2: m2.rotation.y = turn; m2.animate(d)
	_anim(d)
func _anim(d: float) -> void:
	_t += d; m.speed = {Walk = 1.6, Sprint = 5.7}.get(act, 0.0); m.crouch = 1.0 if act == "Crouch" else 0.0; var c: String = {"Light attack": "light%d" % (1 + int(_t / .9) % 3), "Heavy attack": "heavy", "Guard": "block", "Dodge": "dodge", "Aim fork": "aim", "Bowl": "bowl"}.get(act, "")
	if c == "":
		if m.clip != "": m.stop()
	elif m.clip != c or (m.clip_t > Clips.length(c) + .45 and c not in ["block", "aim"]): m.play(c)
static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
