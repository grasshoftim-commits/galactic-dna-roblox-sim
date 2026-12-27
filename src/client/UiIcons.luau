--!strict
-- Icons made of UI blocks, so they need no uploads and stay sharp at every size.

export type Kind = "Dna" | "Monster" | "Rebirth" | "Speed" | "Coin"

local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(14, 12, 34)
local CYAN = Color3.fromRGB(70, 240, 255)
local PINK = Color3.fromRGB(255, 90, 210)
local GOLD = Color3.fromRGB(255, 214, 60)
local GREEN = Color3.fromRGB(80, 255, 140)

local UiIcons = {}

-- All numbers are shares of the icon; x and y are the middle of the block.
local function block(
	parent: Instance,
	x: number,
	y: number,
	width: number,
	height: number,
	color: Color3,
	radius: number?,
	rotation: number?
): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	frame.Position = UDim2.fromScale(x, y)
	frame.Rotation = rotation or 0
	frame.Size = UDim2.fromScale(width, height)
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(radius, 0)
		corner.Parent = frame
	end
	frame.Parent = parent
	return frame
end

local function dna(icon: Frame)
	for index = 0, 6 do
		local y = 0.07 + index * 0.143
		local swing = math.sin(index / 6 * math.pi * 2 + 0.5) * 0.34
		block(icon, 0.5, y, math.abs(swing) * 2, 0.06, WHITE)
		block(icon, 0.5 + swing, y, 0.2, 0.2, CYAN, 1)
		block(icon, 0.5 - swing, y, 0.2, 0.2, PINK, 1)
	end
end

local function monster(icon: Frame)
	local skin = Color3.fromRGB(125, 60, 215)
	for _, side in { -1, 1 } do
		block(icon, 0.5 + side * 0.33, 0.17, 0.15, 0.36, GOLD, 0.3, side * 24)
	end
	block(icon, 0.5, 0.58, 0.88, 0.72, skin, 0.22)
	for _, side in { -1, 1 } do
		block(icon, 0.5 + side * 0.21, 0.48, 0.28, 0.2, INK, 0.3, side * -14)
		block(icon, 0.5 + side * 0.19, 0.49, 0.13, 0.14, GREEN, 1)
	end
	block(icon, 0.5, 0.77, 0.6, 0.18, INK, 0.3)
	for index = -1, 1 do
		block(icon, 0.5 + index * 0.18, 0.73, 0.1, 0.12, WHITE, 0.2)
	end
end

local function rebirth(icon: Frame)
	local ring = block(icon, 0.5, 0.5, 0.86, 0.86, INK, 1)
	local stroke = Instance.new("UIStroke")
	stroke.Color = GOLD
	stroke.Thickness = 3
	stroke.Parent = ring
	block(icon, 0.5, 0.58, 0.15, 0.44, WHITE, 0.3)
	for _, side in { -1, 1 } do
		block(icon, 0.5 + side * 0.12, 0.38, 0.14, 0.4, WHITE, 0.4, side * -45)
	end
end

local function speed(icon: Frame)
	for index, color in { CYAN, GREEN } do
		local x = 0.1 + index * 0.27
		for _, side in { -1, 1 } do
			block(icon, x, 0.5 + side * 0.17, 0.16, 0.52, color, 0.4, side * 40)
		end
	end
end

local function coin(icon: Frame)
	block(icon, 0.5, 0.5, 1, 1, Color3.fromRGB(205, 120, 10), 1)
	block(icon, 0.5, 0.47, 0.94, 0.92, GOLD, 1)
	block(icon, 0.5, 0.48, 0.72, 0.72, Color3.fromRGB(255, 180, 25), 1)
	local sign = Instance.new("TextLabel")
	sign.BackgroundTransparency = 1
	sign.Font = Enum.Font.GothamBlack
	sign.Position = UDim2.fromScale(0.15, 0.13)
	sign.Size = UDim2.fromScale(0.7, 0.7)
	sign.Text = "$"
	sign.TextColor3 = Color3.fromRGB(110, 55, 0)
	sign.TextScaled = true
	sign.Parent = icon
end

local DRAW: { [Kind]: (Frame) -> () } = {
	Dna = dna,
	Monster = monster,
	Rebirth = rebirth,
	Speed = speed,
	Coin = coin,
}

-- A square that fits into its parent.
function UiIcons.build(kind: Kind, parent: Instance): Frame
	local icon = Instance.new("Frame")
	icon.Name = "Icon"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromScale(1, 1)
	local square = Instance.new("UIAspectRatioConstraint")
	square.Parent = icon
	DRAW[kind](icon)
	icon.Parent = parent
	return icon
end

return UiIcons
