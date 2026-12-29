extends Harness
## Every screen at the size in RES, with long names and the largest text. Reports any control that leaves the window.
func look(n: String) -> void:
	await secs(.35); await shot(n); var W: Rect2 = main.ui.root.get_global_rect().grow(2); var bad := []
	for c: Control in main.ui.screen.find_children("*", "Control", true, false):
		if not (c is Label or c is BaseButton or c is Range) or not c.is_visible_in_tree() or c is ScrollBar: continue
		var q: Node = c; var inside := false; while q != main.ui.screen: q = q.get_parent(); if q is ScrollContainer: inside = true
		if not inside and not W.encloses(c.get_global_rect()): bad.append("%s %s" % [c.get("text"), c.get_global_rect()])
	ok(bad.is_empty(), "%s fits %s" % [n, bad.slice(0, 3)])
func _ready() -> void:
	await boot(); var ui: Shell = main.ui; Cfg.v.text = 1.35 if args.has("big") else 1.0; Game.slot = 3; for i in [1, 2, 3]: Game.erase(i)
	Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Usher Nine"]; Game.s.recipe.name = "Bartholomew Featherstone"; ui.title(); await look("title"); await main.new_game(); for k in ["shears", "wrench", "pin", "fork", "leaguecoat", "mirror", "key", "tape", "postcard", "chair", "parcel", "transfers", "receiver", "belljaw"]: Game.give(k, 2, true)
	for k in ["met_june", "receiver", "met_alma", "tape_heard", "met_dot", "vale_n", "lester_n", "met_wick", "coat_awake"]: Game.setf(k)
	Game.s.legend = "The Bell-Breaking Pipe Visitor"; Game.s.points = 2; Game.s.stage = "jubilee"; for i in 9: Game.note("Entry %d. Mrs Vale rents three chairs every October. Two are for her. She never says who the third is for." % i); Game.s.witnesses.append({who = "Mrs Vale", look = "a head like a beetle's, swept back", act = "climbing through the window of number nine"})
	Game.save(); for k: String in Shell.TABS: ui.folder(k); await look("f_" + k)
	for k: String in Shell.SETS: ui._stab = k; ui.settings(ui.close); await look("s_" + k)
	ui.files(false); await look("files"); ui.confirm("File 2 is in use. Write over it?", ui.close, ui.close); await look("confirm"); ui.credits(); await look("credits"); ui.contract(); await look("contract"); ui._back(); await secs(.2); ui.report_card(); await look("report"); ui._back(); await secs(.2); ui.night_card(); await look("night"); ui._back(); await secs(.2); ui.death(); await secs(3); await look("death"); Game.erase(3); finish()
