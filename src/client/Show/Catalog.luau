--!strict
-- How much a result counts in the show, from 1 to 9.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local BEST_OF_PLANET = 8 -- least rank

local Catalog = {}

Catalog.MAX_RANK = 9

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

return Catalog
