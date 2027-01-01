--!strict
-- Which show a strong result gets. They have nothing in common but the beginning and the end, and none
-- comes back before all others have been seen.

local Finales = script.Parent.Finales
local Abyss = require(Finales.Abyss)
local Concert = require(Finales.Concert)
local Forge = require(Finales.Forge)
local Ritual = require(Finales.Ritual)
local Vault = require(Finales.Vault)
local Catalog = require(script.Parent.Catalog)
local Finale = require(script.Parent.Finale)

-- "City": the creature wrecks a city. "World": the core breaks into the home world of the creature.
export type Name = "City" | "World" | "Vault" | "Forge" | "Concert" | "Abyss" | "Ritual"

local Route = {}

Route.LEAST_RANK = 4 -- weaker results are shown at once
Route.NAMES = { "Vault", "City", "Concert", "World", "Abyss", "Forge", "Ritual" } :: { Name }

Route.FINALES = {
	Vault = Vault,
	Forge = Forge,
	Concert = Concert,
	Abyss = Abyss,
	Ritual = Ritual,
} :: { [string]: Finale.Make }

local left: { Name } = {}
local latest: Name? = nil

-- City only if the creature is strong enough for it.
local function fits(name: Name, rank: number): boolean
	return name ~= "City" or rank >= Catalog.CITY_RANK
end

local function draw(rank: number): Name?
	local choice: { number } = {}
	for index, name in left do
		if fits(name, rank) and name ~= latest then
			table.insert(choice, index)
		end
	end
	if #choice == 0 then
		return nil
	end
	return table.remove(left, choice[math.random(#choice)])
end

-- nil if the result is too weak for a show.
function Route.next(rank: number): Name?
	if rank < Route.LEAST_RANK then
		return nil
	end
	local name = draw(rank)
	if not name then
		left = table.clone(Route.NAMES)
		name = draw(rank)
	end
	latest = name
	return name
end

return Route
