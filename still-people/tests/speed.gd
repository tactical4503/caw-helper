extends Harness
## The player's own speed test, run the way the menu runs it, shortened. speed.tscn <dir> [seconds]
func _ready() -> void:
	always = true; await boot(); Game.slot = 2; Game.erase(2); main.meter.warm = 1.5; main.meter.length = float(args[1]) if args.size() > 1 else 4.0; Cfg.v.meter = true; Cfg.changed.emit()
	var r = [{}]; var go := func() -> void: r[0] = await main.meter.run()
	go.call(); var i := 0; while r[0].is_empty(): await secs(4.0); i += 1; if i < 12: get_viewport().get_texture().get_image().save_png(dir + "/s%02d.png" % i)
	ok(r[0].size() == 5, "five places"); for k: String in r[0]: ok(r[0][k].avg > 0 and r[0][k].draws > 0, "%s was measured" % k)
	ok(not FileAccess.file_exists(Game.path(2)), "no file was written over"); ok(not Game.unsaved and main.ui.where == "title", "and the title is back"); main.ui.speed(main.ui.title); await secs(.5); await shot("result"); Cfg.v.meter = false; Cfg.save(); finish()
