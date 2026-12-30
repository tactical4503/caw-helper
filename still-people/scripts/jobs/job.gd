class_name Job
extends Node
## One piece of work that is not a contract: what is wanted, what you have found out, the ways it can go, and what became of it.
## Everything kept lives in Game.s.jobs[id]: st ("" unheard, "on", "done"), know (what you found out), how (how it ended).
var J: Jobs; var id := ""; var st: Story; var town: Town; var p: Player; var level: Level
func q() -> Dictionary: return Game.s.jobs.get_or_add(id, {st = "", know = [], how = ""})
func on() -> bool: return q().st == "on"
func done() -> bool: return q().st == "done"
func how() -> String: return str(q().get("how", ""))
func knows(k: String) -> bool: return (q().know as Array).has(k)
func begin(note := "") -> void:
	if q().st != "": return
	q().st = "on"; Game.s.town.job = id; if note != "": Game.note(note)
	Game.tell("New work: %s" % data().n, "receiver"); st.ui.hud.objective(st.obj()); Game.save()
func learn_(k: String, note := "") -> void:
	if knows(k): return
	(q().know as Array).append(k); if note != "": Game.note(note)
	Game.tell("Found out  (%d)" % (q().know as Array).size(), "note"); Book.learn(8); st.ui.hud.objective(st.obj())
func close(h: String, points := 1) -> void:
	if done(): return
	q().st = "done"; q().how = h; if Game.s.town.get("job", "") == id: Game.s.town.job = ""
	Game.s.points += points; Game.tell("Skill point earned", "skill"); Book.learn(40); Game.deed("%s. %s" % [data().n, data().ends[h]]); st.ui.hud.objective(st.obj()); Game.save()
# ---- what each piece of work fills in
func data() -> Dictionary: return {} # n, by, order, about, lead, ends = {how: line}
func setup() -> void: pass
func tick(_d: float) -> void: pass
func heard() -> bool: return true # is there anything for the folder to say about it yet
func obj() -> String: return ""
func targets() -> Array: return []
func facts() -> Array: return [] # [key, line]: what there is to find out
func ways() -> Array: return [] # [name, what it means, ready, what is missing]
func whens() -> Array: return [] # [label, hour]: times worth waiting for
func asks(_who: String) -> Array: return [] # [line, callable] to put to somebody in conversation
func calls() -> Array: return [] # the same, to the Receiver
func hears(n: NPC, who: String, L: Array) -> void: for x: String in L: await st.ui.say(who, x, n)
