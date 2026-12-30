--!strict
-- The stand of the buyer: tap creatures of the inventory to sell them, or sell the whole inventory.
-- Creatures in the enclosure are not offered here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Collection = require(Shared.Collection)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Net = require(Shared.Net)
local Stock = require(Shared.Util.Stock)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local CreatureMenu = require(script.Parent.Creatures)
local Panel = require(script.Parent.Panel)
local Picture = require(script.Parent.Picture)
local Sfx = require(script.Parent.Parent.Sfx)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot
type Card = {
	frame: TextButton,
	def: Types.CreatureDef,
	color: Color3,
	picture: Picture.Picture,
	price: TextLabel,
	mark: TextLabel,
}

local COLORS = Ui.COLORS
local CENTER = Enum.TextXAlignment.Center

local REQUEST_TIMEOUT = 2
local CONFIRM_SECONDS = 4
local TOP, BOTTOM = 36, 74 -- pixels above and below the list
local CARD_HEIGHT = 92

local Sell = {}

function Sell.build(host: Panel.Host): Panel.Menu
	local frame, content = Panel.build(host, "Kreaturen verkaufen", COLORS.green, true, "Coin")
	local cards: { [string]: Card } = {}
	local chosen: { [string]: boolean } = {}
	local portrait = false
	local confirmUntil, pendingUntil = 0, 0
	local pendingCount = 0 -- creatures in the inventory when the request went out

	local info = Ui.label("", 21, {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -12, 0, TOP - 6),
		TextColor3 = COLORS.muted,
		Parent = content,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, TOP),
		Size = UDim2.new(1, 0, 1, -TOP - BOTTOM),
		Parent = content,
	})
	CreatureMenu.columns(list)
	local empty = Ui.label("Dein Inventar ist leer. Es gibt nichts zu verkaufen.", 26, {
		Position = UDim2.new(0, 0, 0.5, -60),
		Size = UDim2.new(1, 0, 0, 70),
		TextColor3 = COLORS.muted,
		TextXAlignment = CENTER,
		Parent = content,
	})

	local function showPictures()
		Picture.showVisible(list, cards)
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(showPictures)

	local function send(uids: { string })
		local snapshot = ClientState.get()
		if #uids == 0 or not snapshot or os.clock() < pendingUntil then
			return
		end
		pendingUntil = os.clock() + REQUEST_TIMEOUT
		pendingCount = #snapshot.storage
		confirmUntil = 0
		Net.event("SellCreatures"):FireServer(uids)
		host.refresh()
		task.delay(REQUEST_TIMEOUT + 0.05, host.refresh)
	end

	local chosenButton = Ui.button("", COLORS.green, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 6, 1, -4),
		Size = UDim2.new(0.5, -11, 0, BOTTOM - 14),
		Parent = content,
	}, function()
		local uids: { string } = {}
		for uid in chosen do
			table.insert(uids, uid)
		end
		send(uids)
	end)
	local allButton = Ui.button("", COLORS.orange, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -6, 1, -4),
		Size = UDim2.new(0.5, -11, 0, BOTTOM - 14),
		Parent = content,
	}, function()
		local snapshot = ClientState.get()
		if not snapshot then
			return
		end
		if os.clock() >= confirmUntil then
			confirmUntil = os.clock() + CONFIRM_SECONDS
			host.refresh()
			task.delay(CONFIRM_SECONDS + 0.05, host.refresh)
			return
		end
		local uids: { string } = {}
		for _, creature in snapshot.storage do
			table.insert(uids, creature.uid)
		end
		send(uids)
	end)

	local function sizeCard(card: Card)
		card.frame.Size = if portrait
			then UDim2.new(1, 0, 0, CARD_HEIGHT)
			else UDim2.new(0.5, -5, 0, CARD_HEIGHT)
	end

	local function buildCard(creature: Types.OwnedCreature): Card
		local def = Creatures.get(creature.creatureId)
		local color = Creatures.RARITY_COLORS[def.tier]
		local button = Ui.button("", color:Lerp(COLORS.dark, 0.75), {
			AutoButtonColor = false,
			Parent = list,
		}, function()
			chosen[creature.uid] = if chosen[creature.uid] then nil else true
			host.refresh()
		end)
		local stage = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.25),
			Position = UDim2.new(0, 9, 0.5, 0),
			Size = UDim2.fromOffset(72, 72),
			Parent = button,
		}, { Ui.corner(14) })
		Ui.label(def.name, 22, {
			Position = UDim2.fromOffset(92, 8),
			Size = UDim2.new(1, -146, 0, 27),
			Parent = button,
		})
		local traits = CreatureMenu.traitText(creature)
		local rarity = Creatures.RARITY_NAMES[def.tier]
		Ui.label(if traits == "" then rarity else `{rarity}   {traits}`, 16, {
			Position = UDim2.fromOffset(92, 36),
			RichText = true,
			Size = UDim2.new(1, -146, 0, 20),
			TextColor3 = color:Lerp(COLORS.text, 0.25),
			Parent = button,
		})
		local price = Ui.label("", 21, {
			Position = UDim2.fromOffset(92, 58),
			Size = UDim2.new(1, -146, 0, 27),
			TextColor3 = COLORS.gold,
			Parent = button,
		})
		local mark = Ui.label("", 26, {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = COLORS.dark,
			BackgroundTransparency = 0,
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(38, 38),
			TextXAlignment = CENTER,
			Parent = button,
		})
		Ui.corner(10).Parent = mark
		local card: Card = {
			frame = button,
			def = def,
			color = color,
			picture = Picture.create({ Size = UDim2.fromScale(1, 1), Parent = stage }),
			price = price,
			mark = mark,
		}
		sizeCard(card)
		return card
	end

	Ui.onOrientation(host.gui, function(upright)
		portrait = upright
		for _, card in cards do
			sizeCard(card)
		end
	end)

	local function refresh(snapshot: Snapshot)
		if os.clock() < pendingUntil and #snapshot.storage < pendingCount then
			pendingUntil = 0
			Sfx.play("perfect") -- the cash register
		end
		local factor = Balance.rebirthMultiplier(snapshot.rebirths)
			* Collection.multiplier(snapshot.discovered)
		local present: { [string]: boolean } = {}
		local count, total, all = 0, 0, 0
		local sorted = Stock.arrange(snapshot.storage, {}, #snapshot.storage)
		for index, creature in sorted do
			present[creature.uid] = true
			local card = cards[creature.uid]
			if not card then
				card = buildCard(creature)
				cards[creature.uid] = card
			end
			local price = Stock.price(creature, factor)
			local picked = chosen[creature.uid] == true
			all += price
			if picked then
				count += 1
				total += price
			end
			card.frame.LayoutOrder = -index -- the weakest ones first
			card.price.Text = `💰 {Ui.money(price)} $`
			card.mark.Text = if picked then "✔" else ""
			card.mark.BackgroundColor3 = if picked then COLORS.green else COLORS.dark
			card.frame.BackgroundColor3 = card.color:Lerp(COLORS.dark, if picked then 0.4 else 0.75)
		end
		for uid, card in cards do
			if not present[uid] then
				Picture.show(card.picture, nil)
				card.frame:Destroy()
				cards[uid] = nil
				chosen[uid] = nil
			end
		end

		local stored = #snapshot.storage
		info.Text = if stored > 0
			then `🎒 {stored}/{Config.STORAGE_CAPACITY} im Inventar. Tippe an, was du verkaufen willst!`
			else `🎒 0/{Config.STORAGE_CAPACITY} im Inventar`
		empty.Visible = stored == 0
		local free = os.clock() >= pendingUntil
		Ui.setButton(
			chosenButton,
			free and count > 0,
			if count > 0 then `{count} verkaufen\n+{Ui.money(total)} $` else "Nichts ausgewählt",
			COLORS.green
		)
		local confirming = os.clock() < confirmUntil
		Ui.setButton(
			allButton,
			free and stored > 0,
			if confirming
				then `Wirklich alle {stored}?\n+{Ui.money(all)} $`
				else `Ganzes Inventar\n+{Ui.money(all)} $`,
			if confirming then COLORS.red else COLORS.orange
		)
		showPictures()
	end

	return {
		frame = frame,
		refresh = refresh,
		onOpen = function()
			list.CanvasPosition = Vector2.zero
			task.wait()
			task.wait()
			if frame.Visible then
				showPictures()
			end
		end,
		onClose = function()
			table.clear(chosen)
			confirmUntil = 0
			for _, card in cards do
				Picture.show(card.picture, nil)
			end
		end,
	}
end

return Sell
