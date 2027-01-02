--!strict
-- Fires the stun gun at the mouse or tap position and draws everyone's shots.
-- The server decides what was hit; the cooldown here is only for display and to save traffic.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bolt = require(script.Parent.Parent.Bolt)
local Config = require(Shared.Config)
local Contract = require(Shared.Contract)
local GunModel = require(Shared.GunModel)
local Guns = require(Shared.Guns)
local MuzzleFx = require(script.Parent.Parent.MuzzleFx)
local Net = require(Shared.Net)
local ShotSound = require(script.Parent.Parent.ShotSound)
local Types = require(Shared.Types)

local SHOT_VISIBLE_DISTANCE = 300
local TRACER_SECONDS = 0.18
local READY_COLOR = Color3.fromRGB(110, 240, 255)
local BAR_OFFSET = Vector2.new(0, 26) -- below the cursor

local localPlayer = Players.LocalPlayer
local mouse = localPlayer:GetMouse()

local StunGunInput = {}

local lastShot = -math.huge
local toolConnection: RBXScriptConnection? = nil
local characterConnections: { RBXScriptConnection } = {}

local cooldownGui: ScreenGui
local bar: Frame
local fill: Frame
local touchPoint: Vector2? = nil -- set when the last shot was a tap

local AIM_DISTANCE = 1000

local function shootAt(target: Vector3, tap: Vector2?)
	local now = os.clock()
	if now - lastShot < Config.GUN_COOLDOWN then
		return
	end
	lastShot = now
	touchPoint = tap
	Net.event("Shoot"):FireServer(target)
end

local function onActivated()
	-- Taps are handled below: the shared mouse position may belong to the thumbstick finger.
	if UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch then
		shootAt(mouse.Hit.Position, nil)
	end
end

local function onTap(position: Vector2, processed: boolean)
	local camera = Workspace.CurrentCamera
	local character = localPlayer.Character
	if processed or not toolConnection or not camera or not character then
		return
	end
	local ray = camera:ViewportPointToRay(position.X, position.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local result = Workspace:Raycast(ray.Origin, ray.Direction * AIM_DISTANCE, params)
	shootAt(if result then result.Position else ray.Origin + ray.Direction * AIM_DISTANCE, position)
end

local function unbindTool()
	if toolConnection then
		toolConnection:Disconnect()
		toolConnection = nil
	end
end

local function bindTool(child: Instance)
	if child:IsA("Tool") and child.Name == Contract.TOOL_NAME then
		unbindTool()
		toolConnection = child.Activated:Connect(onActivated)
	end
end

local function bindCharacter(character: Model)
	unbindTool()
	for _, connection in characterConnections do
		connection:Disconnect()
	end
	table.clear(characterConnections)

	mouse.TargetFilter = character
	table.insert(characterConnections, character.ChildAdded:Connect(bindTool))
	table.insert(
		characterConnections,
		character.ChildRemoved:Connect(function(child)
			if
				child:IsA("Tool")
				and child.Name == Contract.TOOL_NAME
				and not character:FindFirstChild(Contract.TOOL_NAME)
			then
				unbindTool()
			end
		end)
	)
	for _, child in character:GetChildren() do
		bindTool(child)
	end
end

local function effectPart(name: string, size: Vector3, cframe: CFrame): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.CFrame = cframe
	return part
end

-- The real tip of the gun; the server only knows the place of the player.
local function muzzleOf(userId: number, gun: Types.GunDef?): (BasePart?, Vector3?)
	local player = Players:GetPlayerByUserId(userId)
	local tool = player and player.Character and player.Character:FindFirstChild(Contract.TOOL_NAME)
	local handle = tool and tool:FindFirstChild("Handle")
	if gun and handle and handle:IsA("BasePart") then
		return handle, handle.CFrame * GunModel.muzzle(gun)
	end
	return nil, nil
end

local drawShot: (Vector3, Vector3, boolean, string, Color3, number) -> ()

local function onShot(from: Vector3, to: Vector3, hit: boolean, gunId: string, userId: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	if math.min((from - eye).Magnitude, (to - eye).Magnitude) > SHOT_VISIBLE_DISTANCE then
		return
	end

	local gun = Guns.find(gunId)
	local handle, tip = muzzleOf(userId, gun)
	local start = tip or from
	local source = effectPart("ShotSound", Vector3.one * 0.2, CFrame.new(start))
	source.Transparency = 1
	source.Parent = Workspace
	ShotSound.play(source, gunId)

	local color = MuzzleFx.color(gunId, if gun then gun.glow else READY_COLOR)
	if (to - start).Magnitude > 0.1 then
		MuzzleFx.flash(handle, CFrame.lookAt(start, to), gunId, color)
	end
	local width = if gun then 0.2 + gun.power * 0.12 else 0.3
	local wait = MuzzleFx.wait(gunId)
	if wait == 0 then
		drawShot(start, to, hit, gunId, color, width)
		return
	end
	task.delay(wait, function()
		-- The player may have run on in the meantime.
		local _, now = muzzleOf(userId, gun)
		drawShot(now or start, to, hit, gunId, color, width)
	end)
end

function drawShot(
	from: Vector3,
	to: Vector3,
	hit: boolean,
	gunId: string,
	color: Color3,
	width: number
)
	local length = (to - from).Magnitude
	if length > 0.1 then
		local tracer = effectPart(
			"StunTracer",
			Vector3.new(width, width, length),
			CFrame.lookAt(from, to) * CFrame.new(0, 0, -length / 2)
		)
		tracer.Material = Enum.Material.Neon
		tracer.Color = color
		tracer.Parent = Workspace
		TweenService:Create(
			tracer,
			TweenInfo.new(TRACER_SECONDS),
			{ Transparency = 1, Size = Vector3.new(0.05, 0.05, length) }
		):Play()
		Debris:AddItem(tracer, TRACER_SECONDS + 0.1)
		Bolt.shot(from, to, gunId, color)
		MuzzleFx.fly(from, to, gunId, color)
	end

	local impact = effectPart("StunImpact", Vector3.one * 0.2, CFrame.new(to))
	impact.Transparency = 1
	local burst = Instance.new("ParticleEmitter")
	burst.Enabled = false
	burst.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	burst.Color = ColorSequence.new(color)
	burst.LightEmission = 1
	burst.Lifetime = NumberRange.new(0.25, 0.5)
	burst.Speed = NumberRange.new(8, 16)
	burst.Drag = 4
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Size = NumberSequence.new(if hit then 1.4 else 0.6, 0)
	burst.Parent = impact
	if hit then
		local light = Instance.new("PointLight")
		light.Color = color
		light.Brightness = 5
		light.Range = 16
		light.Parent = impact
		TweenService:Create(light, TweenInfo.new(0.35), { Brightness = 0 }):Play()
	end
	impact.Parent = Workspace
	burst:Emit(if hit then 24 else 8)
	Debris:AddItem(impact, 0.8)
end

local function createCooldownBar()
	cooldownGui = Instance.new("ScreenGui")
	cooldownGui.Name = "StunCooldown"
	cooldownGui.IgnoreGuiInset = true -- same coordinates as GetMouseLocation
	cooldownGui.ResetOnSpawn = false
	cooldownGui.DisplayOrder = 5
	cooldownGui.Enabled = false

	bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Size = UDim2.fromOffset(40, 5)
	bar.BackgroundColor3 = Color3.fromRGB(15, 20, 40)
	bar.BackgroundTransparency = 0.45
	bar.BorderSizePixel = 0
	bar.Parent = cooldownGui

	fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = READY_COLOR
	fill.BackgroundTransparency = 0.15
	fill.BorderSizePixel = 0
	fill.Parent = bar

	for _, frame in { bar, fill } do
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = frame
	end
	cooldownGui.Parent = localPlayer:WaitForChild("PlayerGui")
end

local function updateCooldownBar()
	local progress = (os.clock() - lastShot) / Config.GUN_COOLDOWN
	local visible = progress < 1 and toolConnection ~= nil
	if cooldownGui.Enabled ~= visible then
		cooldownGui.Enabled = visible
	end
	if visible then
		local position = (touchPoint or UserInputService:GetMouseLocation()) + BAR_OFFSET
		bar.Position = UDim2.fromOffset(position.X, position.Y)
		fill.Size = UDim2.fromScale(progress, 1)
	end
end

function StunGunInput.start()
	createCooldownBar()

	localPlayer.CharacterAdded:Connect(bindCharacter)
	if localPlayer.Character then
		bindCharacter(localPlayer.Character)
	end

	UserInputService.TouchTapInWorld:Connect(onTap)
	Net.event("Shot").OnClientEvent:Connect(onShot)
	RunService.PreRender:Connect(updateCooldownBar)
	ShotSound.preload()
end

return StunGunInput
