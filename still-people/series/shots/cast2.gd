extends Take
## Study sheet: Jo, Ruth, the two passers-by and the guard. 43 frames: 0 front, 1 three-quarter, 2 side, 3 back, 4 and 5 faces.
var L: Array[Actor3] = []; var br: Node3D
func _init() -> void: frames = 6
func build(w: Node) -> void:
	env.background_color = Color("#d8cdb8"); Cine.ambient(Vector3(.40, .39, .38), Vector3(.1, .1, .1)); var sun := DirectionalLight3D.new(); w.add_child(sun); sun.look_at_from_position(Vector3(-4, 7, -7), Vector3.ZERO); sun.light_energy = 1.3; sun.shadow_enabled = true; sun.shadow_bias = .08; sun.shadow_normal_bias = 2.0
	for p: Person in [Castmate.new("jo"), Castmate.new("ruth"), Guard2.new(), Castmate.new("lady"), Castmate.new("grocer")]: var m := Talker.new(p); w.add_child(m); m.position.x = [1.5, .7, -.1, -.85, -1.6][L.size()]; L.append(m)
	L[1].scale = Vector3.ONE * .80; br = Castmate.bridge(); L[1].add_child(br); br.position = Vector3(0, .98, -.33)
func pose(_t: float, _d: float, f: int) -> void:
	for i in L.size():
		var m: Actor3 = L[i]; m.rotation.y = deg_to_rad([0, 35, 90, 180, 0, 0][f]); var P := {hips = m.J[0]}
		if i == 2: P = Guard2.rest(m)
		if i == 1: for s: int in [-1, 1]: P["hand_l" if s < 0 else "hand_r"] = {p = Vector3(s * .235, .93, -.25), f = Vector3(-s * .5, -.1, -1), n = Vector3(-s * .8, .6, 0), pole = Vector3(s * .5, -1, .2), fist = "hold"}
		m.pose(P); (m as Talker).face(.0, false)
	if f < 4: cam.position = Vector3(0, .95, -6.2); cam.look_at(Vector3(0, .88, 0)); cam.fov = 21
	else: cam.position = Vector3([1.1, .3][f - 4], [1.5, 1.5][f - 4], -2.0); cam.look_at(Vector3([1.1, .3][f - 4], [1.38, 1.42][f - 4], 0)); cam.fov = 28
	mat.set_shader_parameter("black", 0.0); mat.set_shader_parameter("gain", 1.05)
