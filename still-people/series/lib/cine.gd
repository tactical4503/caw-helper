class_name Cine
extends RefCounted
## Helpers shared by every series shot: materials, curves, tubes, lights.
static var mats := []
static func world_mat(sheen := 0.0) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = preload("res://series/shaders/cine_world.gdshader"); m.set_shader_parameter("tex", Lib.world_tex); m.set_shader_parameter("sheen", sheen); mats.append(m); return m
static func actor_mat() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = preload("res://series/shaders/cine_actor.gdshader"); m.set_shader_parameter("tex", Lib.actor_tex); mats.append(m); return m
static func wire_mat() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = preload("res://series/shaders/cine_wire.gdshader"); mats.append(m); return m
static func ambient(c: Vector3, up := Vector3.ZERO, list: Array = mats) -> void: for m: ShaderMaterial in list: m.set_shader_parameter("amb", c); m.set_shader_parameter("amb_up", up)
## keys: [[t, value, optional "hold"|"lin"|"ease"], ...]  value = float, Vector3 or Vector2. Default is a Catmull-Rom pass-through with tangents limited so it never overshoots a hold.
static func key(t: float, K: Array) -> Variant:
	if t <= K[0][0]: return K[0][1]
	for i in range(1, K.size()):
		if t <= K[i][0]:
			var a: Array = K[i - 1]; var b: Array = K[i]; var h: float = b[0] - a[0]; var u: float = (t - a[0]) / h; var m: String = b[2] if b.size() > 2 else ""
			if m == "hold": return a[1]
			if m == "lin": return a[1] + (b[1] - a[1]) * u
			if m == "ease": return a[1] + (b[1] - a[1]) * (u * u * (3 - 2 * u))
			if m == "in": return a[1] + (b[1] - a[1]) * (u * u * u)
			if m == "out": return a[1] + (b[1] - a[1]) * (1 - pow(1 - u, 3))
			var ta = _tan(K, i - 1); var tb = _tan(K, i); var u2 := u * u; var u3 := u2 * u
			return a[1] * (2 * u3 - 3 * u2 + 1) + ta * (h * (u3 - 2 * u2 + u)) + b[1] * (-2 * u3 + 3 * u2) + tb * (h * (u3 - u2))
	return K[-1][1]
static func _tan(K: Array, i: int) -> Variant:
	var z = K[i][1] * 0.0; if i == 0 or i == K.size() - 1: return z
	var d0 = (K[i][1] - K[i - 1][1]) / (K[i][0] - K[i - 1][0]); var d1 = (K[i + 1][1] - K[i][1]) / (K[i + 1][0] - K[i][0])
	if d0 is Vector3: return Vector3(_mm(d0.x, d1.x), _mm(d0.y, d1.y), _mm(d0.z, d1.z))
	return _mm(d0, d1)
static func _mm(a: float, b: float) -> float: return 0.0 if a * b <= 0 else 2 * a * b / (a + b)
static func ss(a: float, b: float, t: float) -> float: return smoothstep(a, b, t)
## smooth wandering, same every run
static func drift(t: float, s: float) -> float: return sin(t * 1.13 + s * 7.1) * .5 + sin(t * 2.37 + s * 3.3) * .3 + sin(t * 4.9 + s * 11.7) * .2
static func omni(par: Node, p: Vector3, col: String, e: float, r: float, shadow := true) -> OmniLight3D:
	var l := OmniLight3D.new(); l.position = p; l.light_color = Color(col); l.light_energy = e; l.omni_range = r; l.omni_attenuation = 1.2; l.shadow_enabled = shadow; l.shadow_bias = .12; l.shadow_normal_bias = 2.2; l.shadow_blur = .6; par.add_child(l); return l
static func spot(par: Node, p: Vector3, to: Vector3, col: String, e: float, r: float, ang: float, shadow := true) -> SpotLight3D:
	var l := SpotLight3D.new(); par.add_child(l); l.position = p; l.look_at_from_position(p, to, Vector3.UP if absf((to - p).normalized().y) < .98 else Vector3.RIGHT); l.light_color = Color(col); l.light_energy = e; l.spot_range = r; l.spot_angle = ang; l.spot_attenuation = .6; l.spot_angle_attenuation = .6; l.shadow_enabled = shadow; l.shadow_bias = .1; l.shadow_normal_bias = 2.0; l.shadow_blur = .5; return l
## the outside of number nine as far as light is concerned: roof and walls, so the sun only comes in at the windows
static func shell(par: Node) -> void:
	for q: Array in [[Vector3(.2, 2.6, -3.6), Vector3(8.8, .1, 7.4)], [Vector3(-2.5, 1.2, -7.35), Vector3(3.4, 2.8, .1)], [Vector3(4.55, 1.2, -3.9), Vector3(.1, 2.8, 4.8)], [Vector3(1.9, 1.2, -6.40), Vector3(2.3, 2.8, .1)], [Vector3(4.4, 1.2, -6.40), Vector3(.45, 2.8, .1)], [Vector3(3.62, .5, -6.40), Vector3(1.1, 1.1, .1)], [Vector3(3.62, 2.3, -6.40), Vector3(1.1, .6, .1)]]:
		var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = q[1]; n.mesh = b; n.position = q[0]; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; par.add_child(n)
