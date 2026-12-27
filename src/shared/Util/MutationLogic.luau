--!strict
-- Pure mutation rules: no services, randomness is injected so it can be tested.

local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local Types = require(Shared.Types)

type Rng = () -> number
type Result = { creatureId: string, quality: number, trait: string }

local MAX_REGULAR_TIER = Hybrids.MAX_REGULAR_TIER
local ULTRA_TIER = Hybrids.ULTRA_TIER

local MutationLogic = {}

-- Better parents, better chance. `luck` is the bonus of the upgrade tree: 0.05 = 5 % more.
function MutationLogic.ultraChance(tierA: number, tierB: number, luck: number?): number
	local grown = Config.MUTATION_ULTRA_CHANCE * Config.MUTATION_ULTRA_GROWTH ^ (tierA + tierB - 2)
	return grown * (1 + (luck or 0))
end

-- Probability of each resulting tier, without secret recipes.
function MutationLogic.odds(tierA: number, tierB: number, luck: number?): { [number]: number }
	local factor = 1 + (luck or 0)
	local low, high = math.min(tierA, tierB), math.max(tierA, tierB)
	local odds: { [number]: number } = {}

	local ultra = MutationLogic.ultraChance(tierA, tierB, luck)
	local regular = 1 - ultra
	odds[ULTRA_TIER] = ultra

	local upgrade = 0
	if high < MAX_REGULAR_TIER then
		upgrade = Config.MUTATION_UPGRADE_CHANCE[high + 1] * factor
		if low ~= high then
			upgrade *= Config.MUTATION_MIXED_UPGRADE_FACTOR
		end
		odds[high + 1] = regular * upgrade
	end

	if low == high then
		odds[high] = regular * (1 - upgrade)
		return odds
	end

	local keep = Config.MUTATION_KEEP_HIGH_CHANCE * factor
	odds[high] = regular * (1 - upgrade) * keep
	local rest = regular * (1 - upgrade) * (1 - keep)
	for tier = low, high - 1 do
		odds[tier] = rest / (high - low)
	end
	return odds
end

function MutationLogic.rollTier(tierA: number, tierB: number, rng: Rng, luck: number?): number
	local odds = MutationLogic.odds(tierA, tierB, luck)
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

-- Worst and best quality a machine of this level can reach.
function MutationLogic.qualityRange(fusionLevel: number): (number, number)
	local bonus = Config.FUSION_QUALITY_STEP * (fusionLevel - 1)
	return Config.QUALITY_MIN + bonus, Config.QUALITY_MAX + bonus
end

-- How much more likely the extra mutation of an event is in a machine of this level.
function MutationLogic.eventFactor(event: Types.FusionEvent, fusionLevel: number): number
	return event.factor * (1 + Config.FUSION_EVENT_STEP * (fusionLevel - 1))
end

function MutationLogic.eventInfo(id: unknown): Types.FusionEvent?
	for _, event in Config.FUSION_EVENTS do
		if event.id == id then
			return event
		end
	end
	return nil
end

-- The event of the timetable at this server time, and when it ends or the next one starts.
function MutationLogic.eventAt(now: number): (Types.FusionEvent?, number)
	local slot = now // Config.FUSION_EVENT_PERIOD
	local start = slot * Config.FUSION_EVENT_PERIOD
	if now - start < Config.FUSION_EVENT_SECONDS then
		local event = Config.FUSION_EVENTS[slot % #Config.FUSION_EVENTS + 1]
		return event, start + Config.FUSION_EVENT_SECONDS
	end
	return nil, start + Config.FUSION_EVENT_PERIOD
end

function MutationLogic.traitChance(
	trait: Types.Trait,
	fusionLevel: number,
	event: Types.FusionEvent?
): number
	if event and event.trait == trait.id then
		return trait.chance * MutationLogic.eventFactor(event, fusionLevel)
	end
	return trait.chance
end

function MutationLogic.rollTrait(rng: Rng, fusionLevel: number, event: Types.FusionEvent?): string
	local roll = rng()
	for _, trait in Config.TRAITS do
		local chance = MutationLogic.traitChance(trait, fusionLevel, event)
		if roll < chance then
			return trait.id
		end
		roll -= chance
	end
	return "None"
end

-- The big number of the reveal. Decoration, not the real chance.
function MutationLogic.showOdds(tier: number, traitId: string): number
	local trait = MutationLogic.traitInfo(traitId)
	return Config.SHOW_ODDS[tier] * (if trait then trait.hype else 1)
end

-- How likely exactly this result was, for the decision whether it is worth the big number.
function MutationLogic.resultChance(
	resultId: string,
	traitId: string,
	idA: string,
	idB: string,
	luck: number?
): number
	local trait = MutationLogic.traitInfo(traitId)
	local chance = if trait then trait.chance else 1
	local tier = Creatures.get(resultId).tier
	local tierA, tierB = Creatures.get(idA).tier, Creatures.get(idB).tier
	return chance * (MutationLogic.odds(tierA, tierB, luck)[tier] or 0)
end

-- Every fusion has a show, but only the really rare ones get the number "1 in N" in it.
function MutationLogic.deservesShow(
	resultId: string,
	traitId: string,
	idA: string,
	idB: string,
	luck: number?
): boolean
	local trait = MutationLogic.traitInfo(traitId)
	if trait and trait.chance <= Config.SHOW_CHANCE then
		return true
	end
	return Creatures.get(resultId).tier >= Config.SHOW_MIN_TIER
		and MutationLogic.resultChance(resultId, traitId, idA, idB, luck) <= Config.SHOW_CHANCE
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
function MutationLogic.mutate(
	idA: string,
	idB: string,
	rng: Rng,
	fusionLevel: number,
	event: Types.FusionEvent?,
	luck: number?
): Result
	local a, b = Creatures.get(idA), Creatures.get(idB)

	local worst, best = MutationLogic.qualityRange(fusionLevel)
	local quality = worst + rng() * (best - worst)
	quality = math.round(quality * 100) / 100
	local trait = MutationLogic.rollTrait(rng, fusionLevel, event)

	local recipe = findRecipe(idA, idB)
	if recipe and rng() < recipe.chance * (1 + (luck or 0)) then
		return { creatureId = recipe.result, quality = quality, trait = trait }
	end

	local tier = MutationLogic.rollTier(a.tier, b.tier, rng, luck)
	local bodyId, otherId = idA, idB
	if rng() < 0.5 then
		bodyId, otherId = idB, idA
	end
	local creatureId = Hybrids.id(bodyId, otherId, tier, MutationLogic.rollParts(rng))
	return { creatureId = creatureId, quality = quality, trait = trait }
end

return MutationLogic
