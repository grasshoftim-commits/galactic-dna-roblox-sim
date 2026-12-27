--!strict
-- The picture on the bricks of the creatures: joints and studs, drawn once per colour. The left half
-- shows bricks from the side, the right half from above. Up and down it repeats without a seam.

local AssetService = game:GetService("AssetService")

local PIXELS = 24 -- per brick
local STUD = 7.6
local HALF_PIXEL = 0.4

local BrickPaint = {}

BrickPaint.WIDTH = 12 -- bricks in one half, so that cells of 1, 2, 3, 4 and 6 bricks fit
BrickPaint.ROWS = 8

local WIDTH, ROWS = BrickPaint.WIDTH, BrickPaint.ROWS

-- Place in the picture, in bricks from the corner of a half.
function BrickPaint.at(above: boolean, u: number, v: number): Vector2
	-- A little inside, otherwise the other half shines through at the edge.
	local inside = math.clamp(u * PIXELS, HALF_PIXEL, WIDTH * PIXELS - HALF_PIXEL)
	local x = inside / (WIDTH * PIXELS)
	return Vector2.new((if above then x + 1 else x) / 2, v / ROWS)
end

-- A spot of plain colour, the middle of a stud.
BrickPaint.PLAIN = BrickPaint.at(true, 0.5, 0.5)

-- Lengths of the bricks in every row, always twelve studs together.
local BONDS = {
	{ 4, 3, 2, 3 },
	{ 2, 4, 4, 2 },
	{ 3, 2, 4, 3 },
	{ 1, 4, 2, 4, 1 },
	{ 4, 2, 3, 3 },
	{ 2, 3, 4, 3 },
	{ 3, 4, 3, 2 },
	{ 1, 3, 4, 3, 1 },
}

local template: { number }? = nil -- brightness of every pixel, 0 to 1

local function draw(): { number }
	local known = template
	if known then
		return known
	end
	local wide = WIDTH * PIXELS * 2
	local pixels = table.create(wide * ROWS * PIXELS, 1)
	for row, bond in BONDS do
		local start = 0
		for index, length in bond do
			-- Neighbouring bricks differ a little.
			local tone = 0.88 + (row * 5 + index * 7) % 4 * 0.04
			for y = 0, PIXELS - 1 do
				for x = 0, length * PIXELS - 1 do
					local value = tone
					if x == 0 or y == 0 then
						value *= 0.5
					elseif x == 1 or y == 1 then
						value *= 0.78
					elseif x == length * PIXELS - 1 or y == PIXELS - 1 then
						value = math.min(value * 1.12, 1)
					end
					local line = ((row - 1) * PIXELS + y) * wide
					local at = line + start * PIXELS + x + 1
					pixels[at] = value
					-- From above there is a stud on every unit.
					local dx, dy = x % PIXELS - PIXELS / 2 + 0.5, y - PIXELS / 2 + 0.5
					local distance = math.sqrt(dx * dx + dy * dy)
					if distance < STUD then
						value = 1
					elseif distance < STUD + 2.2 then
						value *= if dx + dy > 0 then 0.6 else 0.82
					end
					pixels[at + WIDTH * PIXELS] = value
				end
			end
			start += length
		end
	end
	template = pixels
	return pixels
end

local pictures: { [string]: Content } = {}

function BrickPaint.get(color: Color3): Content
	-- Shades that nobody can tell apart share a picture.
	local r = math.round(color.R * 32) / 32
	local g = math.round(color.G * 32) / 32
	local b = math.round(color.B * 32) / 32
	local key = `{r} {g} {b}`
	local known = pictures[key]
	if known then
		return known
	end
	local size = Vector2.new(WIDTH * PIXELS * 2, ROWS * PIXELS)
	local pixels = draw()
	local data = buffer.create(#pixels * 4)
	for index, value in pixels do
		local at = (index - 1) * 4
		buffer.writeu8(data, at, value * r * 255)
		buffer.writeu8(data, at + 1, value * g * 255)
		buffer.writeu8(data, at + 2, value * b * 255)
		buffer.writeu8(data, at + 3, 255)
	end
	local image = AssetService:CreateEditableImage({ Size = size })
	assert(image, "no memory for a picture")
	image:WritePixelsBuffer(Vector2.zero, size, data)
	local content = Content.fromObject(image)
	pictures[key] = content
	return content
end

return BrickPaint
