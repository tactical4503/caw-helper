extends Node
## Boot, the low-resolution world, interaction, and the way in and out of a file.
var vp := SubViewport.new(); var view := TextureRect.new(); var mat := ShaderMaterial.new(); var level: Level; var player: Player; var story: Story; var ui = Shell.new(); var running := false; var item_pics := {}; var focus: Object = null; var hold := 0.0; var eased := false; var use_down := false; var zoomed := 0.0; var meter: Meter
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; add_child(vp); vp.process_mode = Node.PROCESS_MODE_PAUSABLE; vp.audio_listener_enable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.handle_input_locally = false; vp.own_world_3d = true; vp.positional_shadow_atlas_size = 0
	var cl := CanvasLayer.new(); cl.layer = 0; add_child(cl); cl.add_child(view); view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; view.stretch_mode = TextureRect.STRETCH_SCALE; view.texture = vp.get_texture(); view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; view.mouse_filter = Control.MOUSE_FILTER_IGNORE; mat.shader = preload("res://shaders/screen.gdshader"); view.material = mat; view.visible = false
	ui.main = self; add_child(ui); meter = Meter.new(self); add_child(meter); get_tree().root.size_changed.connect(settings_changed); settings_changed(); Game.world = self; await get_tree().process_frame; await _pics(); Crowd.sew_all(); if get_tree().root.has_meta("test"): return
	if not OS.get_cmdline_user_args().has("--speed-test"): ui.title(); return
	await meter.run(); ui.speed(ui.title)
func settings_changed() -> void:
	var w := Vector2(get_tree().root.size); var h := int(Cfg.v.world_height); vp.size = Vector2i(maxi(int(ceilf(h * w.x / maxf(w.y, 1))), 64), h); mat.set_shader_parameter("dither", Cfg.v.dither); mat.set_shader_parameter("gain", Cfg.v.brightness)
func _pics() -> void:
	# photograph the three weapons that have no painted icon
	var s := SubViewport.new(); s.size = Vector2i(96, 96); s.own_world_3d = true; s.transparent_bg = true; s.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(s); var c := Camera3D.new(); s.add_child(c); c.position = Vector3(0, 0, 2); c.projection = Camera3D.PROJECTION_ORTHOGONAL; var mi := MeshInstance3D.new(); s.add_child(mi); var mm := Lib.new_actor_mat(); mi.material_override = mm; mm.set_shader_parameter("amb", Vector3(1.3, 1.3, 1.4)); mm.set_shader_parameter("l_pos", PackedVector3Array([Vector3(1, 2, 2), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])); mm.set_shader_parameter("l_col", PackedVector3Array([Vector3(1.6, 1.5, 1.4), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]))
	for id: String in ["w_pin", "w_shears", "w_wrench"]:
		mi.mesh = CharacterModel.gear_mesh(id); var b := mi.mesh.get_aabb(); mi.rotation = Vector3(0, .5, -.75); mi.position = -(mi.basis * b.get_center()); c.size = b.get_longest_axis_size() * 1.05; await get_tree().process_frame; await get_tree().process_frame
		item_pics[id] = ImageTexture.create_from_image(s.get_texture().get_image())
	s.queue_free()
func mouse(capture: bool) -> void: if not get_tree().root.has_meta("test"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if capture and running else Input.MOUSE_MODE_VISIBLE
func _world() -> void:
	if level == null: level = Level.new(); vp.add_child(level); level.build(); await get_tree().process_frame
	for i in 40: if NavigationServer3D.map_get_iteration_id(level.get_world_3d().navigation_map) == 0: await get_tree().physics_frame # nobody is stood anywhere until the ground is known
	if player: vp.remove_child(player); player.queue_free()
	player = Player.new(); player.level = level; Game.player = player; vp.add_child(player); player.cam.current = true; player.apply_look(); player.died.connect(func(_x: Fighter) -> void: _dead()); player.hp = Game.s.hp; player.charges = int(Game.s.charges); player.refresh()
	if story: story.clear(); story.queue_free()
	story = Story.new(); story.level = level; story.p = player; story.ui = ui; vp.add_child(story); running = true; view.visible = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; Sfx.ear = player.cam; ui.hud.muted = false
func new_game() -> void: await ui.fade_to(1, .35); await _world(); ui.close(); player.place(level.mark("spawn"), 0.0); player.yaw = 0.0; story.go("office"); player.place(level.mark("spawn"), _spawn_yaw()); Fx.warm(story, player.global_position + player.fwd()); Game.save(); await ui.fade_to(0, .8)
## A new life. The first time it starts at Weller; anybody who has been out once may walk straight into town.
func begin(short := false) -> void:
	await ui.fade_to(1, .35); await _world(); ui.close(); Game.s.stage = "weller"; Game.s.items = {hands = 1}; Game.s.weapon = "hands"; Game.s.hour = 2.2; Game.s.zone = "pen_c41"; player.place(level.mark("pen_g_in") + Vector3.UP * .05, 0.0); story.setup(); Fx.warm(story, player.global_position + player.fwd())
	if not short: await story.out_.opening()
	if is_instance_valid(player): ui.creator(true); await ui.fade_to(0, .3)
func booked(short: bool) -> void: # the picture has been taken
	await ui.fade_to(1, .2); player.apply_look(); ui.close(); ui.hud.muted = false
	if not short: await story.out_.begin(); return
	Game.s.items = {hands = 1, ruler = 1, mints = 3, coin = 4}; player.set_weapon("ruler"); for k: String in ["met_dell", "pen_dell", "met_boyd", "pen_boyd"]: Game.s.flags[k] = true
	Game.s.flags.pen_count = "forty"; await story.out_.arrive()
func _spawn_yaw() -> float: return player.look_yaw(level.doors.o_back.center())
## A file saved when the town was one straight street: wake up in the same room, and find the furniture where it was left.
func _rehouse() -> void:
	Game.s.map = 2; var where := func(z: String) -> Variant: var h := z.get_slice("_", 0); return level.moved.get("k" if h == "t" else h)
	for id: String in Game.s.home:
		var T: Variant = where.call(Den.D[id].zone) if Den.D.has(id) else null; if T == null: continue
		for q: Dictionary in Game.s.home[id].items: var v := (T as Transform3D) * Vector3(q.p[0], q.p[1], q.p[2]); q.p = [v.x, v.y, v.z, float(q.p[3]) + (T as Transform3D).basis.get_euler().y]
	if (Game.s.pos as Array).size() != 4: return
	var Z := "out"; var at: Array = Game.s.pos; for r: Array in (load("res://assets/rooms_030.json") as JSON).data: # old files never said which room, only where
		if at[0] >= r[1] and at[0] <= r[2] and at[2] >= r[3] and at[2] <= r[4] and at[1] > r[5] - .4 and at[1] < r[6] - .1: Z = r[0]; break
	if Z.begins_with("j_"): return
	var T: Variant = where.call(Z) if Z != "out" else null; var q: Array = Game.s.pos; var v: Vector3 = (T as Transform3D) * Vector3(q[0], q[1], q[2]) if T != null else Vector3.INF
	if T == null or level.zone_at(v + Vector3.UP * .2) != Z: v = level.mark("alder_m" if q[2] < 24 else "orchard_s")
	Game.s.pos = [v.x, v.y, v.z, float(q[3]) + ((T as Transform3D).basis.get_euler().y if T != null else 0.0)]
func load_game(n: int) -> void:
	await ui.fade_to(1, .25); if Game.rehearsal: Game.end_rehearsal()
	if not Game.load_slot(n): await ui.fade_to(0, .2); ui.title(); return
	if Game.s.hp <= 0: Game.s.hp = 100.0
	await _world(); ui.close(); if int(Game.s.map) < 2: _rehouse()
	var q: Array = Game.s.pos; player.place(Vector3(q[0], q[1] + .02, q[2]) if q.size() == 4 else level.mark("spawn"), q[3] if q.size() == 4 else 0.0); story.setup(); Fx.warm(story, player.global_position + player.fwd()); await ui.fade_to(0, .5)
func _exit_tree() -> void: if Crowd.job and Crowd.job.is_started(): Crowd.job.wait_to_finish()
func to_title() -> void:
	Sfx.place("")
	await ui.fade_to(1, .3); if Game.rehearsal: Game.end_rehearsal()
	running = false; get_tree().paused = false; if story: story.clear(); story.queue_free(); story = null
	if player: player.queue_free(); player = null; Game.player = null
	Sfx.ear = null; view.visible = false; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; ui.hud.muted = true; ui.end_talk(); ui.rain(false); ui.title(); await ui.fade_to(0, .4)
func _dead() -> void: player.control = false; Game.s.deaths += 1; await get_tree().create_timer(1.6).timeout; if running and player and player.dead: ui.death()
func _unhandled_input(e: InputEvent) -> void:
	if running and e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and ui.playing(): player.mouse(e.relative)
	elif running and ui.playing() and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: Cfg.v.cam_dist = clampf(Cfg.v.cam_dist + (.1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else -.1), .7, 1.7); zoomed = 1.0
# ---- using things
func _physics_process(d: float) -> void:
	if not running or player == null or get_tree().paused: return
	var h = ui.hud; h.prompt = ""; h.prompt2 = ""
	if player.state == "hide" and player.control: h.prompt = "Get out"; h.prompt2 = "%s to go further in" % Cfg.label("light") if Under.open() else ""; h.prompt_at = player.cam.global_position - player.cam.global_basis.z * 1.5 - player.cam.global_basis.y * .5
	if not player.control or player.dead or not player.state in ["move", "climb"] or player.aiming or story.talking or (story.town.den and story.town.den.ghost): _focus(null); return
	_focus(_find()); if focus == null: use_down = false; return
	h.prompt_at = focus.global_position if focus is Usable else (focus.center() + Vector3.UP * .2 if focus is Door else focus.chest())
	if focus is Usable: h.prompt = focus.label()
	elif focus is Door: h.prompt = story.town.step.prompt(focus) if focus.locked and focus.own else focus.lock_text if focus.locked else ("Close the door" if focus.is_open() else "Open the door"); h.prompt2 = "" if focus.locked or focus.is_open() else "Hold to ease it open"
	elif focus is NPC: h.prompt = "Quiet it" if focus.hostile else "Talk to " + focus.talk_label
	if player.pressed("interact"): use_down = true; hold = 0; eased = false
	if use_down:
		hold += d; if focus is Door and hold > .32 and not eased and not focus.locked and not focus.is_open(): eased = true; use_down = false; focus.use(player.global_position, true)
		elif player.released("interact") or not (focus is Door): use_down = false; _use()
func _use() -> void:
	if focus is Usable: focus.use()
	elif focus is Door:
		if focus.locked and focus.own and story.town.step.use(focus): return
		if focus.locked: story.locked(focus)
		if focus.use(player.global_position): Game.make_noise(focus.center(), 6.0 * (.6 if player.crouching else 1.0), "door", player)
	elif focus is NPC and focus.hostile: _hush(focus)
	elif focus is NPC: focus.on_talk.call(focus)
func _hush(n: NPC) -> void: player.control = false; player.place(n.global_position - n.fwd() * .55, n.facing); player.model.play("hush"); n.quiet_down(); story.quieted(n); await get_tree().create_timer(1.5, false).timeout; if is_instance_valid(player): player.control = true
func _focus(x: Object) -> void:
	if x == focus: return
	if focus != null and is_instance_valid(focus) and focus is Usable: focus.focus(false)
	focus = x; if x is Usable: x.focus(true)
func _find() -> Object:
	var best: Object = null; var bs := 9.0; var o = player.global_position; var f := Vector3(-sin(player.yaw), 0, -cos(player.yaw)); var sc := func(p: Vector3, r: float) -> float:
		var v = p - o; var dy := absf(v.y); v.y = 0; var q = v.length(); if q > r or dy > 2.1: return 99.0
		return q + (0.0 if q < .5 else (1 - f.dot(v / q)) * 1.3)
	for u: Usable in get_tree().get_nodes_in_group("usable"):
		var w := u.global_position; if absf(w.x - o.x) > 4.0 or absf(w.z - o.z) > 4.0: continue # nearly all of them
		var s: float = sc.call(u.global_position, u.radius) + (.7 if u.minor else (-1.0 if u.major else 0.0)); if s < bs - .15 and u.ok() and (level.zone_at(u.global_position) == player.zone or s < 1.3): bs = s - .15; best = u
	if player.state != "move": return best if best and best.key == "sill" else null
	for n: Node in get_tree().get_nodes_in_group("res") + get_tree().get_nodes_in_group("foe"):
		if absf(n.global_position.x - o.x) > 4.0 or absf(n.global_position.z - o.z) > 4.0 or n.dead or (n.hostile and not n.quietable()) or (not n.hostile and n.talk_label == "") or n.mind == "flee": continue
		var s: float = sc.call(n.global_position, 1.35 if n.hostile else 2.2) - .4; if s < bs and (n.zone == player.zone or s < 1.6 and player.clear_to(n.chest())): bs = s; best = n
	for q: Door in level.doors.values(): if absf(q.global_position.x - o.x) < 4.5 and absf(q.global_position.z - o.z) < 4.5: var s: float = sc.call(q.center() - Vector3.UP, 1.7); if s < bs: bs = s; best = q
	return best
