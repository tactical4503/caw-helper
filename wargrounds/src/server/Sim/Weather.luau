--!strict
-- The whole evening's weather is decided by the seed. Lightning can trip the breaker,
-- which darkens the hotel, which degrades what witnesses see.
local Rng = require("./Rng")

export type Phase = { name: string, from: number, to: number, rain: number }
export type Forecast = { phases: { Phase }, strikes: { { at: number, trips: boolean } } }

local Weather = {}

local KINDS = {
	{ name = "Drizzle", rain = 0.4 },
	{ name = "Steady rain", rain = 0.7 },
	{ name = "Thunderstorm", rain = 1 },
	{ name = "Lull", rain = 0 },
}

function Weather.forecast(seed: number, duration: number): Forecast
	local rng = Rng.derive(seed, "weather")
	local phases: { Phase }, strikes = {}, {}
	local t, last = 0, 0
	while t < duration do
		local index = if t == 0 then 2 else rng:int(1, 4)
		if index == last then
			index = index % 4 + 1
		end
		last = index
		local kind = KINDS[index]
		local to = t + (if kind.rain == 0 then rng:range(25, 45) else rng:range(60, 110))
		table.insert(phases, { name = kind.name, from = t, to = to, rain = kind.rain })
		if kind.name == "Thunderstorm" then
			local s = t + rng:range(6, 16)
			while s < to do
				table.insert(strikes, { at = s, trips = rng:chance(0.22) })
				s += rng:range(9, 22)
			end
		end
		t = to
	end
	return { phases = phases, strikes = strikes }
end

function Weather.at(forecast: Forecast, t: number): Phase
	for _, phase in forecast.phases do
		if t < phase.to then
			return phase
		end
	end
	return forecast.phases[#forecast.phases]
end

return Weather
