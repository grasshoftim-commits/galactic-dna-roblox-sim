--!strict
-- What lies over the picture when a new creature is shown: the huge number, a ribbon with its rarity,
-- its name in shining letters, a toy tile for everything special about it and the money it earns.
-- Everything lands one after the other, with confetti and light at the edges for the rare ones.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local Score = require(script.Parent.Score)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

export type Reveal = {
	def: Types.CreatureDef,
	trait: Types.Trait?,
	quality: number,
	size: Types.Size,
	odds: number, -- the N of "1 in N", see MutationLogic.showOdds
	ufo: boolean?, -- has the UFO trait on top
	parents: { Types.CreatureDef }, -- two of them
	quick: boolean, -- without the scenes, e.g. on the treadmill
}
type Chip = { icon: UiIcons.Kind, caption: string, value: string, color: Color3 }
type Step = (time: number) -> ()

local WHITE, BLACK = Kit.WHITE, Kit.BLACK
local COLORS = Ui.COLORS
local INK = Ui.INK
local CENTER = Enum.TextXAlignment.Center
local COUNT_SECONDS = 0.8
-- When everything lands, in seconds.
local RIBBON_AT, NAME_AT, CHIPS_AT, CHIP_GAP = 0.1, 0.28, 0.5, 0.11
local CONFETTI_TIER, COLORFUL_TIER = 4, 8
local CONFETTI = 54
local PARTY = { COLORS.gold, COLORS.pink, COLORS.sky, COLORS.green, COLORS.violet, WHITE }

-- The part of the screen with name, tiles and money.
local BLOCK_POSITION, BLOCK_SIZE = UDim2.fromScale(0.5, 0.975), UDim2.fromScale(0.94, 0.37)
local BLOCK_LIMIT = Vector2.new(980, 380)

local Board = {}

-- "GROSS": upper() only knows plain letters.
function Board.shout(size: Types.Size): string
	return (size.name:gsub("ß", "SS"):upper())
end

-- "3x größer, 5x Geld"
function Board.effectOf(size: Types.Size): string
	return `{Balance.formatFactor(size.scale)}x größer, {Balance.formatFactor(size.multiplier)}x Geld`
end

-- Jumps in with a swing; 0 before `at`.
local function landed(time: number, at: number): number
	return if time < at then 0 else math.max(Kit.overshoot((time - at) / 0.32), 0)
end

local function rainbow(time: number): ColorSequence
	local points: { ColorSequenceKeypoint } = {}
	for index = 0, 4 do
		local hue = (time * 0.3 + index * 0.16) % 1
		points[index + 1] = ColorSequenceKeypoint.new(index / 4, Color3.fromHSV(hue, 0.6, 1))
	end
	return ColorSequence.new(points)
end

-- The final number on top of the screen. Returns what moves it.
function Board.number(
	parent: Instance,
	odds: number,
	color: Color3,
	from: number,
	colorful: boolean
): Step
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.095),
		Size = UDim2.fromScale(0.94, 0.15),
		ZIndex = 6,
		Parent = parent,
	})
	local scale: UIScale = Ui.new("UIScale", { Parent = holder })
	local label = Ui.tileLabel("1 zu 1", 100, {
		Size = UDim2.fromScale(1, 1),
		TextColor3 = WHITE,
		TextXAlignment = CENTER,
		ZIndex = 6,
		Parent = holder,
	})
	local gradient: UIGradient = Ui.new("UIGradient", {
		Color = ColorSequence.new(color:Lerp(WHITE, 0.75), color),
		Rotation = 90,
		Parent = label,
	})
	return function(time)
		holder.Visible = time >= 0
		local share = math.clamp(time / COUNT_SECONDS, 0, 1)
		label.Text = `1 zu {Ui.dots(Title.between(from, odds, share))}`
		local since = math.max(time - COUNT_SECONDS, 0)
		scale.Scale = 0.6 + 0.4 * share + 0.28 * math.exp(-7 * since) * share ^ 6
		holder.Rotation = math.sin(time * 1.7) * 0.8
		if colorful then
			-- The rarest numbers shine in all colours.
			gradient.Rotation = 0
			gradient.Color = rainbow(time)
		end
	end
end

local function titleOf(reveal: Reveal): string
	local trait, size = reveal.trait, reveal.size
	if size.scale > 1 then
		return `{Board.shout(size)}! {Board.effectOf(size)}`
	elseif reveal.def.ultra then
		return "ULTRA-PET!!!"
	elseif trait then
		return `{trait.name:upper()}-MUTATION!`
	elseif reveal.ufo then
		return "UFO-MUTATION!"
	elseif reveal.def.tier >= 5 then
		return "UNGLAUBLICH!"
	end
	return "Neues Mutanten-Pet!"
end

local function chipsOf(reveal: Reveal): { Chip }
	local chips: { Chip } = {}
	local trait, size = reveal.trait, reveal.size
	local function add(icon: UiIcons.Kind, caption: string, value: string, color: Color3)
		table.insert(chips, { icon = icon, caption = caption, value = value, color = color })
	end
	if trait then
		add("Rebirth", trait.name, `x{Ui.income(trait.multiplier)}`, trait.color)
	end
	if size.scale > 1 then
		add("Monster", size.name, `x{Balance.formatFactor(size.multiplier)}`, size.color)
	end
	if reveal.ufo then
		add("Ufo", "UFO", `x{Ui.income(Config.UFO_MULTIPLIER)}`, Config.UFO_COLOR)
	end
	if reveal.def.strongBody then
		add("Speed", "Starker Körper", `x{Ui.income(Config.MUTATION_BODY_BONUS)}`, COLORS.orange)
	end
	add("Dna", "Qualität", Ui.percent(reveal.quality), COLORS.blue)
	return chips
end

-- Tile with an icon on the left, a small word and a large value.
local function buildChip(
	parent: Instance,
	chip: Chip,
	x: number,
	width: number
): (UIScale, TextLabel)
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(x + width / 2, 0.79),
		Size = UDim2.new(width, -10, 0.34, 0),
		ZIndex = 6,
		Parent = parent,
	})
	local scale: UIScale = Ui.new("UIScale", { Scale = 0, Parent = holder })
	-- Very bright colours would swallow the white letters.
	local hue, full, value = chip.color:ToHSV()
	local color = Color3.fromHSV(hue, math.max(full, 0.45), math.min(value, 0.95))
	local tile = Ui.tile({
		Size = UDim2.fromScale(1, 1),
		ZIndex = 6,
		Parent = holder,
	}, color)
	local spot = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.04, 0.45),
		Size = UDim2.fromScale(0.3, 0.84),
		ZIndex = 7,
		Parent = tile,
	})
	UiIcons.build(chip.icon, spot).ZIndex = 7
	Ui.tileLabel(chip.caption, 18, {
		Position = UDim2.fromScale(0.36, 0.08),
		Size = UDim2.fromScale(0.6, 0.3),
		TextXAlignment = CENTER,
		ZIndex = 7,
		Parent = tile,
	})
	-- A space that never breaks keeps number and unit on one line.
	local number = Ui.tileLabel((chip.value:gsub(" ", "\u{A0}")), 34, {
		Position = UDim2.fromScale(0.36, 0.38),
		Size = UDim2.fromScale(0.6, 0.45),
		TextXAlignment = CENTER,
		ZIndex = 7,
		Parent = tile,
	})
	return scale, number
end

-- Light that comes in from all four edges of the screen.
local function buildEdges(parent: Instance, color: Color3): Step
	local frames: { Frame } = {}
	for index, edge in
		{
			{ x = 0, y = 0, w = 1, h = 0.22, turn = 90 },
			{ x = 0, y = 0.78, w = 1, h = 0.22, turn = 270 },
			{ x = 0, y = 0, w = 0.13, h = 1, turn = 0 },
			{ x = 0.87, y = 0, w = 0.13, h = 1, turn = 180 },
		}
	do
		frames[index] = Ui.new("Frame", {
			BackgroundColor3 = color,
			Position = UDim2.fromScale(edge.x, edge.y),
			Size = UDim2.fromScale(edge.w, edge.h),
			ZIndex = 2,
			Parent = parent,
		}, {
			Ui.new("UIGradient", {
				Rotation = edge.turn,
				Transparency = NumberSequence.new(0, 1),
			}),
		})
	end
	return function(time)
		local shown = math.clamp(time / 0.4, 0, 1)
		for _, frame in frames do
			frame.BackgroundTransparency = 1 - shown * (0.38 + 0.1 * math.sin(time * 3))
		end
	end
end

-- Paper that first shoots up from both lower corners and then keeps falling.
local function buildConfetti(parent: Instance, color: Color3): Step
	local random = Random.new()
	local pieces: { { frame: Frame, x: number, fast: number, late: number, spin: number } } = {}
	for index = 1, CONFETTI do
		local size = random:NextInteger(8, 15)
		pieces[index] = {
			frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = if index % 3 == 0 then color else PARTY[index % #PARTY + 1],
				Size = UDim2.fromOffset(size, math.round(size * 0.6)),
				Visible = false,
				ZIndex = 3,
				Parent = parent,
			}, { Ui.corner(2) }),
			x = random:NextNumber(0, 1),
			fast = random:NextNumber(0.16, 0.32),
			late = random:NextNumber(0, 3),
			spin = random:NextNumber(-260, 260),
		}
	end
	return function(time)
		for index, piece in pieces do
			local x, y: number
			if time < 1.3 then
				local side = if index % 2 == 0 then 1 else -1
				local away = (0.15 + piece.x * 0.75) * (1 - math.exp(-3 * time))
				x = (if side > 0 then 0 else 1) + side * away
				y = 1.05 - (1.9 + piece.fast * 3) * time + 2.1 * time * time
			else
				y = ((time - 1.3) * piece.fast + piece.late / 3) % 1.2 - 0.1
				x = piece.x + math.sin(time * 2 + index) * 0.015
			end
			piece.frame.Visible = time > 0
			piece.frame.Position = UDim2.fromScale(x, y)
			piece.frame.Rotation = piece.spin * time
		end
	end
end

-- Ribbon with two tails that carries the name of the rarity.
local function buildRibbon(parent: Instance, text: string, color: Color3): (Frame, UIScale, Frame)
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.1),
		Size = UDim2.fromScale(0.36, 0.19),
		ZIndex = 6,
		Parent = parent,
	})
	local scale: UIScale = Ui.new("UIScale", { Scale = 0, Parent = holder })
	for _, side in { -1, 1 } do
		Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color:Lerp(BLACK, 0.45),
			Position = UDim2.fromScale(0.5 + side * 0.51, 0.66),
			Rotation = side * 7,
			Size = UDim2.fromScale(0.16, 0.78),
			ZIndex = 5,
			Parent = holder,
		}, { Ui.corner(5), Ui.stroke(INK, 4) })
	end
	local tile = Ui.tile({ Size = UDim2.fromScale(1, 1), ZIndex = 6, Parent = holder }, color)
	Ui.tileLabel(text, 40, {
		Position = UDim2.fromScale(0.05, 0.08),
		Size = UDim2.fromScale(0.9, 0.72),
		TextXAlignment = CENTER,
		ZIndex = 7,
		Parent = tile,
	})
	return holder, scale, tile
end

-- Where a tap closes it while the game goes on around it.
function Board.area(): { [string]: any }
	return {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = BLOCK_POSITION,
		Size = BLOCK_SIZE,
	}
end
function Board.limit(): UISizeConstraint
	return Ui.sizeLimit(Vector2.zero, BLOCK_LIMIT)
end

-- Fills the screen. Returns what moves it; its time begins at 0.
function Board.open(parent: Instance, reveal: Reveal, color: Color3, from: number): Step
	local def, trait = reveal.def, reveal.trait
	local rarity = Creatures.RARITY_COLORS[def.tier]
	local colorful = def.tier >= COLORFUL_TIER or (trait ~= nil and trait.look == "Rainbow")
	local root = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4,
		Parent = parent,
	})
	local steps: { Step } = { buildEdges(root, color) }
	table.insert(steps, Board.number(root, reveal.odds, color, from, colorful))
	if def.tier >= CONFETTI_TIER or trait then
		table.insert(steps, buildConfetti(root, color))
	end
	local headline = Ui.tileLabel(titleOf(reveal), 30, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.19),
		Size = UDim2.fromScale(0.8, 0.05),
		TextColor3 = (if trait then trait.color else color):Lerp(WHITE, 0.45),
		TextXAlignment = CENTER,
		ZIndex = 6,
		Parent = root,
	})
	local headlineScale: UIScale = Ui.new("UIScale", { Scale = 0, Parent = headline })

	local area = Board.area()
	area.BackgroundTransparency = 1
	area.ZIndex = 6
	area.Parent = root
	local block: Frame = Ui.new("Frame", area)
	Board.limit().Parent = block

	local ribbon, ribbonScale, ribbonTile =
		buildRibbon(block, Creatures.RARITY_NAMES[def.tier]:upper(), rarity)
	local name = Ui.tileLabel(def.name, 84, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.39),
		Size = UDim2.fromScale(0.98, 0.36),
		TextColor3 = WHITE,
		TextXAlignment = CENTER,
		ZIndex = 8,
		Parent = block,
	})
	local rim = name:FindFirstChild("TextRim")
	if rim and rim:IsA("UIStroke") then
		rim.Thickness = 5
	end
	local nameScale: UIScale = Ui.new("UIScale", { Scale = 0, Parent = name })
	local bright, deep = color:Lerp(WHITE, 0.3), Kit.vivid(color, Kit.themeOf(def))
	local shine: UIGradient = Ui.new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, bright),
			ColorSequenceKeypoint.new(0.42, deep:Lerp(WHITE, 0.15)),
			ColorSequenceKeypoint.new(0.5, WHITE),
			ColorSequenceKeypoint.new(0.58, deep:Lerp(WHITE, 0.15)),
			ColorSequenceKeypoint.new(1, bright),
		}),
		Rotation = 18,
		Parent = name,
	})

	local chips = chipsOf(reveal)
	local income = Balance.income(
		def.id,
		reveal.quality,
		if trait then trait.id else "None",
		reveal.ufo,
		reveal.size.id
	)
	-- The money is the last tile and as wide as two others.
	table.insert(chips, {
		icon = "Coin",
		caption = "pro Sekunde",
		value = "+0 $",
		color = COLORS.gold,
	})
	local part = math.min(1 / (#chips + 0.7), 0.24)
	local left = (1 - part * (#chips + 0.7)) / 2
	local scales: { UIScale } = {}
	local money: TextLabel
	for index, chip in chips do
		local width = if index == #chips then part * 1.7 else part
		scales[index], money = buildChip(block, chip, left + (index - 1) * part, width)
	end
	local hint = Ui.tileLabel("Tippen zum Schließen", 15, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1.035),
		Size = UDim2.fromScale(0.6, 0.065),
		TextXAlignment = CENTER,
		ZIndex = 6,
		Parent = block,
	})

	local heard = 0
	local moneyAt = CHIPS_AT + (#chips - 1) * CHIP_GAP
	local paid = false
	return function(time)
		for _, step in steps do
			step(time)
		end
		headlineScale.Scale = landed(time, 0.05)
		ribbonScale.Scale = landed(time, RIBBON_AT)
		ribbon.Rotation = -2 + math.sin(time * 1.9) * 1.2
		if def.ultra then
			local hue = time * 0.25 % 1
			Ui.tintTile(ribbonTile, Color3.fromHSV(hue, 0.75, 1))
		end
		nameScale.Scale = landed(time, NAME_AT) * (1 + math.sin(time * 2.4) * 0.012)
		-- A glint runs over the letters every two seconds.
		shine.Offset = Vector2.new((time * 0.9) % 2 - 1, 0)
		for index, scale in scales do
			local at = CHIPS_AT + (index - 1) * CHIP_GAP
			scale.Scale = landed(time, at)
			if time >= at and heard < index then
				heard = index
				Score.play("pop", 0.55, 0.9 + index * 0.12)
			end
		end
		local share = math.clamp((time - moneyAt) / 0.7, 0, 1)
		money.Text = `+{Ui.income(income * (1 - (1 - share) ^ 3))} $`
		if share >= 1 and not paid then
			paid = true
			Score.play("bell", 0.6, 1.3)
		end
		if paid then
			scales[#scales].Scale = 1
				+ 0.12 * math.exp(-6 * (time - moneyAt - 0.7))
				+ math.sin(time * 4) * 0.012
		end
		hint.TextTransparency = 0.25 + 0.2 * math.sin(time * 3)
		hint.Visible = time > moneyAt
	end
end

return Board
