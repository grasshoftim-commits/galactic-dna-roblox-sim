--!strict
-- Pure mutation rules: no services, randomness is injected so it can be tested.

local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local Types = require(Shared.Types)

type Rng = () -> number
type Result = { creatureId: string, quality: number, trait: string }

local MAX_REGULAR_TIER = 5
local ULTRA_TIER = Hybrids.ULTRA_TIER

local MutationLogic = {}

-- Better parents, better chance.
function MutationLogic.ultraChance(tierA: number, tierB: number): number
	return Config.MUTATION_ULTRA_CHANCE[tierA + tierB - 1]
end

-- Probability of each resulting tier, without secret recipes.
function MutationLogic.odds(tierA: number, tierB: number): { [number]: number }
	local low, high = math.min(tierA, tierB), math.max(tierA, tierB)
	local odds: { [number]: number } = {}

	local ultra = MutationLogic.ultraChance(tierA, tierB)
	local regular = 1 - ultra
	odds[ULTRA_TIER] = ultra

	local upgrade = 0
	if high < MAX_REGULAR_TIER then
		upgrade = Config.MUTATION_UPGRADE_CHANCE[high + 1]
		if low ~= high then
			upgrade *= Config.MUTATION_MIXED_UPGRADE_FACTOR
		end
		odds[high + 1] = regular * upgrade
	end

	if low == high then
		odds[high] = regular * (1 - upgrade)
		return odds
	end

	odds[high] = regular * (1 - upgrade) * Config.MUTATION_KEEP_HIGH_CHANCE
	local rest = regular * (1 - upgrade) * (1 - Config.MUTATION_KEEP_HIGH_CHANCE)
	for tier = low, high - 1 do
		odds[tier] = rest / (high - low)
	end
	return odds
end

function MutationLogic.rollTier(tierA: number, tierB: number, rng: Rng): number
	local odds = MutationLogic.odds(tierA, tierB)
	local roll = rng()
	local fallback = math.min(tierA, tierB)
	for tier = ULTRA_TIER, 1, -1 do
		local chance = odds[tier]
		if chance then
			if roll < chance then
				return tier
			end
			roll -= chance
		end
	end
	return fallback
end

function MutationLogic.rollTrait(rng: Rng): string
	local roll = rng()
	for _, trait in Config.TRAITS do
		if roll < trait.chance then
			return trait.id
		end
		roll -= trait.chance
	end
	return "None"
end

function MutationLogic.traitInfo(id: string): Types.Trait?
	for _, trait in Config.TRAITS do
		if trait.id == id then
			return trait
		end
	end
	return nil
end

local function findRecipe(idA: string, idB: string): Types.Recipe?
	for _, recipe in Config.SECRET_RECIPES do
		if (recipe.a == idA and recipe.b == idB) or (recipe.a == idB and recipe.b == idA) then
			return recipe
		end
	end
	return nil
end

-- Which parts come from the second creature: any mix, but never none.
function MutationLogic.rollParts(rng: Rng): number
	return math.min(1 + math.floor(rng() * Hybrids.ALL_PARTS), Hybrids.ALL_PARTS)
end

-- Chance decides which of the two gives the body and which parts the other one adds.
function MutationLogic.mutate(idA: string, idB: string, rng: Rng): Result
	local a, b = Creatures.get(idA), Creatures.get(idB)

	local quality = Config.QUALITY_MIN + rng() * (Config.QUALITY_MAX - Config.QUALITY_MIN)
	quality = math.round(quality * 100) / 100
	local trait = MutationLogic.rollTrait(rng)

	local recipe = findRecipe(idA, idB)
	if recipe and rng() < recipe.chance then
		return { creatureId = recipe.result, quality = quality, trait = trait }
	end

	local tier = MutationLogic.rollTier(a.tier, b.tier, rng)
	local bodyId, otherId = idA, idB
	if rng() < 0.5 then
		bodyId, otherId = idB, idA
	end
	local creatureId = Hybrids.id(bodyId, otherId, tier, MutationLogic.rollParts(rng))
	return { creatureId = creatureId, quality = quality, trait = trait }
end

return MutationLogic
