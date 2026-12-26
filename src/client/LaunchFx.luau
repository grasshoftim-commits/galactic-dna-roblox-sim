--!strict
-- Fire, light and smoke of one rocket launch that are not part of the rocket itself:
-- glowing exhaust plumes that follow it, and the cloud that rolls over the launch pad.

local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local CLOUD_DIRECTIONS = 10
local CLOUD_LIFT = 70 -- the pad stops smoking once the rocket is this high
local LEFTOVER_SECONDS = 4

-- Width, length, colour, transparency of the exhaust, from the outside in.
local PLUMES = {
	{ width = 5.6, length = 24, color = Color3.fromRGB(255, 80, 15), transparency = 0.65 },
	{ width = 4, length = 17, color = Color3.fromRGB(255, 150, 40), transparency = 0.4 },
	{ width = 2.5, length = 10, color = Color3.fromRGB(255, 245, 205), transparency = 0.05 },
}

type Plume = { part: BasePart, width: number, length: number }

export type LaunchFx = {
	folder: Folder,
	pad: Vector3,
	plumes: { Plume },
	light: PointLight,
	cloud: { ParticleEmitter },
}

local LaunchFx = {}

local function effectPart(parent: Instance, size: Vector3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Parent = parent
	return part
end

-- `pad` is the centre of the launch pad on the ground.
function LaunchFx.create(pad: Vector3): LaunchFx
	local folder = Instance.new("Folder")
	folder.Name = "LaunchFx"

	local plumes: { Plume } = {}
	for _, look in PLUMES do
		local part = effectPart(folder, Vector3.new(look.width, look.length, look.width))
		part.Material = Enum.Material.Neon
		part.Color = look.color
		part.Transparency = look.transparency
		part.CFrame = CFrame.new(pad)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
		table.insert(plumes, { part = part, width = look.width, length = look.length })
	end
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 150, 60)
	light.Range = 60
	light.Brightness = 0
	light.Parent = plumes[1].part

	-- Emitters around the pad blow outwards along the ground.
	local ground = effectPart(folder, Vector3.one)
	ground.Transparency = 1
	ground.CFrame = CFrame.new(pad + Vector3.new(0, 1, 0))
	local cloud: { ParticleEmitter } = {}
	for index = 1, CLOUD_DIRECTIONS do
		local attachment = Instance.new("Attachment")
		-- Particles leave along the attachment's Y axis: tilted to 10 degrees above the ground.
		attachment.CFrame = CFrame.Angles(0, index / CLOUD_DIRECTIONS * math.pi * 2, 0)
			* CFrame.new(0, 0, -3)
			* CFrame.Angles(math.rad(-80), 0, 0)
		attachment.Parent = ground

		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture = SMOKE
		smoke.Rate = 9
		smoke.Lifetime = NumberRange.new(1.8, 3.2)
		smoke.Speed = NumberRange.new(20, 34)
		smoke.Drag = 1.6
		smoke.SpreadAngle = Vector2.new(16, 10)
		smoke.Rotation = NumberRange.new(0, 360)
		smoke.RotSpeed = NumberRange.new(-35, 35)
		smoke.LightInfluence = 0.4
		smoke.Size = NumberSequence.new(4, 17)
		smoke.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.35, 0.6),
			NumberSequenceKeypoint.new(1, 1),
		})
		smoke.Color =
			ColorSequence.new(Color3.fromRGB(205, 150, 115), Color3.fromRGB(105, 105, 118))
		smoke.Parent = attachment
		table.insert(cloud, smoke)

		local fire = Instance.new("ParticleEmitter")
		fire.Texture = FIRE
		fire.Rate = 26
		fire.Lifetime = NumberRange.new(0.35, 0.75)
		fire.Speed = NumberRange.new(20, 36)
		fire.Drag = 2
		fire.SpreadAngle = Vector2.new(14, 8)
		fire.Rotation = NumberRange.new(0, 360)
		fire.LightEmission = 0.8
		fire.LightInfluence = 0
		fire.ZOffset = 3 -- in front of the smoke
		fire.Size = NumberSequence.new(8, 2.5)
		fire.Transparency = NumberSequence.new(0.1, 1)
		fire.Color = ColorSequence.new(Color3.fromRGB(255, 170, 60), Color3.fromRGB(225, 55, 10))
		fire.Parent = attachment
		table.insert(cloud, fire)
	end
	folder.Parent = Workspace
	return { folder = folder, pad = pad, plumes = plumes, light = light, cloud = cloud }
end

-- `power` runs from 0 (engines off) to 1; `lift` is the height above the pad.
function LaunchFx.update(fx: LaunchFx, lift: number, power: number)
	local time = os.clock()
	local nozzle = fx.pad + Vector3.new(0, 2 + lift, 0)
	for index, plume in fx.plumes do
		local flicker = 1 + math.noise(time * 14, index * 7) * 0.45
		local length = math.max(plume.length * power * flicker, 0.1)
		local width = math.max(plume.width * (0.6 + 0.4 * power) * (2 - flicker), 0.1)
		plume.part.Size = Vector3.new(width, length, width)
		-- Hangs from the nozzle; what would be below the pad is hidden by the floor.
		plume.part.CFrame = CFrame.new(nozzle - Vector3.new(0, length * 0.4, 0))
	end
	fx.light.Brightness = power * (1.6 + math.noise(time * 18, 3) * 1.2)
	if lift > CLOUD_LIFT then
		for _, emitter in fx.cloud do
			emitter.Enabled = false
		end
	end
end

-- The cloud may drift away on its own.
function LaunchFx.stop(fx: LaunchFx)
	for _, emitter in fx.cloud do
		emitter.Enabled = false
	end
	for _, plume in fx.plumes do
		plume.part:Destroy()
	end
	Debris:AddItem(fx.folder, LEFTOVER_SECONDS)
end

return LaunchFx
