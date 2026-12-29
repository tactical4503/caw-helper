--!strict
-- What every object in the hotel remembers: its state, who touched it (secret), and the
-- species residue left behind (inspectable, ambiguous, fading).
local Config = require("@game/ReplicatedStorage/WARGROUNDS/Config")
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local Rng = require("./Rng")

export type Touch = { owner: string, species: string, at: number, faint: boolean, damp: boolean }
export type Entry = {
	id: string,
	changed: boolean,
	touches: { Touch },
	item: string?,
	garment: string?,
	garmentDamp: boolean,
}
export type Finding = { lines: { string }, residue: { string }, item: string?, touched: boolean }

local ObjectLedger = {}
ObjectLedger.__index = ObjectLedger
type Fields = { seed: number, entries: { [string]: Entry } }
export type ObjectLedger = typeof(setmetatable({} :: Fields, ObjectLedger))

function ObjectLedger.new(seed: number): ObjectLedger
	local entries: { [string]: Entry } = {}
	for _, spec in Hotel.objects do
		entries[spec.id] = {
			id = spec.id,
			changed = false,
			touches = {},
			item = nil,
			garment = spec.garment,
			garmentDamp = false,
		}
	end
	return setmetatable({ seed = seed, entries = entries } :: Fields, ObjectLedger)
end

function ObjectLedger.touch(self: ObjectLedger, id: string, touch: Touch)
	local entry = self.entries[id]
	table.insert(entry.touches, touch)
	if #entry.touches > 6 then
		table.remove(entry.touches, 1)
	end
end

local function howLong(seconds: number): string
	if seconds < 45 then
		return "within the last minute"
	elseif seconds < 150 then
		return "a few minutes ago"
	end
	return "earlier this evening"
end

function ObjectLedger.read(self: ObjectLedger, id: string, now: number): Finding
	local entry, spec = self.entries[id], Hotel.objectById[id]
	local lines, residue = {}, {}
	local touches = entry.touches
	local last = touches[#touches]
	table.insert(lines, `{spec.label}: {spec.states[if entry.changed then 2 else 1]}.`)
	if not last then
		table.insert(lines, "Nothing suggests it has been touched tonight.")
		return { lines = lines, residue = residue, item = entry.item, touched = false }
	end
	table.insert(lines, `Used {howLong(now - last.at)}{if #touches > 1 then ", and more than once" else ""}.`)
	if last.damp and now - last.at < 90 then
		table.insert(lines, "Beads of rainwater cling to it.")
	end
	local clarity = 1 - (now - last.at) / Config.TRACE_LIFETIME
	if last.faint then
		clarity *= 0.45
	end
	if clarity <= 0.05 then
		table.insert(lines, "Any residue has long since dispersed.")
	else
		-- Clear traces name one species' residue; weaker ones leave two or three possibilities.
		local count = if clarity > 0.65 then 1 elseif clarity > 0.3 then 2 else 3
		local rng = Rng.derive(self.seed, `trace{id}{math.floor(last.at * 10)}`)
		local pool = { last.species }
		for _, species in rng:shuffled(Catalog.SPECIES_ORDER) do
			if #pool < count and species ~= last.species then
				table.insert(pool, species)
			end
		end
		for _, species in rng:shuffled(pool) do
			table.insert(residue, species)
		end
		local names = {}
		for _, species in residue do
			table.insert(names, Catalog.SPECIES[species].residue)
		end
		table.insert(lines, `Residue: {table.concat(names, " or ")}{if last.faint then " (faint, as though through gloves)" else ""}.`)
	end
	if spec.kind == "wardrobe" and entry.garment then
		table.insert(lines, `A {entry.garment} coat hangs here{if entry.garmentDamp then ", still wet from the rain" else ""}.`)
	end
	return { lines = lines, residue = residue, item = entry.item, touched = true }
end

return ObjectLedger
