class_name Notices
extends RefCounted
## One queue for everything the game wants to mention. Urgent first; things of one sort fold into one line; small news waits until the player is free.
## kind = [priority, the word on it, colour, glyph, whether everything of this sort folds together]
const KIND := {warn = [5, "Danger", Ui.ALERT, "warn", false], goal = [4, "Objective", Ui.SODIUM, "goal", false], call = [4, "The Receiver", Ui.PHONE, "phone", false], skill = [3, "Skill", Ui.SODIUM, "star", true], witness = [3, "Seen", Ui.VIOLET, "eye", true], system = [3, "Records", Ui.BONE, "file", false], find = [2, "Discovery", Ui.PHONE, "lens", true], journal = [2, "Discovery", Ui.PHONE, "lens", true], item = [2, "Taken", Ui.OLIVE, "box", false], note = [1, "", Ui.BONE, "dot", false], world = [0, "About town", Ui.TAN, "clock", true]}
const SHOW := 3; const LIFE := 4.2
var live: Array = []; var wait: Array = []
func push(kind: String, text: String, icon := "", n := 1) -> void:
	if not KIND.has(kind): kind = "note"
	if kind == "journal": kind = "find"
	var key: String = kind if KIND[kind][4] else kind + text
	for q: Dictionary in live + wait: if q.key == key: q.n += n; q.t = maxf(q.t, LIFE * .8); q.pop = 1.0; q.text = text; return
	wait.append({key = key, kind = kind, text = text, icon = icon, n = n, t = LIFE, age = 0.0, pop = 1.0, pri = KIND[kind][0]}); wait.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pri > b.pri)
## busy = fighting, talking, or being told where you are: only danger gets through
func tick(d: float, busy: bool) -> void:
	for q: Dictionary in live: q.age += d; q.pop = maxf(q.pop - d * 4, 0); if not busy or q.pri >= 5: q.t -= d
	live = live.filter(func(q: Dictionary) -> bool: return q.t > 0)
	while wait.size() and live.size() < SHOW:
		if busy and wait[0].pri < 5: return
		live.append(wait.pop_front())
static func line(q: Dictionary) -> String:
	match q.kind:
		"find": return "Something new in your journal." if q.n == 1 else "%d discoveries added to your journal." % q.n
		"witness": return q.text if q.n == 1 else "%d people noticed you." % q.n
		"skill": return q.text if q.n == 1 else "%s  (and %d more)" % [q.text, q.n - 1]
	return q.text + (" x%d" % q.n if q.n > 1 else "")
