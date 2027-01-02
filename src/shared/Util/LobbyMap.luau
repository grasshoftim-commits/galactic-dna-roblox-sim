--!strict
-- Map of the lobby: a floating island of square columns. Its middle is flat; around it terraces
-- climb up to a ridge that is highest behind the DNA tower and shrinks towards the leaderboard. The
-- server builds the ground and the Tesla towers from it, clients draw arcs between the towers.
-- The avenue runs along Z through X = 0, north is -Z.

local LobbyMap = {}

export type Coil = { x: number, z: number, height: number, radius: number }
export type Pad = { from: Vector3, to: Vector3, width: number, color: Color3, label: string }

LobbyMap.HALF_WIDTH = 168 -- of the flat middle
LobbyMap.NORTH = -204
LobbyMap.SOUTH = 190
LobbyMap.NORTH_RADIUS = 100 -- of the rounded corners
LobbyMap.SOUTH_RADIUS = 70

LobbyMap.FOOT = 12 -- the ridge starts this far inside the edge of the flat middle
local LOWEST, HIGHEST = 13, 96 -- of the ridge

-- The ground is made of square columns; 0 is the middle of one.
LobbyMap.CELL = 8
LobbyMap.REACH_X, LobbyMap.REACH_Z = 31, 37 -- columns from the middle to the end of the map
-- Tops of the terraces. The first one is a patch of grass that everybody can simply walk over.
LobbyMap.LEVELS = { 0.6, 2.6, 6, 10.5, 16, 22, 29, 37, 46, 56, 67, 79, 92 }

-- In order around the island: every tower is connected with the next one, the last with the first.
LobbyMap.COILS = {
	{ x = 56, z = -230, height = 78, radius = 12 },
	{ x = 150, z = -190, height = 72, radius = 12 },
	{ x = 182, z = -112, height = 66, radius = 11 },
	{ x = 182, z = -30, height = 62, radius = 10.5 },
	{ x = 182, z = 54, height = 56, radius = 10 },
	{ x = 158, z = 172, height = 46, radius = 9 },
	{ x = 82, z = 206, height = 38, radius = 8 },
	{ x = -82, z = 206, height = 38, radius = 8 },
	{ x = -158, z = 172, height = 46, radius = 9 },
	{ x = -182, z = 54, height = 56, radius = 10 },
	{ x = -182, z = -30, height = 62, radius = 10.5 },
	{ x = -182, z = -112, height = 66, radius = 11 },
	{ x = -150, z = -190, height = 72, radius = 12 },
	{ x = -56, z = -230, height = 78, radius = 12 },
} :: { Coil }

-- Two straight lanes on which everybody runs faster, always from `from` to `to`. The trader looks to
-- +Z, so +X is on his left. They lie on the outer plates of the avenue, between its middle and the
-- planters, and end in front of the stairs of the leaderboard.
LobbyMap.PADS = {
	{
		from = Vector3.new(10.2, 0, -63),
		to = Vector3.new(10.2, 0, 136),
		width = 5.5,
		color = Color3.fromRGB(70, 225, 255),
		label = "TURBO\nBESTENLISTE",
	},
	{
		from = Vector3.new(-10.2, 0, 136),
		to = Vector3.new(-10.2, 0, -63),
		width = 5.5,
		color = Color3.fromRGB(255, 140, 40),
		label = "TURBO\nWAFFEN",
	},
} :: { Pad }
LobbyMap.PAD_TOP = 0.42 -- surface of the lanes, just above the emblem of the plaza
LobbyMap.PAD_LABEL = 4 -- length of the writing at the start
LobbyMap.PAD_HOLD = 0.4 -- the boost lasts this many seconds after leaving a lane
local PAD_LOW, PAD_HIGH = -1, 13 -- height of the middle of a character, jumping included
local PAD_MARGIN = 0.4

-- Tag for lights of the shop that clients switch on and off. Attributes: Effect: "Letter" |
-- "Chase" | "Blink", Index: number = place in the sequence.
LobbyMap.TAG_SHOP_LIGHT = "ShopLight"

-- Names in the folder of the island: clients lay blocks over these parts, see client/Scenery/Lobby.
LobbyMap.TURF = "Turf"
LobbyMap.CLIFF = "Cliff"
LobbyMap.RIM = "Rim"
LobbyMap.STRATA = "Strata"
LobbyMap.DECK = "Deck"

local function smooth(from: number, to: number, value: number): number
	local t = math.clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Is a character whose middle is here on one of the lanes?
function LobbyMap.onSpeedPad(position: Vector3): boolean
	for _, pad in LobbyMap.PADS do
		local way = pad.to - pad.from
		local offset = position - pad.from
		if offset.Y < PAD_LOW or offset.Y > PAD_HIGH then
			continue
		end
		local along = offset:Dot(way.Unit)
		local beside = offset - way.Unit * along
		local distance = math.sqrt(beside.X ^ 2 + beside.Z ^ 2)
		if
			along >= -PAD_MARGIN
			and along <= way.Magnitude + PAD_MARGIN
			and distance <= pad.width / 2 + PAD_MARGIN
		then
			return true
		end
	end
	return false
end

-- Distance to the edge of the flat middle, negative inside.
function LobbyMap.edge(x: number, z: number): number
	local radius = if z < 0 then LobbyMap.NORTH_RADIUS else LobbyMap.SOUTH_RADIUS
	local reach = if z < 0 then -LobbyMap.NORTH else LobbyMap.SOUTH
	local dx = math.abs(x) - LobbyMap.HALF_WIDTH + radius
	local dz = math.abs(z) - reach + radius
	local outside = math.sqrt(math.max(dx, 0) ^ 2 + math.max(dz, 0) ^ 2)
	return outside + math.min(math.max(dx, dz), 0) - radius
end

-- From 0 at the foot of the ridge to 1 where the island ends.
function LobbyMap.across(x: number, z: number): number
	local width = 40 + 32 * smooth(-110, -210, z) + math.noise(x / 34, z / 34, 4.7) * 12
	return (LobbyMap.edge(x, z) + LobbyMap.FOOT) / (width + LobbyMap.FOOT)
end

-- Labs, avenue, DNA tower and the place around the leaderboards stay flat.
local function isFree(x: number, z: number): boolean
	local side = math.abs(x)
	return side < 156 and z > -116 and z < 140
		or side < 68 and z >= 140 and z < 196
		or x ^ 2 + (z + 150) ^ 2 < 52 ^ 2
end

local function ridge(x: number, z: number): number
	-- In the corners the terraces reach out into the flat middle, like bays and headlands.
	local wander = math.noise(x / 30, z / 30, 12.4) * 22 + 6
	local across = LobbyMap.across(x, z) + wander / 60 * (1 - smooth(0, 0.4, LobbyMap.across(x, z)))
	if across <= 0 then
		-- Lonely patches of grass on the floor.
		return if across > -0.6 and math.noise(x / 17, z / 17, 40.6) > 0.27 then 1 else 0
	end
	local south = math.clamp((z + 225) / 400, 0, 1)
	local peak = LOWEST + (HIGHEST - LOWEST) * (1 - south) ^ 1.15
	-- Sharp crests: the noise is folded at its zeros.
	local crest = 1 - math.abs(math.noise(x / 30, z / 30, 1.3)) * 2
	local rough = math.noise(x / 13, z / 13, 8.1) * 0.22
	local shape = smooth(0, 0.62, across) * (1 - 0.75 * smooth(0.72, 1, across))
	local height = peak * shape * (0.45 + 0.55 * crest + rough)
	-- Nothing high may stand behind the leaderboards.
	return math.clamp(height, 0.6, if z > 0 and math.abs(x) < 72 then 8 else HIGHEST)
end

local function levelOf(height: number): number
	local level = 0
	for index, top in LobbyMap.LEVELS do
		if height >= top * 0.9 then
			level = index
		end
	end
	return level
end

local COLUMNS = LobbyMap.REACH_X * 2 + 1
local levels: { number }? = nil

-- Every tower stands on a level spot.
local function coilLevel(coil: Coil): number
	return math.max(3, levelOf(ridge(coil.x, coil.z)))
end

local function survey(): { number }
	local list: { number } = {}
	for row = -LobbyMap.REACH_Z, LobbyMap.REACH_Z do
		for column = -LobbyMap.REACH_X, LobbyMap.REACH_X do
			local x, z = column * LobbyMap.CELL, row * LobbyMap.CELL
			local level = -1
			if isFree(x, z) then
				level = 0
			elseif LobbyMap.across(x, z) < 1 then
				-- Further out four columns make one bigger block.
				local double = LobbyMap.CELL * 2
				local midX, midZ = (x // double + 0.5) * double, (z // double + 0.5) * double
				local far = LobbyMap.across(midX - 4, midZ - 4) > 0.4
				level = levelOf(if far then ridge(midX - 4, midZ - 4) else ridge(x, z))
				for _, coil in LobbyMap.COILS do
					if (x - coil.x) ^ 2 + (z - coil.z) ^ 2 < (coil.radius + 4) ^ 2 then
						level = coilLevel(coil)
					end
				end
			end
			table.insert(list, level)
		end
	end
	return list
end

-- Number of the terrace in LEVELS, 0 on the flat middle, -1 outside of the island.
function LobbyMap.levelAt(column: number, row: number): number
	if math.abs(column) > LobbyMap.REACH_X or math.abs(row) > LobbyMap.REACH_Z then
		return -1
	end
	local list = levels or survey()
	levels = list
	return list[(row + LobbyMap.REACH_Z) * COLUMNS + column + LobbyMap.REACH_X + 1]
end

-- Height of the ground above the flat middle.
function LobbyMap.heightAt(x: number, z: number): number
	local cell = LobbyMap.CELL
	local level = LobbyMap.levelAt(math.round(x / cell), math.round(z / cell))
	return if level > 0 then LobbyMap.LEVELS[level] else 0
end

-- Underside of the island: thin at the rim, a jagged cone in the middle.
function LobbyMap.depthAt(x: number, z: number): number
	local inside = math.max(0, 1 - LobbyMap.across(x, z)) * 60
	local cone = 82 * math.clamp(inside / 260, 0, 1) ^ 0.65
	local spikes = math.max(0, math.noise(x / 34, z / 34, 21.4)) * 110
	local rough = math.noise(x / 14, z / 14, 33.3) * 12
	return 8 + cone + spikes * math.clamp(inside / 70, 0, 1) + rough
end

function LobbyMap.footOf(coil: Coil): Vector3
	return Vector3.new(coil.x, LobbyMap.LEVELS[coilLevel(coil)], coil.z)
end

-- Point in the given direction from the middle where `across` has this value.
function LobbyMap.ring(angle: number, across: number): Vector3
	local x, z = math.cos(angle), math.sin(angle)
	local near, far = 0, 400
	for _ = 1, 20 do
		local middle = (near + far) / 2
		if LobbyMap.across(x * middle, z * middle) < across then
			near = middle
		else
			far = middle
		end
	end
	return Vector3.new(x * near, 0, z * near)
end

return table.freeze(LobbyMap)
