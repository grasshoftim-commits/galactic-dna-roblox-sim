--!strict
-- Map of the medieval planet: the castle and its archers, the village, the market, the tournament
-- ground, watch towers, bridges, forest and graveyard, see MapKit. The server builds from it.

local MapKit = require(script.Parent.MapKit)
local PlanetMap = require(script.Parent.PlanetMap)
local WorldSize = require(script.Parent.WorldSize)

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
	| "watermill"
	| "pasture"
	| "goods"
	| "lion"
	| "rampart"
	| "bastion"
	| "abbey"
	| "stones"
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
local RADIUS = WorldSize.radius("medieval")
-- It sits in the rim, opposite the landing zone.
local CASTLE: MapKit.Circle = { at = v(0, -(RADIUS + 58)), radius = 136 }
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
	{ kind = "house", at = v(-86, 213), radius = 14, height = 26, turn = -100 },
	{ kind = "house", at = v(-140, 182), radius = 14, height = 31, turn = -150 },
	{ kind = "house", at = v(-88, 154), radius = 14, height = 28, turn = -70 },
	{ kind = "house", at = v(-145, 122), radius = 14, height = 25, turn = -110 },
	{ kind = "house", at = v(-196, 219), radius = 14, height = 27, turn = -140 },
	{ kind = "house", at = v(-200, 152), radius = 14, height = 33, turn = 190 },
	{ kind = "well", at = v(-52, 200), radius = 5, height = 13, turn = 0 },
	{ kind = "mill", at = v(-272, 140), radius = 14, height = 56, turn = -140 },
	{ kind = "tent", at = v(83, 221), radius = 8, height = 16, turn = 90 },
	{ kind = "tent", at = v(124, 184), radius = 8, height = 16, turn = 110 },
	{ kind = "tent", at = v(78, 164), radius = 8, height = 16, turn = 80 },
	{ kind = "tent", at = v(134, 237), radius = 8, height = 16, turn = 130 },
	{ kind = "tent", at = v(176, 212), radius = 8, height = 16, turn = 120 },
	{ kind = "forge", at = v(230, 193), radius = 14, height = 26, turn = 130 },
	{ kind = "pavilion", at = v(290, 67), radius = 9, height = 24, turn = 90 },
	{ kind = "pavilion", at = v(286, 113), radius = 9, height = 24, turn = 100 },
	{ kind = "watch", at = v(-249, 62), radius = 9, height = 44, turn = 200 },
	{ kind = "watch", at = v(71, -71), radius = 9, height = 44, turn = 180 },
	{ kind = "watch", at = v(-124, -108), radius = 9, height = 44, turn = 195 },
	{ kind = "watch", at = v(193, -120), radius = 9, height = 44, turn = 165 },
	{ kind = "watch", at = v(279, -2), radius = 9, height = 44, turn = 150 },
	-- So many that one of them is near everywhere: most arrows come from here, see Throwers.
	{ kind = "watch", at = v(52, 224), radius = 9, height = 40, turn = 170, crew = 2 },
	{ kind = "watch", at = v(-48, 136), radius = 9, height = 44, turn = 185, crew = 2 },
	{ kind = "watch", at = v(-235, 187), radius = 9, height = 46, turn = 210 },
	{ kind = "watch", at = v(200, 244), radius = 9, height = 42, turn = 150 },
	{ kind = "watch", at = v(-83, 256), radius = 9, height = 42, turn = 190 },
	{ kind = "watch", at = v(-53, -85), radius = 9, height = 48, turn = 185, crew = 2 },
	{ kind = "watch", at = v(-131, -177), radius = 9, height = 46, turn = 200 },
	{ kind = "watch", at = v(97, -267), radius = 9, height = 46, turn = 170 },
	{ kind = "watch", at = v(302, -88), radius = 9, height = 42, turn = 140 },
	{ kind = "table", at = v(117, 16), radius = 12, height = 6, turn = 0 },
	{ kind = "camp", at = v(-235, 12), radius = 6, height = 10, turn = 30 },
	{ kind = "targets", at = v(-193, -134), radius = 12, height = 9, turn = 200 },
	{ kind = "rack", at = v(175, 166), radius = 7, height = 9, turn = 160 },
	{ kind = "statue", at = v(0, 83), radius = 14, height = 40, turn = 180 },
	{ kind = "oak", at = v(85, 99), radius = 7, height = 46, turn = 20 },
	{ kind = "oak", at = v(-325, 14), radius = 7, height = 42, turn = 70 },
	{ kind = "grove", at = v(263, -101), radius = 15, height = 40, turn = 0 },
	{ kind = "grove", at = v(304, -145), radius = 15, height = 44, turn = 40 },
	{ kind = "grove", at = v(246, -161), radius = 15, height = 42, turn = 80 },
	{ kind = "grove", at = v(198, -187), radius = 15, height = 38, turn = 120 },
	{ kind = "crypt", at = v(-302, -140), radius = 11, height = 20, turn = -130 },
	{ kind = "ruin", at = v(-196, -191), radius = 13, height = 34, turn = -150 },
	{ kind = "catapult", at = v(-74, -214), radius = 13, height = 24, turn = 180 },
	{ kind = "catapult", at = v(74, -214), radius = 13, height = 24, turn = 180 },
	{ kind = "siege", at = v(154, -251), radius = 12, height = 52, turn = 20 },
	{ kind = "sword", at = v(131, -67), radius = 11, height = 42, turn = 180 },
	{ kind = "skeleton", at = v(-193, -76), radius = 17, height = 22, turn = 220 },
	{ kind = "hay", at = v(-44, 38), radius = 5, height = 8, turn = 0 },
	{ kind = "hay", at = v(-138, 62), radius = 5, height = 9, turn = 0 },
	{ kind = "hay", at = v(-82, 90), radius = 5, height = 7, turn = 0 },
	-- To marvel at: a crooked tower, the helmet of a giant and a chest that bites.
	{ kind = "wizard", at = v(-203, 90), radius = 13, height = 62, turn = 215 },
	{ kind = "helm", at = v(117, 136), radius = 14, height = 22, turn = 135 },
	{ kind = "mimic", at = v(182, -71), radius = 12, height = 18, turn = 140 },
	-- The second quarter of the village, with an inn at the tournament and two lonely farms.
	{ kind = "house", at = v(-196, 272), radius = 14, height = 29, turn = -20 },
	{ kind = "house", at = v(-240, 232), radius = 14, height = 26, turn = -70 },
	{ kind = "house", at = v(262, 146), radius = 14, height = 32, turn = 90 },
	{ kind = "house", at = v(-288, 44), radius = 14, height = 24, turn = -60 },
	{ kind = "house", at = v(266, -204), radius = 14, height = 27, turn = 127 },
	{ kind = "oak", at = v(-258, 200), radius = 7, height = 38, turn = 0 },
	{ kind = "oak", at = v(-120, 238), radius = 7, height = 40, turn = 130 },
	{ kind = "oak", at = v(-162, 76), radius = 7, height = 44, turn = 60 },
	{ kind = "hay", at = v(-294, 72), radius = 5, height = 8, turn = 0 },
	{ kind = "pasture", at = v(-254, 102), radius = 12, height = 6, turn = 15 },
	-- At the river: a water mill and the places where boats are unloaded.
	{ kind = "watermill", at = v(-122, -14), radius = 13, height = 28, turn = 105 },
	{ kind = "goods", at = v(80, -4), radius = 11, height = 7, turn = 200 },
	{ kind = "goods", at = v(44, 130), radius = 11, height = 7, turn = 60 },
	-- Travellers rest between the rockets and the market.
	{ kind = "camp", at = v(-56, 262), radius = 6, height = 10, turn = 0 },
	{ kind = "pavilion", at = v(62, 262), radius = 9, height = 24, turn = 100 },
	{ kind = "pavilion", at = v(88, 300), radius = 9, height = 24, turn = 60 },
	{ kind = "oak", at = v(106, 262), radius = 7, height = 42, turn = 20 },
	{ kind = "oak", at = v(-94, 306), radius = 7, height = 44, turn = 200 },
	-- Golden lions guard the road to the castle.
	{ kind = "lion", at = v(-25, -80), radius = 6, height = 20, turn = 270 },
	{ kind = "lion", at = v(25, -80), radius = 6, height = 20, turn = 90 },
	{ kind = "lion", at = v(-25, -148), radius = 6, height = 20, turn = 270 },
	{ kind = "lion", at = v(25, -148), radius = 6, height = 20, turn = 90 },
	{ kind = "lion", at = v(-25, -214), radius = 6, height = 20, turn = 270 },
	{ kind = "lion", at = v(25, -214), radius = 6, height = 20, turn = 90 },
	-- The camp of the army in front of the castle.
	{ kind = "rampart", at = v(-46, -264), radius = 11, height = 15, turn = 0 },
	{ kind = "rampart", at = v(46, -264), radius = 11, height = 15, turn = 0 },
	{ kind = "siege", at = v(-84, -268), radius = 12, height = 52, turn = 0 },
	{ kind = "rack", at = v(72, -246), radius = 7, height = 9, turn = 30 },
	{ kind = "catapult", at = v(124, -124), radius = 13, height = 24, turn = 180 },
	{ kind = "pavilion", at = v(122, -300), radius = 9, height = 24, turn = 150 },
	{ kind = "pavilion", at = v(180, -292), radius = 9, height = 24, turn = 200 },
	{ kind = "camp", at = v(151, -290), radius = 6, height = 10, turn = 0 },
	{ kind = "camp", at = v(-90, -72), radius = 6, height = 10, turn = 0 },
	{ kind = "rack", at = v(-92, -102), radius = 7, height = 9, turn = 200 },
	{ kind = "bastion", at = v(244, 8), radius = 7, height = 30, turn = 180 },
	{ kind = "bastion", at = v(-294, 176), radius = 7, height = 30, turn = 210 },
	-- An abbey that nobody has prayed in for a long time, and the older stones of the druids.
	{ kind = "abbey", at = v(-242, -178), radius = 24, height = 27, turn = -130 },
	{ kind = "stones", at = v(-224, -116), radius = 9, height = 7, turn = 0 },
	{ kind = "grove", at = v(-262, -60), radius = 15, height = 36, turn = 30 },
	{ kind = "grove", at = v(-152, -146), radius = 15, height = 40, turn = 60 },
	{ kind = "watch", at = v(-198, -262), radius = 9, height = 46, turn = 200 },
	{ kind = "watch", at = v(-306, -56), radius = 9, height = 42, turn = 235 },
	{ kind = "watch", at = v(324, 34), radius = 9, height = 44, turn = 110 },
}

local GATE = { at = v(0, 276), half = 32, height = 36, radius = 6 } -- the first thing one sees
local FIELD: Area = { at = v(-92, 53), width = 74, length = 52 }
local GRAVEYARD: Area = { at = v(-274, -113), width = 74, length = 62 }
-- Knights ride along both sides of the barrier; a stand for the crowd is behind it.
local TOURNAMENT: Area = { at = v(203, 76), width = 108, length = 54 }
local STAND = { at = v(203, 124), width = 56 }

-- Side roads to the village, the market and the tournament.
local WAYS: { { Vector3 } } = {
	{ v(-23, 184), v(-112, 184) },
	{ v(-112, 184), v(-165, 238) },
	{ v(-165, 238), v(-215, 252) },
	{ v(23, 189), v(150, 216) },
	{ v(34, 76), v(136, 76) },
	{ v(-32, 104), v(-127, 147) },
}

local RIVER_HALF = 8 -- shallow, nobody gets hurt in it
local RIVER = PlanetMap.river({
	v(-371, -39),
	v(-302, -16),
	v(-235, -35),
	v(-175, -21),
	v(-92, -39),
	v(0, -23),
	v(94, -35),
	v(175, -16),
	v(230, -35),
	v(286, -53),
	v(371, -48),
})
-- Across the river, along Z.
local BRIDGES: { Vector3 } = { v(-175, -21), v(0, -23), v(175, -16) }
local BRIDGE = { width = 20, length = 34 }

-- Boats on the river; `bank` is the side of their jetty, 1 is to the right of the boat.
local BOATS: { { at: Vector3, turn: number, bank: number } } = {
	{ at = v(92, -35), turn = 90, bank = -1 },
	{ at = v(-78, -38), turn = 80, bank = 1 },
	{ at = v(236, -34), turn = 65, bank = -1 },
}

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
for z = 280, -290, -16 do -- the road
	cover(v(0, z), 11)
end
for _, way in WAYS do
	local steps = math.ceil((way[2] - way[1]).Magnitude / 10)
	for i = 0, steps do
		cover(way[1]:Lerp(way[2], i / steps), 6)
	end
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
	radius = RADIUS,
	landmark = CASTLE,
	solids = solids,
	soft = soft,
	throwers = throwers,
	hills = {
		{ at = v(62, -143), radius = 20, layers = 5 },
		{ at = v(-62, -147), radius = 21, layers = 5 },
		{ at = v(136, -184), radius = 21, layers = 5 },
		{ at = v(-140, -251), radius = 24, layers = 6 },
		{ at = v(233, -240), radius = 22, layers = 5 },
		{ at = v(-256, -226), radius = 19, layers = 5 },
		{ at = v(62, 32), radius = 20, layers = 5 },
		{ at = v(-173, 28), radius = 21, layers = 5 },
		{ at = v(300, 152), radius = 17, layers = 4 },
		{ at = v(140, 283), radius = 18, layers = 4 },
		{ at = v(-140, 281), radius = 20, layers = 4 },
		{ at = v(-327, 85), radius = 17, layers = 4 },
		{ at = v(-116, -310), radius = 19, layers = 5 },
		{ at = v(328, -10), radius = 17, layers = 4 },
		{ at = v(-148, -68), radius = 19, layers = 4 },
		{ at = v(274, 192), radius = 17, layers = 4 },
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
	WAYS = WAYS,
	RIVER = RIVER,
	RIVER_HALF = RIVER_HALF,
	BRIDGES = BRIDGES,
	BOATS = BOATS,
	BRIDGE = BRIDGE,
})
