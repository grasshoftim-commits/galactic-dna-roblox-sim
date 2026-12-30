--!strict
-- Two lines of thick comic letters at the top of the fusion show: a big one that jumps whenever it
-- changes, e.g. "GOLD!", and a small word that belongs to it.

local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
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

-- Shows "1 zu 1.100.005" again while a scene runs, so that nobody forgets how rare it is.
-- `from` and `to`: seconds of the scene.
function Title.remind(
	stage: Kit.Stage,
	act: Kit.Act,
	odds: number,
	color: Color3,
	from: number,
	to: number
): Kit.Act
	local shown: Frame? = nil
	local scale: UIScale
	local function hide()
		if shown then
			shown:Destroy()
			shown = nil
		end
	end
	local update, finish = act.update, act.finish
	act.update = function(share, time)
		update(share, time)
		if time < from or time >= to then
			hide()
			return
		end
		local holder = shown
		if not holder then
			local new: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Name = Title.NAME, -- goes away with everything else when the scenes are skipped
				Position = UDim2.fromScale(0.5, 0.155),
				Size = UDim2.fromScale(0.8, 0.1),
				ZIndex = 5,
				Parent = stage.root,
			})
			scale = Ui.new("UIScale", { Parent = new })
			local label = Ui.label(`1 zu {Ui.dots(odds)}`, 80, {
				Font = Enum.Font.FredokaOne,
				Size = UDim2.fromScale(1, 1),
				TextColor3 = WHITE,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
				Parent = new,
			})
			Ui.new("UIGradient", {
				Color = ColorSequence.new(color:Lerp(WHITE, 0.75), color),
				Rotation = 90,
				Parent = label,
			})
			shown, holder = new, new
		end
		-- Jumps in, breathes and shrinks away.
		local since, left = time - from, to - time
		scale.Scale = (1 + 0.5 * math.exp(-9 * since) + math.sin(since * 5) * 0.025)
			* math.clamp(left / 0.2, 0.01, 1);
		(holder :: Frame).Rotation = math.sin(since * 2.3) * 1.2
	end
	act.finish = function()
		hide()
		if finish then
			finish()
		end
	end
	return act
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
