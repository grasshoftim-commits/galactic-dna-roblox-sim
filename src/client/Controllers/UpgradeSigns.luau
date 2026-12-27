--!strict
-- Draws the LED signs at the upgrade buttons and the screens of the control panels: dot-matrix
-- text, a running chain of lights or blinking lamps, and the state in colour. On the own signs green means affordable, red too expensive, gold finished.
-- Signs far away are not touched.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local Ui = require(script.Parent.Parent.Ui)

local VISIBLE_DISTANCE = 110
local STEP = 0.12 -- seconds between two steps of the chain
local PIXELS = 40 -- per stud
local PANEL_PIXELS = 64 -- the small screens are read from close by
local GRID = 5 -- pixels from one dot to the next
local PHASES = 3 -- every third light of the chain is on
local SWAP_STEPS = 16 -- level and name of the next look take turns on the middle line
local BLINK_STEPS = 4 -- a lamp of a panel changes at most this often
local BRIGHTNESS = 1.9

local GREEN = Color3.fromRGB(60, 255, 90)
local RED = Color3.fromRGB(255, 70, 40)
local GOLD = Color3.fromRGB(255, 205, 50)
local CYAN = Color3.fromRGB(70, 220, 255)
local WHITE = Color3.new(1, 1, 1)
local PANEL = Color3.fromRGB(6, 8, 14)

type Face = {
	title: TextLabel,
	level: TextLabel,
	price: TextLabel,
	coming: TextLabel?, -- only panels have a line of its own for the next look
	chain: { Frame }, -- one layer per phase, none on panels
	lamps: { Frame },
}

type Sign = {
	model: Model,
	at: Vector3, -- looking it up again and again is slow
	faces: { Face },
	status: { BasePart },
	arrows: { { BasePart } }, -- empty on panels
	blinkers: { { part: BasePart, color: Color3 } }, -- little lamps of a panel
	color: Color3?,
	ready: boolean, -- affordable: the price blinks
	key: string, -- what is on the screen
	lines: { string }, -- of the middle line
}

local localPlayer = Players.LocalPlayer

local UpgradeSigns = {}

local signs: { [Model]: Sign } = {}

local function frame(parent: Instance, position: UDim2, size: UDim2, color: Color3): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.Position = position
	f.Size = size
	f.BackgroundColor3 = color
	f.Parent = parent
	return f
end

local function text(parent: Instance, y: number, height: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Position = UDim2.fromScale(0.5, y)
	label.Size = UDim2.fromScale(0.9, height)
	label.Font = Enum.Font.Arcade
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = ""
	label.Parent = parent
	return label
end

-- Neon parts shine brighter than their colour.
local function neon(color: Color3): Color3
	return Color3.new(color.R ^ 1.6 * 0.6, color.G ^ 1.6 * 0.6, color.B ^ 1.6 * 0.6)
end

local function newGui(side: Enum.NormalId, pixels: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Led"
	gui.Face = side
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixels
	gui.LightInfluence = 0
	gui.Brightness = BRIGHTNESS
	gui.MaxDistance = VISIBLE_DISTANCE + 40
	return gui
end

-- Dark lines cut the letters into dots.
local function drawGrid(back: Frame, width: number, height: number)
	local function line(position: UDim2, size: UDim2)
		local dark = frame(back, position, size, PANEL)
		dark.BackgroundTransparency = 0.45
		dark.ZIndex = 3
	end
	for x = GRID, width - 1, GRID do
		line(UDim2.fromOffset(x, 0), UDim2.new(0, 1, 1, 0))
	end
	for y = GRID, height - 1, GRID do
		line(UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, 1))
	end
end

-- Everything at once on the small screen of a control panel.
local function drawPanel(screen: BasePart): Face
	local gui = newGui(Enum.NormalId.Front, PANEL_PIXELS)
	local back = frame(gui, UDim2.new(), UDim2.fromScale(1, 1), PANEL)
	local title = text(back, 0.05, 0.19, WHITE)
	local level = text(back, 0.27, 0.17, CYAN)
	local price = text(back, 0.46, 0.29, GREEN)
	local coming = text(back, 0.79, 0.16, WHITE)
	drawGrid(back, screen.Size.X * PANEL_PIXELS, screen.Size.Y * PANEL_PIXELS)
	gui.Parent = screen
	return {
		title = title,
		level = level,
		price = price,
		coming = coming,
		chain = {},
		lamps = {},
	}
end

local function drawFace(screen: BasePart, side: Enum.NormalId): Face
	local gui = newGui(side, PIXELS)
	local width, height = screen.Size.X * PIXELS, screen.Size.Y * PIXELS
	local back = frame(gui, UDim2.new(), UDim2.fromScale(1, 1), PANEL)

	local title = text(back, 0.09, 0.27, WHITE)
	local level = text(back, 0.39, 0.18, CYAN)
	local price = text(back, 0.6, 0.32, GREEN)

	drawGrid(back, width, height)

	-- Chain of lights around the edge. Every phase is one layer, so that a step is just a switch.
	local chain, lamps = {}, {}
	for phase = 1, PHASES do
		local layer = frame(back, UDim2.new(), UDim2.fromScale(1, 1), PANEL)
		layer.BackgroundTransparency = 1
		layer.ZIndex = 4
		chain[phase] = layer
	end
	local size = 9
	local across = math.round(width / 16)
	local down = math.round(height / 16)
	local function lamp(index: number, x: number, y: number)
		local spot = UDim2.fromOffset(x * (width - size - 6) + 3, y * (height - size - 6) + 3)
		local area = UDim2.fromOffset(size, size)
		local dim = frame(back, spot, area, Color3.fromRGB(45, 48, 62))
		dim.ZIndex = 3
		local bright = frame(chain[index % PHASES + 1], spot, area, WHITE)
		bright.ZIndex = 5
		for _, dot in { dim, bright } do
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(1, 0)
			corner.Parent = dot
		end
		table.insert(lamps, bright)
	end
	for i = 0, across - 1 do
		lamp(i, i / across, 0)
		lamp(across + down + i, 1 - i / across, 1)
	end
	for i = 0, down - 1 do
		lamp(across + i, 1, i / down)
		lamp(across * 2 + down + i, 0, 1 - i / down)
	end
	gui.Parent = screen
	return {
		title = title,
		level = level,
		price = price,
		coming = nil,
		chain = chain,
		lamps = lamps,
	}
end

local function paint(sign: Sign, color: Color3)
	if sign.color == color then
		return
	end
	sign.color = color
	local glow = neon(color)
	for _, part in sign.status do
		part.Color = glow
	end
	for _, face in sign.faces do
		face.price.TextColor3 = color
		for _, lamp in face.lamps do
			lamp.BackgroundColor3 = color
		end
	end
end

local function refresh(sign: Sign)
	local model = sign.model
	local level = model:GetAttribute("Level")
	local cost = model:GetAttribute("Cost")
	local coming = model:GetAttribute("Next")
	local title = model:GetAttribute("Title")
	local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
	local own = prompt ~= nil and prompt:GetAttribute("OwnerUserId") == localPlayer.UserId
	local snapshot = ClientState.get()

	local color = CYAN
	local ready = false
	if typeof(cost) ~= "number" then
		color = GOLD
	elseif own and snapshot then
		ready = snapshot.money >= cost
		color = if ready then GREEN else RED
	end
	sign.ready = ready
	paint(sign, color)

	local key = `{title}|{level}|{cost}|{coming}`
	if key == sign.key or typeof(level) ~= "number" then
		return
	end
	sign.key = key
	local upgradable = typeof(cost) == "number"
	local compact = model:GetAttribute("Compact") == true
	if compact and upgradable then
		sign.lines = { `STUFE {level} > {level + 1}` }
	else
		sign.lines = { `STUFE {if upgradable then level + 1 else level}` }
	end
	if typeof(coming) == "string" and not compact then
		table.insert(sign.lines, coming)
	end
	for _, face in sign.faces do
		face.title.Text = string.upper(tostring(title))
		if face.coming then
			face.coming.Text = if typeof(coming) == "string" then `NEU: {coming}` else ""
		end
		if typeof(cost) == "number" then
			face.price.Text = `{(string.gsub(Ui.money(cost), ",0", ""))} $`
		else
			face.price.Text = "MAX"
		end
	end
end

local function animate(sign: Sign, step: number)
	local line = sign.lines[step // SWAP_STEPS % math.max(#sign.lines, 1) + 1] or ""
	for _, face in sign.faces do
		face.level.Text = line
		for phase, layer in face.chain do
			layer.Visible = phase == step % PHASES + 1
		end
		-- Ready to buy: the price flashes now and then.
		face.price.TextTransparency = if sign.ready and step % 10 < 2 then 0.7 else 0
	end
	for index, arrow in sign.arrows do
		local lit = step // 2 % 4 == index
		for _, part in arrow do
			part.Transparency = if lit then 0 else 0.65
			part.Color = neon(if lit then WHITE else sign.color or CYAN)
		end
	end
	if step % BLINK_STEPS == 0 then
		for index, lamp in sign.blinkers do
			-- Every lamp has its own rhythm.
			local lit = (step // BLINK_STEPS + index * 2) % (3 + index % 3) > 0
			lamp.part.Color = if lit then lamp.color else lamp.color:Lerp(PANEL, 0.8)
		end
	end
end

local function draw(sign: Sign): boolean
	local screen = sign.model:FindFirstChild("Screen")
	if not screen or not screen:IsA("BasePart") then
		return false -- not streamed in yet
	end
	for _, piece in sign.model:GetChildren() do
		if piece:IsA("BasePart") then
			local index = tonumber(string.match(piece.Name, "^Arrow(%d)$"))
			if index and sign.arrows[index] then
				table.insert(sign.arrows[index], piece)
			elseif piece.Name == "Status" then
				table.insert(sign.status, piece)
			elseif piece.Name == "Lamp" then
				table.insert(sign.blinkers, { part = piece, color = piece.Color })
			end
		end
	end
	if sign.model:GetAttribute("Compact") then
		sign.faces = { drawPanel(screen) }
	else
		sign.faces = { drawFace(screen, Enum.NormalId.Front), drawFace(screen, Enum.NormalId.Back) }
	end
	return true
end

local function onAdded(instance: Instance)
	if instance:IsA("Model") and not signs[instance] then
		signs[instance] = {
			model = instance,
			at = instance:GetPivot().Position,
			faces = {},
			status = {},
			arrows = { {}, {}, {} },
			blinkers = {},
			color = nil,
			ready = false,
			key = "",
			lines = {},
		}
	end
end

function UpgradeSigns.start()
	CollectionService:GetInstanceAddedSignal(Contract.TAG_UPGRADE):Connect(onAdded)
	CollectionService:GetInstanceRemovedSignal(Contract.TAG_UPGRADE):Connect(function(instance)
		signs[instance :: Model] = nil
	end)
	for _, instance in CollectionService:GetTagged(Contract.TAG_UPGRADE) do
		onAdded(instance)
	end

	local step = 0
	while true do
		task.wait(STEP)
		step += 1
		local camera = Workspace.CurrentCamera
		if not camera then
			continue
		end
		local eye = camera.CFrame.Position
		for _, sign in signs do
			if (sign.at - eye).Magnitude > VISIBLE_DISTANCE then
				continue
			end
			if #sign.faces > 0 or draw(sign) then
				refresh(sign)
				animate(sign, step)
			end
		end
	end
end

return UpgradeSigns
