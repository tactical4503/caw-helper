class_name Mix
## Taking a garment apart. A cut in cuts.gd is a full set of decisions; this swaps any of them for another, one side at a time if wanted.
## A recipe stores only the names: slots.outer.mix = {collar = "ruff", sl_l = "none", front = "ajar"}, slots.outer.add = ["key", "patches"].
## ids: [name on the tile, what it writes over the cut]. null takes the key out.
const SLEEVES := {none = ["No sleeve", []], cap = ["Cap", [[0, .014], [.22, .02]]], short = ["Short", Cuts.SHORT], elbow = ["To the elbow", [[0, .018], [1.02, .03]]], long = ["Long", Cuts.LONG], loose = ["Loose", Cuts.LOOSE], coat = ["Coat sleeve", Cuts.COAT], puff = ["Puff", Cuts.PUFFY], leg = ["Leg of mutton", Cuts.LEG], bell = ["Bell", Cuts.BELL], bishop = ["Gathered at the wrist", Cuts.BISHOP], balloon = ["Balloon", Cuts.BALLOON], robe = ["Wide robe", Cuts.KIMONO], tiered = ["Three tiers", Cuts.TIERED], cold = ["Open shoulder", [[.34, .03], [1, .04], [1.5, .08]]], trailing = ["Past the hand", [[0, .02], [1, .03], [1.98, .06, .11, .02]]], quilt = ["Ringed", [[0, .06], [.35, .1], [.7, .06], [1.05, .1], [1.4, .06], [1.75, .09], [1.95, .02]]]}
const SHOULDERS := {none = ["Nothing", null], pad = ["Padded", "pad"], box = ["Box", "box"], pagoda = ["Pagoda", "pagoda"], tiers = ["Plates", "tiers"], spikes = ["Spikes", "spikes"], horn = ["Horns", "horn"], ball = ["Round", "ball"], epaulette = ["Epaulettes", "epaulette"], wing = ["Feathers", "wing"], petal = ["Petals", "petal"], fin = ["Fins", "fin"], roll = ["Rolls", "roll"], cap = ["Capped", "cap"], speaker = ["Loudspeakers", "speaker"], bow = ["Bows", "bow"]}
const LEGS := {short = ["Short", [[0, .02], [.6, .04]]], knee = ["To the knee", [[0, .014], [1.0, .03]]], slim = ["Slim", [[0, .004], [1.95, .008]]], straight = ["Straight", [[0, .012], [1.95, .03]]], flare = ["Flared", [[0, .004], [.9, .006], [1.3, .03], [1.95, .11]]], huge = ["Enormous", [[0, .03], [1, .09], [1.97, .14]]], peg = ["Pegged", [[0, .03], [.4, .07], [1.2, .03], [1.8, .006]]], globe = ["Globe", [[0, .06], [.4, .16], [.9, .17], [1.3, .1], [1.5, .008]]]}
const P := {
	neck = {n = "Neckline", of = ["top"], k = {crew = ["Round", "crew"], boat = ["Boat", "boat"], vee = ["V", "vee"], deep = ["Deep V", "deep"], scoop = ["Scooped", "scoop"], square = ["Square", "square"], keyhole = ["Keyhole", "keyhole"], heart = ["Sweetheart", "heart"], off = ["Off the shoulder", "off"], one = ["One shoulder", "one"], halter = ["Halter", "halter"], backless = ["Backless", "backless"]}},
	front = {n = "Front", of = ["top", "outer"]},
	collar = {n = "Collar", of = ["top", "outer"], k = {none = ["None", null], rib = ["Ribbed", "rib"], roll = ["Rolled", "roll"], turtle = ["High roll", "turtle"], mandarin = ["Band", "mandarin"], funnel = ["Funnel", "funnel"], cowl = ["Cowl", "cowl"], stand = ["Standing", "stand"], tower = ["Tower", "tower"], shirt = ["Shirt", "shirt"], wide = ["Wide", "wide"], dagger = ["Long points", "dagger"], peter = ["Rounded", "peter"], sailor = ["Sailor", "sailor"], ruff = ["Ruff", "ruff"], frill = ["Frill", "frill"], bertha = ["Deep flounce", "bertha"], fan = ["Fan", "fan"], halo = ["Halo", "halo"], fur = ["Fur", "fur"], bolster = ["Bolster", "bolster"], notch = ["Notched lapel", "notch"], peak = ["Peaked lapel", "peak"], shawl = ["Shawl lapel", "shawl"], bow = ["Bow", "bow"], jabot = ["Jabot", "jabot"], chain = ["Chain", "chain"], cage = ["Cage", "cage"]}},
	sl_l = {n = "Left sleeve", of = ["top", "outer"], k = SLEEVES}, sl_r = {n = "Right sleeve", of = ["top", "outer"], k = SLEEVES},
	cuff = {n = "Cuffs", of = ["top", "outer", "bottom"], k = {none = ["None", null], band = ["Band", [.1, .014, .014]], deep = ["Deep band", [.26, .02, .024]], turned = ["Turned back", [.18, .034, .05]], flared = ["Flared", [.16, .012, .08]], ruffle = ["Frilled", [.08, .01, .05]], court = ["Court", [.45, .04, .09]]}},
	sh_l = {n = "Left shoulder", of = ["top", "outer"], k = SHOULDERS}, sh_r = {n = "Right shoulder", of = ["top", "outer"], k = SHOULDERS},
	shape = {n = "Body", of = ["top", "outer"], k = {close = ["Close", [[0, .012], [1, .012], [2.9, .02]]], easy = ["Easy", [[0, .018], [.4, .028], [1, .036], [2.9, .08]]], waisted = ["Nipped waist", [[0, .024], [.3, .036], [.6, .01], [.9, .06], [2.9, .26]]], boxy = ["Boxy", [[0, .05], [.2, .09], [2.9, .1]]], round = ["Round", [[0, .04], [.45, .14], [.9, .05], [2.9, .08]]], bell = ["Bell", [[0, .016], [.55, .02], [1, .13], [2.9, .4]]], cone = ["Cone", [[0, .02], [2.9, .5]]]}},
	hem = {n = "Length", of = ["top", "outer"], k = {rib = ["Cropped", .42], waist = ["Waist", .62], hip = ["Hip", .84], thigh = ["Thigh", 1.35], knee = ["Knee", 1.9], calf = ["Calf", 2.45], floor = ["Floor", 2.88]}},
	edge = {n = "Hem", of = ["top", "outer"], k = {level = ["Level", null], shirt = ["Shirt tail", "shirt"], front = ["Pointed front", "front"], tails = ["Tails", "tails"], swallow = ["Swallow tails", "swallow"], highlow = ["Long at the back", "highlow"], train = ["Train", "train"], slant = ["Slanted", "slant"], steep = ["Steep slant", "steep"], points = ["Zigzag", "points"], kerchief = ["Four corners", "kerchief"], dagger = ["Torn", "dagger"], arch = ["Arched", "arch"]}},
	leg_l = {n = "Left leg", of = ["bottom"], k = LEGS}, leg_r = {n = "Right leg", of = ["bottom"], k = LEGS},
	worn = {n = "Hood", of = ["hood"], k = {up = ["Up", null], down = ["Down", null]}},
}
const SHUT := {buttons = "Buttons", snap = "Press studs", zip = "Zip", biker = "Slanted zip", double = "Two rows", toggles = "Toggles", laces = "Laced", buckles = "Buckled", wrap = "Wrapped", frogs = "Frogging", pins = "Pinned", backlaces = "Laced behind"}
const AJAR := {ajar = ["Undone", [[0, .1], [1, .26]]], open = ["Hanging open", [[0, .22], [.5, .4], [1, .55]]], thrown = ["Thrown open", [[0, .5], [.5, .75], [1, 1.0]]]}
## things sewn on. Any number up to MAX, on top of whatever the cut came with
const ADD := {pockets = ["Pockets", ["pockets", .62]], chest = ["Chest pockets", ["chest"]], bellows = ["Cargo pockets", ["bellows"]], belt = ["Belt", ["belt", .6]], sash = ["Sash", ["sash", .55]], obi = ["Wide sash", ["obi", .55]], yoke = ["Yoke", ["yoke"]], side = ["Side panels", ["side"]], centre = ["Centre panel", ["centre", .35, .5]], half = ["Half and half", ["half"]], hoops = ["Hoops", ["hoops", 3, .2]], fringe = ["Fringe", ["fringe", .5, .5]], ruffle = ["Ruffle", ["ruffle", .3, .12]], peplum = ["Peplum", ["peplum", ""]], capelet = ["Capelet", ["capelet", .5]], bib = ["Bib front", ["bib"]], tabard = ["Tabard", ["tabard"]], harness = ["Harness", ["harness"]], bandolier = ["Bandolier", ["bandolier"]], studs = ["Studs", ["studs"]], patches = ["Patches", ["patches"]], plates = ["Plates", ["plates"]], ribs = ["Ribs", ["ribs"]], spine = ["Spine", ["spine"]], vents = ["Vents", ["vents"]], tubes = ["Tubes", ["tubes"]], feathers = ["Feathers", ["feathers", 2, .5]], scarf = ["Tied scarf", ["scarf"]], bowback = ["Bow behind", ["bowback", .5]], buttonsback = ["Buttons behind", ["buttonsback"]], key = ["Winding key", ["key"]], mirror = ["Mirrors", ["mirror"]], cage = ["Cage", ["cage"]]}
const ADDLEG := {knee = ["Knee pads", ["knee"]], stripe = ["Side stripe", ["stripe"]], front = ["Front panels", ["front"]], cargo = ["Cargo pockets", ["cargo", 1]], straps = ["Straps", ["straps"]], buckles = ["Buckles", ["buckles"]], laces = ["Laces", ["laces"]], fringe = ["Fringe", ["fringe"]], plates = ["Plates", ["plates"]], zips = ["Zips", ["zips"]], holes = ["Holes", ["holes"]], spikes = ["Spikes", ["spikes"]]}
## one arrangement on top of another: a fringe on braids, a braid round an afro
const ADDHAIR := {fringe = ["Fringe", ["fringe", .85, .68]], sweep = ["Swept across", ["sweep", 1.0]], crown = ["Braided crown", ["crown", .8, .02]], braid = ["Braid behind", ["braid", .5, PI, .46, .03]], braid_l = ["Braid, left", ["braid", .5, -2.0, .36, .024]], braid_r = ["Braid, right", ["braid", .5, 2.0, .36, .024]], tail = ["High tail", ["tail", .97, PI, .34, .036]], bun = ["Bun", ["puff", .95, PI, .06]], bun_l = ["Side bun, left", ["puff", .9, -1.4, .048]], bun_r = ["Side bun, right", ["puff", .9, 1.4, .048]], locs_front = ["Locs in front", ["strands", 9, .22, .012, .85, "front"]], locs_back = ["Locs behind", ["strands", 14, .4, .013, .95, "hang"]], crest = ["Crest", ["crest", .09]], quills = ["Quills", ["quills", 18, .14, .011]], stalks = ["Wired stalks", ["stalks", 3]]}
const MAX := 5
## the oldest garments were made before there was a cutting room. Taken apart, they become the nearest thing the room can cut
const OLD := {
	top = {tank = {hem = .8, prof = Cuts.BODY, neck = "scoop"}, tee = {hem = .84, prof = Cuts.EASY, sl = Cuts.SHORT}, polo = {hem = .84, prof = Cuts.EASY, sl = Cuts.SHORT, col = "shirt", cl = "snap"}, longsleeve = {hem = .84, prof = Cuts.BODY, sl = Cuts.LONG, col = "rib"}, hoodie = {hem = .9, prof = [[0, .03], [.5, .045], [.9, .02]], sl = [[0, .03], [1.8, .034], [1.95, .012]], m = "fleece", x = [["pockets", .62]]}, bowling = {hem = .88, prof = Cuts.EASY, sl = [[0, .02], [.62, .04]], col = "wide", cl = "buttons"}, shirt = {hem = .86, prof = Cuts.EASY, sl = Cuts.LONG, col = "shirt", cl = "buttons"}, sweater = {hem = .86, prof = Cuts.EASY, sl = Cuts.LOOSE, col = "rib", m = "knit"}, turtleneck = {hem = .84, prof = Cuts.BODY, sl = Cuts.LONG, col = "turtle", m = "knit"}, ruffled = {hem = .84, prof = Cuts.EASY, sl = Cuts.BISHOP, col = "jabot"}},
	outer = {jacket = {hem = .86, prof = Cuts.JKT, sl = Cuts.COAT, col = "wide", cl = "buttons"}, cardigan = {hem = .92, prof = Cuts.JKT, sl = Cuts.LOOSE, open = [[0, .1], [1, .16]], m = "knit"}, blazer = {hem = 1.0, prof = Cuts.FITTED, sl = Cuts.COAT, col = "notch", open = [[0, .08], [.55, .1], [1, .3]], x = [["pockets", .75]]}, denim = {hem = .8, prof = Cuts.JKT, sl = Cuts.COAT, col = "wide", cl = "snap", m = "denim", x = [["chest"]]}, puffer = {hem = .86, prof = [[0, .06], [.86, .07]], rib = .03, nv = 10, sl = Cuts.COAT, col = "funnel", cl = "zip", m = "puffer"}, anorak = {hem = .94, prof = Cuts.JKT, sl = Cuts.COAT, col = "funnel", cl = "zip", x = [["pockets", .66]]}, bomber = {hem = .8, prof = [[0, .036], [.5, .07], [.8, .02]], sl = [[0, .036], [1.7, .05], [1.93, .014]], col = "rib", cl = "zip"}, vest = {hem = .82, prof = Cuts.JKT, neck = "vee", cl = "buttons"}, coat = {hem = 1.7, prof = [[0, .034], [.6, .036], [1.7, .1]], sl = Cuts.COAT, col = "wide", cl = "buttons"}, longcoat = {hem = 2.5, prof = [[0, .034], [.6, .036], [2.5, .15]], sl = Cuts.COAT, col = "wide", cl = "buttons"}, raincoat = {hem = 1.7, prof = [[0, .046], [1.7, .12]], sl = Cuts.COAT, col = "funnel", cl = "snap", m = "rubber"}, housecoat = {hem = 2.2, prof = [[0, .046], [2.2, .13]], sl = Cuts.LOOSE, col = "wide", cl = "buttons", m = "quilt"}, straitlaced = {hem = 1.9, prof = Cuts.FITTED, sl = Cuts.LONG, col = "mandarin", cl = "buckles"}},
	bottom = {trousers = {leg = [[0, .012], [1.95, .024]]}, jeans = {leg = [[0, .008], [1.95, .018]], m = "denim"}, sweats = {leg = [[0, .03], [1.8, .034], [1.9, .01]], m = "fleece"}, baggy = {leg = [[0, .04], [1.8, .06], [1.9, .02]]}, wide = {leg = [[0, .02], [1.95, .07]]}, shorts = {leg = [[0, .02], [.75, .05]]}, cargo = {leg = [[0, .03], [1.95, .045]], x = [["cargo", 1]]}},
}
static func keys_for(slot: String, id: String) -> Array:
	var b := slot.trim_suffix("_l").trim_suffix("_r"); if id == "" or not can(b, id): return []
	return P.keys().filter(func(k: String) -> bool: return b in P[k].of and (b != "bottom" or Cuts.of(b, id).is_empty() or Cuts.of(b, id).has("leg")))
static func can(slot: String, id: String) -> bool: return Cuts.of(slot, id).size() > 0 or (OLD.get(slot, {}) as Dictionary).has(id)
static func choices(k: String) -> Dictionary:
	if k != "front": return P[k].k
	var D := {plain = ["No opening", null]}; for q: String in SHUT: D[q] = [SHUT[q], q]
	D.merge(AJAR); return D
static func adds(slot: String, id := "") -> Dictionary:
	match slot:
		"top", "outer": return ADD if id == "" or can(slot, id) else {}
		"bottom": return ADDLEG if id == "" or (can(slot, id) and (Cuts.of(slot, id).is_empty() or Cuts.of(slot, id).has("leg"))) else {}
		"hair": return ADDHAIR if id == "" or Hair.D.has(id) else {}
	return {}
static func used(p: Dictionary) -> bool: return not (p.get("mix", {}) as Dictionary).is_empty() or not (p.get("add", []) as Array).is_empty() or p.get("strip", false)
static func sanitize(slot: String, p: Dictionary, q: Dictionary) -> void:
	var b := slot.trim_suffix("_l").trim_suffix("_r"); var m := {}
	if p.get("mix") is Dictionary: for k: String in keys_for(b, q.id): if choices(k).has(str(p.mix.get(k, ""))): m[k] = str(p.mix[k])
	if m.size(): q.mix = m
	var A := adds(b, q.id); var L := []; if p.get("add") is Array: for k: Variant in p.add: if A.has(str(k)) and not L.has(str(k)) and L.size() < MAX: L.append(str(k))
	if L.size(): q.add = L
	if p.get("strip", false) is bool and p.get("strip", false) and b in ["top", "outer", "bottom"]: q.strip = true
## the cut as it will really be sewn
static func of(slot: String, id: String, p: Dictionary) -> Dictionary:
	var S := Cuts.of(slot, id); if not used(p) or not can(slot, id): return S
	S = (S if S.size() else OLD[slot][id]).duplicate(); var m: Dictionary = p.get("mix", {})
	if p.get("strip", false): S.erase("x")
	for k: String in m:
		if not P.has(k) or not choices(k).has(m[k]): continue
		var v: Variant = choices(k)[m[k]][1]
		match k:
			"neck": S.neck = v
			"collar", "cuff", "edge": _put(S, {collar = "col", cuff = "cuff", edge = "hemf"}[k], v)
			"shape": S.prof = v if slot == "top" else (v as Array).map(func(q: Array) -> Array: return [q[0], maxf(q[1], .026)]); S.erase("nv"); S.erase("rib")
			"hem": S.hem = v; S.erase("nv")
			"sl_l", "sl_r": S[k] = v; S.erase("gath")
			"leg_r": S.leg_r = v
			"leg_l": if not S.has("leg_r"): S.leg_r = S.leg
			"front":
				S.erase("open"); S.erase("cl"); if AJAR.has(m[k]): S.open = v
				elif v != null: S.cl = v
	if m.has("leg_l"): S.leg = LEGS[m.leg_l][1]; S.erase("rings")
	if m.has("leg_r"): S.erase("rings")
	if m.has("sh_l") or m.has("sh_r"): S.sh = _shoulders(S.get("sh", []), m)
	if m.has("sl_l") and not S.has("sl_r") and S.has("sl"): S.sl_r = S.sl
	if m.has("sl_r") and not S.has("sl_l") and S.has("sl"): S.sl_l = S.sl
	var ad: Array = p.get("add", []); if ad.size(): var A := adds(slot); S.x = (S.get("x", []) as Array) + ad.filter(func(a: String) -> bool: return A.has(a)).map(func(a: String) -> Array: return _low(A[a][1], S))
	return S
## belts and pockets sit where the garment still has cloth
static func _low(x: Array, S: Dictionary) -> Array:
	if x.size() < 2 or not x[1] is float or not S.has("hem") or x[0] in ["feathers", "capelet"]: return x
	var y: Array = x.duplicate(); y[1] = minf(x[1], S.hem - .1); return y
static func _put(S: Dictionary, k: String, v: Variant) -> void:
	if v == null: S.erase(k)
	else: S[k] = v
static func _shoulders(was: Array, m: Dictionary) -> Array:
	var out := []
	for s in [-1, 1]:
		var k := "sh_l" if s < 0 else "sh_r"
		if m.has(k): if SHOULDERS[m[k]][1] != null: out.append([SHOULDERS[m[k]][1], s])
		if not m.has(k): for q: Variant in was: if q is String: out.append([q, s])
		if not m.has(k): for q: Variant in was: if q is Array and q[1] == s: out.append(q)
	return out
static func hair(D: Dictionary, p: Dictionary) -> Dictionary:
	var ad: Array = p.get("add", []); if ad.is_empty(): return D
	var S := D.duplicate(); S.x = (S.get("x", []) as Array) + ad.filter(func(a: String) -> bool: return ADDHAIR.has(a)).map(func(a: String) -> Array: return ADDHAIR[a][1]); return S
static func hood_down(p: Dictionary) -> bool: return (p.get("mix", {}) as Dictionary).get("worn", "") == "down"
