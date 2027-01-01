--!strict
-- Brings the plaza to life: trader and buyer breathe, look at you and wave; the guns turn and the neon
-- signs of the shop flicker on.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = require(Shared.Contract)
local LobbyMap = require(Shared.Util.LobbyMap)
local Models = require(script.Parent.Parent.Scenery.Models)

local VISIBLE_DISTANCE = 300
local WAVE_DISTANCE = 45
local TURN_SPEED = 0.8
local NEAR = 45 -- closer than this, spinners turn in every frame
local FAR_FRAMES = 4 -- farther away only in one frame out of these
local LIGHT_STEP = 1 / 15 -- seconds between two looks at the shop lights
local SIGN_SECONDS = 9 -- one round of the neon sign

-- Joints of the figures in tools/worlds/traders.py, above the sole; the root sits 3 studs above it.
local JOINTS: { [string]: Vector3 } = {
	Body = Vector3.zero,
	Head = Vector3.new(0, 6.1, 0),
	ArmL = Vector3.new(-1.95, 5.5, 0),
	ArmR = Vector3.new(1.95, 5.5, 0),
}

type Trader = {
	root: BasePart,
	groups: { [string]: Instance }, -- what covers them comes and goes with the scenery
	rests: { [BasePart]: CFrame }, -- relative to the joint
	size: number,
	yaw: number,
	wave: number,
}

local PlazaFx = {}

local traders: { [Instance]: Trader } = {}
type Spinner = {
	rest: CFrame,
	range: number,
	speed: number,
	parts: { BasePart },
	offsets: { CFrame }, -- of the parts, relative to `rest`
}
local spinners: { [Model]: Spinner } = {}
type Light = { effect: string, index: number, on: Color3, off: Color3, lit: boolean }
local lights: { [BasePart]: Light } = {}
local nextLights = 0
local frame = 0

local function onTraderAdded(instance: Instance)
	local root = instance:WaitForChild("Root", 10)
	if not root or not root:IsA("BasePart") or traders[instance] then
		return
	end
	local size = instance:GetAttribute("Size")
	local trader: Trader = {
		root = root,
		groups = {},
		rests = {},
		size = if typeof(size) == "number" then size else 1,
		yaw = 0,
		wave = 0,
	}
	local function add(child: Instance)
		local group = child:GetAttribute("Group")
		if typeof(group) == "string" and JOINTS[group] then
			trader.groups[group] = child
		end
	end
	for _, child in instance:GetChildren() do
		add(child)
	end
	instance.ChildAdded:Connect(add)
	traders[instance] = trader
end

local function onSpinnerAdded(instance: Instance)
	local gun = instance:FindFirstChildWhichIsA("Model") or instance.ChildAdded:Wait() :: Instance
	if gun:IsA("Model") and not spinners[gun] then
		local range, speed = instance:GetAttribute("Range"), instance:GetAttribute("Speed")
		local rest = gun:GetPivot()
		local parts: { BasePart }, offsets: { CFrame } = {}, {}
		local function add(part: Instance)
			if part:IsA("BasePart") then
				table.insert(parts, part)
				table.insert(offsets, rest:ToObjectSpace(part.CFrame))
			end
		end
		for _, part in gun:GetDescendants() do
			add(part)
		end
		gun.DescendantAdded:Connect(add)
		spinners[gun] = {
			parts = parts,
			offsets = offsets,
			rest = rest,
			range = if typeof(range) == "number" then range else VISIBLE_DISTANCE,
			speed = if typeof(speed) == "number" then speed else TURN_SPEED,
		}
	end
end

local function onLightAdded(instance: Instance)
	local effect, index = instance:GetAttribute("Effect"), instance:GetAttribute("Index")
	if
		instance:IsA("BasePart")
		and not lights[instance]
		and typeof(effect) == "string"
		and typeof(index) == "number"
	then
		lights[instance] = {
			effect = effect,
			index = index,
			on = instance.Color,
			off = instance.Color:Lerp(Color3.fromRGB(16, 18, 30), 0.82),
			lit = true,
		}
	end
end

local function isLit(light: Light, time: number): boolean
	if light.effect == "Letter" then
		-- One letter after the other, then the whole word flashes three times.
		local clock = time % SIGN_SECONDS
		if clock < 3 then
			return clock > light.index * 0.4
		end
		return clock < 7 or clock % 0.6 < 0.35
	elseif light.effect == "Chase" then
		return (light.index - math.floor(time * 7)) % 4 ~= 0
	end
	return (time + light.index * 0.8) % 1.6 < 0.3
end

local function animateLights(eye: Vector3, time: number)
	for part, light in lights do
		if (part.Position - eye).Magnitude < VISIBLE_DISTANCE then
			local lit = isLit(light, time)
			if lit ~= light.lit then
				light.lit = lit
				part.Color = if lit then light.on else light.off
			end
		end
	end
end

-- A new cover stands at rest.
local function moveCover(trader: Trader, part: BasePart, joint: CFrame, target: CFrame)
	local rest = trader.rests[part]
	if not rest then
		rest = joint:ToObjectSpace(part.CFrame)
		trader.rests[part] = rest
		part.Destroying:Once(function()
			trader.rests[part] = nil
		end)
	end
	part.CFrame = target * rest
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
	local sole = root.CFrame * CFrame.new(0, -3, 0)
	for group, wrapper in trader.groups do
		local cover = Models.worn(wrapper)
		if cover then
			local joint = sole * CFrame.new(JOINTS[group] * trader.size)
			-- The feet stay where they are.
			local target = if group == "Body" then joint else joint * breath * pose[group]
			moveCover(trader, cover, joint, target)
			for _, glow in cover:GetChildren() do
				if glow:IsA("BasePart") then
					moveCover(trader, glow, joint, target)
				end
			end
		end
	end
end

-- Moving hundreds of parts costs time, so what is behind you stands still and what is far away turns
-- in fewer steps.
local function isDue(at: Vector3, range: number, view: CFrame, index: number): boolean
	local offset = at - view.Position
	local distance = offset.Magnitude
	if distance < NEAR then
		return true
	end
	return distance < range
		and offset:Dot(view.LookVector) > 0
		and (frame + index) % FAR_FRAMES == 0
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
	if time >= nextLights then
		nextLights = time + LIGHT_STEP
		animateLights(eye, time)
	end
	local moving: { BasePart }, places: { CFrame } = {}, {}
	frame += 1
	local number = 0
	for _, spinner in spinners do
		local rest = spinner.rest
		number += 1
		if isDue(rest.Position, spinner.range, camera.CFrame, number) then
			local at = rest
				* CFrame.new(0, math.sin(time * 1.5 + rest.X) * 0.2, 0)
				* CFrame.Angles(0, time * spinner.speed % (math.pi * 2), 0)
			for index, part in spinner.parts do
				table.insert(moving, part)
				table.insert(places, at * spinner.offsets[index])
			end
		end
	end
	Workspace:BulkMoveTo(moving, places, Enum.BulkMoveMode.FireCFrameChanged)
end

local function observeTag(tag: string, added: (Instance) -> (), removed: (Instance) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(added)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(removed)
	for _, instance in CollectionService:GetTagged(tag) do
		task.spawn(added, instance)
	end
end

function PlazaFx.start()
	for _, tag in { Contract.TAG_TRADER, Contract.TAG_SELLER } do
		observeTag(tag, onTraderAdded, function(instance)
			traders[instance] = nil
		end)
	end
	observeTag(Contract.TAG_SPINNER, onSpinnerAdded, function(instance)
		for gun in spinners do
			if gun.Parent == nil or gun:IsDescendantOf(instance) then
				spinners[gun] = nil
			end
		end
	end)
	observeTag(LobbyMap.TAG_SHOP_LIGHT, onLightAdded, function(instance)
		if instance:IsA("BasePart") then
			lights[instance] = nil
		end
	end)
	RunService.PreRender:Connect(update)
end

return PlazaFx
