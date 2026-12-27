--!strict
-- Chains of small LEDs on the edge of buttons and panels, with lights that run around them.
-- One slow loop drives all chains, touches only LEDs that change and skips everything hidden.

local GuiService = game:GetService("GuiService")

type Chain = {
	target: GuiObject,
	holder: Frame,
	color: Color3,
	palette: { Color3 }, -- by brightness, 1 = resting
	dots: { Frame },
	levels: { number },
	laid: Vector2, -- size the dots were placed for
	last: Vector2, -- size at the last step; the dots wait until it stops changing
}

local STEP_SECONDS = 0.11
local GAP = 19 -- pixels between two LEDs
local DOT = 5
local OUTSIDE = 3 -- the LEDs sit on the neon line, a little outside of the element
local PERIOD = 10 -- LEDs between two running lights
local WHITE = Color3.new(1, 1, 1)
local DARK = Color3.fromRGB(10, 12, 28)

local LedChain = {}

local chains: { [GuiObject]: Chain } = {}
local running = false
local head = 0

local function shown(target: GuiObject): boolean
	local current: Instance? = target
	while current do
		if current:IsA("GuiObject") then
			if not current.Visible then
				return false
			end
		elseif current:IsA("ScreenGui") then
			return current.Enabled
		end
		current = current.Parent
	end
	return false
end

local function paletteOf(color: Color3): { Color3 }
	return {
		color:Lerp(DARK, 0.35),
		color:Lerp(WHITE, 0.15),
		color:Lerp(WHITE, 0.5),
		color:Lerp(WHITE, 0.92),
	}
end

local function layout(chain: Chain)
	local target, size = chain.target, chain.target.AbsoluteSize
	chain.laid = size
	-- Children live inside the padding, the chain has to reach the real edge.
	local padding = target:FindFirstChildOfClass("UIPadding")
	local left = OUTSIDE + (if padding then padding.PaddingLeft.Offset else 0)
	local right = OUTSIDE + (if padding then padding.PaddingRight.Offset else 0)
	local top = OUTSIDE + (if padding then padding.PaddingTop.Offset else 0)
	local bottom = OUTSIDE + (if padding then padding.PaddingBottom.Offset else 0)
	chain.holder.Position = UDim2.fromOffset(-left, -top)
	chain.holder.Size = UDim2.new(1, left + right, 1, top + bottom)

	local corner = target:FindFirstChildOfClass("UICorner")
	local radius = OUTSIDE
	if corner then
		local short = math.min(size.X, size.Y)
		local wanted = corner.CornerRadius.Offset + corner.CornerRadius.Scale * short
		radius += math.min(wanted, short / 2)
	end

	-- Clockwise from the top left; every side leaves out the round corners.
	local spots: { UDim2 } = {}
	local function side(length: number, at: (share: number, shift: number) -> UDim2)
		local straight = length + OUTSIDE * 2 - radius * 2
		local count = if straight < 8 then 0 else math.max(1, math.round(straight / GAP))
		for index = 1, count do
			local share = (index - 0.5) / count
			table.insert(spots, at(share, radius * (1 - 2 * share)))
		end
	end
	side(size.X, function(share, shift)
		return UDim2.new(share, shift, 0, 0)
	end)
	side(size.Y, function(share, shift)
		return UDim2.new(1, 0, share, shift)
	end)
	side(size.X, function(share, shift)
		return UDim2.new(1 - share, -shift, 1, 0)
	end)
	side(size.Y, function(share, shift)
		return UDim2.new(0, 0, 1 - share, -shift)
	end)

	for index, spot in spots do
		local dot = chain.dots[index]
		if not dot then
			dot = Instance.new("Frame")
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.BorderSizePixel = 0
			dot.Size = UDim2.fromOffset(DOT, DOT)
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(1, 0)
			round.Parent = dot
			dot.Parent = chain.holder
			chain.dots[index] = dot
		end
		dot.Position = spot
		chain.levels[index] = 0
	end
	for index = #chain.dots, #spots + 1, -1 do
		chain.dots[index]:Destroy()
		chain.dots[index] = nil
		chain.levels[index] = nil
	end
end

local function light(chain: Chain)
	local count = #chain.dots
	if count == 0 then
		return
	end
	local period = count / math.max(1, math.round(count / PERIOD))
	for index, dot in chain.dots do
		local behind = (head - index) % period
		local level = if behind < 1 then 4 elseif behind < 2 then 3 elseif behind < 3 then 2 else 1
		if chain.levels[index] ~= level then
			chain.levels[index] = level
			dot.BackgroundColor3 = chain.palette[level]
		end
	end
end

local function run()
	while next(chains) do
		if not GuiService.ReducedMotionEnabled then
			head += 1
		end
		for _, chain in chains do
			if not shown(chain.target) then
				continue
			end
			local size = chain.target.AbsoluteSize
			-- Hovering scales a button by a few percent, that needs no new dots.
			local change = (size - chain.laid).Magnitude
			if size == chain.last and change > math.max(4, chain.laid.Magnitude * 0.07) then
				layout(chain)
			end
			chain.last = size
			light(chain)
		end
		task.wait(STEP_SECONDS)
	end
	running = false
end

-- Adds a chain, or gives the existing one a new colour. The target must not have a UIListLayout.
function LedChain.add(target: GuiObject, color: Color3)
	local known = chains[target]
	if known then
		if known.color ~= color then
			known.color = color
			known.palette = paletteOf(color)
			table.clear(known.levels)
		end
		return
	end
	local holder = Instance.new("Frame")
	holder.Name = "Leds"
	holder.BackgroundTransparency = 1
	holder.Interactable = false
	holder.ZIndex = 6
	holder.Parent = target
	chains[target] = {
		target = target,
		holder = holder,
		color = color,
		palette = paletteOf(color),
		dots = {},
		levels = {},
		laid = Vector2.zero,
		last = Vector2.zero,
	}
	holder.Destroying:Once(function()
		chains[target] = nil
	end)
	if not running then
		running = true
		task.spawn(run)
	end
end

function LedChain.remove(target: GuiObject)
	local chain = chains[target]
	if chain then
		chains[target] = nil
		chain.holder:Destroy()
	end
end

return LedChain
