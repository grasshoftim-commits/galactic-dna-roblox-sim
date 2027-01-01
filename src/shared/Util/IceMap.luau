--!strict
-- Map of the ice age planet: where ice spikes, arches, skeletons, frozen lakes and hills are. The
-- server builds the planet from it and lets creatures walk around the obstacles.
-- All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = require(script.Parent.PlanetMap)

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
IceMap.RADIUS = 330
IceMap.LANDING = Vector3.new(0, 0, 280)
IceMap.SAFE_CENTRE = Vector3.new(0, 0, 292) -- middle of all rocket pads
IceMap.SAFE_RADIUS = 46

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

-- The glacier fortress opposite the landing zone. It grows out of the rim on purpose, only its
-- front third stands on the plateau. Players can walk into its cave, creatures stay outside.
IceMap.FORTRESS = { at = v(0, -388), radius = 136 } :: Circle
IceMap.CAVE = { front = -262, back = -324, half = 30, height = 52 } -- along Z, and half its width

IceMap.OBSTACLES = {
	{ kind = "spikes", at = v(-134, 158), radius = 14, height = 58, turn = 10 },
	{ kind = "spikes", at = v(126, 142), radius = 15, height = 64, turn = 40 },
	{ kind = "spikes", at = v(-228, 112), radius = 16, height = 74, turn = 70 },
	{ kind = "spikes", at = v(236, 96), radius = 15, height = 66, turn = 20 },
	{ kind = "spikes", at = v(-92, -128), radius = 13, height = 62, turn = 55 },
	{ kind = "spikes", at = v(96, -136), radius = 13, height = 66, turn = 5 },
	{ kind = "spikes", at = v(-268, -52), radius = 16, height = 80, turn = 30 },
	{ kind = "spikes", at = v(264, -70), radius = 17, height = 86, turn = 60 },
	{ kind = "spikes", at = v(-168, -214), radius = 15, height = 84, turn = 15 },
	{ kind = "spikes", at = v(172, -210), radius = 15, height = 78, turn = 80 },
	{ kind = "spikes", at = v(156, 14), radius = 12, height = 52, turn = 45 },
	{ kind = "spikes", at = v(-186, 226), radius = 12, height = 46, turn = 35 },
	{ kind = "grove", at = v(188, 212), radius = 17, height = 24, turn = 0 },
	{ kind = "grove", at = v(-164, 60), radius = 16, height = 26, turn = 50 },
	{ kind = "grove", at = v(288, 20), radius = 16, height = 24, turn = 100 },
	{ kind = "grove", at = v(-284, 34), radius = 15, height = 22, turn = 150 },
	{ kind = "skeleton", at = v(-78, 58), radius = 20, height = 20, turn = 145 },
	{ kind = "skeleton", at = v(92, -48), radius = 20, height = 20, turn = 215 },
	{ kind = "skeleton", at = v(-212, -134), radius = 20, height = 20, turn = 120 },
	{ kind = "frozen", at = v(74, 196), radius = 10, height = 17, turn = 200 },
	{ kind = "frozen", at = v(-134, -40), radius = 10, height = 17, turn = 150 },
	{ kind = "frozen", at = v(224, -142), radius = 10, height = 17, turn = 210 },
	{ kind = "igloo", at = v(-84, 206), radius = 11, height = 9, turn = 150 },
	{ kind = "igloo", at = v(-118, 228), radius = 10, height = 8, turn = 130 },
	{ kind = "brazier", at = v(-48, -226), radius = 4, height = 14, turn = 0 },
	{ kind = "brazier", at = v(48, -226), radius = 4, height = 14, turn = 0 },
	{ kind = "geyser", at = v(-22, -104), radius = 8, height = 30, turn = 0 },
	{ kind = "geyser", at = v(180, -156), radius = 8, height = 34, turn = 320 },
	{ kind = "camp", at = v(74, 238), radius = 12, height = 12, turn = 140 },
	{ kind = "sledge", at = v(-56, 232), radius = 7, height = 6, turn = 230 },
	{ kind = "totem", at = v(38, 140), radius = 5, height = 26, turn = 170 },
	{ kind = "totem", at = v(258, 54), radius = 5, height = 26, turn = 120 },
	{ kind = "longhall", at = v(168, 88), radius = 18, height = 22, turn = 110 },
	{ kind = "boreal", at = v(-88, 8), radius = 16, height = 28, turn = 180 },
	{ kind = "viking", at = v(56, -144), radius = 11, height = 22, turn = 159 },
	{ kind = "mammoth", at = v(136, 192), radius = 13, height = 20, turn = 145 },
	{ kind = "mammoth", at = v(112, -248), radius = 16, height = 25, turn = 155 },
	{ kind = "mammoth", at = v(-128, 24), radius = 10, height = 14, turn = 230 },
} :: { Thing }

-- An old longship that the ice has caught. `half` is half of its length.
IceMap.SHIP = { at = v(-124, 98), half = 31, radius = 11, turn = -68 }

-- The first one frames the view from the rockets to the fortress.
IceMap.ARCHES = {
	{ at = v(0, 164), span = 112, height = 64, radius = 9, turn = 0 },
	{ at = v(-172, -78), span = 58, height = 40, radius = 7, turn = 25 },
	{ at = v(196, -22), span = 54, height = 38, radius = 7, turn = -50 },
} :: { Arch }

-- Frozen over: everybody can walk on them.
IceMap.LAKES = {
	{ at = v(0, 14), radius = 46 },
	{ at = v(0, -170), radius = 32 },
	{ at = v(196, 146), radius = 26 },
	{ at = v(-176, 164), radius = 22 },
	{ at = v(-232, -186), radius = 20 },
} :: { Circle }

-- Melted ice, so cold that it hurts. They come from below the rim and end in the frozen lakes.
local river = PlanetMap.river
IceMap.RIVER_HALF = 3.4 -- half of the width
IceMap.RIVERS = {
	river({
		v(-318, -18),
		v(-280, -8),
		v(-246, -30),
		v(-222, -30),
		v(-198, -6),
		v(-174, -6),
		v(-150, -12),
		v(-126, -18),
		v(-102, -24),
		v(-78, -30),
		v(-54, -36),
		v(-30, -42),
		v(-6, -36),
		v(0, -36),
	}),
	river({
		v(312, -18),
		v(288, -18),
		v(264, -18),
		v(240, -18),
		v(216, -18),
		v(192, -12),
		v(168, -6),
		v(144, -18),
		v(120, -24),
		v(96, -18),
		v(72, 6),
		v(60, 12),
	}),
	river({
		v(-300, 120),
		v(-276, 138),
		v(-270, 162),
		v(-258, 186),
		v(-234, 186),
		v(-210, 192),
		v(-186, 186),
		v(-180, 186),
	}),
	river({ v(240, 198), v(216, 192), v(192, 180), v(168, 168), v(168, 144) }),
	river({ v(-120, -258), v(-114, -234), v(-90, -210), v(-72, -192), v(-48, -186), v(-30, -168) }),
	river({ v(288, 60), v(264, 84), v(264, 108), v(240, 126), v(228, 144) }),
} :: { PlanetMap.River }

IceMap.HILLS = {
	{ at = v(-62, 122), radius = 22, layers = 5 },
	{ at = v(64, 106), radius = 22, layers = 5 },
	{ at = v(114, 62), radius = 24, layers = 5 },
	{ at = v(-228, 62), radius = 24, layers = 5 },
	{ at = v(214, 48), radius = 24, layers = 5 },
	{ at = v(-76, -72), radius = 24, layers = 5 },
	{ at = v(34, -90), radius = 20, layers = 4 },
	{ at = v(168, -92), radius = 26, layers = 6 },
	{ at = v(-122, -178), radius = 24, layers = 5 },
	{ at = v(120, -182), radius = 24, layers = 5 },
	{ at = v(-228, 6), radius = 22, layers = 5 },
	{ at = v(128, 244), radius = 20, layers = 4 },
	{ at = v(-244, 158), radius = 18, layers = 4 },
	{ at = v(262, -112), radius = 16, layers = 4 },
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
