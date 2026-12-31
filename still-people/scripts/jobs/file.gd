class_name JobFile
extends Job
## Personal history. What Weller has on you, what Carbon Hill has on you, and the date on the back of the photograph, which is a year from now.
var twin: NPC; var seen := false
const NEED := 4
func _init() -> void: id = "file"
func data() -> Dictionary: return {place = "Weller County Correctional", me = true, n = "Held For", by = "A personal matter.", order = "", lead = "The hatch in the yard behind Weller Television goes back down to the prison. They photographed you there, and it came out blank.",
	about = "Weller held you in a cell that was not there the day before, under a name that fits you like a borrowed coat. You were a person before that. Somebody will have written it down.",
	ends = {taken = "You took your file out of the drawer. It has your name on it, and it is yours.", blank = "You left the photograph blank. There is a file on you at Weller, and there is nobody in it.", one = "There were two of you in the room. You are the one who walked out."}}
func bg() -> String: return Past.id()
func note_office() -> String: return {registry = "You typed this yourself. Your initials are in the corner of your own birth.", tenant = "Eleven addresses, each crossed out in the same ink. Then WELLER. Then this one, not crossed out yet.", convict = "Sentence: four years. Served: five. Nobody queried the fifth. You didn't either.", local = "Your first school is down as Alder Street. So is your last. There is a gap in between, one year long."}.get(bg(), "One card. Your date of birth, and under it, in a different hand: SEE OTHER CARD. There is no other card.")
func facts() -> Array: return [["photo", "Intake, Weller: your photograph is of an empty chart. On the back: born Carbon Hill, parents living, dated a year from now."], ["register", "The register at Weller: the signature under your admission is yours."], ["office", "The Address Office card: " + note_office()], ["tape", "Weller Television has a tape labelled 41. It is you, being interviewed, tired, a year older."], ["cell", "Yuri's neighbour keeps a cell list for B wing. You are on it. REASON: PENDING."], ["letter", "A letter in your handwriting, returned to sender, postmarked Weller, next year."]]
func ways() -> Array:
	var e: bool = (q().know as Array).size() >= NEED; var w := "%d things known (%d so far)" % [NEED, (q().know as Array).size()]; return [["Take the file", "Stand under the lamp again and say who you are. People will be able to look you up.", e, w], ["Leave it blank", "Let the photograph stay empty. Nobody can hold what they cannot describe.", e, w], ["There is one too many", "Whoever is in next year's photograph is already down there. It need not be them that leaves.", e, w]]
func whens() -> Array: return [["Wait for midnight", 0.0]]
func ready_() -> bool: return on() and (q().know as Array).size() >= NEED
func obj() -> String: return "Stand under the lamp at Intake, at Weller. The hatch is in the yard behind Weller Television." if ready_() else "Find out who you were. (%d of %d)" % [(q().know as Array).size(), NEED]
func targets() -> Array:
	if p.zone.begins_with("pen_"): return [[level.mark("pen_stand"), "The lamp"]] if ready_() else [[level.mark("pen_drawer"), "Drawer"], [level.mark("pen_file"), "Register"]]
	var o := [[level.mark("tv_yard"), "Hatch"]]; if not knows("office"): o.append([level.mark("office_in"), "Address Office"])
	return o
func setup() -> void:
	twin = null; if Finds.has("apt2_n13"): _quiet("cell")
	if Finds.has("s5"): _quiet("letter")
	if Game.flag("pen_photo"): _quiet("photo")
	if Game.count("hands") == 0: Game.give("hands", 1, true)
	level.doors.pen_prop.locked = false; level.doors.pen_c41.locked = true; _pen()
	st.add(level.off("tv_yard", Vector3(-1.6, .1, .4)), "Lift the hatch", down, "grille_hatch", {r = 1.9}); st.add("pen_out", "Climb out", func() -> void: Game.setf("pen_up"); await J.go("tv_side"), "", {r = 1.9})
	st.add("pen_drawer", "Look for your photograph", photo, "", {r = 1.6}); st.add("pen_file", "Read the register", register, "", {r = 1.6})
	st.add(level.off("office_in", Vector3(1.4, 1.0, -.4)), "Look yourself up", office, "", {r = 1.7, cond = func() -> bool: return not knows("office")})
	st.add(level.off("tv_stand", Vector3(-1.3, 1.1, .2)), "Ask for the tape marked 41", tape, "", {r = 1.6, cond = func() -> bool: return on() and not knows("tape")})
	st.add("pen_stand", "Stand under the lamp", lamp, "", {r = 1.7, cond = ready_})
func _quiet(k: String) -> void:
	if done(): return
	if not knows(k): (q().know as Array).append(k); if q().st == "": q().st = "on"
func _pen() -> void: # what is left of that night
	var how_ := str(Game.s.flags.get("pen_count", "")); var lit := how_ in ["forty", "self"]
	for i in 7: LightField.set_group("pen_%d" % i, lit)
	LightField.set_group("pen_red", not lit)
	if how_ == "self": st.out_._people_self()
func down() -> void: await J.go("pen_out"); if str(Game.s.flags.get("pen_count", "")) == "" and Game.flag("from_weller") and st.out_.count == null: st.out_._count()
func photo() -> void: await st.words([["", "Forty photographs. The forty-first envelope has one of the height chart. The light has gone round somebody who was not there."], ["", "On the back: BORN CARBON HILL. PARENTS LIVING. SEE WELLER TELEVISION. The date is a year from now."]]); _find("photo", "My photograph at Weller is blank. On the back: born Carbon Hill, parents living. Dated a year from now.")
func register() -> void: await st.words([["", "The page for that night. Forty names in the officer's hand. Then a line in chalk, and an admission, properly signed for, by the person being admitted."], ["", "It is your signature. You do the last letter like that. You have never told anybody why."]]); _find("register", "I signed myself into Weller. The signature is mine.")
func office() -> void: await st.words([["", "The drawer sticks at the letter you want."], ["", note_office()]]); _find("office", "The Address Office card: " + note_office())
func tape() -> void: await st.words([["Weller Television", "Forty-one? That's not been shot yet. ...No, here it is. It's in the machine. It's warm."], ["You, on the set", "I went back. That's what nobody tells you, you have to go back and sign. If I don't sign, there's no forty-one, and if there's no forty-one I never got out."], ["You, on the set", "If that's me watching: it's all right. The hat was a mistake."]]); _find("tape", "Tape 41 at Weller Television is me, a year from now, explaining that I will have to go back and sign the register.")
func _find(k: String, note: String) -> void:
	if q().st == "": begin()
	learn_(k, note)
func lamp() -> void:
	st._hold(null); await st.ui.fade_to(1, .25); st.ui.end_talk(); p.place(level.mark("pen_stand") + Vector3.UP * .05, 0.0); if is_instance_valid(twin): twin.queue_free()
	twin = st.who("twin", "june", "pen_plate", PI, "res"); twin.model.set_recipe(Game.s.recipe.duplicate(true)); twin.title = People.you(); twin.frozen = true; twin.position.x += .7; await get_tree().create_timer(.4).timeout; st.shot(twin, 1.9); await st.ui.fade_to(0, .5); var Y := "You, next year"
	await hears(twin, Y, ["Hold still. It comes out blank if you decide halfway.", {registry = "You'll want it filed. I did. I'd typed so many of other people's.", tenant = "It's a room with your name on the door and nobody asks for the rent. You'd have taken it as well.", convict = "They let you out a year late and you thought you owed them it. You don't. I've checked.", local = "Mum still lays a place. She thinks you're at the shop."}.get(bg(), "I looked for the other card. There isn't one. That's not sad. It's just room."), "Somebody has to be on the forty-first line, or there's no forty-first cell, and you never get out of it. So I came back and signed. That's all it is. It isn't a punishment. It's bookkeeping."])
	var c: int = await st.ask(twin, Y, "What do you want it to say?", ["My name. Give me the file.", "Nothing. Leave it blank.", "There's only going to be one of us."]); match c:
		0:
			await hears(twin, Y, ["There. That's a good one of you. I look dreadful in mine."]); Legend.move("known", 20); Legend.move("trust", 12); Legend.move("mystery", -18); st.ui.end_talk(); _end("taken"); Game.setf("has_file"); town.news("Local person returns after a year", "%s, born in Carbon Hill, is reported to have been here all along. A place had been laid." % str(Game.s.recipe.get("name", "A resident")), 2)
		1: await hears(twin, Y, ["Good. I'd hoped. It's lonely, but it's very hard to be sent a bill."]); Legend.move("mystery", 24); Legend.move("known", -12); st.ui.end_talk(); _end("blank"); Game.setf("no_file")
		2:
			await hears(twin, Y, ["Ah. I did wonder which year it would be."]); st.ui.end_talk(); st._free(twin); twin.kind = "rival"; twin.cfg = NPC.KIND.rival.duplicate(); twin.cfg.atk = (twin.cfg.atk as Array).filter(func(a: Dictionary) -> bool: return not a.get("trick", false)); twin.hostile = true; twin.max_hp = 130.0; twin.hp = 130.0; twin.max_posture = 70; twin.frozen = false; twin.remove_from_group("res"); twin.add_to_group("foe"); twin.model.set_held(Game.WEAPONS[Game.s.weapon].mesh); twin.hostile_wake(p.global_position); twin.set_meta("own", true); st.ui.hud.boss = twin
			twin.died.connect(func(_x: Fighter) -> void: st.ui.hud.boss = null; Legend.move("fear", 16); Legend.move("strange", 16); Legend.move("notoriety", 8); _end("one"); Game.note("I put next year's one down at Weller. The register has a line on it with nobody to sign. Nothing has happened yet. It has a year.")); return
	st._free(twin); await st.ui.fade_to(1, .3); if is_instance_valid(twin): twin.queue_free(); twin = null
	await st.ui.fade_to(0, .5)
func _end(h: String) -> void:
	Game.s.pieces.append({slot = "outer", name = "The coat from box 41", part = {id = "cardigan", c1 = "#8a8578", c2 = "#c8452c", mat = "knit", pat = ""}, from = "file"}); Game.tell("Put away in your drawer at the booth: the coat from box 41", "note"); close(h, 2)
