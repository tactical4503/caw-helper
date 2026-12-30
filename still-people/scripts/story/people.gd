class_name People
extends RefCounted
## Everyone with a name: how they are introduced, how their speech is set, and what the file on them says as you learn it.
## face = display type for the introduction. rate = letters per second. facts = [condition, text]; see know().
static var D := _all()
static func _all() -> Dictionary: var d := FIRST.duplicate(); d.merge(Folk.all()); return d
const FIRST := {
	june = {n = "June Pike", t = "The Night Clerk", rec = "june", col = "#8fc9ae", face = "mincho", rate = 58.0, cue = "intro_june", at = "Address Office, Alder Street", line = "Irons her cuffs. Files the dead under change of address.", facts = [["met_june", "Keeps the ledger at the Address Office. What she writes down tends to become the case."], ["kin", "Knew you grew up at number nine before you told her."], ["receiver", "Will not discuss the payphone. Will tell you it is punctual."], ["filed", "Took down every witness's account of you and filed the one she liked."]]},
	receiver = {n = "The Receiver", t = "Someone Has to Answer", rec = "", col = "#74c8b4", face = "dots", rate = 34.0, cue = "intro_receiver", at = "Any telephone", line = "Hears every promise made on a telephone. Cannot see whether anyone kept one.", facts = [["receiver", "Lives on a line disconnected in 1986. Asked who lives at number nine."], ["knows_receiver", "Lester says: whoever you say lives there, does."], ["j_done", "It heard the bell stop. It did not ask whether anyone was hurt."]]},
	alma = {n = "Alma Voss", t = "The Last Bowler", rec = "bell", col = "#e8a05a", face = "caps", rate = 44.0, cue = "intro_alma", at = "Jubilee Lanes", line = "Ten frames a night, seven years. She is keeping score for a bus.", facts = [["met_alma", "The bell at Jubilee Lanes. She resets the same frame, over and over."], ["knows_brass", "Lester says brass cracks her shell and white says her name."], ["tape_heard", "Nobody vanished. The league had no tickets home. She told her daughter it was all right."], ["ending:fight", "Broken on her own lanes. Her shadow never had a bell for a head."], ["ending:perform", "Turned the scoreboard off herself."], ["ending:returned", "Got on the nine-forty with her daughter."]]},
	vale = {n = "Mrs Vale", t = "Mint Door", rec = "vale", col = "#b9c98a", rate = 36.0, at = "Number nine, the mint door", facts = [["vale_n", "Says she has lived at number nine since 1962."], ["vale_chair", "There's her and there's him. He's a chair, mostly."], ["item:chair", "Rents three folding chairs every October. Two are for her."], ["said:vale", "You told the Receiver she lives at number nine. Now she always has."], ["said:lester", "Her number went to Lester Song. The house has a new tenant."]]},
	lester = {n = "Lester Song", t = "Orange Door", rec = "lester", col = "#e08a5a", rate = 76.0, at = "Number nine, the orange door", facts = [["lester_n", "Records the telephone line at night. Forty hours of nobody."], ["item:parcel", "Kept a parcel for number nine that nobody would sign for."], ["said:lester", "You told the Receiver he lives at number nine. Now he always has."], ["said:vale", "His number went to Mrs Vale. The house has a new tenant."]]},
	wick = {n = "Wick", t = "Scorekeeper", rec = "wick", col = "#c86a72", rate = 50.0, at = "Jubilee Lanes, the lobby desk", facts = [["met_wick", "Keeps score for a league that isn't there. Nobody bowls alone."], ["signed", "Wrote you down as a party of two."], ["j_done", "Has put down the pencil. It's heavier than it looks."]]},
	dot = {n = "Dot Voss", t = "Early for the Nine-Forty", rec = "dot", col = "#ecc64a", rate = 60.0, at = "Jubilee Lanes, the bar", facts = [["met_dot", "Had ten bus transfers and put them somewhere safe."], ["tape_heard", "Alma's daughter. Forgot to hand the transfers out, and never left."], ["ending:returned", "Got them home. Mum's asleep on the bus."]]},
	coat = {n = "The Substitute", t = "Covered Your Shift", rec = "coat", col = "#b08a70", rate = 40.0, at = "Number nine, the violet door", facts = [["coat_awake", "A work coat on the landing. It got up when you took the postcards."], ["coat_dead", "Empty now. The sleeves were still warm."]]},
}
const ALIAS := {"Receiver": "receiver", "Dot": "dot", "Alma, on tape": "alma", "Wick, scorekeeper": "wick", "New tenant": ""}
static func id_of(who: String) -> String:
	if ALIAS.has(who): return ALIAS[who]
	for k: String in D: if D[k].n == who: return k
	return ""
static func get_(id: String) -> Dictionary: return D.get(id, {})
## "flag", "item:x", "ending:x", "said:x"
static func know(c: String) -> bool:
	var q := c.split(":"); match q[0]:
		"item": return Game.has(q[1])
		"ending": return Game.s.ending == q[1]
		"ending2": return Game.s.closed.get("supper", "") == q[1]
		"said": return Game.s.flags.get("said", "") == q[1]
	return bool(Game.s.flags.get(c, false))
static func facts(id: String) -> Array: return D[id].facts.filter(func(f: Array) -> bool: return know(f[0])).map(func(f: Array) -> String: return f[1])
static func met(id: String) -> bool: return facts(id).size() > 0
## what the player is called when they speak
static func you() -> String: var n := str(Game.s.recipe.get("name", "")).strip_edges(); return n if n != "" else "Relief"
