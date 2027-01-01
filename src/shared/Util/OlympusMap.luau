--!strict
-- Map of the Greek gods planet: where its large things are, see MapKit. The server builds the
-- planet from it and lets creatures walk around the obstacles.

local MapKit = require(script.Parent.MapKit)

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
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- `span` lies between the middles of its two pillars, `radius` is the size of a pillar.
export type Gate = { at: Vector3, span: number, height: number, radius: number, turn: number }

local THINGS: { Thing } = {
	{ kind = "statue", at = v(-36, 210), radius = 7, height = 30, turn = 168 },
	{ kind = "statue", at = v(36, 210), radius = 7, height = 30, turn = 192 },
	{ kind = "statue", at = v(78, 58), radius = 8, height = 36, turn = 200 },
	{ kind = "statue", at = v(-232, 160), radius = 8, height = 34, turn = 120 },
	{ kind = "statue", at = v(212, -20), radius = 8, height = 36, turn = 230 },
	{ kind = "tholos", at = v(-122, 160), radius = 17, height = 36, turn = 0 },
	{ kind = "tholos", at = v(168, -206), radius = 17, height = 42, turn = 0 },
	{ kind = "ruin", at = v(124, 156), radius = 18, height = 32, turn = 20 },
	{ kind = "ruin", at = v(-166, -204), radius = 18, height = 38, turn = 65 },
	{ kind = "horse", at = v(-206, 82), radius = 15, height = 46, turn = 140 },
	{ kind = "island", at = v(208, 98), radius = 13, height = 74, turn = 200 },
	{ kind = "island", at = v(-264, -36), radius = 14, height = 88, turn = 130 },
	{ kind = "island", at = v(262, -92), radius = 14, height = 96, turn = 230 },
	{ kind = "harp", at = v(-94, -122), radius = 9, height = 38, turn = 165 },
	{ kind = "harp", at = v(246, 164), radius = 9, height = 34, turn = 220 },
	{ kind = "atlas", at = v(100, -136), radius = 11, height = 44, turn = 200 },
	{ kind = "amphora", at = v(152, 18), radius = 10, height = 26, turn = 30 },
	{ kind = "amphora", at = v(-216, -132), radius = 10, height = 28, turn = 80 },
	{ kind = "fountain", at = v(0, 40), radius = 17, height = 32, turn = 0 },
	{ kind = "fountain", at = v(-184, 212), radius = 12, height = 22, turn = 0 },
	{ kind = "grove", at = v(188, 212), radius = 16, height = 21, turn = 0 },
	{ kind = "grove", at = v(-160, 36), radius = 15, height = 23, turn = 50 },
	{ kind = "grove", at = v(286, 24), radius = 15, height = 23, turn = 100 },
	{ kind = "grove", at = v(-286, 44), radius = 14, height = 21, turn = 150 },
	{ kind = "chariot", at = v(-72, 72), radius = 14, height = 20, turn = 150 },
	{ kind = "cloud", at = v(222, -158), radius = 14, height = 26, turn = 0 },
	{ kind = "cloud", at = v(-128, -32), radius = 13, height = 24, turn = 40 },
	{ kind = "brazier", at = v(-46, -224), radius = 4, height = 17, turn = 0 },
	{ kind = "brazier", at = v(46, -224), radius = 4, height = 17, turn = 0 },
	{ kind = "theatre", at = v(86, 204), radius = 18, height = 9, turn = 130 },
	{ kind = "oracle", at = v(112, -44), radius = 7, height = 15, turn = 200 },
	{ kind = "oracle", at = v(-180, 136), radius = 7, height = 15, turn = 140 },
	{ kind = "owl", at = v(-74, 258), radius = 4, height = 24, turn = 200 },
	{ kind = "owl", at = v(74, 256), radius = 4, height = 24, turn = 160 },
	{ kind = "owl", at = v(-180, -28), radius = 4, height = 28, turn = 150 },
	{ kind = "sundial", at = v(-84, 12), radius = 11, height = 9, turn = 0 },
	{ kind = "altar", at = v(228, 28), radius = 7, height = 9, turn = 240 },
	{ kind = "medusa", at = v(-100, -236), radius = 16, height = 33, turn = 230 },
	{ kind = "labyrinth", at = v(-244, -88), radius = 31, height = 19, turn = 250 },
	{ kind = "pegasus", at = v(104, -244), radius = 15, height = 46, turn = 130 },
}
-- Rows of columns lead to the mountain; most of them are broken.
for index, z in { 134, 106, -34, -70, -106, -142, -178 } do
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

-- The first one frames the view from the rockets to Mount Olympus.
local GATES: { Gate } = {
	{ at = v(0, 174), span = 92, height = 58, radius = 7, turn = 0 },
	{ at = v(-172, -84), span = 50, height = 38, radius = 5.5, turn = 28 },
	{ at = v(186, 50), span = 46, height = 36, radius = 5.5, turn = -50 },
}

-- Gaps in the clouds that show the sky below; everybody can walk on them.
local POOLS: { MapKit.Circle } = {
	{ at = v(-122, 102), radius = 20 },
	{ at = v(194, 158), radius = 21 },
	{ at = v(66, 6), radius = 20 },
	{ at = v(-236, -186), radius = 18 },
	{ at = v(176, -52), radius = 17 },
	{ at = v(-46, -34), radius = 11 },
}

-- Middles of the two pillars of a gate.
local function gateFeet(gate: Gate): (Vector3, Vector3)
	local side = CFrame.Angles(0, math.rad(gate.turn), 0).RightVector * gate.span / 2
	return gate.at - side, gate.at + side
end

local solids: { MapKit.Circle } = {}
for _, thing in THINGS do
	table.insert(solids, { at = thing.at, radius = thing.radius })
end
for _, gate in GATES do
	local left, right = gateFeet(gate)
	table.insert(solids, { at = left, radius = gate.radius })
	table.insert(solids, { at = right, radius = gate.radius })
end

-- The golden path is a chain of circles, only to keep decoration off it.
local soft = table.clone(POOLS)
for z = -240, 240, 12 do
	table.insert(soft, { at = v(0, z), radius = 9 })
end

local map = MapKit.new({
	origin = Vector3.new(-18000, 0, 0),
	radius = 330,
	landmark = { at = v(0, -388), radius = 136 }, -- Mount Olympus grows out of the rim
	solids = solids,
	hills = {
		{ at = v(-68, 126), radius = 20, layers = 5 },
		{ at = v(66, 110), radius = 21, layers = 5 },
		{ at = v(120, 78), radius = 20, layers = 5 },
		{ at = v(-226, 14), radius = 22, layers = 5 },
		{ at = v(-80, -70), radius = 23, layers = 5 },
		{ at = v(62, -88), radius = 21, layers = 5 },
		{ at = v(166, -104), radius = 25, layers = 6 },
		{ at = v(-122, -172), radius = 22, layers = 5 },
		{ at = v(120, -184), radius = 22, layers = 5 },
		{ at = v(128, 242), radius = 20, layers = 4 },
		{ at = v(-256, 112), radius = 18, layers = 4 },
		{ at = v(-110, 226), radius = 18, layers = 4 },
		{ at = v(262, 84), radius = 18, layers = 4 },
	},
	soft = soft,
	-- The hand in which Zeus holds his lightning; OlympusZeus puts him where it fits.
	throwers = { Vector3.new(-32, 180, -330) },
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
	gateFeet = gateFeet,
})
