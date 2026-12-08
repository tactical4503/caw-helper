class_name HumanoidRig
extends Node3D
## A jointed figure posed by targets: pelvis height, chest tilt and twist,
## hand and foot positions (arms and legs solved with two-bone IK). The
## training dummy and the CED officer are built on it; each supplies its own
## meshes and proportions.

var root: Node3D
var parts := {}
var upper_arm := 0.3
var forearm := 0.28
var thigh := 0.46
var shin := 0.45
var shoulder_w := 0.2
var hip_w := 0.11
var chest_len := 0.5
var neck_len := 0.12

# Pose inputs (node-local, facing +Z).
var pelvis_h := 0.95
var lean := 0.0
var twist := 0.0
var side_lean := 0.0
var hand_r := Vector3(-0.3, 1.0, 0.1)
var hand_l := Vector3(0.3, 1.0, 0.1)
var foot_r := Vector3(-0.12, 0, 0)
var foot_l := Vector3(0.12, 0, 0)
var head_turn := 0.0
var tumble := Basis()

# Joint outputs, for attaching props.
var chest_pos := Vector3.ZERO
var chest_basis := Basis()
var head_pos := Vector3.ZERO
var head_basis := Basis()
var wrist_r := Vector3.ZERO
var wrist_l := Vector3.ZERO
var fore_dir_r := Vector3.DOWN


func _ready() -> void:
	root = Node3D.new()
	add_child(root)


func add_part(name: String, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := Kit.instance(root, mesh, mat)
	parts[name] = mi
	return mi


func solve() -> void:
	var pivot := Vector3(0, 0.7, 0)
	root.transform = Transform3D(tumble, pivot - tumble * pivot)
	var pb := Basis(Vector3.UP, twist * 0.4) * Basis(Vector3.RIGHT, lean * 0.3)
	chest_basis = Basis(Vector3.UP, twist) * Basis(Vector3.RIGHT, lean) * Basis(Vector3.FORWARD, side_lean)
	var pelvis := Vector3(0, pelvis_h, 0)
	chest_pos = pelvis + chest_basis * Vector3(0, chest_len, 0)
	var neck := pelvis + chest_basis * Vector3(0, chest_len + 0.04, 0)
	head_basis = chest_basis * Basis(Vector3.UP, head_turn) * Basis(Vector3.RIGHT, -lean * 0.5)
	head_pos = neck + head_basis * Vector3(0, neck_len, 0)
	_put("pelvis", pelvis, pb)
	_put("torso", pelvis, chest_basis)
	_put("neck", neck, chest_basis)
	_put("head", head_pos, head_basis)
	var sh_r := chest_pos + chest_basis * Vector3(-shoulder_w, -0.05, 0)
	var sh_l := chest_pos + chest_basis * Vector3(shoulder_w, -0.05, 0)
	_put("shoulder_r", sh_r, chest_basis)
	_put("shoulder_l", sh_l, chest_basis)
	wrist_r = _limb("upper_r", "fore_r", sh_r, hand_r, upper_arm, forearm, chest_pos + chest_basis * Vector3(-0.4, -0.5, -0.4))
	wrist_l = _limb("upper_l", "fore_l", sh_l, hand_l, upper_arm, forearm, chest_pos + chest_basis * Vector3(0.4, -0.5, -0.4))
	fore_dir_r = (wrist_r - _elbow_r).normalized()
	_set_between("hand_r", wrist_r, wrist_r + fore_dir_r * 0.1)
	_set_between("hand_l", wrist_l, wrist_l + (wrist_l - _elbow_l).normalized() * 0.1)
	var fwd := chest_basis.z
	var hip_r := pelvis + pb * Vector3(-hip_w, -0.04, 0)
	var hip_l := pelvis + pb * Vector3(hip_w, -0.04, 0)
	var ankle_r := _limb("thigh_r", "shin_r", hip_r, foot_r + Vector3.UP * 0.08, thigh, shin, hip_r + fwd * 0.7)
	var ankle_l := _limb("thigh_l", "shin_l", hip_l, foot_l + Vector3.UP * 0.08, thigh, shin, hip_l + fwd * 0.7)
	var fb := Basis(Vector3.UP, atan2(fwd.x, fwd.z))
	_put("foot_r", ankle_r - Vector3.UP * 0.08, fb)
	_put("foot_l", ankle_l - Vector3.UP * 0.08, fb)


var _elbow_r := Vector3.ZERO
var _elbow_l := Vector3.ZERO


func _limb(a_name: String, b_name: String, root_p: Vector3, target: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:
	var mid := Kit.ik(root_p, target, l1, l2, pole)
	var end := mid + (target - mid).normalized() * l2
	if a_name == "upper_r":
		_elbow_r = mid
	elif a_name == "upper_l":
		_elbow_l = mid
	_set_between(a_name, root_p, mid)
	_set_between(b_name, mid, end)
	return end


func _put(name: String, at: Vector3, b: Basis) -> void:
	if parts.has(name):
		(parts[name] as Node3D).transform = Transform3D(b.orthonormalized(), at)


func _set_between(name: String, a: Vector3, b: Vector3) -> void:
	if parts.has(name):
		(parts[name] as Node3D).transform = Transform3D(Kit.basis_y(b - a, Vector3.FORWARD), a)


## A simple walking cycle for foot targets.
static func gait_feet(phase: float, speed: float, width: float, stride: float, lift: float) -> Array:
	var k := clampf(speed / 3.0, 0.0, 1.0)
	var r := Vector3(-width, maxf(sin(phase), 0.0) * lift * k, cos(phase) * stride * 0.5 * k)
	var l := Vector3(width, maxf(-sin(phase), 0.0) * lift * k, -cos(phase) * stride * 0.5 * k)
	return [r, l]
