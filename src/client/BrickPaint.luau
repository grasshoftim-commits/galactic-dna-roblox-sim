--!strict
-- The picture on the plates of the creatures: large flat studs, drawn once per colour. It repeats
-- without a seam in both directions.

local AssetService = game:GetService("AssetService")

local PIXELS = 64 -- per stud
local HALF = 0.29 -- of the raised square, in studs
local ROUND = 0.07 -- radius of its corners
local EDGE = 0.055 -- its slanted border

local BrickPaint = {}

BrickPaint.STUDS = 4 -- along both sides of the picture

local STUDS = BrickPaint.STUDS

local template: { number }? = nil -- brightness of every pixel, 0 to 1

-- Distance to the raised square, negative inside.
local function distance(x: number, y: number): number
	local dx, dy = math.abs(x) - HALF + ROUND, math.abs(y) - HALF + ROUND
	return math.sqrt(math.max(dx, 0) ^ 2 + math.max(dy, 0) ^ 2)
		+ math.min(math.max(dx, dy), 0)
		- ROUND
end

local function draw(): { number }
	local known = template
	if known then
		return known
	end
	local wide = STUDS * PIXELS
	local pixels = table.create(wide * wide, 1)
	for y = 0, wide - 1 do
		for x = 0, wide - 1 do
			local u, v = (x % PIXELS + 0.5) / PIXELS - 0.5, (y % PIXELS + 0.5) / PIXELS - 0.5
			local far = distance(u, v)
			local value = 0.84
			if far < -EDGE then
				value = 0.9
			elseif far < 0 then
				-- Light comes from the upper left.
				value = if u + v < 0 then 1 else 0.68
			else
				-- A soft shadow at the lower right of the stud.
				local shadow = distance(u - 0.05, v - 0.05)
				value -= 0.2 * math.clamp(1 - shadow / 0.07, 0, 1)
			end
			pixels[y * wide + x + 1] = value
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
	local size = Vector2.one * STUDS * PIXELS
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
