extends Harness
## Conversation shots: every speaker framed, never through a wall, and the camera always comes home.
func _ready() -> void:
	await boot(); var ui: Shell = main.ui; Game.slot = 3; Game.erase(3); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Usher Nine"]; await main.new_game(); var p: Player = main.player; var st: Story = main.story
	st.go("nine"); await secs(.3); for id: String in ["june", "vale", "lester"]:
		var n: NPC = st.npcs[id]; p.place(n.global_position + n.fwd() * 1.6, n.facing + PI); await secs(.2); st._hold(n); var got: bool = st.cam2.current; ok(got, "close shot for " + id); ui.say(People.D[id].n, "You are staying for supper. Everyone does. Sit where you like, but not there.", n); await secs(1.6); await shot("c_" + id); ui.talk.finish(); ui._next.emit(); await frames(2); st._free(n); ok(p.cam.current and p.model.visible, "camera returns after " + id)
	var j: NPC = st.npcs.june; p.place(j.global_position + j.fwd() * 1.6, j.facing + PI); await secs(.2); st._hold(j); ui.introduce("june"); await secs(2.4); await shot("c_intro"); await secs(2.4); st._free(j)
	p.place(Vector3(main.level.mark("office_phone").x, .05, main.level.mark("office_phone").z + .75), 0); await secs(.2); st.phone("office_phone"); await secs(1.6); await shot("c_phone"); for i in 6: ui.talk.finish(); ui._next.emit(); await frames(3)
	st.go("jubilee"); await secs(.3); p.place(st.alma.global_position + Vector3(-5, 0, 0), -PI / 2); for i in 40: await secs(.1); if ui.intro.on: break
	ok(ui.intro.on, "Alma is introduced on sight"); await secs(.4); await shot("c_alma"); await secs(2.4); ok(not ui.intro.on and p.control and is_equal_approx(Engine.time_scale, 1), "the fight resumes"); Game.erase(3); finish()
