--!strict
-- Mutation machine effects, and hiding ProximityPrompts that belong to other players.

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)

local ORBITERS = 4
local RAMP_SECONDS = 4 -- the machine speeds up over the last seconds
local FLASH_SECONDS = 0.6
local UPGRADE_SECONDS = 1
local UPGRADE_SIZE = 30
local ARC_DISTANCE = 150
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local WHITE = Color3.new(1, 1, 1)

type Effects = { hub: Part, light: PointLight, sparks: ParticleEmitter }

type Machine = {
	part: BasePart,
	baseColor: Color3,
	accent: Color3, -- of the look, the core itself may be black
	level: number,
	connections: { RBXScriptConnection },
	activeUntil: number?,
	endsAt: number, -- last known ActiveUntil, survives the attribute being cleared
	effects: Effects?,
	angle: number,
}

local localPlayer = Players.LocalPlayer

local MachineFx = {}

local machines: { [BasePart]: Machine } = {}
local prompts: { [ProximityPrompt]: RBXScriptConnection } = {}
local busy = false -- flying or training
local nextJump = 0

local function effectPart(name: string, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Ball
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.Neon
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	return part
end

local function createEffects(machine: Machine): Effects
	local core = machine.part
	local radius = math.max(core.Size.X, core.Size.Z) / 2 + 0.7

	-- Invisible hub with welded orbiters: one CFrame write per frame spins all of them.
	local hub = effectPart("MachineFx", Vector3.one * 0.2, WHITE)
	hub.Transparency = 1
	hub.Anchored = true
	hub.CFrame = CFrame.identity
	for index = 1, ORBITERS do
		local relative = CFrame.Angles(0, index / ORBITERS * math.pi * 2, 0)
			* CFrame.new(0, if index % 2 == 0 then 0.8 else -0.8, -radius)
		local orbiter = effectPart("Orbiter", Vector3.one * 0.7, machine.accent:Lerp(WHITE, 0.4))
		orbiter.Massless = true
		orbiter.CFrame = relative
		orbiter.Parent = hub
		local weld = Instance.new("Weld")
		weld.Part0 = hub
		weld.Part1 = orbiter
		weld.C0 = relative
		weld.Parent = orbiter
	end

	local light = Instance.new("PointLight")
	light.Color = machine.accent
	light.Range = 22
	light.Brightness = 2
	light.Parent = hub

	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARKLE
	sparks.Color = ColorSequence.new(machine.accent:Lerp(WHITE, 0.3))
	sparks.LightEmission = 1
	sparks.Rate = 30
	sparks.Lifetime = NumberRange.new(0.4, 0.9)
	sparks.Speed = NumberRange.new(3, 7)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Size = NumberSequence.new(0.8, 0)
	sparks.Parent = hub

	hub.CFrame = CFrame.new(core.Position)
	hub.Parent = Workspace
	return { hub = hub, light = light, sparks = sparks }
end

local function stopEffects(machine: Machine)
	if machine.effects then
		machine.effects.hub:Destroy()
		machine.effects = nil
		machine.part.Color = machine.baseColor
	end
end

-- A new look gets a shock wave that swallows the whole machine.
local function flash(machine: Machine, upgrade: boolean?)
	local seconds = if upgrade then UPGRADE_SECONDS else FLASH_SECONDS
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local ball = effectPart("MachineFlash", machine.part.Size, WHITE)
	ball.Anchored = true
	ball.CFrame = CFrame.new(machine.part.Position)
	ball.Transparency = 0.1

	local light = Instance.new("PointLight")
	light.Color = machine.accent:Lerp(WHITE, 0.5)
	light.Brightness = 10
	light.Range = 40
	light.Parent = ball

	local burst = Instance.new("ParticleEmitter")
	burst.Enabled = false
	burst.Texture = SPARKLE
	burst.Color = ColorSequence.new(WHITE, machine.accent)
	burst.LightEmission = 1
	burst.Lifetime = NumberRange.new(0.5, 1)
	burst.Speed = if upgrade then NumberRange.new(20, 44) else NumberRange.new(12, 22)
	burst.Drag = 3
	burst.SpreadAngle = Vector2.new(180, 180)
	burst.Size = NumberSequence.new(1.4, 0)
	burst.Parent = ball

	ball.Parent = Workspace
	burst:Emit(if upgrade then 140 else 40)
	local goal = if upgrade then Vector3.one * UPGRADE_SIZE else machine.part.Size * 3.5
	TweenService:Create(ball, info, { Size = goal, Transparency = 1 }):Play()
	TweenService:Create(light, info, { Brightness = 0 }):Play()
	Debris:AddItem(ball, seconds + 1)
end

local function updateMachine(machine: Machine, dt: number, now: number)
	local activeUntil = machine.activeUntil
	if not activeUntil or now >= activeUntil then
		if machine.effects then
			stopEffects(machine)
			-- No flash if the run was cancelled, e.g. because the owner left.
			if now >= machine.endsAt - 0.5 then
				flash(machine)
			end
		end
		return
	end

	local effects = machine.effects or createEffects(machine)
	machine.effects = effects
	local intensity = 1 - math.clamp((activeUntil - now) / RAMP_SECONDS, 0, 1)
	machine.angle = (machine.angle + dt * (4 + 14 * intensity)) % (math.pi * 2)
	effects.hub.CFrame = CFrame.new(machine.part.Position)
		* CFrame.Angles(0, machine.angle, 0)
		* CFrame.Angles(math.rad(20), 0, 0)
	local pulse = 0.5 + 0.5 * math.sin(machine.angle * 2)
	effects.light.Brightness = 2 + 3 * intensity + pulse
	machine.part.Color = machine.baseColor:Lerp(WHITE, 0.15 + 0.5 * intensity * pulse)
end

local function readActiveUntil(machine: Machine)
	local value = machine.part:GetAttribute("ActiveUntil")
	machine.activeUntil = if typeof(value) == "number" then value else nil
	if machine.activeUntil then
		machine.endsAt = machine.activeUntil
	end
end

-- The look may change while the machine is there; a better one is celebrated.
local function readLevel(machine: Machine)
	local part = machine.part
	local level = part:GetAttribute("Level")
	stopEffects(machine)
	machine.baseColor = part.Color
	local light = part:FindFirstChildOfClass("PointLight")
	machine.accent = if light then light.Color else part.Color
	local before = machine.level
	machine.level = if typeof(level) == "number" then level else 1
	if before > 0 and machine.level > before then
		flash(machine, true)
	end
end

-- Lightning of the machines jumps between random curves, a few times per second.
local function moveArcs()
	local camera = Workspace.CurrentCamera
	local now = os.clock()
	if not camera or now < nextJump then
		return
	end
	nextJump = now + 0.07
	for part, machine in machines do
		local model = part.Parent
		local skin = model and model:FindFirstChild("Skin")
		local anchor = skin and skin:FindFirstChild("Anchor")
		local distance = (part.Position - camera.CFrame.Position).Magnitude
		if machine.level < 2 or not anchor or distance > ARC_DISTANCE then
			continue
		end
		for _, child in anchor:GetChildren() do
			if child:IsA("Beam") then
				child.Enabled = math.random() < 0.8
				child.CurveSize0 = (math.random() - 0.5) * 6
				child.CurveSize1 = (math.random() - 0.5) * 6
				child.Width0 = 0.15 + math.random() * 0.35
			end
		end
	end
end

local function onMachineAdded(instance: Instance)
	if not instance:IsA("BasePart") or machines[instance] then
		return
	end
	local machine: Machine
	machine = {
		part = instance,
		baseColor = instance.Color,
		accent = instance.Color,
		level = 0,
		connections = {
			instance:GetAttributeChangedSignal("ActiveUntil"):Connect(function()
				readActiveUntil(machine)
			end),
			instance:GetAttributeChangedSignal("Level"):Connect(function()
				readLevel(machine)
			end),
		},
		activeUntil = nil,
		endsAt = 0,
		effects = nil,
		angle = 0,
	}
	machines[instance] = machine
	readLevel(machine)
	readActiveUntil(machine)
end

local function onMachineRemoved(instance: Instance)
	local machine = machines[instance :: BasePart]
	if machine then
		machines[instance :: BasePart] = nil
		for _, connection in machine.connections do
			connection:Disconnect()
		end
		stopEffects(machine)
	end
end

local function updatePrompt(prompt: ProximityPrompt)
	-- Also hidden in flight and on the treadmill, where the player stands right inside the prompt.
	prompt.Enabled = not busy and prompt:GetAttribute("OwnerUserId") == localPlayer.UserId
end

local function onPromptAdded(instance: Instance)
	if not instance:IsA("ProximityPrompt") or prompts[instance] then
		return
	end
	prompts[instance] = instance:GetAttributeChangedSignal("OwnerUserId"):Connect(function()
		updatePrompt(instance)
	end)
	updatePrompt(instance)
end

local function onPromptRemoved(instance: Instance)
	local connection = prompts[instance :: ProximityPrompt]
	if connection then
		prompts[instance :: ProximityPrompt] = nil
		connection:Disconnect()
	end
end

local function observeTag(
	tag: string,
	added: (instance: Instance) -> (),
	removed: (instance: Instance) -> ()
)
	CollectionService:GetInstanceAddedSignal(tag):Connect(added)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(removed)
	for _, instance in CollectionService:GetTagged(tag) do
		added(instance)
	end
end

function MachineFx.start()
	observeTag(Contract.TAG_MACHINE, onMachineAdded, onMachineRemoved)
	observeTag(Contract.TAG_PROMPT, onPromptAdded, onPromptRemoved)

	ClientState.observe(function(snapshot)
		local nowBusy = snapshot.location == "Flying"
			or snapshot.trainingSince ~= nil
			or snapshot.atComputer
		if nowBusy ~= busy then
			busy = nowBusy
			for prompt in prompts do
				updatePrompt(prompt)
			end
		end
	end)

	RunService.PreRender:Connect(function(dt)
		local now = Workspace:GetServerTimeNow()
		for _, machine in machines do
			updateMachine(machine, dt, now)
		end
		moveArcs()
	end)
end

return MachineFx
