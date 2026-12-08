class_name Game
extends Node3D
## Assembles the Lower Transmission Court: world, atmosphere, city, Marcus,
## the training dummy, three CED officers, the camera and the HUD, and wires
## gameplay signals to sound, effects, camera shake and the combat log.

const QUALITY_NAMES := ["LOW", "MEDIUM", "HIGH"]

var court: Court
var atmosphere: Atmosphere
var backdrop: Backdrop
var marcus: Marcus
var rig: MarcusRig
var dummy: TrainingDummy
var officers: Array[CEDOfficer] = []
var camera: CameraRig
var hud: Hud
var quality := 1
var paused := false
var _combat_t := 0.0
var _fx: Node3D


func _ready() -> void:
	quality = clampi(int(OS.get_environment("IRON_CHOIR_QUALITY")) if OS.has_environment("IRON_CHOIR_QUALITY") else 1, 0, 2)
	court = Court.new()
	court.name = "Court"
	add_child(court)
	atmosphere = Atmosphere.new()
	atmosphere.name = "Atmosphere"
	add_child(atmosphere)
	atmosphere.setup(court, quality as Atmosphere.Quality)
	backdrop = Backdrop.new()
	backdrop.name = "City"
	add_child(backdrop)
	backdrop.build(quality)
	_fx = Node3D.new()
	_fx.name = "Effects"
	add_child(_fx)

	marcus = Marcus.new()
	marcus.name = "Marcus"
	marcus.yaw = PI
	marcus.position = Vector3(0, 0.05, 14)
	add_child(marcus)
	rig = MarcusRig.new(marcus)
	marcus.add_child(rig)

	dummy = TrainingDummy.new()
	dummy.name = "TrainingDummy"
	dummy.yaw = 0.0
	dummy.position = Vector3(1.6, 0.05, 9.2)
	add_child(dummy)

	# CED officers: terrace patrol, east plaza, west walkway.
	_officer(Vector3(-4, TERRACE_Y_SAFE(), -24), Vector3(8, TERRACE_Y_SAFE(), -24), 0.0)
	_officer(Vector3(17, 0.05, 18), Vector3(17, 0.05, 0), PI)
	_officer(Vector3(-21.5, 4.55, -2), Vector3(-21.5, 4.55, -13), PI)

	camera = CameraRig.new()
	camera.name = "CameraRig"
	camera.marcus = marcus
	add_child(camera)

	hud = Hud.new()
	hud.marcus = marcus
	hud.camera = camera
	hud.targets = 1
	hud.quality_name = QUALITY_NAMES[quality]
	add_child(hud)

	_wire()
	_apply_quality()
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.call("start_ambience")
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.add_log("Lower Transmission Court")


static func TERRACE_Y_SAFE() -> float:
	return Court.TERRACE_Y + 0.05


func _officer(at: Vector3, patrol: Vector3, yaw: float) -> void:
	var o := CEDOfficer.new()
	o.name = "CEDOfficer%d" % (officers.size() + 1)
	o.position = at
	o.yaw = yaw
	o.patrol_point = patrol
	add_child(o)
	officers.append(o)
	o.struck.connect(func(p: Vector3) -> void: _spark(p, Color(1.0, 0.6, 0.3), 14))
	o.defeated.connect(func() -> void: hud.add_log("CED officer down"))
	o.telegraph.connect(func(_k: String) -> void: pass)


func _wire() -> void:
	marcus.logged.connect(hud.add_log)
	marcus.hit_landed.connect(_on_hit_landed)
	marcus.took_hit.connect(_on_took_hit)
	marcus.died.connect(func() -> void:
		_sfx("death", marcus.global_position)
		hud.add_log("Signal lost"))
	marcus.respawned.connect(func() -> void:
		camera.recenter()
		hud.add_log("Signal restored"))
	marcus.gadget_pulse.connect(_on_pulse)
	marcus.healed.connect(func(_a: float) -> void: _sfx("flask", marcus.global_position, -4.0))
	marcus.landed.connect(_on_landed)
	marcus.swung.connect(func(id: String) -> void:
		var heavy := id.begins_with("heavy") or id == "light3" or id == "plunge_land" or id == "guard_counter"
		_sfx("swing_heavy" if heavy else "swing", marcus.global_position + Vector3.UP, -2.0, randf_range(0.94, 1.06)))
	marcus.stepped.connect(func(s: float) -> void:
		_sfx("step" if randf() < 0.5 else "step2", marcus.global_position, lerpf(-16.0, -7.0, s), randf_range(0.9, 1.1)))
	dummy.struck.connect(func(p: Vector3) -> void: _spark(p, Color(1.0, 0.75, 0.45), 10))
	dummy.defeated.connect(func() -> void: hud.add_log("Dummy destroyed — it will reset"))


func _sfx(n: String, at: Vector3, db := 0.0, pitch := 1.0) -> void:
	var s := get_node_or_null("/root/Sfx")
	if s != null:
		s.call("play", n, at, db, pitch)


# --- Signal handlers ----------------------------------------------------------------------------

func _on_hit_landed(at: Vector3, strength: float) -> void:
	_sfx("hit_heavy" if strength > 1.2 else "hit", at, 0.0, randf_range(0.92, 1.05))
	_spark(at, Color(1.0, 0.82, 0.55), int(10 + strength * 10))
	camera.shake(0.18 + strength * 0.16)
	_combat_t = 6.0


func _on_took_hit(result: String, amount: float) -> void:
	_combat_t = 6.0
	match result:
		"blocked":
			_sfx("block", marcus.global_position + Vector3.UP * 1.2)
			_spark(marcus.global_position + Vector3.UP * 1.3 + marcus.facing() * 0.6, Color(0.7, 0.85, 1.0), 12)
			camera.shake(0.15)
		"guard_broken":
			_sfx("block", marcus.global_position + Vector3.UP * 1.2, 2.0, 0.7)
			camera.shake(0.4)
			hud.add_log("Guard broken")
		"dodged":
			hud.add_log("Evaded")
		"hit", "killed":
			_sfx("hurt", marcus.global_position + Vector3.UP * 1.2)
			camera.shake(0.25 + amount / 60.0)
			hud.hurt()


func _on_pulse(at: Vector3) -> void:
	_sfx("pulse", at, 2.0)
	camera.shake(0.35)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.9
	tm.outer_radius = 1.0
	tm.rings = 48
	tm.ring_segments = 6
	ring.mesh = tm
	ring.material_override = Kit.unshaded("pulse_ring", Color(0.55, 0.85, 1.0, 0.9))
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fx.add_child(ring)
	ring.global_position = at + Vector3.UP * 0.9
	var light := OmniLight3D.new()
	light.light_color = Color(0.55, 0.85, 1.0)
	light.light_energy = 4.0
	light.omni_range = 8.0
	_fx.add_child(light)
	light.global_position = at + Vector3.UP * 1.2
	var tw := create_tween().set_parallel(true)
	tw.tween_property(ring, "scale", Vector3.ONE * CombatData.GADGET_RADIUS, 0.35).from(Vector3.ONE * 0.3)
	tw.tween_property(light, "light_energy", 0.0, 0.45)
	tw.chain().tween_callback(func() -> void:
		ring.queue_free()
		light.queue_free())


func _on_landed(strength: float) -> void:
	if strength < 0.25:
		return
	_sfx("land", marcus.global_position, lerpf(-10.0, 0.0, strength))
	_dust(marcus.global_position, strength)
	if strength > 0.6:
		camera.shake(strength * 0.3)


# --- Effects ---------------------------------------------------------------------------------------

func _spark(at: Vector3, col: Color, amount: int) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = maxi(amount, 4)
	p.lifetime = 0.35
	p.explosiveness = 1.0
	p.spread = 180.0
	p.direction = Vector3.UP
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 8.0
	p.gravity = Vector3(0, -14, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var m := QuadMesh.new()
	m.size = Vector2(0.05, 0.05)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = Color(col.r * 3.0, col.g * 3.0, col.b * 3.0)
	m.material = mat
	p.mesh = m
	_fx.add_child(p)
	p.global_position = at
	p.emitting = true
	var light := OmniLight3D.new()
	light.light_color = col
	light.light_energy = 2.5
	light.omni_range = 3.0
	_fx.add_child(light)
	light.global_position = at
	var tw := create_tween()
	tw.tween_property(light, "light_energy", 0.0, 0.18)
	tw.tween_interval(0.4)
	tw.tween_callback(func() -> void:
		p.queue_free()
		light.queue_free())


func _dust(at: Vector3, strength: float) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = int(10 + strength * 14)
	p.lifetime = 0.9
	p.explosiveness = 0.95
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.35
	p.emission_ring_inner_radius = 0.2
	p.emission_ring_height = 0.0
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 2.0 + strength * 1.5
	p.gravity = Vector3(0, -0.6, 0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	var m := QuadMesh.new()
	m.size = Vector2(0.4, 0.4)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = load("res://assets/textures/fog_card.png")
	mat.albedo_color = Color(0.55, 0.5, 0.6, 0.35)
	mat.vertex_color_use_as_albedo = true
	m.material = mat
	p.mesh = m
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = grad
	_fx.add_child(p)
	p.global_position = at + Vector3.UP * 0.05
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)


# --- Input and per-frame ----------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_set_paused(not paused)
	elif event.is_action_pressed("help"):
		hud.show_help = not hud.show_help
	elif event.is_action_pressed("debug_overlay"):
		hud.show_debug = not hud.show_debug
	elif paused:
		if event is InputEventKey and event.pressed and not event.echo:
			var k := (event as InputEventKey).keycode
			if k == KEY_F4:
				quality = (quality + 1) % 3
				_apply_quality()
			elif k == KEY_F10:
				get_tree().quit()
		return
	elif event.is_action_pressed("lock_on"):
		if marcus.target != null:
			marcus.target = null
		else:
			marcus.toggle_lock(camera.forward())
			if marcus.target == null:
				camera.recenter()
	elif event.is_action_pressed("dummy_hostile"):
		dummy.aggressive = not dummy.aggressive
		hud.add_log("Dummy: %s" % ("hostile" if dummy.aggressive else "passive"))
	elif event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F4:
		quality = (quality + 1) % 3
		_apply_quality()
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _set_paused(p: bool) -> void:
	paused = p
	hud.paused = p
	get_tree().paused = p
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if p else Input.MOUSE_MODE_CAPTURED


func _apply_quality() -> void:
	# LOW: 75% 3D resolution, no sun shadows. MEDIUM: native, 2048 shadows.
	# HIGH: native, 4096 shadows, 2x MSAA.
	var vp := get_viewport()
	vp.scaling_3d_scale = 0.75 if quality == 0 else 1.0
	vp.msaa_3d = Viewport.MSAA_2X if quality == 2 else Viewport.MSAA_DISABLED
	if atmosphere.sun != null:
		atmosphere.sun.shadow_enabled = quality > 0
	RenderingServer.directional_shadow_atlas_set_size(4096 if quality == 2 else 2048, true)
	hud.quality_name = QUALITY_NAMES[quality]


func _process(delta: float) -> void:
	_combat_t = maxf(_combat_t - delta, 0.0)
	var near := false
	for o in officers:
		if o.alive() and o.global_position.distance_to(marcus.global_position) < 12.0 and o.s != CEDOfficer.S.PATROL:
			near = true
	var in_combat := _combat_t > 0.0 or near or (dummy.aggressive and dummy.global_position.distance_to(marcus.global_position) < 6.0)
	marcus.in_combat = in_combat
	camera.in_combat = in_combat
	# COMBAT TEST counts training targets: the dummy, while it stands.
	hud.targets = 1 if dummy.alive() else 0
	# Falling off the court: respawn after a long fall into the mist.
	if marcus.global_position.y < -30.0 and not marcus.is_dead():
		marcus.hp = 0.0
		marcus.respawn()
