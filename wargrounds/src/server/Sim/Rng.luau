--!strict
-- Seeded random streams. Every system draws from its own labelled stream, so adding a
-- roll to one system never changes the results of another, and a match seed replays exactly.
local Rng = {}
Rng.__index = Rng

export type Rng = typeof(setmetatable({} :: { state: number }, Rng))

local function hash(text: string): number
	local h = 2166136261
	for i = 1, #text do
		h = bit32.bxor(h, string.byte(text, i))
		-- FNV prime 16777619 = 2^24 + 403, split so doubles stay exact
		h = (h * 403 + bit32.lshift(bit32.band(h, 0xFF), 24)) % 4294967296
	end
	return h
end

function Rng.derive(seed: number, label: string): Rng
	local state = hash(`{seed}:{label}`)
	local self = setmetatable({ state = if state == 0 then 1 else state }, Rng)
	for _ = 1, 4 do
		self:unit()
	end
	return self
end

function Rng.unit(self: Rng): number -- [0, 1)
	local s = self.state
	s = bit32.bxor(s, bit32.lshift(s, 13))
	s = bit32.bxor(s, bit32.rshift(s, 17))
	s = bit32.bxor(s, bit32.lshift(s, 5))
	self.state = s
	return s / 4294967296
end

function Rng.range(self: Rng, low: number, high: number): number
	return low + (high - low) * self:unit()
end

function Rng.int(self: Rng, low: number, high: number): number
	return low + math.floor(self:unit() * (high - low + 1))
end

function Rng.chance(self: Rng, p: number): boolean
	return self:unit() < p
end

function Rng.pick<T>(self: Rng, list: { T }): T
	return list[self:int(1, #list)]
end

function Rng.shuffled<T>(self: Rng, list: { T }): { T }
	local copy = table.clone(list)
	for i = #copy, 2, -1 do
		local j = self:int(1, i)
		copy[i], copy[j] = copy[j], copy[i]
	end
	return copy
end

return Rng
