--!strict
-- The look of the Halcyon Meridian: Streamline Moderne outside, theatrical Art Deco inside.
-- Pure data like Hotel.luau. Nothing here collides unless it says so, so the decoration can change
-- freely without touching routes, evidence or line of sight.

export type Extra = {
	transparency: number?,
	collide: boolean?,
	proxy: boolean?, -- solid but unseen: the simple body behind a detailed piece of furniture
	shape: string?, -- Block | Ball | Egg | Rod (cylinder along X) | Wedge
	rx: number?,
	ry: number?,
	rz: number?,
	text: string?,
}
type Colour = { number }
type Add = (string, number, number, number, number, number, number, Colour, string, Extra?) -> ()
type Rug = { floor: number, x0: number, x1: number, z0: number, z1: number, color: Colour }

local IVORY, CREAM = { 226, 214, 188 }, { 244, 234, 210 }
local BURGUNDY, COPPER, TEAL = { 112, 30, 44 }, { 176, 104, 64 }, { 40, 110, 112 }
local WALNUT, DARK, BRASS = { 88, 56, 38 }, { 44, 28, 24 }, { 200, 160, 84 }
local NAVY, STEEL, INK = { 40, 52, 88 }, { 160, 166, 172 }, { 20, 20, 26 }
local VERDIGRIS = { 74, 140, 122 }
local GLOW, LEAF, STONE = { 255, 214, 146 }, { 46, 92, 58 }, { 150, 144, 134 }

local Decor = {}

function Decor.shade(c: Colour, k: number): Colour
	return { math.floor(c[1] * k), math.floor(c[2] * k), math.floor(c[3] * k) }
end

function Decor.build(add: Add, rugs: { Rug })
	-- A frame places pieces relative to a spot and a heading (degrees), like setting down furniture.
	type Frame = {
		box: (string, number, number, number, number, number, number, Colour, string, Extra?) -> (),
		egg: (string, number, number, number, number, number, number, Colour, string, Extra?) -> (),
		post: (string, number, number, number, number, number, Colour, string, number?) -> (),
		roll: (string, number, number, number, number, number, Colour, string) -> (),
		drum: (string, number, number, number, number, number, Colour, string) -> (),
	}
	local function frame(ox: number, oy: number, oz: number, yaw: number): Frame
		local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
		local function put(name: string, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: Colour, material: string, extra: Extra?)
			local e: Extra = table.clone((extra or {}) :: any)
			e.ry = (e.ry or 0) + yaw
			e.collide = e.collide or false
			add(name, ox + x * c + z * s, oy + y, oz - x * s + z * c, sx, sy, sz, color, material, e)
		end
		return {
			box = put,
			egg = function(name, x, y, z, sx, sy, sz, color, material, extra)
				local e: Extra = table.clone((extra or {}) :: any)
				e.shape = "Egg"
				put(name, x, y, z, sx, sy, sz, color, material, e)
			end,
			-- post: upright cylinder; roll: along local X; drum: along local Z
			post = function(name, x, y, z, height, wide, color, material, transparency)
				put(name, x, y, z, height, wide, wide, color, material, { shape = "Rod", rz = 90, transparency = transparency })
			end,
			roll = function(name, x, y, z, length, wide, color, material)
				put(name, x, y, z, length, wide, wide, color, material, { shape = "Rod" })
			end,
			drum = function(name, x, y, z, length, wide, color, material)
				put(name, x, y, z, length, wide, wide, color, material, { shape = "Rod", ry = 90 })
			end,
		}
	end
	local world = frame(0, 0, 0, 0)

	local function column(x: number, z: number, y: number, height: number, wide: number)
		local f = frame(x, y, z, 0)
		f.post("ColumnShaft", 0, height / 2, 0, height, wide, IVORY, "Marble")
		for i = 0, 11 do
			local a = math.rad(i * 30)
			f.post("ColumnFlute", math.cos(a) * wide * 0.46, height / 2, math.sin(a) * wide * 0.46, height, wide * 0.17, CREAM, "Marble")
		end
		f.post("ColumnBase", 0, 0.35, 0, 0.7, wide * 1.35, INK, "Marble")
		f.post("ColumnBase", 0, 0.85, 0, 0.3, wide * 1.22, BRASS, "Metal")
		for i = 0, 2 do
			f.post(
				"ColumnCapital",
				0,
				height - 0.25 - i * 0.55,
				0,
				0.5,
				wide * (1.65 - i * 0.18),
				if i == 1 then BRASS else CREAM,
				if i == 1 then "Metal" else "Marble"
			)
		end
	end

	local function sofa(x: number, z: number, y: number, yaw: number, width: number, color: Colour)
		local f = frame(x, y, z, yaw)
		local deep = Decor.shade(color, 0.72)
		f.box("SofaPlinth", 0, 0.25, 0, width - 0.4, 0.4, 3.2, DARK, "Wood")
		f.box("SofaBase", 0, 0.9, 0.1, width - 0.6, 1, 3.4, deep, "Fabric")
		local seats = math.max(2, math.floor(width / 2.7))
		local each = (width - 1.6) / seats
		for i = 1, seats do
			local at = -(width - 1.6) / 2 + (i - 0.5) * each
			f.egg("SofaCushion", at, 1.5, 0.35, each * 1.08, 0.95, 3.1, color, "Fabric")
			f.egg("SofaBack", at, 2.7, -1.15, each * 1.12, 2.6, 1.2, color, "Fabric")
		end
		f.box("SofaBackPanel", 0, 2, -1.6, width - 0.6, 2.8, 0.5, deep, "Fabric")
		for _, side in { -1, 1 } do
			f.drum("SofaArm", side * (width / 2 - 0.45), 2, 0.1, 3.4, 1.15, color, "Fabric")
			f.box("SofaArmBody", side * (width / 2 - 0.45), 1.15, 0.1, 0.8, 1.7, 3.3, deep, "Fabric")
			f.drum("SofaMedallion", side * (width / 2 - 0.45), 2, 1.84, 0.1, 0.6, BRASS, "Metal")
		end
	end

	local function palm(x: number, z: number, y: number, tall: number)
		local f = frame(x, y, z, x * 13)
		f.post("PlantPot", 0, 0.9, 0, 1.8, 1.9, COPPER, "Metal")
		f.post("PlantPotRim", 0, 1.8, 0, 0.25, 2.2, BRASS, "Metal")
		f.post("PlantStem", 0, tall / 2 + 0.8, 0, tall, 0.28, WALNUT, "Wood")
		for i = 0, 8 do
			local a = i * 40
			local out = 1.25 + (i % 3) * 0.12
			local r = math.rad(a)
			f.egg(
				"Frond",
				math.sin(r) * out,
				tall + 1.1 + (i % 3) * 0.45,
				math.cos(r) * out,
				0.75,
				0.14,
				3.1,
				Decor.shade(LEAF, 0.85 + (i % 3) * 0.2),
				"Fabric",
				{ rx = 26 + (i % 3) * -14, ry = a }
			)
		end
	end

	-- A fan of brass rays on a wall: the hotel's emblem
	local function sunburst(x: number, y: number, z: number, yaw: number, size: number)
		local f = frame(x, y, z, yaw)
		for i = 0, 8 do
			local a = math.rad(-80 + i * 20)
			local long = size * (if i % 2 == 0 then 1 else 0.78)
			f.box("SunRay", math.sin(a) * long * 0.62, math.cos(a) * long * 0.62, 0, size * 0.09, long * 0.75, 0.16, BRASS, "Metal", { rz = -math.deg(a) })
		end
		f.drum("SunDisc", 0, 0, 0.05, 0.3, size * 0.55, BRASS, "Metal")
		f.drum("SunCore", 0, 0, 0.12, 0.3, size * 0.4, GLOW, "Neon")
	end

	-----------------------------------------------------------------------------------------
	-- Exterior
	-----------------------------------------------------------------------------------------
	for _, x in { -60, 60 } do
		for _, z in { -40, 40 } do
			world.post("CornerTurret", x, 15.5, z, 31, 6, IVORY, "Concrete")
			for _, y in { 12.4, 13.2, 14, 28.4, 29.2 } do
				world.post("SpeedLine", x, y, z, 0.3, 6.5, BRASS, "Metal")
			end
			world.post("TurretCap", x, 32.2, z, 1.2, 7.4, NAVY, "Metal")
			world.egg("TurretDome", x, 32.8, z, 6.4, 6, 6.4, VERDIGRIS, "Metal")
			for i = 0, 3 do -- raised copper seams
				world.egg("DomeRib", x, 32.8, z, 0.3, 6.25, 6.6, COPPER, "Metal", { ry = i * 45 })
			end
			world.post("TurretFinial", x, 37, z, 3.6, 0.3, BRASS, "Metal")
		end
	end
	for _, y in { 12.4, 13.2, 14, 28.4, 29.2 } do
		for _, side in { -1, 1 } do
			world.box("SpeedLine", side * 34.5, y, 40.65, 45, 0.3, 0.4, BRASS, "Metal")
			world.box("SpeedLine", 0, y, -40.65, 114, 0.3, 0.4, BRASS, "Metal")
			world.box("SpeedLine", side * 60.65, y, 0, 0.4, 0.3, 74, BRASS, "Metal")
		end
	end
	-- The frontispiece: stepped fins climbing from the canopy to the tower
	for i, fin in { { 0, 56, 3.2 }, { 2.6, 50, 1.6 }, { 4.2, 45, 1.4 }, { 11.8, 38, 1.4 } } do
		for _, side in if fin[1] == 0 then { 1 } else { -1, 1 } do
			local z = if i == 4 then 41.2 else 42.6 - i * 0.35
			world.box("Fin", side * fin[1], (15.5 + fin[2]) / 2, z, fin[3], fin[2] - 15.5, 2.4, CREAM, "Concrete")
			world.box("FinCap", side * fin[1], fin[2] + 0.3, z, fin[3] + 0.4, 0.6, 2.8, BRASS, "Metal")
			world.box("FinLight", side * fin[1], (17 + fin[2]) / 2, z + 1.24, 0.35, fin[2] - 18, 0.1, GLOW, "Neon")
		end
	end
	for i = 0, 8 do
		local x = -10 + i * 2.5
		world.box("TowerRib", x, 45, 15.3, 0.7, 15, 0.9, CREAM, "Concrete")
		if i > 0 then
			world.box("TowerWindow", x - 1.25, 45, 15.06, 0.9, 12.5, 0.2, GLOW, "Neon")
		end
		for _, side in { -1, 1 } do
			world.box("TowerRib", side * 13.2, 45, -6 + i * 2.5, 0.9, 15, 0.7, CREAM, "Concrete")
		end
	end
	for i = 0, 3 do
		world.box(
			"TowerStep",
			0,
			54.6 + i * 1.3,
			4,
			23 - i * 5,
			1.3,
			19 - i * 4,
			if i % 2 == 0 then IVORY else COPPER,
			if i % 2 == 0 then "Concrete" else "Metal"
		)
	end
	world.egg("Meridian", 0, 64.5, 4, 9, 9, 9, COPPER, "Metal")
	world.box("MeridianRing", 0, 64.5, 4, 0.4, 13, 13, BRASS, "Metal", { shape = "Rod", rz = 66 })
	world.egg("Beacon", 0, 71, 4, 1.8, 1.8, 1.8, { 255, 120, 90 }, "Neon")
	for i = 0, 16 do -- roof parapet fins
		world.box("Parapet", -40 + i * 5, 37.9, 26.2, 1, 2.4, 1, BRASS, "Metal")
	end

	-- Canopy: three tiers, a rounded prow, running bulbs and the name in lights
	for i = 0, 2 do
		local w, y = 27 - i * 3, 13.2 + i * 0.75
		world.box("CanopyTier", 0, y, 47 - i * 0.5, w, 0.7, 15.4 - i, if i == 1 then BURGUNDY else CREAM, if i == 1 then "Metal" else "Concrete")
		world.box("CanopyTrim", 0, y + 0.36, 47 - i * 0.5, w + 0.3, 0.12, 15.7 - i, BRASS, "Metal")
	end
	for i = 0, 17 do
		world.egg("CanopyBulb", -12.75 + i * 1.5, 13.2, 54.85, 0.5, 0.5, 0.5, GLOW, "Neon")
	end
	for i = 0, 8 do
		for _, side in { -1, 1 } do
			world.egg("CanopyBulb", side * 13.6, 13.2, 41.5 + i * 1.5, 0.5, 0.5, 0.5, GLOW, "Neon")
		end
	end
	world.box("NameBoard", 0, 16.9, 53, 26, 2.7, 0.6, INK, "Metal")
	world.box("NameBoardFrame", 0, 18.4, 53, 27, 0.3, 0.9, BRASS, "Metal")
	world.box("NameBoardFrame", 0, 15.5, 53, 27, 0.3, 0.9, BRASS, "Metal")
	world.box("HotelName", 0, 16.9, 53.4, 25, 2.4, 0.1, INK, "SmoothPlastic", { text = "THE HALCYON MERIDIAN" })
	for _, x in { -11, 11 } do
		column(x, 53, 0, 13, 1.9)
	end
	world.box("EntranceCarpet", 0, 0.05, 50, 8, 0.1, 20, BURGUNDY, "Fabric")
	for _, x in { -4.1, 4.1 } do
		world.box("CarpetEdge", x, 0.06, 50, 0.3, 0.12, 20, BRASS, "Metal")
	end

	-- Drive: wet black road, pale kerbs, lamps and clipped cones
	world.box("Drive", 0, 0.03, 76, 178, 0.06, 22, { 34, 36, 46 }, "Asphalt")
	for i = 0, 13 do
		world.box("DriveStud", -84 + i * 13, 0.07, 76, 4, 0.04, 0.3, BRASS, "Metal")
	end
	for _, z in { 64.6, 87.4 } do
		world.box("Kerb", 0, 0.12, z, 178, 0.24, 0.7, STONE, "Concrete")
	end
	for _, x in { -78, -52, -26, 26, 52, 78 } do
		local f = frame(x, 0, 62.5, 0)
		f.post("LampFoot", 0, 0.5, 0, 1, 1.3, INK, "Metal")
		f.post("LampPost", 0, 5, 0, 9, 0.45, INK, "Metal")
		f.post("LampCollar", 0, 9.5, 0, 0.3, 1.3, BRASS, "Metal")
		f.egg("LampGlobe", 0, 10.5, 0, 1.8, 2, 1.8, GLOW, "Neon")
		f.post("LampCrown", 0, 11.5, 0, 0.25, 1.1, BRASS, "Metal")
	end
	for _, x in { -55, -45, -35, -25, -17, 17, 25, 35, 45, 55 } do
		local f = frame(x, 0, 43.6, 0)
		f.post("TopiaryPot", 0, 0.8, 0, 1.6, 2.2, CREAM, "Concrete")
		f.egg("Topiary", 0, 2.7, 0, 2.6, 2.8, 2.6, LEAF, "Grass")
		f.egg("Topiary", 0, 4.4, 0, 1.8, 2, 1.8, LEAF, "Grass")
		f.egg("Topiary", 0, 5.7, 0, 1, 1.4, 1, LEAF, "Grass")
	end

	local function limousine(x: number, z: number, color: Colour)
		local f = frame(x, 0, z, 0)
		local dark = Decor.shade(color, 0.7)
		f.egg("CarBody", 0, 2.7, 0, 18.4, 3.5, 5.6, color, "Metal")
		f.box("CarSill", 0, 1.5, 0, 12.5, 0.8, 5.7, dark, "Metal")
		f.egg("CarHood", -5, 3, 0, 8.4, 2.7, 3.3, color, "Metal")
		f.egg("CarCabin", 2.6, 4.5, 0, 9.4, 3.9, 4.5, color, "Metal")
		f.egg("CarGlass", 2.5, 4.75, 0, 8.7, 2.2, 4.75, { 26, 32, 44 }, "Glass")
		f.box("CarPillar", 2.6, 4.9, 0, 0.4, 2.1, 4.72, color, "Metal")
		f.box("CarSpine", -5, 4.33, 0, 6, 0.12, 0.16, BRASS, "Metal")
		for _, side in { -1, 1 } do
			for _, wheel in { -5.6, 5.6 } do
				f.egg("CarFender", wheel, 2.2, side * 2.55, 6, 3.3, 1.7, color, "Metal")
				f.drum("CarTyre", wheel, 1.25, side * 2.8, 0.9, 2.5, INK, "SmoothPlastic")
				f.drum("CarHub", wheel, 1.25, side * 3.1, 0.4, 1.3, STEEL, "Metal")
			end
			f.box("CarStripe", 0.6, 2.75, side * 2.76, 8, 0.12, 0.16, BRASS, "Metal")
			f.egg("CarHeadlight", -8.1, 2.9, side * 1.7, 0.9, 0.9, 0.9, GLOW, "Neon")
			f.egg("CarTailLight", 8.9, 2.6, side * 1.4, 0.4, 0.6, 0.4, { 190, 30, 34 }, "Neon")
		end
		for i = -3, 3 do
			f.egg("CarGrille", -8.9 + math.abs(i) * 0.08, 2.6, i * 0.22, 0.4, 1.9, 0.12, STEEL, "Metal")
		end
		f.roll("CarBumper", -9.2, 1.3, 0, 0.4, 0.5, STEEL, "Metal")
		f.drum("CarBumper", -9.2, 1.4, 0, 5.4, 0.4, STEEL, "Metal")
		f.drum("CarBumper", 9.1, 1.4, 0, 5.4, 0.4, STEEL, "Metal")
	end
	limousine(46, 74, BURGUNDY)
	limousine(-34, 78, TEAL)
	for _, z in { 10, 38 } do
		local f = frame(-81, 0, z, 0)
		f.post("TerraceTable", 0, 2.6, 0, 0.25, 4.6, IVORY, "Marble")
		f.post("TerraceStem", 0, 1.3, 0, 2.6, 0.5, STEEL, "Metal")
		f.post("ParasolPole", 0, 5, 0, 7, 0.22, BRASS, "Metal")
		f.egg("Parasol", 0, 8.4, 0, 8.4, 2, 8.4, BURGUNDY, "Fabric")
	end

	-----------------------------------------------------------------------------------------
	-- Rugs, ceilings, columns
	-----------------------------------------------------------------------------------------
	for _, rug in rugs do
		local top = if rug.floor == 1 then 0.18 else 16.08
		local pale = { math.min(255, rug.color[1] + 70), math.min(255, rug.color[2] + 60), math.min(255, rug.color[3] + 40) }
		for i, inset in { 0.8, 1.2, 2.6, 2.8 } do
			world.box(
				"RugBand",
				(rug.x0 + rug.x1) / 2,
				top + i * 0.004,
				(rug.z0 + rug.z1) / 2,
				rug.x1 - rug.x0 - inset * 2,
				0.01,
				rug.z1 - rug.z0 - inset * 2,
				if i % 2 == 1 then pale else rug.color,
				"Fabric"
			)
		end
	end
	for i, inset in { 0, 1.2, 1.5 } do -- marble border around the lobby
		world.box(
			"FloorInlay",
			0,
			0.1 + i * 0.006,
			18,
			34 - inset * 2,
			0.01,
			40 - inset * 2,
			if i == 1 then { 58, 40, 44 } elseif i == 2 then BRASS else IVORY,
			"Marble"
		)
	end
	-- Lobby: stepped ceiling, wedding-cake chandelier
	for i = 0, 2 do
		world.box("CeilingStep", 0, 14.75 - i * 0.35, 18, 34 - i * 7, 0.36, 38 - i * 7, if i == 1 then { 214, 176, 112 } else CREAM, "SmoothPlastic")
		world.box("CeilingGlow", 0, 14.94 - i * 0.35, 18, 34.5 - i * 7, 0.05, 38.5 - i * 7, GLOW, "Neon")
	end
	for i = 0, 3 do
		local wide = 8.6 - i * 2
		world.post("ChandelierRing", 0, 13.3 - i * 0.85, 18, 0.22, wide, BRASS, "Metal")
		world.post("ChandelierGlow", 0, 12.95 - i * 0.85, 18, 0.55, wide - 0.5, GLOW, "Neon")
		for k = 0, 15 - i * 3 do
			local a = k / (16 - i * 3) * math.pi * 2
			world.post("ChandelierDrop", math.cos(a) * (wide / 2 - 0.1), 12.85 - i * 0.85, 18 + math.sin(a) * (wide / 2 - 0.1), 0.9, 0.16, CREAM, "Glass", 0.25)
		end
	end
	world.egg("ChandelierFinial", 0, 9.8, 18, 0.7, 1, 0.7, BRASS, "Metal")
	for _, x in { -15, 15 } do
		column(x, 34, 0, 15, 2.2)
		column(x, -2, 0, 15, 2.2)
	end

	-- Reception
	local desk = frame(13, 0, 12, 0)
	desk.box("DeskBody", 0.2, 1.9, 0, 3.3, 3.6, 13, DARK, "Wood")
	for i = 0, 25 do
		desk.post("DeskFlute", -1.55, 1.95, -6.25 + i * 0.5, 3, 0.55, WALNUT, "Wood")
	end
	for _, z in { -6.2, 6.2 } do
		desk.post("DeskEnd", 0, 1.9, z, 3.6, 3.7, WALNUT, "Wood")
		desk.post("DeskEndTop", 0, 3.8, z, 0.3, 4.4, INK, "Marble")
		for _, y in { 0.4, 3.3 } do
			desk.post("DeskBand", 0, y, z, 0.18, 3.85, BRASS, "Metal")
		end
	end
	desk.box("DeskBand", -1.8, 0.4, 0, 0.2, 0.18, 12.6, BRASS, "Metal")
	desk.box("DeskBand", -1.8, 3.3, 0, 0.2, 0.18, 12.6, BRASS, "Metal")
	desk.box("DeskTop", 0, 3.8, 0, 4.4, 0.3, 12.6, INK, "Marble")
	desk.post("DeskLamp", 0.6, 4.6, 5.8, 1.3, 0.16, BRASS, "Metal")
	desk.egg("DeskLampShade", 0.6, 5.3, 5.8, 1.5, 0.8, 1.5, GLOW, "Neon")
	-- Key rack and clock behind it
	world.box("KeyRack", 19.25, 6.2, 13, 0.5, 6.2, 8, DARK, "Wood")
	for r = 0, 4 do
		world.box("KeyShelf", 19, 3.7 + r * 1.25, 13, 0.7, 0.12, 7.8, BRASS, "Metal")
		for c = 0, 6 do
			world.egg("RoomKey", 18.9, 4.2 + r * 1.25, 10 + c, 0.14, 0.62, 0.26, if (r * 3 + c) % 4 == 0 then BURGUNDY else BRASS, "Metal")
		end
	end
	sunburst(19.2, 10.6, 13, -90, 3)
	sofa(-16, 14, 0, 90, 8, TEAL)
	for _, p in { { 17.6, 37.6 }, { 17.6, 3 }, { -17.6, 8.8 }, { -17.6, 36.5 } } do
		palm(p[1], p[2], 0, 4.6)
	end

	-- Lounge
	world.box("BarBody", -40, 1.9, 36.2, 20, 3.8, 2.6, DARK, "Wood")
	for i = 0, 27 do
		world.post("BarFlute", -49.8 + i * 0.73, 2, 34.75, 3.2, 0.72, WALNUT, "Wood")
	end
	for _, x in { -50, -30 } do
		world.post("BarEnd", x, 1.9, 36, 3.8, 3, WALNUT, "Wood")
		world.post("BarEndTop", x, 4.05, 36, 0.3, 3.8, COPPER, "Metal")
	end
	world.box("BarTop", -40, 4.05, 36, 20, 0.3, 3.8, COPPER, "Metal")
	world.box("BarGlow", -40, 3.75, 34.3, 20, 0.12, 0.2, GLOW, "Neon")
	world.roll("BarRail", -40, 0.8, 34.1, 20, 0.22, BRASS, "Metal")
	for i = 0, 5 do
		local f = frame(-48.5 + i * 3.4, 0, 33, 0)
		f.post("StoolFoot", 0, 0.12, 0, 0.24, 1.3, BRASS, "Metal")
		f.post("StoolStem", 0, 1.3, 0, 2.4, 0.22, BRASS, "Metal")
		f.egg("StoolSeat", 0, 2.6, 0, 1.6, 0.7, 1.6, BURGUNDY, "Fabric")
	end
	local spirits = { { 150, 70, 30 }, { 60, 110, 80 }, { 180, 140, 60 }, { 110, 30, 44 }, { 70, 100, 140 } }
	for i = 0, 11 do
		local x = -48 + i * 1.45
		if i ~= 5 and i ~= 6 then
			world.post("Bottle", x, 4.75, 37.1, 1.1, 0.42, spirits[i % 5 + 1], "Glass", 0.15)
			world.post("BottleNeck", x, 5.5, 37.1, 0.5, 0.17, spirits[i % 5 + 1], "Glass", 0.15)
		end
	end
	for _, x in { -45, -35 } do -- backlit shelves between the windows
		world.box("BackBar", x, 7.4, 39.1, 2.9, 7.4, 0.7, WALNUT, "Wood")
		world.box("BackBarGlow", x, 7.4, 38.72, 2.4, 6.8, 0.06, GLOW, "Neon")
		for r = 0, 3 do
			world.box("BackBarShelf", x, 4.3 + r * 1.65, 38.5, 2.7, 0.12, 0.8, BRASS, "Metal")
			for k = 0, 3 do
				world.post("Bottle", x - 0.9 + k * 0.6, 4.95 + r * 1.65, 38.4, 1.1, 0.4, spirits[(k + r * 2) % 5 + 1], "Glass", 0.1)
			end
		end
	end
	sofa(-54, 13, 0, 0, 8, BURGUNDY)
	sofa(-28, 12, 0, 0, 8, BURGUNDY)
	local low = frame(-48, 0, 20, 0)
	low.post("CocktailTable", 0, 2.3, 0, 0.2, 4.2, INK, "Marble")
	low.post("CocktailTableRim", 0, 2.2, 0, 0.2, 4.4, BRASS, "Metal")
	low.post("CocktailTableStem", 0, 1.1, 0, 2.2, 0.9, BRASS, "Metal")
	low.post("CocktailTableFoot", 0, 0.2, 0, 0.3, 2.4, BRASS, "Metal")
	low.egg("LoungeAshtray", 0.6, 2.5, 0.4, 0.7, 0.25, 0.7, TEAL, "Glass")
	sunburst(-40, 7, 8.7, 0, 4)
	palm(-57.5, 9.8, 0, 4)

	-- Restaurant
	for i, p in { { 30, 14 }, { 54, 14 }, { 30, 35 }, { 42, 35 }, { 54, 30 } } do
		local f = frame(p[1], 0, p[2], i * 17)
		f.post("TableCloth", 0, 2.8, 0, 0.16, 5, CREAM, "Fabric")
		f.post("TableDrape", 0, 2.2, 0, 1.2, 4.7, IVORY, "Fabric")
		f.post("TableStem", 0, 1, 0, 2, 0.6, BRASS, "Metal")
		f.post("TableFoot", 0, 0.15, 0, 0.3, 2.4, BRASS, "Metal")
		f.post("TableLamp", 0, 3.4, 0, 1, 0.16, BRASS, "Metal")
		f.egg("TableLampShade", 0, 4, 0, 1, 0.7, 1, GLOW, "Neon")
		for k = 0, 3 do
			local a = math.rad(k * 90 + i * 17)
			local chair = frame(p[1] + math.sin(a) * 3.1, 0, p[2] + math.cos(a) * 3.1, k * 90 + i * 17)
			f.post("Plate", math.sin(math.rad(k * 90)) * 1.6, 2.91, math.cos(math.rad(k * 90)) * 1.6, 0.06, 1.1, CREAM, "SmoothPlastic")
			chair.egg("ChairSeat", 0, 1.8, 0, 1.9, 0.6, 1.8, TEAL, "Fabric")
			chair.post("ChairLeg", 0, 0.85, 0, 1.7, 0.35, WALNUT, "Wood")
			chair.post("ChairFoot", 0, 0.1, 0, 0.2, 1.4, WALNUT, "Wood")
			chair.egg("ChairBack", 0, 3.1, 0.85, 1.9, 2.3, 0.4, TEAL, "Fabric")
			chair.egg("ChairFrame", 0, 3.1, 1, 2.1, 2.5, 0.3, WALNUT, "Wood")
		end
	end
	sunburst(59.2, 7.6, 24, -90, 4)
	palm(22.5, 10.5, 0, 4)
	palm(57.5, 37.5, 0, 4)

	-- Kitchen
	world.box("RangeBody", 32, 1.8, -14, 16, 3.5, 3, { 210, 206, 192 }, "Metal")
	world.box("RangeTop", 32, 3.65, -14, 16.2, 0.2, 3.2, INK, "Metal")
	world.box("RangeHood", 32, 11, -14.4, 15, 3, 2.6, COPPER, "Metal")
	for i = 0, 3 do
		local x = 26 + i * 4
		world.box("OvenDoor", x, 1.8, -12.45, 3.2, 2.2, 0.15, CREAM, "Metal")
		world.roll("OvenRail", x, 2.7, -12.25, 2.6, 0.16, BRASS, "Metal")
		world.post("CopperPot", x, 4.3, -14, 1.1, 1.7, COPPER, "Metal")
		world.post("CopperPotLid", x, 4.9, -14, 0.14, 1.8, BRASS, "Metal")
		world.egg("Knob", x - 0.8, 3.2, -12.4, 0.3, 0.3, 0.3, INK, "SmoothPlastic")
		world.egg("Knob", x + 0.8, 3.2, -12.4, 0.3, 0.3, 0.3, INK, "SmoothPlastic")
	end
	world.box("PrepTop", 34, 3.4, 0, 12.4, 0.25, 4.3, STEEL, "Metal")
	world.box("PrepShelf", 34, 1.1, 0, 11.4, 0.15, 3.6, STEEL, "Metal")
	for _, x in { 28.4, 39.6 } do
		for _, z in { -1.7, 1.7 } do
			world.post("PrepLeg", x, 1.7, z, 3.3, 0.3, STEEL, "Metal")
		end
	end
	for i = 0, 3 do
		world.egg("Cloche", 30 + i * 2.5, 3.8, (i % 2) * 1.4 - 0.7, 1.5, 1.2, 1.5, STEEL, "Metal")
	end

	-- Office
	world.box("OfficeDeskTop", -44, 3.4, -7, 10.2, 0.25, 3.8, WALNUT, "Wood")
	world.box("OfficeDeskInlay", -44, 3.54, -7, 6, 0.03, 2.6, { 30, 62, 50 }, "Leather")
	for _, x in { -47.4, -40.6 } do
		world.box("OfficeDeskPedestal", x, 1.65, -7, 2.6, 3.3, 3.4, DARK, "Wood")
		world.post("OfficeDeskCurve", x + (if x < -44 then -1.3 else 1.3), 1.65, -7, 3.3, 3.3, WALNUT, "Wood")
		for _, y in { 0.9, 1.9, 2.8 } do
			world.egg("DrawerPull", x, y, -5.2, 0.9, 0.16, 0.2, BRASS, "Metal")
		end
	end
	world.post("OfficeLampStem", -47, 4.2, -7, 1.5, 0.15, BRASS, "Metal")
	world.egg("OfficeLampShade", -47, 5, -7, 1.9, 0.7, 1, { 60, 150, 104 }, "Neon")
	world.box("BookcaseBack", -58.9, 5, -1.8, 0.8, 9.8, 8, DARK, "Wood")
	for r = 0, 4 do
		world.box("BookShelf", -57.8, 0.2 + r * 2.35, -1.8, 3, 0.25, 8, WALNUT, "Wood")
		if r < 4 then
			for k = 0, 11 do
				local tones = { BURGUNDY, TEAL, NAVY, { 128, 92, 48 }, { 52, 78, 56 } }
				world.box("Book", -57.6, 1.2 + r * 2.35, -5.3 + k * 0.62, 1.7, 1.5 + (k * 7 + r * 3) % 4 * 0.14, 0.5, tones[(k * 3 + r) % 5 + 1], "Fabric")
			end
		end
	end
	for _, z in { -5.8, 2.2 } do
		world.box("BookcaseSide", -57.8, 5, z, 3, 10, 0.3, WALNUT, "Wood")
	end

	-- Theatre: folds of velvet, scalloped valance, shell footlights
	for i = 0, 25 do
		world.post("Curtain", -58.2 + (i % 2) * 0.35, 7.6, -38.5 + i, 12.2, 1.25, if i % 2 == 0 then BURGUNDY else { 138, 38, 52 }, "Fabric")
	end
	for i = 0, 6 do
		world.egg("Valance", -57.4, 13, -37 + i * 3.7, 1.2, 3.4, 4.2, { 150, 44, 56 }, "Fabric")
	end
	world.roll("CurtainRail", -57.2, 14.3, -26, 0.4, 0.4, BRASS, "Metal")
	world.drum("CurtainRail", -57.2, 14.4, -26, 26, 0.4, BRASS, "Metal")
	world.box("StageLip", -45, 1.9, -26, 0.5, 0.3, 24.4, BRASS, "Metal")
	for i = 0, 7 do
		world.egg("Footlight", -45.4, 2.3, -36.5 + i * 3, 0.5, 0.8, 1.1, GLOW, "Neon")
	end
	world.post("MicStand", -50, 4.6, -26, 5, 0.14, STEEL, "Metal")
	world.egg("Microphone", -50, 7.2, -26, 0.5, 0.8, 0.5, STEEL, "Metal")
	for _, x in { -40, -34 } do
		for i = 0, 4 do
			local seat = frame(x, 0, -27.6 + i * 2.8, -90)
			seat.egg("TheatreSeat", 0, 1.5, 0.3, 2.4, 0.9, 2.2, BURGUNDY, "Fabric")
			seat.egg("TheatreBack", 0, 2.9, -0.85, 2.5, 3.2, 0.7, { 138, 38, 52 }, "Fabric")
			seat.box("TheatreArm", 1.35, 1.6, 0.2, 0.24, 1.9, 2.1, WALNUT, "Wood")
			seat.box("TheatreArm", -1.35, 1.6, 0.2, 0.24, 1.9, 2.1, WALNUT, "Wood")
		end
	end

	-- Mechanical room
	for _, y in { 2.6, 5, 7.4 } do
		world.post("BoilerBand", 30, y, -34, 0.35, if y == 5 then 9.3 else 7.9, BRASS, "Metal")
	end
	world.drum("BoilerHatch", 30, 4.4, -29.6, 0.6, 3, INK, "Metal")
	world.drum("BoilerFire", 30, 4.4, -29.25, 0.2, 2, { 255, 120, 50 }, "Neon")
	world.drum("BoilerGauge", 32.6, 6.8, -30.5, 0.4, 1.3, CREAM, "SmoothPlastic")
	world.post("BoilerFlue", 30, 12, -34, 6, 2, COPPER, "Metal")
	for i = 0, 3 do
		world.roll("Pipe", 40, 11 + i * 0.9, -38.6 + i * 0.4, 38, 0.6, if i % 2 == 0 then COPPER else STEEL, "Metal")
		world.post("PipeDrop", 37.5 + i * 5, 6, -38.4, 11, 0.5, COPPER, "Metal")
	end

	-- Suites
	for _, s in { { -54, 34, NAVY }, { -14, 34, COPPER }, { 54, 34, { 150, 120, 56 } }, { -54, -34, TEAL }, { 54, -34, BURGUNDY } } :: { { any } } do
		local color: Colour = s[3]
		local f = frame(s[1], 16, s[2], if s[2] > 0 then 180 else 0)
		f.box("BedFrame", 0, 0.7, 0, 8.4, 0.9, 9.2, WALNUT, "Wood")
		f.box("Mattress", 0, 1.6, 0.1, 7.8, 1.2, 8.8, CREAM, "Fabric")
		f.egg("Eiderdown", 0, 2, 1.4, 9.2, 1.7, 7.4, color, "Fabric")
		f.box("Coverlet", 0, 1.6, 1.7, 8.2, 1.3, 5.8, color, "Fabric")
		for _, side in { -1, 1 } do
			f.egg("Pillow", side * 1.9, 2.6, -3.3, 3.3, 1, 1.7, CREAM, "Fabric", { rx = -18 })
		end
		for i = -4, 4 do -- a shell headboard
			f.egg(
				"HeadboardShell",
				i * 0.95,
				3.1 - math.abs(i) * 0.1,
				-4.5,
				1.5,
				6.6 - math.abs(i) * 0.75,
				0.7,
				if i % 2 == 0 then color else WALNUT,
				if i % 2 == 0 then "Fabric" else "Wood"
			)
		end
		for _, side in { -1, 1 } do
			f.post("NightTable", side * 5.3, 1.1, -3.6, 2.2, 1.7, DARK, "Wood")
			f.post("NightTableTop", side * 5.3, 2.25, -3.6, 0.15, 1.9, BRASS, "Metal")
			f.post("NightLampStem", side * 5.3, 2.8, -3.6, 1, 0.3, BRASS, "Metal")
			f.egg("NightLamp", side * 5.3, 3.6, -3.6, 1.1, 1, 1.1, GLOW, "Neon")
		end
	end

	-- Stair: brass balusters and a rolled rail in place of a wall
	local function railing(x0: number, z0: number, x1: number, z1: number, y0: number, y1: number, count: number)
		for i = 0, count do
			local t = i / count
			local y = y0 + (y1 - y0) * t
			world.post("Baluster", x0 + (x1 - x0) * t, y + 1.4, z0 + (z1 - z0) * t, 2.8, if i % 4 == 0 then 0.4 else 0.18, BRASS, "Metal")
		end
		local flat = math.sqrt((x1 - x0) ^ 2 + (z1 - z0) ^ 2)
		local pitch = math.deg(math.atan2(y1 - y0, flat))
		add("Handrail", (x0 + x1) / 2, (y0 + y1) / 2 + 2.9, (z0 + z1) / 2, math.sqrt(flat ^ 2 + (y1 - y0) ^ 2), 0.42, 0.42, WALNUT, "Wood", {
			shape = "Rod",
			collide = false,
			ry = math.deg(math.atan2(-(z1 - z0), x1 - x0)),
			rz = pitch,
		})
	end
	railing(-7.6, -6, -7.6, -32, 16, 16, 22)
	railing(-18.4, -5.6, -7.6, -5.6, 16, 16, 9)
	railing(-18.6, -6, -18.6, -32, 16, 16, 22)
	railing(-8.2, -8, -8.2, -32, 0.6, 16, 24)
	world.post("NewelPost", -8.2, 2.1, -7.6, 4.2, 0.9, WALNUT, "Wood")
	world.egg("NewelLamp", -8.2, 5, -7.6, 1.5, 1.7, 1.5, GLOW, "Neon")
	-- Lift: a stepped brass surround on each floor
	for floor = 0, 1 do
		local y = floor * 16
		for i = 0, 2 do
			world.box("LiftSurround", 13, y + 10.7 + i * 0.7, -28.9 + i * 0.12, 9.6 - i * 2.2, 0.7, 0.8, if i == 1 then COPPER else BRASS, "Metal")
		end
		sunburst(13, y + 7, -29.05, 0, 2.6)
		for _, x in { 8.6, 17.4 } do
			world.post("LiftPilaster", x, y + 5, -29, 10, 0.9, BRASS, "Metal")
		end
	end
	for i = 0, 9 do -- corridor and landing: small round tables with flowers
		local x = -54 + i * 12
		if math.abs(math.abs(x) - 40) > 4 and math.abs(x) > 8 then
			world.box("CorridorMirror", x, 23, 3.4, 2.4, 5, 0.12, STEEL, "Glass")
			world.box("CorridorMirrorFrame", x, 23, 3.46, 2.8, 5.4, 0.1, BRASS, "Metal")
		end
	end
	palm(6.5, -37.6, 16, 3.6)
	palm(18, -7, 16, 3.6)
end

return Decor
