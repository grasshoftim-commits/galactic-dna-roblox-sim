--!strict
-- The gene splicer of the fusion menu: two glass capsules with the parents, whose DNA flows as
-- turning strands into the core between them.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Picture = require(script.Parent.Picture)
local Sfx = require(script.Parent.Parent.Sfx)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

type Capsule = {
	button: TextButton,
	fill: UIGradient,
	line: UIStroke,
	picture: Picture.Picture,
	plus: TextLabel,
	name: TextLabel,
	rarity: TextLabel,
	ufo: TextLabel,
	color: Color3?, -- of the DNA inside
	dots: { Frame },
	from: Vector2, -- where its strand starts, as a share of the splicer
}

export type Splicer = {
	set: (index: number, def: Types.CreatureDef?, ufo: boolean) -> (),
	step: (busy: boolean) -> (), -- every frame while the menu is open
	free: () -> (), -- throws the pictures away
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local CENTER = Enum.TextXAlignment.Center
local PAIRS = 7 -- of dots in one strand
local WIDE = 1.7 -- from here on the core sits between the capsules, else below them

local Splicer = {}

local function buildCapsule(parent: Frame, index: number, onTap: () -> ()): Capsule
	local fill = Ui.new("UIGradient", { Rotation = 90 })
	local button = Ui.new("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,
		BackgroundColor3 = WHITE,
		Text = "",
		ZIndex = 3,
		Parent = parent,
	}, { Ui.corner(18), fill })
	local line = Ui.neon(button, COLORS.raised, 2, 9)
	button.Activated:Connect(function()
		Sfx.play("click")
		onTap()
	end)
	local picture = Picture.create({
		Position = UDim2.fromScale(0.04, 0.03),
		Size = UDim2.fromScale(0.92, 0.6),
		Parent = button,
	})
	picture.blank.Visible = false
	-- Reflection on the glass.
	Ui.new("Frame", {
		BackgroundColor3 = WHITE,
		Position = UDim2.fromScale(0.05, 0.08),
		Size = UDim2.new(0, 5, 0.5, 0),
		ZIndex = 2,
		Parent = button,
	}, {
		Ui.round(),
		Ui.new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.45, 1) }),
	})
	local plus = Ui.label("+", 60, {
		Font = Enum.Font.GothamBlack,
		Position = UDim2.fromScale(0.2, 0.08),
		Size = UDim2.fromScale(0.6, 0.5),
		TextColor3 = COLORS.cyan,
		TextXAlignment = CENTER,
		Parent = button,
	})
	local name = Ui.label("", 18, {
		Font = Enum.Font.GothamBlack,
		Position = UDim2.fromScale(0.05, 0.62),
		Size = UDim2.fromScale(0.9, 0.19),
		TextXAlignment = CENTER,
		Parent = button,
	})
	local rarity = Ui.label("", 14, {
		Position = UDim2.fromScale(0.05, 0.81),
		Size = UDim2.fromScale(0.9, 0.14),
		TextXAlignment = CENTER,
		Parent = button,
	})
	local ufo = Ui.label("🛸", 22, {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 0.1,
		Position = UDim2.new(1, -6, 0, 6),
		Size = UDim2.fromOffset(28, 28),
		TextXAlignment = CENTER,
		Visible = false,
		ZIndex = 3,
		Parent = button,
	})
	Ui.round().Parent = ufo
	Ui.stroke(Config.UFO_COLOR, 2).Parent = ufo
	local dots: { Frame } = {}
	for number = 1, PAIRS * 2 do
		dots[number] = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Visible = false,
			Parent = parent,
		}, { Ui.round() })
	end
	button.Name = `Capsule{index}`
	return {
		button = button,
		fill = fill,
		line = line,
		picture = picture,
		plus = plus,
		name = name,
		rarity = rarity,
		ufo = ufo,
		color = nil,
		dots = dots,
		from = Vector2.new(0.5, 0.5),
	}
end

-- Circle of light with a gap that turns.
local function buildRing(parent: Frame, size: number, thickness: number, color: Color3): UIGradient
	local gradient = Ui.new("UIGradient", {
		Color = ColorSequence.new(color, color:Lerp(WHITE, 0.4)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	local stroke = Ui.stroke(WHITE, thickness)
	gradient.Parent = stroke
	Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(size, size),
		Parent = parent,
	}, { Ui.round(), stroke })
	return gradient
end

function Splicer.build(root: Frame, onTap: (index: number) -> ()): Splicer
	local capsules: { Capsule } = {}
	for index = 1, 2 do
		capsules[index] = buildCapsule(root, index, function()
			onTap(index)
		end)
	end

	local core = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		ZIndex = 4,
		Parent = root,
	})
	local heart = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.78, 0.78),
		Parent = core,
	}, { Ui.round() })
	local heartFill: UIGradient = Ui.new("UIGradient", { Parent = heart })
	local disc = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.dark,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.62, 0.62),
		ZIndex = 2,
		Parent = core,
	}, { Ui.round() })
	local socket = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.62, 0.62),
		Parent = disc,
	})
	UiIcons.build("Dna", socket)
	local inner = buildRing(core, 0.9, 3, COLORS.violet)
	local outer = buildRing(core, 1.08, 2, COLORS.cyan)

	local center = Vector2.new(0.5, 0.5)
	local function arrange()
		local size = root.AbsoluteSize
		if size.X < 1 or size.Y < 1 then
			return
		end
		local wide = size.X > size.Y * WIDE
		center = if wide then Vector2.new(0.5, 0.5) else Vector2.new(0.5, 0.82)
		core.Position = UDim2.fromScale(center.X, center.Y)
		-- Never wider than the room between the capsules.
		local share = if wide then math.min(0.62, size.X * 0.24 / size.Y) else 0.31
		core.Size = UDim2.fromScale(share, share)
		for index, capsule in capsules do
			local side = if index == 1 then -1 else 1
			local middle = if wide
				then Vector2.new(0.5 + side * 0.32, 0.5)
				else Vector2.new(0.5 + side * 0.255, 0.32)
			capsule.button.Position = UDim2.fromScale(middle.X, middle.Y)
			capsule.button.Size = if wide
				then UDim2.new(0.35, -6, 1, -8)
				else UDim2.new(0.48, -6, 0.62, -6)
			capsule.from = if wide
				then middle - Vector2.new(side * 0.15, 0)
				else middle + Vector2.new(0, 0.28)
		end
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	arrange()

	local function set(index: number, def: Types.CreatureDef?, ufo: boolean)
		local capsule = capsules[index]
		local color = if def then Creatures.RARITY_COLORS[def.tier] else nil
		if def and capsule.picture.wanted ~= def then
			Ui.popIn(capsule.button, 0.88)
		end
		Picture.show(capsule.picture, def)
		capsule.color = color
		capsule.picture.view.Visible = def ~= nil
		capsule.plus.Visible = def == nil
		capsule.ufo.Visible = def ~= nil and ufo
		capsule.name.Text = if def then def.name else `DNA {index}`
		capsule.name.TextColor3 = if def then COLORS.text else COLORS.muted
		capsule.rarity.Text = if def then Creatures.RARITY_NAMES[def.tier] else "noch leer"
		capsule.rarity.TextColor3 = color or COLORS.muted
		local tint = color or COLORS.raised
		capsule.line.Color = tint:Lerp(WHITE, 0.25)
		capsule.fill.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, tint:Lerp(COLORS.dark, 0.72)),
			ColorSequenceKeypoint.new(0.55, tint:Lerp(COLORS.dark, if def then 0.45 else 0.7)),
			ColorSequenceKeypoint.new(1, COLORS.dark),
		})
		heartFill.Color = ColorSequence.new(
			capsules[1].color or COLORS.raised,
			capsules[2].color or COLORS.raised
		)
	end

	local function step(busy: boolean)
		local clock = if GuiService.ReducedMotionEnabled then 0 else os.clock()
		local hurry = if busy then 3 else 1
		local size = root.AbsoluteSize
		if size.X < 1 or size.Y < 1 then
			return
		end
		local breath = (math.sin(clock * 3 * hurry) + 1) / 2
		inner.Rotation = clock * 90 * hurry % 360
		outer.Rotation = -clock * 55 * hurry % 360
		heartFill.Rotation = clock * 40 * hurry % 360
		local pulse = 0.76 + breath * 0.08
		heart.Size = UDim2.fromScale(pulse, pulse)
		for index, capsule in capsules do
			local color = capsule.color
			if color then
				capsule.line.Thickness = 2 + breath
				Picture.turn(capsule.picture, math.sin(clock * 0.7 + index) * 0.6)
			else
				capsule.plus.TextTransparency = 0.15 + breath * 0.5
			end
			local way = (center - capsule.from) * size
			local across = if way.Magnitude > 1
				then Vector2.new(-way.Y, way.X).Unit
				else Vector2.zero
			for number, dot in capsule.dots do
				dot.Visible = color ~= nil
				if not color then
					continue
				end
				-- Two strands that wind around each other.
				local strand = number % 2 * 2 - 1
				local along = (clock * 0.3 * hurry + number // 2 / PAIRS) % 1
				local turn = along * math.pi * 2.4 + clock
				local swing = across * math.sin(turn) * strand * size.Y * 0.05 * (1 - along * 0.6)
				local spot = capsule.from * size + way * along + swing
				local width = math.max(size.Y * 0.032, 4) * (1.1 + math.cos(turn) * strand * 0.35)
				dot.Position = UDim2.fromScale(spot.X / size.X, spot.Y / size.Y)
				dot.Size = UDim2.fromOffset(width, width)
				dot.BackgroundColor3 = if strand == 1 then color else color:Lerp(WHITE, 0.55)
				dot.BackgroundTransparency = math.abs(along - 0.5) ^ 2 * 2
			end
		end
	end

	return {
		set = set,
		step = step,
		free = function()
			for _, capsule in capsules do
				Picture.show(capsule.picture, nil)
			end
		end,
	}
end

return Splicer
