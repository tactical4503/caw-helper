--!strict
-- Turns Hotel.luau into parts, lights and prompts. If an artist places a finished model called
-- "Hotel" in Workspace, its architecture is used instead and only the interactive objects are built.
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local ObjectDressing = require("./ObjectDressing")

export type View = { spec: Hotel.ObjectSpec, part: Part, home: CFrame, lid: Part?, light: Light?, use: ProximityPrompt }
export type Building = {
	root: Folder,
	views: { [string]: View },
	lights: { Light },
	glows: { Part },
	power: boolean,
}

local HotelBuilder = {}
local WARM = Color3.fromRGB(255, 220, 168)

local function make(name: string, size: Vector3, cframe: CFrame, color: { number }, material: string): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cframe
	p.Color = Color3.fromRGB(color[1], color[2], color[3])
	p.Material = ((Enum :: any).Material)[material]
	return p
end

local function shape(p: Part, kind: string)
	if kind == "Egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	elseif kind == "Ball" then
		p.Shape = Enum.PartType.Ball
	elseif kind == "Rod" then
		p.Shape = Enum.PartType.Cylinder
	elseif kind == "Wedge" then
		p.Shape = Enum.PartType.Wedge
	end
end

local function sign(p: Part, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- the entrance faces +Z
	gui.LightInfluence = 0
	gui.PixelsPerStud = 40
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.JosefinSans
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 214, 146)
	label.Parent = gui
	gui.Parent = p
end

local function prompt(parent: Instance, name: string, text: string, label: string, key: Enum.KeyCode, pad: Enum.KeyCode, offset: number): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.Name = name
	p.ActionText = text
	p.ObjectText = label
	p.KeyboardKeyCode = key
	p.GamepadKeyCode = pad
	p.MaxActivationDistance = 8
	p.RequiresLineOfSight = false
	p.UIOffset = Vector2.new(0, offset)
	p.Parent = parent
	return p
end
HotelBuilder.prompt = prompt

local function addLight(building: Building, parent: Instance, range: number, brightness: number): PointLight
	local light = Instance.new("PointLight")
	light.Color = WARM
	light.Range = range
	light.Brightness = brightness
	light.Parent = parent
	table.insert(building.lights, light)
	return light
end

local function architecture(building: Building)
	local folder = Instance.new("Folder")
	folder.Name = "Architecture"
	folder.Parent = building.root
	for _, spec in Hotel.parts do
		local p = make(spec.name, Vector3.new(spec.sx, spec.sy, spec.sz), CFrame.new(spec.x, spec.y, spec.z), spec.color, spec.material)
		p.Transparency = spec.transparency
		p.CanCollide = spec.collide
		shape(p, spec.shape)
		p.CFrame *= CFrame.Angles(0, math.rad(spec.ry), 0) * CFrame.Angles(math.rad(spec.rx), 0, math.rad(spec.rz))
		p.CanTouch = false
		if spec.material == "Metal" or spec.material == "Marble" then
			p.Reflectance = 0.08
		end
		if spec.text then
			sign(p, spec.text)
		end
		-- Glass and dressing never block sight; the invisible boundary never blocks a raycast.
		p.CanQuery = spec.collide and (spec.transparency < 0.5 or spec.proxy)
		p.CastShadow = spec.transparency < 0.5 and spec.material ~= "Neon"
		if spec.material == "Neon" then
			table.insert(building.glows, p)
		end
		p.Parent = folder
	end
	-- Lights hung from the lamps the decorator placed, wired to the main breaker
	for _, glow in building.glows do
		if glow.Name == "ChandelierGlow" or glow.Name == "LampGlobe" or glow.Name == "NewelLamp" or glow.Name == "NightLamp" then
			addLight(building, glow, if glow.Name == "LampGlobe" then 30 else 16, 1)
		end
	end
	-- Two ceiling lamps per room
	for _, zone in Hotel.zones do
		if zone.exterior and zone.id ~= "canopy" then
			continue
		end
		local y = (zone.floor - 1) * Hotel.STOREY + (if zone.id == "canopy" then 12 else 14)
		local wide = zone.x1 - zone.x0 > 60
		for _, t in if wide then { 0.12, 0.37, 0.63, 0.88 } else { 0.28, 0.72 } do
			local lamp = make(
				"CeilingLamp",
				Vector3.new(0.5, 2.4, 2.4),
				CFrame.new(zone.x0 + (zone.x1 - zone.x0) * t, y, (zone.z0 + zone.z1) / 2) * CFrame.Angles(0, 0, math.rad(90)),
				{ 255, 224, 176 },
				"Neon"
			)
			lamp.Shape = Enum.PartType.Cylinder
			lamp.CanCollide = false
			lamp.CanQuery = false
			lamp.CastShadow = false
			lamp.Parent = folder
			table.insert(building.glows, lamp)
			addLight(building, lamp, 34, 1.1)
		end
	end
end

function HotelBuilder.build(): Building
	local root = Instance.new("Folder")
	root.Name = "WargroundsWorld"
	local building: Building = { root = root, views = {}, lights = {}, glows = {}, power = true }
	if not Workspace:FindFirstChild("Hotel") then
		architecture(building)
	end
	local folder = Instance.new("Folder")
	folder.Name = "Objects"
	folder.Parent = root
	for _, spec in Hotel.objects do
		local home = CFrame.new(spec.x, spec.y, spec.z)
		local p = make(spec.id, Vector3.new(spec.sx, spec.sy, spec.sz), home, spec.color, spec.material)
		p.CanQuery = spec.kind == "door"
		p:SetAttribute("ObjectId", spec.id)
		p.Parent = folder
		ObjectDressing.apply(p, spec)
		local light: Light?, lid: Part? = nil, nil
		if spec.light then
			light = addLight(building, p, 24, 1.2)
			p.CanCollide = false
		elseif spec.kind == "container" then
			lid = make("Lid", Vector3.new(spec.sx + 0.2, 0.3, spec.sz + 0.2), home * CFrame.new(0, spec.sy / 2 + 0.15, 0), spec.color, spec.material)
			local l = lid :: Part
			l.CanQuery = false
			l.Parent = p
		end
		local use = prompt(p, "Use", spec.verbs[1], spec.label, Enum.KeyCode.E, Enum.KeyCode.ButtonX, 0)
		if spec.kind == "container" or spec.kind == "wardrobe" or spec.kind == "drop" then
			use.HoldDuration = 0.8
		end
		prompt(p, "Inspect", "Inspect", spec.label, Enum.KeyCode.F, Enum.KeyCode.ButtonY, 72)
		building.views[spec.id] = { spec = spec, part = p, home = home, lid = lid, light = light, use = use }
	end
	root.Parent = Workspace
	return building
end

local function lightsUp(building: Building)
	for _, light in building.lights do
		light.Enabled = building.power
	end
	for _, glow in building.glows do
		glow.Material = if building.power then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	for _, view in building.views do
		if view.light then
			local lit = building.power and not view.part:GetAttribute("Changed")
			view.light.Enabled = lit
			for _, piece in view.part:GetChildren() do
				if piece.Name == "Shade" then
					(piece :: Part).Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
				end
			end
		end
	end
end

function HotelBuilder.setPower(building: Building, on: boolean)
	building.power = on
	lightsUp(building)
end

-- Physical evidence of use: doors stand open, lids are shifted, portraits hang askew.
function HotelBuilder.setChanged(building: Building, id: string, changed: boolean)
	local view = building.views[id]
	local spec, p = view.spec, view.part
	p:SetAttribute("Changed", changed)
	view.use.ActionText = spec.verbs[if changed then 2 else 1]
	local goal = view.home
	if spec.kind == "door" then
		if changed then
			local half = math.max(spec.sx, spec.sz) / 2
			local hinge = if spec.sx > spec.sz then CFrame.new(-half, 0, 0) else CFrame.new(0, 0, -half)
			goal = view.home * hinge * CFrame.Angles(0, math.rad(if spec.sx > spec.sz then 88 else -88), 0) * hinge:Inverse()
		end
		p.CanCollide = not changed
		p.CanQuery = not changed
	elseif not changed then
		goal = view.home
	elseif id == "portrait" then
		goal = view.home * CFrame.Angles(math.rad(11), 0, 0)
	elseif id == "trolley" then
		goal = view.home * CFrame.new(3.5, 0, 1) * CFrame.Angles(0, math.rad(24), 0)
	elseif id == "mirror" then
		goal = view.home * CFrame.new(0.5, 0, 0) * CFrame.Angles(0, math.rad(16), 0)
	elseif id == "breaker" or spec.kind == "wardrobe" then
		goal = view.home * CFrame.Angles(0, math.rad(4), 0)
	end
	if goal ~= p.CFrame then
		TweenService:Create(p, TweenInfo.new(0.35), { CFrame = goal }):Play()
	end
	if view.lid and changed then
		view.lid.CFrame = view.home * CFrame.new(0.5, spec.sy / 2 + 0.3, 0.4) * CFrame.Angles(0, math.rad(9), math.rad(3))
	end
	if view.light then
		lightsUp(building)
	end
end

return HotelBuilder
