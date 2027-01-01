--!strict
-- Map of the Greek gods planet: where its large things are, see MapKit. The server builds the
-- planet from it and lets creatures walk around the obstacles.

local MapKit = require(script.Parent.MapKit)
local WorldSize = require(script.Parent.WorldSize)

local RADIUS = WorldSize.radius("olympus")

local v = MapKit.v

export type Kind =
	"statue"
	| "tholos"
	| "ruin"
	| "horse"
	| "island"
	| "harp"
	| "atlas"
	| "amphora"
	| "fountain"
	| "grove"
	| "chariot"
	| "cloud"
	| "column"
	| "brazier"
	| "theatre"
	| "oracle"
	| "owl"
	| "sundial"
	| "altar"
	| "medusa"
	| "labyrinth"
	| "pegasus"
	| "stoa"
	| "foal"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- `span` lies between the middles of its two pillars, `radius` is the size of a pillar.
export type Gate = { at: Vector3, span: number, height: number, radius: number, turn: number }

local THINGS: { Thing } = {
	{ kind = "statue", at = v(-39, 230), radius = 7, height = 30, turn = 168 },
	{ kind = "statue", at = v(39, 230), radius = 7, height = 30, turn = 192 },
	{ kind = "statue", at = v(86, 64), radius = 8, height = 36, turn = 200 },
	{ kind = "statue", at = v(-254, 176), radius = 8, height = 34, turn = 120 },
	{ kind = "statue", at = v(233, -22), radius = 8, height = 36, turn = 230 },
	{ kind = "tholos", at = v(-134, 176), radius = 17, height = 36, turn = 0 },
	{ kind = "tholos", at = v(184, -226), radius = 17, height = 42, turn = 0 },
	{ kind = "ruin", at = v(136, 171), radius = 18, height = 32, turn = 20 },
	{ kind = "ruin", at = v(-182, -224), radius = 18, height = 38, turn = 65 },
	{ kind = "horse", at = v(-226, 90), radius = 15, height = 46, turn = 140 },
	{ kind = "island", at = v(228, 108), radius = 13, height = 74, turn = 200 },
	{ kind = "island", at = v(-290, -39), radius = 14, height = 88, turn = 130 },
	{ kind = "island", at = v(287, -101), radius = 14, height = 96, turn = 230 },
	{ kind = "harp", at = v(-103, -134), radius = 9, height = 38, turn = 165 },
	{ kind = "harp", at = v(270, 180), radius = 9, height = 34, turn = 220 },
	{ kind = "atlas", at = v(110, -149), radius = 11, height = 44, turn = 200 },
	{ kind = "amphora", at = v(167, 20), radius = 10, height = 26, turn = 30 },
	{ kind = "amphora", at = v(-237, -145), radius = 10, height = 28, turn = 80 },
	{ kind = "fountain", at = v(0, 44), radius = 17, height = 32, turn = 0 },
	{ kind = "fountain", at = v(-202, 233), radius = 12, height = 22, turn = 0 },
	{ kind = "grove", at = v(206, 233), radius = 16, height = 21, turn = 0 },
	{ kind = "grove", at = v(-176, 39), radius = 15, height = 23, turn = 50 },
	{ kind = "grove", at = v(314, 26), radius = 15, height = 23, turn = 100 },
	{ kind = "grove", at = v(-314, 48), radius = 14, height = 21, turn = 150 },
	{ kind = "chariot", at = v(-79, 79), radius = 14, height = 20, turn = 150 },
	{ kind = "cloud", at = v(244, -173), radius = 14, height = 26, turn = 0 },
	{ kind = "cloud", at = v(-140, -35), radius = 13, height = 24, turn = 40 },
	{ kind = "brazier", at = v(-50, -246), radius = 4, height = 17, turn = 0 },
	{ kind = "brazier", at = v(50, -246), radius = 4, height = 17, turn = 0 },
	{ kind = "theatre", at = v(94, 224), radius = 18, height = 9, turn = 130 },
	{ kind = "oracle", at = v(123, -48), radius = 7, height = 15, turn = 200 },
	{ kind = "oracle", at = v(-197, 149), radius = 7, height = 15, turn = 140 },
	{ kind = "owl", at = v(-81, 283), radius = 4, height = 24, turn = 200 },
	{ kind = "owl", at = v(81, 281), radius = 4, height = 24, turn = 160 },
	{ kind = "owl", at = v(-197, -31), radius = 4, height = 28, turn = 150 },
	{ kind = "sundial", at = v(-92, 13), radius = 11, height = 9, turn = 0 },
	{ kind = "altar", at = v(250, 31), radius = 7, height = 9, turn = 240 },
	{ kind = "medusa", at = v(-110, -259), radius = 16, height = 33, turn = 230 },
	{ kind = "labyrinth", at = v(-268, -97), radius = 31, height = 19, turn = 250 },
	{ kind = "pegasus", at = v(114, -268), radius = 15, height = 46, turn = 130 },
	-- Halls with columns on both sides of the last piece of the golden path.
	{ kind = "stoa", at = v(-72, -196), radius = 34, height = 34, turn = 270 },
	{ kind = "stoa", at = v(72, -196), radius = 34, height = 34, turn = 90 },
	-- Winged horses at their watering place.
	{ kind = "foal", at = v(-164, 104), radius = 7, height = 20, turn = 260 },
	{ kind = "foal", at = v(-106, 124), radius = 7, height = 18, turn = 60 },
	-- The bath of a goddess.
	{ kind = "statue", at = v(106, 12), radius = 8, height = 32, turn = 80 },
	{ kind = "column", at = v(60, -28), radius = 3.6, height = 28, turn = 0 },
	{ kind = "column", at = v(92, -30), radius = 3.6, height = 14, turn = 0 },
	{ kind = "grove", at = v(-176, 268), radius = 14, height = 22, turn = 30 },
	-- Two chariots race along the rim around a fire.
	{ kind = "chariot", at = v(284, -42), radius = 14, height = 20, turn = 196 },
	{ kind = "chariot", at = v(322, -60), radius = 14, height = 20, turn = 190 },
	{ kind = "brazier", at = v(300, -2), radius = 4, height = 17, turn = 0 },
	{ kind = "grove", at = v(230, -74), radius = 14, height = 22, turn = 70 },
	{ kind = "owl", at = v(158, -76), radius = 4, height = 26, turn = 240 },
	-- Harvest at the pool in the south.
	{ kind = "amphora", at = v(176, 146), radius = 10, height = 26, turn = 210 },
	{ kind = "altar", at = v(246, 208), radius = 7, height = 9, turn = 140 },
	{ kind = "owl", at = v(150, 220), radius = 4, height = 22, turn = 60 },
	{ kind = "cloud", at = v(184, 276), radius = 13, height = 24, turn = 20 },
	-- Heroes and what is left of a sunken temple.
	{ kind = "statue", at = v(172, -168), radius = 8, height = 36, turn = 215 },
	{ kind = "amphora", at = v(230, -224), radius = 10, height = 28, turn = 320 },
	{ kind = "column", at = v(-236, -178), radius = 3.6, height = 14, turn = 0 },
	{ kind = "column", at = v(-278, -180), radius = 3.6, height = 9, turn = 0 },
	{ kind = "column", at = v(-228, -212), radius = 3.6, height = 28, turn = 0 },
	{ kind = "statue", at = v(-328, 4), radius = 8, height = 34, turn = 270 },
	{ kind = "statue", at = v(-52, 14), radius = 8, height = 32, turn = 210 },
	{ kind = "harp", at = v(-88, 212), radius = 9, height = 30, turn = 200 },
	{ kind = "island", at = v(125, -98), radius = 13, height = 82, turn = 200 },
}
-- Rows of columns lead to the mountain; most of them are broken.
for index, z in { 148, 116, -38, -78, -118, -158, -198 } do
	for _, side in { -1, 1 } do
		local tall = (index * 7 + side * 3) % 5 -- 0 to 4
		table.insert(THINGS, {
			kind = "column" :: Kind,
			at = v(side * 25, z),
			radius = 3.6,
			height = if tall >= 3 then 28 else 9 + tall * 5,
			turn = index * 40,
		})
	end
end

local STOA_STEP = 21.7 -- between two columns of a hall

-- The first one frames the view from the rockets to Mount Olympus.
local GATES: { Gate } = {
	{ at = v(0, 191), span = 92, height = 58, radius = 7, turn = 0 },
	{ at = v(-189, -92), span = 50, height = 38, radius = 5.5, turn = 28 },
	{ at = v(204, 55), span = 46, height = 36, radius = 5.5, turn = -50 },
}

-- Gaps in the clouds that show the sky below; everybody can walk on them.
local POOLS: { MapKit.Circle } = {
	{ at = v(-134, 112), radius = 20 },
	{ at = v(213, 173), radius = 21 },
	{ at = v(72, 7), radius = 20 },
	{ at = v(-259, -204), radius = 18 },
	{ at = v(193, -57), radius = 17 },
	{ at = v(-50, -37), radius = 11 },
}

-- Middles of the two pillars of a gate.
local function gateFeet(gate: Gate): (Vector3, Vector3)
	local side = CFrame.Angles(0, math.rad(gate.turn), 0).RightVector * gate.span / 2
	return gate.at - side, gate.at + side
end

local solids: { MapKit.Circle } = {}
for _, thing in THINGS do
	if thing.kind == "stoa" then
		-- Only its three columns, everybody can walk between them.
		local along = CFrame.Angles(0, math.rad(thing.turn), 0).RightVector * STOA_STEP
		for i = -1, 1 do
			table.insert(solids, { at = thing.at + along * i, radius = 5 })
		end
	else
		table.insert(solids, { at = thing.at, radius = thing.radius })
	end
end
for _, gate in GATES do
	local left, right = gateFeet(gate)
	table.insert(solids, { at = left, radius = gate.radius })
	table.insert(solids, { at = right, radius = gate.radius })
end

-- The golden path is a chain of circles, only to keep decoration off it.
local soft = table.clone(POOLS)
for z = 90 - RADIUS, RADIUS - 90, 12 do
	table.insert(soft, { at = v(0, z), radius = 9 })
end

local map = MapKit.new({
	origin = Vector3.new(-18000, 0, 0),
	radius = RADIUS,
	landmark = { at = v(0, -(RADIUS + 58)), radius = 136 }, -- Mount Olympus grows out of the rim
	solids = solids,
	hills = {
		{ at = v(-75, 138), radius = 20, layers = 5 },
		{ at = v(72, 121), radius = 21, layers = 5 },
		{ at = v(132, 86), radius = 20, layers = 5 },
		{ at = v(-248, 15), radius = 22, layers = 5 },
		{ at = v(-88, -77), radius = 23, layers = 5 },
		{ at = v(68, -97), radius = 21, layers = 5 },
		{ at = v(182, -114), radius = 25, layers = 6 },
		{ at = v(-134, -189), radius = 22, layers = 5 },
		{ at = v(132, -202), radius = 22, layers = 5 },
		{ at = v(140, 265), radius = 20, layers = 4 },
		{ at = v(-281, 123), radius = 18, layers = 4 },
		{ at = v(-121, 248), radius = 18, layers = 4 },
		{ at = v(287, 92), radius = 18, layers = 4 },
		{ at = v(-184, -158), radius = 20, layers = 5 },
		{ at = v(-292, -152), radius = 18, layers = 4 },
		{ at = v(180, 112), radius = 18, layers = 4 },
	},
	soft = soft,
	-- The hand in which Zeus holds his lightning; OlympusZeus puts him where it fits.
	throwers = { Vector3.new(-32, 180, -RADIUS) },
})

return table.freeze({
	ORIGIN = map.ORIGIN,
	RADIUS = map.RADIUS,
	LANDING = map.LANDING,
	SAFE_CENTRE = map.SAFE_CENTRE,
	SAFE_RADIUS = map.SAFE_RADIUS,
	LANDMARK = map.LANDMARK,
	SOLIDS = map.SOLIDS,
	HILLS = map.HILLS,
	SOFT = map.SOFT,
	THROWERS = map.THROWERS,
	isBlocked = map.isBlocked,
	heightAt = map.heightAt,
	isSafe = map.isSafe,
	isFree = map.isFree,
	THINGS = THINGS,
	GATES = GATES,
	POOLS = POOLS,
	STOA_STEP = STOA_STEP,
	gateFeet = gateFeet,
})
