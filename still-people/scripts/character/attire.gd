class_name Attire
extends RefCounted
## What clothes do, apart from how they look. Two things: how well a stranger could describe you, and a few small rules that follow from what they are made of.
const COVER := {outer = 1.0, top = .7, bottom = .8, hood = .6, cape = .7, hat = .5, shoe = .5, glove = .4, m_shell = 1.0}
const SOFT := ["wool", "felt", "velvet", "fleecy", "quilted", "down", "towel", "cotton", "cord", "pelt", "feathers"]
const HARD := {steely = 1.0, chrome = 1.0, brassy = .9, gold = .9, rust = .8, enamelled = .8, stony = 1.0, marbled = .9, timber = .7, barked = .6, porcelain = .5, glazed = .5, plastic = .4, rubbery = .4, hide = .4, crocodile = .5, scales = .5, circuitry = .4, ice = .4}
const HARDCUT := ["plated", "plated_legs", "flak", "sabaton", "gauntlet", "chainm", "hat_hardhat", "mirrorcoat", "cagecoat"]
const DIM := ["shade", "hole", "smoke", "spectral"]
## a class takes to its own stuff
const KIN := {human = ["cotton", "canvas", "wool", "tweedy", "cord"], slasher = ["hide", "sacking", "mudded", "rust"], doll = ["porcelain", "lacework", "glazed", "pearl"], plush = ["fleecy", "quilted", "felt", "towel", "down"], cyborg = ["circuitry", "steely", "chrome", "neon"], animatronic = ["enamelled", "plastic", "vinyl", "timber"], apparition = ["gauze", "spectral", "smoke", "shade", "interference"], dream = ["night_sky", "liquid", "silk", "cellophane", "projected"], occultist = ["velvet", "embers", "papery", "gold"], mutant = ["slimy", "old_skin", "scales", "membrane"], alien = ["jellied", "oilslick", "tinfoil", "pure_light"], mastermind = ["shine", "drawn", "papery", "test_card"]}
static var fx := {}; static var _key := ""
static func slots(r: Dictionary) -> Array:
	var o := []; for k: String in r.get("slots", {}): if r.slots[k] is Dictionary and str(r.slots[k].get("id", "")) != "" and COVER.has(k.trim_suffix("_l").trim_suffix("_r")): o.append(k)
	return o
static func stuff(p: Dictionary) -> String: return str(p.get("mat", ""))
## {shape, mat, col, odd 0..3, word}
static func tag(slot: String, p: Dictionary) -> Dictionary:
	var m := stuff(p); var odd := 0.0; var g := ""; if Stuff.D.has(m): g = Stuff.D[m][5]; odd += {"Hard": .8, "Metal": .8, "See-through": 1.0, "Unnatural": 1.8}.get(g, 0.0)
	if Stuff.glows(m): odd += .8
	if str(p.get("pat", "")) in ["pat_eyes", "pat_hands", "pat_teeth", "pat_testcard", "pat_phones", "pat_rabbits", "pat_bones"]: odd += .6
	var id := str(p.id); if Cuts.name_of(id) != "" and id in ["michelin", "speakercoat", "mirrorcoat", "hornedcoat", "windupcoat", "puppetcoat", "cagecoat", "wingcoat", "balloon", "pagoda", "halfcoat", "clownruff", "skeleton", "cagedress", "conedress", "stilts", "towers", "hazmat", "straitlaced"]: odd += 1.0
	if slot in ["hat", "m_shell"]: odd += .7
	var w := Recipe.pretty(id).to_lower(); return {slot = slot, shape = id, mat = m, col = Recipe.color_word(str(p.get("c1", "#888888"))), odd = minf(odd, 3.0), word = "%s %s" % [Recipe.color_word(str(p.get("c1", "#888888"))), w]}
static func tags(r: Dictionary) -> Array: return slots(r).map(func(k: String) -> Dictionary: return tag(k, r.slots[k]))
## 0 nobody would look twice .. 100 they will be telling their grandchildren
static func memorable(r: Dictionary) -> int:
	var x := 14.0; for t: Dictionary in tags(r): x += t.odd * 7.0 * float(COVER.get((t.slot as String).trim_suffix("_l").trim_suffix("_r"), .5))
	if Recipe.has_mask(r): x += 26.0
	for k: String in ["back", "badge", "m_horn_l", "beard"]: if str(r.slots.get(k, {}).get("id", "")) != "": x += 6.0
	x += absf(float(r.get("body", {}).get("height", 0))) * 14 + maxf(float(r.get("body", {}).get("fat", 0)), 0) * 9; return clampi(roundi(x), 5, 100)
## what somebody would go by if they saw you again: the clothes, the mask, and the size of you
static func look(r: Dictionary) -> Dictionary:
	var o := {}; for t: Dictionary in tags(r): if t.slot in ["outer", "top", "bottom", "hood", "cape", "hat", "m_shell", "shoe_l"]: o[t.slot] = "%s/%s" % [t.shape, t.col]
	o.size = "tall" if r.get("body", {}).get("height", 0) > .5 else "small" if r.get("body", {}).get("height", 0) < -.5 else "ordinary"; return o
static func alike(a: Dictionary, b: Dictionary) -> float: # 0 a stranger .. 1 the same person in the same coat
	var W := {m_shell = 4.0, outer = 3.0, hat = 1.5, hood = 1.5, cape = 2.0, top = 1.5, bottom = 1.0, shoe_l = .5, size = 1.0}; var s := 0.0; var n := 0.0
	for k: String in W:
		if not a.has(k) and not b.has(k): continue
		n += W[k]; if a.get(k, "") == b.get(k, "-"): s += W[k]
		elif str(a.get(k, "")).get_slice("/", 0) == str(b.get(k, "-")).get_slice("/", 0): s += W[k] * .5
	return s / maxf(n, .1)
## the rules, as {armour, noise, expo, regen, gauge}: small, capped, and all of them shown to you
static func work(r: Dictionary, cls := "") -> Dictionary:
	var ar := 0.0; var soft := 0.0; var glow := 0.0; var dim := 0.0; var kin := 0.0; var K: Array = KIN.get(cls, []); for k: String in slots(r):
		var p: Dictionary = r.slots[k]; var c: float = COVER.get(k.trim_suffix("_l").trim_suffix("_r"), .5) * (.5 if k.ends_with("_l") or k.ends_with("_r") else 1.0); var m := stuff(p)
		ar += float(HARD.get(m, 0.0)) * c; if str(p.id) in HARDCUT: ar += .6 * c
		if m in SOFT: soft += c
		if Stuff.glows(m): glow += c
		if m in DIM or Color(str(p.get("c1", "#888888"))).get_luminance() < .03 and not Stuff.glows(m): dim += c
		if m in K: kin += c
	return {armour = minf(ar * .05, .18), noise = clampf(1.0 + ar * .07 - soft * .05, .8, 1.3), expo = clampf(1.0 + glow * .12 - dim * .06, .78, 1.4), gauge = minf(1.0 + kin * .05, 1.18), regen = clampf(1.0 - ar * .03 + soft * .015, .88, 1.06)}
static func words(r: Dictionary, cls := "") -> Array: # [text, good]
	var f := work(r, cls); var o := []; if f.armour > .015: o.append(["Blows land %d%% softer" % roundi(f.armour * 100), true])
	if f.noise < .985: o.append(["Steps %d%% quieter" % roundi((1 - f.noise) * 100), true])
	elif f.noise > 1.015: o.append(["Steps %d%% louder" % roundi((f.noise - 1) * 100), false])
	if f.expo < .985: o.append(["%d%% harder to see" % roundi((1 - f.expo) * 100), true])
	elif f.expo > 1.015: o.append(["%d%% easier to see" % roundi((f.expo - 1) * 100), false])
	if f.gauge > 1.015: o.append(["%s fills %d%% faster" % [str(Book.cls(cls).gauge.n) if cls != "" else "Your gauge", roundi((f.gauge - 1) * 100)], true])
	if f.regen < .985: o.append(["Breath comes back %d%% slower" % roundi((1 - f.regen) * 100), false])
	return o
static func how(r: Dictionary) -> String: var m := memorable(r); return "Nobody would look twice" if m < 25 else "They might remember the coat" if m < 45 else "They would know you again" if m < 70 else "They will be describing you for years"
static func wear(r: Dictionary, cls: String) -> void: fx = work(r, cls)
static func mod(k: String) -> float: return fx.get(k, 1.0) if k in ["noise", "expo", "regen", "gauge"] else 1.0
