-- A miniature Roblox for tests. It loads the place file Rojo built and runs the REAL server and
-- client scripts for several players at once, in virtual time.
--
-- What is genuine: class names, property names and property value types (checked by Lune's copy
-- of Roblox's reflection data), maths types, remote-event payload rules, client/server separation.
-- What is approximated: movement (straight lines, no collision), raycasts (bounding boxes),
-- rendering, animation, particles, touch. Those still need Roblox Studio.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local Vector3, CFrame = roblox.Vector3, roblox.CFrame
local Engine = { clock = 0, errors = {}, warnings = {}, prints = {}, traffic = {}, cameras = {}, coreCalls = {} }
local SERVER = "server"
local context: any = SERVER
local queue: { any }, sequence = {}, 0
local internal = setmetatable({}, { __mode = "k" }) :: any -- proxy -> private data
local wrap: any

---------------------------------------------------------------------------------------------
-- Scheduler and signals
---------------------------------------------------------------------------------------------
local owners = setmetatable({}, { __mode = "k" }) :: any
local function resume(co, ...)
	local before = context
	context = owners[co]
	local ok, err = coroutine.resume(co, ...)
	context = before
	if not ok then
		table.insert(Engine.errors, debug.traceback(co, tostring(err)))
	end
end
local function spawnIn(ctx, fn, ...)
	local co = coroutine.create(fn)
	owners[co] = ctx
	resume(co, ...)
	return co
end
local function later(seconds, co, ...)
	sequence += 1
	table.insert(queue, { at = Engine.clock + seconds, order = sequence, co = co, args = table.pack(...) })
end
local task = {
	wait = function(seconds)
		local from = Engine.clock
		later(math.max(seconds or 0, 1 / 60), coroutine.running())
		coroutine.yield()
		return Engine.clock - from
	end,
	spawn = function(fn, ...)
		return spawnIn(context, fn, ...)
	end,
	delay = function(seconds, fn, ...)
		local co = coroutine.create(fn)
		owners[co] = context
		later(seconds, co, ...)
		return co
	end,
}
local Signal = {}
Signal.__index = Signal
local function newSignal()
	return setmetatable({ connections = {} }, Signal)
end
function Signal:Connect(fn)
	local connection
	connection = {
		fn = fn,
		ctx = context,
		Connected = true,
		Disconnect = function()
			connection.Connected = false
		end,
	}
	table.insert(self.connections, connection)
	return connection
end
function Signal:Wait()
	local co = coroutine.running()
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		later(0, co, ...)
	end)
	return coroutine.yield()
end
function Signal:Fire(...)
	self:FireOnly(nil, ...)
end
function Signal:FireOnly(ctx, ...)
	for _, c in table.clone(self.connections) do
		if c.Connected and (ctx == nil or c.ctx == ctx) then
			spawnIn(c.ctx, c.fn, ...)
		end
	end
end

---------------------------------------------------------------------------------------------
-- Instances
---------------------------------------------------------------------------------------------
local SIGNALS = {}
for _, name in
	{
		"Triggered",
		"OnServerEvent",
		"OnClientEvent",
		"PlayerAdded",
		"PlayerRemoving",
		"CharacterAdded",
		"Activated",
		"InputBegan",
		"InputEnded",
		"Heartbeat",
		"ChildAdded",
		"Died",
		"Loaded",
	}
do
	SIGNALS[name] = true
end
local CALLBACKS = { OnIncomingMessage = true, ShouldDeliverCallback = true }
local methods: any = {}
local parts: any = {} -- every BasePart in Workspace
local rayCache: any = {}

local function inWorkspace(p)
	while p do
		if p == Engine.workspace then
			return true
		end
		p = internal[p].parent
	end
	return false
end
local function each(p, fn)
	fn(p)
	for _, child in table.clone(internal[p].children) do
		each(child, fn)
	end
end
local function setParent(p, parent)
	local d = internal[p]
	assert(not d.destroyed or parent == nil, `The Parent property of {d.name} is locked (instance was destroyed)`)
	if d.parent then
		local siblings = internal[d.parent].children
		table.remove(siblings, table.find(siblings, p) :: number)
	end
	d.parent = parent
	if parent then
		table.insert(internal[parent].children, p)
	end
	local live = inWorkspace(p)
	each(p, function(x)
		if internal[x].isPart then
			parts[x] = if live then true else nil
			rayCache[x] = nil
		end
	end)
	if parent and internal[parent].signals.ChildAdded then
		internal[parent].signals.ChildAdded:Fire(p)
	end
end

local function getCFrame(d)
	if d.weld then
		return getCFrame(internal[d.weld.to]) * d.weld.offset
	end
	return d.cframe or CFrame.new()
end

local meta = {}
function meta.__index(p, key)
	local d = internal[p]
	if methods[key] then
		return methods[key]
	end
	if key == "Parent" then
		return d.parent
	elseif key == "ClassName" then
		return d.class
	elseif key == "Name" then
		return d.name
	end
	local localView = if context ~= SERVER and d.overrides then d.overrides[context] else nil
	if localView and localView[key] ~= nil then
		return localView[key]
	end
	if SIGNALS[key] then
		d.signals[key] = d.signals[key] or newSignal()
		return d.signals[key]
	elseif CALLBACKS[key] then
		return d.refs[key]
	end
	if d.isPart then
		if key == "CFrame" then
			return getCFrame(d)
		elseif key == "Position" then
			return getCFrame(d).Position
		elseif key == "AssemblyLinearVelocity" then
			return d.velocity or Vector3.new()
		end
	end
	if d.class == "Players" and key == "LocalPlayer" then
		return if context == SERVER then nil else context
	elseif d.class == "Workspace" and key == "CurrentCamera" then
		return Engine.cameras[context]
	elseif d.class == "UserInputService" and (key == "MouseEnabled" or key == "KeyboardEnabled") then
		return not Engine.phone
	elseif d.class == "Player" and (key == "Character" or key == "UserId") then
		return d.refs[key]
	elseif key == "ViewportSize" then
		return if Engine.phone then roblox.Vector2.new(740, 360) else roblox.Vector2.new(1280, 720)
	end
	if d.refs[key] ~= nil then
		return d.refs[key]
	end
	local ok, value = pcall(function()
		return d.real[key]
	end)
	if ok and value ~= nil then
		return value
	end
	for _, child in d.children do
		if internal[child].name == key then
			return child
		end
	end
	error(`{key} is not a readable member of {d.class} "{d.name}"`, 2)
end
function meta.__newindex(p, key, value)
	local d = internal[p]
	if key == "Parent" then
		setParent(p, value)
		if value and d.class == "WeldConstraint" then
			local a, b = d.refs.Part0, d.refs.Part1
			internal[b].weld = { to = a, offset = getCFrame(internal[a]):Inverse() * getCFrame(internal[b]) }
		end
		return
	elseif key == "Name" then
		d.name = value
		return
	end
	if context ~= SERVER and d.bornIn ~= context and d.class ~= "Lighting" and not CALLBACKS[key] then
		-- A client changing a replicated instance only fools itself.
		d.overrides = d.overrides or {}
		d.overrides[context] = d.overrides[context] or {}
		d.overrides[context][key] = value
		return
	end
	if CALLBACKS[key] or (type(value) == "table" and internal[value]) then
		d.refs[key] = value
		return
	end
	if d.isPart and key == "CFrame" then
		assert(tostring(value.X) ~= "nan", "NaN CFrame")
		d.cframe = value
		d.weld = nil
		rayCache[p] = nil
		return
	end
	if d.isPart and (key == "Size" or key == "CanQuery") then
		rayCache[p] = nil
	end
	if key == "Text" then
		assert(type(value) == "string", "Text must be a string")
	end
	d.real[key] = value -- Lune rejects unknown properties and wrong value types here
end
function meta.__tostring(p)
	return internal[p].name
end

function wrap(class, name)
	local p = setmetatable({}, meta)
	local real = roblox.Instance.new(class)
	if class == "Humanoid" then
		real.PlatformStand = false -- not saved in place files, so Lune knows no default for it
	end
	internal[p] = {
		class = class,
		name = name or class,
		real = real,
		children = {},
		attributes = {},
		signals = {},
		refs = {},
		isPart = real:IsA("BasePart"),
		bornIn = context,
	}
	return p
end

function methods.IsA(p, class)
	return internal[p].real:IsA(class)
end
function methods.GetChildren(p)
	return table.clone(internal[p].children)
end
function methods.GetDescendants(p)
	local all = {}
	each(p, function(x)
		if x ~= p then
			table.insert(all, x)
		end
	end)
	return all
end
function methods.FindFirstChild(p, name)
	for _, child in internal[p].children do
		if internal[child].name == name then
			return child
		end
	end
	return nil
end
function methods.FindFirstChildOfClass(p, class)
	for _, child in internal[p].children do
		if internal[child].class == class then
			return child
		end
	end
	return nil
end
function methods.FindFirstAncestorOfClass(p, class)
	local at = internal[p].parent
	while at and internal[at].class ~= class do
		at = internal[at].parent
	end
	return at
end
function methods.WaitForChild(p, name, timeout)
	local limit = Engine.clock + (timeout or 30)
	while true do
		local found = methods.FindFirstChild(p, name)
		if found then
			return found
		end
		if Engine.clock > limit then
			if timeout then
				return nil
			end
			error(`Infinite yield possible on {p}:WaitForChild("{name}")`)
		end
		task.wait(0.05)
	end
end
function methods.Destroy(p)
	for _, child in table.clone(internal[p].children) do
		methods.Destroy(child)
	end
	if internal[p].parent then
		setParent(p, nil)
	end
	internal[p].destroyed = true
	internal[p].signals = {}
end
function methods.ClearAllChildren(p)
	for _, child in table.clone(internal[p].children) do
		methods.Destroy(child)
	end
end
function methods.SetAttribute(p, key, value)
	internal[p].attributes[key] = value
end
function methods.GetAttribute(p, key)
	return internal[p].attributes[key]
end
function methods.GetPivot(p)
	return methods.WaitForChild(p, "HumanoidRootPart").CFrame
end
function methods.PivotTo(p, cframe)
	internal[methods.WaitForChild(p, "HumanoidRootPart")].cframe = cframe
end
function methods.SetNetworkOwner(p, owner)
	assert(inWorkspace(p), "Can only call Network Ownership API on a part that is descendent of Workspace")
	assert(not p.Anchored and owner == nil)
end
function methods.MoveTo(p, position)
	internal[p].goal = position
end
function methods.LoadAnimation(_, animation)
	assert(string.find(animation.AnimationId, "^rbxassetid://%d+$"))
	return { Looped = false, Play = function() end, Stop = function() end, AdjustSpeed = function() end }
end
function methods.GetService(p, name)
	return methods.FindFirstChild(p, name) or error(`no service {name}`)
end
function methods.IsLoaded()
	return true
end
function methods.IsStudio()
	return true
end
function methods.GetServerTimeNow()
	return 1000 + Engine.clock
end
function methods.GetPlayers()
	return table.clone(Engine.players)
end
function methods.GetPlayerByUserId(_, id)
	for _, player in Engine.players do
		if player.UserId == id then
			return player
		end
	end
	return nil
end
function methods.SetCoreGuiEnabled(_, kind, on)
	table.insert(Engine.coreCalls, { kind.Name, on })
end
function methods.SetCore(_, name, value)
	table.insert(Engine.coreCalls, { name, value })
end
function methods.GetMouseLocation()
	return roblox.Vector2.new(640, 360)
end
function methods.ViewportPointToRay(p)
	local cf = p.CFrame
	return { Origin = cf.Position, Direction = cf.LookVector }
end
function methods.Create(_, target, _, goal)
	return {
		Play = function()
			for key, value in goal do
				target[key] = value
			end
		end,
	}
end

-- Rays against bounding boxes. Guests count as a box around their root.
local function slab(from, dir, lo, hi)
	local near, far = 0, 1
	for i = 1, 3 do
		if math.abs(dir[i]) < 1e-9 then
			if from[i] < lo[i] or from[i] > hi[i] then
				return nil
			end
		else
			local a, b = (lo[i] - from[i]) / dir[i], (hi[i] - from[i]) / dir[i]
			near, far = math.max(near, math.min(a, b)), math.min(far, math.max(a, b))
			if near > far then
				return nil
			end
		end
	end
	return near
end
local function box(p)
	if rayCache[p] == nil then
		local size, c = p.Size, p.CFrame
		local r, u, l = c.RightVector, c.UpVector, c.LookVector
		local hx = (math.abs(r.X) * size.X + math.abs(u.X) * size.Y + math.abs(l.X) * size.Z) / 2
		local hy = (math.abs(r.Y) * size.X + math.abs(u.Y) * size.Y + math.abs(l.Y) * size.Z) / 2
		local hz = (math.abs(r.Z) * size.X + math.abs(u.Z) * size.Y + math.abs(l.Z) * size.Z) / 2
		rayCache[p] = if p.CanQuery and p.Anchored then { { c.X - hx, c.Y - hy, c.Z - hz }, { c.X + hx, c.Y + hy, c.Z + hz } } else false
	end
	return rayCache[p]
end
function methods.Raycast(_, from, direction, params)
	local f, d = { from.X, from.Y, from.Z }, { direction.X, direction.Y, direction.Z }
	local best, hit = math.huge, nil
	for p in parts do
		local b = box(p)
		local t = if b then slab(f, d, b[1], b[2]) else nil
		if t and t < best then
			best, hit = t, p
		end
	end
	local guests = methods.FindFirstChild(Engine.workspace, "Guests")
	local excluded = params.FilterDescendantsInstances or {}
	if guests and not table.find(excluded, guests) then
		for _, model in internal[guests].children do
			local root = methods.FindFirstChild(model, "HumanoidRootPart")
			if not table.find(excluded, model) then
				local at = root.Position
				local t = slab(f, d, { at.X - 1.2, at.Y - 3, at.Z - 1.2 }, { at.X + 1.2, at.Y + 2.2, at.Z + 1.2 })
				if t and t < best then
					best, hit = t, root
				end
			end
		end
	end
	return if hit then { Instance = hit, Position = from + direction * best } else nil
end

-- Remotes: payloads are copied under Roblox's rules, and every delivery is logged for leak checks.
local function copy(value, path)
	if type(value) == "function" or type(value) == "thread" then
		error(`cannot send a {type(value)} over a remote ({path})`)
	elseif type(value) ~= "table" or internal[value] then
		return value
	end
	assert(getmetatable(value) == nil, `metatables are lost over a remote ({path})`)
	local out, strings, numbers = {}, 0, 0
	for k, v in value do
		if type(k) == "number" then
			numbers += 1
		else
			assert(type(k) == "string", `bad key type {type(k)} ({path})`)
			strings += 1
		end
		out[k] = copy(v, `{path}.{k}`)
	end
	assert(strings == 0 or numbers == 0, `mixed table over a remote ({path})`)
	assert(numbers == #value, `array with holes over a remote ({path})`)
	return out
end
function methods.FireServer(p, ...)
	assert(context ~= SERVER, "FireServer can only be called from the client")
	local args = copy({ ... }, "FireServer")
	p.OnServerEvent:FireOnly(SERVER, context, table.unpack(args))
end
function methods.FireClient(p, player, kind, data)
	assert(context == SERVER, "FireClient can only be called from the server")
	local sent = copy(data, kind)
	table.insert(Engine.traffic, { player = player, kind = kind, data = sent, at = Engine.clock })
	p.OnClientEvent:FireOnly(player, kind, copy(sent, kind))
end
function methods.FireAllClients(p, kind, data)
	for _, player in Engine.players do
		methods.FireClient(p, player, kind, data)
	end
end

---------------------------------------------------------------------------------------------
-- Bodies
---------------------------------------------------------------------------------------------
local RIG = {
	{ "Head", 0, 1.6, 1.2, 1.2, 1.2 },
	{ "UpperTorso", 0, 0.2, 2, 1.6, 1 },
	{ "LowerTorso", 0, -0.8, 2, 0.4, 1 },
	{ "LeftUpperArm", -1.5, 0.4, 1, 1.1, 1 },
	{ "RightUpperArm", 1.5, 0.4, 1, 1.1, 1 },
	{ "LeftLowerArm", -1.5, -0.4, 1, 1, 1 },
	{ "RightLowerArm", 1.5, -0.4, 1, 1, 1 },
	{ "LeftHand", -1.5, -1, 1, 0.3, 1 },
	{ "RightHand", 1.5, -1, 1, 0.3, 1 },
	{ "LeftUpperLeg", -0.5, -1.4, 1, 1.2, 1 },
	{ "RightUpperLeg", 0.5, -1.4, 1, 1.2, 1 },
	{ "LeftLowerLeg", -0.5, -2.2, 1, 1.1, 1 },
	{ "RightLowerLeg", 0.5, -2.2, 1, 1.1, 1 },
	{ "LeftFoot", -0.5, -2.85, 1, 0.3, 1 },
	{ "RightFoot", 0.5, -2.85, 1, 0.3, 1 },
} :: { { any } }
local function rig(description)
	assert(internal[description].class == "HumanoidDescription")
	local w, h = internal[description].real.WidthScale, internal[description].real.HeightScale
	local model = wrap("Model", "Character")
	local root = wrap("Part", "HumanoidRootPart")
	root.Size, root.Transparency = Vector3.new(2 * w, 2 * h, w), 1
	root.Parent = model
	for _, r in RIG do
		local part = wrap("Part", r[1])
		part.Size = Vector3.new(r[4] * w, r[5] * h, r[6] * w)
		internal[part].weld = { to = root, offset = CFrame.new(r[2] * w, r[3] * h, 0) }
		part.Parent = model
	end
	local humanoid = wrap("Humanoid")
	humanoid.Parent = model
	wrap("Animator").Parent = humanoid
	return model
end
function methods.CreateHumanoidModelFromDescriptionAsync(_, description, _)
	task.wait(0.05)
	return rig(description)
end
function methods.LoadCharacterWithHumanoidDescriptionAsync(player, description)
	task.wait(0.2)
	local d = internal[player]
	assert(d.parent, "player left while loading")
	if d.refs.Character and not internal[d.refs.Character].destroyed then
		methods.Destroy(d.refs.Character)
	end
	local model = rig(description)
	model.Name = "PLAYER_USERNAME_LEAK" -- Roblox names it after the player; the game must rename it
	d.refs.Character = model
	model.Parent = Engine.workspace
	if d.signals.CharacterAdded then
		d.signals.CharacterAdded:Fire(model)
	end
end

---------------------------------------------------------------------------------------------
-- Running the place
---------------------------------------------------------------------------------------------
local caches: any = {}
local environment: any

local function loadScript(instance)
	local d = internal[instance]
	local env = environment(instance)
	return luau.load(d.source, { debugName = d.name, environment = env, injectGlobals = true })
end
local function requireFrom(from, target)
	local at
	if type(target) == "string" then
		local steps = string.split(target, "/")
		local first = table.remove(steps, 1)
		at = if first == "@game"
			then Engine.game
			elseif first == "@self" then from
			elseif first == "." then from.Parent
			elseif first == ".." then from.Parent.Parent
			else error(`bad require path {target}`)
		for _, step in steps do
			at = if step == ".." then at.Parent else (methods.FindFirstChild(at, step) or error(`require: no {step} in {target}`))
		end
	else
		at = target
	end
	assert(internal[at].class == "ModuleScript", `{target} is not a ModuleScript`)
	caches[context] = caches[context] or {}
	local cache = caches[context]
	if cache[at] == nil then
		cache[at] = { value = loadScript(at)() }
		assert(cache[at].value ~= nil, "module returned nil")
	end
	return cache[at].value
end

function environment(scriptInstance)
	return {
		game = Engine.game,
		workspace = Engine.workspace,
		script = scriptInstance,
		task = task,
		require = function(target)
			return requireFrom(scriptInstance, target)
		end,
		print = function(...)
			table.insert(Engine.prints, table.concat({ ... }, " "))
		end,
		warn = function(...)
			local words = {}
			for _, w in { ... } do
				table.insert(words, tostring(w))
			end
			table.insert(Engine.warnings, table.concat(words, " "))
		end,
		os = {
			clock = function()
				return Engine.clock
			end,
			time = os.time,
		},
		Instance = {
			new = function(class)
				return wrap(class)
			end,
		},
		RaycastParams = {
			new = function()
				return { FilterDescendantsInstances = {} }
			end,
		},
		Random = {
			new = function()
				return {
					NextInteger = function(_, _low, _high)
						return 4242
					end,
				}
			end,
		},
		TweenInfo = {
			new = function(...)
				return { ... }
			end,
		},
		Enum = roblox.Enum,
		Vector3 = Vector3,
		Vector2 = roblox.Vector2,
		CFrame = CFrame,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		ColorSequence = roblox.ColorSequence,
		NumberSequence = roblox.NumberSequence,
		NumberRange = roblox.NumberRange,
	}
end

function Engine.boot(placePath)
	local place = roblox.deserializePlace(fs.readFile(placePath))
	Engine.game = wrap("DataModel", "Game")
	Engine.players = {}
	local function import(from, parent)
		local p = if from.ClassName == "Workspace" then wrap("Workspace") else wrap(from.ClassName, from.Name)
		if from:IsA("LuaSourceContainer") then
			internal[p].source = from.Source
		end
		if from.ClassName == "Workspace" then
			Engine.workspace = p
		end
		setParent(p, parent)
		for _, child in from:GetChildren() do
			import(child, p)
		end
	end
	for _, service in place:GetChildren() do
		import(service, Engine.game)
	end
	for _, name in { "Workspace", "Players", "Lighting", "RunService", "TweenService", "UserInputService", "StarterGui", "TextChatService" } do
		if not methods.FindFirstChild(Engine.game, name) then
			local service = wrap(name)
			setParent(service, Engine.game)
			if name == "Workspace" then
				Engine.workspace = service
			end
		end
	end
	local channels = wrap("Folder", "TextChannels")
	channels.Parent = methods.GetService(Engine.game, "TextChatService")
	Engine.channel = wrap("TextChannel", "RBXGeneral")
	Engine.channel.Parent = channels
	Engine.placeFile = place
	for _, s in methods.GetDescendants(methods.GetService(Engine.game, "ServerScriptService")) do
		if internal[s].class == "Script" then
			spawnIn(SERVER, loadScript(s))
		end
	end
end

local nextUser = 100
function Engine.join(name)
	local player = wrap("Player", name)
	nextUser += 1
	internal[player].refs.UserId = nextUser
	setParent(player, Engine.game.Players)
	local gui = wrap("PlayerGui")
	gui.Parent = player
	table.insert(Engine.players, player)
	context = player
	Engine.cameras[player] = wrap("Camera")
	context = SERVER
	Engine.game.Players.PlayerAdded:Fire(player)
	for _, s in methods.GetDescendants(methods.GetService(Engine.game, "StarterPlayer")) do
		if internal[s].class == "LocalScript" then
			spawnIn(player, function()
				loadScript(s)()
			end)
		end
	end
	return player
end
function Engine.quit(player)
	Engine.game.Players.PlayerRemoving:Fire(player)
	table.remove(Engine.players, table.find(Engine.players, player) :: number)
	if player.Character and not internal[player.Character].destroyed then
		methods.Destroy(player.Character)
	end
	setParent(player, nil)
end

function Engine.step(dt)
	Engine.clock += dt
	-- Walk everyone who has been told to walk
	local guests = methods.FindFirstChild(Engine.workspace, "Guests")
	for _, model in if guests then internal[guests].children else {} do
		local humanoid = methods.FindFirstChildOfClass(model, "Humanoid")
		local root = internal[methods.FindFirstChild(model, "HumanoidRootPart")]
		local goal = internal[humanoid].goal
		root.velocity = Vector3.new()
		if goal and not humanoid.PlatformStand then
			local at = root.cframe
			local dx, dy, dz = goal.X - at.X, goal.Y + 3 - at.Y, goal.Z - at.Z
			local d = math.sqrt(dx * dx + dz * dz)
			if d > 0.3 then
				local s = math.min(humanoid.WalkSpeed * dt / d, 1)
				root.cframe = CFrame.new(at.X + dx * s, at.Y + dy * s, at.Z + dz * s) * CFrame.Angles(0, math.atan2(-dx, -dz), 0)
				root.velocity = Vector3.new(dx / d * humanoid.WalkSpeed, 0, dz / d * humanoid.WalkSpeed)
			end
		end
	end
	local due, rest = {}, {}
	for _, item in queue do
		table.insert(if item.at <= Engine.clock + 1e-9 then due else rest, item)
	end
	queue = rest
	table.sort(due, function(a, b)
		return if a.at == b.at then a.order < b.order else a.at < b.at
	end)
	for _, item in due do
		resume(item.co, table.unpack(item.args, 1, item.args.n))
	end
	Engine.game.RunService.Heartbeat:Fire(dt)
end
function Engine.run(seconds, each)
	local stop = Engine.clock + seconds
	while Engine.clock < stop do
		Engine.step(0.1)
		if each then
			each()
		end
		if #Engine.errors > 0 then
			error(Engine.errors[1], 0)
		end
	end
end

-- Test helpers -----------------------------------------------------------------------------
function Engine.as(player, fn, ...)
	spawnIn(player, fn, ...)
end
-- Trigger a prompt exactly as Roblox would: only if enabled for this player and in range.
function Engine.trigger(player, prompt)
	local before = context
	context = player
	local enabled = prompt.Enabled
	context = before
	local root = methods.FindFirstChild(player.Character, "HumanoidRootPart")
	local d = (root.Position - internal[prompt].parent.Position).Magnitude
	if not enabled or d > prompt.MaxActivationDistance then
		return false, d
	end
	prompt.Triggered:FireOnly(SERVER, player)
	return true, d
end
function Engine.press(player, keyCode)
	Engine.game.UserInputService.InputBegan:FireOnly(player, { KeyCode = keyCode }, false)
end
function Engine.click(player, button)
	button.Activated:FireOnly(player)
end
-- Reach into a server module's live state (tests only).
function Engine.serverModule(path)
	local at = Engine.game
	for _, step in string.split(path, "/") do
		at = methods.FindFirstChild(at, step)
	end
	context = SERVER
	return requireFrom(at, at)
end
Engine.task = task
Engine.internal = internal
Engine.roblox = roblox
return Engine
