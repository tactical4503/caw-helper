class_name Errands
extends Node
## What there is to do indoors and round the back: counters that sell while somebody is standing behind them, things that hold things,
## machines that take coins, and one odd detail at every address for anybody who looks.
var town: Town; var st: Story; var level: Level; var p: Player
## lot: where you stand, where they stand, what they say, what they sell. An empty counter has an honesty tin.
const SHOPS := {
	mart = {at = "mart_till_use", who = "mart_till", n = "Sav-Mor", say = "Bag's free if you don't ask what was in it.", sell = [["mints", 1], ["flares", 2], ["film", 1], ["decor:plant", 2]]},
	diner = {at = "diner_till_use", who = "diner_", n = "The Bellflower Diner", say = "Sit anywhere. Not there.", sell = [["meal", 2], ["coffee", 1], ["pan", 5]]},
	video = {at = "video_hall", who = "video_", n = "Night Owl Video", say = "Be kind. They notice.", sell = [["film", 1], ["remote", 6], ["decor:tv_set", 4]]},
	flats = {at = "flats_hall", who = "flats_", n = "Lou's Thrift", say = "Everything in here was somebody's. That's the appeal.", sell = [["decor:mirror_tall", 3], ["decor:grand_clock", 4], ["decor:toy_shelf", 2], ["umbrella", 3], ["cane", 4]], buys = true},
	auto = {at = "auto_stand", who = "auto_", n = "Channel Row Auto", say = "It's not the car. It's never the car.", sell = [["nails", 1], ["hammer", 3], ["wrench", 5]]},
	pizza = {at = "pizza_hall", who = "pizza_", n = "Stan's Slices", say = "Two slices, one coin, no questions about the third topping.", sell = [["slice", 1], ["coffee", 1], ["potlid", 3]]},
	wire = {at = "wire_hall", who = "wire_", n = "Cable and Wire", say = "Number, please. Oh. Force of habit.", sell = [["dialring", 6], ["decor:radio", 2], ["remote", 5]]},
	press = {at = "press_hall", who = "press_", n = "The Courier", say = "We print what happened. For two coins we print what you'd like to have happened.", sell = [["advert", 2], ["film", 1]]},
	bank = {at = "bank_stand", who = "bank_hall", n = "Carbon Hill Savings", say = "Deposits only gain interest while nobody looks at them.", sell = []}}
const MEALS := {meal = ["Blue plate, eggs", 99.0, "You eat all of it. The last forkful tastes of a house you used to live in."], coffee = ["Coffee", 18.0, "Hot, brown, and entirely on your side."], slice = ["Two slices", 40.0, "The third topping is thyme. You are almost disappointed."]}
## things with doors and lids: where, how far off, what it is, whose (somebody may see), and what is in it the first time
const HOLDS := [["mart_stock", 0, -.6, "boxes", "mart", "flares"], ["diner_grill", 1.4, 0, "cupboard", "diner", "mints"], ["suds_lint", 0, 0, "lost sock drawer", "", "coin"], ["hall_t5", 1.2, .6, "tea urn cupboard", "hall", "mints"], ["auto_hall", 1.0, 0, "tool chest", "auto", "nails"], ["wire_hall", .9, 0, "parts drawers", "wire", "film"], ["press_hall", .9, 0, "filing cabinet", "press", "film"], ["tv_stand", 1.2, 0, "prop trunk", "tv", "decor:mannequin"],
	["mill_cache", 0, 0, "wage locker", "", "hatchet"], ["mill_n", .8, 0, "loom drawer", "", "decor:grand_clock"], ["depot_stand", .8, 0, "impounded crates", "depot", "flares"], ["hut_cache", 0, 0, "ammunition tin", "hut", "nails"], ["w1_step", 1.2, .4, "stack of post", "", "watch"], ["gone_lawn", 1.0, 0, "scorched toy box", "", "nightlight"], ["b10_side", 0, 0, "packing case", "", "decor:toy_shelf"], ["flats_hall", 1.0, 0, "button jars", "flats", "coin"], ["video_hall", 1.0, 0, "returns bin", "video", "film"], ["pfl_yard", .6, 0, "coal bunker", "", "coin"]]
const DUST := ["A receipt for something you have not bought yet.", "Eleven keys, all labelled NOT THIS ONE.", "A child's drawing of a house. The house has your face.", "Matches from the Jubilee. One left.", "A photograph of this drawer, closed.", "Rubber bands. So many rubber bands.", "Somebody's lunch. It has gone, but politely."]
## one thing at every address that says who lives there: lot, mark, prop, turn, and what you see
const SIGNS := [["n1", "side", "birdbath", "Two of everything on the Lindqvists' step: two cups, two cushions, two pairs of gardening gloves. One pair has never been worn."], ["n2", "side", "bicycle", "Ada Okafor's name is painted on the bicycle. Under it, in smaller paint, TOBI'S ON SUNDAYS."],
	["s1", "yard", "recycling", "Dale's bottles, lined up by height. The last is full. The label says FOR WHEN SHE RINGS."], ["s2", "yard", "easel", "Irma Tull has painted the same street forty times. In the newest there is somebody standing where you are standing."], ["s3", "side", "gnome", "The Merriweathers' gnome faces the house. All their neighbours' ornaments face the road."],
	["s4", "yard", "wagon", "A toy wagon packed for a journey: a torch, a jumper, a tin of peaches. A list, in Marcus's writing. Item nine is Gran."], ["s5", "side", "filing", "Harold keeps the letters he could not deliver. Alphabetical, dry, forgiven. There is a divider with your name on it and nothing behind it yet."], ["s6", "yard", "crate", "Half a cot, flat in its box. The instructions are open at step two and have been rained on."],
	["w1", "yard", "weeds", "Nobody has lived at number one for nine years. The milk is delivered. The empties are put out."], ["w2", "yard", "barrel", "Virgil sorts what he finds: brass, copper, lead, teeth."], ["w3", "yard", "compost", "Tansy's compost is warm. She has pushed a thermometer into it, and beside the thermometer, a baby monitor."],
	["b1", "yard", "wheelbarrow", "Stan's dough barrow. There is a tiny handprint baked into the crust of it, and a date, every year, going up."], ["b2", "side", "bean_poles", "The Parks grow beans in the exact shape of a doorway."], ["b3", "side", "ladder", "Hector's ladder, every rung a different customer's colour. The top rung is primer. He says he's waiting to be asked."], ["b4", "yard", "deckchair", "Clyde sleeps days. There is tape over the wind chime."],
	["b5", "side", "gnome", "Miss Pruitt's lawn has been cut with scissors. They are still out here, open, pointing at next door."], ["b6", "side", "speaker", "One of Ken's monitors, on the grass, running. It shows the lawn, and it shows the lawn four seconds ago."], ["b7", "yard", "tyre_stack", "Pat Doyle's tyres. Connor has painted them as targets. The middle one is his father's garage."], ["b8", "yard", "folding_chair", "Three chairs, three ashtrays, one shared packet hidden under the pot. All three have quit."],
	["b9", "side", "doghouse", "The Abernathys' kennel has a letter box. It gets more post than they do."], ["b11", "yard", "deckchair", "Gil's chair points at the sky over the mill. The notebook under it says: SAME AGAIN. SAME AGAIN. SAME AGAIN. LATE."], ["b12", "yard", "grill", "Celia cooks all day and then cooks at home. Ramon has built her a shelter over the grill. It has a sign on it: CLOSED, PLEASE."], ["b13", "yard", "rocker", "Edith's chair and Frank's chair. The grass has grown up through one of them. Frank says it's more comfortable."],
	["b14", "side", "utility_box", "Dwayne has wired a doorbell to the transformer. It says RING IF IT STOPS."], ["b15", "yard", "sandpit", "Toby Farrow has built the whole town in sand. Every house. There is a stick standing on Orchard Street, and it has been moved this morning."], ["o1", "yard", "stone_post", "The Prescotts' sundial is right twice a day, like everything they own."], ["c1", "yard", "flower_bed2", "Dr Sen labels her roses in case-note Latin. One reads: STABLE. NO VISITORS."],
	["c2", "yard", "china", "The good china, laid for eight, in the garden, washed by the rain. Lorraine will say it was a theme."], ["c3", "side", "hedge", "Mr Ashworth's hedge has been clipped into the shape of a slightly better hedge."], ["c4", "yard", "swing_set", "The twins' swings. One is always moving. Maeve says it's Finn's turn."], ["pfl", "side", "coat_rack", "A coat rack outdoors, with four coats. Wanda says people leave the Hall lighter than they came."],
	["hut", "yard", "bed", "Moth sleeps outside. The bed is made. Hospital corners. There is a paper star on the pillow for each night nothing happened: nineteen."], ["gone", "step", "side_table", "The stairs of number thirteen still go up. Somebody has put a small table at the top, and one place setting."]]
func m() -> Dictionary: return town.mem()
func today(k: String) -> Array: # a list that empties itself every morning
	if m().get(k + "_day", -1) != Game.s.day: m()[k + "_day"] = Game.s.day; m()[k] = []
	return m()[k]
func able() -> bool: return town.roam()
func setup(t: Town) -> void:
	town = t; st = t.st; level = t.level; p = t.p
	for k: String in SHOPS: st.add(level.mark(SHOPS[k].at), func() -> String: return "Speak to the counter" if keeper(k) else "Nobody at the counter", counter.bind(k), "", {r = 2.2, cond = able})
	for q: Array in HOLDS: if level.marks.has(q[0]): st.add(level.off(q[0], Vector3(q[1], .6, q[2])), func() -> String: return "Look in the %s" % q[3] if not today("rummaged").has(q[0]) else "The %s. You have been through it" % q[3], rummage.bind(q), "", {r = 1.7, cond = able})
	for q: Array in SIGNS:
		var mk := "%s_%s" % [q[0], q[1]]; if level.marks.has(mk): st.add(level.off(mk, Vector3(1.5, 0, .5)), "Look closer", notice.bind(q), q[2], {r = 2.0, minor = true, s = .9, yaw = float(absi((q[0] as String).hash()) % 60 - 30)})
	for q: String in ["arcade_in", "arcade_stand"]: st.add(level.mark(q) + Vector3(0, .8, 0), "Put a coin in", play_cabinet, "", {r = 2.1, cond = able})
	st.add(level.mark("suds_wash1") + Vector3(0, .8, 0), "Wash what you are wearing. A coin", wash, "", {r = 1.8, cond = able}); st.add("diner_juke", "Put a record on. A coin", juke, "", {r = 1.8, cond = able}); st.add("diner_tv", "Watch for a minute", town.tv, "", {r = 1.7}); st.add("com_phone", func() -> String: return "Answer" if st.ring_at == "com_phone" else "Pick up the receiver", func() -> void: st.phone("com_phone"), "", {r = 1.8}); st.add("mart_board", "Read the noticeboard", board, "", {r = 1.8})
	st.add(level.off("com_phone", Vector3(1.4, 0, .2)), "Carbon Hill Courier. Take one", town.read_paper, "crate", {s = .7, r = 1.8})
func keeper(k: String) -> String: # whoever is behind it at this moment
	for id: String in town.crowd.R: var r: Dictionary = town.crowd.R[id]; if (r.zone as String).begins_with(k + "_") and (r.mark as String).begins_with(k + "_") and Days.WORK.has(r.d.job) and (Days.WORK[r.d.job][2] as String).contains(k + "_"): return id
	return ""
func title(it: String) -> String: return MEALS[it][0] if MEALS.has(it) else "A paid notice" if it == "advert" else Den.DECOR[it.get_slice(":", 1)].n if it.begins_with("decor:") else Game.ITEMS[it].n
func counter(k: String) -> void:
	var S: Dictionary = SHOPS[k]; var id := keeper(k); if id == "": await _tin(k); return
	var r: Dictionary = town.crowd.R[id]; var n: NPC = r.n; var nm: String = r.d.n
	if k == "bank": await _bank(nm, n); return
	while true:
		var L: Array = S.sell.filter(func(q: Array) -> bool: return MEALS.has(q[0]) or q[0] == "advert" or q[0] in ["mints", "flares", "film", "nails"] or not town.owned(q[0])); var O: Array = L.map(func(q: Array) -> String: return "%s (%d)" % [title(q[0]), Past.price(q[1])]); if S.get("buys", false): O.append("I have something to sell.")
		O.append("That's all."); var c := await st.ask(n, nm, "%s You have %d coin%s." % [S.say, Game.count("coin"), "" if Game.count("coin") == 1 else "s"], O)
		if c == O.size() - 1: break
		if c >= L.size(): await _sell(nm, n)
		else: await buy(L[c][0], L[c][1], nm, n)
	st._free(n)
func buy(it: String, cost: int, nm: String, n: NPC) -> void:
	if not MEALS.has(it) and it != "advert": town.buy(it, cost); return
	cost = Past.price(cost); if not Game.take("coin", cost): await st.ui.say(nm, "That's not %d." % cost, n); return
	Sfx.play("coin", p.chest())
	if it == "advert": Game.rep("trust", 1); Game.rep("fear", -1); town.news("Notice, paid for", "%s wishes it known that they mean no harm, are often tired, and have always liked this town. (This is an advertisement.)" % town._alias().capitalize(), 1); await st.ui.say(nm, "It'll be in tomorrow's. People do read them. It's how I met my husband.", n); return
	p.hp = minf(p.max_hp, p.hp + MEALS[it][1]); Game.changed.emit(); p.model.play("drink"); await st.ui.say("", MEALS[it][2], n)
func _sell(nm: String, n: NPC) -> void:
	var L: Array = Game.s.items.keys().filter(func(q: String) -> bool: return Game.has(q) and Game.ITEMS[q].t == "weapon" and q != "ruler" and q != Game.s.weapon).slice(0, 5); var O: Array = L.map(func(q: String) -> String: return "%s (he'll give you 2)" % Game.ITEMS[q].n); O.append("On second thoughts.")
	var c := await st.ask(n, nm, "Let's see it. Not the sharp end." if L.size() else "You've nothing I'd put in the window.", O); if c >= L.size(): return
	Game.take(L[c]); Game.give("coin", 2); Sfx.play("coin", p.chest())
func _tin(k: String) -> void:
	if today("tins").has(k): await st.words([["", "The till is shut and the tin is empty. You know why the tin is empty."]]); return
	var c := await st.ask(null, SHOPS[k].n, "Nobody. There is an honesty tin by the till, and a card: BACK SOON.", ["Leave it alone.", "Leave a coin for them.", "Take what's in the tin."]); st._free(null)
	if c == 1 and Game.take("coin"): today("tins").append(k); Game.rep("trust", 1); Sfx.play("coin", p.chest()); town.news("Tin found heavier", "The proprietor of %s reports a coin in the honesty tin that nobody can account for. Honesty is suspected." % SHOPS[k].n)
	elif c == 2: today("tins").append(k); Game.give("coin", 3); Game.rep("trust", -1); _seen_by("taking the tin"); town.news("Tin found lighter", "%s has lost three coins and, it says, a little of something else." % SHOPS[k].n)
func _bank(nm: String, n: NPC) -> void:
	var a: Dictionary = m().get("account", {}); var days := int(Game.s.day) - int(a.get("day", Game.s.day)); if days > 0: a.sum = mini(60, int(a.sum) + days * maxi(1, int(a.sum) / 5)); a.day = Game.s.day
	var have: int = a.get("sum", 0); var c := await st.ask(n, nm, "%s You have %d with us and %d on you." % [SHOPS.bank.say, have, Game.count("coin")], ["Pay in five.", "Take it all out.", "Who else banks here?", "Good day."])
	if c == 0 and Game.take("coin", 5): m().account = {sum = have + 5, day = Game.s.day}; Sfx.play("stamp"); await st.ui.say(nm, "There. Don't look at it.", n)
	elif c == 0: await st.ui.say(nm, "Five, I said. I can count, it's the whole of the job.", n)
	elif c == 1 and have > 0: m().account = {}; Game.give("coin", have); await st.ui.say(nm, "All of it. They always want all of it.", n)
	elif c == 1: await st.ui.say(nm, "There's nothing in it. That's the usual amount.", n)
	elif c == 2: await st.ui.say(nm, "Everybody. Mr Ashworth pays in the same note every day. The same one. I've marked it.", n)
	st._free(n)
func _seen_by(act: String) -> void: # was anybody looking? only if somebody was
	for id: String in town.crowd.R: var r: Dictionary = town.crowd.R[id]; if r.n and is_instance_valid(r.n) and (r.n as NPC)._sight(p, 9.0, 70): Game.witness(r.d.n, act); Game.rep("fear", 1); (r.n as NPC).say("I saw that.", 2.4); return
func rummage(q: Array) -> void:
	if today("rummaged").has(q[0]): return
	today("rummaged").append(q[0]); p.model.play("use"); Sfx.play("board", p.chest(), -4); if q[4] != "": _seen_by("going through a %s" % q[3])
	var firsts: Array = m().get_or_add("firsts", []); var fresh := not firsts.has(q[0]); if fresh: firsts.append(q[0])
	if fresh and (not town.owned(q[5]) or q[5] in ["mints", "flares", "film", "nails", "coin"]): _gain(q[5]); return
	var r := RandomNumberGenerator.new(); r.seed = ("%s%d" % [q[0], Game.s.day]).hash(); var k := r.randi() % 10
	if k < 4: _gain("coin")
	elif k < 7: _gain(["mints", "film", "nails", "flares"][r.randi() % 4])
	else: await st.words([["", DUST[r.randi() % DUST.size()]]])
func _gain(it: String) -> void:
	if it.begins_with("decor:"): m()[it] = true; town.den.gain(it.get_slice(":", 1))
	else: town.grant(it) if Game.ITEMS[it].t in ["ranged", "keep"] else Game.give(it, {nails = 6, coin = 2}.get(it, 1))
func notice(q: Array) -> void:
	var L: Array = m().get_or_add("noticed", []); await st.words([["", q[3]]]); if L.has(q[0]): return
	L.append(q[0]); if L.size() in [8, 16, 24, SIGNS.size()]: Game.s.points += 1; Game.tell("You are starting to know this town. A point to spend", "receiver"); Game.deed("Looked properly at %d houses." % L.size())
func wash() -> void:
	if not Game.take("coin"): Game.tell("You need a coin", "warn"); return
	p.control = false; Sfx.play("coin", p.chest()); Sfx.play("roll", p.chest(), -6, .6); await st.ui.fade_to(1, .8); town.pass_time(.35); await get_tree().create_timer(.6).timeout; await st.ui.fade_to(0, .8); p.control = true
	if Game.s.witnesses.size(): var w: Dictionary = Game.s.witnesses.pop_back(); Game.rep("fear", -1); await st.words([["", "Twenty minutes in a borrowed dressing gown. Whatever %s saw on you has gone down the drain with the grey." % w.who]])
	else: await st.words([["", "Twenty minutes in a borrowed dressing gown. Everything comes out one shade kinder."]])
func juke() -> void:
	if not Game.take("coin"): Game.tell("You need a coin", "warn"); return
	Sfx.play("coin", p.chest()); var L := ["music_dusk", "music_day", "music_night", "music_booth"]; var k: int = int(m().get("juke", 0)) % L.size(); m().juke = k + 1; Sfx.loop(L[k], "Music", -4); Game.tell(["\"Slow Bus Home\", the Commuters", "\"Everybody's Kitchen\", Patty Lune", "\"Don't Pick Up\", the Exchange", "Side B. There is no label on side B"][k])
	for id: String in town.crowd.R: var r: Dictionary = town.crowd.R[id]; if r.n and (r.zone as String).begins_with("diner") and (r.n as NPC).seat.is_empty() and Days.WORK.get(r.d.job, [0, 0, ""])[2].find("diner_") < 0: (r.n as NPC).model.play("dance")
	await get_tree().create_timer(38.0).timeout; if is_inside_tree() and is_instance_valid(st) and p and is_instance_valid(p): st.resume_music()
func board() -> void: await st.words(town.happen.cards() + [["Noticeboard", "PIANO, FREE. You must take the pianist."], ["Noticeboard", "Whoever is returning my library books, thank you. I haven't read them yet. - E. Loomis"]])
func play_cabinet() -> void:
	if not Game.take("coin"): Game.tell("You need a coin", "warn"); return
	Sfx.play("coin", p.chest()); var g := Cabinet.new(); g.best = int(m().get("hi", 0)); g.over.connect(_score); st.ui.show_(g, "cabinet", func() -> void: g.leave())
func _score(n: int) -> void:
	st.ui.close(); var hi := int(m().get("hi", 0)); m().hi = maxi(hi, n); town.pass_time(.1)
	if n >= Cabinet.NOBODY and not Game.flag("beat_nobody"):
		Game.setf("beat_nobody"); town.grant("watch") if not Game.has("watch") else Game.give("coin", 12); Game.deed("Beat Mr Nobody."); town.news("Mr Nobody loses top spot", "After eleven years the high score at the arcade belongs to somebody. The machine was found unplugged. It had been unplugged for some time.", 2); await st.words([["", "The screen says: WELL PLAYED. Then it says your name, which you did not enter."]])
	else: Game.tell("%d. Mr Nobody has %d" % [n, Cabinet.NOBODY])
