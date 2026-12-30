class_name Locals
extends RefCounted
## Everybody else in Carbon Hill. A household, a job, a way of dressing, somebody they call on, and two things they are likely to say.
## [id, name, sex, age, lot, job, clothes, friend's lot, skin, hair, hair colour, [lines], extras]
## Their days are not written here: they are made each morning out of the job, the day of the week and the person (see Days).
const P := [
	["walt", "Walter Lindqvist", "m", 71, "n1", "retired", "old", "s2", 0, "receding", "#c8c0c0", ["That car's done eleven miles since ninety-one and I've washed every one of them.", "Peg says it's clean. Peg doesn't see what I see in the paint."], {love = "car"}],
	["peg", "Peg Lindqvist", "f", 69, "n1", "retired", "old", "b13", 0, "bun", "#d8d0c8", ["He's out there with that sponge. Let him. It's quiet in here.", "The delphiniums came up the wrong blue. I didn't plant a wrong blue."], {love = "garden"}],
	["samuel", "Samuel Okafor", "m", 44, "n2", "bank", "office", "o1", 5, "short", "#1c1418", ["The bank's had four customers this week. Two of them opened accounts for people who aren't born.", "I count the drawer three times. It's the third count that worries me."], {}],
	["grace", "Grace Okafor", "f", 41, "n2", "clinic", "smart", "s4", 5, "curls", "#1c1418", ["If you ever feel you've been discharged already, come straight in.", "Tobi's got a new friend. I've laid a place. Nobody's come."], {}],
	["ada", "Ada Okafor", "f", 16, "n2", "teen", "teen", "b1", 5, "ponytail", "#1c1418", ["Kasia gets us free credits if we don't tell her dad.", "Everyone here is so old. Even the ones who aren't."], {kid = 1}],
	["tobi", "Tobi Okafor", "m", 9, "n2", "kid", "kid", "s4", 5, "short", "#1c1418", ["Marcus can hit the hoop from the road. I've seen it twice.", "There's a kid in the drain. He's fine. He lives there."], {kid = 1}],
	["dale", "Dale Rusk", "m", 52, "s1", "idle", "work", "w2", 2, "slick", "#4a3a34", ["Nineteen years on that mill gate. They still pay me. I don't ask who.", "You sit on a porch long enough, you see everybody twice."], {love = "porch"}],
	["irma", "Irma Tull", "f", 66, "s2", "retired", "old", "n1", 3, "bun", "#8a8078", ["Four pupils left. One of them practises beautifully. I've never seen his hands.", "I don't mind the noise. I mind when it's in time."], {love = "garden"}],
	["don", "Don Merriweather", "m", 40, "s3", "still", "smart", "", 0, "slick", "#5a3a20", ["Hello! Lovely day. We do like a lovely day.", "We're very happy here. We were very happy at the last one."], {}],
	["donna", "Donna Merriweather", "f", 40, "s3", "still", "smart", "", 0, "bob", "#5a3a20", ["Hello! Lovely day. We do like a lovely day.", "Do come to supper. We haven't decided which."], {}],
	["renee", "Renee Baptiste", "f", 34, "s4", "till", "uniform", "n2", 6, "ponytail", "#1c1418", ["Paper or plastic. Those are the only questions I take on shift.", "Some fella buys one tin of peaches every day. Pays with the same dollar."], {}],
	["opal", "Opal Baptiste", "f", 70, "s4", "retired", "old", "b9", 6, "curls", "#b8b0a8", ["Sit up straight, somebody might be looking. Somebody is.", "My mother's house is three streets over. It was, anyhow."], {love = "porch"}],
	["marcus", "Marcus Baptiste", "m", 10, "s4", "kid", "kid", "n2", 6, "short", "#1c1418", ["Bet you a quarter I can make it from here.", "Grandma says don't talk to the Office. Are you the Office?"], {kid = 1, love = "hoop"}],
	["harold", "Harold Finkel", "m", 60, "s5", "mail", "post", "", 1, "receding", "#8a8078", ["Thirty-one boxes, and one that isn't on the list. I deliver it anyway. It's always empty next day.", "Neither snow nor rain. Nobody said a thing about whatever that was on Quarry Road."], {}],
	["miriam", "Miriam Finkel", "f", 58, "s5", "press", "smart", "s2", 1, "bob", "#8a7868", ["We print what happened. If you want what's going to happen, that's the back page.", "Harold walks nine miles a day and never gets further than Birch Lane."], {}],
	["rick", "Rick Dunne", "m", 29, "s6", "garage", "work", "b7", 1, "short", "#6a4028", ["Shelly's mad at me. I haven't done it yet, whatever it is.", "Brought in a wagon with no engine. Drove in, mind you."], {}],
	["shelly", "Shelly Dunne", "f", 27, "s6", "waitress", "uniform", "b8", 1, "long", "#c8a060", ["Coffee's on. Coffee's always on. I don't remember putting it on.", "He's a good man. He's just never been good at a time I needed it."], {}],
	["virgil", "Virgil Stamp", "m", 64, "w2", "scrap", "rough", "s1", 2, "receding", "#77706c", ["Folks throw out the damnedest things. Threw out a door last week. It was locked.", "Everything's worth something by the pound."], {}],
	["tansy", "Tansy Crewe", "f", 37, "w3", "woods", "rough", "", 0, "long", "#8a4a28", ["The woods are fine. It's the edge you want to mind.", "I found a path up past Quarry Road that wasn't there Sunday. I didn't take it. I'm telling you so somebody knows."], {}],
	["stan", "Stan Kowalczyk", "m", 47, "b1", "pizza", "uniform", "b12", 0, "receding", "#4a3428", ["Somebody orders a large to the burned house every Friday. Somebody pays.", "Dough knows the weather before I do."], {}],
	["basia", "Basia Kowalczyk", "f", 45, "b1", "home", "casual", "b12", 0, "ponytail", "#c8a060", ["Olek's drawing the same man every day. He's getting better at him.", "I hang the wash at nine. By ten it's in a different order."], {love = "laundry"}],
	["kasia", "Kasia Kowalczyk", "f", 17, "b1", "arcade", "teen", "n2", 0, "long", "#c8a060", ["High score on machine four is a Mr Nobody. We've never had a machine four.", "I'm on break. I'm always on break. That's the job."], {kid = 1}],
	["olek", "Olek Kowalczyk", "m", 8, "b1", "kid", "kid", "b3", 0, "short", "#c8a060", ["Wanna see him? I drew him with his hat on this time.", "You're not in my book yet. Hold still."], {kid = 1}],
	["eunice", "Eunice Park", "f", 62, "b2", "suds", "smart", "b13", 1, "bob", "#2a2024", ["Machine six takes one sock. I've stopped arguing.", "Clean clothes, clean start. That's what the sign was going to say."], {}],
	["joon", "Joon Park", "m", 64, "b2", "runner", "sport", "b9", 1, "short", "#8a8078", ["Four miles every morning. Same four. They're getting longer.", "Doctor says run. Doctor didn't say from what."], {}],
	["hector", "Hector Delgado", "m", 39, "b3", "painter", "work", "b7", 3, "short", "#1c1418", ["I painted that wall Tuesday. It's the old colour again. I get paid by the coat, so.", "Give me a straight edge and a house that stays put."], {}],
	["luz", "Luz Delgado", "f", 36, "b3", "till2", "uniform", "b1", 3, "bun", "#1c1418", ["We're out of candles again. Everyone's having birthdays, or nobody's saying.", "You want the good bread, come before nine."], {}],
	["mateo", "Mateo Delgado", "m", 11, "b3", "kid", "kid", "s4", 3, "curls", "#1c1418", ["Ghost rules: you're out if it touches you, and you're out if it doesn't.", "Sofia follows me everywhere. That's not Sofia, though. Sofia's inside."], {kid = 1}],
	["sofia", "Sofia Delgado", "f", 7, "b3", "kid", "kid", "b1", 3, "ponytail", "#1c1418", ["I'm the queen of the climbing frame until supper.", "The slide's warm even when it's cold out."], {kid = 1}],
	["clyde", "Clyde Womack", "m", 55, "b4", "guard", "guard", "", 5, "buzz", "#5a5450", ["I guard a shed full of nothing. You'd be surprised who turns up for it.", "Night work's fine. It's the mornings that have got strange."], {}],
	["pruitt", "Miss Pruitt", "f", 80, "b5", "still", "old", "", 0, "bun", "#efe8e0", ["Is it still Thursday? Good.", "You've grown. Or I've sat down."], {}],
	["ken", "Ken Tanaka", "m", 35, "b6", "tv", "office", "", 1, "short", "#1c1418", ["Channel Nine goes off at two. I'm the one who switches it off. That's how I know.", "The mast hums in E flat. I tune my guitar to it. Everybody within a mile does, they just don't know."], {}],
	["mai", "Mai Tanaka", "f", 33, "b6", "dogwalk", "sport", "b9", 1, "ponytail", "#1c1418", ["Biscuit won't go past the Merriweathers'. I've stopped making him.", "He knew you were round the corner a full minute ago."], {dog = "dog"}],
	["pat", "Pat Doyle", "m", 48, "b7", "garage", "work", "s6", 0, "slick", "#8a4a28", ["It's never the carburettor. People want it to be the carburettor.", "Bring it round the back. If it's still ticking, don't."], {}],
	["fiona", "Fiona Doyle", "f", 46, "b7", "home", "casual", "b15", 0, "curls", "#a04a28", ["That's my third basket this week. There are three of us and one's always out.", "Connor! No, that's not him either."], {love = "garden"}],
	["connor", "Connor Doyle", "m", 17, "b7", "teen", "teen", "b1", 0, "long", "#a04a28", ["I'm not doing anything. That's literally what I'm doing.", "Went in the mill once. Lights came on for me. Like, politely."], {kid = 1}],
	["lou", "Lou Ferrante", "m", 58, "b8", "thrift", "old", "s1", 2, "slick", "#5a5450", ["That coat's had four owners. Three of them came back for it.", "Try it on. If it says a name that isn't yours, put it back."], {}],
	["nia", "Nia Brooks", "f", 26, "b8", "video", "casual", "apt3", 5, "afro", "#1c1418", ["Be kind, rewind. Some of them rewind themselves now.", "We've one tape that's just this street. No box. Four-star rental."], {}],
	["jess", "Jess Kim", "f", 27, "b8", "press2", "smart", "s6", 1, "short", "#1c1418", ["I'm writing up the noises. My editor says call them 'developments'.", "Can I quote you? I already have."], {}],
	["mort", "Mort Abernathy", "m", 68, "b9", "retired", "old", "n1", 0, "receding", "#c8c0c0", ["Ruth walks the dog. I walk to the bench. We've both got standards.", "I read the paper back to front. You get to the war last."], {love = "bench"}],
	["ruth", "Ruth Abernathy", "f", 67, "b9", "dogwalk", "old", "b2", 0, "curls", "#d8d0c8", ["Admiral, leave it. He's found something. He's always found something.", "We go round by the Commons. He likes the people."], {dog = "dog_grey"}],
	["gil", "Gil Hatch", "m", 44, "b11", "watcher", "rough", "", 1, "long", "#6a5a4a", ["Every light in the sky last night, I counted. Then I counted this morning.", "I've got forty hours of nothing on tape. It's a very particular nothing."], {}],
	["celia", "Celia Moreno", "f", 38, "b12", "cook", "uniform", "b1", 3, "bun", "#2a1812", ["Eggs any way. Don't ask for 'the usual' unless you've had it.", "The hatch bell rings on its own. I send out toast. It comes back eaten."], {}],
	["ramon", "Ramon Moreno", "m", 40, "b12", "loader", "work", "b3", 3, "buzz", "#1c1418", ["Boxes come in marked fragile. They're never the heavy ones. They're never the light ones either.", "Move a man's whole house and you learn what he was hiding from himself."], {}],
	["inma", "Inma Moreno", "f", 13, "b12", "kid", "teen", "b1", 3, "long", "#2a1812", ["I'm timing how long till someone says something normal. Go on.", "I'm nearly fourteen. I've been nearly fourteen for ages."], {kid = 1}],
	["edith", "Edith Loomis", "f", 74, "b13", "retired", "old", "b2", 0, "rollers", "#d8d0c8", ["Frank's asleep in the chair. I check. He's been asleep since the news.", "I've a cake in. It's nobody's birthday, but it will be."], {love = "porch"}],
	["frank", "Frank Loomis", "m", 76, "b13", "retired", "old", "b9", 0, "receding", "#d8d0c8", ["Built this fence in sixty-six. Built it again in sixty-seven. Same fence.", "Knees say rain. Knees said rain in the drought."], {love = "fix"}],
	["dwayne", "Dwayne Tibbs", "m", 31, "b14", "substation", "work", "", 6, "short", "#1c1418", ["Town draws more power at three in the morning than it does at supper. You tell me.", "If it hums, don't lean on it."], {}],
	["janet", "Janet Farrow", "f", 42, "b15", "council", "office", "b7", 0, "bob", "#7a4a30", ["The council has received your complaint. The council receives everybody's complaint.", "There's a line in the budget called 'the other school'. I just sign it."], {}],
	["bill", "Bill Farrow", "m", 45, "b15", "bank", "office", "n2", 0, "receding", "#5a3a28", ["I'm in loans. People borrow the strangest amounts. To the penny, always.", "Toby's got a match Saturday. He says I'm playing."], {}],
	["holly", "Holly Farrow", "f", 14, "b15", "kid", "teen", "b1", 0, "ponytail", "#7a4a30", ["Inma and me are starting a paper. Real news. Like who's dead but still driving.", "Dad thinks I'm at practice. There's no practice."], {kid = 1}],
	["toby", "Toby Farrow", "m", 7, "b15", "kid", "kid", "b3", 0, "short", "#a07848", ["My tooth came out and I got a dollar and a different tooth.", "You walk funny. I like it."], {kid = 1, love = "hoop"}],
	["charles", "Charles Prescott", "m", 55, "o1", "bank", "posh", "c2", 0, "slick", "#8a8078", ["I've lent money to every house on this street. I'm fond of them.", "Mrs Ellery banks elsewhere. I have never found out where."], {}],
	["vivian", "Vivian Prescott", "f", 52, "o1", "leisure", "posh", "c2", 0, "bun", "#d8c0a0", ["Lorraine's having people over. She's always having people over. Has anyone counted them back out?", "We don't go to the Ellerys'. One gets asked. One doesn't go."], {love = "garden"}],
	["blair", "Blair Prescott", "f", 18, "o1", "teen", "teen", "c1", 0, "bob", "#d8c0a0", ["I'm leaving in the fall. I've been leaving in the fall for a while.", "Daddy's car knows the way to the mill. I don't."], {}],
	["amrita", "Dr Amrita Sen", "f", 47, "c1", "clinic", "office", "c4", 3, "long", "#1c1418", ["Off duty, I don't look at people's hands. I'm off duty. What happened to your hands?", "Three patients this month with no fingerprints. Very polite, all of them."], {}],
	["neel", "Neel Sen", "m", 49, "c1", "tv", "office", "", 3, "slick", "#3a3434", ["We go out live. I don't know why the tapes have it a day early.", "There's a presenter on the late show I've never hired. Good ratings."], {}],
	["priya", "Priya Sen", "f", 14, "c1", "kid", "teen", "c4", 3, "long", "#1c1418", ["Dad says I can't watch his channel. That's how I know it's good.", "Mr Ashworth waves with the wrong arm. Watch him."], {kid = 1}],
	["grant", "Grant Haverford", "m", 50, "c2", "leisure", "posh", "o1", 0, "slick", "#6a5a4a", ["Grill's on at six. Bring nothing. Bring yourself, if that's what you've got.", "I sold the mill in eighty-nine. I still get the electricity bill."], {love = "grill"}],
	["lorraine", "Lorraine Haverford", "f", 48, "c2", "leisure", "posh", "c4", 0, "curls", "#c87848", ["Twelve for supper, and I only asked nine. That's a success, isn't it?", "You must come. Everyone who comes, comes again."], {love = "garden"}],
	["ashworth", "Mr Ashworth", "m", 60, "c3", "still", "posh", "", 0, "receding", "#efe8e0", ["Good evening. It is evening.", "I was just about to go in. I have been just about to go in."], {}],
	["tim", "Tim Walsh", "m", 37, "c4", "home", "casual", "c1", 0, "short", "#8a4a28", ["Erin earns it, I iron it. Best deal I ever made.", "Twins. We had a scan. The scan said one. Doctor laughed. I laughed."], {love = "car"}],
	["erin", "Erin Walsh", "f", 36, "c4", "wire", "office", "c1", 0, "long", "#8a4a28", ["Cable and Wire, how may I direct your silence. Sorry. Habit.", "Half the lines in this town go to a building that was pulled down."], {}],
	["maeve", "Maeve Walsh", "f", 8, "c4", "kid", "kid", "b3", 0, "long", "#a04a28", ["Finn's the copy. Don't tell him.", "We've got a den. It's got another den in it."], {kid = 1}],
	["finn", "Finn Walsh", "m", 8, "c4", "kid", "kid", "b3", 0, "short", "#a04a28", ["Maeve says I'm the copy. She says it at the same time I do.", "Want to see a dead bee? It got better."], {kid = 1}],
	["lamar", "Lamar Hodge", "m", 28, "apt1", "arcade", "casual", "apt3", 6, "afro", "#1c1418", ["Quarters only. The machine by the door takes something else. Don't feed it.", "I opened this place for the kids. The kids went home at ten. So who's playing?"], {}],
	["coretta", "Coretta Hodge", "f", 63, "apt1", "retired", "old", "apt2", 6, "bun", "#8a8078", ["Third floor, and I know every footstep on those stairs. There's a new one.", "Lamar works too hard. He gets that from nobody."], {love = "bench"}],
	["yuri", "Yuri Belov", "m", 45, "apt1", "janitor", "work", "apt2", 0, "buzz", "#6a5a4a", ["Twenty-eight flats. Twenty-nine electricity meters.", "I sweep the leaves. The leaves are from trees we do not have."], {}],
	["deb", "Deb Sloan", "f", 39, "apt1", "suds2", "uniform", "apt3", 1, "ponytail", "#5a3a28", ["Folding's peaceful. You don't have to believe anything to fold a towel.", "Andre's a good kid. He's a quiet kid. He's too quiet. Andre!"], {}],
	["andre", "Andre Sloan", "m", 12, "apt1", "kid", "kid", "apt2", 1, "short", "#5a3a28", ["Me and Jamal are mapping the vents.", "I can hold my breath for a minute and nine. It's for a reason."], {kid = 1}],
	["meilin", "Mei-Lin Zhao", "f", 22, "apt1", "student", "casual", "", 1, "long", "#1c1418", ["Folklore. It's a real degree. This is a real town. I'm fairly sure about one of those.", "Everyone tells me the same story and swears it happened to them. It did, I think."], {}],
	["rosa", "Rosa Bianchi", "f", 71, "apt2", "retired", "old", "apt1", 2, "bun", "#a8a098", ["In my day the playground was a pond. In my mother's day the pond was a playground.", "Eat something. You look like a photograph."], {love = "wash"}],
	["vince", "Vince Bianchi", "m", 50, "apt2", "pizza", "uniform", "apt1", 2, "receding", "#3a2a20", ["Twenty minutes or it's free. It's been twenty minutes since four o'clock.", "Ma's on the bench. If you see her, she's eaten."], {}],
	["tasha", "Tasha Vane", "f", 24, "apt2", "tv", "smart", "c1", 5, "bob", "#1c1418", ["I read the weather. I don't choose it. People shout at me in the Sav-Mor.", "They dub my laugh. I've never laughed on air."], {}],
	["bo", "Bo Tillery", "m", 33, "apt2", "busker", "rough", "apt3", 0, "long", "#8a7050", ["Know any songs with no ending? I know one. That's the trouble.", "Spare a coin and I'll play you something you've forgotten."], {}],
	["kendra", "Kendra Miles", "f", 30, "apt2", "cleaner", "work", "apt1", 6, "bun", "#1c1418", ["I do the offices after hours. There's one floor I do that isn't on the lift.", "People leave notes for me. 'Please don't move the chair.' I never move the chair."], {}],
	["jamal", "Jamal Miles", "m", 14, "apt2", "teen", "teen", "apt1", 6, "short", "#1c1418", ["Andre says the vents go down further than the building.", "First to twenty-one. Loser goes in the laundry room."], {kid = 1, love = "hoop"}],
	["abe", "Abe Kessler", "m", 77, "apt3", "chess", "old", "apt2", 1, "receding", "#efe8e0", ["I play myself. I'm down two games.", "Sit. White moves first. White moved while you were walking over."], {love = "bench"}],
	["simone", "Simone Archer", "f", 35, "apt3", "video", "casual", "b8", 5, "short", "#1c1418", ["Late fees are how I met everybody in this town.", "A man returned a tape we hadn't lent him yet. Due back Thursday."], {}],
	["derek", "Derek Poole", "m", 41, "apt3", "garage", "work", "apt1", 0, "receding", "#4a3a30", ["Heard Pat say it's never the carburettor. It was the carburettor.", "Got a car in that only turns left. Fella says it was like that in the dream."], {}],
	["wanda", "Wanda Krol", "f", 44, "pfl", "hallkeeper", "casual", "", 0, "curls", "#8a4a28", ["Union Hall's open evenings. There's soup. There's always somebody left over.", "We put out forty chairs. We put forty away. Thirty-nine people."], {}],
	["cy", "Cy Bloom", "m", 46, "pfl", "arcade", "rough", "", 1, "long", "#5a5450", ["I fix the machines. I don't play them. You'd understand if you'd seen inside.", "The claw's rigged. It's rigged to let you win. Think about that."], {}],
	["moth", "Moth", "f", 43, "hut", "scrap2", "rough", "", 0, "buzz", "#8a8078", ["That's not my real name. My real name's in a drawer at the Office.", "I'll trade you. Not for that. For the other thing. You'll know."], {}],
	["ozzie", "Ozzie Grubb", "m", 57, "apt1", "sweeper", "work", "apt3", 2, "receding", "#6a5a4a", ["Jubilee Avenue, both sides, before noon. Then the wind does it back.", "Found a wedding ring in the drain. Found another. Eleven so far. Same initials."], {}],
	["bettina", "Bettina Frost", "f", 49, "apt3", "papers", "casual", "apt2", 0, "bob", "#a8603a", ["Courier! Read all about it! Go on, somebody has to.", "Tomorrow's edition's in the box as well. I don't sell that one."], {}],
	["leroy", "Leroy Banks", "m", 38, "apt2", "bus", "guard", "apt1", 6, "short", "#1c1418", ["I drive the number four. I drive it. Whether it stops is up to it.", "Last seat at the back's always warm."], {}]]
static var _by := {}
static func all() -> Dictionary:
	if _by.is_empty():
		for q: Array in P:
			var d := {id = q[0], n = q[1], sex = q[2], age = q[3], home = q[4], job = q[5], style = q[6], friend = q[7], skin = q[8], hair = q[9], hc = q[10], talk = q[11]}; d.merge(q[12]); _by[q[0]] = d
	return _by
# ---------------------------------------------------------------- clothes
## top, over it, legs, feet: off the same rack the workshop uses
const WEAR := {
	old = {m = [["White shirt", "Golf shirt", "Plaid flannel", "Holiday shirt"], ["Beige cardigan", "Argyle cardigan", "", "Tweed jacket"], ["Grey slacks", "Khakis", "Corduroys"], ["Loafers", "Brown oxfords", "House slippers"]], f = [["Floral blouse", "Lace blouse", "White shirt"], ["Beige cardigan", "", "Argyle cardigan"], ["Wool skirt", "Long floral skirt", "Grey slacks"], ["Strap shoes", "Loafers"]]},
	office = {m = [["White shirt", "Pinstripe shirt"], ["Navy blazer", "Pinstripe suit jacket", "Trench coat"], ["Suit trousers", "Grey slacks"], ["Black oxfords", "Brown oxfords"]], f = [["Lace blouse", "White shirt", "Black turtleneck"], ["Navy blazer", "Pinstripe suit jacket", "Wool overcoat"], ["Wool skirt", "Suit trousers"], ["Loafers", "Strap shoes"]]},
	smart = {m = [["White shirt", "Argyle sweater"], ["Corduroy jacket", ""], ["Khakis"], ["Loafers"]], f = [["Floral blouse", "Striped sweater", "Black turtleneck"], ["Beige cardigan", "Corduroy jacket", ""], ["Pleated skirt", "Grey slacks", "Wool skirt"], ["Loafers", "Strap shoes"]]},
	work = {m = [["Blue work shirt", "Thermal top", "Grey sweatshirt", "Green flannel"], ["Work jacket", "Down vest", ""], ["Blue jeans", "Work trousers", "Overalls"], ["Work boots"]], f = [["Blue work shirt", "Thermal top"], ["", "Down vest"], ["Overalls", "Work trousers"], ["Work boots"]]},
	rough = {m = [["Undershirt", "Plaid flannel", "Black T-shirt"], ["Work jacket", "Leather jacket", "Denim jacket"], ["Corduroys", "Blue jeans", "Black jeans"], ["Work boots", "Canvas high-tops"]], f = [["Thermal top", "Green flannel"], ["Work jacket", "Denim jacket"], ["Work trousers", "Blue jeans"], ["Work boots", "Rubber boots"]]},
	casual = {m = [["Ringer T-shirt", "Grey sweatshirt", "Holiday shirt", "Plaid flannel"], ["Denim jacket", "", "Windbreaker"], ["Blue jeans", "Khakis"], ["White sneakers", "Loafers"]], f = [["Striped sweater", "Ringer T-shirt", "Floral blouse"], ["Denim jacket", "", "Beige cardigan"], ["Blue jeans", "Long floral skirt", "Khakis"], ["White sneakers", "Sandals"]]},
	uniform = {m = [["White T-shirt", "White shirt"], ["Kitchen apron"], ["Black jeans", "Grey slacks"], ["White sneakers"]], f = [["Ringer T-shirt", "White shirt"], ["Kitchen apron"], ["Black jeans", "Wool skirt"], ["White sneakers"]]},
	teen = {m = [["Black T-shirt", "Hooded sweatshirt", "League shirt"], ["", "Denim jacket", "Leather jacket"], ["Black jeans", "Blue jeans"], ["Canvas high-tops"]], f = [["Black T-shirt", "Red hoodie", "Striped sweater"], ["", "Denim jacket", "Yellow puffer"], ["Blue jeans", "Pleated skirt", "Black jeans"], ["Canvas high-tops"]]},
	kid = {m = [["White T-shirt", "Red hoodie", "Striped sweater"], ["", "Puffer jacket", ""], ["Denim shorts", "Sweatpants", "Blue jeans"], ["White sneakers", "Canvas high-tops"]], f = [["Striped sweater", "Ringer T-shirt", "Red hoodie"], ["", "Yellow puffer", ""], ["Overalls", "Pleated skirt", "Denim shorts"], ["White sneakers", "Strap shoes"]]},
	sport = {m = [["White T-shirt", "Thermal top"], ["Windbreaker"], ["Sweatpants"], ["Running shoes"]], f = [["Ringer T-shirt"], ["Windbreaker", ""], ["Cycling shorts", "Sweatpants"], ["Running shoes"]]},
	posh = {m = [["Pinstripe shirt", "Black turtleneck"], ["Velvet jacket", "Tweed jacket", "Navy blazer"], ["Suit trousers", "Corduroys"], ["Black oxfords", "Loafers"]], f = [["Lace blouse", "Black turtleneck"], ["Fur coat", "Velvet jacket", "Wool overcoat"], ["Wool skirt", "Suit trousers"], ["Strap shoes", "Loafers"]]},
	guard = {m = [["Blue work shirt"], ["Navy blazer"], ["Suit trousers"], ["Black boots"]], f = [["Blue work shirt"], ["Navy blazer"], ["Suit trousers"], ["Black boots"]]},
	post = {m = [["Blue work shirt"], [""], ["Suit trousers"], ["Black oxfords"]], f = [["Blue work shirt"], [""], ["Suit trousers"], ["Black oxfords"]]}}
const DYE := ["#8a1f2b", "#c8602c", "#d8a840", "#6f8f4a", "#2f6f5c", "#2f7f8a", "#36506e", "#5a4a78", "#8c4a62", "#a07048", "#8a8a90", "#b8a888", "#5a7a9a", "#7a3a34"]
static var _rack := {}
static func recipe(id: String) -> Dictionary:
	if _rack.is_empty(): for g: String in Recipe.rack(): for q: Array in Recipe.rack()[g]: _rack[q[0]] = [g, q[1]]
	var d: Dictionary = all()[id]; var rng := RandomNumberGenerator.new(); rng.seed = (id + "wear").hash(); var W: Array = WEAR[d.style][d.sex]; var sl := {}; var f: bool = d.sex == "f"; var age: int = d.age; var kid := age < 13
	for g: Array in W:
		var n: String = g[rng.randi() % g.size()]; if n == "": continue
		var it: Array = _rack[n]; var part: Dictionary = (it[1] as Dictionary).duplicate(true)
		if it[0] in ["top", "outer"] and d.style not in ["guard", "post", "uniform"] and n not in ["White shirt", "White T-shirt", "Lace blouse", "Undershirt"] and rng.randf() < .7: part.c1 = DYE[rng.randi() % DYE.size()]
		if it[0] == "shoe": sl.shoe = part
		else: sl[it[0]] = part
	if sl.get("bottom", {}).get("id", "") == "overalls": sl.erase("outer")
	if id in ["don", "donna"]: sl = {top = Recipe.part("sweater", "#c8a0b0", "#efe8cf", "argyle"), bottom = Recipe.part("trousers" if not f else "skirt", "#d8d0c0"), shoe = Recipe.part("loafer", "#efe8cf", "#efe8cf", "leather")} # they shop together
	match d.style:
		"guard": sl.hat = Recipe.part("hat_cap", "#28304a"); sl.badge = Recipe.part("badge_pin", "#e8c878")
		"post": sl.hat = Recipe.part("hat_cap", "#36506e"); sl.back = Recipe.part("acc_satchel", "#6a4a2a")
		"office": if not f: sl.neck = Recipe.part("acc_tie", DYE[rng.randi() % DYE.size()])
	if d.style in ["work", "rough"] and rng.randf() < .5: sl.hat = Recipe.part(["hat_cap", "hat_newsboy"][rng.randi() % 2], DYE[rng.randi() % DYE.size()])
	if age > 55 and rng.randf() < .55 or rng.randf() < .14: sl.glasses = Recipe.part(["eye_round", "eye_square", "eye_halfmoon"][rng.randi() % 3], ["#1c1a20", "#b8863a", "#6a4028"][rng.randi() % 3])
	if not f and age > 24 and rng.randf() < .3: sl.stache = Recipe.part("walrus", d.hc)
	if f and age > 20 and rng.randf() < .35: sl.neck = Recipe.part("acc_beads", DYE[rng.randi() % DYE.size()])
	if kid and rng.randf() < .4: sl.back = Recipe.part("back_pack", DYE[rng.randi() % DYE.size()])
	var g := func(a: float, b: float) -> float: return snappedf(rng.randf_range(a, b), .01)
	var body := {height = g.call(-.35, .45) - (.15 if f else 0.0), fat = g.call(-.6, .6), belly = g.call(-.2, .5) if age > 35 else g.call(-.4, .1), shoulders = g.call(-.3, .4) - (.3 if f else 0.0), hips = g.call(0, .4) if f else g.call(-.3, .1), leg_len = g.call(-.2, .3), hunch = clampf((age - 55) / 40.0, 0, .6)}
	if f and not kid: body.bust = g.call(.15, .45)
	if kid: body = {height = lerpf(-1.0, -.55, (age - 6) / 7.0), head = .5, shoulders = -.8, leg_len = -.45, arm_len = -.4, fat = g.call(-.4, .2)}
	elif age < 16: body.height = g.call(-.6, -.3); body.shoulders = -.4; body.fat = minf(body.fat, 0)
	var eye: String = (["eye_old", "eye_tired", "eye_soft"] if age > 58 else ["eye_wide", "eye_soft"] if kid else ["eye_tired", "eye_soft", "eye_stern", "eye_sad", "eye_narrow", "eye_wide"])[rng.randi() % (3 if age > 58 else 2 if kid else 6)]; if d.job == "still": eye = "eye_wide"
	var r := Cast.mk(d.n, body, Recipe.SKINS[d.skin], [d.hair, d.hc], eye, ["mouth_flat", "mouth_crooked", "mouth_thin", "mouth_pursed", "mouth_frown", "mouth_polite"][rng.randi() % 6] if d.job != "still" else "mouth_polite", sl, "exhausted" if age > 70 else "rigid" if d.job == "still" else ["plain", "plain", "plain", "elegant", "nervous"][rng.randi() % 5], {nose_len = g.call(-.3, .6), jaw = g.call(-.3, .3), brow = g.call(-.3, .3)}); r._key = id; return r
static var _lots := {}
static func house(lot: String) -> Array: # who lives there, in the order the book has them
	if _lots.is_empty(): for id: String in all(): _lots[all()[id].home] = _lots.get(all()[id].home, []) + [id]
	return _lots.get(lot, [])
