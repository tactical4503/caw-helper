extends Node
## Run state, saving, items, reputation and the sound-as-information bus. Everything that must survive a reload lives in `s`.
signal noise(pos: Vector3, radius: float, kind: String, who: Node)
signal changed
signal notice(kind: String, text: String, icon: String, n: int)
signal said(who: String, text: String, dur: float)
const DIR := "user://saves/"
const ITEMS := {
	ruler = {n = "Metre stick", t = "weapon", d = "Office issue. Quick, honest, and marked in someone else's inches."}, folding = {n = "Folding rule", t = "weapon", d = "Long reach, slow to close. Measures a room before you are in it."}, pin = {n = "League pin", t = "weapon", d = "Short and heavy. Bruises posture more than people."}, shears = {n = "Pattern shears", t = "weapon", d = "Fast. Cuts coats. Poor at standing its ground."}, wrench = {n = "Lane wrench", t = "weapon", d = "Slow. Shells remember being bolted together."},
	fork = {n = "Tuning fork", t = "tool", d = "Tap the shot to sing at a distance. Hold it to let go."}, coin = {n = "Pay-phone coins", t = "tool", d = "Throw one. People come to see who paid."}, mints = {n = "Office mints", t = "tool", d = "Restores health. Tastes like a waiting room."}, clapper = {n = "Bell clapper", t = "key", d = "Alma Voss's tongue, more or less. Warm."}, belljaw = {n = "Bell jaw", t = "trophy", d = "A brass mask jaw. The booth will know what to do with it."}, key = {n = "Kit's house key", t = "key", d = "Number nine. It always turned the wrong way."}, parcel = {n = "Undeliverable parcel", t = "key", d = "Addressed to number nine, in your handwriting."}, leaguecoat = {n = "League coat", t = "disguise", d = "Jubilee Lanes, Thursday league. People see the coat first."}, transfers = {n = "Bus transfers", t = "key", d = "Tickets for the last bus. They were never handed out."}, tape = {n = "Reel: A. VOSS, UNCUT", t = "key", d = "Forty seconds the station removed."}, postcard = {n = "Postcards", t = "key", d = "Same street. Different years. Same handwriting."}, chair = {n = "Folding chair receipt", t = "key", d = "Three chairs rented to number nine. Same day, for sixteen years."}, mirror = {n = "Pocket mirror", t = "key", d = "A gift from June. It shows the room a second late."}, receiver = {n = "Office receiver", t = "key", d = "Report from any phone. The line is always open. Sorry."}}
const WEAPONS := {ruler = {mesh = "w_ruler", dmg = 1.0, post = 1.0, rng = 1.9, spd = 1.0, arc = 65.0, noise = 7.0}, folding = {mesh = "w_folding2", dmg = .95, post = 1.1, rng = 2.7, spd = .8, arc = 55.0, noise = 7.0}, pin = {mesh = "w_pin", dmg = .85, post = 1.6, rng = 1.55, spd = .95, arc = 70.0, noise = 10.0}, shears = {mesh = "w_shears", dmg = 1.25, post = .55, rng = 1.5, spd = 1.25, arc = 55.0, noise = 4.0}, wrench = {mesh = "w_wrench", dmg = 1.3, post = 1.4, rng = 1.6, spd = .78, arc = 60.0, noise = 10.0}}
const TUNINGS := ["blue", "brass", "white"]
const TUNE_COL := {blue = "#6a8cff", brass = "#e0a040", white = "#efe8e0"}
const SKILLS := {force = {n = "Force", d = "+5% posture damage per rank"}, nerve = {n = "Nerve", d = "+4 stamina per rank"}, recall = {n = "Recall", d = "+0.3 s of Replay per rank"}}
var s := {}; var slot := 1; var rehearsal := false; var _real := {}; var world: Node = null; var player: Node = null; var ui: Node = null; var played := 0.0; var hitstop := 0.0
func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; s = fresh(); DirAccess.make_dir_recursive_absolute(DIR)
static func fresh() -> Dictionary: return {v = 1, recipe = {}, outfits = [], pieces = [], palettes = [], stage = "new", flags = {}, items = {ruler = 1, mints = 3, coin = 4}, weapon = "ruler", tuning = "blue", equip = "", hp = 100.0, charges = 3, skills = {force = 0, nerve = 0, recall = 0}, points = 0, time = "dusk", pos = [], zone = "o_back", rep = {fear = 0, trust = 0, office = 0}, witnesses = [], deeds = [], aliases = [], media = [], looks = [], sightings = {}, rumours = [], legend = "", journal = [], beats = [], tapes = [], replay = {}, played = 0.0, date = "", deaths = 0, ending = ""}
func _process(d: float) -> void:
	played += d
	if hitstop > 0: hitstop -= d / maxf(Engine.time_scale, .01); if hitstop <= 0: Engine.time_scale = 1.0
func stop(t: float) -> void: hitstop = t; Engine.time_scale = .06
func flag(k: String) -> bool: return s.flags.get(k, false)
func setf(k: String, v: Variant = true) -> void: s.flags[k] = v; changed.emit()
func has(i: String) -> bool: return s.items.get(i, 0) > 0
func count(i: String) -> int: return int(s.items.get(i, 0))
func give(i: String, n := 1, quiet := false) -> void:
	s.items[i] = count(i) + n; changed.emit()
	if not quiet: notice.emit("item", ITEMS[i].n, i, n); Sfx.play("pickup")
## one line of news for the notice feed. kind is a Notices.KIND, or an item id
func tell(t: String, kind := "note") -> void: notice.emit("item" if ITEMS.has(kind) else (kind if kind != "" else "note"), t, kind if ITEMS.has(kind) else "", 1)
func take(i: String, n := 1) -> bool:
	if count(i) < n: return false
	s.items[i] = count(i) - n; changed.emit(); return true
func skill(k: String) -> int: return int(s.skills.get(k, 0))
func note(t: String) -> void:
	if not s.journal.has(t): s.journal.append(t); tell(t, "journal")
func hush() -> void: pass
func make_noise(p: Vector3, r: float, kind := "step", who: Node = null) -> void:
	noise.emit(p, r, kind, who)
func rep(k: String, n: int) -> void: s.rep[k] = int(s.rep[k]) + n; changed.emit()
func deed(t: String) -> void: if not s.deeds.has(t): s.deeds.append(t)
## What the street says about you, built from your look and what was seen.
func witness(name: String, act: String) -> void:
	var tr = Recipe.traits(s.recipe); if s.equip == "leaguecoat": tr = ["a Jubilee league coat", "somebody from the Thursday league"]
	var t: String = tr[randi() % mini(3, tr.size())] if tr.size() else "nobody I'd know again"
	for w: Dictionary in s.witnesses: if w.who == name and w.act == act: return
	s.witnesses.append({who = name, act = act, look = t}); s.sightings[t] = int(s.sightings.get(t, 0)) + 1; tell(name + " saw you", "witness"); changed.emit()
func legend() -> String:
	var tr = Recipe.traits(s.recipe); var a: String = tr[0] if tr.size() else "someone"; var hd := {"a head like a beetle's, swept back": "Beetle", "a long crying clown face": "Weeper", "a square blue toy head": "Boxhead", "a folded paper head": "Paper Relative", "a sack over the head": "Sackcloth", "a bell for a head": "Second Bell", "blinds where a face goes": "Blind Watcher", "a crescent moon head": "Moon Tenant", "a bowling pin head": "Eleventh Pin", "goggles and a muzzle": "Pipe Visitor", "a cage around the face": "Caged Guest"}.get(a, "Bare-Faced Stranger") as String
	return "The " + ({fight = "Bell-Breaking ", perform = "Bowling ", returned = "Bus-Calling "}.get(s.ending, "") as String) + hd

# ---- saving: atomic write, one backup, versioned
func path(n: int) -> String: return DIR + "file_%d.json" % n
func save(n := slot) -> bool:
	if rehearsal: return false
	s.played += played; played = 0; s.date = Time.get_datetime_string_from_system(false, true).substr(0, 16)
	if player and is_instance_valid(player): s.pos = [player.global_position.x, player.global_position.y, player.global_position.z, player.yaw]; s.hp = player.hp; s.charges = player.charges
	var p := path(n); var f := FileAccess.open(p + ".tmp", FileAccess.WRITE); if f == null: return false
	f.store_string(JSON.stringify(s)); f.close(); if FileAccess.file_exists(p): DirAccess.copy_absolute(p, p + ".bak")
	return DirAccess.rename_absolute(p + ".tmp", p) == OK
func peek(n: int) -> Dictionary:
	for p: String in [path(n), path(n) + ".bak"]:
		if FileAccess.file_exists(p):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p)); if d is Dictionary and d.has("v") and d.has("stage"): return d
	return {}
func load_slot(n: int) -> bool:
	var d := peek(n); if d.is_empty(): return false
	slot = n; s = fresh(); s.merge(d, true); s.recipe = Recipe.sanitize(s.recipe); for k in ["outfits", "pieces", "palettes"]: if not s[k] is Array: s[k] = []
	for k: String in s.items: s.items[k] = int(s.items[k])
	played = 0; return true
func erase(n: int) -> void: for p: String in [path(n), path(n) + ".bak"]: if FileAccess.file_exists(p): DirAccess.remove_absolute(p)
## Rehearsal: a copy of your life. Nothing in it is ever written back.
func begin_rehearsal() -> void:
	if rehearsal: return
	_real = s; s = s.duplicate(true); rehearsal = true
func end_rehearsal() -> void:
	if not rehearsal: return
	s = _real; _real = {}; rehearsal = false; changed.emit()
