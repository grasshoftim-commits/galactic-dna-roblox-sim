--!strict
-- Two lines of thick comic letters at the top of the fusion show: a big one that jumps whenever it
-- changes, e.g. "GOLD!", and a small word that belongs to it.

local TweenService = game:GetService("TweenService")

local Fancy = require(script.Parent.Parent.Fancy)
local Ui = require(script.Parent.Parent.Ui)

export type Handle = {
	set: (big: string, small: string, color: Color3) -> (),
	step: () -> (),
	close: () -> (),
}

local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(8, 8, 20)
local KICK = 0.4 -- how much larger the letters are for a moment

local Title = {}

Title.NAME = "ShowTitle"

-- Climbs evenly in powers, so that huge numbers do not jump at the end.
function Title.between(from: number, to: number, share: number): number
	return math.round(math.max(from, 1) ^ (1 - share) * to ^ share)
end

function Title.new(root: Frame): Handle
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.18),
		Size = UDim2.fromScale(0.94, 0.2),
		Name = Title.NAME,
		ZIndex = 5,
		Parent = root,
	})
	local scale = Ui.new("UIScale", { Parent = holder })
	-- Light behind the letters, as soon as they say something.
	local rays = Fancy.rays(holder, WHITE, 3.2, 24)
	rays.Position = UDim2.fromScale(0.5, 0.62)
	rays.ImageTransparency = 1
	local function line(
		maxSize: number,
		y: number,
		height: number,
		thick: number
	): (TextLabel, UIGradient)
		local label = Ui.label("", maxSize, {
			Font = Enum.Font.FredokaOne,
			Position = UDim2.fromScale(0, y),
			Size = UDim2.fromScale(1, height),
			TextColor3 = WHITE,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 5,
			Parent = holder,
		})
		Ui.new("UIStroke", { Color = INK, Thickness = thick, Parent = label })
		return label, Ui.new("UIGradient", { Rotation = 90, Parent = label })
	end
	local small, smallTint = line(40, 0, 0.36, 3)
	local big, bigTint = line(96, 0.36, 0.64, 5)

	local kickedAt = os.clock()
	local closed = false

	local function paint(word: string, color: Color3)
		small.Text = word
		local fade = ColorSequence.new(color:Lerp(WHITE, 0.7), color)
		bigTint.Color, smallTint.Color = fade, fade
		rays.ImageColor3 = color:Lerp(WHITE, 0.2)
		rays.ImageTransparency = 0.3
		kickedAt = os.clock()
	end
	return {
		set = function(text, word, color)
			big.Text = text
			paint(word, color)
		end,
		step = function()
			if closed then
				return
			end
			local now = os.clock()
			scale.Scale = 1 + KICK * math.exp(-8 * (now - kickedAt))
			holder.Rotation = math.sin(now * 2.1) * 1.4
		end,
		close = function()
			if closed then
				return
			end
			closed = true
			local info = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			local tween = TweenService:Create(scale, info, { Scale = 0 })
			tween.Completed:Once(function()
				holder:Destroy()
			end)
			tween:Play()
		end,
	}
end

return Title
