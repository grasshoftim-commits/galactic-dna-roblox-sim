--!strict
-- The ground of the lobby: a floating island of chunky blocks. Terraces with grass climb up to
-- coloured peaks, below hangs a stepped cone of rock. LobbyMap decides about every shape; here
-- equal columns are joined to as few blocks as possible.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local LobbyMap = require(ReplicatedStorage.Shared.Util.LobbyMap)
local Paving = require(script.Parent.Paving)
local Strata = require(script.Parent.Strata)
local TeslaTower = require(script.Parent.TeslaTower)

local Island = {}

type Rect = { column: number, row: number, width: number, length: number, key: number }
type Grid = { [number]: number } -- key by column and row, see at(); missing = nothing there

local CELL, LEVELS = LobbyMap.CELL, LobbyMap.LEVELS
local REACH_X, REACH_Z = LobbyMap.REACH_X, LobbyMap.REACH_Z
local ROW = 1000
local CAP = 2 -- thickness of the coloured tops
local FLOOR = -0.6 -- top of the rock below the plates of the deck

local ARC = Color3.fromRGB(90, 210, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local NEON = Enum.Material.Neon
local PLASTIC = Enum.Material.SmoothPlastic
local ROCK, GRASS = Enum.Material.Rock, Enum.Material.Grass
local SLATE, SNOW_COVER = Enum.Material.Slate, Enum.Material.Snow
local LAST_GRASS = 5 -- terraces above it are bare or covered with snow

-- Tops of the terraces from the floor to the peaks.
local TOPS = {
	Color3.fromRGB(62, 176, 112),
	Color3.fromRGB(70, 196, 118),
	Color3.fromRGB(52, 172, 124),
	Color3.fromRGB(42, 150, 134),
	Color3.fromRGB(44, 130, 158),
	Color3.fromRGB(64, 112, 186),
	Color3.fromRGB(92, 100, 204),
	Color3.fromRGB(122, 104, 218),
	Color3.fromRGB(158, 130, 236),
	Color3.fromRGB(222, 228, 255),
	Color3.fromRGB(236, 242, 255),
	Color3.fromRGB(244, 248, 255),
	Color3.fromRGB(250, 252, 255),
}
-- Bands of rock from the floor to the peaks.
local ROCKS = {
	Color3.fromRGB(44, 104, 128),
	Color3.fromRGB(58, 92, 168),
	Color3.fromRGB(92, 84, 194),
	Color3.fromRGB(136, 98, 212),
	Color3.fromRGB(190, 132, 226),
}
local ROCK_LOW = Color3.fromRGB(74, 60, 128)
local DEEP_TOP, DEEP_END = Color3.fromRGB(66, 54, 118), Color3.fromRGB(34, 28, 74)

-- Undersides of the layers below the floor. The first one follows the outline of the island.
local DEPTHS = { 5, 11, 19, 30, 43, 58, 75, 94, 115, 140 }
local FINE = 1 -- so many layers use the small grid, deeper ones the double
local PLAIN, SNOW, GLOW_A, GLOW_B = 0, 1, 2, 3

local function at(column: number, row: number): number
	return column * ROW + row
end

-- Covers all cells of the grid with rectangles of equal keys. `hidden` cells may be covered, but
-- nobody would see a hole there.
local function merge(grid: Grid, longest: number, hidden: Grid?): { Rect }
	local rects: { Rect } = {}
	local done: { [number]: boolean } = {}
	local function fits(column: number, row: number, width: number, length: number, key: number)
		for c = column, column + width - 1 do
			for r = row, row + length - 1 do
				if grid[at(c, r)] ~= key or done[at(c, r)] then
					return false
				end
			end
		end
		return true
	end
	local function grow(column: number, row: number, key: number, alongFirst: boolean): Rect
		local width, length = 1, 1
		local function widen()
			while width < longest and fits(column + width, row, 1, length, key) do
				width += 1
			end
		end
		if alongFirst then
			widen()
		end
		while length < longest and fits(column, row + length, width, 1, key) do
			length += 1
		end
		widen()
		return { column = column, row = row, width = width, length = length, key = key }
	end
	for row = -REACH_Z, REACH_Z do
		for column = -REACH_X, REACH_X do
			local cell = at(column, row)
			local key = grid[cell]
			if key and not done[cell] and not (hidden and hidden[cell]) then
				local a, b = grow(column, row, key, true), grow(column, row, key, false)
				local best = if a.width * a.length >= b.width * b.length then a else b
				for c = column, column + best.width - 1 do
					for r = row, row + best.length - 1 do
						done[at(c, r)] = true
					end
				end
				table.insert(rects, best)
			end
		end
	end
	return rects
end

local function block(
	parent: Instance,
	rect: Rect,
	cell: number,
	bottom: number,
	top: number,
	color: Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(rect.width * cell, top - bottom, rect.length * cell)
	local middle = Vector3.new(
		(rect.column + (rect.width - 1) / 2) * cell,
		(top + bottom) / 2,
		(rect.row + (rect.length - 1) / 2) * cell
	)
	return Kit.part(parent, size, CFrame.new(middle), color, material or ROCK)
end

-- Textures darken a colour; this one looks on them as it was meant.
local function clear(color: Color3): Color3
	local hue, saturation, value = color:ToHSV()
	return Color3.fromHSV(hue, saturation * 0.95, math.min(value * 1.25, 1))
end

-- A little lighter or darker, so that single blocks can be told apart.
local function shade(random: Random, color: Color3): Color3
	local change = random:NextNumber(-0.09, 0.09)
	return color:Lerp(if change > 0 then WHITE else BLACK, math.abs(change))
end

-- Lower edge of the coloured top of a terrace.
local function capBottom(level: number): number
	return if level <= 1 then FLOOR else LEVELS[level] - math.min(CAP, level * 0.7)
end

-- Peaks that stand above all their neighbours are covered with snow or glow.
local function kindOf(column: number, row: number, level: number): number
	if level < 5 then
		return PLAIN
	end
	for _, step in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		if LobbyMap.levelAt(column + step[1], row + step[2]) > level then
			return PLAIN
		end
	end
	local patch = math.noise(column * 0.37, row * 0.37, 6.2)
	return if patch > 0.24 then GLOW_A elseif patch < -0.24 then GLOW_B else SNOW
end

local function rockAt(share: number): Color3
	local place = 1 + share * (#ROCKS - 1)
	local index = math.min(math.floor(place), #ROCKS - 1)
	return ROCKS[index]:Lerp(ROCKS[index + 1], place - index)
end

local function buildTerraces(folder: Folder)
	local random = Random.new(41)
	local caps: Grid = {}
	for column = -REACH_X, REACH_X do
		for row = -REACH_Z, REACH_Z do
			local level = LobbyMap.levelAt(column, row)
			if level > 0 then
				caps[at(column, row)] = level * 10 + kindOf(column, row, level)
			end
		end
	end
	for _, rect in merge(caps, 5) do
		local level, kind = rect.key // 10, rect.key % 10
		local color = if kind == GLOW_A
			then ARC
			elseif kind == GLOW_B then VIOLET
			elseif kind == SNOW then TOPS[#TOPS]
			else TOPS[level]
		local glows = kind == GLOW_A or kind == GLOW_B
		local cap = block(
			folder,
			rect,
			CELL,
			capBottom(level),
			LEVELS[level],
			if glows then color else shade(random, clear(color)),
			if glows
				then NEON
				elseif kind == SNOW or level >= 10 then SNOW_COVER
				elseif level <= LAST_GRASS then GRASS
				else SLATE
		)
		cap.Name = if glows then "Glow" else LobbyMap.TURF
	end

	-- Bands of rock, two terraces high; a column that ends at the lower one gets half a band.
	for first = 2, #LEVELS, 2 do
		local last = math.min(first + 1, #LEVELS)
		local grid: Grid, hidden: Grid = {}, {}
		for column = -REACH_X, REACH_X do
			for row = -REACH_Z, REACH_Z do
				local own = LobbyMap.levelAt(column, row)
				if own >= first then
					grid[at(column, row)] = math.min(own, last)
					local covered = own > last
						and LobbyMap.levelAt(column + 1, row) >= last
						and LobbyMap.levelAt(column - 1, row) >= last
						and LobbyMap.levelAt(column, row + 1) >= last
						and LobbyMap.levelAt(column, row - 1) >= last
					if covered then
						hidden[at(column, row)] = 1
					end
				end
			end
		end
		local color = rockAt((first - 2) / (#LEVELS - 2))
		for _, rect in merge(grid, 8, hidden) do
			local rock = shade(random, clear(color))
			block(folder, rect, CELL, capBottom(first - 1), capBottom(rect.key), rock).Name =
				LobbyMap.CLIFF
		end
	end
end

local function buildUnderside(folder: Folder)
	local random = Random.new(17)
	local top = FLOOR
	for layer, depth in DEPTHS do
		local cell = if layer <= FINE then CELL else CELL * 2
		local grid: Grid = {}
		for column = -REACH_X, REACH_X do
			for row = -REACH_Z, REACH_Z do
				local x, z = column * cell, row * cell
				local solid = LobbyMap.levelAt(x // CELL, z // CELL) >= 0
				if solid and (layer == 1 or LobbyMap.depthAt(x, z) >= depth) then
					grid[at(column, row)] = 1
				end
			end
		end
		local color = DEEP_TOP:Lerp(DEEP_END, (layer - 1) / (#DEPTHS - 1))
		if layer % 2 == 0 then
			color = color:Lerp(WHITE, 0.1)
		end
		for index, rect in merge(grid, if layer == 1 then 100 else 12) do
			local tint = clear(if layer == 1 then color else shade(random, color))
			local rock = block(folder, rect, cell, -depth, top, tint)
			rock.CastShadow = false
			if layer == 1 then
				rock.Name = LobbyMap.RIM
				rock.Material = PLASTIC
			else
				rock.Name = LobbyMap.CLIFF
				rock.CanCollide = false
				rock.CanQuery = false
			end
			-- Crystals hang from some of the lowest blocks.
			if layer > 3 and index % 4 == 0 then
				local tall = random:NextNumber(10, 20)
				local below = rock.Position - Vector3.new(0, rock.Size.Y / 2 + tall / 2 - 2, 0)
				local size = Vector3.new(4, tall, 4)
				Kit.trim(
					folder,
					size,
					CFrame.new(below),
					if index % 8 == 0 then VIOLET else ARC,
					NEON
				)
			end
		end
		top = -depth
	end
end

-- Chunks that have broken off, around and below the island.
local function buildChunks(folder: Folder)
	local random = Random.new(5)
	for i = 1, 18 do
		local reach = random:NextNumber(1.1, 1.3)
		local spot = LobbyMap.ring(i / 18 * math.pi * 2, 1) * reach
		local size = random:NextNumber(9, 20)
		local centre = CFrame.new(spot - Vector3.new(0, random:NextNumber(8, 60), 0))
			* CFrame.Angles(0, random:NextInteger(0, 3) * math.rad(15), 0)
		local rock = clear(shade(random, ROCK_LOW))
		local skin = Kit.look(folder, `lobby_chunk{i % 2 + 1}`, centre, Vector3.one * size / 10)
		local function piece(
			width: number,
			height: number,
			y: number,
			color: Color3,
			material: Enum.Material?
		)
			Kit.trim(
				skin,
				Vector3.new(width, height, width * 0.85) * size,
				centre * CFrame.new(0, y * size, 0),
				color,
				material or ROCK
			)
		end
		piece(1, 0.16, 0.38, clear(TOPS[i % 4 + 1]), GRASS)
		piece(1, 0.4, 0.1, rock)
		piece(0.66, 0.4, -0.3, rock:Lerp(BLACK, 0.15))
		piece(0.32, 0.4, -0.7, rock:Lerp(BLACK, 0.3))
	end
end

-- Plates everywhere where the ground is flat; the first terraces simply lie on top of them.
local function buildDeck(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = LobbyMap.DECK
	folder.Parent = root
	local width, length = LobbyMap.HALF_WIDTH * 2, LobbyMap.SOUTH + 24 - LobbyMap.NORTH
	local start = CFrame.new(0, 0.03, LobbyMap.NORTH)
	Paving.lay(folder, start, width, length, Paving.DECK, 11, function(x, z)
		for _, dx in { -6, 0, 6 } do
			for _, dz in { -6, 0, 6 } do
				local column = math.round((x + dx) / CELL)
				local row = math.round((z + dz + LobbyMap.NORTH) / CELL)
				if LobbyMap.levelAt(column, row) == 0 then
					return false
				end
			end
		end
		return true
	end)
end

local function nearTower(spot: Vector3): boolean
	for _, coil in LobbyMap.COILS do
		if (Vector3.new(coil.x, 0, coil.z) - spot).Magnitude < coil.radius + 5 then
			return true
		end
	end
	return false
end

local function buildTree(root: Folder, foot: Vector3, size: number, kind: number, color: Color3)
	local folder = Kit.look(
		root,
		`lobby_tree{kind}`,
		CFrame.new(foot) * CFrame.Angles(0, foot.X + foot.Z, 0),
		Vector3.one * size
	)
	local function box(
		width: number,
		height: number,
		y: number,
		tint: Color3,
		material: Enum.Material
	)
		local middle = CFrame.new(foot + Vector3.new(0, y, 0) * size)
		Kit.part(folder, Vector3.new(width, height, width) * size, middle, clear(tint), material)
	end
	box(1.1, 4, 2, Color3.fromRGB(96, 66, 104), Enum.Material.Wood)
	box(5, 2.2, 4.6, color, GRASS)
	box(3.6, 1.8, 6.6, color:Lerp(WHITE, 0.12), GRASS)
	box(1.8, 1.4, 8.2, color:Lerp(WHITE, 0.25), GRASS)
end

local function buildCrystal(root: Folder, foot: Vector3, random: Random, color: Color3)
	local folder = Kit.look(
		root,
		`lobby_crystal{if color == ARC then 1 else 2}`,
		CFrame.new(foot + Vector3.yAxis * 0.5) * CFrame.Angles(0, foot.X, 0)
	)
	for i = 1, 4 do
		local tall = if i == 1 then random:NextNumber(9, 14) else random:NextNumber(4, 8)
		local lean = if i == 1 then 0.08 else random:NextNumber(0.3, 0.6)
		local place = CFrame.new(foot)
			* CFrame.Angles(0, i / 3 * math.pi * 2 + foot.X, 0)
			* CFrame.Angles(lean, 0, 0)
			* CFrame.new(0, tall * 0.42, 0)
		local size = Vector3.new(tall * 0.24, tall, tall * 0.24)
		local lit = i % 2 == 1
		local tint = if lit then color else color:Lerp(WHITE, 0.45)
		Kit.part(folder, size, place, tint, if lit then NEON else PLASTIC).CastShadow = false
	end
end

-- Block trees on the grass, crystals on the rock above it.
local function buildPlants(folder: Folder)
	local random = Random.new(23)
	local leaves = {
		Color3.fromRGB(50, 205, 150),
		Color3.fromRGB(236, 96, 190),
		Color3.fromRGB(70, 190, 230),
	}
	local trees, crystals = 0, 0
	for index = 1, 220 do
		local angle = index * 2.39996
		local raw = LobbyMap.ring(angle, random:NextNumber(-0.25, 0.75))
		local column, row = math.round(raw.X / CELL), math.round(raw.Z / CELL)
		local level = LobbyMap.levelAt(column, row)
		local spot = Vector3.new(column * CELL, 0, row * CELL)
		if level < 1 or nearTower(spot) or (spot.Z > 0 and math.abs(spot.X) < 68) then
			continue
		end
		local foot = spot + Vector3.new(0, LEVELS[level], 0)
		if level <= 4 and trees < 34 then
			trees += 1
			local kind = index % #leaves + 1
			buildTree(folder, foot, random:NextNumber(0.9, 1.5), kind, leaves[kind])
		elseif level >= 4 and crystals < 26 then
			crystals += 1
			local color = if index % 2 == 0 then ARC else VIOLET
			buildCrystal(folder, foot - Vector3.new(0, 0.6, 0), random, color)
		end
	end
end

function Island.build(root: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Island"
	buildTerraces(folder)
	local strata = Instance.new("Folder")
	strata.Name = LobbyMap.STRATA
	Strata.add(folder, Vector3.zero, 71, strata)
	strata.Parent = folder
	buildUnderside(folder)
	buildChunks(folder)
	buildDeck(folder)
	buildPlants(folder)
	for index, coil in LobbyMap.COILS do
		TeslaTower.build(folder, LobbyMap.footOf(coil), coil.radius, coil.height, index)
	end
	folder.Parent = root
end

return Island
