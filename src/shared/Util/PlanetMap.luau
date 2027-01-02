--!strict
-- Map of the magma planet: where lava, bridges, hills and the volcano are. The server builds the
-- planet from it, decides who stands in lava and how high creatures walk; clients let the lava
-- flow along it. All positions are offsets from ORIGIN, the landing zone lies towards +Z.

local PlanetMap = {}

export type River = {
	points: { Vector3 },
	starts: { number }, -- distance from the source to each point
	length: number,
}
export type Lake = { at: Vector3, radius: number }
export type Hill = { at: Vector3, radius: number, layers: number }
-- What the old fire giants have left behind. `turn` is the direction something looks to, in
-- degrees; 0 is away from the landing zone.
export type RelicKind =
	"dragonskull"
	| "throne"
	| "smelter"
	| "anvil"
	| "hammer"
	| "geode"
	| "obsidian"
	| "cart"
export type Relic = { kind: RelicKind, at: Vector3, radius: number, turn: number }
-- `lava` is the height of the lava inside the crater; `crater` is its share of the whole cone.
export type Volcano = {
	at: Vector3,
	halfX: number,
	halfZ: number,
	height: number,
	lava: number,
	crater: number,
}
-- `foot` is the bottom centre of the front face, looking along -Z.
export type Fall = { foot: CFrame, width: number, height: number }

-- Terrain is drawn much farther than parts, so the volcano must be far away from the lobby.
PlanetMap.ORIGIN = Vector3.new(0, 0, 10000)
PlanetMap.RADIUS = 270
PlanetMap.LANDING = Vector3.new(0, 0, 220)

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

local function measure(points: { Vector3 }): River
	local starts, length = { 0 }, 0
	for i = 2, #points do
		length += (points[i] - points[i - 1]).Magnitude
		table.insert(starts, length)
	end
	return { points = points, starts = starts, length = length }
end

-- Smooth curve through all given points.
local function river(corners: { Vector3 }): River
	local points: { Vector3 } = { corners[1] }
	for i = 1, #corners - 1 do
		local a = corners[math.max(i - 1, 1)]
		local b, c = corners[i], corners[i + 1]
		local d = corners[math.min(i + 2, #corners)]
		for step = 1, 4 do
			local t = step / 4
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
	return measure(points)
end
PlanetMap.river = river

-- The stem comes down from the volcano and splits into two arms that cut the island in half. A
-- creek from a waterfall on the rim joins each arm.
local FORK = v(0, 22)
local LEFT, RIGHT = v(-100, -13), v(100, -12)
PlanetMap.RIVERS = {
	river({ v(0, -222), v(14, -170), v(-12, -112), v(8, -46), FORK }),
	river({ FORK, v(-46, -4), LEFT, v(-150, -24), v(-200, -70), v(-250, -98) }),
	river({ FORK, v(46, -4), RIGHT, v(150, -28), v(204, -62), v(250, -98) }),
	river({ v(-196, -146), v(-156, -128), v(-148, -84), v(-110, -58), LEFT }),
	river({ v(200, -142), v(164, -132), v(142, -92), v(114, -62), RIGHT }),
} :: { River }

PlanetMap.LAKES = {
	{ at = v(0, -222), radius = 14 }, -- at the foot of the volcano, with the next two
	{ at = v(-62, -238), radius = 8 },
	{ at = v(62, -238), radius = 8 },
	{ at = v(-196, -146), radius = 11 }, -- this and the next three lie below waterfalls
	{ at = v(200, -142), radius = 11 },
	{ at = v(-192, 124), radius = 11 },
	{ at = v(198, 110), radius = 11 },
	{ at = v(11, 150), radius = 11 },
	{ at = v(-76, -115), radius = 10 },
	{ at = v(-75, 57), radius = 10 },
	{ at = v(-237, -17), radius = 9 },
	{ at = v(88, 55), radius = 9 },
	{ at = v(115, 196), radius = 8 },
	{ at = v(92, -137), radius = 8 },
	{ at = v(233, 10), radius = 8 },
	{ at = v(-93, 165), radius = 7 },
	{ at = v(55, -53), radius = 7 },
	{ at = v(-159, 24), radius = 7 },
	{ at = v(155, 13), radius = 7 },
} :: { Lake }

PlanetMap.HILLS = {
	{ at = v(-109, 83), radius = 28, layers = 6 },
	{ at = v(-63, -67), radius = 27, layers = 6 },
	{ at = v(198, 67), radius = 26, layers = 6 },
	{ at = v(26, 63), radius = 26, layers = 6 },
	{ at = v(78, -101), radius = 25, layers = 5 },
	{ at = v(-200, -7), radius = 25, layers = 5 },
	{ at = v(-77, -206), radius = 24, layers = 5 },
	{ at = v(106, 161), radius = 24, layers = 5 },
	{ at = v(-105, 200), radius = 23, layers = 5 },
	{ at = v(39, -213), radius = 22, layers = 5 },
	{ at = v(202, -104), radius = 21, layers = 5 },
	{ at = v(-194, -111), radius = 20, layers = 4 },
	{ at = v(135, -186), radius = 20, layers = 4 },
	{ at = v(-213, 87), radius = 19, layers = 4 },
	{ at = v(-22, 150), radius = 18, layers = 4 },
	{ at = v(111, 17), radius = 18, layers = 4 },
	{ at = v(228, -21), radius = 17, layers = 4 },
	{ at = v(-115, -134), radius = 16, layers = 3 },
	{ at = v(-169, 146), radius = 16, layers = 3 },
	{ at = v(39, -30), radius = 15, layers = 3 },
} :: { Hill }

PlanetMap.RELICS = {
	{ kind = "dragonskull", at = v(-75, 125), radius = 17, turn = 225 },
	{ kind = "throne", at = v(-130, 145), radius = 15, turn = 250 },
	{ kind = "smelter", at = v(62, 126), radius = 10, turn = 155 },
	{ kind = "anvil", at = v(40, 108), radius = 6, turn = 130 },
	{ kind = "hammer", at = v(-102, -168), radius = 11, turn = 210 },
	{ kind = "geode", at = v(-42, 100), radius = 8, turn = 195 },
	{ kind = "geode", at = v(-102, 30), radius = 8, turn = 220 },
	{ kind = "geode", at = v(192, 12), radius = 8, turn = 140 },
	{ kind = "obsidian", at = v(132, 96), radius = 10, turn = 340 },
	{ kind = "obsidian", at = v(-54, -156), radius = 10, turn = 280 },
	{ kind = "cart", at = v(168, 144), radius = 7, turn = 300 },
	{ kind = "cart", at = v(-168, 66), radius = 7, turn = 250 },
} :: { Relic }

local function fallAt(direction: Vector3, distance: number, y: number): CFrame
	local at = direction.Unit * distance + Vector3.new(0, y, 0)
	return CFrame.lookAt(at, Vector3.new(0, y, 0))
end
PlanetMap.FALLS = {
	{ foot = fallAt(v(-196, -146), 251, 0), width = 12, height = 36 },
	{ foot = fallAt(v(200, -142), 251, 0), width = 12, height = 34 },
	{ foot = fallAt(v(-192, 124), 235, 0), width = 10, height = 30 },
	{ foot = fallAt(v(198, 110), 233, 0), width = 10, height = 28 },
} :: { Fall }

-- The giant volcano opposite the landing zone. Its foot reaches over the rim onto the plateau.
PlanetMap.VOLCANO = {
	at = v(0, -397),
	halfX = 200,
	halfZ = 150,
	height = 212,
	lava = 200,
	crater = 0.17,
} :: Volcano

-- From 0 in the middle of the volcano to 1 at its foot, and the direction seen from the middle;
-- the angle is 0 towards the landing zone. Ribs run down the slope, with gullies between them.
function PlanetMap.volcanoShare(offset: Vector3): (number, number)
	local volcano = PlanetMap.VOLCANO
	local x, z = offset.X - volcano.at.X, offset.Z - volcano.at.Z
	local angle = math.atan2(x, z)
	local share = math.sqrt((x / volcano.halfX) ^ 2 + (z / volcano.halfZ) ^ 2)
	return share * (1 + 0.05 * math.cos(angle * 7) + 0.03 * math.cos(angle * 13)), angle
end

-- Height of the volcano above the plateau, 0 beside it.
function PlanetMap.volcanoHeight(offset: Vector3): number
	local volcano = PlanetMap.VOLCANO
	local share, angle = PlanetMap.volcanoShare(offset)
	if share >= 1 then
		return 0
	end
	local height = volcano.height
	if share < volcano.crater then
		height -= 26 * (1 - (share / volcano.crater) ^ 2)
	else
		height *= ((1 - share) / (1 - volcano.crater)) ^ 1.4
	end
	-- A gap in the crater rim lets the lava out towards the landing zone.
	local gap = math.max(0, 1 - (angle / 0.45) ^ 2) * math.clamp((0.42 - share) / 0.2, 0, 1)
	return math.max(0, height - 18 * gap)
end

-- Lava stream from the crater down the slope; `turn` is its direction, 0 is the landing zone.
-- `mouth` is a lake on the plateau. Unlike rivers these paths have a height.
local function stream(turn: number, mouth: Vector3?): River
	local volcano = PlanetMap.VOLCANO
	local points: { Vector3 } = {}
	for step = 0, 14 do
		local share = 0.14 + 0.86 * step / 14
		local angle = turn + math.sin(share * 9 + turn * 3) * 0.06 * share
		local at = volcano.at
			+ v(math.sin(angle) * volcano.halfX * share, math.cos(angle) * volcano.halfZ * share)
		local y = PlanetMap.volcanoHeight(at)
		if step == 0 then
			y = math.max(y, volcano.lava)
		end
		table.insert(points, at + Vector3.new(0, y + 0.6, 0))
	end
	if mouth then
		table.insert(points, mouth + Vector3.new(0, 0.6, 0))
	end
	return measure(points)
end
PlanetMap.STREAMS = {
	stream(0, v(0, -234)),
	stream(-0.3, v(-62, -243)),
	stream(0.3, v(62, -243)),
	stream(-0.76),
	stream(0.76),
} :: { River }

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
-- The two across the stem come first, then those across the arms, then those across the creeks.
PlanetMap.BRIDGES = {
	bridge(PlanetMap.RIVERS[1], 0.33),
	bridge(PlanetMap.RIVERS[1], 0.7),
	bridge(PlanetMap.RIVERS[2], 0.105),
	bridge(PlanetMap.RIVERS[2], 0.295),
	bridge(PlanetMap.RIVERS[2], 0.48),
	bridge(PlanetMap.RIVERS[2], 0.77),
	bridge(PlanetMap.RIVERS[3], 0.115),
	bridge(PlanetMap.RIVERS[3], 0.295),
	bridge(PlanetMap.RIVERS[3], 0.48),
	bridge(PlanetMap.RIVERS[3], 0.77),
	bridge(PlanetMap.RIVERS[4], 0.45),
	bridge(PlanetMap.RIVERS[5], 0.45),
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

-- Does a relic stand at this spot, or closer than `margin`?
local function touchesRelic(point: Vector3, margin: number): boolean
	for _, relic in PlanetMap.RELICS do
		if (point - relic.at).Magnitude <= relic.radius + margin then
			return true
		end
	end
	return false
end

-- No place for creatures to live: lava, relics, or the slope of the volcano, which lies towards -Z.
function PlanetMap.isBlocked(offset: Vector3, margin: number?): boolean
	local towards = offset - Vector3.new(0, 0, margin or 0)
	return PlanetMap.isLava(offset, margin)
		or touchesRelic(flat(offset), margin or 0)
		or PlanetMap.volcanoHeight(towards) > 3
end

-- Do feet at this offset touch lava? On a bridge, on a stone or mid-jump they do not.
-- Is the point over a river, given the half of its width?
function PlanetMap.overRiver(way: River, point: Vector3, half: number): boolean
	for i = 2, #way.points do
		local from, to = way.points[i - 1], way.points[i]
		local line = to - from
		local share = math.clamp((point - from):Dot(line) / line:Dot(line), 0, 1)
		if (point - from - line * share).Magnitude <= half then
			return true
		end
	end
	return false
end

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
	return math.max(PlanetMap.hillHeight(PlanetMap.HILLS, point), PlanetMap.volcanoHeight(point))
end

-- Free of lava, bridges, hills and the landing zone, with `margin` studs to spare.
function PlanetMap.isFree(offset: Vector3, margin: number): boolean
	local point = flat(offset)
	if point.Z > PlanetMap.LANDING.Z - 65 and math.abs(point.X) < 75 then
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
	return not touchesRelic(point, margin) and not PlanetMap.isLava(point, margin + 2)
end

return table.freeze(PlanetMap)
