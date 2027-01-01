--!strict
-- The pyramid planet: golden dunes between canyon walls, an avenue of obelisks from the rockets
-- to the colossal pyramid, a sphinx, a broken temple and oases. DesertMap decides where the large
-- things are, small ones are scattered around them. Sand and dust devils are drawn by the
-- clients, see SandFx. Players see the things of tools/worlds/desert.py, see Kit.look.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertMap = require(ReplicatedStorage.Shared.Util.DesertMap)
local DesertPyramid = require(script.Parent.DesertPyramid)
local DesertRelics = require(script.Parent.DesertRelics)
local DesertShapes = require(script.Parent.DesertShapes)
local DesertStatues = require(script.Parent.DesertStatues)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local DesertPlanet = {}

local SAND = Color3.fromRGB(240, 196, 116)
local SAND_DEEP = Color3.fromRGB(222, 164, 88)
local SAND_LIGHT = Color3.fromRGB(255, 222, 150)
local CANYON = Color3.fromRGB(186, 84, 48)
local CANYON_DARK = Color3.fromRGB(138, 58, 46)
local WATER = Color3.fromRGB(40, 206, 214)
local PALE = DesertShapes.PALE
local TERRACOTTA = DesertShapes.TERRACOTTA
local GOLD = DesertShapes.GOLD
local TURQUOISE = DesertShapes.TURQUOISE
local LEAF = DesertShapes.LEAF

local GRAIN = Enum.Material.Sand
local STONE = Enum.Material.Sandstone
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local RIM_SEGMENTS = 47

local part, disc = Kit.part, Kit.disc
local ghost, up = DesertShapes.ghost, DesertShapes.up

-- Canyon walls in coloured strata; none where the colossal pyramid stands on the rim.
local function buildRim(root: Instance, rng: Random)
	local origin, radius = DesertMap.ORIGIN, DesertMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 5
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local direction = Vector3.new(-math.sin(angle), 0, -math.cos(angle)) * radius
		if direction.Z > 0 or math.abs(direction.X) > DesertMap.PYRAMID.half - 12 then
			local turn = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
			local low = rng:NextNumber(12, 20)
			local middle = low + rng:NextNumber(9, 16)
			local top = middle + rng:NextNumber(6, 16)
			local function band(from: number, to: number, depth: number, tint: Color3)
				local shift = rng:NextNumber(-0.05, 0.05)
				local at = turn
					* CFrame.new(0, (from + to) / 2, -(radius - 12 + depth / 2 + (18 - depth)))
					* CFrame.Angles(0, shift, 0)
				part(root, Vector3.new(width, to - from, depth), at, tint, STONE)
			end
			band(-6, low, 17, CANYON_DARK:Lerp(CANYON, rng:NextNumber(0, 0.6)))
			band(low, middle, 14, TERRACOTTA:Lerp(SAND_DEEP, rng:NextNumber(0, 0.5)))
			band(middle, top, 11, CANYON:Lerp(SAND, rng:NextNumber(0.1, 0.5)))
			if i % 4 == 0 then
				-- Old carvings: an eye above a band of paint.
				local face = turn * CFrame.new(0, low * 0.55, -(radius - 12.4))
				local lid = face * CFrame.Angles(0, 0, math.rad(45))
				ghost(part(root, Vector3.new(5, 5, 1.6), lid, DesertShapes.GOLD, STONE))
				ghost(part(root, Vector3.new(2, 2, 2.2), lid, DesertShapes.TURQUOISE, NEON))
				local line = face * CFrame.new(0, -5, 0)
				ghost(
					part(
						root,
						Vector3.new(width * 0.6, 1, 1.6),
						line,
						DesertShapes.TURQUOISE,
						STONE
					)
				)
			end
			-- Table mountains behind.
			local tall = rng:NextNumber(52, 96)
			local mesa = turn * CFrame.new(rng:NextNumber(-8, 8), 0, -(radius + 24))
			local tint = CANYON_DARK:Lerp(CANYON, rng:NextNumber(0.2, 1))
			part(
				root,
				Vector3.new(width, tall, 24),
				mesa * CFrame.new(0, tall / 2 - 6, 0),
				tint,
				STONE
			)
			if i % 3 == 0 then
				local cap = Vector3.new(width * 0.7, 9, 26)
				part(root, cap, mesa * CFrame.new(0, tall - 4, 0), SAND_DEEP, STONE)
			end
		end
	end
end

local function buildDune(root: Instance, hill: PlanetMap.Hill, index: number)
	local at = DesertMap.ORIGIN + hill.at
	for layer = 1, hill.layers do
		local radius = PlanetMap.layerRadius(hill, layer)
		local tint = SAND_DEEP:Lerp(SAND_LIGHT, layer / hill.layers)
		if (layer + index) % 3 == 0 then
			tint = tint:Lerp(TERRACOTTA, 0.16)
		end
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local foot = CFrame.new(up(at, (layer - 1) * PlanetMap.HILL_STEP))
			* CFrame.Angles(0, layer * 1.3 + index, 0)
		local group = Kit.look(root, "desert_step", foot, Vector3.new(radius / 20, 1, radius / 20))
		disc(group, radius, PlanetMap.HILL_STEP, up(at, y), tint, GRAIN)
	end
end

local function buildAvenue(root: Instance)
	local origin = DesertMap.ORIGIN
	local from, to = DesertMap.LANDING.Z - 60, DesertMap.STAIRS.front + 4
	local count = math.round((from - to) / 20)
	local step = (from - to) / count
	for i = 1, count do
		local z = from - (i - 0.5) * step
		local tint = if i % 2 == 0 then PALE else SAND_DEEP
		local foot = CFrame.new(origin + Vector3.new(0, 0, z))
		local group = Kit.look(root, "desert_slab", foot, Vector3.new(1, 1, step / 20))
		local slab = foot * CFrame.new(0, 0.06, 0)
		ghost(part(group, Vector3.new(22, 0.2, step - 1.2), slab, tint, STONE))
	end
end

local function buildOasis(root: Instance, foot: Vector3, radius: number, turn: number, rng: Random)
	local grass = Enum.Material.Grass
	ghost(disc(root, radius * 0.97, 0.3, up(foot, 0.1), LEAF:Lerp(SAND, 0.35), grass))
	ghost(disc(root, radius * 0.78, 0.4, up(foot, 0.12), LEAF, grass))
	ghost(disc(root, radius * 0.6, 0.5, up(foot, 0.13), SAND_LIGHT, GRAIN))
	local water = ghost(disc(root, radius * 0.54, 0.6, up(foot, 0.14), WATER, Enum.Material.Glass))
	water.Reflectance = 0.25
	local shine = ghost(disc(root, radius * 0.3, 0.64, up(foot, 0.15), TURQUOISE, NEON))
	shine.Transparency = 0.55
	Kit.light(shine, WATER, 44, 1.4)
	local palms = math.round(radius / 9)
	for i = 1, palms do
		-- Palms bend over the water.
		local angle = turn + i / palms * math.pi * 2 + rng:NextNumber(-0.25, 0.25)
		local out = Vector3.new(math.sin(angle), 0, math.cos(angle)) * radius * 0.72
		local height = rng:NextNumber(17, 25)
		local frame = CFrame.new(foot + out) * CFrame.Angles(0, angle, 0)
		local group = Kit.look(root, "desert_palm", frame, Vector3.one * height / 20)
		DesertShapes.palm(group, foot + out, height, angle)
	end
	local shore = Kit.look(
		root,
		"desert_oasis",
		CFrame.new(foot) * CFrame.Angles(0, turn, 0),
		Vector3.new(radius / 30, 1, radius / 30)
	)
	for i = 1, 10 do
		local angle = turn + i * 2.4
		local out = Vector3.new(math.sin(angle), 0, math.cos(angle)) * radius * 0.58
		if i % 3 == 0 then
			local rock = CFrame.new(up(foot + out, 1)) * CFrame.Angles(0, angle, 0)
			part(shore, Vector3.new(4.4, 3.4, 4), rock, TERRACOTTA, STONE)
		else
			local reed = CFrame.new(up(foot + out, 2)) * CFrame.Angles(0.12, angle, 0.1)
			ghost(part(shore, Vector3.new(0.5, 5, 0.5), reed, LEAF, grass))
		end
	end
end

local function buildColumns(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "desert_columns", frame, Vector3.new(1, height / 24, 1))
	local base = Vector3.new(17, 0.8, 17)
	part(root, base, frame * CFrame.new(0, 0.4, 0), TERRACOTTA, STONE)
	for i = 0, 3 do
		local x, z = (i % 2) * 11 - 5.5, (i // 2) * 11 - 5.5
		local share = if i == 3 then 0.35 elseif i == 2 then 0.7 else 1
		local foot = frame * Vector3.new(x, 0.8, z)
		DesertShapes.column(root, foot, (height - 6) * share, i >= 2)
	end
	local beam = frame * CFrame.new(0, height - 1.7, -5.5)
	part(root, Vector3.new(18, 2.4, 5), beam, PALE, STONE)
	ghost(part(root, Vector3.new(18.2, 0.5, 5.2), beam, TURQUOISE, NEON))
end

local function buildThing(root: Instance, thing: DesertMap.Thing, index: number, rng: Random)
	local foot = DesertMap.ORIGIN + thing.at
	local turn = math.rad(thing.turn)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	if DesertRelics.thing(root, frame, thing, index) then
		return
	elseif thing.kind == "obelisk" then
		-- The signs look towards the landing zone.
		local group = Kit.look(
			root,
			"desert_obelisk",
			frame * CFrame.Angles(0, math.pi, 0),
			Vector3.new(1, thing.height / 47.5, 1)
		)
		DesertShapes.obelisk(group, foot, thing.height, index % 4 < 2)
	elseif thing.kind == "pyramid" then
		local side = if thing.at.X > 0 then -1 else 1
		local wide = (thing.radius * math.sqrt(2) - 2) / 64
		local group = Kit.look(
			root,
			"desert_pyramid",
			CFrame.new(foot) * CFrame.Angles(0, -side * math.pi / 2, 0),
			Vector3.new(wide, thing.height / 50, wide)
		)
		DesertShapes.smallPyramid(group, foot, thing.radius, thing.height, side)
	elseif thing.kind == "sphinx" then
		DesertStatues.sphinx(root, frame)
	elseif thing.kind == "temple" then
		DesertStatues.temple(root, frame, thing.height)
	elseif thing.kind == "oasis" then
		buildOasis(root, foot, thing.radius, turn, rng)
	elseif thing.kind == "head" then
		DesertStatues.head(root, frame, thing.height, SAND)
	elseif thing.kind == "ribs" then
		DesertShapes.ribs(Kit.look(root, "desert_ribs", frame), frame, thing.height)
	elseif thing.kind == "columns" then
		buildColumns(root, frame, thing.height)
	elseif thing.kind == "guardian" then
		DesertStatues.guardian(root, frame)
	else
		DesertShapes.brazier(Kit.look(root, "desert_brazier", frame), foot, thing.height)
	end
end

local function buildVase(root: Instance, foot: Vector3, size: number, tint: Color3)
	Kit.ellipsoid(root, Vector3.new(size, size * 1.2, size), CFrame.new(up(foot, size * 0.6)), tint)
	ghost(disc(root, size * 0.52, size * 0.16, up(foot, size * 0.66), GOLD, STEEL))
	ghost(disc(root, size * 0.34, size * 0.3, up(foot, size * 1.25), tint))
end

function DesertPlanet.build(parent: Instance)
	local origin, radius = DesertMap.ORIGIN, DesertMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "DesertPlanet"
	local rng = Random.new(23)

	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 40 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 25)
			local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			-- The avenue stays empty.
			local free = math.abs(offset.X) > 20 and DesertMap.isFree(offset, gap * 0.3)
			for _, other in taken do
				free = free and (other - offset).Magnitude >= gap
			end
			if free then
				table.insert(taken, offset)
				return origin + offset
			end
		end
		return nil
	end

	-- The parts in it are only what players bump into, see Kit.look.
	local function look(name: string, at: Vector3, scale: Vector3): Model
		local turn = CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		return Kit.look(root, `desert_{name}`, CFrame.new(at) * turn, scale)
	end

	disc(root, radius, 6, origin - Vector3.new(0, 3, 0), SAND, GRAIN)
	-- Patches of other sand; each a little higher than the last, so that none of them flicker.
	for i = 1, 20 do
		local at = spot(26)
		if at then
			local tint = if i % 2 == 0 then SAND_LIGHT else SAND_DEEP:Lerp(SAND, 0.35)
			ghost(disc(root, rng:NextNumber(9, 20), 0.1, up(at, -0.03 + i * 0.002), tint, GRAIN)).Name =
				Contract.GROUND_PATCH
		end
	end
	table.clear(taken)

	buildRim(root, rng)
	buildAvenue(root)
	DesertPyramid.build(root)
	DesertRelics.build(root)
	for index, hill in DesertMap.HILLS do
		buildDune(root, hill, index)
	end
	for index, thing in DesertMap.OBSTACLES do
		buildThing(root, thing, index, rng)
	end

	for i = 1, 9 do
		local at = spot(30)
		if at then
			local height = rng:NextNumber(6, 12)
			local frame = CFrame.new(at) * CFrame.Angles(0, i * 1.7, 0)
			local group = Kit.look(root, "desert_cactus", frame, Vector3.one * height / 10)
			DesertShapes.cactus(group, at, height, i * 1.7)
		end
	end
	-- Ripples that the wind has left behind.
	for i = 1, 21 do
		local at = spot(16)
		if at then
			local size = Vector3.new(rng:NextNumber(12, 24), 1.4, rng:NextNumber(2.4, 4.4))
			local frame = CFrame.new(at) * CFrame.Angles(0, 0.5 + rng:NextNumber(-0.25, 0.25), 0)
			local tint = if i % 2 == 0 then SAND_LIGHT else SAND_DEEP
			local scale = Vector3.new(size.X / 18, 1, size.Z / 3.2)
			local group = Kit.look(root, "desert_ripple", frame, scale)
			ghost(Kit.ellipsoid(group, size, frame, tint, GRAIN))
		end
	end
	for _ = 1, 18 do
		local at = spot(14)
		if at then
			local size = rng:NextNumber(2.5, 6.5)
			local frame = CFrame.new(up(at, size * 0.2))
				* CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), 0.2)
			local tint = CANYON:Lerp(SAND_DEEP, rng:NextNumber(0, 0.7))
			local group = look("rock", at, Vector3.one * size / 5.6)
			part(group, Vector3.new(size * 1.1, size * 0.8, size), frame, tint, STONE)
		end
	end
	local vases = { TERRACOTTA, TURQUOISE, PALE }
	for i = 1, 7 do
		local at = spot(16)
		if at then
			local size = rng:NextNumber(2.2, 3.8)
			buildVase(look("vase", at, Vector3.one * size / 3), at, size, vases[i % 3 + 1])
		end
	end
	root.Parent = parent
end

return DesertPlanet
