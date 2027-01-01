--!strict
-- The lobby in the style of the planets: blocks with turf and rock over the plain columns of the
-- island, slabs over the deck, flowers on the terraces. The things are made in Blender, see
-- tools/worlds/lobby.py. What players bump into stays as the server has built it. Only for the eye.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blocks = require(script.Parent.Blocks)
local LobbyMap = require(ReplicatedStorage:WaitForChild("Shared").Util.LobbyMap)
local Models = require(script.Parent.Models)

local Lobby = {}

Lobby.ID = "lobby"

local CELL = LobbyMap.CELL
local PER_FRAME = 40

-- Sizes of the blocks in cells: by thickness the possible lengths, longest first.
type Sizes = { { across: number, along: { number } } }
local TURF: Sizes = { { across = 2, along = { 2 } }, { across = 1, along = { 3, 2, 1 } } }
local ROCK: Sizes = {
	{ across = 4, along = { 4 } },
	{ across = 2, along = { 4, 2 } },
	{ across = 1, along = { 4, 2, 1 } },
}
local VARIANTS: { [string]: number } = { ["1x1"] = 3, ["2x1"] = 2 } -- of the turf
local LOW, HIGH, LOW_MOST = 4, 12, 7 -- heights of the blocks of rock

local SLAB, SMALL, USUAL = 48, 16, 3 -- as in tools/worlds/ground.py
local SINK = 0.08 -- the avenue and the terraces of the labs begin just above the slabs
local PICTURES = { Vector2.new(0, -2), Vector2.new(0, 3) } -- slabs with a galaxy, hidden by nothing

local COVERED = { [LobbyMap.TURF] = true, [LobbyMap.CLIFF] = true, [LobbyMap.RIM] = true }
-- Textures had made the colours of the server darker, smooth blocks are not.
local TURF_SHADE, ROCK_SHADE = 0.4, 0.2
local RIM_GROW = 1.03 -- blocks at the rim stand around the rock that is there

local PLANTS = 190
local HIGHEST_PLANT = 4 -- terrace

-- Covers `wide` x `long` cells with blocks. `put` gets the middle of a block, seen from the corner,
-- its size, and whether it is turned.
local function tile(
	wide: number,
	long: number,
	sizes: Sizes,
	put: (
		x: number,
		z: number,
		along: number,
		across: number,
		turned: boolean
	) -> ()
)
	local function fill(x: number, z: number, width: number, length: number)
		if width < 1 or length < 1 then
			return
		end
		local turned = length > width
		local most, least = math.max(width, length), math.min(width, length)
		for _, size in sizes do
			if size.across > least then
				continue
			end
			for _, along in size.along do
				if along > most then
					continue
				end
				local a, b = along, size.across
				if turned then
					a, b = b, a
				end
				put(x + a / 2, z + b / 2, along, size.across, turned)
				fill(x + a, z, width - a, b)
				fill(x, z + b, width, length - b)
				return
			end
		end
	end
	fill(0, 0, wide, long)
end

-- `dress` puts the things over the buildings; it is called as soon as the floor lies.
function Lobby.build(
	world: Instance,
	folder: Folder,
	share: number,
	alive: () -> boolean,
	dress: () -> ()
)
	local island = world:WaitForChild("Island")
	local rng = Random.new(61)
	local hidden: { BasePart } = {}
	folder.Destroying:Once(function()
		for _, part in hidden do
			part.LocalTransparencyModifier = 0
		end
	end)
	local function hide(part: Instance)
		if part:IsA("BasePart") then
			table.insert(hidden, part)
			part.LocalTransparencyModifier = 1
		end
	end
	local placed = 0
	local function place(name: string, at: CFrame, scale: Vector3): MeshPart?
		local shape = Models.get(name)
		if not shape or not alive() then
			return nil
		end
		placed += 1
		if placed % PER_FRAME == 0 then
			task.wait()
		end
		return if alive() then Blocks.place(shape, folder, at, scale) else nil
	end

	-- Is there more island on all sides of a block?
	local function isInside(middle: Vector3, half: number): boolean
		for dx = -1, 1 do
			for dz = -1, 1 do
				local x, z = middle.X + dx * (half + 4), middle.Z + dz * (half + 4)
				if LobbyMap.levelAt(math.round(x / CELL), math.round(z / CELL)) < 0 then
					return false
				end
			end
		end
		return true
	end

	-- One block of the server becomes one or more blocks of Blender.
	local function cover(part: BasePart)
		local turf, rim = part.Name == LobbyMap.TURF, part.Name == LobbyMap.RIM
		local color =
			part.Color:Lerp(Color3.new(), if turf then TURF_SHADE elseif rim then 0 else ROCK_SHADE)
		local size = part.Size
		-- Deep below the island the columns are larger.
		local wide, long = size.X / CELL, size.Z / CELL
		local grow = if not turf
				and not rim
				and wide % 2 == 0
				and long % 2 == 0
				and part.Position.Y < 0
			then 2
			else 1
		local corner = part.Position + Vector3.new(-size.X, size.Y, -size.Z) / 2
		local low = size.Y <= LOW_MOST
		tile(
			math.round(wide / grow),
			math.round(long / grow),
			if turf then TURF else ROCK,
			function(x, z, along, across, turned)
				local middle = corner + Vector3.new(x, 0, z) * CELL * grow
				if rim and isInside(middle, along * CELL / 2) then
					return
				end
				local quarter = (if turned then 1 else 0) + rng:NextInteger(0, 1) * 2
				local foot = CFrame.new(corner + Vector3.new(x, 0, z) * CELL * grow)
					* CFrame.Angles(0, quarter * math.pi / 2, 0)
				local name, scale = `{along}x{across}`, Vector3.one
				if turf then
					name = `lobby_top{name}_{rng:NextInteger(1, VARIANTS[name] or 1)}`
				else
					name = `lobby_rock{name}_{if low then "low" else "high"}`
					local around = if rim then RIM_GROW else grow
					scale = Vector3.new(around, size.Y / (if low then LOW else HIGH), around)
				end
				local block = place(name, foot, scale)
				if block then
					block.Color = color
					block.CastShadow = part.CastShadow
				end
			end
		)
		if alive() and not rim then
			hide(part)
		end
	end

	-- Slabs where the floor is free, as far as they end on the island.
	local function look(x: number, z: number, half: number): (boolean, boolean)
		local free, inside = false, true
		for dx = -half, half, CELL do
			for dz = -half, half, CELL do
				local level =
					LobbyMap.levelAt(math.round((x + dx) / CELL), math.round((z + dz) / CELL))
				free = free or level == 0
				inside = inside and level >= 0
			end
		end
		return free, inside
	end
	local function lay(name: string, x: number, z: number, turns: number)
		place(name, CFrame.new(x, -SINK, z) * CFrame.Angles(0, turns * math.pi / 2, 0), Vector3.one)
	end
	local many = math.ceil(LobbyMap.HALF_WIDTH / SLAB)
	for i = -many, many do
		for k = -many, many do
			local x, z = i * SLAB, k * SLAB
			local free, inside = look(x, z, SLAB / 2)
			if free and inside then
				local picture = table.find(PICTURES, Vector2.new(i, k)) ~= nil
				lay(
					if picture then "lobby_groundx" else `lobby_ground{rng:NextInteger(1, USUAL)}`,
					x,
					z,
					if picture then 0 else rng:NextInteger(0, 3)
				)
			elseif free then
				for dx = -SMALL, SMALL, SMALL do
					for dz = -SMALL, SMALL, SMALL do
						if look(x + dx, z + dz, SMALL / 2) then
							lay("lobby_groundr", x + dx, z + dz, rng:NextInteger(0, 3))
						end
					end
				end
			end
		end
	end
	if not alive() then
		return
	end
	for _, name in { LobbyMap.DECK, LobbyMap.STRATA } do
		for _, part in island:WaitForChild(name):GetChildren() do
			hide(part)
		end
	end
	dress()

	for _, part in island:GetChildren() do
		if not alive() then
			return
		end
		if part:IsA("BasePart") and COVERED[part.Name] then
			cover(part)
		end
	end

	-- Flowers, grass and stones in small groups on the lower terraces.
	local kinds = { "tuft", "flower1", "tuft", "flower2", "shroom", "tuft", "pebble" }
	local planted = 0
	for index = 1, 900 do
		if planted >= PLANTS * share or not alive() then
			return
		end
		local spot = LobbyMap.ring(index * 2.39996, rng:NextNumber(-0.5, 0.6))
		local level = LobbyMap.levelAt(math.round(spot.X / CELL), math.round(spot.Z / CELL))
		if level < 1 or level > HIGHEST_PLANT then
			continue
		end
		local foot = Vector3.new(spot.X, LobbyMap.LEVELS[level], spot.Z)
		place(
			`lobby_{kinds[index % #kinds + 1]}`,
			CFrame.new(foot) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0),
			Vector3.one * rng:NextNumber(0.9, 1.7)
		)
		planted += 1
	end
end

return table.freeze(Lobby)
