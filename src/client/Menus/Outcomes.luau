--!strict
-- Beside the fusion machine: the chances of the sizes and of the extra mutations, and the advertisement
-- for the super luck. Which creature comes out stays a secret.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Fancy = require(script.Parent.Parent.Fancy)
local MutationLogic = require(Shared.Util.MutationLogic)
local Ui = require(script.Parent.Parent.Ui)

type Props = { [string]: any }
type Badge = { card: Frame, percent: TextLabel, parts: { TextLabel } }

export type Badges = {
	root: Frame,
	update: (bonus: MutationLogic.TraitBonus, ufoParents: number, ready: boolean) -> (),
}
export type Outcomes = {
	list: ScrollingFrame,
	show: (ready: boolean, superLuck: number) -> (),
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local CENTER = Enum.TextXAlignment.Center
local RIGHT = Enum.TextXAlignment.Right
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 95, 110)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 205, 70)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 255, 140)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(90, 200, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 120, 255)),
})

local Outcomes = {}

---------------------------------------------------------------------------
-- Extra mutations

local function buildBadge(
	parent: Frame,
	index: number,
	name: string,
	multiplier: number,
	color: Color3
): Badge
	local card = Ui.card({
		Position = UDim2.new((index - 1) / 4, 4, 0, 4),
		Size = UDim2.new(1 / 4, -8, 1, -32),
		Parent = parent,
	}, color)
	local factor = Ui.label(`x{multiplier}`, 28, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.04, 0.04),
		Size = UDim2.fromScale(0.92, 0.42),
		TextColor3 = color,
		TextXAlignment = CENTER,
		Parent = card,
	})
	if name == "Rainbow" then
		factor.TextColor3 = WHITE
		Ui.new("UIGradient", { Color = RAINBOW, Parent = factor })
	end
	local title = Ui.label(name, 18, {
		Position = UDim2.fromScale(0.04, 0.45),
		Size = UDim2.fromScale(0.92, 0.22),
		TextXAlignment = CENTER,
		Parent = card,
	})
	local percent = Ui.label("", 16, {
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 0.35,
		Position = UDim2.fromScale(0.08, 0.68),
		Size = UDim2.fromScale(0.84, 0.27),
		TextColor3 = color:Lerp(WHITE, 0.35),
		TextXAlignment = CENTER,
		Parent = card,
	})
	Ui.corner(6).Parent = percent
	return { card = card, percent = percent, parts = { factor, title, percent } }
end

-- Four badges side by side and a line about the UFO trait below them.
function Outcomes.badges(props: Props): Badges
	local root: Frame = Ui.new("Frame", { BackgroundTransparency = 1 })
	for key, value in props do
		if key ~= "Parent" then
			(root :: any)[key] = value
		end
	end
	local badges: { [string]: Badge } = {}
	-- From the most common one to the rarest.
	local count = #Config.TRAITS
	for index, trait in Config.TRAITS do
		badges[trait.id] =
			buildBadge(root, count + 1 - index, trait.name, trait.multiplier, trait.color)
	end
	local ufo = buildBadge(root, count + 1, "UFO", Config.UFO_MULTIPLIER, Config.UFO_COLOR)
	local note = Ui.label("", 17, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 22),
		TextXAlignment = CENTER,
		Parent = root,
	})
	root.Parent = props.Parent

	return {
		root = root,
		update = function(bonus, ufoParents, ready)
			for _, trait in Config.TRAITS do
				badges[trait.id].percent.Text = Ui.percent(MutationLogic.traitChance(trait, bonus))
			end
			local chance = MutationLogic.ufoChance(ufoParents)
			ufo.percent.Text = Ui.percent(chance)
			for _, label in ufo.parts do
				label.TextTransparency = if chance > 0 then 0 else 0.45
			end
			Ui.setAccent(
				ufo.card,
				if chance > 0 then Config.UFO_COLOR else Config.UFO_COLOR:Lerp(COLORS.dark, 0.6)
			)
			note.TextColor3 = if chance > 0 then Config.UFO_COLOR else COLORS.muted
			note.Text = if ufoParents >= 2
				then "🛸 Beide Eltern haben UFO!"
				elseif ufoParents == 1 then "🛸 Eine DNA hat UFO. Mit zwei klappt es fast immer!"
				elseif ready then "🛸 Für UFO brauchst du eine DNA mit UFO."
				else "🛸 UFO klappt nur mit einer DNA, die UFO hat."
		end,
	}
end

---------------------------------------------------------------------------
-- Sizes, the big secret and the super luck

-- One line for each size: how large, how much money, how likely.
local function buildSizes(parent: Instance)
	local HEAD, LINE = 31, 25
	local card: Frame = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 0.25,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, HEAD + LINE * #Config.SIZES + 6),
		Parent = parent,
	}, { Ui.corner(12) })
	Ui.label("Größe ist Glückssache!", 19, {
		Position = UDim2.fromOffset(6, 4),
		Size = UDim2.new(1, -12, 0, HEAD - 6),
		TextColor3 = COLORS.gold,
		TextXAlignment = CENTER,
		Parent = card,
	})
	for index, size in Config.SIZES do
		-- The rarer, the more its name shines.
		local level = index - #Config.SIZES
		local line = Ui.new("Frame", {
			BackgroundColor3 = size.color,
			BackgroundTransparency = if index % 2 == 0 then 0.74 else 0.84,
			Position = UDim2.fromOffset(5, HEAD + (index - 1) * LINE),
			Size = UDim2.new(1, -10, 0, LINE - 2),
			Parent = card,
		}, { Ui.corner(6) })
		local scale, money = Balance.formatFactor(size.scale), Balance.formatFactor(size.multiplier)
		local cells = {
			{ text = size.name, from = 0.02, to = 0.19, color = size.color:Lerp(WHITE, 0.25) },
			{ text = `{scale}x größer`, from = 0.2, to = 0.52, color = COLORS.text },
			{ text = `{money}x Geld`, from = 0.53, to = 0.79, color = COLORS.gold },
			{
				text = `1 zu {math.round(1 / size.chance)}`,
				from = 0.8,
				to = 0.98,
				color = COLORS.text,
			},
		}
		for column, cell in cells do
			local label = Ui.label(cell.text, 16, {
				Position = UDim2.fromScale(cell.from, 0.02),
				Size = UDim2.fromScale(cell.to - cell.from, 0.96),
				TextColor3 = cell.color,
				TextXAlignment = if column == 4 then RIGHT else Enum.TextXAlignment.Left,
				Parent = line,
			})
			if column == 1 and level == 0 then
				label.TextColor3 = WHITE
				Fancy.rainbow(label)
			elseif column == 1 and level >= -2 then
				label.TextColor3 = WHITE
				Fancy.shine(label, size.color)
			end
		end
	end
end

-- Nobody is told what will come out.
local function buildSecret(parent: Instance): TextLabel
	local tile = Ui.tile({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 104),
		Parent = parent,
	}, COLORS.violet)
	local socket = Fancy.window(tile, 14)
	socket.Size = UDim2.fromScale(0.3, 0.86)
	Fancy.rays(socket, WHITE, 1.9, 20)
	local mark = Ui.tileLabel("?", 80, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = CENTER,
		ZIndex = 3,
		Parent = socket,
	})
	Fancy.rainbow(mark, 0.45)
	Fancy.breathe(mark, 0.09, 3.4, 9)
	Ui.tileLabel("WAS KOMMT RAUS?", 27, {
		Position = UDim2.fromScale(0.31, 0.06),
		Size = UDim2.fromScale(0.66, 0.36),
		ZIndex = 3,
		Parent = tile,
	})
	return Ui.tileLabel("", 17, {
		Position = UDim2.fromScale(0.31, 0.42),
		Size = UDim2.fromScale(0.66, 0.4),
		ZIndex = 3,
		Parent = tile,
	})
end

local function buildSuper(parent: Instance): TextLabel
	local tile = Ui.tile({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 108),
		Parent = parent,
	}, Color3.fromRGB(255, 150, 0))
	local window = Fancy.window(tile, 14)
	local rays = Fancy.rays(window, Color3.fromRGB(255, 250, 170), 3.4, 18)
	rays.ImageTransparency = 0.25
	local name = Ui.tileLabel(Config.SUPER_NAME:upper(), 40, {
		Position = UDim2.fromScale(0.04, 0.05),
		Size = UDim2.fromScale(0.92, 0.42),
		TextXAlignment = CENTER,
		ZIndex = 3,
		Parent = tile,
	})
	Fancy.rainbow(name, 0.5)
	Fancy.breathe(name, 0.035, 4)
	Fancy.sparkles(window, COLORS.gold, 6, 26)
	return Ui.tileLabel("", 18, {
		Position = UDim2.fromScale(0.04, 0.47),
		Size = UDim2.fromScale(0.92, 0.36),
		TextXAlignment = CENTER,
		ZIndex = 3,
		Parent = tile,
	})
end

function Outcomes.build(props: Props): Outcomes
	local list = Ui.list(props)
	local layout = list:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	layout.Padding = UDim.new(0, 12)
	buildSizes(list)
	local secret = buildSecret(list)
	local super = buildSuper(list)
	return {
		list = list,
		show = function(ready, superLuck)
			secret.Text = if ready
				then "Das verrät dir keiner! Drück auf MIXEN und lass dich überraschen."
				else "Steck zwei DNA in die Kapseln und finde es heraus!"
			super.Text = if superLuck > 0
				then `Noch {superLuck}x bereit: GARANTIERT ein ULTRA mit Mutation!`
				else "GARANTIERT ein ULTRA mit Mutation! Hol es dir bei den Belohnungen."
		end,
	}
end

return Outcomes
