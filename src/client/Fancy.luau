--!strict
-- Special effects for things on the screen: letters in running rainbow colours or with a glint, rays of
-- light that turn, sparks that twinkle, rings that spread. Nothing moves while it is out of sight.

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Paint = require(script.Parent.Show.Paint)
local Ui = require(script.Parent.Ui)

type Step = (time: number) -> ()
type Effect = { target: GuiObject, steps: { Step }, seen: boolean }

local WHITE = Color3.new(1, 1, 1)
local MIDDLE = Vector2.new(0.5, 0.5)
local LOOK = 0.2 -- seconds between two checks of what is in sight

local Fancy = {}

local effects: { [GuiObject]: Effect } = {}
local connection: RBXScriptConnection? = nil
local nextLook = 0

local function isSeen(target: GuiObject): boolean
	local one: Instance? = target
	while one do
		if one:IsA("GuiObject") and not one.Visible then
			return false
		elseif one:IsA("ScreenGui") then
			return one.Enabled
		end
		one = one.Parent
	end
	return false
end

local function update()
	local now = os.clock()
	local look = now >= nextLook
	if look then
		nextLook = now + LOOK
	end
	for _, effect in effects do
		if look then
			effect.seen = isSeen(effect.target)
		end
		if effect.seen then
			for _, step in effect.steps do
				step(now)
			end
		end
	end
	if not next(effects) and connection then
		connection:Disconnect()
		connection = nil
	end
end

-- Calls `step` in every frame in which the target can be seen, until it is destroyed.
function Fancy.animate(target: GuiObject, step: Step)
	local effect = effects[target]
	if effect then
		table.insert(effect.steps, step)
		return
	end
	effects[target] = { target = target, steps = { step }, seen = false }
	nextLook = 0
	target.Destroying:Once(function()
		effects[target] = nil
	end)
	if not connection then
		connection = RunService.PreRender:Connect(update)
	end
end

-- Five colours next to each other that wander on.
function Fancy.rainbowAt(time: number, strength: number?): ColorSequence
	local points: { ColorSequenceKeypoint } = {}
	for index = 0, 4 do
		local hue = (time * 0.35 - index * 0.17) % 1
		points[index + 1] =
			ColorSequenceKeypoint.new(index / 4, Color3.fromHSV(hue, strength or 0.6, 1))
	end
	return ColorSequence.new(points)
end

local function gradientOf(target: GuiObject): UIGradient
	local known = target:FindFirstChild("FancyFill")
	if known and known:IsA("UIGradient") then
		return known
	end
	return Ui.new("UIGradient", { Name = "FancyFill", Parent = target })
end

-- Letters, or a white surface, in all colours.
function Fancy.rainbow(target: GuiObject, strength: number?)
	local gradient = gradientOf(target)
	gradient.Rotation = 12
	Fancy.animate(target, function(time)
		gradient.Color = Fancy.rainbowAt(time, strength)
	end)
end

-- Shining letters like polished metal; a glint runs over them.
function Fancy.shine(target: GuiObject, color: Color3)
	local gradient = gradientOf(target)
	local deep = color:Lerp(Color3.new(0, 0, 0), 0.12)
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, deep),
		ColorSequenceKeypoint.new(0.4, color:Lerp(WHITE, 0.25)),
		ColorSequenceKeypoint.new(0.5, WHITE),
		ColorSequenceKeypoint.new(0.6, color:Lerp(WHITE, 0.25)),
		ColorSequenceKeypoint.new(1, deep),
	})
	gradient.Rotation = 20
	local late = math.random() * 2
	Fancy.animate(target, function(time)
		gradient.Offset = Vector2.new((time * 0.8 + late) % 2.6 - 1.3, 0)
	end)
end

-- Swells and shrinks, and sways a little. The target must not have another UIScale.
function Fancy.breathe(target: GuiObject, amount: number, speed: number, sway: number?)
	local scale: UIScale = Ui.new("UIScale", { Parent = target })
	local turn = target.Rotation
	local late = math.random() * 6
	Fancy.animate(target, function(time)
		scale.Scale = 1 + math.sin(time * speed + late) * amount
		target.Rotation = turn + math.sin(time * speed * 0.6 + late) * (sway or 0)
	end)
end

-- One of the painted pictures, "rays" or "glow", as a square in the middle of its parent. `size` is a
-- share of the shorter side.
function Fancy.light(parent: Instance, kind: string, color: Color3, size: number): ImageLabel
	local label: ImageLabel = Ui.new("ImageLabel", {
		Name = "Light",
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		ImageColor3 = color,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(size, size),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = 0,
		Parent = parent,
	})
	Paint.wear(label, kind)
	return label
end

-- Rounded window that cuts off everything inside, even what is turned.
function Fancy.window(parent: Instance, radius: number, layer: number?): CanvasGroup
	return Ui.new("CanvasGroup", {
		Name = "Window",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = layer or 1,
		Parent = parent,
	}, { Ui.corner(radius) })
end

-- Rays of light that turn behind something.
function Fancy.rays(parent: Instance, color: Color3, size: number, speed: number?): ImageLabel
	local label = Fancy.light(parent, "rays", color, size)
	Fancy.animate(label, function(time)
		label.Rotation = time * (speed or 14) % 360
	end)
	return label
end

-- Star with four points, drawn with two thin bars.
local function buildStar(parent: Instance, color: Color3, layer: number): Frame
	local star = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		ZIndex = layer,
		Parent = parent,
	})
	for index = 0, 1 do
		Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundColor3 = color,
			Position = UDim2.fromScale(0.5, 0.5),
			Rotation = index * 90,
			Size = UDim2.fromScale(1, 0.16),
			ZIndex = layer,
			Parent = star,
		}, {
			Ui.round(),
			Ui.new("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		})
	end
	return star
end

-- Little stars that light up at other places all the time. `size` in pixels.
function Fancy.sparkles(
	parent: GuiObject,
	color: Color3,
	count: number,
	size: number,
	layer: number?
)
	for index = 1, count do
		local star = buildStar(parent, if index % 2 == 0 then WHITE else color, layer or 4)
		local round = -1
		local pace = 0.7 + math.random() * 0.7
		local late = math.random() * 3
		Fancy.animate(star, function(time)
			local now = time * pace + late
			if math.floor(now) ~= round then
				round = math.floor(now)
				star.Position =
					UDim2.fromScale(0.06 + math.random() * 0.88, 0.06 + math.random() * 0.8)
			end
			local wide = math.sin(now % 1 * math.pi) * size
			star.Size = UDim2.fromOffset(wide, wide)
			star.Rotation = now % 1 * 90
		end)
	end
end

-- A ring that spreads from a place and fades away. `reach`: share of the height of the screen.
function Fancy.ring(parent: GuiObject, at: UDim2, color: Color3, reach: number, seconds: number)
	local ring = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = at,
		ZIndex = 11,
		Parent = parent,
	}, { Ui.round() })
	local line = Ui.new("UIStroke", { Color = color, Thickness = 12, Parent = ring })
	local wide = parent.AbsoluteSize.Y * reach
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local tween = TweenService:Create(ring, info, { Size = UDim2.fromOffset(wide, wide) })
	tween.Completed:Once(function()
		ring:Destroy()
	end)
	tween:Play()
	TweenService:Create(line, info, { Thickness = 0, Transparency = 1 }):Play()
end

-- Pieces that fly out of a place and fall. `power`: share of the screen they reach.
function Fancy.burst(parent: GuiObject, at: UDim2, count: number, power: number, colors: { Color3 })
	for index = 1, count do
		local angle = math.random() * math.pi * 2
		local far = power * (0.35 + math.random() * 0.65)
		local size = math.random(7, 17)
		local piece = Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundColor3 = colors[index % #colors + 1],
			Position = at,
			Rotation = math.random(0, 90),
			Size = UDim2.fromOffset(size, if index % 3 == 0 then size else size * 0.55),
			ZIndex = 12,
			Parent = parent,
		}, { Ui.corner(3) })
		local seconds = 0.9 + math.random() * 1.1
		local goal = at + UDim2.fromScale(math.cos(angle) * far, math.sin(angle) * far + 0.12)
		local flight = TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(piece, flight, {
			Position = goal,
			Rotation = math.random(-540, 540),
		}):Play()
		local fade = TweenService:Create(
			piece,
			TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ BackgroundTransparency = 1 }
		)
		fade.Completed:Once(function()
			piece:Destroy()
		end)
		fade:Play()
	end
end

-- Zigzag of light between two places (shares of the parent). It is gone after a moment.
function Fancy.bolt(parent: GuiObject, from: Vector2, to: Vector2, color: Color3, seconds: number)
	local room = parent.AbsoluteSize
	local a, b = from * room, to * room
	local along = b - a
	if along.Magnitude < 1 then
		return
	end
	local side = Vector2.new(-along.Y, along.X).Unit
	local last = a
	for index = 1, 6 do
		local wild = if index == 6 then 0 else (math.random() - 0.5) * along.Magnitude * 0.24
		local point = a + along * (index / 6) + side * wild
		local way = point - last
		local middle = (point + last) / 2
		local bar = Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundColor3 = color:Lerp(WHITE, 0.55),
			Position = UDim2.fromOffset(middle.X, middle.Y),
			Rotation = math.deg(math.atan2(way.Y, way.X)),
			Size = UDim2.fromOffset(way.Magnitude + 4, 5),
			ZIndex = 10,
			Parent = parent,
		}, {
			Ui.round(),
			Ui.new("UIStroke", { Color = color, Thickness = 3, Transparency = 0.35 }),
		})
		task.delay(seconds, bar.Destroy, bar)
		last = point
	end
end

return Fancy
