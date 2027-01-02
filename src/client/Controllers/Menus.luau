--!strict
-- Opens and closes all menus; has the gun shop. The others are in the folder Menus.
-- FusionShow presents the results of a fusion.
-- Everything here is a request or a preview; the server decides.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local GunModel = require(Shared.GunModel)
local Guns = require(Shared.Guns)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local CreatureMenu = require(script.Parent.Parent.Menus.Creatures)
local Destinations = require(script.Parent.Parent.Menus.Destinations)
local Fusion = require(script.Parent.Parent.Menus.Fusion)
local FusionShow = require(script.Parent.Parent.FusionShow)
local Index = require(script.Parent.Parent.Menus.Index)
local Panel = require(script.Parent.Parent.Menus.Panel)
local Rebirth = require(script.Parent.Parent.Menus.Rebirth)
local Rewards = require(script.Parent.Parent.Menus.Rewards)
local Sell = require(script.Parent.Parent.Menus.Sell)
local Sfx = require(script.Parent.Parent.Sfx)
local TileArt = require(script.Parent.Parent.TileArt)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)
local WheelShow = require(script.Parent.Parent.WheelShow)

type Snapshot = Types.Snapshot
type MenuName =
	"Mutation"
	| "Creatures"
	| "Shop"
	| "Planets"
	| "Rebirth"
	| "Index"
	| "Sell"
	| "Rewards"
type Tab = Panel.Tab
type Menu = Panel.Menu
type GunCard = {
	frame: Frame,
	button: TextButton,
	color: Color3,
	parts: { GuiObject }, -- everything that gives the gun away
	secret: Frame, -- the text instead
	picture: ViewportFrame,
	stage: Frame,
}

local COLORS = Ui.COLORS
local INK = Color3.fromRGB(13, 15, 27) -- outlines of the tiles

local PROMPT_MENUS: { unknown } = { "Mutation", "Shop", "Planets", "Sell" }
local REQUEST_TIMEOUT = 2 -- seconds until an unanswered request may be repeated
local BUTTON_GAP = 0.045 -- between the menu buttons, share of the height of their column
local TILE = (1 - 3 * BUTTON_GAP) / 4 -- side of a button, share of the column
local TIPS_END = 150 -- pixels, in portrait
local SMALL_SCREEN, JUMP_SMALL, JUMP_LARGE = 500, 90, 140 -- Roblox's jump button, from the bottom

local Menus = {}

local menus: { [MenuName]: Menu } = {}
local openName: MenuName? = nil
local resultCame = false -- of the fusion for which the wheel turns
local menuGui: ScreenGui
local popupGui: ScreenGui
local indexBadge: Frame
local giftBadge: Frame
local giftText: TextLabel
local seen: { [string]: boolean } = {} -- creatures that were in the index when it was last looked at

local function closeMenu()
	local name = openName
	if not name then
		return
	end
	openName = nil
	local menu = menus[name]
	menu.frame.Visible = false
	if menu.tab then
		menu.tab(false)
	end
	if menu.onClose then
		menu.onClose()
	end
end

local function openMenu(name: MenuName)
	if openName == name then
		return
	end
	closeMenu()
	openName = name
	local menu = menus[name]
	local snapshot = ClientState.get()
	if snapshot then
		menu.refresh(snapshot)
	end
	if menu.tab then
		menu.tab(true)
	end
	menu.frame.Visible = true
	Ui.popIn(menu.frame, 0.85)
	if menu.onOpen then
		menu.onOpen()
	end
end

local function refreshIfOpen(name: MenuName)
	local snapshot = ClientState.get()
	if snapshot and openName == name then
		menus[name].refresh(snapshot)
	end
end

local function hostOf(name: MenuName): Panel.Host
	return {
		gui = menuGui,
		close = closeMenu,
		refresh = function()
			refreshIfOpen(name)
		end,
	}
end

---------------------------------------------------------------------------
-- Gun shop

-- Returns the frame and the gun in it. The frame has the background, so that only the gun turns
-- black when it is tinted.
local function gunPicture(gun: Types.GunDef, parent: Instance): (Frame, ViewportFrame)
	local stage = Ui.new("Frame", {
		BackgroundColor3 = COLORS.background,
		Position = UDim2.fromOffset(8, 8),
		Parent = parent,
	}, { Ui.corner(8) })
	local viewport = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(170, 175, 200),
		BackgroundTransparency = 1,
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1, 0.4),
		Size = UDim2.fromScale(1, 1),
		Parent = stage,
	})
	local model = GunModel.build(gun)
	GunModel.anchor(model)
	model.Parent = viewport

	-- Seen from the side, slightly from the front and above.
	local middle = Vector3.new(0, 0.55, (0.05 - gun.length) / 2)
	local distance = (gun.length + 2.4) / 0.95
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(middle + Vector3.new(0.9, 0.3, -0.35).Unit * distance, middle)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	return stage, viewport
end

local function buildShop(): Menu
	local frame, content = Panel.build(hostOf("Shop"), "Waffen", COLORS.gold, false, "Gun")
	local moneyLabel = Ui.label("", 22, {
		Size = UDim2.new(1, 0, 0, 28),
		TextColor3 = COLORS.gold,
		Parent = content,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 1, -32),
		Parent = content,
	})

	-- The bars compare with the best gun of the shop.
	local bestPower, bestRange = 0, 0
	for _, gun in Guns.LIST do
		bestPower = math.max(bestPower, gun.power)
		bestRange = math.max(bestRange, gun.range)
	end

	local cards: { [string]: GunCard } = {}
	local pendingUntil = 0
	local shownGun: string? = nil
	for order, gun in Guns.LIST do
		local card = Ui.card({
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 128),
			Parent = list,
		}, gun.glow)
		local stage, picture = gunPicture(gun, card)
		local info = Ui.new("Frame", { BackgroundTransparency = 1, Parent = card })
		Ui.label(gun.name, 25, {
			Font = Enum.Font.FredokaOne,
			Size = UDim2.new(1, 0, 0, 32),
			TextColor3 = gun.glow:Lerp(COLORS.text, 0.25),
			Parent = info,
		})
		local function stat(row: number, name: string, value: string, share: number)
			local y = 42 + (row - 1) * 35
			Ui.label(name, 19, {
				Position = UDim2.fromOffset(0, y),
				Size = UDim2.new(0.36, -4, 0, 28),
				TextColor3 = COLORS.muted,
				Parent = info,
			})
			Ui.ledBar(8, gun.glow, {
				Position = UDim2.new(0.36, 0, 0, y + 2),
				Size = UDim2.new(0.38, 0, 0, 23),
				Parent = info,
			})(share)
			Ui.label(value, 19, {
				Position = UDim2.new(0.74, 5, 0, y),
				Size = UDim2.new(0.26, -5, 0, 28),
				Parent = info,
			})
		end
		stat(1, "Betäubung", `+{Ui.percent(gun.power - 1)}`, gun.power / bestPower)
		stat(2, "Reichweite", tostring(gun.range), gun.range / bestRange)

		local button = Ui.button("", COLORS.green, {
			AnchorPoint = Vector2.new(1, 1),
			Parent = card,
		}, function()
			-- One request per answer, so a double tap cannot buy twice.
			if os.clock() >= pendingUntil then
				pendingUntil = os.clock() + REQUEST_TIMEOUT
				Net.event("SelectGun"):FireServer(gun.id)
			end
		end)
		-- Of guns that come later everybody sees only the black shape.
		local secret = Ui.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			Parent = card,
		})
		Ui.label("🔒 Geheim", 32, {
			Position = UDim2.new(0.26, 20, 0.12, 0),
			Size = UDim2.new(0.74, -30, 0.36, 0),
			Parent = secret,
		})
		Ui.label("Kauf zuerst die Waffe davor!", 22, {
			Position = UDim2.new(0.26, 20, 0.52, 0),
			Size = UDim2.new(0.74, -30, 0.3, 0),
			TextColor3 = COLORS.muted,
			Parent = secret,
		})
		cards[gun.id] = {
			frame = card,
			button = button,
			color = gun.glow,
			parts = { info, button },
			secret = secret,
			picture = picture,
			stage = stage,
		}

		-- In portrait the button moves below, so that name and values keep their room.
		Ui.onOrientation(menuGui, function(portrait)
			card.Size = UDim2.new(1, 0, 0, if portrait then 186 else 128)
			stage.Size = if portrait then UDim2.new(0.32, 0, 0, 112) else UDim2.new(0.26, 0, 1, -16)
			info.Position = UDim2.new(if portrait then 0.32 else 0.26, 20, 0, 7)
			info.Size = UDim2.new(if portrait then 0.68 else 0.46, -28, 0, 114)
			button.Position = if portrait
				then UDim2.new(1, -10, 1, -9)
				else UDim2.new(1, -10, 1, -30)
			button.Size = if portrait then UDim2.new(1, -20, 0, 44) else UDim2.new(0.28, -16, 0, 68)
		end)
	end

	local function refresh(snapshot: Snapshot)
		if snapshot.gun ~= shownGun then
			shownGun = snapshot.gun
			pendingUntil = 0
		end
		moneyLabel.Text = `Dein Geld: {Ui.money(snapshot.money)} $`
		for _, gun in Guns.LIST do
			local card = cards[gun.id]
			local open = Guns.isOpen(gun.id, snapshot.knownGun)
			card.secret.Visible = not open
			card.picture.ImageColor3 = if open then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
			card.stage.BackgroundColor3 = if open then COLORS.background else COLORS.raised
			for _, part in card.parts do
				part.Visible = open
			end
			if not open then
				Ui.setAccent(card.frame, COLORS.disabled)
				continue
			end
			local button = card.button
			local equipped = gun.id == snapshot.gun
			Ui.setAccent(card.frame, if equipped then COLORS.gold else card.color)
			if equipped then
				Ui.setButton(button, false, "✔ Dabei", COLORS.gold)
				button.TextColor3 = COLORS.gold
				continue
			end
			if table.find(snapshot.guns, gun.id) then
				Ui.setButton(button, true, "NEHMEN", COLORS.blue)
			else
				local enough = snapshot.money >= gun.cost
				local price = `{Ui.money(gun.cost)} $`
				Ui.setButton(
					button,
					enough,
					if enough then `KAUFEN!\n{price}` else price,
					COLORS.green
				)
			end
		end
	end

	return { frame = frame, refresh = refresh }
end

---------------------------------------------------------------------------
-- Menu buttons

-- White letters with a thick dark rim that grow with the tile.
local function tileText(tile: GuiObject, text: string, props: { [string]: any })
	local label = Ui.new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		Text = text,
		TextColor3 = Color3.new(1, 1, 1),
	})
	local rim = Ui.new("UIStroke", { Color = INK, Parent = label })
	for key, value in props do
		label[key] = value
	end
	local function fit()
		local height = tile.AbsoluteSize.Y
		label.TextSize = height * 0.2
		rim.Thickness = height * 0.032
	end
	tile:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
end

-- Square tile that is one painted picture, with the name across its lower edge. Returns the switch
-- for the highlight, too.
local function buildTile(
	column: Frame,
	order: number,
	text: string,
	name: MenuName,
	color: Color3,
	art: TileArt.Kind
): (Tab, TextButton)
	local button = Ui.button("", color, {
		Name = text,
		LayoutOrder = order,
		Size = UDim2.fromScale(TILE, TILE),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Parent = column,
	}, function()
		if openName == name then
			closeMenu()
		else
			openMenu(name)
		end
	end)
	local padding = button:FindFirstChildOfClass("UIPadding")
	if padding then
		padding:Destroy()
	end
	-- Without the picture it stays a plain button in its colour.
	local picture = TileArt.build(art, button)
	if picture then
		button.BackgroundTransparency = 1
	end
	tileText(button, text, {
		Position = UDim2.fromScale(0.512, 0.842),
		ZIndex = 2,
		Parent = button,
	})
	local outline = button:FindFirstChild("Neon")
	local function setActive(active: boolean)
		Ui.setAccent(button, if active then COLORS.text else color)
		-- The picture has its own dark outline; the light one only shows that the menu is open.
		if picture and outline and outline:IsA("UIStroke") then
			outline.Enabled = active
		end
	end
	setActive(false)
	return setActive, button
end

-- Red exclamation mark on the corner of a tile, hidden at first.
local function buildBadge(button: TextButton): Frame
	local rim = Ui.stroke(INK, 3)
	local badge = Ui.new("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(248, 38, 32),
		Position = UDim2.fromScale(0.96, 0.06),
		Size = UDim2.fromScale(0.26, 0.26),
		Visible = false,
		ZIndex = 3,
		Parent = button,
	}, { Ui.corner(100), rim })
	tileText(button, "!", {
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 4,
		Parent = badge,
	})
	return badge
end

-- The index has a badge from a new creature on until the player has opened and closed it.
local function updateIndexBadge(snapshot: Snapshot)
	local new = false
	for id in snapshot.discovered do
		new = new or not seen[id]
	end
	if new and not indexBadge.Visible then
		Ui.popIn(indexBadge, 0.3)
	end
	indexBadge.Visible = new
end

-- What comes while the index is open stays new: it closes on its own when a mix is ready.
local function watchIndex(menu: Menu)
	local shown: { [string]: boolean } = {}
	local onClose = menu.onClose
	menu.onOpen = function()
		local snapshot = ClientState.get()
		shown = if snapshot then table.clone(snapshot.discovered) else {}
	end
	menu.onClose = function()
		if onClose then
			onClose()
		end
		seen = shown
		local snapshot = ClientState.get()
		if snapshot then
			updateIndexBadge(snapshot)
		end
	end
end

local function buildMenuButtons(gui: ScreenGui): { [MenuName]: Tab }
	-- Right edge: below the player list on PC, above the jump button on phones.
	local column = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Parent = gui,
	}, {
		Ui.new("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(BUTTON_GAP, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local function place()
		local screen = gui.AbsoluteSize
		local room = screen.Y - 20
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			local small = math.min(screen.X, screen.Y) <= SMALL_SCREEN
			room -= if small then JUMP_SMALL else JUMP_LARGE
		end
		local portrait = screen.X < screen.Y
		local share = if portrait then 0.54 else 0.72
		local height = math.min(math.clamp(screen.Y * share, 290, 550), room)
		-- In portrait the tips are above it.
		local wanted = if portrait then TIPS_END + height / 2 else screen.Y * 0.4
		local middle = math.clamp(wanted, 8 + height / 2, 8 + room - height / 2)
		column.Position = UDim2.new(1, -18, 0, middle)
		column.Size = UDim2.fromOffset(math.clamp(screen.X * 0.17, 142, 236), height)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(place)
	place()
	local index, indexButton =
		buildTile(column, 3, "Index", "Index", Color3.fromRGB(64, 178, 255), "Book")
	indexBadge = buildBadge(indexButton)
	return {
		Mutation = (buildTile(column, 1, "Fusion", "Mutation", COLORS.pink, "Helix")),
		Creatures = (buildTile(column, 2, "Inventory", "Creatures", COLORS.orange, "Backpack")),
		Index = index,
		Rebirth = (
			buildTile(column, 4, "Rebirth", "Rebirth", Color3.fromRGB(84, 48, 144), "Cycle")
		),
	}
end

-- The button above the displays at the left edge, with the time until the next gift.
local function buildGiftButton(): Tab
	local gui = Ui.screen("GiftButton", 10)
	local color = Color3.fromRGB(244, 62, 108)
	local tile = Ui.tile({ Name = "Gifts", Size = UDim2.new(0.22, 0, 0, 50), Parent = gui }, color)
	Ui.pinLeft(tile, 8)
	Ui.sizeLimit(Vector2.new(166, 50), Vector2.new(250, 50)).Parent = tile
	local socket = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 31, 0.45, 0),
		Size = UDim2.fromOffset(48, 48),
		Parent = tile,
	})
	UiIcons.build("Gift", socket)
	Ui.tileLabel("Belohnungen", 19, {
		Position = UDim2.fromOffset(60, 3),
		Size = UDim2.new(1, -68, 0, 22),
		Parent = tile,
	})
	giftText = Ui.tileLabel("", 14, {
		Position = UDim2.fromOffset(60, 24),
		Size = UDim2.new(1, -68, 0, 17),
		TextColor3 = Color3.fromRGB(255, 240, 160),
		Parent = tile,
	})
	local button = Ui.button("", color, {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Name = "Open",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
		Parent = tile,
	}, function()
		if openName == "Rewards" then
			closeMenu()
		else
			openMenu("Rewards")
		end
	end)
	button:ClearAllChildren()
	giftBadge = buildBadge(button)
	giftBadge.Size = UDim2.fromOffset(24, 24)
	giftBadge.Position = UDim2.new(1, -4, 0, 4)
	return function(active)
		Ui.tintTile(tile, if active then COLORS.orange else color)
	end
end

local function updateGifts(snapshot: Snapshot)
	local count, left = Rewards.waiting(snapshot)
	if count > 0 and not giftBadge.Visible then
		Ui.popIn(giftBadge, 0.3)
	end
	giftBadge.Visible = count > 0
	giftText.Text = if count > 0
		then "Jetzt abholen!"
		elseif left then `Nächste in {Rewards.clock(left)}`
		else "Alles abgeholt!"
end

---------------------------------------------------------------------------
-- Mutation result popup

local function burstConfetti(layer: Frame, count: number, colors: { Color3 })
	for index = 1, count do
		local angle = math.random() * math.pi * 2
		local distance = 0.25 + math.random() * 0.4
		local size = math.random(7, 14)
		local piece = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = colors[(index - 1) % #colors + 1],
			Position = UDim2.fromScale(0.5, 0.5),
			Rotation = math.random(0, 90),
			Size = UDim2.fromOffset(size, size),
			Parent = layer,
		}, { Ui.corner(2) })
		local flight =
			TweenInfo.new(1 + math.random() * 0.9, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(piece, flight, {
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(
				0.5 + math.cos(angle) * distance,
				0.5 + math.sin(angle) * distance
			),
			Rotation = math.random(180, 540),
		}):Play()
	end
end

-- Every fusion has its own animation, which also shows the result.
local function onResult(
	creatureId: string,
	quality: number,
	traitId: string,
	parentA: string,
	parentB: string,
	ufo: boolean?,
	size: string?
)
	-- The wheel may still be there when the way to the server takes long.
	resultCame = true
	WheelShow.cancel()
	local def, a, b = Creatures.find(creatureId), Creatures.find(parentA), Creatures.find(parentB)
	if not def or not a or not b then
		FusionShow.cancelMix()
		return
	end
	closeMenu()
	local snapshot = ClientState.get()
	FusionShow.play({
		def = def,
		trait = MutationLogic.traitInfo(traitId),
		ufo = ufo == true,
		quality = quality,
		size = MutationLogic.sizeInfo(size),
		odds = MutationLogic.showOdds(creatureId, traitId, size),
		parents = { a, b },
		-- The camera must not leave a flight, the treadmill or the computer.
		quick = not snapshot
			or snapshot.location ~= "Lab"
			or snapshot.trainingSince ~= nil
			or snapshot.atComputer,
	})
end

---------------------------------------------------------------------------

function Menus.init()
	FusionShow.init()
	WheelShow.init()
	local buttonGui = Ui.screen("MenuButtons", 15)
	menuGui = Ui.screen("Menus", 20)
	popupGui = Ui.screen("MutationResult", 35)
	popupGui.IgnoreGuiInset = true

	local tabs = buildMenuButtons(buttonGui)
	menus.Mutation = Fusion.build(hostOf("Mutation"), tabs.Mutation, function(a, b, wheel)
		closeMenu()
		WheelShow.spin(wheel, function()
			Net.event("WheelDone"):FireServer()
			if not resultCame then
				FusionShow.mix(a, b, Config.MUTATION_SECONDS)
			end
		end)
		resultCame = false
	end)
	menus.Creatures = CreatureMenu.build(hostOf("Creatures"), tabs.Creatures)
	menus.Sell = Sell.build(hostOf("Sell"))
	menus.Shop = buildShop()
	menus.Rebirth = Rebirth.build(hostOf("Rebirth"), tabs.Rebirth)
	menus.Index = Index.build(hostOf("Index"), tabs.Index)
	watchIndex(menus.Index)
	menus.Rewards = Rewards.build(hostOf("Rewards"), buildGiftButton())
	menus.Planets = Destinations.build(hostOf("Planets"))
end

function Menus.start()
	ClientState.observe(function(snapshot, previous)
		-- Running for your life: get the menu out of the way.
		if snapshot.carrying and previous and not previous.carrying then
			closeMenu()
		end
		-- Walked or teleported away from the trader, started running or sat down.
		if
			(openName == "Shop" and not ClientState.nearTrader())
			or (openName == "Sell" and not ClientState.nearBuyer())
			or (openName == "Planets" and snapshot.location ~= "Lab")
			or (snapshot.trainingSince and previous and not previous.trainingSince)
			or (snapshot.atComputer and previous and not previous.atComputer)
		then
			closeMenu()
		end
		if previous and snapshot.rebirths > previous.rebirths then
			closeMenu()
			Sfx.play("rebirth")
			local flash = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), Parent = popupGui })
			TweenService:Create(flash, TweenInfo.new(2), { BackgroundTransparency = 1 }):Play()
			burstConfetti(flash, 60, { COLORS.gold, COLORS.orange, COLORS.text })
			task.delay(2.2, flash.Destroy, flash)
		end
		updateGifts(snapshot)
		updateIndexBadge(snapshot)
		if openName then
			menus[openName].refresh(snapshot)
		end
	end)

	Net.event("MutationResult").OnClientEvent:Connect(onResult)

	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local menu = prompt:GetAttribute("Menu")
		if not table.find(PROMPT_MENUS, menu) then
			return
		end
		local owner = prompt:GetAttribute("OwnerUserId")
		if owner == nil or owner == Players.LocalPlayer.UserId then
			openMenu(menu :: MenuName)
		end
	end)
end

return Menus
