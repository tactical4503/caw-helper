class_name Ends
## Hands and feet: shoes built from a last, a sole, a heel, an upper, a shaft and a fastening; gloves built over the ten real fingers.
## l length, w width, toe width at the front, tip the shape there, h height of the upper, so sole at the toe, hl how far the heel is lifted, shaft share of the shin
const SHOES := {
	runner = {n_ = "Running shoe", m = "vinyl", l = 1.05, so = .022, hl = .016, close = "lace", x = ["tongue", "flash", "tread", "tab"]}, highback = {n_ = "Basketball boot", m = "leather", w = 1.08, h = 1.1, so = .026, shaft = .16, close = "lace", x = ["tongue", "cap", "collar", "tread"]}, skate_s = {n_ = "Skate shoe", m = "hide", w = 1.2, toe = 1.25, h = 1.05, so = .018, close = "lace", x = ["tongue", "cap", "flash"]}, canvas = {n_ = "Canvas slip-on", m = "canvas", h = .85, so = .02, x = ["gusset"]}, brogue = {n_ = "Brogue", m = "leather", l = 1.08, toe = .85, so = .012, hl = .018, heel = "block", close = "lace", x = ["cap", "holes", "counter"]}, spat = {n_ = "Spats", m = "patent", l = 1.08, toe = .8, so = .012, hl = .018, heel = "block", shaft = .14, close = "button", x = ["spat"]}, monk = {n_ = "Monk strap", m = "leather", l = 1.08, toe = .8, so = .012, hl = .018, heel = "block", close = "buckle", x = ["counter"]}, creeper = {n_ = "Creeper", m = "hide", w = 1.1, toe = 1.1, so = .055, close = "lace", x = ["weave", "tread"]},
	clog = {n_ = "Wooden clog", m = "wood", w = 1.12, toe = 1.1, h = 1.15, so = .03, hl = .03, tip = "curl", open = true}, geta = {n_ = "Stilted sandal", m = "wood", so = .075, bare = true, sole_k = "teeth", x = ["thong"]}, gladiator = {n_ = "Laced sandal", m = "leather", so = .01, bare = true, x = ["wraps"]}, slide = {n_ = "Pool slide", m = "rubber", w = 1.08, so = .025, bare = true, x = ["bar"]}, toe_shoe = {n_ = "Separate toes", m = "rubber", so = .006, h = .85, tip = "toes"}, split_s = {n_ = "Split toe", m = "cotton", so = .006, shaft = .24, tip = "split", close = "button"}, ballet = {n_ = "Ballet shoe", m = "silk", toe = .7, h = .6, so = .004, x = ["ribbons", "bow"]}, jazz = {n_ = "Two-tone", m = "leather", l = 1.08, toe = .8, so = .01, hl = .018, heel = "block", close = "lace", x = ["cap", "counter", "saddle"]},
	pump = {n_ = "Pump", m = "patent", l = .92, toe = .6, tip = "point", h = .7, so = .006, hl = .06, heel = "slim"}, stiletto = {n_ = "Stiletto", m = "patent", l = .9, toe = .5, tip = "point", h = .65, so = .006, hl = .1, heel = "stiletto"}, wedge_s = {n_ = "Wedge", m = "canvas", l = .95, h = .8, so = .03, hl = .08, heel = "wedge", x = ["ribbons"]}, disco = {n_ = "Disco platform", m = "shine", toe = .95, h = .9, so = .08, hl = .06, heel = "block", close = "strap"}, louis = {n_ = "Court shoe", m = "velvet", toe = .75, h = .8, so = .008, hl = .05, heel = "louis", x = ["tongue", "buckle_big"]}, towers = {n_ = "Towers", m = "leather", w = 1.15, toe = 1.1, so = .2, shaft = .4, close = "buckle", sole_k = "stack"},
	combat = {n_ = "Combat boot", m = "leather", w = 1.1, h = 1.1, so = .03, hl = .012, heel = "block", shaft = .38, close = "lace", x = ["tongue", "cap", "tread"]}, chelsea = {n_ = "Elastic-sided boot", m = "leather", toe = .85, so = .012, hl = .018, heel = "block", shaft = .2, x = ["gusset", "tab"]}, cowboy = {n_ = "Cowboy boot", m = "leather", l = 1.1, toe = .55, tip = "point", so = .01, hl = .035, heel = "slant", shaft = .55, top_k = "dip", x = ["stitch", "tab"]}, riding = {n_ = "Riding boot", m = "patent", so = .01, hl = .02, heel = "block", shaft = .9, x = ["cuff"]}, engineer = {n_ = "Buckled boot", m = "leather", w = 1.12, toe = 1.1, h = 1.1, so = .03, hl = .01, heel = "block", shaft = .5, close = "buckles"}, thigh_b = {n_ = "Thigh boot", m = "patent", toe = .7, tip = "point", h = .85, so = .02, hl = .06, heel = "slim", shaft = 1.45, close = "zip"}, musket = {n_ = "Bucket-top boot", m = "leather", so = .012, hl = .03, heel = "block", shaft = .82, top_k = "bucket", x = ["spur"]}, wader_b = {n_ = "Rubber wader", m = "rubber", w = 1.18, toe = 1.1, h = 1.1, so = .025, shaft = 1.25, loose = .03}, moon = {n_ = "Moon boot", m = "vinyl", w = 1.4, toe = 1.25, h = 1.4, so = .045, shaft = .55, loose = .035, close = "lace", x = ["quilt"]}, fur_b = {n_ = "Fur boot", m = "hide", w = 1.2, toe = 1.1, h = 1.1, so = .012, shaft = .5, loose = .015, x = ["furtop", "wraps"]},
	jester_s = {n_ = "Curled toe with a bell", m = "velvet", l = 1.1, toe = .6, tip = "curl", so = .008, shaft = .12, top_k = "points", x = ["bell"]}, longpoint = {n_ = "Absurdly long points", m = "leather", l = 1.75, toe = .35, tip = "point", so = .008, x = ["chain_toe"]}, square_s = {n_ = "Square box", m = "patent", l = 1.1, w = 1.2, toe = 1.4, tip = "square", h = 1.25, so = .02, hl = .02, heel = "block"}, spiked = {n_ = "Spiked boot", m = "leather", w = 1.1, h = 1.1, so = .04, shaft = .45, close = "buckles", x = ["spikes", "tread"]}, sabaton = {n_ = "Sabaton", m = "steely", l = 1.15, toe = .6, tip = "point", so = .008, shaft = .3, x = ["plates"]}, talon = {n_ = "Talons", m = "scales", toe = 1.1, so = .006, shaft = .35, tip = "talons"}, paw = {n_ = "Paw", m = "fur", w = 1.35, toe = 1.35, h = 1.3, so = .014, shaft = .3, loose = .02, tip = "paw"}, root = {n_ = "Roots", m = "barked", w = 1.1, so = .01, shaft = .6, tip = "roots"}, roller = {n_ = "Roller skate", m = "leather", h = 1.05, so = .075, sole_k = "wheels", shaft = .26, close = "lace", x = ["tongue", "stopper"]}, ice = {n_ = "Ice skate", m = "leather", so = .06, sole_k = "blade", shaft = .28, close = "lace", x = ["tongue"]}, diver = {n_ = "Diver's boot", m = "brassy", w = 1.3, toe = 1.3, h = 1.2, so = .05, shaft = .3, close = "buckles", x = ["cap"]}, televised = {n_ = "Little televisions", m = "plastic", l = 1.05, w = 1.25, toe = 1.35, tip = "square", h = 1.4, so = .015, x = ["screen", "aerial"]}, stilts = {n_ = "Stilts", m = "wood", so = .3, bare = true, sole_k = "pegs", x = ["wraps", "bar"]}, bound = {n_ = "Bound feet", m = "burlap", h = .9, so = .004, shaft = .3, x = ["wraps"]}}
## base is the hand underneath; cuff = [how far up the forearm, gap there, how it ends]
const GLOVES := {
	opera = {n_ = "Opera glove", base = "dress", m = "silk", cuff = [1.35, .008, ""], x = ["buttons"]}, lace_g = {n_ = "Lace glove", base = "dress", m = "lace", cuff = [.2, .02, "frill"]}, driving = {n_ = "Driving glove", base = "dress", m = "leather", x = ["knuckleholes", "strap"]}, gauntlet = {n_ = "Gauntlet", base = "work", m = "leather", cuff = [.6, .06, "point"], x = ["studs"]}, plated = {n_ = "Plated gauntlet", base = "work", m = "steely", cuff = [.55, .045, "flare"], x = ["plates", "fingerplates"]}, spiked = {n_ = "Spiked gauntlet", base = "fingerless", m = "leather", cuff = [.6, .014, ""], x = ["spikes", "knuckles"]}, studded = {n_ = "Studded band and glove", base = "fingerless", m = "leather", cuff = [.3, .012, ""], x = ["studs", "strap"]}, buckled = {n_ = "Buckled to the elbow", base = "work", m = "patent", cuff = [1.05, .012, ""], x = ["buckles"]}, laced = {n_ = "Laced arm", base = "fingerless", m = "leather", cuff = [.95, .012, ""], x = ["lacing"]}, boxing = {n_ = "Boxing glove", base = "mitten", m = "leather", cuff = [.3, .02, ""], x = ["pad", "lacing"]}, goalie = {n_ = "Padded catcher", base = "work", m = "canvas", cuff = [.5, .05, "flare"], x = ["slab"]}, webbed = {n_ = "Webbed", base = "dress", m = "rubber", cuff = [.4, .012, "fin"], x = ["webs"]}, puppet = {n_ = "Strung", base = "dress", m = "wood", cuff = [.12, .012, ""], x = ["strings", "jointbands"]}, needles = {n_ = "Needle fingers", base = "dress", m = "leather", cuff = [.25, .012, ""], x = ["needles"]}, tallons = {n_ = "Hooked talons", base = "work", m = "scales", cuff = [.5, .02, "point"], x = ["hooks"]}, furpaw = {n_ = "Paw", base = "mitten", m = "fur", cuff = [.4, .035, ""], x = ["pad", "claws"]}, skeleton = {n_ = "Bones on the outside", base = "dress", m = "cotton", cuff = [.8, .008, ""], x = ["bones"]}, surgeon = {n_ = "Surgeon's glove", base = "dress", m = "rubber", cuff = [.28, .012, "roll"]}, falcon = {n_ = "Falconer's glove", base = "work", m = "hide", cuff = [.85, .05, "flare"], x = ["tassel", "stitch"]}, wrapped = {n_ = "Fighter's wraps", base = "fingerless", m = "cotton", x = ["wraps", "tailend"]}, frilled = {n_ = "Frilled cuff", base = "dress", m = "silk", cuff = [.15, .012, "frill"], x = ["bow"]}, lamp = {n_ = "Lamp in the palm", base = "work", m = "rubber", cuff = [.6, .02, ""], x = ["lamp", "cable"]}, wound = {n_ = "Tape and splints", base = "fingerless", m = "burlap", x = ["wraps", "splints"]}, chainm = {n_ = "Hung with chain", base = "fingerless", m = "leather", cuff = [.2, .012, ""], x = ["chains", "ringsall"]}}
static func name_of(id: String) -> String: return SHOES[id].n_ if SHOES.has(id) else (GLOVES[id].n_ if GLOVES.has(id) else "")
static func base(id: String) -> String: return GLOVES[id].base if GLOVES.has(id) else id
static func lift(p: Dictionary) -> float: # how far off the ground the ankle is carried
	if not SHOES.has(p.get("id", "")): return -1.0
	var S: Dictionary = SHOES[p.id]; return S.so + .06 * maxf(p.get("sole", 0.0), 0) + _hl(S, p)
static func _hl(S: Dictionary, p: Dictionary) -> float: return maxf(S.get("hl", 0.0) * (1 + p.get("heel", 0.0)) + (.06 * maxf(p.get("heel", 0.0), 0) if not S.has("sole_k") else 0.0), 0)
static func shaft_of(p: Dictionary) -> float:
	if not SHOES.has(p.get("id", "")): return 0.0
	var s: float = SHOES[p.id].get("shaft", 0.0); return clampf(s + .4 * p.get("shaft", 0.0), 0, 1.6) if s > 0 else maxf(.4 * p.get("shaft", 0.0), 0)
static func leg_w(s: int, h: float) -> Array:
	var B := BodyBuilder; var F0 := B.FOOT_L if s < 0 else B.FOOT_R; var SH := F0 - 1; var TH := F0 - 2
	return [SH, F0, clampf(.2 + h * 5, 0, 1)] if h < .8 else ([TH, SH, clampf((h - .85) * 3.3, 0, 1)] if h < 1.2 else [TH, SH, 1.0])
static func leg_ring(b: BodyBuilder, s: int, h: float, out: float, v: float, n := 8) -> BodyBuilder.Ring: # h: shins above the ankle, going on past the knee
	var B := BodyBuilder; var F0 := B.FOOT_L if s < 0 else B.FOOT_R; var SH := F0 - 1; var TH := F0 - 2; var J: Vector3 = b.joint[F0 if h < .5 else (SH if h <= 1.0 else TH)]; var W := [SH, F0, clampf(.2 + h * 5, 0, 1)] if h < .8 else ([TH, SH, clampf((h - .85) * 3.3, 0, 1)] if h < 1.2 else [TH, SH, 1.0])
	return b.limb_ring(J, b.leg_y(2 - h), Vector2.ONE * (b.leg_r(2 - h) + out), .004 if h < .5 else 0.0, W, v, n)
static func shoe(b: BodyBuilder, s: int, p: Dictionary) -> void:
	var S: Dictionary = SHOES[p.id]; var B := BodyBuilder; var F0 := B.FOOT_L if s < 0 else B.FOOT_R; var J: Vector3 = b.joint[F0]; var W := [F0, F0, 1.0]; var X: Array = S.get("x", []); var tip: String = S.get("tip", "round"); var bare: bool = S.get("bare", false)
	var L: float = .2 * (1 + .3 * b.b("foot_len")) * lerpf(1, b.k, .5) * S.get("l", 1.0) * (1 + .5 * maxf(p.get("len", 0.0), -.3)); var w: float = (.043 * (1 + .4 * b.b("foot_wid")) + .006 * b.b("fat")) * S.get("w", 1.0) * (1 + .4 * p.get("fit", 0.0)) + (.002 if bare else .012); var toe: float = S.get("toe", 1.0) * (1 + .5 * p.get("toe", 0.0)); var h: float = .058 * S.get("h", 1.0) * (1 + .4 * p.get("height", 0.0)); var ys: float = S.so + .06 * maxf(p.get("sole", 0.0), 0); var hl := _hl(S, p); var gy: float = 0.0; ys = maxf(ys + b.sole - lift(p), .004); var sh := shaft_of(p)
	var by := func(z: float) -> float: return gy + ys + hl * smoothstep(-L * .62, -L * .12, z) # what the foot stands on, along its length
	var main := func() -> void: b.style_slot(p, S.m, "#3a2a22")
	var sec := func(z: float, hw: float, top: float, v: float, out := 0.0) -> BodyBuilder.Ring: var y0: float = by.call(z) - out * .2; var y1: float = y0 + top + out; hw += out; return b.ring([Vector3(J.x, y1, J.z + z), Vector3(J.x - hw * .55, lerpf(y0, y1, .88), J.z + z), Vector3(J.x - hw * .96, lerpf(y0, y1, .48), J.z + z), Vector3(J.x - hw, y0, J.z + z), Vector3(J.x + hw, y0, J.z + z), Vector3(J.x + hw * .96, lerpf(y0, y1, .48), J.z + z), Vector3(J.x + hw * .55, lerpf(y0, y1, .88), J.z + z)], W, v)
	var bz := .064 + (.0 if bare else .01); var ends: Array = {point = [[.8, .62, .75], [.95, .3, .5], [1.08, .06, .22]], square = [[.8, 1.0, .95], [.96, .98, .85], [.99, .9, .5]], curl = [[.8, .75, .8], [.94, .5, .6], [1.0, .36, .45]]}.get(tip, [[.8, .9, .72], [.91, .66, .55], [.95, .36, .3]])
	var prof := [[bz, .72, 1.15], [bz * .3, .86, 1.75], [-L * .12, .9, 1.6], [-L * .36, .96, 1.18], [-L * .6, 1.08 * lerpf(1, toe, .6), .9]] + ends.map(func(q: Array) -> Array: return [-L * q[0], q[1] * toe, q[2]])
	var hw_at := func(z: float) -> float:
		for i in range(1, prof.size()): if z >= prof[i][0]: return lerpf(prof[i][1], prof[i - 1][1], inverse_lerp(prof[i][0], prof[i - 1][0], z)) * w
		return prof[-1][1] * w
	var ht_at := func(z: float) -> float:
		for i in range(1, prof.size()): if z >= prof[i][0]: return lerpf(prof[i][2], prof[i - 1][2], inverse_lerp(prof[i][0], prof[i - 1][0], z)) * h
		return prof[-1][2] * h
	var wrap := func(z0: float, z1: float, out: float) -> void: b.loft([sec.call(z0, hw_at.call(z0), ht_at.call(z0), 0, out), sec.call(z1, hw_at.call(z1), ht_at.call(z1), .2, out)], 2.0)
	if bare: b.skin()
	else: main.call()
	b.loft(prof.map(func(q: Array) -> BodyBuilder.Ring: return sec.call(q[0], q[1] * w, q[2] * h, (bz - q[0]) * 3)), 1.0, true, 3, .45)
	# ---- the end of it
	match tip:
		"curl": Wear.tube(b, [Vector3(J.x, gy + ys + h * .25, J.z - L * .97), Vector3(J.x, gy + ys + h * .5, J.z - L * 1.12), Vector3(J.x, gy + ys + h * 1.2, J.z - L * 1.18), Vector3(J.x, gy + ys + h * 1.6, J.z - L * 1.05), Vector3(J.x, gy + ys + h * 1.35, J.z - L * .96)], [w * .4 * toe, w * .3 * toe, w * .2 * toe, .007, .003], [W], 5)
		"toes", "split": var q := [[-.62, .3], [-.12, .2], [.2, .2], [.48, .18], [.74, .17]] if tip == "toes" else [[-.42, .42], [.38, .52]]; for t: Array in q: b._ball(Vector3(J.x - s * t[0] * w, gy + ys + h * .3, J.z - L * (.97 - absf(t[0] + .6) * .1)), w * t[1] * 1.15, F0, Vector3(1, .85, 1.7))
		"talons", "paw", "roots":
			var n := 3 if tip == "talons" else (4 if tip == "paw" else 6)
			for i in n:
				var u := lerpf(-1, 1, i / float(n - 1)); var c := Vector3(J.x + u * w * .8, gy + ys + h * .35, J.z - L * (.86 - .1 * u * u))
				if tip == "talons": main.call(); Wear.tube(b, [c + Vector3(0, .01, .05), c, c + Vector3(u * .012, -.005, -.04)], [.018, .02, .015], [W], 5); b.region(p, "hardware", "porcelain", "#d8ccb0"); Wear.tube(b, [c + Vector3(u * .012, -.002, -.038), c + Vector3(u * .018, .008, -.075), c + Vector3(u * .02, -h * .3, -.1)], [.012, .009, .001], [W], 4)
				elif tip == "paw": main.call(); b._ball(c + Vector3(0, .004, -.012), w * .3, F0, Vector3(1, .9, 1.2)); b.region(p, "hardware", "porcelain", "#d8ccb0"); Tailor.cone(b, c + Vector3(0, .0, -.038), Vector3(0, -.35, -1), .034, .008, W)
				else: main.call(); Wear.tube(b, [c + Vector3(0, .03, .07), c + Vector3(u * .02, 0, 0), c + Vector3(u * .06 + .01 * sin(i * 4), -h * .2, -.05), c + Vector3(u * .11, -h * .33, -.06 - .05 * fmod(i * .6, 1))], [.018, .015, .009, .002], [W], 4)
	# ---- what it stands on
	var sk: String = S.get("sole_k", ""); b.trim_style(p, "wood" if sk in ["teeth", "pegs"] else "rubber"); var out := 1.06 if not X.has("tread") else 1.12
	var Z := [bz + .004, bz * .3, -L * .12, -L * .36, -L * .6] + ends.map(func(q: Array) -> float: return -L * q[0]); var heel: String = S.get("heel", "" if hl == 0 else "wedge"); var th := maxf(ys if heel != "wedge" else ys, .006); if sk in ["teeth", "wheels", "blade", "pegs"]: th = .014
	var R := []; for z: float in Z: var y: float = by.call(z) + .002; var bot := y - th if heel != "wedge" else gy; var q: float = hw_at.call(z) * out; R.append(b.ring([Vector3(J.x, y, J.z + z), Vector3(J.x - q, y, J.z + z), Vector3(J.x - q * .98, bot, J.z + z), Vector3(J.x + q * .98, bot, J.z + z), Vector3(J.x + q, y, J.z + z)], W, (bz - z) * 4))
	b.loft(R, 1.0, true, 3, 0.0)
	if heel in ["block", "slim", "stiletto", "louis", "slant"] and hl + ys > .012:
		var k0: Array = {block = [.96, .92], slim = [.6, .32], stiletto = [.5, .11], louis = [.75, .6], slant = [.92, .7]}[heel]; var ht := hl + ys - th + .002; var P := []; for f: float in ([0.0, .5, 1.0] if heel == "louis" else [0.0, 1.0]): var q := lerpf(k0[0], k0[1], f) * (.55 if heel == "louis" and f == .5 else 1.0); var y := gy + ht * (1 - f); var hx := w * .74 * q; var z1 := bz - (.02 * f if heel in ["slant", "slim", "stiletto"] else 0.0); var dz := .06 * q; P.append(b.ring([Vector3(J.x - hx, y, J.z + z1 - dz), Vector3(J.x + hx, y, J.z + z1 - dz), Vector3(J.x + hx, y, J.z + z1), Vector3(J.x - hx, y, J.z + z1)], W, f))
		b.region(p, "heel", "rubber", p.get("c2", "#1c1a20")); b.loft(P, 1.0, true, 3, 0.0)
	match sk:
		"teeth": for z: float in [-.0, -.55]: b._box(Vector3(J.x, gy + (ys - th) * .5, J.z + z * L + .01), Vector3(w * 2.0, ys - th, .022), W)
		"pegs": for q: Array in [[-.6, .03], [.6, .03], [0, -L * .6]]: Wear.tube(b, [Vector3(J.x + q[0] * w, gy + ys, J.z + q[1]), Vector3(J.x + q[0] * w * 1.3, gy + .02, J.z + q[1] * 1.2)], [.016, .012], [W], 5); b._ball(Vector3(J.x + q[0] * w * 1.3, gy + .014, J.z + q[1] * 1.2), .018, F0, Vector3(1, .7, 1))
		"stack": b.region(p, "heel", "wood", p.get("c2", "#855b47")); for i in 3: _plank(b, Vector3(J.x, gy + ys * (i + .5) / 3.4, J.z), [bz + .012, -L * .36, -L * .8], hw_at, W)
		"wheels": b.region(p, "hardware", "steely", "#a0a0a8"); b._box(Vector3(J.x, gy + .046, J.z - L * .3), Vector3(.03, .02, L * .7), W); b.region(p, "heel", "rubber", p.get("c2", "#c84a3a")); for z: float in [.02, -L * .62]: for q in [-1, 1]: _disc(b, Vector3(J.x + q * w * .72, gy + .026, J.z + z), .026, .024, W)
		"blade": b.region(p, "hardware", "steely", "#c8c8d0"); b._box(Vector3(J.x, gy + .014, J.z - L * .4), Vector3(.005, .028, L * 1.35), W); for z: float in [.02, -L * .66]: b._box(Vector3(J.x, gy + .036, J.z + z), Vector3(.026, .024, .03), W)
	# ---- up the leg
	var lo: float = S.get("loose", 0.0) + .04 * maxf(p.get("flare", 0.0), 0); var tk: String = S.get("top_k", "")
	if sh > .02:
		main.call(); if X.has("spat"): b.region(p, "panel", "cotton", p.get("c2", "#efe8cf"))
		var n := clampi(int(sh * 7) + 2, 3, 9); var q := []; for i in n: var f := i / float(n - 1); var hh := lerpf(sh, -.03, f); q.append(leg_ring(b, s, hh, .016 + lo * sin(minf(f * 1.6, 1.0) * PI * .5 + .3) + (.012 * (i % 2) if X.has("quilt") else 0.0) + (.05 * maxf(1 - f * 4, 0) if tk == "bucket" else 0.0), f * sh * 1.6))
		if tk == "dip": for i in 8: var d := absf(sin(b.ang(i, 8))); q[0].p[i].y += .035 * d - .018
		if tk == "points": for i in 8: q[0].p[i].y += .03 * (i % 2); q[0].p[i] += (q[0].p[i] - Vector3(J.x, q[0].p[i].y, J.z)) * .35 * (i % 2)
		b.loft(q, 2.0, true, 0, .6 if not X.has("quilt") else .2); b.trim_style(p, "leather"); var I: BodyBuilder.Ring = q[0]; var c := Vector3(b.joint[F0].x if sh < .5 else b.joint[F0 - 1].x, I.p[0].y, I.p[0].z); var c2 := Vector3.ZERO; for v: Vector3 in I.p: c2 += v / I.p.size()
		b.loft([b.ring(Array(I.p).map(func(v: Vector3) -> Vector3: return v.lerp(c2, .14) + Vector3(0, -.05, 0)), I.w, .1), b.ring(Array(I.p).map(func(v: Vector3) -> Vector3: return v.lerp(c2, .06) + Vector3(0, .003, 0)), I.w, .05), I], 2.0, true, 0, 0.0); if c.x > 99: return
		if X.has("spat"): wrap.call(-L * .02, -L * .42, .004)
	# ---- fastening and dressing
	var up := func(z: float, o := .004) -> Vector3: return Vector3(J.x, by.call(z) + ht_at.call(z) + o, J.z + z)
	var fr := func(hh: float, a: float, o: float) -> Vector3: var r: float = b.leg_r(2 - hh) + .016 + lo + o; var A: Vector3 = b.joint[F0] if hh < .5 else (b.joint[F0 - 1] if hh <= 1 else b.joint[F0 - 2]); return Vector3(A.x + sin(a) * r * s, b.leg_y(2 - hh), A.z - cos(a) * r)
	var fw := func(hh: float) -> Array: return leg_w(s, hh) if hh > 0 else W
	match S.get("close", ""):
		"lace":
			b.region(p, "laces", "cotton", p.get("c2", "#efe8cf")); for i in 5: var z := -L * lerpf(.56, .16, i / 4.0); var c: Vector3 = up.call(z, .003); var hw = .021 * S.get("w", 1.0); Wear.tube(b, [c + Vector3(-hw, -.003, -.007), c + Vector3(hw, -.003, .007)], [.0032], [W], 3); Wear.tube(b, [c + Vector3(hw, -.004, -.007), c + Vector3(-hw, -.004, .007)], [.0032], [W], 3)
			for i in int(sh * 9): var y := (i + 1.2) / 9.0; if y < sh: Wear.tube(b, [fr.call(y, -.35, .003), fr.call(y + .04, .35, .003)], [.0032], [fw.call(y)], 3)
			var kz: Vector3 = up.call(-L * .14, .008) if sh < .12 else fr.call(sh - .03, 0, .006); var kw: Array = W if sh < .12 else fw.call(sh); for q in [-1, 1]: Wear.tube(b, [kz, kz + Vector3(q * .024, .01, -.008), kz + Vector3(q * .03, -.012, -.01), kz], [.003], [kw], 3); Wear.tube(b, [kz, kz + Vector3(q * .016, -.03, -.01)], [.003], [kw], 3)
			b.region(p, "hardware", "brass", "#a8803a"); for i in 5: var z := -L * lerpf(.56, .16, i / 4.0); for q in [-1, 1]: b._box(up.call(z, .001) + Vector3(q * .023 * S.get("w", 1.0), -.004, 0), Vector3(.007, .006, .007), W)
		"strap": b.region(p, "strap", S.m, p.get("c2", "#1c1a20")); var z := -L * .1; wrap.call(z + .01, z - .01, .005); b.region(p, "hardware", "brass", "#c8a860"); b._box(Vector3(J.x + s * w * .95, by.call(z) + h * .8, J.z + z), Vector3(.01, .022, .022), W)
		"buckle": b.region(p, "strap", "leather", p.get("c2", "#1c1a20")); wrap.call(-L * .2, -L * .31, .005); b.region(p, "hardware", "brass", "#c8a860"); b._box(Vector3(J.x + s * w * .85, by.call(-L * .25) + h * .85, J.z - L * .25), Vector3(.012, .026, .028), W)
		"buckles": for i in clampi(int(sh * 7), 2, 6): var y := sh * (i + .6) / clampi(int(sh * 7), 2, 6); b.region(p, "strap", "leather", p.get("c2", "#1c1a20")); b.loft([leg_ring(b, s, y + .035, .022 + lo, 0), leg_ring(b, s, y - .035, .022 + lo, .1)], 2.0); b.region(p, "hardware", "brass", "#c8a860"); b._box(fr.call(y, 1.0, .01), Vector3(.016, .028, .026), fw.call(y))
		"button": b.region(p, "hardware", "brass", "#c8a860"); for i in 5: b._ball(fr.call(maxf(sh, .1) * (i + .5) / 5.0, 1.45, .002), .0065, F0 if sh * i / 5.0 < .1 else F0 - 1)
		"zip":
			b.region(p, "hardware", "steely", "#a0a0a8"); var P := []; var Q := []
			for i in 8:
				var y := lerpf(.02, sh - .03, i / 7.0); P.append(fr.call(y, 1.5, .002)); Q.append(fw.call(y))
			Wear.tube(b, P, [.0045], Q, 4)
	for x: String in X:
		b.trim_style(p, S.m)
		match x:
			"tongue": main.call(); var c: Vector3 = up.call(-L * .12, 0); Tailor.face2(b, [c + Vector3(-.024, 0, .0), c + Vector3(.024, 0, 0), c + Vector3(.03, .042, .004), c + Vector3(-.03, .042, .004)], W)
			"cap": b.region(p, "toe", S.m, p.get("c2", "#1c1a20")); wrap.call(-L * .66, -L * .8, .004); wrap.call(-L * .8, -L * (ends[1][0] as float), .004); wrap.call(-L * (ends[1][0] as float), -L * (ends[2][0] as float), .003)
			"counter": b.region(p, "panel", S.m, p.get("c2", "#1c1a20")); wrap.call(bz + .003, bz * .35, .004)
			"saddle": wrap.call(-L * .14, -L * .46, .004)
			"holes": b.style("rubber", "#120e10"); for i in 5: b._box(up.call(-L * .68, .004) + Vector3((i - 2) * w * .34, -absf(i - 2) * .006, 0), Vector3(.005, .003, .005), W)
			"flash": for q in [-1, 1]: Tailor.face2(b, [_side(J, q, w, by, hw_at, h, -L * .02, .7), _side(J, q, w, by, hw_at, h, -L * .5, .35), _side(J, q, w, by, hw_at, h, -L * .5, .2), _side(J, q, w, by, hw_at, h, L * .1, .35)], W)
			"tread": b.region(p, "sole", "rubber", "#1c1a20"); for i in 7: var z := lerpf(bz - .012, -L * .84, i / 6.0); for q in [-1, 1]: b._box(Vector3(J.x + q * hw_at.call(z) * 1.08, gy + .009, J.z + z), Vector3(.014, .018, L * .075), W)
			"tab": Wear.tube(b, [Vector3(J.x, by.call(bz) + h * .9, J.z + bz), Vector3(J.x, by.call(bz) + h * 1.6, J.z + bz + .016), Vector3(J.x, by.call(bz) + h * 1.9, J.z + bz * .8)], [.005], [W], 4)
			"collar": b.loft([leg_ring(b, s, sh + .015, .02, 0), leg_ring(b, s, sh - .02, .034, .1), leg_ring(b, s, sh - .06, .02, .2)], 2.0)
			"gusset":
				b.region(p, "panel", "ribbed", "#1c1a20")
				for q in [-1, 1]:
					if sh > .1: b.patch(func(u: float, v: float) -> Vector3: return fr.call(lerpf(sh * .95, .03, v), PI / 2 * q + lerpf(.35, -.35, u) * (1 - v * .5), .003), 2, 2, func(_u: float, v: float) -> Array: return fw.call(lerpf(sh, .03, v)), true)
					else: b._box(up.call(-L * .16, 0) + Vector3(q * .022, -.006, 0), Vector3(.018, .012, .045), W)
			"weave": for i in 3: b._box(up.call(-L * (.3 + i * .1), .002), Vector3(w * 1.1, .005, .012), W)
			"wraps":
				for i in 5:
					var y := .04 + i * maxf(sh, .55) / 5.2; Wear.tube(b, range(9).map(func(j: int) -> Vector3: var a := TAU * j / 8.0; return fr.call(y + .04 * (j / 8.0 if i % 2 else 1 - j / 8.0), a, -.008 if bare else .003)), [.005 if p.id != "bound" else .012], [fw.call(y + .02)], 3)
					if i == 4: for z: float in [-.12, -.36, -.6]: wrap.call(-L * (z * -1.0) + .008, -L * (z * -1.0) - .008, .003)
			"thong": for q in [-1, 1]: Wear.tube(b, [up.call(-L * .72, .002), up.call(-L * .45, .008) + Vector3(q * w * .35, -.004, 0), Vector3(J.x + q * w * 1.0, by.call(-L * .15), J.z - L * .15)], [.006, .009, .009], [W], 4)
			"bar": wrap.call(-L * .3, -L * .58, .006)
			"ribbons": for q in [-1, 1]: Wear.tube(b, range(8).map(func(j: int) -> Vector3: return fr.call(.05 + j * .07, q * (.2 + j * 1.1), .0 - .01)), [.005], range(8).map(func(j: int) -> Array: return fw.call(.05 + j * .07)), 3)
			"bow": var c: Vector3 = up.call(-L * .5, .004); for q in [-1, 1]: Tailor.face2(b, [c, c + Vector3(q * .03, .014, 0), c + Vector3(q * .032, -.004, .012), c + Vector3(0, 0, .008)], W)
			"buckle_big": b.region(p, "hardware", "brass", "#c8a860"); var c: Vector3 = up.call(-L * .26, .012); Wear.tube(b, [c + Vector3(-.026, .012, .012), c + Vector3(.026, .012, .012), c + Vector3(.026, -.012, -.016), c + Vector3(-.026, -.012, -.016)], [.005], [W], 4, true)
			"stitch": for q in [-1, 1]: for i in 3: Wear.tube(b, range(6).map(func(j: int) -> Vector3: return fr.call(lerpf(.1, sh - .06, j / 5.0), PI / 2 * q + (.25 + .13 * i) * sin(j / 5.0 * PI), .002)), [.0028], range(6).map(func(j: int) -> Array: return fw.call(lerpf(.1, sh - .06, j / 5.0))), 3)
			"cuff": b.loft([leg_ring(b, s, sh + .01, .02, 0), leg_ring(b, s, sh - .16, .024, .2)], 2.0)
			"furtop": b.region(p, "trim", "fur", p.get("c2", "#d8ccb0")); b.loft([leg_ring(b, s, sh + .03, .012, 0), leg_ring(b, s, sh + .01, .05, .1), leg_ring(b, s, sh - .07, .045, .2), leg_ring(b, s, sh - .1, .015, .3)], 2.0, true, 0, .7)
			"bell": b.region(p, "hardware", "brass", "#c8a040"); b._ball(Vector3(J.x, gy + ys + h * 1.2, J.z - L * .95), .014, F0)
			"chain_toe": b.region(p, "hardware", "brass", "#c8a040"); var c: Vector3 = up.call(-L * .95, 0); var e: Vector3 = fr.call(.42, 0, .012); var P := []; for i in 9: var f := i / 8.0; P.append(c.lerp(e, f) - Vector3(0, .03 * sin(f * PI), 0)); if i == 8: Wear.tube(b, P, [.004], [W], 3)
			"spikes": b.region(p, "hardware", "steely", "#a8a8b0"); for i in 8: var y := .08 + (i / 2) * sh / 4.4; for q in [-1, 1]: var a = q * (.9 if i % 2 else 2.2); var c: Vector3 = fr.call(y, a, 0); Tailor.cone(b, c, c - Vector3(b.joint[F0].x, c.y, b.joint[F0].z), .038, .009, fw.call(y))
			"plates": for i in 6: wrap.call(-L * (.04 + i * .14), -L * (.2 + i * .14), .008 - .001 * i)
			"stopper": b.region(p, "heel", "rubber", p.get("c2", "#c84a3a")); Wear.tube(b, [Vector3(J.x, gy + .06, J.z - L * .85), Vector3(J.x, gy + .02, J.z - L * .98)], [.02, .017], [W], 6)
			"screen": b.region(p, "screen", "dead_channel", "#7ac8d8"); var c := Vector3(J.x, gy + ys + h * .45, J.z - L * .995); Tailor.face2(b, [c + Vector3(-w * .85 * toe, h * .3, 0), c + Vector3(w * .85 * toe, h * .3, 0), c + Vector3(w * .85 * toe, -h * .3, 0), c + Vector3(-w * .85 * toe, -h * .3, 0)], W)
			"aerial": b.region(p, "hardware", "steely", "#a0a0a8"); for q in [-1, 1]: Wear.tube(b, [up.call(-L * .6, 0), up.call(-L * .6, .09) + Vector3(q * .04, 0, 0)], [.003, .002], [W], 3)
			"spur": b.region(p, "hardware", "brass", "#c8a860"); var c := Vector3(J.x, by.call(bz) + h * .7, J.z + bz); Wear.tube(b, [c, c + Vector3(0, .006, .035)], [.005], [W], 4); for i in 6: Tailor.cone(b, c + Vector3(0, .006, .045), Vector3(0, sin(i * TAU / 6), cos(i * TAU / 6)), .02, .005, W)
static func _side(J: Vector3, q: float, w: float, by: Callable, hw: Callable, h: float, z: float, f: float) -> Vector3: return Vector3(J.x + q * (hw.call(z) * (1.0 - .12 * f) + .005), by.call(z) + h * f, J.z + z) + Vector3(0, 0 * w, 0)
static func _disc(b: BodyBuilder, c: Vector3, r: float, th: float, W: Array) -> void: # a wheel on a sideways axle
	var R := []; for x: float in [-.5, .5]: var P := []; for i in 10: var a := TAU * i / 10; P.append(c + Vector3(x * th, cos(a) * r, sin(a) * r)); if i == 9: R.append(b.ring(P, W, x))
	b.loft(R, 2.0, true, 3, 0.0)
static func glove(b: BodyBuilder, s: int, g: Dictionary) -> void: # the hand itself is already there
	var S: Dictionary = GLOVES[g.id]; var B := BodyBuilder; var H := B.HAND_L if s < 0 else B.HAND_R; var F := H - 1; var U := H - 2; var J: Vector3 = b.joint[H]; var W := [H, H, 1.0]; var X: Array = S.get("x", []); var cf: Array = S.get("cuff", [.06, .008, ""]); var top: float = clampf(cf[0] + .6 * g.get("len", 0.0), .06, 1.7); var gap: float = cf[1] + .05 * g.get("flare", 0.0); var d0 := b.finger(s, 1)
	var aj := func(h: float) -> Vector3: return J if h < .5 else (b.joint[F] if h <= 1 else b.joint[U])
	var aw := func(h: float) -> Array: return [F, H, clampf(.3 + h * 6, 0, 1)] if h < .85 else ([U, F, clampf((h - .85) * 3.3, 0, 1)] if h < 1.15 else [U, F, 1.0])
	var ar := func(h: float, o: float, v: float, n := 8) -> BodyBuilder.Ring: return b.limb_ring(aj.call(h), b.arm_y(2 - h), Vector2.ONE * (b.arm_r(2 - h) + o), 0, aw.call(h), v, n)
	var at := func(h: float, a: float, o: float) -> Vector3: var c: Vector3 = aj.call(h); var r: float = b.arm_r(2 - h) + o; return Vector3(c.x + s * cos(a) * r, b.arm_y(2 - h), c.z - sin(a) * r)
	var gp := func(h: float) -> float: return lerpf(.009, maxf(gap, .006), pow(clampf(h / top, 0, 1), 1.4))
	b.style_slot(g, S.m, "#2a2830"); var n := clampi(int(top * 5) + 2, 2, 9); var R := []; for i in n: var h := lerpf(top, -.03, i / float(n - 1)); R.append(ar.call(h, gp.call(maxf(h, 0)), h * 1.4))
	if cf[2] == "point": for i in 8: R[0].p[i].y += .07 * maxf(R[0].p[i].x * s - aj.call(top).x * s, 0) / .08
	b.loft(R, 2.0, true, 0, .5); b.trim_style(g, S.m); var I: BodyBuilder.Ring = R[0]; var cc := Vector3.ZERO; for v: Vector3 in I.p: cc += v / I.p.size()
	b.loft([b.ring(Array(I.p).map(func(v: Vector3) -> Vector3: return v.lerp(cc, minf(.1 + gap * 3, .4)) - Vector3(0, .04, 0)), I.w, .1), b.ring(Array(I.p).map(func(v: Vector3) -> Vector3: return v.lerp(cc, .05) + Vector3(0, .003, 0)), I.w, .05), I], 2.0, true, 0, 0.0)
	if cf[2] == "roll": b.loft([ar.call(top + .02, gap - .004, 0), ar.call(top, gap + .01, .1), ar.call(top - .04, gap - .002, .2)], 2.0)
	if cf[2] == "frill":
		var q := []
		for i in 3:
			var rr: BodyBuilder.Ring = ar.call(top - .02 - [0.0, .14, 0.0][i], gap + [.004, .045, 0.0][i], i * .4, 16); q.append(rr)
			if i == 1:
				for j in 16: rr.p[j] += (rr.p[j] - Vector3(cc.x, rr.p[j].y, cc.z)) * (.25 if j % 2 else -.1)
		b.loft(q, 6.0, true, 0, .2)
	if cf[2] == "fin": for i in 4: Tailor.feather(b, at.call(top * (.3 + i * .2), 0, .006), Vector3(s, .6, 0), .07 - .008 * i, .03, Vector3(0, 0, 1), aw.call(top * .5))
	var kn := func(i: int, o := .0) -> Vector3: var d := b.finger(s, i); return d.at + Vector3(s * (d.rx + o), .012, 0)
	for x: String in X:
		b.region(g, "hardware", "steely", "#a8a8b0")
		match x:
			"buttons": for i in 6: b._ball(at.call(top * (.12 + i * .13), PI * 1.0, gp.call(top * .3) + .001), .0055, F if top * i * .13 < .9 else U)
			"studs": for i in 3: for j in 8: b._box(at.call(top * (.25 + i * .28), TAU * j / 8, gp.call(top * (.25 + i * .28)) + .003), Vector3.ONE * .011, aw.call(top * (.25 + i * .28)))
			"spikes": for i in 4: for a: float in [-.7, .0, .7]: var h := top * (.2 + i * .22); var c: Vector3 = at.call(h, a, gp.call(h)); Tailor.cone(b, c, c - Vector3(aj.call(h).x, c.y, aj.call(h).z), .05, .009, aw.call(h))
			"knuckles": for i in 4: Tailor.cone(b, kn.call(i, .001), Vector3(s, -.25, 0), .024, .008, W)
			"plates":
				b.style_slot(g, S.m, "#8a8a92")
				for i in 4:
					var h := top * (.95 - i * .24); b.loft([ar.call(h, gp.call(h) + .003, 0), ar.call(h - top * .2, gp.call(h) + .013, .2)], 2.0, true, 0, 0.0)
					if i == 3: b._box(J + Vector3(s * (d0.th * 1.3), -.05 * d0.q, 0), Vector3(.012, .07 * d0.q, d0.w * 1.9), W)
			"fingerplates": for i in 4: var d := b.finger(s, i); for q: float in [.2, .62]: b._box(d.at + Vector3(s * d.rx * .9, -d.len * q, 0), Vector3(.007, d.len * .34, d.rz * 1.9), [d.bone + (1 if q > .5 else 0), H, 1.0])
			"strap": b.region(g, "strap", "leather", g.get("c2", "#1c1a20")); b.loft([ar.call(.1, .014, 0), ar.call(.0, .014, .1)], 2.0); b.region(g, "hardware", "brass", "#c8a860"); b._box(at.call(.05, 0, .017), Vector3(.008, .026, .024), aw.call(.05))
			"knuckleholes": b.skin(); for i in 4: b._box(kn.call(i, -.001), Vector3(.004, .013, .012), W)
			"buckles": for i in 5: var h := top * (.1 + i * .19); b.region(g, "strap", "leather", g.get("c2", "#1c1a20")); b.loft([ar.call(h + .035, gp.call(h) + .006, 0), ar.call(h - .035, gp.call(h) + .006, .1)], 2.0); b.region(g, "hardware", "brass", "#c8a860"); b._box(at.call(h, .3, gp.call(h) + .01), Vector3(.012, .026, .022), aw.call(h))
			"lacing": b.region(g, "laces", "cotton", g.get("c2", "#efe8cf")); for i in clampi(int(top * 8), 3, 9): var h := .04 + i * .115; if h + .08 < top: for q in [-1, 1]: Wear.tube(b, [at.call(h, PI + .32 * q, gp.call(h) + .002), at.call(h + .1, PI - .32 * q, gp.call(h) + .002)], [.003], [aw.call(h)], 3)
			"pad": b.style_slot(g, S.m, "#8a1f2b"); b._ball(J + Vector3(0, -.085 * d0.q, -.004), .062 * d0.q * (1 + .4 * g.get("fit", 0.0)), H, Vector3(.82, 1.15, 1.05))
			"claws": b.region(g, "hardware", "porcelain", "#d8ccb0"); for i in 4: Tailor.tusk(b, J + Vector3(s * .012, -.142 * d0.q, (i - 1.5) * .024), Vector3(s * .3, -1, 0), Vector3(-s * .8, -.6, 0), .045, .008, W)
			"slab": b.style_slot(g, S.m, "#8a1f2b"); b._box(J + Vector3(s * .034, .02, 0), Vector3(.03, .26, .15), W); b.trim_style(g, "leather"); for i in 3: b._box(J + Vector3(s * .05, -.06 + i * .08, 0), Vector3(.006, .012, .154), W)
			"webs": b.style_slot(g, S.m, "#2f7f8a"); for i in 3: var a := b.finger(s, i); var c := b.finger(s, i + 1); Tailor.face2(b, [a.at, c.at, c.at + Vector3(0, -c.len * .62, 0), a.at + Vector3(0, -a.len * .62, 0)], [a.bone, a.bone, 1.0])
			"strings": b.region(g, "laces", "cotton", g.get("c2", "#efe8cf")); for i in 5: var d := b.finger(s, i); Wear.tube(b, [d.at + Vector3(s * d.rx, -d.len * .7, 0), at.call(.35, (i - 2) * .3, .06), at.call(.95, (i - 2) * .25, .012)], [.0018], [[d.bone, H, .8], aw.call(.35), aw.call(.95)], 3)
			"jointbands": b.trim_style(g, "brass"); for i in 5: var d := b.finger(s, i); b._ball(d.at + Vector3(0, -d.len * .5, 0), d.rz * 1.25, d.bone, Vector3(1, .7, 1))
			"needles": for i in 5: var d := b.finger(s, i); Tailor.cone(b, d.at + Vector3(0, -d.len * .9, 0), Vector3(0, -1, 0), .11 + .02 * (i % 3), d.rz * .55, [d.bone + 1, H, 1.0]); b._ball(d.at + Vector3(0, -d.len * .9, 0), d.rz * 1.05, d.bone + 1, Vector3(1, .8, 1))
			"hooks": b.region(g, "hardware", "porcelain", "#1c1a20"); for i in 5: var d := b.finger(s, i); Tailor.tusk(b, d.at + Vector3(0, -d.len * .85, 0), Vector3(s * .3, -1, 0), Vector3(-s * 1.4, -.5, 0), .075, d.rz * .75, [d.bone + 1, H, 1.0])
			"bones":
				b.region(g, "hardware", "porcelain", "#efe8cf")
				for i in 5:
					var d := b.finger(s, i); for q: float in [.22, .72]: b._box(d.at + Vector3(s * d.rx, -d.len * q, 0), Vector3(.005, d.len * .32, d.rz * .9), [d.bone + (1 if q > .5 else 0), H, 1.0])
					if i < 4: Wear.tube(b, [J + Vector3(s * d.th * 1.2, -.012, (i - 1.5) * .008), d.at + Vector3(s * d.rx, .008, 0)], [.0055], [W], 4)
					else: for q in [-1, 1]: Wear.tube(b, [at.call(.04, q * .35, .009), at.call(.4, q * .6, .009), at.call(.76, q * .35, .009)], [.008, .006, .009], [aw.call(.05), aw.call(.4), aw.call(.76)], 4)
			"tassel": b.trim_style(g, "leather"); for i in 7: Wear.tube(b, [at.call(top - .03, PI * 1.5 + (i - 3) * .12, gap), at.call(top - .03, PI * 1.5 + (i - 3) * .16, gap + .03) - Vector3(0, .06, 0), at.call(top - .03, PI * 1.5 + (i - 3) * .16, gap + .025) - Vector3(0, .14, 0)], [.004, .003], [aw.call(top)], 3)
			"stitch": b.trim_style(g, "leather"); for h: float in [.3, .6]: b.loft([ar.call(h * top + .012, gp.call(h * top) + .003, 0, 8), ar.call(h * top - .012, gp.call(h * top) + .003, .1, 8)], 2.0)
			"wraps":
				b.region(g, "laces", S.m, g.get("c2", "#d8c890"))
				for i in 6:
					var h := .02 + i * .085; b.loft([ar.call(h + .06, .008 + .005 * (i % 2), 0), ar.call(h - .02, .014, .1)], 2.0, true, 0, 0.0)
					if i == 5: for q: float in [.03, .058, .08]: b.loft([b.limb_ring(J, J.y - q * d0.q + .012, Vector2(d0.th * 1.3, d0.w * 1.12), 0, W, 0, 6), b.limb_ring(J, J.y - q * d0.q - .012, Vector2(d0.th * 1.36, d0.w * 1.14), 0, W, .1, 6)], 2.0)
			"tailend": Wear.tube(b, [at.call(.3, PI * 1.5, .012), at.call(.2, PI * 1.5, .04), at.call(.02, PI * 1.5, .045)], [.009, .008, .006], [aw.call(.3)], 3)
			"splints": b.region(g, "hardware", "wood", "#a88050"); for a: float in [0.0, 1.6, 3.1, 4.7]: Wear.tube(b, [at.call(.02, a, .018), at.call(.55, a, .02)], [.007], [aw.call(.02), aw.call(.55)], 4)
			"bow": b.trim_style(g, "silk"); var c: Vector3 = at.call(.1, 0, .02); for q in [-1, 1]: Tailor.face2(b, [c, c + Vector3(s * .006, .018, q * .036), c + Vector3(s * .006, -.016, q * .036), c], aw.call(.1))
			"lamp": Wear.tube(b, [J + Vector3(-s * d0.th * .8, -.05 * d0.q, 0), J + Vector3(-s * (d0.th + .016), -.05 * d0.q, 0)], [.026, .024], [W], 8); b.region(g, "lamp", "lantern", "#ffd890"); b._ball(J + Vector3(-s * (d0.th + .016), -.05 * d0.q, 0), .02, H, Vector3(.45, 1, 1))
			"cable": b.region(g, "laces", "rubber", "#1c1a20"); Wear.tube(b, [J + Vector3(-s * d0.th, -.03, .03), at.call(.2, PI * 1.6, .02), at.call(.45, PI * 1.9, .02), at.call(top, PI * 1.6, .016)], [.005], [W, aw.call(.2), aw.call(.45), aw.call(top)], 4)
			"chains": for i in 4: var d := b.finger(s, i); Wear.tube(b, [d.at + Vector3(s * d.rx, -d.len * .2, 0), J + Vector3(s * (d.th * 1.3 + .006), -.045 * d.q, (i - 1.5) * .014), at.call(.08, (i - 1.5) * .3, .014)], [.0028], [[d.bone, H, 1.0], W, aw.call(.08)], 3)
			"ringsall": b.trim_style(g, "brass"); for i in 5: var d := b.finger(s, i); b.loft([b.limb_ring(d.at, d.at.y - d.len * .16, Vector2(d.rx * 1.25, d.rz * 1.25), 0, [d.bone, d.bone, 1.0], 0, 6), b.limb_ring(d.at, d.at.y - d.len * .28, Vector2(d.rx * 1.25, d.rz * 1.25), 0, [d.bone, d.bone, 1.0], .1, 6)], 1.0)
static func _plank(b: BodyBuilder, c: Vector3, Z: Array, hw: Callable, W: Array) -> void:
	var R := []
	for dy: float in [.011, -.011]:
		var P := []; for z: float in Z: P.append(c + Vector3(-hw.call(z) * 1.2, dy, z))
		Z.reverse(); for z: float in Z: P.append(c + Vector3(hw.call(z) * 1.2, dy, z))
		Z.reverse(); P.reverse(); R.append(b.ring(P, W, dy))
	b.loft(R, 1.0, true, 3, 0.0)
