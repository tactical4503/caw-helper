class_name Notices
extends RefCounted
## One queue for everything the game wants to mention. Urgent first, repeats fold together, and small news waits until the player is free.
const KIND := {warn = [3, "WARNING", Ui.STAMP], skill = [2, "SKILL", Ui.SODIUM], witness = [2, "WITNESS", Ui.VIOLET], system = [2, "RECORDS", Ui.BONE], note = [1, "", Ui.BONE], item = [1, "FOUND", Ui.SODIUM], journal = [0, "JOURNAL", Ui.ASH]}
const SHOW := 3; const LIFE := 3.6
var live: Array = []; var wait: Array = []
func push(kind: String, text: String, icon := "", n := 1) -> void:
	if not KIND.has(kind): kind = "note"
	var key := kind if kind == "journal" else kind + text
	for q: Dictionary in live + wait: if q.key == key: q.n += n; q.t = maxf(q.t, LIFE * .8); q.pop = 1.0; return
	wait.append({key = key, kind = kind, text = text, icon = icon, n = n, t = LIFE, age = 0.0, pop = 1.0, pri = KIND[kind][0]}); wait.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pri > b.pri)
## busy = fighting or talking: only warnings get through
func tick(d: float, busy: bool) -> void:
	for q: Dictionary in live: q.age += d; q.pop = maxf(q.pop - d * 4, 0); if not busy or q.pri >= 3: q.t -= d
	live = live.filter(func(q: Dictionary) -> bool: return q.t > 0)
	while wait.size() and live.size() < SHOW:
		if busy and wait[0].pri < 3: return
		live.append(wait.pop_front())
static func line(q: Dictionary) -> String:
	if q.kind == "journal": return "New entry" if q.n == 1 else "%d new entries" % q.n
	return q.text + (" x%d" % q.n if q.n > 1 else "")
