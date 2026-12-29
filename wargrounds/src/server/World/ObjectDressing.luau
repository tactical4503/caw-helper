--!strict
-- Gives every interactive object its physical form. The plain part stays as the hinge, hit box and
-- prompt holder; the pieces here are welded to it, so a tilted portrait or an open door moves whole.
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")

local ObjectDressing = {}

local V, C = Vector3.new, CFrame.new
local METAL, WOOD, CLOTH, SMOOTH, GLASS, NEON =
	Enum.Material.Metal, Enum.Material.Wood, Enum.Material.Fabric, Enum.Material.SmoothPlastic, Enum.Material.Glass, Enum.Material.Neon
local BRASS, COPPER, STEEL = Color3.fromRGB(200, 160, 84), Color3.fromRGB(176, 104, 64), Color3.fromRGB(160, 166, 172)
local INK, WALNUT, IVORY = Color3.fromRGB(20, 20, 26), Color3.fromRGB(88, 56, 38), Color3.fromRGB(236, 226, 202)
local BURGUNDY, TEAL, GLOW = Color3.fromRGB(112, 30, 44), Color3.fromRGB(40, 110, 112), Color3.fromRGB(255, 214, 146)
local UP = CFrame.Angles(0, 0, math.rad(90))
local OUT = CFrame.Angles(0, math.rad(90), 0)

type Kit = {
	box: (string, Vector3, CFrame, Color3, Enum.Material) -> Part,
	egg: (string, Vector3, CFrame, Color3, Enum.Material) -> Part,
	rod: (string, number, number, CFrame, Color3, Enum.Material) -> Part,
}

local function kit(to: Part): Kit
	local function box(name: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material
		p.Massless = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = material ~= NEON
		p.CFrame = to.CFrame * at
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = to
		weld.Part1 = p
		weld.Parent = p
		p.Parent = to
		return p
	end
	return {
		box = box,
		egg = function(name, size, at, color, material)
			local p = box(name, size, at, color, material)
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
			return p
		end,
		rod = function(name, length, wide, at, color, material)
			local p = box(name, V(length, wide, wide), at, color, material)
			p.Shape = Enum.PartType.Cylinder
			return p
		end,
	}
end

local function wheel(k: Kit, radius: number, at: CFrame, color: Color3)
	for i = 0, 11 do
		local a = math.rad(i * 30)
		k.box("Rim", V(radius * 0.56, 0.2, 0.2), at * C(math.cos(a) * radius, math.sin(a) * radius, 0) * CFrame.Angles(0, 0, a + math.pi / 2), color, METAL)
		if i % 4 == 0 then
			k.box("Spoke", V(radius, 0.14, 0.14), at * C(math.cos(a) * radius / 2, math.sin(a) * radius / 2, 0) * CFrame.Angles(0, 0, a), color, METAL)
		end
	end
	k.egg("Hub", V(0.5, 0.5, 0.4), at, BRASS, METAL)
end

local function coat(k: Kit, at: CFrame, color: Color3)
	k.egg("CoatShoulders", V(0.8, 0.9, 1.9), at * C(0, 1.1, 0), color, CLOTH)
	k.egg("CoatBody", V(0.75, 4.4, 1.5), at * C(0, -0.8, 0), color, CLOTH)
	k.egg("CoatSleeve", V(0.5, 3, 0.5), at * C(0, -0.2, 0.85), color, CLOTH)
	k.egg("CoatSleeve", V(0.5, 3, 0.5), at * C(0, -0.2, -0.85), color, CLOTH)
	k.rod("Hanger", 0.6, 0.1, at * C(0, 1.8, 0) * UP, BRASS, METAL)
end

local function garment(name: string?): Color3
	local c = Catalog.GARMENTS[name or "navy"]
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function door(k: Kit, spec: Hotel.ObjectSpec)
	local wide = math.max(spec.sx, spec.sz)
	local face = if spec.sx > spec.sz then CFrame.identity else OUT
	local steel = spec.material == "Metal"
	for _, side in { -1, 1 } do
		local z = side * 0.28
		if steel then
			k.rod("Porthole", 0.1, 1.9, face * C(0, 2, z) * OUT, BRASS, METAL)
			k.rod("PortholeGlass", 0.14, 1.5, face * C(0, 2, z) * OUT, Color3.fromRGB(110, 150, 160), GLASS)
			k.box("KickPlate", V(wide - 0.6, 1.4, 0.08), face * C(0, -3.3, z), BRASS, METAL)
		else
			-- Stepped panels with a brass fan above them
			k.box("DoorPanel", V(wide - 1.2, 3.2, 0.1), face * C(0, -2.2, z), Color3.fromRGB(66, 40, 28), WOOD)
			k.box("DoorPanel", V(wide - 1.8, 2.6, 0.16), face * C(0, -2.2, z), WALNUT, WOOD)
			for i = -3, 3 do
				local a = math.rad(i * 24)
				k.box("DoorRay", V(0.12, 2, 0.12), face * C(math.sin(a) * 1.2, 0.5 + math.cos(a) * 1.4, z) * CFrame.Angles(0, 0, -a), BRASS, METAL)
			end
			k.egg("DoorSun", V(1, 1, 0.2), face * C(0, 0.4, z), BRASS, METAL)
			k.box("DoorBand", V(wide - 0.8, 0.12, 0.12), face * C(0, 3.2, z), BRASS, METAL)
		end
		k.box("HandlePlate", V(0.34, 1.5, 0.08), face * C(wide / 2 - 0.55, -0.6, z), BRASS, METAL)
		k.egg("Handle", V(0.42, 0.42, 0.42), face * C(wide / 2 - 0.55, -0.5, z + side * 0.24), BRASS, METAL)
	end
end

local function trunk(k: Kit, spec: Hotel.ObjectSpec)
	local x, y, z = spec.sx, spec.sy, spec.sz
	for _, sx in { -1, 1 } do
		k.box("TrunkStrap", V(0.35, y + 0.06, z + 0.12), C(sx * x * 0.27, 0, 0), Color3.fromRGB(70, 42, 28), Enum.Material.Leather)
		for _, sz in { -1, 1 } do
			k.box("TrunkBuckle", V(0.42, 0.5, 0.1), C(sx * x * 0.27, y * 0.22, sz * (z / 2 + 0.08)), BRASS, METAL)
			for _, sy in { -1, 1 } do
				k.egg("TrunkCorner", V(0.6, 0.6, 0.6), C(sx * (x / 2 - 0.1), sy * (y / 2 - 0.1), sz * (z / 2 - 0.1)), BRASS, METAL)
			end
		end
	end
	k.rod("TrunkHandle", 1.1, 0.2, C(0, 0, z / 2 + 0.25), Color3.fromRGB(70, 42, 28), Enum.Material.Leather)
	k.box("TravelLabel", V(0.9, 0.6, 0.04), C(-x * 0.05, -y * 0.25, z / 2 + 0.04) * CFrame.Angles(0, 0, 0.2), Color3.fromRGB(214, 170, 90), SMOOTH)
end

-- Returns false when the plain part should stay visible beneath its dressing.
local forms: { [string]: (Kit, Hotel.ObjectSpec) -> boolean } = {
	bell = function(k)
		k.rod("BellBase", 0.12, 0.95, C(0, -0.24, 0) * UP, INK, METAL)
		k.egg("BellDome", V(0.85, 0.7, 0.85), C(0, -0.08, 0), BRASS, METAL)
		k.egg("BellButton", V(0.18, 0.22, 0.18), C(0, 0.34, 0), IVORY, SMOOTH)
		return true
	end,
	radio = function(k)
		k.box("RadioCase", V(2.2, 4.6, 3.8), C(0, -1, 0), WALNUT, WOOD)
		k.rod("RadioArch", 2.2, 3.8, C(0, 1.3, 0), WALNUT, WOOD)
		k.rod("RadioGrille", 0.1, 2.7, C(1.1, 1.35, 0), Color3.fromRGB(206, 170, 104), CLOTH)
		for i = -2, 2 do
			k.box("RadioFin", V(0.16, 2.7 - math.abs(i) * 0.4, 0.16), C(1.16, 1.3, i * 0.5), BRASS, METAL)
		end
		k.box("RadioDial", V(0.1, 0.8, 2.4), C(1.12, -0.7, 0), GLOW, NEON)
		k.box("RadioNeedle", V(0.14, 0.8, 0.07), C(1.14, -0.7, 0.4), BURGUNDY, SMOOTH)
		for _, z in { -1, 0, 1 } do
			k.rod("RadioKnob", 0.3, 0.5, C(1.2, -1.7, z), BRASS, METAL)
		end
		k.box("RadioFoot", V(2.4, 0.4, 4), C(0, -3.1, 0), INK, WOOD)
		return true
	end,
	portrait = function(k)
		k.box("PortraitCanvas", V(0.2, 4.4, 3.4), C(0.06, 0, 0), Color3.fromRGB(44, 62, 60), CLOTH)
		for _, s in { -1, 1 } do
			k.box("PortraitFrame", V(0.45, 5, 0.4), C(0.08, 0, s * 1.8), BRASS, METAL)
			k.box("PortraitFrame", V(0.45, 0.4, 4), C(0.08, s * 2.3, 0), BRASS, METAL)
			k.egg("PortraitCorner", V(0.5, 0.8, 0.8), C(0.12, 2.3, s * 1.8), BRASS, METAL)
		end
		k.egg("SitterCoat", V(0.12, 2.6, 2.7), C(0.17, -1.5, 0), Color3.fromRGB(28, 26, 36), CLOTH)
		k.egg("SitterShirt", V(0.12, 1.2, 0.6), C(0.2, -0.75, 0), IVORY, CLOTH)
		k.egg("SitterHead", V(0.14, 1.35, 1), C(0.2, 0.55, 0), Color3.fromRGB(196, 150, 118), SMOOTH)
		k.egg("SitterHair", V(0.14, 0.6, 1.1), C(0.21, 1.08, 0), Color3.fromRGB(170, 166, 160), CLOTH)
		k.egg("SitterMoustache", V(0.1, 0.16, 0.6), C(0.28, 0.32, 0), Color3.fromRGB(170, 166, 160), CLOTH)
		for _, s in { -1, 1 } do
			k.egg("SitterEye", V(0.08, 0.1, 0.16), C(0.27, 0.66, s * 0.2), INK, SMOOTH)
		end
		return true
	end,
	cabinet = function(k)
		for _, z in { -1.2, 1.2 } do
			k.box("CabinetDoor", V(0.12, 6.4, 2.2), C(1.02, 0, z), Color3.fromRGB(58, 34, 28), WOOD)
			k.egg("CabinetGlass", V(0.12, 4.6, 1.6), C(1.08, 0.3, z), Color3.fromRGB(130, 170, 160), GLASS)
			k.egg("CabinetKnob", V(0.25, 0.3, 0.3), C(1.18, -0.2, z * 0.2), BRASS, METAL)
		end
		for i = 0, 2 do
			k.box("CabinetCrown", V(2.2, 0.35, 4.6 - i * 1.2), C(0, 4.05 + i * 0.35, 0), BRASS, METAL)
		end
		return false
	end,
	trolley = function(k)
		for _, y in { -0.9, 0.5 } do
			k.box("TrolleyShelf", V(4, 0.14, 2.2), C(0, y, 0), Color3.fromRGB(190, 206, 200), GLASS)
			for _, x in { -2, 2 } do
				k.rod("TrolleyEnd", 0.16, 2.3, C(x, y, 0) * UP, BRASS, METAL)
			end
		end
		for _, x in { -2, 2 } do
			for _, z in { -0.95, 0.95 } do
				k.rod("TrolleyPost", 2.8, 0.16, C(x, -0.1, z) * UP, BRASS, METAL)
				k.rod("TrolleyWheel", 0.2, 0.9, C(x, -1.5, z) * OUT, INK, SMOOTH)
			end
		end
		k.rod("TrolleyHandle", 2, 0.2, C(2.4, 1.3, 0) * OUT, WALNUT, WOOD)
		for i, tone in { BURGUNDY, IVORY, COPPER } do
			local x = (i - 2) * 1.25
			k.rod("CakeStand", 0.1, 1.15, C(x, 0.64, 0) * UP, STEEL, METAL)
			k.rod("Cake", 0.55, 0.95, C(x, 0.95, 0) * UP, tone, SMOOTH)
			k.egg("CakeIcing", V(1, 0.3, 1), C(x, 1.24, 0), IVORY, SMOOTH)
			k.egg("CakeCherry", V(0.22, 0.22, 0.22), C(x, 1.46, 0), Color3.fromRGB(170, 26, 36), SMOOTH)
		end
		return true
	end,
	projector = function(k)
		k.egg("ProjectorBody", V(2.6, 1.9, 1.4), C(0, 0.6, 0), Color3.fromRGB(64, 70, 76), METAL)
		k.rod("ProjectorLens", 1.1, 0.7, C(-1.6, 0.7, 0), BRASS, METAL)
		k.rod("ProjectorGlass", 0.1, 0.54, C(-2.14, 0.7, 0), GLOW, NEON)
		for i, at in { V(-0.5, 2, 0), V(0.9, 1.7, 0) } do
			k.rod("FilmReel", 0.24, 1.7 - i * 0.15, C(at) * OUT, STEEL, METAL)
			for h = 0, 4 do
				local a = h / 5 * math.pi * 2
				k.rod("ReelHole", 0.3, 0.36, C(at + V(math.cos(a) * 0.5, math.sin(a) * 0.5, 0)) * OUT, INK, SMOOTH)
			end
		end
		k.rod("ProjectorColumn", 2.6, 0.5, C(0, -1.4, 0) * UP, INK, METAL)
		for i = 0, 2 do
			local a = i / 3 * math.pi * 2
			k.rod(
				"ProjectorLeg",
				1.7,
				0.24,
				C(math.cos(a) * 0.7, -2.6, math.sin(a) * 0.7) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0, 0, math.rad(-24)),
				INK,
				METAL
			)
		end
		return true
	end,
	valve = function(k)
		wheel(k, 1.1, C(0, 0, 0.5), BURGUNDY)
		k.rod("ValveStem", 1, 0.5, C(0, 0, 0) * OUT, BRASS, METAL)
		k.egg("ValveBody", V(1.6, 1.6, 0.8), C(0, 0, -0.4), COPPER, METAL)
		return true
	end,
	mirror = function(k)
		k.egg("MirrorFrame", V(0.35, 7.2, 4.1), C(0, 0, 0), BRASS, METAL)
		local glass = k.egg("MirrorGlass", V(0.4, 6.6, 3.5), C(0.03, 0, 0), Color3.fromRGB(178, 200, 206), GLASS)
		glass.Reflectance = 0.35
		for i = -2, 2 do
			k.egg("MirrorShell", V(0.4, 1.3, 0.5), C(0, 3.5 - math.abs(i) * 0.18, i * 0.4) * CFrame.Angles(math.rad(i * 16), 0, 0), BRASS, METAL)
		end
		return true
	end,
	safe = function(k)
		k.box("SafeDoor", V(0.2, 4.2, 2.4), C(1.5, 0, 0), Color3.fromRGB(70, 78, 84), METAL)
		k.rod("SafeDial", 0.3, 0.9, C(1.65, 0.7, 0), BRASS, METAL)
		k.rod("SafeDialFace", 0.34, 0.6, C(1.66, 0.7, 0), INK, METAL)
		wheel(k, 0.6, C(1.75, -0.8, 0) * OUT, BRASS)
		for _, y in { -1.6, 1.6 } do
			k.rod("SafeHinge", 0.8, 0.3, C(1.55, y, 1.35) * UP, BRASS, METAL)
		end
		return false
	end,
	icebox = function(k)
		k.box("IceboxDoor", V(0.25, 6.8, 4.2), C(-2.05, 0, 0), IVORY, METAL)
		k.box("IceboxLatch", V(0.3, 0.4, 1.4), C(-2.3, 0.2, 1.3), STEEL, METAL)
		k.egg("IceboxBadge", V(0.12, 0.6, 1.6), C(-2.2, 2.4, 0), TEAL, METAL)
		for _, y in { -2.4, 2.4 } do
			k.box("IceboxHinge", V(0.3, 0.6, 0.9), C(-2.2, y, -1.8), BRASS, METAL)
		end
		return false
	end,
	desk_201 = function(k)
		for _, z in { -2.4, 2.4 } do
			for i = 0, 2 do
				k.box("DeskDrawer", V(0.12, 0.8, 1.9), C(-2.03, 0.9 - i * 0.95, z), Color3.fromRGB(110, 70, 46), WOOD)
				k.egg("DeskPull", V(0.2, 0.18, 0.6), C(-2.14, 0.9 - i * 0.95, z), BRASS, METAL)
			end
		end
		k.box("DeskKneehole", V(0.14, 2.8, 2.2), C(-2.03, -0.3, 0), INK, WOOD)
		return false
	end,
	planter = function(k)
		k.rod("PlanterBowl", 2.6, 3.8, C(0, -0.7, 0) * UP, COPPER, METAL)
		k.rod("PlanterFoot", 0.4, 2.6, C(0, -1.8, 0) * UP, BRASS, METAL)
		k.rod("PlanterRim", 0.3, 4.2, C(0, 0.6, 0) * UP, BRASS, METAL)
		k.rod("PlanterSoil", 0.2, 3.7, C(0, 0.7, 0) * UP, Color3.fromRGB(48, 34, 26), Enum.Material.Ground)
		for i = 0, 9 do
			local a = i * 36
			k.egg(
				"PlanterLeaf",
				V(0.6, 0.16, 2.8),
				C(0, 1.3 + (i % 3) * 0.5, 0) * CFrame.Angles(0, math.rad(a), 0) * CFrame.Angles(math.rad(-38), 0, 0) * C(0, 0, 1.2),
				Color3.fromRGB(44 + i % 3 * 14, 92 + i % 3 * 16, 58),
				CLOTH
			)
		end
		return true
	end,
	crate = function(k)
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				k.box("CratePost", V(0.5, 4.1, 0.5), C(x * 2.35, 0, z * 1.85), Color3.fromRGB(120, 82, 52), WOOD)
			end
			k.box("CrateBrace", V(5.6, 0.45, 0.14), C(0, 0, x * 2.05) * CFrame.Angles(0, 0, math.rad(34)), Color3.fromRGB(120, 82, 52), WOOD)
		end
		return false
	end,
	register = function(k)
		k.box("BookCover", V(2.4, 0.12, 2), C(0, -0.14, 0), BURGUNDY, Enum.Material.Leather)
		for _, x in { -1, 1 } do
			k.egg("BookPages", V(1.25, 0.34, 1.85), C(x * 0.56, -0.02, 0), IVORY, SMOOTH)
		end
		k.box("BookRibbon", V(0.1, 0.03, 2.4), C(0.1, 0.16, 0.1), Color3.fromRGB(170, 30, 40), CLOTH)
		k.rod("Pen", 1.1, 0.09, C(0.6, 0.2, 0.2) * CFrame.Angles(0, math.rad(50), 0), INK, SMOOTH)
		return true
	end,
	callsheet = function(k)
		for i = 0, 5 do
			k.box("InkLine", V(0.05, 0.1, 1.9 - i % 3 * 0.4), C(-0.16, 1 - i * 0.38, 0), INK, SMOOTH)
		end
		k.egg("Pin", V(0.2, 0.2, 0.2), C(-0.2, 1.35, 0), Color3.fromRGB(190, 30, 36), SMOOTH)
		return false
	end,
	breaker = function(k)
		k.box("BreakerPlate", V(0.2, 4.2, 3.2), C(-0.45, 0, 0), INK, METAL)
		for _, z in { -0.9, 0.9 } do
			k.box("BreakerLever", V(1.1, 0.3, 0.3), C(-0.9, 0.7, z) * CFrame.Angles(0, 0, math.rad(-20)), COPPER, METAL)
			k.rod("BreakerInsulator", 0.7, 0.4, C(-0.7, 1.5, z), IVORY, SMOOTH)
		end
		k.rod("BreakerHandle", 2.4, 0.4, C(-1.4, 0.9, 0) * OUT, BURGUNDY, SMOOTH)
		k.rod("BreakerGauge", 0.2, 1.1, C(-0.6, -1.2, 0), IVORY, SMOOTH)
		return false
	end,
}
local function terminal(k: Kit, spec: Hotel.ObjectSpec, turn: CFrame)
	local w, h, d = if turn == CFrame.identity then spec.sx else spec.sz, spec.sy, if turn == CFrame.identity then spec.sz else spec.sx
	k.egg("TerminalHood", V(w * 1.05, h * 1.1, d * 1.05), turn, Color3.fromRGB(116, 128, 118), METAL)
	k.box("TerminalBase", V(w, h * 0.35, d), turn * C(0, -h * 0.32, 0), Color3.fromRGB(70, 78, 74), METAL)
	k.egg("TerminalBezel", V(w * 0.72, h * 0.6, 0.3), turn * C(0, h * 0.1, d * 0.46), BRASS, METAL)
	k.egg("TerminalScreen", V(w * 0.6, h * 0.48, 0.34), turn * C(0, h * 0.1, d * 0.48), Color3.fromRGB(120, 210, 160), NEON)
	for i = 0, 7 do
		k.rod("TerminalKey", 0.12, 0.2, turn * C(-w * 0.35 + i * w * 0.1, -h * 0.2, d * 0.52) * OUT, IVORY, SMOOTH)
	end
end
forms.terminal_office = function(k, spec)
	terminal(k, spec, CFrame.identity)
	return true
end
forms.terminal_203 = function(k, spec)
	terminal(k, spec, CFrame.Angles(0, math.rad(-90), 0))
	return true
end

function ObjectDressing.apply(p: Part, spec: Hotel.ObjectSpec)
	local k = kit(p)
	local hidden = false
	if spec.kind == "door" then
		door(k, spec)
	elseif spec.light then
		-- The part itself becomes the glowing shade's core; pole and base hang beneath it
		k.rod("LampPole", 4.6, 0.22, C(0, -0.6, 0) * UP, BRASS, METAL)
		k.rod("LampFoot", 0.3, 1.8, C(0, -2.85, 0) * UP, BRASS, METAL)
		for i = 0, 2 do
			k.rod("Shade", 0.5, 1.6 + i * 0.5, C(0, 2.6 - i * 0.5, 0) * UP, GLOW, NEON)
			k.rod("ShadeTrim", 0.08, 1.7 + i * 0.5, C(0, 2.34 - i * 0.5, 0) * UP, BRASS, METAL)
		end
		hidden = true
	elseif spec.kind == "wardrobe" then
		if spec.id == "cloakroom" then
			k.rod("StandPole", 7.4, 0.35, C(0, -0.2, 0) * UP, BRASS, METAL)
			k.rod("StandFoot", 0.4, 2.4, C(0, -3.7, 0) * UP, INK, METAL)
			k.egg("StandFinial", V(0.7, 0.9, 0.7), C(0, 3.7, 0), BRASS, METAL)
			k.rod("StandArm", 3, 0.2, C(0, 2.7, 0) * OUT, BRASS, METAL)
			coat(k, C(-0.1, 0.9, 1.2), garment(spec.garment))
			coat(k, C(-0.1, 0.9, -1.2), garment("bottle green"))
			hidden = true
		elseif spec.id == "wardrobe_theatre" then
			k.rod("RailBar", 6, 0.22, C(0, 3.5, 0), BRASS, METAL)
			for _, x in { -3, 3 } do
				k.rod("RailPost", 7.4, 0.24, C(x, -0.2, 0) * UP, BRASS, METAL)
				k.box("RailFoot", V(0.3, 0.3, 2.4), C(x, -3.75, 0), INK, METAL)
			end
			for i, tone in { "burgundy", spec.garment or "navy", "turquoise", "copper", "ivory" } do
				coat(k, C((i - 3) * 1.05, 1.6, 0), garment(tone))
			end
			hidden = true
		else
			for _, x in { -1.45, 1.45 } do
				k.box("WardrobeDoor", V(2.7, 7.6, 0.14), C(x, 0, 1.24), Color3.fromRGB(110, 70, 46), WOOD)
				k.egg("WardrobeInlay", V(1.7, 6, 0.14), C(x, 0.2, 1.28), Color3.fromRGB(66, 40, 28), WOOD)
				k.rod("WardrobePull", 1.4, 0.18, C(x * 0.16, 0, 1.45) * UP, BRASS, METAL)
			end
			for i = 0, 2 do
				k.box("WardrobeCrown", V(6.4 - i * 1.6, 0.35, 2.6), C(0, 4.65 + i * 0.35, 0), if i == 1 then BRASS else WALNUT, if i == 1 then METAL else WOOD)
			end
		end
	elseif spec.kind == "elevator" then
		k.box("LiftPlate", V(0.1, 2.2, 1.4), C(-0.2, 0, 0), INK, METAL)
		for _, y in { -0.45, 0.45 } do
			k.rod("LiftButton", 0.2, 0.5, C(-0.3, y, 0), GLOW, NEON)
		end
	elseif forms[spec.id] then
		hidden = forms[spec.id](k, spec)
	elseif spec.kind == "container" then
		trunk(k, spec)
	end
	if hidden then
		p.Transparency = 1
	end
end

return ObjectDressing
