--!strict
-- The pictures on the blocks of the creatures: scales, fur, feathers, stone and so on, drawn once
-- in shades of grey per colour. They repeat without a seam in both directions.
-- In all of them v runs downwards on the body.

local AssetService = game:GetService("AssetService")

local PIXELS = 256 -- along both sides
local PIXELS_TINTED = 128 -- for the many colours of the mutations
local BUDGET = 0.004 -- seconds per frame while a picture is prepared

local BrickPaint = {}

local function wrap(value: number): number
	return value - math.floor(value)
end

-- A random number for a place in a grid of n by n, the same one a picture further on.
local function chance(column: number, row: number, n: number, seed: number, rows: number?): number
	return wrap(math.sin(column % n * 127.1 + row % (rows or n) * 311.7 + seed * 74.7) * 4375.5)
end

-- Soft clouds, n in a row; with fewer `rows` they become streaks.
local function cloud(u: number, v: number, n: number, seed: number, rows: number?): number
	local high = rows or n
	local x, y = u * n, v * high
	local column, row = math.floor(x), math.floor(y)
	local a, b = x - column, y - row
	a, b = a * a * (3 - 2 * a), b * b * (3 - 2 * b)
	local top = chance(column, row, n, seed, high) * (1 - a)
		+ chance(column + 1, row, n, seed, high) * a
	local low = chance(column, row + 1, n, seed, high) * (1 - a)
		+ chance(column + 1, row + 1, n, seed, high) * a
	return top * (1 - b) + low * b
end

-- Cells like cobbles: how far the next joint is, and a random number of the cell.
local function cells(u: number, v: number, n: number): (number, number)
	local x, y = u * n, v * n
	local near, second, tone = 9, 9, 0
	for a = -1, 1 do
		for b = -1, 1 do
			local column, row = math.floor(x) + a, math.floor(y) + b
			local right = 0.15 + 0.7 * chance(column, row, n, 1)
			local down = 0.15 + 0.7 * chance(column, row, n, 2)
			local far = math.sqrt((column + right - x) ^ 2 + (row + down - y) ^ 2)
			if far < near then
				near, second, tone = far, near, chance(column, row, n, 3)
			elseif far < second then
				second = far
			end
		end
	end
	return second - near, tone
end

-- Rows that lie over each other like the tiles of a roof. `shape` is half the width at a height between
-- 0 and 1. Dark where the row above throws its shadow, bright at the tip, with a dark line around it.
local function shingles(
	u: number,
	v: number,
	n: number,
	rows: number,
	long: number,
	shape: (down: number) -> number,
	line: number -- how dark
): (number, number, number)
	local y = v * rows
	for i = -1, 0 do
		local row = math.floor(y) + i
		local x = u * n + row % 2 * 0.5
		local column = math.floor(x)
		local side = x - column - 0.5
		local down = (y - row) / long
		if down <= 1 then
			local left = shape(down) - math.abs(side)
			if left >= 0 then
				local tone = chance(column % n, row % rows, 97, 5)
				local value = 0.76 + 0.24 * math.min(1, down * 1.25) - 0.1 * tone
				return if left < 0.05 and down > 0.4 then value - line else value, side, down
			end
		end
	end
	return 0.68, 0, 0
end

local function scales(u: number, v: number): number
	local value = shingles(u, v, 6, 8, 1.7, function(down)
		return 0.52 * math.sqrt(1 - down ^ 3)
	end, 0.2)
	return value
end

-- Pointed tufts of hair with single strands.
local function fur(u: number, v: number): number
	local bent = u + 0.02 * math.sin(v * math.pi * 4) + 0.008 * math.sin(v * math.pi * 14)
	local value = shingles(bent, v, 9, 6, 2, function(depth)
		return 0.6 * (1 - depth) ^ 0.8
	end, 0.05)
	return value + 0.03 + 0.22 * (cloud(bent, v, 56, 15, 7) - 0.5)
end

-- Rows of feathers, each with its quill.
local function feathers(u: number, v: number): number
	local value, side, down = shingles(u, v, 5, 4, 1.75, function(depth)
		return 0.52 * math.sqrt(1 - depth ^ 4)
	end, 0.2)
	if math.abs(side) < 0.035 then
		return value - 0.16
	elseif wrap(down * 7 - math.abs(side) * 4) < 0.22 then
		return value - 0.06
	end
	return value
end

-- Rough stones with dark joints.
local function rock(u: number, v: number): number
	local joint, tone = cells(u, v, 4)
	if joint < 0.06 then
		return 0.6
	end
	local rough = cloud(u, v, 32, 7) * 0.12 + cloud(u, v, 11, 8) * 0.1
	local edge = if joint < 0.14 then 0.07 else 0
	return 0.78 + 0.16 * tone + rough - edge
end

-- Thick skin with folds, like that of an elephant.
local function hide(u: number, v: number): number
	local joint, tone = cells(u, v, 9)
	return 0.76 + 0.2 * math.min(1, joint * 3.2) + 0.06 * tone - 0.08 * cloud(u, v, 5, 9)
end

-- Smooth skin with spots.
local function spots(u: number, v: number): number
	local joint, tone = cells(u, v, 6)
	local value = 0.95 + 0.05 * cloud(u, v, 4, 3)
	if tone > 0.45 and joint > 0.34 then
		value -= 0.17
	elseif tone > 0.45 and joint > 0.26 then
		value -= 0.08
	end
	return value
end

-- Woven threads, a seam now and then.
local function cloth(u: number, v: number): number
	local x, y = u * 24, v * 24
	local over = (math.floor(x) + math.floor(y)) % 2 == 0
	local across = math.sin((if over then wrap(x) else wrap(y)) * math.pi)
	local value = 0.82 + 0.13 * across + 0.07 * cloud(u, v, 5, 4)
	local seam = wrap(u * 2)
	if math.abs(seam - 0.5) < 0.012 then
		return 0.66
	elseif math.abs(math.abs(seam - 0.5) - 0.04) < 0.008 and wrap(v * 16) < 0.6 then
		return 0.72
	end
	return value
end

-- Facets of a crystal.
local function facets(u: number, v: number): number
	local x, y = u * 4, v * 4
	local column, row = math.floor(x), math.floor(y)
	local a, b = x - column, y - row
	local leaning = (column + row) % 2 == 0
	local across = if leaning then a - b else a + b - 1
	local tone = chance(column, row, 4, if across > 0 then 11 else 12)
	local edge = math.min(math.abs(across) * 0.7, a, b, 1 - a, 1 - b)
	return 0.76 + 0.18 * tone + (if edge < 0.03 then 0.16 else 0)
end

-- Panels of armour with a light and a dark edge, rivets and scratches.
local function panels(u: number, v: number): number
	local row = math.floor(v * 3)
	local x, y = wrap(u * 2 + row % 2 * 0.5), wrap(v * 3)
	local right, down = math.min(x, 1 - x) * 2, math.min(y, 1 - y) * 4 / 3
	local edge = math.min(right, down)
	if edge < 0.045 then
		return 0.6
	elseif edge < 0.1 then
		return if x * 2 < 0.1 or y * 4 / 3 < 0.1 then 1 else 0.78
	end
	local rivet = math.sqrt((right - 0.24) ^ 2 + (down - 0.24) ^ 2)
	if rivet < 0.055 then
		return 1
	elseif rivet < 0.085 then
		return 0.68
	end
	return 0.86 + 0.07 * cloud(u, v, 48, 2, 12) + 0.04 * cloud(u, v, 6, 6)
end

-- Boards with a grain.
local function wood(u: number, v: number): number
	local x = u * 4
	local board = math.floor(x)
	local side = x - board
	local ends = wrap(v * 2 + chance(board, 0, 4, 21))
	if math.min(side, 1 - side) < 0.035 or ends < 0.02 then
		return 0.58
	end
	local wave = cloud(u, v, 4, 13) * 3 + side * 5
	local grain = math.abs(wrap(wave) - 0.5) * 2
	return 0.78 + 0.12 * grain + 0.1 * chance(board, 0, 4, 22)
end

local SKINS: { [string]: (u: number, v: number) -> number } = {
	s = scales,
	f = fur,
	e = feathers,
	r = rock,
	h = hide,
	m = spots,
	c = cloth,
	x = facets,
	p = panels,
	w = wood,
}

local templates: { [string]: { number } } = {}

-- `patient` spreads the work over several frames.
local function draw(skin: string, patient: boolean): { number }
	local known = templates[skin]
	if known then
		return known
	end
	local shade = SKINS[skin]
	local pixels = table.create(PIXELS * PIXELS, 1)
	local started = os.clock()
	for y = 0, PIXELS - 1 do
		if patient and os.clock() - started > BUDGET then
			task.wait()
			started = os.clock()
		end
		for x = 0, PIXELS - 1 do
			local value = shade((x + 0.5) / PIXELS, (y + 0.5) / PIXELS)
			-- A bit brighter than drawn; the colours are meant to be seen.
			pixels[y * PIXELS + x + 1] = math.clamp(value * 1.06, 0, 1)
		end
	end
	templates[skin] = pixels
	return pixels
end

-- Draws a skin without a hitch, before the first creature needs it. Yields.
function BrickPaint.prepare(skin: string)
	draw(skin, true)
end

local plain: { [string]: Vector2 } = {}

-- Place in the picture for parts without a pattern, like teeth and eyes: the brightest one.
function BrickPaint.bare(skin: string): Vector2
	local known = plain[skin]
	if known then
		return known
	end
	local pixels = draw(skin, false)
	local best, spot = -1, Vector2.zero
	for y = 2, PIXELS - 3, 2 do
		for x = 2, PIXELS - 3, 2 do
			local at = y * PIXELS + x + 1
			-- The darkest of its neighbours counts, the small pictures mix them.
			local value = math.min(
				pixels[at],
				pixels[at - 2],
				pixels[at + 2],
				pixels[at - 2 * PIXELS],
				pixels[at + 2 * PIXELS]
			)
			if value > best then
				best, spot = value, Vector2.new(x + 0.5, y + 0.5) / PIXELS
			end
		end
	end
	plain[skin] = spot
	return spot
end

local function shadesOf(skin: string, wide: number): { number }
	local full = draw(skin, false)
	if wide == PIXELS then
		return full
	end
	local key = `{skin}{wide}`
	local known = templates[key]
	if known then
		return known
	end
	local pixels = table.create(wide * wide, 1)
	for y = 0, wide - 1 do
		for x = 0, wide - 1 do
			local at = y * 2 * PIXELS + x * 2 + 1
			local sum = full[at] + full[at + 1] + full[at + PIXELS] + full[at + PIXELS + 1]
			pixels[y * wide + x + 1] = sum / 4
		end
	end
	templates[key] = pixels
	return pixels
end

-- The image is kept, too: it turns black when nobody holds it while no creature shows it.
local pictures: { [string]: { content: Content, image: EditableImage } } = {}

function BrickPaint.get(skin: string, color: Color3): Content
	-- Shades that nobody can tell apart share a picture.
	local r = math.round(color.R * 32) / 32
	local g = math.round(color.G * 32) / 32
	local b = math.round(color.B * 32) / 32
	local key = `{skin} {r} {g} {b}`
	local known = pictures[key]
	if known then
		return known.content
	end
	local wide = if r + g + b == 3 then PIXELS else PIXELS_TINTED
	local pixels = shadesOf(skin, wide)
	local data = buffer.create(#pixels * 4)
	for index, value in pixels do
		local at = (index - 1) * 4
		buffer.writeu8(data, at, value * r * 255)
		buffer.writeu8(data, at + 1, value * g * 255)
		buffer.writeu8(data, at + 2, value * b * 255)
		buffer.writeu8(data, at + 3, 255)
	end
	local size = Vector2.one * wide
	local image = AssetService:CreateEditableImage({ Size = size })
	assert(image, "no memory for a picture")
	image:WritePixelsBuffer(Vector2.zero, size, data)
	local content = Content.fromObject(image)
	pictures[key] = { content = content, image = image }
	return content
end

return BrickPaint
