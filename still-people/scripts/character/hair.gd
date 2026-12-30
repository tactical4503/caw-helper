class_name Hair
## Hair is grown, not chosen from a drawer: a cap that follows the skull, then strands, rows, sheets, tails and shapes rooted in it.
## Hats and hoods flatten what would go through them; the recipe keeps the rest.
## cap = [front line, side line, back line, height on top, height at the sides]  (lines are heights on the skull: 1 crown, .54 ear, 0 chin)
const C := [.84, .55, .3]
const D := {
	shaved = {n_ = "Shaved sides", fade = .3, cap = [.84, .8, .74, .012, .006]}, caesar = {n_ = "Cropped fringe", cap = [.8, .56, .3, .014, .008], x = [["fringe", .75, .74]]}, crewcut = {n_ = "Crew cut", fade = .32, cap = [.84, .76, .66, .024, .008]}, fade = {n_ = "Skin fade", fade = .44, cap = [.84, .82, .78, .02, .012]}, tonsure = {n_ = "Tonsure", cap = [.7, .55, .3, .02, .02], hole = .88}, horseshoe_h = {n_ = "Bald on top", cap = [.6, .54, .3, .02, .022], hole = .72}, combover = {n_ = "Combover", cap = [.62, .55, .3, .012, .016], hole = .8, x = [["comb"]]}, widow = {n_ = "Widow's peak", cap = [.86, .6, .3, .01, .008], peak = .12},
	flattop = {n_ = "Flat top", fade = .4, cap = [.84, .74, .66, .01, .008], x = [["box", .09, 1.0]]}, boxfade = {n_ = "Tall box", fade = .4, cap = [.84, .74, .66, .01, .008], x = [["box", .2, 1.12]]}, wedge_h = {n_ = "Slanted box", fade = .4, cap = [.84, .74, .66, .01, .008], x = [["box", .12, 1.05, .09]]}, bigafro = {n_ = "Round afro", cap = [.84, .55, .26, .03, .03], x = [["round", .235, 1.95]]}, afrotaper = {n_ = "Shaped afro", fade = .36, cap = [.84, .74, .64, .03, .01], x = [["round", .205, 1.45]]}, puffs = {n_ = "Two puffs", cap = [.84, .55, .3, .008, .008], x = [["puff", .84, 1.25, .085], ["puff", .84, -1.25, .085]]}, puff1 = {n_ = "One high puff", cap = [.84, .55, .3, .008, .008], x = [["puff", .97, PI, .11]]}, frohawk = {n_ = "Curly mohawk", fade = .3, cap = [.84, .84, .8, .01, .006], x = [["ridge", .06]]},
	twists = {n_ = "Short twists", fade = .34, cap = [.84, .7, .6, .014, .008], x = [["strands", 30, .055, .011, .15, "top"]]}, sponge = {n_ = "Coils", cap = [.84, .58, .36, .016, .012], x = [["strands", 34, .035, .012, .0, "all"]]}, locs = {n_ = "Short locs", cap = [.84, .56, .34, .014, .012], x = [["strands", 30, .13, .012, .75, "all"]]}, locs_long = {n_ = "Long locs", cap = [.84, .56, .3, .014, .012], x = [["strands", 28, .44, .013, .95, "hang"]]}, locs_free = {n_ = "Freeform locs", cap = [.84, .56, .3, .03, .022], bump = .012, x = [["strands", 26, .2, .021, .5, "all", 1.2]]}, locs_thick = {n_ = "Thick locs", cap = [.84, .56, .3, .02, .016], x = [["strands", 15, .38, .026, .9, "hang"]]}, locs_thin = {n_ = "Fine locs", cap = [.84, .56, .3, .012, .01], x = [["strands", 40, .34, .0075, .95, "hang"]]}, locs_side = {n_ = "Locs to one side", fade = .36, cap = [.84, .7, .6, .014, .008], x = [["strands", 24, .27, .014, .8, "left"]]}, locs_tied = {n_ = "Locs tied back", cap = [.84, .55, .3, .018, .012], x = [["rows", 9, 0.0], ["bunch", .62, 12, .3, .014]]}, locs_up = {n_ = "Locs piled up", cap = [.84, .55, .3, .012, .01], x = [["rows", 9, 0.0], ["bunch", 1.0, 14, .16, .015, 1]]}, locs_mask = {n_ = "Locs over the face", cap = [.84, .56, .3, .016, .012], x = [["strands", 26, .24, .013, .85, "front"]]},
	cornrows = {n_ = "Cornrows", cap = [.84, .55, .3, .004, .004], x = [["rows", 9, .12]]}, cornrows_long = {n_ = "Long cornrows", cap = [.84, .55, .3, .004, .004], x = [["rows", 7, .42]]}, zigrows = {n_ = "Swept cornrows", cap = [.84, .55, .3, .004, .004], x = [["rows", 8, .2, .5]]}, boxbraids = {n_ = "Box braids", cap = [.84, .56, .3, .01, .008], x = [["strands", 32, .42, .01, 1.0, "hang", 0.0, true]]}, braid1 = {n_ = "One braid", cap = [.84, .55, .3, .012, .01], x = [["braid", .5, PI, .46, .03]]}, braid2 = {n_ = "Two braids", cap = [.84, .55, .3, .012, .01], x = [["braid", .5, 2.0, .36, .024], ["braid", .5, -2.0, .36, .024]]}, crownbraid = {n_ = "Braided crown", cap = [.84, .55, .3, .014, .012], x = [["crown", .8, .022]]}, loops = {n_ = "Looped braids", cap = [.84, .55, .3, .012, .01], x = [["loop", 1.45], ["loop", -1.45]]},
	pigtails = {n_ = "Pigtails", cap = [.84, .55, .3, .012, .012], x = [["tail", .78, 1.7, .26, .036], ["tail", .78, -1.7, .26, .036]]}, highpony = {n_ = "High ponytail", cap = [.84, .55, .3, .012, .01], x = [["tail", .97, PI, .42, .042]]}, sidepony = {n_ = "Side ponytail", cap = [.84, .55, .3, .02, .016], x = [["tail", .8, 1.9, .34, .044], ["fringe", .8, .7, .4]]}, buns2 = {n_ = "Two buns", cap = [.84, .55, .3, .012, .01], x = [["puff", .92, 1.5, .05], ["puff", .92, -1.5, .05]]}, topknot = {n_ = "Topknot", fade = .34, cap = [.84, .74, .64, .014, .008], x = [["puff", 1.0, 0.0, .04], ["tail", 1.0, PI, .1, .018]]}, beehive = {n_ = "Beehive", cap = [.84, .55, .3, .05, .016], x = [["hive", .2]]}, victory = {n_ = "Victory rolls", cap = [.84, .55, .28, .016, .014], x = [["roll", .9, .55], ["roll", .9, -.55], ["sheet", -.13, 1.4, .04, 0.0, .03]]}, quiff = {n_ = "Quiff", fade = .34, cap = [.84, .7, .6, .018, .008], x = [["quiff", .07]]}, pompadour = {n_ = "Pompadour", cap = [.84, .55, .3, .02, .012], x = [["quiff", .11]]}, ducktail = {n_ = "Ducktail", cap = [.84, .55, .22, .024, .018], x = [["quiff", .05], ["tail", .4, PI, .06, .03]]},
	straight = {n_ = "Long and straight", cap = [.84, .55, .3, .016, .014], x = [["sheet", -.42, 1.15, .0, 0.0, 0.0]]}, hime = {n_ = "Straight with a fringe", cap = [.84, .55, .3, .018, .016], x = [["sheet", -.38, 1.0, .0, 0.0, 0.0], ["fringe", .85, .68]]}, wavy = {n_ = "Long waves", cap = [.84, .55, .3, .026, .024], x = [["sheet", -.34, 1.15, .05, .02, 0.0]]}, bigcurls = {n_ = "Big curls", cap = [.84, .55, .3, .06, .05], bump = .02, x = [["strands", 22, .24, .03, .8, "hang", 1.6]]}, ringlets = {n_ = "Ringlets", cap = [.84, .55, .3, .02, .016], x = [["strands", 20, .26, .018, .95, "hang", 3.0], ["fringe", .7, .74]]}, page = {n_ = "Page boy", cap = [.84, .55, .3, .022, .022], x = [["sheet", -.1, 1.05, .03, 0.0, -.05], ["fringe", .9, .69]]}, bowl = {n_ = "Bowl cut", fade = .3, cap = [.7, .62, .6, .024, .03]}, shag = {n_ = "Shag", cap = [.84, .55, .3, .034, .028], x = [["blades", 26, .12, "all"], ["fringe", .7, .72]]}, mullet = {n_ = "Mullet", cap = [.84, .58, .3, .03, .008], x = [["blades", 12, .2, "back"], ["sheet", -.22, 2.0, .02, 0.0, 0.0]]}, mess = {n_ = "Slept on", cap = [.84, .55, .3, .02, .016], bump = .008, x = [["blades", 22, .09, "wild"]]}, sidesweep = {n_ = "Swept across", fade = .34, cap = [.84, .7, .55, .02, .008], x = [["sweep", 1.0]]}, wetlook = {n_ = "Wet through", cap = [.84, .55, .3, .006, .006], x = [["strands", 22, .16, .008, 1.0, "front"]]}, halfshave = {n_ = "Half shaved", fade = .3, cap = [.84, .56, .3, .02, .02], half = true, x = [["halfsheet", -.24]]}, undercut_l = {n_ = "Long undercut", fade = .34, cap = [.84, .78, .72, .016, .01], x = [["sheet", -.2, 1.7, .02, 0.0, 0.0], ["sweep", 1.0]]},
	liberty = {n_ = "Liberty spikes", fade = .3, cap = [.84, .84, .8, .006, .004], x = [["fan", 7, .26, .034]]}, hawkwide = {n_ = "Fan mohawk", fade = .3, cap = [.84, .84, .8, .006, .004], x = [["crest", .2]]}, trihawk = {n_ = "Three mohawks", fade = .3, cap = [.84, .84, .8, .004, .004], x = [["crest", .1], ["crest", .07, .7], ["crest", .07, -.7]]}, porcupine = {n_ = "Quills", cap = [.84, .55, .3, .012, .01], x = [["quills", 44, .17, .012]]}, hornhair = {n_ = "Hair set in horns", cap = [.84, .55, .3, .014, .012], x = [["horns", .2, .05]]}, antenna = {n_ = "Wired stalks", cap = [.84, .55, .3, .01, .008], x = [["stalks", 5]]}, topiary = {n_ = "Topiary", cap = [.84, .55, .3, .012, .01], x = [["puff", 1.0, 0.0, .05], ["stack", 3]]}, plume = {n_ = "Plumes", cap = [.84, .55, .3, .012, .01], x = [["plume", 9, .26]]},
	flame = {n_ = "Burning", cap = [.84, .55, .3, .02, .014], x = [["flame", 20, .2]], m = "embers"}, tentacle = {n_ = "Tendrils", cap = [.84, .55, .3, .014, .012], x = [["tendrils", 16, .3]]}, floating = {n_ = "Under water", cap = [.84, .55, .3, .018, .014], x = [["drift", 22, .3]]}, bladehalo = {n_ = "Halo of blades", cap = [.84, .55, .3, .014, .01], x = [["halo", 17, .2]]}, smokehair = {n_ = "Smoke", cap = [.84, .55, .3, .06, .04], bump = .02, x = [["puff", 1.0, PI, .1], ["tail", .97, PI, .3, .06]], m = "smoke"}, antlers = {n_ = "Branches", cap = [.84, .55, .3, .012, .01], x = [["branch", 1], ["branch", -1]], m = "barked"}, tape = {n_ = "Video tape", cap = [.84, .55, .3, .014, .012], x = [["ribbons", 20, .34]], m = "shine"}}
static func ids() -> Array: return D.keys()
static func name_of(id: String) -> String: return D[id].n_ if D.has(id) else (BEARDS[id].n_ if BEARDS.has(id) else (TACHES[id].n_ if TACHES.has(id) else ""))
static func grow(b: BodyBuilder, id: String, p: Dictionary, squash: bool, under_mask: bool) -> void:
	var S: Dictionary = D[id]; var o: Vector3 = b.head_c; var HW := [BodyBuilder.HEAD, BodyBuilder.HEAD, 1.0]; var vk = 1 + .7 * p.get("fit", 0.0); var mat: String = S.get("m", "hair"); var c1: Color = Color(p.get("c1", b.r.hair_c)); var lk: float = 1 + .8 * p.get("len", 0.0); var tk: float = 1 + .6 * p.get("width", 0.0); var dn: float = 1 + .5 * p.get("dense", 0.0); var cu: float = p.get("curl", 0.0)
	var main := func() -> void: b.style(p.get("mat", mat), c1, p.get("c2", null)); b.dress(p)
	var streak := func(i: int) -> void:
		if p.has("c2") and i % 3 == 1: b.style(p.get("mat", mat), p.c2); b.dress(p)
		else: main.call()
	main.call()
	if not under_mask:
		if S.has("fade"): b._s.c1 = Color(c1, .5); _cap(b, [.84, .55, S.fade, .0035, .0035], 0, 0, 0, false); main.call()
		var q: Array = S.cap.duplicate(); q[3] = minf(q[3] * vk, .009) if squash else q[3] * vk; q[4] = minf(q[4] * vk, .009) if squash else q[4] * vk; _cap(b, q, 0.0 if squash else S.get("bump", 0.0) * vk, S.get("hole", 0.0), S.get("peak", 0.0), S.get("half", false))
	for x: Array in S.get("x", []):
		main.call(); var k: String = x[0]; if (squash or under_mask) and not k in ["strands", "sheet", "tail", "braid", "rows", "halfsheet", "bunch", "loop"]: continue
		if (squash or under_mask) and k in ["tail", "braid", "bunch"] and x[1] > .75: continue
		if under_mask and k in ["rows", "loop"]: continue
		match k:
			"fringe": var w: float = x[1]; var lo: float = x[2] - .06 * p.get("len", 0.0); var sk: float = x[3] if x.size() > 3 else 0.0; b.patch(func(u: float, v: float) -> Vector3: var a := lerpf(-w, w, u); return o + b.head(lerpf(.88, lo + sk * .12 * (u - .5) * 2 - .012 * (int(u * 8 + .5) % 2), v), a, .016 + .006 * sin(v * PI)), 8, 3, func(_u: float, _v: float) -> Array: return HW, true, Vector2(2, .6))
			"round":
				var R := []; var rad: float = x[1] * (1 + .5 * p.get("fit", 0.0)) * (1 + .3 * p.get("len", 0.0))
				for i in 7:
					var P := []
					for j in 14:
						var a := b.ang(j, 14); var d := absf(wrapf(a, -PI, PI)); var t: float = .12 + (x[2] * lerpf(.56, 1.0, smoothstep(.5, 1.25, d)) - .12) * minf(i / 5.0, 1.0); var r := rad * (1 + .035 * (1 if (i + j) % 2 else -1)) * (1.0 if i < 5 else lerpf(.86, .97, float(d > 1.2))); var q := Vector3(sin(a) * sin(t), cos(t), -cos(a) * sin(t)) * r + Vector3(0, .02, .02)
						if i == 6: q = b.head(.9 if d < .9 else .6, a, .012)
						P.append(o + q)
					R.append(b.ring(P, HW, i * .3))
				b.loft(R, 5.0, true, 1, .2)
			"comb": for i in 7: Wear.tube(b, [o + b.head(.6, 1.35, .014) + Vector3(0, i * .004, -.06 + i * .022), o + b.head(.93, .9, .01) + Vector3(0, .004, -.05 + i * .02), o + b.head(1.0, 0, .008) * Vector3(0, 1, 0) + Vector3(0, 0, -.055 + i * .02), o + b.head(.78, -1.35, .008) + Vector3(0, 0, -.05 + i * .02)], [.008 * tk, .009 * tk, .008 * tk, .003], [HW], 3)
			"box":
				var h: float = x[1] * lk; var sl: float = x[3] if x.size() > 3 else 0.0; var R := []; for i in 4: var f := i / 3.0; var P := []; for j in 12: var a := b.ang(j); var q := b.head(.8, a, .012); var s := lerpf(1.0, x[2], 1 - f); var c := 1 / maxf(absf(sin(a)), absf(cos(a))); P.append(o + Vector3(q.x * s * lerpf(1, c, .35), lerpf(b.head(1, 0).y + h + sl * sin(a), q.y, f), q.z * s * lerpf(1, c, .35))); if j == 11: R.append(b.ring(P, HW, f))
				b.loft(R, 4.0, true, 1, .15)
			"puff": var c: Vector3 = o + b.head(x[1], x[2], x[3] * .75 * vk); _lump(b, c, x[3] * vk, HW)
			"stack": for i in int(x[1]): _lump(b, o + b.head(1, 0) * Vector3(0, 1, 0) + Vector3(0, .05 + i * .075, 0) * lk, .055 - i * .011, HW)
			"ridge": for i in 6: var a := lerpf(.75, PI + .35, i / 5.0); _lump(b, o + Vector3(0, .03 + sin(a) * .115, -cos(a) * .105) * b.hsv, x[1] * vk * (.8 + .3 * sin(i / 5.0 * PI)), HW)
			"strands":
				var n := int(x[1] * dn); var L: float = x[2] * lk; var rad: float = x[3] * tk; var dr: float = x[4]; var zone: String = x[5]; var curl: float = (x[6] if x.size() > 6 else 0.0) + cu * 2; var plait: bool = x.size() > 7
				for i in n:
					var f := (i + .5) / n; var a := fmod(i * 2.39996, TAU); var v := lerpf(.97, .52, sqrt(f)); match zone:
						"top": v = lerpf(1.0, .8, sqrt(f))
						"hang": a = lerpf(1.0, TAU - 1.0, fmod(i * .618034, 1.0)); v = lerpf(.92, .5, f)
						"left": a = lerpf(-2.6, -.3, fmod(i * .618034, 1.0)) if i % 4 else lerpf(-.3, .8, fmod(i * .37, 1.0)); v = lerpf(.97, .74, f)
						"front": a = lerpf(-1.9, 1.9, fmod(i * .618034, 1.0)); v = lerpf(.92, .8, f)
					if (squash or under_mask) and (zone == "top" or absf(wrapf(a, -PI, PI)) < 1.0): continue
					if squash or under_mask: v = minf(v, .62)
					streak.call(i); strand(b, v, a, L * (.82 + .36 * fmod(i * .37, 1.0)), rad, dr, curl, plait, i, zone == "front")
					if p.has("reg") and p.reg.has("strand") and b.V.size() > 0: b.region(p, "strand", "brass", "#a8803a"); b._ball(_tip, rad * 1.5, BodyBuilder.CHEST if _tip.y < o.y - .16 else BodyBuilder.HEAD)
			"rows":
				var n := int(x[1]); var tail: float = x[2] * lk; var sw: float = (x[3] if x.size() > 3 else 0.0) + cu
				for i in n:
					var u := lerpf(-1, 1, i / float(n - 1)); var P := []; streak.call(i)
					for j in 7: var f := j / 6.0; var th := u * 1.25 + sw * sin(f * PI) * .5; var q := Vector3(sin(th) * .094, .02 + cos(th) * .112 * sin(clampf(f * 1.12, 0, 1) * PI * .5 + .5), lerpf(-.092, .1, f) * lerpf(1, .7, absf(u))); var g := Vector3(q.x / .094, (q.y - .01) / .118, q.z / .112); q = Vector3(q.x, q.y - .01, q.z) / maxf(g.length(), .5) + Vector3(0, .012, 0); P.append(o + q * b.hsv * 1.03)
					Wear.tube(b, P, [.011 * tk, .013 * tk], [HW], 4)
					if tail > 0: strand(b, .4, PI - u * 1.1, tail, .011 * tk, 1.0, 0.0, true, i)
			"braid": _plait(b, x[1], x[2], x[3] * lk, x[4] * tk)
			"tail": _tail(b, x[1], x[2], x[3] * lk, x[4] * tk * vk, cu, p)
			"crown": var P := []; for i in 22: var a := TAU * i / 22; P.append(o + b.head(x[1] - .1 * -cos(a), a, .018) + Vector3(0, .007 * (1 if i % 2 else -1), 0)); if i == 21: Wear.tube(b, P, [x[2] * tk, x[2] * tk * 1.3], [HW], 5, true)
			"loop": var c: Vector3 = o + b.head(.5, x[1], .02); var s := signf(x[1]); Wear.tube(b, [c + Vector3(0, .02, .02), c + Vector3(s * .035, -.05, .03), c + Vector3(s * .04, -.12, .03), c + Vector3(s * .02, -.16, .01), c + Vector3(s * .0, -.1, -.0), c + Vector3(0, .02, .0)], [.013 * tk, .017 * tk], [HW], 4)
			"hive": for i in 5: var f := i / 4.0; _lump(b, o + Vector3(0, .11 + f * x[1] * lk, .03 + .02 * f), (.095 - .055 * f * f) * vk, HW)
			"roll": var c: Vector3 = o + b.head(x[1], x[2], .035); var P := []; for i in 11: var a := i * .75; var r := .05 * (1 - i * .075); P.append(c + Vector3(signf(x[2]) * .03 + cos(a) * r, sin(a) * r, .0 - .02 * sin(i * .3))); if i == 10: Wear.tube(b, P, [.022, .024, .022, .02], [HW], 5)
			"quiff": for i in 5: var u := i / 4.0; var P := []; for j in 5: var f := j / 4.0; P.append(o + Vector3(lerpf(-.062, .062, u), .1 + x[1] * lk * sin(f * PI * .85) * 1.0 + .012 * sin(u * PI), lerpf(.02, -.125, f) + .03 * sin(f * PI)) * b.hsv); if j == 4: Wear.tube(b, P, [.02, .03 * vk, .034 * vk, .028 * vk, .012], [HW], 5)
			"sheet": var y1: float = x[1] * lk; var a0: float = x[2]; b.patch(func(u: float, v: float) -> Vector3: var a := lerpf(a0, TAU - a0, 1 - u); var q := b.head(.52, a, .016 * vk + .012 * v); var w: float = 1 + (x[3] + .1 * maxf(p.get("volume", 0.0), -.5)) * 2 * v + x[4] * sin(v * 14 + a * 3); var tuck: float = 1 + x[5] * v * v * 6; return o + Vector3(q.x * w * tuck, lerpf(q.y, y1 * b.hs, v) + .01 * (int(u * 12 + .5) % 2) * v, q.z * w * tuck + .012 * v), 12, 5, func(_u: float, v: float) -> Array: return [BodyBuilder.HEAD, BodyBuilder.CHEST, 1.0 - .6 * maxf(v * absf(y1) / .36 - .4, 0)], true, Vector2(3, 1))
			"halfsheet": b.patch(func(u: float, v: float) -> Vector3: var a := lerpf(.35, PI + .3, 1 - u); var q := b.head(lerpf(.8, .5, minf(v * 3, 1)), a, .024); return o + Vector3(q.x * (1 + .08 * v), lerpf(q.y, x[1] * lk * b.hs, maxf(v - .25, 0) / .75), q.z), 8, 6, func(_u: float, v: float) -> Array: return [BodyBuilder.HEAD, BodyBuilder.CHEST, 1.0 - .4 * maxf(v - .5, 0)], true, Vector2(2, 1))
			"sweep": for i in 6: var P := []; for j in 5: var f := j / 4.0; P.append(o + b.head(lerpf(.92, .62, f * f), lerpf(.75, -1.15, f) + (i - 2.5) * .02, .018 + .02 * sin(f * PI)) + Vector3(0, 0, (i - 1) * .03 * (1 - f * .5))); if j == 4: streak.call(i); Wear.tube(b, P, [.014, .021 * tk, .02 * tk, .014, .003], [HW], 4)
			"fan": for i in int(x[1]): var a := lerpf(.8, PI + .35, i / float(int(x[1]) - 1)); var c := Vector3(0, .02 + sin(a) * .1, -cos(a) * .1) * b.hsv; streak.call(i); Tailor.cone(b, o + c * .92, c + Vector3(0, .03, 0), x[2] * lk, x[3] * tk, HW)
			"crest": var tilt: float = x[2] if x.size() > 2 else 0.0; for i in 13: var a := lerpf(.72, PI + .5, i / 12.0); var c := Vector3(sin(tilt) * .07, .01 + sin(a) * .115 * cos(tilt), -cos(a) * .108) * b.hsv; streak.call(i); Tailor.feather(b, o + c * .93, (c + Vector3(sin(tilt) * .03, .03, 0)).normalized(), x[1] * lk * (.75 + .35 * sin(clampf(a, 0, PI))), .034 * tk, Vector3(1, 0, 0), HW)
			"quills": for i in int(x[1] * dn): var a := fmod(i * 2.39996, TAU); var v := lerpf(.98, .5, sqrt((i + .5) / (x[1] * dn))); if absf(wrapf(a, -PI, PI)) > .7 or v > .84: var c := b.head(v, a); streak.call(i); Tailor.cone(b, o + c * .96, c.normalized() + Vector3(0, .25, .25), x[2] * lk, x[3] * tk, HW)
			"horns": for s in [-1, 1]: Tailor.tusk(b, o + b.head(.86, s * 1.0, .0), Vector3(s, .55, 0), Vector3(-s * .6, 1.3, -.7), x[1] * lk * 1.3, x[2] * tk, HW, 7)
			"stalks": for i in int(x[1] * dn): var a = TAU * i / x[1]; var c := b.head(.9, a); var d := (c + Vector3(0, .12, 0)).normalized(); streak.call(i); Wear.tube(b, [o + c * .95, o + c + d * .1 * lk, o + c + d * .2 * lk + Vector3(.02 * sin(i), .03, 0)], [.006 * tk], [HW], 4); _lump(b, o + c + d * .2 * lk + Vector3(.02 * sin(i), .03, 0), .024 * vk, HW)
			"plume": for i in int(x[1] * dn): var a := lerpf(-1.3, 1.3, i / (x[1] * dn - 1)); streak.call(i); Tailor.feather(b, o + b.head(.93, 0, 0) * Vector3(1, 1, -.3) + Vector3(sin(a) * .05, 0, 0), Vector3(sin(a) * .8, 1.0, .5 - .3 * cos(a)).normalized(), x[2] * lk * (.8 + .4 * cos(a)), .04 * tk, Vector3(0, .3, 1), HW)
			"halo": for i in int(x[1]): var a := lerpf(-1.9, 1.9, i / (x[1] - 1.0)); streak.call(i); var c := Vector3(sin(a) * .09, cos(a) * .11 + .01, .04) * b.hsv; Tailor.feather(b, o + c, Vector3(sin(a), cos(a), .12).normalized(), x[2] * lk, .016 * tk, Vector3(0, 0, 1), HW)
			"flame": for i in int(x[1] * dn): var a := fmod(i * 2.39996, TAU); var c := b.head(lerpf(1.0, .6, sqrt(i / (x[1] * dn))), a); streak.call(i); Tailor.feather(b, o + c * .95, (c.normalized() * .6 + Vector3(.18 * sin(i * 1.7), 1.0, .3)).normalized(), x[2] * lk * (.6 + .7 * fmod(i * .37, 1.0)), .034 * tk, Vector3(sin(a), 0, cos(a)), HW)
			"tendrils": for i in int(x[1] * dn): var a := fmod(i * 2.39996, TAU); var c := b.head(lerpf(.98, .58, sqrt((i + .5) / (x[1] * dn))), a); if cos(a) <= .75 or c.y >= .09: streak.call(i); _coil(b, o + c * .95, c.normalized() + Vector3(0, .3, .1), x[2] * lk, .016 * tk, 1.6 * (1 if i % 2 else -1) * (1 + cu), HW)
			"drift": for i in int(x[1] * dn): var a := fmod(i * 2.39996, TAU); var c := b.head(lerpf(.98, .55, sqrt((i + .5) / (x[1] * dn))), a); if cos(a) <= .8 or c.y >= .09: streak.call(i); var d := (c.normalized() * .5 + Vector3(.2 * sin(i), .8, .35)).normalized(); var s := d.cross(Vector3.UP).normalized(); Wear.tube(b, [o + c * .95, o + c + d * .1 * lk + s * .02, o + c + d * .2 * lk - s * .03, o + c + d * x[2] * lk + s * .02], [.018 * tk, .02 * tk, .014 * tk, .003], [HW], 3)
			"branch": var s: float = x[1]; var q := [[Vector3(s * .05, .1, 0), Vector3(s * .11, .2, .02), Vector3(s * .12, .31, 0), Vector3(s * .17, .4, -.03)], [Vector3(s * .11, .2, .02), Vector3(s * .19, .25, .03), Vector3(s * .24, .33, .02)], [Vector3(s * .12, .31, 0), Vector3(s * .07, .38, -.02), Vector3(s * .06, .45, -.02)], [Vector3(s * .1, .17, .02), Vector3(s * .15, .16, -.05), Vector3(s * .19, .2, -.1)]]; for P: Array in q: Wear.tube(b, P.map(func(v: Vector3) -> Vector3: return o + v * lerpf(1, lk, .5)), [.017 * tk, .013 * tk, .009 * tk, .004], [HW], 4)
			"ribbons": for i in int(x[1] * dn): var a := lerpf(.9, TAU - .9, fmod(i * .618034, 1.0)); streak.call(i); var c := b.head(lerpf(.95, .55, i / (x[1] * dn)), a, .01); var L: float = x[2] * lk * (.7 + .5 * fmod(i * .37, 1.0)); b.patch(func(u: float, v: float) -> Vector3: var out := Vector3(sin(a), 0, -cos(a)); return o + c + out * (.03 * sin(v * 9 + i) + .05 * v) + Vector3(cos(a), 0, sin(a)) * (u - .5) * .022 * tk + Vector3(0, -L * v, 0), 1, 5, func(_u: float, v: float) -> Array: return [BodyBuilder.HEAD, BodyBuilder.CHEST, 1 - .5 * v], true, Vector2(.2, 1))
		if k == "bunch":
			var up: bool = x.size() > 5; var root: Vector3 = o + b.head(x[1], PI if not up else 0.0, .03); if up: root = o + Vector3(0, b.head(1, 0).y + .02, .02)
			for i in int(x[2] * dn): var a := i * 2.4; streak.call(i); var d := Vector3(sin(a) * .6, .9, cos(a) * .6) if up else Vector3(sin(a) * .45, -.35 + .3 * cos(a), .7); var L: float = x[3] * lk * (.8 + .4 * fmod(i * .37, 1.0)); Wear.tube(b, [root, root + d * L * .3, root + d * L * .5 + Vector3(0, -L * .2, 0), root + d * L * .55 + Vector3(0, -L * .6, 0)], [x[4] * tk, x[4] * tk, x[4] * tk, x[4] * tk * .5], [HW], 3)
			b.trim_style({c1 = "#2a2024", c2 = p.get("c2", "#8a1f2b")}); _lump(b, root, .03, HW)
		if k == "blades":
			var zone: String = x[3]
			for i in int(x[1] * dn):
				var a := fmod(i * 2.39996, TAU); var v := lerpf(.95, .5, fmod(i * .37, 1.0)); if zone == "back": a = lerpf(2.0, TAU - 2.0, fmod(i * .618, 1.0)); v = lerpf(.6, .38, fmod(i * .37, 1.0))
				if absf(wrapf(a, -PI, PI)) < .85 and v < .8: v = .88
				streak.call(i); var c := b.head(v, a, .008); var out := c.normalized(); var d := (out * .5 + Vector3(.35 * sin(i * 2.1), .5 * cos(i * 1.3), .2)).normalized() if zone == "wild" else (out * .45 + Vector3(0, -1, 0)).normalized(); Tailor.feather(b, o + c * .97, d, x[2] * lk * (.7 + .5 * fmod(i * .53, 1.0)), .026 * tk, out, HW)
static func _cap(b: BodyBuilder, q: Array, bump: float, hole: float, peak: float, half: bool) -> void:
	var HW := [BodyBuilder.HEAD, BodyBuilder.HEAD, 1.0]; var R := []; var steps := [0.0, .3, .6, .85, 1.0]
	for f: float in steps:
		var P := []; for i in 12:
			var a := b.ang(i); var d := absf(wrapf(a, -PI, PI)); var lo := lerpf(q[0], q[1], smoothstep(.55, 1.25, d)) if d < 1.3 else lerpf(q[1], q[2], smoothstep(1.3, 2.1, d)); if peak > 0 and i in [1, 11]: lo += peak
			if half and sin(a) < -.1: lo = .9
			var v := lerpf(1.0 if hole == 0 else maxf(hole, lo + .02), lo, f); var vol := lerpf(q[3], q[4], smoothstep(.86, .66, v)) * (1.0 if f < .9 else .35); P.append(b.head_c + b.head(v, a, vol + bump * (1 if (i + int(f * 10)) % 2 else 0)) + Vector3(0, vol * (1 - f) * .8, 0))
		R.append(b.ring(P, HW, f))
	b.loft(R, 3.0, true, 1 if hole == 0 else 0, .3)
static func _lump(b: BodyBuilder, c: Vector3, rad: float, W: Array) -> void:
	var R := []; for i in 5: var t := PI * (i + .2) / 4.4; var P := []; for j in 8: var a := b.ang(j, 8); var r := rad * (1.0 + .1 * (1 if (i + j) % 2 else -1)); P.append(c + Vector3(sin(a) * sin(t), cos(t), -cos(a) * sin(t)) * r); if j == 7: R.append(b.ring(P, W, i * .3))
	b.loft(R, 2.0, true, 3, .5)
## keep a point outside the head, the neck and the shoulders
static func _clear(b: BodyBuilder, P: Vector3, r: float) -> Vector3:
	var q: Vector3 = (P - b.head_c) / b.hsv; var e := 1.0
	if q.y > .0: e = sqrt(maxf(1 - pow(q.y / .15, 2), 0.0))
	var rx := (.104 if q.y > -.09 else .085) * e + r; var rz := (.122 if q.y > -.09 else .1) * e + r; var sy: float = b.ty(.93); if P.y < sy: var f := clampf((sy - P.y) / .08, 0, 1); rx = lerpf(rx, .2, f); rz = lerpf(rz, .16 + maxf(b.e_out, b.e_top), f)
	var g := Vector2(q.x / rx, q.z / rz).length(); if g < 1 and g > .001: q.x /= g; q.z /= g
	return b.head_c + q * b.hsv
static var _tip := Vector3.ZERO
static func strand(b: BodyBuilder, v: float, a: float, L: float, rad: float, droop: float, curl: float, plait := false, seed_ := 0, front := false) -> void:
	var c := b.head(v, a, rad * .3); var P := [b.head_c + c]; var d := (c.normalized() + Vector3(0, .35 * (1 - droop), 0)).normalized(); var steps := clampi(int(L / .06), 2, 5 if curl < 1.5 else 7); var W := [[BodyBuilder.HEAD, BodyBuilder.HEAD, 1.0]]; var R := [rad * .9]; var side := d.cross(Vector3.UP).normalized()
	for i in steps:
		d = d.lerp(Vector3(0, -1, 0), droop * (.5 if i == 0 else .75)).normalized(); var q: Vector3 = P[-1] + d * L / steps + side * curl * .016 * (1 if (i + seed_) % 2 else -1); q = _clear(b, q, rad * (.8 if not front or i > 0 else .4)); P.append(q); R.append(rad * ((1.25 if i % 2 else .85) if plait else 1.0) * (1.0 if i < steps - 1 else .45)); W.append([BodyBuilder.HEAD, BodyBuilder.CHEST, clampf(1.0 - (b.head_c.y - .1 - q.y) * 2.2, .35, 1.0)])
	_tip = P[-1]; Wear.tube(b, P, R, W, 3 if rad < .02 else 5)
static func _plait(b: BodyBuilder, v: float, a: float, L: float, rad: float) -> void:
	var n := int(L / .035) + 2; var P := []; var W := []; var R := []; var c := b.head_c + b.head(v, a, rad * .8)
	for i in n: var f := i / float(n - 1); var q := _clear(b, c + Vector3(sin(a) * .03 * f, -L * f, .02 * f), rad); P.append(q); R.append(rad * (1.25 if i % 2 else .8) * (1 - .35 * f)); W.append([BodyBuilder.HEAD, BodyBuilder.CHEST, clampf(1.0 - (b.head_c.y - .1 - q.y) * 2.2, .3, 1.0)])
	Wear.tube(b, P, R, W, 5)
static func _tail(b: BodyBuilder, v: float, a: float, L: float, rad: float, curl: float, p: Dictionary) -> void:
	var c := b.head_c + b.head(v, a, .01); var out := (b.head(v, a) * Vector3(1, .6, 1)).normalized(); if v > .9: out = Vector3(0, .8, .6).normalized()
	var P := []; var W := []
	for i in 6: var f := i / 5.0; var q := c + out * (.075 * sin(minf(f * 2.2, 1.2))) + Vector3(0, -L * f * f, 0) + Vector3(cos(a), 0, sin(a)) * curl * .03 * sin(f * 9); P.append(_clear(b, q, rad * .7) if i > 1 else q); W.append([BodyBuilder.HEAD, BodyBuilder.CHEST, clampf(1.0 - (b.head_c.y - .1 - q.y) * 2.2, .3, 1.0)])
	Wear.tube(b, P, [rad * .5, rad, rad * 1.1, rad, rad * .75, rad * .15], W, 6); b.style("cloth", p.get("c2", "#8a1f2b")); _lump(b, c + out * .015, rad * .75, [BodyBuilder.HEAD, BodyBuilder.HEAD, 1.0])
static func _coil(b: BodyBuilder, c: Vector3, d: Vector3, L: float, r: float, bend: float, W: Array) -> void:
	var P := [c]; var R := [r]; d = d.normalized(); var ax := d.cross(Vector3.UP).normalized(); if ax.length() < .5: ax = Vector3.RIGHT
	for i in 7: d = d.rotated(ax, bend * (-.12 if i < 2 else .32)); P.append(P[-1] + d * L / 7); R.append(r * (1 - (i + 1) / 8.0))
	Wear.tube(b, P, R, [W], 4)

# ---- on the face ------------------------------------------------------------------------------------------
## moustaches: a path from under the nose, [across, down] in metres from the middle of the lip, and a thickness for each point. one = right side only
const TACHES := {
	toothbrush = {n_ = "Toothbrush", p = [[.0, .0], [.014, .0]], r = [.011, .011]}, chevron = {n_ = "Chevron", p = [[0, -.003], [.018, .002], [.036, .014]], r = [.012, .013, .006]}, painter = {n_ = "Painter's points", p = [[.003, 0], [.028, .003], [.046, -.012], [.05, -.045]], r = [.005, .006, .003, .0015]}, imperial = {n_ = "Imperial", p = [[.002, 0], [.03, .006], [.055, -.004], [.07, -.028]], r = [.01, .012, .009, .003]}, fu = {n_ = "Long and hanging", p = [[.01, 0], [.032, .008], [.04, .05], [.042, .13]], r = [.004, .005, .004, .002]}, walrus_l = {n_ = "Curtain", p = [[0, .004], [.02, .01], [.038, .03]], r = [.016, .02, .012]}, gap = {n_ = "Split", p = [[.012, 0], [.03, .003], [.04, .008]], r = [.006, .006, .003]}, snail = {n_ = "Snail curls", p = [[.003, 0], [.03, .004], [.052, .004], [.062, -.008], [.054, -.018], [.046, -.01]], r = [.008, .009, .007, .005, .004, .003]}, whisker = {n_ = "Cat whiskers", w = 3}, half_m = {n_ = "Half a moustache", p = [[0, 0], [.022, .002], [.04, .01]], r = [.009, .01, .004], one = true}, broom = {n_ = "Broom", p = [[0, .002], [.045, .002]], r = [.014, .014]}, ribbon_m = {n_ = "Curled ribbon", p = [[.002, 0], [.03, .01], [.055, -.01], [.08, .012], [.1, -.012]], r = [.006, .008, .007, .006, .002]}}
## beards: how far round the jaw, how far it hangs, and what the end does
const BEARDS := {
	stubble_f = {n_ = "Heavy stubble", jaw = [.46, 1.45], thin = .4}, stubble_g = {n_ = "Shadowed chin", jaw = [.3, .5], thin = .5}, sideburns = {n_ = "Sideburns", side = [.62, .36]}, sideburns_l = {n_ = "Sideburns to the jaw", side = [.62, .14]}, soul = {n_ = "Lip patch", tuft = [.0, .024, .009]}, chinball = {n_ = "Chin tuft", tuft = [.03, .05, .016]}, vandyke = {n_ = "Pointed chin", jaw = [.2, .45], end = "point", hang = .06}, spade = {n_ = "Spade", jaw = [.4, 1.35], end = "square", hang = .09}, wizard = {n_ = "To the waist", jaw = [.42, 1.4], end = "point", hang = .42}, roundb = {n_ = "Round and full", jaw = [.44, 1.45], end = "round", hang = .08, vol = .035}, fork = {n_ = "Forked", jaw = [.4, 1.3], end = "fork", hang = .16}, pharaoh = {n_ = "Tied false beard", post = .14}, plaits3 = {n_ = "Three plaits", jaw = [.36, 1.25], end = "round", hang = .02, plaits = 3}, icicle = {n_ = "Icicles", jaw = [.36, 1.2], end = "round", hang = .01, spikes = 9}, squid = {n_ = "Feelers", jaw = [.3, .9], end = "round", hang = .0, feel = 7}, halfb = {n_ = "One side only", jaw = [.42, 1.4], end = "round", hang = .05, half = true}, locs_b = {n_ = "Locs", jaw = [.4, 1.3], end = "round", hang = .01, locs = 11}, curlb = {n_ = "Ringed beard", jaw = [.4, 1.35], end = "square", hang = .16, ribbed = true}, stripes_b = {n_ = "Barbered lines", jaw = [.3, 1.4], thin = .9, bars = true}}
static func face(b: BodyBuilder) -> void:
	var o: Vector3 = b.head_c; var HW := [BodyBuilder.HEAD, BodyBuilder.HEAD, 1.0]; var JW := [BodyBuilder.HEAD, BodyBuilder.JAW, 1.0]; var p := b.slot("stache")
	if TACHES.has(p.get("id", "")):
		var S: Dictionary = TACHES[p.id]; _bstyle(b, p); var lk: float = 1 + .6 * p.get("len", 0.0); var tk: float = 1 + .6 * p.get("fit", 0.0); var y0 := -.049 + .012 * b.f("mouth_y") - .006
		for s in ([1] if S.get("one", false) else [-1, 1]):
			if S.has("w"): for i in 3: var c: Vector3 = o + b.face_at(s * .03, y0 + .002, .004); Wear.tube(b, [c, c + Vector3(s * .05, .012 - i * .014, .0) * lk, c + Vector3(s * .11, .016 - i * .024, .025) * lk], [.0022, .0018, .001], [HW], 3)
			else:
				var P := []; for q: Array in S.p: var x: float = s * q[0] * (lk if q[0] > .02 else 1.0); var y: float = y0 - q[1] * (lk if q[1] > .03 or q[1] < -.01 else 1.0); var on := b.face_at(clampf(x, -.07, .07), clampf(y, -.12, .02), .004); P.append(o + Vector3(x if absf(x) > .07 * b.hsv.x else on.x, y * b.hsv.y, on.z - (.006 if absf(q[1]) > .03 or q[0] > .05 else 0.0)))
				Wear.tube(b, P, S.r.map(func(r: float) -> float: return r * tk), [HW], 5)
	p = b.slot("beard"); if not BEARDS.has(p.get("id", "")): return
	var S: Dictionary = BEARDS[p.id]; _bstyle(b, p); var lk: float = 1 + .8 * p.get("len", 0.0); var fk: float = 1 + .7 * p.get("fit", 0.0); var chin := o + b.head(.02, 0, .008)
	if S.has("side"): for s in [-1, 1]: b.patch(func(u: float, v: float) -> Vector3: return o + b.head(lerpf(S.side[0], S.side[1] - .1 * p.get("len", 0.0), v), s * lerpf(1.02, 1.5, u if s > 0 else 1 - u) , .009 * fk * (1 - .4 * v)), 2, 4, func(_u: float, _v: float) -> Array: return HW, false, Vector2(.5, 1))
	if S.has("tuft"): var c: Vector3 = o + b.face_at(0, -.088 - S.tuft[0] * .5, .004); Wear.tube(b, [c, c + Vector3(0, -S.tuft[1] * .5 * lk, -.006), c + Vector3(0, -S.tuft[1] * lk, -.002)], [S.tuft[2] * fk, S.tuft[2] * fk * 1.1, .002], [JW], 5)
	if S.has("post"): b._ball(chin, .016 * fk); Wear.tube(b, [chin, chin + Vector3(0, -S.post * .5, -.008) * lk, chin + Vector3(0, -S.post, -.03) * lk], [.012 * fk, .017 * fk, .024 * fk], [JW], 6); b.region(p, "hardware", "brass", "#c8a040"); for i in 4: b._ball(chin + Vector3(0, -S.post * (.2 + i * .2), -.008 - .004 * i) * Vector3(1, lk, 1), .02 * fk, BodyBuilder.HEAD, Vector3(1.05, .3, 1.05))
	if S.has("jaw"):
		var top: float = S.jaw[0]; var w: float = S.jaw[1]; var hang: float = S.get("hang", 0.0) * lk; var vol: float = S.get("vol", .014) * fk; if S.has("thin"): vol = .0035; b._s.c1.a = clampf(S.thin + .4 * p.get("dense", 0.0), .15, 1)
		var end: String = S.get("end", ""); var lo := -1 if not S.get("half", false) else 0
		for bar in (3 if S.has("bars") else 1):
			var ba := bar * .22
			var at := func(u: float, v: float) -> Vector3:
				var a := lerpf(w * lo, w, u); var side := absf(a) / w; var t0 := lerpf(lerpf(.17, top, smoothstep(.15, .55, side)), .56 if w > 1 else top, smoothstep(.75, 1.0, side)) if not S.has("bars") else .34 - ba * .5; var f := minf(v * 1.6, 1.0)
				var q := b.head(lerpf(t0, 0.0 if not S.has("bars") else t0 - .05, f), a, vol * (.4 if v < .01 else 1.0) * (1.0 - .5 * smoothstep(.8, 1, side)) + (.008 * (int(v * 8) % 2) if S.has("ribbed") else 0.0))
				if v > .62 and hang > 0: var g := (v - .62) / .38; var sh: float = {point = 1 - side, square = 1.0 - .3 * side, round = sqrt(maxf(1 - side * side, 0)), fork = maxf(1 - absf(side - .4) * 2.2, .1)}[end]; q += Vector3(0, -hang * g * sh, -.012 * g); q.x *= 1 - g * ({point = .75, square = .1, round = .35, fork = .2}[end] as float); q.z = lerpf(q.z, minf(q.z, -.07 * b.hsv.z), g) - .11 * smoothstep(-.13, -.26, q.y)
				return o + q
			b.patch(at, 10, 8 if hang > 0 or S.has("ribbed") else 4, func(_u: float, v: float) -> Array: return [BodyBuilder.HEAD, BodyBuilder.CHEST, 1 - .4 * maxf(v - .7, 0) * minf(hang * 6, 1)], hang > 0, Vector2(2, 1))
		if S.has("plaits"): for i in 3: var c := o + b.head(.04, (i - 1) * .55, .006); Wear.tube(b, range(7).map(func(j: int) -> Vector3: return c + Vector3((i - 1) * .004 * j, -.022 * j * lk, -.006)), [.012 * fk, .017 * fk], [JW], 5)
		if S.has("spikes"): for i in 9: Tailor.cone(b, o + b.head(.05, lerpf(-1.1, 1.1, i / 8.0), .004), Vector3(0, -1, -.1), (.05 + .05 * (i % 3) * .5 + .03 * (4 - absi(i - 4)) * .3) * lk, .011 * fk, JW)
		if S.has("feel"): for i in 7: _coil(b, o + b.head(.05, lerpf(-.75, .75, i / 6.0), .004), Vector3((i - 3) * .12, -1, -.35), .17 * lk, .013 * fk, .9 * (1 if i % 2 else -1), JW)
		if S.has("locs"): for i in 11: strand(b, .12, lerpf(-1.1, 1.1, i / 10.0), .15 * lk, .011 * fk, .9, 0.0, false, i, true)
static func _bstyle(b: BodyBuilder, p: Dictionary) -> void: b.style(p.get("mat", "hair"), p.get("c1", b.r.hair_c), p.get("c2", null)); b.dress(p); if p.get("dense", 0.0) < 0: b._s.c1.a = 1 + .75 * p.dense
