--!strict
-- Map of the electric planet: where coils, machines and hills are. The server builds the planet
-- from it and lets creatures walk around the obstacles; clients draw arcs between the coils.
-- All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = require(script.Parent.PlanetMap)
local WorldSize = require(script.Parent.WorldSize)

local ElectroMap = {}

export type Coil = { at: Vector3, height: number, radius: number }
-- Oversized electric things. `turn` is the direction something looks to, in degrees; 0 is away
-- from the landing zone. Only robots have a `scale`.
export type GadgetKind =
	"globe"
	| "battery"
	| "magnet"
	| "bulb"
	| "plug"
	| "switch"
	| "robot" -- sits there without power
	| "mainboard" -- its capacitors are steps
	| "dish"
export type Gadget = {
	kind: GadgetKind,
	at: Vector3,
	radius: number,
	turn: number,
	scale: number?,
}

ElectroMap.ORIGIN = Vector3.new(6000, 0, 0)
ElectroMap.RADIUS = WorldSize.radius("electro")
ElectroMap.LANDING = Vector3.new(0, 0, ElectroMap.RADIUS - 50)
ElectroMap.SAFE_CENTRE = ElectroMap.LANDING + Vector3.new(0, 0, 12) -- middle of all rocket pads
ElectroMap.SAFE_RADIUS = 46 -- a shield keeps lightning away from the rockets
ElectroMap.CLOUD_HEIGHT = 280 -- above the giant

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

-- The giant opposite the landing zone. `height` is the middle of the glowing ball on its top.
ElectroMap.GIANT = { at = v(0, -204), height = 214, radius = 42 } :: Coil
ElectroMap.GIANT_HEAD = { y = 182, radius = 34, thick = 17 } -- its huge ring

-- Its smaller brother. Stands beside the way to the giant to keep the view free.
ElectroMap.TOWER = { at = v(-88, 5), height = 96, radius = 21 } :: Coil

ElectroMap.COILS = {
	{ at = v(-50, 183), height = 24, radius = 6 },
	{ at = v(50, 183), height = 24, radius = 6 },
	{ at = v(88, 5), height = 64, radius = 12 },
	{ at = v(-38, -76), height = 36, radius = 8 },
	{ at = v(38, -76), height = 36, radius = 8 },
	{ at = v(-62, -150), height = 54, radius = 10 },
	{ at = v(62, -150), height = 54, radius = 10 },
	{ at = v(-149, -110), height = 46, radius = 10 },
	{ at = v(149, -110), height = 46, radius = 10 },
	{ at = v(-108, 99), height = 41, radius = 9 },
	{ at = v(108, 99), height = 41, radius = 9 },
	{ at = v(-226, 81), height = 41, radius = 9 },
	{ at = v(226, 81), height = 41, radius = 9 },
	{ at = v(-249, -23), height = 41, radius = 9 },
	{ at = v(249, -23), height = 41, radius = 9 },
	{ at = v(-118, -216), height = 36, radius = 8 },
	{ at = v(118, -216), height = 36, radius = 8 },
	{ at = v(-139, 200), height = 36, radius = 8 },
	{ at = v(139, 200), height = 36, radius = 8 },
	{ at = v(-154, 46), height = 32, radius = 7 },
	{ at = v(154, 46), height = 32, radius = 7 },
} :: { Coil }

ElectroMap.HILLS = {
	{ at = v(0, 95), radius = 18, layers = 4 },
	{ at = v(0, -32), radius = 20, layers = 5 },
	{ at = v(-173, -3), radius = 27, layers = 6 },
	{ at = v(173, -3), radius = 27, layers = 6 },
	{ at = v(-168, 157), radius = 25, layers = 6 },
	{ at = v(168, 157), radius = 25, layers = 6 },
	{ at = v(-95, -95), radius = 23, layers = 5 },
	{ at = v(95, -95), radius = 23, layers = 5 },
	{ at = v(-205, -130), radius = 22, layers = 5 },
	{ at = v(205, -130), radius = 22, layers = 5 },
	{ at = v(-88, 228), radius = 22, layers = 5 },
	{ at = v(88, 228), radius = 22, layers = 5 },
	{ at = v(-120, -158), radius = 22, layers = 5 },
	{ at = v(-87, 62), radius = 20, layers = 5 },
	{ at = v(87, 62), radius = 20, layers = 5 },
	{ at = v(-92, 157), radius = 18, layers = 4 },
	{ at = v(92, 157), radius = 18, layers = 4 },
} :: { PlanetMap.Hill }

ElectroMap.GADGETS = {
	{ kind = "globe", at = v(52, -36), radius = 22, turn = 180 },
	{ kind = "battery", at = v(-39, 17), radius = 9, turn = 160 },
	{ kind = "magnet", at = v(46, 114), radius = 9, turn = 160 },
	{ kind = "magnet", at = v(-199, -66), radius = 9, turn = 220 },
	{ kind = "bulb", at = v(-49, 110), radius = 8, turn = 200 },
	{ kind = "bulb", at = v(123, 28), radius = 8, turn = 130 },
	{ kind = "plug", at = v(-28, 155), radius = 9, turn = 210 },
	{ kind = "plug", at = v(199, -66), radius = 9, turn = 140 },
	{ kind = "switch", at = v(30, 164), radius = 7, turn = 165 },
	{ kind = "switch", at = v(-180, 95), radius = 7, turn = 240 },
	{ kind = "robot", at = v(44, 19), radius = 16, turn = 156 },
	{ kind = "robot", at = v(114, -158), radius = 24, turn = 144, scale = 1.5 },
	{ kind = "mainboard", at = v(-57, -38), radius = 20, turn = 180 },
	{ kind = "dish", at = v(177, 95), radius = 14, turn = 100 },
	{ kind = "dish", at = v(-151, -63), radius = 14, turn = 215 },
} :: { Gadget }

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

-- Does a machine stand at this spot, or closer than `margin`?
function ElectroMap.isBlocked(offset: Vector3, margin: number?): boolean
	local point, extra = flat(offset), margin or 0
	for _, tower in { ElectroMap.GIANT, ElectroMap.TOWER } do
		if (point - tower.at).Magnitude <= tower.radius + extra then
			return true
		end
	end
	for _, coil in ElectroMap.COILS do
		if (point - coil.at).Magnitude <= coil.radius + extra then
			return true
		end
	end
	for _, gadget in ElectroMap.GADGETS do
		if (point - gadget.at).Magnitude <= gadget.radius + extra then
			return true
		end
	end
	return false
end

-- Height of the ground above the plateau.
function ElectroMap.heightAt(offset: Vector3): number
	return PlanetMap.hillHeight(ElectroMap.HILLS, flat(offset))
end

-- Under the shield around the rockets?
function ElectroMap.isSafe(offset: Vector3, margin: number?): boolean
	local distance = (flat(offset) - ElectroMap.SAFE_CENTRE).Magnitude
	return distance <= ElectroMap.SAFE_RADIUS + (margin or 0)
end

-- Free of machines, hills and the landing zone, with `margin` studs to spare.
function ElectroMap.isFree(offset: Vector3, margin: number): boolean
	local point = flat(offset)
	if ElectroMap.isSafe(point, margin + 6) or ElectroMap.isBlocked(point, margin) then
		return false
	end
	for _, hill in ElectroMap.HILLS do
		if (point - hill.at).Magnitude < hill.radius + margin then
			return false
		end
	end
	return true
end

return table.freeze(ElectroMap)
