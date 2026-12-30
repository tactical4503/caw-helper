extends Harness
## The booth's deeper tools: search, favourites, materials by part, cut sliders, eyes, paint, outline, compare, boldness.
var c: Creator
func js() -> String: return JSON.stringify(c.r)
func _ready() -> void:
	await boot(); Game.slot = 3; Game.erase(3); main.ui.title(); await secs(.4); await press("New file"); await secs(.3); await press("File 3"); await secs(1.5); c = main.ui.screen as Creator; ok(c != null, "booth opens")
	c.r = Recipe.sanitize(Recipe.presets()["Relief"]); c.apply(); c.refresh(); await secs(.3)
	for t: String in Creator.SIMPLE: c.go(t); await secs(.15); ok(c.opts.get_child_count() > 0, "tab " + t)
	c.go("clothing"); await secs(4); await shot("clothing"); var b0 := js(); ok(Bench.find("top", "dress", "Everything", "As filed").size() > 0, "search finds dresses"); var az := Bench.find("hair", "", "Everything", "A to Z"); ok(az.size() == Recipe.options("hair").size(), "sorting loses nothing")
	Bench.wore("top", "tee"); ok(Bench.find("top", "", "Worn lately", "As filed") == ["tee"], "worn lately"); Bench._fav(Bench._list("fav", "top"), "polo", false); ok(Bench.find("top", "", "Favourites", "As filed") == ["polo"], "favourites"); ok(js() == b0, "browsing changes nothing")
	c.sub.cl = "hood"; c.go("clothing"); await secs(4); await shot("hoods"); c.setp("hood", "id", "hood_deep"); c.setp("cape", "id", Recipe.options("cape")[3]); c.refresh(); await secs(.3); await shot("hooded")
	c._mode("advanced"); for t: String in Creator.ADV: c.go(t); await secs(.15); ok(c.opts.get_child_count() > 0, "tab " + t)
	c.setp("outer", "id", ""); c.setp("top", "id", "tunic"); c.setp("hood", "id", ""); c.setp("cape", "id", ""); c.go("a_garment"); await secs(4); var P := Bench.parts_of(c.r, "top"); print("parts ", P, " cuts ", Bench.live("top", "tunic")); ok(P.size() > 0, "a tunic has parts of its own"); c.sc.scroll_vertical = 260; await secs(1); await shot("garment")
	var h0 := Bench.mark(c.r); Bench.put(c, "top", P[0], "mat", "gold"); ok(Bench.mark(Recipe.sanitize(c.r)) != h0, "one part can be gold"); c.undo(); ok(Bench.mark(c.r) == h0, "and undone")
	Bench.put(c, "top", "", "mat", "velvet"); Bench.put(c, "top", "", "pat", "pat_rose"); c.refresh(); await secs(.5); ok(JSON.stringify(Recipe.sanitize(c.r).slots.top) == JSON.stringify(c.r.slots.top), "materials survive saving")
	c.go("a_skin"); Bench._iris(c, ["l"], "pupil", "star", ""); Bench._iris(c, ["l"], "surf", "lit", ""); c.refresh(); await secs(5); c.sc.scroll_vertical = 700; await secs(1); await shot("eyes"); ok(Recipe.sanitize(c.r).iris_l.pupil == "star", "star pupil kept")
	Bench._iris(c, ["l"], "", null, ""); ok(not c.r.has("iris_l"), "the painted eye comes back"); c.go("a_paint"); Bench._paintset(c, "paint", (Paint.designs()["Sad clown"] as Array).duplicate(true)); await secs(5); await shot("paint"); ok(Recipe.sanitize(c.r).paint.size() == 4, "four layers of paint")
	c.sub.ink = "marks"; Bench._paintadd(c, "marks"); await secs(3); await shot("marks"); ok(Recipe.sanitize(c.r).marks.size() == 1, "a mark on the chest")
	c.go("a_body"); c.cmpb.button_pressed = true; await secs(.3); var held := JSON.stringify(c.stage.m2.recipe); c.wild = .3; c.shuffle(""); await secs(1.2); ok(JSON.stringify(c.stage.m2.recipe) == held, "the one beside you keeps its clothes"); await shot("compare"); c.stage.outline(true); await secs(.3); await shot("outline"); c.stage.outline(false); c.cmpb.button_pressed = false; await secs(.2); ok(c.stage.m2 == null, "and leaves when asked")
	c.wild = .1; var same := 0; var a := c.r.duplicate(true); c.shuffle(""); for s: String in a.slots: if JSON.stringify(a.slots[s]) == JSON.stringify(c.r.slots.get(s, {})): same += 1
	ok(same > a.slots.size() * .5, "a timid shuffle keeps most of it: %d of %d" % [same, a.slots.size()]); c.go("a_hair"); await secs(5); await shot("hair"); finish()
