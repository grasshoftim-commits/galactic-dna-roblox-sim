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
local Net = require(Shared.Net)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

type Snapshot = Types.Snapshot

local COLORS = Ui.COLORS
local MAX_TOASTS = 4
local TOAST_SECONDS = 3.5
local UFO_WARNING = 60 -- seconds before the event
local FADE = TweenInfo.new(0.35)
local PULSE = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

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
		return "Betäube eine Kreatur, nimm ihre DNA und lauf in die sichere Zone."
	end

	local mutatingUntil = snapshot.mutatingUntil
	if mutatingUntil and mutatingUntil > Workspace:GetServerTimeNow() then
		return "Die Mutation läuft. Gleich schlüpft etwas Neues!"
	end
	if samples >= 2 then
		if #snapshot.creatures >= Balance.penCapacity(snapshot.labLevel) then
			return if Balance.labCost(snapshot.labLevel)
				then "Dein Gehege ist voll. Verbessere dein Labor am Schild vor dem Eingang."
				else "Dein Gehege ist voll. Lass unter Tiere eins frei."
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
		return "Rüste deine Rakete auf! Das Kontrollpult am Startplatz öffnet den Weg zum Elektro-Planeten."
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
			then COLORS.blue
			else COLORS.orange
	end
end

-- Shown while the UFO event runs and shortly before: what it does and how long it takes.
local function updateEvent()
	local started, left = ClientState.ufoEvent()
	if not ClientState.get() or (not started and (left > UFO_WARNING or left <= 0)) then
		eventLabel.Visible = false
		return
	end
	local time = string.format("%d:%02d", left // 60, left % 60)
	eventLabel.Text = if started
		then `🛸 UFO-EVENT! Jedes {math.round(1 / Config.UFO_SPAWN_CHANCE)}. neue Tier hat UFO: x{Config.UFO_MULTIPLIER} Geld! Noch {time}`
		else `🛸 Am Himmel tut sich etwas ... UFO-Event in {time}`
	eventLabel.TextColor3 = Config.UFO_COLOR:Lerp(COLORS.text, 0.35)
	if not eventLabel.Visible then
		eventLabel.Visible = true
		Ui.popIn(eventLabel, 0.6)
	end
end

local function render(snapshot: Snapshot, previous: Snapshot?)
	speedLabel.Text = Ui.money(snapshot.speed)
	if previous and snapshot.speed > previous.speed then
		Ui.flash(speedLabel, COLORS.green)
		Ui.popIn(speedLabel, 1.12)
	end
	moneyLabel.Text = Ui.money(snapshot.money)
	-- The creatures pay all the time; only money from something else flashes.
	if previous and snapshot.money - previous.money > snapshot.income * 2.5 then
		Ui.flash(moneyLabel, COLORS.gold)
		Ui.popIn(moneyLabel, 1.12)
	end
	updateTeleport()
	local factor = Balance.formatFactor(Balance.rebirthMultiplier(snapshot.rebirths))
	local rebirths = if snapshot.rebirths > 0 then `  (x{factor})` else ""
	incomeLabel.Text = `⚡ +{Ui.income(snapshot.income)} $/s{rebirths}`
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
		bannerLabel.Text =
			`UNGESICHERTE {if snapshot.carryingUfo then "UFO-" else ""}DNA: {name} - lauf in die sichere Zone!`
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

	local toast = Ui.label(text, 17, {
		BackgroundColor3 = color:Lerp(COLORS.background, 0.8),
		BackgroundTransparency = 0.05,
		LayoutOrder = toastOrder,
		Size = UDim2.new(1, 0, 0, 40),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	Ui.corner(10).Parent = toast
	Ui.padding(5).Parent = toast
	local line = Ui.neon(toast, color, 2, 12)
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
		TweenService:Create(line, FADE, { Transparency = 1 }):Play()
		for _, name in { "Gap", "Glow", "TextRim" } do
			local part = toast:FindFirstChild(name)
			if part then
				TweenService:Create(part, FADE, { Transparency = 1 }):Play()
			end
		end
		task.wait(FADE.Time)
		removeToast(toast)
	end)
end

-- LED display at the left edge with an icon in front.
local function buildDisplay(gui: ScreenGui, name: string, icon: UiIcons.Kind, color: Color3): Frame
	local panel = Ui.panel({ Name = name, Parent = gui }, color)
	-- The dark glass behind the digits.
	Ui.new("Frame", {
		BackgroundColor3 = Color3.fromRGB(4, 5, 14),
		BackgroundTransparency = 0.25,
		Position = UDim2.fromOffset(44, 5),
		Size = UDim2.new(1, -50, 1, -10),
		Parent = panel,
	}, { Ui.corner(9) })
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 7, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		Parent = panel,
	})
	UiIcons.build(icon, holder)
	Ui.leds(panel, color)
	return panel
end

local function buildMoney(gui: ScreenGui)
	-- Speed sits right above the money.
	local speedPanel = buildDisplay(gui, "Speed", "Speed", COLORS.green)
	speedPanel.Size = UDim2.new(0.22, 0, 0, 50)
	Ui.pinLeft(speedPanel, 8)
	Ui.sizeLimit(Vector2.new(166, 50), Vector2.new(250, 50)).Parent = speedPanel
	Ui.label("TEMPO", 14, {
		Position = UDim2.fromOffset(51, 5),
		Size = UDim2.new(1, -62, 0, 16),
		TextColor3 = COLORS.muted,
		Parent = speedPanel,
	})
	speedLabel = Ui.digits(30, COLORS.green, {
		Position = UDim2.fromOffset(51, 20),
		Size = UDim2.new(1, -62, 0, 26),
		Parent = speedPanel,
	})

	local panel = buildDisplay(gui, "Money", "Coin", COLORS.gold)
	panel.Size = UDim2.fromScale(0.22, 0.12)
	Ui.pinLeft(panel, 68)
	Ui.sizeLimit(Vector2.new(166, 56), Vector2.new(250, 68)).Parent = panel
	moneyLabel = Ui.digits(36, COLORS.gold, {
		Position = UDim2.new(0, 51, 0.1, 0),
		Size = UDim2.new(1, -62, 0.52, 0),
		Parent = panel,
	})
	incomeLabel = Ui.label("", 17, {
		Position = UDim2.new(0, 51, 0.63, 0),
		Size = UDim2.new(1, -62, 0.26, 0),
		TextColor3 = COLORS.green,
		Parent = panel,
	})

	-- Hangs below the money panel, whatever height the constraint gives it.
	locationLabel = Ui.label("", 18, {
		Position = UDim2.new(0, 4, 1, 5),
		Size = UDim2.new(1, -4, 0, 17),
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
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Ui.sizeLimit(Vector2.zero, Vector2.new(640, math.huge)),
	})

	teleportButton = Ui.button("Zum Waffenhändler", COLORS.orange, {
		Name = "Teleport",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 48),
		Visible = false,
		Parent = column,
	}, function()
		teleport(if ClientState.nearTrader() then "Lab" else "Shop")
	end)
	Ui.sizeLimit(Vector2.zero, Vector2.new(250, 48)).Parent = teleportButton
	Ui.leds(teleportButton, COLORS.gold)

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
	local bannerStroke = Ui.neon(banner, COLORS.gold, 3.5, 26)
	Ui.leds(banner, COLORS.gold)
	bannerLabel = Ui.label("", 28, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -20, 1, -10),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = banner,
	})
	TweenService:Create(banner, PULSE, { BackgroundColor3 = Color3.fromRGB(165, 20, 60) }):Play()
	TweenService:Create(bannerStroke, PULSE, { Color = COLORS.red }):Play()

	hintLabel = Ui.label("", 21, {
		Name = "Hint",
		BackgroundColor3 = COLORS.background,
		BackgroundTransparency = 0.15,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 46),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = column,
	})
	Ui.corner(12).Parent = hintLabel
	Ui.padding(6).Parent = hintLabel
	Ui.neon(hintLabel, COLORS.violet, 1.5, 8)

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
	Ui.neon(eventLabel, Config.UFO_COLOR, 2, 12)
	Ui.leds(eventLabel, Config.UFO_COLOR)

	-- The displays always sit on the left. In portrait the column takes what is left of the width.
	Ui.onOrientation(gui, function(portrait)
		column.AnchorPoint = Vector2.new(if portrait then 1 else 0.5, 0)
		column.Position = if portrait then UDim2.new(1, -12, 0, 8) else UDim2.new(0.5, 0, 0, 8)
		column.Size = if portrait then UDim2.new(1, -206, 0.5, 0) else UDim2.fromScale(0.44, 1)
		hintLabel.Size = UDim2.new(1, 0, 0, if portrait then 70 else 46)
		eventLabel.Size = UDim2.new(1, 0, 0, if portrait then 52 else 34)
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
		toastHolder.Position = if portrait
			then UDim2.new(0.5, 0, 0, 260)
			else UDim2.new(0.5, 0, 0, 122)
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
