--!strict
-- Reads the brick grids of the creatures. Shared.Bricks has one module per creature; it was made
-- from the textured meshes or, for the newer planets, sculpted without any mesh. It maps the name of every mesh to a line of text:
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
	-- Sculpted creatures only:
	exact: boolean?, -- the palette is final, no darker colours
	face: number?, -- colour of the eyes that it has already, so it needs no others
	horn: string?, -- hex colours of what `menace` adds
	ridge: string?,
	eye: string?,
	hornless: boolean?, -- neither horns nor spikes, it has its own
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
	eye: number?, -- colour of the eyes, must not get lost in a smaller copy
	cells: { number }, -- 0 is empty
}

local FLATNESS = 0.85 -- height of a brick, in widths
local FINE = 1.7 -- cells of the workshop in the unit that eyes, teeth and horns are measured in

-- Called again and again during the work, so that whoever wants a grid can spread it over frames.
type Rest = () -> ()
local REST_EVERY = 1500 -- cells

local function keepGoing() end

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
local RIDGE = Color3.fromRGB(92, 80, 104)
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
local function calm(grid: Grid, passes: number, rest: Rest)
	local rows, layer = grid.x, grid.x * grid.y
	local offsets = { 1, -1, rows, -rows, layer, -layer }
	local votes: { [number]: number } = {}
	for _ = 1, passes do
		local old = table.clone(grid.cells)
		for slot, own in old do
			if slot % REST_EVERY == 0 then
				rest()
			end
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

-- Makes a creature look dangerous: darker colours, slanted glowing eyes with a pupil and a brow, a
-- jagged mouth on the head, curved horns and spikes on the back. The front is -Z. Rarer creatures
-- get more and longer ones. All lengths are in cells, times FINE.
local function menace(grid: Grid, name: string, tier: number, look: Creature, rest: Rest): Grid
	for slot, own in grid.palette do
		if not grid.glow[slot] and not look.exact then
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
	local side = if isHead then math.ceil(5.5 * FINE) else 0
	local front, top = math.ceil(FINE) + 1, math.ceil(12 * FINE)
	local nx, ny, nz = grid.x + side * 2, grid.y + top, grid.z + front * 2
	local cells = table.create(nx * ny * nz, 0)
	local function at(x: number, y: number, z: number): number
		return (z * ny + y) * nx + x + 1
	end
	for z = 0, grid.z - 1 do
		rest()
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
	-- A small ball of cells; only where nothing is yet.
	local function blob(middle: Vector3, radius: number, value: number)
		local reach = math.ceil(radius)
		local cx, cy, cz = math.round(middle.X), math.round(middle.Y), math.round(middle.Z)
		for x = cx - reach, cx + reach do
			for y = cy - reach, cy + reach do
				for z = cz - reach, cz + reach do
					local inside = (Vector3.new(x, y, z) - middle).Magnitude <= radius
					if inside or (x == cx and y == cy and z == cz) then
						set(x, y, z, value)
					end
				end
			end
		end
	end
	local function highest(x: number, z: number): number?
		for y = grid.y - 1, 0, -1 do
			if x >= 0 and x < nx and z >= 0 and z < nz and cells[at(x, y, z)] > 0 then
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
	local light = if look.eye then Color3.fromHex(look.eye) else EYES[math.min(tier, #EYES)]
	local horn = color(if look.horn then Color3.fromHex(look.horn) else HORN, false)
	local eye = color(light, true)
	local ridge = color(if look.ridge then Color3.fromHex(look.ridge) else RIDGE, false)
	local middle = side + (grid.x - 1) / 2

	if isBody and look.hornless then
		return grid
	elseif isBody then
		-- A comb of spikes along the back, bent backwards.
		local tall = math.clamp(tier // 2 + 1, 1, 5) * FINE
		local spots: { Vector3 } = {}
		for z = front + math.round(FINE), nz - front - math.round(FINE) - 1, math.round(3 * FINE) do
			local y = highest(math.round(middle), z)
			if y and y >= grid.y * 0.55 then
				table.insert(spots, Vector3.new(middle, y, z))
			end
		end
		for _, spot in spots do
			rest()
			for i = 0, math.round(tall) do
				local share = i / tall
				local value = if share > 0.7 and tier >= 5 then eye else horn
				blob(spot + Vector3.new(0, i, i * 0.5), FINE * 0.75 * (1 - share), value)
			end
		end
	else
		local width = grid.x / 2
		-- The eyes sit where the face reaches farthest to the front.
		local black, tooth = color(GUM, false), color(TOOTH, false)
		local best, eyeY = math.huge, math.floor(grid.y * 0.6)
		for y = math.floor(grid.y * 0.45), math.floor(grid.y * 0.7) do
			local z = foremost(math.round(middle), y)
			if z and z <= best then
				best, eyeY = z, y
			end
		end
		local long = math.round(math.clamp(width * 0.3, 2 * FINE, 4 * FINE))
		local high = math.max(math.round(long * 0.6), 2)
		for _, sign in { -1, 1 } do
			for i = 0, long - 1 do
				-- Flat below, slanted above: the look of somebody angry.
				local x = math.round(middle + sign * (i + 1.4 * FINE))
				local rows = math.max(math.round(high * (0.45 + 0.55 * i / (long - 1))), 1)
				if i == long - 1 then
					rows = math.max(rows - 1, 1)
				end
				local pupil = i == math.floor(long * 0.4)
				for row = 0, rows do
					local z = foremost(x, eyeY + row)
					if z and row == rows then
						set(x, eyeY + row, math.max(z - 1, 0), black)
					elseif z then
						set(x, eyeY + row, z, if pupil and row < rows then black else eye)
					end
				end
			end
		end
		-- Pointed teeth from above and below that bite into each other.
		local gap = math.max(math.round(1.7 * FINE), 3)
		local mouthY =
			math.max(eyeY - math.max(math.round(2 * FINE), math.round(grid.y * 0.2)), gap)
		local reach = math.round(math.clamp(width * 0.45, 2 * FINE, 6 * FINE))
		local period = math.max(math.round(2 * FINE), 3)
		for i = -reach, reach do
			local x = math.round(middle) + i
			local phase = i % period
			-- The corners of the mouth point upwards.
			local lift = if math.abs(i) > reach * 0.75 then 1 else 0
			for row = 0, gap - 1 do
				local y = mouthY - row + lift
				local z = foremost(x, y)
				if z and z < nz / 2 then
					local fromAbove = phase == 0 or (phase == 1 and row == 0)
					local upper = fromAbove and row < gap - 1
					local lower = phase == period - 1 and row == gap - 1
					set(x, y, z, if upper or lower then tooth else black)
				end
			end
		end
		-- Horns that bend outwards and up, with ridges, thinner to the tip.
		if tier >= 2 and not look.hornless then
			local tall = math.min(tier + 1, 10)
			local z = front + math.floor(grid.z * 0.5)
			local steps = math.round(tall * FINE)
			for _, sign in { -1, 1 } do
				local x = math.round(middle + sign * width * 0.42)
				local y = highest(x, z)
				for i = 0, if y then steps else -1 do
					local old = i / FINE
					local out = (math.min(old, 4) - math.max(old - 6, 0)) * FINE
					local share = i / steps
					local value = if share > 0.68 and tier >= 4
						then eye
						elseif i % math.round(2 * FINE) == 0 then ridge
						else horn
					local spot = Vector3.new(x + sign * out, (y :: number) + i, z)
					blob(spot, FINE * (1.05 - 0.8 * share), value)
				end
			end
		end
	end
	grid.x, grid.y, grid.z = nx, ny, nz
	grid.corner -= Vector3.new(side, 0, front)
	grid.cells = cells
	return grid
end

-- The same shape out of other cells: `cell` is their width in the units of the smooth mesh. Between
-- the old cells it is interpolated, so that a huge creature gets rounder instead of blockier.
-- `eye`: a colour that must not get lost.
local function resample(grid: Grid, cell: number, eye: number?, rest: Rest): Grid
	local ratio = cell / grid.width -- old cells per new one
	local low = grid.corner - Vector3.one * 0.5
	local high = low + Vector3.new(grid.x, grid.y, grid.z)
	local from = Vector3.new(
		math.floor(low.X / ratio + 0.5),
		math.floor(low.Y / ratio + 0.5),
		math.floor(low.Z / ratio + 0.5)
	)
	local to = Vector3.new(
		math.ceil(high.X / ratio - 0.5),
		math.ceil(high.Y / ratio - 0.5),
		math.ceil(high.Z / ratio - 0.5)
	)
	local nx, ny, nz = to.X - from.X + 1, to.Y - from.Y + 1, to.Z - from.Z + 1
	local ox, oy, oz, old = grid.x, grid.y, grid.z, grid.cells
	local cells = table.create(nx * ny * nz, 0)
	-- A few points in every new cell, more when it covers several old ones.
	local count = if ratio > 1.1 then 3 elseif ratio > 0.8 then 2 else 1
	local need = count ^ 3 * (if ratio > 1.6 then 0.34 else 0.42)
	local votes: { [number]: number } = {}
	for z = 0, nz - 1 do
		for y = 0, ny - 1 do
			rest()
			for x = 0, nx - 1 do
				table.clear(votes)
				local solid, best = 0, 0
				for i = 0, count ^ 3 - 1 do
					local sx = (i % count + 0.5) / count - 0.5
					local sy = (i // count % count + 0.5) / count - 0.5
					local sz = (i // (count * count) + 0.5) / count - 0.5
					local px = (from.X + x + sx) * ratio - grid.corner.X
					local py = (from.Y + y + sy) * ratio - grid.corner.Y
					local pz = (from.Z + z + sz) * ratio - grid.corner.Z
					local bx, by, bz = math.floor(px), math.floor(py), math.floor(pz)
					local fx, fy, fz = px - bx, py - by, pz - bz
					for corner = 0, 7 do
						local cx, cy, cz = corner % 2, corner // 2 % 2, corner // 4
						local gx, gy, gz = bx + cx, by + cy, bz + cz
						if gx >= 0 and gx < ox and gy >= 0 and gy < oy and gz >= 0 and gz < oz then
							local color = old[(gz * oy + gy) * ox + gx + 1]
							if color > 0 then
								local share = (if cx == 1 then fx else 1 - fx)
									* (if cy == 1 then fy else 1 - fy)
									* (if cz == 1 then fz else 1 - fz)
								solid += share
								votes[color] = (votes[color] or 0)
									+ (if color == eye then share * 4 else share)
								if best == 0 or votes[color] > votes[best] then
									best = color
								end
							end
						end
					end
				end
				if solid >= need or (best > 0 and best == eye and solid >= need * 0.6) then
					cells[(z * ny + y) * nx + x + 1] = best
				end
			end
		end
	end
	grid.x, grid.y, grid.z = nx, ny, nz
	grid.corner = from
	grid.width, grid.height = cell, cell * FLATNESS
	grid.cells = cells
	return grid
end

-- Width of a brick as the workshop made it and the size of the smooth mesh.
function BrickGrid.measures(name: string): (number, Vector3)
	local creature = index()[name]
	local head = if creature then creature.pieces[name]:match("^(.-)|") else nil
	local numbers: { number } = {}
	for value in (head or ""):gmatch("%S+") do
		table.insert(numbers, tonumber(value) or 0)
	end
	assert(creature and #numbers == 9, `no grid {name}`)
	return creature.width, Vector3.new(numbers[7], numbers[8], numbers[9])
end

-- The colour that most of the piece has, without building the grid.
function BrickGrid.mainColor(name: string): Color3
	local creature = index()[name]
	local counts: { [string]: number } = {}
	local best, most = "a", 0
	for count, letter in (creature.pieces[name]:match("|(.*)$") or ""):gmatch("(%d*)(%a)") do
		counts[letter] = (counts[letter] or 0) + (tonumber(count) or 1)
		if counts[letter] > most then
			best, most = letter, counts[letter]
		end
	end
	return Color3.fromHex(creature.palette[best:byte() - 96])
end

-- `cell`: width of the cells that are wanted, without it they stay as they were made.
function BrickGrid.get(name: string, cell: number?, pause: Rest?): Grid?
	local rest = pause or keepGoing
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
	rest()
	if creature.face then
		grid.eye = creature.face
		return if cell then resample(grid, cell, grid.eye, rest) else grid
	end
	calm(grid, 2, rest)
	if tier then
		grid.eye = #palette + 2 -- the second colour that `menace` adds
		grid = menace(grid, name, tier, creature, rest)
	end
	return if cell then resample(grid, cell, grid.eye, rest) else grid
end

return BrickGrid
