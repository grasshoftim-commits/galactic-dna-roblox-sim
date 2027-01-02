--!strict
-- The own creatures: first those in the enclosure, below them the inventory. Moves them between both
-- and picks the best ones with one button.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Stock = require(Shared.Util.Stock)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local Panel = require(script.Parent.Panel)
local Picture = require(script.Parent.Picture)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot
type Place = "Pen" | "Storage"
type Stage = "Idle" | "Confirm" | "Sent"
type Card = {
	frame: Frame,
	def: Types.CreatureDef,
	picture: Picture.Picture,
	move: TextButton,
	release: TextButton,
	hold: TextButton,
	place: Place,
	movingUntil: number,
	stage: Stage, -- of the release button
	token: number, -- invalidates older reset timers
}
type Section = { header: TextLabel, empty: TextLabel }

local COLORS = Ui.COLORS
local CENTER = Enum.TextXAlignment.Center

local REQUEST_TIMEOUT = 2 -- seconds until an unanswered request may be repeated
local CONFIRM_SECONDS = 4
local TOP = 58 -- pixels above the list
local CARD_HEIGHT = 138
local STORAGE_ORDER = 1000 -- everything of the inventory comes after the enclosure

local CreatureMenu = {}

-- "Gold x3   UFO x7", every one in its colour.
function CreatureMenu.traitText(creature: Types.OwnedCreature): string
	local texts: { string } = {}
	local function add(name: string, multiplier: number, color: Color3)
		table.insert(texts, `<font color="#{color:ToHex()}">{name} x{multiplier}</font>`)
	end
	local trait = MutationLogic.traitInfo(creature.trait)
	if trait then
		add(trait.name, trait.multiplier, trait.color)
	end
	local size = MutationLogic.sizeInfo(creature.size)
	if size.scale > 1 then
		local factor = Balance.formatFactor(size.multiplier)
		table.insert(texts, `<font color="#{size.color:ToHex()}">{size.name} x{factor}</font>`)
	end
	if creature.ufo then
		add("🛸 UFO", Config.UFO_MULTIPLIER, Config.UFO_COLOR)
	end
	return table.concat(texts, "   ")
end

-- Lets cards of half the width lie side by side.
function CreatureMenu.columns(list: ScrollingFrame)
	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.Wraps = true
		layout.Padding = UDim.new(0, 10)
	end
end

function CreatureMenu.build(host: Panel.Host, tab: Panel.Tab): Panel.Menu
	local frame, content = Panel.build(host, "Meine Kreaturen", COLORS.sky, true, "Monster")
	local cards: { [string]: Card } = {}
	local portrait = false
	local bestUntil = 0

	local hint = Ui.label("", 20, {
		Position = UDim2.fromOffset(6, 4),
		Size = UDim2.new(0.52, -24, 0, TOP - 12),
		TextColor3 = COLORS.muted,
		Parent = content,
	})
	local bestButton = Ui.button("", COLORS.green, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 2),
		Size = UDim2.new(0.48, 0, 0, TOP - 10),
		Parent = content,
	}, function()
		bestUntil = os.clock() + REQUEST_TIMEOUT
		Net.event("EquipBest"):FireServer()
		host.refresh()
		task.delay(REQUEST_TIMEOUT + 0.05, host.refresh)
	end)

	local list = Ui.list({
		Position = UDim2.fromOffset(0, TOP),
		Size = UDim2.new(1, 0, 1, -TOP),
		Parent = content,
	})
	CreatureMenu.columns(list)

	local function buildSection(order: number, color: Color3, emptyText: string): Section
		return {
			header = Ui.label("", 24, {
				LayoutOrder = order,
				Size = UDim2.new(1, 0, 0, 34),
				TextColor3 = color,
				Parent = list,
			}),
			empty = Ui.label(emptyText, 22, {
				LayoutOrder = order + 1,
				Size = UDim2.new(1, 0, 0, 56),
				TextColor3 = COLORS.muted,
				TextXAlignment = CENTER,
				Parent = list,
			}),
		}
	end
	local pen = buildSection(0, COLORS.green, "Dein Gehege ist leer. Mixe zwei DNA zusammen!")
	local storage = buildSection(
		STORAGE_ORDER,
		COLORS.gold,
		"Dein Inventar ist leer. Hier landet alles, was nicht ins Gehege passt."
	)

	local function showPictures()
		Picture.showVisible(list, cards)
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(showPictures)

	local function setStage(card: Card, stage: Stage)
		card.stage = stage
		card.token += 1
		if stage == "Idle" then
			Ui.setButton(card.release, true, "Freilassen", COLORS.raised)
			return
		elseif stage == "Confirm" then
			Ui.setButton(card.release, true, "Wirklich?", COLORS.red)
		else
			Ui.setButton(card.release, false, "...", COLORS.raised)
		end
		local token = card.token
		task.delay(if stage == "Confirm" then CONFIRM_SECONDS else REQUEST_TIMEOUT, function()
			if card.token == token and card.frame.Parent then
				setStage(card, "Idle")
			end
		end)
	end

	local function sizeCard(card: Card)
		card.frame.Size = if portrait
			then UDim2.new(1, 0, 0, CARD_HEIGHT)
			else UDim2.new(0.5, -5, 0, CARD_HEIGHT)
	end

	local function buildCard(creature: Types.OwnedCreature, place: Place): Card
		local def = Creatures.get(creature.creatureId)
		local color = Creatures.RARITY_COLORS[def.tier]
		local holder = Ui.card({ Parent = list }, color)
		local stage = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.25),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(78, 92),
			Parent = holder,
		}, { Ui.corner(14) })
		local function line(y: number, height: number, size: number, text: string, tint: Color3)
			Ui.label(text, size, {
				Position = UDim2.fromOffset(90, y),
				RichText = true,
				Size = UDim2.new(0.68, -96, 0, height),
				TextColor3 = tint,
				Parent = holder,
			})
		end
		line(14, 30, 22, def.name, COLORS.text)
		local quality = Ui.percent(creature.quality)
		line(46, 20, 16, `{Creatures.RARITY_NAMES[def.tier]} ⭐ {quality}`, color)
		line(68, 20, 16, CreatureMenu.traitText(creature), COLORS.text)
		line(93, 26, 19, `💰 +{Ui.income(creature.income)} $/s`, COLORS.gold)

		local card: Card
		local move = Ui.button("", COLORS.sky, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 9),
			Size = UDim2.new(0.32, -10, 0, 44),
			Parent = holder,
		}, function()
			if os.clock() >= card.movingUntil then
				card.movingUntil = os.clock() + REQUEST_TIMEOUT
				local remote: "EquipCreature" | "StoreCreature" = if card.place == "Pen"
					then "StoreCreature"
					else "EquipCreature"
				Net.event(remote):FireServer(creature.uid)
			end
		end)
		local release = Ui.button("", COLORS.raised, {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -8, 1, -9),
			Size = UDim2.new(0.32, -10, 0, 30),
			Parent = holder,
		}, function()
			if card.stage == "Idle" then
				setStage(card, "Confirm")
			elseif card.stage == "Confirm" then
				setStage(card, "Sent")
				Net.event("ReleaseCreature"):FireServer(creature.uid)
			end
		end)
		local hold = Ui.button("", COLORS.pink, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 57),
			Size = UDim2.new(0.32, -10, 0, 34),
			Parent = holder,
		}, function()
			local snapshot = ClientState.get()
			if snapshot and snapshot.holding == creature.uid then
				Net.event("HoldCreature"):FireServer()
			else
				Net.event("HoldCreature"):FireServer(creature.uid)
				host.close()
			end
		end)
		card = {
			frame = holder,
			def = def,
			picture = Picture.create({ Size = UDim2.fromScale(1, 1), Parent = stage }),
			move = move,
			release = release,
			hold = hold,
			place = place,
			movingUntil = 0,
			stage = "Idle",
			token = 0,
		}
		sizeCard(card)
		setStage(card, "Idle")
		return card
	end

	Ui.onOrientation(host.gui, function(upright)
		portrait = upright
		for _, card in cards do
			sizeCard(card)
		end
	end)

	local function showSection(
		creatures: { Types.OwnedCreature },
		place: Place,
		order: number,
		present: { [string]: boolean },
		holding: string?,
		atHome: boolean
	)
		-- Best ones first.
		local sorted = Stock.arrange(creatures, {}, #creatures)
		for index, creature in sorted do
			present[creature.uid] = true
			local card = cards[creature.uid]
			if not card then
				card = buildCard(creature, place)
				cards[creature.uid] = card
			end
			if card.place ~= place then
				card.place = place
				card.movingUntil = 0
			end
			card.frame.LayoutOrder = order + 1 + index
			if creature.uid == holding then
				Ui.setButton(card.hold, true, "✋ Weglegen", COLORS.orange)
			else
				Ui.setButton(card.hold, atHome, "🎁 In die Hand", COLORS.pink)
			end
			local waiting = os.clock() < card.movingUntil
			if place == "Pen" then
				Ui.setButton(card.move, not waiting, "Ins Inventar", COLORS.orange)
			else
				Ui.setButton(card.move, not waiting, "Ins Gehege", COLORS.green)
			end
		end
	end

	local function refresh(snapshot: Snapshot)
		local present: { [string]: boolean } = {}
		local holding, atHome = snapshot.holding, snapshot.location == "Lab"
		showSection(snapshot.creatures, "Pen", 0, present, holding, atHome)
		showSection(snapshot.storage, "Storage", STORAGE_ORDER, present, holding, atHome)
		for uid, card in cards do
			if not present[uid] then
				Picture.show(card.picture, nil)
				card.frame:Destroy()
				cards[uid] = nil
			end
		end
		local capacity = Balance.penCapacity(snapshot.labLevel)
		pen.header.Text = `🏠 Im Gehege: {#snapshot.creatures}/{capacity}`
		pen.empty.Visible = #snapshot.creatures == 0
		storage.header.Text = `🎒 Im Inventar: {#snapshot.storage}/{Config.STORAGE_CAPACITY}`
		storage.empty.Visible = #snapshot.storage == 0

		local better = Stock.canImprove(snapshot.creatures, snapshot.storage, capacity)
		hint.Text = if better
			then "Im Inventar wartet etwas Besseres!"
			else "Nur Kreaturen im Gehege verdienen Geld."
		Ui.setButton(
			bestButton,
			better and os.clock() >= bestUntil,
			if better then "⭐ Beste ausrüsten" else "✔ Beste sind drin",
			COLORS.green
		)
		showPictures()
	end

	return {
		frame = frame,
		tab = tab,
		refresh = refresh,
		onOpen = function()
			list.CanvasPosition = Vector2.zero
			-- The layout knows only in the next frame which cards are in sight.
			task.wait()
			task.wait()
			if frame.Visible then
				showPictures()
			end
		end,
		onClose = function()
			for _, card in cards do
				Picture.show(card.picture, nil)
				if card.stage == "Confirm" then
					setStage(card, "Idle")
				end
			end
		end,
	}
end

return CreatureMenu
