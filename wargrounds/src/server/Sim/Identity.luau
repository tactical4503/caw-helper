--!strict
-- Nobody picks a class. What you did this evening decides what people start calling you.
local Identity = {}

local TITLES = {
	{ title = "Assassin", needs = { contract = 1, takedown = 1 } },
	{ title = "Ghost Courier", needs = { contract = 1 } },
	{ title = "Investigator", needs = { solved = 1 } },
	{ title = "Smuggler", needs = { delivery = 1 } },
	{ title = "Protector", needs = { warded = 1 } },
	{ title = "Good Samaritan", needs = { revive = 1 } },
	{ title = "Menace", needs = { unsanctioned = 1 } },
	{ title = "Impostor", needs = { lie = 1, disguise = 1 } },
	{ title = "Double Agent", needs = { lie = 2 } },
	{ title = "Informant", needs = { testimony = 3 } },
	{ title = "Opportunist", needs = { theft = 1 } },
	{ title = "Engineer", needs = { breaker = 1 } },
	{ title = "Civilian Specialist", needs = { errand = 2 } },
}

function Identity.titles(deeds: { [string]: number }): { string }
	local earned = {}
	for _, t in TITLES do
		local ok = true
		for deed, count in t.needs :: { [string]: number } do
			if (deeds[deed] or 0) < count then
				ok = false
			end
		end
		if ok then
			table.insert(earned, t.title)
		end
	end
	if #earned == 0 then
		earned[1] = "Hotel Guest"
	end
	return earned
end

-- Two separate standings: neither is simply good or bad.
function Identity.standing(deeds: { [string]: number }): { public: number, underworld: number }
	local function d(k: string): number
		return deeds[k] or 0
	end
	return {
		public = d("solved") * 3 + d("revive") * 2 + d("errand") + d("warded") * 2 - d("unsanctioned") * 3 - d("falseAccusation") * 2,
		underworld = d("contract") * 3 + d("delivery") * 2 + d("theft") + d("lie") + d("disguise") - d("solved"),
	}
end

return Identity
