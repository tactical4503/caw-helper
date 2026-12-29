--!strict
-- Client entry point: wires input to requests, and the server's feed to the screen.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
if not game:IsLoaded() then
	game.Loaded:Wait()
end
ReplicatedStorage:WaitForChild("WARGROUNDS"):WaitForChild("Hotel")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Hud = require("./Hud")
local Notebook = require("./Notebook")
local Results = require("./Results")
local WorldFx = require("./WorldFx")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local net = ReplicatedStorage:WaitForChild("Net")
local actionRemote = net:WaitForChild("Action") :: RemoteEvent
local feedRemote = net:WaitForChild("Feed") :: RemoteEvent

local function act(action: string, args: any)
	actionRemote:FireServer(action, args)
end

-- The player list and the reset button would both leak or break identities.
task.spawn(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	for _ = 1, 20 do
		if pcall(function()
			StarterGui:SetCore("ResetButtonCallback", false)
		end) then
			break
		end
		task.wait(0.5)
	end
end)

-- Chat shows a voice, not a username.
TextChatService.OnIncomingMessage = function(message: TextChatMessage): any
	local source = message.TextSource
	if not source then
		return nil
	end
	local properties = Instance.new("TextChatMessageProperties")
	properties.PrefixText = if source.UserId == player.UserId then "You:" else "A guest nearby:"
	return properties
end

local fx = WorldFx.new()
local notebook = Notebook.new(playerGui, act)
local running, phaseName = false, "lobby"
local results: ScreenGui? = nil

local function setRunning(on: boolean)
	running = on
	act("run", { on = on })
end
local function fireCoil()
	local camera = Workspace.CurrentCamera
	local character = player.Character
	if not camera or not character then
		return
	end
	-- Aim from the pointer with a mouse, and from the middle of the screen otherwise.
	local at = if UserInputService.MouseEnabled then UserInputService:GetMouseLocation() else camera.ViewportSize / 2
	local ray = camera:ViewportPointToRay(at.X, at.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * 200, params)
	local aim = if hit then hit.Position else ray.Origin + ray.Direction * 200
	act("coil", { x = aim.X, y = aim.Y, z = aim.Z })
end

local actions: Hud.Actions = {
	notebook = notebook.toggle,
	examineFloor = function()
		act("examineFloor", {})
	end,
	run = function()
		setRunning(not running)
	end,
	envelope = function()
		act("envelope", {})
	end,
	strike = function()
		act("strike", {})
	end,
	coil = fireCoil,
}
local hud = Hud.new(playerGui, actions, function(id, choice)
	act("answer", { id = id, choice = choice })
end)

local KEYS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.N] = "notebook",
	[Enum.KeyCode.Q] = "examineFloor",
	[Enum.KeyCode.G] = "envelope",
	[Enum.KeyCode.V] = "strike",
	[Enum.KeyCode.R] = "coil",
	[Enum.KeyCode.DPadUp] = "notebook",
	[Enum.KeyCode.DPadDown] = "examineFloor",
	[Enum.KeyCode.DPadLeft] = "envelope",
	[Enum.KeyCode.ButtonR1] = "strike",
	[Enum.KeyCode.ButtonR2] = "coil",
	[Enum.KeyCode.ButtonL3] = "run",
}
UserInputService.InputBegan:Connect(function(input, handled)
	if handled or phaseName ~= "match" then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift then
		setRunning(true)
	elseif KEYS[input.KeyCode] then
		actions[KEYS[input.KeyCode]]()
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift and running then
		setRunning(false)
	end
end)

-- While waiting, look at the hotel from the drive.
local function titleCamera(on: boolean)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	if on then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(Vector3.new(64, 22, 118), Vector3.new(0, 22, 20))
	else
		camera.CameraType = Enum.CameraType.Custom
	end
end

-- You cannot question yourself. This runs on this client only.
local function hideOwnPrompts(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root then
		return
	end
	local function check(child: Instance)
		if child:IsA("ProximityPrompt") then
			(child :: ProximityPrompt).Enabled = false
		end
	end
	root.ChildAdded:Connect(check)
	for _, child in root:GetChildren() do
		check(child)
	end
	titleCamera(false)
	running = false
end
player.CharacterAdded:Connect(hideOwnPrompts)
if player.Character then
	task.spawn(hideOwnPrompts, player.Character)
end

local function findGuest(id: string): Model?
	local guests = Workspace:FindFirstChild("Guests")
	for _, model in if guests then guests:GetChildren() else {} do
		if model:GetAttribute("GuestId") == id then
			return model :: Model
		end
	end
	return nil
end

local handlers: { [string]: (any) -> () } = {
	phase = function(p)
		if p.name == "lobby" then
			notebook.reset()
			notebook.setOpen(false)
			fx.reset()
			fx.setRain(0.6)
			if results then
				results:Destroy()
				results = nil
			end
		elseif p.name == "match" and phaseName ~= "match" then
			notebook.setOpen(true)
		elseif p.name == "results" then
			notebook.setOpen(false)
		end
		phaseName = p.name
		hud.setPhase(p.name, p.endsAt)
		if not player.Character then
			titleCamera(true)
		end
	end,
	weather = function(w)
		hud.setWeather(w.name)
		fx.setRain(w.rain)
	end,
	lightning = fx.lightning,
	dossier = notebook.setDossier,
	note = notebook.addNote,
	case = notebook.setCase,
	vitals = hud.setVitals,
	question = hud.question,
	toast = function(d)
		hud.toast(d.text)
	end,
	announce = function(d)
		hud.announce(d.text)
	end,
	print = fx.addPrint,
	printsGone = function(d)
		fx.removePrints(d.ids)
	end,
	shot = function(d)
		fx.shot(d.from, d.to)
	end,
	-- Temporary combat tells until authored animations exist
	swing = function(d)
		local model = findGuest(d.id)
		local arm = if model then model:FindFirstChild("RightHand") else nil
		if arm and arm:IsA("BasePart") then
			local hand = arm :: BasePart
			fx.shot(hand.Position, hand.Position + hand.CFrame.LookVector * 2)
		end
	end,
	flinch = function(d)
		local model = findGuest(d.id)
		if model then
			local flash = Instance.new("Highlight")
			flash.FillColor = Color3.fromRGB(150, 30, 40)
			flash.OutlineTransparency = 1
			flash.DepthMode = Enum.HighlightDepthMode.Occluded
			flash.Parent = model
			task.delay(0.2, function()
				flash:Destroy()
			end)
		end
	end,
	results = function(d)
		results = Results.show(playerGui, d)
	end,
}
feedRemote.OnClientEvent:Connect(function(kind: string, data: any)
	local handler = handlers[kind]
	if handler then
		handler(data)
	end
end)

RunService.Heartbeat:Connect(function(dt)
	fx.tick(dt)
	hud.tick()
end)
titleCamera(player.Character == nil)
act("ready", {})
