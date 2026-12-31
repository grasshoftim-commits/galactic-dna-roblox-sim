--!strict
-- The pictures on the plates of the creatures: scales, fur, feathers, stone and so on, drawn once
-- in shades of grey per colour. They repeat without a seam in both directions.

local AssetService = game:GetService("AssetService")

local PIXELS = 256 -- along both sides
local PIXELS_TINTED = 128 -- for the many colours of the mutations

local BrickPaint = {}

local function wrap(value: number): number
	return value - math.floor(value)
end

local function mark(a: number, b: number): number
	return wrap(math.sin(a) * b)
end

-- Overlapping round scales in rows.
local function scales(u: number, v: number): number
	local y = v * 8
	for i = 1, -1, -1 do
		local row = math.floor(y) + i
		local x = wrap(u * 6 + row % 2 * 0.5) - 0.5
		local down = y - row
		local far = math.sqrt(x * x * 3.2 + down * down * 0.8)
		if down >= 0 and far < 1.02 then
			return if far > 0.93 then 0.62 else 0.74 + 0.26 * math.clamp(far / 0.95, 0, 1)
		end
	end
	return 0.7
end

-- Pointed tufts of hair.
local function fur(u: number, v: number): number
	local value = 0.86
	for i = 0, 1 do
		local y = v * 5 + i * 0.5
		local down = wrap(y)
		local x = wrap(u * 9 + i * 0.5 + math.floor(y) % 5 * 0.4) - 0.5
		if math.abs(x) < 0.46 * (1 - down) then
			value = 0.8 + 0.2 * (1 - down) + (if x < 0 then 0.04 else -0.06)
		end
	end
	return value
end

-- Rows of feathers, each with its quill.
local function feathers(u: number, v: number): number
	local y = v * 4
	for i = 1, -1, -1 do
		local row = math.floor(y) + i
		local x = math.abs(wrap(u * 5 + row % 2 * 0.5) - 0.5)
		local down = (y - row) / 1.45
		if down >= 0 and down <= 1 then
			local wide = 0.5 * math.sqrt(1 - down ^ 3)
			if x <= wide then
				return 0.8
					+ 0.2 * down
					- (if x < 0.03 then 0.14 else 0)
					- (if wide - x < 0.05 then 0.16 else 0)
			end
		end
	end
	return 0.72
end

-- Stones with dark joints.
local function rock(u: number, v: number): number
	local x, y = u * 5, v * 5
	local near, second, tone = 9, 9, 0
	for a = -1, 1 do
		for b = -1, 1 do
			local column, row = math.floor(x) + a, math.floor(y) + b
			local own = column % 5 * 12.9 + row % 5 * 78.2
			local other = column % 5 * 39.3 + row % 5 * 11.1
			local right, down = mark(own, 437.5), mark(other, 273.1)
			local far = math.sqrt((column + right - x) ^ 2 + (row + down - y) ^ 2)
			if far < near then
				near, second, tone = far, near, right
			elseif far < second then
				second = far
			end
		end
	end
	return if second - near < 0.07 then 0.66 else 0.86 + 0.14 * tone
end

local function cloth(u: number, v: number): number
	return 0.93 + 0.05 * math.sin(u * math.pi * 32) * math.sin(v * math.pi * 32)
end

-- Facets of a crystal.
local function facets(u: number, v: number): number
	local a, b = wrap(u * 2 + v * 2), wrap(u * 2 - v * 2)
	local value = 0.84
	if a > 0.5 and b > 0.5 then
		value += 0.16
	elseif a < 0.5 and b < 0.5 then
		value -= 0.06
	end
	if math.abs(a - 0.5) < 0.03 or math.abs(b - 0.5) < 0.03 then
		value += 0.08
	end
	return value
end

-- Panels of armour with a light and a dark edge.
local function panels(u: number, v: number): number
	local x, y = wrap(u * 2 + math.floor(v * 2) % 2 * 0.5), wrap(v * 2)
	local edge = math.min(x, 1 - x, y, 1 - y)
	if edge < 0.025 then
		return 0.64
	elseif edge < 0.06 then
		return if x < 0.06 or y < 0.06 then 1 else 0.84
	end
	return 0.93
end

type Skin = { draw: (u: number, v: number) -> number, bare: Vector2 }

-- `bare` is a bright spot in the middle of a plain area.
local SKINS: { [string]: Skin } = {
	s = { draw = scales, bare = Vector2.new(0.0833, 0.1) },
	f = { draw = fur, bare = Vector2.new(0.045, 0.02) },
	e = { draw = feathers, bare = Vector2.new(0.06, 0.2) },
	r = { draw = rock, bare = Vector2.new(0.5, 0.5) },
	c = { draw = cloth, bare = Vector2.new(0.5, 0.5) },
	x = { draw = facets, bare = Vector2.new(0.5, 0.125) },
	p = { draw = panels, bare = Vector2.new(0.25, 0.25) },
}

local templates: { [string]: { number } } = {}

local function shadesOf(skin: string, wide: number): { number }
	local key = `{skin}{wide}`
	local known = templates[key]
	if known then
		return known
	end
	local draw = SKINS[skin].draw
	local pixels = table.create(wide * wide, 1)
	for y = 0, wide - 1 do
		for x = 0, wide - 1 do
			local value = draw((x + 0.5) / wide, (y + 0.5) / wide)
			-- A bit brighter than drawn; the colours are meant to be seen.
			pixels[y * wide + x + 1] = math.clamp(value * 1.06, 0, 1)
		end
	end
	templates[key] = pixels
	return pixels
end

-- Place in the picture for parts without a pattern, like horns and eyes.
function BrickPaint.bare(skin: string): Vector2
	return SKINS[skin].bare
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
