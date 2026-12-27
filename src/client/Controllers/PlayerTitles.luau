--!strict
-- The title above the head of every player; the higher, the more it shines. See Shared.Titles.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = require(Shared.Contract)
local Titles = require(Shared.Titles)
local Ui = require(script.Parent.Parent.Ui)

type Sign = { gui: BillboardGui, gradient: UIGradient, line: UIGradient, rank: number }

local WHITE = Color3.new(1, 1, 1)
local MAX_DISTANCE = 130
local MOST_PIXELS = Vector2.new(330, 46)
local FLOWING = 5 -- from this rank on the colours run through the letters
local SPARKLING = 6

local PlayerTitles = {}

local signs: { [Player]: Sign } = {}

local function sequence(colors: { Color3 }, closed: boolean): ColorSequence
	local list = table.clone(colors)
	if closed then
		table.insert(list, colors[1]) -- so that it can run in circles
	end
	local points: { ColorSequenceKeypoint } = {}
	for index, color in list do
		points[index] = ColorSequenceKeypoint.new((index - 1) / (#list - 1), color)
	end
	return ColorSequence.new(points)
end

local function clear(player: Player)
	local sign = signs[player]
	if sign then
		signs[player] = nil
		sign.gui:Destroy()
	end
end

local function sparkle(head: BasePart, gui: BillboardGui, title: Titles.Title)
	local spot = Instance.new("Attachment")
	spot.Name = "TitleSparks"
	spot.Position = Vector3.new(0, 3, 0)
	spot.Parent = head
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = sequence(title.colors, false)
	sparks.LightEmission = 1
	sparks.Rate = (title.rank - SPARKLING + 1) * 4
	sparks.Lifetime = NumberRange.new(0.6, 1.1)
	sparks.Speed = NumberRange.new(0.6, 1.8)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.4, 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Parent = spot
	gui.Destroying:Once(function()
		spot:Destroy()
	end)
end

local function show(player: Player)
	clear(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return
	end
	local rebirths = player:GetAttribute(Contract.REBIRTHS)
	local title = Titles.of(if typeof(rebirths) == "number" then rebirths else 0)
	local rank = title.rank
	local size = 1 + rank * 0.07

	local gui: BillboardGui = Ui.new("BillboardGui", {
		Name = "PlayerTitle",
		Adornee = head,
		LightInfluence = 0,
		MaxDistance = MAX_DISTANCE,
		ResetOnSpawn = false,
		Size = UDim2.fromScale(6.6 * size, 0.95 * size),
		StudsOffsetWorldSpace = Vector3.new(0, 2.1 + size * 0.5, 0),
		Parent = head,
	})
	local gradient = Ui.new("UIGradient", {
		Color = sequence(title.colors, rank >= FLOWING),
		Rotation = if rank >= FLOWING then 0 else 90,
	})
	local line = Ui.new("UIGradient", { Color = sequence(title.colors, true) })
	-- The first ones are plain words, later ones get a plate with a shining frame.
	local plate = Ui.new("Frame", {
		BackgroundColor3 = Color3.fromRGB(12, 12, 28),
		BackgroundTransparency = if rank >= 3 then 0.3 else 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.94),
		Size = UDim2.fromScale(0.96, 0.88),
		Parent = gui,
	}, {
		Ui.new("UICorner", { CornerRadius = UDim.new(0.35, 0) }),
		-- The own head is close to the camera; the title must not cover the screen.
		Ui.new("UISizeConstraint", { MaxSize = MOST_PIXELS }),
	})
	if rank >= 3 then
		Ui.new("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = WHITE,
			Thickness = 1.5 + rank * 0.15,
			Parent = plate,
		}, { line })
	end
	local text = Ui.label(`{title.icon} {title.name} {title.icon}`, 100, {
		Font = if rank >= 4 then Enum.Font.GothamBlack else Enum.Font.GothamBold,
		Position = UDim2.fromScale(0.04, 0.12),
		Size = UDim2.fromScale(0.92, 0.76),
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = plate,
	})
	gradient.Parent = text
	Ui.new("UIStroke", {
		Color = title.colors[#title.colors]:Lerp(Color3.new(), 0.8),
		Thickness = 2,
		Parent = text,
	})
	if rank >= SPARKLING then
		sparkle(head, gui, title)
	end
	signs[player] = { gui = gui, gradient = gradient, line = line, rank = rank }
end

local function watch(player: Player)
	local function onCharacter(character: Model)
		if character:WaitForChild("Head", 10) and player.Character == character then
			show(player)
		end
	end
	player.CharacterAdded:Connect(onCharacter)
	player:GetAttributeChangedSignal(Contract.REBIRTHS):Connect(function()
		show(player)
	end)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

function PlayerTitles.start()
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(clear)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	RunService.PreRender:Connect(function()
		local time = os.clock()
		for _, sign in signs do
			if sign.rank >= FLOWING then
				sign.gradient.Offset = Vector2.new(math.sin(time * 1.1) * 0.45, 0)
			end
			if sign.rank >= 3 then
				sign.line.Rotation = time * 70 % 360
			end
		end
	end)
end

return PlayerTitles
