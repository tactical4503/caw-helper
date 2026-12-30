extends "res://tests/kinds.gd"
## Every weapon does what its card says, everything left lying about can be picked up, and the last two powers can be found.
func _ready() -> void:
	await boot(); var how: String = args[1]; ui = main.ui; ui.auto = true; Game.slot = 1 if how == "swing" else 2; Game.erase(Game.slot); Game.s = Game.fresh(); Game.s.recipe = Recipe.presets()["Relief"]; await main.new_game(); p = main.player; st = main.story; p.bot = {stick = Vector2.ZERO}
	for k: String in ["met_june", "receiver", "filed", "j_done"]: Game.setf(k)
	Game.s.ending = "perform"; Game.s.hour = 14.0; st.go("free"); tw = st.town; await secs(.5)
	if how == "swing": await swings()
	else: await finds()
	finish()
func three() -> void:
	for i in 3: p.bot = {stick = Vector2.ZERO, light = 2}; await frames(3); p.bot = {stick = Vector2.ZERO}; await secs(.42 / _rate())
	await secs(.2)
func _rate() -> float: return minf(float(p._w().spd), 1.0)
func swings() -> void:
	for w: String in Game.WEAPONS:
		await spot(); Game.give(w, 1, true); p.set_weapon(w); var W: Dictionary = Game.WEAPONS[w]; var a := foe(Vector3(0, 0, -1.25)); a.hp = 200; a.max_hp = 200; a.max_posture = 900; var c := foe(Vector3(1.6, 0, .2)); c.hp = 200; await secs(.1)
		await three(); var good := a.hp < 200 or a.posture > 0; var why := ""
		if W.has("bleed"): why = "bleeds"; good = good and a.has_meta("bleed")
		if W.has("slip"): why = "slips"; good = good and a.has_meta("wet"); a.set_state("move"); a._start({clip = "light1", rate = 1.0, t0 = .2, t1 = .3, rng = 2.0, arc = 50.0, dmg = 5, post = 5, step = 1.0}); good = good and a.state == "stagger"
		if W.has("ring"): why = "rings"; good = good and c.state == "held"
		if W.arc > 150: why = "sweeps"; good = good and c.hp < 200
		if W.has("breath"): why = "gives breath"; p.stam = 60; await three(); good = good and p.stam > 34
		if W.has("cleave"): why = "goes through a guard"; await spot(); a = foe(Vector3(0, 0, -1.25)); a.hp = 200; a.blocking = true; p.bot = {stick = Vector2.ZERO, heavy = 2}; await frames(3); p.bot = {stick = Vector2.ZERO, heavy = 1}; await frames(12); p.bot = {stick = Vector2.ZERO}; await secs(.7 / W.spd); good = good and a.hp < 190
		if W.has("guard"): why = "blocks cheaply"; good = good and p.guard_cost < .6
		if W.has("parry"): why += " parries wide"; good = good and p.parry_win > .25
		ok(good, "%s %s" % [Game.ITEMS[w].n, why]); if w in ["pan", "leash", "bagball", "mop", "bottle", "cane"]: p.bot = {stick = Vector2.ZERO, light = 2}; await frames(9); p.bot = {stick = Vector2.ZERO}; await shot(w)
func finds() -> void:
	await spot()
	for w: Array in Town.LEFT:
		var lab := "Take the " + (Game.ITEMS[w[0]].n as String).to_lower(); var u: Node = null; for x: Node in get_tree().get_nodes_in_group("usable"): if x.global_position.distance_to(tw.level.mark(w[1]) + Vector3(w[2], .05, w[3])) < .2: u = x
		ok(u != null, "%s is lying at %s" % [w[0], w[1]]); if u: p.place(u.global_position + Vector3(0, .1, .9), 0); await secs(.6); u.use(); await frames(2); ok(Game.has(w[0]), "and can be taken")
	Game.s.hour = 23.6; await secs(.6); await tw._still(); ok(Game.s.laws.has("hush"), "keeping still in the treehouse teaches Folded Quiet")
	Game.s.hour = 14.0; await secs(.5); for q: String in ["f_phone", "h_phone", "k_phone", "e_phone"]: st.ring_at = ""; await tw.phone(q)
	ok(Game.s.laws.has("call"), "lifting all four telephones teaches The Call")
