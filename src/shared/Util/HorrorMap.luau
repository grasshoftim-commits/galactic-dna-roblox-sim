--!strict
-- Map of the horror planet: where houses, graves, dead trees, giant pumpkins and the carnival are,
-- see MapKit. The server builds the planet from it. Between two solid things there is always room
-- for a rolling pumpkin.

local HorrorExtras = require(script.Parent.HorrorExtras)
local MapKit = require(script.Parent.MapKit)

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
local RADIUS = 330

local THINGS: { Thing } = {
	{ kind = "well", at = v(0, 96), radius = 10, height = 26, turn = 180 },
	{ kind = "signpost", at = v(20, 64), radius = 1.6, height = 20, turn = 180 },
	-- The village on both sides of the road.
	{ kind = "house", at = v(-82, 172), radius = 15, height = 46, turn = -120 },
	{ kind = "house", at = v(84, 168), radius = 15, height = 42, turn = 120 },
	{ kind = "house", at = v(-62, 20), radius = 15, height = 44, turn = -115 },
	{ kind = "house", at = v(64, 6), radius = 15, height = 48, turn = 120 },
	{ kind = "kettle", at = v(-52, 132), radius = 5, height = 9, turn = 0 },
	{ kind = "kettle", at = v(42, -26), radius = 5, height = 9, turn = 40 },
	-- The graveyard with its church.
	{ kind = "church", at = v(-244, 130), radius = 23, height = 124, turn = -135 },
	{ kind = "crypt", at = v(-210, 40), radius = 16, height = 28, turn = -100 },
	{ kind = "tomb", at = v(-134, 30), radius = 4, height = 14, turn = -160 },
	{ kind = "tomb", at = v(-134, 94), radius = 4, height = 12, turn = -170 },
	{ kind = "tomb", at = v(-160, 24), radius = 4, height = 12, turn = -150 },
	{ kind = "tomb", at = v(-160, 100), radius = 4, height = 15, turn = -165 },
	{ kind = "tomb", at = v(-184, 86), radius = 4, height = 13, turn = -150 },
	{ kind = "tomb", at = v(-170, 62), radius = 4, height = 16, turn = -120 },
	-- The dead forest.
	{ kind = "tree", at = v(-128, -62), radius = 4.5, height = 52, turn = 200 },
	{ kind = "tree", at = v(-166, -46), radius = 4.5, height = 60, turn = 150 },
	{ kind = "tree", at = v(-208, -62), radius = 4.5, height = 54, turn = -130 },
	{ kind = "tree", at = v(-256, -44), radius = 4.5, height = 62, turn = -100 },
	{ kind = "tree", at = v(-146, -100), radius = 4.5, height = 58, turn = 215 },
	{ kind = "tree", at = v(-186, -108), radius = 4.5, height = 66, turn = -150 },
	{ kind = "tree", at = v(-120, -138), radius = 4.5, height = 56, turn = 170 },
	{ kind = "tree", at = v(-162, -154), radius = 4.5, height = 64, turn = -160 },
	{ kind = "tree", at = v(-200, -178), radius = 4.5, height = 60, turn = -140 },
	{ kind = "tree", at = v(-122, -196), radius = 4.5, height = 62, turn = 190 },
	-- The pumpkin field and two guards in front of the mansion.
	{ kind = "pumpkin", at = v(150, -108), radius = 20, height = 34, turn = 150 },
	{ kind = "pumpkin", at = v(106, -62), radius = 11, height = 18, turn = 140 },
	{ kind = "pumpkin", at = v(198, -66), radius = 13, height = 20, turn = 125 },
	{ kind = "pumpkin", at = v(98, -142), radius = 10, height = 19, turn = 165 },
	{ kind = "pumpkin", at = v(206, -138), radius = 12, height = 22, turn = 135 },
	{ kind = "pumpkin", at = v(-46, -228), radius = 10, height = 18, turn = 190 },
	{ kind = "pumpkin", at = v(46, -228), radius = 10, height = 18, turn = 170 },
	-- The abandoned carnival.
	{ kind = "tent", at = v(196, 150), radius = 30, height = 62, turn = 115 },
	{ kind = "ferris", at = v(226, 36), radius = 24, height = 104, turn = 135 },
	{ kind = "booth", at = v(140, 96), radius = 7, height = 20, turn = 120 },
	{ kind = "wagon", at = v(134, 186), radius = 10, height = 15, turn = 125 },
	-- Along the road.
	{ kind = "lantern", at = v(-18, 196), radius = 1.6, height = 21, turn = -90 },
	{ kind = "lantern", at = v(18, 166), radius = 1.6, height = 19, turn = 90 },
	{ kind = "lantern", at = v(-18, 58), radius = 1.6, height = 20, turn = -90 },
	{ kind = "lantern", at = v(-18, -44), radius = 1.6, height = 21, turn = -90 },
	{ kind = "lantern", at = v(18, -88), radius = 1.6, height = 19, turn = 90 },
	{ kind = "lantern", at = v(-18, -132), radius = 1.6, height = 22, turn = -90 },
	{ kind = "lantern", at = v(18, -178), radius = 1.6, height = 20, turn = 90 },
	-- And everywhere else, so that a light is near when the bell tolls, see GhostHour.
	{ kind = "lantern", at = v(280, 40), radius = 1.6, height = 19, turn = -82 },
	{ kind = "lantern", at = v(-280, 10), radius = 1.6, height = 20, turn = 88 },
	{ kind = "lantern", at = v(230, -170), radius = 1.6, height = 21, turn = -126 },
	{ kind = "lantern", at = v(-210, -190), radius = 1.6, height = 22, turn = 132 },
	{ kind = "lantern", at = v(-220, 180), radius = 1.6, height = 19, turn = 51 },
	{ kind = "lantern", at = v(200, 200), radius = 1.6, height = 20, turn = -45 },
	{ kind = "lantern", at = v(130, 20), radius = 1.6, height = 21, turn = -81 },
	{ kind = "lantern", at = v(-160, -60), radius = 1.6, height = 22, turn = 111 },
	{ kind = "lantern", at = v(-100, -270), radius = 1.6, height = 19, turn = 160 },
	{ kind = "lantern", at = v(120, -260), radius = 1.6, height = 20, turn = -155 },
	{ kind = "lantern", at = v(-150, 70), radius = 1.6, height = 21, turn = 65 },
	{ kind = "lantern", at = v(90, 270), radius = 1.6, height = 22, turn = -18 },
	{ kind = "lantern", at = v(-100, 270), radius = 1.6, height = 19, turn = 20 },
	{ kind = "lantern", at = v(220, -60), radius = 1.6, height = 20, turn = -105 },
	{ kind = "lantern", at = v(120, -130), radius = 1.6, height = 21, turn = -137 },
	{ kind = "lantern", at = v(-270, -100), radius = 1.6, height = 22, turn = 110 },
	{ kind = "lantern", at = v(120, 130), radius = 1.6, height = 19, turn = -43 },
	{ kind = "lantern", at = v(-120, 170), radius = 1.6, height = 20, turn = 35 },
	{ kind = "lantern", at = v(-110, -170), radius = 1.6, height = 21, turn = 147 },
	{ kind = "lantern", at = v(210, 100), radius = 1.6, height = 22, turn = -65 },
	{ kind = "lantern", at = v(-270, 100), radius = 1.6, height = 19, turn = 70 },
	{ kind = "lantern", at = v(-100, 0), radius = 1.6, height = 20, turn = 90 },
	{ kind = "lantern", at = v(90, -50), radius = 1.6, height = 21, turn = -119 },
	{ kind = "lantern", at = v(60, 70), radius = 1.6, height = 22, turn = -41 },
	{ kind = "lantern", at = v(-200, 10), radius = 1.6, height = 19, turn = 87 },
	{ kind = "lantern", at = v(-30, -240), radius = 1.6, height = 20, turn = 173 },
}

local YARD: Field = { at = v(-172, 62), width = 120, length = 116 }
-- The iron gate of the graveyard, in the side that looks to the road.
local GATE = { at = v(-112, 62), half = 13, height = 24, radius = 3.5 }
local FIELD: Field = { at = v(150, -102), width = 132, length = 112 }
local ARCH = { at = v(0, 236), half = 46, height = 46, radius = 5 } -- the first thing one sees
-- The haunted mansion on its hill.
local MANSION: MapKit.Circle = { at = v(0, -388), radius = 136 }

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
for z = -240, 230, 15 do
	table.insert(soft, { at = v(0, z), radius = 13 })
end

local base = MapKit.new({
	origin = ORIGIN,
	radius = RADIUS,
	landmark = MANSION,
	solids = solids,
	soft = soft,
	hills = {
		{ at = v(-72, -92), radius = 21, layers = 5 },
		{ at = v(56, -76), radius = 19, layers = 5 },
		{ at = v(-66, -178), radius = 23, layers = 6 },
		{ at = v(114, -214), radius = 25, layers = 6 },
		{ at = v(206, -198), radius = 20, layers = 5 },
		{ at = v(-246, -134), radius = 23, layers = 5 },
		{ at = v(270, -36), radius = 18, layers = 4 },
		{ at = v(132, 240), radius = 20, layers = 4 },
		{ at = v(-122, 248), radius = 18, layers = 4 },
		{ at = v(-194, 200), radius = 22, layers = 5 },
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
