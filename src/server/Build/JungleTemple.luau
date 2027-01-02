--!strict
-- The temple at the far end of the jungle planet: overgrown steps that grow out of the rim, and on
-- top a giant stone monkey. A waterfall runs out of its mouth, down the stairs and into a pond.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JungleMap = require(ReplicatedStorage.Shared.Util.JungleMap)
local JungleShapes = require(script.Parent.JungleShapes)
local Kit = require(script.Parent.Kit)
local WildShapes = require(script.Parent.WildShapes)

local JungleTemple = {}

local V = Vector3.new
local STONE, DARK, PALE = JungleShapes.STONE, JungleShapes.STONE_DARK, JungleShapes.STONE_PALE
local MOSS, LEAF, LIME = JungleShapes.MOSS, JungleShapes.LEAF, JungleShapes.LIME
local GLOW, CYAN, GOLD = JungleShapes.GLOW, JungleShapes.CYAN, JungleShapes.GOLD
local PINK, ORANGE = JungleShapes.PINK, JungleShapes.ORANGE
local CLAY = Color3.fromRGB(190, 108, 64)
local HOLE = Color3.fromRGB(26, 24, 36)
local FOAM = Color3.fromRGB(226, 250, 255)

local COBBLE, GRASS = Enum.Material.Cobblestone, Enum.Material.LeafyGrass
local SLATE, NEON, STEEL = Enum.Material.Slate, Enum.Material.Neon, Enum.Material.Metal

local part, ghost = Kit.part, WildShapes.ghost

-- The temple was drawn on a planet with a landmark at -388; it moves with the edge.
local HOME = JungleMap.ORIGIN + JungleMap.LANDMARK.at + V(0, 0, 388)
local STEPS = 6
local STEP_HEIGHT = 20
local FRONT, DEPTH = -266, 13 -- front of the lowest step, and how far each one steps back
local TOP = STEPS * STEP_HEIGHT

local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(HOME + V(x, y, z))
end

-- The things look along -Z, the temple looks to the rockets.
local BACK = CFrame.Angles(0, math.pi, 0)

local function buildSteps(root: Instance, rng: Random)
	for i = 0, STEPS - 1 do
		local front = FRONT - i * DEPTH
		local width, depth = 236 - i * 28, 200 - i * 24
		local y = i * STEP_HEIGHT
		local tint = if i % 3 == 0 then DARK elseif i % 3 == 1 then STONE else CLAY:Lerp(STONE, 0.45)
		local size = V(width, STEP_HEIGHT + 2, depth)
		part(root, size, at(0, y + STEP_HEIGHT / 2 - 1, front - depth / 2), tint, COBBLE)
		local lip = V(width + 5, 3, depth + 5)
		part(root, lip, at(0, y + STEP_HEIGHT - 1.5, front - depth / 2), PALE, COBBLE)
		for _, side in { -1, 1 } do
			-- Green carpets hang over the edge, signs glow below it.
			local carpet = V(width * rng:NextNumber(0.13, 0.2), 0, 0)
			local x = side * width * rng:NextNumber(0.32, 0.38)
			local long = rng:NextNumber(8, 15)
			local cloth = at(x, y + STEP_HEIGHT + 0.6 - long / 2, front + 2.8)
			ghost(part(root, V(carpet.X, long, 1.4), cloth, MOSS, GRASS))
			local bed = at(x, y + STEP_HEIGHT + 0.5, front - DEPTH / 2 + 2)
			ghost(part(root, V(carpet.X + 6, 2, DEPTH + 3), bed, LEAF, GRASS))
			local sign = at(side * width * 0.24, y + STEP_HEIGHT * 0.44, front + 0.2)
			ghost(part(root, V(3, 3, 0.9), sign * CFrame.Angles(0, 0, math.pi / 4), GLOW, NEON))
			-- Corner towers.
			if i % 2 == 0 then
				local corner = at(side * (width / 2 - 5), y + STEP_HEIGHT, front - 5)
				part(root, V(13, 16, 13), corner * CFrame.new(0, 6, 0), STONE, COBBLE)
				part(root, V(16, 3, 16), corner * CFrame.new(0, 14, 0), PALE, COBBLE)
				WildShapes.spike(root, corner * CFrame.new(0, 15.5, 0), 13, 11, CLAY, SLATE)
			else
				local bush = HOME + V(side * (width / 2 - 8), y + STEP_HEIGHT + 3, front - 6)
				JungleShapes.pad(root, bush, 10, 2, LEAF, if i == 1 then PINK else LIME)
			end
		end
	end
end

-- `stone` holds the simple parts, `root` what runs over them.
local function buildStairs(root: Instance, stone: Instance)
	local count = 15
	local run = (STEPS - 1) * DEPTH + 7
	for i = 1, count do
		local y = i * TOP / count
		local z = FRONT + 9 - (i - 1) / (count - 1) * run
		local tint = if i % 2 == 0 then PALE else STONE
		part(
			stone,
			V(66, TOP / count + 1.4, 9),
			at(0, y - TOP / count / 2 - 0.7, z - 4.5),
			tint,
			COBBLE
		)
	end
	-- Walls beside the stairs, with lights in them.
	local low, high = V(0, 2, FRONT + 9), V(0, TOP + 2, FRONT + 9 - run)
	for _, side in { -1, 1 } do
		local x = HOME + V(side * 36, 0, 0)
		Kit.beam(stone, x + low, x + high, 7, DARK, COBBLE)
		local inner = HOME + V(side * 36, 4, 0.5)
		ghost(Kit.beam(stone, inner + low, inner + high, 1.4, GLOW, NEON))
	end
	-- The water runs over the stairs.
	local spring = HOME + V(0, 3, 1.5)
	local water = ghost(Kit.beam(root, spring + low, spring + high, 2, CYAN, Enum.Material.Glass))
	water.Size = V(28, 2, water.Size.Z)
	water.Transparency = 0.15
	water.Reflectance = 0.1
	for i, x in { -9, -2, 6, 11 } do
		local lift = V(x, 0.9, 0.7)
		local stream = ghost(Kit.beam(root, spring + low + lift, spring + high + lift, 0.8, FOAM))
		stream.Size = V(if i % 2 == 0 then 3 else 1.8, 0.8, stream.Size.Z)
		stream.Transparency = 0.2
	end
	local foam = ghost(part(root, V(34, 3, 7), at(0, 0.6, FRONT + 13), FOAM, Enum.Material.Snow))
	foam.Transparency = 0.15
	Kit.emitter(foam, {
		Name = "Mist",
		Texture = Kit.SMOKE,
		Rate = 14,
		Lifetime = NumberRange.new(2, 4),
		Speed = NumberRange.new(3, 8),
		SpreadAngle = Vector2.new(50, 50),
		LightInfluence = 0.6,
		Transparency = NumberSequence.new(0.7, 1),
		Size = NumberSequence.new(8, 18),
		Color = ColorSequence.new(FOAM),
	})
end

-- The head; it looks to the landing zone, so the frame is turned by half a circle.
local function buildHead(parent: Instance)
	local look = at(0, TOP, -372) * BACK
	local root = Kit.look(parent, "jungle_idol", look)
	local function block(size: Vector3, place: CFrame, tint: Color3, material: Enum.Material?): Part
		return part(root, size, look * place, tint, material or SLATE)
	end
	local face = -26 -- front of the skull
	block(V(84, 74, 52), CFrame.new(0, 40, 0), STONE)
	block(V(62, 16, 46), CFrame.new(0, 82, 2), DARK)
	block(V(92, 20, 40), CFrame.new(0, 6, 4), DARK, COBBLE)
	-- Heart-shaped face with deep eyes.
	for _, side in { -1, 1 } do
		block(V(31, 32, 5), CFrame.new(side * 17, 48, face - 1), PALE)
		ghost(block(V(19, 16, 2), CFrame.new(side * 17, 48, face - 4), HOLE))
		local eye = ghost(block(V(11, 11, 2), CFrame.new(side * 16, 47.4, face - 5), GLOW, NEON))
		ghost(block(V(4, 8, 1), CFrame.new(side * 15, 47.4, face - 6.3), HOLE))
		Kit.light(eye, GLOW, 60, 3)
		local brow = CFrame.new(side * 18, 61, face - 5) * CFrame.Angles(0, 0, side * -0.2)
		block(V(36, 9, 12), brow, DARK)
		-- Ears like wheels.
		local ear = CFrame.new(side * 49, 42, 2)
		local turned = CFrame.Angles(0, math.pi / 2, 0)
		Kit.tube(root, 12, 18, look * ear * turned, STONE, SLATE)
		ghost(Kit.tube(root, 12.8, 11.5, look * ear * turned, CLAY, SLATE))
		ghost(block(V(5, 16, 5), ear * CFrame.new(side * 3, -24, -2), GOLD, STEEL))
		-- Cheeks hold the lower jaw.
		block(V(9, 24, 22), CFrame.new(side * 29, 18, face - 9), STONE)
	end
	-- Muzzle; the mouth stands open and lets the water out.
	block(V(60, 17, 26), CFrame.new(0, 29, face - 12), PALE)
	block(V(14, 10, 6), CFrame.new(0, 40, face - 13), DARK)
	for _, side in { -1, 1 } do
		ghost(block(V(6, 4, 1), CFrame.new(side * 7, 31, face - 25.2), HOLE))
		local tooth = look * CFrame.new(side * 19, 21, face - 21) * CFrame.Angles(math.pi, 0, 0)
		WildShapes.spike(root, tooth, 8, 13, Color3.fromRGB(250, 244, 220), Enum.Material.Limestone)
	end
	block(V(50, 14, 4), CFrame.new(0, 14, face - 2), HOLE)
	block(V(58, 8, 25), CFrame.new(0, 4, face - 12), PALE)
	local fall = ghost(block(V(28, 6, 34), CFrame.new(0, 8, face - 14), CYAN, Enum.Material.Glass))
	fall.Transparency = 0.15
	fall:SetAttribute("Keep", true)
	for i = -1, 1 do
		local stream = block(V(3, 0.8, 34), CFrame.new(i * 8, 11.3, face - 14.4), FOAM)
		ghost(stream):SetAttribute("Keep", true)
	end
	-- Crown of golden feathers.
	block(V(88, 9, 56), CFrame.new(0, 74, 0), GOLD, STEEL)
	ghost(
		block(
			V(12, 12, 4),
			CFrame.new(0, 75, face - 3) * CFrame.Angles(0, 0, math.pi / 4),
			CYAN,
			NEON
		)
	)
	for i = -3, 3 do
		local long = 44 - math.abs(i) * 6
		local feather = CFrame.new(i * 11, 78, face + 4)
			* CFrame.Angles(0, 0, -i * 0.15)
			* CFrame.new(0, long / 2, 0)
		local tint = if i % 2 == 0 then ORANGE else Color3.fromRGB(30, 150, 140)
		ghost(block(V(9, long, 3), feather, tint, Enum.Material.SmoothPlastic))
		ghost(block(V(5, 8, 4), feather * CFrame.new(0, long / 2 - 5, 0), GLOW, NEON))
	end
	-- Overgrown.
	ghost(block(V(40, 4, 40), CFrame.new(-20, 91, 4), LEAF, GRASS))
	ghost(block(V(10, 30, 3), CFrame.new(-37, 64, face - 2), MOSS, GRASS))
	ghost(block(V(7, 40, 3), CFrame.new(38, 40, face - 2), MOSS, GRASS))
	for i, x in { -44, 43 } do
		local top = look * V(x, 70, face - 2)
		JungleShapes.vine(root, top, 34 + i * 8, LEAF, PINK)
	end
end

-- Smaller temples and giant trees left and right close the gap to the rim.
local function buildFlanks(root: Instance)
	for _, side in { -1, 1 } do
		local middle = V(side * 142, 0, -332)
		local foot = CFrame.new(HOME + middle) * CFrame.Angles(0, side * -0.4, 0)
		local small = Kit.look(root, "jungle_flank", foot * BACK)
		for i = 0, 3 do
			local wide = 62 - i * 14
			local tint = if i % 2 == 0 then STONE else CLAY:Lerp(STONE, 0.3)
			local y = i * 17
			local place = foot * CFrame.new(0, y + 8, 0)
			part(small, V(wide, 18, wide), place, tint, COBBLE)
			part(small, V(wide + 4, 2.6, wide + 4), place * CFrame.new(0, 8, 0), PALE, COBBLE)
			local moss = place * CFrame.new(side * wide * 0.2, 3, wide / 2 + 1.4)
			ghost(part(small, V(wide * 0.36, 12, 1.4), moss, MOSS, GRASS))
			ghost(
				part(
					small,
					V(4, 7, 0.8),
					place * CFrame.new(-side * wide * 0.2, -1, wide / 2 + 0.2),
					CYAN,
					NEON
				)
			)
		end
		local top = HOME + middle + V(0, 68, 0)
		WildShapes.torch(root, top, 9, DARK, GLOW, GOLD, "jungle")
		-- Behind everything.
		for i = 0, 2 do
			local base = HOME + V(side * (96 + i * 46), 0, -410 + i * 26)
			local tall = 158 - i * 26
			local stand = CFrame.new(base) * CFrame.Angles(0, i * 2 + side, 0)
			local tree = Kit.look(root, "jungle_giant", stand, Vector3.one * tall / 158)
			Kit.disc(
				tree,
				7,
				tall,
				base + V(0, tall / 2, 0),
				JungleShapes.BARK_DARK,
				Enum.Material.Wood
			)
			local high = if i == 1 then LIME else LEAF
			JungleShapes.pad(tree, base + V(0, tall, 0), 44 - i * 5, 3, JungleShapes.EMERALD, high)
			JungleShapes.pad(
				tree,
				base + V(side * 24, tall * 0.76, 14),
				26,
				2,
				JungleShapes.TEAL,
				LEAF
			)
		end
		WildShapes.torch(root, HOME + V(side * 48, 0, FRONT + 14), 15, DARK, ORANGE, GOLD, "jungle")
	end
end

function JungleTemple.build(root: Instance)
	local stone = Kit.look(root, "jungle_temple", at(0, 0, FRONT) * BACK)
	buildSteps(stone, Random.new(4))
	buildStairs(root, stone)
	buildHead(root)
	buildFlanks(root)
end

return JungleTemple
