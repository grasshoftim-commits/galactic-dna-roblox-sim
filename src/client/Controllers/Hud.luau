--!strict
-- Always-visible information: money, location, next step, DNA warning and toasts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Research = require(Shared.Research)
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Guns = require(Shared.Guns)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot

local COLORS = Ui.COLORS
local MAX_TOASTS = 4
local TOAST_SECONDS = 3.5
local FADE = TweenInfo.new(0.35)
local PULSE = TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local LOCATION_NAMES: { [string]: string } = {
	Lab = "Dein Labor",
	Flying = "Im Flug",
}

local TOAST_COLORS: { [string]: Color3 } = {
	Info = COLORS.cyan,
	Good = COLORS.green,
	Bad = COLORS.red,
}

local Hud = {}

local speedLabel: TextLabel
local moneyLabel: TextLabel
local teleportButton: TextButton
local incomeLabel: TextLabel
local locationLabel: TextLabel
local hintLabel: TextLabel
local eventLabel: TextLabel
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
		return "Betäube eine Kreatur, nimm ihre DNA und lauf zurück zur Rakete."
	end

	local mutatingUntil = snapshot.mutatingUntil
	if mutatingUntil and mutatingUntil > Workspace:GetServerTimeNow() then
		return "Die Mutation läuft. Gleich schlüpft etwas Neues!"
	end
	if samples >= 2 then
		if #snapshot.creatures >= Balance.penCapacity(snapshot.labLevel) then
			return if Balance.labCost(snapshot.labLevel)
				then "Dein Gehege ist voll. Verbessere dein Labor am Schild vor dem Eingang."
				else "Dein Gehege ist voll. Lass unter Kreaturen eine frei."
		end
		return "Öffne das Mutationsmenü und kombiniere zwei DNA-Proben."
	end
	for _, gun in Guns.LIST do
		if not table.find(snapshot.guns, gun.id) then
			if snapshot.money >= gun.cost then
				return `Du kannst dir beim Waffenhändler etwas Neues leisten: {gun.name}!`
			end
			break
		end
	end
	local fusionCost = Balance.fusionCost(snapshot.fusionLevel)
	if fusionCost and snapshot.money >= fusionCost then
		return "Rüste deine Fusionsmaschine auf! Der grüne Knopf liegt links vor ihr."
	end
	local upgrade = Research.cheapest(snapshot.research)
	if upgrade and snapshot.money >= upgrade.cost then
		return "Setz dich an den Computer in deinem Labor: Du kannst dir ein Upgrade leisten!"
	end
	local rocketCost = Balance.rocketCost(snapshot.rocketLevel)
	if not rocketCost then
		return "Steig in deine Rakete und such dir einen Planeten aus."
	elseif snapshot.money >= rocketCost then
		return "Rüste deine Rakete auf! Der grüne Knopf vor ihr öffnet den Weg zum Elektro-Planeten."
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
			then "Zurück ins Labor"
			else "Zum Waffenhändler"
	end
end

-- Shown while a fusion event runs: what it does in the player's own machine and how long.
local function updateEvent()
	local snapshot = ClientState.get()
	local event, left = ClientState.fusionEvent()
	local trait = event and MutationLogic.traitInfo(event.trait)
	if not snapshot or not event or not trait then
		eventLabel.Visible = false
		return
	end
	local factor = Ui.income(MutationLogic.eventFactor(event, snapshot.fusionLevel))
	local time = string.format("%d:%02d", left // 60, left % 60)
	eventLabel.Text = `EVENT {event.name}: {trait.name}-Chance x{factor}, noch {time}`
	eventLabel.TextColor3 = trait.color or COLORS.gold
	if not eventLabel.Visible then
		eventLabel.Visible = true
		Ui.popIn(eventLabel, 0.6)
	end
end

local function render(snapshot: Snapshot, previous: Snapshot?)
	speedLabel.Text = Ui.money(snapshot.speed)
	local hitBonus = Config.TRAIN_HIT_BONUS
		* Balance.treadmillMultiplier(snapshot.treadmillLevel)
		* (1 + Research.speed(snapshot.research))
	if previous and snapshot.speed - previous.speed >= hitBonus then
		Ui.popIn(speedLabel, 1.3)
	end
	moneyLabel.Text = Ui.money(snapshot.money)
	updateTeleport()
	incomeLabel.Text = `⚡ Energie: +{Ui.income(snapshot.income)} $/s`
	local planet = Planets.find(snapshot.planet)
	locationLabel.Text = if snapshot.location == "Planet" and planet
		then planet.name
		else LOCATION_NAMES[snapshot.location] or ""

	local carrying = snapshot.carrying
	banner.Visible = carrying ~= nil
	hintLabel.Visible = carrying == nil
	if carrying then
		local def = Creatures.find(carrying)
		local name = if def then def.name else "Unbekannt"
		bannerLabel.Text = `UNGESICHERTE DNA: {name} - lauf zu deiner Rakete!`
		if not previous or previous.carrying == nil then
			Ui.popIn(banner, 0.6)
		end
	else
		hintLabel.Text = nextStep(snapshot)
	end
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

	local stroke = Ui.stroke(color, 2)
	local toast = Ui.label(text, 17, {
		BackgroundColor3 = COLORS.background,
		BackgroundTransparency = 0.05,
		LayoutOrder = toastOrder,
		Size = UDim2.new(1, 0, 0, 38),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	Ui.corner(10).Parent = toast
	Ui.padding(5).Parent = toast
	stroke.Parent = toast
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
		TweenService:Create(stroke, FADE, { Transparency = 1 }):Play()
		task.wait(FADE.Time)
		removeToast(toast)
	end)
end

local function buildMoney(gui: ScreenGui)
	local panel = Ui.panel({
		Name = "Money",
		Size = UDim2.fromScale(0.22, 0.12),
		Parent = gui,
	}, COLORS.cyan)
	Ui.pinLeft(panel, 58)
	Ui.sizeLimit(Vector2.new(150, 50), Vector2.new(250, 72)).Parent = panel

	-- Speed sits right above the money.
	local speedPanel = Ui.panel({
		Name = "Speed",
		Size = UDim2.new(0.22, 0, 0, 42),
		Parent = gui,
	}, COLORS.green)
	Ui.pinLeft(speedPanel, 8)
	Ui.sizeLimit(Vector2.new(150, 42), Vector2.new(250, 42)).Parent = speedPanel
	local icon = Ui.label(">>", 18, {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = COLORS.green,
		BackgroundTransparency = 0,
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		TextColor3 = COLORS.dark,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = speedPanel,
	})
	Ui.round().Parent = icon
	speedLabel = Ui.label("0", 24, {
		Position = UDim2.new(0, 56, 0.12, 0),
		Size = UDim2.new(0.55, -56, 0.76, 0),
		TextColor3 = COLORS.green,
		Parent = speedPanel,
	})
	Ui.label("Tempo", 15, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0.2, 0),
		Size = UDim2.fromScale(0.4, 0.6),
		TextColor3 = COLORS.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = speedPanel,
	})

	local coin = Ui.label("$", 26, {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = COLORS.gold,
		BackgroundTransparency = 0,
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromScale(0.62, 0.62),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		TextColor3 = COLORS.dark,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = panel,
	})
	Ui.round().Parent = coin

	moneyLabel = Ui.label("0", 28, {
		Position = UDim2.new(0, 56, 0.08, 0),
		Size = UDim2.new(1, -64, 0.5, 0),
		TextColor3 = COLORS.gold,
		Parent = panel,
	})
	incomeLabel = Ui.label("", 15, {
		Position = UDim2.new(0, 56, 0.6, 0),
		Size = UDim2.new(1, -64, 0.3, 0),
		TextColor3 = COLORS.green,
		Parent = panel,
	})

	-- Hangs below the money panel, whatever height the constraint gives it.
	locationLabel = Ui.label("", 15, {
		Position = UDim2.new(0, 4, 1, 6),
		Size = UDim2.new(1, -4, 0, 18),
		TextColor3 = COLORS.cyan,
		TextStrokeTransparency = 0.4,
		Parent = panel,
	})
end

local function buildCenter(gui: ScreenGui)
	local column = Ui.new("Frame", {
		Name = "Center",
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		Ui.new("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Ui.sizeLimit(Vector2.zero, Vector2.new(640, math.huge)),
	})

	teleportButton = Ui.button("Zum Waffenhändler", COLORS.violet, {
		Name = "Teleport",
		LayoutOrder = 0,
		Size = UDim2.fromOffset(220, 42),
		Visible = false,
		Parent = column,
	}, function()
		teleport(if ClientState.nearTrader() then "Lab" else "Shop")
	end)

	banner = Ui.new("Frame", {
		Name = "DnaWarning",
		BackgroundColor3 = COLORS.red,
		LayoutOrder = 1,
		Size = UDim2.fromScale(1, 0.16),
		Visible = false,
		Parent = column,
	}, {
		Ui.corner(12),
		Ui.sizeLimit(Vector2.new(0, 50), Vector2.new(math.huge, 80)),
	})
	local bannerStroke = Ui.stroke(COLORS.gold, 3)
	bannerStroke.Parent = banner
	bannerLabel = Ui.label("", 28, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -20, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = banner,
	})
	TweenService:Create(banner, PULSE, { BackgroundColor3 = Color3.fromRGB(150, 25, 55) }):Play()
	TweenService:Create(bannerStroke, PULSE, { Color = COLORS.text }):Play()

	hintLabel = Ui.label("", 17, {
		Name = "Hint",
		BackgroundColor3 = COLORS.background,
		BackgroundTransparency = 0.3,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 40),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = column,
	})
	Ui.corner(12).Parent = hintLabel
	Ui.padding(6).Parent = hintLabel
	Ui.stroke(COLORS.violet, 1.5, 0.3).Parent = hintLabel

	eventLabel = Ui.label("", 16, {
		Name = "Event",
		BackgroundColor3 = COLORS.background,
		BackgroundTransparency = 0.15,
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 34),
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Parent = column,
	})
	Ui.corner(12).Parent = eventLabel
	Ui.padding(6).Parent = eventLabel
	Ui.stroke(COLORS.gold, 2, 0.1).Parent = eventLabel

	-- Money sits beside the column in landscape, but above it in portrait.
	Ui.onOrientation(gui, function(portrait)
		column.Position = if portrait then UDim2.new(0.5, 0, 0, 160) else UDim2.new(0.5, 0, 0, 8)
		column.Size = if portrait then UDim2.fromScale(0.92, 0.5) else UDim2.fromScale(0.44, 1)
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
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Ui.sizeLimit(Vector2.zero, Vector2.new(520, math.huge)),
	})
	Ui.onOrientation(gui, function(portrait)
		toastHolder.Position = if portrait
			then UDim2.new(0.5, 0, 0, 260)
			else UDim2.new(0.5, 0, 0, 106)
		toastHolder.Size = if portrait
			then UDim2.fromScale(0.9, 0.4)
			else UDim2.fromScale(0.42, 0.6)
	end)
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
		updateEvent()
	end
end

return Hud
