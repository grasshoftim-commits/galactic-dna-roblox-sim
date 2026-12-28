--!strict
-- The fusion menu: DNA samples on the left, the gene splicer in the middle, everything that can come
-- out of it on the right. Upright phones show the samples until both capsules are full.
-- Only requests and previews; the server decides.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Outcomes = require(script.Parent.Outcomes)
local Panel = require(script.Parent.Panel)
local Picture = require(script.Parent.Picture)
local Research = require(Shared.Research)
local Splicer = require(script.Parent.Splicer)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot
type SampleCard = {
	button: TextButton,
	color: Color3,
	picture: Picture.Picture,
	def: Types.CreatureDef,
	mark: TextLabel,
}

local COLORS = Ui.COLORS
local CENTER = Enum.TextXAlignment.Center
local REQUEST_TIMEOUT = 2 -- seconds until an unanswered request may be repeated
local BOTTOM = 92 -- height of the button and the line above it
local BADGES = 106
local GAP = 6

local Fusion = {}

local function area(parent: Instance): Frame
	return Ui.new("Frame", { BackgroundTransparency = 1, Parent = parent })
end

local function buildSample(
	list: ScrollingFrame,
	sample: Types.DnaSample,
	onTap: () -> ()
): SampleCard
	local def = Creatures.get(sample.creatureId)
	local color = Creatures.RARITY_COLORS[def.tier]
	local button = Ui.button("", COLORS.surface, { Parent = list }, onTap)
	-- The button has a padding of 5 and 3 pixels.
	local stage = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 0.35,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(62, 62),
		Parent = button,
	}, { Ui.corner(9) })
	local picture = Picture.create({ Size = UDim2.fromScale(1, 1), Parent = stage })
	local room = if sample.ufo then -104 else -72
	Ui.label(def.name, 22, {
		Position = UDim2.new(0, 70, 0.5, -29),
		Size = UDim2.new(1, room, 0, 32),
		Parent = button,
	})
	Ui.label(Creatures.RARITY_NAMES[def.tier], 18, {
		Position = UDim2.new(0, 70, 0.5, 4),
		Size = UDim2.new(1, room, 0, 22),
		TextColor3 = color:Lerp(COLORS.text, 0.35),
		Parent = button,
	})
	if sample.ufo then
		local badge = Ui.label("🛸", 26, {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = COLORS.dark,
			BackgroundTransparency = 0.2,
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(32, 32),
			TextXAlignment = CENTER,
			Parent = button,
		})
		Ui.round().Parent = badge
		Ui.stroke(Config.UFO_COLOR, 1.5).Parent = badge
	end
	local mark = Ui.label("", 20, {
		BackgroundColor3 = COLORS.cyan,
		BackgroundTransparency = 0,
		Position = UDim2.fromOffset(-3, -3),
		Size = UDim2.fromOffset(28, 28),
		TextColor3 = COLORS.dark,
		TextXAlignment = CENTER,
		Visible = false,
		ZIndex = 3,
		Parent = stage,
	})
	Ui.round().Parent = mark
	return { button = button, color = color, picture = picture, def = def, mark = mark }
end

function Fusion.build(host: Panel.Host, tab: Panel.Tab): Panel.Menu
	local frame, content = Panel.build(host, "Kreaturen mixen", COLORS.pink, true, "Dna")

	local cards: { [string]: SampleCard } = {}
	local selected: { string } = {}
	local pendingUntil = 0
	local animatedUntil: number? = nil
	local progressTween: Tween? = nil
	local portrait = false

	-- Samples
	local samples = area(content)
	local countLabel = Ui.label("", 20, {
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -12, 0, 26),
		TextColor3 = COLORS.muted,
		Parent = samples,
	})
	local list = Ui.list({
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		Parent = samples,
	})
	local listLayout = list:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	listLayout.Padding = UDim.new(0, 12)
	local emptyLabel = Ui.label("Noch keine DNA. Flieg mit der Rakete los und sammle DNA!", 22, {
		Position = UDim2.fromOffset(8, 32),
		Size = UDim2.new(1, -16, 0, 84),
		TextColor3 = COLORS.muted,
		TextXAlignment = CENTER,
		Parent = samples,
	})

	-- Machine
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
		host.refresh()
	end
	local machine = area(content)
	local splicer = Splicer.build(machine, function(index)
		-- A tap on a full capsule empties it.
		if selected[index] then
			toggle(selected[index])
		end
	end)
	local facts = area(content)
	local factsLayout: UIListLayout = Ui.new("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = facts,
	})
	local function fact(order: number, color: Color3): TextLabel
		local label = Ui.label("", 18, {
			BackgroundColor3 = color:Lerp(COLORS.dark, 0.8),
			BackgroundTransparency = 0,
			LayoutOrder = order,
			TextColor3 = color:Lerp(COLORS.text, 0.25),
			TextXAlignment = CENTER,
			Parent = facts,
		})
		Ui.corner(7).Parent = label
		Ui.new("UIPadding", {
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			Parent = label,
		})
		return label
	end
	local levelFact = fact(1, COLORS.cyan)
	local qualityFact = fact(2, COLORS.gold)
	local luckFact = fact(3, COLORS.green)

	-- Results
	local badges = Outcomes.badges({ Parent = content })
	local outcomes = Outcomes.build({ Visible = false, Parent = content })
	local hint =
		Ui.label("Steck zwei DNA in die Kapseln. Dann siehst du, was entstehen kann!", 24, {
			TextColor3 = COLORS.muted,
			TextXAlignment = CENTER,
			Parent = content,
		})

	-- One strip for both the progress bar and the reason why the button is disabled.
	local bottom = area(content)
	local strip = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(4, 0),
		Size = UDim2.new(1, -8, 0, 27),
		Parent = bottom,
	}, { Ui.corner(8) })
	local progress = Ui.new("Frame", {
		BackgroundColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(0, 1),
		Visible = false,
		Parent = strip,
	}, {
		Ui.corner(8),
		Ui.new("UIGradient", { Color = ColorSequence.new(COLORS.violet, COLORS.blue) }),
	})
	local reasonLabel = Ui.label("", 20, {
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = CENTER,
		ZIndex = 2,
		Parent = strip,
	})

	-- Second value: true while waiting is all there is to do.
	local function blocker(snapshot: Snapshot): (string?, boolean)
		local mutatingUntil = snapshot.mutatingUntil
		if mutatingUntil and mutatingUntil > Workspace:GetServerTimeNow() then
			return "Es blubbert ...", true
		elseif os.clock() < pendingUntil then
			return "Maschine startet ...", true
		elseif snapshot.location ~= "Lab" then
			return "Nur im Labor möglich", false
		elseif #snapshot.creatures >= Balance.penCapacity(snapshot.labLevel) then
			return "Dein Gehege ist voll", false
		elseif #selected < 2 then
			return "Tippe zwei DNA an!", false
		end
		return nil, false
	end

	local mutateButton = Ui.button("🧬 MIXEN!", COLORS.violet, {
		Position = UDim2.fromOffset(5, 32),
		Size = UDim2.new(1, -10, 0, 55),
		Parent = bottom,
	}, function()
		local snapshot = ClientState.get()
		if not snapshot or blocker(snapshot) then
			return
		end
		pendingUntil = os.clock() + REQUEST_TIMEOUT
		Net.event("Mutate"):FireServer(selected[1], selected[2])
		host.refresh()
		task.delay(REQUEST_TIMEOUT + 0.05, host.refresh)
	end)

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
		task.delay(remaining + 0.05, host.refresh)
	end

	-- Upright there is only room for the samples or the results.
	local function showAreas()
		local ready = #selected == 2
		samples.Visible = not (portrait and ready)
		outcomes.list.Visible = ready
		hint.Visible = not ready and not portrait
	end

	local function place(target: GuiObject, position: UDim2, size: UDim2)
		target.Position, target.Size = position, size
	end
	local function sizeCard(card: SampleCard)
		card.button.Size = if portrait then UDim2.new(0.5, -7, 0, 72) else UDim2.new(1, 0, 0, 72)
	end
	Ui.onOrientation(host.gui, function(upright)
		portrait = upright
		listLayout.FillDirection = if upright
			then Enum.FillDirection.Horizontal
			else Enum.FillDirection.Vertical
		listLayout.Wraps = upright
		for _, card in cards do
			sizeCard(card)
		end
		factsLayout.FillDirection = listLayout.FillDirection
		for _, label in { levelFact, qualityFact, luckFact } do
			label.Size = if upright then UDim2.new(1 / 3, -4, 1, 0) else UDim2.new(1, -8, 1 / 3, -3)
		end
		if upright then
			local top = 0.22 -- share of the splicer
			local under = BOTTOM + 26 + GAP
			local rest = UDim2.new(1, 0, 1 - top, -BADGES - under - GAP)
			place(machine, UDim2.fromOffset(2, 0), UDim2.new(1, -4, top, 0))
			place(badges.root, UDim2.new(0, 0, top, GAP), UDim2.new(1, 0, 0, BADGES))
			place(samples, UDim2.new(0, 0, top, BADGES + GAP), rest)
			place(outcomes.list, samples.Position, rest)
			place(facts, UDim2.new(0, 0, 1, -BOTTOM - 28), UDim2.new(1, 0, 0, 24))
			place(bottom, UDim2.new(0, 0, 1, -BOTTOM), UDim2.new(1, 0, 0, BOTTOM))
		else
			local rest = UDim2.new(0.36, -GAP, 1, -BADGES)
			place(samples, UDim2.new(), UDim2.new(0.3, -GAP, 1, 0))
			place(machine, UDim2.fromScale(0.3, 0), UDim2.new(0.34, 0, 1, -BOTTOM - 94))
			place(facts, UDim2.new(0.3, 0, 1, -BOTTOM - 90), UDim2.new(0.34, 0, 0, 86))
			place(bottom, UDim2.new(0.3, 0, 1, -BOTTOM), UDim2.new(0.34, 0, 0, BOTTOM))
			place(badges.root, UDim2.new(0.64, GAP, 0, 0), UDim2.new(0.36, -GAP, 0, BADGES))
			place(outcomes.list, UDim2.new(0.64, GAP, 0, BADGES), rest)
			place(hint, UDim2.new(0.64, GAP + 10, 0, BADGES), rest - UDim2.fromOffset(20, 0))
		end
		showAreas()
	end)

	local function refresh(snapshot: Snapshot)
		local present: { [string]: Types.DnaSample } = {}
		for index, sample in snapshot.dna do
			present[sample.uid] = sample
			local card = cards[sample.uid]
			if not card then
				card = buildSample(list, sample, function()
					toggle(sample.uid)
				end)
				cards[sample.uid] = card
				sizeCard(card)
			end
			card.button.LayoutOrder = index
			Picture.show(card.picture, card.def)
		end
		for uid, card in cards do
			if not present[uid] then
				Picture.show(card.picture, nil)
				card.button:Destroy()
				cards[uid] = nil
			end
		end
		for index = #selected, 1, -1 do
			if not present[selected[index]] then
				table.remove(selected, index)
			end
		end

		for uid, card in cards do
			local slot = table.find(selected, uid)
			card.mark.Visible = slot ~= nil
			card.mark.Text = if slot then tostring(slot) else ""
			card.button.BackgroundColor3 = card.color:Lerp(COLORS.dark, if slot then 0.35 else 0.75)
			Ui.setAccent(
				card.button,
				if slot then COLORS.cyan else card.color:Lerp(COLORS.dark, 0.45)
			)
		end
		countLabel.Text = `🧪 DNA: {#snapshot.dna}/{Research.capacity(snapshot.research)}`
		emptyLabel.Visible = #snapshot.dna == 0

		local ufoParents = 0
		local parents: { Types.CreatureDef } = {}
		for index = 1, 2 do
			local sample = if selected[index] then present[selected[index]] else nil
			local def = if sample then Creatures.get(sample.creatureId) else nil
			local ufo = sample ~= nil and sample.ufo == true
			splicer.set(index, def, ufo)
			if def then
				table.insert(parents, def)
			end
			if ufo then
				ufoParents += 1
			end
		end

		local luck = Research.luck(snapshot.research)
		local worst, best = MutationLogic.qualityRange(snapshot.fusionLevel)
		levelFact.Text = `⚙️ Maschine Stufe {snapshot.fusionLevel}`
		qualityFact.Text = `💎 Qualität {math.round(worst * 100)} bis {Ui.percent(best)}`
		luckFact.Text = `🍀 Glück +{Ui.percent(luck)}`
		badges.update(Research.traitBonus(snapshot.research), ufoParents, #parents == 2)
		if #parents == 2 then
			outcomes.show(parents[1], parents[2], luck)
		else
			outcomes.free()
		end
		showAreas()

		showProgress(snapshot.mutatingUntil)
		local reason, waiting = blocker(snapshot)
		reasonLabel.Text = reason or "Bereit!"
		reasonLabel.TextColor3 = if waiting
			then COLORS.text
			elseif reason then COLORS.gold
			else COLORS.green
		Ui.setButton(mutateButton, reason == nil, "🧬 MIXEN!", COLORS.violet)
		if reason == nil then
			Ui.leds(mutateButton, COLORS.violet)
		else
			Ui.clearLeds(mutateButton)
		end
	end

	local animation: RBXScriptConnection? = nil
	return {
		frame = frame,
		tab = tab,
		refresh = refresh,
		onOpen = function()
			animation = RunService.PreRender:Connect(function()
				splicer.step(animatedUntil ~= nil)
			end)
		end,
		onClose = function()
			if animation then
				animation:Disconnect()
				animation = nil
			end
			-- Nothing of it stays in memory while the menu is closed.
			splicer.free()
			outcomes.free()
			for _, card in cards do
				Picture.show(card.picture, nil)
			end
		end,
	}
end

return Fusion
