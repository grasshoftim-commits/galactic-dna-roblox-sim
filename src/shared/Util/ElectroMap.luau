--!strict
-- Map of the electric planet: where coils, machines and hills are. The server builds the planet
-- from it and lets creatures walk around the obstacles; clients draw arcs between the coils.
-- All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = require(script.Parent.PlanetMap)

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
ElectroMap.RADIUS = 360
ElectroMap.LANDING = Vector3.new(0, 0, 310)
ElectroMap.SAFE_CENTRE = Vector3.new(0, 0, 322) -- middle of all rocket pads
ElectroMap.SAFE_RADIUS = 46 -- a shield keeps lightning away from the rockets
ElectroMap.CLOUD_HEIGHT = 280 -- above the giant

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

-- The giant opposite the landing zone. `height` is the middle of the glowing ball on its top.
ElectroMap.GIANT = { at = v(0, -280), height = 214, radius = 42 } :: Coil
ElectroMap.GIANT_HEAD = { y = 182, radius = 34, thick = 17 } -- its huge ring

-- Its smaller brother. Stands beside the way to the giant to keep the view free.
ElectroMap.TOWER = { at = v(-112, 6), height = 96, radius = 21 } :: Coil

ElectroMap.COILS = {
	{ at = v(-64, 232), height = 24, radius = 6 },
	{ at = v(64, 232), height = 24, radius = 6 },
	{ at = v(112, 6), height = 64, radius = 12 },
	{ at = v(-48, -96), height = 36, radius = 8 },
	{ at = v(48, -96), height = 36, radius = 8 },
	{ at = v(-58, -158), height = 44, radius = 9 },
	{ at = v(58, -158), height = 44, radius = 9 },
	{ at = v(-72, -222), height = 54, radius = 10 },
	{ at = v(72, -222), height = 54, radius = 10 },
	{ at = v(-189, -140), height = 46, radius = 10 },
	{ at = v(189, -140), height = 46, radius = 10 },
	{ at = v(-137, 126), height = 41, radius = 9 },
	{ at = v(137, 126), height = 41, radius = 9 },
	{ at = v(-287, 103), height = 41, radius = 9 },
	{ at = v(287, 103), height = 41, radius = 9 },
	{ at = v(-316, -29), height = 41, radius = 9 },
	{ at = v(316, -29), height = 41, radius = 9 },
	{ at = v(-187, -254), height = 36, radius = 8 },
	{ at = v(187, -254), height = 36, radius = 8 },
	{ at = v(-176, 254), height = 36, radius = 8 },
	{ at = v(176, 254), height = 36, radius = 8 },
	{ at = v(-24, 69), height = 36, radius = 8 },
	{ at = v(24, 69), height = 36, radius = 8 },
	{ at = v(-302, -128), height = 32, radius = 7 },
	{ at = v(302, -128), height = 32, radius = 7 },
	{ at = v(-202, 62), height = 32, radius = 7 },
	{ at = v(202, 62), height = 32, radius = 7 },
} :: { Coil }

ElectroMap.HILLS = {
	{ at = v(0, 120), radius = 20, layers = 4 },
	{ at = v(0, -40), radius = 22, layers = 5 },
	{ at = v(-219, -4), radius = 30, layers = 6 },
	{ at = v(219, -4), radius = 30, layers = 6 },
	{ at = v(-213, 199), radius = 28, layers = 6 },
	{ at = v(213, 199), radius = 28, layers = 6 },
	{ at = v(-120, -121), radius = 26, layers = 5 },
	{ at = v(120, -121), radius = 26, layers = 5 },
	{ at = v(-260, -165), radius = 24, layers = 5 },
	{ at = v(260, -165), radius = 24, layers = 5 },
	{ at = v(-112, 289), radius = 24, layers = 5 },
	{ at = v(112, 289), radius = 24, layers = 5 },
	{ at = v(-119, -285), radius = 22, layers = 5 },
	{ at = v(119, -285), radius = 22, layers = 5 },
	{ at = v(-110, 79), radius = 22, layers = 5 },
	{ at = v(110, 79), radius = 22, layers = 5 },
	{ at = v(-95, 183), radius = 20, layers = 4 },
	{ at = v(95, 183), radius = 20, layers = 4 },
	{ at = v(-313, 42), radius = 20, layers = 4 },
	{ at = v(313, 42), radius = 20, layers = 4 },
} :: { PlanetMap.Hill }

ElectroMap.GADGETS = {
	{ kind = "globe", at = v(66, -46), radius = 22, turn = 180 },
	{ kind = "battery", at = v(-50, 22), radius = 9, turn = 160 },
	{ kind = "magnet", at = v(58, 144), radius = 9, turn = 160 },
	{ kind = "magnet", at = v(-252, -84), radius = 9, turn = 220 },
	{ kind = "bulb", at = v(-62, 140), radius = 8, turn = 200 },
	{ kind = "bulb", at = v(156, 36), radius = 8, turn = 130 },
	{ kind = "plug", at = v(-36, 196), radius = 9, turn = 210 },
	{ kind = "plug", at = v(252, -84), radius = 9, turn = 140 },
	{ kind = "switch", at = v(38, 208), radius = 7, turn = 165 },
	{ kind = "switch", at = v(-228, 120), radius = 7, turn = 240 },
	{ kind = "robot", at = v(56, 24), radius = 16, turn = 156 },
	{ kind = "robot", at = v(144, -200), radius = 24, turn = 144, scale = 1.5 },
	{ kind = "mainboard", at = v(-72, -48), radius = 20, turn = 180 },
	{ kind = "dish", at = v(224, 120), radius = 14, turn = 100 },
	{ kind = "dish", at = v(-192, -80), radius = 14, turn = 215 },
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
