--!strict
-- Wet footprints. The owner is stored for the end-of-match truth, and never leaves this module
-- through `read`: investigators get a sole pattern (or several candidates), not a name.
local Shared = require("@game/ReplicatedStorage/WARGROUNDS/Config")
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local Rng = require("./Rng")

export type Print = {
	id: number,
	owner: string,
	x: number,
	y: number,
	z: number,
	yaw: number,
	left: boolean,
	pattern: string,
	strength: number,
	surface: string,
	born: number,
	life: number,
}
export type Reading = { candidates: { string }, quality: string, heading: string, surface: string, age: string }

local Tracks = {}
Tracks.__index = Tracks
type Fields = { seed: number, nextId: number, prints: { Print }, removed: { number } }
export type Tracks = typeof(setmetatable({} :: Fields, Tracks))

function Tracks.new(seed: number): Tracks
	return setmetatable({ seed = seed, nextId = 1, prints = {}, removed = {} } :: Fields, Tracks)
end

function Tracks.strength(print: Print, now: number): number
	return print.strength * math.clamp(1 - (now - print.born) / print.life, 0, 1)
end

function Tracks.add(
	self: Tracks,
	owner: string,
	pattern: string,
	x: number,
	y: number,
	z: number,
	yaw: number,
	left: boolean,
	wetness: number,
	now: number
): Print
	local surface = Hotel.surfaceAt(x, y, z)
	local side = if left then -0.6 else 0.6
	local print: Print = {
		id = self.nextId,
		owner = owner,
		x = x + math.cos(yaw) * side,
		y = y,
		z = z - math.sin(yaw) * side,
		yaw = yaw,
		left = left,
		pattern = pattern,
		strength = math.clamp(wetness * (if surface == "rug" then 1.2 else 1), 0, 1),
		surface = surface,
		born = now,
		life = (Shared.PRINT_LIFETIME :: any)[surface] or 70,
	}
	self.nextId += 1
	table.insert(self.prints, print)
	if #self.prints > Shared.MAX_PRINTS then
		local weakest, at = math.huge, 1
		for i, p in self.prints do
			local s = Tracks.strength(p, now)
			if s < weakest then
				weakest, at = s, i
			end
		end
		table.insert(self.removed, self.prints[at].id)
		table.remove(self.prints, at)
	end
	return print
end

function Tracks.step(self: Tracks, now: number)
	for i = #self.prints, 1, -1 do
		local p = self.prints[i]
		if now - p.born >= p.life then
			table.insert(self.removed, p.id)
			table.remove(self.prints, i)
		end
	end
end

function Tracks.nearest(self: Tracks, x: number, y: number, z: number, reach: number, now: number): Print?
	local best: Print?, bestD = nil, reach
	for _, p in self.prints do
		if math.abs(p.y - y) < 6 and Tracks.strength(p, now) > 0.03 then
			local d = math.sqrt((p.x - x) ^ 2 + (p.z - z) ^ 2)
			if d < bestD then
				best, bestD = p, d
			end
		end
	end
	return best
end

-- yaw 0 faces -Z, which is north: the hotel entrance looks south.
local HEADINGS = { "north", "north-west", "west", "south-west", "south", "south-east", "east", "north-east" }

-- Same print, same clarity band, same answer: re-reading never fishes for a better one.
function Tracks.read(self: Tracks, print: Print, now: number): Reading
	local s = Tracks.strength(print, now)
	local extra = if s >= 0.5 then 0 elseif s >= 0.22 then 1 else 2
	local rng = Rng.derive(self.seed, `print{print.id}`)
	local candidates = { print.pattern }
	for _, pattern in rng:shuffled(Catalog.FOOTWEAR_ORDER) do
		if #candidates > extra then
			break
		elseif pattern ~= print.pattern then
			table.insert(candidates, pattern)
		end
	end
	candidates = rng:shuffled(candidates)
	local age = (now - print.born) / print.life
	return {
		candidates = candidates,
		quality = if extra == 0 then "crisp" elseif extra == 1 then "smudged" else "faint",
		heading = HEADINGS[math.floor((print.yaw % (2 * math.pi)) / (math.pi / 4) + 0.5) % 8 + 1],
		surface = print.surface,
		age = if age < 0.25 then "still pooling" elseif age < 0.6 then "drying" else "nearly dry",
	}
end

return Tracks
