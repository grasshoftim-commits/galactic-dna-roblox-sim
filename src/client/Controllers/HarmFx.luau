--!strict
-- Ground that hurts, seen by its victim: the screen glows and a warning says what it is. On the ice
-- planet it also lets floes drift down the freezing rivers, in the jungle Piranhas swim in the ponds.
-- The server decides who gets hurt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local Hazards = require(Shared.Hazards)
local IceMap = require(Shared.Util.IceMap)
local Piranhas = require(script.Parent.Parent.Piranhas)
local PlanetMap = require(Shared.Util.PlanetMap)
local Ui = require(script.Parent.Parent.Ui)

local FLOE_GAP = 9 -- studs of river per piece
local FLOW_SPEED = 6
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local PALE = Color3.fromRGB(205, 238, 255)

type Floe = {
	part: BasePart,
	way: PlanetMap.River,
	start: number,
	side: number,
	turn: number,
}

local HarmFx = {}

local overlay: Frame
local warning: TextLabel
local glow = 0
local folder: Folder
local floes: { Floe } = {}
local parts: { BasePart } = {}
local frames: { CFrame } = {}

local function newPart(size: Vector3, color: Color3, transparency: number): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Ice
	part.Size = size
	part.Color = color
	part.Transparency = transparency
	part.Parent = folder
	return part
end

local function buildRivers()
	local rng = Random.new(8)
	for _, way in IceMap.RIVERS do
		for i = 1, math.floor(way.length / FLOE_GAP) do
			local size = Vector3.new(rng:NextNumber(0.8, 2.2), 0.3, rng:NextNumber(0.8, 2.4))
			local part = newPart(size, PALE:Lerp(Color3.new(1, 1, 1), rng:NextNumber()), 0)
			table.insert(floes, {
				part = part,
				way = way,
				start = i * FLOE_GAP,
				side = rng:NextNumber(-1, 1) * (IceMap.RIVER_HALF - 1.2),
				turn = rng:NextNumber(0, 6),
			})
			table.insert(parts, part)
			table.insert(frames, CFrame.identity)
		end
		-- Cold mist over the water.
		for i = 2, #way.points, 2 do
			local from, to = way.points[i - 1], way.points[i]
			local size = Vector3.new(IceMap.RIVER_HALF * 2, 0.5, (to - from).Magnitude)
			local source = newPart(size, PALE, 1)
			local middle = IceMap.ORIGIN + (from + to) / 2
			source.CFrame = CFrame.lookAt(middle, IceMap.ORIGIN + to)
			local mist = Instance.new("ParticleEmitter")
			mist.Texture = SMOKE
			mist.Rate = 2
			mist.Lifetime = NumberRange.new(2.5, 4)
			mist.Speed = NumberRange.new(0.6, 1.6)
			mist.EmissionDirection = Enum.NormalId.Top
			mist.Rotation = NumberRange.new(0, 360)
			mist.RotSpeed = NumberRange.new(-20, 20)
			mist.Size = NumberSequence.new(3, 7)
			mist.Color = ColorSequence.new(PALE)
			mist.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 0.78),
				NumberSequenceKeypoint.new(1, 1),
			})
			mist.Parent = source
		end
	end
end

local function flow(time: number)
	for index, floe in floes do
		local distance = (floe.start + time * FLOW_SPEED) % floe.way.length
		local at, direction = PlanetMap.along(floe.way, distance)
		local side = direction:Cross(Vector3.yAxis) * floe.side
		-- They dive at both ends instead of popping up out of nowhere.
		local edge = math.min(distance, floe.way.length - distance)
		local dip = math.min(edge / 6, 1) * 0.35 - 0.2
		frames[index] = CFrame.new(IceMap.ORIGIN + at + side + Vector3.new(0, dip, 0))
			* CFrame.Angles(0, floe.turn + time * 0.3, math.sin(time * 2 + floe.turn) * 0.08)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function buildOverlay()
	local gui = Ui.screen("HarmWarning", 5)
	gui.IgnoreGuiInset = true
	overlay = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	warning = Ui.label("", 32, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.new(0.8, 0, 0, 46),
		TextStrokeTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Parent = gui,
	})
end

function HarmFx.start()
	folder = Instance.new("Folder")
	folder.Name = "HarmFx"
	buildRivers()
	buildOverlay()

	RunService.PreRender:Connect(function(dt)
		local snapshot = ClientState.get()
		local onIce = snapshot ~= nil and snapshot.planet == "ice"
		folder.Parent = if onIce then Workspace else nil
		local time = os.clock()
		if onIce then
			flow(time)
		end

		local character = Players.LocalPlayer.Character
		local inJungle = snapshot ~= nil and snapshot.planet == "jungle"
		local own = if character then character:GetPivot().Position else nil
		Piranhas.update(inJungle, own, time, dt)
		local harm = if character then character:GetAttribute(Contract.HARM) else nil
		local zone = if typeof(harm) == "string" then Hazards.ZONES[harm] else nil
		warning.Visible = zone ~= nil
		if zone then
			warning.Text = zone.alarm
			overlay.BackgroundColor3 = zone.color
		end
		if zone or glow > 0.001 then
			glow += ((if zone then 1 else 0) - glow) * (1 - math.exp(-8 * dt))
			overlay.BackgroundTransparency = 1 - glow * (0.28 + 0.08 * math.sin(time * 9))
		end
	end)
end

return HarmFx
