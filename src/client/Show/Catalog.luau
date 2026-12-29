--!strict
-- Which scenes a fusion gets. Every planet has three stories in space (see Show.Stories), and every
-- creature always gets the same one. Common results only see the DNA burst in the machine.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Hybrids = require(Shared.Hybrids)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local Director = require(script.Parent.Director)
local Hatch = require(script.Parent.Hatch)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)
local Stories = script.Parent.Stories
local Desert = require(Stories.Desert)
local Electro = require(Stories.Electro)
local Ice = require(Stories.Ice)
local Magma = require(Stories.Magma)

type Make = (stage: Kit.Stage, realm: Realm.Realm, seconds: number) -> Director.Story
type Plan = {
	charges: number, -- how often the DNA is charged
	each: number, -- seconds for one of them
	burst: number, -- seconds until it bursts or takes off
	story: number?, -- seconds in space
}

-- By rank: the tier of the result, more for the best of a planet and for Gold, Diamond and Rainbow.
local PLANS: { Plan } = {
	{ charges = 1, each = 0.9, burst = 0.6 },
	{ charges = 1, each = 1.1, burst = 0.7 },
	{ charges = 2, each = 0.85, burst = 0.8 },
	{ charges = 1, each = 0.9, burst = 0.8, story = 3.6 },
	{ charges = 1, each = 1, burst = 0.8, story = 4.4 },
	{ charges = 2, each = 0.8, burst = 0.9, story = 6 },
	{ charges = 2, each = 0.85, burst = 1, story = 7.4 },
	{ charges = 3, each = 0.8, burst = 1.1, story = 9.5 },
	{ charges = 3, each = 0.85, burst = 1.2, story = 11 },
}
local BEST_OF_PLANET = 8 -- least rank

-- By planet id. Other planets borrow the ones of the electric planet.
local STORIES: { [string]: { Make } } = {
	magma = { Magma.supernova, Magma.dive, Magma.comet },
	electro = { Electro.pulsar, Electro.warp, Electro.storm },
	ice = { Ice.zero, Ice.rings, Ice.crystal },
	desert = { Desert.hourglass, Desert.eclipse, Desert.gate },
}
-- By the creature whose body the result has; all others are spread by their name.
local CHOSEN: { [string]: number } = {
	comet_lion = 3,
	fire_phoenix = 1,
	volcano_dragon = 2,
	magma_titan = 2,
	lava_hydra = 3,
	inferno_demon = 2,
	ember_leviathan = 3,
	sun_devourer = 1,
	ember_cerberus = 1,
	volcano_turtle = 2,
	tesla_colossus = 1,
	storm_mammoth = 1,
	volt_griffin = 2,
	storm_dragon = 3,
	storm_kraken = 3,
	volt_wyvern = 2,
	thunder_reaper = 1,
	omega_guard = 2,
	galaxy_serpent = 3,
	storm_god = 1,
	giant_mammoth = 1,
	ice_dragon = 3,
	glacier_kraken = 2,
	ice_king = 3,
	aurora_leviathan = 2,
	anubis_guard = 1,
	horus_falcon = 2,
	storm_djinn = 1,
	pharaoh_titan = 3,
	sun_god_ra = 2,
}

local Catalog = {}

Catalog.MAX_RANK = #PLANS

local function bodyOf(def: Types.CreatureDef): string
	return Hybrids.parse(def.id) or def.id
end

local function number(text: string): number
	local sum = 7
	for i = 1, #text do
		sum = (sum * 31 + text:byte(i)) % 100003
	end
	return sum
end

-- hype: how rare the extra mutation is, see Config.TRAITS. Gold is one rank more, Diamond and
-- Rainbow are two.
function Catalog.rank(def: Types.CreatureDef, trait: Types.Trait?): number
	local rank = def.tier
	local planet = Planets.find(def.planet)
	if planet and def.tier >= planet.bestTier then
		rank = math.max(rank, BEST_OF_PLANET)
	end
	local hype = if trait then trait.hype else 1
	rank += if hype >= 50 then 2 elseif hype >= 25 then 1 else 0
	return math.clamp(rank, 1, Catalog.MAX_RANK)
end

function Catalog.mirrored(def: Types.CreatureDef): boolean
	return number(`{bodyOf(def)} side`) % 2 == 1
end

function Catalog.acts(stage: Kit.Stage, rank: number, def: Types.CreatureDef): { Kit.Act }
	local plan = PLANS[rank]
	local realm = Realm.of(def.planet)
	local story = plan.story
	local acts = {
		Hatch.grow(stage, realm, plan.charges, plan.each, plan.burst, story ~= nil),
	}
	if story then
		local body = bodyOf(def)
		local list = STORIES[def.planet] or STORIES.electro
		local make = list[CHOSEN[body] or number(body) % #list + 1]
		table.insert(acts, Director.act(stage, make(stage, realm, story)))
	end
	return acts
end

return Catalog
