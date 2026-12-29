--!strict
-- The only requests a client may make, and the exact shape of each. Everything else about
-- the world (prompts, targets, hits) is decided on the server.
local Protocol = {}

type Check = (value: any) -> boolean
local function text(value: any): boolean
	return type(value) == "string" and #value <= 40
end
local function number(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < 10000
end
local function flag(value: any): boolean
	return type(value) == "boolean"
end

Protocol.ACTIONS = {
	ready = {},
	run = { on = flag },
	examineFloor = {},
	strike = {},
	envelope = {},
	coil = { x = number, y = number, z = number },
	answer = { id = number, choice = text },
	introduce = { name = text },
	accuse = { subject = text, case = text },
} :: { [string]: { [string]: Check } }

-- Returns a fresh table holding only the expected fields, or nil if anything is off.
function Protocol.clean(action: any, args: any): { [string]: any }?
	local shape = if type(action) == "string" then Protocol.ACTIONS[action] else nil
	if not shape then
		return nil
	end
	local source: { [string]: any } = if type(args) == "table" then args else {}
	local clean: { [string]: any } = {}
	for key, check in shape do
		if not check(source[key]) then
			return nil
		end
		clean[key] = source[key]
	end
	return clean
end

return Protocol
