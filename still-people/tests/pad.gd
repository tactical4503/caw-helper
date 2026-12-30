extends "res://tests/story.gd"
## Every screen with a controller and nothing else: something is always selected, the d-pad reaches every button, B always leaves. pad.tscn <dir>
const U := JOY_BUTTON_DPAD_UP; const D := JOY_BUTTON_DPAD_DOWN; const L := JOY_BUTTON_DPAD_LEFT; const R := JOY_BUTTON_DPAD_RIGHT
func who_() -> Control: return get_viewport().gui_get_focus_owner()
func all_() -> Array: return ui.screen.find_children("*", "Control", true, false).filter(func(c: Control) -> bool: return c.focus_mode == Control.FOCUS_ALL and c.is_visible_in_tree() and not (c is BaseButton and c.disabled)) if ui.screen else []
func name_(c: Control) -> String: return (c.text if c is Button and c.text != "" else c.get_class() + ":" + str(c.get_index())).left(18)
## walk the focus graph by real presses from wherever it starts
func sweep(what: String, presses := 90) -> void:
	await frames(6); if who_() == null: await pad(D)
	var f := who_(); ok(f != null, what + ": something is selected by the first press"); if f == null: return
	var before := who_(); var moved := 0; for i in mini(presses, 24):
		await pad([D, D, R, D, L, U][i % 6]); if who_() == null: ok(false, what + ": selection got lost"); return
		elif who_() != before: moved += 1; before = who_()
	# then every route the d-pad could take from here, exactly
	var seen := {}; var q := [who_()]; seen[who_()] = 1; while q.size():
		var c: Control = q.pop_back()
		for s in 4:
			var n := c.find_valid_focus_neighbor(s as Side); if n and not seen.has(n) and not (c is Range and s in [SIDE_LEFT, SIDE_RIGHT]): seen[n] = 1; q.append(n)
	var want := all_(); var miss := want.filter(func(c: Variant) -> bool: return not seen.has(c)); ok(miss.is_empty(), "%s: d-pad reaches %d of %d%s" % [what, want.size() - miss.size(), want.size(), "" if miss.is_empty() else ", not: %s" % [miss.slice(0, 8).map(name_)]])
func _ready() -> void:
	await boot(); ui = main.ui; Game.slot = 1; Game.erase(1); await secs(1.0);
	ui.title(); await secs(.3)
	await sweep("title", 24); await shot("title")
	ui.settings(ui.title); await sweep("settings"); await pad(JOY_BUTTON_B); await frames(6); ok(ui.where == "title", "B leaves settings (%s)" % ui.where)
	Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Second Shift"]; ui.auto = true; await main.new_game(); ui.auto = false; p = main.player; st = main.story; p.bot = {}; for k: String in ["met_june", "receiver", "filed", "j_done", "den_court"]: Game.setf(k)
	Game.s.town.code_1969 = true; Game.s.laws.append("tilt"); Game.s.hour = 14.0; st.go("free"); await secs(.6); await pad(JOY_BUTTON_START); await frames(10); ok(ui.screen != null, "Start opens the folder (%s)" % ui.where)
	for i in Shell.TABS.size(): await sweep("folder tab %d (%s)" % [i, ui.tab], 60); await pad(JOY_BUTTON_RIGHT_SHOULDER); await frames(8)
	await pad(JOY_BUTTON_B); await frames(8); ok(ui.screen == null, "B closes the folder")
	for q: Array in [["dial", func() -> void: ui.dial(st.town)], ["exchange", func() -> void: ui.exchange(st.town)], ["den", func() -> void: ui.den_page("court")], ["trunk", func() -> void: ui.chest_page("court")], ["paper", func() -> void: ui.paper(st.town.paper())]]:
		q[1].call(); await sweep(q[0], 40); await pad(JOY_BUTTON_B); await frames(8); ok(ui.screen == null, "B leaves " + q[0])
	ui.creator(); await secs(.6); await sweep("creator", 120); await shot("creator"); Game.erase(1); finish()
