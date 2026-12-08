class_name Enemy
extends CharacterBody3D
## Shared body for anything Marcus can fight: health, poise, hit-stop, the
## hurt volume his blade is tested against, and the strike test used to hit
## him back. Subclasses decide what to do each tick in `think`.

signal struck(at: Vector3)
signal defeated
signal telegraph(kind: String)

@export var max_hp := 600.0
@export var max_poise := 45.0
## Hurt volume: a capsule from the feet to the shoulders and a head sphere.
@export var body_radius := 0.42
@export var body_height := 1.75
@export var head_height := 1.82
@export var head_radius := 0.22
@export var display_name := "TARGET"

var hp := 600.0
var poise := 45.0
var hit_stop := 0.0
var since_hit := 99.0
var yaw := PI
var last_hit_key := ""
var hurt_level := -1
var hurt_t := 0.0
var hurt_from := Vector3.ZERO
var dead := false
var dead_t := 0.0
var home := Vector3.ZERO
var home_yaw := 0.0


func _ready() -> void:
	add_to_group("enemies")
	hp = max_hp
	poise = max_poise
	var shape := CapsuleShape3D.new()
	shape.radius = body_radius
	shape.height = maxf(body_height, body_radius * 2.0 + 0.01)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = body_height * 0.5
	add_child(col)
	collision_layer = 4
	collision_mask = 1 | 2
	floor_snap_length = 0.4
	floor_max_angle = deg_to_rad(47.0)
	home = global_position
	home_yaw = yaw
	rotation.y = yaw


func alive() -> bool:
	return not dead


func facing() -> Vector3:
	return CMath.dir_of(yaw)


## Where Marcus's lock-on aims and the camera frames.
func lock_point() -> Vector3:
	return global_position + Vector3.UP * body_height * 0.75


## First point where any blade position of `sweep` (pairs of world points)
## touches the hurt volume, or null.
func blade_contact(sweep: Array, radius: float) -> Variant:
	var feet := global_position + Vector3.UP * body_radius
	var shoulders := global_position + Vector3.UP * (body_height - body_radius)
	var head := global_position + Vector3.UP * head_height
	for seg in sweep:
		var a: Vector3 = seg[0]
		var b: Vector3 = seg[1]
		if CMath.segment_distance(a, b, feet, shoulders) <= radius + body_radius:
			return _closest_on(a, b, (feet + shoulders) * 0.5)
		if CMath.segment_distance(a, b, head, head) <= radius + head_radius:
			return _closest_on(a, b, head)
	return null


static func _closest_on(a: Vector3, b: Vector3, p: Vector3) -> Vector3:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
	return a + ab * t


## Returns a suffix for the combat log, empty if nothing notable happened.
func take_hit(damage: float, poise_damage: float, level: int, from: Vector3) -> String:
	if dead:
		return ""
	hp -= damage
	since_hit = 0.0
	hurt_from = from
	struck.emit(lock_point())
	if hp <= 0.0:
		hp = 0.0
		dead = true
		dead_t = 0.0
		on_defeated()
		defeated.emit()
		return "%s defeated" % display_name
	poise -= poise_damage
	if poise <= 0.0:
		poise = max_poise
		on_stagger(maxi(level, CombatData.Hurt.LARGE))
		return "%s staggered" % display_name
	on_flinch(level)
	return ""


## Tests whether a strike reaches `player` and hands it over. `low` sweeps
## pass under a jumping player; `half_arc` is in degrees either side of facing.
func strike(player: Marcus, damage: float, stamina: float, level: int, reach: float, half_arc: float, low := false) -> String:
	if player == null or player.is_dead():
		return "ignored"
	var to := player.global_position - global_position
	var dy := absf(to.y)
	to.y = 0.0
	var d := to.length()
	if d > reach + 0.4 or dy > 2.2:
		return "out_of_reach"
	if d > 0.05 and to.normalized().dot(facing()) < cos(deg_to_rad(half_arc)):
		return "out_of_reach"
	return player.receive_hit({"damage": damage, "stamina": stamina, "from": global_position, "low": low, "level": level})


func _physics_process(_delta: float) -> void:
	const DT := CombatData.DT
	if hit_stop > 0.0:
		hit_stop -= DT
		return
	since_hit += DT
	if since_hit > 5.0:
		poise = max_poise
	if hurt_level >= 0:
		hurt_t += DT
	if dead:
		dead_t += DT
	think(DT)
	rotation.y = yaw


func gravity_move(horizontal: Vector3) -> void:
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if is_on_floor():
		velocity.y = -1.0
	else:
		velocity.y = maxf(velocity.y - CombatData.GRAVITY * CombatData.DT, -CombatData.TERMINAL_VELOCITY)
	move_and_slide()


func turn_to(p: Vector3, rate_deg: float, dt: float) -> void:
	var to := p - global_position
	to.y = 0.0
	if to.length() > 0.01:
		yaw = CMath.turn_toward(yaw, CMath.yaw_of(to), deg_to_rad(rate_deg) * dt)


func revive() -> void:
	dead = false
	hp = max_hp
	poise = max_poise
	hurt_level = -1
	global_position = home
	yaw = home_yaw
	velocity = Vector3.ZERO


# --- Overridden by subclasses ---------------------------------------------------------
func think(_dt: float) -> void:
	pass


func on_flinch(level: int) -> void:
	hurt_level = level
	hurt_t = 0.0


func on_stagger(level: int) -> void:
	hurt_level = level
	hurt_t = 0.0


func on_defeated() -> void:
	pass


## 0..1 strength of a hit reaction for the rig, decaying.
func hurt_amount() -> float:
	if hurt_level < 0:
		return 0.0
	var dur := [0.3, 0.5, 1.1, 1.8][hurt_level] as float
	return clampf(1.0 - hurt_t / dur, 0.0, 1.0)


func sfx(name: String, at: Vector3, volume_db := 0.0, pitch := 1.0) -> void:
	var bus := get_node_or_null("/root/Sfx")
	if bus != null:
		bus.play(name, at, volume_db, pitch)
