class_name Hearsay
extends Node
## Where the stories go. Weller Television, which is Channel Nine, will put a well-known face on the air. The League, who watch it, send somebody round.
var town: Town; var man: NPC = null; var t := 0.0; var wait := 40.0
func setup(tw: Town) -> void:
	town = tw; man = null; wait = 40.0; if town.level.marks.has("tv_stand"): town.st.add("tv_stand", "Ask to go on the air", air, "", {r = 1.6})
func air() -> void:
	var st := town.st; var q := Legend.top(); st._hold(null); var nm := "Weller Television"
	if not Legend.on("known", 65) or q.is_empty(): await st.ui.say(nm, "It's a programme about people everybody's heard of. Who are you? No, don't tell me. That's the trouble, you see." if not q.is_empty() else "On the air as what? Go and do something, and be seen doing it. We're in the book.", null); st._free(null); return
	if int(town.mem().get("aired", -9)) == town.crowd.today(): await st.ui.say(nm, "You were on today. People have to have time to forget what you look like.", null); st._free(null); return
	town.mem().aired = town.crowd.today(); await st.ui.say(nm, "Two minutes. Weller, Carbon Hill, and the bit in between. They call you %s. Is that something you'd like to speak to?" % (q.name if q.name != "" else "nothing yet"), null)
	var c: int = await st.ask(null, nm, "Thirty seconds. Look at the red light. Not into it.", ["Tell them what I am", "Look at them and say nothing", "Tell them what to call me"])
	match c:
		0: Legend.move("known", 14); Legend.move("mystery", -16); Legend.move("trust", 10); await st.ui.say(nm, "A relief from the Address Office. Well. That's cleared that up. That'll be a disappointment to people.", null); town.news("It was the Address Office all along", "%s appeared on Weller Television and explained. Viewers preferred not knowing." % _c(town._alias()), 2)
		1: Legend.move("mystery", 14); Legend.move("fear", 8); q.told += 2.0; await st.ui.say(nm, "Nineteen people have rung in. Four of them were breathing at the same time.", null); town.news("Thirty seconds of nothing, live", "%s looked out of the set and did not speak. The Courier's own set has been turned to the wall." % _c(town._alias()), 2)
		2:
			var N := Legend.names(q); var i: int = await st.ask(null, nm, "How should we put it?", N); q.name = N[clampi(i, 0, N.size() - 1)]; Game.s.legend = q.name; if not Game.s.aliases.has(q.name): Game.s.aliases.append(q.name)
			Legend.move("known", 8); q.told += 1.0; await st.ui.say(nm, "%s. That'll fit on the caption." % q.name, null)
	st._free(null); Game.save()
func _c(x: String) -> String: return x.substr(0, 1).to_upper() + x.substr(1)
# ---------------------------------------------------------------- spoken for
func _process(d: float) -> void:
	if town == null or town.p == null or not is_instance_valid(town.p) or get_tree().paused: return
	t -= d; if t > 0: return
	t = 1.0; if man and is_instance_valid(man):
		if not man.dead and man.global_position.distance_to(town.p.global_position) > 55.0: man.queue_free(); man = null
		return
	if not Legend.on("notoriety", 40) or not town.roam() or town.p.zone != "out" or town.st.talking or town.supper.on or not town.level.time == "night" or int(town.mem().get("sent", -9)) == town.crowd.today(): return
	wait -= 1.0; if wait <= 0: send()
func send() -> void:
	var p := town.p; var map := p.get_world_3d().navigation_map; for i in 24:
		var a := p.yaw + PI * .5 + randf() * PI; var q := p.global_position + Vector3(sin(a), 0, cos(a)) * randf_range(17, 24); var c := NavigationServer3D.map_get_closest_point(map, q)
		if c.distance_to(q) > 1.5 or town.level.zone_at(c + Vector3.UP * .3) != "out" or absf(c.y - p.global_position.y) > 1.0: continue
		town.mem().sent = town.crowd.today(); man = town.st.who("league_man", "pin_h", c, 0, "foot"); man.title = "Somebody from the League"; man.hostile_wake(p.global_position); man.say("You're being asked for. It's not a social thing.", 4); Sfx.play("alert", c)
		man.died.connect(func(_x: Fighter) -> void: Game.give("coin", 6); Legend.move("notoriety", -14); Legend.move("fear", 4); Game.tell("Word will get back", "note")); return
