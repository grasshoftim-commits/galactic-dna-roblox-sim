--!strict
-- Map of the ice age planet: where ice spikes, arches, skeletons, frozen lakes and hills are. The
-- server builds the planet from it and lets creatures walk around the obstacles.
-- All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = require(script.Parent.PlanetMap)
local WorldSize = require(script.Parent.WorldSize)

local IceMap = {}

export type Kind =
	"spikes"
	| "grove"
	| "skeleton"
	| "frozen"
	| "igloo"
	| "brazier"
	| "geyser"
	| "camp"
	| "sledge"
	| "totem"
	| "longhall"
	| "boreal" -- shrine of the northern lights
	| "viking"
	| "mammoth"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- `span` lies between the middles of its two feet, `radius` is the size of a foot.
export type Arch = { at: Vector3, span: number, height: number, radius: number, turn: number }
export type Circle = { at: Vector3, radius: number }

IceMap.ORIGIN = Vector3.new(12000, 0, 0)
IceMap.RADIUS = WorldSize.radius("ice")
IceMap.LANDING = Vector3.new(0, 0, IceMap.RADIUS - 50)
IceMap.SAFE_CENTRE = IceMap.LANDING + Vector3.new(0, 0, 12) -- middle of all rocket pads
IceMap.SAFE_RADIUS = 46

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

-- The glacier fortress opposite the landing zone. It grows out of the rim on purpose, only its
-- front third stands on the plateau. Players can walk into its cave, creatures stay outside.
IceMap.FORTRESS = { at = v(0, -356), radius = 136 } :: Circle
IceMap.CAVE = { front = -230, back = -292, half = 30, height = 52 } -- along Z, and half its width

IceMap.OBSTACLES = {
	{ kind = "spikes", at = v(-121, 143), radius = 14, height = 58, turn = 10 },
	{ kind = "spikes", at = v(114, 128), radius = 15, height = 64, turn = 40 },
	{ kind = "spikes", at = v(-206, 101), radius = 16, height = 74, turn = 70 },
	{ kind = "spikes", at = v(213, 87), radius = 15, height = 66, turn = 20 },
	{ kind = "spikes", at = v(-83, -116), radius = 13, height = 62, turn = 55 },
	{ kind = "spikes", at = v(87, -123), radius = 13, height = 66, turn = 5 },
	{ kind = "spikes", at = v(-242, -47), radius = 16, height = 80, turn = 30 },
	{ kind = "spikes", at = v(238, -63), radius = 17, height = 86, turn = 60 },
	{ kind = "spikes", at = v(-152, -193), radius = 15, height = 84, turn = 15 },
	{ kind = "spikes", at = v(155, -190), radius = 15, height = 78, turn = 80 },
	{ kind = "spikes", at = v(141, 13), radius = 12, height = 52, turn = 45 },
	{ kind = "grove", at = v(170, 191), radius = 17, height = 24, turn = 0 },
	{ kind = "grove", at = v(-148, 54), radius = 16, height = 26, turn = 50 },
	{ kind = "grove", at = v(257, 18), radius = 16, height = 24, turn = 100 },
	{ kind = "grove", at = v(-256, 31), radius = 15, height = 22, turn = 150 },
	{ kind = "skeleton", at = v(-67, 51), radius = 20, height = 20, turn = 145 },
	{ kind = "skeleton", at = v(83, -43), radius = 20, height = 20, turn = 215 },
	{ kind = "skeleton", at = v(-191, -121), radius = 20, height = 20, turn = 120 },
	{ kind = "frozen", at = v(67, 177), radius = 10, height = 17, turn = 200 },
	{ kind = "frozen", at = v(-121, -36), radius = 10, height = 17, turn = 150 },
	{ kind = "frozen", at = v(202, -128), radius = 10, height = 17, turn = 210 },
	{ kind = "igloo", at = v(-76, 186), radius = 11, height = 9, turn = 150 },
	{ kind = "igloo", at = v(-107, 206), radius = 10, height = 8, turn = 130 },
	{ kind = "brazier", at = v(-48, -194), radius = 4, height = 14, turn = 0 },
	{ kind = "brazier", at = v(48, -194), radius = 4, height = 14, turn = 0 },
	{ kind = "geyser", at = v(-20, -94), radius = 8, height = 30, turn = 0 },
	{ kind = "geyser", at = v(163, -141), radius = 8, height = 34, turn = 320 },
	{ kind = "camp", at = v(67, 215), radius = 12, height = 12, turn = 140 },
	{ kind = "sledge", at = v(-51, 210), radius = 7, height = 6, turn = 230 },
	{ kind = "totem", at = v(34, 126), radius = 5, height = 26, turn = 170 },
	{ kind = "totem", at = v(233, 49), radius = 5, height = 26, turn = 120 },
	{ kind = "longhall", at = v(152, 79), radius = 18, height = 22, turn = 110 },
	{ kind = "boreal", at = v(-80, 6), radius = 16, height = 28, turn = 180 },
	{ kind = "viking", at = v(51, -130), radius = 11, height = 22, turn = 159 },
	{ kind = "mammoth", at = v(123, 173), radius = 13, height = 20, turn = 145 },
	{ kind = "mammoth", at = v(101, -224), radius = 16, height = 25, turn = 155 },
	{ kind = "mammoth", at = v(-116, 22), radius = 10, height = 14, turn = 230 },
} :: { Thing }

-- An old longship that the ice has caught. `half` is half of its length.
IceMap.SHIP = { at = v(-115, 92), half = 31, radius = 11, turn = -68 }

-- The first one frames the view from the rockets to the fortress.
IceMap.ARCHES = {
	{ at = v(0, 148), span = 112, height = 64, radius = 9, turn = 0 },
	{ at = v(-155, -70), span = 58, height = 40, radius = 7, turn = 25 },
	{ at = v(177, -20), span = 54, height = 38, radius = 7, turn = -50 },
} :: { Arch }

-- Frozen over: everybody can walk on them.
IceMap.LAKES = {
	{ at = v(0, 13), radius = 42 },
	{ at = v(0, -154), radius = 29 },
	{ at = v(177, 132), radius = 24 },
	{ at = v(-159, 148), radius = 20 },
	{ at = v(-210, -168), radius = 18 },
} :: { Circle }

-- Melted ice, so cold that it hurts. They come from below the rim and end in the frozen lakes.
local river = PlanetMap.river
IceMap.RIVER_HALF = 3.4 -- half of the width
IceMap.RIVERS = {
	river({
		v(-287, -16),
		v(-253, -7),
		v(-222, -27),
		v(-200, -27),
		v(-179, -5),
		v(-157, -5),
		v(-135, -11),
		v(-114, -16),
		v(-92, -22),
		v(-70, -27),
		v(-49, -33),
		v(-27, -38),
		v(-5, -33),
		v(0, -28),
	}),
	river({
		v(287, -16),
		v(260, -16),
		v(238, -16),
		v(217, -16),
		v(195, -16),
		v(173, -11),
		v(152, -5),
		v(130, -16),
		v(108, -22),
		v(87, -16),
		v(65, 5),
		v(41, 11),
	}),
	river({
		v(-271, 108),
		v(-249, 125),
		v(-244, 146),
		v(-233, 168),
		v(-211, 168),
		v(-190, 173),
		v(-168, 168),
		v(-163, 167),
	}),
	river({
		v(221, 183),
		v(195, 173),
		v(173, 163),
		v(152, 152),
		v(154, 130),
	}),
	river({
		v(-124, -258),
		v(-108, -233),
		v(-103, -211),
		v(-81, -190),
		v(-65, -173),
		v(-43, -168),
		v(-28, -152),
	}),
	river({
		v(281, 56),
		v(262, 62),
		v(238, 76),
		v(238, 98),
		v(217, 114),
		v(200, 130),
	}),
} :: { PlanetMap.River }

IceMap.HILLS = {
	{ at = v(-56, 110), radius = 20, layers = 5 },
	{ at = v(58, 96), radius = 20, layers = 5 },
	{ at = v(103, 56), radius = 22, layers = 5 },
	{ at = v(-206, 56), radius = 22, layers = 5 },
	{ at = v(193, 43), radius = 22, layers = 5 },
	{ at = v(-69, -65), radius = 22, layers = 5 },
	{ at = v(31, -81), radius = 18, layers = 4 },
	{ at = v(152, -83), radius = 23, layers = 6 },
	{ at = v(-110, -161), radius = 22, layers = 5 },
	{ at = v(108, -164), radius = 22, layers = 5 },
	{ at = v(-206, 5), radius = 20, layers = 5 },
	{ at = v(116, 220), radius = 18, layers = 4 },
	{ at = v(-220, 143), radius = 16, layers = 4 },
	{ at = v(237, -101), radius = 16, layers = 4 },
	{ at = v(0, 92), radius = 18, layers = 4 },
	{ at = v(-26, 168), radius = 16, layers = 4 },
	{ at = v(-44, -122), radius = 16, layers = 4 },
} :: { PlanetMap.Hill }

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

-- Middles of the two feet of an arch.
function IceMap.archFeet(arch: Arch): (Vector3, Vector3)
	local side = CFrame.Angles(0, math.rad(arch.turn), 0).RightVector * arch.span / 2
	return arch.at - side, arch.at + side
end

-- Everything solid as circles, except the fortress.
local solids: { Circle } = {}
for _, thing in IceMap.OBSTACLES do
	table.insert(solids, { at = thing.at, radius = thing.radius })
end
for _, arch in IceMap.ARCHES do
	local left, right = IceMap.archFeet(arch)
	table.insert(solids, { at = left, radius = arch.radius })
	table.insert(solids, { at = right, radius = arch.radius })
end
do
	local ship = IceMap.SHIP
	local ahead = CFrame.Angles(0, math.rad(ship.turn), 0).LookVector
	for i = -1, 1 do
		local out = ahead * i * (ship.half - ship.radius + 2)
		table.insert(solids, { at = ship.at + out, radius = ship.radius })
	end
end
IceMap.SOLIDS = solids

-- Does something solid stand at this spot, or closer than `margin`?
function IceMap.isBlocked(offset: Vector3, margin: number?): boolean
	local point, extra = flat(offset), margin or 0
	if (point - IceMap.FORTRESS.at).Magnitude <= IceMap.FORTRESS.radius + extra then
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
function IceMap.heightAt(offset: Vector3): number
	return PlanetMap.hillHeight(IceMap.HILLS, flat(offset))
end

local function overRiver(point: Vector3, half: number): boolean
	for _, way in IceMap.RIVERS do
		if PlanetMap.overRiver(way, point, half) then
			return true
		end
	end
	return false
end

-- Do these feet stand in the cold water? Jumping over it is safe.
function IceMap.touchesRiver(feet: Vector3): boolean
	return feet.Y < 1 and overRiver(flat(feet), IceMap.RIVER_HALF)
end

-- In the empty zone around the rockets?
function IceMap.isSafe(offset: Vector3, margin: number?): boolean
	local distance = (flat(offset) - IceMap.SAFE_CENTRE).Magnitude
	return distance <= IceMap.SAFE_RADIUS + (margin or 0)
end

-- Free of obstacles, lakes, hills and the landing zone, with `margin` studs to spare.
function IceMap.isFree(offset: Vector3, margin: number): boolean
	local point = flat(offset)
	if
		IceMap.isSafe(point, margin + 6)
		or IceMap.isBlocked(point, margin)
		or overRiver(point, IceMap.RIVER_HALF + margin)
	then
		return false
	end
	for _, lake in IceMap.LAKES do
		if (point - lake.at).Magnitude < lake.radius + margin then
			return false
		end
	end
	for _, hill in IceMap.HILLS do
		if (point - hill.at).Magnitude < hill.radius + margin then
			return false
		end
	end
	return true
end

return table.freeze(IceMap)
