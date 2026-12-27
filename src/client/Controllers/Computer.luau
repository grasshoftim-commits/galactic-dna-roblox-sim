--!strict
-- The computer in the lab: the camera moves to the screen, GALACTIC OS starts and types the DNA
-- code by itself, then the upgrade tree opens in a window. Only the pictures live here, the
-- server checks whether the player really sits there and can pay.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Research = require(Shared.Research)
local Types = require(Shared.Types)
local Sfx = require(script.Parent.Parent.Sfx)
local Ui = require(script.Parent.Parent.Ui)

type Look = {
	name: string,
	icon: string,
	color: Color3,
	effect: string,
	colors: { Color3 }?, -- the fields get all of them instead of the one colour
}
type NodeView = {
	node: Research.Node,
	holder: Frame, -- carries the glow and the button
	glow: Frame,
	button: TextButton,
	fill: UIGradient,
	stroke: UIStroke,
	icon: TextLabel,
	value: TextLabel,
	badge: TextLabel, -- tick or lock in the corner
	price: TextLabel,
	line: Frame,
	pulse: Frame, -- light that runs along the line
	affordable: boolean,
	owned: boolean,
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local WALLPAPER = Color3.fromRGB(24, 30, 78)
local BAR = Color3.fromRGB(30, 38, 84)
local CODE = { "G", "A", "T", "C" }
local BASE_COLORS: { [string]: Color3 } = {
	A = COLORS.green,
	T = COLORS.red,
	G = COLORS.gold,
	C = COLORS.cyan,
}
local LOOKS: { [Research.Branch]: Look } = {
	Luck = {
		name = "GLÜCK",
		icon = "🍀",
		color = Color3.fromRGB(255, 95, 200),
		effect = "Du bekommst öfter seltene Tiere!",
	},
	Speed = {
		name = "TEMPO",
		icon = "⚡",
		color = Color3.fromRGB(80, 225, 125),
		effect = "Du läufst schneller!",
	},
	Cargo = {
		name = "RAKETE",
		icon = "🚀",
		color = Color3.fromRGB(255, 160, 60),
		effect = "In deine Rakete passt mehr DNA!",
	},
	Gold = {
		name = "GOLD",
		icon = "🥇",
		color = Color3.fromRGB(255, 214, 50),
		effect = "Beim Verschmelzen entsteht öfter Gold (x3 Geld)!",
	},
	Diamond = {
		name = "DIAMANT",
		icon = "💎",
		color = Color3.fromRGB(110, 220, 255),
		effect = "Beim Verschmelzen entsteht öfter Diamant (x5 Geld)!",
	},
	Rainbow = {
		name = "RAINBOW",
		icon = "🌈",
		color = Color3.fromRGB(185, 125, 255),
		effect = "Beim Verschmelzen entsteht öfter Rainbow (x10 Geld)!",
		colors = {
			Color3.fromRGB(255, 85, 105),
			Color3.fromRGB(255, 190, 55),
			Color3.fromRGB(80, 225, 120),
			Color3.fromRGB(70, 170, 255),
			Color3.fromRGB(190, 90, 255),
		},
	},
}

-- Seconds of the start; the second visit is faster.
local TYPE_SECONDS, TYPE_SECONDS_AGAIN = 0.32, 0.12
local WELCOME_SECONDS, WELCOME_SECONDS_AGAIN = 0.55, 0.25

local MIN_CELL = 68 -- pixels between two upgrades, smaller screens scroll
local NODE_SHARE = 0.68 -- of the cell
local GRID_LINES = 16

local MAX_ASPECT = 1.9 -- width of the picture compared to its height
local HELIX_DOTS = 26 -- per strand
local HELIX_COLORS = { COLORS.cyan, LOOKS.Luck.color }

local localPlayer = Players.LocalPlayer

local Computer = {}

local gui: ScreenGui
local root: CanvasGroup
local boot: Frame
local desktop: Frame
local window: Frame
local scroller: ScrollingFrame
local canvas: Frame
local core: Frame
local coreGlow: Frame
local hand: TextLabel
local moneyLabel: TextLabel
local detail: Frame
local detailIcon: TextLabel
local detailTitle: TextLabel
local detailText: TextLabel
local taskbarIcon: TextLabel
local savings: Frame -- how much of the price the player already has
local savingsBar: Frame
local buyButton: TextButton
local codeSlots: { TextLabel } = {}
local codeHint: TextLabel
local totals: { [Research.Branch]: TextLabel } = {}
local views: { [string]: NodeView } = {}

local open = false
local session = 0 -- cancels the start sequence when the player gets up
local startedBefore = false
local cell = MIN_CELL
local upright = false -- phones held upright see the tree turned by 90 degrees
local viewSize = Vector2.zero -- of the scroller, without the pop of the window
local selected: string? = nil
local recommended: string? = nil

local function bonusText(branch: Research.Branch, value: number): string
	if branch == "Cargo" then
		return `+{value}`
	end
	return `+{string.gsub(Ui.percent(value), " ", "")}` -- one line on phones
end

---------------------------------------------------------------------------
-- Upgrade tree

-- Offset from the core in cells, y downwards.
local function place(node: Research.Node): Vector2
	return if upright then Vector2.new(node.y, node.x) else Vector2.new(node.x, -node.y)
end

-- Upright the totals stand in two rows, else there is room for all of them side by side.
local function layoutTaskbar()
	local columns = if upright then 3 else #Research.BRANCHES
	local left = if upright then 0.015 else 0.055
	local room = 0.735 - left
	taskbarIcon.Visible = not upright
	for index, branch in Research.BRANCHES do
		local column, row = (index - 1) % columns, (index - 1) // columns
		local label = totals[branch]
		label.Position = UDim2.fromScale(
			left + column * room / columns,
			if upright then 0.05 + row * 0.48 else 0.14
		)
		label.Size = UDim2.fromScale(room / columns - 0.008, if upright then 0.42 else 0.72)
	end
end

local function layout()
	-- The window pops up with a UIScale, the tree must not change with it.
	local pop = window:FindFirstChildOfClass("UIScale")
	local size = scroller.AbsoluteSize / (if pop then math.max(pop.Scale, 0.01) else 1)
	if size.X < 1 or size.Y < 1 then
		return
	end
	upright = size.X < size.Y
	viewSize = size
	layoutTaskbar()
	local reach = Research.REACH
	local cells = Vector2.new(reach.X, reach.Y) * 2 + Vector2.new(1.1, 1.25)
	if upright then
		cells = Vector2.new(cells.Y, cells.X)
	end
	cell = math.max(math.min(size.X / cells.X, size.Y / cells.Y), MIN_CELL)
	local wanted = Vector2.new(math.max(cells.X * cell, size.X), math.max(cells.Y * cell, size.Y))
	canvas.Size = UDim2.fromOffset(wanted.X, wanted.Y)
	scroller.CanvasSize = UDim2.fromOffset(wanted.X, wanted.Y)

	local nodeSize = cell * NODE_SHARE
	core.Size = UDim2.fromOffset(nodeSize * 1.15, nodeSize * 1.15)
	hand.Size = UDim2.fromOffset(nodeSize * 0.62, nodeSize * 0.62)
	for _, view in views do
		local at = place(view.node)
		local parent = if view.node.needs then views[view.node.needs] else nil
		local from = if parent then place(parent.node) else Vector2.zero
		local side = nodeSize * (if view.node.last then 1.16 else 1)
		view.holder.Position = UDim2.new(0.5, at.X * cell, 0.5, at.Y * cell)
		view.holder.Size = UDim2.fromOffset(side, side)
		local middle = (from + at) / 2 * cell
		local way = (at - from) * cell
		view.line.Position = UDim2.new(0.5, middle.X, 0.5, middle.Y)
		-- Neighbours can be diagonal, then the line is turned.
		view.line.Rotation = math.deg(math.atan2(way.Y, way.X))
		view.line.Size = UDim2.fromOffset(way.Magnitude, math.max(cell * 0.1, 7))
	end
end

-- Moves the tree so that this upgrade is in the middle, as far as the edges allow.
local function focus(id: string?)
	local view = if id then views[id] else nil
	local at = if view then place(view.node) * cell else Vector2.zero
	local whole = Vector2.new(canvas.Size.X.Offset, canvas.Size.Y.Offset)
	local spare = (whole - viewSize):Max(Vector2.zero)
	scroller.CanvasPosition = ((whole - viewSize) / 2 + at):Max(Vector2.zero):Min(spare)
end

-- Fields in the colour of their branch; `dim` is how much of `shade` covers it.
local function fillOf(look: Look, shade: Color3, dim: number): ColorSequence
	local colors = look.colors
	if not colors then
		local color = look.color:Lerp(shade, dim)
		return ColorSequence.new(color:Lerp(WHITE, 0.22), color:Lerp(BLACK, 0.22))
	end
	local points: { ColorSequenceKeypoint } = {}
	for index, color in colors do
		points[index] =
			ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color:Lerp(shade, dim))
	end
	return ColorSequence.new(points)
end

-- "Chance: 6 % » 7,2 %" for the upgrades that make an extra mutation more likely.
local function chanceText(
	node: Research.Node,
	state: Research.State,
	owned: Research.Owned
): string?
	local trait = MutationLogic.traitInfo(node.branch)
	if not trait then
		return nil
	end
	local bonus = Research.traitBonus(owned)
	local now = Ui.percent(MutationLogic.traitChance(trait, bonus))
	if state == "Owned" then
		return `Chance: {now}`
	end
	bonus[trait.id] += node.value
	return `Chance: {now} » {Ui.percent(MutationLogic.traitChance(trait, bonus))}`
end

local function refreshDetail(snapshot: Types.Snapshot)
	local node = if selected then Research.find(selected) else nil
	if not node then
		detail.Visible = false
		return
	end
	detail.Visible = true
	local look = LOOKS[node.branch]
	local state = Research.state(node, snapshot.research)
	detailIcon.Text = look.icon
	detailTitle.Text = `{look.name} {bonusText(node.branch, node.value)}`
	detailTitle.TextColor3 = look.color
	local chance = chanceText(node, state, snapshot.research)
	detailText.Text = if chance then `{look.effect}\n{chance}` else look.effect
	Ui.setAccent(detail, look.color)
	savings.Visible = state == "Open"
	if state == "Owned" then
		Ui.setButton(buyButton, false, "✅ HAST DU", COLORS.green)
	elseif state == "Locked" then
		Ui.setButton(buyButton, false, "🔒 ZU", COLORS.green)
		detailText.Text = "Kaufe zuerst das Feld davor."
	else
		local affordable = snapshot.money >= node.cost
		Ui.setButton(
			buyButton,
			affordable,
			if affordable then `KAUFEN\n{Ui.money(node.cost)} $` else `{Ui.money(node.cost)} $`,
			COLORS.green
		)
		savingsBar.Size = UDim2.fromScale(math.clamp(snapshot.money / node.cost, 0, 1), 1)
		savingsBar.BackgroundColor3 = if affordable then COLORS.green else COLORS.gold
	end
end

local function refresh(snapshot: Types.Snapshot, previous: Types.Snapshot?)
	moneyLabel.Text = `💰 {Ui.money(snapshot.money)} $`
	for branch, label in totals do
		local total = Research.total(branch, snapshot.research)
		label.Text = if branch == "Cargo"
			then `{LOOKS[branch].icon} {Config.DNA_CAPACITY + total}`
			else `{LOOKS[branch].icon} {bonusText(branch, total)}`
	end
	local cheapest = Research.cheapest(snapshot.research)
	recommended = if cheapest and snapshot.money >= cheapest.cost then cheapest.id else nil
	for id, view in views do
		local node, look = view.node, LOOKS[view.node.branch]
		local state = Research.state(node, snapshot.research)
		view.owned = state == "Owned"
		view.affordable = state == "Open" and snapshot.money >= node.cost
		view.fill.Color = if state == "Owned"
			then fillOf(look, COLORS.background, 0)
			elseif state == "Open" then fillOf(look, COLORS.background, 0.55)
			else fillOf(look, COLORS.dark, 0.78)
		view.stroke.Color = if id == selected
			then WHITE
			elseif state == "Locked" then look.color:Lerp(COLORS.dark, 0.55)
			else look.color:Lerp(WHITE, 0.3)
		view.stroke.Thickness = if id == selected then 5 else 3
		view.icon.Text = if node.last then `{look.icon}👑` else look.icon
		view.icon.TextTransparency = if state == "Locked" then 0.65 else 0
		view.value.TextTransparency = if state == "Locked" then 0.5 else 0
		view.badge.Visible = state ~= "Open"
		view.badge.Text = if state == "Owned" then "✔" else "🔒"
		view.badge.BackgroundColor3 = if state == "Owned" then COLORS.green else COLORS.dark
		view.price.Visible = state == "Open"
		view.price.BackgroundColor3 = if view.affordable then COLORS.gold else COLORS.dark
		view.price.TextColor3 = if view.affordable then COLORS.dark else COLORS.muted
		view.glow.Visible = view.affordable
		view.line.BackgroundColor3 = if state == "Owned"
			then look.color
			elseif state == "Open" then look.color:Lerp(COLORS.dark, 0.5)
			else look.color:Lerp(COLORS.dark, 0.7)
		view.pulse.Visible = view.owned
		if state == "Owned" and previous and not previous.research[id] then
			Ui.popIn(view.holder, 1.7)
		end
	end
	hand.Visible = recommended ~= nil
	refreshDetail(snapshot)
end

local function choose(id: string)
	if selected ~= id then
		Ui.popIn(views[id].holder, 0.85)
	end
	selected = id
	local snapshot = ClientState.get()
	if snapshot then
		refresh(snapshot, nil)
	end
end

-- What can be bought breathes, a hand points at the next upgrade and light runs along the lines.
local function animateTree()
	local clock = os.clock()
	local breath = (math.sin(clock * 4) + 1) / 2
	for _, view in views do
		if view.affordable then
			local size = 1.22 + breath * 0.16
			view.glow.Size = UDim2.fromScale(size, size)
			view.glow.BackgroundTransparency = 0.45 + breath * 0.3
		end
		if view.owned then
			local parent = if view.node.needs then views[view.node.needs] else nil
			local at = place(view.node)
			local from = if parent then place(parent.node) else Vector2.zero
			local spot = from:Lerp(at, clock * 0.8 % 1) * cell
			local size = math.max(cell * 0.09, 6)
			view.pulse.Position = UDim2.new(0.5, spot.X, 0.5, spot.Y)
			view.pulse.Size = UDim2.fromOffset(size, size)
		end
	end
	local big = 1.25 + breath * 0.12
	coreGlow.Size = UDim2.fromScale(big, big)
	coreGlow.Rotation = clock * 25 % 360
	local target = if recommended then views[recommended] else nil
	if target then
		local at = place(target.node) * cell
		local tap = cell * (0.26 + breath * 0.08)
		hand.Position = UDim2.new(0.5, at.X + tap, 0.5, at.Y + tap)
	end
end

local function buildNode(node: Research.Node)
	local look = LOOKS[node.branch]
	local line = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = canvas,
	}, { Ui.stroke(COLORS.dark, 2, 0.4) })
	local pulse = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		Visible = false,
		ZIndex = 2,
		Parent = canvas,
	}, { Ui.round() })
	local holder = Ui.new("Frame", {
		Name = node.id,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = if node.last then 4 else 3,
		Parent = canvas,
	})
	local function rounded(): UICorner
		return Ui.new("UICorner", { CornerRadius = UDim.new(0.24, 0) })
	end
	local glow = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = look.color:Lerp(WHITE, 0.2),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = false,
		Parent = holder,
	}, { rounded() })
	local stroke = Ui.stroke(look.color, 3)
	local fill = Ui.new("UIGradient", { Rotation = 90 })
	local button = Ui.new("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = WHITE,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		ZIndex = 2,
		Parent = holder,
	}, { rounded(), stroke, fill })
	local function text(y: number, height: number, size: number, content: string): TextLabel
		return Ui.label(content, size, {
			Font = Enum.Font.FredokaOne,
			Position = UDim2.fromScale(0.05, y),
			Size = UDim2.fromScale(0.9, height),
			TextStrokeColor3 = COLORS.dark,
			TextStrokeTransparency = 0.4,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 3,
			Parent = button,
		})
	end
	local icon = text(0.08, 0.46, 60, look.icon)
	local value = text(0.54, 0.34, 34, bonusText(node.branch, node.value))
	local badge = Ui.label("", 26, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		Position = UDim2.fromScale(0.95, 0.07),
		Size = UDim2.fromScale(0.36, 0.36),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
		Parent = holder,
	})
	Ui.round().Parent = badge
	local price = Ui.label(`{Ui.money(node.cost)} $`, 20, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0,
		Position = UDim2.fromScale(0.5, 1.04),
		Size = UDim2.fromScale(0.96, 0.27),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
		Parent = holder,
	})
	Ui.round().Parent = price
	views[node.id] = {
		node = node,
		holder = holder,
		glow = glow,
		button = button,
		fill = fill,
		stroke = stroke,
		icon = icon,
		value = value,
		badge = badge,
		price = price,
		line = line,
		pulse = pulse,
		affordable = false,
		owned = false,
	}
	button.Activated:Connect(function()
		Sfx.play("click")
		choose(node.id)
	end)
end

local function buildCore()
	core = Ui.new("Frame", {
		Name = "Core",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 5,
		Parent = canvas,
	})
	coreGlow = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.cyan,
		BackgroundTransparency = 0.45,
		Position = UDim2.fromScale(0.5, 0.5),
		Parent = core,
	}, {
		Ui.round(),
		Ui.new("UIGradient", { Color = ColorSequence.new(COLORS.cyan, COLORS.violet) }),
	})
	Ui.label("🧬", 90, {
		BackgroundColor3 = COLORS.dark,
		BackgroundTransparency = 0,
		Size = UDim2.fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 2,
		Parent = core,
	})
	for _, child in core:GetChildren() do
		if child:IsA("TextLabel") then
			Ui.round().Parent = child
			Ui.stroke(WHITE, 4).Parent = child
			Ui.new("UIPadding", {
				PaddingTop = UDim.new(0.16, 0),
				PaddingBottom = UDim.new(0.16, 0),
				Parent = child,
			})
		end
	end
	hand = Ui.label("👆", 70, {
		Name = "Hand",
		AnchorPoint = Vector2.new(0.35, 0.1),
		Visible = false,
		ZIndex = 8,
		Parent = canvas,
	})
end

-- Card at the bottom of the window with one big button.
local function buildDetail()
	detail = Ui.panel({
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 0,
		Position = UDim2.fromScale(0.5, 0.985),
		Size = UDim2.fromScale(0.97, 0.18),
		ZIndex = 5,
		Parent = window,
	}, COLORS.violet)
	detailIcon = Ui.label("", 80, {
		Position = UDim2.fromScale(0.01, 0.12),
		Size = UDim2.fromScale(0.12, 0.76),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = detail,
	})
	detailTitle = Ui.label("", 38, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.14, 0.06),
		Size = UDim2.fromScale(0.5, 0.34),
		Parent = detail,
	})
	detailText = Ui.label("", 24, {
		Position = UDim2.fromScale(0.14, 0.4),
		Size = UDim2.fromScale(0.51, 0.38),
		Parent = detail,
	})
	savings = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		Position = UDim2.fromScale(0.14, 0.82),
		Size = UDim2.fromScale(0.48, 0.1),
		Parent = detail,
	}, { Ui.round() })
	savingsBar = Ui.new("Frame", { Parent = savings }, { Ui.round() })
	buyButton = Ui.button("KAUFEN", COLORS.green, {
		AnchorPoint = Vector2.new(1, 0.5),
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.985, 0.5),
		Size = UDim2.fromScale(0.32, 0.8),
		Parent = detail,
	}, function()
		if selected then
			Net.event("BuyResearch"):FireServer(selected)
		end
	end)
	local limit = buyButton:FindFirstChildOfClass("UITextSizeConstraint")
	if limit then
		limit.MaxTextSize = 34
	end
end

local function buildTaskbar()
	local bar = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = BAR,
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0.085),
		Parent = desktop,
	}, { Ui.corner(12), Ui.stroke(COLORS.cyan, 2, 0.6) })
	taskbarIcon = Ui.label("🧬", 44, {
		Position = UDim2.fromScale(0.008, 0.12),
		Size = UDim2.fromScale(0.042, 0.76),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = bar,
	})
	for _, branch in Research.BRANCHES do
		totals[branch] = Ui.label("", 28, {
			BackgroundColor3 = COLORS.dark,
			BackgroundTransparency = 0.3,
			TextColor3 = LOOKS[branch].color,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = bar,
		})
		Ui.corner(8).Parent = totals[branch]
	end
	moneyLabel = Ui.label("", 34, {
		AnchorPoint = Vector2.new(1, 0),
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.985, 0.12),
		Size = UDim2.fromScale(0.24, 0.76),
		TextColor3 = COLORS.gold,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = bar,
	})
end

local function buildDesktop()
	desktop = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		Parent = root,
	})
	window = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WALLPAPER,
		ClipsDescendants = true,
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromScale(1, 0.9),
		Parent = desktop,
	}, { Ui.corner(14), Ui.stroke(COLORS.cyan, 3, 0.2) })
	-- Fine squares like on a blueprint.
	for index = 1, GRID_LINES - 1 do
		for across = 0, 1 do
			Ui.new("Frame", {
				BackgroundColor3 = COLORS.cyan,
				BackgroundTransparency = 0.9,
				Position = if across == 0
					then UDim2.fromScale(index / GRID_LINES, 0)
					else UDim2.fromScale(0, index / GRID_LINES),
				Size = if across == 0 then UDim2.new(0, 1, 1, 0) else UDim2.new(1, 0, 0, 1),
				Parent = window,
			})
		end
	end
	local title = Ui.new("Frame", {
		BackgroundColor3 = BAR,
		Size = UDim2.fromScale(1, 0.09),
		ZIndex = 5,
		Parent = window,
	})
	Ui.label("🧬 Upgrade-Baum", 30, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromScale(0.015, 0.16),
		Size = UDim2.fromScale(0.5, 0.68),
		Parent = title,
	})
	Ui.button("AUFSTEHEN", COLORS.red, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.99, 0.5),
		Size = UDim2.fromScale(0.24, 0.76),
		Parent = title,
	}, function()
		Net.event("LeaveComputer"):FireServer()
	end)

	scroller = Ui.new("ScrollingFrame", {
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromScale(0, 0.09),
		Size = UDim2.fromScale(1, 0.71),
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = COLORS.cyan,
		ZIndex = 2,
		Parent = window,
	})
	canvas = Ui.new("Frame", { BackgroundTransparency = 1, Parent = scroller })
	buildCore()
	for _, node in Research.NODES do
		buildNode(node)
	end
	buildDetail()
	buildTaskbar()
	scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	layout()
end

local function showDesktop()
	boot.Visible = false
	desktop.Visible = true
	Ui.popIn(window, 0.7)
	local snapshot = ClientState.get()
	if snapshot then
		local cheapest = Research.cheapest(snapshot.research)
		selected = if cheapest then cheapest.id else selected
		refresh(snapshot, nil)
	end
	focus(selected)
	-- Again at full size: while the window pops up, the scroller cannot go as far.
	task.delay(Ui.BOUNCY.Time + 0.05, focus, selected)
end

---------------------------------------------------------------------------
-- Start

-- A lying DNA strand turns slowly in the background.
local helix: { { dots: { Frame }, rung: Frame } } = {}
local animation: RBXScriptConnection? = nil

local function buildHelix(parent: Instance)
	for index = 1, HELIX_DOTS do
		local x = (index - 0.5) / HELIX_DOTS
		local rung = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = COLORS.violet,
			BackgroundTransparency = 0.8,
			Position = UDim2.fromScale(x, 0.5),
			Parent = parent,
		})
		local dots = {}
		for strand, color in HELIX_COLORS do
			dots[strand] = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = color,
				BackgroundTransparency = 0.6,
				Parent = parent,
			}, { Ui.round() })
		end
		helix[index] = { dots = dots, rung = rung }
	end
end

local function turnHelix()
	for index, pair in helix do
		local x = (index - 0.5) / HELIX_DOTS
		local angle = os.clock() * 0.6 + index * 0.42
		local height = math.sin(angle) * 0.36
		pair.rung.Size = UDim2.new(0, 4, math.abs(height) * 2, 0)
		for strand, dot in pair.dots do
			local side = if strand == 1 then 1 else -1
			local depth = math.cos(angle) * side -- 1 = in front
			local size = 0.03 + depth * 0.012
			dot.Position = UDim2.fromScale(x, 0.5 + height * side)
			dot.Size = UDim2.fromScale(size, size)
			dot.SizeConstraint = Enum.SizeConstraint.RelativeYY
			dot.BackgroundTransparency = 0.8 - depth * 0.13
		end
	end
end

local bootBar: Frame

local function buildBoot()
	boot = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = root,
	})
	local function line(
		text: string,
		size: number,
		y: number,
		height: number,
		color: Color3
	): TextLabel
		return Ui.label(text, size, {
			Position = UDim2.fromScale(0.1, y),
			Size = UDim2.fromScale(0.8, height),
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = boot,
		})
	end
	line("🧬", 90, 0.12, 0.17, WHITE)
	line("GALACTIC OS", 54, 0.3, 0.11, COLORS.cyan).Font = Enum.Font.FredokaOne
	for index = 1, #CODE do
		codeSlots[index] = Ui.label("", 60, {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = COLORS.surface,
			BackgroundTransparency = 0,
			Font = Enum.Font.FredokaOne,
			Position = UDim2.new(0.5, (index - 2.5) * 84, 0.47, 0),
			Size = UDim2.fromOffset(72, 72),
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = boot,
		})
		Ui.corner(14).Parent = codeSlots[index]
		Ui.stroke(COLORS.cyan, 3, 0.4).Parent = codeSlots[index]
	end
	codeHint = line("", 26, 0.7, 0.07, COLORS.muted)
	local track = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = COLORS.surface,
		Position = UDim2.fromScale(0.5, 0.8),
		Size = UDim2.fromOffset(320, 14),
		Parent = boot,
	}, { Ui.round() })
	bootBar = Ui.new("Frame", {
		BackgroundColor3 = COLORS.cyan,
		Size = UDim2.fromScale(0, 1),
		Parent = track,
	}, { Ui.round() })
end

-- The code appears letter by letter as if somebody typed it.
local function runBoot(mine: number)
	local pause = if startedBefore then TYPE_SECONDS_AGAIN else TYPE_SECONDS
	local welcome = if startedBefore then WELCOME_SECONDS_AGAIN else WELCOME_SECONDS
	for _, slot in codeSlots do
		slot.Text = ""
	end
	codeHint.Text = "DNA-Code wird eingegeben ..."
	codeHint.TextColor3 = COLORS.muted
	bootBar.Size = UDim2.fromScale(0, 1)
	bootBar.BackgroundColor3 = COLORS.cyan
	TweenService:Create(
		bootBar,
		TweenInfo.new(pause * (#CODE + 1), Enum.EasingStyle.Linear),
		{ Size = UDim2.fromScale(1, 1) }
	):Play()
	for index, base in CODE do
		task.wait(pause)
		if mine ~= session then
			return
		end
		codeSlots[index].Text = base
		codeSlots[index].TextColor3 = BASE_COLORS[base]
		Ui.popIn(codeSlots[index], 1.5)
	end
	task.wait(pause)
	if mine ~= session then
		return
	end
	codeHint.Text = "✅ WILLKOMMEN!"
	codeHint.TextColor3 = COLORS.green
	bootBar.BackgroundColor3 = COLORS.green
	task.wait(welcome)
	if mine ~= session then
		return
	end
	startedBefore = true
	showDesktop()
end

-- The screen of the desk the player sits at.
local function findScreen(): BasePart?
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local screen = seat and seat.Parent and seat.Parent:FindFirstChild("Screen")
	return if screen and screen:IsA("BasePart") then screen else nil
end

local function sitDown()
	session += 1
	local mine = session
	boot.Visible, desktop.Visible = true, false
	root.GroupTransparency = 1

	-- The snapshot can be faster than the seat.
	local screen = findScreen()
	local deadline = os.clock() + 1
	while not screen and os.clock() < deadline do
		task.wait()
		screen = findScreen()
	end
	if mine ~= session then
		return
	end
	local camera = Workspace.CurrentCamera
	if camera and screen then
		camera.CameraType = Enum.CameraType.Scriptable
		local front = screen.CFrame * CFrame.new(0, 0, -2.4)
		TweenService:Create(
			camera,
			TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{ CFrame = CFrame.lookAt(front.Position, screen.Position) }
		):Play()
		task.wait(0.65)
		if mine ~= session then
			return
		end
	end
	gui.Enabled = true
	animation = RunService.PreRender:Connect(function()
		if boot.Visible then
			turnHelix()
		else
			animateTree()
		end
	end)
	TweenService:Create(root, Ui.FAST, { GroupTransparency = 0 }):Play()
	runBoot(mine)
end

local function getUp()
	session += 1
	gui.Enabled = false
	if animation then
		animation:Disconnect()
		animation = nil
	end
	local camera = Workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Custom
	end
end

function Computer.init()
	gui = Ui.screen("Computer", 30)
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	Ui.new("Frame", {
		Active = true, -- keeps taps away from the game behind it
		BackgroundColor3 = COLORS.dark,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	}, {
		Ui.new("UIGradient", {
			Color = ColorSequence.new(WHITE, Color3.fromRGB(150, 130, 255)),
			Rotation = 70,
		}),
	})
	buildHelix(gui)
	-- Keeps clear of the bar with the Roblox menu.
	root = Ui.new("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, 40),
		Size = UDim2.new(1, 0, 1, -40),
		Parent = gui,
	})
	-- On very wide windows the tree would fall apart.
	local limit: UISizeConstraint = Ui.new("UISizeConstraint", { Parent = root })
	local function fit()
		limit.MaxSize = Vector2.new(math.max(gui.AbsoluteSize.Y * MAX_ASPECT, 600), math.huge)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	buildBoot()
	buildDesktop()
end

function Computer.start()
	ClientState.observe(function(snapshot, previous)
		if snapshot.atComputer ~= open then
			open = snapshot.atComputer
			if open then
				sitDown()
			else
				getUp()
			end
		elseif open and desktop.Visible then
			refresh(snapshot, previous)
		end
	end)
end

return Computer
