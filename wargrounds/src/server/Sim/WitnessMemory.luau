--!strict
-- Fallible memory, shared by NPCs and players. A witness keeps only some descriptors, may
-- replace one with a wrong one, and grows less certain as the evening goes on.
local Config = require("@game/ReplicatedStorage/WARGROUNDS/Config")
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local Rng = require("./Rng")

export type Sighting = {
	about: string, -- who it really was. Never leaves the server.
	at: number,
	deed: string, -- "using the safe", "striking someone"
	place: string,
	look: Catalog.Look,
	salience: number,
	distance: number,
	lit: boolean,
	heardOnly: boolean,
}
export type Memory = {
	about: string,
	at: number,
	deed: string,
	place: string,
	salience: number,
	confidence: number,
	species: string?,
	garment: string?,
	headwear: string?,
}
export type Personality = { name: string, attention: number, distortion: number, opener: string }
export type Testimony = { text: string, certainty: string, species: string?, garment: string?, headwear: string? }

local WitnessMemory = {}

function WitnessMemory.noticeChance(personality: Personality, sighting: Sighting, familiarity: number): number
	local distance = 1 - math.clamp(sighting.distance / Config.WITNESS_RANGE, 0, 1) * 0.7
	local light = if sighting.lit then 1 else 0.45
	return math.clamp(personality.attention * distance * light * (0.5 + sighting.salience * 0.7) + familiarity * 0.05, 0, 0.98)
end

local function other(rng: Rng.Rng, list: { string }, truth: string): string
	local pick = rng:pick(list)
	return if pick == truth then list[(table.find(list, truth) :: number) % #list + 1] else pick
end

function WitnessMemory.perceive(rng: Rng.Rng, personality: Personality, sighting: Sighting, familiarity: number): Memory?
	local p = WitnessMemory.noticeChance(personality, sighting, familiarity)
	if not rng:chance(p) then
		return nil
	end
	local confidence = math.clamp(p * rng:range(0.75, 1.1), 0.1, 0.98)
	local memory: Memory = {
		about = sighting.about,
		at = sighting.at,
		deed = sighting.deed,
		place = sighting.place,
		salience = sighting.salience,
		confidence = confidence,
	}
	if sighting.heardOnly then
		return memory
	end
	local wrong = (1 - confidence) * 0.45 * personality.distortion
	local function recall(truth: string, list: { string }): string?
		if not rng:chance(0.35 + confidence * 0.6) then
			return nil
		end
		return if rng:chance(wrong) then other(rng, list, truth) else truth
	end
	memory.species = recall(sighting.look.species, Catalog.SPECIES_ORDER)
	memory.garment = recall(sighting.look.garment, Catalog.GARMENT_ORDER)
	memory.headwear = recall(sighting.look.headwear, Catalog.HEADWEAR_ORDER)
	return memory
end

function WitnessMemory.remember(memories: { Memory }, memory: Memory)
	table.insert(memories, memory)
	if #memories > Config.MAX_MEMORIES then
		local dullest, at = math.huge, 1
		for i, m in memories do
			local weight = m.salience + m.at / 10000
			if weight < dullest then
				dullest, at = weight, i
			end
		end
		table.remove(memories, at)
	end
end

function WitnessMemory.confidenceNow(memory: Memory, now: number): number
	return memory.confidence * math.clamp(1 - (now - memory.at) / 900, 0.35, 1)
end

function WitnessMemory.person(species: string?, garment: string?, headwear: string?): string
	local text = if species then Catalog.SPECIES[species].label else "somebody"
	if species then
		text = Catalog.article(text)
	end
	if garment then
		text ..= ` in a {garment} coat`
	end
	if headwear then
		text ..= if headwear == "no hat" then ", bareheaded" else `, in a {headwear}`
	end
	return text
end

function WitnessMemory.speak(memory: Memory, now: number): Testimony
	local c = WitnessMemory.confidenceNow(memory, now)
	local certainty = if c > 0.7 then "certain" elseif c > 0.45 then "fairly sure" else "doubtful"
	local lead = if c > 0.7 then "I'm certain of it:" elseif c > 0.45 then "I believe I saw" else "Don't quote me, but perhaps"
	local ago = now - memory.at
	local when = if ago < 60 then "just now" elseif ago < 180 then "a few minutes back" else "earlier tonight"
	local who = WitnessMemory.person(memory.species, memory.garment, memory.headwear)
	return {
		text = `{lead} {who}, {memory.deed}, {memory.place}, {when}.`,
		certainty = certainty,
		species = memory.species,
		garment = memory.garment,
		headwear = memory.headwear,
	}
end

-- The most striking thing worth telling `asker`: nobody needs to hear about themselves.
function WitnessMemory.best(memories: { Memory }, now: number, asker: string): Memory?
	local best: Memory?, score = nil, 0
	for _, m in memories do
		local s = m.salience * WitnessMemory.confidenceNow(m, now)
		if s > score and m.about ~= asker then
			best, score = m, s
		end
	end
	return best
end

return WitnessMemory
