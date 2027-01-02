--!strict
-- Pictures of the night sky, painted by code into images: a field of small stars, a piece of the Milky
-- Way and a spiral galaxy. SkyFx hangs them up far away; hundreds of stars then cost one picture.

local AssetService = game:GetService("AssetService")

local SkyArt = {}

local ROWS_PER_FRAME = 24

local rgb = Color3.fromRGB
local STAR_COLORS = {
	rgb(255, 255, 255),
	rgb(190, 215, 255),
	rgb(150, 205, 255),
	rgb(255, 226, 170),
	rgb(232, 190, 255),
}

type Canvas = { width: number, height: number, pixels: buffer }

local function canvas(width: number, height: number): Canvas
	return { width = width, height = height, pixels = buffer.create(width * height * 4) }
end

-- Lays a colour over a pixel; the picture starts out transparent.
local function blend(art: Canvas, x: number, y: number, color: Color3, alpha: number)
	if x < 0 or y < 0 or x >= art.width or y >= art.height or alpha <= 0.004 then
		return
	end
	local at = (y * art.width + x) * 4
	local pixels = art.pixels
	local below = buffer.readu8(pixels, at + 3) / 255
	local a = math.min(alpha, 1)
	local total = a + below * (1 - a)
	local function mix(offset: number, value: number)
		local old = buffer.readu8(pixels, at + offset) / 255
		local new = (value * a + old * below * (1 - a)) / total
		buffer.writeu8(pixels, at + offset, math.round(math.clamp(new, 0, 1) * 255))
	end
	mix(0, color.R)
	mix(1, color.G)
	mix(2, color.B)
	buffer.writeu8(pixels, at + 3, math.round(total * 255))
end

-- Point of light with a soft edge; the brightest ones get four rays.
local function star(art: Canvas, rng: Random, x: number, y: number, size: number, alpha: number)
	local color = STAR_COLORS[rng:NextInteger(1, #STAR_COLORS)]
	local reach = math.ceil(size)
	local left, top = math.floor(x), math.floor(y)
	for dy = -reach, reach + 1 do
		for dx = -reach, reach + 1 do
			local far = math.sqrt((left + dx - x) ^ 2 + (top + dy - y) ^ 2)
			blend(art, left + dx, top + dy, color, alpha * math.clamp(1.1 - far / size, 0, 1))
		end
	end
	if size > 2.3 then
		for step = 1, math.round(size * 3.4) do
			local glow = alpha * (1 - step / (size * 3.6)) ^ 1.6
			for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				blend(art, left + way[1] * step, top + way[2] * step, color, glow)
			end
		end
	end
end

-- Calls `paint` for every pixel, a few rows per frame.
local function everywhere(art: Canvas, paint: (x: number, y: number) -> ())
	for y = 0, art.height - 1 do
		for x = 0, art.width - 1 do
			paint(x, y)
		end
		if y % ROWS_PER_FRAME == ROWS_PER_FRAME - 1 then
			task.wait()
		end
	end
end

local function clouds(x: number, y: number, seed: number): number
	return 0.5
		+ math.noise(x, y, seed) * 0.6
		+ math.noise(x * 2.3, y * 2.3, seed + 7) * 0.34
		+ math.noise(x * 5, y * 5, seed + 13) * 0.18
end

local function paintField(): Canvas
	local art, rng = canvas(512, 512), Random.new(11)
	for i = 1, 430 do
		local x, y = rng:NextNumber(14, 498), rng:NextNumber(14, 498)
		-- Many small ones, few large ones.
		local size = if i <= 9 then rng:NextNumber(2.4, 3.2) else 1 + rng:NextNumber() ^ 4 * 1.1
		star(art, rng, x, y, size, rng:NextNumber(0.5, 1))
	end
	return art
end

-- Runs from left to right and fades out on all sides.
local function paintMilkyWay(): Canvas
	local art, rng = canvas(512, 256), Random.new(12)
	local violet, blue, rose = rgb(140, 96, 255), rgb(86, 150, 255), rgb(255, 130, 214)
	local function density(x: number, y: number): number
		local across = (y - 128 - math.sin(x / 90) * 14) / 128
		local ends = math.clamp(math.min(x, 511 - x) / 110, 0, 1)
		return math.exp(-across * across * 7) * ends * math.clamp(1.2 - math.abs(across), 0, 1)
	end
	everywhere(art, function(x, y)
		local share = density(x, y)
		if share > 0.02 then
			local mist = math.clamp(clouds(x / 70, y / 70, 3), 0, 1)
			-- Dark lanes run through the middle.
			local lane = math.clamp(math.abs(clouds(x / 60, y / 34, 21) - 0.5) * 5, 0.25, 1)
			local tint =
				violet:Lerp(blue, math.clamp(clouds(x / 90, y / 90, 9), 0, 1)):Lerp(rose, mist ^ 3)
			blend(art, x, y, tint, share * mist * lane * 0.62)
		end
	end)
	for i = 1, 1500 do
		local x, y = rng:NextNumber(4, 508), 128 + (rng:NextNumber() + rng:NextNumber() - 1) * 120
		local share = density(x, y)
		if rng:NextNumber() < share then
			local size = if i % 90 == 0 then rng:NextNumber(2.3, 2.8) else rng:NextNumber(0.9, 1.6)
			star(art, rng, x, y, size, rng:NextNumber(0.4, 1))
		end
	end
	return art
end

local function paintGalaxy(): Canvas
	local art, rng = canvas(256, 256), Random.new(13)
	local core, arm, rim = rgb(255, 236, 190), rgb(255, 120, 220), rgb(90, 150, 255)
	everywhere(art, function(x, y)
		local dx, dy = (x - 127.5) / 127.5, (y - 127.5) / 127.5
		local far = math.sqrt(dx * dx + dy * dy)
		if far < 1 then
			local angle = math.atan2(dy, dx)
			local wave = math.cos(2 * (angle - math.log(far + 0.05) * 3.1))
			local band = math.clamp(wave * 0.62 + 0.4, 0, 1) ^ 1.6
			local mist = math.clamp(clouds(dx * 5, dy * 5, 31), 0.1, 1)
			local heart = math.exp(-far * far * 34)
			local glow = band * mist * (1 - far) ^ 0.9 * 1.25
			local tint = arm:Lerp(rim, math.clamp(far * 1.5 - 0.15, 0, 1))
				:Lerp(core, math.clamp(heart * 1.5, 0, 1))
			blend(
				art,
				x,
				y,
				tint,
				math.clamp(glow + heart * 1.2, 0, 1) * math.clamp((1 - far) * 6, 0, 1)
			)
		end
	end)
	for _ = 1, 170 do
		local far = rng:NextNumber() ^ 0.7 * 0.9
		local angle = math.log(far + 0.05) * 3.1
			+ rng:NextInteger(0, 1) * math.pi
			+ rng:NextNumber(-0.4, 0.4)
		local x, y = 127.5 + math.cos(angle) * far * 127, 127.5 + math.sin(angle) * far * 127
		star(art, rng, x, y, rng:NextNumber(0.9, 1.7), rng:NextNumber(0.5, 1))
	end
	return art
end

local PAINTERS = { Field = paintField, MilkyWay = paintMilkyWay, Galaxy = paintGalaxy }
export type Kind = "Field" | "MilkyWay" | "Galaxy"

-- Yields. Nil when the device has no memory left for it, the sky then has only its other stars.
function SkyArt.paint(kind: Kind): Content?
	local art = PAINTERS[kind]()
	local size = Vector2.new(art.width, art.height)
	local made, image = pcall(function()
		return AssetService:CreateEditableImage({ Size = size })
	end)
	if not made or not image then
		return nil
	end
	image:WritePixelsBuffer(Vector2.zero, size, art.pixels)
	return Content.fromObject(image)
end

return SkyArt
