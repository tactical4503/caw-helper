class_name FitStage
extends SubViewportContainer
## The fitting stage: the same character model the game uses, lit and animated on demand.
const LIGHTS := {"Booth": [[[-1.5, 2.3, -2.6], [.68, .65, .6]], [[2.1, 1.7, -1.6], [.3, .33, .37]], [[0, 2.6, 2.6], [.45, .4, .36]], [.42, .42, .43]], "Daylight": [[[-2.4, 3.4, -2.0], [1.05, 1.0, .9]], [[2.4, 2.0, .6], [.3, .36, .44]], [[0, 0, 0], [0, 0, 0]], [.56, .58, .62]], "Alder dusk": [[[-3, 1.6, -1.5], [1.3, .72, .42]], [[2, 2.4, 1], [.35, .28, .5]], [[0, 0, 0], [0, 0, 0]], [.36, .31, .38]], "Jubilee": [[[1.5, 2.4, -1.8], [1.2, .52, .3]], [[-2, 1.6, -1], [.22, .5, .55]], [[0, 2.8, 2], [.7, .6, .3]], [.3, .26, .32]], "Night": [[[2, 3, -1.5], [.5, .6, .92]], [[-2, 1.4, -1], [.3, .24, .16]], [[0, 2.6, 2.4], [.3, .36, .5]], [.24, .25, .33]], "Even": [[[0, 2, -3], [.55, .55, .55]], [[0, 0, 0], [0, 0, 0]], [[0, 0, 0], [0, 0, 0]], [.72, .72, .72]]}
## what each lamp does to the room behind
const ROOM := {"Booth": [1.45, 1.5, 1.45], "Daylight": [1.8, 1.8, 1.75], "Alder dusk": [1.2, .85, .7], "Jubilee": [1.1, .7, .55], "Night": [.45, .52, .75], "Even": [1.7, 1.7, 1.7]}
const ACTS := ["Stand", "Walk", "Sprint", "Crouch", "Light attack", "Heavy attack", "Guard", "Dodge", "Aim fork", "Bowl"]
## how far off: beside you, across a room, and where most people will be when they first see you
const FAR := {"Up close" = 1.0, "Across a room" = 1.7, "Across the street" = 3.4}
const VIEWS := ["full", "head", "torso", "legs", "feet", "hands", "back", "ring_l", "ring_r"]
const FACE := {Front = 0.0, Side = PI / 2, Back = PI}
var vp := SubViewport.new(); var cam := Camera3D.new(); var m := CharacterModel.new(); var turn := .35; var turn_to := .35; var tilt := .05; var zoom := 1.0; var zoom_to := 1.0; var view := "full"; var act := "Stand"; var _t := 0.0; var _x := 0.0; var _was := ""; var _h := .95; var _d := 3.5; var _k := 0.0; var busy := false; var m2: CharacterModel; var env: Environment; var _black := false; var _lit := "Booth"; var far := 1.0; var _far := 1.0
func _init() -> void:
	stretch = true; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; focus_mode = FOCUS_ALL; mouse_filter = MOUSE_FILTER_STOP; clip_contents = true; add_child(vp); vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; vp.handle_input_locally = false; vp.add_child(cam); vp.add_child(m); cam.fov = 34; cam.near = .05; m.external_light = true; m.position = Vector3.ZERO
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color("#232624"); env = e.environment; vp.add_child(e); booth = _booth(); vp.add_child(booth)
var booth: Node3D
## nothing but the shape against a street lamp
func outline(on: bool) -> void:
	_black = on; booth.visible = not on and far < 1.5; if road: road.visible = not on and far > 1.5
	env.background_color = Color("#d8a860") if on else Color("#232624"); for x: CharacterModel in [m, m2]: if x: x.mat.set_shader_parameter("black", 1.0 if on else 0.0); x.sh.visible = not on
## a second figure wearing what you had on, to judge one outfit against another
func beside(r: Dictionary) -> void:
	if m2: m2.queue_free(); m2 = null
	if r.is_empty(): return
	m2 = CharacterModel.new(); m2.external_light = true; vp.add_child(m2); m2.set_recipe(r); _top2 = span(m2.bb).top; m2.position.x = .48; set_light(_lit); outline(_black)
func _booth() -> Node3D:
	# the room at Weller where they take the picture: a painted wall, a height chart, a mark on the floor
	var k := Kit.new("booth"); k.grid(Vector3(-4, 0, -3), Vector3(8, 0, 0), Vector3(0, 0, 5), Vector3.UP, "lino", Color("#8d938a"), .8); k.panel(Vector3(0, 2.1, 2.0), 8, 4.2, 0, "plaster", Color("#8b958d")); k.panel(Vector3(0, .55, 1.985), 8, 1.1, 0, "plaster", Color("#56685f")); k.panel(Vector3(0, 1.3, 1.97), 2.5, 2.5, 0, "pen_height"); k.block(Vector3(0, .004, 0), Vector3(1.1, .008, .06), "plaster", Color("#c9a14a"), 1, false); k.block(Vector3(0, .004, 0), Vector3(.06, .008, 1.1), "plaster", Color("#c9a14a"), 1, false)
	var q := MeshInstance3D.new(); q.mesh = Dyn.from_kit(k); k.free(); var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/dyn.gdshader"); sm.set_shader_parameter("tex", Lib.world_tex); sm.set_shader_parameter("dl", Vector3(.8, .82, .8)); q.material_override = sm; return q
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
	var L: Array = LIGHTS[n]; _lit = n; (booth as MeshInstance3D).material_override.set_shader_parameter("dl", _v(ROOM[n])); for q: CharacterModel in [m, m2]: if q: q.apply_light([_v(L[0][0]), _v(L[1][0]), _v(L[2][0]), Vector3.ZERO], [_v(L[0][1]), _v(L[1][1]), _v(L[2][1]), Vector3.ZERO], _v(L[3]))
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & 1: turn_to += e.relative.x * .012; turn = turn_to; tilt = clampf(tilt + e.relative.y * .006, -.5, .9)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [4, 5]: nearer(.9 if e.button_index == 4 else 1.11); accept_event()
func nearer(x: float) -> void: zoom_to = clampf(zoom_to * x, .4, 1.6)
func face(n: String) -> void: turn_to = turn + angle_difference(turn, FACE[n])
## how tall and wide they really are, hats, horns and all: measured from the mesh whenever it changes
var _sp := {}; var _top2 := 0.0; var _of: BodyBuilder
static func span(b: BodyBuilder) -> Dictionary:
	var J := b.joint; var neck := J[BodyBuilder.HEAD].y; var o := {low = 0.0, top = neck + .2, w = .3, hw = .14, neck = neck, hip = J[0].y, hand = J[BodyBuilder.HAND_L].y}
	for p: Vector3 in b.V:
		var x := absf(p.x); if p.y > o.top: o.top = p.y
		if p.y < o.low: o.low = p.y
		if x > o.w: o.w = x
		if p.y > neck + .02 and x > o.hw: o.hw = x
	return o
static func room_for(s: Dictionary, v: String) -> Array: # lowest, highest, half as wide
	match v:
		"head": return [s.neck - .13, s.top + .03, s.hw + .04]
		"torso": return [s.hip - .22, s.top + .03, s.w + .04]
		"legs": return [s.low - .03, s.hip + .1, .36]
		"feet": return [s.low - .06, s.low + .42, .3]
		"hands": return [s.hand - .26, s.hand + .3, s.w + .05]
		"back": return [s.hip - .2, s.top + .03, s.w + .05]
	return [s.low - .04, s.top + .05, s.w + .05]
func _process(d: float) -> void:
	if not is_visible_in_tree(): return
	var rx := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X); var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y); if absf(rx) > .2: turn_to += rx * d * 3; turn = turn_to
	if absf(ry) > .3: zoom_to = clampf(zoom_to + ry * d, .4, 1.6)
	if m.bb == null: return
	if m.bb != _of: _of = m.bb; _sp = span(m.bb)
	if view != _was: # turn round once when the section needs it; after that the mouse has it
		turn_to = {back = PI + .3, ring_l = -1.35, ring_r = 1.35}.get(view, .35 if _was in ["back", "ring_l", "ring_r"] else turn_to); _was = view; zoom_to = 1.0; m.hand_l = "open" if view == "ring_l" else ""; m.hand_r = "open" if view == "ring_r" else ""
	var e := 1.0 if Cfg.v.still else minf(d * 7, 1); turn = lerpf(turn, turn_to, minf(e * 1.3, 1)); zoom = lerpf(zoom, zoom_to, minf(e * 1.3, 1)); var q := room_for(_sp, view if far < 1.5 else "full"); var half: float = (q[1] - q[0]) / 2; var asp := maxf(size.x / maxf(size.y, 1), .4); var wide: float = q[2]
	if m2: wide += .55; if m2.bb and view == "full": half = maxf(half, (_top2 + .1) / 2)
	_h = lerpf(_h, (q[0] + q[1]) / 2 - half * .07, e); _d = lerpf(_d, maxf(half * 1.1, wide / asp) / tan(deg_to_rad(cam.fov / 2)) + .22, e); _far = lerpf(_far, far, minf(d * 5, 1)); var dd := maxf(_d * zoom * _far, .45); var tx := 0.0; m.position.x = lerpf(m.position.x, -.48 if m2 else 0.0, e); if zoom < .8 and view == "full": _h = lerpf(_h, lerpf(_sp.top - .2, (q[0] + q[1]) / 2, (zoom - .4) / .4), e) # coming closer goes to the face
	if view.begins_with("ring_"): var c: Vector3 = m.transform * m.sk.get_bone_global_pose(BodyBuilder.HAND_L if view == "ring_l" else BodyBuilder.HAND_R).origin; tx = c.x; dd = .62 * zoom - c.z; _h = lerpf(_h, c.y - .1, .3)
	_x = lerpf(_x, tx, e); cam.position = Vector3(_x, _h + sin(tilt) * dd, -cos(tilt) * dd); cam.position.y = maxf(cam.position.y, .06); cam.look_at(Vector3(_x, _h, 0)); m.rotation.y = turn; if m2: m2.rotation.y = turn; m2.animate(d)
	_anim(d)
func _anim(d: float) -> void:
	_t += d; m.speed = {Walk = 1.6, Sprint = 5.7}.get(act, 0.0); m.crouch = 1.0 if act == "Crouch" else 0.0; var c: String = {"Light attack": "light%d" % (1 + int(_t / .9) % 3), "Heavy attack": "heavy", "Guard": "block", "Dodge": "dodge", "Aim fork": "aim", "Bowl": "bowl"}.get(act, "")
	if c == "":
		if m.clip != "": m.stop()
	elif m.clip != c or (m.clip_t > Clips.length(c) + .45 and c not in ["block", "aim"]): m.play(c)
static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
