--!strict
-- THE HALCYON MERIDIAN: the whole map as plain data (no Roblox types), so the
-- simulation, the builder, the NPC routes and the tests all read one source of truth.
-- Ground floor is y = 0, first floor is y = 16. The entrance faces +Z.

export type Zone = {
	id: string,
	label: string,
	floor: number,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	surface: string,
	exterior: boolean,
	covered: boolean,
	lit: boolean,
}
export type PartSpec = {
	name: string,
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	color: { number },
	material: string,
	transparency: number,
	collide: boolean,
	proxy: boolean,
	shape: string,
	rx: number,
	ry: number,
	rz: number,
	text: string?,
}
export type ObjectSpec = {
	id: string,
	label: string,
	kind: string, -- toggle | read | container | drop | wardrobe | elevator | breaker | door
	x: number,
	y: number,
	z: number,
	sx: number,
	sy: number,
	sz: number,
	color: { number },
	material: string,
	states: { string }, -- { resting state, changed state }
	verbs: { string }, -- the action offered in each state
	errand: string?,
	document: string?,
	garment: string?,
	light: boolean?,
}
export type Node = { id: string, x: number, y: number, z: number }

local Decor = require("./Decor")

local Hotel = {}

Hotel.NAME = "The Halcyon Meridian"
Hotel.STOREY = 16
local WALL_HEIGHT = 15

local IVORY = { 226, 214, 188 }
local BURGUNDY = { 112, 30, 44 }
local COPPER = { 176, 104, 64 }
local TEAL = { 40, 110, 112 }
local WALNUT = { 88, 56, 38 }
local BRASS = { 200, 160, 84 }
local GREEN = { 150, 184, 152 }
local NAVY = { 40, 52, 88 }
local STEEL = { 160, 166, 172 }
local STONE = { 96, 98, 106 }

---------------------------------------------------------------------------------------------
-- Zones
---------------------------------------------------------------------------------------------
local zones: { Zone } = {}
local function zone(id: string, label: string, floor: number, x0: number, x1: number, z0: number, z1: number, surface: string, lit: boolean?)
	table.insert(zones, {
		id = id,
		label = label,
		floor = floor,
		x0 = x0,
		x1 = x1,
		z0 = z0,
		z1 = z1,
		surface = surface,
		exterior = false,
		covered = true,
		lit = lit ~= false,
	})
end
zone("lobby", "Grand Lobby", 1, -20, 20, -4, 40, "marble")
zone("lounge", "Copper Lounge", 1, -60, -20, 8, 40, "wood")
zone("restaurant", "Meridian Restaurant", 1, 20, 60, 8, 40, "wood")
zone("kitchen", "Kitchen", 1, 20, 60, -16, 8, "tile")
zone("office", "Manager's Office", 1, -60, -20, -12, 8, "wood")
zone("service", "Mechanical Room", 1, 20, 60, -40, -16, "tile")
zone("theatre", "Aurora Theatre", 1, -60, -20, -40, -12, "wood")
zone("backhall", "Stair Hall", 1, -20, 20, -40, -4, "marble")
zone("landing", "Upper Landing", 2, -20, 20, -40, -4, "wood")
zone("corridor", "Guest Corridor", 2, -60, 60, -4, 4, "rug")
zone("suite201", "Suite 201", 2, -60, -20, 4, 40, "wood")
zone("suite202", "Suite 202", 2, -20, 20, 4, 40, "wood")
zone("suite203", "Suite 203", 2, 20, 60, 4, 40, "wood")
zone("suite204", "Suite 204", 2, -60, -20, -40, -4, "wood")
zone("suite205", "Suite 205", 2, 20, 60, -40, -4, "wood")

local function outside(id: string, label: string, x0: number, x1: number, z0: number, z1: number, covered: boolean)
	table.insert(zones, {
		id = id,
		label = label,
		floor = 1,
		x0 = x0,
		x1 = x1,
		z0 = z0,
		z1 = z1,
		surface = "stone",
		exterior = true,
		covered = covered,
		lit = false,
	})
end
outside("canopy", "Entrance Canopy", -12, 12, 40, 54, true)
outside("terrace", "West Terrace", -92, -60, -4, 44, false)
outside("yard", "Service Yard", -92, 92, -66, -40, false)
outside("forecourt", "Forecourt", -92, 92, 40, 92, false)
outside("grounds", "Hotel Grounds", -400, 400, -400, 400, false)
Hotel.zones = zones

local zoneById: { [string]: Zone } = {}
for _, z in zones do
	zoneById[z.id] = z
end
Hotel.zoneById = zoneById

-- Rugs override the room's surface: they hold a wet print far longer than marble does.
Hotel.rugs = {
	{ floor = 1, x0 = -7, x1 = 7, z0 = 2, z1 = 37, color = BURGUNDY },
	{ floor = 1, x0 = -52, x1 = -30, z0 = 16, z1 = 32, color = TEAL },
	{ floor = 1, x0 = -50, x1 = -30, z0 = -6, z1 = 4, color = { 60, 74, 60 } },
	{ floor = 2, x0 = -50, x1 = -30, z0 = 12, z1 = 28, color = NAVY },
	{ floor = 2, x0 = -10, x1 = 10, z0 = 10, z1 = 26, color = COPPER },
	{ floor = 2, x0 = 30, x1 = 50, z0 = 12, z1 = 28, color = { 150, 120, 56 } },
	{ floor = 2, x0 = -50, x1 = -30, z0 = -28, z1 = -12, color = TEAL },
	{ floor = 2, x0 = 30, x1 = 50, z0 = -28, z1 = -12, color = BURGUNDY },
}

function Hotel.floorOf(y: number): number
	return if y > Hotel.STOREY - 1 then 2 else 1
end

function Hotel.zoneAt(x: number, y: number, z: number): Zone
	local floor = Hotel.floorOf(y)
	for _, candidate in zones do
		if candidate.floor == floor and x >= candidate.x0 and x <= candidate.x1 and z >= candidate.z0 and z <= candidate.z1 then
			return candidate
		end
	end
	return zoneById.grounds
end

function Hotel.surfaceAt(x: number, y: number, z: number): string
	local floor = Hotel.floorOf(y)
	for _, rug in Hotel.rugs do
		if rug.floor == floor and x >= rug.x0 and x <= rug.x1 and z >= rug.z0 and z <= rug.z1 then
			return "rug"
		end
	end
	return Hotel.zoneAt(x, y, z).surface
end

---------------------------------------------------------------------------------------------
-- Construction
---------------------------------------------------------------------------------------------
local parts: { PartSpec } = {}
type Extra = Decor.Extra
local function part(name: string, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: { number }, material: string, extra: Extra?)
	local e: Extra = extra or {}
	table.insert(parts, {
		name = name,
		x = x,
		y = y,
		z = z,
		sx = sx,
		sy = sy,
		sz = sz,
		color = color,
		material = material,
		transparency = if e.proxy then 1 else e.transparency or 0,
		collide = e.collide ~= false,
		proxy = e.proxy == true,
		shape = e.shape or "Block",
		rx = e.rx or 0,
		ry = e.ry or 0,
		rz = e.rz or 0,
		text = e.text,
	})
end

-- An opening is { centre, width, kind }: "arch" (always open), "door" (gets a door object), "window".
type Opening = { at: number, width: number, kind: string }
local function wall(axis: string, fixed: number, from: number, to: number, floor: number, color: { number }, openings: { Opening }?)
	local base = (floor - 1) * Hotel.STOREY
	-- Mouldings, sills and mullions: dressing that stands proud of the wall on both faces
	local function strip(name: string, a: number, b: number, y0: number, y1: number, proud: number, c: { number }, material: string)
		if b - a < 0.05 or y1 - y0 < 0.02 then
			return
		end
		local mid, len, y, h = (a + b) / 2, b - a, base + (y0 + y1) / 2, y1 - y0
		if axis == "x" then
			part(name, mid, y, fixed, len, h, 1 + proud * 2, c, material, { collide = false })
		else
			part(name, fixed, y, mid, 1 + proud * 2, h, len, c, material, { collide = false })
		end
	end
	local function moulding(a: number, b: number, y0: number, y1: number)
		for _, m in
			{
				{ "Skirting", 0, 0.8, 0.09, WALNUT, "Wood" },
				{ "Wainscot", 0.8, 3, 0.04, Decor.shade(color, 0.62), "SmoothPlastic" },
				{ "DadoRail", 3, 3.2, 0.12, BRASS, "Metal" },
				{ "PictureRail", 12.1, 12.25, 0.1, BRASS, "Metal" },
				{ "Cornice", 13.7, 14.3, 0.18, Decor.shade(color, 0.8), "SmoothPlastic" },
				{ "Cornice", 14.3, 14.95, 0.42, IVORY, "SmoothPlastic" },
			} :: { { any } }
		do
			strip(m[1], a, b, math.max(y0, m[2]), math.min(y1, m[3]), m[4], m[5], m[6])
		end
	end
	local function pilaster(at: number)
		strip("Pilaster", at - 0.8, at + 0.8, 0, 13.7, 0.22, Decor.shade(color, 0.9), "SmoothPlastic")
		for i = -1, 1 do
			strip("PilasterReed", at + i * 0.42 - 0.13, at + i * 0.42 + 0.13, 1, 12.6, 0.34, IVORY, "SmoothPlastic")
		end
		strip("PilasterCapital", at - 1, at + 1, 12.6, 13.1, 0.42, BRASS, "Metal")
		for _, side in { -1, 1 } do
			for i = 0, 2 do -- a fan of frosted glass
				local up, out, wide = base + 8 + i * 0.42, side * (0.98 - i * 0.05), 0.62 + i * 0.36
				if axis == "x" then
					part("Sconce", at, up, fixed + out, wide, 0.9, 0.34, { 255, 214, 146 }, "Neon", { collide = false, shape = "Egg" })
				else
					part("Sconce", fixed + out, up, at, 0.34, 0.9, wide, { 255, 214, 146 }, "Neon", { collide = false, shape = "Egg" })
				end
			end
			if axis == "x" then
				part("SconceCup", at, base + 7.5, fixed + side * 0.95, 0.7, 0.4, 0.5, BRASS, "Metal", { collide = false, shape = "Egg" })
			else
				part("SconceCup", fixed + side * 0.95, base + 7.5, at, 0.5, 0.4, 0.7, BRASS, "Metal", { collide = false, shape = "Egg" })
			end
		end
	end
	local function slab(a: number, b: number, y0: number, y1: number, c: { number }, material: string, transparency: number)
		if b - a < 0.05 or y1 - y0 < 0.05 then
			return
		end
		local mid, len, y, h = (a + b) / 2, b - a, base + (y0 + y1) / 2, y1 - y0
		if axis == "x" then -- wall lies along X at a fixed Z
			part("Wall", mid, y, fixed, len, h, 1, c, material, { transparency = transparency })
		else
			part("Wall", fixed, y, mid, 1, h, len, c, material, { transparency = transparency })
		end
	end
	local function panel(a: number, b: number, y0: number, y1: number)
		slab(a, b, y0, y1, color, "SmoothPlastic", 0)
		moulding(a, b, y0, y1)
		if y0 == 0 and y1 == WALL_HEIGHT and b - a > 7 then
			pilaster(a + 1.6)
			pilaster(b - 1.6)
		end
	end
	local list: { Opening } = table.clone(openings or {})
	table.sort(list, function(a: Opening, b: Opening): boolean
		return a.at < b.at
	end)
	local cursor = from
	for _, o in list do
		local a, b = o.at - o.width / 2, o.at + o.width / 2
		panel(cursor, a, 0, WALL_HEIGHT)
		if o.kind == "window" then
			panel(a, b, 0, 3)
			slab(a, b, 3, 11, { 150, 190, 200 }, "Glass", 0.6)
			panel(a, b, 11, WALL_HEIGHT)
			strip("Sill", a - 0.3, b + 0.3, 2.9, 3.2, 0.35, IVORY, "Marble")
			strip("WindowHead", a - 0.3, b + 0.3, 10.8, 11.2, 0.22, BRASS, "Metal")
			for k = 0, 4 do
				local x = a + (b - a) * k / 4
				strip("Mullion", x - 0.1, x + 0.1, 3.2, 10.8, if k % 4 == 0 then 0.12 else -0.3, BRASS, "Metal")
			end
			strip("Mullion", a, b, 8.6, 8.8, -0.3, BRASS, "Metal")
			strip("Mullion", a, b, 9.6, 9.75, -0.3, BRASS, "Metal")
		else
			panel(a, b, 9, WALL_HEIGHT)
			slab(a, b, 8.6, 9, BRASS, "Metal", 0)
			for step = 0, 2 do -- stepped overdoor
				strip(
					"Overdoor",
					a - 0.5 + step * o.width * 0.13,
					b + 0.5 - step * o.width * 0.13,
					9 + step * 0.5,
					9.5 + step * 0.5,
					0.36 - step * 0.08,
					if step == 1 then COPPER else BRASS,
					"Metal"
				)
			end
			for _, x in { a, b } do
				strip("DoorCasing", x - 0.35, x + 0.05 + (if x == a then -0.05 else 0.3), 0, 9, 0.24, WALNUT, "Wood")
			end
		end
		cursor = b
	end
	panel(cursor, to, 0, WALL_HEIGHT)
end
local function arch(at: number, width: number): Opening
	return { at = at, width = width, kind = "arch" }
end
local function window(at: number): Opening
	return { at = at, width = 7, kind = "window" }
end

-- Ground, floors, roof
part("Grounds", 0, -1, 13, 184, 2, 158, STONE, "Slate")
for _, z in zones do
	if not z.exterior and z.floor == 1 then
		local color = if z.surface == "marble" then IVORY elseif z.surface == "tile" then GREEN else WALNUT
		local material = if z.surface == "marble" then "Marble" elseif z.surface == "tile" then "CeramicTiles" else "WoodPlanks"
		part("Floor", (z.x0 + z.x1) / 2, 0.05, (z.z0 + z.z1) / 2, z.x1 - z.x0, 0.1, z.z1 - z.z0, color, material)
	end
end
-- First-floor slab, leaving the stairwell open: x -18..-8, z -32..-6
local function upperSlab(x0: number, x1: number, z0: number, z1: number)
	part("UpperFloor", (x0 + x1) / 2, 15.5, (z0 + z1) / 2, x1 - x0, 1, z1 - z0, WALNUT, "WoodPlanks")
end
upperSlab(-60, 60, -6, 40)
upperSlab(-60, 60, -40, -32)
upperSlab(-60, -18, -32, -6)
upperSlab(-8, 60, -32, -6)
-- Plaster ceilings: without them the underside of the floor above reads as a black void.
for _, c in { { 0, 17, 120, 46, 14.96 }, { 0, -36, 120, 8, 14.96 }, { -39, -19, 42, 26, 14.96 }, { 26, -19, 68, 26, 14.96 }, { 0, 0, 120, 80, 30.96 } } do
	part("Ceiling", c[1], c[5], c[2], c[3], 0.08, c[4], { 232, 222, 200 }, "SmoothPlastic", { collide = false })
end
part("Roof", 0, 31.5, 0, 124, 1, 84, NAVY, "Slate")
part("RoofTier", 0, 34.5, 0, 84, 5, 52, IVORY, "Concrete")
part("RoofTierTrim", 0, 37.3, 0, 86, 0.6, 54, BRASS, "Metal")
part("Tower", 0, 45, 4, 26, 16, 22, IVORY, "Concrete")
part("Mast", 0, 62, 4, 1, 16, 1, STEEL, "Metal")
for _, rug in Hotel.rugs do
	local top = (rug.floor - 1) * 16 + (if rug.floor == 1 then 0.1 else 0)
	part("Rug", (rug.x0 + rug.x1) / 2, top + 0.04, (rug.z0 + rug.z1) / 2, rug.x1 - rug.x0, 0.08, rug.z1 - rug.z0, rug.color, "Fabric", { collide = false })
end
part("Runner", 0, 16.04, 0, 118, 0.08, 5, BURGUNDY, "Fabric", { collide = false })

-- Clipped hedges close the grounds; the unseen upper half stops anyone vaulting them.
for _, h in { { 0, 91, 184, 2 }, { 0, -65, 184, 2 }, { 91, 13, 2, 158 }, { -91, 13, 2, 158 } } do
	part("Hedge", h[1], 4, h[2], h[3], 8, h[4], { 38, 70, 48 }, "Grass")
	part("Boundary", h[1], 30, h[2], h[3], 44, h[4], STONE, "SmoothPlastic", { transparency = 1 })
end

-- Exterior walls
for floor = 1, 2 do
	local front: { Opening } = { window(-50), window(-40), window(-30), window(30), window(40), window(50) }
	if floor == 1 then
		table.insert(front, arch(0, 12))
	else
		table.insert(front, window(-8))
		table.insert(front, window(8))
	end
	wall("x", 40, -60.5, 60.5, floor, IVORY, front)
	wall("x", -40, -60.5, 60.5, floor, IVORY, if floor == 1 then { arch(40, 6), window(-40) } else { window(-40), window(40) })
	wall("z", -60, -39.5, 39.5, floor, IVORY, if floor == 1 then { arch(24, 6), window(-2) } else { window(22), window(-22) })
	wall("z", 60, -39.5, 39.5, floor, IVORY, if floor == 1 then { window(18), window(30) } else { window(22), window(-22) })
end
-- Ground-floor partitions
wall("z", -20, 8.5, 39.5, 1, TEAL, { arch(24, 8) })
wall("z", -20, -11.5, 8.5, 1, IVORY, { { at = 2, width = 5, kind = "door" } })
wall("z", -20, -39.5, -11.5, 1, BURGUNDY, { arch(-36, 6) })
wall("z", 20, 8.5, 39.5, 1, IVORY, { arch(26, 8) })
wall("z", 20, -15.5, 8.5, 1, GREEN, { arch(-10, 5) })
wall("z", 20, -39.5, -15.5, 1, STEEL, { { at = -24, width = 5, kind = "door" } })
wall("x", -4, -19.5, 19.5, 1, IVORY, { arch(0, 14) })
wall("x", 8, -59.5, -20.5, 1, TEAL)
wall("x", -12, -59.5, -20.5, 1, BURGUNDY)
wall("x", 8, 20.5, 59.5, 1, GREEN, { arch(48, 6) })
wall("x", -16, 20.5, 59.5, 1, STEEL, { arch(50, 5) })
-- First-floor partitions
wall("x", 4, -59.5, 59.5, 2, GREEN, { { at = -40, width = 5, kind = "door" }, { at = 0, width = 5, kind = "door" }, { at = 40, width = 5, kind = "door" } })
wall("x", -4, -59.5, 59.5, 2, GREEN, { { at = -40, width = 5, kind = "door" }, arch(4, 12), { at = 40, width = 5, kind = "door" } })
for _, x in { -20, 20 } do
	wall("z", x, 4.5, 39.5, 2, IVORY)
	wall("z", x, -39.5, -4.5, 2, IVORY)
end

-- Grand staircase: 16 one-stud risers
for i = 1, 16 do
	part("Stair", -13, i / 2, -8 - 1.5 * i + 0.75, 10, i, 1.5, IVORY, "Marble")
	part("StairRunner", -13, i + 0.03, -8 - 1.5 * i + 0.75, 5, 0.06, 1.5, BURGUNDY, "Fabric", { collide = false })
end
part("Balustrade", -7.6, 17.6, -19, 0.6, 3.2, 26, BRASS, "Metal", { proxy = true })
part("Balustrade", -13, 17.6, -5.6, 10.8, 3.2, 0.6, BRASS, "Metal", { proxy = true })
part("Balustrade", -18.6, 17.6, -19, 0.6, 3.2, 26, BRASS, "Metal", { proxy = true })

-- Elevator cab, identical on both floors (riders are relocated between them)
for floor = 0, 1 do
	local y = floor * 16
	part("LiftBack", 13, y + 5, -38.6, 10, 10, 0.6, COPPER, "Metal")
	part("LiftSide", 17.8, y + 5, -34, 0.6, 10, 9, COPPER, "Metal")
	part("LiftSide", 13, y + 5, -29.4, 10, 10, 0.6, COPPER, "Metal")
	part("LiftTop", 13, y + 10.3, -34, 10.4, 0.6, 9.8, BRASS, "Metal")
	part("LiftFloor", 13, y + 0.08, -34, 9.4, 0.12, 8.6, NAVY, "Fabric", { collide = false })
end
Hotel.lift = { x0 = 8, x1 = 18, z0 = -38.5, z1 = -29.5 }

-- Canopy, drive and terrace dressing
part("Canopy", 0, 13.5, 47, 26, 1, 15, BRASS, "Metal", { proxy = true })
part("CanopyGlow", 0, 12.9, 47, 22, 0.2, 11, { 255, 226, 170 }, "Neon")
for _, x in { -11, 11 } do
	part("CanopyColumn", x, 6.5, 53, 1.6, 13, 1.6, IVORY, "Marble", { proxy = true })
end
part("Limousine", 46, 3, 74, 18, 4, 7, BURGUNDY, "Metal", { proxy = true })
part("LimousineCab", 48, 6, 74, 9, 2.6, 6, { 30, 34, 42 }, "Glass", { proxy = true })
part("Limousine", -34, 3, 78, 18, 4, 7, TEAL, "Metal", { proxy = true })
part("LimousineCab", -32, 6, 78, 9, 2.6, 6, { 30, 34, 42 }, "Glass", { proxy = true })
for _, z in { 10, 38 } do
	part("TerraceTable", -81, 1.6, z, 5, 0.4, 5, IVORY, "Marble", { proxy = true })
	part("TerraceStem", -81, 0.7, z, 0.8, 1.4, 0.8, STEEL, "Metal", { proxy = true })
end

-- Lobby
part("ReceptionDesk", 13, 1.9, 12, 4, 3.6, 14, WALNUT, "Wood", { proxy = true })
part("ReceptionTop", 13, 3.8, 12, 4.6, 0.3, 14.6, BRASS, "Metal", { proxy = true })
for _, x in { -15, 15 } do
	part("LobbyColumn", x, 7.5, 34, 2.6, 15, 2.6, IVORY, "Marble", { proxy = true })
	part("LobbyColumn", x, 7.5, -2, 2.6, 15, 2.6, IVORY, "Marble", { proxy = true })
end
part("LobbyBench", -16, 1.2, 14, 4, 2.2, 8, TEAL, "Fabric", { proxy = true })
-- Lounge
part("Bar", -40, 2, 36, 22, 3.8, 3, WALNUT, "Wood", { proxy = true })
part("BarTop", -40, 4, 36, 22.6, 0.3, 3.8, COPPER, "Metal", { proxy = true })
part("LoungeSofa", -54, 1.4, 13, 8, 2.6, 4, BURGUNDY, "Fabric", { proxy = true })
part("LoungeSofa", -28, 1.4, 12, 8, 2.6, 4, BURGUNDY, "Fabric", { proxy = true })
part("LoungeTable", -48, 1.3, 20, 4, 2.4, 4, BRASS, "Metal", { proxy = true })
-- Restaurant
for _, p in { { 30, 14 }, { 54, 14 }, { 30, 35 }, { 42, 35 }, { 54, 30 } } do
	part("DiningTable", p[1], 2.7, p[2], 5, 0.4, 5, IVORY, "Fabric", { proxy = true })
	part("DiningStem", p[1], 1.3, p[2], 1, 2.6, 1, BRASS, "Metal", { proxy = true })
end
-- Kitchen
part("Range", 32, 1.9, -14, 16, 3.6, 3, STEEL, "Metal", { proxy = true })
part("PrepTable", 34, 1.8, 0, 12, 3.4, 4, STEEL, "Metal", { proxy = true })
-- Office
part("OfficeDesk", -44, 1.8, -7, 10, 3.4, 3.6, WALNUT, "Wood", { proxy = true })
part("Bookcase", -57.8, 5, -1.8, 3, 9.8, 8, WALNUT, "Wood", { proxy = true })
-- Theatre
part("Stage", -52, 1, -26, 14, 2, 24, WALNUT, "WoodPlanks")
part("StageDrape", -58.8, 7, -26, 1.2, 12, 26, BURGUNDY, "Fabric", { proxy = true })
for _, x in { -40, -34 } do
	part("TheatreBench", x, 1.2, -22, 2.6, 2.2, 14, BURGUNDY, "Fabric", { proxy = true })
end
-- Mechanical room
part("Boiler", 30, 5, -34, 9, 9, 9, COPPER, "Metal", { shape = "Ball" })
part("BoilerPlinth", 30, 0.6, -34, 10, 1.2, 10, STEEL, "Metal")
-- Suites: a bed in each
for _, s in { { -54, 34, NAVY }, { -14, 34, COPPER }, { 54, 34, { 150, 120, 56 } }, { -54, -34, TEAL }, { 54, -34, BURGUNDY } } :: { { any } } do
	part("Bed", s[1], 17.3, s[2], 8, 2.6, 9, s[3], "Fabric", { proxy = true })
	part("Headboard", s[1], 19.5, s[2] + (if s[2] > 0 then 4.8 else -4.8), 9, 7, 0.6, WALNUT, "Wood", { proxy = true })
end
Decor.build(part, Hotel.rugs)
Hotel.parts = parts

---------------------------------------------------------------------------------------------
-- Interactive objects. Every one has states, remembers use, and can be inspected.
---------------------------------------------------------------------------------------------
local objects: { ObjectSpec } = {}
type ObjectExtra = { errand: string?, document: string?, garment: string?, light: boolean? }
local function object(
	id: string,
	label: string,
	kind: string,
	pos: { number },
	size: { number },
	color: { number },
	material: string,
	states: { string },
	verbs: { string },
	extra: ObjectExtra?
)
	local e: ObjectExtra = extra or {}
	table.insert(objects, {
		id = id,
		label = label,
		kind = kind,
		x = pos[1],
		y = pos[2],
		z = pos[3],
		sx = size[1],
		sy = size[2],
		sz = size[3],
		color = color,
		material = material,
		states = states,
		verbs = verbs,
		errand = e.errand,
		document = e.document,
		garment = e.garment,
		light = e.light,
	})
end
local OPENING, OPEN_VERBS = { "closed", "open" }, { "Open", "Close" }

-- Doors (swing on their own panel; NPCs use them too)
object("door_office", "Office door", "door", { -20, 4.3, 2 }, { 0.5, 8.6, 5 }, WALNUT, "Wood", OPENING, OPEN_VERBS)
object("door_service", "Service door", "door", { 20, 4.3, -24 }, { 0.5, 8.6, 5 }, STEEL, "Metal", OPENING, OPEN_VERBS)
for _, d in { { "201", -40, 4 }, { "202", 0, 4 }, { "203", 40, 4 }, { "204", -40, -4 }, { "205", 40, -4 } } :: { { any } } do
	object(`door_{d[1]}`, `Door to {d[1]}`, "door", { d[2], 20.3, d[3] }, { 5, 8.6, 0.5 }, WALNUT, "Wood", OPENING, OPEN_VERBS)
end
-- Errand objects: harmless, but they leave the same kinds of evidence as anything else
object(
	"bell",
	"Reception bell",
	"toggle",
	{ 13, 4.2, 17 },
	{ 0.9, 0.6, 0.9 },
	BRASS,
	"Metal",
	{ "resting", "rung" },
	{ "Ring", "Ring again" },
	{ errand = "Ring the reception bell" }
)
object(
	"radio",
	"Lobby wireless",
	"toggle",
	{ -17.4, 3.4, 30.5 },
	{ 2.4, 6.6, 4 },
	WALNUT,
	"Wood",
	{ "playing the jazz hour", "tuned to the police band" },
	{ "Retune", "Retune" },
	{ errand = "Retune the lobby wireless" }
)
object(
	"portrait",
	"Founder's portrait",
	"toggle",
	{ -19.3, 7, 14 },
	{ 0.3, 5, 4 },
	BRASS,
	"Wood",
	{ "straight", "askew" },
	{ "Tilt", "Straighten" },
	{ errand = "Check behind the founder's portrait" }
)
object(
	"cabinet",
	"Spirits cabinet",
	"toggle",
	{ -58.5, 4, 34 },
	{ 2, 7.8, 5 },
	COPPER,
	"Metal",
	OPENING,
	OPEN_VERBS,
	{ errand = "Check the lounge spirits cabinet" }
)
object(
	"lamp_lounge",
	"Lounge lamp",
	"toggle",
	{ -23, 3, 38 },
	{ 1.4, 6, 1.4 },
	{ 255, 214, 150 },
	"Neon",
	{ "lit", "dark" },
	{ "Switch off", "Switch on" },
	{ errand = "See to the lounge lamp", light = true }
)
object(
	"trolley",
	"Dessert trolley",
	"toggle",
	{ 55, 2, 22 },
	{ 5, 3.8, 2.4 },
	BRASS,
	"Metal",
	{ "parked", "pushed aside" },
	{ "Push aside", "Park" },
	{ errand = "Move the dessert trolley" }
)
object(
	"projector",
	"Aurora projector",
	"toggle",
	{ -26, 3, -16 },
	{ 2.4, 5.8, 2.4 },
	STEEL,
	"Metal",
	{ "off", "running" },
	{ "Start", "Stop" },
	{ errand = "Test the theatre projector" }
)
object(
	"valve",
	"Steam valve",
	"toggle",
	{ 37.5, 4, -37.8 },
	{ 2.4, 2.4, 1 },
	BURGUNDY,
	"Metal",
	{ "shut", "venting" },
	{ "Vent", "Shut" },
	{ errand = "Vent the boiler valve" }
)
object(
	"mirror",
	"Dressing mirror",
	"toggle",
	{ -21, 21, -16 },
	{ 0.4, 7, 4 },
	STEEL,
	"Glass",
	{ "square to the wall", "turned" },
	{ "Turn", "Square" },
	{ errand = "Look behind the mirror in 204" }
)
object(
	"lamp_203",
	"Suite 203 lamp",
	"toggle",
	{ 22.5, 19, 37 },
	{ 1.4, 6, 1.4 },
	{ 255, 214, 150 },
	"Neon",
	{ "lit", "dark" },
	{ "Switch off", "Switch on" },
	{ errand = "See to the lamp in 203", light = true }
)
-- Containers
object("safe", "Manager's safe", "container", { -57.8, 2.6, -9.6 }, { 3, 5, 3 }, STEEL, "Metal", OPENING, { "Search", "Search" })
object("icebox", "Walk-in icebox", "container", { 57.5, 4, -4 }, { 4, 7.8, 5 }, STEEL, "Metal", OPENING, { "Search", "Search" })
object("trunk_theatre", "Prop trunk", "container", { -24, 1.6, -29 }, { 4, 3, 3 }, WALNUT, "Wood", OPENING, { "Search", "Search" })
object("case_202", "Travelling case", "container", { 15, 17.6, 34 }, { 4, 3, 2.4 }, BURGUNDY, "Leather", OPENING, { "Search", "Search" })
object("trunk_205", "Steamer trunk", "container", { 24, 17.8, -36 }, { 5, 3.4, 3 }, NAVY, "Leather", OPENING, { "Search", "Search" })
object("desk_201", "Writing desk", "container", { -24, 17.8, 30 }, { 4, 3.4, 7 }, WALNUT, "Wood", OPENING, { "Search", "Search" })
-- Drop points
object("planter", "Terrace planter", "drop", { -84, 2, 24 }, { 4, 4, 4 }, COPPER, "Slate", { "undisturbed", "disturbed" }, { "Reach inside", "Reach inside" })
object("crate", "Unmarked crate", "drop", { 56, 2, -54 }, { 5, 4, 4 }, WALNUT, "WoodPlanks", { "undisturbed", "disturbed" }, { "Reach inside", "Reach inside" })
-- Readables
object(
	"register",
	"Guest register",
	"read",
	{ 13, 4.2, 9 },
	{ 2.4, 0.4, 2 },
	IVORY,
	"Fabric",
	{ "closed", "open" },
	{ "Read", "Read" },
	{ document = "register" }
)
object(
	"terminal_office",
	"Vane-Orbit terminal",
	"read",
	{ -41, 4.4, -7 },
	{ 2.6, 1.8, 2 },
	GREEN,
	"Metal",
	{ "asleep", "awake" },
	{ "Read", "Read" },
	{ document = "Halcyon Holdings memo: the insurer has valued the Meridian Ledger at nine million marks. The manager is to say nothing to guests." }
)
object(
	"terminal_203",
	"Private teleprinter",
	"read",
	{ 57.5, 18.6, 14 },
	{ 3, 5, 4 },
	STEEL,
	"Metal",
	{ "asleep", "awake" },
	{ "Read", "Read" },
	{ document = "Teleprint, unsigned: 'The hotel changes hands on Thursday. Two parties have sent someone. Trust nobody who offers you a coat.'" }
)
object(
	"callsheet",
	"Theatre call sheet",
	"read",
	{ -21, 6, -22 },
	{ 0.3, 3, 2.4 },
	IVORY,
	"Fabric",
	{ "pinned", "handled" },
	{ "Read", "Read" },
	{ document = "Aurora Theatre call sheet: tonight's star has not been seen since the rain began. The understudy is wearing somebody else's shoes." }
)
-- Wardrobes: swap coats. The coat you leave behind stays on the rail, damp or not.
object(
	"wardrobe_theatre",
	"Costume rail",
	"wardrobe",
	{ -44, 4, -38 },
	{ 6, 7.8, 2.4 },
	BRASS,
	"Metal",
	{ "untouched", "rifled" },
	{ "Change coat", "Change coat" },
	{ garment = "mustard" }
)
object(
	"wardrobe_204",
	"Suite 204 wardrobe",
	"wardrobe",
	{ -30, 20.5, -38 },
	{ 6, 9, 2.4 },
	WALNUT,
	"Wood",
	{ "untouched", "rifled" },
	{ "Change coat", "Change coat" },
	{ garment = "navy" }
)
object(
	"cloakroom",
	"Lobby cloak stand",
	"wardrobe",
	{ 17.5, 4, 30 },
	{ 2, 7.8, 4 },
	BRASS,
	"Metal",
	{ "untouched", "rifled" },
	{ "Change coat", "Change coat" },
	{ garment = "ivory" }
)
-- Infrastructure
object("breaker", "Main breaker", "breaker", { 59, 6, -28 }, { 0.8, 5, 4 }, STEEL, "Metal", { "live", "tripped" }, { "Pull breaker", "Restore power" })
object("lift_1", "Lift panel (ground)", "elevator", { 17.3, 5, -34 }, { 0.4, 2, 1.2 }, BRASS, "Metal", { "idle", "used" }, { "Ride up", "Ride up" })
object("lift_2", "Lift panel (upper)", "elevator", { 17.3, 21, -34 }, { 0.4, 2, 1.2 }, BRASS, "Metal", { "idle", "used" }, { "Ride down", "Ride down" })
Hotel.objects = objects

local objectById: { [string]: ObjectSpec } = {}
for _, o in objects do
	objectById[o.id] = o
end
Hotel.objectById = objectById

---------------------------------------------------------------------------------------------
-- Walking routes for NPCs. tests/hotel.luau proves every edge is clear of walls and furniture.
---------------------------------------------------------------------------------------------
local nodes: { [string]: Node } = {}
local function node(id: string, x: number, z: number, floor: number?)
	nodes[id] = { id = id, x = x, y = ((floor or 1) - 1) * 16, z = z }
end
node("drive", 0, 66)
node("drive_e", 48, 60)
node("drive_w", -56, 60)
node("canopy", 0, 48)
node("entrance", 0, 40)
node("lobby_s", 0, 28)
node("lobby_c", 0, 12)
node("reception", 8, 12)
node("lobby_w", -10, 22)
node("lounge_door", -20, 24)
node("lounge_c", -34, 24)
node("lounge_bar", -40, 31)
node("lounge_n", -40, 13)
node("terrace_door", -60, 24)
node("terrace", -72, 24)
node("terrace_s", -72, 52)
node("rest_door", 20, 26)
node("rest_c", 38, 26)
node("rest_n", 44, 21)
node("kitchen_door", 48, 8)
node("kitchen_c", 48, 0)
node("kitchen_w", 24, -10)
node("kitchen_arch", 20, -10)
node("kitchen_m", 48, -10)
node("pantry_door", 50, -16)
node("office_side", -12, 2)
node("office_door", -20, 2)
node("office_c", -34, 2)
node("office_w", -52, -1)
node("office_safe", -53, -8.8)
node("hall_arch", 0, -4)
node("hall_n", 0, -8)
node("hall_c", 0, -24)
node("hall_e", 13, -10)
node("hall_s", -2, -36)
node("service_side", 16, -24)
node("theatre_door", -20, -36)
node("theatre_s", -27, -35)
node("theatre_c", -29.5, -24)
node("theatre_n", -30, -14)
node("service_door", 20, -24)
node("service_c", 44, -24)
node("yard_door", 40, -40)
node("service_n", 50, -20)
node("yard", 40, -47)
node("yard_e", 76, -47)
node("grounds_e", 76, 60)
node("stairs_low", -13, -6.2)
node("stairs_top", -13, -34.5, 2)
node("landing_s", 4, -35, 2)
node("landing_c", 4, -18, 2)
node("landing_arch", 4, -4, 2)
node("corridor_c", 0, 0, 2)
node("corridor_w", -40, 0, 2)
node("corridor_e", 40, 0, 2)
node("d201", -40, 4, 2)
node("r201", -40, 20, 2)
node("d202", 0, 4, 2)
node("r202", 0, 20, 2)
node("d203", 40, 4, 2)
node("r203", 40, 20, 2)
node("d204", -40, -4, 2)
node("r204", -40, -20, 2)
node("d205", 40, -4, 2)
node("r205", 40, -20, 2)
node("n201", -29, 30, 2)
node("n202", 10, 31, 2)
node("n205", 29, -31, 2)
node("n204", -30, -33, 2)
node("nicebox", 53, -4)
Hotel.nodes = nodes

-- { a, b, door the edge passes through }
Hotel.edges = {
	{ "drive", "canopy" },
	{ "drive", "drive_e" },
	{ "drive", "drive_w" },
	{ "canopy", "entrance" },
	{ "entrance", "lobby_s" },
	{ "lobby_s", "lobby_c" },
	{ "lobby_c", "reception" },
	{ "lobby_s", "lobby_w" },
	{ "lobby_c", "lobby_w" },
	{ "lobby_w", "lounge_door" },
	{ "lounge_door", "lounge_c" },
	{ "lounge_c", "lounge_bar" },
	{ "lounge_c", "lounge_n" },
	{ "lounge_c", "terrace_door" },
	{ "terrace_door", "terrace" },
	{ "terrace", "terrace_s" },
	{ "terrace_s", "drive_w" },
	{ "lobby_s", "rest_door" },
	{ "rest_door", "rest_c" },
	{ "rest_c", "rest_n" },
	{ "rest_n", "kitchen_door" },
	{ "kitchen_door", "kitchen_c" },
	{ "kitchen_c", "nicebox" },
	{ "kitchen_c", "kitchen_m" },
	{ "kitchen_m", "kitchen_w" },
	{ "kitchen_w", "kitchen_arch" },
	{ "kitchen_m", "pantry_door" },
	{ "pantry_door", "service_n" },
	{ "service_n", "service_c" },
	{ "kitchen_arch", "hall_e" },
	{ "hall_e", "hall_n" },
	{ "lobby_c", "hall_arch" },
	{ "hall_arch", "hall_n" },
	{ "hall_n", "hall_c" },
	{ "lobby_w", "office_side" },
	{ "office_side", "office_door", "door_office" },
	{ "office_door", "office_c", "door_office" },
	{ "office_c", "office_w" },
	{ "office_w", "office_safe" },
	{ "hall_c", "hall_s" },
	{ "hall_s", "theatre_door" },
	{ "theatre_door", "theatre_s" },
	{ "theatre_s", "theatre_c" },
	{ "theatre_c", "theatre_n" },
	{ "hall_c", "service_side" },
	{ "service_side", "service_door", "door_service" },
	{ "service_door", "service_c", "door_service" },
	{ "service_c", "yard_door" },
	{ "yard_door", "yard" },
	{ "yard", "yard_e" },
	{ "yard_e", "grounds_e" },
	{ "grounds_e", "drive_e" },
	{ "hall_n", "stairs_low" },
	{ "stairs_low", "stairs_top" },
	{ "stairs_top", "landing_s" },
	{ "landing_s", "landing_c" },
	{ "landing_c", "landing_arch" },
	{ "landing_arch", "corridor_c" },
	{ "corridor_c", "corridor_w" },
	{ "corridor_c", "corridor_e" },
	{ "corridor_w", "d201", "door_201" },
	{ "d201", "r201", "door_201" },
	{ "corridor_c", "d202", "door_202" },
	{ "d202", "r202", "door_202" },
	{ "corridor_e", "d203", "door_203" },
	{ "d203", "r203", "door_203" },
	{ "corridor_w", "d204", "door_204" },
	{ "d204", "r204", "door_204" },
	{ "corridor_e", "d205", "door_205" },
	{ "d205", "r205", "door_205" },
	{ "r201", "n201" },
	{ "r202", "n202" },
	{ "r205", "n205" },
	{ "r204", "n204" },
} :: { { string } }

-- Where guests like to be; "favours the ..." clues are drawn from this list.
Hotel.haunts = {
	{ zone = "lobby", nodes = { "lobby_w", "reception", "lobby_s" } },
	{ zone = "lounge", nodes = { "lounge_c", "lounge_bar", "lounge_n" } },
	{ zone = "restaurant", nodes = { "rest_c", "rest_n" } },
	{ zone = "theatre", nodes = { "theatre_c", "theatre_n" } },
	{ zone = "terrace", nodes = { "terrace" } },
	{ zone = "corridor", nodes = { "corridor_w", "corridor_e", "r201", "r203" } },
	{ zone = "canopy", nodes = { "canopy", "drive" } },
}

-- Where new arrivals stand
Hotel.spawns = {}
for i = 0, 27 do
	table.insert(Hotel.spawns, { x = -21 + (i % 7) * 7, y = 0, z = 57 + math.floor(i / 7) * 4 })
end

return Hotel
