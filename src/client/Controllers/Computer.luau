--!strict
-- The computer in the lab: the camera moves to the screen, GALACTIC OS starts, asks for the DNA
-- code from the note on the desk and then shows the upgrade tree. The code is only part of the
-- story, the server checks whether the player really sits there.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Research = require(Shared.Research)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

type Look = { name: string, icon: string, color: Color3, effect: string }
type NodeView = {
	node: Research.Node,
	button: TextButton,
	stroke: UIStroke,
	icon: TextLabel,
	value: TextLabel,
	cost: TextLabel,
	line: Frame,
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local CODE = { "G", "A", "T", "C" }
local BASES = { "A", "T", "G", "C" }
local BASE_COLORS = {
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
		effect = "bessere Chancen beim Fusionieren",
	},
	Speed = {
		name = "TEMPO",
		icon = "⚡",
		color = Color3.fromRGB(80, 225, 125),
		effect = "schneller laufen und trainieren",
	},
	Cargo = {
		name = "RAKETE",
		icon = "🚀",
		color = Color3.fromRGB(255, 160, 60),
		effect = "mehr Platz für DNA-Proben",
	},
}
local BOOT_LINES = {
	"DNA-Kern wird gestartet",
	"Reaktor verbunden",
	"Rakete gefunden",
	"Mutanten gezählt",
}
local CANVAS_WIDTH, CANVAS_HEIGHT = 360, 440 -- smallest size of the tree, phones scroll
local LEVELS = Research.ROWS + 1 -- the rows and the core

local MAX_ASPECT = 1.9 -- width of the picture compared to its height
local HELIX_DOTS = 26 -- per strand
local HELIX_COLORS = { COLORS.cyan, LOOKS.Luck.color }

local localPlayer = Players.LocalPlayer

local Computer = {}

local gui: ScreenGui
local root: CanvasGroup
local boot: Frame
local login: Frame
local desktop: Frame
local scroller: ScrollingFrame
local canvas: Frame
local core: Frame
local moneyLabel: TextLabel
local detailTitle: TextLabel
local detailText: TextLabel
local buyButton: TextButton
local codeSlots: { TextLabel } = {}
local codeHint: TextLabel
local context: InputContext
local totals: { [Research.Branch]: TextLabel } = {}
local views: { [string]: NodeView } = {}

local open = false
local session = 0 -- cancels the start sequence when the player gets up
local knowsCode = false
local typed: { string } = {}
local locked = false -- while a wrong or right code is shown
local selected: string? = nil

local function bonusText(branch: Research.Branch, value: number): string
	return if branch == "Cargo" then `+{value}` else `+{Ui.percent(value)}`
end

---------------------------------------------------------------------------
-- Upgrade tree

local function place(node: Research.Node): Vector2
	local column = (table.find(Research.BRANCHES, node.branch) :: number) - 0.5
	return Vector2.new(
		(column + node.side * 0.26) / #Research.BRANCHES,
		1 - (node.row + 0.5) / LEVELS
	)
end

local CORE_PLACE = Vector2.new(0.5, 1 - 0.5 / LEVELS)

-- Lines have to follow the size of the canvas, scale alone cannot turn them.
local function layout()
	local size = canvas.AbsoluteSize
	if size.X < 1 or size.Y < 1 then
		return
	end
	local nodeSize = math.clamp(size.Y / LEVELS * 0.8, 54, 110)
	core.Size = UDim2.fromOffset(nodeSize * 1.5, nodeSize * 0.9)
	for _, view in views do
		view.button.Size = UDim2.fromOffset(nodeSize, nodeSize)
		local parent = if view.node.needs then views[view.node.needs] else nil
		local from = (if parent then place(parent.node) else CORE_PLACE) * size
		local to = place(view.node) * size
		local way = to - from
		local middle = (from + to) / 2
		view.line.Position = UDim2.fromOffset(middle.X, middle.Y)
		view.line.Size = UDim2.fromOffset(way.Magnitude, 6)
		view.line.Rotation = math.deg(math.atan2(way.Y, way.X))
	end
end

local function refreshDetail(snapshot: Types.Snapshot)
	local node = if selected then Research.find(selected) else nil
	if not node then
		detailTitle.Text = "Wähle ein Upgrade"
		detailTitle.TextColor3 = COLORS.text
		detailText.Text = "Jeder Ast wächst nach oben. Das nächste Upgrade ist immer stärker."
		Ui.setButton(buyButton, false, "KAUFEN", COLORS.green)
		return
	end
	local look = LOOKS[node.branch]
	local state = Research.state(node, snapshot.research)
	detailTitle.Text = `{look.icon} {look.name} {bonusText(node.branch, node.value)}`
	detailTitle.TextColor3 = look.color
	detailText.Text = look.effect
	if state == "Owned" then
		Ui.setButton(buyButton, false, "GEKAUFT", COLORS.green)
	elseif state == "Locked" then
		Ui.setButton(buyButton, false, "Erst das darunter", COLORS.green)
	else
		local affordable = snapshot.money >= node.cost
		local text = if affordable
			then `KAUFEN {Ui.money(node.cost)} $`
			else `Kostet {Ui.money(node.cost)} $`
		Ui.setButton(buyButton, affordable, text, COLORS.green)
	end
end

local function refresh(snapshot: Types.Snapshot, previous: Types.Snapshot?)
	moneyLabel.Text = `{Ui.money(snapshot.money)} $`
	for branch, label in totals do
		local total = Research.total(branch, snapshot.research)
		label.Text = if branch == "Cargo"
			then `{Config.DNA_CAPACITY + total} Plätze`
			else (bonusText(branch, total):gsub(" ", "")) -- one line on phones
	end
	for id, view in views do
		local node, look = view.node, LOOKS[view.node.branch]
		local state = Research.state(node, snapshot.research)
		local affordable = state == "Open" and snapshot.money >= node.cost
		view.button.BackgroundColor3 = if state == "Owned"
			then look.color:Lerp(COLORS.background, 0.25)
			elseif state == "Open" then COLORS.raised
			else COLORS.surface
		view.stroke.Color = if id == selected
			then WHITE
			elseif state == "Locked" then COLORS.disabled
			else look.color
		view.stroke.Thickness = if id == selected then 4 elseif affordable then 3 else 2
		view.icon.Text = if state == "Locked" then "🔒" else look.icon
		view.value.TextColor3 = if state == "Locked" then COLORS.muted else COLORS.text
		view.cost.Text = if state == "Owned" then "✅" else `{Ui.money(node.cost)} $`
		view.cost.TextColor3 = if affordable
			then COLORS.gold
			elseif state == "Owned" then COLORS.text
			else COLORS.muted
		view.line.BackgroundColor3 = if state == "Owned"
			then look.color
			elseif state == "Open" then COLORS.muted
			else COLORS.disabled
		if state == "Owned" and previous and not previous.research[id] then
			Ui.popIn(view.button, 1.5)
		end
	end
	refreshDetail(snapshot)
end

local function choose(id: string)
	selected = id
	local snapshot = ClientState.get()
	if snapshot then
		refresh(snapshot, nil)
	end
end

local function buildNode(node: Research.Node)
	local look = LOOKS[node.branch]
	local at = place(node)
	local line = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.disabled,
		Parent = canvas,
	}, { Ui.round() })
	local stroke = Ui.stroke(look.color, 2)
	local button = Ui.new("TextButton", {
		Name = node.id,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(at.X, at.Y),
		Text = "",
		ZIndex = 2,
		Parent = canvas,
	}, { Ui.corner(16), stroke })
	local function text(size: number, y: number, height: number, content: string): TextLabel
		return Ui.label(content, size, {
			Position = UDim2.fromScale(0.06, y),
			Size = UDim2.fromScale(0.88, height),
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 3,
			Parent = button,
		})
	end
	views[node.id] = {
		node = node,
		button = button,
		stroke = stroke,
		icon = text(26, 0.07, 0.36, look.icon),
		value = text(18, 0.44, 0.28, bonusText(node.branch, node.value)),
		cost = text(13, 0.72, 0.22, ""),
		line = line,
	}
	button.Activated:Connect(function()
		choose(node.id)
	end)
end

local function buildDesktop()
	desktop = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		Parent = root,
	})
	local top = Ui.panel({
		Position = UDim2.fromScale(0.015, 0.02),
		Size = UDim2.fromScale(0.97, 0.1),
		Parent = desktop,
	}, COLORS.cyan)
	Ui.label("🧬 UPGRADE-BAUM", 30, {
		Position = UDim2.fromScale(0.015, 0.15),
		Size = UDim2.fromScale(0.4, 0.7),
		TextColor3 = COLORS.cyan,
		Parent = top,
	})
	moneyLabel = Ui.label("", 32, {
		Position = UDim2.fromScale(0.43, 0.15),
		Size = UDim2.fromScale(0.27, 0.7),
		TextColor3 = COLORS.gold,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = top,
	})
	Ui.button("AUFSTEHEN", COLORS.red, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.99, 0.5),
		Size = UDim2.fromScale(0.25, 0.76),
		Parent = top,
	}, function()
		Net.event("LeaveComputer"):FireServer()
	end)

	for index, branch in Research.BRANCHES do
		local look = LOOKS[branch]
		local head = Ui.panel({
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale((index - 0.5) / #Research.BRANCHES, 0.135),
			Size = UDim2.fromScale(0.3, 0.085),
			Parent = desktop,
		}, look.color)
		Ui.label(`{look.icon} {look.name}`, 26, {
			Position = UDim2.fromScale(0.04, 0.12),
			Size = UDim2.fromScale(0.5, 0.76),
			TextColor3 = look.color,
			Parent = head,
		})
		totals[branch] = Ui.label("", 26, {
			Position = UDim2.fromScale(0.55, 0.12),
			Size = UDim2.fromScale(0.41, 0.76),
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = head,
		})
	end

	scroller = Ui.new("ScrollingFrame", {
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromScale(0.015, 0.235),
		Size = UDim2.fromScale(0.97, 0.61),
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = COLORS.cyan,
		Parent = desktop,
	})
	canvas = Ui.new("Frame", { BackgroundTransparency = 1, Parent = scroller })
	core = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.violet,
		Position = UDim2.fromScale(CORE_PLACE.X, CORE_PLACE.Y),
		ZIndex = 2,
		Parent = canvas,
	}, { Ui.corner(18), Ui.stroke(WHITE, 3) })
	Ui.label("🧬 KERN", 20, {
		Position = UDim2.fromScale(0.08, 0.2),
		Size = UDim2.fromScale(0.84, 0.6),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
		Parent = core,
	})
	for _, node in Research.NODES do
		buildNode(node)
	end

	local bottom = Ui.panel({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0.015, 0.98),
		Size = UDim2.fromScale(0.97, 0.12),
		Parent = desktop,
	}, COLORS.violet)
	detailTitle = Ui.label("", 28, {
		Position = UDim2.fromScale(0.02, 0.1),
		Size = UDim2.fromScale(0.6, 0.44),
		Parent = bottom,
	})
	detailText = Ui.label("", 20, {
		Position = UDim2.fromScale(0.02, 0.54),
		Size = UDim2.fromScale(0.6, 0.36),
		TextColor3 = COLORS.muted,
		Parent = bottom,
	})
	buyButton = Ui.button("KAUFEN", COLORS.green, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.985, 0.5),
		Size = UDim2.fromScale(0.33, 0.74),
		Parent = bottom,
	}, function()
		if selected then
			Net.event("BuyResearch"):FireServer(selected)
		end
	end)

	local function resize()
		local size = scroller.AbsoluteSize
		local wanted =
			Vector2.new(math.max(size.X - 8, CANVAS_WIDTH), math.max(size.Y - 8, CANVAS_HEIGHT))
		canvas.Size = UDim2.fromOffset(wanted.X, wanted.Y)
		scroller.CanvasSize = UDim2.fromOffset(wanted.X, wanted.Y)
		layout()
	end
	scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	canvas:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	resize()
end

local function showDesktop()
	login.Visible = false
	boot.Visible = false
	desktop.Visible = true
	context.Enabled = false
	-- The tree starts at the bottom.
	scroller.CanvasPosition =
		Vector2.new((canvas.AbsoluteSize.X - scroller.AbsoluteSize.X) / 2, canvas.AbsoluteSize.Y)
	local snapshot = ClientState.get()
	if snapshot then
		if not selected then
			local cheapest = Research.cheapest(snapshot.research)
			selected = if cheapest then cheapest.id else nil
		end
		refresh(snapshot, nil)
	end
end

---------------------------------------------------------------------------
-- Password

local function showTyped()
	for index, slot in codeSlots do
		local base = typed[index]
		slot.Text = base or "?"
		slot.TextColor3 = if base then BASE_COLORS[base] else COLORS.disabled
	end
end

local function typeBase(base: string)
	if locked or not login.Visible or #typed >= #CODE then
		return
	end
	table.insert(typed, base)
	showTyped()
	Ui.popIn(codeSlots[#typed], 1.4)
	if #typed < #CODE then
		return
	end

	locked = true
	local mine = session
	local right = table.concat(typed) == table.concat(CODE)
	codeHint.Text = if right then "ZUGANG ERLAUBT" else "FALSCHER CODE"
	codeHint.TextColor3 = if right then COLORS.green else COLORS.red
	if not right then
		local home = login.Position
		for step = 1, 6 do
			login.Position = home + UDim2.fromOffset(if step % 2 == 0 then 12 else -12, 0)
			task.wait(0.05)
		end
		login.Position = home
	end
	task.wait(0.7)
	locked = false
	if mine ~= session then
		return
	end
	if right then
		knowsCode = true
		showDesktop()
	else
		table.clear(typed)
		showTyped()
		codeHint.Text = "Der Code steht auf dem Zettel."
		codeHint.TextColor3 = COLORS.muted
	end
end

local function buildLogin()
	login = Ui.panel({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.84),
		Visible = false,
		Parent = root,
	}, COLORS.cyan)
	Ui.sizeLimit(Vector2.new(260, 240), Vector2.new(560, 460)).Parent = login
	Ui.label("🧬 GALACTIC OS", 32, {
		Position = UDim2.fromScale(0.05, 0.04),
		Size = UDim2.fromScale(0.9, 0.13),
		TextColor3 = COLORS.cyan,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = login,
	})
	Ui.label("Gib den DNA-Code ein", 20, {
		Position = UDim2.fromScale(0.05, 0.18),
		Size = UDim2.fromScale(0.9, 0.09),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = login,
	})
	for index = 1, #CODE do
		codeSlots[index] = Ui.label("?", 44, {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = COLORS.surface,
			BackgroundTransparency = 0,
			Position = UDim2.fromScale(0.5 + (index - 2.5) * 0.17, 0.3),
			Size = UDim2.fromScale(0.145, 0.2),
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = login,
		})
		Ui.corner(12).Parent = codeSlots[index]
	end
	codeHint = Ui.label("", 17, {
		Position = UDim2.fromScale(0.05, 0.53),
		Size = UDim2.fromScale(0.9, 0.08),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = login,
	})
	for index, base in BASES do
		local button = Ui.button(base, (BASE_COLORS :: any)[base], {
			AnchorPoint = Vector2.new(0.5, 0),
			Name = base,
			Position = UDim2.fromScale(0.5 + (index - 2.5) * 0.2, 0.63),
			Size = UDim2.fromScale(0.175, 0.2),
			TextColor3 = COLORS.dark,
			Parent = login,
		}, function()
			typeBase(base)
		end)
		local limit = button:FindFirstChildOfClass("UITextSizeConstraint")
		if limit then
			limit.MaxTextSize = 40
		end
	end
	-- The same note sticks to the screen on the desk.
	local note = Ui.label("Code: G A T C", 17, {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 226, 90),
		BackgroundTransparency = 0,
		Position = UDim2.fromScale(0.32, 0.87),
		Rotation = -3,
		Size = UDim2.fromScale(0.42, 0.09),
		TextColor3 = COLORS.dark,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = login,
	})
	note.Name = "Note"
	Ui.button("Aufstehen", COLORS.raised, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(0.95, 0.86),
		Size = UDim2.fromScale(0.3, 0.1),
		Parent = login,
	}, function()
		Net.event("LeaveComputer"):FireServer()
	end)

	context = Instance.new("InputContext")
	context.Name = "ComputerCode"
	context.Enabled = false
	context.Priority = 3000
	context.Sink = true
	for _, base in BASES do
		local action = Instance.new("InputAction")
		action.Name = base
		action.Type = Enum.InputActionType.Bool
		local binding = Instance.new("InputBinding")
		binding.KeyCode = (Enum.KeyCode :: any)[base]
		binding.Parent = action
		action.Pressed:Connect(function()
			typeBase(base)
		end)
		action.Parent = context
	end
	context.Parent = ReplicatedStorage
end

---------------------------------------------------------------------------
-- Start

-- A lying DNA strand turns slowly in the background.
local helix: { { dots: { Frame }, rung: Frame } } = {}
local helixConnection: RBXScriptConnection? = nil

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

local bootLines: { TextLabel } = {}
local bootBar: Frame

local function buildBoot()
	boot = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = root,
	})
	Ui.label("🧬", 90, {
		Position = UDim2.fromScale(0.3, 0.14),
		Size = UDim2.fromScale(0.4, 0.2),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = boot,
	})
	Ui.label("GALACTIC OS", 54, {
		Position = UDim2.fromScale(0.1, 0.35),
		Size = UDim2.fromScale(0.8, 0.12),
		TextColor3 = COLORS.cyan,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = boot,
	})
	local track = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = COLORS.surface,
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.44, 0.03),
		Parent = boot,
	}, { Ui.round() })
	bootBar = Ui.new("Frame", {
		BackgroundColor3 = COLORS.cyan,
		Size = UDim2.fromScale(0, 1),
		Parent = track,
	}, { Ui.round() })
	for index in BOOT_LINES do
		bootLines[index] = Ui.label("", 18, {
			Position = UDim2.fromScale(0.28, 0.58 + index * 0.05),
			Size = UDim2.fromScale(0.44, 0.045),
			TextColor3 = COLORS.green,
			Parent = boot,
		})
	end
end

local function runBoot(mine: number)
	-- Shorter once the player knows it.
	local pause = if knowsCode then 0.12 else 0.4
	bootBar.Size = UDim2.fromScale(0, 1)
	for _, label in bootLines do
		label.Text = ""
	end
	for index, text in BOOT_LINES do
		bootLines[index].Text = `> {text} ... OK`
		TweenService
			:Create(
				bootBar,
				TweenInfo.new(pause),
				{ Size = UDim2.fromScale(index / #BOOT_LINES, 1) }
			)
			:Play()
		task.wait(pause)
		if mine ~= session then
			return
		end
	end
	task.wait(0.2)
	if mine ~= session then
		return
	end
	boot.Visible = false
	if knowsCode then
		showDesktop()
		return
	end
	table.clear(typed)
	locked = false
	showTyped()
	codeHint.Text = "Der Code steht auf dem Zettel."
	codeHint.TextColor3 = COLORS.muted
	login.Visible = true
	context.Enabled = true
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
	boot.Visible, login.Visible, desktop.Visible = true, false, false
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
	helixConnection = RunService.PreRender:Connect(turnHelix)
	TweenService:Create(root, Ui.FAST, { GroupTransparency = 0 }):Play()
	runBoot(mine)
end

local function getUp()
	session += 1
	gui.Enabled = false
	context.Enabled = false
	if helixConnection then
		helixConnection:Disconnect()
		helixConnection = nil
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
	buildLogin()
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
