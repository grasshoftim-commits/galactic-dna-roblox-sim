--!strict
-- Creatures without a smooth mesh as a few large, plain parts: for the small pictures in the menus and
-- for devices that cannot build bricks. Made from the same grids as the bricks; every piece only once.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BrickGrid = require(Shared.BrickGrid)

-- Size and offset are shares of the size of the piece.
export type Block = { size: Vector3, offset: Vector3, color: Color3, glows: boolean }

local ALONG = 18 -- blocks along the longest side of a creature
local COARSEST, COARSEST_FACE = 4, 2 -- cells that become one block; the face needs smaller ones
local FILLED = 0.3 -- share of the cells that makes a block
local ALIKE = 0.19 -- colours closer than this become one
local EYE_VOTES, GLOW_VOTES = 4, 1.5
local BUDGET = 0.004 -- seconds of work without a break

local BrickBlocks = {}

local cache: { [string]: { Block } } = {}
local frameStart = 0

function BrickBlocks.pause()
	if os.clock() - frameStart > BUDGET then
		task.wait()
		frameStart = os.clock()
	end
end

-- Cells per block for a piece of this size on a creature that is `longest` units long.
function BrickBlocks.step(mesh: string, size: Vector3, longest: number): number
	local width, own = BrickGrid.measures(mesh)
	local step = math.round(longest / ALONG / (width * size.Y / own.Y))
	local isFace = mesh:find("head", 1, true) or mesh:find("skull", 1, true)
	return math.clamp(step, 1, if isFace then COARSEST_FACE else COARSEST)
end

-- What `tint` does to a colour, like on the bricks.
function BrickBlocks.tinted(own: Color3, glows: boolean, tint: Color3?): Color3
	if not tint then
		return own
	elseif glows then
		return own:Lerp(tint, 0.5)
	end
	return Color3.new(own.R * tint.R, own.G * tint.G, own.B * tint.B)
end

-- Maps every colour to the first one that looks nearly the same, so that blocks can be larger.
local function simplify(grid: BrickGrid.Grid): { number }
	local map: { number } = {}
	for index, color in grid.palette do
		map[index] = index
		for other = 1, index - 1 do
			local known = grid.palette[other]
			local away = Vector3.new(color.R - known.R, color.G - known.G, color.B - known.B)
			if
				map[other] == other
				and index ~= grid.eye
				and grid.glow[index] == grid.glow[other]
				and away.Magnitude < ALIKE
			then
				map[index] = other
				break
			end
		end
	end
	return map
end

local function build(grid: BrickGrid.Grid, step: number, rest: () -> ()): { Block }
	local map = simplify(grid)
	local nx, ny = math.ceil(grid.x / step), math.ceil(grid.y / step)
	local nz = math.ceil(grid.z / step)
	local total, layer = nx * ny * nz, nx * ny
	local votes: { [number]: { [number]: number } } = {}
	local counts = table.create(total, 0)
	for index, color in grid.cells do
		if color > 0 then
			local at = index - 1
			local x = at % grid.x // step
			local y = at // grid.x % grid.y // step
			local z = at // (grid.x * grid.y) // step
			local key = 1 + x + y * nx + z * layer
			local cell = votes[key]
			if not cell then
				cell = {}
				votes[key] = cell
			end
			local tone = map[color]
			local weight = if tone == grid.eye
				then EYE_VOTES
				elseif grid.glow[tone] then GLOW_VOTES
				else 1
			cell[tone] = (cell[tone] or 0) + weight
			counts[key] += 1
		end
		if index % 1500 == 0 then
			rest()
		end
	end

	local least = FILLED * step ^ 3
	if math.min(grid.x, grid.y, grid.z) < step * 2.5 then
		least /= 2.5 -- thin wings and legs would vanish
	end
	local cells = table.create(total, 0)
	for key, cell in votes do
		if counts[key] >= least then
			local best, most = 0, 0
			for tone, count in cell do
				if count > most or (count == most and tone < best) then
					best, most = tone, count
				end
			end
			cells[key] = best
		end
	end
	rest()

	-- Nobody sees the colour of a cell inside, so it may belong to any block.
	local hidden = table.create(total, false)
	for z = 1, nz - 2 do
		for y = 1, ny - 2 do
			for x = 1, nx - 2 do
				local key = 1 + x + y * nx + z * layer
				hidden[key] = cells[key] > 0
					and cells[key - 1] > 0
					and cells[key + 1] > 0
					and cells[key - nx] > 0
					and cells[key + nx] > 0
					and cells[key - layer] > 0
					and cells[key + layer] > 0
			end
		end
	end

	local blocks: { Block } = {}
	local used = table.create(total, false)
	local unit = Vector3.new(grid.width, grid.height, grid.width)
	for z = 0, nz - 1 do
		rest()
		for y = 0, ny - 1 do
			for x = 0, nx - 1 do
				local first = 1 + x + y * nx + z * layer
				local tone = cells[first]
				if tone == 0 or used[first] or hidden[first] then
					continue
				end
				-- Is everything free from the first cell on, for so many cells along every axis?
				local function fits(from: number, long: number, tall: number): boolean
					for row = 0, tall - 1 do
						for i = 0, long - 1 do
							local key = from + row * nx + i
							if used[key] or not (cells[key] == tone or hidden[key]) then
								return false
							end
						end
					end
					return true
				end
				local long, tall, deep = 1, 1, 1
				while x + long < nx and fits(first + long, 1, 1) do
					long += 1
				end
				while y + tall < ny and fits(first + tall * nx, long, 1) do
					tall += 1
				end
				while z + deep < nz and fits(first + deep * layer, long, tall) do
					deep += 1
				end
				for l = 0, deep - 1 do
					for row = 0, tall - 1 do
						for i = 0, long - 1 do
							used[first + l * layer + row * nx + i] = true
						end
					end
				end
				local size = Vector3.new(long, tall, deep) * step
				local middle = grid.corner + Vector3.new(x, y, z) * step + (size - Vector3.one) / 2
				table.insert(blocks, {
					size = size * unit / grid.size,
					offset = middle * unit / grid.size,
					color = grid.palette[tone],
					glows = grid.glow[tone] == true,
				})
			end
		end
	end
	return blocks
end

-- Blocks of a piece. The first time takes a while; `rest` may yield during the work.
function BrickBlocks.get(mesh: string, step: number, rest: (() -> ())?): { Block }
	local key = `{mesh}/{step}`
	local known = cache[key]
	if known then
		return known
	end
	local pause = rest or function() end
	local grid = BrickGrid.get(mesh, nil, pause)
	assert(grid, `no bricks for {mesh}`)
	local blocks = build(grid, step, pause)
	cache[key] = blocks
	return blocks
end

return BrickBlocks
