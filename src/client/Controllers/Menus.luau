--!strict
-- Opens and closes all menus; has the creature list, the gun shop and the destinations. The fusion
-- and the rebirth menu are in the folder Menus. FusionShow presents the results of a fusion.
-- Everything here is a request or a preview; the server decides.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Research = require(Shared.Research)
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local GunModel = require(Shared.GunModel)
local Guns = require(Shared.Guns)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local Fusion = require(script.Parent.Parent.Menus.Fusion)
local FusionShow = require(script.Parent.Parent.FusionShow)
local Panel = require(script.Parent.Parent.Menus.Panel)
local Picture = require(script.Parent.Parent.Menus.Picture)
local Rebirth = require(script.Parent.Parent.Menus.Rebirth)
local Sfx = require(script.Parent.Parent.Sfx)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

type Snapshot = Types.Snapshot
type MenuName = "Mutation" | "Creatures" | "Shop" | "Planets" | "Rebirth"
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
type CreatureRow = {
	frame: Frame,
	def: Types.CreatureDef,
	picture: Picture.Picture,
	details: TextLabel,
	traits: TextLabel, -- extra mutations, hidden without any
	income: TextLabel,
	button: TextButton,
	stage: "Idle" | "Confirm" | "Sent",
	token: number, -- invalidates older reset timers
}

local COLORS = Ui.COLORS
local CENTER = Enum.TextXAlignment.Center

local REQUEST_TIMEOUT = 2 -- seconds until an unanswered request may be repeated
local CONFIRM_SECONDS = 4

local Menus = {}

local menus: { [MenuName]: Menu } = {}
local openName: MenuName? = nil
local menuGui: ScreenGui
local popupGui: ScreenGui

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
-- Creatures

-- "Gold x3   UFO x7", every one in its colour.
local function traitText(creature: Types.OwnedCreature): string
	local texts: { string } = {}
	local function add(name: string, multiplier: number, color: Color3)
		table.insert(texts, `<font color="#{color:ToHex()}">{name} x{multiplier}</font>`)
	end
	local trait = MutationLogic.traitInfo(creature.trait)
	if trait then
		add(trait.name, trait.multiplier, trait.color)
	end
	if creature.ufo then
		add("🛸 UFO", Config.UFO_MULTIPLIER, Config.UFO_COLOR)
	end
	return table.concat(texts, "   ")
end

local function buildCreatures(tab: Tab): Menu
	local frame, content = Panel.build(hostOf("Creatures"), "🐾 Meine Tiere", COLORS.green)
	local rows: { [string]: CreatureRow } = {}

	local countLabel = Ui.label("", 21, {
		Size = UDim2.new(1, 0, 0, 28),
		TextColor3 = COLORS.muted,
		Parent = content,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 1, -32),
		Parent = content,
	})
	local emptyLabel = Ui.label("Dein Gehege ist leer. Mixe zwei DNA zusammen!", 28, {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 80),
		TextColor3 = COLORS.muted,
		TextXAlignment = CENTER,
		Parent = content,
	})

	local function setStage(row: CreatureRow, stage: "Idle" | "Confirm" | "Sent")
		row.stage = stage
		row.token += 1
		if stage == "Idle" then
			Ui.setButton(row.button, true, "Freilassen", COLORS.raised)
			return
		elseif stage == "Confirm" then
			Ui.setButton(row.button, true, "Wirklich freilassen?", COLORS.red)
		else
			Ui.setButton(row.button, false, "...", COLORS.raised)
		end
		local token = row.token
		task.delay(if stage == "Confirm" then CONFIRM_SECONDS else REQUEST_TIMEOUT, function()
			if row.token == token and row.frame.Parent then
				setStage(row, "Idle")
			end
		end)
	end

	local function buildRow(creature: Types.OwnedCreature): CreatureRow
		local def = Creatures.get(creature.creatureId)
		local color = Creatures.RARITY_COLORS[def.tier]
		local special = creature.ufo == true or MutationLogic.traitInfo(creature.trait) ~= nil
		local rowFrame = Ui.card({
			Size = UDim2.new(1, 0, 0, if special then 100 else 80),
			Parent = list,
		}, color)
		local stage = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = color:Lerp(Color3.new(1, 1, 1), 0.25),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(66, 66),
			Parent = rowFrame,
		}, { Ui.corner(14) })
		local picture = Picture.create({ Size = UDim2.fromScale(1, 1), Parent = stage })
		Ui.label(def.name, 22, {
			Position = UDim2.fromOffset(86, 6),
			Size = UDim2.new(0.66, -90, 0, 25),
			Parent = rowFrame,
		})
		local details = Ui.label("", 16, {
			Position = UDim2.fromOffset(86, 31),
			Size = UDim2.new(0.66, -90, 0, 18),
			TextColor3 = color,
			Parent = rowFrame,
		})
		local traits = Ui.label("", 16, {
			Font = Enum.Font.FredokaOne,
			Position = UDim2.fromOffset(86, 50),
			RichText = true,
			Size = UDim2.new(0.66, -90, 0, 20),
			Visible = special,
			Parent = rowFrame,
		})
		local income = Ui.label("", 18, {
			Position = UDim2.fromOffset(86, if special then 71 else 50),
			Size = UDim2.new(0.66, -90, 0, 23),
			TextColor3 = COLORS.gold,
			Parent = rowFrame,
		})

		local row: CreatureRow
		local button = Ui.button("", COLORS.raised, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0.34, -12, 0, 52),
			Parent = rowFrame,
		}, function()
			if row.stage == "Idle" then
				setStage(row, "Confirm")
			elseif row.stage == "Confirm" then
				setStage(row, "Sent")
				Net.event("ReleaseCreature"):FireServer(creature.uid)
			end
		end)
		Ui.sizeLimit(Vector2.zero, Vector2.new(190, 52)).Parent = button
		row = {
			frame = rowFrame,
			def = def,
			picture = picture,
			details = details,
			traits = traits,
			income = income,
			button = button,
			stage = "Idle",
			token = 0,
		}
		setStage(row, "Idle")
		return row
	end

	local function refresh(snapshot: Snapshot)
		local present: { [string]: boolean } = {}
		for order, creature in snapshot.creatures do
			present[creature.uid] = true
			local row = rows[creature.uid]
			if not row then
				row = buildRow(creature)
				rows[creature.uid] = row
			end
			local def = Creatures.get(creature.creatureId)
			row.frame.LayoutOrder = order
			Picture.show(row.picture, row.def)
			row.details.Text =
				`{Creatures.RARITY_NAMES[def.tier]} ⭐ Qualität {Ui.percent(creature.quality)}`
			row.traits.Text = traitText(creature)
			row.income.Text = `💰 +{Ui.income(creature.income)} $ pro Sekunde`
		end
		for uid, row in rows do
			if not present[uid] then
				Picture.show(row.picture, nil)
				row.frame:Destroy()
				rows[uid] = nil
			end
		end
		countLabel.Text =
			`🏠 Im Gehege: {#snapshot.creatures}/{Balance.penCapacity(snapshot.labLevel)}`
		emptyLabel.Visible = #snapshot.creatures == 0
	end

	local function onClose()
		for _, row in rows do
			Picture.show(row.picture, nil)
			if row.stage == "Confirm" then
				setStage(row, "Idle")
			end
		end
	end

	return { frame = frame, tab = tab, refresh = refresh, onClose = onClose }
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
	}, { Ui.corner(8), Ui.stroke(gun.glow, 1.5, 0.3) })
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
	local frame, content = Panel.build(hostOf("Shop"), "🔫 Waffen", COLORS.gold)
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
				Ui.leds(card.frame, COLORS.gold)
				Ui.setButton(button, false, "✔ Dabei", COLORS.gold)
				button.TextColor3 = COLORS.gold
				continue
			end
			Ui.clearLeds(card.frame)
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
-- Destination of the rocket

local function planetPicture(planet: Planets.Planet, parent: Instance)
	local viewport = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(120, 120, 150),
		BackgroundColor3 = COLORS.background,
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1, -0.6),
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(0.28, 0, 1, -16),
		Parent = parent,
	}, { Ui.corner(8), Ui.stroke(planet.accent, 1.5, 0.3) })
	local random = Random.new(#planet.id)
	local function ball(size: number, at: Vector3, color: Color3, material: Enum.Material)
		local part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
		part.Anchored = true
		part.Size = Vector3.one * size
		part.Position = at
		part.Color = color
		part.Material = material
		part.Parent = viewport
	end
	ball(10, Vector3.zero, planet.color, Enum.Material.SmoothPlastic)
	for i = 1, 26 do
		-- Patches that stick out of the surface a little, some of them glow.
		local size = random:NextNumber(1.6, 4.4)
		local glowing = i % 2 == 0
		local tint = if glowing then planet.accent else planet.color:Lerp(Color3.new(), 0.45)
		local at = random:NextUnitVector() * (5.08 - size / 2)
		ball(size, at, tint, if glowing then Enum.Material.Neon else Enum.Material.SmoothPlastic)
	end
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(Vector3.new(4, 5, 17), Vector3.zero)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end

local function buildPlanets(): Menu
	local frame, content = Panel.build(hostOf("Planets"), "🚀 Wohin fliegst du?", COLORS.cyan)
	local list = Ui.list({
		Size = UDim2.fromScale(1, 1),
		Parent = content,
	})
	local buttons: { [string]: TextButton } = {}
	local pendingUntil = 0
	for order, planet in Planets.LIST do
		local row = Ui.card({
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 160),
			Parent = list,
		}, planet.accent)
		planetPicture(planet, row)
		local function line(text: string, y: number, height: number, size: number, color: Color3)
			Ui.label(text, size, {
				Position = UDim2.new(0.28, 22, 0, y),
				Size = UDim2.new(0.72, -30, 0, height),
				TextColor3 = color,
				Parent = row,
			})
		end
		line(planet.name, 8, 32, 27, planet.accent)
		line(planet.description, 42, 24, 19, COLORS.text)
		line(planet.danger, 67, 24, 19, COLORS.muted)
		buttons[planet.id] = Ui.button("Start!", COLORS.green, {
			Name = planet.id,
			Position = UDim2.new(0.28, 22, 0, 98),
			Size = UDim2.new(0.72, -34, 0, 54),
			Parent = row,
		}, function()
			if os.clock() >= pendingUntil then
				pendingUntil = os.clock() + REQUEST_TIMEOUT
				Net.event("Launch"):FireServer(planet.id)
			end
		end)
	end

	local function refresh(snapshot: Snapshot)
		for _, planet in Planets.LIST do
			local open = snapshot.rocketLevel >= planet.rocketLevel
			local text = if open then "Start!" else "Rakete zu schwach"
			local button = buttons[planet.id]
			Ui.setButton(button, open, text, COLORS.green)
			if open then
				Ui.leds(button, planet.accent)
			else
				Ui.clearLeds(button)
			end
		end
	end

	return { frame = frame, refresh = refresh }
end

---------------------------------------------------------------------------
-- Menu buttons

-- Returns the switch for the highlight.
local function buildMenuButton(
	column: Frame,
	order: number,
	text: string,
	name: MenuName,
	color: Color3,
	icon: UiIcons.Kind
): Tab
	local button = Ui.button("", color, {
		Name = text,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 1 / 3, -10),
		Parent = column,
	}, function()
		if openName == name then
			closeMenu()
		else
			openMenu(name)
		end
	end)
	-- Dark socket with the icon, like a coin slot.
	local socket = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 0.35,
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromScale(0.96, 0.96),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Parent = button,
	}, { Ui.corner(9), Ui.padding(4), Ui.sizeLimit(Vector2.zero, Vector2.new(62, 62)) })
	UiIcons.build(icon, socket)
	Ui.label(text, 24, {
		AnchorPoint = Vector2.new(0, 0.5),
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.36, 0.5),
		Size = UDim2.fromScale(0.63, 0.62),
		Parent = button,
	})
	local function setActive(active: boolean)
		Ui.setAccent(button, if active then COLORS.text else color)
		Ui.leds(button, if active then COLORS.gold else color)
	end
	setActive(false)
	return setActive
end

local function buildMenuButtons(gui: ScreenGui): { [MenuName]: Tab }
	-- Right edge: below the player list on PC, above the jump button on phones.
	local column = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -10, 0.4, 0),
		Size = UDim2.fromScale(0.17, 0.42),
		Parent = gui,
	}, {
		-- Every button stays at least 44 pixels high.
		Ui.sizeLimit(Vector2.new(134, 166), Vector2.new(230, 270)),
		Ui.new("UIListLayout", {
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	return {
		Mutation = buildMenuButton(column, 1, "Fusion", "Mutation", COLORS.violet, "Dna"),
		Creatures = buildMenuButton(column, 2, "Tiere", "Creatures", COLORS.green, "Monster"),
		Rebirth = buildMenuButton(column, 3, "Rebirth", "Rebirth", COLORS.orange, "Rebirth"),
	}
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
	ufo: boolean?
)
	local def, a, b = Creatures.find(creatureId), Creatures.find(parentA), Creatures.find(parentB)
	if not def or not a or not b then
		return
	end
	closeMenu()
	local snapshot = ClientState.get()
	local luck = if snapshot then Research.luck(snapshot.research) else 0
	local rare = MutationLogic.deservesShow(creatureId, traitId, parentA, parentB, luck)
	FusionShow.play({
		def = def,
		trait = MutationLogic.traitInfo(traitId),
		ufo = ufo == true,
		quality = quality,
		-- The big number is only for results that are really rare.
		odds = if rare then MutationLogic.showOdds(def.tier, traitId) else nil,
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
	local buttonGui = Ui.screen("MenuButtons", 15)
	menuGui = Ui.screen("Menus", 20)
	popupGui = Ui.screen("MutationResult", 35)
	popupGui.IgnoreGuiInset = true

	local tabs = buildMenuButtons(buttonGui)
	menus.Mutation = Fusion.build(hostOf("Mutation"), tabs.Mutation)
	menus.Creatures = buildCreatures(tabs.Creatures)
	menus.Shop = buildShop()
	menus.Rebirth = Rebirth.build(hostOf("Rebirth"), tabs.Rebirth)
	menus.Planets = buildPlanets()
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
		if openName then
			menus[openName].refresh(snapshot)
		end
	end)

	Net.event("MutationResult").OnClientEvent:Connect(onResult)

	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local menu = prompt:GetAttribute("Menu")
		if menu ~= "Mutation" and menu ~= "Shop" and menu ~= "Planets" then
			return
		end
		local owner = prompt:GetAttribute("OwnerUserId")
		if owner == nil or owner == Players.LocalPlayer.UserId then
			openMenu(menu :: MenuName)
		end
	end)
end

return Menus
