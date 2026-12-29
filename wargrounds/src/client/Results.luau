--!strict
-- Checkout: the one moment the truth is told.
local Theme = require("./Theme")
local Results = {}

function Results.show(playerGui: Instance, data: any): ScreenGui
	local gui = Theme.new("ScreenGui", playerGui, { Name = "WargroundsResults", ResetOnSpawn = false, DisplayOrder = 3 })
	local sheet = Theme.new(
		"Frame",
		gui,
		{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromScale(0.94, 0.8), BackgroundColor3 = Theme.ivory }
	)
	Theme.new("UISizeConstraint", sheet, { MaxSize = Vector2.new(820, 540) })
	Theme.corner(sheet, 6)
	Theme.stroke(sheet, Theme.brass, 3)
	Theme.label(sheet, "CHECKOUT", 30, Theme.heading, Theme.burgundy, { Position = UDim2.fromOffset(0, 12), TextXAlignment = Enum.TextXAlignment.Center })
	Theme.button(
		sheet,
		"X",
		Theme.burgundy,
		Theme.ivory,
		{ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(40, 40) },
		function()
			gui:Destroy()
		end
	)
	local page = Theme.new("ScrollingFrame", sheet, {
		Position = UDim2.fromOffset(18, 58),
		Size = UDim2.new(1, -36, 1, -72),
		BackgroundTransparency = 1,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Theme.brass,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	})
	Theme.list(page, 8)
	for index, c in data.cast do
		local row = Theme.new("Frame", page, {
			Size = UDim2.new(1, -10, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Theme.card,
			BackgroundTransparency = 0.35,
			LayoutOrder = index,
		})
		Theme.pad(row, 12, 8)
		Theme.list(row, 3)
		Theme.label(row, `{c.name}: {table.concat(c.titles, ", ")}`, 19, Theme.heading, Theme.burgundy, { LayoutOrder = 1 })
		Theme.label(
			row,
			`{c.objective}: {if c.status == "fulfilled" then "fulfilled" else "not fulfilled"}.  Score {c.score}.  Public standing {c.standing.public}, underworld {c.standing.underworld}.\nLast seen as {c.look}.`,
			14,
			Theme.typed,
			Theme.ink,
			{ LayoutOrder = 2 }
		)
	end
	Theme.label(page, "What really happened", 20, Theme.heading, Theme.teal, { LayoutOrder = 100 })
	for index, e in data.chronicle do
		Theme.label(page, string.format("%d:%02d   %s", e.at // 60, math.floor(e.at % 60), e.text), 14, Theme.typed, Theme.ink, { LayoutOrder = 100 + index })
	end
	return gui
end

return Results
