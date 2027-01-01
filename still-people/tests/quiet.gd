extends Harness
## The quiet things: the set shows the room, a door comes and goes, the figure is dressed as you, and somebody remembers too much. All after dark, none twice in a day.
var p: Player; var st: Story; var tw: Town; var q: Quiet
func _ready() -> void:
	await boot(); var ui: Shell = main.ui; ui.auto = true; Game.slot = 4; Game.erase(4); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Relief"]; await main.new_game(); p = main.player; st = main.story; for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.hour = 12.0; st.go("free"); tw = st.town; q = tw.quiet; p.bot = {stick = Vector2.ZERO}; await secs(.5); var L: Level = main.level
	var T: Array = L.sets.filter(func(x: Array) -> bool: return x.size() > 4 and L.zone_at((x[0] as Vector3) + Vector3(sin(x[2]), 0, cos(x[2])) * 2.0) == x[1] and (x[1] as String).ends_with("_in")); ok(T.size() > 5, "%d front rooms with a set you can stand before" % T.size())
	var s: Array = T[0]; var at: Vector3 = s[0] + Vector3(sin(s[2]), 0, cos(s[2])) * 2.0; at.y -= .45; p.place(at, s[2]); await secs(4.0); q.gap = 0; await secs(3.0); ok(q.left <= 0 and q.door == null, "nothing at noon")
	Game.s.hour = 22.0; tw.pass_time(.01); await secs(.3); p.place(at, s[2]); p.pitch = -.25; q.gap = 0; q.mark("door"); q.gap = 0; await secs(3.4); ok(q.left > 0, "after dark the set shows the room"); p.model.visible = true; await secs(1.0); await shot("tv")
	RenderingServer.render_loop_enabled = true; await secs(.6); var im: Image = q.vp.get_texture().get_image() if q.vp else null; RenderingServer.render_loop_enabled = false; if im: im.resize(448, 336, Image.INTERPOLATE_NEAREST); im.save_png(OS.get_cmdline_user_args()[0] + "/feed.png")
	ok(im != null and im.get_pixel(224, 200) != im.get_pixel(20, 20), "there is a picture on it"); await secs(15.0); ok(q.vp == null and q.scr == null, "and it stops, and leaves nothing behind"); q.gap = 0; await secs(4.0); ok(q.left <= 0, "once a day")
	var got := 0; for x: Array in T.slice(0, 6):
		tw.mem().erase("q_door"); q._shut(); var o: Vector3 = x[0] + Vector3(sin(x[2]), 0, cos(x[2])) * 1.8; o.y -= .45; p.place(o, x[2]); for i in 4:
			p.yaw = x[2] + i * PI / 2; q.still = 0; q.gap = 0; await secs(5.0); if q.door: break
		if q.door == null: continue
		got += 1; var dp: Vector3 = q.door.global_position; if got == 1: p.yaw = atan2(-(dp - p.global_position).x, -(dp - p.global_position).z); p.pitch = -.05; await secs(.5); p.model.visible = false; await shot("door"); p.model.visible = true; ok(q.door != null, "still there while you look"); p.yaw += PI; await secs(.6); ok(q.door == null, "gone when you look away")
	ok(got >= 2, "a wall was found for it in %d rooms of 6" % got)
	p.place(L.mark("stu_guest"), 0); await secs(.5); for i in 40: await secs(.5); if q.copies.size(): break
	ok(q.copies.size() > 0, "somebody in Studio B is dressed as you"); if q.copies.size(): var c: Node3D = q.copies[0]; var v := c.global_position - p.global_position; print(L.zone_at(c.global_position + Vector3.UP * .3)); ok(L.zone_at(c.global_position + Vector3.UP * .3) == "stu_set", "standing on the studio floor"); p.place(c.global_position - v.normalized() * 3.0, atan2(-v.x, -v.z)); await secs(.5); await shot("copy")
	q.note("peg", "tale"); ok(q.recall("peg") == "", "Peg was there"); var r := q.recall("walt"); ok(r.contains("Peg") and q.recall("samuel") == "", r); Game.erase(4); finish()
