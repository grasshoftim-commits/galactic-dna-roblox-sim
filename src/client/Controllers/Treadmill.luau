--!strict
-- Treadmill: moving belts for everyone, running animation and timing game for the local player.
-- The server checks every press with the same formula, see TrainingLogic.

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Research = require(Shared.Research)
local Balance = require(Shared.Util.Balance)
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local Contract = require(Shared.Contract)
local Net = require(Shared.Net)
local TrainingLogic = require(Shared.Util.TrainingLogic)
local Sfx = require(script.Parent.Parent.Sfx)
local Ui = require(script.Parent.Parent.Ui)

local COLORS = Ui.COLORS
local BELT_HALF = 4.85 -- stripes wrap around at this distance from the middle
local BELT_SPEED = 14
local VISIBLE_DISTANCE = 150
local SHOUT_SECONDS = 3
local STEP_OFF_SECONDS = 0.25 -- walking this long leaves the treadmill
local GRACE_SECONDS = 0.6 -- ignores the walking input that brought the player here

local localPlayer = Players.LocalPlayer

local Treadmill = {}

type Belt = { level: number, connection: RBXScriptConnection }

local belts: { [Model]: Belt } = {}
local nextJump = 0 -- when the lightning changes its shape again
local since: number? = nil -- server time at which the local training began
local track: AnimationTrack? = nil
local lastSweep = -1
local walkingFor = 0
local gain = 1 -- of the own treadmill in a second

local context: InputContext
local gui: ScreenGui
local shouts: ScreenGui
local speedLabel: TextLabel
local feedback: TextLabel
local bar: Frame
local target: Frame
local marker: Frame
local pressButton: TextButton

local function levelOf(model: Model): number
	local level = model:GetAttribute("Level")
	return if typeof(level) == "number" then level else 1
end

-- Shock wave and sparks, bigger with every level.
local function celebrate(model: Model, level: number)
	local stripe = model:FindFirstChild("Stripe")
	local color = if stripe and stripe:IsA("BasePart") then stripe.Color else COLORS.green
	local ball = Instance.new("Part")
	ball.Shape = Enum.PartType.Ball
	ball.Material = Enum.Material.Neon
	ball.Color = color
	ball.Size = Vector3.one * 2
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CastShadow = false
	ball.Transparency = 0.2
	ball.CFrame = model:GetPivot() * CFrame.new(0, 4, 0)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 8
	light.Range = 40
	light.Parent = ball
	local sparks = Instance.new("ParticleEmitter")
	sparks.Enabled = false
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	sparks.LightEmission = 1
	sparks.Lifetime = NumberRange.new(0.6, 1.3)
	sparks.Speed = NumberRange.new(14, 26)
	sparks.Drag = 2
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Size = NumberSequence.new(1.5, 0)
	sparks.Parent = ball
	ball.Parent = Workspace
	sparks:Emit(20 + level * 5)
	local info = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local size = Vector3.one * (14 + level * 0.6)
	TweenService:Create(ball, info, { Size = size, Transparency = 1 }):Play()
	TweenService:Create(light, info, { Brightness = 0 }):Play()
	Debris:AddItem(ball, 1.6)
end

local function onBeltAdded(instance: Instance)
	if not instance:IsA("Model") or belts[instance] then
		return
	end
	belts[instance] = {
		level = levelOf(instance),
		connection = instance:GetAttributeChangedSignal("Level"):Connect(function()
			local belt, level = belts[instance], levelOf(instance)
			if belt and level > belt.level then
				celebrate(instance, level)
			end
			if belt then
				belt.level = level
			end
		end),
	}
end

local function onBeltRemoved(instance: Instance)
	local belt = belts[instance :: Model]
	if belt then
		belt.connection:Disconnect()
		belts[instance :: Model] = nil
	end
end

-- Lightning jumps between random curves, a few times per second.
local function moveArcs()
	local camera = Workspace.CurrentCamera
	local now = os.clock()
	if not camera or now < nextJump then
		return
	end
	nextJump = now + 0.07
	for model in belts do
		local skin = model:FindFirstChild("Skin")
		local anchor = skin and skin:FindFirstChild("Anchor")
		local distance = (model:GetPivot().Position - camera.CFrame.Position).Magnitude
		if not anchor or distance > VISIBLE_DISTANCE then
			continue
		end
		for _, child in anchor:GetChildren() do
			if child:IsA("Beam") then
				child.Enabled = math.random() < 0.8
				child.CurveSize0 = (math.random() - 0.5) * 7
				child.CurveSize1 = (math.random() - 0.5) * 7
				child.Width0 = 0.15 + math.random() * 0.35
			end
		end
	end
end

local function moveBelts(dt: number)
	local camera = Workspace.CurrentCamera
	for model in belts do
		if not model:GetAttribute("Active") or not camera then
			continue
		end
		local speed = BELT_SPEED * (1 + 0.05 * (levelOf(model) - 1))
		local pivot = model:GetPivot()
		if (pivot.Position - camera.CFrame.Position).Magnitude > VISIBLE_DISTANCE then
			continue
		end
		for _, child in model:GetChildren() do
			if child.Name == "Stripe" and child:IsA("BasePart") then
				local offset = pivot:ToObjectSpace(child.CFrame)
				local z = offset.Z + speed * dt
				if z > BELT_HALF then
					z -= BELT_HALF * 2
				end
				child.CFrame = pivot * CFrame.new(offset.X, offset.Y, z)
			end
		end
	end
end

local function playRun(walkSpeed: number)
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	local animate = character and character:FindFirstChild("Animate")
	local run = animate and animate:FindFirstChild("run")
	local animation = run and run:FindFirstChildOfClass("Animation")
	if animator and animation then
		local created = animator:LoadAnimation(animation)
		created.Looped = true
		created.Priority = Enum.AnimationPriority.Action
		created:Play(0.2)
		created:AdjustSpeed(walkSpeed / 16)
		track = created
	end
end

-- Big text in the middle of the screen. It bounces in, floats upwards and is gone after 3 seconds.
local function shout(text: string, color: Color3, at: UDim2, size: UDim2, maxSize: number)
	local label = Ui.label(text, maxSize, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Font = Enum.Font.GothamBlack,
		Position = at,
		Size = size,
		TextColor3 = color,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = shouts,
	})
	local rim = Ui.new("UIStroke", { Color = COLORS.dark, Thickness = 4, Parent = label })
	Ui.popIn(label, 0.3)
	local up = at - UDim2.fromScale(0, 0.2)
	local rise = TweenInfo.new(SHOUT_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	TweenService:Create(label, rise, { Position = up }):Play()
	local linear, out = Enum.EasingStyle.Linear, Enum.EasingDirection.Out
	local fade = TweenInfo.new(0.6, linear, out, 0, false, SHOUT_SECONDS - 0.6)
	TweenService:Create(label, fade, { TextTransparency = 1 }):Play()
	TweenService:Create(rim, fade, { Transparency = 1 }):Play()
	Debris:AddItem(label, SHOUT_SECONDS + 0.1)
end

local side = 1
local function onGain(amount: number)
	-- A little to the left and right in turn, so that the numbers do not cover each other.
	side = -side
	local at = UDim2.fromScale(0.5 + side * (0.02 + math.random() * 0.05), 0.5)
	shout(`+{Ui.money(amount)}`, COLORS.cyan, at, UDim2.fromScale(0.3, 0.11), 64)
	Sfx.play("plop", 0.95 + math.random() * 0.15)
end

local function showVerdict(hit: boolean)
	for _, old in shouts:GetChildren() do
		if old.Name == "Verdict" then
			old:Destroy()
		end
	end
	local text = if hit then `PERFEKT!  +{Ui.money(Config.TRAIN_HIT_BONUS * gain)}` else "DANEBEN!"
	local color = if hit then COLORS.green else COLORS.red
	shout(text, color, UDim2.fromScale(0.5, 0.33), UDim2.fromScale(0.8, 0.19), 110)
	local last = shouts:GetChildren()
	last[#last].Name = "Verdict"
	Sfx.play(if hit then "perfect" else "fail")
end

local function showFeedback(text: string, color: Color3)
	feedback.Text = text
	feedback.TextColor3 = color
	Ui.popIn(feedback, 0.5)
end

local function press()
	local began = since
	if not began then
		return
	end
	local seconds = Workspace:GetServerTimeNow() - began
	local sweep = TrainingLogic.sweep(seconds)
	if seconds < 0 or sweep <= lastSweep then
		return -- one attempt per sweep, like on the server
	end
	lastSweep = sweep
	Net.event("TrainPress"):FireServer(seconds)
	local hit = TrainingLogic.isHit(seconds)
	showVerdict(hit)
	marker.BackgroundColor3 = if hit then COLORS.green else COLORS.red
	TweenService:Create(marker, TweenInfo.new(0.5), { BackgroundColor3 = COLORS.text }):Play()
end

local function setTraining(began: number?, speed: number, boost: number)
	if began == since then
		return
	end
	since = began
	lastSweep = -1
	walkingFor = 0
	gui.Enabled = began ~= nil
	context.Enabled = began ~= nil
	if track then
		track:Stop(0.2)
		track:Destroy()
		track = nil
	end
	if began then
		showFeedback("Drücke, wenn der Zeiger im grünen Feld ist!", COLORS.muted)
		playRun(Balance.walkSpeed(speed, boost))
	end
end

local function update(dt: number)
	moveBelts(dt)
	moveArcs()

	local began = since
	if not began then
		return
	end
	local seconds = math.max(0, Workspace:GetServerTimeNow() - began)
	marker.Position = UDim2.fromScale(TrainingLogic.marker(seconds), 0.5)
	target.Position = UDim2.fromScale(TrainingLogic.target(TrainingLogic.sweep(seconds)), 0.5)
	target.BackgroundTransparency = if TrainingLogic.sweep(seconds) <= lastSweep then 0.7 else 0

	-- Walking away steps off, on every device.
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and seconds > GRACE_SECONDS and humanoid.MoveDirection.Magnitude > 0.3 then
		walkingFor += dt
		if walkingFor >= STEP_OFF_SECONDS then
			walkingFor = -1 -- ask again in a second if there is no answer
			Net.event("TrainStop"):FireServer()
		end
	else
		walkingFor = math.min(walkingFor, 0)
	end
end

local function buildGui()
	gui = Ui.screen("Training", 18)
	gui.Enabled = false
	shouts = Ui.screen("TrainingShouts", 19)
	local panel = Ui.panel({
		AnchorPoint = Vector2.new(0.5, 1),
		Active = true,
		Position = UDim2.new(0.5, 0, 1, -14),
		Parent = gui,
	}, COLORS.green)
	Ui.sizeLimit(Vector2.new(280, 190), Vector2.new(760, 290)).Parent = panel
	Ui.onOrientation(gui, function(portrait)
		panel.Size = if portrait then UDim2.fromScale(0.96, 0.32) else UDim2.fromScale(0.6, 0.4)
	end)

	speedLabel = Ui.label("", 24, {
		Position = UDim2.fromScale(0.04, 0.05),
		Size = UDim2.fromScale(0.92, 0.16),
		TextColor3 = COLORS.cyan,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = panel,
	})
	bar = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
		Position = UDim2.fromScale(0.05, 0.26),
		Size = UDim2.fromScale(0.9, 0.2),
		Parent = panel,
	}, { Ui.round() })
	Ui.neon(bar, COLORS.cyan, 2, 8)
	target = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.green,
		Size = UDim2.fromScale(Config.TRAIN_TARGET_WIDTH, 1),
		Parent = bar,
	}, {
		Ui.corner(6),
		Ui.new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 160, 120)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 160, 120)),
			}),
		}),
	})
	marker = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.text,
		Size = UDim2.new(0, 10, 1.4, 0),
		ZIndex = 2,
		Parent = bar,
	}, { Ui.round() })
	Ui.neon(marker, COLORS.text, 1.5, 10)
	feedback = Ui.label("", 20, {
		Position = UDim2.fromScale(0.04, 0.5),
		Size = UDim2.fromScale(0.92, 0.14),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = panel,
	})
	pressButton = Ui.button("JETZT!", COLORS.green, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0.05, 0.95),
		Size = UDim2.fromScale(0.58, 0.28),
		Parent = panel,
	})
	Ui.leds(panel, COLORS.green)
	Ui.leds(pressButton, COLORS.gold)
	Ui.button("Absteigen", COLORS.orange, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(0.95, 0.95),
		Size = UDim2.fromScale(0.29, 0.28),
		Parent = panel,
	}, function()
		Net.event("TrainStop"):FireServer()
	end)

	local function updateText()
		pressButton.Text = if UserInputService.PreferredInput
				== Enum.PreferredInput.KeyboardAndMouse
			then "JETZT! (Leertaste)"
			else "JETZT!"
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updateText)
	updateText()
end

-- Only active while training; sinks the keys, so the space bar does not jump off the belt.
local function buildInput()
	context = Instance.new("InputContext")
	context.Name = "Training"
	context.Enabled = false
	context.Priority = 3000
	context.Sink = true
	local action = Instance.new("InputAction")
	action.Name = "Press"
	action.Type = Enum.InputActionType.Bool
	for _, keyCode in { Enum.KeyCode.Space, Enum.KeyCode.ButtonA } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = keyCode
		binding.Parent = action
	end
	local touch = Instance.new("InputBinding")
	touch.UIButton = pressButton
	touch.Parent = action
	action.Pressed:Connect(press)
	action.Parent = context
	context.Parent = ReplicatedStorage
end

function Treadmill.init()
	buildGui()
	buildInput()
end

function Treadmill.start()
	CollectionService:GetInstanceAddedSignal(Contract.TAG_TREADMILL):Connect(onBeltAdded)
	CollectionService:GetInstanceRemovedSignal(Contract.TAG_TREADMILL):Connect(onBeltRemoved)
	for _, instance in CollectionService:GetTagged(Contract.TAG_TREADMILL) do
		onBeltAdded(instance)
	end

	ClientState.observe(function(snapshot)
		local boost = Research.speed(snapshot.research)
		gain = Balance.trainGain(snapshot.treadmillLevel, boost)
		setTraining(snapshot.trainingSince, snapshot.speed, boost)
		speedLabel.Text =
			`Tempo: {Ui.money(snapshot.speed)}  |  Laufband Stufe {snapshot.treadmillLevel}`
	end)
	Net.event("TrainGain").OnClientEvent:Connect(onGain)
	RunService.PreRender:Connect(update)
end

return Treadmill
