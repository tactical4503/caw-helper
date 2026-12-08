extends SceneTree
## Headless gameplay tests. Loads the real level, then drives Marcus through
## his input path (input_driver) frame by frame and checks combat rules and
## the traversal route.
##   godot --headless --path . -s tests/sim_test.gd
## Exits with code 1 if any check fails.

var game: Game
var m: Marcus
var mv := Vector2.ZERO
var held := {}  # button name -> bool
var passed := 0
var failed := 0
var acts: Array[String] = []


func _initialize() -> void:
	game = (load("res://main.tscn") as PackedScene).instantiate() as Game
	root.add_child(game)
	_run.call_deferred()


func _drive(f: Marcus.Frame) -> void:
	f.mv = mv
	f.walk = false
	for n in ["dodge", "jump", "light", "heavy", "guard", "gadget", "flask"]:
		(f.get(n) as Marcus.BtnState).feed(held.get(n, false))


func _ticks(n: int) -> void:
	for i in n:
		await physics_frame
		if m == null:
			continue
		if m.state == Marcus.State.ACT and (acts.is_empty() or acts[-1] != m.act_id):
			acts.append(m.act_id)
		elif m.state != Marcus.State.ACT and not acts.is_empty() and acts[-1] != "-":
			acts.append("-")


func _tap(button: String, frames := 2) -> void:
	held[button] = true
	await _ticks(frames)
	held[button] = false


func check(name: String, ok: bool, detail := "") -> void:
	if ok:
		passed += 1
		print("PASS  ", name, ("   " + detail) if detail != "" else "")
	else:
		failed += 1
		print("FAIL  ", name, ("   " + detail) if detail != "" else "")


func _place(at: Vector3, yaw: float) -> void:
	m.global_position = at
	m.yaw = yaw
	m.rotation.y = yaw
	m.cam_yaw = yaw
	m.velocity = Vector3.ZERO
	m.state = Marcus.State.GROUND
	m.speed = 0.0
	m.buffer = Marcus.Req.NONE
	m.hp = CombatData.MAX_HP
	m.stamina = CombatData.MAX_STAMINA
	m.target = null
	mv = Vector2.ZERO
	held.clear()


func _reset_dummy() -> void:
	game.dummy.hp = game.dummy.max_hp
	game.dummy.poise = game.dummy.max_poise


func _run() -> void:
	await _ticks(10)
	m = game.marcus
	m.input_driver = _drive
	game.camera.set_process(false)
	game.camera.set_process_unhandled_input(false)
	# Officers would interfere with scripted checks.
	for o in game.officers:
		o.queue_free()
	game.officers.clear()
	await _ticks(5)

	await _combat()
	await _defence()
	await _traversal()

	print("RESULT  %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


# --- Combat -----------------------------------------------------------------------------------

func _combat() -> void:
	var d := game.dummy
	var face := CMath.yaw_of(d.global_position - Vector3(1.6, 0, 10.9))
	# One light attack lands on the dummy.
	_place(Vector3(1.6, 0.05, 10.9), face)
	_reset_dummy()
	await _ticks(3)
	var hp0 := d.hp
	acts.clear()
	await _tap("light")
	await _ticks(40)
	check("light attack hits the dummy", d.hp < hp0, "dummy hp %.0f -> %.0f" % [hp0, d.hp])
	check("light attack plays light1", acts.has("light1"), str(acts))

	# A second press during light1 is buffered and chains into light2.
	_place(Vector3(1.6, 0.05, 10.9), face)
	await _ticks(20)
	acts.clear()
	await _tap("light")
	await _ticks(18)  # light1 listens from frame 7 (tick 14)
	await _tap("light")
	await _ticks(90)
	var i1 := acts.find("light1")
	check("buffered press chains light1 -> light2", i1 >= 0 and acts.find("light2") == i1 + 1, str(acts))

	# Newest press wins: heavy then light during light1 gives light2, not heavy.
	_place(Vector3(1.6, 0.05, 10.9), face)
	await _ticks(20)
	acts.clear()
	await _tap("light")
	await _ticks(16)
	await _tap("heavy")
	await _ticks(2)
	await _tap("light")
	await _ticks(90)
	check("newest buffered press wins", acts.has("light2") and not acts.has("heavy_charge"), str(acts))

	# Hit-stop: the attacker freezes briefly on contact.
	_place(Vector3(1.6, 0.05, 10.9), face)
	await _ticks(20)
	var saw_stop := false
	await _tap("light")
	for i in 30:
		await _ticks(1)
		if m.hit_stop > 0.0:
			saw_stop = true
	check("hit-stop on contact", saw_stop)

	# Tap dodge -> roll; hold dodge -> sprint, no roll.
	_place(Vector3(-6, 0.05, 14), PI)
	await _ticks(10)
	acts.clear()
	mv = Vector2(0, 1)
	await _tap("dodge", 3)
	await _ticks(40)
	check("tap dodge rolls", acts.has("roll"), str(acts))
	_place(Vector3(-6, 0.05, 20), PI)
	await _ticks(10)
	acts.clear()
	mv = Vector2(0, 1)
	held["dodge"] = true
	await _ticks(45)
	var sprinting := m.speed > CombatData.RUN_SPEED + 0.5
	held["dodge"] = false
	await _ticks(2)
	check("hold dodge sprints", sprinting and not acts.has("roll"), "speed %.1f %s" % [m.speed, str(acts)])
	mv = Vector2.ZERO
	await _ticks(40)

	# Stamina is spent by attacks.
	_place(Vector3(1.6, 0.05, 10.9), face)
	await _ticks(10)
	var st0 := m.stamina
	await _tap("light")
	await _ticks(30)  # paid when the hit window opens (frame 12.5)
	check("attacks spend stamina", m.stamina < st0, "%.0f -> %.0f" % [st0, m.stamina])
	await _ticks(40)

	# Charged heavy does more damage than an uncharged one.
	_place(Vector3(1.6, 0.05, 10.9), face)
	_reset_dummy()
	await _ticks(20)
	var a := d.hp
	acts.clear()
	await _tap("heavy", 2)
	await _ticks(150)
	var quick := a - d.hp
	print("INFO  quick heavy acts ", acts)
	_place(Vector3(1.6, 0.05, 10.9), face)
	_reset_dummy()
	await _ticks(20)
	a = d.hp
	await _tap("heavy", 72)  # held through the charge window
	await _ticks(150)
	var charged := a - d.hp
	check("charged heavy outdamages quick heavy", charged > quick and quick > 0.0, "quick %.0f charged %.0f" % [quick, charged])


# --- Defence ----------------------------------------------------------------------------------

func _hit_info(from: Vector3, low := false) -> Dictionary:
	return {"from": from, "damage": 20.0, "stamina": 20.0, "level": CombatData.Hurt.MIDDLE, "low": low}


func _defence() -> void:
	var front := Vector3(0, 0, 10)
	# Roll i-frames.
	_place(Vector3(0, 0.05, 14), PI)
	await _ticks(10)
	mv = Vector2(0, 1)
	await _tap("dodge", 2)
	var r := ""
	for i in 12:
		await _ticks(1)
		if m.invincible():
			r = m.receive_hit(_hit_info(front))
			break
	check("roll i-frames evade a hit", r == "dodged", r)
	mv = Vector2.ZERO
	await _ticks(40)

	# Guard from the front blocks; from behind does not.
	_place(Vector3(0, 0.05, 14), PI)
	await _ticks(5)
	held["guard"] = true
	await _ticks(10)
	r = m.receive_hit(_hit_info(front))
	check("guard blocks a frontal hit", r == "blocked", r)
	await _ticks(30)
	r = m.receive_hit(_hit_info(Vector3(0, 0, 18)))
	check("guard does not block from behind", r == "hit", r)
	held["guard"] = false
	await _ticks(60)

	# Guard break when stamina runs out.
	_place(Vector3(0, 0.05, 14), PI)
	await _ticks(5)
	held["guard"] = true
	await _ticks(10)
	m.stamina = 5.0
	r = m.receive_hit(_hit_info(front))
	check("guard breaks at zero stamina", r == "guard_broken", r)
	held["guard"] = false
	await _ticks(80)

	# Jumping clears a low sweep.
	_place(Vector3(0, 0.05, 14), PI)
	await _ticks(5)
	await _tap("jump")
	await _ticks(14)
	r = m.receive_hit(_hit_info(front, true))
	check("jump clears a low sweep", r == "jumped", "%s (feet %.2f m up)" % [r, m.feet_height_above_ground()])
	await _ticks(60)

	# The training dummy, when hostile, actually attacks.
	_place(Vector3(1.6, 0.05, 11.4), CMath.yaw_of(game.dummy.global_position - Vector3(1.6, 0, 11.4)))
	game.dummy.aggressive = true
	var hp0 := m.hp
	await _ticks(60 * 5)
	game.dummy.aggressive = false
	check("hostile dummy attacks", m.hp < hp0, "hp %.0f -> %.0f" % [hp0, m.hp])
	await _ticks(60 * 4)


# --- Traversal ---------------------------------------------------------------------------------

## Walks toward each waypoint in turn. A waypoint is [point, jump_within]:
## jump when the horizontal distance to the point falls below jump_within
## (0 = no jump). Returns false if a waypoint is not reached in time.
func _route(name: String, points: Array, timeout_s := 8.0) -> bool:
	for wp in points:
		var p: Vector3 = wp[0]
		var jump_within: float = wp[1]
		var jumped := false
		var t := 0.0
		while true:
			var to := p - m.global_position
			var flat := Vector2(to.x, to.z).length()
			if flat < 0.6 and m.state != Marcus.State.AIR and m.state != Marcus.State.MANTLE:
				break
			m.cam_yaw = CMath.yaw_of(Vector3(to.x, 0, to.z))
			mv = Vector2(0, 1)
			if jump_within > 0.0 and not jumped and flat < jump_within and m.state == Marcus.State.GROUND:
				jumped = true
				held["jump"] = true
			elif held.get("jump", false):
				held["jump"] = false
			# Pressing jump again in the air asks for a mantle at a ledge.
			if jumped and m.state == Marcus.State.AIR and m.velocity.y < 1.0:
				held["jump"] = not held.get("jump", false)
			await _ticks(1)
			t += CombatData.DT
			if t > timeout_s:
				mv = Vector2.ZERO
				held.clear()
				check(name, false, "stuck before %s at %s (state %s)" % [p, m.global_position, Marcus.State.keys()[m.state]])
				return false
	mv = Vector2.ZERO
	held.clear()
	await _ticks(20)
	return true


func _traversal() -> void:
	# West: long ramp from the plaza to the walkway, then the stair to the terrace.
	_place(Vector3(-21.5, 0.05, 23.0), PI)
	await _ticks(5)
	if await _route("west ramp", [[Vector3(-21.5, 4.5, 2.0), 0.0]], 10.0):
		check("west ramp reaches the walkway", absf(m.global_position.y - Court.WEST_Y) < 0.3, "y %.2f" % m.global_position.y)
	if await _route("west stair", [[Vector3(-21.5, 4.5, -10.0), 0.0], [Vector3(-21.5, 6, -19.0), 0.0]], 10.0):
		check("west stair reaches the terrace", absf(m.global_position.y - Court.TERRACE_Y) < 0.3, "y %.2f" % m.global_position.y)

	# The grand stair from the plaza to the terrace.
	_place(Vector3(0.0, 0.05, -2.0), PI)
	await _ticks(5)
	if await _route("grand stair", [[Vector3(0.0, 6, -19.0), 0.0]], 8.0):
		check("grand stair reaches the terrace", absf(m.global_position.y - Court.TERRACE_Y) < 0.3, "y %.2f" % m.global_position.y)

	# Terrace to the relay platform (y 12) by the east stair.
	_place(Vector3(15.5, Court.TERRACE_Y + 0.05, -17.0), PI)
	await _ticks(5)
	if await _route("relay stair", [[Vector3(15.5, 12, -30.0), 0.0]], 10.0):
		check("stair reaches the relay platform", absf(m.global_position.y - Court.HIGH_Y) < 0.3, "y %.2f" % m.global_position.y)
	# Across the high bridge to the west tower.
	if await _route("high bridge", [[Vector3(8.0, 12, -32.0), 0.0], [Vector3(-12.0, 12, -32.0), 0.0], [Vector3(-18.0, 12, -30.0), 0.0]], 12.0):
		check("high bridge reaches the west tower", absf(m.global_position.y - Court.HIGH_Y) < 0.3, "y %.2f" % m.global_position.y)
	# Drop-down shortcut: off the open south edge of the west tower to the terrace.
	var hp0 := m.hp
	if await _route("tower drop", [[Vector3(-14.5, 6, -24.0), 0.0]], 6.0):
		check("drop from the tower lands on the terrace alive", absf(m.global_position.y - Court.TERRACE_Y) < 0.3 and not m.is_dead(), "y %.2f hp %.0f -> %.0f" % [m.global_position.y, hp0, m.hp])
	# And through the parapet gap back down to the plaza (6 m).
	if await _route("terrace drop", [[Vector3(-16.5, 6, -17.0), 0.0], [Vector3(-16.5, 0, -12.0), 0.0]], 8.0):
		check("drop through the parapet gap reaches the plaza", absf(m.global_position.y) < 0.3 and not m.is_dead(), "y %.2f hp %.0f" % [m.global_position.y, m.hp])

	# East: jump the stepping blocks, mantle to the watch, jump the gap.
	_place(Vector3(15.0, 0.05, 14.0), PI)
	await _ticks(5)
	if await _route("east block 1", [[Vector3(15.0, 1.2, 9.0), 2.6]]):
		check("jump onto block 1 (1.2 m)", m.global_position.y > 1.0, "y %.2f" % m.global_position.y)
	if await _route("east block 2", [[Vector3(18.3, 2.4, 6.2), 3.0]]):
		check("jump onto block 2 (2.4 m)", m.global_position.y > 2.2, "y %.2f" % m.global_position.y)
	if await _route("east watch", [[Vector3(20.5, 4.2, 0.5), 3.6]]):
		check("jump + mantle onto the East Watch (4.2 m)", m.global_position.y > 4.0, "y %.2f" % m.global_position.y)
	if await _route("east gap", [[Vector3(21.0, 4.2, -2.5), 0.0], [Vector3(21.0, 4.2, -10.5), 6.4]]):
		check("jump the gap to the gantry", m.global_position.y > 4.0, "y %.2f z %.2f" % [m.global_position.y, m.global_position.z])
	if await _route("gantry ramp", [[Vector3(21.75, 4.2, -13.0), 0.0], [Vector3(21.75, 6, -19.0), 0.0]]):
		check("gantry ramp reaches the terrace", absf(m.global_position.y - Court.TERRACE_Y) < 0.3, "y %.2f" % m.global_position.y)

	# Wall-jump shaft: jump at the west wall, then kick off toward the east one.
	_place(Vector3(11.6, 0.05, -10.5), PI)
	await _ticks(5)
	var top := 0.0
	held["jump"] = true
	await _ticks(2)
	held["jump"] = false
	var side := 1.0
	for i in 150:
		m.cam_yaw = PI
		mv = Vector2(side, 0.3)
		if m.state == Marcus.State.AIR and m.velocity.y < 2.0 and i % 6 == 0:
			held["jump"] = true
		else:
			held["jump"] = false
		if m.get_slide_collision_count() > 0:
			side = -side
		await _ticks(1)
		top = maxf(top, m.global_position.y)
	mv = Vector2.ZERO
	held.clear()
	print("INFO  wall-jump shaft: highest point %.2f m" % top)
	check("wall jumps gain height in the shaft", top > 2.5, "peak %.2f m" % top)
