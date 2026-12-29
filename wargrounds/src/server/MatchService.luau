--!strict
-- The bridge between Roblox and the simulation: spawns bodies, samples positions, turns prompts
-- and remotes into sim actions, and delivers the sim's messages to exactly the right players.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Workspace = game:GetService("Workspace")

local Config = require("@game/ReplicatedStorage/WARGROUNDS/Config")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local Protocol = require("@game/ReplicatedStorage/WARGROUNDS/Protocol")
local CharacterFactory = require("./World/CharacterFactory")
local HotelBuilder = require("./World/HotelBuilder")
local GameSim = require("./Sim/GameSim")
local NpcDirector = require("./Sim/NpcDirector")
local Types = require("./Sim/Types")

type Body = { model: Model, root: BasePart, head: BasePart, humanoid: Humanoid, animate: ((number) -> ())?, target: Vector3? }

local MatchService = {}
local TICK = 0.1
local CHAT_RANGE = 38

local net = ReplicatedStorage:WaitForChild("Net")
local actionRemote = net:WaitForChild("Action") :: RemoteEvent
local feedRemote = net:WaitForChild("Feed") :: RemoteEvent

local sim: GameSim.GameSim? = nil
local building: HotelBuilder.Building? = nil
local guests: Folder? = nil
local bodies: { [string]: Body } = {}
local idOf: { [Player]: string } = {}
local playerOf: { [string]: Player } = {}
local buckets: { [Player]: { tokens: number, at: number } } = {}
local phase = { name = "lobby", endsAt = 0 }
local spawnIndex = 0

local function setPhase(name: string, seconds: number)
	phase = { name = name, endsAt = Workspace:GetServerTimeNow() + seconds }
	feedRemote:FireAllClients("phase", phase)
end

---------------------------------------------------------------------------------------------
-- Bodies
---------------------------------------------------------------------------------------------
local function register(id: string, model: Model, isNpc: boolean)
	local body: Body = {
		model = model,
		root = model:WaitForChild("HumanoidRootPart") :: BasePart,
		head = model:WaitForChild("Head") :: BasePart,
		humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid,
		animate = nil,
		target = nil,
	}
	body.humanoid.WalkSpeed = Config.WALK_SPEED
	bodies[id] = body
	if isNpc then
		body.animate = CharacterFactory.animator(model)
	end
	local speak = body.root:FindFirstChild("Speak") :: ProximityPrompt
	local study = body.root:FindFirstChild("Study") :: ProximityPrompt
	speak.Triggered:Connect(function(player)
		local actor = if sim then sim.byId[id] else nil
		if sim and actor and idOf[player] then
			sim:act(idOf[player], if actor.state == "downed" then "revive" else "question", { subject = id })
		end
	end)
	study.Triggered:Connect(function(player)
		if sim and idOf[player] then
			sim:act(idOf[player], "study", { subject = id })
		end
	end)
end

local function spawnPlayer(player: Player, actor: Types.Actor)
	local match, folder = sim, guests
	if not match or not folder then
		return
	end
	idOf[player], playerOf[actor.id] = actor.id, player
	spawnIndex += 1
	local spot = Hotel.spawns[(spawnIndex - 1) % #Hotel.spawns + 1]
	local ok, problem = pcall(function()
		player:LoadCharacterWithHumanoidDescriptionAsync(CharacterFactory.description(actor.look, actor.skin))
	end)
	local model = player.Character
	-- Loading yields: the player may have left, or the match may have ended, in the meantime.
	if not ok or not model or sim ~= match or idOf[player] ~= actor.id then
		if not ok then
			warn("[WARGROUNDS] could not load a character:", problem)
		end
		return
	end
	CharacterFactory.finish(model, actor.id, actor.look, actor.skin, folder)
	model:PivotTo(CFrame.new(spot.x, spot.y + 4, spot.z)) -- no rotation: facing north, toward the entrance
	register(actor.id, model, false)
	local humanoid = bodies[actor.id].humanoid
	humanoid.Died:Connect(function()
		task.wait(2)
		-- An engine death (falling out of the world) is not part of the fiction: same guest, back at the door.
		if sim == match and idOf[player] == actor.id and actor.state ~= "gone" then
			spawnPlayer(player, actor)
		end
	end)
end

local function spawnNpc(actor: Types.Actor)
	local match, folder = sim, guests
	local ok, model = pcall(CharacterFactory.npc, actor.look, actor.skin)
	if not ok or not folder or sim ~= match then
		warn("[WARGROUNDS] could not create an NPC:", model)
		return
	end
	CharacterFactory.finish(model, actor.id, actor.look, actor.skin, folder)
	model:PivotTo(CFrame.new(actor.x, actor.y + 0.5, actor.z))
	register(actor.id, model, true);
	-- Keep the server in charge of NPC physics so walking stays smooth near players.
	(bodies[actor.id].root :: any):SetNetworkOwner(nil)
end

local function removeBody(id: string)
	local body = bodies[id]
	if body then
		bodies[id] = nil
		body.model:Destroy()
	end
end

local function setDowned(id: string, isDown: boolean)
	local body = bodies[id]
	if body then
		body.humanoid.PlatformStand = isDown
		body.model:SetAttribute("Downed", isDown)
		local speak = body.root:FindFirstChild("Speak") :: ProximityPrompt
		speak.ActionText = if isDown then "Help up" else "Ask what they saw"
		speak.HoldDuration = if isDown then 2.5 else 0
	end
end

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude

local function canSee(viewer: Types.Actor, subject: Types.Actor): boolean
	local a, b = bodies[viewer.id], bodies[subject.id]
	if not a or not b then
		return false
	end
	local from, to = a.head.Position, b.head.Position
	return (to - from).Magnitude < 0.1 or Workspace:Raycast(from, to - from, sightParams) == nil
end

---------------------------------------------------------------------------------------------
-- Messages out
---------------------------------------------------------------------------------------------
local worldHandlers: { [string]: (any) -> () } = {
	object = function(d)
		if building then
			HotelBuilder.setChanged(building, d.id, d.changed)
		end
	end,
	power = function(d)
		if building then
			HotelBuilder.setPower(building, d.on)
		end
	end,
	look = function(d)
		local body, actor = bodies[d.id], if sim then sim.byId[d.id] else nil
		if body and actor then
			CharacterFactory.dress(body.model, actor.look, actor.skin)
		end
	end,
	downed = function(d)
		setDowned(d.id, d.downed)
	end,
	gone = function(d)
		removeBody(d.id)
	end,
	place = function(d)
		if bodies[d.id] then
			bodies[d.id].model:PivotTo(CFrame.new(d.x, d.y, d.z))
		end
	end,
	lift = function(d)
		for _, id in d.ids do
			if bodies[id] then
				bodies[id].model:PivotTo(bodies[id].model:GetPivot() + Vector3.new(0, d.dy, 0))
			end
		end
	end,
	hurt = function(d)
		feedRemote:FireAllClients("flinch", { id = d.id })
	end,
	swing = function(d)
		feedRemote:FireAllClients("swing", { id = d.id })
	end,
	arrival = function(d)
		local player = playerOf[d.old]
		playerOf[d.old] = nil
		if player and sim then
			local actor = sim.byId[d.new]
			task.spawn(spawnPlayer, player, actor)
		end
	end,
}

local function deliver()
	if not sim then
		return
	end
	for _, m in sim:drain() do
		if m.to == "world" then
			worldHandlers[m.kind](m.data)
		elseif m.to == "*" then
			feedRemote:FireAllClients(m.kind, m.data)
		else
			local player = playerOf[m.to]
			if player then
				feedRemote:FireClient(player, m.kind, m.data)
			end
		end
	end
end

---------------------------------------------------------------------------------------------
-- Requests in
---------------------------------------------------------------------------------------------
local function allowed(player: Player): boolean
	local now = os.clock()
	local b = buckets[player]
	if not b then
		b = { tokens = 12, at = now }
		buckets[player] = b
	end
	b.tokens = math.min(12, b.tokens + (now - b.at) * 6)
	b.at = now
	if b.tokens < 1 then
		return false
	end
	b.tokens -= 1
	return true
end

-- The client only says where it is aiming. The server decides what, if anything, is hit.
local function fireCoil(id: string, aim: Vector3)
	local body = bodies[id]
	if not sim or not body then
		return
	end
	local from = body.head.Position
	local offset = aim - from
	if offset.Magnitude < 0.5 then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { body.model }
	local direction = offset.Unit * Config.COIL_RANGE
	local hit = Workspace:Raycast(from, direction, params)
	local model = if hit then hit.Instance:FindFirstAncestorOfClass("Model") else nil
	local subject = if model then model:GetAttribute("GuestId") else nil
	if sim:act(id, "coil", { subject = subject }) then
		feedRemote:FireAllClients("shot", { from = from, to = if hit then hit.Position else from + direction })
	end
end

local function onAction(player: Player, action: any, raw: any)
	if not allowed(player) then
		return
	end
	local args = Protocol.clean(action, raw)
	if not args then
		return
	end
	if action == "ready" then
		feedRemote:FireClient(player, "phase", phase)
		if sim and idOf[player] and sim.started then
			sim:resync(idOf[player])
		end
		return
	end
	local id = idOf[player]
	if not sim or not id then
		return
	end
	if action == "run" then
		if bodies[id] and sim.byId[id].state == "active" then
			bodies[id].humanoid.WalkSpeed = if args.on then Config.RUN_SPEED else Config.WALK_SPEED
		end
	elseif action == "coil" then
		fireCoil(id, Vector3.new(args.x, args.y, args.z))
	else
		sim:act(id, action, args)
	end
end

---------------------------------------------------------------------------------------------
-- Match flow
---------------------------------------------------------------------------------------------
local function studioOption(name: string): any
	return if RunService:IsStudio() then Workspace:GetAttribute(name) else nil
end

local function runMatch()
	local seed = studioOption("Seed")
	if type(seed) ~= "number" then
		seed = Random.new():NextInteger(1, 2 ^ 31 - 1)
	end
	local length = studioOption("MatchSeconds")
	local world = HotelBuilder.build()
	building = world
	for id, view in world.views do
		view.use.Triggered:Connect(function(player)
			if sim and idOf[player] then
				sim:act(idOf[player], "use", { object = id })
			end
		end)
		local inspect = view.part:FindFirstChild("Inspect") :: ProximityPrompt
		inspect.Triggered:Connect(function(player)
			if sim and idOf[player] then
				sim:act(idOf[player], "inspect", { object = id })
			end
		end)
	end
	local folder = Instance.new("Folder")
	folder.Name = "Guests"
	folder.Parent = Workspace
	guests = folder
	sightParams.FilterDescendantsInstances = { folder }

	local match = GameSim.new(seed, { duration = if type(length) == "number" then length else nil })
	match.canSee = canSee
	sim = match
	print(`[WARGROUNDS] match seed {seed}`)
	for _, actor in table.clone(match.actors) do
		spawnNpc(actor)
	end
	local loading = 0
	for _, player in Players:GetPlayers() do
		loading += 1
		local actor = match:addGuest(true)
		idOf[player], playerOf[actor.id] = actor.id, player
		task.spawn(function()
			spawnPlayer(player, actor)
			loading -= 1
		end)
	end
	local deadline = os.clock() + 15
	while loading > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
	local forced = studioOption("ForceObjective")
	match:begin(if type(forced) == "string" then forced else nil)
	setPhase("match", match.duration)

	local last = os.clock()
	while not match.finished do
		task.wait(TICK)
		local now = os.clock()
		local dt = math.min(now - last, 0.5)
		last = now
		for id, body in bodies do
			local p, look = body.root.Position, body.root.CFrame.LookVector
			match:setBody(id, p.X, p.Y, p.Z, math.atan2(-look.X, -look.Z))
		end
		local moves: { [string]: NpcDirector.Move } = match:step(dt)
		for id, body in bodies do
			if body.animate then
				local move = moves[id]
				if move then
					body.humanoid:MoveTo(Vector3.new(move.x, move.y, move.z))
				end
				local v = body.root.AssemblyLinearVelocity
				body.animate(Vector3.new(v.X, 0, v.Z).Magnitude)
			end
		end
		deliver()
		if #Players:GetPlayers() == 0 then
			match:finish()
		end
	end
	deliver()
	setPhase("results", Config.RESULTS_SECONDS)
	task.wait(Config.RESULTS_SECONDS)

	-- A clean hotel for the next evening
	sim, building, guests = nil, nil, nil
	bodies, idOf, playerOf = {}, {}, {}
	spawnIndex = 0
	folder:Destroy()
	world.root:Destroy()
end

local function setUpChat()
	local channels = TextChatService:WaitForChild("TextChannels", 20)
	local general = if channels then channels:WaitForChild("RBXGeneral", 20) else nil
	if not general then
		warn("[WARGROUNDS] RBXGeneral is missing: chat will not be limited to nearby guests")
		return
	end
	-- Voices carry only so far. Text stays on TextChatService, as Roblox policy requires.
	(general :: TextChannel).ShouldDeliverCallback = function(message: TextChatMessage, target: TextSource): any
		local source = message.TextSource
		if not source or phase.name ~= "match" then
			return true
		end
		local speaker, listener = Players:GetPlayerByUserId(source.UserId), Players:GetPlayerByUserId(target.UserId)
		local a = if speaker and idOf[speaker] then bodies[idOf[speaker]] else nil
		local b = if listener and idOf[listener] then bodies[idOf[listener]] else nil
		return a ~= nil and b ~= nil and (a.root.Position - b.root.Position).Magnitude <= CHAT_RANGE
	end
end

function MatchService.start()
	Players.CharacterAutoLoads = false
	actionRemote.OnServerEvent:Connect(onAction)
	Players.PlayerAdded:Connect(function(player)
		if sim and not sim.finished then
			local actor = sim:joinLate()
			playerOf[actor.id] = player
			spawnPlayer(player, actor)
			sim:resync(actor.id)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local id = idOf[player]
		if id and sim then
			sim:leave(id)
			removeBody(id)
			playerOf[id] = nil
		end
		idOf[player] = nil
		buckets[player] = nil
	end)
	task.spawn(setUpChat)
	task.spawn(function()
		while true do
			while #Players:GetPlayers() < Config.MIN_PLAYERS do
				task.wait(0.5)
			end
			setPhase("lobby", Config.LOBBY_SECONDS)
			task.wait(Config.LOBBY_SECONDS)
			if #Players:GetPlayers() >= Config.MIN_PLAYERS then
				runMatch()
			end
		end
	end)
end

return MatchService
