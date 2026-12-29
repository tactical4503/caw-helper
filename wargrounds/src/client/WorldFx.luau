--!strict
-- Purely visual, purely local: rain, lightning, wet footprints and coil discharges.
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Hotel = require("@game/ReplicatedStorage/WARGROUNDS/Hotel")
local Theme = require("./Theme")

export type WorldFx = {
	setRain: (amount: number) -> (),
	lightning: () -> (),
	addPrint: (p: any) -> (),
	removePrints: (ids: { number }) -> (),
	shot: (from: Vector3, to: Vector3) -> (),
	tick: (dt: number) -> (),
	reset: () -> (),
}
type Mark = { parts: { Part }, strength: number, life: number, age: number }

local WorldFx = {}

function WorldFx.new(): WorldFx
	local folder = Theme.new("Folder", Workspace, { Name = "LocalFx" })
	local cloud = Theme.new("Part", folder, {
		Name = "Rain",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.new(90, 1, 90),
	})
	local emitter = Theme.new("ParticleEmitter", cloud, {
		EmissionDirection = Enum.NormalId.Bottom,
		Rate = 0,
		Speed = NumberRange.new(70, 85),
		Lifetime = NumberRange.new(0.75, 0.9),
		Size = NumberSequence.new(0.22),
		Transparency = NumberSequence.new(0.45),
		Color = ColorSequence.new(Color3.fromRGB(176, 196, 220)),
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		LightInfluence = 0.4,
	})
	local rain = 0
	local marks: { [number]: Mark } = {}

	local function paint(mark: Mark)
		local s = mark.strength * math.clamp(1 - mark.age / mark.life, 0, 1)
		for _, p in mark.parts do
			p.Transparency = 1 - 0.6 * s
		end
	end
	local function erase(id: number)
		local mark = marks[id]
		if mark then
			marks[id] = nil
			for _, p in mark.parts do
				p:Destroy()
			end
		end
	end

	return {
		setRain = function(amount)
			rain = amount
		end,
		lightning = function()
			local before = Lighting.ExposureCompensation
			Lighting.ExposureCompensation = 1.6
			task.wait(0.07)
			Lighting.ExposureCompensation = before
			task.wait(0.09)
			Lighting.ExposureCompensation = 0.9
			task.wait(0.05)
			Lighting.ExposureCompensation = 0
		end,
		-- Heel and sole only. The pattern is not in this message: you have to examine it.
		addPrint = function(p)
			erase(p.id)
			local at = CFrame.new(p.x, p.y + 0.22, p.z) * CFrame.Angles(0, p.yaw, 0)
			local parts = {}
			for _, shape in { { -0.25, 0.75 }, { 0.42, 0.4 } } do
				table.insert(
					parts,
					Theme.new("Part", folder, {
						Name = "WetPrint",
						Anchored = true,
						CanCollide = false,
						CanQuery = false,
						CanTouch = false,
						CastShadow = false,
						Size = Vector3.new(0.46, 0.03, shape[2]),
						CFrame = at * CFrame.new(0, 0, shape[1]),
						Color = Color3.fromRGB(24, 28, 36),
						Material = Enum.Material.Glass,
					})
				)
			end
			local mark: Mark = { parts = parts, strength = p.strength, life = p.life, age = p.age }
			marks[p.id] = mark
			paint(mark)
		end,
		removePrints = function(ids)
			for _, id in ids do
				erase(id)
			end
		end,
		shot = function(from, to)
			local length = (to - from).Magnitude
			if length < 0.1 then
				return
			end
			local beam = Theme.new("Part", folder, {
				Name = "CoilArc",
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.Neon,
				Color = Color3.fromRGB(255, 196, 120),
				Size = Vector3.new(0.14, 0.14, length),
				CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -length / 2),
			})
			Theme.fade(beam, 0.35, { Transparency = 1 })
			task.delay(0.4, function()
				beam:Destroy()
			end)
		end,
		tick = function(dt)
			local camera = Workspace.CurrentCamera
			if camera then
				local p = camera.CFrame.Position
				local zone = Hotel.zoneAt(p.X, p.Y, p.Z)
				local above = p.Y > 33
				cloud.CFrame = CFrame.new(p.X, p.Y + 34, p.Z)
				emitter.Rate = if (zone.exterior and not zone.covered) or above then rain * 900 else 0
			end
			for _, mark in marks do
				mark.age += dt
				paint(mark)
			end
		end,
		reset = function()
			for id in table.clone(marks) do
				erase(id)
			end
		end,
	}
end

return WorldFx
