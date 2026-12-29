-- The map is data, so its promises can be proved: no blocked route, no unreachable object.
return function(Engine, check)
	local Hotel = Engine.serverModule("ReplicatedStorage/WARGROUNDS/Hotel")

	local solids = {}
	for _, p in Hotel.parts do
		if p.collide then
			table.insert(solids, { name = p.name, x = p.x, y = p.y, z = p.z, hx = p.sx / 2, hy = p.sy / 2, hz = p.sz / 2 })
		end
	end
	for _, o in Hotel.objects do
		if o.kind ~= "door" and not o.light then
			table.insert(solids, { name = o.id, x = o.x, y = o.y, z = o.z, hx = o.sx / 2, hy = o.sy / 2, hz = o.sz / 2 })
		end
	end
	-- A body is 1.2 studs in radius and occupies the space between knee and crown.
	local function blocker(x, ground, z, radius)
		for _, s in solids do
			if math.abs(x - s.x) < s.hx + radius and math.abs(z - s.z) < s.hz + radius and s.y + s.hy > ground + 1.6 and s.y - s.hy < ground + 5 then
				return s.name
			end
		end
		return nil
	end

	check("every NPC route is clear of walls and furniture", function()
		local problems = {}
		for _, e in Hotel.edges do
			local a, b = Hotel.nodes[e[1]], Hotel.nodes[e[2]]
			assert(a and b, `edge {e[1]}-{e[2]} names a missing node`)
			for i = 0, 60 do
				local t = i / 60
				local x, y, z = a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t
				if a.y ~= b.y then -- on the staircase, stand on the step beneath
					y = math.clamp(math.ceil((-8 - z) / 1.5), 0, 16)
				end
				local hit = blocker(x, y, z, 1.1)
				if hit then
					problems[`{e[1]} -> {e[2]}: {hit}`] = true
				end
			end
		end
		local list = {}
		for problem in problems do
			table.insert(list, problem)
		end
		assert(#list == 0, table.concat(list, "; "))
	end)

	check("every node connects to every other", function()
		local Director = Engine.serverModule("ServerScriptService/WARGROUNDS/Sim/NpcDirector")
		for id in Hotel.nodes do
			assert(Director.route("drive", id), `{id} cannot be reached`)
		end
	end)

	check("every object can be used from open floor", function()
		for _, o in Hotel.objects do
			local ground = if o.y > 15 then 16 else 0
			local ok = false
			for angle = 0, 350, 10 do
				for r = 1.5, 7.5, 0.5 do
					local x, z = o.x + math.cos(math.rad(angle)) * r, o.z + math.sin(math.rad(angle)) * r
					local reach = math.sqrt(r * r + (o.y - ground - 3) ^ 2)
					-- `walkable`: some route node must see this spot without a wall between
					if reach < 7.8 and not blocker(x, ground, z, 1.1) then
						for _, n in Hotel.nodes do
							if n.y == ground and not ok then
								local clear = true
								for i = 1, 24 do
									if blocker(n.x + (x - n.x) * i / 24, ground, n.z + (z - n.z) * i / 24, 0.9) then
										clear = false
										break
									end
								end
								ok = clear
							end
						end
					end
				end
			end
			assert(ok, `{o.id} has no reachable standing spot`)
		end
	end)

	check("guests arrive on clear ground, outside", function()
		for _, s in Hotel.spawns do
			assert(not blocker(s.x, 0, s.z, 1.5), `spawn {s.x},{s.z} is blocked`)
			assert(Hotel.zoneAt(s.x, 3, s.z).exterior)
		end
	end)

	check("doors sit exactly in their doorways", function()
		for _, o in Hotel.objects do
			if o.kind == "door" then
				assert(not blocker(o.x, if o.y > 15 then 16 else 0, o.z, 0.2), `{o.id} overlaps a wall`)
			end
		end
	end)
end
