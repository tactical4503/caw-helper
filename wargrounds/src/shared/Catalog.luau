--!strict
-- The vocabulary of the world: species, clothing, footwear, residues, names.
-- Appearance is deliberately drawn from small shared pools, so clues overlap.

export type Look = {
	species: string,
	garment: string,
	headwear: string,
	footwear: string,
	gloves: boolean,
}
export type Colour = { number }

local Catalog = {}

Catalog.SPECIES_ORDER = { "Human", "Velari", "Brundt", "Okko", "Steelborn" }
Catalog.SPECIES = {
	Human = {
		label = "human",
		residue = "lamp-wool fibre",
		skins = { { 236, 200, 170 }, { 176, 122, 88 }, { 110, 74, 54 } },
		height = 1,
		width = 1,
	},
	Velari = {
		label = "Velari",
		residue = "chromatophore dust",
		skins = { { 126, 190, 180 }, { 196, 150, 190 } },
		height = 1.05,
		width = 0.8,
	},
	Brundt = {
		label = "Brundt",
		residue = "mineral salt",
		skins = { { 168, 110, 82 }, { 120, 128, 140 } },
		height = 1.05,
		width = 1,
	},
	Okko = {
		label = "Okko",
		residue = "static bloom",
		skins = { { 226, 178, 92 }, { 148, 196, 150 } },
		height = 0.9,
		width = 1,
	},
	Steelborn = {
		label = "steelborn",
		residue = "red vapour condensate",
		skins = { { 172, 178, 184 }, { 146, 152, 160 } },
		height = 1.02,
		width = 0.95,
	},
} :: { [string]: { label: string, residue: string, skins: { Colour }, height: number, width: number } }

Catalog.GARMENT_ORDER = { "burgundy", "ivory", "copper", "turquoise", "navy", "mustard", "bottle green" }
Catalog.GARMENTS = {
	["burgundy"] = { 116, 28, 46 },
	["ivory"] = { 226, 214, 188 },
	["copper"] = { 172, 96, 56 },
	["turquoise"] = { 46, 146, 146 },
	["navy"] = { 34, 48, 88 },
	["mustard"] = { 196, 148, 44 },
	["bottle green"] = { 36, 84, 62 },
} :: { [string]: Colour }

Catalog.HEADWEAR_ORDER = { "no hat", "fedora", "pillbox hat", "bowler", "flat cap" }

-- `rows` is a 5x9 sole diagram ("#" = tread) drawn by the notebook for comparison.
Catalog.FOOTWEAR_ORDER = { "Chevron", "Brogue", "Crescent", "Lug", "Foundry Bar", "Pinpoint" }
Catalog.FOOTWEAR = {
	["Chevron"] = {
		maker = "Cordwain & Vane",
		rows = { ".###.", "#.#.#", ".#.#.", "#.#.#", ".#.#.", ".....", ".###.", ".#.#.", ".###." },
	},
	["Brogue"] = {
		maker = "Halden Bespoke",
		rows = { ".###.", "#####", "#####", "#####", ".###.", ".....", ".###.", ".###.", ".###." },
	},
	["Crescent"] = {
		maker = "Maison Ysolde",
		rows = { ".###.", "#...#", "..#..", ".#.#.", "#...#", ".....", ".###.", "#...#", "....." },
	},
	["Lug"] = {
		maker = "Tread-Nine Workwear",
		rows = { "##.##", "##.##", ".....", "##.##", "##.##", ".....", "##.##", "##.##", "....." },
	},
	["Foundry Bar"] = {
		maker = "Osmund Foundry",
		rows = { "#####", ".....", "#####", ".....", "#####", ".....", "#####", ".....", "#####" },
	},
	["Pinpoint"] = {
		maker = "Little Sovereign",
		rows = { ".#.#.", "#.#.#", ".#.#.", "#.#.#", ".#.#.", ".....", ".....", "..#..", "..#.." },
	},
} :: { [string]: { maker: string, rows: { string } } }

Catalog.NAMES = {
	"Corin Vale",
	"Odette Marsh",
	"Ferro Lindqvist",
	"Ysaine Orr",
	"Bram Tolliver",
	"Maud Castellane",
	"Ilex Renn",
	"Teodor Quill",
	"Sabine Arkwright",
	"Unit Aldous",
	"Vesper Holm",
	"Hob Drannoch",
	"Lio Pemberwick",
	"Cass Meridew",
	"Oona Strake",
	"Percival Dunmore",
	"Nim Okkatry",
	"Rosalind Fenn",
	"Unit Cordelia",
	"Gault Hestermann",
	"Iria Solenne",
	"Wendell Pike",
	"Zev Amaranth",
	"Thessaly Crane",
	"Unit Barnaby",
	"Dorrit Lachlan",
	"Emeric Vost",
	"Pell Ondurain",
}

-- Personality changes both what a witness notices and how they phrase it.
Catalog.PERSONALITIES = {
	{ name = "observant", attention = 0.95, distortion = 0.6, opener = "I notice things." },
	{ name = "distracted", attention = 0.5, distortion = 1.2, opener = "My mind was elsewhere, but..." },
	{ name = "dramatic", attention = 0.75, distortion = 1.6, opener = "Darling, it was extraordinary!" },
	{ name = "guarded", attention = 0.8, distortion = 0.8, opener = "You didn't hear this from me." },
	{ name = "cheerful", attention = 0.65, distortion = 1.0, opener = "Oh, happy to help!" },
}

function Catalog.article(noun: string): string
	return if string.find(noun, "^[AEIOUaeiou]") then `an {noun}` else `a {noun}`
end

function Catalog.describe(look: Look): string
	local head = if look.headwear == "no hat" then "bareheaded" else `wearing a {look.headwear}`
	return `{Catalog.article(Catalog.SPECIES[look.species].label)} in a {look.garment} coat, {head}`
end

return Catalog
