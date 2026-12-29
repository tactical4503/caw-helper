--!strict
-- One match of WARGROUNDS, with no Roblox objects in it. The engine layer feeds in body
-- positions and actions; the sim answers with messages. Secrets (owners, culprits, targets)
-- stay in here until the results screen.
local Config = require("@game/ReplicatedStorage/WARGROUNDS/Config")
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local Identity = require("./Identity")
local NpcDirector = require("./NpcDirector")
local ObjectLedger = require("./ObjectLedger")
local Objectives = require("./Objectives")
local Rng = require("./Rng")
local Tracks = require("./Tracks")
local Types = require("./Types")
local Weather = require("./Weather")
local WitnessMemory = require("./WitnessMemory")

type Actor = Types.Actor
type Objective = Types.Objective
type Incident = Types.Incident

type PendingQuestion = {
	id: number,
	asker: string,
	witness: string,
	answerAt: number,
	deadline: number,
	memory: WitnessMemory.Memory?, -- what will be said when answerAt arrives
	answered: boolean,
}
type Options = { duration: number?, npcs: number? }
type Fields = {
	seed: number,
	duration: number,
	now: number,
	started: boolean,
	finished: boolean,
	forecast: Weather.Forecast,
	weatherName: string,
	strikeIndex: number,
	power: boolean,
	actors: { Actor },
	byId: { [string]: Actor },
	names: { string },
	register: { { name: string, species: string } },
	tracks: Tracks.Tracks,
	ledger: ObjectLedger.ObjectLedger,
	director: NpcDirector.NpcDirector,
	incidents: { Incident },
	questions: { PendingQuestion },
	nextQuestion: number,
	hits: { [string]: { by: string, at: number } },
	outbox: { Types.Message },
	chronicle: { { at: number, text: string } },
	vitals: { [string]: string },
	rngCast: Rng.Rng,
	rngMind: Rng.Rng,
	rngSocial: Rng.Rng,
	nextChatter: number,
	theftAt: number,
	-- The engine layer replaces this with a raycast.
	canSee: (viewer: Actor, subject: Actor) -> boolean,
}

local GameSim = {}
GameSim.__index = GameSim
export type GameSim = typeof(setmetatable({} :: Fields, GameSim))

local REWARD = { contract = 100, envelope = 70, investigate = 100, protect = 80, retrieve = 90, broker = 80, errands = 70 }

local function distance(a: Actor, x: number, y: number, z: number): number
	return math.sqrt((a.x - x) ^ 2 + (a.y - y) ^ 2 + (a.z - z) ^ 2)
end
local function apart(a: Actor, b: Actor): number
	return distance(a, b.x, b.y, b.z)
end
local function zoneOf(a: Actor): Hotel.Zone
	return Hotel.zoneAt(a.x, a.y, a.z)
end

---------------------------------------------------------------------------------------------
-- Setup
---------------------------------------------------------------------------------------------
function GameSim.new(seed: number, options: Options?): GameSim
	local opts: Options = options or {}
	local duration = opts.duration or Config.MATCH_SECONDS
	local cast = Rng.derive(seed, "cast")
	local forecast = Weather.forecast(seed, duration)
	local self = setmetatable(
		{
			seed = seed,
			duration = duration,
			now = 0,
			started = false,
			finished = false,
			forecast = forecast,
			weatherName = "",
			strikeIndex = 1,
			power = true,
			actors = {},
			byId = {},
			names = cast:shuffled(Catalog.NAMES),
			register = {},
			tracks = Tracks.new(seed),
			ledger = ObjectLedger.new(seed),
			director = NpcDirector.new(seed),
			incidents = {},
			questions = {},
			nextQuestion = 1,
			hits = {},
			outbox = {},
			chronicle = {},
			vitals = {},
			rngCast = cast,
			rngMind = Rng.derive(seed, "mind"),
			rngSocial = Rng.derive(seed, "social"),
			nextChatter = 40,
			theftAt = 0,
			canSee = function(a: Actor, b: Actor): boolean
				local za, zb = zoneOf(a), zoneOf(b)
				return za == zb or (za.exterior and zb.exterior)
			end,
		} :: Fields,
		GameSim
	)
	for _ = 1, opts.npcs or Config.NPC_COUNT do
		self:addGuest(false)
	end
	return self
end

function GameSim.send(self: GameSim, to: string, kind: string, data: any)
	local recipient = self.byId[to]
	if recipient and not recipient.isPlayer then
		return -- NPCs have no screen
	end
	table.insert(self.outbox, { to = to, kind = kind, data = data })
end
function GameSim.drain(self: GameSim): { Types.Message }
	local out = self.outbox
	self.outbox = {}
	return out
end
local function chronicle(self: GameSim, text: string)
	table.insert(self.chronicle, { at = self.now, text = text })
end
local function toast(self: GameSim, to: string, text: string)
	self:send(to, "toast", { text = text })
end
local function note(self: GameSim, actor: Actor, category: string, title: string, lines: { string }, extra: { [string]: any }?)
	if not actor.isPlayer then
		return
	end
	local data: { [string]: any } = { category = category, title = title, lines = lines, at = self.now }
	for k, v in extra or {} do
		data[k] = v
	end
	self:send(actor.id, "note", data)
end

-- Ids are random tokens, identical in form for people and NPCs.
function GameSim.addGuest(self: GameSim, isPlayer: boolean): Actor
	local rng = self.rngCast
	local id
	repeat
		id = string.format("G%05X", rng:int(0, 0xFFFFF))
	until not self.byId[id]
	local species = rng:pick(Catalog.SPECIES_ORDER)
	local index = #self.register + 1
	local base = self.names[(index - 1) % #self.names + 1]
	local actor: Actor = {
		id = id,
		isPlayer = isPlayer,
		name = if index > #self.names then `{base} {string.rep("I", index // #self.names + 1)}` else base,
		look = {
			species = species,
			garment = rng:pick(Catalog.GARMENT_ORDER),
			headwear = rng:pick(Catalog.HEADWEAR_ORDER),
			footwear = rng:pick(Catalog.FOOTWEAR_ORDER),
			gloves = rng:chance(0.3),
		},
		skin = rng:int(1, #Catalog.SPECIES[species].skins),
		haunt = (rng:pick(Hotel.haunts) :: any).zone,
		personality = rng:pick(Catalog.PERSONALITIES),
		x = 0,
		y = 3,
		z = 60,
		yaw = 0,
		placed = false,
		state = "active",
		health = 100,
		wetness = 0,
		stride = 0,
		leftFoot = false,
		charges = Config.COIL_CHARGES,
		rechargeAt = 0,
		readyAt = 0,
		hurtAt = -100,
		residueUntil = -1,
		downedAt = 0,
		downedBy = nil,
		returnAt = 0,
		memories = {},
		familiarity = {},
		studied = {},
		studiedCount = 0,
		evidence = {},
		evidenceCount = 0,
		documents = {},
		heard = {},
		answeredAt = -1000,
		introducedAt = -1000,
		accusations = Config.ACCUSATIONS,
		envelope = true,
		carrying = nil,
		objective = nil,
		errands = nil,
		score = 0,
		deeds = {},
	}
	table.insert(self.actors, actor)
	self.byId[id] = actor
	table.insert(self.register, { name = actor.name, species = species })
	if not isPlayer then
		-- NPCs begin the evening already spread through the hotel.
		local home = nil :: any
		for _, h in Hotel.haunts do
			if h.zone == actor.haunt then
				home = h
			end
		end
		local node = Hotel.nodes[rng:pick(home.nodes :: { string })]
		actor.x, actor.y, actor.z, actor.placed = node.x, node.y + 3, node.z, true
		self.director:add(id, actor.haunt, node.id)
	end
	return actor
end

local function sendDossier(self: GameSim, actor: Actor)
	if not actor.isPlayer then
		return
	end
	local function public(o: Objective?): any
		if not o then
			return nil
		end
		local tasks = {}
		for _, t in o.tasks do
			table.insert(tasks, { text = t.text, done = t.done })
		end
		return { title = o.title, brief = o.brief, clues = o.clues, tasks = tasks, count = o.count, need = o.need, status = o.status }
	end
	self:send(actor.id, "dossier", { name = actor.name, look = actor.look, objective = public(actor.objective), errands = public(actor.errands) })
end

local function deal(self: GameSim, actor: Actor, kind: string)
	local contractTarget: Actor?
	for _, a in self.actors do
		local o = a.objective
		if o and o.kind == "contract" and o.target then
			contractTarget = self.byId[o.target]
		end
	end
	local rng = Rng.derive(self.seed, `objective{actor.id}{#self.actors}{actor.score}`)
	local o = Objectives.make(kind, rng, actor, self.actors, contractTarget)
	actor.objective = o
	if o.container and o.item then
		local entry = self.ledger.entries[o.container]
		if entry.item then -- two couriers drew the same trunk: use the next free one
			for _, id in Objectives.STASHES do
				if not self.ledger.entries[id].item then
					entry, o.container = self.ledger.entries[id], id
					local spec = Hotel.objectById[id]
					o.clues[1] = `It is in the {Hotel.zoneAt(spec.x, spec.y, spec.z).label}.`
					break
				end
			end
		end
		if entry.item then
			actor.objective = Objectives.make("errands", rng, actor, self.actors, nil)
		else
			entry.item = o.item
		end
	end
end

-- `forced` lets a tester pick the first player's objective.
function GameSim.begin(self: GameSim, forced: string?)
	self.started = true
	self.ledger.entries.safe.item = "ledger"
	local rng = Rng.derive(self.seed, "deal")
	local players: { Actor }, civilians: { Actor } = {}, {}
	for _, a in self.actors do
		table.insert(if a.isPlayer then players else civilians, a)
	end
	players = rng:shuffled(players)
	local offset = if #players == 1 then rng:int(0, #Objectives.ORDER - 1) else 0
	for i, a in players do
		local kind = Objectives.ORDER[(i - 1 + offset) % #Objectives.ORDER + 1]
		deal(self, a, if i == 1 and forced and table.find(Objectives.ORDER, forced) then forced else kind)
		a.errands = Objectives.errands(Rng.derive(self.seed, `errands{a.id}`), 2)
		sendDossier(self, a)
	end
	if #civilians > 0 then
		self.theftAt = rng:range(15, 40)
	end
	chronicle(self, `The evening begins at {Hotel.NAME}.`)
end

-- Someone who joins mid-match arrives as a late guest with honest work to do.
function GameSim.joinLate(self: GameSim): Actor
	local actor = self:addGuest(true)
	if not self.started then
		return actor -- arrived while bodies were loading: dealt in with everyone else
	end
	deal(self, actor, "errands")
	actor.errands = nil
	sendDossier(self, actor)
	return actor
end

function GameSim.resync(self: GameSim, id: string)
	local actor = self.byId[id]
	if not actor then
		return
	end
	sendDossier(self, actor)
	self.vitals[id] = ""
	self:send(id, "weather", { name = self.weatherName, rain = Weather.at(self.forecast, self.now).rain })
	for _, p in self.tracks.prints do
		self:send(id, "print", { id = p.id, x = p.x, y = p.y, z = p.z, yaw = p.yaw, strength = p.strength, life = p.life, age = self.now - p.born })
	end
	for _, i in self.incidents do
		if i.known then
			self:send(
				id,
				"case",
				{ id = i.id, title = if i.kind == "theft" then "The Missing Ledger" else "An Assault", place = i.place, solved = i.solvedBy ~= nil }
			)
		end
	end
end

---------------------------------------------------------------------------------------------
-- Consequences
---------------------------------------------------------------------------------------------
local function deed(actor: Actor, name: string)
	actor.deeds[name] = (actor.deeds[name] or 0) + 1
end

local function witness(self: GameSim, doer: Actor, what: string, salience: number, loud: boolean?)
	local zone = zoneOf(doer)
	local lit = self.power and (zone.lit or zone.id == "canopy")
	for _, a in self.actors do
		if a == doer or a.state ~= "active" or not a.placed then
			continue
		end
		local d = apart(a, doer)
		local sees = d <= Config.WITNESS_RANGE and self.canSee(a, doer)
		if not sees and not (loud and d < 90) then
			continue
		end
		local memory = WitnessMemory.perceive(self.rngMind, a.personality, {
			about = doer.id,
			at = self.now,
			deed = if sees then what else "making a dreadful noise",
			place = `in the {zone.label}`,
			look = doer.look,
			salience = salience,
			distance = d,
			lit = lit,
			heardOnly = not sees,
		}, a.familiarity[doer.id] or 0)
		if memory then
			WitnessMemory.remember(a.memories, memory)
		end
	end
end

local function fulfil(self: GameSim, actor: Actor, o: Objective, points: number, line: string)
	if o.status ~= "open" then
		return
	end
	o.status = "fulfilled"
	actor.score += points
	toast(self, actor.id, line)
	sendDossier(self, actor)
end
local function fail(self: GameSim, actor: Actor, line: string)
	local o = actor.objective
	if o and o.status == "open" then
		o.status = "failed"
		toast(self, actor.id, line)
		sendDossier(self, actor)
	end
end

local function evidence(actor: Actor, key: string)
	if not actor.evidence[key] then
		actor.evidence[key] = true
		actor.evidenceCount += 1
	end
end

local function secretLearned(self: GameSim, actor: Actor)
	local o = actor.objective
	if o and o.kind == "broker" and o.status == "open" then
		o.count += 1
		if o.count >= o.need then
			fulfil(self, actor, o, REWARD.broker, "Five secrets, neatly folded. The collector will be delighted.")
		else
			sendDossier(self, actor)
		end
	end
end

local function publish(self: GameSim, incident: Incident)
	if incident.known then
		return
	end
	incident.known = true
	local title = if incident.kind == "theft" then "The Missing Ledger" else "An Assault"
	self:send("*", "case", { id = incident.id, title = title, place = incident.place, solved = false })
	self:send("*", "announce", {
		text = if incident.kind == "theft"
			then "House announcement: an item has gone missing from the Manager's Office. Guests are asked to remain charming."
			else `House announcement: a guest has been hurt in the {incident.place}. The bar remains open.`,
	})
end

local function incident(self: GameSim, kind: string, culprit: Actor, place: string, victim: Actor?, object: string?, delay: number)
	table.insert(self.incidents, {
		id = `case{#self.incidents + 1}`,
		kind = kind,
		at = self.now,
		place = place,
		culprit = culprit.id,
		victim = if victim then victim.id else nil,
		object = object,
		known = false,
		announceAt = self.now + delay,
		solvedBy = nil,
	})
end

-- Leaves play: carried off by the house doctor, escorted out, persuaded, or disconnected.
local function depart(self: GameSim, actor: Actor, manner: string)
	if actor.state == "gone" then
		return
	end
	actor.state = "gone"
	if actor.carrying then
		-- Whatever they carried is handed in: it goes back where it can be found again.
		local where = if actor.carrying == "ledger" then "safe" else nil
		for _, id in Objectives.STASHES do
			if not where and not self.ledger.entries[id].item then
				where = id
			end
		end
		if where then
			self.ledger.entries[where].item = actor.carrying
		end
		actor.carrying = nil
	end
	self:send("world", "gone", { id = actor.id })
	for _, a in self.actors do
		local o = a.objective
		if a.state ~= "gone" and o and o.target == actor.id and o.status == "open" then
			if manner == "left" then
				deal(self, a, o.kind)
				toast(self, a.id, "Your information has changed. Consult your dossier.")
				sendDossier(self, a)
			elseif o.kind == "contract" then
				fulfil(self, a, o, 40, "Your target is gone, though not by your hand. The client pays a reduced fee.")
			else
				fail(self, a, "The guest you were guarding is gone.")
			end
		end
	end
	if actor.isPlayer and manner ~= "left" then
		fail(self, actor, "Your commission ends here.")
		actor.returnAt = self.now + Config.RETURN_SECONDS
		self:send(actor.id, "announce", { text = "You will return shortly, as somebody else." })
	end
end

local function down(self: GameSim, victim: Actor, by: Actor, how: string)
	victim.state, victim.health, victim.downedAt, victim.downedBy = "downed", 0, self.now, by.id
	self:send("world", "downed", { id = victim.id, downed = true })
	toast(self, victim.id, "You are down. Someone may yet help you up.")
	deed(by, "takedown")
	chronicle(self, `{by.name} put {victim.name} down {how} in the {zoneOf(victim).label}.`)
	incident(self, "assault", by, zoneOf(victim).label, victim, nil, 8)
	local o = by.objective
	local hit = self.hits[by.id]
	if o and o.kind == "contract" and o.target == victim.id and o.status == "open" then
		deed(by, "contract")
		fulfil(self, by, o, REWARD.contract, "It is done. Leave the room at an ordinary pace.")
	elseif hit and hit.by == victim.id and self.now - hit.at < 20 then
		toast(self, by.id, "They struck first. The house will understand.")
	else
		deed(by, "unsanctioned")
		by.score -= 40
		toast(self, by.id, "That was nobody's business but your own, and people will remember it.")
	end
end

local function hurt(self: GameSim, victim: Actor, by: Actor, amount: number, how: string)
	victim.health -= amount
	victim.hurtAt = self.now
	self:send("world", "hurt", { id = victim.id })
	-- The victim always gets a look, however brief.
	local memory = WitnessMemory.perceive(self.rngMind, victim.personality, {
		about = by.id,
		at = self.now,
		deed = "attacking me",
		place = `in the {zoneOf(victim).label}`,
		look = by.look,
		salience = 1,
		distance = math.min(apart(victim, by), 20),
		lit = self.power,
		heardOnly = false,
	}, 1)
	if memory then
		WitnessMemory.remember(victim.memories, memory)
	end
	if victim.health <= 0 then
		down(self, victim, by, how)
	else
		self.hits[victim.id] = { by = by.id, at = self.now }
	end
end

---------------------------------------------------------------------------------------------
-- Actions. Every handler re-checks range and state: nothing the caller says is trusted.
---------------------------------------------------------------------------------------------
type Args = { [string]: any }
type Handler = (self: GameSim, actor: Actor, args: Args) -> (boolean, string?)
local actions: { [string]: Handler } = {}

local function reachObject(actor: Actor, id: any): Hotel.ObjectSpec?
	local spec = if type(id) == "string" then Hotel.objectById[id] else nil
	if not spec or math.abs(spec.y - actor.y) > 9 then
		return nil
	end
	-- Measure to the object's nearest face, so wide furniture is usable from its end.
	local dx = math.max(math.abs(actor.x - spec.x) - spec.sx / 2, 0)
	local dz = math.max(math.abs(actor.z - spec.z) - spec.sz / 2, 0)
	return if dx * dx + dz * dz <= Config.REACH ^ 2 then spec else nil
end
local function reachActor(self: GameSim, actor: Actor, id: any, range: number): Actor?
	local subject = if type(id) == "string" then self.byId[id] else nil
	if not subject or subject == actor or subject.state == "gone" or apart(actor, subject) > range then
		return nil
	end
	return subject
end
-- Whoever is closest in front of you.
local function facing(self: GameSim, actor: Actor, range: number): Actor?
	local fx, fz = -math.sin(actor.yaw), -math.cos(actor.yaw)
	local best: Actor?, bestD = nil, range
	for _, a in self.actors do
		if a ~= actor and a.state == "active" and a.placed then
			local d = apart(actor, a)
			if d < bestD and (d < 1 or ((a.x - actor.x) * fx + (a.z - actor.z) * fz) / d > 0.35) and self.canSee(actor, a) then
				best, bestD = a, d
			end
		end
	end
	return best
end

local SALIENCE = { container = 0.85, wardrobe = 0.75, breaker = 0.9, drop = 0.7, read = 0.5, toggle = 0.35, door = 0.12, elevator = 0.15 }

local function setPower(self: GameSim, on: boolean)
	if self.power ~= on then
		self.power = on
		self:send("world", "power", { on = on })
		self:send(
			"*",
			"announce",
			{ text = if on then "The lights return, a little embarrassed." else "The hotel goes dark. Somewhere, a glass is set down very carefully." }
		)
	end
end

local function setChanged(self: GameSim, id: string, changed: boolean)
	self.ledger.entries[id].changed = changed
	self:send("world", "object", { id = id, changed = changed })
end

actions.use = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	local spec = reachObject(actor, args.object)
	if not spec then
		return false, "Out of reach."
	end
	local entry = self.ledger.entries[spec.id]
	if spec.kind == "elevator" then
		if not self.power then
			return false, "The lift is dead without power."
		end
		local going = if spec.id == "lift_1" then 16 else -16
		local riders = {}
		local floor = Hotel.floorOf(actor.y)
		for _, a in self.actors do
			if
				a.state ~= "gone"
				and Hotel.floorOf(a.y) == floor
				and a.x >= Hotel.lift.x0 - 1
				and a.x <= Hotel.lift.x1
				and a.z >= Hotel.lift.z0
				and a.z <= Hotel.lift.z1
			then
				a.y += going
				table.insert(riders, a.id)
			end
		end
		if #riders == 0 then
			return false, "Step inside first."
		end
		self:send("world", "lift", { ids = riders, dy = going })
	elseif spec.kind == "breaker" then
		setPower(self, not self.power)
		setChanged(self, spec.id, not self.power)
		deed(actor, "breaker")
		chronicle(self, `{actor.name} {if self.power then "restored" else "cut"} the power.`)
	elseif spec.kind == "wardrobe" then
		local old, wasDamp = entry.garment, entry.garmentDamp
		entry.garment, entry.garmentDamp = actor.look.garment, actor.wetness > 0.25
		actor.look.garment = old :: string
		actor.wetness = if wasDamp then math.max(actor.wetness * 0.5, 0.3) else actor.wetness * 0.5 -- shoes stay wet
		setChanged(self, spec.id, true)
		self:send("world", "look", { id = actor.id })
		deed(actor, "disguise")
		toast(self, actor.id, `You are now the guest in the {actor.look.garment} coat. Your old one hangs here for anyone to find.`)
		sendDossier(self, actor)
	elseif spec.kind == "read" then
		setChanged(self, spec.id, true)
		if spec.document == "register" then
			local lines = {}
			for _, r in self.register do
				table.insert(lines, `{r.name}, {Catalog.SPECIES[r.species].label}`)
			end
			table.sort(lines)
			note(self, actor, "Documents", "Guest register", lines)
		else
			note(self, actor, "Documents", spec.label, { spec.document or "" })
		end
		if not actor.documents[spec.id] then
			actor.documents[spec.id] = true
			secretLearned(self, actor)
		end
	elseif spec.kind == "container" or spec.kind == "drop" then
		setChanged(self, spec.id, true)
		local o = actor.objective
		if actor.carrying and spec.kind == "drop" then
			local item = actor.carrying
			actor.carrying = nil
			if o and o.item == item and o.drop == spec.id then
				deed(actor, "delivery")
				chronicle(self, `{actor.name} delivered a sealed valise to the {spec.label}.`)
				fulfil(self, actor, o, REWARD.retrieve, "The valise is where it should be. You were never here.")
			elseif item == "ledger" then
				deed(actor, "delivery")
				actor.score += 60
				chronicle(self, `{actor.name} passed the Meridian Ledger to an unknown buyer.`)
				toast(self, actor.id, "A gloved hand takes the ledger. Payment will follow.")
			else
				actor.carrying = item
				toast(self, actor.id, "This is not the place your instructions named.")
			end
		elseif actor.carrying and not entry.item then
			entry.item = actor.carrying
			actor.carrying = nil
			toast(self, actor.id, `Hidden in the {spec.label}.`)
			chronicle(self, `{actor.name} hid something in the {spec.label}.`)
		elseif entry.item and not actor.carrying and spec.kind == "container" then
			local item = entry.item :: string
			actor.carrying, entry.item = item, nil
			if item == "ledger" then
				toast(self, actor.id, "The Meridian Ledger. Several people would like this very much.")
				if spec.id == "safe" then
					deed(actor, "theft")
					chronicle(self, `{actor.name} took the Meridian Ledger from the safe.`)
					incident(self, "theft", actor, zoneOf(actor).label, nil, "safe", 30)
				end
			elseif o and o.item == item then
				toast(self, actor.id, "The valise. Now take it to the arranged place.")
			else
				toast(self, actor.id, "A sealed valise. It is not yours, which has never stopped anyone.")
			end
		else
			toast(self, actor.id, if entry.item then "Your hands are full." else "Nothing inside.")
		end
	else
		setChanged(self, spec.id, not entry.changed)
	end
	self.ledger:touch(spec.id, {
		owner = actor.id,
		species = actor.look.species,
		at = self.now,
		faint = actor.look.gloves,
		damp = actor.wetness > 0.3,
	})
	for _, o in { actor.objective, actor.errands } do
		for _, task in (o :: Objective).tasks do
			if task.id == spec.id and not task.done and (o :: Objective).status == "open" then
				task.done = true
				(o :: Objective).count += 1
				actor.score += 10
				if (o :: Objective).count >= (o :: Objective).need then
					deed(actor, "errand")
					fulfil(self, actor, o :: Objective, if o == actor.objective then REWARD.errands else 10, "Errands finished. The concierge is touched.")
				else
					sendDossier(self, actor)
				end
			end
		end
	end
	witness(self, actor, `using the {string.lower(spec.label)}`, (SALIENCE :: any)[spec.kind])
	return true, nil
end

actions.inspect = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	local spec = reachObject(actor, args.object)
	if not spec then
		return false, "Out of reach."
	end
	local finding = self.ledger:read(spec.id, self.now)
	if finding.item == "ledger" and spec.id ~= "safe" then
		table.insert(finding.lines, "Wrapped in a napkin at the back: the Meridian Ledger.")
	elseif finding.item and finding.item ~= "ledger" then
		table.insert(finding.lines, "A sealed valise is tucked out of sight.")
	elseif spec.id == "safe" and not finding.item then
		table.insert(finding.lines, "The Meridian Ledger is not here.")
		for _, i in self.incidents do
			if i.object == "safe" then
				publish(self, i)
			end
		end
	end
	if finding.touched then
		local touches = self.ledger.entries[spec.id].touches
		evidence(actor, `object:{spec.id}:{touches[#touches].at}`)
	end
	note(self, actor, "Evidence", spec.label, finding.lines, { residue = finding.residue })
	witness(self, actor, `examining the {string.lower(spec.label)}`, 0.2)
	return true, nil
end

actions.examineFloor = function(self: GameSim, actor: Actor): (boolean, string?)
	local print = self.tracks:nearest(actor.x, actor.y - 3, actor.z, Config.PRINT_REACH, self.now)
	if not print then
		return false, "No tracks here that you can make out."
	end
	local r = self.tracks:read(print, self.now)
	local lines = {
		`A {r.quality} wet print on the {r.surface}, {r.age}, heading {r.heading}.`,
		if #r.candidates == 1 then `Sole pattern: {r.candidates[1]}.` else `Sole pattern could be {table.concat(r.candidates, " or ")}.`,
	}
	-- One's own shoes are the easiest thing in the world to mistake for a clue.
	if print.owner == actor.id then
		table.insert(lines, "On reflection, these are your own.")
	else
		evidence(actor, `print:{print.owner}:{print.id // 12}`)
	end
	note(self, actor, "Evidence", `Track in the {Hotel.zoneAt(print.x, actor.y, print.z).label}`, lines, { footwear = r.candidates })
	return true, nil
end

actions.study = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	local subject = reachActor(self, actor, args.subject, Config.REACH + 2)
	if not subject then
		return false, "They have moved on."
	end
	local record = actor.studied[subject.id]
	if not record then
		actor.studiedCount += 1
		record = { label = `Subject {actor.studiedCount}`, at = self.now }
		actor.studied[subject.id] = record
	end
	record.at = self.now
	local look = subject.look
	local lines = { `Appears to be {Catalog.describe(look)}.` }
	local footwear: { string }? = nil
	if apart(actor, subject) <= Config.STUDY_CLEAR_RANGE and self.power then
		footwear = { look.footwear }
		table.insert(lines, `Shoes by {Catalog.FOOTWEAR[look.footwear].maker}: {look.footwear} sole.`)
	else
		table.insert(lines, "You could not get a clear look at the shoes.")
	end
	if look.gloves then
		table.insert(lines, "Wears gloves.")
	end
	if subject.wetness > 0.3 then
		table.insert(lines, "Damp from the rain.")
	end
	if subject.carrying then
		table.insert(lines, "Something heavy is pulling at the lining of the coat.")
	end
	if self.now < subject.residueUntil then
		table.insert(lines, "A smell of scorched ozone clings to one sleeve.")
		evidence(actor, `ozone:{subject.id}`)
	end
	note(self, actor, "People", record.label, lines, { subject = subject.id, footwear = footwear })
	if subject.isPlayer and self.rngSocial:chance(0.6) then
		toast(self, subject.id, "You have the distinct feeling of being looked at.")
	end
	return true, nil
end

local function compose(witnessActor: Actor, memory: WitnessMemory.Memory?, now: number): (string, WitnessMemory.Testimony?)
	if not memory then
		return `{witnessActor.personality.opener} I've seen nothing out of the ordinary.`, nil
	end
	local t = WitnessMemory.speak(memory, now)
	return `{witnessActor.personality.opener} {t.text}`, t
end

actions.question = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	local subject = reachActor(self, actor, args.subject, Config.REACH + 2)
	if not subject or subject.state ~= "active" then
		return false, "They have moved on."
	end
	if self.now - subject.answeredAt < Config.TESTIMONY_COOLDOWN then
		return false, "They have said all they care to for the moment."
	end
	subject.answeredAt = self.now
	subject.familiarity[actor.id] = (subject.familiarity[actor.id] or 0) + 1
	local q: PendingQuestion = {
		id = self.nextQuestion,
		asker = actor.id,
		witness = subject.id,
		-- Same delay either way, so timing never reveals who is a real person.
		answerAt = self.now + Config.TESTIMONY_DELAY + self.rngSocial:range(0, Config.TESTIMONY_ANSWER_WINDOW - Config.TESTIMONY_DELAY),
		deadline = self.now + Config.TESTIMONY_ANSWER_WINDOW,
		memory = nil,
		answered = false,
	}
	self.nextQuestion += 1
	table.insert(self.questions, q)
	toast(self, actor.id, "They consider the question...")
	local truth = WitnessMemory.best(subject.memories, self.now, actor.id)
	if subject.isPlayer then
		q.answerAt = q.deadline
		self:send(subject.id, "question", {
			id = q.id,
			seconds = Config.TESTIMONY_ANSWER_WINDOW,
			from = Catalog.describe(actor.look),
			truth = if truth then (compose(subject, truth, self.now)) else nil,
		})
	else
		local refuses = (actor.deeds.unsanctioned or 0) > 0 and self.rngSocial:chance(0.4)
		q.memory = if refuses then nil else truth
		q.answered = true
	end
	return true, nil
end

actions.answer = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	for _, q in self.questions do
		if q.id == args.id and q.witness == actor.id and not q.answered then
			q.answered = true
			q.answerAt = math.max(self.now, q.deadline - Config.TESTIMONY_ANSWER_WINDOW + Config.TESTIMONY_DELAY)
			if args.choice == "truth" then
				q.memory = WitnessMemory.best(actor.memories, self.now, q.asker)
			elseif args.choice == "mislead" then
				local rng = self.rngSocial
				local base = WitnessMemory.best(actor.memories, self.now, q.asker)
				deed(actor, "lie")
				q.memory = {
					about = "",
					at = if base then base.at else self.now - 60,
					deed = if base then base.deed else "using the manager's safe",
					place = if base then base.place else "in the Manager's Office",
					salience = 1,
					confidence = rng:range(0.5, 0.95),
					species = rng:pick(Catalog.SPECIES_ORDER),
					garment = rng:pick(Catalog.GARMENT_ORDER),
					headwear = rng:pick(Catalog.HEADWEAR_ORDER),
				}
			end
			return true, nil
		end
	end
	return false, "The moment has passed."
end

local function announceName(self: GameSim, actor: Actor, name: string)
	actor.introducedAt = self.now
	for _, a in self.actors do
		if a ~= actor and a.isPlayer and a.state == "active" and apart(a, actor) < 24 and self.canSee(a, actor) then
			note(
				self,
				a,
				"People",
				`"{name}"`,
				{ `The guest who is {Catalog.describe(actor.look)} gave this name. The register can say whether it suits them.` }
			)
			toast(self, a.id, `{Catalog.describe(actor.look)} says: "{name}, how do you do."`)
		end
	end
end

actions.introduce = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	if self.now - actor.introducedAt < Config.INTRODUCE_COOLDOWN then
		return false, "You have only just introduced yourself."
	end
	for _, r in self.register do
		if r.name == args.name then
			if r.name ~= actor.name then
				deed(actor, "lie")
			end
			announceName(self, actor, r.name)
			toast(self, actor.id, `You introduce yourself as {r.name}.`)
			return true, nil
		end
	end
	return false, "No such guest."
end

local function mayFight(self: GameSim, actor: Actor): string?
	if self.now < Config.GRACE_SECONDS then
		return "Not yet. The evening has barely begun."
	elseif self.now < actor.readyAt then
		return "You need a moment."
	end
	return nil
end

actions.strike = function(self: GameSim, actor: Actor): (boolean, string?)
	local why = mayFight(self, actor)
	if why then
		return false, why
	end
	actor.readyAt = self.now + Config.STRIKE_COOLDOWN
	self:send("world", "swing", { id = actor.id })
	local victim = facing(self, actor, Config.STRIKE_RANGE)
	if not victim then
		return true, nil
	end
	-- From behind, unseen, one blow is enough; face to face it is a fight they can win or leave.
	local toward = (-math.sin(victim.yaw) * (actor.x - victim.x) - math.cos(victim.yaw) * (actor.z - victim.z)) / math.max(apart(actor, victim), 0.1)
	local ambush = toward < -0.4
	witness(self, actor, "striking another guest", 1)
	hurt(self, victim, actor, if ambush then 100 else Config.STRIKE_DAMAGE, if ambush then "from behind" else "in a brawl")
	return true, nil
end

-- `subject` is chosen by the server's own raycast, never by the client.
actions.coil = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	local why = mayFight(self, actor)
	if why then
		return false, why
	elseif actor.charges <= 0 then
		return false, "The coil is still humming back to life."
	end
	actor.readyAt = self.now + Config.COIL_COOLDOWN
	if actor.charges == Config.COIL_CHARGES then
		actor.rechargeAt = self.now + Config.COIL_RECHARGE
	end
	actor.charges -= 1
	actor.residueUntil = self.now + Config.RESIDUE_SECONDS
	witness(self, actor, "firing a coil pistol", 1, true)
	local victim = reachActor(self, actor, args.subject, Config.COIL_RANGE)
	if victim and victim.state == "active" then
		hurt(self, victim, actor, Config.COIL_DAMAGE, "with a coil pistol")
	end
	return true, nil
end

actions.envelope = function(self: GameSim, actor: Actor): (boolean, string?)
	local o = actor.objective
	if not o or o.kind ~= "contract" or not actor.envelope then
		return false, "You have no envelope to give."
	elseif self.now < Config.GRACE_SECONDS then
		return false, "Not yet. The evening has barely begun."
	end
	local subject = facing(self, actor, Config.STRIKE_RANGE)
	if not subject then
		return false, "Nobody is close enough."
	end
	actor.envelope = false
	witness(self, actor, "passing someone an envelope", 0.6)
	if o.target == subject.id and o.status == "open" then
		deed(actor, "contract")
		chronicle(self, `{actor.name} slipped {subject.name} an envelope. {subject.name} left by the service door.`)
		fulfil(self, actor, o, REWARD.envelope, "They read it, turn pale, and ask for their coat. Elegant work.")
		toast(self, subject.id, "The envelope contains everything you hoped nobody knew. You leave at once.")
		depart(self, subject, "persuaded")
	else
		toast(self, actor.id, "They look at it, puzzled. It was meant for somebody else.")
		toast(self, subject.id, "A stranger has handed you an envelope addressed to another guest. Someone here is hunting.")
		chronicle(self, `{actor.name} handed the envelope to the wrong guest.`)
	end
	return true, nil
end

actions.revive = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	local subject = reachActor(self, actor, args.subject, Config.REACH)
	if not subject or subject.state ~= "downed" then
		return false, "They do not need help."
	end
	subject.state, subject.health, subject.hurtAt = "active", 45, self.now
	self:send("world", "downed", { id = subject.id, downed = false })
	deed(actor, "revive")
	actor.score += 25
	toast(self, subject.id, "Someone helps you to your feet.")
	chronicle(self, `{actor.name} helped {subject.name} up.`)
	witness(self, actor, "helping someone up", 0.6)
	return true, nil
end

actions.accuse = function(self: GameSim, actor: Actor, args: Args): (boolean, string?)
	if actor.accusations <= 0 then
		return false, "The staff have stopped listening to you."
	elseif actor.evidenceCount < Config.EVIDENCE_NEEDED then
		return false, `The staff want at least {Config.EVIDENCE_NEEDED} pieces of evidence first.`
	end
	local case: Incident?
	for _, i in self.incidents do
		if i.id == args.case and i.known and not i.solvedBy then
			case = i
		end
	end
	if not case then
		return false, "Choose an open case."
	end
	local subject = reachActor(self, actor, args.subject, Config.ACCUSE_RANGE)
	if not subject or not actor.studied[subject.id] then
		return false, "You must be near someone you have studied."
	end
	actor.accusations -= 1
	witness(self, actor, "making an accusation", 0.7)
	if case.culprit == subject.id then
		case.solvedBy = actor.id
		deed(actor, "solved")
		self:send("*", "case", { id = case.id, title = "Closed", place = case.place, solved = true })
		self:send("*", "announce", { text = `House announcement: the matter in the {case.place} has been resolved. A guest is leaving us.` })
		chronicle(self, `{actor.name} correctly accused {subject.name}.`)
		local o = actor.objective
		if o and o.kind == "investigate" and o.status == "open" then
			fulfil(self, actor, o, REWARD.investigate, "The staff escort them out. You were right.")
		else
			actor.score += 40
			toast(self, actor.id, "The staff escort them out. You were right.")
		end
		toast(self, subject.id, "You have been identified. Two porters take your elbows.")
		depart(self, subject, "arrested")
	else
		deed(actor, "falseAccusation")
		actor.score -= 30
		toast(self, actor.id, "The staff make inquiries, then apologise to them at length. You were wrong.")
		toast(self, subject.id, "You were accused of something you did not do. The staff have apologised.")
		chronicle(self, `{actor.name} wrongly accused {subject.name}.`)
	end
	return true, nil
end

function GameSim.act(self: GameSim, id: string, action: string, args: { [string]: any }?): boolean
	local actor, handler = self.byId[id], actions[action]
	if not actor or not handler or not self.started or self.finished then
		return false
	end
	if actor.state ~= "active" then
		return false
	end
	local ok, why = handler(self, actor, args or {})
	if not ok and why then
		toast(self, id, why)
	end
	return ok
end

---------------------------------------------------------------------------------------------
-- Bodies and time
---------------------------------------------------------------------------------------------
function GameSim.setBody(self: GameSim, id: string, x: number, y: number, z: number, yaw: number)
	local a = self.byId[id]
	if not a or a.state == "gone" then
		return
	end
	local moved = math.sqrt((x - a.x) ^ 2 + (z - a.z) ^ 2)
	local wasOutside = zoneOf(a).exterior
	local first = not a.placed
	a.x, a.y, a.z, a.yaw, a.placed = x, y, z, yaw, true
	if first or moved > 20 or not self.started or a.state ~= "active" then
		return
	end
	local zone = zoneOf(a)
	if wasOutside and not zone.exterior and a.wetness > 0.4 then
		witness(self, a, "coming in soaked from the rain", 0.4)
	end
	a.stride += moved
	if a.stride < Config.STRIDE_STUDS then
		return
	end
	a.stride = 0
	a.leftFoot = not a.leftFoot
	local ground = (Hotel.floorOf(y) - 1) * Hotel.STOREY
	if zone.exterior or a.wetness < Config.PRINT_MIN_WETNESS or y - ground > 4.8 or y < ground then
		return
	end
	local p = self.tracks:add(id, a.look.footwear, x, ground, z, yaw, a.leftFoot, a.wetness, self.now)
	a.wetness -= Config.WETNESS_LOST_PER_PRINT
	self:send("*", "print", { id = p.id, x = p.x, y = p.y, z = p.z, yaw = p.yaw, strength = p.strength, life = p.life, age = self.now - p.born })
end

local function stepActor(self: GameSim, a: Actor, dt: number, rain: number)
	local zone = zoneOf(a)
	if rain > 0 and zone.exterior and not zone.covered then
		a.wetness = math.min(1, a.wetness + rain * Config.SOAK_PER_SECOND * dt)
	else
		a.wetness = math.max(0, a.wetness - Config.DRY_PER_SECOND * dt)
	end
	if a.state == "downed" then
		if self.now - a.downedAt >= Config.DOWNED_SECONDS then
			chronicle(self, `{a.name} was carried out by the house doctor.`)
			depart(self, a, "eliminated")
		end
		return
	end
	if a.health < 100 and self.now - a.hurtAt > Config.REGEN_DELAY then
		a.health = math.min(100, a.health + Config.REGEN_PER_SECOND * dt)
	end
	if a.charges < Config.COIL_CHARGES and self.now >= a.rechargeAt then
		a.charges += 1
		a.rechargeAt = self.now + Config.COIL_RECHARGE
	end
end

local function sendVitals(self: GameSim, a: Actor)
	local data = {
		health = math.ceil(math.max(a.health, 0) / 5) * 5,
		charges = a.charges,
		envelope = a.envelope and a.objective ~= nil and a.objective.kind == "contract",
		wet = if a.wetness > 0.6 then "Soaked" elseif a.wetness > 0.3 then "Damp" elseif a.wetness > Config.PRINT_MIN_WETNESS then "Wet shoes" else "Dry",
		carrying = if a.carrying == "ledger" then "The Meridian Ledger" elseif a.carrying then "A sealed valise" else "",
		accusations = a.accusations,
		evidence = a.evidenceCount,
		state = a.state,
	}
	local key = `{data.health}|{data.charges}|{data.envelope}|{data.wet}|{data.carrying}|{data.accusations}|{data.evidence}|{data.state}`
	if self.vitals[a.id] ~= key then
		self.vitals[a.id] = key
		self:send(a.id, "vitals", data)
	end
end

function GameSim.finish(self: GameSim)
	if self.finished then
		return
	end
	for _, a in self.actors do
		local o = a.objective
		if a.isPlayer and a.state ~= "gone" and o and o.status == "open" then
			local ward = if o.target then self.byId[o.target] else nil
			if o.kind == "protect" and ward and ward.state ~= "gone" and a.studied[ward.id] then
				deed(a, "warded")
				fulfil(self, a, o, REWARD.protect, "Your charge walks out into the rain, none the wiser.")
			else
				o.status = "failed"
			end
		end
	end
	for _, i in self.incidents do
		if not i.solvedBy then
			local culprit = self.byId[i.culprit]
			chronicle(
				self,
				if i.kind == "theft"
					then `Never solved: {culprit.name} took the ledger.`
					else `Never solved: the assault in the {i.place} was {culprit.name}'s doing.`
			)
		end
	end
	self.finished = true
	local cast: { any } = {}
	for _, a in self.actors do
		if a.isPlayer then
			local o = a.objective
			table.insert(cast, {
				id = a.id,
				name = a.name,
				look = Catalog.describe(a.look),
				objective = if o then o.title else "None",
				status = if o then o.status else "failed",
				score = a.score,
				titles = Identity.titles(a.deeds),
				standing = Identity.standing(a.deeds),
			})
		end
	end
	table.sort(cast, function(a: any, b: any): boolean
		return if a.score == b.score then a.name < b.name else a.score > b.score
	end)
	self:send("*", "results", { cast = cast, chronicle = self.chronicle })
end

function GameSim.step(self: GameSim, dt: number): { [string]: NpcDirector.Move }
	if not self.started or self.finished then
		return {}
	end
	self.now += dt
	if self.now >= self.duration then
		self:finish()
		return {}
	end
	local phase = Weather.at(self.forecast, self.now)
	if phase.name ~= self.weatherName then
		self.weatherName = phase.name
		self:send("*", "weather", { name = phase.name, rain = phase.rain })
	end
	local strike = self.forecast.strikes[self.strikeIndex]
	if strike and self.now >= strike.at then
		self.strikeIndex += 1
		self:send("*", "lightning", {})
		if strike.trips and self.power then
			setPower(self, false)
			setChanged(self, "breaker", true)
			chronicle(self, "Lightning tripped the main breaker.")
		end
	end
	if self.theftAt > 0 and self.now >= self.theftAt then
		self.theftAt = 0
		local suspects: { Actor } = {}
		for _, a in self.actors do
			if not a.isPlayer and a.state == "active" then
				table.insert(suspects, a)
			end
		end
		local stash = self.rngCast:pick({ { "icebox", "nicebox" }, { "trunk_theatre", "theatre_s" }, { "case_202", "n202" } })
		if #suspects > 0 then
			self.director:assignTheft(self.rngCast:pick(suspects).id, stash[1], stash[2])
		end
	end
	-- Backwards: returning guests are appended while we walk the list.
	for i = #self.actors, 1, -1 do
		local a = self.actors[i]
		if a.state ~= "gone" then
			stepActor(self, a, dt, phase.rain)
			if a.isPlayer then
				sendVitals(self, a)
			end
		elseif a.returnAt > 0 and self.now >= a.returnAt then
			a.returnAt = 0
			local fresh = self:joinLate()
			fresh.score, fresh.deeds = a.score, a.deeds
			chronicle(self, `{a.name} came back through the front door as {fresh.name}.`)
			self:send("world", "arrival", { old = a.id, new = fresh.id })
			a.isPlayer = false
			self:resync(fresh.id)
		end
	end
	for _, i in self.incidents do
		if not i.known and self.now >= i.announceAt then
			publish(self, i)
		end
	end
	for index = #self.questions, 1, -1 do
		local q = self.questions[index]
		if self.now >= q.answerAt then
			table.remove(self.questions, index)
			local asker, subject = self.byId[q.asker], self.byId[q.witness]
			local text, testimony = compose(subject, q.memory, self.now)
			local lines = { `Told to you by {Catalog.describe(subject.look)}.`, text }
			note(self, asker, "Testimony", if testimony then `Testimony: {testimony.certainty}` else "Testimony: nothing seen", lines)
			toast(self, asker.id, text)
			if testimony then
				evidence(asker, `testimony:{subject.id}`)
			end
			if not asker.heard[subject.id] then
				asker.heard[subject.id] = true
				if testimony then
					deed(asker, "testimony")
					secretLearned(self, asker)
				end
			end
		end
	end
	-- NPCs also introduce themselves, and occasionally lie about it.
	if self.now >= self.nextChatter then
		self.nextChatter = self.now + self.rngSocial:range(12, 30)
		local npc = self.rngSocial:pick(self.actors)
		if not npc.isPlayer and npc.state == "active" and npc.placed then
			announceName(self, npc, if self.rngSocial:chance(0.12) then self.rngSocial:pick(self.register).name else npc.name)
		end
	end
	self.tracks:step(self.now)
	if #self.tracks.removed > 0 then
		self:send("*", "printsGone", { ids = self.tracks.removed })
		self.tracks.removed = {}
	end
	return self.director:step(self.now, {
		position = function(id)
			local a = self.byId[id]
			return a.x, a.y, a.z
		end,
		able = function(id)
			return self.byId[id].state == "active"
		end,
		use = function(id, object)
			self:act(id, "use", { object = object })
		end,
		doorOpen = function(door)
			return self.ledger.entries[door].changed
		end,
		place = function(id, x, y, z)
			self:setBody(id, x, y, z, 0)
			self:send("world", "place", { id = id, x = x, y = y, z = z })
		end,
	})
end

function GameSim.leave(self: GameSim, id: string)
	local a = self.byId[id]
	if a then
		depart(self, a, "left")
		a.isPlayer = false
		a.returnAt = 0
	end
end

return GameSim
