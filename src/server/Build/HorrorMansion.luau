--!strict
-- The haunted mansion at the far end of the horror planet: it stands crooked on a stepped hill, its
-- windows look like eyes, and a huge moon the colour of blood oranges hangs behind its towers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local HorrorMap = require(ReplicatedStorage.Shared.Util.HorrorMap)
local HorrorShapes = require(script.Parent.HorrorShapes)
local Kit = require(script.Parent.Kit)

local HorrorMansion = {}

local rgb = Color3.fromRGB
local NIGHT = HorrorShapes.NIGHT
local PLANK, PLANK_DARK, ROOF = HorrorShapes.PLANK, HorrorShapes.PLANK_DARK, HorrorShapes.ROOF
local STONE, STONE_DARK, MOSS = HorrorShapes.STONE, HorrorShapes.STONE_DARK, HorrorShapes.MOSS
local GLOW, WINDOW, EMBER = HorrorShapes.GLOW, HorrorShapes.WINDOW, HorrorShapes.EMBER
local MOON, CRATER, HALO = rgb(255, 180, 58), rgb(255, 162, 50), rgb(255, 164, 50)
local EARTH = rgb(48, 92, 88)

local NEON = Enum.Material.Neon
local TIMBER = Enum.Material.Wood
local PLANKS = Enum.Material.WoodPlanks
local COBBLE = Enum.Material.Cobblestone
local GRASS = Enum.Material.Grass

local LAYERS = 5
local STEP = 8.4 -- height of one layer of the hill
local TOP = LAYERS * STEP

local V = Vector3.new
local part, trim = Kit.part, Kit.trim
local pyramid = DesertShapes.pyramid
local gable, window, plate = HorrorShapes.gable, HorrorShapes.window, HorrorShapes.plate

-- Layers with straight edges, each turned a little, and a stair up to the door.
local function buildHill(root: Instance, look: CFrame)
	for layer = 1, LAYERS do
		local radius = 124 - (layer - 1) * 13
		local edge = 2 * radius * math.tan(math.pi / 8)
		local tint = if layer % 2 == 0 then MOSS:Lerp(EARTH, 0.4) else EARTH
		local turned = look
			* CFrame.new(0, (layer - 1) * STEP, 0)
			* CFrame.Angles(0, (layer % 2) * 0.14, 0)
		local size = V(radius / 124, 1, radius / 124)
		local group = Kit.look(root, "horror_terrace", turned, size)
		for i = 0, 3 do
			-- Not quite the same height, so that none of the tops flicker.
			local high = STEP + 1 + i * 0.06
			local at = look
				* CFrame.new(0, layer * STEP - high / 2 + i * 0.06, 0)
				* CFrame.Angles(0, i * math.pi / 4 + (layer % 2) * 0.14, 0)
			part(
				group,
				V(edge, high, radius * 2),
				at,
				tint,
				if layer % 2 == 0 or layer == LAYERS then GRASS else COBBLE
			)
		end
	end
	local stairs = Kit.look(root, "horror_stairs", look * CFrame.new(0, 0, -128))
	for i = 0, 13 do
		local y = (i + 1) * TOP / 14
		local step = look * CFrame.new(math.sin(i * 0.9) * 2, y / 2, -128 + i * 4.6)
		local turned = step * CFrame.Angles(0, math.sin(i * 1.7) * 0.06, 0)
		part(
			stairs,
			V(26 - i * 0.5, y + 0.5, 6),
			turned,
			if i % 2 == 0 then STONE else STONE_DARK,
			COBBLE
		)
	end
end

local function buildTower(
	parent: Instance,
	foot: CFrame,
	wide: number,
	tall: number,
	spire: number,
	glow: Color3
)
	local root = Kit.look(parent, "horror_tower", foot, V(wide / 20, tall / 90, wide / 20))
	part(root, V(wide, tall * 0.6, wide), foot * CFrame.new(0, tall * 0.3, 0), PLANK, PLANKS)
	-- The upper part has sunk to one side.
	local upper = foot * CFrame.new(0.8, tall * 0.6, 0) * CFrame.Angles(0.02, 0, 0.06)
	trim(root, V(wide + 4, 2, wide + 4), upper, NIGHT, TIMBER)
	local room = upper * CFrame.new(0, tall * 0.2, 0)
	part(root, V(wide + 1.6, tall * 0.4, wide + 1.6), room, PLANK_DARK, PLANKS)
	local cap = upper * CFrame.new(0, tall * 0.4, 0) * CFrame.Angles(0, 0, -0.05)
	trim(root, V(wide + 7, 2.4, wide + 7), cap, NIGHT, TIMBER)
	pyramid(root, cap, wide + 9, spire * 0.8, ROOF, PLANKS)
	local tip = cap * CFrame.new(0, spire * 0.5, 0) * CFrame.Angles(0.04, 0, -0.2)
	pyramid(root, tip, wide * 0.44, spire * 0.62, NIGHT, PLANKS)
	window(root, room * CFrame.new(0, 0, -wide / 2 - 0.8), wide * 0.42, tall * 0.2, glow)
	local low = foot * CFrame.new(0, tall * 0.36, -wide / 2) * CFrame.Angles(0, 0, -0.06)
	window(root, low, wide * 0.32, tall * 0.13, WINDOW)
end

local function buildHouse(parent: Instance, foot: CFrame)
	local root = Kit.look(parent, "horror_mansion", foot)
	part(root, V(68, 5, 46), foot * CFrame.new(0, 2, 0), STONE_DARK, COBBLE)
	part(root, V(62, 34, 40), foot * CFrame.new(0, 21, 0), PLANK, PLANKS)
	local upper = foot * CFrame.new(1, 38, 0) * CFrame.Angles(0, 0, -0.035)
	trim(root, V(68, 2.4, 45), upper, NIGHT, TIMBER)
	part(root, V(58, 30, 38), upper * CFrame.new(0, 15, 0), PLANK_DARK, PLANKS)
	local eaves = upper * CFrame.new(0, 30, 0) * CFrame.Angles(0, 0, 0.06)
	gable(root, eaves, V(68, 34, 52), ROOF, PLANKS)

	-- The front gable is the face: two eyes, and the lit door as its mouth.
	local bay = upper * CFrame.new(0, 17, -21)
	part(root, V(30, 34, 8), bay, PLANK, PLANKS)
	pyramid(root, bay * CFrame.new(0, 17, 4), 36, 28, ROOF, PLANKS)
	for _, side in { -1, 1 } do
		local eye = bay * CFrame.new(side * 7, 4, -4.2)
		trim(root, V(11, 12, 0.8), eye * CFrame.Angles(0, 0, side * 0.2), NIGHT, TIMBER)
		HorrorShapes.spike(root, eye * CFrame.new(0, 0, -0.6), V(9, 9, 1), side, WINDOW)
		window(
			root,
			upper * CFrame.new(side * 22, 14, -19),
			7,
			12,
			if side < 0 then GLOW else WINDOW
		)
		window(root, foot * CFrame.new(side * 23, 22, -20), 8, 14, WINDOW)
	end
	plate(root, bay * CFrame.new(0, 21, -11.6), 4, 3, 6, EMBER, NEON)

	-- Porch with a slanted roof; the door shines green.
	part(root, V(34, 3, 14), foot * CFrame.new(0, 3, -26), STONE, COBBLE)
	local cover = foot * CFrame.new(0, 24, -26) * CFrame.Angles(-0.16, 0, 0.05)
	part(root, V(38, 2, 18), cover, ROOF, PLANKS)
	for _, x in { -15, -7.6, 7.6, 15 } do
		local post = foot * CFrame.new(x, 14, -31.5) * CFrame.Angles(0, 0, x * 0.004)
		part(root, V(2.2, 20, 2.2), post, NIGHT, TIMBER)
	end
	trim(root, V(14, 19, 1), foot * CFrame.new(0, 13, -20.4), NIGHT, TIMBER)
	local door = trim(root, V(11, 17, 0.8), foot * CFrame.new(0, 12.6, -21), GLOW, NEON)
	trim(root, V(1, 17, 0.6), door.CFrame * CFrame.new(0, 0, -0.6), NIGHT, TIMBER)
	Kit.light(door, GLOW, 56, 2.4)
	for _, side in { -1, 1 } do
		HorrorShapes.lamp(parent, foot * CFrame.new(side * 12, 4.5, -32), 3)
	end

	local chimney = eaves * CFrame.new(-20, 22, 10) * CFrame.Angles(0, 0, -0.1)
	part(root, V(7, 32, 7), chimney, STONE_DARK, COBBLE)
	local mouth = trim(root, V(5, 0.8, 5), chimney * CFrame.new(0, 16.2, 0), GLOW, NEON)
	Kit.emitter(mouth, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = 5,
		Lifetime = NumberRange.new(4, 6),
		Speed = NumberRange.new(7, 11),
		SpreadAngle = Vector2.new(12, 12),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-20, 20),
		Size = NumberSequence.new(7, 26),
		Transparency = NumberSequence.new(0.45, 1),
		Color = ColorSequence.new(GLOW, rgb(40, 110, 90)),
		LightInfluence = 0,
	})

	buildTower(parent, foot * CFrame.new(-41, 0, -2) * CFrame.Angles(0, 0, 0.03), 23, 90, 50, GLOW)
	buildTower(parent, foot * CFrame.new(41, 0, 2) * CFrame.Angles(0, 0, -0.05), 20, 64, 46, WINDOW)
	buildTower(
		parent,
		foot * CFrame.new(12, 0, 24) * CFrame.Angles(0, 0, -0.03),
		19,
		128,
		48,
		EMBER
	)
end

-- Twelve corners, darker patches and two torn clouds in front of it.
local function buildMoon(root: Instance, look: CFrame)
	local moon = look * CFrame.new(-92, 214, 150) * CFrame.Angles(0.08, 0, 0.1)
	for _, piece in plate(root, moon * CFrame.new(0, 0, 6), 106, 2, 12, HALO, NEON) do
		-- Only a faint shine around it; the pieces overlap towards the middle.
		piece.Transparency = 0.86
	end
	local face = Kit.look(root, "horror_moon", moon)
	plate(face, moon, 86, 4, 12, MOON, NEON)
	local craters =
		{ V(-30, 26, 22), V(28, 38, 13), V(36, -14, 19), V(-14, -40, 15), V(-50, -14, 9) }
	for _, crater in craters do
		plate(face, moon * CFrame.new(crater.X, crater.Y, -2.6), crater.Z, 1.4, 6, CRATER, NEON)
	end
	for i, cloud in { V(-46, -26, 96), V(34, 14, 74) } do
		for k = 0, 1 do
			local at = moon * CFrame.new(cloud.X + k * 24, cloud.Y - k * 8, -14 - k * 5 - i)
			trim(root, V(cloud.Z - k * 26, 8, 4), at, ROOF:Lerp(EARTH, k * 0.5))
		end
	end
	for i = 1, 9 do
		local at = look
			* CFrame.new(-110 + i * 23, 150 + math.sin(i * 2.1) * 40, -10 + i % 4 * 24)
			* CFrame.Angles(0.2, i * 1.3, math.sin(i) * 0.3)
		HorrorShapes.bat(root, at, 1.5 + i % 3 * 0.6)
	end
end

function HorrorMansion.build(root: Instance)
	-- Turned by half a circle, because the landing zone lies towards +Z.
	local centre = CFrame.new(HorrorMap.ORIGIN + HorrorMap.MANSION.at)
	local look = centre * CFrame.Angles(0, math.pi, 0)
	buildHill(root, look)
	buildHouse(root, look * CFrame.new(0, TOP, 4))
	buildMoon(root, look)
	-- The way up starts at a gate and passes dead trees and old graves.
	HorrorShapes.gate(root, look * CFrame.new(0, 0, -132), 21, 34, 7, "VILLA SCHAUERSTEIN")
	for i, spot in { V(-64, 3, -72), V(66, 3, -70), V(-94, 2, -46), V(98, 2, -36) } do
		local foot = look * CFrame.new(spot.X, spot.Y * STEP, spot.Z)
		HorrorShapes.tree(root, foot * CFrame.Angles(0, i, 0), 44 + i % 3 * 8, i)
	end
	for i = 0, 5 do
		local side = if i % 2 == 0 then -1 else 1
		local foot = look * CFrame.new(side * (26 + i * 3), (1 + i // 2) * STEP, -118 + i // 2 * 13)
		HorrorShapes.tomb(root, foot * CFrame.Angles(0, side * 0.3, 0), 9 + i % 3, i, false)
	end
end

return HorrorMansion
