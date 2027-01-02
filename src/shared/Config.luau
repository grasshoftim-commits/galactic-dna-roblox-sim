--!strict
-- Tunable gameplay values. Replicated to clients: nothing secret here,
-- and the server never trusts a client-reported value.

local Types = require(script.Parent.Types)

-- Extra mutations: share of all fusions without upgrades and without the wheel; whatever is left over
-- has none. The more money one brings, the rarer it is. Rarest first. The UFO trait comes on top of them, see UFO_*.
local TRAITS: { Types.Trait } = {
	{
		id = "Rainbow",
		name = "Rainbow",
		chance = 0.004,
		hype = 100,
		multiplier = 10,
		scale = 1.1,
		color = Color3.fromRGB(255, 120, 215),
		look = "Rainbow",
	},
	{
		id = "Diamond",
		name = "Diamant",
		chance = 0.0125,
		hype = 50,
		multiplier = 5,
		scale = 1.08,
		color = Color3.fromRGB(150, 235, 255),
		look = "Diamond",
	},
	{
		id = "Gold",
		name = "Gold",
		chance = 0.035,
		hype = 25,
		multiplier = 3,
		scale = 1.05,
		color = Color3.fromRGB(255, 205, 60),
		look = "Gold",
	},
}

-- Every mutant gets exactly one of these, smallest first. Normal has what the others leave over.
local SIZES: { Types.Size } = {
	{
		id = "Normal",
		name = "Normal",
		chance = 33 / 64,
		scale = 1,
		multiplier = 1,
		color = Color3.fromRGB(190, 200, 220),
	},
	{
		id = "Big",
		name = "Groß",
		chance = 1 / 4,
		scale = 1.5,
		multiplier = 1.5,
		color = Color3.fromRGB(110, 230, 120),
	},
	{
		id = "Huge",
		name = "Riesig",
		chance = 1 / 8,
		scale = 2,
		multiplier = 3,
		color = Color3.fromRGB(80, 180, 255),
	},
	{
		id = "Mega",
		name = "Mega",
		chance = 1 / 16,
		scale = 3,
		multiplier = 5,
		color = Color3.fromRGB(195, 115, 255),
	},
	{
		id = "Titan",
		name = "Titan",
		chance = 1 / 32,
		scale = 5,
		multiplier = 8,
		color = Color3.fromRGB(255, 155, 45),
	},
	{
		id = "Colossus",
		name = "Koloss",
		chance = 1 / 64,
		scale = 8,
		multiplier = 15,
		color = Color3.fromRGB(255, 80, 85),
	},
}

local SECRET_RECIPES: { Types.Recipe } = {
	{ a = "ember_scorpion", b = "volcano_turtle", result = "ember_cerberus", chance = 0.05 },
}

-- "x5 luck" and so on. The chances are also the sizes of the fields on the wheel.
local WHEEL: { Types.WheelField } = {
	{ factor = 1, chance = 0.24, slices = 2, color = Color3.fromRGB(112, 124, 156) },
	{ factor = 2, chance = 0.34, slices = 3, color = Color3.fromRGB(70, 200, 95) },
	{ factor = 3, chance = 0.21, slices = 3, color = Color3.fromRGB(45, 150, 255) },
	{ factor = 5, chance = 0.13, slices = 2, color = Color3.fromRGB(168, 84, 255) },
	{ factor = 10, chance = 0.05, slices = 1, color = Color3.fromRGB(255, 72, 92) },
	{ factor = 20, chance = 0.03, slices = 1, color = Color3.fromRGB(255, 200, 30) },
}

return table.freeze({
	-- World
	LAB_COUNT = 6,
	PEN_CAPACITY = 10, -- creatures in the enclosure of a new lab
	PEN_CAPACITY_STEP = 1, -- more with every level
	STORAGE_CAPACITY = 80, -- creatures in the inventory, in every lab
	SELL_SECONDS = 120, -- a sold creature brings what it earns in this time
	SELL_DNA_SECONDS = 60, -- the same for DNA; two of them bring as much as the creature they make
	SELL_RANGE = 26, -- how close to the stand you must be to sell
	GIVE_RANGE = 14, -- how close to another player you must be to give a creature away
	-- Price of lab level 2, 3, ...
	LAB_COSTS = { 400, 6000, 2e5, 1.5e8, 1e12, 1e17, 1e21, 1e25, 1e29, 1e33 },
	-- All prices follow one plan that was played through with a model: the first rebirth after about five
	-- minutes, the second planet after 20 to 30, every further one later than the one before, and the
	-- last one after ten hours or more. In between there is always a smaller goal.
	-- Price of rocket level 2, 3, ...; Planets says which level reaches which planet.
	ROCKET_COSTS = { 1e7, 5e10, 5e14, 3e19, 1.2e24, 4e28, 7e32, 2.5e37, 3e42 },

	-- A rebirth takes everything but the upgrade tree and gives more income and a title for ever.
	-- Four on the first planet, then two on every planet.
	REBIRTH_COSTS = {
		2500,
		5e4,
		4e5,
		2e6,
		4e8,
		1e10,
		1.2e13,
		8e13,
		4e17,
		1e19,
		1.2e23,
		8e23,
		1.2e27,
		1.8e28,
		6e31,
		5e32,
		2.5e36,
		1.2e37,
		2e41,
		1.5e45,
	},
	REBIRTH_BONUS = 0.5, -- x1.5 after the first one, x2 after the second one, ...

	-- Fusion machine
	FUSION_COSTS = { -- of level 2, 3, ...
		600,
		3000,
		12000,
		1.5e5,
		1e6,
		1e8,
		8e8,
		8e11,
		8e12,
		1e17,
		1e18,
		1e21,
		1e22,
		2e25,
		2e29,
		2e33,
		2e37,
	},
	FUSION_QUALITY_STEP = 0.1, -- every level adds this to the worst and the best quality
	-- "1 in N" of the reveal by tier: just for the show and much rarer than the real chances,
	-- which the menu lists. Extra mutations multiply it by their `hype`, sizes by their own chance.
	-- MutationLogic.showOdds makes an exact number out of it.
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
		18000000000, -- the own rarities of the later planets
		30000000000,
		50000000000,
		80000000000,
		130000000000,
		220000000000,
		450000000000, -- Secret
		1000000000000, -- Ultra
	},
	SHOW_SPREAD = 0.35, -- the exact number is up to this share above the round one

	DNA_CAPACITY = 12,

	-- Movement
	WALK_SPEED = 18, -- without any training
	WALK_SPEED_MAX = 100,
	-- Walking speed = WALK_SPEED + SPEED_STEP * doublings ^ SPEED_CURVE, see Util.Pace.
	SPEED_STEP = 4,
	SPEED_CURVE = 0.75,
	SPEED_UNIT = 15, -- training value of the first doubling
	SPEED_START = 10,
	-- Training value, called Tempo in the game, that the creatures ask for.
	TEMPO_FIRST = 15, -- the most common ones of the first planet
	TEMPO_PER_RARITY = 3, -- times as much for the next rarity
	TEMPO_PER_PLANET = 8, -- times as much for the same rarity one planet farther
	LOBBY_SPEED_MAX = 36, -- nobody races through the lobby; the speed lanes still help
	PACE_MIN = 0.1, -- lowest share of the own speed the player can choose
	WALK_SPEED_MIN = 10, -- slower than this nobody walks, whatever the regulator says
	FLIGHT_SECONDS = 5.5,
	LANDING_SECONDS = 3, -- what is left of the flight to a planet after skipping it
	IGNITION_SECONDS = 1.6, -- part of the flight: engines burn, rocket still on the pad

	-- Treadmill
	TRAIN_GROWTH = 1.9, -- times as much training with every level
	TRAIN_TICK_SECONDS = 0.5, -- between two gains
	TRAIN_HIT_BONUS = 8, -- times a gain, for a press inside the green target
	TRAIN_SWEEP_SECONDS = 1.3,
	TRAIN_TARGET_WIDTH = 0.2,
	-- Price of level 2, 3, ...; the last one leads to the maximum level.
	TREADMILL_COSTS = {
		40,
		120,
		400,
		1500,
		6000,
		6e4,
		2.5e5,
		1e6,
		3e7,
		1.5e8,
		8e8,
		2e11,
		1e12,
		5e12,
		2e16,
		1e17,
		5e17,
		2e20,
		1e21,
		5e21,
		2e24,
		1e25,
		5e25,
		3e28,
		3e29,
		3e32,
		3e33,
		3e36,
		3e37,
	},

	-- Stun gun
	GUN_COOLDOWN = 0.5, -- the same for all of them
	GUN_AIM_ASSIST = 2.5, -- extra studs around a creature that still count as a hit
	SHOP_RANGE = 30, -- how close to the trader you must be to buy

	-- Leaderboard
	LEADERBOARD_SIZE = 10,
	LEADERBOARD_SYNC_SECONDS = 60, -- between two looks at the worldwide list

	-- The other dangers of the planets are in Hazards.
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
	-- Nobody gets caught around the rockets; creatures do not even enter the zone.
	SAFE_ZONE_RADIUS = 48,
	SAFE_ZONE_OFFSET = 12, -- its middle, from the landing point to the edge of the planet
	CATCH_RANGE = 3, -- added to the creature's own radius

	-- Creatures on the planet
	WILD_CREATURES_PER_STUD = 0.17, -- on every planet, times its radius
	RESPAWN_SECONDS = 2.5,
	CREATURE_LIFETIME = 60, -- then somebody else comes; stunned and angry ones stay

	-- UFO event: at the same time on every server
	UFO_PERIOD = 1800, -- seconds from the start of one to the next
	UFO_SECONDS = 300,
	UFO_SPAWN_CHANCE = 0.2, -- of a creature that comes while it runs
	UFO_MULTIPLIER = 7,
	UFO_CHANCES = { 0.3, 0.9 }, -- for the mutant when one or both parents have it
	UFO_COLOR = Color3.fromRGB(110, 255, 120),
	WANDER_SPEED = 5,
	WANDER_RADIUS = 12,
	SPAWN_SPACING = 40, -- wanted distance between two creatures

	-- Mutation. All chances are those without the wheel of fortune, which multiplies them.
	MUTATION_SECONDS = 4,
	-- Beginners are lucky: for the first minutes the better rarities and mutations come more often.
	STARTER_SECONDS = 600,
	STARTER_FADE_SECONDS = 300, -- then the luck fades away slowly
	STARTER_LUCK = 1, -- added to the luck of the upgrade tree: 1 = 100 % more
	STARTER_TRAITS = 1.5, -- the same for Gold, Diamond and Rainbow
	STARTER_PATIENCE = 2, -- after so many fusions without a mutation a beginner surely gets one
	MUTATION_MOST = 0.85, -- no chance for a better rarity grows above this
	MUTATION_UPGRADE_CHANCE = { 0, 0.14, 0.11, 0.08, 0.04, 0.015, 0.008, 0.005, 0.005 }, -- chance to reach tier N
	MUTATION_SIGNATURE_CHANCE = 0.0035, -- the same for the own rarity of a later planet
	MUTATION_MIXED_UPGRADE_FACTOR = 0.5, -- applied when the two tiers differ
	MUTATION_KEEP_HIGH_CHANCE = 0.35, -- mixed tiers: chance to get the better one
	-- Chance of an ultra creature of two commons, and its growth with every tier of a parent.
	MUTATION_ULTRA_CHANCE = 0.0005,
	MUTATION_ULTRA_GROWTH = 1.3,
	MUTATION_ULTRA_MOST = 0.3, -- however lucky somebody is
	-- Income factor when the body, the biggest part, comes from the rarer parent.
	MUTATION_BODY_BONUS = 1.5,
	QUALITY_MIN = 0.8,
	QUALITY_MAX = 1.5,
	TRAITS = TRAITS,
	SIZES = SIZES,
	SECRET_RECIPES = SECRET_RECIPES,

	-- Wheel of fortune before every fusion, see Util.LuckWheel
	WHEEL = WHEEL,
	WHEEL_SECONDS = 4.6, -- the wheel turns
	WHEEL_SHOW_SECONDS = 1.5, -- at least; then everybody can read where it has stopped
	WHEEL_GOOD = 3, -- less than this is a dry turn
	WHEEL_PATIENCE = 3, -- after so many dry turns in a row ...
	WHEEL_COMFORT = 5, -- ... the next one brings at least this

	-- Super-Fuse-Luck, a gift: the wheel stops at the best field and the mutant is an Ultra for sure.
	-- It always has an extra mutation, too.
	SUPER_NAME = "Super-Fuse-Luck",

	-- Gifts, see Rewards
	REWARD_ULTRA_PARENT = 5, -- rarity of the parents of an Ultra that is a gift
})
