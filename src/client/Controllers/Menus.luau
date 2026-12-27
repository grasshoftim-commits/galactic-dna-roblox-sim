--!strict
-- Mutation, creature and gun shop menus plus the mutation result popup.
-- Everything here is a request or a preview; the server decides.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Research = require(Shared.Research)
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local GunModel = require(Shared.GunModel)
local Hybrids = require(Shared.Hybrids)
local Guns = require(Shared.Guns)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local FusionShow = require(script.Parent.Parent.FusionShow)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot
type MenuName = "Mutation" | "Creatures" | "Shop" | "Planets"
-- The shop has no tab: it only opens at the trader.
type Menu = { frame: Frame, tab: UIStroke?, refresh: (Snapshot) -> (), onClose: (() -> ())? }
type SampleRow = { button: TextButton, stroke: UIStroke, mark: TextLabel }
type OddsRow = { frame: Frame, fill: Frame, percent: TextLabel }
type CreatureRow = {
	frame: Frame,
	details: TextLabel,
	income: TextLabel,
	button: TextButton,
	stage: "Idle" | "Confirm" | "Sent",
	token: number, -- invalidates older reset timers
}

local COLORS = Ui.COLORS
local LEFT = Enum.TextXAlignment.Left
local CENTER = Enum.TextXAlignment.Center
local RIGHT = Enum.TextXAlignment.Right

local REQUEST_TIMEOUT = 2 -- seconds until an unanswered request may be repeated
local CONFIRM_SECONDS = 4
local ODDS_TIERS = 6
local ODDS_ROW = 1 / (ODDS_TIERS + 5.8) -- height: all tiers, ultra, secret and the texts below
local SPIN = TweenInfo.new(14, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1)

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
		menu.tab.Color = Color3.new(1, 1, 1)
		menu.tab.Transparency = 0.65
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
		menu.tab.Color = COLORS.gold
		menu.tab.Transparency = 0
	end
	menu.frame.Visible = true
	Ui.popIn(menu.frame, 0.85)
end

local function refreshIfOpen(name: MenuName)
	local snapshot = ClientState.get()
	if snapshot and openName == name then
		menus[name].refresh(snapshot)
	end
end

-- Panel frame with title and close button; returns the content area below the title.
local function buildPanel(title: string, accent: Color3): (Frame, Frame)
	local frame = Ui.panel({
		Name = title,
		Active = true, -- taps on the panel must not fire the stun gun
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = false,
		Parent = menuGui,
	}, accent)
	Ui.sizeLimit(Vector2.zero, Vector2.new(740, 560)).Parent = frame
	Ui.onOrientation(menuGui, function(portrait)
		frame.Position = UDim2.fromScale(if portrait then 0.5 else 0.46, 0.48)
		frame.Size = if portrait then UDim2.fromScale(0.94, 0.62) else UDim2.fromScale(0.68, 0.92)
	end)

	Ui.label(title, 24, {
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.new(1, -80, 0, 32),
		TextColor3 = accent,
		Parent = frame,
	})
	Ui.button("X", COLORS.red, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 4),
		Size = UDim2.fromOffset(44, 40),
		Parent = frame,
	}, closeMenu)

	local content = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 50),
		Size = UDim2.new(1, -24, 1, -60),
		Parent = frame,
	})
	return frame, content
end

---------------------------------------------------------------------------
-- Mutation

local function buildMutation(tab: UIStroke): Menu
	local frame, content = buildPanel("Mutation", COLORS.cyan)

	local rows: { [string]: SampleRow } = {}
	local selected: { string } = {}
	local pendingUntil = 0
	local animatedUntil: number? = nil
	local progressTween: Tween? = nil

	local countLabel = Ui.label("", 15, {
		Size = UDim2.new(0.5, -8, 0, 20),
		TextColor3 = COLORS.muted,
		Parent = content,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(0.5, -8, 1, -24),
		Parent = content,
	})
	local emptyLabel = Ui.label("Noch keine DNA. Flieg mit der Rakete los und sammle Proben!", 17, {
		Position = UDim2.fromOffset(4, 34),
		Size = UDim2.new(0.5, -20, 0, 70),
		TextColor3 = COLORS.muted,
		Parent = content,
	})

	local side = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 4, 0, 0),
		Size = UDim2.new(0.5, -4, 1, 0),
		Parent = content,
	})
	local pairLabel = Ui.label("", 16, {
		Size = UDim2.new(1, 0, 0, 24),
		TextXAlignment = CENTER,
		Parent = side,
	})
	local oddsBox = Ui.new("Frame", {
		BackgroundColor3 = COLORS.surface,
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -110),
		Parent = side,
	}, { Ui.corner(10), Ui.padding(5) })
	local oddsHint = Ui.label("Wähle zwei Proben, um die Chancen zu sehen.", 16, {
		Size = UDim2.fromScale(1, 1),
		TextColor3 = COLORS.muted,
		TextXAlignment = CENTER,
		Parent = oddsBox,
	})
	local oddsList = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		Parent = oddsBox,
	}, { Ui.new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })

	local function buildOddsRow(order: number, name: string, color: Color3): OddsRow
		local row = Ui.new("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Size = UDim2.fromScale(1, ODDS_ROW),
			Parent = oddsList,
		}, { Ui.sizeLimit(Vector2.zero, Vector2.new(math.huge, 34)) })
		Ui.label(name, 15, {
			Size = UDim2.new(0.4, -4, 1, 0),
			TextColor3 = color,
			Parent = row,
		})
		local track = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = COLORS.background,
			Position = UDim2.fromScale(0.4, 0.5),
			Size = UDim2.fromScale(0.34, 0.4),
			Parent = row,
		}, { Ui.round() })
		local fill = Ui.new("Frame", {
			BackgroundColor3 = color,
			Size = UDim2.fromScale(0, 1),
			Parent = track,
		}, { Ui.round() })
		local percent = Ui.label("", 15, {
			Position = UDim2.fromScale(0.76, 0),
			Size = UDim2.fromScale(0.24, 1),
			TextXAlignment = RIGHT,
			Parent = row,
		})
		return { frame = row, fill = fill, percent = percent }
	end

	local oddsRows: { [number]: OddsRow } = {}
	for tier = 1, ODDS_TIERS do
		oddsRows[tier] =
			buildOddsRow(tier, Creatures.RARITY_NAMES[tier], Creatures.RARITY_COLORS[tier])
	end
	local ultraTier = Hybrids.ULTRA_TIER
	oddsRows[ultraTier] = buildOddsRow(
		ultraTier,
		Creatures.RARITY_NAMES[ultraTier],
		Creatures.RARITY_COLORS[ultraTier]
	)
	buildOddsRow(ultraTier + 1, "???", COLORS.violet).percent.Text = "?"

	-- Extra mutations have the same chance for every pair, but events and the machine change it.
	local function looksText(fusionLevel: number): string
		local event = ClientState.fusionEvent()
		local looks: { string } = {}
		for _, trait in Config.TRAITS do
			local boosted = event ~= nil and event.trait == trait.id
			if trait.look or boosted then
				local color = (trait.color or COLORS.text):ToHex()
				local chance = Ui.percent(MutationLogic.traitChance(trait, fusionLevel, event))
				local text = if boosted
					then `<b>EVENT {trait.name} {chance}</b>`
					else `{trait.name} {chance}`
				table.insert(looks, 1, `<font color="#{color}">{text}</font>`)
			end
		end
		return table.concat(looks, "  ")
	end
	local looksLabel = Ui.label("", 14, {
		LayoutOrder = ultraTier + 2,
		RichText = true,
		Size = UDim2.fromScale(1, ODDS_ROW),
		TextXAlignment = CENTER,
		Parent = oddsList,
	})
	local bodyLabel = Ui.label("", 14, {
		LayoutOrder = ultraTier + 3,
		Size = UDim2.fromScale(1, ODDS_ROW * 1.7),
		TextColor3 = COLORS.gold,
		TextXAlignment = CENTER,
		Parent = oddsList,
	})
	local machineLabel = Ui.label("", 14, {
		LayoutOrder = ultraTier + 4,
		Size = UDim2.fromScale(1, ODDS_ROW),
		TextColor3 = COLORS.cyan,
		TextXAlignment = CENTER,
		Parent = oddsList,
	})

	-- One strip for both the progress bar and the reason why the button is disabled.
	local strip = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		BackgroundColor3 = COLORS.surface,
		Position = UDim2.new(0, 0, 1, -50),
		Size = UDim2.new(1, 0, 0, 26),
		Parent = side,
	}, { Ui.corner(8) })
	local progress = Ui.new("Frame", {
		BackgroundColor3 = COLORS.violet,
		Size = UDim2.fromScale(0, 1),
		Visible = false,
		Parent = strip,
	}, { Ui.corner(8) })
	local reasonLabel = Ui.label("", 15, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = CENTER,
		ZIndex = 2,
		Parent = strip,
	})

	-- Second value: true while waiting is all there is to do.
	local function blocker(snapshot: Snapshot): (string?, boolean)
		local mutatingUntil = snapshot.mutatingUntil
		if mutatingUntil and mutatingUntil > Workspace:GetServerTimeNow() then
			return "Mutation läuft ...", true
		elseif os.clock() < pendingUntil then
			return "Maschine startet ...", true
		elseif snapshot.location ~= "Lab" then
			return "Nur im Labor möglich", false
		elseif #snapshot.creatures >= Balance.penCapacity(snapshot.labLevel) then
			return "Dein Gehege ist voll", false
		elseif #selected < 2 then
			return "Wähle zwei Proben aus", false
		end
		return nil, false
	end

	local mutateButton = Ui.button("MUTIEREN", COLORS.violet, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 46),
		Parent = side,
	}, function()
		local snapshot = ClientState.get()
		if not snapshot or blocker(snapshot) then
			return
		end
		pendingUntil = os.clock() + REQUEST_TIMEOUT
		Net.event("Mutate"):FireServer(selected[1], selected[2])
		refreshIfOpen("Mutation")
		task.delay(REQUEST_TIMEOUT + 0.05, refreshIfOpen, "Mutation")
	end)

	local function toggle(uid: string)
		local index = table.find(selected, uid)
		if index then
			table.remove(selected, index)
		else
			if #selected >= 2 then
				table.remove(selected, 1)
			end
			table.insert(selected, uid)
		end
		refreshIfOpen("Mutation")
	end

	local function buildSampleRow(sample: Types.DnaSample): SampleRow
		local def = Creatures.get(sample.creatureId)
		local color = Creatures.RARITY_COLORS[def.tier]
		local button = Ui.button("", COLORS.surface, {
			Size = UDim2.new(1, 0, 0, 46),
			Parent = list,
		}, function()
			toggle(sample.uid)
		end)
		local stroke = button:FindFirstChildOfClass("UIStroke") :: UIStroke
		Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = color,
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(8, 30),
			Parent = button,
		}, { Ui.round() })
		Ui.label(def.name, 17, {
			Position = UDim2.fromOffset(24, 4),
			Size = UDim2.new(1, -58, 0, 21),
			TextXAlignment = LEFT,
			Parent = button,
		})
		Ui.label(Creatures.RARITY_NAMES[def.tier], 13, {
			Position = UDim2.fromOffset(24, 25),
			Size = UDim2.new(1, -58, 0, 16),
			TextColor3 = color,
			Parent = button,
		})
		local mark = Ui.label("", 16, {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = COLORS.cyan,
			BackgroundTransparency = 0,
			Position = UDim2.new(1, -6, 0.5, 0),
			Size = UDim2.fromOffset(24, 24),
			TextColor3 = COLORS.dark,
			TextXAlignment = CENTER,
			Visible = false,
			Parent = button,
		})
		Ui.round().Parent = mark
		return { button = button, stroke = stroke, mark = mark }
	end

	local function showProgress(mutatingUntil: number?)
		local remaining = if mutatingUntil then mutatingUntil - Workspace:GetServerTimeNow() else 0
		if remaining <= 0 then
			if progressTween then
				progressTween:Cancel()
				progressTween = nil
			end
			animatedUntil = nil
			progress.Visible = false
			strip.BackgroundTransparency = 1
			return
		end
		if animatedUntil == mutatingUntil then
			return
		end
		animatedUntil = mutatingUntil
		pendingUntil = 0
		if progressTween then
			progressTween:Cancel()
		end
		local done = math.clamp(1 - remaining / Config.MUTATION_SECONDS, 0, 1)
		progress.Size = UDim2.fromScale(done, 1)
		progress.Visible = true
		strip.BackgroundTransparency = 0
		local tween = TweenService:Create(
			progress,
			TweenInfo.new(remaining, Enum.EasingStyle.Linear),
			{ Size = UDim2.fromScale(1, 1) }
		)
		progressTween = tween
		tween:Play()
		task.delay(remaining + 0.05, refreshIfOpen, "Mutation")
	end

	local function refresh(snapshot: Snapshot)
		local present: { [string]: Types.DnaSample } = {}
		for index, sample in snapshot.dna do
			present[sample.uid] = sample
			local row = rows[sample.uid]
			if not row then
				row = buildSampleRow(sample)
				rows[sample.uid] = row
			end
			row.button.LayoutOrder = index
		end
		for uid, row in rows do
			if not present[uid] then
				row.button:Destroy()
				rows[uid] = nil
			end
		end
		for index = #selected, 1, -1 do
			if not present[selected[index]] then
				table.remove(selected, index)
			end
		end

		for uid, row in rows do
			local slot = table.find(selected, uid)
			row.mark.Visible = slot ~= nil
			row.mark.Text = if slot then tostring(slot) else ""
			row.stroke.Color = if slot then COLORS.cyan else Color3.new(1, 1, 1)
			row.stroke.Transparency = if slot then 0 else 0.75
			row.button.BackgroundColor3 = if slot then COLORS.raised else COLORS.surface
		end

		countLabel.Text = `DNA-Proben: {#snapshot.dna}/{Research.capacity(snapshot.research)}`
		emptyLabel.Visible = #snapshot.dna == 0

		local names: { string } = {}
		for _, uid in selected do
			table.insert(names, Creatures.get(present[uid].creatureId).name)
		end
		local ready = #selected == 2
		pairLabel.Text = `{names[1] or "Probe 1"} + {names[2] or "Probe 2"}`

		oddsHint.Visible = not ready
		oddsList.Visible = ready
		if ready then
			local a = Creatures.get(present[selected[1]].creatureId)
			local b = Creatures.get(present[selected[2]].creatureId)
			local luck = Research.luck(snapshot.research)
			looksLabel.Text = looksText(snapshot.fusionLevel)
			local worst, best = MutationLogic.qualityRange(snapshot.fusionLevel)
			machineLabel.Text = `Maschine Stufe {snapshot.fusionLevel}: Qualität {math.round(
				worst * 100
			)} bis {Ui.percent(best)}{if luck > 0 then `, Glück +{Ui.percent(luck)}` else ""}`
			local odds = MutationLogic.odds(a.tier, b.tier, luck)
			local better = if a.tier > b.tier then a else b
			bodyLabel.Text = if a.tier == b.tier
				then "Der Zufall wählt die Körperteile."
				else `Der Zufall wählt die Körperteile. Kommt der Körper vom {better.name}: x{Ui.income(
					Config.MUTATION_BODY_BONUS
				)} Geld!`
			for tier, row in oddsRows do
				local chance = odds[tier] or 0
				row.frame.Visible = chance > 0
				row.fill.Size = UDim2.fromScale(chance, 1)
				row.percent.Text = Ui.percent(chance)
			end
		end

		showProgress(snapshot.mutatingUntil)
		local reason, waiting = blocker(snapshot)
		reasonLabel.Text = reason or "Bereit!"
		reasonLabel.TextColor3 = if waiting
			then COLORS.text
			elseif reason then COLORS.gold
			else COLORS.green
		Ui.setButton(mutateButton, reason == nil, "MUTIEREN", COLORS.violet)
	end

	return { frame = frame, tab = tab, refresh = refresh }
end

---------------------------------------------------------------------------
-- Creatures

local function buildCreatures(tab: UIStroke): Menu
	local frame, content = buildPanel("Kreaturen", COLORS.green)
	local rows: { [string]: CreatureRow } = {}

	local countLabel = Ui.label("", 15, {
		Size = UDim2.new(1, 0, 0, 20),
		TextColor3 = COLORS.muted,
		Parent = content,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 1, -24),
		Parent = content,
	})
	local emptyLabel = Ui.label("Dein Gehege ist leer. Mutiere zwei DNA-Proben!", 18, {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 50),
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
		local rowFrame = Ui.new("Frame", {
			BackgroundColor3 = COLORS.surface,
			Size = UDim2.new(1, 0, 0, 62),
			Parent = list,
		}, { Ui.corner(10), Ui.stroke(color, 1.5, 0.4) })
		Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = color,
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(8, 44),
			Parent = rowFrame,
		}, { Ui.round() })
		Ui.label(def.name, 18, {
			Position = UDim2.fromOffset(26, 5),
			Size = UDim2.new(0.62, -30, 0, 22),
			Parent = rowFrame,
		})
		local details = Ui.label("", 14, {
			Position = UDim2.fromOffset(26, 27),
			Size = UDim2.new(0.62, -30, 0, 15),
			TextColor3 = color,
			Parent = rowFrame,
		})
		local income = Ui.label("", 14, {
			Position = UDim2.fromOffset(26, 42),
			Size = UDim2.new(0.62, -30, 0, 15),
			TextColor3 = COLORS.gold,
			Parent = rowFrame,
		})

		local row: CreatureRow
		local button = Ui.button("", COLORS.raised, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0.38, -12, 0, 46),
			Parent = rowFrame,
		}, function()
			if row.stage == "Idle" then
				setStage(row, "Confirm")
			elseif row.stage == "Confirm" then
				setStage(row, "Sent")
				Net.event("ReleaseCreature"):FireServer(creature.uid)
			end
		end)
		Ui.sizeLimit(Vector2.zero, Vector2.new(190, 46)).Parent = button
		row = {
			frame = rowFrame,
			details = details,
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
			local trait = MutationLogic.traitInfo(creature.trait)
			local details =
				`{Creatures.RARITY_NAMES[def.tier]} | Qualität {Ui.percent(creature.quality)}`
			if trait then
				details ..= ` | {trait.name}`
			end
			row.frame.LayoutOrder = order
			row.details.Text = details
			row.income.Text = `+{Ui.income(creature.income)} pro Sekunde`
		end
		for uid, row in rows do
			if not present[uid] then
				row.frame:Destroy()
				rows[uid] = nil
			end
		end
		countLabel.Text =
			`Im Gehege: {#snapshot.creatures}/{Balance.penCapacity(snapshot.labLevel)}`
		emptyLabel.Visible = #snapshot.creatures == 0
	end

	local function onClose()
		for _, row in rows do
			if row.stage == "Confirm" then
				setStage(row, "Idle")
			end
		end
	end

	return { frame = frame, tab = tab, refresh = refresh, onClose = onClose }
end

---------------------------------------------------------------------------
-- Gun shop

local function gunPicture(gun: Types.GunDef, parent: Instance)
	local viewport = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(170, 175, 200),
		BackgroundColor3 = COLORS.background,
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1, 0.4),
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(0.26, 0, 1, -16),
		Parent = parent,
	}, { Ui.corner(8), Ui.stroke(gun.glow, 1.5, 0.3) })
	local model = GunModel.build(gun)
	GunModel.anchor(model)
	model.Parent = viewport

	-- Seen from the side, slightly from the front and above.
	local middle = Vector3.new(0, 0.55, (0.05 - gun.length) / 2)
	local distance = (gun.length + 2.4) / 1.2
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(middle + Vector3.new(0.9, 0.3, -0.35).Unit * distance, middle)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end

local function buildShop(): Menu
	local frame, content = buildPanel("Waffenhändler", COLORS.gold)
	local moneyLabel = Ui.label("", 16, {
		Size = UDim2.new(1, 0, 0, 20),
		TextColor3 = COLORS.gold,
		Parent = content,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 1, -26),
		Parent = content,
	})

	local buttons: { [string]: TextButton } = {}
	local pendingUntil = 0
	local shownGun: string? = nil
	for order, gun in Guns.LIST do
		local row = Ui.new("Frame", {
			BackgroundColor3 = COLORS.surface,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 84),
			Parent = list,
		}, { Ui.corner(10), Ui.stroke(gun.glow, 1.5, 0.5) })
		gunPicture(gun, row)
		local function line(text: string, y: number, height: number, size: number, color: Color3)
			Ui.label(text, size, {
				Position = UDim2.new(0.26, 20, 0, y),
				Size = UDim2.new(0.44, -20, 0, height),
				TextColor3 = color,
				Parent = row,
			})
		end
		line(gun.name, 7, 23, 19, gun.glow)
		line(`Betäubung +{Ui.percent(gun.power - 1)}`, 31, 15, 14, COLORS.text)
		line(`Reichweite {gun.range}`, 46, 15, 14, COLORS.muted)
		line(`Lädt in {Ui.income(gun.cooldown)} s nach`, 61, 15, 14, COLORS.muted)

		buttons[gun.id] = Ui.button("", COLORS.green, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.new(0.3, -12, 0, 50),
			Parent = row,
		}, function()
			-- One request per answer, so a double tap cannot buy twice.
			if os.clock() >= pendingUntil then
				pendingUntil = os.clock() + REQUEST_TIMEOUT
				Net.event("SelectGun"):FireServer(gun.id)
			end
		end)
	end

	local function refresh(snapshot: Snapshot)
		if snapshot.gun ~= shownGun then
			shownGun = snapshot.gun
			pendingUntil = 0
		end
		moneyLabel.Text = `Dein Geld: {Ui.money(snapshot.money)} $`
		for _, gun in Guns.LIST do
			local button = buttons[gun.id]
			if gun.id == snapshot.gun then
				Ui.setButton(button, false, "Ausgerüstet", COLORS.green)
			elseif table.find(snapshot.guns, gun.id) then
				Ui.setButton(button, true, "Ausrüsten", COLORS.cyan:Lerp(COLORS.dark, 0.4))
			else
				local enough = snapshot.money >= gun.cost
				Ui.setButton(button, enough, `Kaufen: {Ui.money(gun.cost)} $`, COLORS.green)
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
	local frame, content = buildPanel("Wohin fliegst du?", COLORS.cyan)
	local list = Ui.list({
		Size = UDim2.fromScale(1, 1),
		Parent = content,
	})
	local buttons: { [string]: TextButton } = {}
	local pendingUntil = 0
	for order, planet in Planets.LIST do
		local row = Ui.new("Frame", {
			BackgroundColor3 = COLORS.surface,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 136),
			Parent = list,
		}, { Ui.corner(10), Ui.stroke(planet.accent, 2, 0.3) })
		planetPicture(planet, row)
		local function line(text: string, y: number, height: number, size: number, color: Color3)
			Ui.label(text, size, {
				Position = UDim2.new(0.28, 22, 0, y),
				Size = UDim2.new(0.72, -30, 0, height),
				TextColor3 = color,
				Parent = row,
			})
		end
		line(planet.name, 10, 26, 22, planet.accent)
		line(planet.description, 38, 18, 15, COLORS.text)
		line(planet.danger, 57, 18, 15, COLORS.muted)
		buttons[planet.id] = Ui.button("Start!", COLORS.green, {
			Name = planet.id,
			Position = UDim2.new(0.28, 22, 0, 82),
			Size = UDim2.new(0.72, -34, 0, 44),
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
			Ui.setButton(buttons[planet.id], open, text, COLORS.green)
		end
	end

	return { frame = frame, refresh = refresh }
end

---------------------------------------------------------------------------
-- Menu buttons

local function dot(x: number, y: number, size: number, color: Color3): Frame
	return Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(size, size),
	}, { Ui.round() })
end

-- Returns the outline, which lights up while the menu is open.
local function buildMenuButton(
	column: Frame,
	order: number,
	text: string,
	name: MenuName,
	icon: { Instance }
): UIStroke
	local button = Ui.button("", COLORS.raised, {
		Name = text,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0.5, -4),
		Parent = column,
	}, function()
		if openName == name then
			closeMenu()
		else
			openMenu(name)
		end
	end)
	Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		Parent = button,
	}, icon)
	Ui.label(text, 18, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 38, 0.5, 0),
		Size = UDim2.new(1, -44, 0.6, 0),
		Parent = button,
	})
	return button:FindFirstChildOfClass("UIStroke") :: UIStroke
end

local function buildMenuButtons(gui: ScreenGui): { [MenuName]: UIStroke }
	-- Right edge: below the player list on PC, above the jump button on phones.
	local column = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -10, 0.4, 0),
		Size = UDim2.fromScale(0.16, 0.3),
		Parent = gui,
	}, {
		Ui.sizeLimit(Vector2.new(112, 84), Vector2.new(170, 132)),
		Ui.new("UIListLayout", {
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	return {
		Mutation = buildMenuButton(column, 1, "Mutation", "Mutation", {
			dot(0.35, 0.35, 0.65, COLORS.cyan),
			dot(0.65, 0.65, 0.65, COLORS.violet),
		}),
		Creatures = buildMenuButton(column, 2, "Kreaturen", "Creatures", {
			dot(0.5, 0.5, 1, COLORS.green),
			dot(0.32, 0.42, 0.2, COLORS.dark),
			dot(0.68, 0.42, 0.2, COLORS.dark),
		}),
	}
end

---------------------------------------------------------------------------
-- Mutation result popup

local closeResult: (() -> ())? = nil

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

-- Picture of the new creature, seen from the front and slightly from the side.
local function creaturePicture(def: Types.CreatureDef, trait: Types.Trait?, card: Instance)
	local viewport = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(175, 175, 195),
		BackgroundTransparency = 1,
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(0.5, -1, 1),
		Position = UDim2.fromScale(0.1, 0.12),
		Size = UDim2.fromScale(0.8, 0.44),
		Parent = card,
	})
	local model = CreatureModel.build(def, 1, trait)
	model.Parent = viewport
	local middle, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	local from = middle.Position + Vector3.new(-0.6, 0.3, -1).Unit * size.Magnitude * 1.02
	camera.CFrame = CFrame.lookAt(from, middle.Position)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end

local function showResult(creatureId: string, quality: number, traitId: string)
	local def = Creatures.find(creatureId)
	if not def then
		return
	end
	if closeResult then
		closeResult()
	end

	local trait = MutationLogic.traitInfo(traitId)
	local color = Creatures.RARITY_COLORS[def.tier]
	local traitColor = if trait then trait.color or COLORS.gold else color
	-- 1 (Common, plain) up to 7 and more.
	local spectacle = def.tier + (if trait then 2 else 0)

	local root = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = popupGui,
	})
	local spin: Tween? = nil

	if spectacle >= 3 then
		local flash = Ui.new("Frame", {
			BackgroundColor3 = color,
			BackgroundTransparency = 0.35,
			Size = UDim2.fromScale(1, 1),
			Parent = root,
		})
		TweenService:Create(flash, TweenInfo.new(0.7), { BackgroundTransparency = 1 }):Play()

		local rays = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.3, 1.3),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Parent = root,
		})
		local rayCount = 2 + spectacle
		for index = 1, rayCount do
			Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = if index % 2 == 0 then traitColor else color,
				BackgroundTransparency = 0.7,
				Position = UDim2.fromScale(0.5, 0.5),
				Rotation = (index - 1) * 180 / rayCount,
				Size = UDim2.fromScale(0.05, 1),
				Parent = rays,
			}, {
				Ui.new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			})
		end
		local tween = TweenService:Create(rays, SPIN, { Rotation = 360 })
		tween:Play()
		spin = tween
	end

	burstConfetti(root, math.min(spectacle * 8, 64), { color, traitColor, COLORS.text })

	local card = Ui.button("", COLORS.background, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.84),
		ZIndex = 2,
		Parent = root,
	})
	Ui.sizeLimit(Vector2.zero, Vector2.new(440, 480)).Parent = card
	local stroke = card:FindFirstChildOfClass("UIStroke") :: UIStroke
	stroke.Color = traitColor
	stroke.Transparency = 0
	stroke.Thickness = math.min(2 + spectacle * 0.5, 6)

	local function line(text: string, y: number, height: number, maxSize: number, lineColor: Color3)
		Ui.label(text, maxSize, {
			Position = UDim2.fromScale(0.05, y),
			Size = UDim2.fromScale(0.9, height),
			TextColor3 = lineColor,
			TextXAlignment = CENTER,
			Parent = card,
		})
	end
	local income = Balance.income(creatureId, quality, traitId)
	creaturePicture(def, trait, card)
	local title = if def.ultra
		then "ULTRA-PET!!!"
		elseif trait and trait.look then `{trait.name:upper()}-MUTATION!`
		elseif def.tier >= 5 then "UNGLAUBLICH!"
		else "Neues Mutanten-Pet!"
	local titleColor = if def.ultra
		then color
		elseif trait and trait.look then traitColor
		else COLORS.text
	line(title, 0.03, 0.08, if titleColor == COLORS.text then 24 else 34, titleColor)
	line(def.name, 0.56, 0.11, 40, color)
	local odds = MutationLogic.showOdds(def.tier, traitId)
	line(`{Creatures.RARITY_NAMES[def.tier]}  |  1 in {Ui.dots(odds)}`, 0.66, 0.055, 20, color)
	line(
		if trait
			then `Mutation: {trait.name} (x{Ui.income(trait.multiplier)})`
			else "Keine Extra-Mutation",
		0.72,
		0.055,
		20,
		if trait then traitColor else COLORS.muted
	)
	if def.strongBody then
		local bonus = Ui.income(Config.MUTATION_BODY_BONUS)
		line(`Körper vom besseren Tier (x{bonus})`, 0.78, 0.055, 18, COLORS.green)
	end
	line(
		`Qualität {Ui.percent(quality)} | +{Ui.income(income)} pro Sekunde`,
		0.845,
		0.06,
		18,
		COLORS.gold
	)
	line("Zum Schließen tippen", 0.92, 0.05, 14, COLORS.muted)
	Ui.popIn(card, 0.3)

	local function close()
		if closeResult ~= close then
			return
		end
		closeResult = nil
		if spin then
			spin:Cancel()
		end
		root:Destroy()
	end
	closeResult = close
	card.Activated:Connect(close)
	task.delay(4 + spectacle * 0.5, close)
end

-- First the show, then the card with all details.
local function onResult(
	creatureId: string,
	quality: number,
	traitId: string,
	parentA: string,
	parentB: string
)
	local def, a, b = Creatures.find(creatureId), Creatures.find(parentA), Creatures.find(parentB)
	if not def or not a or not b then
		return
	end
	closeMenu()
	if closeResult then
		closeResult()
	end
	local snapshot = ClientState.get()
	FusionShow.play({
		def = def,
		trait = MutationLogic.traitInfo(traitId),
		odds = MutationLogic.showOdds(def.tier, traitId),
		parents = { a, b },
		-- The camera must not leave a flight, the treadmill or the computer.
		quick = not snapshot
			or snapshot.location ~= "Lab"
			or snapshot.trainingSince ~= nil
			or snapshot.atComputer,
	}, function()
		showResult(creatureId, quality, traitId)
	end)
end

---------------------------------------------------------------------------

function Menus.init()
	FusionShow.init()
	local buttonGui = Ui.screen("MenuButtons", 15)
	menuGui = Ui.screen("Menus", 20)
	popupGui = Ui.screen("MutationResult", 35)
	popupGui.IgnoreGuiInset = true

	local tabs = buildMenuButtons(buttonGui)
	menus.Mutation = buildMutation(tabs.Mutation)
	menus.Creatures = buildCreatures(tabs.Creatures)
	menus.Shop = buildShop()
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
