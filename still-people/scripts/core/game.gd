extends Node
## Run state, saving, items, reputation and the sound-as-information bus. Everything that must survive a reload lives in `s`.
signal noise(pos: Vector3, radius: float, kind: String, who: Node)
signal changed
signal notice(kind: String, text: String, icon: String, n: int)
signal said(who: String, text: String, dur: float)
const DIR := "user://saves/"
const ITEMS := {
	hands = {n = "Bare hands", t = "weapon", d = "Yours, as far as anybody can prove."}, countykey = {n = "County key", t = "keep", d = "Opens Property at Weller. Stamped with a number that has been filed off."}, ruler = {n = "Metre stick", t = "weapon", d = "Office issue. Quick, honest, and marked in someone else's inches."}, folding = {n = "Folding rule", t = "weapon", d = "Long reach, slow to close. Measures a room before you are in it."}, pin = {n = "League pin", t = "weapon", d = "Short and heavy. Bruises posture more than people."}, shears = {n = "Pattern shears", t = "weapon", d = "Fast. Cuts coats. Poor at standing its ground."}, wrench = {n = "Lane wrench", t = "weapon", d = "Slow. Shells remember being bolted together."},
	knife = {n = "Kitchen knife", t = "weapon", d = "Very quick, very short. Deadly to anyone who has not seen you yet."}, hammer = {n = "Claw hammer", t = "weapon", d = "Cracks shells: things wearing a mask feel it twice."}, bat = {n = "Ash bat", t = "weapon", d = "The third swing sends people backwards, into the furniture."}, hatchet = {n = "Hatchet", t = "weapon", d = "Hits hard and goes through a raised guard."}, umbrella = {n = "Umbrella", t = "weapon", d = "Long poke. Held up in front, it costs almost nothing to block with."}, potlid = {n = "Pot lid", t = "weapon", d = "A shield, mostly. The moment for a perfect parry is twice as long."},
	pan = {n = "Frying pan", t = "weapon", d = "The third swing rings like dinner. Anyone near stops to hear it."}, leash = {n = "Dog chain", t = "weapon", d = "Reaches round everything in front of you, and brings the last one home."}, bagball = {n = "Bowling bag", t = "weapon", d = "Twelve pounds on a handle. Slow. No guard survives it."}, mop = {n = "Theatre mop", t = "weapon", d = "Very long, hardly hurts, and whoever it touches is on wet lino for four seconds."}, bottle = {n = "Milk bottle, broken", t = "weapon", d = "Quick, and the cuts go on costing them."}, cane = {n = "White cane", t = "weapon", d = "Forgiving to parry with. A blow that lands gives you breath."},
	nailer = {n = "Nail gun", t = "ranged", d = "Hold and let go to drive a nail. Loud, accurate, needs nails."}, flare = {n = "Flare pistol", t = "ranged", d = "Burns bright where it lands. The altered will not step into the light."}, camera = {n = "Flash camera", t = "ranged", d = "Hold and let go: everyone facing you is blind for a moment. The picture is developed, and somebody sees it."}, remote = {n = "Remote control", t = "ranged", d = "Turns on the nearest television or radio you point at. People go to see why."},
	nails = {n = "Nails", t = "tool", d = "For the nail gun. A strip of ten."}, flares = {n = "Flares", t = "tool", d = "Marine stock, best before 1994."}, film = {n = "Flash bulbs", t = "tool", d = "One bulb, one flash."},
	dialring = {n = "Dial ring", t = "keep", d = "Coins you throw ring twice, and carry twice as far."}, shavemirror = {n = "Shaving mirror", t = "keep", d = "A perfect parry staggers whoever swung."}, nightlight = {n = "Night light", t = "keep", d = "You are harder to see in the dark, and it is a little less lonely."}, watch = {n = "Stopped watch", t = "keep", d = "Laws cost a third less breath."}, motelkey = {n = "Key to number three", t = "key", d = "Sycamore Court. Yours by the week, for as long as anyone checks."}, newspaper = {n = "Carbon Hill Courier", t = "key", d = "Today's. You may be in it."}, invitation = {n = "Supper invitation", t = "key", d = "Mrs Ellery requests the pleasure. There is a space for a name and it is already yours."},
	fork = {n = "Tuning fork", t = "tool", d = "Tap the shot to sing at a distance. Hold it to let go."}, coin = {n = "Pay-phone coins", t = "tool", d = "Throw one. People come to see who paid."}, mints = {n = "Office mints", t = "tool", d = "Restores health. Tastes like a waiting room."}, clapper = {n = "Bell clapper", t = "key", d = "Alma Voss's tongue, more or less. Warm."}, belljaw = {n = "Bell jaw", t = "trophy", d = "A brass mask jaw. The booth will know what to do with it."}, key = {n = "Kit's house key", t = "key", d = "Number nine. It always turned the wrong way."}, parcel = {n = "Undeliverable parcel", t = "key", d = "Addressed to number nine, in your handwriting."}, leaguecoat = {n = "League coat", t = "disguise", d = "Jubilee Lanes, Thursday league. People see the coat first."}, transfers = {n = "Bus transfers", t = "key", d = "Tickets for the last bus. They were never handed out."}, tape = {n = "Reel: A. VOSS, UNCUT", t = "key", d = "Forty seconds the station removed."}, postcard = {n = "Postcards", t = "key", d = "Same street. Different years. Same handwriting."}, chair = {n = "Folding chair receipt", t = "key", d = "Three chairs rented to number nine. Same day, for sixteen years."}, mirror = {n = "Pocket mirror", t = "key", d = "A gift from June. It shows the room a second late."}, receiver = {n = "Office receiver", t = "key", d = "Report from any phone. The line is always open. Sorry."}}
static var WEAPONS := _arms()
static func _arms() -> Dictionary: var d := OFFICE.duplicate(true); d.merge(TRICKS.duplicate(true)); return d
const OFFICE := {hands = {mesh = "", dmg = .55, post = .8, rng = 1.3, spd = 1.25, arc = 55.0, noise = 3.0}, ruler = {mesh = "w_ruler", dmg = 1.0, post = 1.0, rng = 1.9, spd = 1.0, arc = 65.0, noise = 7.0}, folding = {mesh = "w_folding2", dmg = .95, post = 1.1, rng = 2.7, spd = .8, arc = 55.0, noise = 7.0}, pin = {mesh = "w_pin", dmg = .85, post = 1.6, rng = 1.55, spd = .95, arc = 70.0, noise = 10.0}, shears = {mesh = "w_shears", dmg = 1.25, post = .55, rng = 1.5, spd = 1.25, arc = 55.0, noise = 4.0}, wrench = {mesh = "w_wrench", dmg = 1.3, post = 1.4, rng = 1.6, spd = .78, arc = 60.0, noise = 10.0}}
const TRICKS := {pan = {mesh = "w_pan", dmg = .85, post = 1.45, rng = 1.45, spd = .95, arc = 60.0, noise = 12.0, ring = 1.0}, leash = {mesh = "w_leash", dmg = .7, post = .8, rng = 2.5, spd = .9, arc = 170.0, noise = 8.0, pull = 1.0}, bagball = {mesh = "w_bagball", dmg = 1.35, post = 1.9, rng = 1.7, spd = .66, arc = 70.0, noise = 11.0, cleave = true, throw = 4.0},
	mop = {mesh = "w_mop", dmg = .45, post = .9, rng = 2.8, spd = .95, arc = 75.0, noise = 3.0, slip = 4.0}, bottle = {mesh = "w_bottle", dmg = .8, post = .4, rng = 1.3, spd = 1.35, arc = 50.0, noise = 6.0, bleed = 10.0}, cane = {mesh = "w_cane", dmg = .7, post = .75, rng = 2.1, spd = 1.2, arc = 50.0, noise = 3.0, parry = 1.6, breath = 7.0},
	knife = {mesh = "w_knife", dmg = 1.0, post = .45, rng = 1.35, spd = 1.4, arc = 50.0, noise = 3.0, surprise = 2.0}, hammer = {mesh = "w_hammer", dmg = 1.1, post = 1.25, rng = 1.45, spd = .92, arc = 55.0, noise = 9.0, shell = 2.0}, bat = {mesh = "w_bat", dmg = 1.05, post = 1.35, rng = 2.1, spd = .85, arc = 80.0, noise = 9.0, throw = 7.0}, hatchet = {mesh = "w_hatchet", dmg = 1.45, post = 1.0, rng = 1.5, spd = .82, arc = 50.0, noise = 8.0, cleave = true}, umbrella = {mesh = "w_umbrella", dmg = .75, post = .9, rng = 2.4, spd = 1.05, arc = 35.0, noise = 5.0, guard = .35}, potlid = {mesh = "w_potlid", dmg = .6, post = 1.5, rng = 1.3, spd = 1.05, arc = 75.0, noise = 12.0, guard = .55, parry = 2.0}}
## Fittings: one on each weapon, made at a bench you own. Each changes what the weapon does, not what colour it is.
const FITS := {
	felt = {n = "Felt wrap", c = 2, d = "Hardly makes a sound. Fights stay private.", k = {noise = .25, post = .92}}, handle = {n = "Broom handle", c = 3, d = "Half a metre longer, and slower for it.", k = {rng = .5, spd = .88}},
	lead = {n = "Curtain lead", c = 3, d = "Breaks balance far sooner. Slower.", k = {post = 1.45, spd = .88}}, mirror = {n = "Mirror strip", c = 4, d = "The moment for a perfect parry is much longer.", k = {parry = 1.7}},
	hook = {n = "Coat hook", c = 4, d = "The last swing of three drags them to you.", k = {pull = 1.0}}, glass = {n = "Bottle glass", c = 4, d = "Leaves a cut that goes on costing them for six seconds.", k = {bleed = 14.0, post = .9}},
	bell = {n = "Bicycle bell", c = 3, d = "Every third swing rings: anyone near stops to listen, for a moment.", k = {ring = 1.0, noise = 1.6}}, cork = {n = "Bath cork", c = 2, d = "Blocking costs half the breath.", k = {guard = .5}},
	tin = {n = "Tin opener", c = 4, d = "Masks come open: things wearing one feel it twice.", k = {shell = 2.0, dmg = .92}}, ribbon = {n = "Prize ribbon", c = 3, d = "Landing a blow gives you some breath back.", k = {breath = 9.0}}}
const RANGED := {fork = {mesh = "w_fork", ammo = ""}, nailer = {mesh = "w_nailer", ammo = "nails"}, flare = {mesh = "w_flare", ammo = "flares"}, camera = {mesh = "w_camera", ammo = "film"}, remote = {mesh = "w_remote", ammo = ""}}
const TUNINGS := ["blue", "brass", "white"]
const TUNE_COL := {blue = "#6a8cff", brass = "#e0a040", white = "#efe8e0"}
const SKILLS := {force = {n = "Force", d = "+5% posture damage per rank"}, nerve = {n = "Nerve", d = "+4 stamina per rank"}, recall = {n = "Recall", d = "+0.3 s of Replay per rank"}}
var s := {}; var slot := 1; var rehearsal := false; var unsaved := false; var _real := {}; var world: Node = null; var player: Node = null; var ui: Node = null; var played := 0.0; var hitstop := 0.0
func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; s = fresh(); DirAccess.make_dir_recursive_absolute(DIR)
static func fresh() -> Dictionary: return {v = 1, map = 2, recipe = {}, outfits = [], pieces = [], palettes = [], stage = "new", flags = {}, items = {ruler = 1, mints = 3, coin = 4}, weapon = "ruler", tuning = "blue", equip = "", hp = 100.0, charges = 3, skills = {force = 0, nerve = 0, recall = 0}, points = 0, time = "dusk", pos = [], zone = "o_back", rep = {fear = 0, trust = 0, office = 0}, witnesses = [], deeds = [], aliases = [], media = [], looks = [], sightings = {}, rumours = [], legend = "", journal = [], beats = [], tapes = [], replay = {}, played = 0.0, date = "", deaths = 0, ending = "", day = 1, hour = 7.0, folk = {}, town = {}, news = [], home = {}, rivals = {}, laws = [], law = "", ranged = "fork", keep = [], mods = {}, closed = {}, log = [], fav = {}, lately = {}, standing = {}, legends = [], seen = {}, jobs = {}}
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
func tell(t: String, kind := "note") -> void:
	if kind == "receiver": kind = "skill" if t.to_lower().contains("point") else "call"
	notice.emit("item" if ITEMS.has(kind) else (kind if kind != "" else "note"), t, kind if ITEMS.has(kind) else "", 1)
func take(i: String, n := 1) -> bool:
	if count(i) < n: return false
	s.items[i] = count(i) - n; changed.emit(); return true
## a weapon as it is now: the thing itself and whatever has been done to it
func arm(k: String) -> Dictionary:
	var f: String = (s.get("fit", {}) as Dictionary).get(k, ""); if not FITS.has(f): return WEAPONS[k]
	var w: Dictionary = WEAPONS[k].duplicate(); for q: String in FITS[f].k: w[q] = float(w.get(q, 1.0)) * FITS[f].k[q] if q in ["dmg", "post", "spd", "noise", "guard", "parry"] else maxf(float(w.get(q, 0.0)), FITS[f].k[q]) if q != "rng" else w.rng + FITS[f].k[q]
	return w
func kept(k: String) -> bool: return s.keep.has(k) and has(k)
func mod(k: String, base := 1.0) -> float: return float(s.mods.get(k, base)) * (Kinds.m(k) if not s.recipe.is_empty() else 1.0)
func learn(k: String) -> bool:
	if s.laws.has(k): return false
	s.laws.append(k); s.law = k; Book.lent(k); tell("Borrowed law: " + Laws.D[k].n, "receiver"); Sfx.play("skill"); changed.emit(); return true
func skill(k: String) -> int: return int(s.skills.get(k, 0))
func note(t: String) -> void:
	if not s.journal.has(t): s.journal.append(t); tell(t, "journal")
func hush() -> void: pass
func make_noise(p: Vector3, r: float, kind := "step", who: Node = null) -> void:
	noise.emit(p, r, kind, who)
func rep(k: String, n: int) -> void:
	if k in ["fear", "trust"]: Legend.S(); Legend.move(k, n * 5.0)
	s.rep[k] = int(s.rep[k]) + n; changed.emit()
func deed(t: String) -> void: if not s.deeds.has(t): s.deeds.append(t); Book.learn(28 if Past.id() == "registry" else 15)
## who it was that saw you. You know at once if you grew up here or have something watching; otherwise you find out the next day, or from them
func knows_faces() -> bool: return Past.id() == "local" or Book.slots().any(func(k: String) -> bool: return k in ["lookout", "radar", "eyes"])
func named(w: Dictionary) -> String: return w.who if w.get("known", true) or int(s.day) > int(w.get("day", 0)) else "Somebody"
## What the street says about you, built from your look and what was seen.
func witness(name: String, act: String) -> void:
	var tr = Recipe.traits(s.recipe); if s.equip == "leaguecoat": tr = ["a Jubilee league coat", "somebody from the Thursday league"]
	var t: String = tr[randi() % mini(3, tr.size())] if tr.size() else "nobody I'd know again"
	if player and is_instance_valid(player) and player.laws.own.passing(): t = "nobody but %s" % player.laws.own.face_of; if Kinds.has("everybody"): tell("%s will have some explaining to do" % player.laws.own.face_of, "witness"); return
	for w: Dictionary in s.witnesses: if w.who == name and w.act == act: return
	if not Legend.saw(name, act, t): return
	s.witnesses.append({who = name, act = act, look = t, day = int(s.day), known = knows_faces()}); s.sightings[t] = int(s.sightings.get(t, 0)) + (2 if Past.id() == "local" else 1); tell("%s saw you." % name if knows_faces() else "Someone noticed you.", "witness"); changed.emit()
func legend() -> String:
	var tr = Recipe.traits(s.recipe); var a: String = tr[0] if tr.size() else "someone"; var hd := {"a head like a beetle's, swept back": "Beetle", "a long crying clown face": "Weeper", "a square blue toy head": "Boxhead", "a folded paper head": "Paper Relative", "a sack over the head": "Sackcloth", "a bell for a head": "Second Bell", "blinds where a face goes": "Blind Watcher", "a crescent moon head": "Moon Tenant", "a bowling pin head": "Eleventh Pin", "goggles and a muzzle": "Pipe Visitor", "a cage around the face": "Caged Guest"}.get(a, "Bare-Faced Stranger") as String
	return "The " + ({fight = "Bell-Breaking ", perform = "Bowling ", returned = "Bus-Calling "}.get(s.ending, "") as String) + hd

# ---- saving: atomic write, one backup, versioned
func path(n: int) -> String: return DIR + "file_%d.json" % n
func save(n := slot) -> bool:
	if rehearsal or unsaved: return false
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
	if flag("replay") and not s.laws.has("replay"): s.laws.append("replay"); s.law = "replay"
	s.day = int(s.day); s.map = int(d.get("map", 1)) # files from before the streets were laid out again are moved over by Main
	played = 0; return true
func erase(n: int) -> void: for p: String in [path(n), path(n) + ".bak"]: if FileAccess.file_exists(p): DirAccess.remove_absolute(p)
## Rehearsal: a copy of your life. Nothing in it is ever written back.
func begin_rehearsal() -> void:
	if rehearsal: return
	_real = s; s = s.duplicate(true); rehearsal = true
func end_rehearsal() -> void:
	if not rehearsal: return
	s = _real; _real = {}; rehearsal = false; changed.emit()
