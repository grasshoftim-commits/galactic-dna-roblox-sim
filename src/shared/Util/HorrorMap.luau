--!strict
-- Map of the horror planet: where houses, graves, dead trees, giant pumpkins and the carnival are,
-- see MapKit. The server builds the planet from it. Between two solid things there is always room
-- for a rolling pumpkin.

local HorrorExtras = require(script.Parent.HorrorExtras)
local MapKit = require(script.Parent.MapKit)
local WorldSize = require(script.Parent.WorldSize)

local v = MapKit.v

export type Kind =
	"house"
	| "church"
	| "crypt"
	| "tomb"
	| "tree"
	| "pumpkin"
	| "tent"
	| "ferris"
	| "wagon"
	| "booth"
	| "well"
	| "kettle"
	| "lantern"
	| "signpost"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- Painted on the ground: middle, width along X and length along Z.
export type Field = { at: Vector3, width: number, length: number }

local ORIGIN = Vector3.new(-12000, 0, 0)
local RADIUS = WorldSize.radius("horror")

local THINGS: { Thing } = {
	{ kind = "well", at = v(0, 100), radius = 10, height = 26, turn = 180 },
	{ kind = "signpost", at = v(21, 67), radius = 1.6, height = 20, turn = 180 },
	-- The village on both sides of the road.
	{ kind = "house", at = v(-86, 180), radius = 15, height = 46, turn = -120 },
	{ kind = "house", at = v(88, 176), radius = 15, height = 42, turn = 120 },
	{ kind = "house", at = v(-65, 21), radius = 15, height = 44, turn = -115 },
	{ kind = "house", at = v(67, 6), radius = 15, height = 48, turn = 120 },
	{ kind = "kettle", at = v(-54, 138), radius = 5, height = 9, turn = 0 },
	{ kind = "kettle", at = v(44, -27), radius = 5, height = 9, turn = 40 },
	-- The graveyard with its church.
	{ kind = "church", at = v(-255, 136), radius = 23, height = 124, turn = -135 },
	{ kind = "crypt", at = v(-220, 42), radius = 16, height = 28, turn = -100 },
	{ kind = "tomb", at = v(-140, 31), radius = 4, height = 14, turn = -160 },
	{ kind = "tomb", at = v(-140, 98), radius = 4, height = 12, turn = -170 },
	{ kind = "tomb", at = v(-167, 25), radius = 4, height = 12, turn = -150 },
	{ kind = "tomb", at = v(-167, 105), radius = 4, height = 15, turn = -165 },
	{ kind = "tomb", at = v(-192, 90), radius = 4, height = 13, turn = -150 },
	{ kind = "tomb", at = v(-178, 65), radius = 4, height = 16, turn = -120 },
	-- The dead forest.
	{ kind = "tree", at = v(-134, -65), radius = 4.5, height = 52, turn = 200 },
	{ kind = "tree", at = v(-174, -48), radius = 4.5, height = 60, turn = 150 },
	{ kind = "tree", at = v(-217, -65), radius = 4.5, height = 54, turn = -130 },
	{ kind = "tree", at = v(-268, -46), radius = 4.5, height = 62, turn = -100 },
	{ kind = "tree", at = v(-153, -105), radius = 4.5, height = 58, turn = 215 },
	{ kind = "tree", at = v(-194, -113), radius = 4.5, height = 66, turn = -150 },
	{ kind = "tree", at = v(-125, -144), radius = 4.5, height = 56, turn = 170 },
	{ kind = "tree", at = v(-169, -161), radius = 4.5, height = 64, turn = -160 },
	{ kind = "tree", at = v(-209, -186), radius = 4.5, height = 60, turn = -140 },
	{ kind = "tree", at = v(-128, -205), radius = 4.5, height = 62, turn = 190 },
	-- The pumpkin field and two guards in front of the mansion.
	{ kind = "pumpkin", at = v(157, -113), radius = 20, height = 34, turn = 150 },
	{ kind = "pumpkin", at = v(111, -65), radius = 11, height = 18, turn = 140 },
	{ kind = "pumpkin", at = v(207, -69), radius = 13, height = 20, turn = 125 },
	{ kind = "pumpkin", at = v(102, -148), radius = 10, height = 19, turn = 165 },
	{ kind = "pumpkin", at = v(215, -144), radius = 12, height = 22, turn = 135 },
	{ kind = "pumpkin", at = v(-48, -238), radius = 10, height = 18, turn = 190 },
	{ kind = "pumpkin", at = v(48, -238), radius = 10, height = 18, turn = 170 },
	-- The abandoned carnival.
	{ kind = "tent", at = v(205, 157), radius = 30, height = 62, turn = 115 },
	{ kind = "ferris", at = v(236, 38), radius = 24, height = 104, turn = 135 },
	{ kind = "booth", at = v(146, 100), radius = 7, height = 20, turn = 120 },
	{ kind = "wagon", at = v(140, 194), radius = 10, height = 15, turn = 125 },
	-- The witch has carried her kettle behind the graveyard, where three dead trees keep the wind off.
	{ kind = "kettle", at = v(-182, 152), radius = 5, height = 10, turn = 20 },
	{ kind = "tree", at = v(-210, 163), radius = 4.5, height = 50, turn = -140 },
	{ kind = "tree", at = v(-156, 162), radius = 4.5, height = 46, turn = 160 },
	{ kind = "tree", at = v(-264, 58), radius = 4.5, height = 56, turn = -95 },
	-- A house at the edge of the village, and a booth that sells sweets at the well.
	{ kind = "house", at = v(-104, 126), radius = 15, height = 43, turn = -110 },
	{ kind = "booth", at = v(57, 121), radius = 7, height = 20, turn = 110 },
	-- The old graves on the way to the mansion, which a spider guards, and those behind the pumpkins.
	{ kind = "tree", at = v(62, -190), radius = 4.5, height = 54, turn = 165 },
	{ kind = "tomb", at = v(180, -182), radius = 4, height = 14, turn = 150 },
	{ kind = "tree", at = v(138, -184), radius = 4.5, height = 58, turn = 160 },
	{ kind = "tomb", at = v(-96, -240), radius = 4, height = 15, turn = -165 },
	-- The wagon that never came to the carnival, with what it has lost.
	{ kind = "wagon", at = v(262, -95), radius = 10, height = 15, turn = 70 },
	{ kind = "pumpkin", at = v(279, -118), radius = 8, height = 14, turn = 120 },
	{ kind = "tree", at = v(152, -32), radius = 4.5, height = 52, turn = 130 },
	{ kind = "tree", at = v(88, 232), radius = 4.5, height = 48, turn = 35 },
	-- Along the road.
	{ kind = "lantern", at = v(-19, 205), radius = 1.6, height = 21, turn = -90 },
	{ kind = "lantern", at = v(19, 174), radius = 1.6, height = 19, turn = 90 },
	{ kind = "lantern", at = v(-19, 61), radius = 1.6, height = 20, turn = -90 },
	{ kind = "lantern", at = v(-19, -46), radius = 1.6, height = 21, turn = -90 },
	{ kind = "lantern", at = v(19, -92), radius = 1.6, height = 19, turn = 90 },
	{ kind = "lantern", at = v(-19, -138), radius = 1.6, height = 22, turn = -90 },
	{ kind = "lantern", at = v(19, -186), radius = 1.6, height = 20, turn = 90 },
	-- And everywhere else, so that a light is near when the bell tolls, see GhostHour.
	{ kind = "lantern", at = v(293, 42), radius = 1.6, height = 19, turn = -82 },
	{ kind = "lantern", at = v(-293, 10), radius = 1.6, height = 20, turn = 88 },
	{ kind = "lantern", at = v(240, -178), radius = 1.6, height = 21, turn = -126 },
	{ kind = "lantern", at = v(-220, -199), radius = 1.6, height = 22, turn = 132 },
	{ kind = "lantern", at = v(-230, 188), radius = 1.6, height = 19, turn = 51 },
	{ kind = "lantern", at = v(209, 209), radius = 1.6, height = 20, turn = -45 },
	{ kind = "lantern", at = v(136, 21), radius = 1.6, height = 21, turn = -81 },
	{ kind = "lantern", at = v(-167, -63), radius = 1.6, height = 22, turn = 111 },
	{ kind = "lantern", at = v(-105, -282), radius = 1.6, height = 19, turn = 160 },
	{ kind = "lantern", at = v(125, -272), radius = 1.6, height = 20, turn = -155 },
	{ kind = "lantern", at = v(-157, 73), radius = 1.6, height = 21, turn = 65 },
	{ kind = "lantern", at = v(94, 282), radius = 1.6, height = 22, turn = -18 },
	{ kind = "lantern", at = v(-105, 282), radius = 1.6, height = 19, turn = 20 },
	{ kind = "lantern", at = v(236, -58), radius = 1.6, height = 20, turn = -105 },
	{ kind = "lantern", at = v(125, -136), radius = 1.6, height = 21, turn = -137 },
	{ kind = "lantern", at = v(-282, -105), radius = 1.6, height = 22, turn = 110 },
	{ kind = "lantern", at = v(125, 136), radius = 1.6, height = 19, turn = -43 },
	{ kind = "lantern", at = v(-125, 178), radius = 1.6, height = 20, turn = 35 },
	{ kind = "lantern", at = v(-115, -178), radius = 1.6, height = 21, turn = 147 },
	{ kind = "lantern", at = v(220, 105), radius = 1.6, height = 22, turn = -65 },
	{ kind = "lantern", at = v(-282, 105), radius = 1.6, height = 19, turn = 70 },
	{ kind = "lantern", at = v(-105, 0), radius = 1.6, height = 20, turn = 90 },
	{ kind = "lantern", at = v(90, -44), radius = 1.6, height = 21, turn = -119 },
	{ kind = "lantern", at = v(63, 73), radius = 1.6, height = 22, turn = -41 },
	{ kind = "lantern", at = v(-209, 10), radius = 1.6, height = 19, turn = 87 },
	{ kind = "lantern", at = v(-28, -256), radius = 1.6, height = 20, turn = 173 },
}

local YARD: Field = { at = v(-180, 65), width = 120, length = 116 }
-- The iron gate of the graveyard, in the side that looks to the road.
local GATE = { at = YARD.at + v(YARD.width / 2, 0), half = 13, height = 24, radius = 3.5 }
local FIELD: Field = { at = v(157, -107), width = 132, length = 112 }
local ARCH = { at = v(0, RADIUS - 94), half = 46, height = 46, radius = 5 } -- the first thing one sees
-- The haunted mansion on its hill.
local MANSION: MapKit.Circle = { at = v(0, -(RADIUS + 58)), radius = 136 }

-- Around a lantern the ghosts cannot reach anybody.
local LIGHT_RADIUS = 15
local lights: { MapKit.Circle } = {}

local solids: { MapKit.Circle } = {}
local function solid(at: Vector3, radius: number)
	table.insert(solids, { at = at, radius = radius })
end
for _, thing in THINGS do
	solid(thing.at, thing.radius)
	if thing.kind == "lantern" then
		table.insert(lights, { at = thing.at, radius = LIGHT_RADIUS })
	end
end
for _, extra in HorrorExtras do
	solid(extra.at, extra.radius)
end
for _, side in { -1, 1 } do
	solid(ARCH.at + v(side * ARCH.half, 0), ARCH.radius)
	solid(GATE.at + v(0, side * GATE.half), GATE.radius)
end

-- Fields and the road as circles, so that nothing small lies around on them.
local soft: { MapKit.Circle } = {
	{ at = YARD.at, radius = 74 },
	{ at = FIELD.at, radius = 74 },
}
for z = -255, 245, 15 do
	table.insert(soft, { at = v(0, z), radius = 13 })
end

local base = MapKit.new({
	origin = ORIGIN,
	radius = RADIUS,
	landmark = MANSION,
	solids = solids,
	soft = soft,
	hills = {
		{ at = v(-75, -96), radius = 21, layers = 5 },
		{ at = v(59, -79), radius = 19, layers = 5 },
		{ at = v(-69, -186), radius = 23, layers = 6 },
		{ at = v(119, -224), radius = 25, layers = 6 },
		{ at = v(215, -207), radius = 20, layers = 5 },
		{ at = v(-257, -140), radius = 23, layers = 5 },
		{ at = v(282, -38), radius = 18, layers = 4 },
		{ at = v(138, 251), radius = 20, layers = 4 },
		{ at = v(-128, 259), radius = 18, layers = 4 },
		{ at = v(-203, 209), radius = 22, layers = 5 },
		{ at = v(272, 92), radius = 16, layers = 4 },
		{ at = v(-90, 232), radius = 13, layers = 3 },
	},
})

return table.freeze({
	ORIGIN = base.ORIGIN,
	RADIUS = base.RADIUS,
	LANDING = base.LANDING,
	HILLS = base.HILLS,
	isBlocked = base.isBlocked,
	heightAt = base.heightAt,
	isSafe = base.isSafe,
	isFree = base.isFree,
	MANSION = MANSION,
	THINGS = THINGS,
	YARD = YARD,
	GATE = GATE,
	FIELD = FIELD,
	ARCH = ARCH,
	LIGHTS = lights,
})
