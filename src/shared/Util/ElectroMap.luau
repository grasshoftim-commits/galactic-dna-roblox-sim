--!strict
-- Map of the electric planet: where coils, machines and hills are. The server builds the planet
-- from it and lets creatures walk around the obstacles; clients draw arcs between the coils.
-- All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = require(script.Parent.PlanetMap)

local ElectroMap = {}

export type Coil = { at: Vector3, height: number, radius: number }

ElectroMap.ORIGIN = Vector3.new(6000, 0, 0)
ElectroMap.RADIUS = 215
ElectroMap.LANDING = Vector3.new(0, 0, 165)
ElectroMap.SAFE_CENTRE = Vector3.new(0, 0, 177) -- middle of all rocket pads
ElectroMap.SAFE_RADIUS = 46 -- a shield keeps lightning away from the rockets
ElectroMap.CLOUD_HEIGHT = 190

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

-- The great tower in the middle of the island.
ElectroMap.TOWER = { at = v(0, -20), height = 96, radius = 21 } :: Coil

ElectroMap.COILS = {
	{ at = v(-58, 112), height = 24, radius = 6 },
	{ at = v(58, 112), height = 24, radius = 6 },
	{ at = v(-112, 60), height = 34, radius = 8 },
	{ at = v(112, 60), height = 34, radius = 8 },
	{ at = v(-66, 28), height = 28, radius = 7 },
	{ at = v(66, 28), height = 28, radius = 7 },
	{ at = v(-158, -8), height = 40, radius = 9 },
	{ at = v(158, -8), height = 40, radius = 9 },
	{ at = v(-78, -68), height = 34, radius = 8 },
	{ at = v(78, -68), height = 34, radius = 8 },
	{ at = v(-120, -118), height = 44, radius = 9 },
	{ at = v(120, -118), height = 44, radius = 9 },
	{ at = v(-34, -138), height = 40, radius = 8 },
	{ at = v(34, -138), height = 40, radius = 8 },
} :: { Coil }

ElectroMap.HILLS = {
	{ at = v(-105, 108), radius = 22, layers = 4 },
	{ at = v(105, 108), radius = 22, layers = 4 },
	{ at = v(-160, 48), radius = 24, layers = 5 },
	{ at = v(160, 48), radius = 24, layers = 5 },
	{ at = v(-112, -48), radius = 20, layers = 4 },
	{ at = v(112, -48), radius = 20, layers = 4 },
	{ at = v(0, 62), radius = 18, layers = 3 },
	{ at = v(-76, -122), radius = 20, layers = 4 },
	{ at = v(76, -122), radius = 20, layers = 4 },
	{ at = v(0, -92), radius = 20, layers = 5 },
} :: { PlanetMap.Hill }

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

-- Does a machine stand at this spot, or closer than `margin`?
function ElectroMap.isBlocked(offset: Vector3, margin: number?): boolean
	local point, extra = flat(offset), margin or 0
	if (point - ElectroMap.TOWER.at).Magnitude <= ElectroMap.TOWER.radius + extra then
		return true
	end
	for _, coil in ElectroMap.COILS do
		if (point - coil.at).Magnitude <= coil.radius + extra then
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
