--!strict
-- Map of the lobby: a floating island with a flat, rounded middle for the labs and a ridge around
-- it that is highest behind the DNA tower and shrinks towards the leaderboard. The server builds
-- the ground and the Tesla coils from it, clients draw arcs between the coils.
-- The avenue runs along Z through X = 0, north is -Z.

local LobbyMap = {}

export type Coil = { x: number, z: number, height: number, radius: number }

LobbyMap.HALF_WIDTH = 168 -- of the flat middle
LobbyMap.NORTH = -204
LobbyMap.SOUTH = 190
LobbyMap.NORTH_RADIUS = 100 -- of the rounded corners
LobbyMap.SOUTH_RADIUS = 70

LobbyMap.FOOT = 12 -- the ridge starts this far inside the edge of the flat middle
local LOWEST, HIGHEST = 10, 80 -- of the ridge

-- Behind the tower, in the northern corners, behind the gaps between the labs and in the south.
LobbyMap.COILS = {
	{ x = -56, z = -228, height = 42, radius = 9 },
	{ x = 56, z = -228, height = 42, radius = 9 },
	{ x = -146, z = -182, height = 38, radius = 8 },
	{ x = 146, z = -182, height = 38, radius = 8 },
	{ x = -181, z = -112, height = 34, radius = 7 },
	{ x = 181, z = -112, height = 34, radius = 7 },
	{ x = -181, z = -30, height = 32, radius = 7 },
	{ x = 181, z = -30, height = 32, radius = 7 },
	{ x = -181, z = 54, height = 28, radius = 6 },
	{ x = 181, z = 54, height = 28, radius = 6 },
	{ x = -156, z = 174, height = 22, radius = 5 },
	{ x = 156, z = 174, height = 22, radius = 5 },
	{ x = -58, z = 200, height = 18, radius = 4.5 },
	{ x = 58, z = 200, height = 18, radius = 4.5 },
} :: { Coil }

local function smooth(from: number, to: number, value: number): number
	local t = math.clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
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
	local width = 38 + 24 * smooth(-110, -210, z) + math.noise(x / 34, z / 34, 4.7) * 12
	return (LobbyMap.edge(x, z) + LobbyMap.FOOT) / (width + LobbyMap.FOOT)
end

local function ridge(x: number, z: number): number
	local across = LobbyMap.across(x, z)
	if across <= 0 then
		return 0
	end
	local south = math.clamp((z + 225) / 400, 0, 1)
	local peak = LOWEST + (HIGHEST - LOWEST) * (1 - south) ^ 1.15
	-- Sharp crests: the noise is folded at its zeros.
	local crest = 1 - math.abs(math.noise(x / 26, z / 26, 1.3)) * 2
	local rough = math.noise(x / 11, z / 11, 8.1) * 0.22
	local shape = smooth(0, 0.42, across) * (1 - 0.8 * smooth(0.6, 1, across))
	return math.max(0, peak * shape * (0.5 + 0.5 * crest + rough))
end

-- Height of the ground above the flat middle. Every coil stands on a small level spot.
function LobbyMap.heightAt(x: number, z: number): number
	local height = ridge(x, z)
	for _, coil in LobbyMap.COILS do
		local distance = math.sqrt((x - coil.x) ^ 2 + (z - coil.z) ^ 2)
		if distance < coil.radius * 2.2 then
			local share = smooth(coil.radius * 2.2, coil.radius * 1.1, distance)
			height += (ridge(coil.x, coil.z) - height) * share
		end
	end
	return height
end

-- Underside of the island: thin at the rim, a jagged cone in the middle.
function LobbyMap.depthAt(x: number, z: number): number
	local inside = math.max(0, 1 - LobbyMap.across(x, z)) * 60
	local cone = 82 * math.clamp(inside / 260, 0, 1) ^ 0.65
	local spikes = math.max(0, math.noise(x / 30, z / 30, 21.4)) * 110
	local rough = math.noise(x / 12, z / 12, 33.3) * 9
	return 9 + cone + spikes * math.clamp(inside / 70, 0, 1) + rough
end

function LobbyMap.footOf(coil: Coil): Vector3
	return Vector3.new(coil.x, ridge(coil.x, coil.z), coil.z)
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
