--!strict
-- The index: every creature of every planet. What the player never had is only a grey outline. A
-- complete planet gives a skin for the lab and more income, both is decided by the server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Collection = require(Shared.Collection)
local Creatures = require(Shared.Creatures)
local Net = require(Shared.Net)
local Panel = require(script.Parent.Panel)
local Picture = require(script.Parent.Picture)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

type Tab = { button: TextButton, count: TextLabel, planet: Planets.Planet }
type Card = {
	frame: Frame,
	stage: Frame,
	picture: Picture.Picture,
	name: TextLabel,
	rarity: TextLabel,
}

local COLORS = Ui.COLORS
local CENTER = Enum.TextXAlignment.Center
local WHITE = Color3.new(1, 1, 1)
local OUTLINE = Color3.fromRGB(150, 156, 178) -- behind the outlines of unknown creatures
local TABS, REWARD = 58, 74 -- heights
local TAB_WIDTH, TAB_GAP = 92, 16 -- the tabs scroll sideways where they do not all fit
local CARD = Vector2.new(134, 172)
local REQUEST_TIMEOUT = 1.5

local Index = {}

function Index.build(host: Panel.Host, tab: Panel.Tab): Panel.Menu
	local frame, content = Panel.build(host, "Kreaturen-Index", COLORS.pink, true, "Index")
	local selected = Planets.LIST[1]
	local tabs: { Tab } = {}
	local cards: { Card } = {}
	local pendingUntil = 0

	local bar = Ui.new("ScrollingFrame", {
		BackgroundTransparency = 1,
		CanvasSize = UDim2.fromOffset(#Planets.LIST * (TAB_WIDTH + TAB_GAP), 0),
		ScrollBarImageColor3 = COLORS.pink,
		ScrollBarThickness = 5,
		ScrollingDirection = Enum.ScrollingDirection.X,
		Size = UDim2.new(1, 0, 0, TABS),
		Parent = content,
	})
	for order, planet in Planets.LIST do
		local button = Ui.button("", planet.color, {
			Name = planet.id,
			Position = UDim2.fromOffset((order - 1) * (TAB_WIDTH + TAB_GAP) + TAB_GAP / 2, 5),
			Size = UDim2.fromOffset(TAB_WIDTH, TABS - 16),
			Parent = bar,
		}, function()
			selected = planet
			host.refresh()
		end)
		Ui.label(planet.short, 17, {
			Position = UDim2.fromScale(0.04, 0.06),
			Size = UDim2.fromScale(0.92, 0.5),
			TextXAlignment = CENTER,
			Parent = button,
		})
		local label = Ui.label("", 14, {
			Position = UDim2.fromScale(0.04, 0.54),
			Size = UDim2.fromScale(0.92, 0.38),
			TextXAlignment = CENTER,
			Parent = button,
		})
		tabs[order] = { button = button, count = label, planet = planet }
	end

	-- What a complete planet is good for.
	local reward = Ui.card({
		Position = UDim2.fromOffset(6, TABS + 8),
		Size = UDim2.new(1, -12, 0, REWARD),
		Parent = content,
	}, COLORS.gold)
	local rewardTitle = Ui.label("", 21, {
		Position = UDim2.fromOffset(14, 6),
		Size = UDim2.new(0.64, -20, 0, 27),
		Parent = reward,
	})
	local rewardText = Ui.label("", 15, {
		Position = UDim2.fromOffset(14, 33),
		Size = UDim2.new(0.64, -20, 0, 18),
		TextColor3 = COLORS.muted,
		Parent = reward,
	})
	local showProgress = Ui.ledBar(17, COLORS.green, {
		Position = UDim2.new(0, 14, 1, -18),
		Size = UDim2.new(0.64, -20, 0, 11),
		Parent = reward,
	})
	local worn = false
	local wear = Ui.button("", COLORS.pink, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.new(0.34, -14, 0, 50),
		Parent = reward,
	}, function()
		if os.clock() >= pendingUntil then
			pendingUntil = os.clock() + REQUEST_TIMEOUT
			Net.event("SelectSkin"):FireServer(if worn then "" else selected.id)
		end
	end)

	local top = TABS + REWARD + 18
	local grid = Ui.new("ScrollingFrame", {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromOffset(0, top),
		ScrollBarImageColor3 = COLORS.pink,
		ScrollBarThickness = 10,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = UDim2.new(1, 0, 1, -top),
		Parent = content,
	}, {
		Ui.new("UIGridLayout", {
			CellPadding = UDim2.fromOffset(14, 14),
			CellSize = UDim2.fromOffset(CARD.X, CARD.Y),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Ui.new("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 14),
		}),
	})

	local function card(order: number): Card
		local known = cards[order]
		if known then
			return known
		end
		local holder = Ui.new("Frame", {
			BackgroundColor3 = COLORS.dark,
			BackgroundTransparency = 0.25,
			LayoutOrder = order,
			Parent = grid,
		}, { Ui.corner(16) })
		local stage = Ui.new("Frame", {
			Position = UDim2.fromOffset(9, 9),
			Size = UDim2.new(1, -18, 0, 110),
			Parent = holder,
		}, { Ui.corner(13) })
		local made: Card = {
			frame = holder,
			stage = stage,
			picture = Picture.create({ Size = UDim2.fromScale(1, 1), Parent = stage }, "?"),
			name = Ui.label("", 15, {
				Position = UDim2.fromOffset(6, 124),
				Size = UDim2.new(1, -12, 0, 21),
				TextXAlignment = CENTER,
				Parent = holder,
			}),
			rarity = Ui.label("", 14, {
				Position = UDim2.fromOffset(6, 146),
				Size = UDim2.new(1, -12, 0, 19),
				TextXAlignment = CENTER,
				Parent = holder,
			}),
		}
		cards[order] = made
		return made
	end

	local function show(made: Card, def: Types.CreatureDef, had: boolean)
		local color = Creatures.RARITY_COLORS[def.tier]
		made.frame.Visible = true
		made.stage.BackgroundColor3 = if had then color:Lerp(WHITE, 0.4) else OUTLINE
		-- Black and half transparent on grey is a grey outline.
		made.picture.view.ImageColor3 = if had then WHITE else Color3.new()
		made.picture.view.ImageTransparency = if had then 0 else 0.45
		made.name.Text = if had then def.name else "???"
		made.name.TextColor3 = if had then COLORS.text else COLORS.muted
		made.rarity.Text = Creatures.RARITY_NAMES[def.tier]
		made.rarity.TextColor3 = color
		Picture.show(made.picture, def)
	end

	local function refresh(snapshot: Types.Snapshot)
		local discovered = snapshot.discovered
		for _, entry in tabs do
			local count, all = Collection.progress(discovered, entry.planet.id)
			entry.count.Text = if count == all then `✓ {count}/{all}` else `{count}/{all}`
			Ui.setAccent(
				entry.button,
				if entry.planet == selected then COLORS.text else entry.planet.color
			)
		end

		local count, all = Collection.progress(discovered, selected.id)
		local complete = count == all
		local factor = Balance.formatFactor(Collection.FACTOR)
		rewardTitle.Text = `🏠 {Collection.SKINS[selected.id]}`
		rewardText.Text = if complete
			then `Geschafft! Dein Einkommen zählt für immer x{factor}`
			else `Finde alle {all} Kreaturen: Labor-Skin und Einkommen x{factor}`
		showProgress(count / all, if complete then COLORS.gold else COLORS.green)
		worn = snapshot.skin == selected.id
		Ui.setButton(
			wear,
			complete,
			if not complete then "🔒 Skin" elseif worn then "Skin ausziehen" else "Skin anziehen",
			if worn then COLORS.sky else COLORS.pink
		)

		local list = Collection.of(selected.id)
		for order, def in list do
			show(card(order), def, discovered[def.id] == true)
		end
		for order = #list + 1, #cards do
			cards[order].frame.Visible = false
			Picture.show(cards[order].picture, nil)
		end
	end

	return {
		frame = frame,
		tab = tab,
		refresh = refresh,
		onClose = function()
			-- Frees the memory of all the models.
			for _, made in cards do
				Picture.show(made.picture, nil)
			end
		end,
	}
end

return Index
