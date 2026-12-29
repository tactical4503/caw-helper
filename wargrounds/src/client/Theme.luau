--!strict
-- Mid-century stationery and brass instrument panels: ivory card, burgundy ink, thin gold rules.
local TweenService = game:GetService("TweenService")

local Theme = {}

Theme.ivory = Color3.fromRGB(240, 230, 208)
Theme.card = Color3.fromRGB(226, 213, 184)
Theme.ink = Color3.fromRGB(46, 32, 34)
Theme.faded = Color3.fromRGB(104, 84, 74)
Theme.burgundy = Color3.fromRGB(116, 28, 46)
Theme.brass = Color3.fromRGB(196, 154, 78)
Theme.night = Color3.fromRGB(24, 28, 44)
Theme.teal = Color3.fromRGB(30, 96, 98)

Theme.heading = Enum.Font.JosefinSans
Theme.typed = Enum.Font.SpecialElite
Theme.body = Enum.Font.Merriweather

-- new("TextLabel", parent, { Text = "..." })
function Theme.new(class: string, parent: Instance?, props: { [string]: any }): any
	local instance = Instance.new(class :: any) :: any
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
	end
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

function Theme.label(parent: Instance, text: string, size: number, font: Enum.Font, color: Color3, props: { [string]: any }?): TextLabel
	local label = Theme.new("TextLabel", nil, {
		BackgroundTransparency = 1,
		Text = text,
		TextSize = size,
		Font = font,
		TextColor3 = color,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	})
	for key, value in props or {} do
		(label :: any)[key] = value
	end
	label.Parent = parent
	return label
end

function Theme.sentence(text: string): string
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

function Theme.stroke(parent: Instance, color: Color3, thickness: number)
	Theme.new("UIStroke", parent, { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

function Theme.corner(parent: Instance, radius: number)
	Theme.new("UICorner", parent, { CornerRadius = UDim.new(0, radius) })
end

function Theme.pad(parent: Instance, x: number, y: number)
	Theme.new("UIPadding", parent, {
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y),
		PaddingBottom = UDim.new(0, y),
	})
end

function Theme.list(parent: Instance, gap: number, horizontal: boolean?): UIListLayout
	return Theme.new("UIListLayout", parent, {
		Padding = UDim.new(0, gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
	})
end

function Theme.button(parent: Instance, text: string, background: Color3, foreground: Color3, props: { [string]: any }?, onClick: () -> ()): TextButton
	local button = Theme.new("TextButton", nil, {
		Text = text,
		TextSize = 16,
		Font = Theme.heading,
		TextColor3 = foreground,
		BackgroundColor3 = background,
		AutoButtonColor = true,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 44),
	})
	Theme.corner(button, 4)
	for key, value in props or {} do
		(button :: any)[key] = value
	end
	button.Activated:Connect(onClick)
	button.Parent = parent
	return button
end

function Theme.fade(instance: Instance, seconds: number, goal: { [string]: any })
	TweenService:Create(instance, TweenInfo.new(seconds, Enum.EasingStyle.Sine), goal):Play()
end

-- A sole pattern drawn from its 5x9 diagram.
function Theme.sole(parent: Instance, rows: { string }, cell: number, color: Color3): Frame
	local frame = Theme.new("Frame", parent, { BackgroundTransparency = 1, Size = UDim2.fromOffset(5 * cell, 9 * cell) })
	for r, row in rows do
		for c = 1, 5 do
			if string.sub(row, c, c) == "#" then
				Theme.new("Frame", frame, {
					BackgroundColor3 = color,
					Size = UDim2.fromOffset(cell - 1, cell - 1),
					Position = UDim2.fromOffset((c - 1) * cell, (r - 1) * cell),
				})
			end
		end
	end
	return frame
end

return Theme
