--!strict
-- Treadmill: moving belts for everyone, running animation and timing game for the local player.
-- The server checks every press with the same formula, see TrainingLogic.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local Contract = require(Shared.Contract)
local Net = require(Shared.Net)
local TrainingLogic = require(Shared.Util.TrainingLogic)
local Ui = require(script.Parent.Parent.Ui)

local COLORS = Ui.COLORS
local BELT_HALF = 4.85 -- stripes wrap around at this distance from the middle
local BELT_SPEED = 14
local VISIBLE_DISTANCE = 150
local STEP_OFF_SECONDS = 0.25 -- walking this long leaves the treadmill
local GRACE_SECONDS = 0.6 -- ignores the walking input that brought the player here

local localPlayer = Players.LocalPlayer

local Treadmill = {}

local belts: { [Model]: boolean } = {}
local since: number? = nil -- server time at which the local training began
local track: AnimationTrack? = nil
local lastSweep = -1
local walkingFor = 0
local multiplier = 1 -- of the own treadmill

local context: InputContext
local gui: ScreenGui
local speedLabel: TextLabel
local feedback: TextLabel
local bar: Frame
local target: Frame
local marker: Frame
local pressButton: TextButton

local function onBeltAdded(instance: Instance)
	if instance:IsA("Model") then
		belts[instance] = true
	end
end

local function moveBelts(dt: number)
	local camera = Workspace.CurrentCamera
	for model in belts do
		if not model:GetAttribute("Active") or not camera then
			continue
		end
		local level = model:GetAttribute("Level")
		local speed = BELT_SPEED
			* (1 + 0.15 * ((if typeof(level) == "number" then level else 1) - 1))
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
	if hit then
		showFeedback(`Perfekt! +{Config.TRAIN_HIT_BONUS * multiplier}`, COLORS.green)
	else
		showFeedback("Daneben!", COLORS.red)
	end
	marker.BackgroundColor3 = if hit then COLORS.green else COLORS.red
	TweenService:Create(marker, TweenInfo.new(0.5), { BackgroundColor3 = COLORS.text }):Play()
end

local function setTraining(began: number?, speed: number)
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
		playRun(Balance.walkSpeed(speed))
	end
end

local function update(dt: number)
	moveBelts(dt)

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
	local panel = Ui.panel({
		AnchorPoint = Vector2.new(0.5, 1),
		Active = true,
		Position = UDim2.new(0.5, 0, 1, -14),
		Parent = gui,
	}, COLORS.green)
	Ui.sizeLimit(Vector2.new(250, 150), Vector2.new(460, 170)).Parent = panel
	Ui.onOrientation(gui, function(portrait)
		panel.Size = if portrait then UDim2.fromScale(0.94, 0.25) else UDim2.fromScale(0.42, 0.4)
	end)

	speedLabel = Ui.label("", 18, {
		Position = UDim2.fromScale(0.04, 0.05),
		Size = UDim2.fromScale(0.92, 0.16),
		TextColor3 = COLORS.cyan,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = panel,
	})
	bar = Ui.new("Frame", {
		BackgroundColor3 = COLORS.surface,
		Position = UDim2.fromScale(0.05, 0.26),
		Size = UDim2.fromScale(0.9, 0.17),
		Parent = panel,
	}, { Ui.round(), Ui.stroke(COLORS.raised, 2) })
	target = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.green,
		Size = UDim2.fromScale(Config.TRAIN_TARGET_WIDTH, 1),
		Parent = bar,
	}, { Ui.corner(6) })
	marker = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COLORS.text,
		Size = UDim2.new(0, 7, 1.4, 0),
		ZIndex = 2,
		Parent = bar,
	}, { Ui.round(), Ui.stroke(COLORS.dark, 1.5) })
	feedback = Ui.label("", 16, {
		Position = UDim2.fromScale(0.04, 0.48),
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
	Ui.button("Absteigen", COLORS.raised, {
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
	CollectionService:GetInstanceRemovedSignal(Contract.TAG_TREADMILL):Connect(function(instance)
		belts[instance :: Model] = nil
	end)
	for _, instance in CollectionService:GetTagged(Contract.TAG_TREADMILL) do
		onBeltAdded(instance)
	end

	ClientState.observe(function(snapshot)
		multiplier = Balance.treadmillMultiplier(snapshot.treadmillLevel)
		setTraining(snapshot.trainingSince, snapshot.speed)
		speedLabel.Text =
			`Tempo: {Ui.money(snapshot.speed)}  |  Laufband Stufe {snapshot.treadmillLevel}`
	end)
	RunService.PreRender:Connect(update)
end

return Treadmill
