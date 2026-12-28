--!strict
-- Weather on the pyramid planet: blowing sand around the camera, dust devils that wander over the
-- dunes, and a huge low sun that shimmers in the heat. Only runs while the player is on the
-- planet; nothing here hurts anybody.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local DesertMap = require(Shared.Util.DesertMap)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SAND = Color3.fromRGB(244, 200, 124)
local DUST = Color3.fromRGB(214, 158, 92)

local DEVIL_PIECES = 24
local DEVIL_HEIGHT = 46
-- Beside the pyramid, so that it does not hide the sun; Roblox draws nothing much farther away.
local SUN_AT = Vector3.new(-290, 215, -470)
local SUN_RADIUS = 58

-- Wanders on a circle around `at`.
type Devil = { at: Vector3, reach: number, speed: number, start: number, foot: Part }
type Halo = { part: Part, radius: number, start: number }

local DEVILS = {
	{ at = Vector3.new(-226, 0, 80), reach = 58, speed = 0.11, start = 0 },
	{ at = Vector3.new(222, 0, 20), reach = 66, speed = -0.09, start = 2 },
	{ at = Vector3.new(150, 0, -230), reach = 40, speed = 0.13, start = 4 },
}

local SandFx = {}

local folder: Folder
local wind: Part
local devils: { Devil } = {}
local halos: { Halo } = {}
local pieces: { BasePart } = {}
local frames: { CFrame } = {}
local sunLook: CFrame -- from the sun to the landing zone

local function newPart(size: Vector3, color: Color3, transparency: number): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
	part.Transparency = transparency
	part.Parent = folder
	return part
end

local function fadeInOut(best: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, best),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function buildWind()
	wind = newPart(Vector3.new(1, 10, 130), SAND, 1)
	local haze = Instance.new("ParticleEmitter")
	haze.Texture = SMOKE
	haze.Rate = 9
	haze.Lifetime = NumberRange.new(3, 5)
	haze.Speed = NumberRange.new(24, 38)
	haze.SpreadAngle = Vector2.new(4, 8)
	haze.EmissionDirection = Enum.NormalId.Right
	haze.Rotation = NumberRange.new(0, 360)
	haze.Size = NumberSequence.new(5, 14)
	haze.Transparency = fadeInOut(0.87)
	haze.Color = ColorSequence.new(SAND)
	haze.LightInfluence = 0.6
	haze.Parent = wind

	local grains = Instance.new("ParticleEmitter")
	grains.Texture = SPARKLE
	grains.Rate = 70
	grains.Lifetime = NumberRange.new(2, 4)
	grains.Speed = NumberRange.new(30, 48)
	grains.SpreadAngle = Vector2.new(7, 7)
	grains.EmissionDirection = Enum.NormalId.Right
	grains.Size = NumberSequence.new(0.3)
	grains.Transparency = fadeInOut(0.2)
	grains.Color = ColorSequence.new(Color3.fromRGB(255, 226, 160))
	grains.LightEmission = 0.3
	grains.LightInfluence = 0.4
	grains.Parent = wind
end

local function buildDevils()
	for _, spec in DEVILS do
		local foot = newPart(Vector3.new(6, 1, 6), DUST, 1)
		local dust = Instance.new("ParticleEmitter")
		dust.Texture = SMOKE
		dust.Rate = 12
		dust.Lifetime = NumberRange.new(2, 3.4)
		dust.Speed = NumberRange.new(9, 16)
		dust.SpreadAngle = Vector2.new(18, 18)
		dust.EmissionDirection = Enum.NormalId.Top
		dust.Rotation = NumberRange.new(0, 360)
		dust.RotSpeed = NumberRange.new(90, 180)
		dust.Size = NumberSequence.new(5, 15)
		dust.Transparency = fadeInOut(0.6)
		dust.Color = ColorSequence.new(DUST, SAND)
		dust.LightInfluence = 0.7
		dust.Parent = foot
		table.insert(devils, {
			at = spec.at,
			reach = spec.reach,
			speed = spec.speed,
			start = spec.start,
			foot = foot,
		})
		for i = 1, DEVIL_PIECES do
			local size = 1 + i / DEVIL_PIECES * 3
			local tint = if i % 2 == 0 then SAND else DUST
			local piece = newPart(Vector3.new(size * 2.2, size * 0.5, size * 0.6), tint, 0.45)
			piece.Material = Enum.Material.Sand
			table.insert(pieces, piece)
			table.insert(frames, CFrame.identity)
		end
	end
end

local function buildSun()
	local at = DesertMap.ORIGIN + SUN_AT
	sunLook = CFrame.lookAt(at, DesertMap.ORIGIN + DesertMap.LANDING)
	local tints = {
		Color3.fromRGB(235, 165, 70),
		Color3.fromRGB(215, 105, 40),
		Color3.fromRGB(180, 60, 40),
	}
	for i, tint in tints do
		local radius = SUN_RADIUS * (1 + (i - 1) * 0.32)
		local size = Vector3.new(1, radius * 2, radius * 2)
		local halo = newPart(size, tint, if i == 1 then 0 else 0.5 + i * 0.12)
		halo.Shape = Enum.PartType.Cylinder
		halo.Material = Enum.Material.Neon
		table.insert(halos, { part = halo, radius = radius, start = i * 1.4 })
	end
end

local function moveDevils(time: number)
	local index = 0
	for _, devil in devils do
		local angle = devil.start + time * devil.speed
		local offset = devil.at + Vector3.new(math.cos(angle), 0, math.sin(angle)) * devil.reach
		local ground = offset + Vector3.new(0, DesertMap.heightAt(offset), 0) + DesertMap.ORIGIN
		devil.foot.CFrame = CFrame.new(ground)
		for i = 1, DEVIL_PIECES do
			index += 1
			-- Climbs up and starts again at the ground; wider and slower at the top.
			local share = (i / DEVIL_PIECES + time * 0.12) % 1
			local spin = i * 2.4 + time * (7 - share * 3)
			local sway = Vector3.new(math.sin(time * 1.3 + share * 4), 0, 0) * share * 5
			frames[index] = CFrame.new(ground + sway + Vector3.new(0, share * DEVIL_HEIGHT, 0))
				* CFrame.Angles(0, spin, 0)
				* CFrame.new(0, 0, -(1.6 + share * share * 9))
		end
	end
	Workspace:BulkMoveTo(pieces, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function moveSun(time: number)
	for i, halo in halos do
		-- The halos breathe, as if the air was boiling.
		local swell = if i == 1 then 0 else math.sin(time * 0.9 + halo.start) * 0.03
		local size = halo.radius * 2 * (1 + swell)
		halo.part.Size = Vector3.new(1, size, size)
		-- One behind the other. The flat side of a cylinder points along X.
		halo.part.CFrame = sunLook * CFrame.new(0, 0, i * 2) * CFrame.Angles(0, math.pi / 2, 0)
	end
end

function SandFx.start()
	folder = Instance.new("Folder")
	folder.Name = "SandFx"
	buildWind()
	buildDevils()
	buildSun()

	RunService.PreRender:Connect(function()
		local snapshot = ClientState.get()
		local onPlanet = snapshot ~= nil and snapshot.planet == "desert"
		folder.Parent = if onPlanet then Workspace else nil
		local camera = Workspace.CurrentCamera
		if not onPlanet or not camera then
			return
		end
		local eye = camera.CFrame.Position
		wind.CFrame = CFrame.new(eye.X - 60, DesertMap.ORIGIN.Y + 5, eye.Z)
		local time = os.clock()
		moveDevils(time)
		moveSun(time)
	end)
end

return SandFx
