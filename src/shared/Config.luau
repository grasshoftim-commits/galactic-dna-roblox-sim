--!strict
-- Tunable gameplay values. Replicated to clients: nothing secret here,
-- and the server never trusts a client-reported value.

local Types = require(script.Parent.Types)

local TRAITS: { Types.Trait } = {
	-- Share of all mutations; whatever is left over has no trait. Rarest first.
	{
		id = "Rainbow",
		name = "Rainbow",
		chance = 0.01,
		hype = 100,
		multiplier = 6,
		scale = 1.1,
		color = Color3.fromRGB(255, 120, 215),
		look = "Rainbow",
	},
	{
		id = "Cosmic",
		name = "Kosmisch",
		chance = 0.02,
		hype = 50,
		multiplier = 4,
		scale = 1.15,
		color = Color3.fromRGB(190, 90, 255),
	},
	{
		id = "Gold",
		name = "Gold",
		chance = 0.04,
		hype = 25,
		multiplier = 3,
		scale = 1.05,
		color = Color3.fromRGB(255, 205, 60),
		look = "Gold",
	},
	{ id = "Giant", name = "Riesig", chance = 0.07, hype = 8, multiplier = 2, scale = 1.35 },
	{
		id = "Shiny",
		name = "Shiny",
		chance = 0.1,
		hype = 5,
		multiplier = 1.8,
		scale = 1,
		color = Color3.fromRGB(170, 240, 255),
		look = "Shiny",
	},
	{
		id = "Glowing",
		name = "Leuchtend",
		chance = 0.12,
		hype = 3,
		multiplier = 1.5,
		scale = 1,
		color = Color3.fromRGB(255, 240, 150),
	},
}

-- While an event runs, its extra mutation is `factor` times as likely; better machines add more.
-- They take turns in this order.
local FUSION_EVENTS: { Types.FusionEvent } = {
	{ id = "gold", name = "Gold-Rausch", trait = "Gold", factor = 3 },
	{ id = "shiny", name = "Shiny-Schauer", trait = "Shiny", factor = 2 },
	{ id = "cosmic", name = "Kosmischer Riss", trait = "Cosmic", factor = 3 },
	{ id = "rainbow", name = "Regenbogen-Sturm", trait = "Rainbow", factor = 4 },
}

local SECRET_RECIPES: { Types.Recipe } = {
	{ a = "ember_scorpion", b = "volcano_turtle", result = "ember_cerberus", chance = 0.05 },
}

return table.freeze({
	-- World
	LAB_COUNT = 6,
	PEN_CAPACITY = 10, -- creatures in the enclosure of a new lab
	PEN_CAPACITY_STEP = 2, -- more with every level
	-- Price of lab level 2, 3, ...
	LAB_COSTS = { 1000, 5000, 20000, 75000, 250000 },
	-- Price of rocket level 2, 3, ...; Planets says which level reaches which planet.
	ROCKET_COSTS = { 5000 },

	-- Fusion machine and events
	FUSION_COSTS = { 2500, 10000, 40000, 150000, 500000 }, -- of level 2, 3, ...
	FUSION_QUALITY_STEP = 0.1, -- every level adds this to the worst and the best quality
	FUSION_EVENT_STEP = 0.2, -- every level adds this share of the factor of an event
	FUSION_EVENTS = FUSION_EVENTS,
	FUSION_EVENT_PERIOD = 240, -- seconds from the start of one event to the next
	FUSION_EVENT_SECONDS = 90,
	-- "1 in N" of the reveal by tier: just for the show and much rarer than the real chances,
	-- which the menu lists. Extra mutations multiply it by their `hype`.
	-- Common tiers stay modest, only the really rare ones are wildly exaggerated.
	SHOW_ODDS = { 2, 5, 20, 100, 50000, 10000000, 1000000000, 1000000000000 },
	-- From these numbers on the show gets one more scene, so every tier has its own.
	SHOW_STAGES = { 1, 4, 15, 75, 10000, 1000000, 100000000, 100000000000 },

	DNA_CAPACITY = 12,

	-- Movement
	WALK_SPEED = 18, -- without any training
	WALK_SPEED_MAX = 48, -- never quite reached
	SPEED_HALFWAY = 4000, -- training value that gives half of the possible bonus
	SPEED_START = 10,
	FLIGHT_SECONDS = 5.5,
	IGNITION_SECONDS = 1.6, -- part of the flight: engines burn, rocket still on the pad
	SPACE_TRIP_SECONDS = 10, -- added to flights that lead past the volcano planet

	-- Treadmill
	TRAIN_PER_SECOND = 1, -- just by running
	TRAIN_HIT_BONUS = 6, -- for a press inside the green target
	TRAIN_SWEEP_SECONDS = 1.3,
	TRAIN_TARGET_WIDTH = 0.2,
	TREADMILL_BONUS = 0.5, -- every level adds this share of the basic gain
	-- Price of level 2, 3, ...; the last one leads to the maximum level.
	TREADMILL_COSTS = { 100, 250, 600, 1500, 4000, 10000, 25000, 60000, 150000 },

	-- Stun gun
	GUN_AIM_ASSIST = 2.5, -- extra studs around a creature that still count as a hit
	SHOP_RANGE = 30, -- how close to the trader you must be to buy

	-- Leaderboard
	LEADERBOARD_SIZE = 10,
	LEADERBOARD_SYNC_SECONDS = 60, -- between two looks at the worldwide list

	LAVA_DAMAGE_SHARE = 0.2, -- of the full health, for every second in lava

	-- Lightning on the electric planet
	LIGHTNING_WARNING_SECONDS = 2, -- the spot is marked for this long before the strike
	LIGHTNING_DAMAGE_SHARE = 0.25, -- of the full health
	LIGHTNING_RADIUS = 8,
	LIGHTNING_INTERVAL = 0.45, -- between two strikes anywhere on the planet
	LIGHTNING_NEAR_CHANCE = 0.35, -- share of the strikes that come down close to a player
	LIGHTNING_NEAR_RANGE = 34,
	LIGHTNING_PLAYER_PAUSE = 3, -- between two strikes close to the same player

	-- Stealing DNA
	PICKUP_RANGE = 14,
	PICKUP_PRIORITY_SECONDS = 3, -- only the shooter may grab the DNA for this long
	CATCH_RANGE = 3, -- added to the creature's own radius
	SECURE_RANGE = 14, -- distance to your rocket at which DNA counts as safe

	-- Creatures on the planet
	MAX_WILD_CREATURES = 30,
	RESPAWN_SECONDS = 4,
	WANDER_SPEED = 5,
	WANDER_RADIUS = 12,
	SPAWN_SPACING = 45, -- wanted distance between two creatures

	-- Mutation
	MUTATION_SECONDS = 4,
	MUTATION_UPGRADE_CHANCE = { 0, 0.2, 0.14, 0.08, 0.04, 0.02 }, -- chance to reach tier N
	MUTATION_MIXED_UPGRADE_FACTOR = 0.5, -- applied when the two tiers differ
	MUTATION_KEEP_HIGH_CHANCE = 0.35, -- mixed tiers: chance to get the better one
	-- Chance of an ultra creature by the sum of both tiers: 1 + 1, 1 + 2, ... up to 6 + 6.
	MUTATION_ULTRA_CHANCE = {
		0.001,
		0.002,
		0.003,
		0.005,
		0.008,
		0.012,
		0.02,
		0.03,
		0.05,
		0.065,
		0.08,
	},
	-- Income factor when the body, the biggest part, comes from the rarer parent.
	MUTATION_BODY_BONUS = 1.5,
	QUALITY_MIN = 0.8,
	QUALITY_MAX = 1.5,
	TRAITS = TRAITS,
	SECRET_RECIPES = SECRET_RECIPES,
})
