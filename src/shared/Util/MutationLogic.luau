--!strict
-- Pure mutation rules: no services, randomness is injected so it can be tested.

local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

type Rng = () -> number
type Result = { creatureId: string, quality: number, trait: string, ufo: boolean, size: string }
-- From the upgrade tree, see Research.traitBonus: share by which a trait happens more often.
export type TraitBonus = { [string]: number }

local MAX_REGULAR_TIER = Hybrids.MAX_REGULAR_TIER
local ULTRA_TIER = Hybrids.ULTRA_TIER
local COMMON_TIERS = Hybrids.COMMON_TIERS
local SIGNATURE_STEP = 0.2

local MutationLogic = {}

-- The rarity after this one on the way to `best`: Eternal is followed by the own one of the planet.
local function nextTier(tier: number, best: number): number?
	if tier >= best then
		return nil
	end
	return if tier < COMMON_TIERS then tier + 1 else best
end

-- For the chance of an ultra creature the own rarities of the planets are only small steps.
local function strength(tier: number): number
	return math.min(tier, COMMON_TIERS) + math.max(tier - COMMON_TIERS, 0) * SIGNATURE_STEP
end

-- How much of the beginner luck is left, from 1 to 0, after playing for so many seconds. In ten steps,
-- so that menus do not change all the time.
function MutationLogic.starterShare(played: number): number
	local share = 1 - (played - Config.STARTER_SECONDS) / Config.STARTER_FADE_SECONDS
	return math.ceil(math.clamp(share, 0, 1) * 10) / 10
end

-- The luck of the upgrade tree together with that of a beginner.
function MutationLogic.withStarter(
	luck: number,
	bonus: TraitBonus,
	share: number
): (number, TraitBonus)
	local traits: TraitBonus = {}
	for id, more in bonus do
		traits[id] = more + Config.STARTER_TRAITS * share
	end
	return luck + Config.STARTER_LUCK * share, traits
end

-- Better parents, better chance. `luck` is the bonus of the upgrade tree: 0.05 = 5 % more.
function MutationLogic.ultraChance(tierA: number, tierB: number, luck: number?): number
	local grown = Config.MUTATION_ULTRA_CHANCE
		* Config.MUTATION_ULTRA_GROWTH ^ (strength(tierA) + strength(tierB) - 2)
	return math.min(grown * (1 + (luck or 0)), Config.MUTATION_ULTRA_MOST)
end

-- The rarest regular mutant of two creatures: that of the better planet.
function MutationLogic.bestTier(a: Types.CreatureDef, b: Types.CreatureDef): number
	local best = 1
	for _, def in { a, b } do
		local planet = Planets.find(def.planet)
		best = math.max(best, if planet then planet.bestTier else MAX_REGULAR_TIER)
	end
	return best
end

-- Probability of each resulting tier, without secret recipes. No fusion gets above `best`.
function MutationLogic.odds(
	tierA: number,
	tierB: number,
	luck: number?,
	best: number?
): { [number]: number }
	local factor = 1 + (luck or 0)
	local low, high = math.min(tierA, tierB), math.max(tierA, tierB)
	local odds: { [number]: number } = {}

	local ultra = MutationLogic.ultraChance(tierA, tierB, luck)
	local regular = 1 - ultra
	odds[ULTRA_TIER] = ultra

	local upgrade = 0
	local above = nextTier(high, best or MAX_REGULAR_TIER)
	if above then
		upgrade = (Config.MUTATION_UPGRADE_CHANCE[above] or Config.MUTATION_SIGNATURE_CHANCE)
			* factor
		if low ~= high then
			upgrade *= Config.MUTATION_MIXED_UPGRADE_FACTOR
		end
		upgrade = math.min(upgrade, Config.MUTATION_MOST)
		odds[above] = regular * upgrade
	end

	if low == high then
		odds[high] = regular * (1 - upgrade)
		return odds
	end

	local keep = math.min(Config.MUTATION_KEEP_HIGH_CHANCE * factor, Config.MUTATION_MOST)
	odds[high] = regular * (1 - upgrade) * keep
	local rest = regular * (1 - upgrade) * (1 - keep)
	-- Everything below the better one, without the own rarities of other planets.
	local last = math.max(math.min(high - 1, COMMON_TIERS), low)
	for tier = low, last do
		odds[tier] = rest / (last - low + 1)
	end
	return odds
end

function MutationLogic.rollTier(
	tierA: number,
	tierB: number,
	rng: Rng,
	luck: number?,
	best: number?
): number
	local odds = MutationLogic.odds(tierA, tierB, luck, best)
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

function MutationLogic.traitChance(trait: Types.Trait, bonus: TraitBonus?): number
	return trait.chance * (1 + (if bonus then bonus[trait.id] or 0 else 0))
end

function MutationLogic.rollTrait(rng: Rng, bonus: TraitBonus?): string
	local roll = rng()
	for _, trait in Config.TRAITS do
		local chance = MutationLogic.traitChance(trait, bonus)
		if roll < chance then
			return trait.id
		end
		roll -= chance
	end
	return "None"
end

-- One of the extra mutations for sure, the usual ones more often than the rare ones.
function MutationLogic.surely(rng: Rng, bonus: TraitBonus?): string
	local sum = 0
	for _, one in Config.TRAITS do
		sum += MutationLogic.traitChance(one, bonus)
	end
	local roll = rng() * sum
	for _, one in Config.TRAITS do
		roll -= MutationLogic.traitChance(one, bonus)
		if roll < 0 then
			return one.id
		end
	end
	return Config.TRAITS[#Config.TRAITS].id
end

-- A beginner does not stay without a mutation for long: after some fusions in a row without one the
-- next result has one.
function MutationLogic.comfort(
	trait: string,
	rng: Rng,
	bonus: TraitBonus?,
	unlucky: number,
	share: number -- of the beginner luck
): string
	if trait ~= "None" or share <= 0 or unlucky < Config.STARTER_PATIENCE then
		return trait
	end
	return MutationLogic.surely(rng, bonus)
end

-- The UFO trait is inherited: `parents` says how many of the two have it.
function MutationLogic.ufoChance(parents: number): number
	return Config.UFO_CHANCES[parents] or 0
end

-- Creatures from before there were sizes have none: they are normal.
function MutationLogic.sizeInfo(id: string?): Types.Size
	for _, size in Config.SIZES do
		if size.id == id then
			return size
		end
	end
	return Config.SIZES[1]
end

function MutationLogic.rollSize(rng: Rng): string
	local roll = rng()
	-- The largest one first; what is left over is normal.
	for index = #Config.SIZES, 2, -1 do
		local size = Config.SIZES[index]
		if roll < size.chance then
			return size.id
		end
		roll -= size.chance
	end
	return Config.SIZES[1].id
end

-- Turns a round number into an exact one, always the same for the same key: 1.000.000 becomes
-- something like 1.100.005. Never smaller than the round one.
function MutationLogic.exact(round: number, key: string): number
	local PRIME = 2147483647
	local hash = 5381
	for index = 1, #key do
		hash = (hash * 131 + key:byte(index)) % PRIME
	end
	local number = math.floor(round * (1 + Config.SHOW_SPREAD * hash / PRIME))
	-- A zero at the end would look rounded again.
	return if number >= 100 and number % 10 == 0 then number + 1 + hash % 9 else number
end

-- The big number of the reveal, the N of "1 in N". Decoration, not the real chance.
function MutationLogic.showOdds(creatureId: string, traitId: string, sizeId: string?): number
	local trait, size = MutationLogic.traitInfo(traitId), MutationLogic.sizeInfo(sizeId)
	local round = Config.SHOW_ODDS[Creatures.get(creatureId).tier]
		* (if trait then trait.hype else 1)
		-- Nobody is proud of the normal size, however rare it is.
		* (if size.scale > 1 then 1 / size.chance else 1)
	return MutationLogic.exact(round, `{creatureId}|{traitId}|{size.id}`)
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
	luck: number?,
	bonus: TraitBonus?,
	ufoParents: number?, -- how many of the two have the UFO trait
	super: boolean? -- Super-Fuse-Luck: surely an Ultra with an extra mutation
): Result
	local a, b = Creatures.get(idA), Creatures.get(idB)

	local worst, best = MutationLogic.qualityRange(fusionLevel)
	local quality = worst + rng() * (best - worst)
	quality = math.round(quality * 100) / 100
	local trait = MutationLogic.rollTrait(rng, bonus)
	if super and trait == "None" then
		trait = MutationLogic.surely(rng, bonus)
	end
	local ufo = rng() < MutationLogic.ufoChance(ufoParents or 0)
	local size = MutationLogic.rollSize(rng)

	local recipe = findRecipe(idA, idB)
	if recipe and rng() < recipe.chance * (1 + (luck or 0)) then
		return {
			creatureId = recipe.result,
			quality = quality,
			trait = trait,
			ufo = ufo,
			size = size,
		}
	end

	local tier = if super
		then ULTRA_TIER
		else MutationLogic.rollTier(a.tier, b.tier, rng, luck, MutationLogic.bestTier(a, b))
	local bodyId, otherId = idA, idB
	if rng() < 0.5 then
		bodyId, otherId = idB, idA
	end
	local creatureId = Hybrids.id(bodyId, otherId, tier, MutationLogic.rollParts(rng))
	return { creatureId = creatureId, quality = quality, trait = trait, ufo = ufo, size = size }
end

return MutationLogic
