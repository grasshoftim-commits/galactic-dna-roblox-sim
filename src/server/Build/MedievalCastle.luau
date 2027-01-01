--!strict
-- The castle at the far end of the medieval planet: a wall with towers and a gate, and behind it a
-- keep on a rock whose towers rise higher than everything else. Archers stand on the walls.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local MedievalMap = require(ReplicatedStorage.Shared.Util.MedievalMap)
local MedievalShapes = require(script.Parent.MedievalShapes)

local MedievalCastle = {}

local STONE, STONE_DARK = MedievalShapes.STONE, MedievalShapes.STONE_DARK
local STONE_PALE, WOOD = MedievalShapes.STONE_PALE, MedievalShapes.WOOD
local RED, BLUE, GOLD = MedievalShapes.RED, MedievalShapes.BLUE, MedievalShapes.GOLD
local WARM, IRON = MedievalShapes.WARM, MedievalShapes.IRON
local ROYAL = Color3.fromRGB(92, 50, 190)
local ROCK = Color3.fromRGB(112, 110, 120)

local COBBLE = Enum.Material.Cobblestone
local ROUGH = Enum.Material.Slate
local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost = MedievalShapes.ghost

local function buildWalls(root: Instance)
	local origin, wall, towers = MedievalMap.ORIGIN, MedievalMap.WALL, MedievalMap.TOWERS
	for i, tower in towers do
		local foot = origin + MedievalMap.castleSpot(tower.angle, wall.radius, 0)
		local flat = math.abs(tower.angle) < 60 -- archers stand on these
		local look = math.pi + math.rad(tower.angle)
		local roof = if flat then nil else BLUE
		local parts = MedievalShapes.tower(root, foot, wall.tower, tower.height, look, roof)
		if flat then
			local front = CFrame.new(foot) * CFrame.Angles(0, look, 0)
			local cloth = front * CFrame.new(0, tower.height * 0.72, -wall.tower - 1)
			MedievalShapes.banner(parts, cloth, 9, 26, if i % 2 == 0 then RED else BLUE)
			local pole = front * CFrame.new(0, tower.height, wall.tower - 4)
			MedievalShapes.flag(root, pole, 26, if i % 2 == 0 then RED else BLUE)
		end
		local after = towers[i + 1]
		if after and tower.angle ~= -after.angle then
			-- From right to left, so that the battlements look outwards.
			local a = origin + MedievalMap.castleSpot(after.angle, wall.radius, 0)
			MedievalShapes.wall(root, a, foot, wall.height, wall.thick, { RED, BLUE })
		end
	end
end

local function buildGate(root: Instance)
	local wall = MedievalMap.WALL
	local out = wall.radius * math.cos(math.rad(16))
	local frame = CFrame.new(MedievalMap.ORIGIN + MedievalMap.castleSpot(0, out, 0))
		* CFrame.Angles(0, math.pi, 0)
	root = Kit.look(root, "medieval_castlegate", frame)
	local high = wall.height + 14
	local half, open = 21, 11 -- of the whole gate house, and of its passage
	for _, side in { -1, 1 } do
		local pier = frame * CFrame.new(side * (half + open) / 2, high / 2, 0)
		part(root, V(half - open, high, 20), pier, STONE, COBBLE)
		MedievalShapes.torch(root, frame * CFrame.new(side * 15, 14, -11.4), 0, true)
		local chain = frame * V(side * 10, 31, -10)
		ghost(Kit.beam(root, chain, frame * V(side * 10, 1, -33), 0.8, IRON, METAL))
	end
	part(
		root,
		V(open * 2, high - 28, 20),
		frame * CFrame.new(0, 28 + (high - 28) / 2, 0),
		STONE,
		COBBLE
	)
	for i = 0, 6 do
		-- Rounded top of the passage.
		local angle = i / 6 * math.pi
		local at = frame * CFrame.new(-math.cos(angle) * 11.5, 20 + math.sin(angle) * 10, -10.3)
		trim(root, V(5, 5, 1.4), at * CFrame.Angles(0, 0, -angle), STONE_PALE, COBBLE)
	end
	part(root, V(half * 2 + 3, 3, 23), frame * CFrame.new(0, high - 1.6, 0), STONE_PALE, COBBLE)
	for i = -2, 2 do
		local tooth = frame * CFrame.new(i * 9, high + 1.6, -10.4)
		part(root, V(4.6, 3.6, 2), tooth, STONE_PALE, COBBLE)
	end
	-- Half open portcullis over the light from the yard.
	trim(root, V(open * 2, 28, 1), frame * CFrame.new(0, 14, 8), Color3.fromRGB(44, 34, 40))
	trim(root, V(open * 1.5, 18, 0.6), frame * CFrame.new(0, 9, 7.2), WARM, NEON)
	for i = -3, 3 do
		trim(root, V(1, 16, 1), frame * CFrame.new(i * 3, 21, -7), IRON, METAL)
	end
	for i = 0, 2 do
		trim(root, V(open * 2, 1, 1), frame * CFrame.new(0, 15 + i * 5, -7), IRON, METAL)
	end
	-- Coat of arms.
	local shield = frame * CFrame.new(0, 41, -10.6)
	part(root, V(13, 13, 1.6), shield, GOLD, METAL)
	trim(root, V(11, 11, 1.8), shield * CFrame.new(0, 0, -0.2), ROYAL)
	trim(root, V(2.4, 9, 2), shield * CFrame.new(0, 0, -0.4), GOLD, METAL)
	trim(root, V(8, 2.4, 2), shield * CFrame.new(0, 1, -0.4), GOLD, METAL)
	-- The drawbridge is down.
	local bridge = frame * CFrame.new(0, 0.2, -22)
	trim(root, V(20, 0.7, 24), bridge, WOOD, Enum.Material.WoodPlanks)
	for i = -2, 2 do
		trim(root, V(20.4, 0.4, 0.9), bridge * CFrame.new(0, 0.4, i * 4.6), IRON, METAL)
	end
end

local function buildMoat(root: Instance)
	local origin, castle = MedievalMap.ORIGIN, MedievalMap.CASTLE
	for i = -5, 5 do
		local angle = math.rad(i * 9.5)
		local out = V(math.sin(angle), 0, math.cos(angle)) * (castle.radius + 4)
		local at = CFrame.new(origin + castle.at + out) * CFrame.Angles(0, angle, 0)
		if out.Z > 58 then -- the rest would lie in the rim
			ghost(part(root, V(26, 0.2, 13), at * CFrame.new(0, -0.02, 0), STONE_DARK, COBBLE))
			local water = Color3.fromRGB(38, 116, 200)
			ghost(
				part(root, V(26, 0.2, 10), at * CFrame.new(0, 0.05, 0), water, Enum.Material.Glass)
			)
		end
	end
end

local function buildKeep(root: Instance)
	local centre = MedievalMap.ORIGIN + MedievalMap.CASTLE.at
	local look = CFrame.new(centre) * CFrame.Angles(0, math.pi, 0)
	local keep = Kit.look(root, "medieval_keep", look)
	-- The rock.
	for i = 0, 3 do
		local rock = look * CFrame.Angles(0, i * 0.4, 0) * CFrame.new(0, 12 + i * 9, 0)
		local size = 150 - i * 20
		part(keep, V(size, 24 - i * 2, size), rock, ROCK:Lerp(STONE, i * 0.2), ROUGH)
	end
	local base = 48
	local body = look * CFrame.new(0, base, 0)
	part(keep, V(72, 92, 64), body * CFrame.new(0, 46, 0), STONE, COBBLE)
	part(keep, V(77, 8, 69), body * CFrame.new(0, 90, 0), STONE_PALE, COBBLE)
	trim(keep, V(74, 3, 66), body * CFrame.new(0, 40, 0), STONE_DARK, COBBLE)
	for i = -4, 4 do
		if i ~= 0 then
			local tooth = body * CFrame.new(i * 8.4, 97, -33)
			part(keep, V(5, 6, 3), tooth, STONE_PALE, COBBLE)
		end
	end
	-- Rows of bright windows and a large round one.
	for row = 0, 1 do
		for i = -2, 2 do
			if row == 0 or i ~= 0 then
				local window = body * CFrame.new(i * 13, 22 + row * 34, -32.3)
				trim(keep, V(4.4, 13, 1.2), window, WARM, NEON)
			end
		end
	end
	local rose = body * CFrame.new(0, 63, -32.4) * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.tube(keep, 1.2, 10.5, rose, STONE_PALE, COBBLE))
	ghost(Kit.tube(keep, 1.8, 8.8, rose, Color3.fromRGB(255, 90, 160), NEON))
	for i = 0, 3 do
		local bar = body * CFrame.new(0, 63, -33.5) * CFrame.Angles(0, 0, i * math.pi / 4)
		trim(keep, V(1.1, 17.6, 0.6), bar, STONE_PALE)
	end

	-- Towers around it, higher and higher towards the middle.
	local corners: { { x: number, z: number, radius: number, high: number, roof: Color3 } } = {
		{ x = -38, z = -32, radius = 11, high = 118, roof = BLUE },
		{ x = 38, z = -32, radius = 11, high = 118, roof = BLUE },
		{ x = -40, z = 32, radius = 12, high = 142, roof = RED },
		{ x = 40, z = 32, radius = 12, high = 142, roof = RED },
		{ x = -76, z = -6, radius = 13, high = 86, roof = ROYAL },
		{ x = 76, z = -6, radius = 13, high = 86, roof = ROYAL },
	}
	for _, tower in corners do
		local low = if math.abs(tower.x) > 60 then 0 else base - 6
		local foot = look * V(tower.x, low, tower.z)
		local high = tower.high + (if low == 0 then 42 else 0)
		MedievalShapes.tower(root, foot, tower.radius, high, math.pi, tower.roof)
	end
	local main = look * V(0, base + 86, 6)
	MedievalShapes.tower(keep, main, 20, 74, math.pi, ROYAL, true)
	local tip = look * CFrame.new(0, base + 86 + 74 + 8 + 54, 6)
	MedievalShapes.flag(root, tip, 34, RED)
	for _, side in { -1, 1 } do
		local cloth = body * CFrame.new(side * 26, 62, -33)
		MedievalShapes.banner(keep, cloth, 10, 44, if side < 0 then RED else BLUE)
	end
	local lamp = trim(root, Vector3.one, body * CFrame.new(0, 60, -44), WARM)
	lamp.Transparency = 1
	Kit.light(lamp, WARM, 60, 2)
	disc(root, 118, 3, centre - V(0, 1.4, 0), STONE_DARK, COBBLE)
end

function MedievalCastle.build(root: Instance)
	buildMoat(root)
	buildKeep(root)
	buildWalls(root)
	buildGate(root)
	for index, archer in MedievalMap.ARCHERS do
		local frame = CFrame.new(MedievalMap.ORIGIN + archer.foot)
			* CFrame.Angles(0, math.rad(archer.turn), 0)
		MedievalShapes.archer(root, frame, index)
	end
end

return MedievalCastle
