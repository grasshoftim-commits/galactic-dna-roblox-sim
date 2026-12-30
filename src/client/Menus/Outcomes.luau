--!strict
-- What a fusion can bring: the sizes with their chances, every possible rarity with a picture, name
-- and chance, and the chances of the four extra mutations.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local MutationLogic = require(Shared.Util.MutationLogic)
local Picture = require(script.Parent.Picture)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

type Props = { [string]: any }
type CreatureDef = Types.CreatureDef
type Row = {
	card: Frame,
	picture: Picture.Picture,
	name: TextLabel,
	setBar: (share: number) -> (),
	percent: TextLabel,
}
type Badge = { card: Frame, percent: TextLabel, parts: { TextLabel } }

export type Badges = {
	root: Frame,
	update: (bonus: MutationLogic.TraitBonus, ufoParents: number, ready: boolean) -> (),
}
export type Outcomes = {
	list: ScrollingFrame, -- only the sizes until two parents are known
	show: (a: CreatureDef, b: CreatureDef, luck: number) -> (),
	free: () -> (), -- throws the pictures away
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local CENTER = Enum.TextXAlignment.Center
local RIGHT = Enum.TextXAlignment.Right
local ULTRA_TIER = Hybrids.ULTRA_TIER
local ROW_HEIGHT = 78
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
-- Possible creatures

local function buildRow(
	parent: Instance,
	order: number,
	rarity: string,
	color: Color3,
	placeholder: string?
): Row
	local card = Ui.card({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, ROW_HEIGHT),
		Visible = false,
		Parent = parent,
	}, color:Lerp(COLORS.dark, 0.25))
	-- Spotlight behind the creature.
	local stage = Ui.new("Frame", {
		BackgroundColor3 = WHITE,
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.fromOffset(ROW_HEIGHT - 10, ROW_HEIGHT - 10),
		Parent = card,
	}, {
		Ui.corner(10),
		Ui.new("UIGradient", {
			Color = ColorSequence.new(color:Lerp(COLORS.dark, 0.35), COLORS.dark),
			Rotation = 90,
		}),
	})
	local picture = Picture.create({ Size = UDim2.fromScale(1, 1), Parent = stage }, placeholder)
	local name = Ui.label("", 21, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromOffset(ROW_HEIGHT + 2, 5),
		Size = UDim2.new(1, -ROW_HEIGHT - 76, 0, 27),
		Parent = card,
	})
	Ui.label(rarity, 17, {
		Position = UDim2.fromOffset(ROW_HEIGHT + 2, 33),
		Size = UDim2.new(1, -ROW_HEIGHT - 76, 0, 20),
		TextColor3 = color,
		Parent = card,
	})
	local percent = Ui.label("", 26, {
		AnchorPoint = Vector2.new(1, 0),
		Font = Enum.Font.FredokaOne,
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(66, 34),
		TextColor3 = color:Lerp(WHITE, 0.45),
		TextXAlignment = RIGHT,
		Parent = card,
	})
	local track = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		Position = UDim2.fromOffset(ROW_HEIGHT + 2, 58),
		Size = UDim2.new(1, -ROW_HEIGHT - 11, 0, 11),
		Parent = card,
	}, { Ui.round() })
	local bar = Ui.new("Frame", {
		BackgroundColor3 = WHITE,
		Parent = track,
	}, {
		Ui.round(),
		Ui.new("UIGradient", {
			Color = ColorSequence.new(color:Lerp(COLORS.dark, 0.3), color:Lerp(WHITE, 0.3)),
		}),
	})
	return {
		card = card,
		picture = picture,
		name = name,
		percent = percent,
		setBar = function(share)
			-- Even the smallest chance stays visible.
			bar.Size = UDim2.new(math.clamp(share, 0, 1), if share < 0.05 then 8 else 0, 1, 0)
		end,
	}
end

-- One line for each size: how large, how much money, how likely.
local function buildSizes(parent: Instance): Frame
	local HEAD, LINE = 27, 22
	local card: Frame = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 0.25,
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, HEAD + LINE * #Config.SIZES + 6),
		Parent = parent,
	}, { Ui.corner(10) })
	Ui.label("Größe ist Glückssache!", 17, {
		Position = UDim2.fromOffset(6, 3),
		Size = UDim2.new(1, -12, 0, HEAD - 5),
		TextColor3 = COLORS.gold,
		TextXAlignment = CENTER,
		Parent = card,
	})
	for index, size in Config.SIZES do
		local line = Ui.new("Frame", {
			BackgroundColor3 = size.color,
			BackgroundTransparency = if index % 2 == 0 then 0.8 else 0.9,
			Position = UDim2.fromOffset(5, HEAD + (index - 1) * LINE),
			Size = UDim2.new(1, -10, 0, LINE - 2),
			Parent = card,
		}, { Ui.corner(5) })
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
			Ui.label(cell.text, 15, {
				Position = UDim2.fromScale(cell.from, 0.02),
				Size = UDim2.fromScale(cell.to - cell.from, 0.96),
				TextColor3 = cell.color,
				TextXAlignment = if column == 4 then RIGHT else Enum.TextXAlignment.Left,
				Parent = line,
			})
		end
	end
	return card
end

function Outcomes.build(props: Props): Outcomes
	local list = Ui.list(props)
	local layout = list:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	layout.Padding = UDim.new(0, 11)

	local sizes = buildSizes(list)
	local invite =
		Ui.label("Steck zwei DNA in die Kapseln. Dann siehst du, was entstehen kann!", 24, {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 96),
			TextColor3 = COLORS.muted,
			TextXAlignment = CENTER,
			Parent = list,
		})

	local rows: { [number]: Row } = {}
	local function add(tier: number)
		rows[tier] =
			buildRow(list, tier, Creatures.RARITY_NAMES[tier], Creatures.RARITY_COLORS[tier])
	end
	for tier = 1, Hybrids.MAX_REGULAR_TIER do
		add(tier)
	end
	add(ULTRA_TIER)
	local secret = buildRow(list, ULTRA_TIER + 1, "Streng geheim!", COLORS.violet, "❓")
	secret.name.Text = "???"
	secret.percent.Text = "?"
	secret.setBar(0)

	local hint = Ui.label("", 18, {
		BackgroundColor3 = COLORS.gold:Lerp(COLORS.dark, 0.82),
		BackgroundTransparency = 0,
		LayoutOrder = ULTRA_TIER + 2,
		Size = UDim2.new(1, 0, 0, 84),
		TextColor3 = COLORS.gold,
		TextXAlignment = CENTER,
		Parent = list,
	})
	Ui.corner(10).Parent = hint
	Ui.padding(6).Parent = hint
	hint.Visible = false

	local shown = "" -- the pair and the luck it was drawn for
	return {
		list = list,
		show = function(a, b, luck)
			local key = `{a.id}|{b.id}|{luck}`
			if key == shown then
				return
			end
			shown = key
			invite.Visible = false
			secret.card.Visible, hint.Visible = true, true
			-- Small screens have no room for both, there the creatures matter more now.
			local top = sizes.AbsoluteSize.Y
			local small = list.AbsoluteSize.Y < top * 2
			list.CanvasPosition = Vector2.new(0, if small then top else 0)
			-- The example has the body of the better parent and everything else from the other one.
			local body, other = a, b
			if b.tier > a.tier then
				body, other = b, a
			end
			local odds = MutationLogic.odds(a.tier, b.tier, luck, MutationLogic.bestTier(a, b))
			for tier, row in rows do
				local chance = odds[tier] or 0
				local possible = chance > 0
				row.card.Visible = possible
				local def = if possible
					then Creatures.find(Hybrids.id(body.id, other.id, tier, Hybrids.ALL_PARTS))
					else nil
				Picture.show(row.picture, def)
				if possible then
					row.name.Text = if def then def.name else "Mutant"
					row.setBar(chance)
					row.percent.Text = Ui.percent(chance)
				end
			end
			local text = "Die Bilder sind Beispiele: Der Zufall wählt Körper und Teile."
			if a.tier ~= b.tier then
				text ..= ` Kommt der Körper vom {body.name}: x{Ui.income(
					Config.MUTATION_BODY_BONUS
				)} Geld!`
			end
			hint.Text = text
		end,
		free = function()
			shown = ""
			for _, row in rows do
				Picture.show(row.picture, nil)
				row.card.Visible = false
			end
			secret.card.Visible, hint.Visible = false, false
			invite.Visible = true
		end,
	}
end

return Outcomes
