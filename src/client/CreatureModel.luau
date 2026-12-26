--!strict
-- Turns CreatureDef.body into a model. Everything is welded to one anchored, invisible core
-- (the PrimaryPart, sitting at the hitbox centre), so setting core.CFrame moves the creature.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local BLACK = Color3.new(0, 0, 0)

-- Part that moves relative to the body. `pivot` is the joint, `rest` the part, both seen from the core.
export type Limb = { weld: Weld, motion: string, pivot: CFrame, rest: CFrame }

local CreatureModel = {}

-- Joint of parts that do not name one: legs hang from their top, crawling legs start at the inner end.
local function defaultJoint(motion: string, size: Vector3, offset: Vector3): Vector3
	if motion == "legA" or motion == "legB" or motion == "ear" then
		local half = if motion == "ear" then -size.Y / 2 else size.Y / 2
		return offset + Vector3.new(0, half, 0)
	elseif motion == "crawlA" or motion == "crawlB" then
		return offset - Vector3.new(math.sign(offset.X) * size.X / 2, 0, 0)
	elseif motion == "tail" then
		return offset - Vector3.new(0, 0, size.Z / 2)
	end
	return Vector3.new(0, offset.Y * 0.5, -1.5) -- head: nods around the neck
end

local function createPart(shape: string): BasePart
	if shape == "Wedge" then
		return Instance.new("WedgePart")
	end
	local part = Instance.new("Part")
	if shape == "Cylinder" then
		part.Shape = Enum.PartType.Cylinder -- axis is X, like every Roblox cylinder
	elseif shape == "Sphere" then
		-- Ball parts are always uniform; a sphere mesh stretches to the part size.
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	return part
end

local function addGlow(core: BasePart, size: Vector3, color: Color3)
	local radius = math.max(size.X, size.Y, size.Z)

	local light = Instance.new("PointLight")
	light.Name = "TraitLight"
	light.Color = color
	light.Brightness = 1.5
	light.Range = math.clamp(radius * 1.8, 8, 24)
	light.Shadows = false
	light.Parent = core

	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Name = "TraitSparkles"
	sparkles.Texture = SPARKLE
	sparkles.Color = ColorSequence.new(color)
	sparkles.LightEmission = 1
	sparkles.Rate = 6
	sparkles.Lifetime = NumberRange.new(0.8, 1.4)
	sparkles.Speed = NumberRange.new(0.5, 1.5)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.6),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparkles.Parent = core
end

function CreatureModel.build(
	def: Types.CreatureDef,
	scale: number,
	traitColor: Color3?
): (Model, { Limb })
	local model = Instance.new("Model")
	model.Name = def.id

	-- As large as the body, so particles spawn all around it.
	local core = Instance.new("Part")
	core.Name = "Core"
	core.Size = def.size * scale
	core.CFrame = CFrame.identity
	core.Transparency = 1
	core.Anchored = true
	core.CanCollide = false
	core.CanTouch = false
	core.CanQuery = false
	core.CastShadow = false
	core.Parent = model
	model.PrimaryPart = core

	local accent = if traitColor then def.accent:Lerp(traitColor, 0.6) else def.accent
	local main = if traitColor then def.main:Lerp(traitColor, 0.2) else def.main
	local dark = def.main:Lerp(BLACK, 0.55)

	local limbs: { Limb } = {}
	local material = def.material or Enum.Material.SmoothPlastic
	for _, entry in def.body do
		local shape = entry[1] :: string
		local size = entry[2] :: Vector3
		local offset = entry[3] :: Vector3
		local slot = entry[4] :: string
		local roll = (entry[5] or 0) :: number

		local part = createPart(shape)
		part.Name = slot
		part.Size = size * scale
		part.Color = if slot == "accent" then accent elseif slot == "dark" then dark else main
		part.Material = if slot == "accent" then Enum.Material.Neon else material
		part.Anchored = false
		part.Massless = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = true
		part.CastShadow = slot == "main"

		local relative = CFrame.new(offset * scale) * CFrame.Angles(0, 0, math.rad(roll))
		part.CFrame = relative
		part.Parent = model

		local weld = Instance.new("Weld")
		weld.Part0 = core
		weld.Part1 = part
		weld.C0 = relative
		weld.Parent = part

		local motion = entry[6] :: string?
		if motion then
			local joint = (entry[7] or defaultJoint(motion, size, offset)) :: Vector3
			local pivot = CFrame.new(joint * scale)
			table.insert(limbs, {
				weld = weld,
				motion = motion,
				pivot = pivot,
				rest = pivot:Inverse() * relative,
			})
		end
	end

	if traitColor then
		addGlow(core, core.Size, traitColor)
	end
	return model, limbs
end

return CreatureModel
