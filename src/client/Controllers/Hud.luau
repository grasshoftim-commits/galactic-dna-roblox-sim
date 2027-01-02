--!strict
-- Always-visible information: money, location, next step, DNA warning and toasts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Research = require(Shared.Research)
local Balance = require(Shared.Util.Balance)
local Collection = require(Shared.Collection)
local Creatures = require(Shared.Creatures)
local Guns = require(Shared.Guns)
local Net = require(Shared.Net)
local Planets = require(Shared.Planets)
local Stock = require(Shared.Util.Stock)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

type Snapshot = Types.Snapshot

local COLORS = Ui.COLORS
local MAX_TOASTS = 4
local TOAST_SECONDS = 3.5
local FADE = TweenInfo.new(0.35)
local FLASH = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local PULSE = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local MOVE = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local LOCATION_NAMES: { [string]: string } = {
	Lab = "Dein Labor",
	Flying = "Im Flug",
}

local TOAST_COLORS: { [string]: Color3 } = {
	Info = COLORS.cyan,
	Good = COLORS.green,
	Bad = COLORS.red,
}

local SPEED_GREEN = Color3.fromRGB(44, 196, 84)
local MONEY_ORANGE = Color3.fromRGB(255, 160, 22)
local PLACE_BLUE = Color3.fromRGB(34, 140, 240)
local GIFT_ROOM = Ui.GIFT_ROOM

local Hud = {}

local speedLabel: TextLabel
local moneyLabel: TextLabel
local teleportButton: TextButton
local incomeLabel: TextLabel
local locationLabel: TextLabel
local hintLabel: TextLabel
local column: Frame
local room = 0 -- height that a card at the top needs
local portraitMode = false
local banner: Frame
local bannerLabel: TextLabel
local toastHolder: Frame

local toasts: { TextLabel } = {}
local toastOrder = 0

local function nextStep(snapshot: Snapshot): string
	if snapshot.location == "Flying" then
		return "Guten Flug! Gleich bist du da."
	end

	local samples = #snapshot.dna
	if snapshot.location == "Planet" then
		if samples >= Research.capacity(snapshot.research) then
			return "Dein DNA-Regal ist voll. Flieg mit der Rakete zurück ins Labor."
		elseif samples >= 2 then
			return "Jage weiter oder flieg zurück und mutiere deine Proben."
		end
		return "Betäube eine Kreatur, nimm ihre DNA und lauf in die sichere Zone."
	end

	local mutatingUntil = snapshot.mutatingUntil
	if mutatingUntil and mutatingUntil > Workspace:GetServerTimeNow() then
		return "Die Mutation läuft. Gleich schlüpft etwas Neues!"
	end
	local capacity = Balance.penCapacity(snapshot.labLevel)
	if Stock.canImprove(snapshot.creatures, snapshot.storage, capacity) then
		return "Im Inventar wartet etwas Besseres! Tippe auf Inventory."
	end
	if samples >= 2 then
		if not Stock.hasRoom(#snapshot.creatures, #snapshot.storage, snapshot.labLevel) then
			return "Alles voll! Verkaufe Kreaturen am Verkaufsstand neben der Bestenliste."
		end
		return "Tippe auf Fusion und mixe zwei DNA zusammen!"
	end
	local bestGun = 0
	for _, id in snapshot.guns do
		bestGun = math.max(bestGun, Guns.indexOf(id))
	end
	local gun = Guns.LIST[bestGun + 1]
	if gun and snapshot.money >= gun.cost then
		return `Du kannst dir beim Waffenhändler etwas Neues leisten: {gun.name}!`
	end
	local fusionCost = Balance.fusionCost(snapshot.fusionLevel)
	if fusionCost and snapshot.money >= fusionCost then
		return "Rüste deine Fusionsmaschine auf! Das Kontrollpult steht direkt daneben."
	end
	local upgrade = Research.cheapest(snapshot.research)
	if upgrade and snapshot.money >= upgrade.cost then
		return "Setz dich an den Computer in deinem Labor: Du kannst dir ein Upgrade leisten!"
	end
	local rebirthCost = Balance.rebirthCost(snapshot.rebirths)
	if rebirthCost and snapshot.money >= rebirthCost then
		return "Du kannst wiedergeboren werden: neuer Titel und für immer mehr Geld!"
	end
	local rocketCost = Balance.rocketCost(snapshot.rocketLevel)
	if not rocketCost then
		return "Steig in deine Rakete und such dir einen Planeten aus."
	elseif snapshot.money >= rocketCost then
		return "Rüste deine Rakete auf! Das Kontrollpult am Startplatz öffnet den Weg zum nächsten Planeten."
	end
	return "Steig in deine Rakete und flieg zum Magma-Planeten."
end

-- Turns the camera on arrival: towards the trader, or into the lab.
local function teleport(target: "Shop" | "Lab")
	Net.event("Teleport"):FireServer(target)
	local deadline = os.clock() + 2
	repeat
		task.wait()
	until ClientState.nearTrader() == (target == "Shop") or os.clock() > deadline
	ClientState.lookAhead()
end

local function updateTeleport()
	local snapshot = ClientState.get()
	local visible = snapshot ~= nil and snapshot.location == "Lab"
	teleportButton.Visible = visible
	if visible then
		teleportButton.Text = if ClientState.nearTrader()
			then "🧪  Zurück ins Labor"
			else "🔫  Zum Waffenhändler"
		teleportButton.BackgroundColor3 = if ClientState.nearTrader()
			then COLORS.sky
			else COLORS.pink
	end
end

-- A number that has just risen lights up in yellow.
local function flash(label: TextLabel)
	label.TextColor3 = Color3.fromRGB(255, 240, 90)
	TweenService:Create(label, FLASH, { TextColor3 = Color3.new(1, 1, 1) }):Play()
end

local function render(snapshot: Snapshot, previous: Snapshot?)
	speedLabel.Text = Ui.money(snapshot.speed)
	if previous and snapshot.speed > previous.speed then
		flash(speedLabel)
		Ui.popIn(speedLabel, 1.12)
	end
	moneyLabel.Text = Ui.money(snapshot.money)
	-- The creatures pay all the time; only money from something else flashes.
	if previous and snapshot.money - previous.money > snapshot.income * 2.5 then
		flash(moneyLabel)
		Ui.popIn(moneyLabel, 1.12)
	end
	updateTeleport()
	local factor = Balance.rebirthMultiplier(snapshot.rebirths)
		* Collection.multiplier(snapshot.discovered)
	local bonus = if factor > 1 then `  (x{Balance.formatFactor(factor)})` else ""
	incomeLabel.Text = `⚡ +{Ui.income(snapshot.income)} $/s{bonus}`
	local planet = Planets.find(snapshot.planet)
	local place = if snapshot.location == "Planet" and planet
		then planet.name
		else LOCATION_NAMES[snapshot.location] or ""
	locationLabel.Text = `📍 {place}`

	local carrying = snapshot.carrying
	banner.Visible = carrying ~= nil
	-- On the treadmill the room belongs to the shouts.
	hintLabel.Visible = carrying == nil and snapshot.trainingSince == nil
	if carrying then
		local def = Creatures.find(carrying)
		local name = if def then def.name else "Unbekannt"
		bannerLabel.Text =
			`UNGESICHERTE {if snapshot.carryingUfo then "UFO-" else ""}DNA: {name} - lauf in die sichere Zone!`
		if not previous or previous.carrying == nil then
			Ui.popIn(banner, 0.6)
		end
	else
		hintLabel.Text = nextStep(snapshot)
	end
end

local function columnPlace(): UDim2
	return if portraitMode then UDim2.new(1, -12, 0, 8 + room) else UDim2.new(0.5, 0, 0, 8 + room)
end

local function toastPlace(): UDim2
	return UDim2.new(0.5, 0, 0, if portraitMode then 260 else 122 + room)
end

local function removeToast(toast: TextLabel)
	local index = table.find(toasts, toast)
	if index then
		table.remove(toasts, index)
		toast:Destroy()
	end
end

local function showToast(text: string, kind: string)
	local color = TOAST_COLORS[kind] or COLORS.cyan
	toastOrder += 1

	local toast = Ui.label(text, 17, {
		BackgroundColor3 = color:Lerp(COLORS.dark, 0.65),
		BackgroundTransparency = 0.1,
		LayoutOrder = toastOrder,
		Size = UDim2.new(1, 0, 0, 40),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	Ui.corner(10).Parent = toast
	Ui.padding(5).Parent = toast
	toast.Parent = toastHolder
	table.insert(toasts, toast)
	Ui.popIn(toast, 0.8)

	while #toasts > MAX_TOASTS do
		removeToast(toasts[1])
	end

	task.delay(TOAST_SECONDS, function()
		if not table.find(toasts, toast) then
			return
		end
		TweenService:Create(toast, FADE, { BackgroundTransparency = 1, TextTransparency = 1 })
			:Play()
		local rim = toast:FindFirstChild("TextRim")
		if rim then
			TweenService:Create(rim, FADE, { Transparency = 1 }):Play()
		end
		task.wait(FADE.Time)
		removeToast(toast)
	end)
end

-- Shiny display at the left edge with a large icon in front.
local function buildDisplay(
	gui: ScreenGui,
	name: string,
	icon: UiIcons.Kind,
	size: number,
	color: Color3
): Frame
	local panel = Ui.tile({ Name = name, Parent = gui }, color, true)
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 31, 0.47, 0),
		Size = UDim2.fromOffset(size, size),
		Parent = panel,
	})
	UiIcons.build(icon, holder)
	return panel
end

local function buildMoney(gui: ScreenGui)
	-- Speed sits right above the money.
	local speedPanel = buildDisplay(gui, "Speed", "Speed", 38, SPEED_GREEN)
	speedPanel.Size = UDim2.new(0.22, 0, 0, 50)
	Ui.pinLeft(speedPanel, 8 + GIFT_ROOM)
	Ui.sizeLimit(Vector2.new(166, 50), Vector2.new(250, 50)).Parent = speedPanel
	Ui.tileLabel("TEMPO", 12, {
		Position = UDim2.fromOffset(60, 3),
		Size = UDim2.new(1, -70, 0, 14),
		Parent = speedPanel,
	})
	speedLabel = Ui.tileLabel("0", 30, {
		Position = UDim2.fromOffset(60, 15),
		Size = UDim2.new(1, -70, 0, 28),
		Parent = speedPanel,
	})

	local panel = buildDisplay(gui, "Money", "Coin", 46, MONEY_ORANGE)
	panel.Size = UDim2.fromScale(0.22, 0.12)
	Ui.pinLeft(panel, 68 + GIFT_ROOM)
	Ui.sizeLimit(Vector2.new(166, 56), Vector2.new(250, 68)).Parent = panel
	moneyLabel = Ui.tileLabel("0", 34, {
		Position = UDim2.new(0, 60, 0.04, 0),
		Size = UDim2.new(1, -70, 0.52, 0),
		Parent = panel,
	})
	incomeLabel = Ui.tileLabel("", 15, {
		Position = UDim2.new(0, 60, 0.55, 0),
		Size = UDim2.new(1, -70, 0.27, 0),
		TextColor3 = Color3.fromRGB(214, 255, 150),
		Parent = panel,
	})

	-- Hangs below the money panel, whatever height the constraint gives it.
	local placeTile = Ui.tile({
		Name = "Place",
		Position = UDim2.new(0, 0, 1, 10),
		Size = UDim2.new(1, 0, 0, 24),
		Parent = panel,
	}, PLACE_BLUE, true)
	locationLabel = Ui.tileLabel("", 14, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.new(1, -26, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = placeTile,
	})
end

local function buildCenter(gui: ScreenGui)
	column = Ui.new("Frame", {
		Name = "Center",
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		Ui.new("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Ui.sizeLimit(Vector2.zero, Vector2.new(640, math.huge)),
	})

	teleportButton = Ui.button("Zum Waffenhändler", COLORS.pink, {
		Name = "Teleport",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 48),
		Visible = false,
		Parent = column,
	}, function()
		teleport(if ClientState.nearTrader() then "Lab" else "Shop")
	end)
	Ui.sizeLimit(Vector2.zero, Vector2.new(250, 48)).Parent = teleportButton

	banner = Ui.new("Frame", {
		Name = "DnaWarning",
		BackgroundColor3 = COLORS.red,
		LayoutOrder = 1,
		Size = UDim2.fromScale(1, 0.16),
		Visible = false,
		Parent = column,
	}, {
		Ui.corner(12),
		Ui.sizeLimit(Vector2.new(0, 56), Vector2.new(math.huge, 84)),
	})
	bannerLabel = Ui.label("", 28, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -20, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = banner,
	})
	TweenService:Create(banner, PULSE, { BackgroundColor3 = Color3.fromRGB(165, 20, 60) }):Play()

	-- Tips are only white letters, without a box.
	hintLabel = Ui.label("", 21, {
		Name = "Hint",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 46),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = column,
	})

	-- The displays always sit on the left. In portrait the column takes what is left of the width.
	Ui.onOrientation(gui, function(portrait)
		portraitMode = portrait
		column.AnchorPoint = Vector2.new(if portrait then 1 else 0.5, 0)
		column.Position = columnPlace()
		column.Size = if portrait then UDim2.new(1, -206, 0.5, 0) else UDim2.fromScale(0.44, 1)
		hintLabel.Size = UDim2.new(1, 0, 0, if portrait then 70 else 46)
	end)
end

local function buildToasts()
	-- Above the menus, so refusals from the server are visible while one is open.
	local gui = Ui.screen("Toasts", 40)
	toastHolder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		Ui.new("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Ui.sizeLimit(Vector2.zero, Vector2.new(520, math.huge)),
	})
	Ui.onOrientation(gui, function(portrait)
		portraitMode = portrait
		toastHolder.Position = toastPlace()
		toastHolder.Size = if portrait
			then UDim2.fromScale(0.9, 0.4)
			else UDim2.fromScale(0.42, 0.6)
	end)
end

-- Moves the tips and messages down while a card of this height is shown at the top.
function Hud.makeRoom(height: number)
	room = height
	TweenService:Create(column, MOVE, { Position = columnPlace() }):Play()
	TweenService:Create(toastHolder, MOVE, { Position = toastPlace() }):Play()
end

function Hud.init()
	local gui = Ui.screen("Hud", 10)
	buildMoney(gui)
	buildCenter(gui)
	buildToasts()
end

function Hud.start()
	ClientState.observe(render)
	Net.event("Notify").OnClientEvent:Connect(showToast)
	while true do
		task.wait(0.25)
		updateTeleport()
	end
end

return Hud
