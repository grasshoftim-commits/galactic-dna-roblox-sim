--!strict
-- Turns CreatureDef.body into a model. Everything is welded to one anchored, invisible core
-- (the PrimaryPart, sitting at the hitbox centre), so setting core.CFrame moves the creature.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 200, 50)
local ULTRA = Color3.fromRGB(255, 75, 225)

-- Joint seen from the core. All parts that move together hang on the same one, so that only a few
-- welds change per frame.
export type Limb = { weld: Weld, motion: string, pivot: CFrame }

type Paint = { color: Color3, material: Enum.Material, gloss: number? }

local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

-- The same on every creature, whatever its colours are.
local FIXED: { [string]: Paint } = {
	eye = { color = Color3.fromRGB(250, 250, 255), material = SMOOTH, gloss = 0.05 },
	pupil = { color = Color3.fromRGB(15, 12, 20), material = SMOOTH, gloss = 0.1 },
	glint = { color = WHITE, material = NEON },
	bone = { color = Color3.fromRGB(245, 235, 210), material = SMOOTH },
	gold = { color = GOLD, material = NEON },
	rainbow = { color = ULTRA, material = NEON },
}

local CreatureModel = {}

CreatureModel.JOINT = "Joint" -- name of the invisible parts in the joints

-- Does the slot change its colour all the time? Eyes and claws never do.
function CreatureModel.isRainbow(slot: string, ultra: boolean?, trait: Types.Trait?): boolean
	local base = slot:gsub("2$", "")
	if base == "rainbow" then
		return true
	elseif FIXED[base] then
		return false
	end
	local glows = base == "accent" or base == "flame"
	return (trait ~= nil and trait.look == "Rainbow") or (ultra == true and glows)
end

-- Colours of one parent, repainted by a mutation like Gold or Shiny.
local function paintSet(
	main: Color3,
	accent: Color3,
	material: Enum.Material?,
	gloss: number?,
	trait: Types.Trait?
): { [string]: Paint }
	local look = trait and trait.look
	local tint = trait and trait.color
	local skin = material or SMOOTH
	local shade = BLACK
	if look == "Gold" then
		-- Two shades, so that the parts of both parents can still be told apart.
		local _, _, value = main:ToHSV()
		main = Color3.fromRGB(240, 165, 20):Lerp(Color3.fromRGB(255, 205, 50), value)
		accent, shade = Color3.fromRGB(255, 220, 90), Color3.fromRGB(150, 80, 0)
		skin, gloss = SMOOTH, 0.2
	elseif look == "Shiny" then
		-- Opposite colours, bright and polished.
		local hue, saturation, value = main:ToHSV()
		main = Color3.fromHSV(
			(hue + 0.5) % 1,
			math.clamp(saturation, 0.35, 0.75),
			math.max(value, 0.85)
		)
		local accentHue, accentSaturation = accent:ToHSV()
		accent = Color3.fromHSV((accentHue + 0.5) % 1, accentSaturation * 0.7, 1)
		skin, gloss = SMOOTH, 0.25
	elseif look == "Rainbow" then
		skin, gloss = SMOOTH, 0.15
	elseif tint then
		main, accent = main:Lerp(tint, 0.2), accent:Lerp(tint, 0.6)
	end
	return {
		main = { color = main, material = skin, gloss = gloss },
		light = { color = main:Lerp(WHITE, 0.38), material = skin, gloss = gloss },
		dark = { color = main:Lerp(shade, 0.55), material = skin, gloss = gloss },
		accent = { color = accent, material = NEON },
		flame = { color = accent, material = NEON },
	}
end

local function addFlame(part: BasePart, color: Color3, size: number)
	local fire = Instance.new("ParticleEmitter")
	fire.Name = "Flame"
	fire.Texture = FIRE
	fire.Color = ColorSequence.new(color:Lerp(WHITE, 0.3), color)
	fire.LightEmission = 0.8
	fire.Rate = 9
	fire.Lifetime = NumberRange.new(0.4, 0.8)
	fire.Speed = NumberRange.new(1, 2)
	fire.Acceleration = Vector3.new(0, 5, 0)
	fire.SpreadAngle = Vector2.new(30, 30)
	fire.Size = NumberSequence.new(size, 0)
	fire.Transparency = NumberSequence.new(0.35, 1)
	fire.Parent = part
end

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

local function addWeld(from: BasePart, to: BasePart, relative: CFrame): Weld
	local weld = Instance.new("Weld")
	weld.Part0 = from
	weld.Part1 = to
	weld.C0 = relative
	weld.Parent = to
	return weld
end

-- Invisible part in a joint; the parts of the limb are welded to it.
local function addJoint(core: BasePart, pivot: CFrame): (BasePart, Weld)
	local hub = Instance.new("Part")
	hub.Name = CreatureModel.JOINT
	hub.Size = Vector3.one * 0.05
	hub.Transparency = 1
	hub.Massless = true
	hub.CanCollide = false
	hub.CanTouch = false
	hub.CanQuery = false
	hub.CastShadow = false
	hub.CFrame = pivot
	hub.Parent = core.Parent
	return hub, addWeld(core, hub, pivot)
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

local function addGlow(core: BasePart, size: Vector3, color: Color3, rate: number)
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
	sparkles.Rate = rate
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
	trait: Types.Trait?
): (Model, { Limb })
	local traitColor = trait and trait.color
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

	-- Colour and material by slot; a mixed creature has a second set from the other parent.
	local own = paintSet(def.main, def.accent, def.material, def.gloss, trait)
	local second = def.second
	local other = if second
		then paintSet(second.main, second.accent, second.material, second.gloss, trait)
		else own

	local limbs: { Limb } = {}
	local hubs: { [string]: BasePart } = {}
	local neck: Vector3? = nil -- the whole head nods around the same point
	for _, entry in def.body do
		local shape = entry[1] :: string
		local size = entry[2] :: Vector3
		local offset = entry[3] :: Vector3
		local slot = entry[4] :: string
		local turn = entry[5]
		local rotation = if typeof(turn) == "CFrame"
			then turn
			else CFrame.Angles(0, 0, math.rad(turn or 0))
		local base = slot:gsub("2$", "")
		local paint = FIXED[base] or (if base == slot then own else other)[base]
		local color = paint.color
		if CreatureModel.isRainbow(slot, def.ultra, trait) then
			-- Start of the rainbow; CreatureVisuals keeps it moving.
			color = Color3.fromHSV((offset.Y - offset.Z) * 0.07 % 1, 0.75, 1)
		end

		local part = createPart(shape)
		part.Name = slot
		part.Size = size * scale
		part.Color = color
		part.Material = paint.material
		part.Reflectance = paint.gloss or 0
		part.Anchored = false
		part.Massless = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = true
		part.CastShadow = base == "main"
		if base == "flame" then
			addFlame(part, color, math.min(size.X, size.Z) * scale)
		end

		local relative = CFrame.new(offset * scale) * rotation
		part.CFrame = relative
		part.Parent = model

		local motion = entry[6] :: string?
		if motion then
			local joint = entry[7] :: Vector3?
			if not joint and motion == "head" then
				neck = neck or defaultJoint(motion, size, offset)
				joint = neck
			end
			local at = (joint or defaultJoint(motion, size, offset)) * scale
			local pivot = CFrame.new(at)
			local key = string.format("%s %.2f %.2f %.2f", motion, at.X, at.Y, at.Z)
			local hub = hubs[key]
			if not hub then
				local created, weld = addJoint(core, pivot)
				hub = created
				hubs[key] = created
				table.insert(limbs, { weld = weld, motion = motion, pivot = pivot })
			end
			addWeld(hub, part, pivot:Inverse() * relative)
		else
			addWeld(core, part, relative)
		end
	end

	if def.ultra then
		addGlow(core, core.Size, traitColor or ULTRA, 24)
	elseif traitColor then
		addGlow(core, core.Size, traitColor, if trait and trait.look then 14 else 6)
	end
	return model, limbs
end

return CreatureModel
