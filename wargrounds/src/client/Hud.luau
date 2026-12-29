--!strict
-- Always-on instruments: clock and barometer, condition, actions, whispers and announcements.
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Theme = require("./Theme")

export type Hud = {
	gui: ScreenGui,
	setPhase: (name: string, endsAt: number) -> (),
	setWeather: (name: string) -> (),
	setVitals: (v: any) -> (),
	toast: (text: string) -> (),
	announce: (text: string) -> (),
	question: (q: any) -> (),
	tick: () -> (),
	buttons: { [string]: TextButton },
}
export type Actions = { [string]: () -> () }

local Hud = {}

function Hud.new(playerGui: Instance, actions: Actions, reply: (id: number, choice: string) -> ()): Hud
	local gui = Theme.new("ScreenGui", playerGui, { Name = "WargroundsHud", ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 1 })
	-- Whispers and questions must stay visible over an open notebook (DisplayOrder 2).
	local calls = Theme.new("ScreenGui", playerGui, { Name = "WargroundsCalls", ResetOnSpawn = false, DisplayOrder = 4 })
	local phaseName, endsAt = "lobby", 0
	local camera = Workspace.CurrentCamera
	-- Phones get their own arrangement: actions in two columns at the top right, clear of the jump
	-- button and thumbstick. On larger screens the chat window owns the top left, so nothing goes there.
	local compact = camera ~= nil and camera.ViewportSize.Y < 500
	local keyboard = UserInputService.KeyboardEnabled

	-- Barometer plate, top centre
	local plate = Theme.new("Frame", gui, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(212, 58),
		BackgroundColor3 = Theme.night,
		BackgroundTransparency = 0.1,
	})
	Theme.corner(plate, 6)
	Theme.stroke(plate, Theme.brass, 1.5)
	local clock = Theme.label(plate, "--:--", 26, Theme.heading, Theme.ivory, {
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.fromOffset(0, 5),
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local weather = Theme.label(plate, "Awaiting guests", 13, Theme.typed, Theme.brass, {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.fromOffset(0, 36),
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	-- Condition card
	local card = Theme.new("Frame", gui, {
		AnchorPoint = Vector2.new(if compact then 0 else 1, 0),
		Position = if compact then UDim2.new(0, 10, 0, 44) else UDim2.new(1, -10, 0, 8),
		Size = UDim2.fromOffset(178, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.ivory,
		BackgroundTransparency = 0.06,
		Visible = false,
	})
	Theme.corner(card, 4)
	Theme.pad(card, 10, 8)
	Theme.list(card, 3)
	local bar = Theme.new("Frame", card, { Size = UDim2.new(1, 0, 0, 5), BackgroundColor3 = Theme.card })
	local fill = Theme.new("Frame", bar, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.burgundy })
	local status = Theme.label(card, "", 14, Theme.typed, Theme.ink)

	-- Actions, right edge
	local column = Theme.new("Frame", gui, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, if compact then 8 else 128),
		Size = UDim2.fromOffset(if compact then 186 else 132, if compact then 114 else 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
	})
	if compact then
		Theme.new(
			"UIGridLayout",
			column,
			{ CellSize = UDim2.new(0.5, -3, 0, 34), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }
		)
	else
		Theme.list(column, 6)
	end
	local buttons: { [string]: TextButton } = {}
	local order = 0
	local function add(key: string, words: string, hint: string, background: Color3, foreground: Color3)
		order += 1
		local text = if keyboard then `{words}  [{hint}]` else words
		buttons[key] = Theme.button(column, text, background, foreground, { LayoutOrder = order, TextSize = if compact then 12 else 15 }, function()
			actions[key]()
		end)
	end
	add("notebook", "Notebook", "N", Theme.ivory, Theme.ink)
	add("examineFloor", "Examine floor", "Q", Theme.ivory, Theme.ink)
	add("run", "Hurry", "Shift", Theme.night, Theme.ivory)
	add("envelope", "Slip envelope", "G", Theme.brass, Theme.ink)
	add("strike", "Strike", "V", Theme.burgundy, Theme.ivory)
	add("coil", "Coil pistol", "R", Theme.burgundy, Theme.ivory)

	-- Whispers, lower centre
	local whispers = Theme.new("Frame", calls, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -96),
		Size = UDim2.new(0.6, 0, 0, 150),
		BackgroundTransparency = 1,
	})
	Theme.new("UISizeConstraint", whispers, { MaxSize = Vector2.new(520, 200) })
	Theme.list(whispers, 5).VerticalAlignment = Enum.VerticalAlignment.Bottom
	local counter = 0
	local function toast(text: string)
		counter += 1
		local line = Theme.label(whispers, Theme.sentence(text), 16, Theme.typed, Theme.ivory, {
			BackgroundColor3 = Theme.night,
			BackgroundTransparency = 0.18,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = counter,
		})
		Theme.pad(line, 10, 6)
		Theme.corner(line, 4)
		task.delay(6 + #text * 0.03, function()
			Theme.fade(line, 0.5, { TextTransparency = 1, BackgroundTransparency = 1 })
			task.wait(0.5)
			line:Destroy()
		end)
	end

	-- House announcements, under the barometer
	local banner = Theme.label(gui, "", 17, Theme.heading, Theme.ink, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 76),
		Size = UDim2.new(0.56, 0, 0, 0),
		BackgroundColor3 = Theme.card,
		BackgroundTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
	})
	Theme.new("UISizeConstraint", banner, { MaxSize = Vector2.new(480, 120) })
	Theme.pad(banner, 14, 9)
	Theme.stroke(banner, Theme.burgundy, 1)
	local bannerId = 0
	local function announce(text: string)
		bannerId += 1
		local mine = bannerId
		banner.Text = text
		banner.Visible = true
		task.delay(7, function()
			if bannerId == mine then
				banner.Visible = false
			end
		end)
	end

	-- Someone has asked what you saw
	local asking: Frame? = nil
	local function question(q: any)
		if asking then
			asking:Destroy()
		end
		local panel: Frame = Theme.new("Frame", calls, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(0.8, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme.ivory,
		})
		asking = panel
		Theme.new("UISizeConstraint", panel, { MaxSize = Vector2.new(400, 420) })
		Theme.corner(panel, 5)
		Theme.stroke(panel, Theme.brass, 2)
		Theme.pad(panel, 16, 14)
		Theme.list(panel, 8)
		Theme.label(panel, "You are asked what you saw", 20, Theme.heading, Theme.burgundy, { LayoutOrder = 1 })
		Theme.label(panel, `By {q.from}.`, 14, Theme.typed, Theme.faded, { LayoutOrder = 2 })
		local function choice(index: number, text: string, value: string, background: Color3)
			local button = Theme.button(panel, text, background, Theme.ivory, { LayoutOrder = index, Size = UDim2.new(1, 0, 0, 58), TextSize = 14 }, function()
				reply(q.id, value)
				panel:Destroy()
			end)
			Theme.pad(button, 8, 4)
		end
		if q.truth then
			choice(3, `Tell the truth: {q.truth}`, "truth", Theme.teal)
		end
		choice(4, "Say you saw nothing", "nothing", Theme.night)
		choice(5, "Invent a convincing story", "mislead", Theme.burgundy)
		task.delay(q.seconds, function()
			if panel.Parent then
				panel:Destroy()
			end
		end)
	end

	return {
		gui = gui,
		buttons = buttons,
		toast = toast,
		announce = announce,
		question = question,
		setPhase = function(name, at)
			phaseName, endsAt = name, at
			card.Visible = name == "match"
			column.Visible = name == "match"
			if name == "lobby" then
				weather.Text = "Until the doors open"
			elseif name == "results" then
				weather.Text = "Checkout"
			end
		end,
		setWeather = function(name)
			if phaseName == "match" then
				weather.Text = name
			end
		end,
		setVitals = function(v)
			Theme.fade(fill, 0.25, { Size = UDim2.fromScale(math.clamp(v.health / 100, 0, 1), 1) })
			local lines = { v.wet, `Evidence: {v.evidence}   Accusations: {v.accusations}` }
			if v.state == "downed" then
				table.insert(lines, 1, "DOWN: wait for help")
			end
			if v.carrying ~= "" then
				table.insert(lines, `Carrying: {v.carrying}`)
			end
			status.Text = table.concat(lines, "\n")
			buttons.coil.Text = `Coil pistol{if keyboard then "  [R]" else ""}  {v.charges}/2`
			buttons.envelope.Visible = v.envelope
		end,
		tick = function()
			local left = math.max(0, math.ceil(endsAt - Workspace:GetServerTimeNow()))
			clock.Text = string.format("%d:%02d", left // 60, left % 60)
		end,
	}
end

return Hud
