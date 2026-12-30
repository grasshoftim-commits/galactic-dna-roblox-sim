--!strict
-- The index: which creatures a player has already had. A planet counts as complete once every
-- creature that lives there was had; that gives a skin for the lab and more income for ever.
-- Creatures that never appear in the wild do not count.

local Creatures = require(script.Parent.Creatures)
local Planets = require(script.Parent.Planets)
local Types = require(script.Parent.Types)

export type Discovered = { [string]: boolean } -- creature ids

local Collection = {}

Collection.FACTOR = 1.05 -- income per complete planet

-- Names of the skins by planet id.
Collection.SKINS = table.freeze({
	magma = "Magma-Labor",
	electro = "Gewitter-Labor",
	ice = "Eis-Labor",
	desert = "Pharaonen-Labor",
	jungle = "Dschungel-Labor",
	sports = "Stadion-Labor",
	olympus = "Olymp-Labor",
	medieval = "Ritter-Labor",
	shadow = "Schatten-Labor",
	dino = "Dino-Labor",
}) :: { [string]: string }

local byPlanet: { [string]: { Types.CreatureDef } } = {}
for _, planet in Planets.LIST do
	byPlanet[planet.id] = {}
end
for _, def in Creatures.LIST do
	local list = byPlanet[def.planet]
	if list and def.spawnWeight > 0 then
		table.insert(list, def)
	end
end
for _, list in byPlanet do
	table.sort(list, function(a, b)
		if a.tier ~= b.tier then
			return a.tier < b.tier
		end
		return a.income < b.income
	end)
end

-- Everything that lives on a planet, the rarest last.
function Collection.of(planetId: string): { Types.CreatureDef }
	return byPlanet[planetId] or {}
end

function Collection.counts(creatureId: string): boolean
	local def = Creatures.find(creatureId)
	return def ~= nil and table.find(Collection.of(def.planet), def) ~= nil
end

-- How many creatures of the planet the player has had, and how many there are.
function Collection.progress(discovered: Discovered, planetId: string): (number, number)
	local list = Collection.of(planetId)
	local count = 0
	for _, def in list do
		if discovered[def.id] then
			count += 1
		end
	end
	return count, #list
end

function Collection.isComplete(discovered: Discovered, planetId: string): boolean
	local count, all = Collection.progress(discovered, planetId)
	return all > 0 and count == all
end

function Collection.multiplier(discovered: Discovered): number
	local factor = 1
	for _, planet in Planets.LIST do
		if Collection.isComplete(discovered, planet.id) then
			factor *= Collection.FACTOR
		end
	end
	return factor
end

return Collection
