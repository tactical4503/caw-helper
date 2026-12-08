class_name Hud
extends CanvasLayer
## The HUD, after the target frame: warm ivory italic serif type, thin
## geometric rules, burgundy health, muted blue stamina, a segmented gadget
## gauge and compact item slots with live controller prompts. A live portrait
## of Marcus is rendered from the scene. Everything shown here is functional.

const IVORY := Color(0.95, 0.91, 0.82)
const IVORY_DIM := Color(0.95, 0.91, 0.82, 0.55)
const BURGUNDY := Color(0.72, 0.1, 0.12)
const BURGUNDY_DARK := Color(0.3, 0.04, 0.06)
const BLUE := Color(0.33, 0.55, 0.9)
const PANEL := Color(0.03, 0.025, 0.04, 0.55)
const GOLD := Color(0.86, 0.68, 0.36)

var marcus: Marcus
var camera: CameraRig
var draw: Control
var title_font: Font
var body_font: Font
var jp_font: Font
var portrait_vp: SubViewport
var portrait_cam: Camera3D
var portrait_light: OmniLight3D
var _hp_shown := 1.0
var _hp_lag := 1.0
var _hurt_flash := 0.0
var _log: Array = []  # [text, age]
var death_t := -1.0
var show_help := false
var show_debug := false
var paused := false
var training_label := "TRAINING MODE"
var mode_label := "COMBAT TEST"
var targets := 1
var quality_name := "MEDIUM"


func _ready() -> void:
	layer = 10
	title_font = load("res://assets/fonts/LiberationSerif-BoldItalic.ttf")
	body_font = load("res://assets/fonts/LiberationSerif-Bold.ttf")
	jp_font = load("res://assets/fonts/NotoSerifJP-Bold-subset.otf")
	draw = Control.new()
	draw.set_anchors_preset(Control.PRESET_FULL_RECT)
	draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw.draw.connect(_on_draw)
	add_child(draw)
	_portrait()


func _portrait() -> void:
	portrait_vp = SubViewport.new()
	portrait_vp.size = Vector2i(128, 128)
	portrait_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	portrait_vp.own_world_3d = false
	add_child(portrait_vp)
	portrait_cam = Camera3D.new()
	portrait_cam.fov = 30.0
	portrait_cam.near = 0.05
	portrait_cam.far = 6.0
	portrait_vp.add_child(portrait_cam)
	# A small warm key light on Marcus's face for the portrait. It shares the
	# world, so it is kept short-ranged and soft enough to pass as lamp bounce.
	portrait_light = OmniLight3D.new()
	portrait_light.light_color = Color(1.0, 0.72, 0.5)
	portrait_light.light_energy = 0.9
	portrait_light.omni_range = 1.4
	portrait_light.light_specular = 0.6
	portrait_vp.add_child(portrait_light)


func add_log(text: String) -> void:
	_log.append([text, 0.0])
	if _log.size() > 4:
		_log.pop_front()


func hurt() -> void:
	_hurt_flash = 1.0


func _process(delta: float) -> void:
	if marcus == null:
		return
	if portrait_vp.world_3d == null:
		portrait_vp.world_3d = get_viewport().world_3d
	# The portrait camera looks at Marcus's face from a three-quarter angle.
	var head := marcus.global_position + Vector3.UP * 1.62
	var f := marcus.facing()
	var r := marcus.right()
	portrait_cam.global_position = head + f * 1.15 + r * 0.38 + Vector3.UP * 0.02
	portrait_cam.look_at(head + Vector3.UP * 0.06, Vector3.UP)
	portrait_light.global_position = head + f * 0.7 + r * 0.5 + Vector3.UP * 0.25
	var hp := marcus.hp / CombatData.MAX_HP
	_hp_shown = lerpf(_hp_shown, hp, 1.0 - exp(-20.0 * delta))
	if hp < _hp_lag:
		_hp_lag = maxf(hp, _hp_lag - delta * 0.35)
	else:
		_hp_lag = hp
	_hurt_flash = maxf(_hurt_flash - delta * 2.5, 0.0)
	for l in _log:
		l[1] = float(l[1]) + delta
	while not _log.is_empty() and float(_log[0][1]) > 4.0:
		_log.pop_front()
	if marcus.is_dead():
		death_t = maxf(death_t, 0.0) + delta
	else:
		death_t = -1.0
	draw.queue_redraw()


func _prompt(action: String) -> String:
	var c := get_node_or_null("/root/Controls")
	return str(c.call("prompt", action)) if c != null else action


# --- Drawing ---------------------------------------------------------------------------------

func _text(pos: Vector2, s: String, size: int, col: Color, font: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	var fnt := font if font != null else title_font
	draw.draw_string(fnt, pos + Vector2(1.5, 1.5), s, align, width, size, Color(0, 0, 0, col.a * 0.7))
	draw.draw_string(fnt, pos, s, align, width, size, col)


func _slant_bar(x: float, y: float, w: float, h: float, fill: float, col: Color, lag := -1.0) -> void:
	# A parallelogram bar with a thin ivory frame, the way the target frame has it.
	var sk := h * 0.6
	var frame := PackedVector2Array([Vector2(x + sk, y), Vector2(x + w + sk, y), Vector2(x + w, y + h), Vector2(x, y + h)])
	draw.draw_colored_polygon(frame, PANEL)
	if lag > fill:
		var lw := w * clampf(lag, 0.0, 1.0)
		draw.draw_colored_polygon(PackedVector2Array([Vector2(x + sk, y), Vector2(x + lw + sk, y), Vector2(x + lw, y + h), Vector2(x, y + h)]), Color(0.95, 0.75, 0.6, 0.6))
	var fw := w * clampf(fill, 0.0, 1.0)
	if fw > 0.5:
		draw.draw_colored_polygon(PackedVector2Array([Vector2(x + sk, y), Vector2(x + fw + sk, y), Vector2(x + fw, y + h), Vector2(x, y + h)]), col)
		# Highlight along the top edge.
		draw.draw_line(Vector2(x + sk, y + 1), Vector2(x + fw + sk - 1, y + 1), col.lightened(0.45), 1.0)
	frame.append(frame[0])
	draw.draw_polyline(frame, IVORY_DIM, 1.0, true)


func _on_draw() -> void:
	if marcus == null:
		return
	var vs := draw.get_viewport_rect().size
	var s := clampf(vs.y / 720.0, 0.75, 2.0)
	var pad := 26.0 * s

	# --- Top left: portrait, name, bars, weapon. -----------------------------------
	var px := pad
	var py := pad
	var ps := 84.0 * s
	draw.draw_rect(Rect2(px - 3, py - 3, ps + 6, ps + 6), BURGUNDY_DARK)
	draw.draw_texture_rect(portrait_vp.get_texture(), Rect2(px, py, ps, ps), false)
	draw.draw_rect(Rect2(px, py, ps, ps), GOLD, false, 1.5)
	var nx := px + ps + 18.0 * s
	_text(Vector2(nx, py + 26.0 * s), "MARCUS VANE", int(30 * s), IVORY)
	var bar_w := 330.0 * s
	_slant_bar(nx, py + 36.0 * s, bar_w, 15.0 * s, _hp_shown, BURGUNDY, _hp_lag)
	_text(Vector2(nx + bar_w + 22.0 * s, py + 50.0 * s), "%d / %d" % [ceili(marcus.hp), int(CombatData.MAX_HP)], int(18 * s), IVORY, body_font)
	var st := clampf(marcus.stamina / CombatData.MAX_STAMINA, 0.0, 1.0)
	_slant_bar(nx, py + 56.0 * s, bar_w * 0.78, 8.0 * s, st, BLUE)
	_text(Vector2(nx, py + 84.0 * s), "THE LAST WORD   /   SWORD", int(17 * s), IVORY_DIM)

	# --- Top right: mode. -------------------------------------------------------------
	var rx := vs.x - pad
	for i in 3:
		var sx := rx - 268.0 * s + i * 11.0 * s
		draw.draw_colored_polygon(PackedVector2Array([Vector2(sx + 6 * s, py + 4 * s), Vector2(sx + 11 * s, py + 4 * s), Vector2(sx + 5 * s, py + 22 * s), Vector2(sx, py + 22 * s)]), BURGUNDY)
	draw.draw_string(jp_font, Vector2(rx - 168.0 * s, py + 21.0 * s), "訓練区域", HORIZONTAL_ALIGNMENT_RIGHT, 168.0 * s, int(20 * s), IVORY)
	_text(Vector2(rx - 300.0 * s, py + 42.0 * s), training_label, int(12 * s), IVORY_DIM, body_font, HORIZONTAL_ALIGNMENT_RIGHT, 300.0 * s)
	_text(Vector2(rx - 300.0 * s, py + 76.0 * s), mode_label, int(30 * s), IVORY, title_font, HORIZONTAL_ALIGNMENT_RIGHT, 300.0 * s)
	draw.draw_line(Vector2(rx - 230.0 * s, py + 84.0 * s), Vector2(rx, py + 84.0 * s), IVORY_DIM, 1.0)
	draw.draw_line(Vector2(rx - 230.0 * s, py + 84.0 * s), Vector2(rx - 238.0 * s, py + 90.0 * s), IVORY_DIM, 1.0)
	_text(Vector2(rx - 300.0 * s, py + 108.0 * s), "%02d    TARGET%s" % [targets, "" if targets == 1 else "S"], int(18 * s), IVORY, title_font, HORIZONTAL_ALIGNMENT_RIGHT, 300.0 * s)

	# --- Bottom left: armament and items. ---------------------------------------------
	var by := vs.y - pad - 72.0 * s
	var slot := 64.0 * s
	draw.draw_rect(Rect2(pad, by - slot - 10.0 * s, slot, slot), PANEL)
	draw.draw_rect(Rect2(pad, by - slot - 10.0 * s, slot, slot), BURGUNDY, false, 2.0)
	_sword_icon(Rect2(pad, by - slot - 10.0 * s, slot, slot))
	# Flask.
	var fx := pad
	var fy := by
	var small := 52.0 * s
	draw.draw_rect(Rect2(fx, fy, small, small), PANEL)
	draw.draw_rect(Rect2(fx, fy, small, small), IVORY_DIM, false, 1.0)
	_flask_icon(Rect2(fx, fy, small, small), marcus.flasks > 0)
	_text(Vector2(fx + small - 14.0 * s, fy + small - 6.0 * s), str(marcus.flasks), int(16 * s), IVORY, body_font)
	_text(Vector2(fx + small + 10.0 * s, fy + small * 0.65), "[%s]" % _prompt("flask"), int(13 * s), IVORY_DIM, body_font)
	_text(Vector2(pad + slot + 10.0 * s, by - slot * 0.5 - 6.0 * s), "LIGHT [%s]   HEAVY [%s]   GUARD [%s]" % [_prompt("attack_light"), _prompt("attack_heavy"), _prompt("guard")], int(13 * s), IVORY_DIM, body_font)

	# --- Bottom right: gadget charge. ---------------------------------------------------
	var gw := 250.0 * s
	var gx := vs.x - pad - gw - 70.0 * s
	var gy := vs.y - pad - 30.0 * s
	_text(Vector2(gx, gy - 12.0 * s), "GADGET CHARGE", int(20 * s), IVORY)
	var segs := CombatData.GADGET_SEGMENTS
	var seg_w := gw / segs
	var sk := 10.0 * s
	var outer := PackedVector2Array([Vector2(gx + sk, gy), Vector2(gx + gw + sk, gy), Vector2(gx + gw, gy + 18.0 * s), Vector2(gx, gy + 18.0 * s), Vector2(gx + sk, gy)])
	draw.draw_colored_polygon(outer.slice(0, 4), PANEL)
	for i in segs:
		var fill := clampf(marcus.gadget_charge - i, 0.0, 1.0)
		var x0 := gx + i * seg_w + 4.0 * s
		var w := (seg_w - 8.0 * s) * fill
		if w > 0.5:
			var col := GOLD if marcus.gadget_charge >= 2.0 else GOLD.darkened(0.35)
			draw.draw_colored_polygon(PackedVector2Array([Vector2(x0 + sk * 0.7, gy + 4.0 * s), Vector2(x0 + w + sk * 0.7, gy + 4.0 * s), Vector2(x0 + w, gy + 14.0 * s), Vector2(x0, gy + 14.0 * s)]), col)
	draw.draw_polyline(outer, IVORY_DIM, 1.0, true)
	_text(Vector2(gx + gw + 22.0 * s, gy + 16.0 * s), "[%s]" % _prompt("gadget"), int(18 * s), IVORY, title_font)

	# --- Lock-on reticle and target health. --------------------------------------------
	if marcus.target != null and camera != null:
		var e := marcus.target as Enemy
		var wp := e.lock_point()
		if not camera.cam.is_position_behind(wp):
			var sp := camera.cam.unproject_position(wp)
			var r := 9.0 * s
			draw.draw_polyline(PackedVector2Array([sp + Vector2(0, -r), sp + Vector2(r, 0), sp + Vector2(0, r), sp + Vector2(-r, 0), sp + Vector2(0, -r)]), IVORY, 1.5, true)
			draw.draw_circle(sp, 2.0 * s, BURGUNDY)
			var hb := camera.cam.unproject_position(e.global_position + Vector3.UP * (e.body_height + 0.45))
			var w := 90.0 * s
			_slant_bar(hb.x - w * 0.5, hb.y, w, 5.0 * s, e.hp / e.max_hp, BURGUNDY)
			_text(Vector2(hb.x - w * 0.5, hb.y - 4.0 * s), e.display_name, int(11 * s), IVORY_DIM, body_font)

	# --- Combat log. --------------------------------------------------------------------------
	var ly := vs.y - pad - 120.0 * s
	for i in _log.size():
		var l: Array = _log[_log.size() - 1 - i]
		var a := clampf(4.0 - float(l[1]), 0.0, 1.0)
		_text(Vector2(vs.x * 0.5 - 200.0 * s, ly - i * 20.0 * s), str(l[0]).to_upper(), int(14 * s), Color(IVORY, a * 0.85), body_font, HORIZONTAL_ALIGNMENT_CENTER, 400.0 * s)

	# --- Hurt flash. ----------------------------------------------------------------------------
	if _hurt_flash > 0.0:
		var c := Color(0.55, 0.02, 0.04, 0.35 * _hurt_flash)
		draw.draw_rect(Rect2(0, 0, vs.x, 40.0 * s), c)
		draw.draw_rect(Rect2(0, vs.y - 40.0 * s, vs.x, 40.0 * s), c)

	# --- Death. ----------------------------------------------------------------------------------
	if death_t >= 0.0:
		var a := clampf(death_t / 0.8, 0.0, 1.0)
		draw.draw_rect(Rect2(0, vs.y * 0.42, vs.x, vs.y * 0.16), Color(0, 0, 0, 0.6 * a))
		_text(Vector2(0, vs.y * 0.52), "SIGNAL  LOST", int(54 * s), Color(BURGUNDY.lightened(0.2), a), title_font, HORIZONTAL_ALIGNMENT_CENTER, vs.x)

	if show_help or paused:
		_help(vs, s)
	if show_debug:
		var lines := [
			"FPS %d   frame %.1f ms" % [Engine.get_frames_per_second(), 1000.0 / maxf(Engine.get_frames_per_second(), 1.0)],
			"draw calls %d   objects %d" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)],
			"primitives %d" % RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			"quality %s (F4)" % quality_name,
			"state %s  %s %.1f" % [Marcus.State.keys()[marcus.state], marcus.act_id, marcus.act_f],
			"pos %.1f %.1f %.1f" % [marcus.global_position.x, marcus.global_position.y, marcus.global_position.z],
		]
		for i in lines.size():
			_text(Vector2(pad, vs.y * 0.3 + i * 18.0 * s), lines[i], int(14 * s), IVORY, body_font)


func _help(vs: Vector2, s: float) -> void:
	var w := 520.0 * s
	var h := 400.0 * s
	var x := (vs.x - w) * 0.5
	var y := (vs.y - h) * 0.5
	draw.draw_rect(Rect2(x, y, w, h), Color(0.02, 0.015, 0.03, 0.86))
	draw.draw_rect(Rect2(x, y, w, h), IVORY_DIM, false, 1.0)
	_text(Vector2(x + 24 * s, y + 40 * s), "PAUSED" if paused else "CONTROLS", int(28 * s), IVORY)
	draw.draw_line(Vector2(x + 24 * s, y + 52 * s), Vector2(x + w - 24 * s, y + 52 * s), BURGUNDY, 1.5)
	var rows := [
		["Move / look", "WASD + mouse", "L stick / R stick"],
		["Jump (again at a marked wall: wall jump)", "SPACE", "A"],
		["Roll (tap) / sprint (hold)", "SHIFT", "B"],
		["Light attack (in the air: plunge)", "LMB", "RB"],
		["Heavy attack (hold to charge)", "RMB", "LT"],
		["Guard", "Q", "LB"],
		["Lock on / switch target", "MMB, TAB / flick", "R3 / flick"],
		["Dead Frequency pulse (2 segments)", "F", "RT"],
		["Flask", "R", "X"],
		["Walk", "ALT", "tilt lightly"],
		["Training dummy hostile", "T", "VIEW"],
		["Pause / controls / debug", "ESC / H / F3", "START"],
	]
	for i in rows.size():
		var ry := y + 82 * s + i * 24 * s
		_text(Vector2(x + 24 * s, ry), rows[i][0], int(14 * s), IVORY, body_font)
		_text(Vector2(x + 300 * s, ry), rows[i][1], int(14 * s), GOLD, body_font)
		_text(Vector2(x + 420 * s, ry), rows[i][2], int(14 * s), IVORY_DIM, body_font)
	if paused:
		_text(Vector2(x + 24 * s, y + h - 20 * s), "ESC resume    F4 graphics quality    F10 quit", int(14 * s), IVORY_DIM, body_font)


func _sword_icon(r: Rect2) -> void:
	# THE LAST WORD in silhouette, diagonal across the slot.
	var c := r.get_center()
	var d := Vector2(1, -1).normalized()
	var n := Vector2(d.y, -d.x)
	var L := r.size.x * 0.42
	var tip := c + d * L
	var base := c - d * L * 0.35
	var bw := r.size.x * 0.06
	draw.draw_colored_polygon(PackedVector2Array([base + n * bw, tip + n * bw * 0.6, tip - n * bw * 0.2, base - n * bw]), Color(0.82, 0.83, 0.86))
	draw.draw_line(base + n * bw * 2.6, base - n * bw * 2.6, GOLD, 3.0)
	draw.draw_line(base, c - d * L * 0.62, Color(0.2, 0.12, 0.1), 4.0)
	draw.draw_circle(c - d * L * 0.66, 3.0, GOLD)


func _flask_icon(r: Rect2, full: bool) -> void:
	var c := r.get_center()
	var w := r.size.x * 0.22
	var col := Color(0.95, 0.55, 0.2, 0.9) if full else Color(0.4, 0.35, 0.3, 0.6)
	draw.draw_rect(Rect2(c.x - w, c.y - w * 0.4, w * 2.0, w * 2.0), col)
	draw.draw_rect(Rect2(c.x - w * 0.35, c.y - w * 1.4, w * 0.7, w * 1.0), col.darkened(0.2))
	draw.draw_rect(Rect2(c.x - w, c.y - w * 0.4, w * 2.0, w * 2.0), IVORY_DIM, false, 1.0)
