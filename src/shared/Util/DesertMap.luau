--!strict
-- Map of the pyramid planet: where pyramids, obelisks, the sphinx, oases and dunes are. The server
-- builds the planet from it and lets creatures walk around the obstacles.
-- All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = require(script.Parent.PlanetMap)

local DesertMap = {}

export type Kind =
	"obelisk"
	| "pyramid"
	| "sphinx"
	| "temple"
	| "oasis"
	| "head"
	| "ribs"
	| "columns"
	| "brazier"
	| "guardian"
	| "scarab"
	| "hourglass"
	| "tent"
	| "dig"
	| "well"
	| "hoodoo"
	| "sunboat"
	| "cobra"
	| "mummy"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
export type Circle = { at: Vector3, radius: number }

DesertMap.ORIGIN = Vector3.new(18000, 0, 0)
DesertMap.RADIUS = 360
DesertMap.LANDING = Vector3.new(0, 0, 310)
DesertMap.SAFE_CENTRE = Vector3.new(0, 0, 322) -- middle of all rocket pads
DesertMap.SAFE_RADIUS = 46

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

-- The colossal pyramid opposite the landing zone, a square with sides of twice `half`. It stands
-- on the rim on purpose; only its front reaches onto the plateau, with stairs to the entrance.
DesertMap.PYRAMID = { at = v(0, -398), half = 126, height = 196 }
DesertMap.STAIRS = { front = -234, half = 17 } -- along Z, and half their width

DesertMap.OBSTACLES = {
	{ kind = "obelisk", at = v(-46, 206), radius = 5, height = 44, turn = 0 },
	{ kind = "obelisk", at = v(46, 206), radius = 5, height = 44, turn = 0 },
	{ kind = "obelisk", at = v(-46, 122), radius = 5, height = 46, turn = 0 },
	{ kind = "obelisk", at = v(46, 122), radius = 5, height = 46, turn = 0 },
	{ kind = "obelisk", at = v(-46, 38), radius = 5, height = 48, turn = 0 },
	{ kind = "obelisk", at = v(46, 38), radius = 5, height = 48, turn = 0 },
	{ kind = "obelisk", at = v(-46, -46), radius = 5, height = 52, turn = 0 },
	{ kind = "obelisk", at = v(46, -46), radius = 5, height = 52, turn = 0 },
	{ kind = "obelisk", at = v(-46, -130), radius = 6, height = 60, turn = 0 },
	{ kind = "obelisk", at = v(46, -130), radius = 6, height = 60, turn = 0 },
	{ kind = "sphinx", at = v(-116, -78), radius = 36, height = 42, turn = 180 },
	{ kind = "temple", at = v(122, -74), radius = 36, height = 30, turn = 180 },
	{ kind = "oasis", at = v(-138, 104), radius = 38, height = 24, turn = 0 },
	{ kind = "oasis", at = v(186, 206), radius = 26, height = 22, turn = 60 },
	{ kind = "pyramid", at = v(-246, -132), radius = 46, height = 50, turn = 0 },
	{ kind = "pyramid", at = v(250, -120), radius = 40, height = 44, turn = 0 },
	{ kind = "pyramid", at = v(282, 60), radius = 32, height = 36, turn = 0 },
	{ kind = "head", at = v(112, 104), radius = 14, height = 26, turn = 200 },
	{ kind = "head", at = v(-240, 22), radius = 15, height = 28, turn = 140 },
	{ kind = "head", at = v(-96, 212), radius = 11, height = 20, turn = 165 },
	{ kind = "ribs", at = v(196, 8), radius = 20, height = 18, turn = 215 },
	{ kind = "ribs", at = v(-214, 206), radius = 20, height = 18, turn = 110 },
	{ kind = "columns", at = v(112, 20), radius = 13, height = 24, turn = 20 },
	{ kind = "columns", at = v(-104, 8), radius = 13, height = 24, turn = -15 },
	{ kind = "columns", at = v(-150, -196), radius = 13, height = 28, turn = 40 },
	{ kind = "columns", at = v(150, -186), radius = 13, height = 28, turn = -35 },
	{ kind = "brazier", at = v(-34, -212), radius = 4, height = 14, turn = 0 },
	{ kind = "brazier", at = v(34, -212), radius = 4, height = 14, turn = 0 },
	{ kind = "guardian", at = v(-34, -258), radius = 10, height = 36, turn = 180 },
	{ kind = "guardian", at = v(34, -258), radius = 10, height = 36, turn = 180 },
	{ kind = "scarab", at = v(74, 74), radius = 18, height = 58, turn = 163 },
	{ kind = "hourglass", at = v(-66, -92), radius = 9, height = 38, turn = 190 },
	{ kind = "tent", at = v(-74, 262), radius = 12, height = 13, turn = 130 },
	{ kind = "dig", at = v(76, -10), radius = 12, height = 14, turn = 170 },
	{ kind = "well", at = v(86, 268), radius = 5, height = 11, turn = 160 },
	{ kind = "hoodoo", at = v(156, 60), radius = 7, height = 30, turn = 330 },
	{ kind = "hoodoo", at = v(-150, 182), radius = 7, height = 34, turn = 270 },
	{ kind = "hoodoo", at = v(246, -24), radius = 7, height = 36, turn = 160 },
	{ kind = "sunboat", at = v(-222, 78), radius = 25, height = 29, turn = 250 },
	{ kind = "cobra", at = v(210, 66), radius = 15, height = 36, turn = 112 },
	{ kind = "mummy", at = v(168, -138), radius = 16, height = 33, turn = 135 },
} :: { Thing }

-- Temple of the four kings, cut into the canyon wall. `out` is where its front stands, seen from
-- the middle of the planet; `half` is half of its width.
DesertMap.KINGS = { turn = 41, out = 342, half = 42 }

DesertMap.HILLS = {
	{ at = v(-84, 162), radius = 24, layers = 5 },
	{ at = v(88, 160), radius = 24, layers = 5 },
	{ at = v(128, 236), radius = 24, layers = 5 },
	{ at = v(-146, 244), radius = 24, layers = 5 },
	{ at = v(-212, 146), radius = 28, layers = 6 },
	{ at = v(186, 132), radius = 28, layers = 6 },
	{ at = v(-288, 94), radius = 26, layers = 6 },
	{ at = v(250, 134), radius = 24, layers = 5 },
	{ at = v(-176, 28), radius = 24, layers = 5 },
	{ at = v(-296, -30), radius = 28, layers = 6 },
	{ at = v(296, -14), radius = 26, layers = 6 },
	{ at = v(-192, -56), radius = 24, layers = 5 },
	{ at = v(200, -62), radius = 24, layers = 5 },
	{ at = v(-98, -150), radius = 24, layers = 5 },
	{ at = v(96, -146), radius = 24, layers = 5 },
	{ at = v(-206, -220), radius = 26, layers = 5 },
	{ at = v(208, -214), radius = 26, layers = 5 },
} :: { PlanetMap.Hill }

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

-- Everything solid as circles, except the colossal pyramid.
local solids: { Circle } = {}
for _, thing in DesertMap.OBSTACLES do
	table.insert(solids, { at = thing.at, radius = thing.radius })
end
do
	local kings = DesertMap.KINGS
	local wall = CFrame.Angles(0, math.rad(kings.turn), 0)
	for i = -2, 2 do
		local at = wall * Vector3.new(i * kings.half * 0.42, 0, -kings.out - 3)
		table.insert(solids, { at = at, radius = 13 })
	end
end
DesertMap.SOLIDS = solids

-- Does something solid stand at this spot, or closer than `margin`?
function DesertMap.isBlocked(offset: Vector3, margin: number?): boolean
	local point, extra = flat(offset), margin or 0
	local pyramid, stairs = DesertMap.PYRAMID, DesertMap.STAIRS
	local x, z = math.abs(point.X - pyramid.at.X), point.Z - pyramid.at.Z
	if x <= pyramid.half + extra and math.abs(z) <= pyramid.half + extra then
		return true
	end
	if x <= stairs.half + extra and point.Z <= stairs.front + extra then
		return true
	end
	for _, solid in solids do
		if (point - solid.at).Magnitude <= solid.radius + extra then
			return true
		end
	end
	return false
end

-- Height of the ground above the plateau.
function DesertMap.heightAt(offset: Vector3): number
	return PlanetMap.hillHeight(DesertMap.HILLS, flat(offset))
end

-- In the empty zone around the rockets?
function DesertMap.isSafe(offset: Vector3, margin: number?): boolean
	local distance = (flat(offset) - DesertMap.SAFE_CENTRE).Magnitude
	return distance <= DesertMap.SAFE_RADIUS + (margin or 0)
end

-- Free of obstacles, dunes and the landing zone, with `margin` studs to spare.
function DesertMap.isFree(offset: Vector3, margin: number): boolean
	local point = flat(offset)
	if DesertMap.isSafe(point, margin + 6) or DesertMap.isBlocked(point, margin) then
		return false
	end
	for _, hill in DesertMap.HILLS do
		if (point - hill.at).Magnitude < hill.radius + margin then
			return false
		end
	end
	return true
end

return table.freeze(DesertMap)
