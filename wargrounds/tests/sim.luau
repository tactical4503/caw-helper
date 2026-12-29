-- Rules of the game, checked without any bodies: thousands of seconds of play in moments.
return function(Engine, check)
	local SIM = "ServerScriptService/WARGROUNDS/Sim/"
	local GameSim = Engine.serverModule(SIM .. "GameSim")
	local Rng = Engine.serverModule(SIM .. "Rng")
	local Tracks = Engine.serverModule(SIM .. "Tracks")
	local ObjectLedger = Engine.serverModule(SIM .. "ObjectLedger")
	local Weather = Engine.serverModule(SIM .. "Weather")
	local WitnessMemory = Engine.serverModule(SIM .. "WitnessMemory")
	local Objectives = Engine.serverModule(SIM .. "Objectives")
	local Hotel = Engine.serverModule("ReplicatedStorage/WARGROUNDS/Hotel")
	local Catalog = Engine.serverModule("ReplicatedStorage/WARGROUNDS/Catalog")
	local Config = Engine.serverModule("ReplicatedStorage/WARGROUNDS/Config")
	local Protocol = Engine.serverModule("ReplicatedStorage/WARGROUNDS/Protocol")

	-- Moves the NPCs the sim asks to move, as the engine layer would.
	local function walk(sim, moves, dt)
		for _, a in sim.actors do
			local m = moves[a.id]
			if m and a.state == "active" then
				local dx, dy, dz = m.x - a.x, m.y + 3 - a.y, m.z - a.z
				local d = math.sqrt(dx * dx + dz * dz)
				if d > 0.01 then
					local s = math.min(Config.WALK_SPEED * dt / d, 1)
					sim:setBody(a.id, a.x + dx * s, a.y + dy * s, a.z + dz * s, math.atan2(-dx, -dz))
				end
			end
		end
	end
	local function newMatch(seed, players, options)
		local sim = GameSim.new(seed, options)
		local list = {}
		for i = 1, players do
			local a = sim:addGuest(true)
			sim:setBody(a.id, -10 + i * 3, 3, 60, 0)
			table.insert(list, a)
		end
		return sim, list
	end
	local function advance(sim, seconds, dt)
		dt = dt or 0.2
		local stop = sim.now + seconds
		while sim.now < stop and not sim.finished do
			walk(sim, sim:step(dt), dt)
		end
	end
	local function received(messages, id, kind)
		local out = {}
		for _, m in messages do
			if (m.to == id or m.to == "*") and m.kind == kind then
				table.insert(out, m.data)
			end
		end
		return out
	end

	check("random streams are repeatable and evenly spread", function()
		local a, b = Rng.derive(7, "x"), Rng.derive(7, "x")
		local buckets = table.create(10, 0)
		for _ = 1, 20000 do
			local v = a:unit()
			assert(v == b:unit() and v >= 0 and v < 1)
			buckets[math.floor(v * 10) + 1] += 1
		end
		for _, n in buckets do
			assert(math.abs(n - 2000) < 200, `bucket {n}`)
		end
		local firsts = table.create(5, 0)
		for seed = 1, 5000 do
			firsts[Rng.derive(seed, "cast"):int(1, 5)] += 1
		end
		for _, n in firsts do
			assert(math.abs(n - 1000) < 150, `neighbouring seeds are biased: {n}`)
		end
	end)

	check("the same seed replays the same evening, event for event", function()
		local function transcript(seed)
			local sim = newMatch(seed, 3)
			sim:begin()
			local out = {}
			for _ = 1, 1500 do
				walk(sim, sim:step(0.2), 0.2)
				for _, m in sim:drain() do
					table.insert(out, `{m.to}{m.kind}{if m.kind == "print" then m.data.x + m.data.z else m.data.text or m.data.id or m.data.name}`)
				end
			end
			return table.concat(out, "|")
		end
		local one = transcript(11)
		assert(#one > 2000 and one == transcript(11), "same seed diverged")
		assert(one ~= transcript(12), "different seeds matched")
	end)

	check("weather covers the match and rain opens every evening", function()
		for seed = 1, 200 do
			local f = Weather.forecast(seed, 540)
			assert(Weather.at(f, 0).rain > 0 and f.phases[#f.phases].to >= 540)
			for i = 2, #f.phases do
				assert(f.phases[i].from == f.phases[i - 1].to and f.phases[i].name ~= f.phases[i - 1].name)
			end
		end
	end)

	check("rain -> wet shoes -> indoor prints -> drying, and none under cover", function()
		local sim, p = newMatch(3, 1, { npcs = 0 })
		sim:begin()
		local a = p[1]
		sim:setBody(a.id, 0, 3, 47, 0) -- under the canopy
		advance(sim, 10)
		assert(a.wetness == 0, "got wet beneath the canopy")
		sim:setBody(a.id, 0, 3, 64, 0)
		advance(sim, 20)
		assert(a.wetness > 0.5, `only {a.wetness} wet after 20s of rain`)
		sim:drain()
		for z = 64, 8, -1 do
			sim:setBody(a.id, 0, 3, z, 0)
		end
		local prints = received(sim:drain(), a.id, "print")
		assert(#prints >= 6, `{#prints} prints`)
		for i, print in prints do
			assert(not Hotel.zoneAt(print.x, 3, print.z).exterior, "print left outdoors")
			assert(print.pattern == nil and print.owner == nil, "print message leaks evidence")
			assert(i == 1 or print.strength <= prints[i - 1].strength * 1.21, "prints should weaken as shoes dry")
		end
		local first = sim.tracks:nearest(0, 0, 36, 7, sim.now)
		assert(first and sim.tracks:read(first, sim.now).heading == "north")
		advance(sim, 200)
		assert(#sim.tracks.prints == 0, "prints never dried")
	end)

	check("fading prints become ambiguous but never exclude the truth", function()
		local t = Tracks.new(5)
		local p = t:add("x", "Brogue", 0, 0, 20, 0, true, 1, 0)
		local seen = {}
		for now = 0, p.life - 2, 5 do
			local r = t:read(p, now)
			assert(table.find(r.candidates, "Brogue"))
			seen[#r.candidates] = true
			assert(table.concat(r.candidates) == table.concat(t:read(p, now).candidates), "re-reading changed the answer")
		end
		assert(seen[1] and seen[2] and seen[3])
	end)

	check("object residue fades from one species to several", function()
		local l = ObjectLedger.new(5)
		assert(not l:read("safe", 0).touched)
		l:touch("safe", { owner = "SECRET", species = "Okko", at = 10, faint = false, damp = true })
		assert(
			#l:read("safe", 20).residue == 1 and #l:read("safe", 160).residue == 2 and #l:read("safe", 230).residue == 3 and #l:read("safe", 400).residue == 0
		)
		assert(not string.find(table.concat(l:read("safe", 20).lines), "SECRET"))
		l:touch("safe", { owner = "x", species = "Okko", at = 500, faint = true, damp = false })
		assert(#l:read("safe", 501).residue > 1, "gloves made no difference")
	end)

	check("witnesses are useful, imperfect, and worse in the dark and at distance", function()
		local look = { species = "Velari", garment = "navy", headwear = "fedora", footwear = "Lug", gloves = false }
		local function survey(personality, distance, lit)
			local noticed, right, wrong = 0, 0, 0
			for seed = 1, 1500 do
				local m = WitnessMemory.perceive(
					Rng.derive(seed, "w"),
					personality,
					{ about = "x", at = 0, deed = "d", place = "p", look = look, salience = 0.8, distance = distance, lit = lit, heardOnly = false },
					0
				)
				if m then
					noticed += 1
					if m.garment then
						if m.garment == "navy" then
							right += 1
						else
							wrong += 1
						end
					end
				end
			end
			return noticed / 1500, wrong / math.max(right + wrong, 1)
		end
		local near, nearWrong = survey(Catalog.PERSONALITIES[1], 5, true)
		local dark, darkWrong = survey(Catalog.PERSONALITIES[1], 5, false)
		local far = survey(Catalog.PERSONALITIES[1], 40, true)
		local _, dramaticWrong = survey(Catalog.PERSONALITIES[3], 25, true)
		assert(near > 0.7 and near < 1 and dark < near and far < near, `{near} {dark} {far}`)
		assert(nearWrong > 0 and nearWrong < 0.2 and darkWrong > nearWrong and dramaticWrong > nearWrong, `{nearWrong} {darkWrong} {dramaticWrong}`)
	end)

	check("objectives: roles are spread, targets are never oneself, clues never name anyone", function()
		for seed = 1, 150 do
			local sim, players = newMatch(seed, 6)
			sim:begin()
			local kinds = {}
			for _, a in players do
				local o = a.objective
				kinds[o.kind] = (kinds[o.kind] or 0) + 1
				assert(o.target ~= a.id, "self-target")
				assert(#o.clues > 0 or #o.tasks > 0)
				for _, clue in o.clues do
					for _, other in sim.actors do
						assert(not string.find(clue, other.name, 1, true) and not string.find(clue, other.id, 1, true), clue)
					end
				end
				if o.kind == "protect" then
					for _, b in players do
						if b.objective.kind == "contract" and b.objective.target ~= a.id then
							assert(o.target == b.objective.target, "protector should guard the marked guest")
						end
					end
				end
			end
			for _, kind in Objectives.ORDER do
				assert(kinds[kind] == 1, `{kind} dealt {kinds[kind] or 0} times`)
			end
		end
	end)

	check("nothing a client receives gives away a secret", function()
		local forbidden = { "owner", "culprit", "target", "isPlayer", "wearer", "pattern", "container", "drop", "thief" }
		local sim, players = newMatch(21, 6)
		sim:begin()
		advance(sim, 200)
		for _, a in players do
			sim:resync(a.id)
		end
		local count = 0
		local function scan(value, path)
			if type(value) == "table" then
				for k, v in value do
					assert(not table.find(forbidden, k), `{path}.{k}`)
					scan(v, `{path}.{k}`)
				end
			end
		end
		for _, m in sim:drain() do
			if m.to ~= "world" then
				count += 1
				scan(m.data, m.kind)
			end
		end
		assert(count > 100)
	end)

	check("a guest cannot tell a person from an NPC by asking a question", function()
		local sim, p = newMatch(8, 2)
		sim:begin()
		local asker, person = p[1], p[2]
		local npc
		for _, a in sim.actors do
			if not a.isPlayer then
				npc = a
			end
		end
		sim:setBody(person.id, asker.x + 2, 3, asker.z, 0)
		sim:drain()
		local function ask(who)
			local from = sim.now
			assert(sim:act(asker.id, "question", { subject = who.id }))
			if who.isPlayer then
				local q = received(sim:drain(), who.id, "question")[1]
				assert(q and q.id)
				sim:step(0.2)
				assert(sim:act(who.id, "answer", { id = q.id, choice = "nothing" }))
				assert(not sim:act(who.id, "answer", { id = q.id, choice = "truth" }), "answered twice")
			end
			while true do
				sim:step(0.2)
				local notes = received(sim:drain(), asker.id, "note")
				for _, n in notes do
					if n.category == "Testimony" then
						return sim.now - from, n
					end
				end
				assert(sim.now - from < 12, "no reply")
			end
		end
		local t1, n1 = ask(person)
		sim:setBody(npc.id, asker.x - 2, 3, asker.z, 0)
		npc.memories = {}
		local t2, n2 = ask(npc)
		assert(t1 >= 4.9 and t2 >= 4.9 and t1 < 9.5 and t2 < 9.5, `{t1} {t2}`)
		assert(n1.title == n2.title and #n1.lines == #n2.lines)
		assert(not sim:act(asker.id, "question", { subject = person.id }), "60-second testimony limit ignored")
	end)

	check("lies and truth from a player reach the asker in the same form", function()
		local sim, p = newMatch(9, 2, { npcs = 0 })
		sim:begin()
		sim:setBody(p[2].id, p[1].x + 2, 3, p[1].z, 0)
		sim:act(p[1].id, "question", { subject = p[2].id })
		local q = received(sim:drain(), p[2].id, "question")[1]
		sim:act(p[2].id, "answer", { id = q.id, choice = "mislead" })
		advance(sim, 10)
		local note
		for _, n in received(sim:drain(), p[1].id, "note") do
			if n.category == "Testimony" then
				note = n
			end
		end
		assert(note and string.find(note.lines[2], "coat") and p[2].deeds.lie == 1 and p[1].evidenceCount == 1)
	end)

	check("changing coats changes the guest, and leaves the old coat as evidence", function()
		local sim, p = newMatch(10, 1, { npcs = 0 })
		sim:begin()
		local a, spec = p[1], Hotel.objectById.cloakroom
		a.look.garment, a.wetness = "burgundy", 0.9
		sim:setBody(a.id, spec.x - 4, 3, spec.z, 0)
		assert(sim:act(a.id, "use", { object = "cloakroom" }))
		assert(a.look.garment == "ivory")
		assert(string.find(table.concat(sim.ledger:read("cloakroom", sim.now).lines), "burgundy coat hangs here, still wet"))
	end)

	check("the retrieval job: find, carry, deliver", function()
		local sim, p = newMatch(13, 1, { npcs = 0 })
		sim:begin("retrieve")
		local a, o = p[1], p[1].objective
		assert(o.kind == "retrieve" and sim.ledger.entries[o.container].item == o.item)
		local function visit(id)
			local s = Hotel.objectById[id]
			sim:setBody(a.id, s.x, (if s.y > 15 then 16 else 0) + 3, s.z + s.sz / 2 + 2, 0)
			assert(sim:act(a.id, "use", { object = id }), id)
		end
		visit(o.container)
		assert(a.carrying == o.item)
		visit(if o.drop == "crate" then "planter" else "crate")
		assert(a.carrying == o.item and o.status == "open", "accepted at the wrong drop")
		visit(o.drop)
		assert(o.status == "fulfilled" and not a.carrying and a.score == 90)
	end)

	check("a contract can be fulfilled by envelope, without violence", function()
		local sim, p = newMatch(14, 2, { npcs = 3 })
		sim:begin("contract")
		local a = if p[1].objective.kind == "contract" then p[1] else p[2]
		local target = sim.byId[a.objective.target]
		advance(sim, Config.GRACE_SECONDS + 1)
		sim:setBody(a.id, 0, 3, 62, 0)
		sim:setBody(target.id, 0, 3, 59, 0)
		assert(sim:act(a.id, "envelope", {}))
		assert(a.objective.status == "fulfilled" and target.state == "gone" and #sim.incidents <= 1)
	end)

	check("combat: grace period, range, ambush, rescue, elimination, return as someone new", function()
		local sim, p = newMatch(15, 3, { npcs = 0 })
		sim:begin()
		for _, x in p do
			x.objective = Objectives.errands(Rng.derive(1, x.id), 4)
		end
		local a, v, c = p[1], p[2], p[3]
		sim:setBody(a.id, 0, 3, 64, 0)
		sim:setBody(v.id, 0, 3, 60, math.pi) -- face to face
		sim:setBody(c.id, 2, 3, 58, 0)
		assert(not sim:act(a.id, "strike", {}), "attacked during grace")
		advance(sim, Config.GRACE_SECONDS + 1)
		assert(sim:act(a.id, "strike", {}) and v.health == 65, `{v.health}`)
		assert(not sim:act(a.id, "strike", {}), "no cooldown")
		advance(sim, 2)
		v.yaw = 0 -- turns their back
		assert(sim:act(a.id, "strike", {}) and v.state == "downed")
		assert(a.deeds.unsanctioned == 1 and a.score == -40)
		assert(not sim:act(v.id, "strike", {}), "the downed cannot act")
		assert(sim:act(c.id, "revive", { subject = v.id }) and v.state == "active" and c.score == 25)
		advance(sim, 2)
		v.yaw = 0
		sim:act(a.id, "strike", {})
		advance(sim, Config.DOWNED_SECONDS + Config.RETURN_SECONDS + 2)
		assert(v.state == "gone")
		local arrival
		for _, m in sim:drain() do
			if m.kind == "arrival" and m.data.old == v.id then
				arrival = m.data
			end
		end
		assert(arrival and sim.byId[arrival.new].isPlayer and sim.byId[arrival.new].name ~= v.name)
		assert(sim.byId[arrival.new].objective.kind == "errands")
	end)

	check("coil pistol: limited charges, residue on the sleeve, recharge", function()
		local sim, p = newMatch(16, 2, { npcs = 0 })
		sim:begin()
		advance(sim, 46)
		local a, b = p[1], p[2]
		sim:setBody(b.id, a.x + 3, 3, a.z, 0)
		assert(sim:act(a.id, "coil", {}))
		advance(sim, 2)
		assert(sim:act(a.id, "coil", {}))
		advance(sim, 2)
		assert(not sim:act(a.id, "coil", {}), "third shot")
		sim:drain()
		sim:act(b.id, "study", { subject = a.id })
		assert(string.find(table.concat(received(sim:drain(), b.id, "note")[1].lines), "ozone"))
		advance(sim, 40)
		assert(a.charges == 1, `{a.charges}`)
	end)

	check("accusations need evidence, a studied suspect and the right person", function()
		local sim, p = newMatch(17, 1)
		sim:begin("investigate")
		local a = p[1]
		advance(sim, 160)
		local case = sim.incidents[1]
		assert(case and case.kind == "theft" and case.known, "the theft never happened")
		local culprit, innocent = sim.byId[case.culprit], nil
		for _, x in sim.actors do
			if x ~= culprit and x ~= a and x.state == "active" then
				innocent = x
			end
		end
		sim:setBody(a.id, culprit.x + 1, culprit.y, culprit.z, 0)
		assert(not sim:act(a.id, "accuse", { subject = culprit.id, case = case.id }), "no evidence yet")
		a.evidenceCount = 2
		assert(not sim:act(a.id, "accuse", { subject = culprit.id, case = case.id }), "never studied")
		sim:setBody(a.id, innocent.x + 1, innocent.y, innocent.z, 0)
		sim:act(a.id, "study", { subject = innocent.id })
		sim:act(a.id, "accuse", { subject = innocent.id, case = case.id })
		assert(a.score == -30 and innocent.state == "active" and not case.solvedBy)
		sim:setBody(a.id, culprit.x + 1, culprit.y, culprit.z, 0)
		sim:act(a.id, "study", { subject = culprit.id })
		sim:act(a.id, "accuse", { subject = culprit.id, case = case.id })
		assert(a.objective.status == "fulfilled" and culprit.state == "gone")
	end)

	check("the opening theft leaves a trail that points at the thief", function()
		local thefts, wetTrail = 0, 0
		for seed = 1, 60 do
			local sim = newMatch(seed, 1)
			sim:begin()
			advance(sim, 170)
			for _, i in sim.incidents do
				if i.kind == "theft" then
					thefts += 1
					for _, t in sim.ledger.entries.safe.touches do
						assert(t.owner == i.culprit)
					end
					local found = 0
					for _, pr in sim.tracks.prints do
						if pr.owner == i.culprit then
							found += 1
						end
					end
					if found > 0 then
						wetTrail += 1
					end
				end
			end
		end
		assert(thefts >= 57, `only {thefts}/60 evenings had a theft`)
		print(`        {thefts}/60 thefts; footprints still on the floor at 2:50 in {wetTrail}`)
	end)

	check("when a target disconnects, the hunter gets new information", function()
		local sim, p = newMatch(18, 4)
		sim:begin()
		for _, a in p do
			if a.objective.kind == "contract" then
				local old = a.objective.target
				sim:leave(old)
				assert(a.objective.target and a.objective.target ~= old and a.objective.status == "open")
				assert(sim.byId[a.objective.target].state == "active")
			end
		end
	end)

	check("malformed and hostile requests are refused", function()
		local nan = 0 / 0
		for _, bad in
			{
				{ "coil", { x = nan, y = 0, z = 0 } },
				{ "coil", { x = math.huge, y = 0, z = 0 } },
				{ "coil", {} },
				{ "coil", "x" },
				{ "use", { object = "safe" } },
				{ "study", { subject = "x" } },
				{ "revive", {} },
				{ 5, {} },
				{ "accuse", { subject = 1, case = {} } },
				{ "introduce", { name = string.rep("a", 500) } },
			} :: { any }
		do
			assert(Protocol.clean(bad[1], bad[2]) == nil, `accepted {bad[1]}`)
		end
		local clean = Protocol.clean("coil", { x = 1, y = 2, z = 3, subject = "G12345" })
		assert(clean and clean.subject == nil, "smuggled a target past the server raycast")
	end)

	check("300 chaotic matches finish without a fault", function()
		local names = { "use", "inspect", "examineFloor", "study", "question", "answer", "introduce", "strike", "coil", "envelope", "revive", "accuse" }
		local fulfilled, dealt, kinds, titles, incidents, ambush = 0, 0, {}, {}, 0, 0
		for seed = 1, 300 do
			local rng = Rng.derive(seed, "bots")
			local sim, players = newMatch(seed, 1 + seed % 8, { duration = 240 })
			sim:begin()
			local finalCast
			while not sim.finished do
				walk(sim, sim:step(0.5), 0.5)
				for _, a in table.clone(sim.actors) do
					if a.isPlayer and a.state == "active" and rng:chance(0.5) then
						local object, other = rng:pick(Hotel.objects), rng:pick(sim.actors)
						if rng:chance(0.4) then
							sim:setBody(a.id, object.x + 2, (if object.y > 15 then 16 else 0) + 3, object.z + 2, rng:range(-3, 3))
						elseif other ~= a and other.state ~= "gone" then
							sim:setBody(a.id, other.x + 2, other.y, other.z, rng:range(-3, 3))
						end
						local q = sim.questions[1]
						sim:act(a.id, rng:pick(names), {
							object = object.id,
							subject = other.id,
							name = rng:pick(sim.register).name,
							id = if q then q.id else 1,
							choice = rng:pick({ "truth", "nothing", "mislead" }),
							case = `case{rng:int(1, 4)}`,
						})
					end
					assert(a.health <= 100 and a.wetness >= -0.05 and a.wetness <= 1 and a.charges >= 0 and a.accusations >= 0)
				end
				if rng:chance(0.001) and #players > 1 then
					sim:leave(rng:pick(players).id)
				end
				for _, m in sim:drain() do
					if m.kind == "results" then
						finalCast = m.data.cast
					end
				end
			end
			assert(finalCast, "no results")
			for _, c in finalCast do
				dealt += 1
				kinds[c.objective] = kinds[c.objective] or { 0, 0 }
				kinds[c.objective][2] += 1
				if c.status == "fulfilled" then
					fulfilled += 1
					kinds[c.objective][1] += 1
				end
				for _, t in c.titles do
					titles[t] = true
				end
			end
			-- Items are never duplicated or destroyed
			local ledgers = 0
			for _, e in sim.ledger.entries do
				if e.item == "ledger" then
					ledgers += 1
				end
			end
			for _, a in sim.actors do
				if a.carrying == "ledger" then
					ledgers += 1
				end
			end
			assert(ledgers <= 1, "duplicate ledger")
			incidents += #sim.incidents
		end
		local parts = {}
		for k, v in kinds do
			table.insert(parts, `{k} {v[1]}/{v[2]}`)
		end
		table.sort(parts)
		local n = 0
		for _ in titles do
			n += 1
		end
		print(`        {fulfilled}/{dealt} objectives fulfilled by random bots; {incidents} incidents; {n} different titles earned`)
		print(`        {table.concat(parts, ", ")}`)
	end)
end
