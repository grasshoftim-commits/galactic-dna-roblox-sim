--!strict
-- Map of the medieval planet: the castle and its archers, the village, the market, the tournament
-- ground, watch towers, bridges, forest and graveyard, see MapKit. The server builds from it.

local MapKit = require(script.Parent.MapKit)
local PlanetMap = require(script.Parent.PlanetMap)

local v = MapKit.v

export type Kind =
	"house"
	| "forge"
	| "mill"
	| "well"
	| "tent"
	| "pavilion"
	| "watch"
	| "statue"
	| "grove"
	| "oak"
	| "crypt"
	| "ruin"
	| "catapult"
	| "siege"
	| "sword"
	| "skeleton"
	| "hay"
	| "table"
	| "camp"
	| "targets"
	| "rack"
	| "wizard"
	| "helm"
	| "mimic"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
-- `crew` is the number of archers on a wooden tower, one if it is missing.
export type Thing = {
	kind: Kind,
	at: Vector3,
	radius: number,
	height: number,
	turn: number,
	crew: number?,
}
-- `foot` is an offset with height.
export type Archer = { foot: Vector3, turn: number }
export type Area = { at: Vector3, width: number, length: number }
-- A tower of the castle: degrees from the landing zone, seen from the middle of the castle.
export type Tower = { angle: number, height: number }

local ORIGIN = Vector3.new(6000, 0, 12000)
local CASTLE: MapKit.Circle = { at = v(0, -388), radius = 136 }
local WALL = { radius = 120, height = 42, thick = 12, tower = 13 }
local TOWERS: { Tower } = {
	{ angle = -76, height = 84 },
	{ angle = -46, height = 60 },
	{ angle = -16, height = 72 },
	{ angle = 16, height = 72 },
	{ angle = 46, height = 60 },
	{ angle = 76, height = 84 },
}

local THINGS: { Thing } = {
	{ kind = "house", at = v(-75, 185), radius = 14, height = 26, turn = -100 },
	{ kind = "house", at = v(-122, 158), radius = 14, height = 31, turn = -150 },
	{ kind = "house", at = v(-76, 134), radius = 14, height = 28, turn = -70 },
	{ kind = "house", at = v(-126, 106), radius = 14, height = 25, turn = -110 },
	{ kind = "house", at = v(-170, 190), radius = 14, height = 27, turn = -140 },
	{ kind = "house", at = v(-174, 132), radius = 14, height = 33, turn = 190 },
	{ kind = "well", at = v(-44, 160), radius = 5, height = 13, turn = 0 },
	{ kind = "mill", at = v(-236, 122), radius = 14, height = 56, turn = -140 },
	{ kind = "tent", at = v(72, 186), radius = 8, height = 16, turn = 90 },
	{ kind = "tent", at = v(108, 160), radius = 8, height = 16, turn = 110 },
	{ kind = "tent", at = v(68, 142), radius = 8, height = 16, turn = 80 },
	{ kind = "tent", at = v(116, 206), radius = 8, height = 16, turn = 130 },
	{ kind = "tent", at = v(150, 182), radius = 8, height = 16, turn = 120 },
	{ kind = "forge", at = v(200, 168), radius = 14, height = 26, turn = 130 },
	{ kind = "pavilion", at = v(252, 58), radius = 9, height = 24, turn = 90 },
	{ kind = "pavilion", at = v(248, 98), radius = 9, height = 24, turn = 100 },
	{ kind = "watch", at = v(-216, 54), radius = 9, height = 44, turn = 200 },
	{ kind = "watch", at = v(62, -62), radius = 9, height = 44, turn = 180 },
	{ kind = "watch", at = v(-108, -94), radius = 9, height = 44, turn = 195 },
	{ kind = "watch", at = v(168, -104), radius = 9, height = 44, turn = 165 },
	{ kind = "watch", at = v(242, -2), radius = 9, height = 44, turn = 150 },
	-- So many that one of them is near everywhere: most arrows come from here, see Throwers.
	{ kind = "watch", at = v(50, 168), radius = 9, height = 40, turn = 170, crew = 2 },
	{ kind = "watch", at = v(-42, 104), radius = 9, height = 44, turn = 185, crew = 2 },
	{ kind = "watch", at = v(-204, 162), radius = 9, height = 46, turn = 210 },
	{ kind = "watch", at = v(174, 212), radius = 9, height = 42, turn = 150 },
	{ kind = "watch", at = v(-72, 222), radius = 9, height = 42, turn = 190 },
	{ kind = "watch", at = v(-46, -74), radius = 9, height = 48, turn = 185, crew = 2 },
	{ kind = "watch", at = v(-114, -154), radius = 9, height = 46, turn = 200 },
	{ kind = "watch", at = v(84, -232), radius = 9, height = 46, turn = 170 },
	{ kind = "watch", at = v(262, -76), radius = 9, height = 42, turn = 140 },
	{ kind = "table", at = v(102, 14), radius = 12, height = 6, turn = 0 },
	{ kind = "camp", at = v(-204, 10), radius = 6, height = 10, turn = 30 },
	{ kind = "targets", at = v(-168, -116), radius = 12, height = 9, turn = 200 },
	{ kind = "rack", at = v(152, 144), radius = 7, height = 9, turn = 160 },
	{ kind = "statue", at = v(0, 72), radius = 14, height = 40, turn = 180 },
	{ kind = "oak", at = v(74, 86), radius = 7, height = 46, turn = 20 },
	{ kind = "oak", at = v(-282, 12), radius = 7, height = 42, turn = 70 },
	{ kind = "grove", at = v(228, -88), radius = 15, height = 40, turn = 0 },
	{ kind = "grove", at = v(264, -126), radius = 15, height = 44, turn = 40 },
	{ kind = "grove", at = v(214, -140), radius = 15, height = 42, turn = 80 },
	{ kind = "grove", at = v(172, -162), radius = 15, height = 38, turn = 120 },
	{ kind = "crypt", at = v(-262, -122), radius = 11, height = 20, turn = -130 },
	{ kind = "ruin", at = v(-170, -166), radius = 13, height = 34, turn = -150 },
	{ kind = "catapult", at = v(-64, -186), radius = 13, height = 24, turn = 180 },
	{ kind = "catapult", at = v(64, -186), radius = 13, height = 24, turn = 180 },
	{ kind = "siege", at = v(134, -218), radius = 12, height = 52, turn = 20 },
	{ kind = "sword", at = v(114, -58), radius = 11, height = 42, turn = 180 },
	{ kind = "skeleton", at = v(-168, -66), radius = 17, height = 22, turn = 220 },
	{ kind = "hay", at = v(-52, 28), radius = 5, height = 8, turn = 0 },
	{ kind = "hay", at = v(-104, 62), radius = 5, height = 9, turn = 0 },
	{ kind = "hay", at = v(-70, 72), radius = 5, height = 7, turn = 0 },
	-- To marvel at: a crooked tower, the helmet of a giant and a chest that bites.
	{ kind = "wizard", at = v(-176, 78), radius = 13, height = 62, turn = 215 },
	{ kind = "helm", at = v(102, 118), radius = 14, height = 22, turn = 135 },
	{ kind = "mimic", at = v(158, -62), radius = 12, height = 18, turn = 140 },
}

local GATE = { at = v(0, 226), half = 32, height = 36, radius = 6 } -- the first thing one sees
local FIELD: Area = { at = v(-80, 46), width = 74, length = 52 }
local GRAVEYARD: Area = { at = v(-238, -98), width = 74, length = 62 }
-- Knights ride along both sides of the barrier; a stand for the crowd is behind it.
local TOURNAMENT: Area = { at = v(176, 66), width = 108, length = 54 }
local STAND = { at = v(176, 108), width = 56 }

local RIVER_HALF = 8 -- shallow, nobody gets hurt in it
local RIVER = PlanetMap.river({
	v(-322, -34),
	v(-262, -14),
	v(-204, -30),
	v(-152, -18),
	v(-80, -34),
	v(0, -20),
	v(82, -30),
	v(152, -14),
	v(200, -30),
	v(248, -46),
	v(322, -42),
})
-- Across the river, along Z.
local BRIDGES: { Vector3 } = { v(-152, -18), v(0, -20), v(152, -14) }
local BRIDGE = { width = 20, length = 34 }

local solids: { MapKit.Circle } = {}
local soft: { MapKit.Circle } = {}
local archers: { Archer } = {}
local function solid(at: Vector3, radius: number)
	table.insert(solids, { at = at, radius = radius })
end
local function cover(at: Vector3, radius: number)
	table.insert(soft, { at = at, radius = radius })
end

for _, thing in THINGS do
	solid(thing.at, thing.radius)
	if thing.kind == "watch" then
		local foot = thing.at + Vector3.new(0, thing.height, 0)
		if thing.crew == 2 then
			-- Back to back.
			local frame = CFrame.new(foot) * CFrame.Angles(0, math.rad(thing.turn), 0)
			table.insert(archers, { foot = frame * Vector3.new(-3.4, 0, -2.4), turn = thing.turn })
			table.insert(
				archers,
				{ foot = frame * Vector3.new(3.4, 0, 2.4), turn = thing.turn + 180 }
			)
		else
			table.insert(archers, { foot = foot, turn = thing.turn })
		end
	end
end
local onTowers = #archers -- the rest of them stands on the castle
for _, side in { -1, 1 } do
	solid(GATE.at + v(side * GATE.half, 0), GATE.radius)
	for _, bridge in BRIDGES do
		for z = -1, 1 do
			solid(bridge + v(side * BRIDGE.width / 2, z * 11), 2.5)
		end
	end
end
for i = -4, 4 do
	solid(TOURNAMENT.at + v(i * 9, 0), 3)
end
for i = -1, 1 do
	solid(STAND.at + v(i * STAND.width / 3, 0), 9)
	cover(TOURNAMENT.at + v(i * 34, 0), 32)
	cover(FIELD.at + v(i * 16, 0), 28)
	cover(GRAVEYARD.at + v(i * 12, 0), 30)
end
for z = 230, -240, -16 do -- the road
	cover(v(0, z), 11)
end
for i = 2, #RIVER.points do
	local from, to = RIVER.points[i - 1], RIVER.points[i]
	for k = 0, 4 do
		cover(from:Lerp(to, k / 4), RIVER_HALF + 2)
	end
end

-- Where a tower or a piece of wall stands, `out` studs from the middle of the castle.
local function castleSpot(degrees: number, out: number, height: number): Vector3
	local angle = math.rad(degrees)
	return CASTLE.at + Vector3.new(math.sin(angle) * out, height, math.cos(angle) * out)
end
local function guard(degrees: number, out: number, height: number)
	-- They look outwards, but never far away from the landing zone.
	table.insert(archers, {
		foot = castleSpot(degrees, out, height),
		turn = 180 + math.clamp(degrees, -30, 30),
	})
end
for _, tower in TOWERS do
	if math.abs(tower.angle) < 60 then
		guard(tower.angle, WALL.radius + 4, tower.height)
	end
end
-- The walls are straight between their towers, so their middle is closer to the castle.
for _, side in { -1, 1 } do
	local from = castleSpot(side * 16, WALL.radius, WALL.height)
	local to = castleSpot(side * 46, WALL.radius, WALL.height)
	table.insert(archers, { foot = from:Lerp(to, 0.5), turn = 180 + side * 20 })
	local gate = castleSpot(0, WALL.radius * math.cos(math.rad(16)), WALL.height + 14)
	table.insert(archers, { foot = gate + v(side * 9, 0), turn = 180 })
end

-- From the feet of an archer, who looks along -Z.
local SHOULDER = Vector3.new(1.9, 5.6, 0)
local BOW = Vector3.new(1.9, 5.6, -3.6)
local throwers: { Vector3 } = {}
local towerThrowers: { Vector3 }, castleThrowers: { Vector3 } = {}, {}
for index, archer in archers do
	local frame = CFrame.new(archer.foot) * CFrame.Angles(0, math.rad(archer.turn), 0)
	table.insert(throwers, frame * BOW)
	table.insert(if index <= onTowers then towerThrowers else castleThrowers, frame * BOW)
end

local base = MapKit.new({
	origin = ORIGIN,
	radius = 330,
	landmark = CASTLE,
	solids = solids,
	soft = soft,
	throwers = throwers,
	hills = {
		{ at = v(54, -124), radius = 20, layers = 5 },
		{ at = v(-54, -128), radius = 21, layers = 5 },
		{ at = v(118, -160), radius = 21, layers = 5 },
		{ at = v(-122, -218), radius = 24, layers = 6 },
		{ at = v(202, -208), radius = 22, layers = 5 },
		{ at = v(-222, -196), radius = 19, layers = 5 },
		{ at = v(54, 28), radius = 20, layers = 5 },
		{ at = v(-150, 24), radius = 21, layers = 5 },
		{ at = v(270, 134), radius = 17, layers = 4 },
		{ at = v(122, 246), radius = 18, layers = 4 },
		{ at = v(-122, 244), radius = 20, layers = 4 },
		{ at = v(-284, 74), radius = 17, layers = 4 },
	},
})

return table.freeze({
	ORIGIN = base.ORIGIN,
	RADIUS = base.RADIUS,
	LANDING = base.LANDING,
	HILLS = base.HILLS,
	THROWERS = base.THROWERS,
	TOWER_THROWERS = towerThrowers,
	CASTLE_THROWERS = castleThrowers,
	isBlocked = base.isBlocked,
	heightAt = base.heightAt,
	isSafe = base.isSafe,
	isFree = base.isFree,
	castleSpot = castleSpot,
	CASTLE = CASTLE,
	WALL = WALL,
	TOWERS = TOWERS,
	THINGS = THINGS,
	ARCHERS = archers,
	SHOULDER = SHOULDER,
	BOW = BOW,
	GATE = GATE,
	FIELD = FIELD,
	GRAVEYARD = GRAVEYARD,
	TOURNAMENT = TOURNAMENT,
	STAND = STAND,
	RIVER = RIVER,
	RIVER_HALF = RIVER_HALF,
	BRIDGES = BRIDGES,
	BRIDGE = BRIDGE,
})
