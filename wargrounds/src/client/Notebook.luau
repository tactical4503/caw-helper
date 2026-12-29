--!strict
-- The dossier and casebook. It records what you have learned and lets you lay soles side by side;
-- it never draws a conclusion for you.
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local Theme = require("./Theme")

type Note = { category: string, title: string, lines: { string }, at: number, subject: string?, footwear: { string }?, residue: { string }? }
type Case = { id: string, title: string, place: string, solved: boolean }
export type Notebook = {
	toggle: () -> (),
	setOpen: (open: boolean) -> (),
	isOpen: () -> boolean,
	setDossier: (d: any) -> (),
	addNote: (note: any) -> (),
	setCase: (case: any) -> (),
	reset: () -> (),
}

local TABS = { "Dossier", "Evidence", "People", "Testimony", "Documents", "Compare", "Accuse" }
local Notebook = {}

function Notebook.new(playerGui: Instance, act: (action: string, args: any) -> ()): Notebook
	local gui = Theme.new("ScreenGui", playerGui, { Name = "WargroundsNotebook", ResetOnSpawn = false, DisplayOrder = 2, Enabled = false })
	local book = Theme.new(
		"Frame",
		gui,
		{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.94, 0.86), BackgroundColor3 = Theme.ivory }
	)
	Theme.new("UISizeConstraint", book, { MaxSize = Vector2.new(760, 540) })
	Theme.corner(book, 6)
	Theme.stroke(book, Theme.burgundy, 2)
	local inner = Theme.new("Frame", book, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1 })
	Theme.stroke(inner, Theme.brass, 1)

	-- Tabs run down the left on wide screens and wrap along the top on narrow ones.
	local tabs = Theme.new("Frame", inner, { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -66, 0, 76), BackgroundTransparency = 1 })
	Theme.new("UIGridLayout", tabs, { CellSize = UDim2.new(0.25, -6, 0, 34), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local page = Theme.new("ScrollingFrame", inner, {
		Position = UDim2.fromOffset(10, 94),
		Size = UDim2.new(1, -20, 1, -104),
		BackgroundTransparency = 1,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Theme.brass,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	})

	local current = "Dossier"
	local notes: { Note }, cases: { Case }, dossier = {}, {}, nil :: any
	local chosenCase: string?, chosenSubject: string? = nil, nil
	local tabButtons: { [string]: TextButton } = {}
	local render: () -> ()

	local function setOpen(open: boolean)
		gui.Enabled = open
		if open then
			render()
		end
	end
	Theme.button(
		inner,
		"X",
		Theme.burgundy,
		Theme.ivory,
		{ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 10), Size = UDim2.fromOffset(40, 40) },
		function()
			setOpen(false)
		end
	)

	local function block(order: number, background: Color3?): Frame
		local frame = Theme.new("Frame", page, {
			Size = UDim2.new(1, -10, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = order,
			BackgroundColor3 = background or Theme.card,
			BackgroundTransparency = if background then 0 else 0.35,
		})
		Theme.pad(frame, 12, 9)
		Theme.list(frame, 4)
		return frame
	end
	local function stamp(at: number): string
		return string.format("%d:%02d", at // 60, math.floor(at % 60))
	end

	local function drawDossier()
		if not dossier then
			Theme.label(page, "Your dossier will be under the door when the evening begins.", 16, Theme.typed, Theme.faded)
			return
		end
		local identity = block(1)
		Theme.label(identity, `Tonight you are {dossier.name}`, 22, Theme.heading, Theme.burgundy, { LayoutOrder = 1 })
		Theme.label(
			identity,
			`{Theme.sentence(Catalog.describe(dossier.look))}. Shoes by {Catalog.FOOTWEAR[dossier.look.footwear].maker} ({dossier.look.footwear} sole).{if dossier.look.gloves
				then " Gloved."
				else ""}`,
			14,
			Theme.typed,
			Theme.ink,
			{ LayoutOrder = 2 }
		)
		for index, o in { dossier.objective or false, dossier.errands or false } :: { any } do
			if not o then
				continue
			end
			local frame = block(index + 1)
			local suffix = if o.status == "fulfilled" then "  FULFILLED" elseif o.status == "failed" then "  CLOSED" else ""
			Theme.label(frame, o.title .. suffix, 20, Theme.heading, if index == 1 then Theme.burgundy else Theme.teal, { LayoutOrder = 1 })
			Theme.label(frame, o.brief, 14, Theme.body, Theme.ink, { LayoutOrder = 2 })
			for i, clue in o.clues do
				Theme.label(frame, `- {clue}`, 15, Theme.typed, Theme.ink, { LayoutOrder = 2 + i })
			end
			for i, t in o.tasks do
				Theme.label(
					frame,
					`{if t.done then "[done]" else "[    ]"}  {t.text}`,
					15,
					Theme.typed,
					if t.done then Theme.faded else Theme.ink,
					{ LayoutOrder = 10 + i }
				)
			end
			if o.need > 1 then
				Theme.label(frame, `{o.count} of {o.need}`, 14, Theme.heading, Theme.faded, { LayoutOrder = 30 })
			end
		end
		-- Borrow any name you have read in the register
		local names: { string } = { dossier.name }
		for _, n in notes do
			if n.category == "Documents" and n.title == "Guest register" then
				names = {}
				for _, line in n.lines do
					table.insert(names, string.split(line, ",")[1])
				end
			end
		end
		local frame = block(5)
		Theme.label(frame, "Introduce yourself to those nearby as...", 18, Theme.heading, Theme.teal, { LayoutOrder = 1 })
		if #names == 1 then
			Theme.label(frame, "Read the guest register at reception to borrow other names.", 13, Theme.typed, Theme.faded, { LayoutOrder = 2 })
		end
		local grid = Theme.new("Frame", frame, { Size = UDim2.new(1, 0, 0, math.ceil(#names / 3) * 38), BackgroundTransparency = 1, LayoutOrder = 3 })
		Theme.new("UIGridLayout", grid, { CellSize = UDim2.new(1 / 3, -6, 0, 32), CellPadding = UDim2.fromOffset(6, 6) })
		for _, name in names do
			Theme.button(grid, name, if name == dossier.name then Theme.teal else Theme.night, Theme.ivory, { TextSize = 13 }, function()
				act("introduce", { name = name })
				setOpen(false)
			end)
		end
	end

	local EMPTY = {
		Evidence = "Nothing yet. Inspect objects (F), and examine wet floors (Q).",
		People = "Nobody yet. Study a guest (hold F). Get close to see their shoes.",
		Testimony = "Nobody has told you anything. Ask guests what they saw (E).",
		Documents = "Nothing read. Start with the register at reception.",
	} :: { [string]: string }

	local function drawNotes(category: string)
		local any = false
		for i = #notes, 1, -1 do
			local n = notes[i]
			if n.category ~= category then
				continue
			end
			any = true
			local frame = block(#notes - i)
			Theme.label(frame, `{n.title}   {stamp(n.at)}`, 17, Theme.heading, Theme.burgundy, { LayoutOrder = 1 })
			Theme.label(frame, table.concat(n.lines, "\n"), 14, Theme.typed, Theme.ink, { LayoutOrder = 2 })
			if n.footwear then
				local row = Theme.new("Frame", frame, { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, LayoutOrder = 3 })
				Theme.list(row, 18, true)
				for _, pattern in n.footwear do
					Theme.sole(row, Catalog.FOOTWEAR[pattern].rows, 6, Theme.ink)
				end
			end
		end
		if not any then
			Theme.label(page, EMPTY[category], 16, Theme.typed, Theme.faded)
		end
	end

	-- Every sole in the catalogue, with whatever in your notes could match it.
	local function drawCompare()
		Theme.label(
			page,
			"Lay your findings against the cobblers' catalogue. Several guests may share a shoe.",
			14,
			Theme.body,
			Theme.faded,
			{ LayoutOrder = 0 }
		)
		for index, pattern in Catalog.FOOTWEAR_ORDER do
			local frame = Theme.new("Frame", page, {
				Size = UDim2.new(1, -10, 0, 92),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = index,
				BackgroundColor3 = Theme.card,
				BackgroundTransparency = 0.35,
			})
			Theme.pad(frame, 12, 9)
			Theme.sole(frame, Catalog.FOOTWEAR[pattern].rows, 8, Theme.burgundy)
			local found = {}
			for _, n in notes do
				if n.footwear and table.find(n.footwear, pattern) then
					table.insert(found, `{n.title}{if #n.footwear > 1 then " (possible)" else ""}, {stamp(n.at)}`)
				end
			end
			local text = Theme.label(
				frame,
				`{pattern}, by {Catalog.FOOTWEAR[pattern].maker}\n{if #found > 0 then table.concat(found, "\n") else "No matches in your notes."}`,
				14,
				Theme.typed,
				Theme.ink,
				{
					Position = UDim2.fromOffset(60, 0),
					Size = UDim2.new(1, -60, 0, 72),
				}
			)
			text.LineHeight = 1.15
		end
	end

	local function drawAccuse()
		Theme.label(
			page,
			"Name one case and one guest you have studied, then stand near them. Two pieces of evidence are required. A wrong name costs you standing and one of your two accusations.",
			14,
			Theme.body,
			Theme.faded,
			{ LayoutOrder = 0 }
		)
		local function options(order: number, title: string, items: { { id: string, text: string } }, chosen: string?, empty: string, pick: (id: string) -> ())
			local frame = block(order)
			Theme.label(frame, title, 18, Theme.heading, Theme.burgundy, { LayoutOrder = 0 })
			if #items == 0 then
				Theme.label(frame, empty, 14, Theme.typed, Theme.faded, { LayoutOrder = 1 })
			end
			for i, item in items do
				Theme.button(
					frame,
					item.text,
					if item.id == chosen then Theme.brass else Theme.night,
					if item.id == chosen then Theme.ink else Theme.ivory,
					{ LayoutOrder = i, TextSize = 14, Size = UDim2.new(1, 0, 0, 40) },
					function()
						pick(item.id)
						render()
					end
				)
			end
		end
		local open = {}
		for _, c in cases do
			if not c.solved then
				table.insert(open, { id = c.id, text = `{c.title}, {c.place}` })
			end
		end
		options(1, "Open cases", open, chosenCase, "The house has reported nothing yet.", function(id)
			chosenCase = id
		end)
		local people, seen = {}, {} :: { [string]: boolean }
		for i = #notes, 1, -1 do
			local n = notes[i]
			if n.subject and not seen[n.subject] then
				seen[n.subject] = true
				table.insert(people, { id = n.subject, text = `{n.title}: {string.gsub(n.lines[1], "^Appears to be ", "")}` })
			end
		end
		options(2, "Studied guests", people, chosenSubject, "Study a guest first (hold F near them).", function(id)
			chosenSubject = id
		end)
		if chosenCase and chosenSubject then
			Theme.button(
				page,
				"Make the accusation",
				Theme.burgundy,
				Theme.ivory,
				{ LayoutOrder = 3, Size = UDim2.new(1, -10, 0, 48), TextSize = 18 },
				function()
					act("accuse", { case = chosenCase, subject = chosenSubject })
					setOpen(false)
				end
			)
		end
	end

	render = function()
		if not gui.Enabled then
			return
		end
		page:ClearAllChildren()
		Theme.list(page, 8)
		for name, button in tabButtons do
			button.BackgroundColor3 = if name == current then Theme.burgundy else Theme.card
			button.TextColor3 = if name == current then Theme.ivory else Theme.ink
		end
		if current == "Dossier" then
			drawDossier()
		elseif current == "Compare" then
			drawCompare()
		elseif current == "Accuse" then
			drawAccuse()
		else
			drawNotes(current)
		end
	end

	for index, name in TABS do
		tabButtons[name] = Theme.button(tabs, name, Theme.card, Theme.ink, { LayoutOrder = index, TextSize = 14 }, function()
			current = name
			page.CanvasPosition = Vector2.new()
			render()
		end)
	end

	return {
		setOpen = setOpen,
		isOpen = function()
			return gui.Enabled
		end,
		toggle = function()
			setOpen(not gui.Enabled)
		end,
		setDossier = function(d)
			dossier = d
			render()
		end,
		addNote = function(n)
			table.insert(notes, n)
			render()
		end,
		setCase = function(c)
			for i, existing in cases do
				if existing.id == c.id then
					cases[i] = { id = c.id, title = existing.title, place = c.place, solved = c.solved }
					render()
					return
				end
			end
			table.insert(cases, c)
			render()
		end,
		reset = function()
			notes, cases, dossier, chosenCase, chosenSubject, current = {}, {}, nil, nil, nil, "Dossier"
			render()
		end,
	}
end

return Notebook
