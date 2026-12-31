class_name Jobs
extends Node
## Keeps the pieces of work, shows them in the folder, and moves people between places that have no road.
var town: Town; var L: Array = []; var t := 0.0; var moving := false
func setup(tw: Town) -> void:
	town = tw; if L.is_empty(): for j: Job in [JobExtra.new(), JobAir.new(), JobFile.new(), JobDown.new()]: add_child(j); L.append(j)
	for j: Job in L: j.J = self; j.st = tw.st; j.town = tw; j.p = tw.p; j.level = tw.level
	if tw.st.stage() == "free" and not Game.rehearsal: for j: Job in L: j.setup()
func of(id: String) -> Job:
	for j: Job in L: if j.id == id: return j
	return null
func open() -> bool: return town != null and town.st.stage() == "free" and not Game.rehearsal
func now() -> Job: var j := of(str(Game.s.town.get("job", ""))) if open() else null; return j if j and j.on() else null
func asks(who: String) -> Array:
	var o := []; if open(): for j: Job in L: o += j.asks(who)
	return o
func calls() -> Array:
	var o := []; if open(): for j: Job in L: o += j.calls()
	return o
func _process(d: float) -> void:
	if not open() or town.p == null or not is_instance_valid(town.p) or get_tree().paused or town.st.talking or moving: return
	t -= d; if t > 0: return
	t = .25; for j: Job in L: j.tick(.25)
static func away(z: String) -> bool: return z.begins_with("pen_") or z.begins_with("stu_") or z.begins_with("low_")
## through a door that does not go where it goes
func go(mark: String, yaw := INF, snd := "door_open") -> void:
	if moving: return
	moving = true; var p := town.p; p.control = false; Sfx.play(snd, p.chest()); await town.st.ui.fade_to(1, .4); if not is_instance_valid(p): return
	p.moves.stand(); p.place(town.level.mark(mark) + Vector3.UP * .05, yaw if yaw != INF else town.level.yaw(mark)); p.zone = town.level.zone_at(p.global_position + Vector3.UP * .3); town.level.follow(p.global_position); await get_tree().create_timer(.25).timeout; p.control = true; moving = false; await town.st.ui.fade_to(0, .5)
## somebody is not about any more, or is again
func absent(id: String, gone: bool) -> void:
	var A: Array = Game.s.town.get_or_add("absent", []); if gone == A.has(id): return
	if gone: A.append(id)
	else: A.erase(id)
	if town.crowd and town.crowd.ready_: town.crowd.draw_up(); town.crowd.settle()
func wait(h: float) -> void:
	var dh := fposmod(h - town.hour(), 24.0); town.st.ui.close(); town.p.control = false; await town.st.ui.fade_to(1, .5); town.pass_time(dh); town.st.ui.hud.objective(town.st.obj()); await town.st.ui.fade_to(0, .8); town.p.control = true; Game.save()
# ---------------------------------------------------------------- the folder
## one case, open on the desk at the leaf about getting ready
func plan(id: String) -> void: var ui := town.st.ui; ui.last_i["case"] = id; ui.last_i["leaf"] = 2; ui.folder("contract")
