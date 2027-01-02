--!strict
-- What the fire giants have left behind on the magma planet: a titan of basalt that climbs over
-- the rim, his lost hammer, a smelter, an anvil, ore carts, geodes and blades of obsidian; and
-- smaller volcanoes on the horizon. PlanetMap says where the solid ones stand.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DetailKit = require(script.Parent.DetailKit)
local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local MagmaRelics = {}

type Pen = DetailKit.Pen

local LAVA = Color3.fromRGB(255, 118, 30)
local HOT = Color3.fromRGB(255, 190, 70)
local EMBER = Color3.fromRGB(255, 70, 20)
local COAL = Color3.fromRGB(58, 46, 52)
local BASALT = Color3.fromRGB(92, 72, 76)
local STONE = Color3.fromRGB(132, 112, 110)
local IRON = Color3.fromRGB(78, 80, 96)
local BRASS = Color3.fromRGB(214, 150, 66)
local WOOD = Color3.fromRGB(116, 70, 46)
local GLASS = Color3.fromRGB(34, 26, 44)
local PINK = Color3.fromRGB(255, 60, 130)
local BONE = Color3.fromRGB(230, 212, 176)
local ASH = Color3.fromRGB(70, 58, 62)

local ROCK = Enum.Material.Basalt
local BRICK = Enum.Material.Cobblestone
local STEEL = Enum.Material.Metal
local PLANKS = Enum.Material.WoodPlanks
local NEON = Enum.Material.Neon

local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles

-- Stands behind the rim and lifts a ball of magma above his head.
local function buildTitan(parent: Instance)
	local model = Instance.new("Model")
	model.Name = "Titan"
	-- Must be there right after the landing, like the volcano beside him.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local at = PlanetMap.ORIGIN + V(-184, 0, -258)
	local home = PlanetMap.ORIGIN + PlanetMap.LANDING
	local pen = DetailKit.pen(
		Kit.look(model, "magma_titan", CFrame.lookAt(at, V(home.X, at.Y, home.Z))),
		CFrame.lookAt(at, V(home.X, at.Y, home.Z))
	)
	local block, glow, bar = pen.block, pen.glow, pen.bar

	-- Hips, belly, chest and shoulders; cracks of lava run between the plates.
	block(V(56, 50, 40), C(0, 14, 6), COAL, ROCK)
	glow(V(47, 6, 33), C(0, 41, 4), LAVA)
	block(V(50, 18, 34), C(0, 52, 3) * turn(0, 0.05, 0), BASALT, ROCK)
	glow(V(48, 5, 32), C(0, 62, 2), EMBER)
	block(V(70, 30, 40), C(0, 78, 0) * turn(-0.08, 0, 0), BASALT, ROCK)
	for _, side in { -1, 1 } do
		block(V(29, 22, 9), C(side * 17, 82, -20) * turn(-0.12, side * -0.14, 0), STONE, ROCK)
		bar(V(side * 5, 70, -23), V(side * 27, 65, -20), 2.4, LAVA, NEON)
		bar(V(side * 9, 54, -15), V(side * 20, 46, -15), 2.6, LAVA, NEON)
		block(V(32, 26, 36), C(side * 45, 90, 0) * turn(0, 0, side * -0.16), COAL, ROCK)
		glow(V(33, 2.4, 37), C(side * 45, 84, 0) * turn(0, 0, side * -0.16), LAVA)
		for i = -1, 1 do
			local thorn = C(side * 47 + i * 9, 101, i * 6) * turn(0, 0, side * -0.3 - i * 0.12)
			local tall = 21 - math.abs(i) * 6
			pen.wedge(V(9, tall, 11), thorn * C(0, tall / 2, 0) * turn(0, i, 0), BASALT, ROCK)
		end
	end
	-- Heart of the forge.
	local ring = C(0, 78, -24)
	pen.wheel(10, 4, ring, IRON, STEEL)
	pen.wheel(7.6, 5, ring, LAVA, NEON)
	pen.wheel(4, 6, ring, HOT, NEON)

	-- Head: brow, jaw, burning eyes, horns and hair of fire.
	block(V(20, 12, 18), C(0, 98, -2), COAL, ROCK)
	block(V(28, 24, 25), C(0, 113, -6), BASALT, ROCK)
	block(V(31, 6, 10), C(0, 119, -16) * turn(0.2, 0, 0), STONE, ROCK)
	block(V(24, 8, 11), C(0, 102, -16), STONE, ROCK)
	glow(V(15, 3, 2), C(0, 107.6, -19), HOT)
	for _, side in { -1, 1 } do
		glow(V(7, 4, 2), C(side * 7, 114, -18.8) * turn(0, 0, side * 0.24), HOT)
		block(V(3, 5, 3), C(side * 6, 107.5, -20), STONE, ROCK)
		bar(V(side * 13, 120, -4), V(side * 25, 126, -6), 7, STONE, ROCK)
		bar(V(side * 25, 124, -6), V(side * 28, 140, -12), 5, HOT, NEON)
	end
	local crown = glow(V(20, 1.4, 17), C(0, 125.6, -5), LAVA)
	DetailKit.flame(crown, HOT, EMBER, 15, 14)

	-- One hand holds on to the rim.
	bar(V(54, 88, -2), V(74, 72, -20), 21, BASALT, ROCK)
	bar(V(74, 72, -16), V(56, 70, -52), 19, COAL, ROCK)
	bar(V(72, 81, -22), V(57, 80, -50), 3, LAVA, NEON)
	block(V(29, 14, 20), C(52, 70, -58) * turn(0, 0.4, 0), STONE, ROCK)
	for i = 0, 3 do
		local finger = C(42 + i * 7.4, 63, -68 + i * 3) * turn(0.18, 0.4, 0)
		block(V(6, 19, 8), finger, if i % 2 == 0 then BASALT else COAL, ROCK)
	end

	-- The other one carries the magma.
	bar(V(-54, 88, -2), V(-76, 104, -10), 21, BASALT, ROCK)
	bar(V(-75, 99, -10), V(-66, 134, -16), 18, COAL, ROCK)
	bar(V(-77, 106, -20), V(-69, 130, -25), 3, LAVA, NEON)
	local palm = C(-65, 140, -16)
	block(V(28, 8, 26), palm, STONE, ROCK)
	for i = 0, 3 do
		local claw = palm * turn(0, i * math.pi / 2 + 0.6, 0) * C(0, 7, -15) * turn(0.3, 0, 0)
		block(V(7, 18, 6), claw, BASALT, ROCK)
	end
	local core = palm * C(0, 21, 0)
	local ball = pen.ball(V(36, 36, 36), core, LAVA, NEON)
	for i = 1, 6 do
		local crust = core * turn(i * 0.8, i * 2.1, 0) * C(0, 0, -16.6) * turn(0, 0, i)
		block(V(15, 11, 4), crust, COAL, ROCK)
	end
	DetailKit.flame(ball, HOT, EMBER, 20, 16)
	DetailKit.smoke(ball, ASH, COAL, 14, 3, 16, 5)
	Kit.light(ball, LAVA, 60, 5)
	model.Parent = parent
end

-- Furnace with a glowing mouth; liquid metal runs into the moulds in front of it.
local function buildSmelter(pen: Pen)
	local solid, block, glow = pen.solid, pen.block, pen.glow
	solid(V(18, 1.6, 15), C(0, 0.8, 1), STONE, BRICK)
	solid(V(13, 11, 11), C(0, 7, 2.5), BASALT, BRICK)
	solid(V(10, 6, 8.6), C(0, 15.5, 2.8), COAL, BRICK)
	solid(V(5.4, 15, 5.4), C(0, 25, 3), BASALT, BRICK)
	block(V(7, 1.8, 7), C(0, 32.6, 3), STONE, BRICK)
	for i, y in { 5, 12.2, 18 } do
		local size = if i == 3 then V(10.4, 0.8, 9) else V(13.5, 0.9, 11.5)
		block(size, C(0, y, if i == 3 then 2.8 else 2.5), IRON, STEEL)
	end
	-- Mouth with a grate below a brow of stone.
	glow(V(6.4, 6, 0.6), C(0, 5.4, -3.2), HOT)
	block(V(9, 1.8, 2), C(0, 9.4, -3.4), STONE, BRICK)
	for _, side in { -1, 1 } do
		block(V(1.6, 7, 2), C(side * 4, 5, -3.4), STONE, BRICK)
		block(V(0.5, 6, 0.5), C(side * 1.3, 5.4, -3.9), IRON, STEEL)
		glow(V(1.4, 3, 0.4), C(side * 4.9, 13.6 + side, -1.8), LAVA)
	end
	-- Channel and moulds.
	block(V(3, 1, 6), C(0, 2, -6), COAL, ROCK)
	glow(V(1.8, 0.4, 6.2), C(0, 2.5, -6), LAVA)
	for i = -1, 1 do
		solid(V(4, 1.2, 2.2), C(i * 4.6, 0.6, -9.4), IRON, STEEL)
		glow(V(3.2, 0.3, 1.4), C(i * 4.6, 1.3, -9.4), if i == 0 then HOT else LAVA)
	end
	-- Bellows and a wheel on the side.
	pen.wheel(3.4, 0.8, C(7.2, 6.5, 2.5) * turn(0, math.pi / 2, 0), BRASS, STEEL)
	pen.wheel(1.2, 1.4, C(7.2, 6.5, 2.5) * turn(0, math.pi / 2, 0), IRON, STEEL)
	pen.wedge(V(4, 4, 6), C(-8.6, 3.4, 2), WOOD, PLANKS)
	local mouth = glow(V(4, 0.3, 4), C(0, 33.5, 3), LAVA)
	DetailKit.smoke(mouth, ASH, COAL, 4, 5, 10, 5)
	local light = glow(V(0.4, 0.4, 0.4), C(0, 6, -5), HOT)
	Kit.light(light, LAVA, 34, 2)
end

-- Anvil as large as a table, a sword still glows on it.
local function buildAnvil(pen: Pen)
	pen.solid(V(8, 2.4, 6), C(0, 1.2, 0), STONE, BRICK)
	pen.solid(V(6, 1.4, 4.4), C(0, 3.1, 0), IRON, STEEL)
	pen.solid(V(3.4, 2, 3), C(0, 4.6, 0), COAL, STEEL)
	pen.solid(V(8, 2.2, 4.4), C(0.6, 6.6, 0), IRON, STEEL)
	pen.wedge(V(4, 1.8, 4), C(-5.2, 6.8, 0) * turn(0, -math.pi / 2, 0), IRON, STEEL)
	pen.block(V(8.2, 0.4, 4.6), C(0.6, 7.2, 0), BRASS, STEEL)
	local blade = pen.glow(V(11, 0.4, 1.5), C(-1, 8, 0) * turn(0, 0.2, 0), LAVA)
	pen.glow(V(11.2, 0.5, 0.4), C(-1, 8.05, 0) * turn(0, 0.2, 0), HOT)
	pen.block(V(0.8, 0.8, 3.6), C(4.6, 8, -1.2) * turn(0, 0.2, 0), BRASS, STEEL)
	pen.block(V(3, 0.7, 0.8), C(6.4, 8, -1.5) * turn(0, 0.2, 0), WOOD, PLANKS)
	-- Barrel of water with tongs in it.
	pen.drum(1.7, 3.6, C(1.6, 1.8, -4.4), WOOD, PLANKS)
	pen.drum(1.8, 0.4, C(1.6, 2.8, -4.4), IRON, STEEL)
	pen.bar(V(1.2, 3, -4.4), V(0.4, 6.4, -5), 0.35, IRON, STEEL)
	DetailKit.sparkle(blade, HOT, EMBER, 0.6, 7, 9, 14, 60)
end

-- The titan's hammer has fallen from the sky and cracked the ground.
local function buildHammer(pen: Pen)
	local head = C(0, 5, 0) * turn(0.32, 0, 0.42)
	pen.solid(V(21, 12, 12), head, IRON, STEEL)
	for _, side in { -1, 1 } do
		pen.solid(V(4, 14, 14), head * C(side * 9.6, 0, 0), COAL, ROCK)
		pen.glow(V(0.8, 12.4, 12.4), head * C(side * 6.6, 0, 0), LAVA)
		pen.glow(V(0.8, 6, 0.6), head * C(side * 2.4, 0, -6.1) * turn(0, 0, side * 0.6), HOT)
	end
	pen.glow(V(0.8, 6, 0.6), head * C(0, 1.4, -6.1), HOT)
	pen.solid(V(4, 30, 4), head * C(0, 19, 0), WOOD, PLANKS)
	for i = 0, 2 do
		pen.block(V(4.7, 1.4, 4.7), head * C(0, 11 + i * 8, 0), BRASS, STEEL)
	end
	pen.block(V(6, 4, 6), head * C(0, 35, 0), IRON, STEEL)
	pen.glow(V(6.3, 1, 6.3), head * C(0, 35, 0), LAVA)
	for i = 1, 7 do
		local out = turn(0, i * 0.9, 0) * C(0, 0.08, -11 - i % 3)
		pen.glow(V(1.4 - i % 2 * 0.5, 0.16, 11), out, if i % 2 == 0 then LAVA else EMBER)
	end
	for i = 1, 4 do
		local slab = turn(0, i * 1.6, 0) * C(0, 0.8, -9) * turn(0.5, i, 0)
		pen.block(V(6, 2, 4), slab, BASALT, ROCK)
	end
end

-- Split boulder, layers of glowing agate and crystals inside.
local function buildGeode(pen: Pen, index: number)
	local lean = C(0, 5.4, 0) * turn(-0.3, 0, 0.1)
	pen.solid(V(11, 11, 7), lean * C(0, 0, 4) * turn(0, 0, 0.3), COAL, ROCK)
	pen.wheel(7.6, 6, lean * C(0, 0, 2.6), BASALT, ROCK)
	pen.wheel(5, 3, lean * C(0, 0, 8.6), COAL, ROCK)
	local inner = if index % 2 == 0 then PINK else HOT
	local layers = { STONE, LAVA, COAL, inner }
	for i, tint in layers do
		local radius = 8.1 - i * 1.3
		local material = if i % 2 == 0 then NEON else ROCK
		pen.wheel(radius, 1 + i * 0.3, lean * C(0, 0, -0.6), tint, material)
	end
	for i = 1, 5 do
		local shard = lean
			* turn(0, 0, i * 1.26)
			* C(0, 1.5, -2)
			* turn(-math.pi / 2 + 0.4, 0, 0)
			* C(0, 0.6, 0)
		local tall = 3 + i % 3 * 0.9
		pen.block(V(1.1, tall, 1.1), shard, inner, Enum.Material.Glass).Transparency = 0.15
	end
	-- The other half lies in front of it.
	pen.block(V(6, 3, 5), C(5, 1, -5) * turn(0.2, 0.6, 0.2), COAL, ROCK)
	pen.wheel(1.9, 0.6, C(5, 2.8, -5) * turn(math.pi / 2, 0, 0.2), inner, NEON)
end

-- Blades of black volcanic glass with burning edges.
local function buildObsidian(pen: Pen)
	pen.drum(9, 0.5, C(0, 0.2, 0), COAL, ROCK)
	for i = 1, 5 do
		local reach = if i == 5 then 0 else 5.2
		local tall = if i == 5 then 25 else 10 + i * 2.2
		local at = turn(0, i * math.pi / 2 + 0.4, 0) * C(0, 0, -reach) * turn(-0.05 * reach, 0.5, 0)
		local blade = pen.wedge(V(2.6, tall, 6), at * C(0, tall / 2 - 1, 0), GLASS)
		blade.CanCollide = true
		blade.Reflectance = 0.2
		-- Along the slope of the blade.
		local edge = at * C(0, tall / 2 - 1, 0) * turn(math.atan2(6, tall), 0, 0)
		local long = math.sqrt(tall * tall + 36)
		pen.glow(V(0.7, long, 0.7), edge, if i % 2 == 0 then EMBER else LAVA)
	end
end

-- Mine cart full of glowing ore on a piece of its old track.
local function buildCart(pen: Pen)
	for i = -2, 2 do
		pen.block(V(6, 0.4, 1.2), C(0, 0.2, i * 3), WOOD, PLANKS)
	end
	for _, side in { -1, 1 } do
		pen.block(V(0.5, 0.6, 15), C(side * 2.2, 0.6, 0), IRON, STEEL)
		for _, z in { -2, 2 } do
			local wheel = C(side * 2.2, 1.6, z) * turn(0, math.pi / 2, 0)
			pen.wheel(1.1, 0.7, wheel, COAL, STEEL)
		end
	end
	pen.solid(V(4.6, 3, 7), C(0, 3.6, 0), IRON, STEEL)
	pen.block(V(5.4, 0.7, 7.8), C(0, 5.2, 0), BRASS, STEEL)
	pen.block(V(4.8, 3.1, 0.6), C(0, 3.6, -2), BRASS, STEEL)
	pen.block(V(4.8, 3.1, 0.6), C(0, 3.6, 2), BRASS, STEEL)
	for i = 1, 5 do
		local at = C(i % 2 * 2 - 1, 5.6 + i % 3 * 0.4, i * 1.2 - 3.6) * turn(i, i * 0.7, 0)
		if i % 2 == 0 then
			pen.block(V(1.9, 1.9, 1.9), at, COAL, ROCK)
		else
			pen.glow(V(1.7, 1.7, 1.7), at, if i == 3 then HOT else LAVA)
		end
	end
end

-- Skull of a dragon as large as a house; embers still rise from its jaws.
local function buildSkull(pen: Pen)
	pen.solid(V(17, 17, 17), C(0, 8.5, 7), BONE)
	pen.solid(V(11, 8, 16), C(0, 10.4, -8), BONE)
	pen.solid(V(11, 3, 17), C(0, 1.4, -6), BONE)
	for _, side in { -1, 1 } do
		pen.bar(V(side * 8, 17, 9), V(side * 14, 25, 23), 3, COAL, ROCK)
	end
	local throat = pen.glow(V(6, 0.6, 12), C(0, 3.4, -5), LAVA)
	DetailKit.sparkle(throat, HOT, EMBER, 0.8, 10, 8, 2, 30)
	Kit.light(throat, LAVA, 34, 2.4)
end

-- Throne of their king, with two bowls of fire.
local function buildThrone(pen: Pen)
	pen.solid(V(26, 2, 22), C(0, 0.8, 0), COAL, ROCK)
	pen.solid(V(20, 2, 17), C(0, 2.6, 1.4), BASALT, ROCK)
	pen.solid(V(14, 7, 11), C(0, 7, 2), STONE, ROCK)
	pen.solid(V(15, 24, 4), C(0, 19, 8), BASALT, ROCK)
	for _, side in { -1, 1 } do
		pen.solid(V(3.6, 10, 11), C(side * 8.4, 8, 1.6), COAL, ROCK)
		pen.solid(V(4, 14, 4), C(side * 11.6, 8, 8), COAL, ROCK)
		local bowl = pen.glow(V(4, 1, 4), C(side * 11.6, 16, 8), LAVA)
		DetailKit.flame(bowl, HOT, EMBER, 5, 8)
		Kit.light(bowl, LAVA, 30, 2)
	end
end

-- Smoking cones far outside, so that the world does not end behind the rocks.
local function buildHorizon(root: Instance)
	local cones = {
		{ x = 360, z = -330, wide = 300, tall = 230 },
		{ x = -500, z = -60, wide = 330, tall = 240 },
		{ x = 500, z = 40, wide = 290, tall = 215 },
	}
	for i, cone in cones do
		local foot = C(PlanetMap.ORIGIN + V(cone.x, -30, cone.z)) * turn(0, i * 2, 0)
		local size = V(cone.wide / 300, cone.tall / 230, cone.wide / 300)
		local pen = DetailKit.pen(Kit.look(root, "magma_mountain", foot, size), foot)
		local cut = 0.84 -- above this share it glows
		pen.spike(cone.wide, cone.tall, turn(0, i, 0), COAL:Lerp(BASALT, i * 0.25), ROCK)
		local rim = C(0, cone.tall * cut, 0) * turn(0, i, 0)
		local wide = cone.wide * (1 - cut) + 6
		pen.spike(wide, cone.tall * (1 - cut) + 4, rim, LAVA, NEON)
		local belt = pen.block(V(wide + 4, 7, wide + 4), rim, COAL, ROCK)
		DetailKit.smoke(belt, Color3.fromRGB(150, 62, 38), ASH, 26, 2, 24, 8)
	end
end

function MagmaRelics.build(root: Instance)
	buildTitan(root)
	buildHorizon(root)
	for index, relic in PlanetMap.RELICS do
		local at = C(PlanetMap.ORIGIN + relic.at) * turn(0, math.rad(relic.turn), 0)
		local pen = DetailKit.pen(Kit.look(root, `magma_{relic.kind}`, at), at)
		if relic.kind == "smelter" then
			buildSmelter(pen)
		elseif relic.kind == "anvil" then
			buildAnvil(pen)
		elseif relic.kind == "hammer" then
			buildHammer(pen)
		elseif relic.kind == "geode" then
			buildGeode(pen, index)
		elseif relic.kind == "obsidian" then
			buildObsidian(pen)
		elseif relic.kind == "dragonskull" then
			buildSkull(pen)
		elseif relic.kind == "throne" then
			buildThrone(pen)
		else
			buildCart(pen)
		end
	end
end

-- Gems in both sides of a bridge.
function MagmaRelics.gems(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(root, frame)
	for _, side in { -1, 1 } do
		local x = side * (PlanetMap.BRIDGE_HALF_WIDTH + 0.3)
		local gem = C(x, PlanetMap.BRIDGE_HEIGHT + 0.4, 0) * turn(math.pi / 4, 0, 0)
		pen.glow(V(0.8, 1.9, 1.9), gem, HOT)
	end
end

return table.freeze(MagmaRelics)
