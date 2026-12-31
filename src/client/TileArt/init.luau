--!strict
-- Painted pictures of menu buttons, kept in the code so that they need no upload. Each child is a
-- tar archive with one file, packed with Zstandard and written in Base64. The file holds all reds,
-- then all greens, blues and alphas; every value is the difference to the pixel on its left.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")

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
