-- The shipped server and client scripts, run together with several simulated players.
return function(Engine, check)
	local roblox, internal = Engine.roblox, Engine.internal
	local Enum, Vector3, CFrame = roblox.Enum, roblox.Vector3, roblox.CFrame
	local Hotel = Engine.serverModule("ReplicatedStorage/WARGROUNDS/Hotel")
	local workspace = Engine.workspace
	local players = {}

	local function has(root, text)
		for _, x in root:GetDescendants() do
			if x:IsA("TextLabel") or x:IsA("TextButton") then
				if string.find(x.Text, text, 1, true) then
					return x
				end
			end
		end
		return nil
	end
	local function gui(player, name)
		return player:FindFirstChild("PlayerGui"):FindFirstChild(name)
	end
	local function traffic(player, kind, since)
		local out = {}
		for _, t in Engine.traffic do
			if t.player == player and t.kind == kind and t.at >= (since or 0) then
				table.insert(out, t.data)
			end
		end
		return out
	end
	local function root(player)
		return player.Character:FindFirstChild("HumanoidRootPart")
	end
	local function teleport(player, x, y, z, yaw)
		internal[root(player)].cframe = CFrame.new(x, y, z) * CFrame.Angles(0, yaw or 0, 0)
		internal[player.Character:FindFirstChild("Humanoid")].goal = nil
		Engine.run(0.2) -- the server samples positions ten times a second
	end
	local function part(id)
		return workspace:FindFirstChild("WargroundsWorld"):FindFirstChild("Objects"):FindFirstChild(id)
	end
	local function guests()
		return workspace:FindFirstChild("Guests"):GetChildren()
	end
	local function noFaults()
		assert(#Engine.errors == 0, Engine.errors[1])
		assert(#Engine.warnings == 0, Engine.warnings[1])
	end

	check("the built place is configured as the design requires", function()
		assert(Engine.game.Players.CharacterAutoLoads == false)
		assert(workspace.StreamingEnabled == false)
		assert(not Engine.game.ReplicatedStorage:FindFirstChild("Sim"), "simulation source is visible to clients")
		for _, x in Engine.game.ReplicatedStorage:GetDescendants() do
			assert(x.Name ~= "GameSim" and x.Name ~= "Objectives" and x.Name ~= "WitnessMemory", "secret module replicated")
		end
	end)

	check("four players join, wait in the lobby and enter one shared match", function()
		workspace:SetAttribute("Seed", 77)
		for i = 1, 4 do
			table.insert(players, Engine.join(`RealUsername{i}`))
			Engine.run(0.5)
		end
		assert(Engine.cameras[players[1]].CameraType == Enum.CameraType.Scriptable, "no title camera")
		Engine.run(16)
		noFaults()
		for _, p in players do
			assert(p.Character, "no character")
			assert(#traffic(p, "dossier") >= 1, "no dossier")
			assert(has(gui(p, "WargroundsNotebook"), "Tonight you are"), "dossier not on screen")
			assert(gui(p, "WargroundsNotebook").Enabled)
			assert(Engine.cameras[p].CameraType == Enum.CameraType.Custom, "camera never returned")
		end
		assert(#guests() == 16, `{#guests()} guests, expected 12 NPCs + 4 players`)
	end)

	check("in the world, players and NPCs are indistinguishable and unnamed", function()
		local function signature(model)
			local names = {}
			for _, x in model:GetChildren() do
				if x.Name ~= "Wardrobe" then
					table.insert(names, x.Name)
				end
			end
			for _, x in model:FindFirstChild("HumanoidRootPart"):GetChildren() do
				table.insert(names, x.Name)
			end
			table.sort(names)
			return model.Name .. table.concat(names, ",")
		end
		local first = signature(guests()[1])
		for _, model in guests() do
			assert(signature(model) == first, signature(model))
			assert(string.match(model:GetAttribute("GuestId"), "^G%x%x%x%x%x$"))
			local h = model:FindFirstChild("Humanoid")
			assert(h.DisplayDistanceType == Enum.HumanoidDisplayDistanceType.None)
			assert(h.WalkSpeed == guests()[1]:FindFirstChild("Humanoid").WalkSpeed)
		end
		for _, x in workspace:GetDescendants() do
			assert(not string.find(x.Name, "USERNAME") and not string.find(x.Name, "RealUsername"), "username visible in Workspace")
		end
		local hidden = false
		for _, call in Engine.coreCalls do
			hidden = hidden or (call[1] == "PlayerList" and call[2] == false)
		end
		assert(hidden, "player list still shows")
	end)

	check("each player's secrets go to that player alone", function()
		local seen = {}
		for _, p in players do
			local d = traffic(p, "dossier")[1]
			assert(d.objective.target == nil and d.objective.container == nil)
			local key = d.objective.title .. table.concat(d.objective.clues)
			assert(not seen[key], "two players hold the same dossier")
			seen[key] = true
			for _, q in players do
				if q ~= p then
					assert(not has(gui(q, "WargroundsNotebook"), d.name), "another player's cover name on screen")
				end
			end
		end
	end)

	check("prompts work through the real input path, with range and self-use enforced", function()
		local a, b = players[1], players[2]
		teleport(a, 8.5, 3, 17)
		assert(Engine.trigger(a, part("bell"):FindFirstChild("Use")))
		Engine.run(0.3)
		assert(part("bell"):GetAttribute("Changed") == true)
		teleport(a, 0, 3, 60)
		assert(not Engine.trigger(a, part("bell"):FindFirstChild("Use")), "used from across the hotel")
		teleport(b, 2, 3, 60)
		assert(not Engine.trigger(a, root(a):FindFirstChild("Study")), "studied oneself")
		assert(Engine.trigger(a, root(b):FindFirstChild("Study")))
		Engine.run(0.3)
		local notes = traffic(a, "note")
		assert(notes[#notes].category == "People" and #traffic(b, "note") == 0)
		noFaults()
	end)

	check("doors physically open and close", function()
		local a, door = players[1], part("door_202")
		teleport(a, 0, 19, 0)
		local before = door.CFrame
		assert(Engine.trigger(a, door:FindFirstChild("Use")))
		Engine.run(0.3)
		assert(door.CanCollide == false and (door.CFrame.Position - before.Position).Magnitude > 2)
		assert(door:FindFirstChild("Use").ActionText == "Close")
	end)

	check("a question to another player opens their answer card; the reply comes back as testimony", function()
		local a, b = players[1], players[2]
		teleport(a, 0, 3, 60)
		teleport(b, 2, 3, 60)
		local from = Engine.clock
		assert(Engine.trigger(a, root(b):FindFirstChild("Speak")))
		Engine.run(0.3)
		local button = has(gui(b, "WargroundsCalls"), "Invent a convincing story")
		assert(button, "no answer card")
		assert(not has(gui(a, "WargroundsCalls"), "Invent a convincing story"), "asker saw the answer card")
		Engine.click(b, button)
		Engine.run(10)
		local got = false
		for _, n in traffic(a, "note", from) do
			got = got or n.category == "Testimony"
		end
		assert(got, "no testimony arrived")
		noFaults()
	end)

	check("walking in from the rain leaves prints every client can see and examine", function()
		local a = players[3]
		teleport(a, 0, 3, 70)
		Engine.run(12)
		local from = Engine.clock
		for z = 70, 10, -1 do
			teleport(a, 0, 3, z)
		end
		for _, p in players do
			assert(#traffic(p, "print", from) >= 5, "prints did not replicate")
		end
		local inspector = players[4]
		teleport(inspector, 1, 3, 26)
		Engine.press(inspector, Enum.KeyCode.Q)
		Engine.run(0.3)
		local notes = traffic(inspector, "note", from)
		assert(#notes >= 1 and notes[#notes].footwear, "could not examine the track")
		assert(has(gui(inspector, "WargroundsHud"), "Evidence: 1"), "evidence count not shown")
	end)

	check("coat changes and the lift are visible to everybody", function()
		local a = players[1]
		teleport(a, 14, 3, 30)
		local before = a.Character:FindFirstChild("UpperTorso").Color
		Engine.trigger(a, part("cloakroom"):FindFirstChild("Use"))
		Engine.run(0.3)
		local after = a.Character:FindFirstChild("UpperTorso").Color
		assert(after ~= before or has(gui(a, "WargroundsNotebook"), "ivory coat"), "coat did not change")
		teleport(a, 13, 3, -34)
		local sim = nil
		if Engine.trigger(a, part("lift_1"):FindFirstChild("Use")) then
			Engine.run(0.3)
			sim = root(a).Position.Y
		end
		assert(sim and sim > 18, `lift left the rider at {sim}`)
	end)

	check("the server, not the client, decides what a coil pistol hits", function()
		-- Pretend the grace period is over by waiting for it
		Engine.run(20)
		local a, b = players[1], players[2]
		teleport(a, 0, 3, 80)
		teleport(b, 0, 3, 66)
		local net = Engine.game.ReplicatedStorage.Net.Action
		local victim = traffic(b, "vitals")
		local healthBefore = victim[#victim].health
		-- Aim straight at them, claiming somebody else as the victim
		Engine.as(a, function()
			net:FireServer("coil", { x = 0, y = 3, z = 66, subject = "G00000" })
		end)
		Engine.run(0.5)
		victim = traffic(b, "vitals")
		assert(victim[#victim].health < healthBefore, "a clear shot missed")
		assert(#traffic(players[3], "shot") >= 1, "others did not see the discharge")
		-- And through a wall
		Engine.run(2)
		teleport(a, 0, 3, 60)
		teleport(b, -40, 3, 24)
		local hurt = victim[#victim].health
		Engine.as(a, function()
			net:FireServer("coil", { x = -40, y = 3, z = 24 })
		end)
		Engine.run(0.5)
		victim = traffic(b, "vitals")
		assert(victim[#victim].health >= hurt, "shot through a wall")
	end)

	check("a flood of junk requests is dropped without harm", function()
		local net = Engine.game.ReplicatedStorage.Net.Action
		Engine.as(players[4], function()
			for i = 1, 300 do
				net:FireServer(if i % 3 == 0 then "use" else "examineFloor", { object = "safe" })
				net:FireServer(i, nil)
				net:FireServer("accuse", { subject = {}, case = 7 })
			end
		end)
		local before = #traffic(players[4], "toast")
		Engine.run(0.5)
		assert(#traffic(players[4], "toast") - before < 15, "rate limit did nothing")
		noFaults()
	end)

	check("chat carries only to people nearby, and never shows a username", function()
		local callback = Engine.channel.ShouldDeliverCallback
		teleport(players[1], 0, 3, 60)
		teleport(players[2], 6, 3, 60)
		teleport(players[3], 40, 19, 20)
		local message = { TextSource = { UserId = players[1].UserId } }
		assert(callback(message, { UserId = players[2].UserId }) == true)
		assert(callback(message, { UserId = players[3].UserId }) == false)
		local prefix
		Engine.as(players[2], function()
			prefix = Engine.game.TextChatService.OnIncomingMessage(message).PrefixText
		end)
		assert(prefix == "A guest nearby:", prefix)
	end)

	check("somebody may leave and somebody may arrive mid-match", function()
		Engine.quit(table.remove(players, 4))
		Engine.run(1)
		local late = Engine.join("RealUsername5")
		table.insert(players, late)
		Engine.run(3)
		assert(late.Character and has(gui(late, "WargroundsNotebook"), "An Honest Evening's Work"), "late guest has nothing to do")
		noFaults()
	end)

	check("NPCs walk real routes, and the evening ends in results for everyone", function()
		local start = {}
		for _, m in guests() do
			start[m] = m:FindFirstChild("HumanoidRootPart").Position
		end
		Engine.run(60)
		local moved = 0
		for m, at in start do
			if not internal[m].destroyed and (m:FindFirstChild("HumanoidRootPart").Position - at).Magnitude > 10 then
				moved += 1
			end
		end
		assert(moved >= 6, `only {moved} guests moved`)
		local limit = Engine.clock + 540
		while #traffic(players[1], "results") == 0 and Engine.clock < limit do
			Engine.run(5)
		end
		noFaults()
		for _, p in players do
			local r = traffic(p, "results")
			assert(#r == 1 and #r[1].cast >= 4 and #r[1].chronicle > 1, "no results")
			assert(gui(p, "WargroundsResults"), "results not on screen")
		end
		assert(#traffic(players[1], "announce") >= 1)
	end)

	check("the hotel is rebuilt cleanly and a second match begins", function()
		Engine.run(30 + 12 + 5)
		noFaults()
		local worlds = 0
		for _, x in workspace:GetChildren() do
			if x.Name == "WargroundsWorld" then
				worlds += 1
			end
		end
		assert(worlds == 1 and #guests() == 16, `{worlds} worlds, {#guests()} guests`)
		for _, p in players do
			assert(not gui(p, "WargroundsResults"), "old results still showing")
			assert(#traffic(p, "dossier", Engine.clock - 10) >= 1, "no new dossier")
		end
		assert(part("bell"):GetAttribute("Changed") == nil)
	end)
end
