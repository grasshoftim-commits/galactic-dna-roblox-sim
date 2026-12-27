--!strict
-- Reads the brick grids of the creatures. Shared.Bricks has one module per creature; it was made
-- from the textured meshes and maps the name of every mesh to a line of text:
--   "cx cy cz nx ny nz sx sy sz|cells"
-- c: first cell, n: number of cells, s: size of the smooth mesh. The cells run along x, then y,
-- then z: a letter is a colour of the palette, "." is empty, a number in front repeats it.

local Creatures = require(script.Parent.Creatures)

local Folder = script.Parent:WaitForChild("Bricks")

export type Creature = {
	width: number, -- of one brick, in the units of the smooth mesh
	palette: { string }, -- hex colours
	glow: { number }, -- colours that shine
	pieces: { [string]: string },
}

export type Grid = {
	x: number,
	y: number,
	z: number,
	corner: Vector3,
	size: Vector3,
	width: number,
	height: number,
	palette: { Color3 },
	glow: { [number]: boolean },
	cells: { number }, -- 0 is empty
}

local FLATNESS = 0.85 -- height of a brick, in widths

local BrickGrid = {}

local owners: { [string]: Creature }? = nil

local function index(): { [string]: Creature }
	local known = owners
	if known then
		return known
	end
	local map: { [string]: Creature } = {}
	for _, module in Folder:GetChildren() do
		if module:IsA("ModuleScript") then
			local creature = (require :: any)(module) :: Creature
			for name in creature.pieces do
				map[name] = creature
			end
		end
	end
	owners = map
	return map
end

function BrickGrid.has(name: string): boolean
	return index()[name] ~= nil
end

-- Cells on three sides of the box around the piece, without reading the whole grid.
function BrickGrid.sides(name: string): number
	local creature = index()[name]
	local x, y, z = (if creature then creature.pieces[name] else ""):match(
		"^%S+ %S+ %S+ (%d+) (%d+) (%d+)"
	)
	local nx, ny, nz = tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0
	return nx * ny + ny * nz + nx * nz
end

-- Rarity of the first creature that has this piece.
local tiers: { [string]: number } = {}
for _, def in Creatures.LIST do
	for _, entry in def.body do
		local mesh = (entry[1] :: string):match("^Mesh:(.+)$")
		if mesh and not tiers[mesh] then
			tiers[mesh] = def.tier
		end
	end
end

local TOOTH, GUM, HORN =
	Color3.fromRGB(245, 240, 215), Color3.fromRGB(14, 8, 14), Color3.fromRGB(38, 32, 46)
local EYES = { -- by rarity
	Color3.fromRGB(255, 210, 60),
	Color3.fromRGB(255, 170, 40),
	Color3.fromRGB(255, 120, 30),
	Color3.fromRGB(255, 60, 30),
	Color3.fromRGB(255, 35, 35),
	Color3.fromRGB(255, 25, 60),
	Color3.fromRGB(120, 240, 255),
	Color3.fromRGB(215, 110, 255),
	Color3.fromRGB(255, 255, 255),
}

-- Every brick takes the colour most of its neighbours have: clear areas like on a real model
-- instead of the speckles of the texture. Fewer changes of colour need less memory, too.
local function calm(grid: Grid, passes: number)
	local rows, layer = grid.x, grid.x * grid.y
	local offsets = { 1, -1, rows, -rows, layer, -layer }
	local votes: { [number]: number } = {}
	for _ = 1, passes do
		local old = table.clone(grid.cells)
		for slot, own in old do
			if own > 0 then
				table.clear(votes)
				votes[own] = 1
				local best = own
				for _, offset in offsets do
					local color = old[slot + offset]
					if color and color > 0 then
						votes[color] = (votes[color] or 0) + 1
						if votes[color] > votes[best] then
							best = color
						end
					end
				end
				grid.cells[slot] = best
			end
		end
	end
end

-- Makes a creature look dangerous: darker colours, slanted glowing eyes and a jagged mouth on the
-- head, horns and spikes on the back. The front is -Z. Rarer creatures get more and longer ones.
local function menace(grid: Grid, name: string, tier: number, coarse: boolean): Grid
	for slot, own in grid.palette do
		if not grid.glow[slot] then
			local h, s, v = own:ToHSV()
			grid.palette[slot] = Color3.fromHSV(h, math.min(s * 1.2, 1), v * 0.82)
		end
	end
	local isHead = name:find("head", 1, true) ~= nil
	local isBody = not isHead and name:find("body", 1, true) ~= nil
	if not isHead and not isBody then
		return grid
	end

	-- Room for whatever sticks out.
	local side, front, top = if isHead then 5 else 0, 1, 12
	local nx, ny, nz = grid.x + side * 2, grid.y + top, grid.z + front
	local cells = table.create(nx * ny * nz, 0)
	local function at(x: number, y: number, z: number): number
		return (z * ny + y) * nx + x + 1
	end
	for z = 0, grid.z - 1 do
		for y = 0, grid.y - 1 do
			for x = 0, grid.x - 1 do
				cells[at(x + side, y, z + front)] = grid.cells[(z * grid.y + y) * grid.x + x + 1]
			end
		end
	end
	local palette = grid.palette
	local function color(value: Color3, glows: boolean): number
		table.insert(palette, value)
		grid.glow[#palette] = if glows then true else nil
		return #palette
	end
	local function set(x: number, y: number, z: number, value: number)
		if x >= 0 and x < nx and y >= 0 and y < ny and z >= 0 and z < nz then
			cells[at(x, y, z)] = value
		end
	end
	local function highest(x: number, z: number): number?
		for y = grid.y - 1, 0, -1 do
			if x >= 0 and x < nx and cells[at(x, y, z)] > 0 then
				return y
			end
		end
		return nil
	end
	local function foremost(x: number, y: number): number?
		for z = 0, nz - 1 do
			if x >= 0 and x < nx and y >= 0 and cells[at(x, y, z)] > 0 then
				return z
			end
		end
		return nil
	end
	local light = EYES[math.min(tier, #EYES)]
	local horn = color(HORN, false)
	local eye = color(light, true)
	-- From far away shining tips would be big lumps.
	local tip = if coarse then horn else eye
	local middle = side + (grid.x - 1) / 2

	if isBody then
		-- A comb of spikes along the back.
		local tall = math.clamp(tier // 2 + 1, 1, 5)
		for z = front + 1, nz - 2, 3 do
			for _, x in if grid.x % 2 == 1 then { middle } else { middle - 0.5, middle + 0.5 } do
				local y = highest(x, z)
				if y and y >= grid.y * 0.55 then
					for i = 1, tall do
						local value = if i == tall and tier >= 5 then tip else horn
						set(x, y + i, z + i // 2, value)
						if i == 1 then
							set(x, y + 1, z + 1, horn)
						end
					end
				end
			end
		end
	else
		local width = grid.x / 2
		-- Slanted eyes with a dark brow. They sit where the face reaches farthest to the front.
		local black, tooth = color(GUM, false), color(TOOTH, false)
		local best, eyeY = math.huge, math.floor(grid.y * 0.6)
		for y = math.floor(grid.y * 0.45), math.floor(grid.y * 0.7) do
			local z = foremost(math.round(middle), y)
			if z and z <= best then
				best, eyeY = z, y
			end
		end
		local long = math.clamp(math.round(width * 0.28), 2, 4)
		for _, sign in { -1, 1 } do
			for i = 1, long do
				local x = math.round(middle + sign * (i + 1.5))
				local y = eyeY + (i - 1) // 2
				local z = foremost(x, y)
				if z then
					set(x, y, z, eye)
					if coarse then
						set(x, y, z + 1, eye)
					end
					set(x, y + 1, math.min(foremost(x, y + 1) or z, z), black)
				end
			end
		end
		-- Two rows of teeth that bite into each other.
		local mouthY = math.max(eyeY - math.max(3, math.round(grid.y * 0.24)), 1)
		local reach = math.clamp(math.round(width * 0.45), 2, 6)
		for x = math.round(middle) - reach, math.round(middle) + reach do
			local upper, lower = foremost(x, mouthY), foremost(x, mouthY - 1)
			local odd = (x - math.round(middle)) % 2 == 0
			if upper and upper < nz / 2 then
				set(x, mouthY, upper, if odd then tooth else black)
			end
			if lower and lower < nz / 2 then
				set(x, mouthY - 1, lower, if odd then black else tooth)
			end
		end
		-- Horns that bend outwards and up.
		if tier >= 2 then
			local tall = math.min(tier + 1, 10)
			local z = front + math.floor(grid.z * 0.5)
			for _, sign in { -1, 1 } do
				local x = math.round(middle + sign * width * 0.42)
				local y = highest(x, z)
				for i = 1, if y then tall else 0 do
					local out = math.min(i, 4) - math.max(i - 6, 0)
					local value = if i > tall - tier // 3 and tier >= 4 then tip else horn
					for deep = 0, if i <= tall / 2 then 1 else 0 do
						set(x + sign * out, (y :: number) + i, z + deep, value)
						set(x + sign * (out - 1), (y :: number) + i, z + deep, value)
					end
				end
			end
		end
	end
	grid.x, grid.y, grid.z = nx, ny, nz
	grid.corner -= Vector3.new(side, 0, front)
	grid.cells = cells
	return grid
end

-- The same shape out of bricks that are twice as large, for creatures far away.
-- `eye`: a colour that must not get lost.
local function coarsen(grid: Grid, eye: number?): Grid
	local nx, ny, nz = math.ceil(grid.x / 2), math.ceil(grid.y / 2), math.ceil(grid.z / 2)
	local cells = table.create(nx * ny * nz, 0)
	local votes: { [number]: number } = {}
	for z = 0, nz - 1 do
		for y = 0, ny - 1 do
			for x = 0, nx - 1 do
				table.clear(votes)
				local filled, best = 0, 0
				for i = 0, 7 do
					local fx, fy, fz = x * 2 + i % 2, y * 2 + i // 2 % 2, z * 2 + i // 4
					if fx < grid.x and fy < grid.y and fz < grid.z then
						local color = grid.cells[(fz * grid.y + fy) * grid.x + fx + 1]
						if color > 0 then
							filled += 1
							votes[color] = (votes[color] or 0) + (if color == eye then 4 else 1)
							if best == 0 or votes[color] > votes[best] then
								best = color
							end
						end
					end
				end
				if filled >= 3 or (best > 0 and best == eye) then
					cells[(z * ny + y) * nx + x + 1] = best
				end
			end
		end
	end
	grid.x, grid.y, grid.z = nx, ny, nz
	grid.corner = (grid.corner + Vector3.one * 0.5) / 2
	grid.width *= 2
	grid.height *= 2
	grid.cells = cells
	return grid
end

function BrickGrid.get(name: string, coarse: boolean?): Grid?
	local creature = index()[name]
	if not creature then
		return nil
	end
	local head, text = creature.pieces[name]:match("^(.-)|(.*)$")
	local numbers: { number } = {}
	for value in (head or ""):gmatch("%S+") do
		table.insert(numbers, tonumber(value) or 0)
	end
	local cells: { number } = {}
	for count, letter in (text or ""):gmatch("(%d*)([%a%.])") do
		local color = if letter == "." then 0 else letter:byte() - 96
		for _ = 1, tonumber(count) or 1 do
			table.insert(cells, color)
		end
	end
	assert(#numbers == 9 and #cells == numbers[4] * numbers[5] * numbers[6], `broken grid {name}`)

	local palette: { Color3 }, glow: { [number]: boolean } = {}, {}
	for _, hex in creature.palette do
		table.insert(palette, Color3.fromHex(hex))
	end
	for _, color in creature.glow do
		glow[color] = true
	end
	local grid: Grid = {
		x = numbers[4],
		y = numbers[5],
		z = numbers[6],
		corner = Vector3.new(numbers[1], numbers[2], numbers[3]),
		size = Vector3.new(numbers[7], numbers[8], numbers[9]),
		width = creature.width,
		height = creature.width * FLATNESS,
		palette = palette,
		glow = glow,
		cells = cells,
	}
	local tier = tiers[name]
	calm(grid, 2)
	local plain = #palette
	if tier then
		grid = menace(grid, name, tier, coarse == true)
	end
	-- The eyes are the second colour that `menace` adds.
	return if coarse then coarsen(grid, plain + 2) else grid
end

return BrickGrid
