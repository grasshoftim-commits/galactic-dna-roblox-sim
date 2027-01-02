--!strict
-- Painted pictures of menu buttons, kept in the code so that they need no upload. Each child is a
-- tar archive with one file, packed with Zstandard and written in Base64. The file holds all reds,
-- then all greens, blues and alphas; every value is the difference to the pixel on its left.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")

local Studs = require(script.Parent.Studs)

local PIXELS = 256 -- along both sides
local HEADER = 512 -- bytes in front of the file in the archive

export type Kind = "Backpack" | "Book" | "Helix" | "Cycle"

local SOURCES: { [Kind]: string } = {
	Backpack = require(script.Backpack),
	Book = require(script.Book),
	Helix = require(script.Helix),
	Cycle = require(script.Cycle),
}

local TileArt = {}

local function unpack(source: string): buffer
	local packed = EncodingService:Base64Decode(buffer.fromstring(source))
	local file = EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
	local count = PIXELS * PIXELS
	local pixels = buffer.create(count * 4)
	for channel = 0, 3 do
		local start = HEADER + channel * count
		for row = 0, PIXELS - 1 do
			-- The first pixel of a row counts from the one above it.
			local value = if row > 0
				then buffer.readu8(pixels, (row - 1) * PIXELS * 4 + channel)
				else 0
			for column = 0, PIXELS - 1 do
				local at = row * PIXELS + column
				value = (value + buffer.readu8(file, start + at)) % 256
				buffer.writeu8(pixels, at * 4 + channel, value)
			end
		end
	end
	return pixels
end

local OUTLINE = 16 -- how far the dark outline can reach into the picture
local STUD = 48 -- pixels of one stud
local SIMILAR = 30 -- neighbours that differ less than this belong to the same surface

-- The outline takes the colour of the tile, and the plain surface behind the drawing gets studs.
local function restyle(pixels: buffer)
	local function read(at: number): (number, number, number)
		return buffer.readu8(pixels, at * 4),
			buffer.readu8(pixels, at * 4 + 1),
			buffer.readu8(pixels, at * 4 + 2)
	end
	local function write(at: number, red: number, green: number, blue: number)
		buffer.writeu8(pixels, at * 4, math.clamp(math.round(red), 0, 255))
		buffer.writeu8(pixels, at * 4 + 1, math.clamp(math.round(green), 0, 255))
		buffer.writeu8(pixels, at * 4 + 2, math.clamp(math.round(blue), 0, 255))
	end

	-- Everything that can be reached from the left edge without crossing a line.
	local start = PIXELS / 2 * PIXELS + OUTLINE
	local plain = buffer.create(PIXELS * PIXELS)
	buffer.writeu8(plain, start, 1)
	local open = { start }
	while #open > 0 do
		local at = table.remove(open) :: number
		local red, green, blue = read(at)
		local column = at % PIXELS
		for _, step in { -1, 1, -PIXELS, PIXELS } do
			local other = at + step
			if
				other >= 0
				and other < PIXELS * PIXELS
				and math.abs(other % PIXELS - column) <= 1
				and buffer.readu8(plain, other) == 0
			then
				local r, g, b = read(other)
				if math.abs(r - red) + math.abs(g - green) + math.abs(b - blue) < SIMILAR then
					buffer.writeu8(plain, other, 1)
					table.insert(open, other)
				end
			end
		end
	end

	local red, green, blue = read(start)
	local tile = Color3.fromRGB(red, green, blue)
	local _, _, bright = tile:ToHSV()
	local rim = if bright < 0.5
		then tile:Lerp(Color3.new(1, 1, 1), 0.3)
		else tile:Lerp(Color3.new(0, 0, 0), 0.42)
	for at = 0, PIXELS * PIXELS - 1 do
		local column, row = at % PIXELS, at // PIXELS
		if buffer.readu8(plain, at) == 1 then
			local place = Vector2.new(column + 0.5 - PIXELS / 2, row + 0.5 - PIXELS / 2) / STUD
			local white, black =
				Studs.shade(place - Vector2.new(math.round(place.X), math.round(place.Y)))
			local r, g, b = read(at)
			local keep = 1 - white - black
			write(at, r * keep + 255 * white, g * keep + 255 * white, b * keep + 255 * white)
		elseif math.min(column, row, PIXELS - 1 - column, PIXELS - 1 - row) < OUTLINE then
			local r, g, b = read(at)
			if r + g + b < 60 then
				write(at, rim.R * 255, rim.G * 255, rim.B * 255)
			end
		end
	end
end

-- Nil when the device has no memory left for it; the button then stays plain.
function TileArt.build(kind: Kind, parent: Instance): ImageLabel?
	local size = Vector2.one * PIXELS
	local made, image = pcall(function()
		return AssetService:CreateEditableImage({ Size = size })
	end)
	if not made or not image then
		return nil
	end
	local unpacked, pixels = pcall(unpack, SOURCES[kind])
	if not unpacked then
		warn(`[TileArt] {kind}: {pixels}`)
		return nil
	end
	restyle(pixels)
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	local label = Instance.new("ImageLabel")
	label.Name = "Picture"
	label.BackgroundTransparency = 1
	label.ImageContent = Content.fromObject(image)
	label.Size = UDim2.fromScale(1, 1)
	label.Parent = parent
	return label
end

return TileArt
