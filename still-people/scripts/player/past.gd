class_name Past
## What you were before. The fourth thing about you, next to body, class and clothes: chosen in the booth, never tied to the others.
## Each one gives something and costs something, all of it through numbers and prices the town already uses.
const D := {
	"" = {n = "Not on file", t = "Nobody has a page for you. That is worth something too.", up = "Nothing changes.", down = "Nothing changes."},
	registry = {n = "Registry clerk", icon = "bg_registry", t = "Eleven years of other people's births, deeds and forwarding addresses.", up = "What you do counts for more: deeds teach you almost twice as much.", down = "A desk job. Blows land a tenth harder.", mods = {harm = 1.1}},
	tenant = {n = "Tenant in arrears", icon = "bg_tenant", t = "You have always rented. The Receiver finds that reassuring.", up = "Borrowed powers cost a fifth less.", down = "Rent is a coin at midnight. Miss it and they cost a fifth more until you pay.", mods = {law_cost = .8}},
	convict = {n = "Released, technically", icon = "bg_convict", t = "Four years inside. You came out quieter than you went in.", up = "You make a fifth less noise.", down = "Shopkeepers know the haircut. Everything costs a coin more.", mods = {noise = .8}},
	local = {n = "Born here", icon = "bg_local", t = "You went to school with half of Alder Street. The other half taught you.", up = "People start out liking you a little.", down = "They know your walk. Anyone who sees you suspects it sooner, and says so to two people.", mods = {susp = 1.15}},
}
static func id() -> String: var k := str(Game.s.recipe.get("persona", {}).get("bg", "")); return k if D.has(k) else ""
static func m(k: String) -> float:
	var x: float = D[id()].get("mods", {}).get(k, 1.0); return 1.2 if k == "law_cost" and id() == "tenant" and Game.flag("owing") else x
static func price(n: int) -> int: return maxi(n + (1 if id() == "convict" else 0) - (1 if Legend.on("known", 30) else 0), 1)
static func midnight() -> void:
	if id() != "tenant" or Game.rehearsal: return
	var paid := Game.take("coin", 1); Game.setf("owing", not paid); Game.tell("Rent: one coin" if paid else "The rent is owing", "item" if paid else "warn")
static func page(cr: Creator) -> void:
	var cur: String = cr.r.persona.get("bg", ""); cr.opts.add_child(Ui.text("body", "What you were before. It goes with any class, any body and any clothes.", true, Color.TRANSPARENT, 16))
	for k: String in D:
		var q: Dictionary = D[k]; var b := Button.new(); b.set_meta("says", q.n); b.custom_minimum_size = Vector2(0, 74); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var h := Ui.hb(10); h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if q.has("icon"): h.add_child(Ui.icon(q.icon, 50))
		var v := Ui.vb(0); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var a := Ui.text("label", q.n, false, Ui.BONE, 18); v.add_child(a); var c := Ui.text("small", q.t, true); v.add_child(c); h.add_child(Ui.grow(v)); for w: Control in [a, c]: w.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(Ui.at(h, 8, 5, 8, 5)); if k == cur: b.add_theme_stylebox_override("normal", Ui.edge(Color(Ui.SODIUM, .16), "left", Ui.SODIUM, 3))
		b.pressed.connect(func() -> void: cr.push("bg"); cr.r.persona.bg = k; cr.refresh()); cr.opts.add_child(Ui.help(b, q.up + " " + q.down))
		if k == cur and k != "": cr.opts.add_child(Ui.text("body", q.up, true)); cr.opts.add_child(Ui.text("note", q.down, true, Ui.STAMP.lightened(.25)))
