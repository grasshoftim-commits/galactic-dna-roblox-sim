--!strict
-- Which place a fusion is shown in. Every planet has one of its own, and five belong to nobody. The
-- first fusion of a planet is always in its own place, after that none comes back too soon.

local Places = script.Parent.Places
local Abyss = require(Places.Abyss)
local Concert = require(Places.Concert)
local Desert = require(Places.Desert)
local Dino = require(Places.Dino)
local Electro = require(Places.Electro)
local Forge = require(Places.Forge)
local Horror = require(Places.Horror)
local Ice = require(Places.Ice)
local Jungle = require(Places.Jungle)
local Magma = require(Places.Magma)
local Medieval = require(Places.Medieval)
local Olympus = require(Places.Olympus)
local Place = require(script.Parent.Place)
local Ritual = require(Places.Ritual)
local Shadow = require(Places.Shadow)
local Vault = require(Places.Vault)

local PAUSE = 3 -- shows until a place may come back

local Route = {}

-- By planet id, or a name of their own.
Route.PLACES = {
	magma = Magma,
	electro = Electro,
	ice = Ice,
	desert = Desert,
	jungle = Jungle,
	horror = Horror,
	olympus = Olympus,
	medieval = Medieval,
	shadow = Shadow,
	dino = Dino,
	Vault = Vault,
	Forge = Forge,
	Concert = Concert,
	Abyss = Abyss,
	Ritual = Ritual,
} :: { [string]: Place.Make }
local FREE = { "Vault", "Forge", "Concert", "Abyss", "Ritual" }

local shows = 0
local seen: { [string]: number } = {} -- the number of the show

function Route.next(first: string, second: string): string
	shows += 1
	local choice: { string } = {}
	local own = if first == second then { first } else { first, second }
	for _, name in own do
		if Route.PLACES[name] and not seen[name] then
			table.insert(choice, name)
		end
	end
	if #choice == 0 then
		for _, list in { own, FREE } do
			for _, name in list do
				local last = seen[name]
				if Route.PLACES[name] and (not last or shows - last > PAUSE) then
					table.insert(choice, name)
				end
			end
		end
	end
	local name = choice[math.random(#choice)] or FREE[1]
	seen[name] = shows
	return name
end

return Route
