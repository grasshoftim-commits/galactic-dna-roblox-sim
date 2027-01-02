--!strict
-- What the feet of a hunting creature throw up: dust, snow or sand, and splashes where it runs
-- through a river. One set for each creature that hunts, gone together with its red glow.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local IceMap = require(Shared.Util.IceMap)
local PlanetMap = require(Shared.Util.PlanetMap)
local Planets = require(Shared.Planets)

export type Dust = {
	spot: Attachment,
	ground: ParticleEmitter,
	liquid: ParticleEmitter?,
	touches: ((feet: Vector3) -> boolean)?,
	origin: Vector3,
	width: number,
}

local Dust = {}

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local rgb = Color3.fromRGB
local GROUND: { [string]: Color3 } = {
	magma = rgb(98, 78, 74),
	electro = rgb(120, 130, 170),
	ice = rgb(240, 248, 255),
	desert = rgb(236, 200, 134),
	jungle = rgb(128, 116, 76),
	horror = rgb(112, 118, 112),
	olympus = rgb(250, 246, 236),
	medieval = rgb(160, 140, 104),
	shadow = rgb(104, 82, 142),
	dino = rgb(166, 134, 92),
}
-- Feet as an offset from the planet.
local LIQUID: { [string]: { color: Color3, glow: number, touches: (feet: Vector3) -> boolean } } = {
	magma = { color = rgb(255, 130, 30), glow = 1, touches = PlanetMap.touchesLava },
	ice = { color = rgb(150, 220, 255), glow = 0.2, touches = IceMap.touchesRiver },
}

local function emitter(spot: Attachment, size: number, color: Color3): ParticleEmitter
	local cloud = Instance.new("ParticleEmitter")
	cloud.Texture = SMOKE
	cloud.Color = ColorSequence.new(color)
	cloud.LightInfluence = 0.8
	cloud.Lifetime = NumberRange.new(0.45, 0.9)
	cloud.Speed = NumberRange.new(size * 1.4, size * 3)
	cloud.Drag = 3
	cloud.SpreadAngle = Vector2.new(65, 65)
	cloud.EmissionDirection = Enum.NormalId.Top
	cloud.Rotation = NumberRange.new(0, 360)
	cloud.RotSpeed = NumberRange.new(-120, 120)
	cloud.Size = NumberSequence.new(size * 0.6, size * 1.7)
	cloud.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35),
		NumberSequenceKeypoint.new(0.4, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	cloud.Enabled = false
	cloud.Parent = spot
	return cloud
end

function Dust.new(core: BasePart, planetId: string, halfWidth: number): Dust
	local spot = Instance.new("Attachment")
	spot.Name = "Dust"
	spot.Parent = core
	local size = math.clamp(halfWidth * 0.45, 0.8, 5)
	local ground = emitter(spot, size, GROUND[planetId] or rgb(150, 140, 125))
	local wet = LIQUID[planetId]
	local liquid: ParticleEmitter? = nil
	if wet then
		local drops = emitter(spot, size, wet.color)
		drops.Texture = SPARKLE
		drops.LightEmission = wet.glow
		drops.LightInfluence = 1 - wet.glow
		drops.Drag = 0
		drops.SpreadAngle = Vector2.new(40, 40)
		drops.Speed = NumberRange.new(10 + size * 2, 18 + size * 3)
		drops.Acceleration = Vector3.new(0, -60, 0)
		drops.Size = NumberSequence.new(size * 0.7, size * 0.2)
		liquid = drops
	end
	local planet = Planets.find(planetId)
	return {
		spot = spot,
		ground = ground,
		liquid = liquid,
		touches = if wet then wet.touches else nil,
		origin = if planet then planet.origin else Vector3.zero,
		width = halfWidth,
	}
end

-- Feet come down at `place`; `power` from 0 to 1.
function Dust.kick(dust: Dust, place: CFrame, length: number, power: number)
	local side = (math.random() - 0.5) * dust.width
	local at = place * Vector3.new(side, 0.2, (math.random() - 0.35) * length * 0.6)
	dust.spot.WorldPosition = at
	local touches, liquid = dust.touches, dust.liquid
	if touches and liquid and touches(place.Position - dust.origin) then
		liquid:Emit(math.ceil(3 + power * 7))
	else
		dust.ground:Emit(math.ceil(1 + power * 4))
	end
end

return Dust
