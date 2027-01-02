--!strict
-- The rebirth menu: the current title, a portal and the next title, the ladder of the steps around it,
-- what stays and what goes, and the price.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Panel = require(script.Parent.Panel)
local Titles = require(Shared.Titles)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot
type TitleCard = {
	card: Frame,
	show: (title: Titles.Title, caption: string, factor: string) -> (),
}
type Step = {
	node: Frame,
	fill: UIGradient,
	icon: TextLabel,
	name: TextLabel,
	bar: Frame, -- from the step before it
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local CONFIRM_SECONDS = 4
local STEPS = #Config.REBIRTH_COSTS
local SHOWN = 8 -- steps on the ladder at the same time
local BEHIND = 2 -- finished ones among them
local SPARKS = 14
local NAME_WIDTH = 84 -- pixels a step needs to show its name

local KEPT = {
	"🐾 Kreaturen",
	"🧬 Computer-Baum",
	"👑 Titel",
	"💰 Geld-Bonus",
	"🔫 Waffen-Auswahl",
	"📖 Index",
}
local LOST = {
	"💵 Geld",
	"⚡ Tempo",
	"🧪 DNA",
	"🔫 Waffen",
	"🚀 Rakete",
	"🏃 Laufband",
	"🏠 Labor",
	"⚙️ Maschine",
}

local Rebirth = {}

local function sequence(colors: { Color3 }): ColorSequence
	local points: { ColorSequenceKeypoint } = {}
	for index, color in colors do
		points[index] = ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color)
	end
	return ColorSequence.new(points)
end

local function area(parent: Instance): Frame
	return Ui.new("Frame", { BackgroundTransparency = 1, Parent = parent })
end

---------------------------------------------------------------------------
-- Portal

-- Rings of energy with sparks around them; the returned functions colour and move it.
local function buildPortal(parent: Frame): (({ Color3 }) -> (), (clock: number) -> ())
	local portal = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.15, 1.15),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		Parent = parent,
	})
	local haze = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.72,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.8),
		Parent = portal,
	}, { Ui.round() })
	local hazeFill: UIGradient = Ui.new("UIGradient", { Parent = haze })
	local rings: { UIGradient } = {}
	for index = 1, 3 do
		local stroke = Ui.stroke(WHITE, 5 - index)
		rings[index] = Ui.new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = stroke,
		})
		local size = 0.62 + index * 0.13
		Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(size, size),
			Parent = portal,
		}, { Ui.round(), stroke })
	end
	local sparks: { Frame } = {}
	for index = 1, SPARKS do
		sparks[index] = Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			Parent = portal,
		}, { Ui.round() })
	end

	local function paint(colors: { Color3 })
		local fill = sequence(colors)
		hazeFill.Color = fill
		for _, ring in rings do
			ring.Color = fill
		end
		for index, spark in sparks do
			spark.BackgroundColor3 = colors[(index - 1) % #colors + 1]:Lerp(WHITE, 0.35)
		end
	end
	local function step(clock: number)
		hazeFill.Rotation = clock * 30 % 360
		for index, ring in rings do
			ring.Rotation = clock * (30 + index * 22) * (if index % 2 == 0 then -1 else 1) % 360
		end
		for index, spark in sparks do
			-- They spiral into the middle.
			local along = (clock * 0.22 + index / SPARKS) % 1
			local angle = index * 2.4 + along * 5
			local reach = 0.56 * (1 - along)
			spark.Position =
				UDim2.fromScale(0.5 + math.cos(angle) * reach, 0.5 + math.sin(angle) * reach)
			local size = 0.045 * (1 - along * 0.6)
			spark.Size = UDim2.fromScale(size, size)
			spark.BackgroundTransparency = 0.15 + math.abs(along - 0.4)
		end
	end
	return paint, step
end

---------------------------------------------------------------------------
-- Titles

local function buildTitle(parent: Frame): TitleCard
	local card = Ui.card({ ZIndex = 2, Parent = parent }, COLORS.orange)
	local caption = Ui.label("", 20, {
		Position = UDim2.fromScale(0.05, 0.04),
		Size = UDim2.fromScale(0.9, 0.13),
		TextColor3 = COLORS.muted,
		TextXAlignment = CENTER,
		Parent = card,
	})
	local icon = Ui.label("", 70, {
		Position = UDim2.fromScale(0.05, 0.18),
		Size = UDim2.fromScale(0.9, 0.3),
		TextXAlignment = CENTER,
		Parent = card,
	})
	local fill: UIGradient = Ui.new("UIGradient", {})
	local name = Ui.label("", 28, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.04, 0.49),
		Size = UDim2.fromScale(0.92, 0.25),
		TextColor3 = WHITE,
		TextXAlignment = CENTER,
		Parent = card,
	})
	fill.Parent = name
	Ui.new("UIStroke", { Color = COLORS.dark, Thickness = 1.5, Parent = name })
	local factor = Ui.label("", 26, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.05, 0.75),
		Size = UDim2.fromScale(0.9, 0.2),
		TextColor3 = COLORS.gold,
		TextXAlignment = CENTER,
		Parent = card,
	})
	return {
		card = card,
		show = function(title, captionText, factorText)
			caption.Text = captionText
			icon.Text = title.icon
			name.Text = title.name
			fill.Color = sequence(title.colors)
			-- Many colours run through the letters, two go from top to bottom.
			fill.Rotation = if #title.colors > 3 then 0 else 90
			factor.Text = factorText
			Ui.setAccent(card, title.colors[#title.colors])
		end,
	}
end

---------------------------------------------------------------------------
-- Ladder

local function buildLadder(parent: Frame): (rebirths: number) -> ()
	local steps: { Step } = {}
	for index = 1, SHOWN do
		local bar = Ui.new("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Size = UDim2.new(1 / SHOWN, 0, 0, 5),
			Visible = index > 1,
			Parent = parent,
		}, { Ui.round() })
		local fill: UIGradient = Ui.new("UIGradient", { Rotation = 90 })
		local node = Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundColor3 = WHITE,
			ZIndex = 2,
			Parent = parent,
		}, { Ui.round(), fill })
		local icon = Ui.label("", 34, {
			AnchorPoint = MIDDLE,
			Font = Enum.Font.FredokaOne,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.68, 0.68),
			TextXAlignment = CENTER,
			Parent = node,
		})
		local name = Ui.label("", 18, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale((index - 0.5) / SHOWN, 1),
			Size = UDim2.new(1 / SHOWN, -6, 0.36, 0),
			TextXAlignment = CENTER,
			Parent = parent,
		})
		steps[index] = { node = node, fill = fill, icon = icon, name = name, bar = bar }
	end

	-- Narrow screens have no room for the names.
	local function arrange()
		local size = parent.AbsoluteSize
		local cell = size.X / SHOWN
		local named = cell >= NAME_WIDTH
		local y = if named then 0.3 else 0.5
		local width = math.max(math.min(cell * 0.76, size.Y * (if named then 0.56 else 0.86)), 1)
		for index, step in steps do
			local x = (index - 0.5) / SHOWN
			step.node.Position = UDim2.fromScale(x, y)
			step.node.Size = UDim2.fromOffset(width, width)
			step.bar.Position = UDim2.fromScale(x, y)
			step.name.Visible = named
		end
	end
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	arrange()

	return function(rebirths)
		-- Only a part of the way is seen; it moves along.
		local first = math.clamp(rebirths - BEHIND, 0, STEPS - SHOWN)
		for place, step in steps do
			local index = first + place
			local title = Titles.of(index)
			local top, last = title.colors[1], title.colors[#title.colors]
			local done, coming = index <= rebirths, index == rebirths + 1
			step.bar.BackgroundColor3 = if done
				then last
				elseif coming then last:Lerp(COLORS.dark, 0.5)
				else COLORS.surface
			step.icon.Text = if done or coming then title.icon else "?"
			step.icon.TextTransparency = if coming then 0.15 else 0
			step.icon.TextColor3 = if done then WHITE else COLORS.muted
			step.name.Text = if done or coming then title.name else "???"
			step.name.TextColor3 = if done
				then top
				elseif coming then COLORS.text
				else COLORS.muted:Lerp(COLORS.dark, 0.35)
			-- The later ones only hint at their colour.
			local dim = if done then 0.15 elseif coming then 0.5 else 0.8
			step.fill.Color =
				ColorSequence.new(top:Lerp(COLORS.dark, dim), last:Lerp(COLORS.dark, dim))
		end
	end
end

---------------------------------------------------------------------------
-- What stays and what goes

local function buildChips(
	parent: Frame,
	title: string,
	color: Color3,
	texts: { string }
): (Frame, (columns: number) -> ())
	local box = Ui.card({ Parent = parent }, color)
	Ui.label(title, 20, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromOffset(6, 3),
		Size = UDim2.new(1, -12, 0.24, 0),
		TextColor3 = color:Lerp(WHITE, 0.25),
		TextXAlignment = CENTER,
		Parent = box,
	})
	local chips: { TextLabel } = {}
	for index, text in texts do
		local chip = Ui.label(text, 20, {
			BackgroundColor3 = color:Lerp(COLORS.dark, 0.72),
			BackgroundTransparency = 0,
			TextXAlignment = CENTER,
			Parent = box,
		})
		Ui.corner(7).Parent = chip
		Ui.new("UIPadding", {
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
			PaddingTop = UDim.new(0.05, 0),
			PaddingBottom = UDim.new(0.05, 0),
			Parent = chip,
		})
		chips[index] = chip
	end
	return box,
		function(columns)
			local lines = math.ceil(#chips / columns)
			for index, chip in chips do
				local column, line = (index - 1) % columns, (index - 1) // columns
				chip.Position =
					UDim2.new(0.02 + column / columns * 0.96, 2, 0.29 + line / lines * 0.67, 1)
				chip.Size = UDim2.new(0.96 / columns, -4, 0.67 / lines, -3)
			end
		end
end

---------------------------------------------------------------------------

function Rebirth.build(host: Panel.Host, tab: Panel.Tab): Panel.Menu
	local frame, content = Panel.build(host, "Wiedergeburt", COLORS.sky, true, "Rebirth")
	local hero = area(content)
	local paintPortal, stepPortal = buildPortal(hero)
	local now, after = buildTitle(hero), buildTitle(hero)
	local arrow = Ui.label("»", 90, {
		AnchorPoint = MIDDLE,
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.5, 0.47),
		Size = UDim2.fromScale(0.14, 0.6),
		TextXAlignment = CENTER,
		ZIndex = 3,
		Parent = hero,
	})
	Ui.new("UIStroke", { Color = COLORS.dark, Thickness = 2, Parent = arrow })
	local ladder = area(content)
	local showLadder = buildLadder(ladder)
	local kept, setKept = buildChips(content, "DAS BLEIBT", COLORS.green, KEPT)
	local lost, setLost = buildChips(content, "DAS IST WEG", COLORS.red, LOST)

	-- Own money compared with the price.
	local bottom = area(content)
	local track = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		Position = UDim2.new(0.04, 0, 0, 2),
		Size = UDim2.new(0.92, 0, 0, 27),
		Parent = bottom,
	}, { Ui.round() })
	local bar = Ui.new("Frame", { BackgroundColor3 = WHITE, Parent = track }, {
		Ui.round(),
		Ui.new("UIGradient", { Color = ColorSequence.new(COLORS.orange, COLORS.gold) }),
	})
	local barText = Ui.label("", 20, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.03, 0.05),
		Size = UDim2.fromScale(0.94, 0.9),
		TextXAlignment = CENTER,
		ZIndex = 2,
		Parent = track,
	})
	Ui.new("UIStroke", { Color = COLORS.dark, Thickness = 1.5, Parent = barText })

	Ui.onOrientation(host.gui, function(portrait)
		local foot = 96 -- height of the bar and the button
		-- Everything above them shares the rest; y and height are shares of it.
		local function part(target: GuiObject, x: number, width: number, y: number, height: number)
			target.Position = UDim2.new(x, 4, y, -foot * y + 3)
			target.Size = UDim2.new(width, -8, height, -foot * height - 8)
		end
		if portrait then
			part(hero, 0, 1, 0, 0.38)
			part(ladder, 0, 1, 0.38, 0.14)
			part(kept, 0, 1, 0.52, 0.17)
			part(lost, 0, 1, 0.69, 0.31)
		else
			part(hero, 0, 1, 0, 0.47)
			part(ladder, 0, 1, 0.47, 0.23)
			part(kept, 0, 0.45, 0.7, 0.3)
			part(lost, 0.45, 0.55, 0.7, 0.3)
		end
		setKept(if portrait then 3 else 2)
		setLost(4)
		bottom.Position = UDim2.new(0, 0, 1, -foot + 4)
		bottom.Size = UDim2.new(1, 0, 0, foot - 4)
	end)

	local sure = 0 -- until this os.clock() the second tap counts
	local snapshotNow: Snapshot? = nil
	local button: TextButton
	local function showButton()
		local snapshot = snapshotNow
		local cost = if snapshot then Balance.rebirthCost(snapshot.rebirths) else nil
		button.Visible = cost ~= nil
		if not snapshot or not cost then
			Ui.clearLeds(button)
			return
		end
		local rich, home = snapshot.money >= cost, snapshot.location == "Lab"
		local asking = os.clock() < sure
		local text = if not rich
			then `Dir fehlen noch {Ui.money(cost - snapshot.money)} $`
			elseif not home then "Nur im Labor möglich"
			elseif asking then "Wirklich? Noch einmal tippen!"
			else `WIEDERGEBOREN WERDEN: {Ui.money(cost)} $`
		Ui.setButton(button, rich and home, text, if asking then COLORS.red else COLORS.orange)
		if rich and home then
			Ui.leds(button, COLORS.gold)
		else
			Ui.clearLeds(button)
		end
	end
	button = Ui.button("", COLORS.orange, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.new(0.8, 0, 0, 55),
		Parent = bottom,
	}, function()
		if os.clock() < sure then
			sure = 0
			Net.event("Rebirth"):FireServer()
		else
			sure = os.clock() + CONFIRM_SECONDS
			task.delay(CONFIRM_SECONDS + 0.05, showButton)
		end
		showButton()
	end)

	local shown = -1 -- rebirths the titles were drawn for
	local function refresh(snapshot: Snapshot)
		snapshotNow = snapshot
		local rebirths = snapshot.rebirths
		local cost = Balance.rebirthCost(rebirths)
		if shown ~= rebirths then
			shown = rebirths
			local function factor(count: number): string
				return `Geld x{Balance.formatFactor(Balance.rebirthMultiplier(count))}`
			end
			local title = Titles.of(rebirths)
			local finished = cost == nil
			after.card.Visible, arrow.Visible = not finished, not finished
			if finished then
				now.card.Position, now.card.Size = UDim2.fromScale(0.2, 0), UDim2.fromScale(0.6, 1)
				now.show(title, "Der höchste Titel von allen!", `{factor(rebirths)} für immer`)
				paintPortal(title.colors)
			else
				local coming = Titles.of(rebirths + 1)
				now.card.Position, now.card.Size = UDim2.new(), UDim2.fromScale(0.41, 1)
				after.card.Position = UDim2.fromScale(0.59, 0)
				after.card.Size = UDim2.fromScale(0.41, 1)
				now.show(title, "DU BIST", factor(rebirths))
				after.show(coming, "DU WIRST", factor(rebirths + 1))
				arrow.TextColor3 = coming.colors[1]
				paintPortal(coming.colors)
			end
			showLadder(rebirths)
		end
		if cost then
			bar.Size = UDim2.fromScale(math.clamp(snapshot.money / cost, 0, 1), 1)
			barText.Text = `{Ui.money(snapshot.money)} $ von {Ui.money(cost)} $`
		else
			bar.Size = UDim2.fromScale(1, 1)
			barText.Text = `Geschafft! Alle {STEPS} Wiedergeburten!`
		end
		kept.Visible, lost.Visible = cost ~= nil, cost ~= nil
		showButton()
	end

	local animation: RBXScriptConnection? = nil
	return {
		frame = frame,
		tab = tab,
		refresh = refresh,
		onOpen = function()
			animation = RunService.PreRender:Connect(function()
				stepPortal(if GuiService.ReducedMotionEnabled then 0 else os.clock())
			end)
		end,
		onClose = function()
			sure = 0
			if animation then
				animation:Disconnect()
				animation = nil
			end
		end,
	}
end

return Rebirth
