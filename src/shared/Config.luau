--!strict
-- Tunable gameplay values. Replicated to clients: nothing secret here,
-- and the server never trusts a client-reported value.

local Types = require(script.Parent.Types)

local TRAITS: { Types.Trait } = {
	-- Share of all mutations; whatever is left over has no trait.
	{
		id = "Cosmic",
		name = "Kosmisch",
		chance = 0.02,
		multiplier = 4,
		scale = 1.15,
		color = Color3.fromRGB(190, 90, 255),
	},
	{ id = "Giant", name = "Riesig", chance = 0.08, multiplier = 2, scale = 1.35 },
	{
		id = "Glowing",
		name = "Leuchtend",
		chance = 0.2,
		multiplier = 1.5,
		scale = 1,
		color = Color3.fromRGB(255, 240, 150),
	},
}

local SECRET_RECIPES: { Types.Recipe } = {
	{ a = "lava_wolf", b = "ash_hopper", result = "ember_cerberus", chance = 0.05 },
}

return table.freeze({
	-- World
	LAB_COUNT = 6,
	PEN_COUNT = 6,
	DNA_CAPACITY = 12,

	-- Movement
	WALK_SPEED = 18,
	FLIGHT_SECONDS = 3.5,

	-- Stun gun
	GUN_RANGE = 70,
	GUN_COOLDOWN = 1,
	GUN_AIM_ASSIST = 2.5, -- extra studs around a creature that still count as a hit
	STUN_MAX_LEVEL = 10,
	STUN_BONUS_PER_LEVEL = 0.1, -- +10 % stun time per level
	STUN_BASE_COST = 60,
	STUN_COST_GROWTH = 2,

	-- Stealing DNA
	PICKUP_RANGE = 14,
	PICKUP_PRIORITY_SECONDS = 3, -- only the shooter may grab the DNA for this long
	CATCH_RANGE = 3, -- added to the creature's own radius
	SECURE_RANGE = 14, -- distance to your rocket at which DNA counts as safe

	-- Creatures on the planet
	MAX_WILD_CREATURES = 16,
	RESPAWN_SECONDS = 5,
	WANDER_SPEED = 5,
	WANDER_RADIUS = 14,

	-- Mutation
	MUTATION_SECONDS = 4,
	MUTATION_UPGRADE_CHANCE = { 0, 0.2, 0.14, 0.08, 0.04 }, -- chance to reach tier N
	MUTATION_MIXED_UPGRADE_FACTOR = 0.5, -- applied when the two tiers differ
	MUTATION_KEEP_HIGH_CHANCE = 0.35, -- mixed tiers: chance to get the better one
	QUALITY_MIN = 0.8,
	QUALITY_MAX = 1.5,
	TRAITS = TRAITS,
	SECRET_RECIPES = SECRET_RECIPES,
})
