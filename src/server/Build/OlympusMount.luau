--!strict
-- Mount Olympus at the far end of the Greek gods planet: white cliffs that rise out of the clouds,
-- stairs up to the ledge of Zeus, the great temple on the summit behind him, and a rainbow over it.
-- Zeus is built here out of parts, everything else is drawn in tools/worlds/olympus.py.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes)
local Kit = require(script.Parent.Kit)
local OlympusFigures = require(script.Parent.OlympusFigures)
local OlympusMap = require(ReplicatedStorage.Shared.Util.OlympusMap)
local OlympusShapes = require(script.Parent.OlympusShapes)

local OlympusMount = {}

local WHITE, MARBLE, SHADE = OlympusShapes.WHITE, OlympusShapes.MARBLE, OlympusShapes.SHADE
local GOLD, AMBER = OlympusShapes.GOLD, OlympusShapes.AMBER
local ROCK = Color3.fromRGB(164, 172, 212)
local STORM = Color3.fromRGB(92, 96, 158)

local STONE = Enum.Material.Marble
local CLIFF = Enum.Material.Slate
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local LEDGE = 66 -- height on which Zeus stands
local MIDDLE = OlympusMap.LANDMARK.at.Z -- this and the next ones along Z
local LEDGE_FRONT, LEDGE_BACK = MIDDLE + 82, MIDDLE + 16
local STAIRS_FRONT = MIDDLE + 132
local STAIRS_HALF = 15
local SUMMIT = 168

local part, ghost = Kit.part, DesertShapes.ghost

-- Rings of cliffs. Degrees count from the landing zone, `gap` stays free for the stairs and Zeus;
-- they get higher from the front (`low`) to the back (`high`).
type Ring = { radius: number, gap: number, step: number, count: number, low: number, high: number }
local RINGS: { Ring } = {
	{ radius = 122, gap = 17, step = 16, count = 8, low = 34, high = 66 },
	{ radius = 98, gap = 30, step = 20, count = 6, low = 62, high = 118 },
	{ radius = 74, gap = 52, step = 26, count = 4, low = 118, high = 160 },
}

local function buildCliffs(parent: Instance, middle: Vector3, rng: Random)
	local index = 0
	for number, ring in RINGS do
		local width = 2 * ring.radius * math.tan(math.rad(ring.step) / 2) + 8
		for _, side in { -1, 1 } do
			for i = 0, ring.count - 1 do
				index += 1
				local share = i / (ring.count - 1)
				local height = ring.low + (ring.high - ring.low) * share + rng:NextNumber(-6, 6)
				-- Turned by half a circle, because the landing zone lies towards +Z.
				local frame = CFrame.new(middle)
					* CFrame.Angles(0, math.pi + side * math.rad(ring.gap + i * ring.step), 0)
					* CFrame.new(0, 0, -ring.radius)
				local name = if number == 1 then "olympus_crag1" else "olympus_crag2"
				local tall = if number == 1 then 50 else 120
				local scale = Vector3.new(width / 42, height / tall, 1)
				local root = Kit.look(parent, name, frame, scale)
				local lean =
					CFrame.Angles(0.05, rng:NextNumber(-0.2, 0.2), rng:NextNumber(-0.05, 0.05))
				local tint = ROCK:Lerp(WHITE, rng:NextNumber(0.2, 0.8))
				local body = frame * lean * CFrame.new(0, height / 2 - 4, 8)
				part(root, Vector3.new(width, height + 8, 40), body, tint, CLIFF)
				local cap = frame * lean * CFrame.new(0, height + 1, 8)
				part(root, Vector3.new(width + 2, 4, 43), cap, WHITE, STONE)
				-- A buttress in front breaks up the wall.
				local low = height * rng:NextNumber(0.45, 0.7)
				local shift = rng:NextNumber(-0.25, 0.25) * width
				local buttress = frame
					* CFrame.new(shift, low / 2 - 3, -12)
					* CFrame.Angles(0, 0.5, 0)
				local shade = ROCK:Lerp(MARBLE, rng:NextNumber(0, 0.5))
				part(root, Vector3.new(width * 0.42, low + 6, 15), buttress, shade, CLIFF)
				if index % 2 == 0 then
					local vein = frame
						* lean
						* CFrame.new(width * 0.28, height * 0.55, -12.3)
						* CFrame.Angles(0, 0, rng:NextNumber(-0.2, 0.2))
					ghost(part(root, Vector3.new(1.6, height * 0.6, 0.8), vein, GOLD, NEON))
				end
				if number > 1 and i % 2 == 1 then
					DesertShapes.pyramid(root, cap, width * 0.6, height * 0.4, WHITE, CLIFF)
				end
			end
		end
	end
	-- The summit that carries the temple, and sharp peaks at its sides.
	local top = CFrame.new(middle + Vector3.new(0, 0, -40))
	local front = CFrame.new(middle + Vector3.new(0, 0, -57)) * CFrame.Angles(0, math.pi, 0)
	local root = Kit.look(parent, "olympus_summit", front)
	part(root, Vector3.new(196, SUMMIT, 116), top * CFrame.new(0, SUMMIT / 2 - 4, 0), ROCK, CLIFF)
	part(root, Vector3.new(204, 6, 124), top * CFrame.new(0, SUMMIT - 4, 0), WHITE, STONE)
	for i = -3, 3 do
		local tall = SUMMIT * rng:NextNumber(0.7, 0.94)
		local rib = top * CFrame.new(i * 28, tall / 2, 58) * CFrame.Angles(0, 0.6, 0)
		part(root, Vector3.new(20, tall, 20), rib, ROCK:Lerp(WHITE, 0.3 + i % 2 * 0.3), CLIFF)
	end
	for _, side in { -1, 1 } do
		for i, tall in { 250, 205, 150 } do
			local at = top * CFrame.new(side * (104 + i * 13), 0, 14 + i * 14 - 40)
			local turned = at * CFrame.Angles(0, 0.4 * side + i, 0)
			local wide = 104 - i * 12
			local scale = Vector3.new(wide / 90, tall / 206, wide / 90)
			local peak = Kit.look(parent, "olympus_peak", turned, scale)
			DesertShapes.pyramid(peak, turned, wide, tall, ROCK:Lerp(WHITE, 0.55), CLIFF)
		end
	end
end

local function buildLedge(parent: Instance, origin: Vector3)
	local front = CFrame.new(origin + Vector3.new(0, 0, LEDGE_FRONT)) * CFrame.Angles(0, math.pi, 0)
	local root = Kit.look(parent, "olympus_terrace", front)
	local depth = LEDGE_FRONT - LEDGE_BACK
	local centre = origin + Vector3.new(0, 0, (LEDGE_FRONT + LEDGE_BACK) / 2)
	local wall = Vector3.new(96, LEDGE + 4, depth)
	part(root, wall, CFrame.new(centre + Vector3.new(0, LEDGE / 2 - 2.4, 0)), ROCK, CLIFF)
	local floor = Vector3.new(100, 4, depth + 6)
	part(root, floor, CFrame.new(centre + Vector3.new(0, LEDGE - 2, 0)), MARBLE, STONE)
	local edge = Vector3.new(101, 1.4, depth + 7)
	ghost(part(root, edge, CFrame.new(centre + Vector3.new(0, LEDGE - 2.6, 0)), GOLD, STEEL))
	-- Relief columns and golden lightning on the wall below him.
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			local x = side * (STAIRS_HALF + 7 + i * 13)
			local foot = origin + Vector3.new(x, 0, LEDGE_FRONT + 2)
			OlympusShapes.column(root, foot, LEDGE - 4, 3, false)
			if i < 2 then
				local at = CFrame.new(foot + Vector3.new(side * 6.5, LEDGE * 0.5, -1.4))
				for step, y in { 8, 0, -8 } do
					local turn = CFrame.Angles(0, 0, if step == 2 then 1.2 else -0.35)
					local size = Vector3.new(2, if step == 2 then 7 else 14, 1)
					ghost(part(root, size, at * CFrame.new(0, y, 0) * turn, AMBER, NEON))
				end
			end
		end
		OlympusShapes.brazier(parent, origin + Vector3.new(side * 42, LEDGE, LEDGE_FRONT - 6), 15)
	end
	-- Stairs: players walk on a smooth ramp, the steps are only for the eye.
	local run = STAIRS_FRONT - LEDGE_FRONT
	local ramp = CFrame.new(origin + Vector3.new(0, LEDGE / 2, (STAIRS_FRONT + LEDGE_FRONT) / 2))
		* CFrame.Angles(0, math.pi, 0)
	Kit.wedge(root, Vector3.new(STAIRS_HALF * 2, LEDGE, run), ramp, MARBLE, STONE)
	for i = 1, 16 do
		local share = (i - 0.5) / 16
		local at = origin + Vector3.new(0, LEDGE * share - 0.4, STAIRS_FRONT - run * share)
		local size = Vector3.new(STAIRS_HALF * 2, 3, run / 16 + 0.6)
		ghost(part(root, size, CFrame.new(at), if i % 2 == 0 then WHITE else SHADE, STONE))
	end
	for _, side in { -1, 1 } do
		local low = origin + Vector3.new(side * (STAIRS_HALF + 1.6), 1, STAIRS_FRONT)
		local high = low + Vector3.new(0, LEDGE, -run)
		Kit.beam(root, low, high, 5, WHITE, STONE)
		local lift = Vector3.new(0, 3.4, 0)
		ghost(Kit.beam(root, low + lift, high + lift, 1.2, AMBER, NEON))
	end
end

-- Bent row of blocks in the sky.
local function buildRainbow(root: Instance, middle: Vector3)
	local colors = {
		Color3.fromRGB(255, 80, 90),
		Color3.fromRGB(255, 160, 60),
		Color3.fromRGB(255, 226, 90),
		Color3.fromRGB(100, 226, 130),
		Color3.fromRGB(80, 170, 255),
		Color3.fromRGB(170, 110, 255),
	}
	local pieces = 11
	for band, color in colors do
		local radius = 318 - band * 7
		local length = math.pi * radius / pieces + 1.6
		for i = 1, pieces do
			local at = CFrame.new(middle)
				* CFrame.Angles(0, 0, math.pi * ((i - 0.5) / pieces - 0.5))
				* CFrame.new(0, radius, 0)
			ghost(part(root, Vector3.new(length, 7, 2), at, color, NEON)).Transparency = 0.5
		end
	end
end

-- The mountain everybody thinks of: snow on top, far higher than anything else on the planet. It
-- stands behind the temple, smaller ones lean on it, and its foot is lost in clouds.
local function buildGiant(root: Instance, middle: Vector3, rng: Random)
	for i, place in { { 0, -350, 1.75 }, { -400, -270, 1.05 }, { 420, -290, 1.15 } } do
		local scale = place[3]
		local foot = CFrame.new(middle + Vector3.new(place[1], -20, place[2]))
			* CFrame.Angles(0, math.pi + (i - 1) * 0.9, 0)
		local group = Kit.look(root, "olympus_giant", foot, Vector3.one * scale)
		DesertShapes.pyramid(group, foot, 360 * scale, 450 * scale, ROCK, CLIFF)
	end
	for i = -5, 5 do
		local at = middle + Vector3.new(i * 92, rng:NextNumber(6, 46), -120 - (i % 2) * 40)
		local size = Vector3.new(rng:NextNumber(110, 150), rng:NextNumber(54, 78), 56)
		local tint = if i % 4 == 0 then OlympusShapes.ROSE else WHITE
		OlympusShapes.cloud(root, CFrame.new(at), size, 4, tint, rng)
	end
	-- A thin belt of clouds around its middle.
	for i = -2, 2 do
		local at = middle + Vector3.new(i * 96, 250 + i % 2 * 26, -150 - math.abs(i) * 16)
		local size = Vector3.new(rng:NextNumber(70, 100), rng:NextNumber(18, 26), 30)
		OlympusShapes.cloud(root, CFrame.new(at), size, 4, WHITE, rng)
	end
end

function OlympusMount.build(root: Instance)
	local origin = OlympusMap.ORIGIN
	local middle = origin + OlympusMap.LANDMARK.at
	local rng = Random.new(12)
	buildCliffs(root, middle, rng)
	buildLedge(root, origin)
	OlympusFigures.zeus(root, origin + OlympusMap.THROWERS[1])

	local summit = CFrame.new(middle + Vector3.new(0, SUMMIT - 1, -34))
		* CFrame.Angles(0, math.pi, 0)
	local temple = Kit.look(root, "olympus_temple", summit)
	OlympusShapes.temple(temple, summit, 172, 84, 104, 8)
	-- Clouds cling to the mountain; those behind the summit are full of lightning.
	for i = 1, 11 do
		local side = if i % 2 == 0 then 1 else -1
		local level = i % 3
		local angle = side * math.rad(22 + i * 8)
		local out = 138 - level * 20
		local at = middle
			+ Vector3.new(math.sin(angle) * out, 8 + level * 44, math.cos(angle) * out)
		local size = Vector3.new(rng:NextNumber(50, 76), rng:NextNumber(16, 24), 26)
		local tint = if i % 4 == 0 then OlympusShapes.ROSE else WHITE
		OlympusShapes.cloud(root, CFrame.new(at) * CFrame.Angles(0, angle, 0), size, 3, tint, rng)
	end
	for _, side in { -1, 1 } do
		for i = 0, 1 do
			local at = middle + Vector3.new(side * (112 + i * 66), 236 - i * 42, -60 + i * 40)
			-- Two bolts hang out of it.
			local storm = Kit.look(
				root,
				"olympus_storm",
				CFrame.new(at) * CFrame.Angles(0, if side < 0 then math.pi else math.pi - 0.3, 0),
				Vector3.new(0.9, 0.85, 0.8)
			)
			ghost(Kit.ellipsoid(storm, Vector3.new(100, 38, 44), CFrame.new(at), STORM))
		end
	end
	buildGiant(root, middle, rng)
	buildRainbow(root, middle + Vector3.new(0, -30, -130))
end

return OlympusMount
