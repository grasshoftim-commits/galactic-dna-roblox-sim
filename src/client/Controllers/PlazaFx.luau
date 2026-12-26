--!strict
-- Brings the plaza to life: the trader breathes, looks at you and waves; the guns turn.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Contract = require(ReplicatedStorage:WaitForChild("Shared").Contract)

local VISIBLE_DISTANCE = 300
local WAVE_DISTANCE = 45
local TURN_SPEED = 0.8

-- Joints relative to the root part, which sits 3 studs above the floor.
local JOINTS: { [string]: CFrame } = {
	Body = CFrame.identity,
	Head = CFrame.new(0, 1.55, 0),
	ArmL = CFrame.new(-1.55, 1.2, 0),
	ArmR = CFrame.new(1.55, 1.2, 0),
}

type Trader = {
	root: BasePart,
	parts: { { part: BasePart, group: string, rest: CFrame } }, -- rest: relative to the joint
	yaw: number,
	wave: number,
}

local PlazaFx = {}

local traders: { [Instance]: Trader } = {}
type Spinner = { rest: CFrame, range: number, speed: number }
local spinners: { [Model]: Spinner } = {}

local function onTraderAdded(instance: Instance)
	local root = instance:WaitForChild("Root", 10)
	if not root or not root:IsA("BasePart") or traders[instance] then
		return
	end
	local trader: Trader = { root = root, parts = {}, yaw = 0, wave = 0 }
	for _, child in instance:GetChildren() do
		local group = child:GetAttribute("Group")
		local joint = if typeof(group) == "string" then JOINTS[group] else nil
		if joint and child:IsA("BasePart") then
			table.insert(trader.parts, {
				part = child,
				group = group :: string,
				rest = (root.CFrame * joint):ToObjectSpace(child.CFrame),
			})
		end
	end
	traders[instance] = trader
end

local function onSpinnerAdded(instance: Instance)
	local gun = instance:FindFirstChildWhichIsA("Model") or instance.ChildAdded:Wait() :: Instance
	if gun:IsA("Model") and not spinners[gun] then
		local range, speed = instance:GetAttribute("Range"), instance:GetAttribute("Speed")
		spinners[gun] = {
			rest = gun:GetPivot(),
			range = if typeof(range) == "number" then range else VISIBLE_DISTANCE,
			speed = if typeof(speed) == "number" then speed else TURN_SPEED,
		}
	end
end

local function animateTrader(trader: Trader, dt: number, time: number)
	local root = trader.root
	local character = Players.LocalPlayer.Character
	local visitor = character and character:FindFirstChild("HumanoidRootPart")
	local yaw, wave = 0, 0
	if visitor and visitor:IsA("BasePart") then
		local offset = root.CFrame:PointToObjectSpace(visitor.Position)
		if offset.Magnitude < WAVE_DISTANCE then
			yaw = math.clamp(math.atan2(-offset.X, -offset.Z), -1.1, 1.1)
			-- Waves for a moment every few seconds.
			wave = if time % 7 < 2.6 then 1 else 0
		end
	end
	local blend = 1 - math.exp(-6 * dt)
	trader.yaw += (yaw - trader.yaw) * blend
	trader.wave += (wave - trader.wave) * blend

	local breath = CFrame.new(0, math.sin(time * 1.8) * 0.05, 0)
	local rock = math.sin(time * 1.8) * 0.05
	local pose: { [string]: CFrame } = {
		Body = CFrame.identity,
		Head = CFrame.Angles(0, trader.yaw, 0) * CFrame.Angles(rock, 0, 0),
		ArmL = CFrame.Angles(rock * 1.5, 0, -0.08 - rock),
		ArmR = CFrame.Angles(0, 0, 0.08 + trader.wave * (2.5 + math.sin(time * 9) * 0.3)),
	}
	local base = root.CFrame * breath
	for _, entry in trader.parts do
		entry.part.CFrame = base * JOINTS[entry.group] * pose[entry.group] * entry.rest
	end
end

local function update(dt: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local eye, time = camera.CFrame.Position, os.clock()
	for _, trader in traders do
		if (trader.root.Position - eye).Magnitude < VISIBLE_DISTANCE then
			animateTrader(trader, dt, time)
		end
	end
	for gun, spinner in spinners do
		local rest = spinner.rest
		if (rest.Position - eye).Magnitude < spinner.range then
			gun:PivotTo(
				rest
					* CFrame.new(0, math.sin(time * 1.5 + rest.X) * 0.2, 0)
					* CFrame.Angles(0, time * spinner.speed % (math.pi * 2), 0)
			)
		end
	end
end

local function observeTag(tag: string, added: (Instance) -> (), removed: (Instance) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(added)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(removed)
	for _, instance in CollectionService:GetTagged(tag) do
		task.spawn(added, instance)
	end
end

function PlazaFx.start()
	observeTag(Contract.TAG_TRADER, onTraderAdded, function(instance)
		traders[instance] = nil
	end)
	observeTag(Contract.TAG_SPINNER, onSpinnerAdded, function(instance)
		for gun in spinners do
			if gun.Parent == nil or gun:IsDescendantOf(instance) then
				spinners[gun] = nil
			end
		end
	end)
	RunService.PreRender:Connect(update)
end

return PlazaFx
