class_name Meter
extends CanvasLayer
## The numbers behind the picture, for whoever is playing: a small overlay (F3), and a speed test that visits five busy places and writes down how each one ran.
## Nothing here estimates: every figure is read from the engine while the scene is really running.
const SCENES := [["alder", "Alder Street, eight in the morning"], ["inside", "A full diner at lunchtime"], ["fight", "Six against one"], ["powers", "Eight powers at once"], ["homes", "Orchard Street, everyone leaving for work"]]
const WARM := 3.5; const LONG := 12.0; const FILE := "user://speed_test.txt"
var main: Node; var box := PanelContainer.new(); var lab := Label.new(); var ft: PackedFloat32Array = []; var t := 0.0; var running := false; var keep: PackedFloat32Array = []; var _was := 0; var graph: Graph; var length := LONG; var warm := WARM
func _init(m: Node) -> void: main = m; layer = 50; process_mode = PROCESS_MODE_ALWAYS; name = "Meter"
func _ready() -> void:
	var root := Control.new(); root.theme = Ui.theme() if Ui.th == null else Ui.th; root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(Ui.full(root)); root.add_child(box); box.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_theme_stylebox_override("panel", Ui.flat(Color(Ui.INK, .86), Ui.LINE, 1, 8)); box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT); box.position.x = 16; box.grow_vertical = 2
	var v := Ui.vb(4); box.add_child(v); lab.add_theme_font_override("font", Ui.mono); lab.add_theme_font_size_override("font_size", 14); lab.add_theme_color_override("font_color", Ui.BONE); v.add_child(lab); graph = Graph.new(); v.add_child(graph); box.visible = false
func _input(e: InputEvent) -> void: if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F3: Cfg.set_v("meter", not Cfg.v.meter); get_viewport().set_input_as_handled()
func _process(d: float) -> void:
	var now := Time.get_ticks_usec(); var ms := (now - _was) / 1000.0 if _was else d * 1000.0; _was = now; ft.append(ms); if ft.size() > 180: ft.remove_at(0)
	if running: keep.append(ms)
	box.visible = Cfg.v.meter and main.ui.playing() and main.running; if not box.visible: return
	graph.v = ft; graph.queue_redraw(); t -= d; if t > 0: return
	t = .5; var q := look(); var w := stat(ft); lab.text = "%3.0f frames a second   (F3 hides this)\nframe  %5.1f ms   slowest 1 in 100  %5.1f\ngame   %5.1f ms   physics  %5.1f\ndraws  %4d   triangles %6d\nmemory %4d MB   textures and meshes %4d MB\npeople %2d near, %2d far, %2d of them thinking\nworld drawn at %d x %d" % [1000.0 / maxf(w.avg, .01), w.avg, w.low, q.cpu, q.phys, q.draws, q.tris, q.mem, q.vram, q.near, q.far, q.full, main.vp.size.x, main.vp.size.y]
## what is going on this instant
func look() -> Dictionary:
	var near := 0; var far := 0; var full := 0; for n: Node in get_tree().get_nodes_in_group("res") + get_tree().get_nodes_in_group("foe"):
		if not n is NPC or not n.is_visible_in_tree(): continue
		if n.model.get("is_far"): far += 1
		else: near += 1
		if not n.lite and not n.frozen and not n.dead: full += 1
	return {cpu = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, phys = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, draws = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), tris = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), mem = int(OS.get_static_memory_usage() / 1048576), vram = int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576), near = near, far = far, full = full}
static func stat(a: PackedFloat32Array) -> Dictionary:
	if a.is_empty(): return {avg = 0.0, low = 0.0, worst = 0.0, over = 0.0}
	var s := a.duplicate(); s.sort(); var sum := 0.0; var over := 0; for x: float in s: sum += x; if x > 33.4: over += 1
	return {avg = sum / s.size(), low = s[mini(int(s.size() * .99), s.size() - 1)], worst = s[-1], over = 100.0 * over / s.size()}
# ---- the speed test
## Takes a borrowed file: nothing is written over, and the title screen comes back at the end.
func run() -> Dictionary:
	Game.unsaved = true; var s := Game.fresh(); s.recipe = Recipe.presets()["Second Shift"]; Game.s = s; for k: String in ["met_june", "receiver", "filed", "j_done"]: s.flags[k] = true
	s.ending = "perform"; var sync := DisplayServer.window_get_vsync_mode(); if DisplayServer.get_name() != "headless": DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var cap := Engine.max_fps; Engine.max_fps = 0; await main.ui.fade_to(1, .3); await main._world(); main.ui.close(); var out := {}; var p: Player = main.player; var st: Story = main.story; p.bot = {stick = Vector2.ZERO}; p.max_hp = 99999; p.hp = 99999; Game.s.hour = 8.0; st.go("free"); Fx.warm(st, p.global_position + p.fwd()); main.ui.hud.goal = ""; await main.ui.fade_to(0, .3)
	while not st.town.crowd.ready_: await get_tree().process_frame
	for q: Array in SCENES: out[q[0]] = await _scene(q[0], q[1], p, st)
	Engine.max_fps = cap; if DisplayServer.get_name() != "headless": DisplayServer.window_set_vsync_mode(sync)
	write(out); running = false; await main.to_title(); Game.unsaved = false; Game.s = Game.fresh(); return out
func _scene(id: String, title: String, p: Player, st: Story) -> Dictionary:
	main.ui.hint("Speed test: " + title); var lv: Level = main.level; var a := Vector3.ZERO; var look_ := 0.0; var h := 8.0
	match id:
		"alder": a = Vector3(-40, .1, 1); look_ = -PI / 2
		"inside": h = 12.4; a = lv.off("diner_till_use", Vector3(-1.2, .05, .4)); look_ = p.look_yaw(Vector3.ZERO)
		"fight", "powers": a = Vector3(-20, .1, 1); look_ = -PI / 2; h = 16.0
		"homes": a = Vector3(-34, .1, 56); look_ = -PI / 2; h = 7.7
	Game.s.hour = h; Game.s.time = Town.phase(h); if lv.time != Game.s.time: lv.set_time(Game.s.time)
	p.place(a, look_); lv.follow(a); st.town.crowd.settle(); p.set_state("move"); p.pitch = -.1; var foes: Array = []
	if id == "inside": p.yaw = p.look_yaw(lv.mark("diner_tv")); p.facing = p.yaw
	if id in ["fight", "powers"]: for i in 6: var n := st.who("test%d" % i, ["foot", "coat", "pin"][i % 3], a + Vector3(4.0 + i % 3, 0, (i - 2.5) * 1.1), 0.0, "coat" if i % 3 < 2 else "pin"); n.hp = 9999; n.max_hp = 9999; n.susp = 1; n.set_mind("chase"); foes.append(n)
	if id == "powers": for k: String in Laws.D: if not Game.s.laws.has(k): Game.s.laws.append(k)
	var u := 0.0; var next := 0.0; var k := 0; var S := {draws = 0, tris = 0, near = 0, far = 0, full = 0, cpu = 0.0, phys = 0.0, mem = 0, vram = 0}; var got := 0; keep = []; var P := ["tilt", "loose", "airwave", "nap", "applause", "standin", "passenger", "dark", "snare", "moth", "kneel", "wound"]; var last := Time.get_ticks_msec()
	while u < warm + length:
		await get_tree().process_frame; var dt := minf((Time.get_ticks_msec() - last) / 1000.0, .25); last = Time.get_ticks_msec(); u += dt; running = u > warm; p.hp = p.max_hp; p.stam = 100; next -= dt
		p.bot = {stick = Vector2.ZERO, look = Vector2(sin(u * .55) * .45, 0) if id != "fight" else Vector2.ZERO}; if id in ["alder", "homes"]: p.bot.stick = Vector2(0, -.45)
		if id == "fight" and next <= 0: next = .5; k += 1; p.bot["light" if k % 3 else "heavy"] = 2; if p.lock == null and foes.size() and is_instance_valid(foes[0]): p.lock = foes[0]
		if id == "powers" and next <= 0: next = .6; p.stam = 200; p.laws.cd = {}; p.laws.cast(P[k % P.size()]); k += 1
		if running and int(u * 4) != int((u - dt) * 4): var q := look(); got += 1; for x: String in ["draws", "tris"]: S[x] = maxi(S[x], q[x])
		if running and got: var q := look(); for x: String in ["near", "far", "full", "mem", "vram"]: S[x] = maxi(S[x], q[x])
		if running: S.cpu += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0 * dt; S.phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0 * dt
	running = false; for f: Variant in foes: if is_instance_valid(f): f.queue_free()
	p.lock = null; p.set_state("move"); p.model.stop(); if id == "powers": p.laws._lights_back()
	S.cpu /= length; S.phys /= length; S.merge(stat(keep)); S.title = title; return S
func write(out: Dictionary) -> void:
	var L := ["STILL PEOPLE %s speed test" % ProjectSettings.get_setting("application/config/version"), "Graphics: %s, %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version()], "Processor: %s, %d threads" % [OS.get_processor_name(), OS.get_processor_count()], "System: %s %s" % [OS.get_name(), OS.get_version()], "Window %d x %d, world drawn at %d x %d" % [get_tree().root.size.x, get_tree().root.size.y, main.vp.size.x, main.vp.size.y], ""]
	for id: String in out: var q: Dictionary = out[id]; L.append_array([q.title, "   %.1f frames a second on average (%.1f ms). Slowest 1 in 100: %.1f ms. Longest: %.1f ms. Frames under 30 a second: %.1f%%" % [1000.0 / maxf(q.avg, .01), q.avg, q.low, q.worst, q.over], "   up to %d draws, %d triangles, %d MB memory, %d MB on the graphics side" % [q.draws, q.tris, q.mem, q.vram], "   people: %d close, %d far, %d thinking. Game code %.1f ms, physics %.1f ms" % [q.near, q.far, q.full, q.cpu, q.phys], ""])
	var f := FileAccess.open(FILE, FileAccess.WRITE); if f: f.store_string("\r\n".join(L)); f.close()
	print("\n".join(L))
## one bar a frame. The line is 30 a second: bars should stay under it
class Graph extends Control:
	var v: PackedFloat32Array = []
	func _init() -> void: custom_minimum_size = Vector2(360, 44); mouse_filter = MOUSE_FILTER_IGNORE
	func _draw() -> void:
		for i in v.size(): var h := minf(v[i] / 50.0, 1.0) * 44; draw_rect(Rect2(i * 2, 44 - h, 2, h), Ui.STAMP if v[i] > 33.4 else (Ui.SODIUM if v[i] > 17 else Ui.PHONE))
		var y := 44 - 44 * 33.3 / 50.0; draw_line(Vector2(0, y), Vector2(360, y), Color(Ui.BONE, .6))
