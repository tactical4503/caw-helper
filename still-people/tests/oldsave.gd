extends "res://tests/story.gd"
## Files saved by 0.3.0, before the streets moved, opened in this version. oldsave.tscn <dir>
func _ready() -> void:
	await boot(); ui = main.ui; ui.auto = true
	for n: int in [1, 2, 3]:
		DirAccess.copy_absolute("res://tests/saves/file_%d.json" % n, ProjectSettings.globalize_path(Game.path(n))); var was: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/saves/file_%d.json" % n)); was.zone = ["", "k_c3", "h_din", "out"][n]
		Game.slot = n; await main.load_game(n); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}; await secs(1.0); var z = main.level.zone_at(p.global_position + Vector3.UP * .2)
		ok(Game.count("coin") == int(was.items.coin) and Game.flag("receiver") and int(Game.s.map) == 2, "file %d opens with everything in it" % n)
		ok(z == was.zone or was.zone == "out" and z == "out", "file %d: left in %s, found in %s" % [n, was.zone, z]); var a := p.global_position
		p.bot = {stick = Vector2(0, -1)}; await secs(.7); var b := p.global_position; p.bot = {stick = Vector2(0, 1)}; await secs(1.2); ok(maxf(a.distance_to(b), a.distance_to(p.global_position)) > .5 and p.global_position.y > -4, "file %d: can walk from there" % n); p.bot = {stick = Vector2.ZERO}
		if n == 1: var q: Dictionary = Game.s.home.court.items[0]; ok(main.level.zone_at(Vector3(q.p[0], q.p[1] + .2, q.p[2])) == "k_c3", "the armchair is still in number three")
		ok(st.town.crowd != null and st.town.happen != null, "file %d: the town is inhabited" % n); ok(Game.save(n), "file %d saves again" % n); await shot("old%d" % n)
	finish()
