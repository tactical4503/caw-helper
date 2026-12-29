--!strict
-- Civilian behaviour: wander between favourite haunts, use things, and on one occasion steal.
-- Pure: it decides where to walk; the engine layer moves the body.
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local Rng = require("./Rng")

export type Move = { x: number, y: number, z: number, run: boolean }
type Agent = {
	id: string,
	haunt: string,
	node: string, -- last node reached
	path: { string },
	dwellUntil: number,
	script: { { go: string?, use: string? } },
	stuckAt: number,
	bestDistance: number,
}
type Link = { to: string, door: string?, cost: number }
export type Host = {
	position: (id: string) -> (number, number, number),
	able: (id: string) -> boolean,
	use: (id: string, object: string) -> (),
	doorOpen: (door: string) -> boolean,
	place: (id: string, x: number, y: number, z: number) -> (),
}

local graph: { [string]: { Link } } = {}
for id in Hotel.nodes do
	graph[id] = {}
end
for _, e in Hotel.edges do
	local a, b = Hotel.nodes[e[1]], Hotel.nodes[e[2]]
	local cost = math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2)
	table.insert(graph[a.id], { to = b.id, door = e[3], cost = cost })
	table.insert(graph[b.id], { to = a.id, door = e[3], cost = cost })
end

local NpcDirector = {}
NpcDirector.__index = NpcDirector
type Fields = { rng: Rng.Rng, agents: { Agent } }
export type NpcDirector = typeof(setmetatable({} :: Fields, NpcDirector))

function NpcDirector.route(from: string, to: string): { string }?
	local dist: { [string]: number }, prev, done = { [from] = 0 }, {} :: { [string]: string }, {} :: { [string]: boolean }
	while true do
		local here: string?, best = nil, math.huge
		for id, d in dist do
			if not done[id] and d < best then
				here, best = id, d
			end
		end
		if not here then
			return nil
		end
		if here == to then
			break
		end
		done[here] = true
		for _, link in graph[here] do
			local d = best + link.cost
			if d < (dist[link.to] or math.huge) then
				dist[link.to], prev[link.to] = d, here
			end
		end
	end
	local path, at = {}, to
	while at ~= from do
		table.insert(path, 1, at)
		at = prev[at]
	end
	return path
end

function NpcDirector.doorBetween(a: string, b: string): string?
	for _, link in graph[a] do
		if link.to == b then
			return link.door
		end
	end
	return nil
end

function NpcDirector.new(seed: number): NpcDirector
	return setmetatable({ rng = Rng.derive(seed, "npc"), agents = {} } :: Fields, NpcDirector)
end

function NpcDirector.add(self: NpcDirector, id: string, haunt: string, node: string)
	local agent: Agent = {
		id = id,
		haunt = haunt,
		node = node,
		path = {},
		dwellUntil = self.rng:range(2, 20),
		script = {},
		stuckAt = 0,
		bestDistance = math.huge,
	}
	table.insert(self.agents, agent)
end

-- The thief slips out into the rain, robs the safe, hides the ledger and rejoins the party.
function NpcDirector.assignTheft(self: NpcDirector, id: string, stash: string, stashNode: string)
	for _, agent in self.agents do
		if agent.id == id then
			agent.path = {}
			agent.dwellUntil = 0
			agent.script = { { go = "terrace" }, { go = "office_safe", use = "safe" }, { go = stashNode, use = stash } }
		end
	end
end

-- Things an idle guest might fiddle with, by the node they are standing at.
local FIDDLES: { [string]: { string } } = {
	lounge_bar = { "cabinet", "lamp_lounge" },
	reception = { "bell" },
	lobby_w = { "radio", "portrait" },
	rest_n = { "trolley" },
	theatre_n = { "projector" },
	n204 = { "mirror" },
}

local function chooseNext(self: NpcDirector, agent: Agent)
	local rng = self.rng
	local haunt = rng:pick(Hotel.haunts)
	if rng:chance(0.55) then
		for _, h in Hotel.haunts do
			if h.zone == agent.haunt then
				haunt = h
			end
		end
	end
	agent.path = NpcDirector.route(agent.node, rng:pick(haunt.nodes)) or {}
end

function NpcDirector.step(self: NpcDirector, now: number, host: Host): { [string]: Move }
	local moves: { [string]: Move } = {}
	for _, agent in self.agents do
		if not host.able(agent.id) then
			continue
		end
		if #agent.path == 0 then
			if now < agent.dwellUntil then
				continue
			end
			local job = agent.script[1]
			if job then
				if job.go and agent.node ~= job.go then
					agent.path = NpcDirector.route(agent.node, job.go) or {}
				else
					if job.use then
						host.use(agent.id, job.use)
					end
					table.remove(agent.script, 1)
					agent.dwellUntil = now + 1.5
				end
			else
				local fiddle = FIDDLES[agent.node]
				if fiddle and self.rng:chance(0.3) then
					host.use(agent.id, self.rng:pick(fiddle))
				end
				chooseNext(self, agent)
			end
			agent.stuckAt, agent.bestDistance = now, math.huge
		end
		local nextId = agent.path[1]
		if nextId then
			local target = Hotel.nodes[nextId]
			local x, y, z = host.position(agent.id)
			local d = math.sqrt((target.x - x) ^ 2 + (target.z - z) ^ 2)
			local door = NpcDirector.doorBetween(agent.node, nextId)
			if door and not host.doorOpen(door) then
				host.use(agent.id, door)
			end
			if d < 2 and math.abs(target.y + 3 - y) < 4 then
				agent.node = nextId
				table.remove(agent.path, 1)
				agent.stuckAt, agent.bestDistance = now, math.huge
				if #agent.path == 0 then
					agent.dwellUntil = now + (if #agent.script > 0 then 1 else self.rng:range(8, 26))
				end
			else
				if d < agent.bestDistance - 0.5 then
					agent.bestDistance, agent.stuckAt = d, now
				elseif now - agent.stuckAt > 8 then
					-- Blocked by a crowd or a player standing in a doorway: resume from the next node.
					host.place(agent.id, target.x, target.y + 3, target.z)
					agent.stuckAt = now
				end
				moves[agent.id] = { x = target.x, y = target.y, z = target.z, run = false }
			end
		end
	end
	return moves
end

return NpcDirector
