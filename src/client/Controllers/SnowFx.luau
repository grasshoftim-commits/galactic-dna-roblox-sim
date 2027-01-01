--!strict
-- Weather on the ice age planet: falling snow and gusts around the camera, and slow northern
-- lights in the sky. Only runs while the player is on the planet.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local IceMap = require(Shared.Util.IceMap)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local SNOW_ABOVE = 32 -- the camera
local GUST_HEIGHT = 3
local SEGMENTS = 22 -- per ribbon
local WIDTH = 1300 -- of a ribbon
local DRIFT = 0.12 -- how fast the waves wander

-- Each ribbon is a curtain of three rows, bright at the bottom and fading towards the top.
type Ribbon = { z: number, y: number, wave: number, low: Color3, high: Color3 }
type Row = { from: number, height: number, transparency: number, blend: number }

local RIBBONS: { Ribbon } = {
	{
		z = IceMap.FORTRESS.at.Z - 42,
		y = 262,
		wave = 0,
		low = Color3.fromRGB(40, 220, 140),
		high = Color3.fromRGB(50, 150, 220),
	},
	{
		z = -250,
		y = 330,
		wave = 2.1,
		low = Color3.fromRGB(40, 190, 220),
		high = Color3.fromRGB(130, 60, 220),
	},
	{
		z = 40,
		y = 390,
		wave = 4.4,
		low = Color3.fromRGB(60, 210, 160),
		high = Color3.fromRGB(190, 60, 190),
	},
}
local ROWS: { Row } = {
	{ from = 0, height = 12, transparency = 0.45, blend = 0 },
	{ from = 12, height = 34, transparency = 0.74, blend = 0.45 },
	{ from = 46, height = 50, transparency = 0.88, blend = 1 },
}

local SnowFx = {}

local folder: Folder
local cloud: Part
local gust: Part
local curtains: { BasePart } = {}
local frames: { CFrame } = {}

local function newPart(size: Vector3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Transparency = 1
	part.Parent = folder
	return part
end

local function buildSnow()
	cloud = newPart(Vector3.new(130, 1, 130))
	local flakes = Instance.new("ParticleEmitter")
	flakes.Texture = SPARKLE
	flakes.Rate = 190
	flakes.Lifetime = NumberRange.new(5, 7)
	flakes.Speed = NumberRange.new(6, 11)
	flakes.SpreadAngle = Vector2.new(16, 16)
	flakes.EmissionDirection = Enum.NormalId.Bottom
	flakes.Acceleration = Vector3.new(1.2, 0, 0.5)
	flakes.RotSpeed = NumberRange.new(-60, 60)
	flakes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5, 0.2),
		NumberSequenceKeypoint.new(1, 0.4, 0.15),
	})
	flakes.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.1, 0.1),
		NumberSequenceKeypoint.new(0.85, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	flakes.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 232, 255))
	flakes.LightEmission = 0.4
	flakes.LightInfluence = 0.3
	flakes.Parent = cloud

	gust = newPart(Vector3.new(1, 3, 130))
	local drift = Instance.new("ParticleEmitter")
	drift.Texture = SMOKE
	drift.Rate = 9
	drift.Lifetime = NumberRange.new(3, 5)
	drift.Speed = NumberRange.new(18, 30)
	drift.SpreadAngle = Vector2.new(4, 10)
	drift.EmissionDirection = Enum.NormalId.Right
	drift.Rotation = NumberRange.new(0, 360)
	drift.RotSpeed = NumberRange.new(-20, 20)
	drift.Size = NumberSequence.new(5, 13)
	drift.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.86),
		NumberSequenceKeypoint.new(1, 1),
	})
	drift.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
	drift.LightInfluence = 0.6
	drift.Parent = gust
end

local function buildAurora()
	local length = WIDTH / SEGMENTS -- moveAurora fits it to the winding ribbon
	for _, ribbon in RIBBONS do
		for _ = 1, SEGMENTS do
			for _, row in ROWS do
				local curtain = newPart(Vector3.new(1, row.height, length))
				curtain.Material = Enum.Material.Neon
				curtain.Color = ribbon.low:Lerp(ribbon.high, row.blend)
				curtain.Transparency = row.transparency
				table.insert(curtains, curtain)
				table.insert(frames, CFrame.identity)
			end
		end
	end
end

local function pointOn(ribbon: Ribbon, i: number, time: number): Vector3
	local share = i / SEGMENTS
	local phase = share * 9 + ribbon.wave + time * DRIFT
	local z = ribbon.z + math.sin(phase) * 46 + math.sin(phase * 2.3 + time * 0.07) * 16
	local y = ribbon.y + math.sin(phase * 0.7 + time * 0.1) * 16
	return IceMap.ORIGIN + Vector3.new((share - 0.5) * WIDTH, y, z)
end

local function moveAurora(time: number)
	local index = 0
	for _, ribbon in RIBBONS do
		local last = pointOn(ribbon, 0, time)
		for i = 1, SEGMENTS do
			local point = pointOn(ribbon, i, time)
			local level = Vector3.new(point.X, last.Y, point.Z)
			local frame = CFrame.lookAt((last + point) / 2, (last + point) / 2 + level - last)
			local length = (level - last).Magnitude
			for _, row in ROWS do
				index += 1
				-- As long as the gap: overlaps would shine through. The ribbon winds slowly, so this
				-- resizes only a few parts now and then.
				local curtain = curtains[index]
				if math.abs(curtain.Size.Z - length) > 0.5 then
					curtain.Size = Vector3.new(1, row.height, length)
				end
				frames[index] = frame * CFrame.new(0, row.from + row.height / 2, 0)
			end
			last = point
		end
	end
	Workspace:BulkMoveTo(curtains, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

function SnowFx.start()
	folder = Instance.new("Folder")
	folder.Name = "SnowFx"
	buildSnow()
	buildAurora()

	RunService.PreRender:Connect(function()
		local snapshot = ClientState.get()
		local onPlanet = snapshot ~= nil and snapshot.planet == "ice"
		folder.Parent = if onPlanet then Workspace else nil
		local camera = Workspace.CurrentCamera
		if not onPlanet or not camera then
			return
		end
		local eye = camera.CFrame.Position
		cloud.CFrame = CFrame.new(eye + Vector3.new(0, SNOW_ABOVE, 0))
		gust.CFrame = CFrame.new(eye.X - 60, IceMap.ORIGIN.Y + GUST_HEIGHT, eye.Z)
		moveAurora(os.clock())
	end)
end

return SnowFx
