class_name TrainingDummy
extends Enemy
## The sparring dummy: a development tool for testing hits, reactions,
## guarding, rolling and jumping. Low-poly beige-grey humanoid with a cyan
## glowing face. It stands still and takes hits until made hostile (T / View),
## then cycles four telegraphed attacks, one per hurt level, as in the
## ELDEN-RING-Combat-Rewrite sandbox's dummy:
##
##   overhead slam   orange  stagger (middle)
##   low sweep       blue    flinch (small) - jump it
##   harder slam     red     large stagger
##   hardest slam    purple  knockdown

enum S { IDLE, WINDUP, STRIKE, RECOVER, STAGGER, DEAD }

const AGGRO_RANGE := 4.2
const COOLDOWN := 1.6
const WINDUP := 0.9
const TRACK_UNTIL := 0.6
const STRIKE := 0.1
const RECOVER := 1.2
const STAGGER := 1.6
const RESPAWN := 4.0
const SWINGS := [
	[false, CombatData.Hurt.MIDDLE, Color(1.0, 0.55, 0.15)],
	[true, CombatData.Hurt.SMALL, Color(0.25, 0.55, 1.0)],
	[false, CombatData.Hurt.LARGE, Color(1.0, 0.15, 0.12)],
	[false, CombatData.Hurt.KNOCKDOWN, Color(0.7, 0.25, 1.0)],
]
const FACE := Color(0.35, 0.95, 1.0)

var aggressive := false
var s: S = S.IDLE
var t := 0.0
var next_swing := 0
var low := false
var level := CombatData.Hurt.MIDDLE
var connected := false
var player: Marcus

var rig: HumanoidRig
var face_mat: StandardMaterial3D
var _face_color := FACE


func _init() -> void:
	max_hp = 1200.0
	max_poise = 60.0
	body_radius = 0.45
	body_height = 1.8
	head_height = 1.85
	display_name = "DUMMY"


func _ready() -> void:
	super._ready()
	_build()


func _enter(state: S) -> void:
	s = state
	t = 0.0


func think(dt: float) -> void:
	t += dt
	if player == null:
		player = get_tree().get_first_node_in_group("player") as Marcus
	gravity_move(Vector3.ZERO)
	var to := Vector3.ZERO
	var dist := 99.0
	if player != null:
		to = player.global_position - global_position
		to.y = 0.0
		dist = to.length()
	match s:
		S.IDLE:
			if player != null:
				turn_to(player.global_position, 180.0, dt)
			var same_level := player != null and absf(player.global_position.y - global_position.y) < 1.5
			if aggressive and player != null and not player.is_dead() and same_level and t >= COOLDOWN and dist <= AGGRO_RANGE:
				var sw: Array = SWINGS[next_swing % SWINGS.size()]
				next_swing += 1
				low = sw[0]
				level = sw[1]
				_face_color = sw[2]
				connected = false
				_enter(S.WINDUP)
				telegraph.emit("low" if low else "high")
		S.WINDUP:
			if t < TRACK_UNTIL and player != null:
				turn_to(player.global_position, 240.0, dt)
			if t >= WINDUP:
				_enter(S.STRIKE)
		S.STRIKE:
			if t >= STRIKE:
				_enter(S.RECOVER)
			elif not connected:
				var dmg := [14.0, 20.0, 26.0, 34.0][level] as float
				var stam := [25.0, 35.0, 45.0, 55.0][level] as float
				var r := strike(player, dmg, stam, level, 3.6 if low else 3.4, 180.0 if low else 40.0, low)
				if r != "out_of_reach" and r != "dodged" and r != "jumped" and r != "ignored":
					connected = true
				elif r == "dodged" or r == "jumped":
					# The blow stays live for its whole window: only evasion
					# that outlasts it counts. Nothing else to do here.
					pass
		S.RECOVER:
			_face_color = FACE
			if t >= RECOVER:
				_enter(S.IDLE)
		S.STAGGER:
			_face_color = FACE
			if t >= STAGGER:
				_enter(S.IDLE)
		S.DEAD:
			if t >= RESPAWN:
				revive()
				_face_color = FACE
				_enter(S.IDLE)


func on_stagger(lv: int) -> void:
	super.on_stagger(lv)
	_enter(S.STAGGER)


func on_defeated() -> void:
	_enter(S.DEAD)


# --- Visuals --------------------------------------------------------------------------------

func _build() -> void:
	rig = HumanoidRig.new()
	add_child(rig)
	var shell := Kit.mat("dummy_shell", Color(0.6, 0.57, 0.52), 0.82)
	var joint := Kit.mat("dummy_joint", Color(0.3, 0.29, 0.28), 0.7)
	face_mat = StandardMaterial3D.new()
	face_mat.albedo_color = Color(0.05, 0.15, 0.18)
	face_mat.emission_enabled = true
	face_mat.emission = FACE
	face_mat.emission_energy_multiplier = 2.6
	rig.add_part("pelvis", Kit.limb(0.16, 0.15, 0.13, 0.75, 6, 1), shell)
	rig.add_part("torso", Kit.limb(0.5, 0.16, 0.21, 0.7, 6, 2), shell)
	rig.add_part("neck", Kit.limb(0.1, 0.05, 0.05, 1.0, 6, 1), joint)
	var head: MeshInstance3D = rig.add_part("head", Kit.blob(0.13, func(d: Vector3) -> float: return 1.0 + 0.15 * d.y, 7, 5), shell)
	var face := MeshInstance3D.new()
	face.mesh = Kit.box(Vector3(0.15, 0.07, 0.02))
	face.material_override = face_mat
	face.position = Vector3(0, 0.0, 0.125)
	head.add_child(face)
	for side in ["r", "l"]:
		rig.add_part("shoulder_" + side, Kit.blob(0.07, func(_d: Vector3) -> float: return 1.0, 6, 4), joint)
		rig.add_part("upper_" + side, Kit.limb(0.3, 0.06, 0.05, 1.0, 6, 1), shell)
		rig.add_part("fore_" + side, Kit.limb(0.28, 0.05, 0.045, 1.0, 6, 1), shell)
		rig.add_part("hand_" + side, Kit.limb(0.1, 0.045, 0.04, 0.7, 6, 1), joint)
		rig.add_part("thigh_" + side, Kit.limb(0.46, 0.085, 0.07, 1.0, 6, 1), shell)
		rig.add_part("shin_" + side, Kit.limb(0.45, 0.07, 0.055, 1.0, 6, 1), shell)
		rig.add_part("foot_" + side, Kit.box(Vector3(0.11, 0.07, 0.24)), joint)


func _process(delta: float) -> void:
	if rig == null:
		return
	var sm := 1.0 - exp(-14.0 * delta)
	var hand_r := Vector3(-0.28, 0.95, 0.12)
	var hand_l := Vector3(0.28, 0.95, 0.12)
	var pelvis := 0.95
	var lean := 0.0
	var twist := 0.0
	var tumble := Basis()
	match s:
		S.WINDUP:
			var k := clampf(t / WINDUP, 0.0, 1.0)
			if low:
				hand_r = hand_r.lerp(Vector3(-0.55, 0.9, -0.35), k)
				hand_l = hand_l.lerp(Vector3(-0.1, 0.95, -0.3), k)
				twist = -0.9 * k
				pelvis = 0.95 - 0.12 * k
			else:
				hand_r = hand_r.lerp(Vector3(-0.15, 2.05, -0.1), k)
				hand_l = hand_l.lerp(Vector3(0.15, 2.05, -0.1), k)
				lean = -0.25 * k
		S.STRIKE, S.RECOVER:
			var k := 1.0 if s == S.STRIKE else clampf(1.0 - (t - 0.3) / (RECOVER - 0.3), 0.0, 1.0)
			if low:
				hand_r = Vector3(0.5, 0.45, 0.45).lerp(hand_r, 1.0 - k)
				hand_l = Vector3(0.6, 0.5, 0.2).lerp(hand_l, 1.0 - k)
				twist = 0.9 * k
				pelvis = 0.95 - 0.15 * k
			else:
				hand_r = Vector3(-0.1, 0.5, 0.65).lerp(hand_r, 1.0 - k)
				hand_l = Vector3(0.1, 0.5, 0.65).lerp(hand_l, 1.0 - k)
				lean = 0.55 * k
				pelvis = 0.95 - 0.15 * k
		S.STAGGER:
			var k := sin(clampf(t / STAGGER, 0.0, 1.0) * PI)
			lean = -0.45 * k
			hand_r = Vector3(-0.45, 1.0, -0.15)
			hand_l = Vector3(0.45, 1.0, -0.15)
		S.DEAD:
			var k := clampf(t / 0.6, 0.0, 1.0) * clampf((RESPAWN - t) / 0.5, 0.0, 1.0)
			tumble = Basis(Vector3.RIGHT, -1.45 * k)
			pelvis = 0.95 - 0.5 * k
	var hurt := hurt_amount()
	if hurt > 0.0 and s != S.STAGGER and s != S.DEAD:
		lean -= 0.3 * hurt
	rig.hand_r = rig.hand_r.lerp(hand_r, sm if s != S.STRIKE else 1.0)
	rig.hand_l = rig.hand_l.lerp(hand_l, sm if s != S.STRIKE else 1.0)
	rig.pelvis_h = lerpf(rig.pelvis_h, pelvis, sm)
	rig.lean = lerpf(rig.lean, lean, sm)
	rig.twist = lerpf(rig.twist, twist, sm)
	rig.tumble = rig.tumble.slerp(tumble, sm)
	rig.foot_r = Vector3(-0.15, 0, -0.05)
	rig.foot_l = Vector3(0.15, 0, 0.08)
	rig.solve()
	var pulse := 1.0
	if s == S.WINDUP:
		pulse = 1.6 + 1.4 * absf(sin(t * 18.0))
	face_mat.emission = face_mat.emission.lerp(_face_color, 1.0 - exp(-20.0 * delta))
	face_mat.emission_energy_multiplier = 2.6 * pulse * (0.15 if dead else 1.0)
