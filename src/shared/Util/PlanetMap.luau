--!strict
-- Map of the magma planet: where lava, bridges and hills are. The server builds the planet from
-- it, decides who stands in lava and how high creatures walk; clients let the lava flow along it.
-- All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = {}

export type River = {
	points: { Vector3 },
	starts: { number }, -- distance from the source to each point
	length: number,
}
export type Lake = { at: Vector3, radius: number }
export type Hill = { at: Vector3, radius: number, layers: number }
-- `foot` is the bottom centre of the front face, looking along -Z.
export type Fall = { foot: CFrame, width: number, height: number }

PlanetMap.ORIGIN = Vector3.new(0, 0, 6000)
PlanetMap.RADIUS = 215
PlanetMap.LANDING = Vector3.new(0, 0, 165)

PlanetMap.LAVA_TOP = 0.6 -- the surface lies a little above the floor, players wade in it
PlanetMap.RIVER_HALF = 8
PlanetMap.BRIDGE_HALF_WIDTH = 6
PlanetMap.BRIDGE_HALF_LENGTH = 17
PlanetMap.BRIDGE_HEIGHT = 4.5
PlanetMap.HILL_STEP = 1.2

local SAFE_FEET = 1 -- feet above this height are on a stone or in the air

local function v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

-- Smooth curve through all given points.
local function river(corners: { Vector3 }): River
	local points: { Vector3 } = { corners[1] }
	for i = 1, #corners - 1 do
		local a = corners[math.max(i - 1, 1)]
		local b, c = corners[i], corners[i + 1]
		local d = corners[math.min(i + 2, #corners)]
		for step = 1, 5 do
			local t = step / 5
			table.insert(
				points,
				(
					b * 2
					+ (c - a) * t
					+ (a * 2 - b * 5 + c * 4 - d) * t ^ 2
					+ (b * 3 - a - c * 3 + d) * t ^ 3
				) / 2
			)
		end
	end
	local starts, length = { 0 }, 0
	for i = 2, #points do
		length += (points[i] - points[i - 1]).Magnitude
		table.insert(starts, length)
	end
	return { points = points, starts = starts, length = length }
end

-- The stem comes down from the volcano and splits into two arms that cut the island in half.
local FORK = v(0, -5)
PlanetMap.RIVERS = {
	river({ v(0, -172), v(10, -140), v(-10, -95), v(4, -45), FORK }),
	river({ FORK, v(-45, 18), v(-100, 2), v(-150, 30), v(-214, 22) }),
	river({ FORK, v(45, 12), v(95, 34), v(150, 8), v(214, 20) }),
} :: { River }

PlanetMap.LAKES = {
	{ at = v(0, -172), radius = 17 }, -- below the big waterfall
	{ at = v(116, -146), radius = 12 }, -- below the small one
	{ at = v(-100, 45), radius = 9 },
	{ at = v(30, 62), radius = 8 },
	{ at = v(-20, 68), radius = 7 },
	{ at = v(102, -12), radius = 9 },
	{ at = v(-105, -32), radius = 8 },
	{ at = v(105, -95), radius = 12 },
	{ at = v(-105, -105), radius = 11 },
	{ at = v(172, 52), radius = 8 },
	{ at = v(-172, 66), radius = 8 },
} :: { Lake }

PlanetMap.HILLS = {
	{ at = v(-62, 92), radius = 18, layers = 3 },
	{ at = v(70, 92), radius = 17, layers = 3 },
	{ at = v(-128, 78), radius = 24, layers = 4 },
	{ at = v(125, 80), radius = 26, layers = 5 },
	{ at = v(-52, -45), radius = 24, layers = 5 },
	{ at = v(60, -42), radius = 26, layers = 5 },
	{ at = v(-142, -62), radius = 26, layers = 5 },
	{ at = v(143, -62), radius = 24, layers = 4 },
	{ at = v(60, -125), radius = 26, layers = 5 },
	{ at = v(-62, -128), radius = 24, layers = 4 },
} :: { Hill }

local function fallAt(direction: Vector3, distance: number, y: number): CFrame
	local at = direction.Unit * distance + Vector3.new(0, y, 0)
	return CFrame.lookAt(at, Vector3.new(0, y, 0))
end
PlanetMap.FALLS = {
	{ foot = fallAt(v(0, -1), 197, 18), width = 14, height = 24 },
	{ foot = fallAt(v(0, -1), 187, 0), width = 18, height = 18 },
	{ foot = fallAt(v(116, -146), 196, 0), width = 9, height = 30 },
} :: { Fall }

-- Position and flow direction at a distance from the source.
function PlanetMap.along(path: River, distance: number): (Vector3, Vector3)
	for i = 2, #path.points do
		if distance <= path.starts[i] or i == #path.points then
			local a, b = path.points[i - 1], path.points[i]
			local t = (distance - path.starts[i - 1]) / (path.starts[i] - path.starts[i - 1])
			return a:Lerp(b, math.clamp(t, 0, 1)), (b - a).Unit
		end
	end
	return path.points[1], Vector3.zAxis
end

-- Bridges cross their river at a right angle: -Z points to one bank, +Z to the other.
local function bridge(path: River, share: number): CFrame
	local at, flow = PlanetMap.along(path, path.length * share)
	return CFrame.lookAt(at, at + flow:Cross(Vector3.yAxis))
end
PlanetMap.BRIDGES = {
	bridge(PlanetMap.RIVERS[1], 0.3),
	bridge(PlanetMap.RIVERS[1], 0.66),
	bridge(PlanetMap.RIVERS[2], 0.15),
	bridge(PlanetMap.RIVERS[2], 0.4),
	bridge(PlanetMap.RIVERS[2], 0.68),
	bridge(PlanetMap.RIVERS[3], 0.15),
	bridge(PlanetMap.RIVERS[3], 0.4),
	bridge(PlanetMap.RIVERS[3], 0.68),
}

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

local function riverDistance(path: River, point: Vector3): number
	local best = math.huge
	for i = 2, #path.points do
		local a, b = path.points[i - 1], path.points[i]
		local line = b - a
		local t = math.clamp((point - a):Dot(line) / line:Dot(line), 0, 1)
		best = math.min(best, (point - (a + line * t)).Magnitude)
	end
	return best
end

-- Is there lava at this spot, or closer than `margin`? Ignores bridges and height.
function PlanetMap.isLava(offset: Vector3, margin: number?): boolean
	local point, extra = flat(offset), margin or 0
	for _, lake in PlanetMap.LAKES do
		if (point - lake.at).Magnitude <= lake.radius + extra then
			return true
		end
	end
	for _, path in PlanetMap.RIVERS do
		if riverDistance(path, point) <= PlanetMap.RIVER_HALF + extra then
			return true
		end
	end
	return false
end

-- Do feet at this offset touch lava? On a bridge, on a stone or mid-jump they do not.
function PlanetMap.touchesLava(feet: Vector3): boolean
	return feet.Y < SAFE_FEET and PlanetMap.isLava(feet)
end

-- Height of the arched deck at a distance from the middle of a bridge.
function PlanetMap.deckHeight(z: number): number
	return PlanetMap.BRIDGE_HEIGHT * (1 - (z / PlanetMap.BRIDGE_HALF_LENGTH) ^ 2)
end

-- Radius of a hill layer; the lowest layer is number 1.
function PlanetMap.layerRadius(hill: Hill, layer: number): number
	return hill.radius * (1 - 0.7 * (layer - 1) / hill.layers)
end

-- Height of the layered hills at a point on the plateau.
function PlanetMap.hillHeight(hills: { Hill }, point: Vector3): number
	for _, hill in hills do
		local distance = (point - hill.at).Magnitude
		for layer = hill.layers, 1, -1 do
			if distance <= PlanetMap.layerRadius(hill, layer) then
				return layer * PlanetMap.HILL_STEP
			end
		end
	end
	return 0
end

-- Height of the ground above the plateau.
function PlanetMap.heightAt(offset: Vector3): number
	local point = flat(offset)
	for _, frame in PlanetMap.BRIDGES do
		local at = frame:PointToObjectSpace(point)
		if
			math.abs(at.X) <= PlanetMap.BRIDGE_HALF_WIDTH
			and math.abs(at.Z) <= PlanetMap.BRIDGE_HALF_LENGTH
		then
			return PlanetMap.deckHeight(at.Z)
		end
	end
	return PlanetMap.hillHeight(PlanetMap.HILLS, point)
end

-- Free of lava, bridges, hills and the landing zone, with `margin` studs to spare.
function PlanetMap.isFree(offset: Vector3, margin: number): boolean
	local point = flat(offset)
	if point.Z > 100 and math.abs(point.X) < 75 then
		return false
	end
	for _, frame in PlanetMap.BRIDGES do
		if (point - frame.Position).Magnitude < PlanetMap.BRIDGE_HALF_LENGTH + 6 + margin then
			return false
		end
	end
	for _, hill in PlanetMap.HILLS do
		if (point - hill.at).Magnitude < hill.radius + margin then
			return false
		end
	end
	return not PlanetMap.isLava(point, margin + 2)
end

return table.freeze(PlanetMap)
