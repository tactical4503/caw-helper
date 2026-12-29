--!strict
-- Confidential objectives and the incomplete clues that describe their targets.
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local Rng = require("./Rng")
local Types = require("./Types")

type Actor = Types.Actor
type Objective = Types.Objective

local Objectives = {}

-- First players dealt in get the roles that create the most story; everyone else follows round.
Objectives.ORDER = { "contract", "investigate", "protect", "retrieve", "broker", "errands" }
Objectives.STASHES = { "trunk_theatre", "trunk_205", "icebox", "case_202", "desk_201" }
Objectives.DROPS = { "planter", "crate" }

local function blank(kind: string, title: string, brief: string, need: number): Objective
	return {
		kind = kind,
		title = title,
		brief = brief,
		clues = {},
		target = nil,
		item = nil,
		container = nil,
		drop = nil,
		tasks = {},
		count = 0,
		need = need,
		status = "open",
	}
end

-- Three clues from a larger pool; one is hearsay and is wrong four times in ten.
function Objectives.describe(rng: Rng.Rng, subject: Actor): { string }
	local look = subject.look
	local function facts(l: Catalog.Look, haunt: string): { string }
		return {
			`They are {Catalog.SPECIES[l.species].label}.`,
			`They came down to dinner in a {l.garment} coat.`,
			if l.headwear == "no hat" then "They never wear a hat." else `They are fond of a {l.headwear}.`,
			`Their cobbler is {Catalog.FOOTWEAR[l.footwear].maker}.`,
			`They favour the {Hotel.zoneById[haunt].label}.`,
		}
	end
	local truth = facts(look, subject.haunt)
	local order = rng:shuffled({ 1, 2, 3, 4, 5 })
	local clues = { truth[order[1]], truth[order[2]] }
	local rumour = truth[order[3]]
	if rng:chance(0.4) then
		local false_look: Catalog.Look = {
			species = rng:pick(Catalog.SPECIES_ORDER),
			garment = rng:pick(Catalog.GARMENT_ORDER),
			headwear = rng:pick(Catalog.HEADWEAR_ORDER),
			footwear = rng:pick(Catalog.FOOTWEAR_ORDER),
			gloves = false,
		}
		rumour = facts(false_look, (rng:pick(Hotel.haunts) :: any).zone)[order[3]]
	end
	table.insert(clues, `Hearsay: "{rumour}"`)
	return clues
end

function Objectives.errands(rng: Rng.Rng, count: number): Objective
	local o = blank("errands", "House Errands", "Small favours for the hotel. They are honest work, and excellent cover.", count)
	local pool: { Hotel.ObjectSpec } = {}
	for _, spec in Hotel.objects do
		if spec.errand then
			table.insert(pool, spec)
		end
	end
	local picks = rng:shuffled(pool)
	for i = 1, count do
		table.insert(o.tasks, { id = picks[i].id, text = picks[i].errand :: string, done = false })
	end
	return o
end

function Objectives.make(kind: string, rng: Rng.Rng, owner: Actor, everyone: { Actor }, contractTarget: Actor?): Objective
	local function someone(preferPlayers: boolean): Actor?
		local players: { Actor }, others: { Actor } = {}, {}
		for _, a in everyone do
			if a ~= owner and a.state == "active" then
				table.insert(if a.isPlayer then players else others, a)
			end
		end
		if #players > 0 and (#others == 0 or rng:chance(if preferPlayers then 0.65 else 0.4)) then
			return rng:pick(players)
		end
		return if #others > 0 then rng:pick(others) else nil
	end

	if kind == "contract" or kind == "protect" then
		local target = if kind == "protect" and contractTarget and contractTarget ~= owner then contractTarget else someone(kind == "contract")
		if target then
			local o = if kind == "contract"
				then blank(
					"contract",
					"A Private Commission",
					"Your client wants one guest out of the picture. Put them down, or slip them the sealed envelope that persuades them to leave quietly. You have one envelope.",
					1
				)
				else blank(
					"protect",
					"A Quiet Guardianship",
					"Someone here is in danger and must not be told. Work out who they are, study them to be sure, and see they are still standing at checkout.",
					1
				)
			o.target = target.id
			o.clues = Objectives.describe(rng, target)
			return o
		end
		kind = "errands"
	end
	if kind == "investigate" then
		local o = blank(
			"investigate",
			"A Discreet Inquiry",
			"The house expects trouble tonight. When something happens, gather evidence and formally accuse the person responsible. The staff will act on your word, so be right.",
			1
		)
		o.clues = {
			"The Meridian Ledger is kept in the manager's safe.",
			"Wet shoes tell stories on rugs.",
			"Witnesses are sincere more often than they are correct.",
		}
		return o
	elseif kind == "retrieve" then
		local o = blank(
			"retrieve",
			"An Item Gone Astray",
			"A sealed valise is hidden somewhere in the hotel. Find it and leave it at the arranged place without explaining yourself to anybody.",
			1
		)
		local stashes = rng:shuffled(Objectives.STASHES)
		o.item, o.container, o.drop = `valise:{owner.id}`, stashes[1], rng:pick(Objectives.DROPS)
		local a, b = Hotel.objectById[stashes[1]], Hotel.objectById[stashes[2]]
		if rng:chance(0.5) then
			a, b = b, a
		end
		o.clues = {
			`It is in one of two places: the {Hotel.zoneAt(a.x, a.y, a.z).label} or the {Hotel.zoneAt(b.x, b.y, b.z).label}.`,
			`Leave it at: {Hotel.objectById[o.drop :: string].label}.`,
		}
		return o
	elseif kind == "broker" then
		local o = blank(
			"broker",
			"What the House Knows",
			"A collector pays for secrets. Read confidential documents and collect first-hand testimony: five pieces in all, no two alike.",
			5
		)
		o.clues = { "Machines in this hotel are careless with their correspondence.", "Guests remember more than they realise." }
		return o
	end
	local o = Objectives.errands(rng, 4)
	o.title, o.brief = "An Honest Evening's Work", "The concierge is short-handed and has asked you to help. See to every item on the list before checkout."
	return o
end

return Objectives
