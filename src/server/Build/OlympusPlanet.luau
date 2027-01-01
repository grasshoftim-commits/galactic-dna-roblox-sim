--!strict
-- The Greek gods planet: a plateau of bright clouds with a golden path, columns, small temples and
-- heroes of marble. OlympusMap decides where the large things are, small ones are scattered around
-- them. OlympusMount adds the mountain with Zeus. Players see the things of
-- tools/worlds/olympus.py, see Kit.look.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local MapKit = require(ReplicatedStorage.Shared.Util.MapKit)
local OlympusFigures = require(script.Parent.OlympusFigures)
local OlympusMap = require(ReplicatedStorage.Shared.Util.OlympusMap)
local OlympusMount = require(script.Parent.OlympusMount)
local OlympusShapes = require(script.Parent.OlympusShapes)
local OlympusWonders = require(script.Parent.OlympusWonders)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local OlympusPlanet = {}

local WHITE, MARBLE, SHADE = OlympusShapes.WHITE, OlympusShapes.MARBLE, OlympusShapes.SHADE
local GOLD, AMBER, SKY = OlympusShapes.GOLD, OlympusShapes.AMBER, OlympusShapes.SKY
local ROSE, ROYAL = OlympusShapes.ROSE, OlympusShapes.ROYAL
local GROUND = Color3.fromRGB(226, 230, 248)
local LILAC = Color3.fromRGB(206, 208, 240)
local CREAM = Color3.fromRGB(255, 240, 214)

local STONE = Enum.Material.Marble
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local SMOOTH = Enum.Material.SmoothPlastic

local RIM_SEGMENTS = 37
local WATERFALLS = { [6] = true, [31] = true } -- pieces with columns, left and right of the mountain

local part, disc = Kit.part, Kit.disc
local ghost, up = DesertShapes.ghost, DesertShapes.up

-- A wall of clouds, in places with a row of columns on top of it; none where the mountain stands.
local function buildRim(root: Instance, rng: Random)
	local origin, radius = OlympusMap.ORIGIN, OlympusMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 4
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = Vector3.new(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - OlympusMap.LANDMARK.at).Magnitude > OlympusMap.LANDMARK.radius - 14 then
			local turn = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
			local columns = i % 5 < 2
			local wall = turn * CFrame.new(0, 5, -(radius - 1))
			part(root, Vector3.new(width, 22, 12), wall, if columns then MARBLE else LILAC, STONE)
			if columns then
				local ledge = wall * CFrame.new(0, 11.4, 0)
				-- It looks inwards.
				local group = Kit.look(
					root,
					if i % 5 == 1 then "olympus_arcade2" else "olympus_arcade1",
					ledge * CFrame.Angles(0, math.pi, 0),
					Vector3.new(width / 65, 1, 1)
				)
				ghost(part(group, Vector3.new(width + 1, 1.6, 13.4), ledge, GOLD, STEEL))
				local tall = 34
				for x = -1, 1 do
					local foot = (ledge * CFrame.new(x * width / 3, 0.6, 0)).Position
					local broken = i % 5 == 1 and x == 1
					local high = if broken then tall * 0.55 else tall
					OlympusShapes.column(group, foot, high, 2.4, broken, true)
				end
				local long = if i % 5 == 1 then width * 0.66 else width
				local shift = if i % 5 == 1 then -width * 0.17 else 0
				local beam = ledge * CFrame.new(shift, tall + 2.4, 0)
				part(group, Vector3.new(long, 4, 7), beam, WHITE, STONE)
				ghost(part(group, Vector3.new(long + 0.4, 1.2, 7.6), beam, ROYAL, SMOOTH))
				OlympusWonders.banner(group, ledge * CFrame.new(-width / 6, tall - 9, 0), i)
				if i % 5 == 0 then
					OlympusWonders.banner(group, ledge * CFrame.new(width / 6, tall - 9, 0), i + 1)
				end
				if WATERFALLS[i] then
					OlympusWonders.waterfall(root, turn * CFrame.new(0, 0, -(radius - 7)))
				end
			else
				local tint = if i % 4 == 0 then ROSE elseif i % 4 == 1 then CREAM else WHITE
				local size = Vector3.new(width * 1.5, rng:NextNumber(30, 46), 30)
				local cloud = turn * CFrame.new(0, 12, -(radius + 6))
				OlympusShapes.cloud(root, cloud, size, 2, tint, rng)
			end
			-- Towers of clouds farther out.
			if i % 2 == 0 then
				local size = Vector3.new(rng:NextNumber(70, 110), rng:NextNumber(46, 80), 40)
				local far = turn * CFrame.new(0, rng:NextNumber(14, 34), -(radius + 48))
				local tint = WHITE:Lerp(if i % 4 == 0 then LILAC else ROSE, 0.5)
				OlympusShapes.cloud(root, far, size, 2, tint, rng)
			end
		end
	end
end

local function buildHill(root: Instance, hill: PlanetMap.Hill, index: number)
	local at = OlympusMap.ORIGIN + hill.at
	local rosy = if index % 3 == 0 then ROSE elseif index % 3 == 1 then CREAM else WHITE
	for layer = 1, hill.layers do
		local radius = PlanetMap.layerRadius(hill, layer)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local tint = LILAC:Lerp(rosy, layer / hill.layers)
		local foot = CFrame.new(up(at, (layer - 1) * PlanetMap.HILL_STEP))
			* CFrame.Angles(0, layer * 1.3 + index, 0)
		local group = Kit.look(root, "olympus_step", foot, Vector3.new(radius / 20, 1, radius / 20))
		disc(group, radius, PlanetMap.HILL_STEP, up(at, y), tint, SMOOTH)
	end
	-- Something stands on top, flat enough to walk over.
	local peak = up(at, hill.layers * PlanetMap.HILL_STEP)
	ghost(disc(root, 3, 0.3, up(peak, 0.16), GOLD, STEEL))
	ghost(disc(root, 1.6, 0.3, up(peak, 0.22), if index % 2 == 0 then SKY else AMBER, NEON))
end

local function buildPool(root: Instance, pool: MapKit.Circle, rng: Random)
	local at = OlympusMap.ORIGIN + pool.at
	ghost(disc(root, pool.radius, 0.2, up(at, 0.02), WHITE, SMOOTH))
	local deep = Color3.fromRGB(60, 140, 235)
	ghost(disc(root, pool.radius * 0.9, 0.2, up(at, 0.06), deep, Enum.Material.Glass)).Reflectance =
		0.12
	ghost(disc(root, pool.radius * 0.6, 0.2, up(at, 0.09), SKY, NEON)).Transparency = 0.55
	local banks = Kit.look(
		root,
		"olympus_pool",
		CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6), 0),
		Vector3.new(pool.radius / 20, 1, pool.radius / 20)
	)
	for i = 1, 5 do
		local angle = i / 5 * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local spot = up(at, 0.2) + Vector3.new(math.cos(angle), 0, math.sin(angle)) * pool.radius
		local size = Vector3.new(rng:NextNumber(7, 12), rng:NextNumber(2, 3.6), 5)
		local puff = CFrame.new(spot) * CFrame.Angles(0, -angle + math.pi / 2, 0)
		ghost(Kit.ellipsoid(banks, size, puff, WHITE, SMOOTH))
	end
end

-- Slabs of marble with golden borders; it runs around the fountain in the middle.
local function buildPath(root: Instance)
	local origin = OlympusMap.ORIGIN
	local function slab(from: Vector3, to: Vector3, index: number)
		local length = (to - from).Magnitude
		local frame = CFrame.lookAt(origin + (from + to) / 2, origin + to)
		local lift = 0.05 + index % 2 * 0.03
		local tint = if index % 3 == 0 then CREAM elseif index % 3 == 1 then MARBLE else SHADE
		-- In the bend they overlap a little, the next one always lies higher or lower.
		local long = if length < 15 then length + 1.6 else length
		local foot = frame * CFrame.new(0, lift, 0) * CFrame.Angles(0, index % 2 * math.pi, 0)
		local group = Kit.look(root, "olympus_slab", foot, Vector3.new(1, 1, long / 19))
		ghost(
			part(group, Vector3.new(14, 0.3, length), frame * CFrame.new(0, lift, 0), tint, STONE)
		)
	end
	local index = 0
	local fountain = Vector3.new(0, 0, 44)
	local function straight(from: number, to: number)
		local count = math.round((from - to) / 20)
		local length = (from - to) / count
		for i = 0, count - 1 do
			index += 1
			local z = from - i * length
			slab(Vector3.new(0, 0, z), Vector3.new(0, 0, z - length), index)
		end
	end
	straight(OlympusMap.LANDING.Z - 42, fountain.Z + 27)
	straight(fountain.Z - 38, OlympusMap.LANDMARK.at.Z + 143)
	for i = 1, 16 do
		local function point(step: number): Vector3
			local angle = step / 16 * math.pi * 2
			return fountain + Vector3.new(math.sin(angle), 0, math.cos(angle)) * 26
		end
		index += 1
		slab(point(i - 1), point(i), index)
	end
end

local function buildThing(root: Instance, thing: OlympusMap.Thing, index: number, rng: Random)
	local foot = OlympusMap.ORIGIN + thing.at
	local frame = CFrame.new(foot) * CFrame.Angles(0, math.rad(thing.turn), 0)
	local kind, radius, height = thing.kind, thing.radius, thing.height
	if kind == "statue" then
		OlympusFigures.statue(root, frame, height, index % 4)
	elseif kind == "atlas" then
		OlympusFigures.atlas(root, frame, height)
	elseif kind == "tholos" then
		OlympusShapes.tholos(root, foot, radius, height)
	elseif kind == "ruin" then
		OlympusShapes.ruin(root, frame, radius, height)
	elseif kind == "horse" then
		OlympusShapes.horse(root, frame, height)
	elseif kind == "island" then
		-- It rests on a whirl of clouds, and its water falls into a basin.
		OlympusShapes.island(root, frame * CFrame.new(0, height * 0.72, 0), radius * 1.7, true)
		for i = 0, 3 do
			local wide = radius * (1.9 - i * 0.36)
			local size = Vector3.new(wide, 7, wide)
			local at = frame * CFrame.new(i % 2 * 2 - 1, 1 + i * 4.6, 0)
			local name = if i % 2 == 0 then "olympus_cloud1" else "olympus_cloud2"
			local puff = at * CFrame.Angles(0, i * 1.3, 0)
			local group = Kit.look(root, name, puff, Vector3.new(wide / 21, 0.9, wide / 15))
			ghost(Kit.ellipsoid(group, size, at, if i % 2 == 0 then WHITE else ROSE, SMOOTH))
		end
		disc(root, radius * 0.62, 14, up(foot, 6), SHADE, SMOOTH)
		local pool = frame * CFrame.new(radius * 1.02, 0.1, -radius * 1.42)
		ghost(disc(root, radius * 0.6, 0.3, pool.Position, SKY, NEON))
	elseif kind == "harp" then
		OlympusShapes.harp(root, frame, height)
	elseif kind == "amphora" then
		OlympusShapes.vases(root, frame, radius, height)
	elseif kind == "fountain" then
		OlympusShapes.fountain(root, foot, radius, height)
	elseif kind == "grove" then
		for i = 1, 3 do
			local angle = math.rad(thing.turn) + i / 3 * math.pi * 2
			local at = foot + Vector3.new(math.sin(angle), 0, math.cos(angle)) * radius * 0.58
			local tall = height * (1.1 - i * 0.13)
			local trunk = CFrame.new(at) * CFrame.Angles(0, angle, 0)
			local group = Kit.look(root, "olympus_tree", trunk, Vector3.one * tall / 21)
			OlympusShapes.tree(group, at, tall, angle)
		end
	elseif kind == "chariot" then
		OlympusShapes.chariot(root, frame, radius)
	elseif kind == "cloud" then
		disc(root, radius * 0.75, height * 0.7, up(foot, height * 0.35), WHITE, SMOOTH)
		for i = 0, 2 do
			local size =
				Vector3.new(radius * (2.2 - i * 0.45), height * 0.5, radius * (1.7 - i * 0.3))
			local at = frame * CFrame.new(i * 2 - 2, height * (0.2 + i * 0.26), 0)
			OlympusShapes.cloud(root, at, size, 4, if i == 1 then ROSE else WHITE, rng)
		end
	elseif kind == "column" then
		local broken = height < 28
		local name = if broken then "olympus_stump" else "olympus_column"
		local scale = Vector3.new(1, height / (if broken then 14 else 28), 1)
		local turned = CFrame.new(foot) * CFrame.Angles(0, index * math.pi / 2, 0)
		local group = Kit.look(root, name, turned, scale)
		OlympusShapes.column(group, foot, height, 2.4, broken, true)
	elseif kind == "theatre" then
		OlympusWonders.theatre(root, frame)
	elseif kind == "oracle" then
		OlympusWonders.oracle(root, frame)
	elseif kind == "owl" then
		OlympusWonders.owl(root, frame, height)
	elseif kind == "sundial" then
		OlympusWonders.sundial(root, frame)
	elseif kind == "altar" then
		OlympusWonders.altar(root, frame)
	elseif kind == "medusa" then
		OlympusWonders.medusa(root, frame)
	elseif kind == "labyrinth" then
		OlympusWonders.labyrinth(root, frame)
	elseif kind == "pegasus" then
		OlympusWonders.pegasus(root, frame)
	elseif kind == "stoa" then
		OlympusWonders.stoa(root, frame)
	elseif kind == "foal" then
		OlympusWonders.foal(root, frame, height)
	else
		OlympusShapes.brazier(root, foot, height)
	end
end

function OlympusPlanet.build(parent: Instance)
	local origin, radius = OlympusMap.ORIGIN, OlympusMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "OlympusPlanet"
	local rng = Random.new(77)

	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 40 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 25)
			local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = OlympusMap.isFree(offset, gap * 0.3)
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

	disc(root, radius, 6, origin - Vector3.new(0, 3, 0), GROUND, SMOOTH)
	-- Soft shades in the clouds; each a little higher than the last, so that none of them flicker.
	for i = 1, 22 do
		local at = spot(30)
		if at then
			local tint = if i % 4 == 0 then ROSE elseif i % 4 == 1 then CREAM else LILAC
			local shade = GROUND:Lerp(tint, rng:NextNumber(0.5, 0.95))
			ghost(disc(root, rng:NextNumber(9, 20), 0.1, up(at, -0.03 + i * 0.002), shade, SMOOTH)).Name =
				Contract.GROUND_PATCH
		end
	end
	table.clear(taken)

	buildRim(root, rng)
	OlympusMount.build(root)
	OlympusWonders.build(root, rng)
	buildPath(root)
	for _, pool in OlympusMap.POOLS do
		buildPool(root, pool, rng)
	end
	for index, hill in OlympusMap.HILLS do
		buildHill(root, hill, index)
	end
	for index, thing in OlympusMap.THINGS do
		buildThing(root, thing, index, rng)
	end
	for index, gate in OlympusMap.GATES do
		local frame = CFrame.new(origin + gate.at) * CFrame.Angles(0, math.rad(gate.turn), 0)
		OlympusShapes.gate(root, frame, gate.span, gate.height, gate.radius, index == 1)
	end
	-- Islands with temples drift around the plateau.
	for i, place in { { 62, 74, 30 }, { 104, 128, 24 }, { 250, 118, 26 }, { 296, 80, 32 } } do
		local angle, out = math.rad(place[1]), radius + 72
		local at = origin + Vector3.new(-math.sin(angle) * out, place[2], -math.cos(angle) * out)
		local look = Vector3.new(origin.X, at.Y, origin.Z)
		OlympusShapes.island(root, CFrame.lookAt(at, look), place[3], i % 2 == 0)
	end

	-- Small clouds that lie on the ground.
	for i = 1, 22 do
		local at = spot(26)
		if at then
			local size = Vector3.new(rng:NextNumber(10, 19), rng:NextNumber(3, 5.5), 7)
			local frame = CFrame.new(up(at, 0.4)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
			OlympusShapes.cloud(root, frame, size, 2, if i % 4 == 0 then ROSE else WHITE, rng)
		end
	end
	-- What is left of old temples, coins of the gods and laurel bushes.
	local function look(name: string, frame: CFrame, scale: Vector3?): Model
		return Kit.look(root, `olympus_{name}`, frame, scale)
	end
	for i = 1, 32 do
		local at = spot(18)
		if at then
			local turn = rng:NextNumber(0, 6)
			local frame = CFrame.new(at) * CFrame.Angles(0, turn, 0)
			local kind = i % 4
			if kind == 0 then
				local thick, long = rng:NextNumber(1.3, 2), rng:NextNumber(4, 8)
				local scale = Vector3.new(long / 6, thick / 1.6, thick / 1.6)
				OlympusShapes.drum(look("drum", frame, scale), at, thick, long, turn)
			elseif kind == 1 then
				local group = look("coins", frame)
				for k = 0, 2 do
					local coin = frame
						* CFrame.new(k * 1.7 - 1.7, 0.4 + k % 2 * 0.5, k % 2 * 1.4)
						* CFrame.Angles(0, k, math.pi / 2 - k * 0.3)
					ghost(Kit.tube(group, 0.5, 1.4, coin, if k == 1 then AMBER else GOLD, STEEL))
				end
			elseif kind == 2 then
				local group = look("laurel", frame)
				for k = 0, 2 do
					local size = Vector3.new(3, 2.4, 3) * (1 - k * 0.18)
					local bush = frame
						* CFrame.new(k * 2 - 2, 0.9, k % 2 * 1.6)
						* CFrame.Angles(0.2, k, 0.15)
					local tint = Color3.fromRGB(112, 158, 88):Lerp(CREAM, k * 0.14)
					ghost(part(group, size, bush, tint, Enum.Material.Grass))
				end
			else
				local slab = frame * CFrame.new(0, 0.7, 0) * CFrame.Angles(0.16, 0, 0.1)
				part(look("shard", frame), Vector3.new(5, 1.5, 3.4), slab, MARBLE, STONE)
			end
		end
	end
	root.Parent = parent
end

return OlympusPlanet
