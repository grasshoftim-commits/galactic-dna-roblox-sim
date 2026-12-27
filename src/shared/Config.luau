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

-- Prices that grow by the same factor every time, rounded to two digits.
local function prices(count: number, first: number, growth: number): { number }
	local list: { number } = {}
	for index = 1, count do
		local price = first * growth ^ (index - 1)
		local unit = 10 ^ (math.floor(math.log10(price)) - 1)
		list[index] = math.round(price / unit) * unit
	end
	return list
end

return table.freeze({
	-- World
	LAB_COUNT = 6,
	PEN_CAPACITY = 10, -- creatures in the enclosure of a new lab
	PEN_CAPACITY_STEP = 1, -- more with every level
	-- Price of lab level 2, 3, ...
	LAB_COSTS = prices(10, 400, 4.5),
	-- Price of rocket level 2, 3, ...; Planets says which level reaches which planet. By far the
	-- biggest goal of a planet.
	ROCKET_COSTS = { 75000000 },

	-- A rebirth takes everything but the upgrade tree and gives more income for ever.
	REBIRTH_COST = 100000, -- of the first one
	-- The second one costs this many times as much, the third one a step more than that, ...
	REBIRTH_COST_GROWTH = 4,
	REBIRTH_COST_STEP = 1,
	REBIRTH_BONUS = 0.5, -- x1.5 after the first one, x2 after the second one, ...

	-- Fusion machine and events
	FUSION_COSTS = prices(17, 600, 3.3), -- of level 2, 3, ...
	FUSION_QUALITY_STEP = 0.1, -- every level adds this to the worst and the best quality
	FUSION_EVENT_STEP = 0.06, -- every level adds this share of the factor of an event
	FUSION_EVENTS = FUSION_EVENTS,
	FUSION_EVENT_PERIOD = 240, -- seconds from the start of one event to the next
	FUSION_EVENT_SECONDS = 90,
	-- "1 in N" of the reveal by tier: just for the show and much rarer than the real chances,
	-- which the menu lists. Extra mutations multiply it by their `hype`.
	-- Common tiers stay modest, only the really rare ones are wildly exaggerated.
	SHOW_ODDS = {
		2,
		5,
		20,
		100,
		5000,
		500000,
		10000000,
		500000000,
		10000000000,
		250000000000,
		1000000000000,
	},
	-- Only a fusion that really had at most this chance gets the number.
	SHOW_CHANCE = 0.03,
	SHOW_MIN_TIER = 4, -- unless the extra mutation is that rare

	DNA_CAPACITY = 12,

	-- Movement
	WALK_SPEED = 18, -- without any training
	WALK_SPEED_MAX = 110, -- never quite reached
	SPEED_STEP = 6.5, -- every doubling of the training value adds about this much
	SPEED_UNIT = 900, -- training value of the first step
	SPEED_START = 10,
	FLIGHT_SECONDS = 5.5,
	IGNITION_SECONDS = 1.6, -- part of the flight: engines burn, rocket still on the pad

	-- Treadmill
	TRAIN_TICK_SECONDS = 0.5, -- between two gains
	TRAIN_HIT_BONUS = 8, -- times a gain, for a press inside the green target
	TRAIN_SWEEP_SECONDS = 1.3,
	TRAIN_TARGET_WIDTH = 0.2,
	-- Price of level 2, 3, ...; the last one leads to the maximum level.
	TREADMILL_COSTS = prices(29, 40, 2.35),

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
	WILD_CREATURES_PER_STUD = 0.25, -- on every planet, times its radius
	RESPAWN_SECONDS = 2.5,
	WANDER_SPEED = 5,
	WANDER_RADIUS = 12,
	SPAWN_SPACING = 40, -- wanted distance between two creatures

	-- Mutation
	MUTATION_SECONDS = 4,
	MUTATION_UPGRADE_CHANCE = { 0, 0.22, 0.17, 0.13, 0.09, 0.06, 0.04, 0.03, 0.02 }, -- chance to reach tier N
	MUTATION_MIXED_UPGRADE_FACTOR = 0.5, -- applied when the two tiers differ
	MUTATION_KEEP_HIGH_CHANCE = 0.35, -- mixed tiers: chance to get the better one
	-- Chance of an ultra creature of two commons, and its growth with every tier of a parent.
	MUTATION_ULTRA_CHANCE = 0.001,
	MUTATION_ULTRA_GROWTH = 1.3,
	-- Income factor when the body, the biggest part, comes from the rarer parent.
	MUTATION_BODY_BONUS = 1.5,
	QUALITY_MIN = 0.8,
	QUALITY_MAX = 1.5,
	TRAITS = TRAITS,
	SECRET_RECIPES = SECRET_RECIPES,
})
