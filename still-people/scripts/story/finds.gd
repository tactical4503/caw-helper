class_name Finds
extends RefCounted
## One thing worth finding at every address, once. lot or flat: [mark, what it is in, kind, name, what it says or is, what you come away with]
## A gain starting "wear:" is a garment for the drawer in the booth: slot, shape, colours, material, pattern. No two are the same.
const KIND := {photo = "Photographs", tape = "Tapes", letter = "Letters", wear = "Clothes", odd = "Odds and ends"}
const D := {
	n1 = ["dress", "box", "wear", "Walter's second cardigan", "Knitted by Peg, 1961. The pocket has a train ticket in it, one way, to here.", "wear:outer|cardigan|#7a8a5a|#c8a060|wool|argyle"],
	n2 = ["up1_find", "box", "letter", "Tobi's list of friends", "Marcus. Olek. The boy in the drain. The boy in the drain is crossed out and written in again, higher.", "learn"],
	s1 = ["dress", "box", "photo", "The last shift", "Forty men at the mill gate, 1979. Dale is third from the left. There is a gap beside him the width of a person, and everybody is leaning away from it.", "learn"],
	s2 = ["up1_find", "box", "tape", "Irma, Thursday, four o'clock", "Scales. A child's hands, very even. At the end Irma says: lovely, and who's collecting you? Nobody answers her.", "learn"],
	s3 = ["dress", "box", "odd", "The Merriweathers' instructions", "A card in both bedside tables. SMILE. WAVE. ASK THEM TO SUPPER. DO NOT SAY WHICH SUPPER.", "witnessless"],
	s4 = ["dress", "box", "letter", "Opal to her mother, unsent", "They have moved your house again. I walked past it twice. The curtains are the same so I knew you.", "learn"],
	s5 = ["dress", "box", "letter", "A letter with your handwriting on it", "Return to sender, it says, and the sender is you, and the postmark is WELLER, a year from now.", "learn"],
	s6 = ["up1_find", "box", "wear", "A coat for the baby's father", "Shelly bought it in the wrong size on purpose. It's for the man he's going to be.", "wear:outer|shearling|#8a5a3a|#e8dcc8|hide|"],
	w1 = ["dress", "trunk", "wear", "What the last tenant left", "Hung on the back of a door in a house with no backs to its doors. Dry, though the roof is not.", "wear:outer|frockcoat|#3a4a48|#8a9a90|mudded|pat_moths"],
	w2 = ["dress", "box", "odd", "Virgil's best tin", "Eleven doorknobs, each one warm. A label: NOT FOR SALE. A second label: DO NOT TURN.", "coin"],
	w3 = ["up0_find", "box", "wear", "Tansy's going-out hood", "She made it from what the trees dropped. It still drops a little of it.", "wear:hood|hood_deep|#3a5a30|#8a6a3a|barked|"],
	b1 = ["up1_find", "box", "photo", "Olek's man", "Drawn thirty-one times. In the last one he has turned round. He looks as surprised as you are.", "learn"],
	b2 = ["dress", "box", "wear", "Joon's winning vest", "First place, the Weller County ten miles, 1974. He has never told anybody there was a second runner on the course.", "wear:top|muscle|#d8c840|#b03028|shine|pat_chevron"],
	b3 = ["up0_find", "box", "odd", "A tin of house paint", "The colour is called YOURS. It is the colour of your front door, and you have not told Hector which one that was.", "wear:bottom|overalls|#c8c0b0|#5a8ab0|canvas|pat_splat"],
	b4 = ["dress", "box", "tape", "Clyde's night log, side A", "Three a.m. All quiet at the depot. Three a.m. All quiet at the depot. Three a.m. He sounds more tired each time.", "learn"],
	b5 = ["dress", "box", "wear", "Miss Pruitt's gloves", "White kid, never worn, laid out for tomorrow. There is a pair laid out for every tomorrow there is.", "wear:glove|lace_g|#efe8dc|#c8b8c8|lacework|"],
	b6 = ["up1_find", "box", "tape", "Lawn, 1 to 90", "Ken has labelled ninety tapes LAWN. In number sixty-two somebody mows it. Ken does not own a mower.", "learn"],
	b7 = ["dress", "box", "photo", "Connor, asleep", "Taken from the foot of the bed. Fiona thinks Pat took it. Pat thinks Fiona did.", "learn"],
	b8 = ["dress", "box", "wear", "Lou's one good find", "He would not put it in the shop. Somebody might have bought it, and then where would he be.", "wear:outer|bathrobe|#5a2a48|#c8a060|velvet|pat_damask"],
	b8_B = ["B_find2", "box", "letter", "Three toothbrushes and a rota", "Nia, Jess, Nia, Jess. On the first of the month: THE OTHER ONE.", "learn"],
	b9 = ["dress", "box", "odd", "A dog's birth certificate", "Signed, sealed, and stamped by the Address Office. Under OCCUPATION it says: LISTENING.", "coin"],
	b10 = ["dress", "box", "odd", "What came before the movers", "A box already unpacked. Inside, a note in a hand you nearly know: WELCOME HOME. YOU WILL HATE THE BATHROOM.", "coin"],
	b11 = ["up0_find", "box", "photo", "The sky over the mill", "Nineteen nights on one plate. Eighteen lights in a row and a space. Gil has written in the space: TONIGHT?", "learn"],
	b12 = ["up1_find", "box", "wear", "Celia's own dress", "For after. She has been sewing it since she was nineteen and it is still for after.", "wear:top|swing|#c84838|#f0d890|silk|pat_folk"],
	b13 = ["dress", "box", "letter", "Frank's note to Frank", "If you find this and you are wearing my slippers, they pinch on the left. Be kind to her.", "learn"],
	b14 = ["dress", "box", "odd", "Dwayne's spare fuse", "Rated for one street, one evening. It hums the first four notes of something.", "wear:pin|pin_mic|#c8b060|#3a3a40|circuitry|"],
	b15 = ["up1_find", "box", "photo", "The sandpit from above", "Toby's whole town, and every person in it is a matchstick. One of the matches has been lit. It is standing where you live.", "learn"],
	o1 = ["up0_find", "trunk", "wear", "The Prescott mourning coat", "Worn once a year, by whoever's turn it is. The Prescotts have never said for whom.", "wear:outer|redingote|#1c1a24|#8a7ab0|bone_twill|pat_thorns"],
	c1 = ["up0_find", "box", "letter", "Dr Sen's other files", "Discharged. Discharged. Discharged. Your name. Beside your name, in pencil: ASK WHO SIGNED HIM OUT, with the HIM crossed through and nothing put instead.", "learn"],
	c2 = ["up1_find", "trunk", "wear", "Lorraine's theme", "Every party had one. This was for the party nobody came to, which was the best attended.", "wear:cape|feathercape|#d8508a|#f0c8d8|feathers|"],
	c3 = ["up1_find", "trunk", "wear", "Mr Ashworth's suit, spare", "There are six. They are the same suit. It is the same suit six times.", "wear:outer|doublebreast|#5a6068|#d8d0c0|papery|pinstripe"],
	c4 = ["up1_find", "box", "tape", "Maeve and Finn's radio show", "And now the weather. Finn says rain. Maeve says teeth. There is a long pause and somebody else says: rain.", "learn"],
	pfl = ["dress", "box", "photo", "The League, unlabelled", "Wanda with four men in masks, all of them laughing. She has written names on the back. Two of the names are hers.", "learn"],
	pfl_B = ["B_find2", "box", "wear", "Cy's opening-night trousers", "For the arcade's first evening. Nobody told him the lights would show the pattern through.", "wear:bottom|raver|#3a2a68|#e8d040|neon|pat_grid"],
	apt1_n1 = ["n1_find2", "box", "odd", "The twenty-ninth meter", "Yuri has it running in a drawer. It is not connected to anything. It has gone up by forty since you came in.", "learn"],
	apt1_n2 = ["n2_find2", "box", "letter", "Minutes of the meeting", "Present: nine. Apologies: none. Item one, the person coming up the stairs. Item two, whether to sit still.", "learn"],
	apt1_n3 = ["n3_find2", "box", "odd", "What Ozzie sweeps up", "Sorted in jars. Buttons, tickets, eyelashes. A jar marked JUBILEE AVE, TUESDAYS, full of very small shoes.", "coin"],
	apt1_n4 = ["n4_find2", "trunk", "wear", "Somebody's costume, act two", "The trunk is from the Jubilee. There is no act one.", "wear:top|clownruff|#e8e0d0|#c03830|sequins|pat_tri"],
	apt1_n5 = ["n5_find2", "box", "tape", "Line four, held", "Hold music, eleven minutes. Then an operator: thank you for waiting. Your call is important to it.", "learn"],
	apt1_n6 = ["n6_find2", "box", "letter", "Andre's map of the vents", "The building has nine floors by this. He has been to seven. He has drawn a door on eight and coloured it in very hard.", "learn"],
	apt1_n7 = ["n7_find2", "box", "photo", "A single bed, made", "The same room, the same bed, a photograph a year for sixteen years. In every one the pillow is dented.", "learn"],
	apt1_n8 = ["n8_find2", "box", "wear", "The gardener's gloves", "Two left hands. Whoever he is, he has them both on.", "wear:glove|tallons|#5a7a38|#8a6a48|barked|"],
	apt1_n9 = ["n9_find2", "box", "letter", "Footsteps, a ledger", "Coretta writes down who goes by. 7.10 Yuri. 7.40 the Sloans. 7.41 the new one, no shoes. 7.41. 7.41. 7.41.", "learn"],
	apt1_n10 = ["n10_find2", "box", "tape", "Four sets, one programme", "Four recordings of a man reading the news. Same suit, same news. In the fourth he stops and says to somebody behind the camera: do I have to?", "learn"],
	apt1_n11 = ["n11_find2", "box", "letter", "Mei-Lin's thesis, chapter nine", "There is an older hell, the informants agree, underneath the usual one. It is not hot. It has rules. You go down to it through something you have already gone up.", "learn"],
	apt1_n12 = ["n12_find2", "box", "odd", "A minute in an envelope", "It is addressed to whoever needs it. You find you have put it in your pocket and that it is a minute earlier.", "watch"],
	apt2_n13 = ["n13_find2", "box", "letter", "Cell list, B wing", "WELLER COUNTY CORRECTIONAL. Six names. Two of them are out. One of them is you, under a number, and in the column headed REASON somebody has written: PENDING.", "learn"],
	apt2_n14 = ["n14_find2", "box", "wear", "Rosa's wedding shoes", "She was married in the pond, before it was a playground. They are still a little wet.", "wear:shoe|louis|#e8e0e0|#90b0b8|liquid|"],
	apt2_n15 = ["n15_find2", "box", "photo", "Three beds, one sleeper", "He is in all three. The camera has not moved and neither, in any of them, has he.", "learn"],
	apt2_n16 = ["n16_find2", "trunk", "wear", "The one that fitted", "Five dressmaker's dummies, and one coat between them, and pins in it where you go in at the waist.", "wear:outer|puppetcoat|#8a3a48|#e0c890|porcelain|"],
	apt2_n17 = ["n17_find2", "box", "odd", "Kendra's ring of keys", "One for each office she cleans. The one with no tag is cold. It has your teeth marks on it.", "wear:waist|acc_keys|#c8b070|#c8b070|steely|"],
	apt2_n18 = ["n18_find2", "box", "photo", "Five mirrors, from the door", "You are in four of them. In the fifth the room is tidier.", "learn"],
	apt2_n19 = ["n19_find2", "box", "tape", "The song with no ending", "Bo, guitar, forty-five minutes. The tape has run out. The song has not.", "learn"],
	apt2_n20 = ["n20_find2", "box", "letter", "Place cards", "Eight, in copperplate. Seven are blank on both sides. The eighth says: LAST TO ARRIVE.", "learn"],
	apt2_n21 = ["n21_find2", "box", "photo", "Your window", "Your window. Your window, lit. Your window, and you at it, looking straight at whoever this was.", "film"],
	apt2_n22 = ["n22_find2", "box", "wear", "Tasha's screen-test blouse", "WELLER TELEVISION on the label. It was made for the colour they don't broadcast in.", "wear:top|puffblouse|#48b0c8|#e868a0|test_card|"],
	apt2_n23 = ["n23_find2", "box", "letter", "The deity, a definition", "Not a god. It is only the oldest tenant. It reads what people sign, and it reads it the way that suits it. It can be argued with. Nobody has tried being right.", "learn"],
	apt2_n24 = ["n24_find2", "box", "odd", "A driver's own transfers", "Leroy has kept one for every stop the number four does not make. There are more of those.", "coin"],
	apt3_n25 = ["n25_find2", "box", "letter", "Abe's correspondence game", "Forty years by post. The other side always answers the day before. Its last move: RESIGNS. ABE'S, OR ITS OWN, IT DOES NOT SAY.", "learn"],
	apt3_n26 = ["n26_find2", "box", "wear", "Derek's date jacket", "Clean. The only clean thing in the flat. Two cinema tickets in the pocket, both torn, both his.", "wear:outer|biker|#2a2a34|#c87838|oilslick|"],
	apt3_n27 = ["n27_find2", "box", "letter", "Tomorrow's edition", "MAN, WOMAN OR OTHERWISE SEEN IN FLAT, it says, and gives your coat, and the time, and spells the street wrong.", "learn"],
	apt3_n28 = ["n28_find2", "box", "tape", "Not for rental", "A corridor. Doors on both sides. Somebody is walking down it with the camera, and every door they pass closes a little.", "learn"]}
static func count() -> int: return (Game.s.town.get("found", []) as Array).size()
static func has(k: String) -> bool: return (Game.s.town.get("found", []) as Array).has(k)
static func piece(g: String) -> Dictionary: # "wear:slot|id|c1|c2|mat|pat"
	var q := g.trim_prefix("wear:").split("|"); var mats := Stuff.ids().map(func(x: Variant) -> String: return str(x)); var p := {id = q[1], c1 = q[2], c2 = q[3]}; if q[4] in mats: p.mat = q[4]
	if q.size() > 5 and q[5] != "": p.pat = q[5]
	return {slot = q[0], part = p}
static func number(a: String) -> String:
	var q := a.split("_"); var no: String = str(Plan.LOTS[q[0]].no); return no if q.size() < 2 else (no + " upstairs" if q[1] == "B" else "flat " + q[1].trim_prefix("n"))
