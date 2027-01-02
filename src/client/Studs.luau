--!strict
-- The studs of a toy brick as a pattern over buttons, tiles and panels. One small picture is drawn by
-- the game itself and shared by all of them, so nothing has to be uploaded. It only holds light and
-- shadow, so it fits every colour.

local AssetService = game:GetService("AssetService")

local PIXELS = 64 -- of one stud with its surroundings
local RADIUS = 0.33 -- of the stud, share of the picture
local SOFT = 0.03 -- width of a soft edge
local RIM = 0.06 -- width of the bright and the dark side of the stud
local LIGHT = Vector2.new(-0.6, -0.8) -- where the light comes from

local Studs = {}

local image: EditableImage? = nil
local tried = false

-- 1 inside, 0 outside, with a soft edge.
local function inside(distance: number, radius: number): number
	return math.clamp((radius - distance) / SOFT + 0.5, 0, 1)
end

-- How much white and how much black lies on a point of the picture; both from 0 to 1, and one of them
-- is 0. `at` counts from the middle of the stud, one stud is 1 wide.
function Studs.shade(at: Vector2): (number, number)
	local away = at.Magnitude
	local stud = inside(away, RADIUS)
	local side = if away > 0 then at.Unit:Dot(LIGHT) else 0
	local rim = stud * (1 - inside(away, RADIUS - RIM))
	-- The top is a little brighter, one side of the rim shines and the other one is dark.
	local white = math.max(stud * 0.16, rim * math.max(side, 0) * 0.75)
	local shadow = inside((at + LIGHT * 0.07).Magnitude, RADIUS + 0.05) * (1 - stud) * 0.34
	local black = math.max(rim * math.max(-side, 0) * 0.45, shadow)
	if white >= black then
		return white, 0
	end
	return 0, black
end

local function draw(): buffer
	local pixels = buffer.create(PIXELS * PIXELS * 4)
	local middle = Vector2.one / 2
	for row = 0, PIXELS - 1 do
		for column = 0, PIXELS - 1 do
			local at = Vector2.new(column + 0.5, row + 0.5) / PIXELS - middle
			local white, black = Studs.shade(at)
			local bright = white > 0
			local offset = (row * PIXELS + column) * 4
			local value = if bright then 255 else 0
			for channel = 0, 2 do
				buffer.writeu8(pixels, offset + channel, value)
			end
			buffer.writeu8(pixels, offset + 3, math.round(math.max(white, black) * 255))
		end
	end
	return pixels
end

local function imageOf(): EditableImage?
	if not tried then
		tried = true
		local size = Vector2.one * PIXELS
		local made, result = pcall(function()
			return AssetService:CreateEditableImage({ Size = size })
		end)
		if made and result then
			result:WritePixelsBuffer(Vector2.zero, size, draw())
			image = result
		end
	end
	return image
end

-- Lays the pattern over the target, below everything else in it. `tile` is the size of one stud in
-- pixels. Nil when the device has no memory left; the surface then stays plain.
function Studs.add(
	target: GuiObject,
	tile: number,
	radius: number,
	transparency: number
): ImageLabel?
	local picture = imageOf()
	if not picture then
		return nil
	end
	local label = Instance.new("ImageLabel")
	label.Name = "Studs"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.ImageContent = Content.fromObject(picture)
	label.ImageTransparency = transparency
	label.ScaleType = Enum.ScaleType.Tile
	label.Size = UDim2.fromScale(1, 1)
	label.TileSize = UDim2.fromOffset(tile, tile)
	label.ZIndex = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = label
	label.Parent = target
	return label
end

return Studs
