class_name CEDOfficer
extends Enemy
## CED officer: tall, lean, in sleek near-light-absorbing black armour, with a
## smooth enclosed helmet and exactly one luminous concentric mechanical eye.
## The eye tells you what it is doing:
##   blue    observing (patrolling, watching, pursuing)
##   yellow  preparing (winding up an attack)
##   red     attacking (the strike is live)
## It carries a slim conductor's blade. Pursuit uses the navigation mesh
## baked from the court, so it follows Marcus up stairs and along walkways.
## Only one officer strikes at a time; the others circle.

enum S { PATROL, OBSERVE, CHASE, CIRCLE, WINDUP, STRIKE, RECOVER, FLINCH, STAGGER, DEAD }

const SIGHT := 17.0
const GIVE_UP := 28.0
const WALK := 1.5
const CHASE_SPEED := 4.7
const STRAFE := 1.9
const ATTACKS := {
	"cleave": {"windup": 0.72, "strike": 0.14, "recover": 0.75, "reach": 2.7, "arc": 55.0, "damage": 22.0, "stamina": 40.0, "level": CombatData.Hurt.MIDDLE, "low": false, "lunge": 0.0},
	"lunge": {"windup": 0.85, "strike": 0.26, "recover": 0.95, "reach": 1.9, "arc": 50.0, "damage": 28.0, "stamina": 50.0, "level": CombatData.Hurt.LARGE, "low": false, "lunge": 13.0},
	"sweep": {"windup": 0.78, "strike": 0.14, "recover": 0.7, "reach": 2.9, "arc": 160.0, "damage": 16.0, "stamina": 30.0, "level": CombatData.Hurt.SMALL, "low": true, "lunge": 0.0},
}
const EYE_BLUE := Color(0.25, 0.6, 1.0)
const EYE_YELLOW := Color(1.0, 0.78, 0.18)
const EYE_RED := Color(1.0, 0.12, 0.08)

static var attacker: CEDOfficer = null

@export var patrol_point := Vector3.ZERO

var s: S = S.PATROL
var t := 0.0
var player: Marcus
var attack := "cleave"
var connected := false
var combo := false
var lost_sight := 0.0
var circle_dir := 1.0
var patrol_to_far := true
var agent: NavigationAgent3D
var gait := 0.0
var _move_speed := 0.0

var rig: HumanoidRig
var eye_mat: StandardMaterial3D
var eye_light: OmniLight3D
var blade: Node3D
var _eye := EYE_BLUE
var fade := 1.0


func _init() -> void:
	max_hp = 520.0
	max_poise = 48.0
	body_radius = 0.4
	body_height = 1.95
	head_height = 1.98
	head_radius = 0.17
	display_name = "CED OFFICER"


func _ready() -> void:
	super._ready()
	agent = NavigationAgent3D.new()
	agent.path_desired_distance = 0.7
	agent.target_desired_distance = 1.2
	agent.radius = 0.45
	agent.height = 2.0
	add_child(agent)
	circle_dir = 1.0 if (get_instance_id() % 2) == 0 else -1.0
	_build()


func _enter(state: S) -> void:
	s = state
	t = 0.0


func lock_point() -> Vector3:
	return global_position + Vector3.UP * 1.45


func _sees_player() -> bool:
	if player == null or player.is_dead():
		return false
	var eye := global_position + Vector3.UP * 1.9
	var to := player.global_position + Vector3.UP * 1.2
	if eye.distance_to(to) > SIGHT:
		return false
	var q := PhysicsRayQueryParameters3D.create(eye, to, 1)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _nav_toward(goal: Vector3, speed: float, dt: float) -> void:
	agent.target_position = goal
	var next := goal
	var map := agent.get_navigation_map()
	if map.is_valid() and NavigationServer3D.map_get_iteration_id(map) > 0:
		next = agent.get_next_path_position()
	var dir := next - global_position
	dir.y = 0.0
	if dir.length() < 0.05:
		dir = goal - global_position
		dir.y = 0.0
	if dir.length() > 0.05:
		yaw = CMath.turn_toward(yaw, CMath.yaw_of(dir), deg_to_rad(420.0) * dt)
	_move_speed = CMath.approach(_move_speed, speed, 12.0 * dt)
	gravity_move(facing() * _move_speed)


func think(dt: float) -> void:
	t += dt
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Marcus
	if dead:
		gravity_move(Vector3.ZERO)
		fade = clampf(1.0 - (t - 1.2) / 1.5, 0.0, 1.0)
		if t > 14.0:
			revive()
			fade = 1.0
			_enter(S.PATROL)
		return
	var to := Vector3.ZERO
	var dist := 99.0
	if player != null:
		to = player.global_position - global_position
		dist = Vector2(to.x, to.z).length()
	if attacker == self and s not in [S.WINDUP, S.STRIKE, S.RECOVER]:
		attacker = null

	match s:
		S.PATROL:
			_eye = EYE_BLUE
			var goal := patrol_point if patrol_to_far else home
			if global_position.distance_to(goal) < 1.2:
				patrol_to_far = not patrol_to_far
			_nav_toward(goal, WALK, dt)
			if _sees_player():
				sfx("eye_alert", global_position + Vector3.UP * 1.9, -4.0)
				_enter(S.OBSERVE)
		S.OBSERVE:
			_eye = EYE_BLUE
			gravity_move(Vector3.ZERO)
			_move_speed = 0.0
			turn_to(player.global_position, 300.0, dt)
			if t > 0.55:
				_enter(S.CHASE)
		S.CHASE:
			_eye = EYE_BLUE
			if player == null or player.is_dead() or dist > GIVE_UP:
				_enter(S.PATROL)
				return
			lost_sight = 0.0 if _sees_player() else lost_sight + dt
			if lost_sight > 6.0:
				_enter(S.PATROL)
				return
			if dist < 3.2 and absf(to.y) < 1.6:
				_enter(S.CIRCLE)
				return
			_nav_toward(player.global_position, CHASE_SPEED, dt)
		S.CIRCLE:
			_eye = EYE_BLUE
			if player == null or player.is_dead():
				_enter(S.PATROL)
				return
			turn_to(player.global_position, 360.0, dt)
			if dist > 4.2 or absf(to.y) > 1.6:
				_enter(S.CHASE)
				return
			var side := Vector3(-facing().z, 0.0, facing().x) * circle_dir
			var keep := (dist - 2.6) * 1.5
			_move_speed = STRAFE
			gravity_move(side * STRAFE + facing() * clampf(keep, -1.5, 2.5))
			if t > 3.0 and randf() < dt * 0.6:
				circle_dir = -circle_dir
				t = 0.0
			if (attacker == null or attacker == self) and t > 0.45 and randf() < dt * 1.8:
				attacker = self
				attack = ["cleave", "lunge", "sweep", "cleave"][randi() % 4] if dist < 2.8 else "lunge"
				combo = attack == "cleave" and randf() < 0.4
				_begin_attack()
		S.WINDUP:
			_eye = EYE_YELLOW
			var a: Dictionary = ATTACKS[attack]
			if t < float(a["windup"]) - 0.3:
				turn_to(player.global_position, 260.0, dt)
			gravity_move(Vector3.ZERO)
			if t >= a["windup"]:
				_enter(S.STRIKE)
				sfx("eye_attack", global_position + Vector3.UP * 1.9, -2.0)
				sfx("swing_heavy" if attack == "lunge" else "swing", global_position + Vector3.UP * 1.2, -3.0, 0.8)
		S.STRIKE:
			_eye = EYE_RED
			var a: Dictionary = ATTACKS[attack]
			gravity_move(facing() * float(a["lunge"]))
			if not connected:
				var r := strike(player, a["damage"], a["stamina"], a["level"], a["reach"], a["arc"], a["low"])
				if r in ["hit", "killed", "blocked", "guard_broken"]:
					connected = true
			if t >= a["strike"]:
				_enter(S.RECOVER)
		S.RECOVER:
			_eye = EYE_YELLOW if combo else EYE_BLUE
			gravity_move(Vector3.ZERO)
			var a: Dictionary = ATTACKS[attack]
			if combo and t > 0.3:
				combo = false
				attack = "lunge"
				_begin_attack()
				return
			if t >= a["recover"]:
				if attacker == self:
					attacker = null
				_enter(S.CIRCLE)
		S.FLINCH:
			_eye = EYE_BLUE
			gravity_move(-facing() * 0.8 * maxf(0.3 - t, 0.0) / 0.3)
			if t > 0.35:
				_enter(S.CIRCLE)
		S.STAGGER:
			_eye = EYE_BLUE.darkened(0.5)
			gravity_move(-facing() * 1.6 * maxf(0.4 - t, 0.0) / 0.4)
			if t > 1.5:
				_enter(S.CIRCLE)


func _begin_attack() -> void:
	connected = false
	_enter(S.WINDUP)
	telegraph.emit("low" if ATTACKS[attack]["low"] else "high")
	sfx("tone", global_position + Vector3.UP * 1.9, -8.0, 1.6)


func take_hit(damage: float, poise_damage: float, level: int, from: Vector3) -> String:
	# Hitting an unaware officer alerts it.
	var out := super.take_hit(damage, poise_damage, level, from)
	return out


func on_flinch(level: int) -> void:
	super.on_flinch(level)
	# Light hits do not interrupt a committed strike (it has poise to spare).
	if s in [S.WINDUP, S.STRIKE] and level == CombatData.Hurt.SMALL:
		return
	if s in [S.PATROL, S.OBSERVE]:
		_enter(S.CHASE)
		return
	if attacker == self:
		attacker = null
	_enter(S.FLINCH)


func on_stagger(level: int) -> void:
	super.on_stagger(level)
	if attacker == self:
		attacker = null
	_enter(S.STAGGER)


func on_defeated() -> void:
	if attacker == self:
		attacker = null
	_enter(S.DEAD)
	sfx("death", global_position + Vector3.UP * 1.5, -4.0)


func eye_color() -> Color:
	return _eye


# --- Visuals --------------------------------------------------------------------------------

func _build() -> void:
	rig = HumanoidRig.new()
	rig.upper_arm = 0.33
	rig.forearm = 0.31
	rig.thigh = 0.52
	rig.shin = 0.5
	rig.shoulder_w = 0.21
	rig.hip_w = 0.1
	rig.chest_len = 0.56
	rig.neck_len = 0.15
	rig.pelvis_h = 1.06
	add_child(rig)
	var armor := StandardMaterial3D.new()
	armor.albedo_color = Color(0.02, 0.02, 0.025)
	armor.roughness_texture = Kit.tex("armor_rough.png")
	armor.roughness = 1.0
	armor.metallic = 0.45
	armor.normal_enabled = true
	armor.normal_texture = Kit.tex("armor_normal.png")
	armor.uv1_triplanar = true
	armor.uv1_scale = Vector3.ONE * 3.0
	armor.rim_enabled = true
	armor.rim = 0.5
	armor.rim_tint = 0.2
	var suit := Kit.mat("ced_suit", Color(0.035, 0.035, 0.04), 0.9)
	var helmet := Kit.mat("ced_helmet", Color(0.015, 0.015, 0.02), 0.12, 0.6)
	helmet.rim_enabled = true
	helmet.rim = 0.4
	eye_mat = StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.02, 0.02, 0.03)
	eye_mat.emission_enabled = true
	eye_mat.emission = EYE_BLUE
	eye_mat.emission_energy_multiplier = 4.0

	rig.add_part("pelvis", Kit.limb(0.18, 0.15, 0.13, 0.7, 12, 2), armor)
	rig.add_part("torso", _torso_shell(), armor)
	rig.add_part("neck", Kit.limb(0.14, 0.055, 0.06, 1.0, 10, 1), suit)
	var head: MeshInstance3D = rig.add_part("head", Kit.blob(0.15, func(d: Vector3) -> float:
		# A smooth enclosed helm: taller than wide, faintly ridged down the middle.
		var r := 1.0 + 0.22 * maxf(d.y, 0.0) - 0.12 * maxf(-d.y, 0.0)
		r *= 1.0 + 0.04 * maxf(d.z, 0.0) - 0.06 * absf(d.x)
		return r, 24, 16), helmet)
	# The eye: three concentric rings and a lens, set into the faceplate.
	var eye := Node3D.new()
	eye.position = Vector3(0, 0.02, 0.15)
	head.add_child(eye)
	var ring_mat := Kit.mat("ced_ring", Color(0.08, 0.08, 0.09), 0.3, 0.8)
	for r in [[0.058, 0.007, ring_mat], [0.042, 0.005, eye_mat], [0.027, 0.004, ring_mat]]:
		var tor := TorusMesh.new()
		tor.inner_radius = float(r[0]) - float(r[1])
		tor.outer_radius = float(r[0]) + float(r[1])
		tor.rings = 24
		tor.ring_segments = 6
		var mi := Kit.instance(eye, tor, r[2], Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lens := CylinderMesh.new()
	lens.top_radius = 0.016
	lens.bottom_radius = 0.018
	lens.height = 0.012
	Kit.instance(eye, lens, eye_mat, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0, 0.004)))
	eye_light = OmniLight3D.new()
	eye_light.light_color = EYE_BLUE
	eye_light.light_energy = 0.9
	eye_light.omni_range = 2.4
	eye_light.position = Vector3(0, 0, 0.12)
	eye.add_child(eye_light)

	for side in ["r", "l"]:
		rig.add_part("shoulder_" + side, Kit.blob(0.1, func(d: Vector3) -> float: return 1.0 - 0.45 * maxf(-d.y, 0.0), 14, 8), armor)
		rig.add_part("upper_" + side, Kit.limb(0.33, 0.058, 0.05, 1.0, 10, 2), armor)
		rig.add_part("fore_" + side, Kit.limb(0.31, 0.052, 0.058, 1.0, 10, 2, 0.006), armor)
		rig.add_part("hand_" + side, Kit.limb(0.1, 0.04, 0.035, 0.6, 8, 1), suit)
		rig.add_part("thigh_" + side, Kit.limb(0.52, 0.085, 0.065, 1.0, 10, 3, 0.008), armor)
		rig.add_part("shin_" + side, Kit.limb(0.5, 0.07, 0.05, 1.0, 10, 3, 0.01), armor)
		rig.add_part("foot_" + side, Kit.limb(0.24, 0.045, 0.05, 0.55, 8, 1), armor)
	# Feet are limbs lying forward.
	for side in ["r", "l"]:
		var f: MeshInstance3D = rig.parts["foot_" + side]
		var holder := MeshInstance3D.new()
		holder.mesh = f.mesh
		holder.material_override = armor
		holder.transform = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.04, -0.06))
		f.mesh = null
		f.add_child(holder)

	blade = Node3D.new()
	rig.root.add_child(blade)
	var steel := Kit.mat("ced_blade", Color(0.12, 0.12, 0.14), 0.25, 0.9)
	var poly := PackedVector2Array([Vector2(-0.025, 0.0), Vector2(0.025, 0.0), Vector2(0.02, 0.95), Vector2(0.0, 1.05), Vector2(-0.02, 0.95)])
	poly.reverse()
	Kit.instance(blade, Kit.extrude(poly, 0.012, 0.004), steel, Transform3D(Basis(), Vector3(0, 0.08, 0)))
	var edge := MeshInstance3D.new()
	edge.mesh = Kit.box(Vector3(0.004, 0.9, 0.014))
	edge.material_override = eye_mat
	edge.position = Vector3(0.0, 0.55, 0)
	blade.add_child(edge)
	Kit.instance(blade, Kit.limb(0.18, 0.02, 0.02, 1.0, 8, 1), suit, Transform3D(Basis(), Vector3(0, -0.12, 0)))


func _torso_shell() -> ArrayMesh:
	# A tapered cuirass: narrow waist, broad high chest, with a centre ridge.
	var st := SurfaceTool.new()
	st.append_from(Kit.limb(0.58, 0.14, 0.215, 0.68, 16, 6, 0.01), 0, Transform3D.IDENTITY)
	st.append_from(Kit.limb(0.3, 0.025, 0.03, 0.6, 6, 2), 0, Transform3D(Basis(), Vector3(0, 0.22, 0.135)))
	return st.commit()


func _process(delta: float) -> void:
	if rig == null:
		return
	var sm := 1.0 - exp(-12.0 * delta)
	var speed := Vector2(velocity.x, velocity.z).length()
	gait = fmod(gait + speed * delta / 1.3 * PI, TAU)
	var hand_r := Vector3(-0.3, 1.05, 0.25)
	var hand_l := Vector3(0.3, 0.98, 0.05)
	var pelvis := 1.06 - 0.03 * absf(sin(gait)) * clampf(speed / 3.0, 0.0, 1.0)
	var lean := 0.08 + 0.12 * clampf(speed / CHASE_SPEED, 0.0, 1.0)
	var twist := 0.0
	var tumble := Basis()
	var blade_fwd := 0.9
	var a: Dictionary = ATTACKS[attack]
	match s:
		S.CIRCLE:
			hand_r = Vector3(-0.32, 1.2, 0.35)
			hand_l = Vector3(0.25, 1.15, 0.3)
			pelvis = 1.0
		S.WINDUP:
			var k := clampf(t / float(a["windup"]), 0.0, 1.0)
			k = 1.0 - pow(1.0 - k, 3.0)
			match attack:
				"cleave":
					hand_r = hand_r.lerp(Vector3(-0.45, 1.85, -0.2), k)
					twist = -0.6 * k
				"lunge":
					hand_r = hand_r.lerp(Vector3(-0.35, 1.25, -0.45), k)
					twist = -0.7 * k
					pelvis = 1.06 - 0.18 * k
					lean = 0.3 * k
				"sweep":
					hand_r = hand_r.lerp(Vector3(-0.6, 0.7, -0.2), k)
					twist = -1.0 * k
					pelvis = 1.06 - 0.25 * k
			blade_fwd = lerpf(0.9, 0.2, k)
		S.STRIKE, S.RECOVER:
			var k := clampf(t / float(a["strike"]), 0.0, 1.0) if s == S.STRIKE else clampf(1.0 - t / float(a["recover"]), 0.0, 1.0)
			match attack:
				"cleave":
					hand_r = Vector3(0.25, 0.8, 0.55)
					twist = 0.6
					lean = 0.4
				"lunge":
					hand_r = Vector3(-0.1, 1.3, 0.85)
					twist = 0.15
					lean = 0.45
					pelvis = 0.92
					blade_fwd = 2.5
				"sweep":
					hand_r = Vector3(0.6, 0.6, 0.45)
					twist = 1.0
					pelvis = 0.85
			if s == S.RECOVER:
				hand_r = Vector3(-0.3, 1.05, 0.25).lerp(hand_r, k)
				twist *= k
				lean = lerpf(0.08, lean, k)
		S.FLINCH:
			lean = -0.25
		S.STAGGER:
			lean = -0.45 * sin(clampf(t / 1.5, 0.0, 1.0) * PI)
			hand_r = Vector3(-0.45, 0.95, -0.1)
			hand_l = Vector3(0.45, 0.95, -0.1)
		S.DEAD:
			var k := clampf(t / 0.8, 0.0, 1.0)
			tumble = Basis(Vector3.RIGHT, 1.35 * k * k)
			pelvis = 1.06 - 0.6 * k
	var instant := s == S.STRIKE
	rig.hand_r = rig.hand_r.lerp(hand_r, 1.0 if instant else sm)
	rig.hand_l = rig.hand_l.lerp(hand_l, sm)
	rig.pelvis_h = lerpf(rig.pelvis_h, pelvis, sm)
	rig.lean = lerpf(rig.lean, lean, sm)
	rig.twist = lerpf(rig.twist, twist, 1.0 if instant else sm)
	rig.tumble = rig.tumble.slerp(tumble, sm)
	var feet: Array = HumanoidRig.gait_feet(gait, speed, 0.13, 0.9, 0.16)
	if s == S.CIRCLE or speed < 0.3:
		feet = [Vector3(-0.16, 0, -0.12), Vector3(0.16, 0, 0.16)]
	rig.foot_r = rig.foot_r.lerp(feet[0], 1.0 - exp(-25.0 * delta))
	rig.foot_l = rig.foot_l.lerp(feet[1], 1.0 - exp(-25.0 * delta))
	if s in [S.CHASE, S.CIRCLE] and player != null:
		var to := to_local(player.global_position)
		rig.head_turn = lerpf(rig.head_turn, clampf(atan2(to.x, to.z) - rig.twist, -0.8, 0.8), sm)
	else:
		rig.head_turn = lerpf(rig.head_turn, 0.0, sm)
	rig.solve()
	# The blade sits in the right hand, angled forward of the forearm.
	var fd: Vector3 = rig.fore_dir_r
	var bd: Vector3 = (fd + rig.chest_basis.z * blade_fwd).normalized()
	blade.transform = Transform3D(Kit.basis_y(bd, rig.chest_basis.y), rig.wrist_r + fd * 0.06)
	# Eye.
	var pulse := 1.0
	if s == S.WINDUP:
		pulse = 1.3 + 0.7 * absf(sin(t * 20.0))
	elif s == S.STRIKE:
		pulse = 2.2
	var col := eye_mat.emission.lerp(_eye, 1.0 - exp(-25.0 * delta))
	eye_mat.emission = col
	eye_mat.emission_energy_multiplier = 4.0 * pulse * fade
	eye_light.light_color = col
	eye_light.light_energy = 0.9 * pulse * fade
	rig.visible = fade > 0.02
