--!strict
-- Every tunable number lives here. Nothing in this file is secret: clients can read it.
return table.freeze({
	-- Match flow (seconds)
	LOBBY_SECONDS = 12,
	MATCH_SECONDS = 540,
	RESULTS_SECONDS = 30,
	MIN_PLAYERS = 1, -- 1 so the prototype can be tested alone; 4+ is where deduction begins
	NPC_COUNT = 12,

	-- Rain -> clothing -> footprints
	SOAK_PER_SECOND = 0.09, -- multiplied by rain intensity
	DRY_PER_SECOND = 0.012,
	STRIDE_STUDS = 4,
	PRINT_MIN_WETNESS = 0.12,
	WETNESS_LOST_PER_PRINT = 0.035,
	MAX_PRINTS = 160,
	PRINT_LIFETIME = table.freeze({ rug = 180, wood = 110, marble = 70, tile = 70 }),

	-- Investigation
	TRACE_LIFETIME = 260,
	REACH = 10, -- studs for objects and people (prompts use a little less)
	PRINT_REACH = 7,
	STUDY_CLEAR_RANGE = 7,
	TESTIMONY_DELAY = 5, -- the wait hides whether a guest is a person or an NPC
	TESTIMONY_ANSWER_WINDOW = 9,
	TESTIMONY_COOLDOWN = 60, -- per witness. Roblox policy: no back-and-forth inside 60 seconds
	INTRODUCE_COOLDOWN = 60,
	WITNESS_RANGE = 45,
	MAX_MEMORIES = 10,

	-- Accusations
	ACCUSATIONS = 2,
	EVIDENCE_NEEDED = 2,
	ACCUSE_RANGE = 16,

	-- Confrontation
	GRACE_SECONDS = 45,
	STRIKE_RANGE = 7,
	STRIKE_DAMAGE = 35,
	STRIKE_COOLDOWN = 1.2,
	COIL_RANGE = 70,
	COIL_DAMAGE = 55,
	COIL_CHARGES = 2,
	COIL_RECHARGE = 40,
	COIL_COOLDOWN = 1.5,
	RESIDUE_SECONDS = 120,
	DOWNED_SECONDS = 20,
	RETURN_SECONDS = 8,
	REGEN_DELAY = 15,
	REGEN_PER_SECOND = 5,

	WALK_SPEED = 10,
	RUN_SPEED = 17,
})
