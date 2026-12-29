--!strict
-- Bodies for all five life forms: Roblox's rig drives movement, and a tailored figure is sculpted over it.
-- Players and NPCs go through exactly the same code, so nobody can be told apart by construction.
local Players = game:GetService("Players")
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local HotelBuilder = require("./HotelBuilder")

local CharacterFactory = {}

local ANIMATIONS = { idle = "rbxassetid://507766388", walk = "rbxassetid://507777826" }
local BLACK = Color3.fromRGB(34, 30, 34)
local BRASS = Color3.fromRGB(200, 160, 84)

local function colour(c: Catalog.Colour): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

function CharacterFactory.description(look: Catalog.Look, skin: number): HumanoidDescription
	local species = Catalog.SPECIES[look.species]
	local flesh, coat = colour(species.skins[skin]), colour(Catalog.GARMENTS[look.garment])
	local d = Instance.new("HumanoidDescription")
	d.HeadColor = flesh
	d.TorsoColor = coat
	d.LeftArmColor = coat
	d.RightArmColor = coat
	d.LeftLegColor = BLACK
	d.RightLegColor = BLACK
	d.HeightScale = species.height
	d.WidthScale = species.width
	d.DepthScale = species.width
	d.HeadScale = 1
	d.ProportionScale = 0
	d.BodyTypeScale = 0
	return d
end

local SMOOTH, CLOTH, METAL = Enum.Material.SmoothPlastic, Enum.Material.Fabric, Enum.Material.Metal
local IVORY, INK = Color3.fromRGB(238, 230, 212), Color3.fromRGB(14, 12, 18)
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- Roblox cylinders lie along X
local FACING = CFrame.Angles(0, math.rad(90), 0)

-- Every sculpted piece is authored against the standard R15 limb sizes, then scaled to the real limb.
local REFERENCE: { [string]: Vector3 } = {
	Head = Vector3.new(1.2, 1.2, 1.2),
	UpperTorso = Vector3.new(2, 1.6, 1),
	LowerTorso = Vector3.new(2, 0.4, 1),
	UpperArm = Vector3.new(1, 1.17, 1),
	LowerArm = Vector3.new(1, 1.05, 1),
	Hand = Vector3.new(1, 0.3, 1),
	UpperLeg = Vector3.new(1, 1.22, 1),
	LowerLeg = Vector3.new(1, 1.19, 1),
	Foot = Vector3.new(1, 0.3, 1),
}

type Sculptor = {
	egg: (name: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material) -> Part,
	rod: (name: string, length: number, diameter: number, at: CFrame, color: Color3, material: Enum.Material) -> Part,
	slab: (name: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material) -> Part,
	side: number,
}

local function sculptor(folder: Folder, model: Model, limb: string): Sculptor
	local to = model:FindFirstChild(limb) :: BasePart
	local side = if string.find(limb, "^Left") then -1 elseif string.find(limb, "^Right") then 1 else 0
	local k = to.Size / REFERENCE[(string.gsub(string.gsub(limb, "^Left", ""), "^Right", ""))]
	if limb == "Head" then
		k = Vector3.one * k.Y -- heads keep their proportions
	end
	local function piece(name: string, size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * k
		p.Color = color
		p.Material = material
		p.Massless = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CFrame = to.CFrame * (CFrame.new(at.Position * k) * at.Rotation)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = to
		weld.Part1 = p
		weld.Parent = p
		p.Parent = folder
		return p
	end
	return {
		side = side,
		slab = piece,
		egg = function(name, size, at, color, material)
			local p = piece(name, size, at, color, material)
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
			return p
		end,
		rod = function(name, length, diameter, at, color, material)
			local p = piece(name, Vector3.new(length, diameter, diameter), at, color, material)
			local wide = diameter * math.min(k.X, k.Z)
			p.Size = Vector3.new(length * k.Y, wide, wide)
			p.Shape = Enum.PartType.Cylinder
			return p
		end,
	}
end

local V, C = Vector3.new, CFrame.new
local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

local function headwear(s: Sculptor, kind: string)
	if kind == "fedora" then
		local felt = Color3.fromRGB(52, 44, 48)
		s.egg("Brim", V(1.75, 0.16, 1.95), C(0, 0.44, -0.04) * turn(-5, 0, 0), felt, CLOTH)
		s.rod("Band", 0.2, 1.08, C(0, 0.55, 0) * UPRIGHT, Color3.fromRGB(128, 34, 50), CLOTH)
		s.rod("Crown", 0.42, 1.04, C(0, 0.72, 0) * UPRIGHT, felt, CLOTH)
		s.egg("CrownTop", V(1.03, 0.42, 1.03), C(0, 0.92, 0) * turn(-6, 0, 0), felt, CLOTH)
		s.egg("Crease", V(0.2, 0.1, 0.84), C(0, 1.1, -0.02) * turn(-6, 0, 0), INK, CLOTH)
	elseif kind == "bowler" then
		local felt = Color3.fromRGB(64, 44, 36)
		s.egg("Brim", V(1.5, 0.15, 1.65), C(0, 0.45, 0), felt, CLOTH)
		s.rod("Band", 0.16, 1.1, C(0, 0.53, 0) * UPRIGHT, INK, CLOTH)
		s.egg("Crown", V(1.08, 1.05, 1.12), C(0, 0.58, 0), felt, CLOTH)
	elseif kind == "pillbox hat" then
		local felt = Color3.fromRGB(46, 146, 146)
		local tilt = C(0.06, 0.62, 0.04) * turn(-6, 0, -7)
		s.rod("Trim", 0.08, 0.98, tilt * C(0, -0.14, 0) * UPRIGHT, BRASS, METAL)
		s.rod("Crown", 0.3, 0.94, tilt * UPRIGHT, felt, CLOTH)
		s.egg("CrownTop", V(0.94, 0.16, 0.94), tilt * C(0, 0.15, 0), felt, CLOTH)
		s.egg("Plume", V(0.1, 0.8, 0.26), tilt * C(0.42, 0.34, 0.12) * turn(28, 0, -14), IVORY, CLOTH)
	elseif kind == "flat cap" then
		local tweed = Color3.fromRGB(120, 104, 80)
		s.egg("Cap", V(1.24, 0.46, 1.4), C(0, 0.52, 0) * turn(-8, 0, 0), tweed, CLOTH)
		s.egg("Peak", V(0.94, 0.12, 0.62), C(0, 0.42, -0.6) * turn(-14, 0, 0), tweed:Lerp(INK, 0.25), CLOTH)
		s.egg("Stud", V(0.16, 0.1, 0.16), C(0, 0.76, 0.02), tweed:Lerp(INK, 0.25), CLOTH)
	end
end

local function eye(s: Sculptor, x: number, y: number, z: number, size: number, iris: Color3)
	s.egg("Eye", V(size, size * 0.72, size * 0.6), C(x, y, z), Color3.fromRGB(244, 238, 226), SMOOTH)
	s.egg("Iris", V(size * 0.5, size * 0.56, size * 0.3), C(x, y, z - size * 0.2), iris, SMOOTH)
	s.egg("Pupil", V(size * 0.26, size * 0.3, size * 0.2), C(x, y, z - size * 0.29), INK, SMOOTH)
end

local function face(s: Sculptor, species: string, flesh: Color3, bare: boolean)
	local shade = flesh:Lerp(INK, 0.28)
	if species == "Human" then
		local hair = Color3.fromRGB(58, 36, 28)
		s.egg("Skull", V(1.02, 1.14, 1.08), C(0, 0.08, 0.02), flesh, SMOOTH)
		s.egg("Jaw", V(0.78, 0.66, 0.86), C(0, -0.28, -0.08), flesh, SMOOTH)
		s.egg("Nose", V(0.17, 0.34, 0.26), C(0, -0.05, -0.54) * turn(-14, 0, 0), flesh, SMOOTH)
		s.egg("Mouth", V(0.34, 0.075, 0.1), C(0, -0.32, -0.475), Color3.fromRGB(142, 58, 56), SMOOTH)
		s.egg("Hair", V(1.1, 0.98, 1.06), C(0, 0.2, 0.12), hair, CLOTH)
		if bare then
			s.egg("Quiff", V(0.98, 0.36, 0.66), C(0.06, 0.56, -0.2) * turn(14, 0, -7), hair, CLOTH)
		end
		for _, x in { -1, 1 } do
			eye(s, x * 0.21, 0.08, -0.46, 0.2, Color3.fromRGB(70, 92, 96))
			s.egg("Brow", V(0.27, 0.06, 0.1), C(x * 0.22, 0.225, -0.5) * turn(0, 0, x * 7), hair, CLOTH)
			s.egg("Ear", V(0.13, 0.28, 0.2), C(x * 0.5, 0, 0.02), flesh, SMOOTH)
			s.egg("Cheek", V(0.34, 0.26, 0.2), C(x * 0.24, -0.12, -0.345), flesh, SMOOTH)
		end
	elseif species == "Velari" then
		-- A long porcelain mask, swept fins and slanted eyes like cut gems
		local fin = flesh:Lerp(Color3.fromRGB(236, 206, 170), 0.45)
		s.egg("Skull", V(0.88, 1.36, 1.14), C(0, 0.14, 0.06), flesh, SMOOTH)
		s.egg("Jaw", V(0.54, 0.76, 0.66), C(0, -0.3, -0.14), flesh, SMOOTH)
		s.egg("Bridge", V(0.12, 0.62, 0.16), C(0, 0.12, -0.5), fin, SMOOTH)
		s.egg("Mouth", V(0.2, 0.05, 0.08), C(0, -0.42, -0.44), shade, SMOOTH)
		for _, x in { -1, 1 } do
			s.egg("Socket", V(0.36, 0.24, 0.14), C(x * 0.23, 0.06, -0.44) * turn(0, x * -18, x * 24), shade, SMOOTH)
			s.egg("Eye", V(0.3, 0.17, 0.14), C(x * 0.23, 0.06, -0.49) * turn(0, x * -18, x * 24), Color3.fromRGB(246, 196, 92), Enum.Material.Glass)
			s.egg("Pupil", V(0.05, 0.15, 0.06), C(x * 0.23, 0.06, -0.55), INK, SMOOTH)
			for i = 0, 4 do -- a crest of folded fans
				local lean = 12 + i * 27
				local long = 1.02 - i * 0.13
				local a = math.rad(lean)
				local at = C(x * (0.22 + math.sin(a) * long * 0.42), 0.32 + math.cos(a) * long * 0.46, 0.24) * turn(14, 0, x * -lean)
				local blade = s.egg("Fin", V(0.32, long, 0.07), at, fin, Enum.Material.Glass)
				blade.Transparency = 0.12
				s.egg("FinRib", V(0.05, long * 1.04, 0.1), at, flesh, SMOOTH)
			end
		end
	elseif species == "Brundt" then
		-- Quarry-cut: brow, jaw and tusks
		s.egg("Skull", V(1.14, 1.0, 1.1), C(0, 0.12, 0.04), flesh, SMOOTH)
		s.egg("Jaw", V(1.2, 0.74, 1.02), C(0, -0.3, -0.12), flesh, SMOOTH)
		s.egg("Brow", V(1.02, 0.26, 0.42), C(0, 0.24, -0.4), shade, SMOOTH)
		s.egg("Nose", V(0.4, 0.26, 0.28), C(0, -0.04, -0.54), shade, SMOOTH)
		s.egg("Mouth", V(0.66, 0.08, 0.12), C(0, -0.32, -0.6), INK, SMOOTH)
		for i = -1, 1 do
			s.egg("Ridge", V(0.2, 0.2, 0.86), C(i * 0.3, 0.56 - math.abs(i) * 0.07, 0.02), shade, SMOOTH)
		end
		for _, x in { -1, 1 } do
			eye(s, x * 0.25, 0.09, -0.47, 0.17, Color3.fromRGB(196, 120, 40))
			s.egg("Tusk", V(0.15, 0.46, 0.17), C(x * 0.34, -0.24, -0.58) * turn(12, 0, x * -10), IVORY, SMOOTH)
			s.egg("TuskCap", V(0.18, 0.13, 0.2), C(x * 0.31, -0.4, -0.55), BRASS, METAL)
			s.egg("Ear", V(0.24, 0.24, 0.16), C(x * 0.58, 0.06, 0.04), shade, SMOOTH)
		end
	elseif species == "Okko" then
		-- A smooth wide skull, tired plum eyes, and banded sensory lobes that curl like a violin's scroll
		local band = flesh:Lerp(Color3.fromRGB(150, 70, 24), 0.55)
		s.egg("Skull", V(1.3, 1.12, 1.14), C(0, 0.08, 0), flesh, SMOOTH)
		s.egg("Jaw", V(0.98, 0.62, 0.9), C(0, -0.26, -0.12), flesh, SMOOTH)
		s.egg("Mouth", V(0.52, 0.05, 0.12), C(0.02, -0.33, -0.535) * turn(0, 0, 5), shade:Lerp(INK, 0.3), SMOOTH)
		for _, x in { -1, 1 } do
			s.egg("Nostril", V(0.035, 0.08, 0.05), C(x * 0.055, -0.11, -0.565) * turn(0, 0, x * -14), INK, SMOOTH)
			s.egg("Eye", V(0.4, 0.34, 0.26), C(x * 0.3, 0.12, -0.44) * turn(0, x * -20, 0), IVORY, SMOOTH)
			s.egg("Iris", V(0.27, 0.3, 0.16), C(x * 0.29, 0.1, -0.52) * turn(0, x * -20, 0), Color3.fromRGB(62, 26, 52), Enum.Material.Glass)
			s.egg("Glint", V(0.07, 0.08, 0.05), C(x * 0.29 + 0.06, 0.16, -0.6), Color3.new(1, 1, 1), SMOOTH)
			s.egg("Lid", V(0.46, 0.24, 0.32), C(x * 0.3, 0.25, -0.43) * turn(12, x * -20, x * -7), shade, SMOOTH)
			s.egg("EyeBag", V(0.4, 0.13, 0.22), C(x * 0.3, -0.04, -0.43) * turn(0, x * -20, 0), shade, SMOOTH)
			-- The lobe: thick at the temple, tightening into a curl beside the jaw
			for i = 0, 11 do
				local a = math.rad(110 - i * 38)
				local reach = 0.36 - i * 0.026
				local wide = 0.44 - i * 0.024
				local at = C(x * (0.7 + math.cos(a) * reach), -0.14 + math.sin(a) * reach * 1.25, 0.06)
				s.egg("Lobe", V(wide, wide, wide * 1.1), at, if i % 2 == 0 then flesh else band, SMOOTH)
			end
		end
	else
		-- Locked direction: a sculpted steel face, never a screen
		local dark = flesh:Lerp(INK, 0.55)
		s.egg("Skull", V(1.0, 1.2, 1.1), C(0, 0.1, 0.02), flesh, METAL)
		s.egg("FacePlate", V(0.8, 1.02, 0.5), C(0, -0.03, -0.36), flesh:Lerp(IVORY, 0.25), METAL)
		s.egg("Jaw", V(0.68, 0.4, 0.7), C(0, -0.42, -0.14), dark, METAL)
		s.egg("Nose", V(0.1, 0.46, 0.18), C(0, 0.06, -0.59), flesh, METAL)
		s.egg("BrowPlate", V(0.8, 0.13, 0.24), C(0, 0.24, -0.5), dark, METAL)
		if bare then
			s.egg("Crest", V(0.2, 0.5, 1.2), C(0, 0.5, 0.06), flesh, METAL)
			for _, x in { -1, 1 } do
				s.egg("CrestWing", V(0.12, 0.42, 0.9), C(x * 0.27, 0.46, 0.16) * turn(-14, 0, x * -16), flesh, METAL)
				s.egg("CrestLine", V(0.05, 0.4, 0.92), C(x * 0.14, 0.5, 0.1) * turn(-8, 0, x * -8), dark, METAL)
			end
		end
		for _, x in { -1, 1 } do
			s.egg("Socket", V(0.27, 0.2, 0.16), C(x * 0.2, 0.09, -0.555), INK, METAL)
			s.egg("Lens", V(0.15, 0.12, 0.1), C(x * 0.2, 0.09, -0.61), Color3.fromRGB(255, 176, 74), Enum.Material.Neon)
			s.rod("Audial", 0.16, 0.42, C(x * 0.52, 0.06, 0.04), BRASS, METAL)
			s.rod("AudialCore", 0.2, 0.22, C(x * 0.53, 0.06, 0.04), dark, METAL)
		end
		for i = -2, 2 do
			s.slab("Grille", V(0.045, 0.17, 0.05), C(i * 0.075, -0.29, -0.6 + math.abs(i) * 0.012), INK, METAL)
		end
	end
end

local function chestChamber(s: Sculptor)
	local steel = Color3.fromRGB(176, 182, 188)
	s.rod("ChamberRing", 0.2, 1.12, C(0, 0.12, -0.5) * FACING, steel, METAL)
	s.rod("ChamberTrim", 0.24, 0.94, C(0, 0.12, -0.5) * FACING, BRASS, METAL)
	s.rod("ChamberWell", 0.26, 0.84, C(0, 0.12, -0.5) * FACING, Color3.fromRGB(44, 6, 12), METAL)
	-- Vapour: soft overlapping volumes, with a slow emitter drifting between them
	for i, m in { { -0.14, 0.02, 0.44 }, { 0.15, 0.1, 0.4 }, { 0.02, 0.27, 0.42 }, { 0.02, -0.06, 0.34 } } do
		local wisp =
			s.egg("MistWisp", V(m[3] * 1.15, m[3] * 0.5, 0.12), C(m[1], m[2], -0.66) * turn(0, 0, i * 38), Color3.fromRGB(206 - i * 12, 28, 38), SMOOTH)
		wisp.Transparency = 0.5
	end
	local glass = s.egg("ChestChamber", V(0.86, 0.86, 0.5), C(0, 0.12, -0.62), Color3.fromRGB(255, 226, 226), Enum.Material.Glass)
	glass.Transparency = 0.8
	glass.Reflectance = 0.12
	local core = s.egg("MistCore", V(0.2, 0.2, 0.1), C(0, 0.12, -0.68), Color3.fromRGB(222, 34, 44), SMOOTH)
	core.Transparency = 0.4
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(214, 40, 44)
	glow.Range = 4
	glow.Brightness = 0.8
	glow.Parent = core
	local mist = Instance.new("ParticleEmitter")
	mist.Name = "RedMist"
	mist.Color = ColorSequence.new(Color3.fromRGB(190, 24, 34))
	mist.Size = NumberSequence.new(0.35)
	mist.Transparency = NumberSequence.new(0.55)
	mist.Lifetime = NumberRange.new(1.6, 2.4)
	mist.Speed = NumberRange.new(0.05, 0.12)
	mist.Rate = 7
	mist.LockedToPart = true
	mist.Parent = core
	for i = -1, 1, 2 do
		s.egg("Rivet", V(0.09, 0.09, 0.09), C(i * 0.35, 0.49, -0.6), steel, METAL)
		s.egg("Rivet", V(0.09, 0.09, 0.09), C(i * 0.35, -0.25, -0.6), steel, METAL)
	end
end

local function tailoring(folder: Folder, model: Model, look: Catalog.Look, flesh: Color3, coat: Color3)
	local steel = look.species == "Steelborn"
	local broad = if look.species == "Brundt" then 1.2 elseif look.species == "Velari" then 0.88 else 1
	local trim, skin = coat:Lerp(INK, 0.38), if steel then METAL else SMOOTH
	local s = sculptor(folder, model, "UpperTorso")
	s.egg("Chest", V(1.7 * broad, 1.62, 1.16), C(0, 0.1, 0), coat, CLOTH)
	s.egg("Yoke", V(2.42 * broad, 0.74, 0.92), C(0, 0.36, 0.02), coat, CLOTH)
	s.egg("Waist", V(1.4 * broad, 1.5, 1.02), C(0, -0.5, 0), coat, CLOTH)
	s.rod("Neck", 0.6, if look.species == "Brundt" then 0.74 else 0.46, C(0, 0.9, 0.02) * UPRIGHT, if steel then flesh:Lerp(INK, 0.4) else flesh, skin)
	if steel then
		for i = 0, 2 do
			s.rod("NeckRing", 0.05, 0.54, C(0, 0.8 + i * 0.1, 0.02) * UPRIGHT, flesh, METAL)
		end
		chestChamber(s)
	else
		s.egg("Shirt", V(0.66, 1.08, 0.3), C(0, 0.3, -0.45), IVORY, CLOTH)
		s.egg("Tie", V(0.19, 0.86, 0.13), C(0, 0.22, -0.59), Color3.fromRGB(96, 26, 40), CLOTH)
		s.egg("Knot", V(0.2, 0.16, 0.15), C(0, 0.62, -0.51), Color3.fromRGB(96, 26, 40), CLOTH)
		for _, x in { -1, 1 } do
			s.slab("ShirtCollar", V(0.25, 0.13, 0.06), C(x * 0.14, 0.71, -0.42) * turn(-24, 0, x * 26), IVORY, CLOTH)
		end
	end
	local spread = if steel then 0.62 else 0.34
	for _, x in { -1, 1 } do
		s.egg("Lapel", V(0.32, 1.12, 0.14), C(x * spread, 0.24, if steel then -0.46 else -0.55) * turn(0, x * -16, x * -17), trim, CLOTH)
		s.egg("CollarWing", V(0.3, 0.42, 0.62), C(x * 0.3, 0.72, 0.04) * turn(0, 0, x * -20), trim, CLOTH)
		for i = 0, 1 do
			s.egg("Button", V(0.1, 0.1, 0.07), C(x * 0.17, -0.42 - i * 0.24, -0.53 + i * 0.03), BRASS, METAL)
		end
	end
	s.egg("PocketSquare", V(0.24, 0.12, 0.07), C(0.6, 0.34, -0.46) * turn(0, -22, 8), if steel then BRASS else IVORY, CLOTH)

	local hips = sculptor(folder, model, "LowerTorso")
	hips.egg("Hips", V(1.42 * broad, 0.9, 1.06), C(0, 0, 0), coat, CLOTH)
	hips.egg("Belt", V(1.45 * broad, 0.3, 1.12), C(0, 0.16, 0), INK, CLOTH)
	hips.slab("Buckle", V(0.28, 0.2, 0.08), C(0, 0.16, -0.56), BRASS, METAL)
	-- The tails of the coat: overlapping panels from belt to knee, open at the front over the trousers
	for i = 0, 10 do
		local angle = math.rad(24 + i * 31.2)
		local out = V(math.sin(angle), 0, -math.cos(angle))
		local above, below = V(out.X * 0.67 * broad, 0.12, out.Z * 0.5), V(out.X * 0.8 * broad, -1.2, out.Z * 0.64)
		local up = (above - below).Unit
		local along = V(math.cos(angle) * 0.8 * broad, 0, math.sin(angle) * 0.64).Unit
		local size = V(0.47 * broad, (above - below).Magnitude, 0.08)
		local at = CFrame.fromMatrix((above + below) / 2, along, up, along:Cross(up).Unit)
		hips.slab("CoatTail", size, at, coat, CLOTH)
		hips.slab("CoatHem", V(size.X * 1.02, 0.09, 0.1), at * C(0, -size.Y / 2 + 0.05, 0), trim, CLOTH)
	end

	local bare = if steel then flesh elseif look.gloves then INK else flesh
	for _, name in { "Left", "Right" } do
		local arm = sculptor(folder, model, `{name}UpperArm`)
		local x = arm.side
		local inward = -0.4 * x
		local bulk = if look.species == "Brundt" then 1.22 else 1
		arm.egg("Shoulder", V(0.56 * bulk, 0.62 * bulk, 0.62 * bulk), C(inward, 0.2, 0), coat, CLOTH)
		arm.rod("Sleeve", 0.98, 0.52 * bulk, C(inward, -0.12, 0) * UPRIGHT, coat, CLOTH)
		local fore = sculptor(folder, model, `{name}LowerArm`)
		fore.egg("Elbow", V(0.52 * bulk, 0.56, 0.52 * bulk), C(inward, 0.48, 0), coat, CLOTH)
		fore.rod("Sleeve", 0.94, 0.46 * bulk, C(inward, 0.04, 0) * UPRIGHT, coat, CLOTH)
		fore.rod("Cuff", 0.24, 0.55 * bulk, C(inward, -0.34, 0) * UPRIGHT, trim, CLOTH)
		fore.rod("CuffTrim", 0.05, 0.57 * bulk, C(inward, -0.22, 0) * UPRIGHT, BRASS, METAL)
		local hand = sculptor(folder, model, `{name}Hand`)
		local gloved = look.gloves
		local tone, finish = if gloved then INK else bare, if gloved then CLOTH else skin
		hand.egg("Palm", V(0.34, 0.5, 0.44), C(inward, -0.02, 0), tone, finish)
		hand.egg("Fingers", V(0.27, 0.42, 0.36), C(inward - x * 0.03, -0.24, -0.03), tone, finish)
		hand.egg("Thumb", V(0.15, 0.32, 0.16), C(inward - x * 0.08, -0.06, -0.22) * turn(24, 0, 0), tone, finish)

		local wool, leather = Color3.fromRGB(46, 42, 50), Color3.fromRGB(84, 50, 34)
		local thigh = sculptor(folder, model, `{name}UpperLeg`)
		local tuck = -0.12 * x
		thigh.rod("Trouser", 1.2, 0.64, C(tuck, 0, 0) * UPRIGHT, wool, CLOTH)
		local shin = sculptor(folder, model, `{name}LowerLeg`)
		shin.egg("Knee", V(0.68, 0.7, 0.68), C(tuck, 0.56, 0), wool, CLOTH)
		shin.rod("Trouser", 1.2, 0.6, C(tuck, 0, 0) * UPRIGHT, wool, CLOTH)
		shin.rod("TurnUp", 0.16, 0.68, C(tuck, -0.5, 0) * UPRIGHT, wool:Lerp(INK, 0.4), CLOTH)
		local foot = sculptor(folder, model, `{name}Foot`)
		foot.egg("Shoe", V(0.62, 0.52, 1.0), C(tuck, 0.02, -0.12), leather, SMOOTH)
		foot.egg("ToeCap", V(0.54, 0.34, 0.54), C(tuck, -0.03, -0.46), leather:Lerp(INK, 0.35), SMOOTH)
		foot.slab("Sole", V(0.46, 0.07, 1.0), C(tuck, -0.115, -0.16), INK, SMOOTH)
		foot.slab("Heel", V(0.44, 0.12, 0.3), C(tuck, -0.09, 0.24), INK, SMOOTH)
	end
end

-- (Re)applies everything visible about a guest. Safe to call again after a coat change.
function CharacterFactory.dress(model: Model, look: Catalog.Look, skin: number)
	local old = model:FindFirstChild("Wardrobe")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "Wardrobe"
	folder.Parent = model
	-- The stock limbs only drive movement and collision; the sculpted figure is what people see.
	for _, instance in model:GetChildren() do
		if instance:IsA("BasePart") then
			(instance :: BasePart).Transparency = 1
			for _, mark in instance:GetChildren() do
				if mark:IsA("Decal") then
					(mark :: Decal).Transparency = 1
				end
			end
		end
	end
	local flesh, coat = colour(Catalog.SPECIES[look.species].skins[skin]), colour(Catalog.GARMENTS[look.garment])
	tailoring(folder, model, look, flesh, coat)
	local head = sculptor(folder, model, "Head")
	face(head, look.species, flesh, look.headwear == "no hat")
	headwear(head, look.headwear)
end

-- Shared finishing for a freshly created body, whoever is going to drive it.
function CharacterFactory.finish(model: Model, id: string, look: Catalog.Look, skin: number, folder: Instance)
	model.Name = "Guest"
	model:SetAttribute("GuestId", id)
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.DisplayName = " "
	humanoid.BreakJointsOnDeath = false
	CharacterFactory.dress(model, look, skin)
	local root = model:FindFirstChild("HumanoidRootPart") :: BasePart
	HotelBuilder.prompt(root, "Speak", "Ask what they saw", "Guest", Enum.KeyCode.E, Enum.KeyCode.ButtonX, 0)
	HotelBuilder.prompt(root, "Study", "Study", "Guest", Enum.KeyCode.F, Enum.KeyCode.ButtonY, 72).HoldDuration = 1
	model.Parent = folder
end

function CharacterFactory.npc(look: Catalog.Look, skin: number): Model
	return Players:CreateHumanoidModelFromDescriptionAsync(CharacterFactory.description(look, skin), Enum.HumanoidRigType.R15)
end

-- NPCs have no Animate script of their own, so the server plays the same default clips for them.
function CharacterFactory.animator(model: Model): (speed: number) -> ()
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		local created = Instance.new("Animator")
		created.Parent = humanoid
		animator = created
	end
	local tracks: { [string]: AnimationTrack } = {}
	for name, id in ANIMATIONS :: { [string]: string } do
		local animation = Instance.new("Animation")
		animation.AnimationId = id
		tracks[name] = (animator :: Animator):LoadAnimation(animation)
		tracks[name].Looped = true
	end
	local current = ""
	return function(speed: number)
		local wanted = if speed > 0.5 then "walk" else "idle"
		if wanted ~= current then
			if tracks[current] then
				tracks[current]:Stop(0.2)
			end
			tracks[wanted]:Play(0.2)
			current = wanted
		end
		if wanted == "walk" then
			tracks.walk:AdjustSpeed(speed / 12)
		end
	end
end

return CharacterFactory
