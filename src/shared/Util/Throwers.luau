--!strict
-- Who throws at a spot. Most arrows of the medieval planet come from the wooden towers around the
-- spot, only a few from the castle; on all other planets everybody in reach has the same chance.

local MedievalMap = require(script.Parent.MedievalMap)

export type Crew = {
	main: { Vector3 }, -- the near ones of these throw most of the time
	others: { Vector3 },
	share: number, -- of the strikes that come from `main`
}

local NEAREST = 3 -- so many of the main ones take turns
local CLOSE = 20 -- the smaller, the more often it is the nearest one

local Throwers = {}

-- By planet id.
local CREWS: { [string]: Crew } = {
	medieval = {
		main = MedievalMap.TOWER_THROWERS,
		others = MedievalMap.CASTLE_THROWERS,
		share = 0.9,
	},
}
Throwers.CREWS = CREWS

local function distance(thrower: Vector3, spot: Vector3): number
	return Vector3.new(thrower.X - spot.X, 0, thrower.Z - spot.Z).Magnitude
end

local function inReach(list: { Vector3 }, spot: Vector3, reach: number): { Vector3 }
	local close: { Vector3 } = {}
	for _, thrower in list do
		if distance(thrower, spot) <= reach then
			table.insert(close, thrower)
		end
	end
	return close
end

local function anyOf(list: { Vector3 }, random: Random): Vector3?
	return if #list > 0 then list[random:NextInteger(1, #list)] else nil
end

-- One of the nearest, the closer the more likely.
local function nearOne(list: { Vector3 }, spot: Vector3, random: Random): Vector3?
	table.sort(list, function(a, b)
		return distance(a, spot) < distance(b, spot)
	end)
	local count = math.min(NEAREST, #list)
	local total = 0
	for i = 1, count do
		total += 1 / (distance(list[i], spot) + CLOSE) ^ 2
	end
	local rest = random:NextNumber() * total
	for i = 1, count do
		rest -= 1 / (distance(list[i], spot) + CLOSE) ^ 2
		if rest <= 0 then
			return list[i]
		end
	end
	return list[count]
end

-- `all` are the throwers of the planet; nil if nobody is within `reach` of the spot.
function Throwers.pick(
	planetId: string,
	all: { Vector3 },
	spot: Vector3,
	reach: number,
	random: Random
): Vector3?
	local crew = CREWS[planetId]
	if not crew then
		return anyOf(inReach(all, spot, reach), random)
	end
	local main = inReach(crew.main, spot, reach)
	local others = inReach(crew.others, spot, reach)
	if #main > 0 and (#others == 0 or random:NextNumber() < crew.share) then
		return nearOne(main, spot, random)
	end
	return anyOf(others, random)
end

return table.freeze(Throwers)
