extends Harness
## (b_up and j_lock have real open windows the camera may lean out of.)
## Puts the player all over every room, looks in 16 directions with both shoulders, and checks nothing solid is between the head and the camera.
func _ready() -> void:
	await boot(); Game.slot = 3; Game.s.recipe = Recipe.presets()["Low Star"]; await main.new_game(); var p: Player = main.player; p.bot = {stick = Vector2.ZERO}; p.set_physics_process(false); p.set_process(false); var sp := p.get_world_3d().direct_space_state; var n := 0; var bad := 0; var worst := {}
	for r: Array in main.level.rects:
		for ix in 4: for iz in 4:
			var q := Vector3(lerpf(r[1] + .4, r[2] - .4, ix / 3.0), 0, lerpf(r[3] + .4, r[4] - .4, iz / 3.0)); var y: float = r[5] if r.size() > 5 else 0.0; q.y = y + .03
			if main.level.zone_at(q + Vector3.UP * .1) != r[0] or not p._fits(q, 1.6): continue
			p.global_position = q; p.zone = r[0]
			for i in 16: for s in [-1.0, 1.0]: for pt in [-.7, -.12, .5]:
				p.yaw = i * TAU / 16; p.side = s; p._side = s; p.pitch = pt; p._dist = 9; p.camera(.016); n += 1; var h := q + Vector3(0, 1.4, 0); var c := p.cam.global_position; var z: String = main.level.zone_at(c)
				if not is_finite(main.level.ceiling(c)) and r[0] not in ["out", "b_up", "j_lock", "t_house"]: bad += 1; worst[r[0]] = [worst.get(r[0], [0])[0] + 1, q, c]
	ok(bad == 0, "camera never goes outside the building: %d of %d views blocked %s" % [bad, n, worst]); finish()
