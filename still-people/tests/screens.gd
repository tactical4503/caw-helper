extends Harness
func _ready() -> void:
	await boot(); var ui: Shell = main.ui; for i in [1, 2, 3]: Game.erase(i)
	await secs(.2); ui.title(); await secs(.4); await shot("01_title"); await press("New file"); await secs(.2); await shot("02_files"); await to_booth(1); ok(ui.screen is Creator, "creator opens"); await shot("03_create_body")
	var c: Creator = ui.screen
	if args.size() < 2 or args[1] == "simple": for k: String in Creator.SIMPLE.keys().slice(1): c.go(k); await secs(.9 if k in ["voice", "movement", "personality", "colors"] else 1.5); await shot("04_s_" + k)
	if args.size() < 2 or args[1] == "adv":
		c._mode("advanced"); for k: String in Creator.ADV: c.go(k); await secs(1.0); await shot("05_" + k)
	finish()
