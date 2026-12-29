--!strict
local Catalog = require("@game/ReplicatedStorage/WARGROUNDS/Catalog")
local WitnessMemory = require("./WitnessMemory")

export type Clue = { text: string, reliable: boolean }
export type Objective = {
	kind: string, -- contract | investigate | retrieve | protect | broker | errands
	title: string,
	brief: string,
	clues: { string },
	target: string?, -- secret: never sent to the client
	item: string?,
	container: string?,
	drop: string?,
	tasks: { { id: string, text: string, done: boolean } },
	count: number,
	need: number,
	status: string, -- open | fulfilled | failed
}
export type Actor = {
	id: string,
	isPlayer: boolean,
	name: string, -- true cover name, as written in the guest register
	look: Catalog.Look,
	skin: number,
	haunt: string,
	personality: WitnessMemory.Personality,
	-- body
	x: number,
	y: number,
	z: number,
	yaw: number,
	placed: boolean,
	state: string, -- active | downed | gone
	health: number,
	wetness: number,
	stride: number,
	leftFoot: boolean,
	-- confrontation
	charges: number,
	rechargeAt: number,
	readyAt: number,
	hurtAt: number,
	residueUntil: number,
	downedAt: number,
	downedBy: string?,
	returnAt: number,
	-- knowledge
	memories: { WitnessMemory.Memory },
	familiarity: { [string]: number },
	studied: { [string]: { label: string, at: number } },
	studiedCount: number,
	evidence: { [string]: boolean },
	evidenceCount: number,
	documents: { [string]: boolean },
	heard: { [string]: boolean },
	-- social
	answeredAt: number,
	introducedAt: number,
	accusations: number,
	envelope: boolean,
	carrying: string?,
	objective: Objective?,
	errands: Objective?,
	score: number,
	deeds: { [string]: number },
}
export type Incident = {
	id: string,
	kind: string, -- theft | assault
	at: number,
	place: string,
	culprit: string,
	victim: string?,
	object: string?,
	known: boolean,
	announceAt: number,
	solvedBy: string?,
}
-- `to`: an actor id, "*" for every player, or "world" for the engine layer
export type Message = { to: string, kind: string, data: any }

return {}
