class_name Book
extends RefCounted
## Which classes and abilities exist, who may have which, how they grow, and the seven slots.
const SLOTS := ["regular", "regular", "regular", "regular", "move", "guard", "ult"]
const SLOT_N := {regular = "Regular", move = "Movement", guard = "Defence", ult = "Ultimate"}
const MODE_N := {instant = "At once", charged = "Hold, then let go", sustained = "For as long as you hold it", toggle = "On until you turn it off", passive = "Always on while carried", summon = "Brings somebody", form = "Changes what you are"}
const ORDER := ["human", "slasher", "doll", "animatronic", "plush", "alien", "mastermind", "cyborg", "dream", "apparition", "mutant", "occultist"]
const MAX_RANK := 10
static var _c := {}; static var _a := {}; static var _built := {}
static func _load() -> void:
	if _c.size(): return
	for k: String in ORDER: _c[k] = load("res://data/classes/%s.tres" % k)
	for f: String in ResourceLoader.list_directory("res://data/abilities"):
		if not f.ends_with(".tres"): continue
		var a: Ability = load("res://data/abilities/" + f); _a[a.id] = a
		if a.law != "": a.title = Laws.D[a.law].n; a.text = Laws.D[a.law].d; a.rule = Laws.D[a.law].rule; a.breath = Laws.D[a.law].cost; a.wait = Laws.D[a.law].cd
static func cls(k: String) -> ClassDef: _load(); return _c.get(k, _c.human)
static func is_cls(k: String) -> bool: return ORDER.has(k)
static func all() -> Dictionary: _load(); return _a
static func has(k: String) -> bool: _load(); return _a.has(k)
static func raw(k: String) -> Ability: _load(); return _a.get(k)
## an ability as you have it now, with whichever branch it has grown
static func ab(k: String) -> Ability:
	_load(); var a: Ability = _a.get(k); if a == null: return null
	var b := branch(k); if b < 0 or b >= a.branches.size(): return a
	var key := "%s/%d" % [k, b]; if not _built.has(key): _built[key] = _grow(a, a.branches[b])
	return _built[key]
static func _grow(a: Ability, B: Dictionary) -> Ability:
	var o: Ability = a.duplicate(true); var fx: Array[Effect] = []
	for e: Effect in a.effects: var q := Effect.new(); q.op = e.op; q.args = e.args.duplicate(true); fx.append(q)
	for k: String in B.set:
		var w := k.split("."); if w.size() == 1: o.set(k, PackedStringArray(B.set[k]) if k == "needs" else B.set[k]); continue
		var d: Dictionary = fx[w[0].to_int()].args; for i in range(1, w.size() - 1): d = d[w[i]]
		d[w[-1]] = B.set[k]
	for x: Dictionary in B.add: var q := Effect.new(); q.op = x.op; q.args = x.duplicate(true); q.args.erase("op"); fx.append(q)
	o.effects = fx; return o
# ---- how far along you are
static func need(r: int) -> int: return 10 * (r - 1) * r
static func xp(c := Kinds.id()) -> int: return int(Kinds.kin().xp.get(c, 0))
static func rank(c := Kinds.id()) -> int:
	var r := 1; while r < MAX_RANK and xp(c) >= need(r + 1): r += 1
	return r
static func learn(n: int, why := "") -> void:
	var c := Kinds.id(); var was := rank(c); Kinds.kin().xp[c] = xp(c) + n; var now := rank(c); if now <= was: return
	Game.tell("%s, rank %d" % [cls(c).title, now], "skill"); Sfx.play("skill")
	for a: Ability in _a.values(): if c in a.classes and a.rank > was and a.rank <= now: Game.tell("New: " + a.title, "skill")
	fill(); Game.changed.emit()
static func branch(k: String) -> int: return int(Kinds.kin().up.get(k, -1))
## one to spend for every rank after the first, and changing your mind costs nothing
static func points(c := Kinds.id()) -> int:
	var n := rank(c) - 1; for k: String in Kinds.kin().up: if _a.has(k) and c in _a[k].classes: n -= 1
	return n
static func set_branch(k: String, i: int) -> bool:
	var U: Dictionary = Kinds.kin().up; if branch(k) == i: U.erase(k); Game.changed.emit(); return true
	if branch(k) < 0 and points() < 1: return false
	U[k] = i; Game.changed.emit(); return true
# ---- who may have what
static func mine(a: Ability) -> bool: return a.classes.is_empty() or Kinds.id() in a.classes or (Kinds.half() != "" and Kinds.half() in a.classes)
## "" when it can be put in a slot, otherwise what is missing
static func why_not(k: String) -> String:
	var a := raw(k); if a == null: return "Lost"
	if a.classes.is_empty(): return "" if Game.s.laws.has(a.law) else "Nobody has lent you this yet"
	if not mine(a): return "%s only" % cls(a.classes[0]).title
	if Game.rehearsal: return ""
	var c: String = Kinds.id() if Kinds.id() in a.classes else Kinds.half(); var r := rank(c) if c == Kinds.id() else mini(rank(), 4)
	return "" if r >= a.rank else "%s rank %d" % [cls(c).title, a.rank]
static func of(slot: String) -> Array:
	_load(); var o := _a.values().filter(func(a: Ability) -> bool: return a.slot == slot and mine(a))
	o.sort_custom(func(x: Ability, y: Ability) -> bool:
		var i := 1000 * int(x.classes.is_empty()) + 100 * int(x.law != "") + x.rank; var j := 1000 * int(y.classes.is_empty()) + 100 * int(y.law != "") + y.rank; return i < j if i != j else x.title < y.title)
	return o
# ---- the seven slots, remembered for each class apart
static func slots() -> Array:
	var K: Dictionary = Kinds.kin().slots; var c := Kinds.id(); if not K.has(c) or (K[c] as Array).size() != 7: K[c] = ["", "", "", "", "", "", ""]
	return K[c]
static func equip(i: int, k: String) -> bool:
	if k != "" and (why_not(k) != "" or raw(k).slot != SLOTS[i]): return false
	var S := slots(); var j := S.find(k) if k != "" else -1; if j >= 0 and j != i: S[j] = S[i]
	S[i] = k; if Game.player and is_instance_valid(Game.player): Game.player.laws.pw.refit()
	Game.changed.emit(); return true
## take out what no longer fits and put something in every empty slot that has a candidate
## what you have just come to have goes into an empty slot by itself, once. A slot you emptied stays empty
static func fill() -> void:
	var met: Array = (Kinds.kin().get_or_add("met", {}) as Dictionary).get_or_add(Kinds.id(), []); var S := slots(); for i in 7: if S[i] != "" and (why_not(S[i]) != "" or raw(S[i]).slot != SLOTS[i]): S[i] = ""
	for i in 7:
		if S[i] != "": continue
		for a: Ability in of(SLOTS[i]): if not S.has(a.id) and not met.has(a.id) and why_not(a.id) == "": S[i] = a.id; break
	for a: Ability in _a.values(): if not met.has(a.id) and why_not(a.id) == "": met.append(a.id)
	if Game.player and is_instance_valid(Game.player) and Game.player.laws: Game.player.laws.pw.refit()
## a borrowed law goes straight into a slot when one is free
static func lent(k: String) -> void: if has(k) and not slots().has(k): fill()
# ---- sets: three for each class
static func sets() -> Array:
	var L: Dictionary = Kinds.kin().sets; var c := Kinds.id(); if not L.has(c): L[c] = [[], [], []]
	return L[c]
static func keep_set(i: int) -> void: sets()[i] = [slots().duplicate(), (Kinds.kin().up as Dictionary).duplicate()]; Game.changed.emit()
static func use_set(i: int) -> bool:
	var q: Array = sets()[i]; if q.is_empty(): return false
	Kinds.kin().slots[Kinds.id()] = (q[0] as Array).duplicate(); var U: Dictionary = Kinds.kin().up; for k: String in slots(): if k != "": if q[1].has(k) and (U.has(k) or points() > 0): U[k] = q[1][k]
	for j in 7: if slots()[j] != "" and why_not(slots()[j]) != "": slots()[j] = ""
	if Game.player and is_instance_valid(Game.player): Game.player.laws.pw.refit()
	Game.changed.emit(); return true

## the button something is on, as it should be written in a sentence
static func key(k: String) -> String: var i := slots().find(k); return Cfg.label(Powers.ACTS[i]) if i >= 0 else "A power"
