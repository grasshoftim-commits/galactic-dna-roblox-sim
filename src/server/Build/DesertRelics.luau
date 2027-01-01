--!strict
-- Wonders of the pyramid planet: a golden scarab that lifts the sun, a giant hourglass, tents of
-- traders, digs with a sarcophagus, wells, balanced rocks, the ship of the sun, a cobra, a mummy,
-- and a temple with four kings in the canyon wall. DesertMap says where the solid ones are.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertMap = require(ReplicatedStorage.Shared.Util.DesertMap)
local DesertShapes = require(script.Parent.DesertShapes)
local DetailKit = require(script.Parent.DetailKit)
local Kit = require(script.Parent.Kit)

local DesertRelics = {}

type Pen = DetailKit.Pen

local SANDSTONE, PALE = DesertShapes.SANDSTONE, DesertShapes.PALE
local TERRACOTTA, GOLD = DesertShapes.TERRACOTTA, DesertShapes.GOLD
local TURQUOISE, LEAF = DesertShapes.TURQUOISE, DesertShapes.LEAF
local SAND = Color3.fromRGB(244, 204, 124)
local CANYON = Color3.fromRGB(186, 84, 48)
local LAPIS = Color3.fromRGB(38, 92, 176)
local NIGHT = Color3.fromRGB(52, 46, 70)
local SUN = Color3.fromRGB(255, 170, 40)
local WOOD = Color3.fromRGB(140, 92, 54)
local ROPE = Color3.fromRGB(222, 190, 130)
local PURPLE = Color3.fromRGB(150, 58, 140)
local CREAM = Color3.fromRGB(255, 240, 208)

local STONE = Enum.Material.Sandstone
local STEEL = Enum.Material.Metal
local GRAIN = Enum.Material.Sand
local CLOTH = Enum.Material.Fabric
local PLANKS = Enum.Material.WoodPlanks
local NEON = Enum.Material.Neon

local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles

-- Stands upright with spread wings like an old amulet and holds the disc of the sun.
local function buildScarab(pen: Pen)
	local tiers = { { 25, 3, TERRACOTTA }, { 21, 3, PALE }, { 16, 5, SANDSTONE } }
	local y = 0
	for i, tier in tiers do
		local wide, tall, tint = tier[1] :: number, tier[2] :: number, tier[3] :: Color3
		pen.solid(V(wide, tall, wide * 0.8), C(0, y + tall / 2, 0), tint, STONE)
		y += tall
		if i < 3 then
			pen.glow(V(wide + 0.3, 0.5, wide * 0.8 + 0.3), C(0, y - 0.6, 0), TURQUOISE)
		end
	end
	DesertShapes.glyphs(pen.root, pen.frame * C(-5, 7.4, -6.5), 2, 2, 2)
	DesertShapes.glyphs(pen.root, pen.frame * C(5, 7.4, -6.5), 2, 2, 2)

	-- Body: wing cases with a golden seam, chest and head.
	pen.ball(V(17, 22, 11), C(0, 21, 0), LAPIS, STEEL).CanCollide = true
	pen.block(V(1, 18, 1.2), C(0, 20.4, -5.2), GOLD, STEEL)
	for _, side in { -1, 1 } do
		pen.glow(V(0.6, 10, 0.6), C(side * 3.6, 19.6, -4.9) * turn(0, 0, side * 0.14), TURQUOISE)
	end
	pen.ball(V(15, 8, 10), C(0, 32, -0.4), GOLD, STEEL)
	pen.ball(V(9, 6, 8), C(0, 37, -0.8), LAPIS, STEEL)
	for _, side in { -1, 1 } do
		pen.glow(V(1.6, 1.3, 1), C(side * 2.4, 37.6, -4.2), SUN)
		pen.block(
			V(1.6, 3.4, 1.4),
			C(side * 1.7, 40.2, -1.6) * turn(0, 0, side * -0.3),
			GOLD,
			STEEL
		)
		-- Four legs hold the stone, two carry the sun.
		for leg = 0, 1 do
			local hip = V(side * 7, 24 - leg * 7, -2)
			local knee = V(side * (12.4 - leg), 21 - leg * 5, -5)
			pen.bar(hip, knee, 1.7, GOLD, STEEL)
			pen.bar(knee, V(side * (10 - leg * 2), 11.4, -5.4), 1.3, NIGHT, STEEL)
		end
		pen.bar(V(side * 6, 33, -1), V(side * 10.6, 40, -2), 1.8, GOLD, STEEL)
		pen.bar(V(side * 10.6, 40, -2), V(side * 7, 47, -1), 1.5, NIGHT, STEEL)
		-- Wing of five long feathers.
		for i = 0, 4 do
			local lean = side * (1.32 - i * 0.24)
			local long = 23 - i * 2.6
			local feather = C(side * 6, 27, 2 + i * 0.35)
				* turn(0, 0, -lean)
				* C(0, long / 2 + 1, 0)
			local tint = if i % 3 == 0 then GOLD elseif i % 3 == 1 then TURQUOISE else LAPIS
			pen.block(V(4.2, long, 0.8), feather, tint, if i % 3 == 1 then CLOTH else STEEL)
			pen.block(V(3, 3, 1), feather * C(0, long / 2, 0) * turn(0, 0, 0.785), tint, STEEL)
		end
	end
	local disc = C(0, 51, -1)
	local sun = pen.wheel(7.4, 2, disc, SUN, NEON)
	pen.wheel(8.4, 1.4, disc, GOLD, STEEL)
	pen.wheel(4.4, 2.4, disc, CREAM, NEON)
	for i = 1, 10 do
		local ray = disc * turn(0, 0, i / 10 * math.pi * 2) * C(0, 11, 0)
		pen.block(V(1.2, if i % 2 == 0 then 4.4 else 2.8, 0.8), ray, GOLD, NEON)
	end
	Kit.light(sun, SUN, 60, 3)
	local dust = pen.glow(V(12, 0.2, 2), C(0, 45, -1), SUN)
	dust.Transparency = 1
	DetailKit.sparkle(dust, CREAM, SUN, 1.4, 12, 7, 2, 60)
end

-- Sand has been running through it since the first pharaoh.
local function buildHourglass(pen: Pen, height: number)
	pen.solid(V(17, 1.6, 17), C(0, 0.8, 0), TERRACOTTA, STONE)
	local low, high = 2.8, height - 2.4
	for _, y in { low, high } do
		pen.drum(7.6, 2.4, C(0, y, 0), GOLD, STEEL).CanCollide = true
		pen.drum(7.8, 0.6, C(0, y, 0), TURQUOISE, NEON)
	end
	for i = 1, 4 do
		local at = turn(0, i * math.pi / 2 + 0.785, 0)
		pen.drum(0.7, high - low, at * C(0, (low + high) / 2, -6.8), LAPIS, STEEL).CanCollide = true
		pen.ball(V(2.2, 2.2, 2.2), at * C(0, (low + high) / 2, -6.8), GOLD, STEEL)
	end
	-- Both bulbs are stacks of rings of glass; the sand lies inside.
	local middle, half = (low + high) / 2, (high - low) / 2 - 1.2
	for _, side in { -1, 1 } do
		for i = 0, 3 do
			local radius = ({ 1, 3.2, 5, 5.6 })[i + 1]
			local at = C(0, middle + side * half * (i + 0.5) / 4, 0)
			local glass = pen.drum(radius, half / 4, at, CREAM, Enum.Material.Glass)
			glass.Transparency = 0.72
			glass:SetAttribute("Keep", true)
			glass.CanCollide = true
		end
	end
	pen.drum(4.8, half * 0.3, C(0, middle - half * 0.84, 0), SAND, GRAIN)
	pen.drum(3, half * 0.22, C(0, middle - half * 0.6, 0), SAND, GRAIN)
	pen.drum(4.4, half * 0.2, C(0, middle + half * 0.64, 0), SAND, GRAIN)
	pen.drum(2.6, half * 0.24, C(0, middle + half * 0.42, 0), SAND, GRAIN)
	local grain = pen.glow(V(0.5, half * 0.9, 0.5), C(0, middle - half * 0.1, 0), GOLD)
	grain:SetAttribute("Keep", true)
	DetailKit.sparkle(grain, CREAM, GOLD, 0.7, 10, 3, 9, 40)
	Kit.light(grain, GOLD, 30, 1.6)
end

-- Shade of striped cloth over carpets, jars and a small fire.
local function buildTent(pen: Pen, index: number)
	local tint = if index % 2 == 0 then PURPLE else LAPIS
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local post = V(x * 7.4, 0, z * 5)
			pen.bar(post, post + V(0, 8.6, 0), 0.6, WOOD, PLANKS)
			pen.bar(post + V(0, 8.4, 0), V(x * 10.6, 0, z * 7), 0.2, ROPE, CLOTH)
		end
	end
	pen.bar(V(-7.8, 12, 0), V(7.8, 12, 0), 0.6, WOOD, PLANKS)
	for i = -2, 2 do
		for _, side in { -1, 1 } do
			local cloth = if i % 2 == 0 then tint else CREAM
			local strip =
				pen.bar(V(i * 3.2, 12.2, 0), V(i * 3.2, 8.4, side * 6), 0.35, cloth, CLOTH)
			strip.Size = V(3.2, 0.35, strip.Size.Z)
			pen.wedge(
				V(3.2, 1.8, 0.3),
				C(i * 3.2, 7.6, side * 6) * turn(0, 0, math.pi),
				GOLD,
				CLOTH
			)
		end
	end
	pen.block(V(13, 0.2, 9), C(0, 0.15, 0), TERRACOTTA, CLOTH)
	pen.block(V(10.6, 0.22, 6.6), C(0, 0.18, 0), tint, CLOTH)
	pen.block(V(4, 0.24, 4), C(0, 0.2, 0) * turn(0, 0.785, 0), GOLD, CLOTH)
	-- Table with treasures, cushions and jars.
	pen.solid(V(5, 1.4, 2.4), C(2.6, 0.9, 2.6), WOOD, PLANKS)
	pen.ball(V(1.2, 1.6, 1.2), C(1.2, 2.3, 2.6), GOLD, STEEL)
	pen.glow(V(0.8, 0.8, 0.8), C(2.8, 2.1, 2.6) * turn(0.7, 0.4, 0), TURQUOISE)
	pen.block(V(0.9, 1.2, 0.9), C(4, 2.2, 2.6), LAPIS, STEEL)
	pen.ball(V(2.6, 1.2, 2.6), C(-3.4, 0.8, 1.6), GOLD, CLOTH)
	pen.ball(V(2.4, 1.2, 2.4), C(-4.4, 0.8, -1.2), TERRACOTTA, CLOTH)
	for i = 0, 1 do
		pen.ball(V(2.2, 3, 2.2), C(6 + i * 0.6, 1.4, -2 - i * 2.4), TERRACOTTA)
	end
	local lamp = pen.glow(V(1, 1.4, 1), C(0, 10, 0), SUN)
	Kit.light(lamp, SUN, 30, 2)
	local fire = pen.glow(V(1.6, 0.5, 1.6), C(-2, 0.4, -8.6), SUN)
	DetailKit.flame(fire, CREAM, SUN, 2.4, 14)
	for i = 0, 2 do
		local log = C(-2, 0.4, -8.6) * turn(0, i * 1.05, 0)
		pen.block(V(0.6, 0.6, 3.6), log, WOOD, PLANKS)
	end
end

-- Pit with planks around it, a sarcophagus has just come to light.
local function buildDig(pen: Pen)
	pen.block(V(17, 0.2, 14), C(0, 0.1, 0), CANYON, GRAIN)
	pen.block(V(12, 0.3, 9), C(0, 0.12, 0), NIGHT, GRAIN)
	for _, side in { -1, 1 } do
		pen.block(V(13.6, 1, 0.8), C(0, 0.5, side * 5), WOOD, PLANKS)
		pen.block(V(0.8, 1, 10.6), C(side * 6.6, 0.5, 0), WOOD, PLANKS)
	end
	-- Sarcophagus, head at the left; its lid has slid aside.
	local box = C(0, 1.4, 0.4) * turn(0, 0.12, 0)
	pen.solid(V(10, 2.4, 4.4), box, GOLD, STEEL)
	pen.glow(V(8.6, 0.3, 3.2), box * C(0, 1.2, 0), TURQUOISE)
	local lid = box * C(0.4, 2.1, 1.6) * turn(0.42, 0.1, 0)
	pen.solid(V(10.2, 1, 4.6), lid, LAPIS, STEEL)
	pen.ball(V(3.4, 1.6, 3), lid * C(-3.4, 0.7, 0), GOLD, STEEL)
	for i = 0, 2 do
		local band = lid * C(-0.6 + i * 2, 0.1, 0)
		pen.block(V(0.8, 1.2, 4.8), band, if i == 1 then TURQUOISE else GOLD, STEEL)
	end
	-- Tripod with a pulley, crates, a spade and a heap of sand.
	local top = V(1, 13.4, 0)
	for i = 0, 2 do
		local foot = C(1, 0, 0) * turn(0, i * 2.1 + 0.5, 0) * V(0, 0, -7.4)
		pen.bar(foot, top, 0.6, WOOD, PLANKS)
	end
	pen.wheel(1.1, 0.6, C(1, 12, 0), GOLD, STEEL)
	pen.bar(V(1, 12, 0), V(1, 4.6, 1), 0.25, ROPE, CLOTH)
	pen.solid(V(3, 3, 3), C(-8.4, 1.5, -4.6) * turn(0, 0.4, 0), WOOD, PLANKS)
	pen.block(V(2.2, 2.2, 2.2), C(-8, 4, -4.4) * turn(0, 0.9, 0), WOOD, PLANKS)
	pen.ball(V(8, 4.4, 7), C(8.6, 0.6, 4.6), SAND, GRAIN)
	pen.bar(V(8, 2, 4), V(9.6, 6.6, 3), 0.35, WOOD, PLANKS)
	pen.block(V(1.4, 1.8, 0.3), C(7.8, 1.8, 4.1) * turn(0.2, 0, -0.3), NIGHT, STEEL)
	local light = pen.glow(V(0.4, 0.4, 0.4), box * C(0, 1.8, -1), TURQUOISE)
	Kit.light(light, TURQUOISE, 26, 2)
	DetailKit.sparkle(light, CREAM, GOLD, 0.8, 6, 6, -1, 50)
end

local function buildWell(pen: Pen)
	pen.drum(4, 3, C(0, 1.5, 0), SANDSTONE, STONE).CanCollide = true
	pen.drum(4.4, 0.7, C(0, 3, 0), TERRACOTTA, STONE)
	pen.drum(3.1, 0.3, C(0, 3.3, 0), TURQUOISE, NEON).Transparency = 0.2
	for _, side in { -1, 1 } do
		pen.solid(V(0.9, 7, 0.9), C(side * 3.6, 6, 0), WOOD, PLANKS)
		local roof = C(0, 10.2, side * 1.9) * turn(side * 0.62, 0, 0)
		pen.block(V(10, 0.5, 4.8), roof, if side < 0 then LAPIS else CREAM, CLOTH)
	end
	pen.drum(0.5, 8, C(0, 8, 0) * turn(0, 0, math.pi / 2), WOOD, PLANKS)
	pen.bar(V(0.6, 8, 0), V(0.6, 5, 0), 0.2, ROPE, CLOTH)
	pen.drum(0.9, 1.6, C(0.6, 4.4, 0), GOLD, STEEL)
	for i = 0, 2 do
		local blade = C(-4.6 + i * 0.7, 1.2, -3.2) * turn(0.2, i, 0.2 * i)
		pen.block(V(0.4, 3 + i, 0.6), blade, LEAF, Enum.Material.Grass)
	end
end

-- Rocks that the wind has worn down until they only just keep their balance.
local function buildHoodoo(pen: Pen, height: number, index: number)
	local tints = { CANYON, SANDSTONE, TERRACOTTA, PALE }
	local wide = { 12, 8.6, 6, 7.6 }
	local y = 0
	for i, size in wide do
		local tall = height * (if i == 1 then 0.18 elseif i == 4 then 0.14 else 0.26)
		local shift = C((index + i) % 3 - 1, y + tall / 2, i % 2) * turn(0, i * 0.7 + index, 0)
		pen.solid(V(size, tall + 0.4, size * 0.9), shift, tints[(i + index) % 4 + 1], STONE)
		y += tall
	end
	local cap = C(0.6, y + 2, 0) * turn(0.06, index, 0.1)
	pen.solid(V(13, 4.4, 11), cap, CANYON, STONE)
	pen.block(V(13.3, 1, 11.3), cap * C(0, -0.4, 0), PALE, STONE)
	pen.block(V(5, 3, 5), cap * C(1, 3.4, 0) * turn(0.2, 0.5, 0), TERRACOTTA, STONE)
end

-- The ship that carried the sun, stranded on the dunes. A plank leads up to its deck.
local function buildSunboat(pen: Pen)
	pen.solid(V(27, 6.4, 9), C(0, 3.2, 0), WOOD, PLANKS)
	pen.solid(V(4, 0.6, 13.5), C(-4.6, 3.3, -10.2) * turn(math.rad(-30.7), 0, 0), WOOD, PLANKS)
	for _, side in { -1, 1 } do
		local rise = C(side * 18, 10.4, 0) * turn(0, 0, side * math.rad(37))
		pen.solid(V(13, 1.6, 5), rise, WOOD, PLANKS)
		pen.solid(V(3, 12, 3), C(side * 24, 19, 0), GOLD, STEEL)
	end
	pen.solid(V(10.6, 8, 7.4), C(3, 10.3, 0), PALE, STONE)
	pen.solid(V(1, 15, 1), C(-7.6, 13, 0), WOOD, PLANKS)
	local sun = pen.wheel(3.5, 2.4, C(3, 19, 0), SUN, NEON)
	Kit.light(sun, SUN, 44, 2.4)
	local dust = pen.glow(V(18, 0.2, 2), C(0, 16, 0), SUN)
	dust.Transparency = 1
	DetailKit.sparkle(dust, CREAM, SUN, 0.9, 8, 5, 1, 60)
end

-- Golden cobra, as high as a house, coiled up around its treasure.
local function buildCobra(pen: Pen)
	pen.drum(11, 4.2, C(0, 2.1, 1), LEAF, STONE).CanCollide = true
	pen.drum(8.4, 3.6, C(0.6, 6, 2), LEAF, STONE).CanCollide = true
	pen.solid(V(6, 20, 7), C(0, 17, 4.6), LEAF, STONE)
	pen.solid(V(17, 15, 3), C(0, 20.6, 0.6) * turn(-0.28, 0, 0), GOLD, STEEL)
	pen.solid(V(7.6, 7, 13), C(0, 29.4, -4), LEAF, STONE)
	local eyes = pen.glow(V(7, 1.6, 2), C(0, 31, -5), TURQUOISE)
	Kit.light(eyes, TURQUOISE, 34, 2)
	local hoard = pen.glow(V(22, 0.2, 22), C(0, 1, 0), GOLD)
	hoard.Transparency = 1
	DetailKit.sparkle(hoard, CREAM, GOLD, 0.8, 8, 4, 0, 40)
end

-- A mummy climbs out of its coffin.
local function buildMummy(pen: Pen)
	pen.solid(V(22, 2, 20), C(0, 0.9, 0), TERRACOTTA, STONE)
	pen.solid(V(18, 1.4, 16), C(0, 2.5, 1), PALE, STONE)
	pen.solid(V(14, 27, 6), C(0, 16, 7) * turn(0.12, 0, 0), LAPIS, STEEL)
	pen.solid(V(9, 24, 6), C(0, 15, -1), CREAM, STONE)
	pen.solid(V(11, 4, 9), C(0, 20, -7), CREAM, STONE)
	local lid = C(-11.4, 4.6, -2) * turn(0, 0, math.rad(62)) * turn(0, math.rad(24), 0)
	pen.solid(V(1.5, 18, 8), lid, GOLD, STEEL)
	local glow = pen.glow(V(8, 18, 0.4), C(0, 14, 3), TURQUOISE)
	Kit.light(glow, TURQUOISE, 34, 2.2)
	DetailKit.sparkle(glow, CREAM, TURQUOISE, 1, 9, 6, -1, 50)
end

-- Four kings on their thrones in front of a wall that is cut into the canyon.
local function buildKings(root: Instance)
	local kings = DesertMap.KINGS
	local wall = C(DesertMap.ORIGIN) * turn(0, math.rad(kings.turn), 0) * C(0, 0, -kings.out)
	local frame = wall * turn(0, math.pi, 0)
	local pen = DetailKit.pen(Kit.look(root, "desert_kings", frame), frame)
	local wide = kings.half * 2
	pen.solid(V(wide + 8, 66, 24), C(0, 30, 18), CANYON:Lerp(NIGHT, 0.2), STONE)
	pen.block(V(wide + 14, 5, 28), C(0, 65, 17), PALE, STONE)
	pen.block(V(wide + 9, 1, 26), C(0, 61, 17), TURQUOISE, NEON)
	pen.solid(V(wide + 6, 4, 14), C(0, 2, 2), TERRACOTTA, STONE)
	for i = -4, 4 do
		pen.block(V(5, 4, 5), C(i * 10, 69.4, 8), if i % 2 == 0 then GOLD else SANDSTONE, STONE)
	end
	-- Door in the middle, a sun above it.
	pen.block(V(12, 28, 2), C(0, 18, 5.6), PALE, STONE)
	local door = pen.glow(V(8, 23, 2.4), C(0, 15.5, 5.4), TURQUOISE)
	Kit.light(door, TURQUOISE, 50, 2.4)
	pen.wheel(5, 2, C(0, 45, 5.4), GOLD, NEON)
	pen.wheel(6, 1.4, C(0, 45, 5.6), LAPIS, STEEL)
	for index, x in { -31, -15, 15, 31 } do
		local seat = C(x, 4, 2)
		local broken = index == 3 -- his head has fallen off
		pen.solid(V(12, 15, 9), seat * C(0, 7.5, 2), PALE, STONE)
		pen.block(V(10, 18, 8), seat * C(0, 24, 3), SANDSTONE, STONE)
		pen.block(V(13, 5, 8), seat * C(0, 31, 2.8), PALE, STONE)
		pen.block(V(9, 1.6, 0.8), seat * C(0, 30, -1.4), GOLD, STEEL)
		for _, side in { -1, 1 } do
			pen.block(V(4.4, 14, 5), seat * C(side * 2.8, 7, -5), SANDSTONE, STONE)
			pen.block(V(3.4, 3.4, 12), seat * C(side * 5.4, 17, -1), PALE, STONE)
		end
		if broken then
			local head = C(x - 6, 5, -7) * turn(0.3, 0.6, 0.5)
			pen.block(V(7, 8, 7), head, PALE, STONE)
			pen.block(V(9, 5, 7.6), head * C(0, 2.4, 1), LAPIS, STONE)
		else
			pen.block(V(6.6, 8, 6.6), seat * C(0, 38, 1.6), PALE, STONE)
			pen.block(V(11, 9, 4.4), seat * C(0, 37, 4), LAPIS, STONE)
			pen.block(V(8.4, 3, 7.6), seat * C(0, 42.4, 1.8), GOLD, STEEL)
			pen.block(V(5, 8, 5), seat * C(0, 47, 2.6), TERRACOTTA, STONE)
			pen.glow(V(4.6, 0.9, 0.5), seat * C(0, 38.8, -1.8), TURQUOISE)
			pen.block(V(1.8, 4.4, 1.6), seat * C(0, 32.6, -1.4), GOLD, STEEL)
		end
	end
end

-- Flat mountains and lonely pinnacles far outside.
local function buildHorizon(root: Instance)
	for i = 1, 7 do
		local angle = math.rad(48 + (i - 1) * 44)
		local out = DesertMap.RADIUS + 190 + i % 3 * 50
		local at = turn(0, angle, 0) * C(0, 0, -out) * turn(0, i % 3 * 0.3, 0)
		local wide, tall = 90 + i % 4 * 30, 180 + i * 37 % 80
		local foot = C(DesertMap.ORIGIN) * at
		local group =
			Kit.look(root, "desert_mesa", foot * turn(0, math.pi, 0), V(wide / 120, tall / 200, 1))
		local pen = DetailKit.pen(group, foot)
		pen.block(V(wide + 26, 60, 80), C(0, 0, 0), CANYON:Lerp(NIGHT, 0.25), STONE)
		pen.block(V(wide, tall, 60), C(0, tall / 2, 0), CANYON, STONE)
		pen.block(V(wide + 3, 12, 63), C(0, tall * 0.66, 0), TERRACOTTA:Lerp(SAND, 0.5), STONE)
		if i % 2 == 0 then
			pen.block(V(24, tall * 1.1, 24), C(wide * 0.8, tall * 0.55, 10), TERRACOTTA, STONE)
		end
	end
end

function DesertRelics.build(root: Instance)
	buildKings(root)
	buildHorizon(root)
end

-- Returns whether it knows this kind of thing.
function DesertRelics.thing(
	root: Instance,
	frame: CFrame,
	thing: DesertMap.Thing,
	index: number
): boolean
	-- The parts are only what players bump into, see Kit.look.
	local function pen(tall: number?): Pen
		local scale = V(1, if tall then thing.height / tall else 1, 1)
		return DetailKit.pen(Kit.look(root, `desert_{thing.kind}`, frame, scale), frame)
	end
	if thing.kind == "scarab" then
		buildScarab(pen())
	elseif thing.kind == "hourglass" then
		buildHourglass(pen(38), thing.height)
	elseif thing.kind == "tent" then
		buildTent(pen(), index)
	elseif thing.kind == "dig" then
		buildDig(pen())
	elseif thing.kind == "well" then
		buildWell(pen())
	elseif thing.kind == "hoodoo" then
		buildHoodoo(pen(35), thing.height, index)
	elseif thing.kind == "sunboat" then
		buildSunboat(pen())
	elseif thing.kind == "cobra" then
		buildCobra(pen())
	elseif thing.kind == "mummy" then
		buildMummy(pen())
	else
		return false
	end
	return true
end

return table.freeze(DesertRelics)
