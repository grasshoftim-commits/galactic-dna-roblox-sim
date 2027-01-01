--!strict
-- The jungle planet: giant trees full of monkeys, ruins, mushrooms and flowers between overgrown
-- cliffs. JungleThings and JungleMap decide where the large things are, small ones are scattered
-- around them. JungleGreens makes it dense, JunglePonds adds the water, JungleTemple the landmark.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JungleGreens = require(script.Parent.JungleGreens)
local JungleMap = require(ReplicatedStorage.Shared.Util.JungleMap)
local JunglePonds = require(script.Parent.JunglePonds)
local JungleRelics = require(script.Parent.JungleRelics)
local JungleShapes = require(script.Parent.JungleShapes)
local JungleTemple = require(script.Parent.JungleTemple)
local JungleThings = require(ReplicatedStorage.Shared.Util.JungleThings)
local Kit = require(script.Parent.Kit)
local WildShapes = require(script.Parent.WildShapes)

local JunglePlanet = {}

local rgb = Color3.fromRGB
local V = Vector3.new

local GROUND, MEADOW, SHADE = rgb(66, 128, 54), rgb(112, 170, 62), rgb(30, 84, 54)
local EARTH, PATH = rgb(124, 86, 56), rgb(170, 160, 128)
local WATER, FLOOR = rgb(24, 120, 150), rgb(58, 104, 44)
local CLIFF, CLIFF_DARK, CLIFF_WARM = rgb(112, 112, 106), rgb(72, 78, 88), rgb(150, 112, 80)
local EMERALD, LEAF, LIME = JungleShapes.EMERALD, JungleShapes.LEAF, JungleShapes.LIME
local TEAL, PINK, CYAN = JungleShapes.TEAL, JungleShapes.PINK, JungleShapes.CYAN
local GLOW, VIOLET = JungleShapes.GLOW, JungleShapes.VIOLET
local ORANGE, GOLD = JungleShapes.ORANGE, JungleShapes.GOLD

local GRASS, LEAFY = Enum.Material.Grass, Enum.Material.LeafyGrass
local SLATE, NEON = Enum.Material.Slate, Enum.Material.Neon

local RIM_SEGMENTS = 36

local part, disc = Kit.part, Kit.disc
local ghost, up = WildShapes.ghost, WildShapes.up

-- Cliffs with a green top, behind them a wall of trees; none where the temple stands.
local function buildRim(root: Instance, rng: Random)
	local origin, radius = JungleMap.ORIGIN, JungleMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 5
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = V(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - JungleMap.LANDMARK.at).Magnitude > JungleMap.LANDMARK.radius - 10 then
			local turn = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
			local height = rng:NextNumber(22, 42)
			local tint = if i % 4 == 0
				then CLIFF_WARM
				else CLIFF:Lerp(CLIFF_DARK, rng:NextNumber(0, 1))
			local cliff = turn * CFrame.new(0, height / 2 - 6, -(radius - 3))
			part(root, V(width, height, 16), cliff, tint, SLATE)
			local cap = cliff * CFrame.new(0, height / 2, 0)
			ghost(part(root, V(width + 1, 4, 19), cap, if i % 2 == 0 then LEAF else EMERALD, LEAFY))
			local tall = rng:NextNumber(48, 70)
			local wall = turn * CFrame.new(0, tall / 2 - 6, -(radius + 15))
			part(root, V(width, tall, 22), wall, SHADE:Lerp(TEAL, rng:NextNumber(0, 0.7)), LEAFY)
			if i % 4 ~= 1 then
				-- A crown looks over the wall.
				local crown = turn * V(rng:NextNumber(-8, 8), tall - 6, -(radius + 12))
				local high = if i % 6 == 0 then PINK elseif i % 4 == 0 then LIME else LEAF
				JungleShapes.crown(
					root,
					crown,
					rng:NextNumber(24, 32),
					2,
					if i % 3 == 0 then TEAL else EMERALD,
					high
				)
			end
			if i % 6 == 1 then
				local fall = cliff * CFrame.new(0, -0.5, 8.4)
				local sheet = ghost(part(root, V(9, height, 1), fall, CYAN, Enum.Material.Glass))
				sheet.Transparency = 0.2
				ghost(part(root, V(2.4, height, 1.4), fall, rgb(226, 250, 255)))
				ghost(
					disc(
						root,
						9,
						0.3,
						up((turn * CFrame.new(0, 0, -(radius - 13))).Position, 0.1),
						WATER,
						Enum.Material.Glass
					)
				)
			elseif i % 2 == 1 then
				local carpet = cliff * CFrame.new(rng:NextNumber(-9, 9), height * 0.2, 8.4)
				ghost(part(root, V(rng:NextNumber(8, 15), height * 0.62, 1.4), carpet, LEAF, LEAFY))
			end
		end
	end
end

local function buildThing(root: Instance, thing: JungleThings.Thing, index: number, rng: Random)
	local foot = JungleMap.ORIGIN + thing.at
	local turn = math.rad(thing.turn)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	if thing.kind == "facegate" then
		JungleRelics.faceGate(root, frame)
	elseif thing.kind == "serpent" then
		JungleRelics.serpent(root, frame)
	elseif thing.kind == "plane" then
		JungleRelics.plane(root, frame)
	elseif thing.kind == "flower" then
		JungleShapes.flower(root, frame, thing.height, index)
	elseif thing.kind == "shrooms" then
		JungleShapes.shrooms(root, frame, thing.height, index)
	elseif thing.kind == "ruin" then
		JungleShapes.ruin(root, frame, thing.height, index)
	elseif thing.kind == "totem" then
		JungleShapes.totem(root, frame, thing.height)
	elseif thing.kind == "rocks" then
		JungleShapes.rocks(root, foot, thing.radius, thing.height, turn)
	elseif thing.kind == "trap" then
		JungleShapes.trap(root, frame, thing.height)
	elseif thing.kind == "slim" then
		JungleGreens.slimTree(root, foot, thing.height, index, 3)
		JungleGreens.bush(root, foot + frame.RightVector * 5, 8, index, TEAL)
	elseif thing.kind == "banana" then
		JungleGreens.banana(root, foot, thing.height, turn)
		JungleGreens.bush(root, foot + frame.RightVector * 4, 7, index, EMERALD)
	else
		JungleShapes.bamboo(root, foot, thing.radius, thing.height, rng)
	end
end

-- Old slabs lead from the rockets around the ponds to the temple.
local function buildPath(root: Instance, rng: Random)
	local corners = JungleThings.PATH
	for i = 2, #corners do
		local from, to = corners[i - 1], corners[i]
		local count = math.floor((to - from).Magnitude / 16)
		for k = 0, count - 1 do
			local spot = from:Lerp(to, k / count) + V(rng:NextNumber(-3, 3), 0, 0)
			if not JungleMap.isBlocked(spot, 4) then
				local frame = CFrame.new(JungleMap.ORIGIN + spot + V(0, 0.08, 0))
					* CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), 0)
				local size = V(rng:NextNumber(8, 12), 0.3, rng:NextNumber(7, 9))
				local look = V(size.X / 10, 0.6, size.Z / 8)
				local slab = Kit.look(root, "jungle_slab", frame * CFrame.new(0, -0.1, 0), look)
				ghost(part(slab, size, frame, PATH, Enum.Material.Cobblestone))
			end
		end
	end
end

function JunglePlanet.build(parent: Instance)
	local origin, radius = JungleMap.ORIGIN, JungleMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "JunglePlanet"
	local rng = Random.new(52)

	disc(root, radius, 6, origin - V(0, 3, 0), GROUND, GRASS)
	WildShapes.patches(root, JungleMap, rng, 26, {
		{ tint = MEADOW, material = GRASS },
		{ tint = FLOOR, material = LEAFY },
		{ tint = SHADE, material = GRASS },
		{ tint = EARTH, material = Enum.Material.Ground },
	})
	buildRim(root, rng)
	JungleTemple.build(root)
	JunglePonds.build(root)
	buildPath(root, rng)
	for index, hill in JungleMap.HILLS do
		local top = if index % 3 == 0 then TEAL else LIME
		WildShapes.hill(
			root,
			JungleMap,
			hill,
			{ CLIFF_DARK, SHADE, LEAF:Lerp(SHADE, 0.4), LEAF, LEAF:Lerp(top, 0.5) },
			if index % 2 == 0 then GRASS else LEAFY,
			"jungle"
		)
	end
	for index, tree in JungleThings.TREES do
		JungleShapes.tree(root, tree, index, rng)
	end
	for index, thing in JungleThings.OBSTACLES do
		buildThing(root, thing, index, rng)
	end
	for _, log in JungleThings.LOGS do
		JungleShapes.log(root, log)
	end
	local left, right = JungleThings.TREES[1], JungleThings.TREES[2]
	JungleShapes.gate(root, up(origin + left.at, 52), up(origin + right.at, 55), 9)
	JungleGreens.build(root, rng)

	-- Small things.
	local spot = WildShapes.scatter(JungleMap, rng)
	for i = 1, 20 do
		local at = spot(18)
		if at then
			local tints = if i % 3 == 0 then { TEAL, LEAF } else { LIME, LEAF }
			if i % 2 == 0 then
				JungleGreens.bush(root, at, rng:NextNumber(7, 11), i, tints[2])
			elseif i % 3 == 1 then
				JungleGreens.bigLeaf(root, at, rng:NextNumber(8, 11), i, 3, tints)
			else
				JungleGreens.fern(root, at, rng:NextNumber(7, 12), i, 4, tints)
			end
		end
	end
	for i = 1, 5 do
		local at = spot(18)
		if at then
			-- Flowers without a stem.
			local tint = if i % 3 == 0 then VIOLET elseif i % 3 == 1 then PINK else ORANGE
			local size = rng:NextNumber(3, 4.6)
			local frame = CFrame.new(at) * CFrame.Angles(0, i, 0)
			local group = Kit.look(root, "jungle_bloom", frame, Vector3.one * size / 2.3)
			WildShapes.fern(group, at, size, i, 4, { tint, tint:Lerp(GOLD, 0.35) })
			ghost(disc(group, 0.9, 1, up(at, 0.8), GOLD, NEON))
		end
	end
	for i = 1, 7 do
		local at = spot(16)
		if at then
			local high = rng:NextNumber(2.4, 5)
			local frame = CFrame.new(at) * CFrame.Angles(0, i, 0)
			local group = Kit.look(root, "jungle_shroom", frame, Vector3.one * high / 2.6)
			disc(group, high * 0.16, high, up(at, high / 2), rgb(240, 226, 200))
			ghost(
				disc(
					group,
					high * 0.56,
					high * 0.3,
					up(at, high),
					if i % 2 == 0 then CYAN else VIOLET,
					NEON
				)
			)
		end
	end
	for i = 1, 7 do
		local at = spot(16)
		if at then
			local size = rng:NextNumber(3, 7)
			local frame = CFrame.new(up(at, size * 0.2)) * CFrame.Angles(0.2, i, 0.3)
			local stand = CFrame.new(at) * CFrame.Angles(0, i, 0)
			local group = Kit.look(root, "jungle_rocks", stand, Vector3.one * size / 20)
			part(
				group,
				V(size * 1.2, size * 0.9, size),
				frame,
				if i % 2 == 0 then CLIFF else CLIFF_WARM,
				SLATE
			)
			ghost(
				part(
					group,
					V(size * 1.1, 0.6, size * 0.8),
					frame * CFrame.new(0, size * 0.45, 0),
					LEAF,
					LEAFY
				)
			)
		end
	end
	for i = 1, 4 do
		local at = spot(22)
		if at then
			JungleGreens.deadLog(root, at, rng:NextNumber(9, 14), i * 1.4)
		end
	end
	-- Fireflies.
	for _ = 1, 7 do
		local at = spot(40)
		if at then
			local swarm = ghost(part(root, V(24, 8, 24), CFrame.new(up(at, 8)), GLOW))
			swarm.Transparency = 1
			Kit.emitter(swarm, {
				Name = "Fireflies",
				Texture = Kit.SPARKLE,
				Rate = 5,
				Lifetime = NumberRange.new(3, 6),
				Speed = NumberRange.new(0.5, 2),
				SpreadAngle = Vector2.new(180, 180),
				LightEmission = 1,
				LightInfluence = 0,
				Size = NumberSequence.new(0.9, 0.2),
				Color = ColorSequence.new(GLOW),
			})
		end
	end
	root.Parent = parent
end

return JunglePlanet
