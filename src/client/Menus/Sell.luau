--!strict
-- The stand of the buyer: tap creatures of the inventory or DNA to sell them, or sell all of them.
-- Creatures in the enclosure are not offered here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Collection = require(Shared.Collection)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Net = require(Shared.Net)
local Research = require(Shared.Research)
local Stock = require(Shared.Util.Stock)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local CreatureMenu = require(script.Parent.Creatures)
local Panel = require(script.Parent.Panel)
local Picture = require(script.Parent.Picture)
local Sfx = require(script.Parent.Parent.Sfx)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot
type Mode = "Creatures" | "Dna"
type Offer = { uid: string, def: Types.CreatureDef, traits: string, price: number }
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
local TABS = 52 -- pixels of the choice between creatures and DNA
local TOP, BOTTOM = TABS + 36, 74 -- pixels above and below the list
local CARD_HEIGHT = 92

local Sell = {}

function Sell.build(host: Panel.Host): Panel.Menu
	local frame, content = Panel.build(host, "Verkaufsstand", COLORS.green, true, "Coin")
	local cards: { [string]: Card } = {}
	local chosen: { [string]: boolean } = {}
	local mode: Mode = "Creatures"
	local portrait = false
	local confirmUntil, pendingUntil = 0, 0
	local pendingCount = 0 -- things of this kind when the request went out

	local info = Ui.label("", 21, {
		Position = UDim2.fromOffset(6, TABS),
		Size = UDim2.new(1, -12, 0, TOP - TABS - 6),
		TextColor3 = COLORS.muted,
		Parent = content,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, TOP),
		Size = UDim2.new(1, 0, 1, -TOP - BOTTOM),
		Parent = content,
	})
	CreatureMenu.columns(list)
	local empty = Ui.label("", 26, {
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

	local function owned(snapshot: Snapshot): number
		return if mode == "Dna" then #snapshot.dna else #snapshot.storage
	end

	local function send(uids: { string })
		local snapshot = ClientState.get()
		if #uids == 0 or not snapshot or os.clock() < pendingUntil then
			return
		end
		pendingUntil = os.clock() + REQUEST_TIMEOUT
		pendingCount = owned(snapshot)
		confirmUntil = 0
		Net.event(if mode == "Dna" then "SellDna" else "SellCreatures"):FireServer(uids)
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
		local items: { { uid: string } } = if mode == "Dna" then snapshot.dna else snapshot.storage
		for _, item in items do
			table.insert(uids, item.uid)
		end
		send(uids)
	end)

	local tabs: { [Mode]: TextButton } = {}
	local function buildTab(kind: Mode, x: number)
		tabs[kind] = Ui.button("", COLORS.surface, {
			Position = UDim2.new(x, 6 - x * 2, 0, 0),
			Size = UDim2.new(0.5, -11, 0, TABS - 8),
			Parent = content,
		}, function()
			if mode ~= kind and os.clock() >= pendingUntil then
				mode = kind
				confirmUntil = 0
				list.CanvasPosition = Vector2.zero
				host.refresh()
				task.defer(showPictures)
			end
		end)
	end
	buildTab("Creatures", 0)
	buildTab("Dna", 0.5)

	local function sizeCard(card: Card)
		card.frame.Size = if portrait
			then UDim2.new(1, 0, 0, CARD_HEIGHT)
			else UDim2.new(0.5, -5, 0, CARD_HEIGHT)
	end

	local function buildCard(offer: Offer): Card
		local def = offer.def
		local color = Creatures.RARITY_COLORS[def.tier]
		local button = Ui.button("", color:Lerp(COLORS.dark, 0.75), {
			AutoButtonColor = false,
			Parent = list,
		}, function()
			chosen[offer.uid] = if chosen[offer.uid] then nil else true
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
		local rarity = Creatures.RARITY_NAMES[def.tier]
		Ui.label(if offer.traits == "" then rarity else `{rarity}   {offer.traits}`, 16, {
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

	-- What can be sold here right now, the best ones first.
	local function offersOf(snapshot: Snapshot, factor: number): { Offer }
		local offers: { Offer } = {}
		if mode == "Dna" then
			for _, sample in snapshot.dna do
				table.insert(offers, {
					uid = sample.uid,
					def = Creatures.get(sample.creatureId),
					traits = if sample.ufo then "🛸 UFO" else "",
					price = Stock.dnaPrice(sample, factor),
				})
			end
			table.sort(offers, function(a, b)
				return if a.price == b.price then a.uid < b.uid else a.price > b.price
			end)
		else
			local sorted = Stock.arrange(snapshot.storage, {}, #snapshot.storage)
			for _, creature in sorted do
				table.insert(offers, {
					uid = creature.uid,
					def = Creatures.get(creature.creatureId),
					traits = CreatureMenu.traitText(creature),
					price = Stock.price(creature, factor),
				})
			end
		end
		return offers
	end

	local function refresh(snapshot: Snapshot)
		if os.clock() < pendingUntil and owned(snapshot) < pendingCount then
			pendingUntil = 0
			Sfx.play("perfect") -- the cash register
		end
		local factor = Balance.rebirthMultiplier(snapshot.rebirths)
			* Collection.multiplier(snapshot.discovered)
		local present: { [string]: boolean } = {}
		local count, total, all = 0, 0, 0
		for index, offer in offersOf(snapshot, factor) do
			present[offer.uid] = true
			local card = cards[offer.uid]
			if not card then
				card = buildCard(offer)
				cards[offer.uid] = card
			end
			local price = offer.price
			local picked = chosen[offer.uid] == true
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

		local stored = owned(snapshot)
		local dna = mode == "Dna"
		local room = if dna
			then `🧪 {stored}/{Research.capacity(snapshot.research)} im DNA-Regal`
			else `🎒 {stored}/{Config.STORAGE_CAPACITY} im Inventar`
		info.Text = if stored > 0 then `{room}. Tippe an, was du verkaufen willst!` else room
		empty.Text = if dna
			then "Dein DNA-Regal ist leer. Es gibt nichts zu verkaufen."
			else "Dein Inventar ist leer. Es gibt nichts zu verkaufen."
		tabs.Creatures.Text = `🐾 Kreaturen ({#snapshot.storage})`
		tabs.Dna.Text = `🧪 DNA ({#snapshot.dna})`
		for kind, tab in tabs do
			tab.BackgroundColor3 = if kind == mode then COLORS.green else COLORS.surface
		end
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
				else `{if dna then "Gesamte DNA" else "Ganzes Inventar"}\n+{Ui.money(all)} $`,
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
