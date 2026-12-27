--!strict
-- The ground of the lobby: a floating island made of terrain with a ridge around the labs, Tesla
-- coils on top, crystals on the slopes and chunks of rock that break off underneath.
-- LobbyMap decides about every shape.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)
local LobbyMap = require(ReplicatedStorage.Shared.Util.LobbyMap)
local Paving = require(script.Parent.Paving)
local TeslaCoil = require(script.Parent.TeslaCoil)

local Island = {}

local ARC = Color3.fromRGB(90, 210, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local BLUE = Color3.fromRGB(60, 120, 255)
local ROCK = Color3.fromRGB(62, 52, 118)
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local SLATE = Enum.Material.Slate
local CLIFF = Enum.Material.Rock
local GRASS = Enum.Material.LeafyGrass
local AIR = Enum.Material.Air

local VOXEL = 4
local HALF_X, NORTH, SOUTH = 240, -288, 256
local BOTTOM, TOP = -176, 112
local SLAB = 32 -- rows of voxels that are written at once
-- The terrain hides below the plates of the deck. Far away it is drawn coarsely and would show
-- through them, so it lies deeper wherever it is not needed.
local UNDER_DECK, DEEP = -4, -18

local function groundAt(x: number, z: number): number
	local beyond = LobbyMap.edge(x, z) + LobbyMap.FOOT
	if beyond < 0 then
		return math.max(DEEP, UNDER_DECK + beyond)
	end
	return UNDER_DECK * (1 - math.min(beyond / 8, 1)) + LobbyMap.heightAt(x, z)
end

local function buildTerrain()
	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(SLATE, ROCK)
	terrain:SetMaterialColor(CLIFF, Color3.fromRGB(70, 58, 130))
	terrain:SetMaterialColor(GRASS, Color3.fromRGB(58, 78, 138))

	local columns, layers = HALF_X * 2 / VOXEL, (TOP - BOTTOM) / VOXEL
	local rows = (SOUTH - NORTH) / VOXEL
	for first = 0, rows - 1, SLAB do
		local count = math.min(SLAB, rows - first)
		local materials: { { { Enum.Material } } } = table.create(columns)
		local fill: { { { number } } } = table.create(columns)
		for i = 1, columns do
			materials[i], fill[i] = table.create(layers), table.create(layers)
			for j = 1, layers do
				materials[i][j] = table.create(count, AIR)
				fill[i][j] = table.create(count, 0)
			end
			local x = -HALF_X + (i - 0.5) * VOXEL
			for k = 1, count do
				local z = NORTH + (first + k - 0.5) * VOXEL
				if LobbyMap.across(x, z) >= 1 then
					continue
				end
				local top, bottom = groundAt(x, z), -LobbyMap.depthAt(x, z)
				local slope = math.max(
					math.abs(groundAt(x + VOXEL, z) - top),
					math.abs(groundAt(x, z + VOXEL) - top)
				) / VOXEL
				local surface = if slope < 0.5 then GRASS elseif slope < 0.85 then SLATE else CLIFF
				for j = 1, layers do
					local y = BOTTOM + (j - 0.5) * VOXEL
					local share = math.clamp(math.min(top - y, y - bottom) / VOXEL + 0.5, 0, 1)
					if share > 0 then
						fill[i][j][k] = share
						materials[i][j][k] = if y > top - VOXEL * 1.5
							then surface
							elseif math.noise(x / 40, y / 14, z / 40) > 0.1 then CLIFF
							else SLATE
					end
				end
			end
		end
		local from = NORTH + first * VOXEL
		local region = Region3.new(
			Vector3.new(-HALF_X, BOTTOM, from),
			Vector3.new(HALF_X, TOP, from + count * VOXEL)
		)
		terrain:WriteVoxels(region, VOXEL, materials, fill)
	end

	-- Chunks that have broken off below the island.
	local random = Random.new(5)
	for i = 1, 16 do
		local angle = i * 2.4
		local reach = random:NextNumber(0.35, 1.05)
		local at = LobbyMap.ring(angle, 1) * reach
		local deep = if reach < 0.9 then LobbyMap.depthAt(at.X, at.Z) else 0
		local size = random:NextNumber(6, 13)
		local centre = at - Vector3.new(0, deep + size + random:NextNumber(12, 40), 0)
		terrain:FillBall(centre, size, if i % 3 == 0 then CLIFF else SLATE)
		terrain:FillBall(centre - Vector3.new(size * 0.3, size, 0), size * 0.6, SLATE)
	end
end

-- Rounded steel deck with plates; the foot of the ridge covers its edge.
local function buildDeck(folder: Folder)
	local width = LobbyMap.HALF_WIDTH
	local north, south = LobbyMap.NORTH_RADIUS, LobbyMap.SOUTH_RADIUS
	local function box(halfWidth: number, from: number, to: number)
		local size = Vector3.new(halfWidth * 2, 3.7, to - from)
		Kit.part(folder, size, CFrame.new(0, -2.15, (from + to) / 2), Kit.DARK, STEEL)
	end
	box(width, LobbyMap.NORTH + north, LobbyMap.SOUTH - south)
	box(width - north, LobbyMap.NORTH, LobbyMap.NORTH + north)
	box(width - south, LobbyMap.SOUTH - south, LobbyMap.SOUTH)
	for _, side in { -1, 1 } do
		local a = Vector3.new(side * (width - north), -2.17, LobbyMap.NORTH + north)
		local b = Vector3.new(side * (width - south), -2.17, LobbyMap.SOUTH - south)
		Kit.disc(folder, north, 3.7, a, Kit.DARK, STEEL)
		Kit.disc(folder, south, 3.7, b, Kit.DARK, STEEL)
	end
	local start = CFrame.new(0, 0.03, LobbyMap.NORTH)
	local length = LobbyMap.SOUTH - LobbyMap.NORTH
	Paving.lay(folder, start, width * 2, length, Paving.DECK, 11, function(x, z)
		return LobbyMap.edge(x, z + LobbyMap.NORTH) > 2
	end)

	-- Line of light along the foot of the ridge, wherever no lab stands.
	local count = 120
	local last = LobbyMap.ring(0, -0.03)
	for i = 1, count do
		local point = LobbyMap.ring(i / count * math.pi * 2, -0.03)
		local middle = (last + point) / 2
		if math.abs(middle.X) < 150 then
			local up = Vector3.new(0, 0.1, 0)
			Kit.beam(folder, last + up, point + up, 0.5, if i % 4 == 0 then VIOLET else BLUE, NEON)
		end
		last = point
	end
end

-- Invisible wall behind the peaks: nobody should fall off the island by accident.
local function buildWall(folder: Folder)
	local count = 60
	local last = LobbyMap.ring(0, 0.88)
	for i = 1, count do
		local point = LobbyMap.ring(i / count * math.pi * 2, 0.88)
		local middle = (last + point) / 2
		local wall = Kit.part(
			folder,
			Vector3.new(1, 170, (point - last).Magnitude + 1),
			CFrame.lookAt(middle, point) + Vector3.new(0, 75, 0),
			Kit.METAL
		)
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
		last = point
	end
end

local function buildCrystals(folder: Folder)
	local random = Random.new(23)
	local colors = { ARC, VIOLET, Color3.fromRGB(120, 150, 255) }
	for index = 1, 38 do
		local spot = LobbyMap.ring(index / 38 * math.pi * 2, random:NextNumber(0.1, 0.62))
		local free = true
		for _, coil in LobbyMap.COILS do
			free = free and (Vector3.new(coil.x, 0, coil.z) - spot).Magnitude > coil.radius * 2
		end
		if not free then
			continue
		end
		local foot = spot + Vector3.new(0, LobbyMap.heightAt(spot.X, spot.Z) - 0.8, 0)
		for i = 1, 5 do
			local tall = random:NextNumber(4, 11)
			local at = CFrame.new(foot)
				* CFrame.Angles(0, i / 5 * math.pi * 2, 0)
				* CFrame.Angles(random:NextNumber(0.1, 0.6), 0, 0)
				* CFrame.new(0, tall * 0.4, 0)
			local lit = i % 2 == 0
			local shard = Kit.part(
				folder,
				Vector3.new(tall * 0.2, tall, tall * 0.2),
				at,
				colors[index % 3 + 1],
				if lit then NEON else Enum.Material.Glass
			)
			shard.Transparency = if lit then 0.1 else 0.3
			shard.CastShadow = false
		end
	end
end

function Island.build(root: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Island"
	buildTerrain()
	buildDeck(folder)
	buildWall(folder)
	buildCrystals(folder)
	for index, coil in LobbyMap.COILS do
		-- Sunk in a little: the surface of the terrain is not exact.
		local foot = LobbyMap.footOf(coil) - Vector3.new(0, 0.7, 0)
		local glow = if (index - 1) // 2 % 3 == 1 then VIOLET else ARC
		TeslaCoil.build(folder, foot, coil.radius, coil.height, glow)
	end
	folder.Parent = root
end

return Island
