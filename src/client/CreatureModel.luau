--!strict
-- Turns CreatureDef.body into a model. Everything is welded to one anchored, invisible core
-- (the PrimaryPart, sitting at the hitbox centre), so setting core.CFrame moves the creature.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BrickGrid = require(Shared.BrickGrid)
local Config = require(Shared.Config)
local BrickBlocks = require(script.Parent.BrickBlocks)
local BrickMesh = require(script.Parent.BrickMesh)
local BrickPaint = require(script.Parent.BrickPaint)
local Hybrids = require(Shared.Hybrids)
local Types = require(Shared.Types)

local Meshes = Shared:WaitForChild("CreatureMeshes")

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 200, 50)

-- Joint seen from the core. All parts that move together hang on the same one, so that only a few
-- welds change per frame.
export type Limb = {
	weld: Weld,
	motion: string, -- see Types; "trunk" is the body, "rider" everything that is fixed to it
	pivot: CFrame,
	parts: number, -- how many hang on it
	chain: Chain?, -- how it bends, see Gait
	on: Limb?, -- sits on this head: ears, horns, a trunk
	-- Only for legs that stand on the ground:
	foot: Vector3?, -- middle of the sole, seen from the joint
	rear: boolean?, -- one of the hind legs of something on all fours
	quad: boolean?, -- it has front and hind legs
}

-- A piece that has bones along one axis as soon as it is made of bricks.
export type Chain = {
	sculpt: Sculpt,
	axis: Vector3,
	size: Vector3,
	place: CFrame, -- seen from the joint
	fromEnd: boolean, -- the joint is at the last bone
	rig: BrickMesh.Rig,
}

-- Glowing texture of a mesh; CreatureVisuals makes the lava in it pulsate.
export type Skin = {
	surface: SurfaceAppearance,
	color: Color3,
	tint: Color3,
	strength: number,
	height: number,
	rainbow: boolean, -- changes its colour all the time
}

-- A textured mesh that turns into building bricks when somebody comes near.
export type Sculpt = {
	part: BasePart,
	mesh: string, -- name in BrickMesh
	tint: Color3?,
	reflectance: number,
	bricks: { MeshPart }?,
	coarse: boolean?, -- the bricks are the large ones for far away
	bones: { { Bone } }?, -- of every part of the bricks, while they can bend
	-- Only for creatures without a smooth mesh; the part is a plain rounded body in its place:
	step: number?, -- see BrickBlocks
	blocks: { Part }?,
}

type Paint = { color: Color3, material: Enum.Material, gloss: number? }

local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

-- The same on every creature, whatever its colours are.
local FIXED: { [string]: Paint } = {
	eye = { color = Color3.fromRGB(250, 250, 255), material = SMOOTH, gloss = 0.05 },
	pupil = { color = Color3.fromRGB(15, 12, 20), material = SMOOTH, gloss = 0.1 },
	glint = { color = WHITE, material = NEON },
	bone = { color = Color3.fromRGB(245, 235, 210), material = SMOOTH },
	gold = { color = GOLD, material = NEON },
	metal = { color = Color3.fromRGB(235, 165, 45), material = Enum.Material.Metal, gloss = 0.12 },
	ice = { color = Color3.fromRGB(110, 235, 250), material = SMOOTH, gloss = 0.05 },
	crystal = { color = Color3.fromRGB(35, 105, 200), material = SMOOTH, gloss = 0.05 },
	steel = { color = Color3.fromRGB(62, 64, 76), material = SMOOTH },
	plasma = { color = Color3.fromRGB(150, 120, 255), material = NEON },
}

local CreatureModel = {}

CreatureModel.boneSpot = BrickMesh.boneSpot
CreatureModel.boneAt = BrickMesh.boneAt

local addHalo: (core: BasePart, tier: number, own: { Color3 }?) -> ()

CreatureModel.JOINT = "Joint" -- name of the invisible parts in the joints
CreatureModel.ROAR = "Roar" -- name of the emitters that only work while the creature roars

-- Does the slot change its colour all the time? Eyes and claws never do.
function CreatureModel.isRainbow(slot: string, trait: Types.Trait?): boolean
	local base = slot:gsub("2$", "")
	return trait ~= nil and trait.look == "Rainbow" and not FIXED[base]
end

-- Colours of one parent, repainted by a mutation like Gold.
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
	elseif look == "Diamond" then
		-- Cut ice: pale blue, but light and dark parts stay apart.
		local _, _, value = main:ToHSV()
		main = Color3.fromRGB(95, 190, 235):Lerp(Color3.fromRGB(225, 250, 255), value)
		accent, shade = Color3.fromRGB(200, 250, 255), Color3.fromRGB(30, 90, 170)
		skin, gloss = SMOOTH, 0.3
	elseif look == "Rainbow" then
		skin, gloss = SMOOTH, 0.15
	elseif tint then
		main, accent = main:Lerp(tint, 0.2), accent:Lerp(tint, 0.6)
	end
	return {
		main = { color = main, material = skin, gloss = gloss },
		skin = { color = main, material = skin, gloss = gloss },
		light = { color = main:Lerp(WHITE, 0.38), material = skin, gloss = gloss },
		dark = { color = main:Lerp(shade, 0.55), material = skin, gloss = gloss },
		accent = { color = accent, material = NEON },
		flame = { color = accent, material = NEON },
		lava = { color = accent, material = NEON },
	}
end

-- Is it a part with flowing lava? CreatureVisuals keeps it moving.
function CreatureModel.isLava(slot: string): boolean
	return slot == "lava" or slot == "lava2"
end

-- Painted bricks have no colour of their own, their picture comes in the wanted one.
local function paintBrick(sculpt: Sculpt, brick: MeshPart, own: Color3?, color: Color3)
	if own then
		brick.Color = color
	else
		brick.TextureContent = BrickPaint.get(BrickMesh.skinOf(sculpt.mesh), color)
	end
end

-- Shows a piece without a smooth mesh as a few large blocks: in pictures and wherever its bricks cannot
-- be built.
local function addBlocks(sculpt: Sculpt)
	local part, step = sculpt.part, sculpt.step
	if not step or sculpt.blocks then
		return
	end
	local created: { Part } = {}
	for _, block in BrickBlocks.get((sculpt.mesh:gsub("@.*$", "")), step) do
		local piece = Instance.new("Part")
		piece.Name = "Block"
		piece.Size = block.size * part.Size
		piece.Material = if block.glows then NEON else SMOOTH
		piece.Reflectance = if block.glows then 0 else sculpt.reflectance
		piece.Color = BrickBlocks.tinted(block.color, block.glows, sculpt.tint)
		piece:SetAttribute("Own", block.color)
		piece.Massless = true
		piece.CanCollide = false
		piece.CanTouch = false
		piece.CanQuery = false
		piece.CastShadow = part.CastShadow
		local relative = CFrame.new(block.offset * part.Size)
		piece.CFrame = part.CFrame * relative
		local weld = Instance.new("Weld")
		weld.Part0 = part
		weld.Part1 = piece
		weld.C0 = relative
		weld.Parent = piece
		piece.Parent = part
		table.insert(created, piece)
	end
	sculpt.blocks = created
	part.Transparency = 1
end

-- Swaps between the smooth mesh and its bricks, `coarse` means the large ones for far away. Returns
-- false while the bricks are being built.
function CreatureModel.setBricks(sculpt: Sculpt, wanted: boolean, coarse: boolean?): boolean
	local part = sculpt.part
	local name = sculpt.mesh
	if sculpt.step and BrickMesh.isMissing(name) then
		addBlocks(sculpt) -- there is nothing smooth to go back to
		return true
	end
	local bricks = sculpt.bricks
	if bricks and wanted and (sculpt.coarse or false) ~= (coarse or false) then
		if not BrickMesh.get(name) then
			return false
		end
		CreatureModel.setBricks(sculpt, false)
		bricks = nil
	end
	if wanted and not bricks then
		local blocks = BrickMesh.get(name)
		if not blocks then
			return BrickMesh.isMissing(name)
		end
		local created: { MeshPart } = {}
		local axis = if coarse then nil else BrickMesh.axisOf(name)
		local rig = BrickMesh.rig((name:gsub("@.*$", "")))
		local bones: { { Bone } } = {}
		for _, block in blocks do
			local brick = block.part:Clone()
			brick.Name = "Bricks"
			brick.Size = block.size * part.Size
			brick.Material = if block.color then NEON else SMOOTH
			brick.Reflectance = if block.color then 0 else sculpt.reflectance
			paintBrick(sculpt, brick, block.color, CreatureModel.brickColor(sculpt, block.color))
			brick:SetAttribute("Own", block.color)
			brick.Massless = true
			brick.Anchored = false
			brick.CanCollide = false
			brick.CanTouch = false
			brick.CanQuery = false
			brick.CastShadow = part.CastShadow
			local relative = CFrame.new(block.offset * part.Size)
			brick.CFrame = part.CFrame * relative
			local weld = Instance.new("Weld")
			weld.Part0 = part
			weld.Part1 = brick
			weld.C0 = relative
			weld.Parent = brick
			if axis and rig then
				local row: { Bone } = {}
				for i = 1, rig.bones do
					local bone = Instance.new("Bone")
					bone.Name = `Bone{i}`
					local along = BrickMesh.boneSpot(rig, axis, i)
					bone.CFrame = CFrame.new((along - block.offset) * part.Size)
					bone.Parent = brick
					row[i] = bone
				end
				table.insert(bones, row)
			end
			brick.Parent = part
			table.insert(created, brick)
		end
		sculpt.bricks = created
		sculpt.bones = if axis then bones else nil
		sculpt.coarse = coarse
		for _, block in sculpt.blocks or {} do
			block:Destroy()
		end
		sculpt.blocks = nil
		bricks = created
	end
	if bricks and not wanted then
		for _, brick in bricks do
			brick:Destroy() -- BrickMesh may need the room
		end
		sculpt.bricks = nil
		sculpt.bones = nil
	end
	part.Transparency = if wanted or sculpt.blocks then 1 else 0
	return true
end

-- Glowing bricks keep some of their own colour, all others are painted in it already.
function CreatureModel.brickColor(sculpt: Sculpt, own: Color3?): Color3
	local tint = sculpt.tint or WHITE
	return if own then own:Lerp(tint, if sculpt.tint then 0.5 else 0) else tint
end

-- Paints all bricks, e.g. red while the creature is angry; nil gives the usual colour back.
function CreatureModel.tintBricks(sculpt: Sculpt, tint: Color3?)
	for _, brick in sculpt.bricks or {} do
		local own = brick:GetAttribute("Own") :: Color3?
		local color = CreatureModel.brickColor(sculpt, own)
		paintBrick(sculpt, brick, own, if tint then color:Lerp(tint, 0.5) else color)
	end
	for _, block in sculpt.blocks or {} do
		local own = block:GetAttribute("Own") :: Color3
		local color = BrickBlocks.tinted(own, block.Material == NEON, sculpt.tint)
		block.Color = if tint then color:Lerp(tint, 0.5) else color
	end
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
	if motion == "legA" or motion == "legB" or motion:match("^stride") or motion == "ear" then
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
	local name = shape:match("^Mesh:(.+)$")
	if name then
		local template = Meshes:FindFirstChild(name)
		if template and template:IsA("MeshPart") then
			return template:Clone()
		end
		-- The sculpted creatures have only bricks; until those are ready something round stands there.
		assert(BrickGrid.has(name), `no mesh {name}`)
		shape = "Sphere"
	end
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

local function emitterAt(core: BasePart, at: Vector3): ParticleEmitter
	local spot = Instance.new("Attachment")
	spot.Name = "AuraSpot"
	spot.Position = at
	local emitter = Instance.new("ParticleEmitter")
	emitter.Parent = spot
	spot.Parent = core
	return emitter
end

-- Emitter that only works while the creature roars.
local function onRoar(emitter: ParticleEmitter)
	emitter.Name = CreatureModel.ROAR
	emitter.Enabled = false
end

-- Sparks, flames, smoke and dripping lava around the rarer creatures. Only for the looks.
-- `mouth` is the joint of the head, so that the breath follows it.
local function addAura(
	core: BasePart,
	mouth: BasePart,
	aura: Types.Aura,
	color: Color3,
	scale: number
)
	-- Lava turns yellow where it is hot, electricity white.
	local hot = if color.R > color.B then Color3.fromRGB(255, 190, 90) else WHITE
	local bright = color:Lerp(hot, 0.5)
	if aura.light > 0 then
		local light = Instance.new("PointLight")
		light.Name = "AuraLight"
		light.Color = color
		light.Brightness = 1.6
		light.Range = aura.light * scale
		light.Shadows = false
		light.Parent = core
	end
	if aura.embers > 0 then
		local embers = Instance.new("ParticleEmitter")
		embers.Name = "AuraEmbers"
		embers.Texture = SPARKLE
		embers.Color = ColorSequence.new(bright, color)
		embers.LightEmission = 1
		embers.Rate = aura.embers
		embers.Lifetime = NumberRange.new(1, 2)
		embers.Speed = NumberRange.new(0.5, 2)
		embers.Acceleration = Vector3.new(0, 3, 0)
		embers.SpreadAngle = Vector2.new(180, 180)
		embers.Size = NumberSequence.new(0.45 * scale, 0)
		embers.Parent = core
	end
	if aura.flames > 0 then
		local flames = Instance.new("ParticleEmitter")
		flames.Name = "AuraFlames"
		flames.Texture = FIRE
		flames.Color = ColorSequence.new(bright, color)
		flames.LightEmission = 1
		flames.Rate = aura.flames
		flames.Lifetime = NumberRange.new(0.8, 1.3)
		flames.Speed = NumberRange.new(1, 2)
		flames.Acceleration = Vector3.new(0, 4, 0)
		flames.Rotation = NumberRange.new(-20, 20)
		flames.Size = NumberSequence.new(core.Size.Y * 0.5, core.Size.Y * 0.15)
		flames.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		flames.ZOffset = -2 -- behind the body
		flames.Parent = core
	end
	for _, crater in aura.smoke or {} do
		local smoke = emitterAt(core, crater * scale)
		smoke.Texture = SMOKE
		smoke.Color = ColorSequence.new(color:Lerp(BLACK, 0.4), Color3.fromRGB(60, 55, 60))
		smoke.Rate = 5
		smoke.Lifetime = NumberRange.new(1.5, 2.5)
		smoke.Speed = NumberRange.new(2, 3)
		smoke.SpreadAngle = Vector2.new(12, 12)
		smoke.RotSpeed = NumberRange.new(-30, 30)
		smoke.Size = NumberSequence.new(0.8 * scale, 2.6 * scale)
		smoke.Transparency = NumberSequence.new(0.45, 1)

		if aura.roars then
			-- Fountain of lava.
			local fountain = emitterAt(core, crater * scale)
			fountain.Texture = SPARKLE
			fountain.Color = ColorSequence.new(bright, color)
			fountain.LightEmission = 1
			fountain.Rate = 90
			fountain.Lifetime = NumberRange.new(1, 1.6)
			fountain.Speed = NumberRange.new(16, 26)
			fountain.Acceleration = Vector3.new(0, -32, 0)
			fountain.SpreadAngle = Vector2.new(24, 24)
			fountain.Size = NumberSequence.new(1.5 * scale, 0.4 * scale)
			onRoar(fountain)
		end
	end
	for _, edge in aura.drips or {} do
		local drips = emitterAt(core, edge * scale)
		drips.Texture = SPARKLE
		drips.Color = ColorSequence.new(bright, color)
		drips.LightEmission = 1
		drips.Rate = 5
		drips.Lifetime = NumberRange.new(0.6, 0.8)
		drips.Speed = NumberRange.new(0, 0.4)
		drips.Acceleration = Vector3.new(0, -14, 0)
		drips.Size = NumberSequence.new(0.55 * scale, 0.2 * scale)
	end
	if aura.breath then
		local plasma = emitterAt(mouth, aura.breath * scale - mouth.Position)
		plasma.Texture = FIRE
		plasma.Color =
			ColorSequence.new(Color3.fromRGB(190, 235, 255), Color3.fromRGB(130, 70, 255))
		plasma.LightEmission = 1
		plasma.EmissionDirection = Enum.NormalId.Front
		plasma.Rate = 70
		plasma.Lifetime = NumberRange.new(0.35, 0.6)
		plasma.Speed = NumberRange.new(18, 26)
		plasma.SpreadAngle = Vector2.new(9, 9)
		plasma.Size = NumberSequence.new(0.9 * scale, 3.4 * scale)
		plasma.Transparency = NumberSequence.new(0.2, 1)
		if aura.roars then
			onRoar(plasma)
		end
	end
end

-- The shimmer that belongs to a rarity: soft light all around the body, slowly turning rays from
-- the ground and glittering stars. Every rarity has its own colours and adds something.
type Halo = { colors: { Color3 }, glow: number, rays: number, stars: number }
local rgb = Color3.fromRGB
local HALOS: { [number]: Halo } = {
	[5] = { colors = { rgb(255, 235, 130), rgb(255, 190, 30) }, glow = 6, rays = 0, stars = 14 },
	[6] = { colors = { rgb(255, 120, 130), rgb(225, 25, 60) }, glow = 7, rays = 4, stars = 18 },
	[7] = { colors = { rgb(225, 255, 255), rgb(90, 220, 255) }, glow = 7, rays = 7, stars = 24 },
	[8] = { colors = { rgb(215, 150, 255), rgb(90, 40, 255) }, glow = 8, rays = 9, stars = 34 },
	[9] = { colors = { rgb(255, 255, 255), rgb(255, 220, 120) }, glow = 9, rays = 12, stars = 44 },
	[10] = { colors = { rgb(235, 255, 130), rgb(120, 240, 30) }, glow = 9, rays = 12, stars = 44 },
	[11] = { colors = { rgb(255, 190, 90), rgb(255, 80, 15) }, glow = 9, rays = 12, stars = 44 },
	[12] = { colors = { rgb(255, 250, 205), rgb(255, 215, 90) }, glow = 9, rays = 12, stars = 44 },
	[13] = { colors = { rgb(255, 165, 200), rgb(225, 35, 105) }, glow = 9, rays = 12, stars = 44 },
	[14] = { colors = { rgb(150, 255, 235), rgb(20, 190, 185) }, glow = 9, rays = 12, stars = 44 },
	[15] = { colors = { rgb(255, 220, 150), rgb(235, 125, 40) }, glow = 9, rays = 12, stars = 44 },
	[16] = { colors = { rgb(170, 255, 225), rgb(40, 235, 160) }, glow = 8, rays = 8, stars = 26 }, -- secret
	[Hybrids.ULTRA_TIER] = { colors = {}, glow = 8, rays = 8, stars = 24 }, -- in its own colours
}
local FADE_IN_OUT = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.4, 0.86),
	NumberSequenceKeypoint.new(1, 1),
})

function addHalo(core: BasePart, tier: number, own: { Color3 }?)
	local halo = HALOS[tier]
	if not halo then
		return
	end
	local size = math.max(core.Size.X, core.Size.Y, core.Size.Z)
	local pair = own or halo.colors
	local colors = ColorSequence.new(pair[1], pair[2])

	-- Big soft clouds that follow the body and overlap to a glowing shell.
	local shell = Instance.new("ParticleEmitter")
	shell.Name = "Halo"
	shell.Texture = SPARKLE
	shell.Color = colors
	shell.LightEmission = 1
	shell.LockedToPart = true
	shell.Rate = halo.glow
	shell.Lifetime = NumberRange.new(1.4, 2)
	shell.Speed = NumberRange.new(0)
	shell.RotSpeed = NumberRange.new(-25, 25)
	shell.Rotation = NumberRange.new(0, 360)
	shell.Size = NumberSequence.new(size * 0.55, size * 0.85)
	shell.Transparency = FADE_IN_OUT
	shell.ZOffset = -size * 0.3 -- behind the body, so that it shines around the outline
	shell.Parent = core

	local stars = Instance.new("ParticleEmitter")
	stars.Name = "HaloStars"
	stars.Texture = SPARKLE
	stars.Color = colors
	stars.LightEmission = 1
	stars.Rate = halo.stars
	stars.Lifetime = NumberRange.new(0.6, 1.4)
	stars.Speed = NumberRange.new(0.4, 1.6)
	stars.SpreadAngle = Vector2.new(180, 180)
	stars.RotSpeed = NumberRange.new(-120, 120)
	stars.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.4, 0.3 + size * 0.045),
		NumberSequenceKeypoint.new(1, 0),
	})
	stars.Parent = core

	if halo.rays > 0 then
		-- Streaks of light that rise from the feet.
		local feet = Instance.new("Attachment")
		feet.Name = "HaloFeet"
		feet.Position = Vector3.new(0, -core.Size.Y * 0.4, 0)
		feet.Parent = core
		local rays = Instance.new("ParticleEmitter")
		rays.Name = "HaloRays"
		rays.Texture = SPARKLE
		rays.Color = colors
		rays.LightEmission = 1
		rays.Rate = halo.rays
		rays.Lifetime = NumberRange.new(0.9, 1.5)
		rays.Speed = NumberRange.new(size * 0.5, size * 0.8)
		rays.SpreadAngle = Vector2.new(28, 28)
		rays.Orientation = Enum.ParticleOrientation.VelocityParallel
		rays.Squash = NumberSequence.new(3)
		rays.Size = NumberSequence.new(size * 0.1, 0)
		rays.Transparency = NumberSequence.new(0.35, 1)
		rays.Parent = feet
	end
end

-- Along which axis a piece bends, or nil. The trunk is the first piece without a motion.
local BENDING = {
	legA = "y",
	legB = "y",
	strideA = "y",
	strideB = "y",
	hind = "y",
	wingL = "x",
	wingR = "x",
	snout = "y",
}
-- What sits on a head and moves on its own; everything else there is stiff like horns.
local function toppingOf(mesh: string): string
	if mesh:match("ears?$") or mesh:match("tufts$") or mesh:match("snakes$") then
		return "tip"
	elseif mesh:match("trunk$") then
		return "snout"
	elseif mesh:match("jaws$") then
		return "jaw"
	end
	return "horn"
end

-- Everything with the motion "head" in a body belongs together: a neck carries the head that comes after
-- it in the list, and a head carries its jaws, ears and horns. There may be several such groups.
type Role = { motion: string, on: number? } -- index of the piece that it sits on
local function headRoles(body: { Types.BodyPart }): { [number]: Role }
	local roles: { [number]: Role } = {}
	local neck: number?, head: number? = nil, nil
	local real = false -- is `head` one by its name?
	for place, entry in body do
		if entry[6] ~= "head" then
			continue
		end
		local mesh = (entry[1] :: string):match("^Mesh:(.+)$")
		if not mesh then
			-- The crown of an ultra creature.
			local on = head or neck
			roles[place] = { motion = if on then "horn" else "head", on = on }
		elseif mesh:match("neck$") and not (head and not real) then
			roles[place] = { motion = "head" }
			neck, head, real = place, nil, false
		elseif mesh:find("head", 1, true) then
			roles[place] = { motion = "head", on = if real then nil else head or neck }
			head, real = place, true
		elseif head or neck then
			roles[place] = { motion = toppingOf(mesh), on = head or neck }
		else
			roles[place] = { motion = "head" }
			head, real = place, false
		end
	end
	return roles
end

local LONG = { tail = true, sting = true, head = true, clawL = true, clawR = true }
local function axisFor(mesh: string, size: Vector3, motion: string?, isTrunk: boolean): string?
	local rig = BrickMesh.rig(mesh)
	if not rig then
		return nil
	elseif rig.style == "i" or rig.style == "t" then
		return "y" -- these bones have places of their own
	elseif rig.style ~= "-" then
		return "z"
	elseif isTrunk then
		return if size.Y > size.Z * 1.25 then "y" else "z"
	elseif motion and LONG[motion] then
		return if size.Y > size.Z * 1.2 then "y" else "z"
	end
	return if motion then BENDING[motion] else nil
end
local AXES: { [string]: Vector3 } = { x = Vector3.xAxis, y = Vector3.yAxis, z = Vector3.zAxis }

-- Names of the brick pieces of a creature, for BrickMesh.pin.
function CreatureModel.pieces(def: Types.CreatureDef, trait: Types.Trait?): { string }
	local pale = trait ~= nil and trait.look ~= nil
	local names: { string } = {}
	local trunk = false
	local roles = headRoles(def.body)
	for place, entry in def.body do
		local mesh = (entry[1] :: string):match("^Mesh:(.+)$")
		if mesh and BrickGrid.has(mesh) then
			local size = entry[2] :: Vector3
			local role = roles[place]
			local motion = if role then role.motion else entry[6] :: string?
			local axis = axisFor(mesh, size, motion, not motion and not trunk)
			trunk = trunk or not motion
			local name = BrickMesh.named(mesh, axis, pale)
			if not table.find(names, name) then
				table.insert(names, name)
			end
		end
	end
	return names
end

-- Blocks for a piece without a smooth mesh, nil for all others.
local function blockStep(def: Types.CreatureDef, mesh: string, size: Vector3): number?
	if Meshes:FindFirstChild(mesh) or not BrickGrid.has(mesh) then
		return nil
	end
	return BrickBlocks.step(mesh, size, math.max(def.size.X, def.size.Y, def.size.Z))
end

-- Does the slow part of `chunky` before the model is built. Yields, so nothing hitches.
function CreatureModel.prepare(def: Types.CreatureDef)
	for _, entry in def.body do
		local mesh = (entry[1] :: string):match("^Mesh:(.+)$")
		local step = if mesh then blockStep(def, mesh, entry[2]) else nil
		if mesh and step then
			BrickBlocks.get(mesh, step, BrickBlocks.pause)
		end
	end
end

-- For pictures and other places that never show the bricks: creatures without a smooth mesh are made
-- of large blocks there. Everybody else stays as it is.
function CreatureModel.chunky(sculpts: { Sculpt })
	for _, sculpt in sculpts do
		addBlocks(sculpt)
	end
end

-- The same without a hitch, for a creature in the world whose bricks have no room at the moment.
local busy: { [{ Sculpt }]: boolean } = {}
function CreatureModel.chunkySoon(def: Types.CreatureDef, sculpts: { Sculpt })
	if busy[sculpts] then
		return
	end
	local open = false
	for _, sculpt in sculpts do
		open = open or (sculpt.step ~= nil and not sculpt.blocks and not sculpt.bricks)
	end
	if not open then
		return
	end
	busy[sculpts] = true
	task.spawn(function()
		local ok, problem = pcall(CreatureModel.prepare, def)
		busy[sculpts] = nil
		if not ok then
			warn(problem)
			return
		end
		for _, sculpt in sculpts do
			-- Meanwhile it may be gone or have its bricks.
			if sculpt.part.Parent and not sculpt.bricks then
				addBlocks(sculpt)
			end
		end
	end)
end

local WALKS = { legA = true, legB = true, strideA = true, strideB = true, hind = true }
local GROUNDED = 0.16 -- of the height; whatever ends higher is an arm
local HIPS = 0.2 -- of the height; a limb that hangs that much higher than the hips is a long arm

-- Middle of the lower side of a piece.
local function sole(place: CFrame, size: Vector3): Vector3
	local x, y, z = place.XVector, place.YVector, place.ZVector
	local reach = math.abs(x.Y) * size.X + math.abs(y.Y) * size.Y + math.abs(z.Y) * size.Z
	return place.Position - Vector3.new(0, reach / 2, 0)
end

-- Tells legs from arms, and front from hind legs.
local function sortLegs(limbs: { Limb }, size: Vector3)
	local hips = math.huge
	for _, limb in limbs do
		local foot = limb.foot
		if foot then
			if limb.pivot.Y + foot.Y > size.Y * (GROUNDED - 0.5) or foot.Y > -size.Y * 0.04 then
				limb.foot = nil
			else
				hips = math.min(hips, limb.pivot.Y)
			end
		end
	end
	local front, back = math.huge, -math.huge
	for _, limb in limbs do
		if limb.foot and limb.pivot.Y > hips + size.Y * HIPS then
			limb.foot = nil
		elseif limb.foot then
			front = math.min(front, limb.pivot.Z)
			back = math.max(back, limb.pivot.Z)
		end
	end
	local quad = back - front > size.Z * 0.15
	for _, limb in limbs do
		if limb.foot then
			limb.quad = quad
			limb.rear = quad and limb.pivot.Z > (front + back) / 2
		end
	end
end

function CreatureModel.build(
	def: Types.CreatureDef,
	scale: number,
	trait: Types.Trait?
): (Model, { Limb }, { Skin }, { Sculpt })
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
	local skins: { Skin } = {}
	local sculpts: { Sculpt } = {}
	local mouth = core
	local hubs: { [string]: Limb } = {}
	local trunk = false
	local roles = headRoles(def.body)
	local carriers: { [number]: Limb } = {} -- necks and heads by their place in the list
	local neck: Vector3? = nil -- the whole head nods around the same point
	for order, entry in def.body do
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
		if CreatureModel.isRainbow(slot, trait) then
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
		part.CastShadow = base == "main" or base == "skin"
		local surface = part:FindFirstChildOfClass("SurfaceAppearance")
		local meshName = shape:match("^Mesh:(.+)$")
		local motion = entry[6] :: string?
		local joint = entry[7] :: Vector3?
		local role = roles[order]
		local on: Limb? = nil
		if role then
			motion = role.motion
			on = if role.on then carriers[role.on] else nil
			if motion ~= "head" then
				joint = offset
					+ (
						if motion == "tip"
							then Vector3.new(0, -size.Y / 2, 0)
							else Vector3.new(
								0,
								size.Y / 2,
								if motion == "jaw" then size.Z / 2 else 0
							)
					)
			end
		end
		local axis: string? = nil
		local bent: Sculpt? = nil
		if meshName and BrickGrid.has(meshName) then
			axis = axisFor(meshName, size, motion, not motion and not trunk)
			trunk = trunk or not motion
			local gold = trait ~= nil and trait.look == "Gold"
			local toxic = if base ~= slot and second then second.tint else nil
			local sculpt: Sculpt = {
				part = part,
				mesh = BrickMesh.named(meshName, axis, trait ~= nil and trait.look ~= nil),
				tint = if gold
					then GOLD
					elseif trait and trait.look == "Rainbow" then color
					elseif toxic then WHITE:Lerp(toxic, 0.6)
					elseif traitColor then WHITE:Lerp(
						traitColor,
						if trait and trait.look then 0.75 else 0.35
					)
					else nil,
				reflectance = if gold then 0.25 else paint.gloss or 0,
				step = blockStep(def, meshName, size),
			}
			if sculpt.step then
				part.Color = BrickBlocks.tinted(BrickGrid.mainColor(meshName), false, sculpt.tint)
			end
			table.insert(sculpts, sculpt)
			bent = if axis then sculpt else nil
		end
		if surface then
			local look = trait and trait.look
			if look == "Gold" then
				surface:Destroy() -- a statue; the texture would only make the gold brown
			else
				-- The mutation colours the texture and its glow.
				local toxic = if base ~= slot and second then second.tint else nil
				local tint = toxic or traitColor
				local amount = if toxic then 0.6 elseif look then 1 else 0.35
				local rainbow = look == "Rainbow"
				if rainbow then
					tint = color
				end
				if look then
					surface.EmissiveStrength = 1
				end
				if tint then
					surface.Color = WHITE:Lerp(tint, amount)
					surface.EmissiveTint = surface.EmissiveTint:Lerp(tint, amount)
				end
				table.insert(skins, {
					surface = surface,
					color = surface.Color,
					tint = surface.EmissiveTint,
					strength = surface.EmissiveStrength,
					height = offset.Y * scale,
					rainbow = rainbow,
				})
			end
		end
		if base == "flame" then
			addFlame(part, color, math.min(size.X, size.Z) * scale)
		end

		local relative = CFrame.new(offset * scale) * rotation
		part.CFrame = relative
		part.Parent = model

		if motion then
			if not joint and motion == "head" then
				neck = neck or defaultJoint(motion, size, offset)
				joint = neck
			end
			local at = (joint or defaultJoint(motion, size, offset)) * scale
			local pivot = CFrame.new(at)
			local key = string.format("%s %.2f %.2f %.2f", motion, at.X, at.Y, at.Z)
			if role then
				key ..= ` {order}`
			end
			local limb = hubs[key]
			if not limb then
				local created, weld = addJoint(core, pivot)
				limb = { weld = weld, motion = motion, pivot = pivot, parts = 0, on = on }
				hubs[key] = limb
				table.insert(limbs, limb)
				if role and motion == "head" then
					carriers[order] = limb
					if mouth == core or (on and mouth == on.weld.Part1) then
						mouth = created
					end
				end
			end
			limb.parts += 1
			local place = pivot:Inverse() * relative
			if WALKS[motion] then
				local low = sole(place, part.Size)
				if not limb.foot or low.Y < limb.foot.Y then
					limb.foot = low
				end
			end
			addWeld(limb.weld.Part1 :: BasePart, part, place)
			local rig = if meshName then BrickMesh.rig(meshName) else nil
			if bent and axis and rig then
				local along = AXES[axis]
				limb.chain = {
					rig = rig,
					sculpt = bent,
					axis = along,
					size = part.Size,
					place = place,
					fromEnd = place.Position:Dot(along) < 0,
				}
			end
		else
			local weld = addWeld(core, part, relative)
			local isTrunk = bent ~= nil
			local rig = if meshName then BrickMesh.rig(meshName) else nil
			table.insert(limbs, {
				weld = weld,
				motion = if isTrunk then "trunk" else "rider",
				pivot = relative,
				parts = 1,
				chain = if bent
						and axis
						and rig
					then {
						rig = rig,
						sculpt = bent,
						axis = AXES[axis],
						size = part.Size,
						place = relative,
						fromEnd = false,
					}
					else nil,
			})
		end
	end

	sortLegs(limbs, def.size * scale)

	if def.aura then
		addAura(core, mouth, def.aura, own.accent.color, scale)
		addHalo(
			core,
			def.tier,
			if def.ultra then { own.accent.color:Lerp(WHITE, 0.35), other.accent.color } else nil
		)
	end
	if def.ultra then
		addGlow(core, core.Size, traitColor or other.accent.color, 24)
	elseif traitColor then
		addGlow(core, core.Size, traitColor, if trait and trait.look then 14 else 6)
	end
	return model, limbs, skins, sculpts
end

-- Greenish shimmer of a creature from the UFO event: tinted bricks, a soft light and rising sparks.
function CreatureModel.addUfoGlow(
	model: Model,
	core: BasePart,
	sculpts: { Sculpt },
	skins: { Skin }
)
	local green = Config.UFO_COLOR
	for _, sculpt in sculpts do
		sculpt.tint = (sculpt.tint or WHITE):Lerp(green, 0.4)
	end
	for _, skin in skins do
		skin.color = skin.color:Lerp(green, 0.4)
		skin.tint = skin.tint:Lerp(green, 0.6)
		skin.surface.Color, skin.surface.EmissiveTint = skin.color, skin.tint
	end
	for _, child in model:GetChildren() do
		if child:IsA("BasePart") and child ~= core and child.Name ~= CreatureModel.JOINT then
			child.Color = child.Color:Lerp(green, 0.35)
		end
	end
	local radius = math.max(core.Size.X, core.Size.Y, core.Size.Z)
	local light = Instance.new("PointLight")
	light.Name = "UfoLight"
	light.Color = green
	light.Brightness = 1.2
	light.Range = math.clamp(radius * 1.6, 8, 40)
	light.Parent = core
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "UfoSparks"
	sparks.Texture = SPARKLE
	sparks.Color = ColorSequence.new(green, Color3.fromRGB(215, 255, 120))
	sparks.LightEmission = 0.9
	sparks.Rate = 10
	sparks.Lifetime = NumberRange.new(1, 1.8)
	sparks.Speed = NumberRange.new(1, 2.5)
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.SpreadAngle = Vector2.new(12, 12)
	sparks.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, math.clamp(radius * 0.07, 0.5, 2.5)),
		NumberSequenceKeypoint.new(1, 0),
	})
	sparks.Parent = core
end

return CreatureModel
