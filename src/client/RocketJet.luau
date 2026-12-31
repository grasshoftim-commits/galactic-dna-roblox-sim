--!strict
-- The jets below the engines of a rocket: a white-hot core with shock diamonds, a coloured middle
-- and a long outer flame that flicker and swing a little. Used at the launch and in space.
-- A few meshes per engine; the particles belong to the rocket itself.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RocketFire = require(ReplicatedStorage:WaitForChild("Shared").RocketFire)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local DIAMONDS = 4
local FULL = 1 -- strength of a main engine
local BOOSTER = 0.5

-- Width and length in radii of the engine, from the outside in; `needs` is the strength of the
-- engines that have this layer.
type Layer = {
	width: number,
	length: number,
	clear: number,
	needs: number,
	tint: "outer" | "middle" | "core",
}
local LAYERS: { Layer } = {
	{ width = 2.7, length = 12, clear = 0.66, needs = FULL, tint = "outer" },
	{ width = 2.1, length = 8.4, clear = 0.38, needs = 0, tint = "middle" },
	{ width = 1.25, length = 5.2, clear = 0.04, needs = BOOSTER, tint = "core" },
}

type Flame = { part: Part, layer: Layer }
type Nozzle = {
	offset: CFrame, -- seen from the pivot of the rocket, the jet leaves along Y
	radius: number,
	strength: number,
	seed: number,
	flames: { Flame },
	diamonds: { Part },
	glow: Beam?,
	glowEnd: Attachment?,
}

export type Jet = {
	folder: Folder,
	anchor: Part,
	nozzles: { Nozzle },
	light: PointLight,
}

local RocketJet = {}

function RocketJet.newPart(parent: Instance, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.Parent = parent
	return part
end

local function newFlame(parent: Instance, color: Color3, clear: number): Part
	local part = RocketJet.newPart(parent, Vector3.one, color)
	part.Transparency = clear
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

local function newNozzle(
	folder: Folder,
	anchor: Part,
	fire: RocketFire.Fire,
	offset: CFrame,
	radius: number,
	strength: number,
	seed: number
): Nozzle
	local colors: { [string]: Color3 } = {
		outer = RocketFire.deep(fire.outer),
		middle = RocketFire.deep(fire.middle),
		core = fire.core,
	}
	local nozzle: Nozzle = {
		offset = offset,
		radius = radius,
		strength = strength,
		seed = seed,
		flames = {},
		diamonds = {},
		glow = nil,
		glowEnd = nil,
	}
	for _, layer in LAYERS do
		if strength >= layer.needs then
			local part = newFlame(folder, colors[layer.tint], layer.clear)
			table.insert(nozzle.flames, { part = part, layer = layer })
		end
	end
	if strength >= FULL then
		for _ = 1, DIAMONDS do
			table.insert(nozzle.diamonds, newFlame(folder, fire.core, 0.1))
		end
		-- Soft light around the jet.
		local from, to = Instance.new("Attachment"), Instance.new("Attachment")
		from.CFrame, to.CFrame = offset * CFrame.new(0, -radius * 2, 0), offset
		from.Parent, to.Parent = anchor, anchor
		local glow = Instance.new("Beam")
		glow.Attachment0, glow.Attachment1 = from, to
		glow.FaceCamera = true
		glow.Segments = 1
		glow.Texture = SMOKE
		glow.TextureSpeed = 0
		glow.LightEmission = 1
		glow.LightInfluence = 0
		glow.Color = ColorSequence.new(fire.middle, fire.outer)
		glow.Transparency = NumberSequence.new(0.45)
		glow.Enabled = false
		glow.Parent = anchor
		nozzle.glow, nozzle.glowEnd = glow, to
	end
	return nozzle
end

-- `rocket` may be a copy; only its engines are looked up.
function RocketJet.create(rocket: Model, parent: Instance): Jet
	local fire = RocketFire.of(rocket:GetAttribute("Look"))
	local folder = Instance.new("Folder")
	folder.Name = "RocketJet"
	local anchor = RocketJet.newPart(folder, Vector3.one * 0.2, fire.middle)
	anchor.Transparency = 1
	local pivot = rocket:GetPivot()
	anchor.CFrame = pivot
	local light = Instance.new("PointLight")
	light.Color = fire.middle
	light.Range = 60
	light.Brightness = 0
	light.Parent = anchor

	local nozzles: { Nozzle } = {}
	for _, exhaust in rocket:GetDescendants() do
		if exhaust:IsA("Attachment") and exhaust.Name == "Exhaust" then
			local radius = exhaust:GetAttribute("Radius")
			local strength = exhaust:GetAttribute("Strength")
			local offset = pivot:ToObjectSpace(exhaust.WorldCFrame)
			table.insert(
				nozzles,
				newNozzle(
					folder,
					anchor,
					fire,
					offset,
					if typeof(radius) == "number" then radius else 1,
					if typeof(strength) == "number" then strength else BOOSTER,
					#nozzles * 7.3
				)
			)
		end
	end
	folder.Parent = parent
	return { folder = folder, anchor = anchor, nozzles = nozzles, light = light }
end

-- `pivot` is where the rocket is now, `power` runs from 0 (off) to 1, `boost` stretches the jets.
function RocketJet.update(jet: Jet, pivot: CFrame, power: number, boost: number)
	local time = os.clock()
	local burning = power > 0.03
	jet.anchor.CFrame = pivot
	jet.light.Brightness = power * (2 + boost * 3 + math.noise(time * 18, 3) * 1.4)
	for _, nozzle in jet.nozzles do
		local seed, radius = nozzle.seed, nozzle.radius
		-- The engines swing a little to keep the rocket upright.
		local swing = 0.05 * power
		local at = pivot
			* nozzle.offset
			* CFrame.Angles(
				math.noise(time * 1.6, seed) * swing,
				0,
				math.noise(time * 1.6, seed + 50) * swing
			)
		local flicker = 1 + math.noise(time * 13, seed) * 0.4 + math.sin(time * 61 + seed) * 0.05
		local wide = (0.55 + 0.45 * power) * (1 + boost * 0.18) * (1.5 - flicker * 0.5)
		local long = power * flicker * (1 + boost * 0.6)
		for index, flame in nozzle.flames do
			local layer = flame.layer
			-- Every layer has a rhythm of its own, the outer one whips the most.
			local own = 1 + math.noise(time * 9, seed + index * 13) * 0.3
			local length = math.max(radius * layer.length * long * own, 0.1)
			local width = math.max(radius * layer.width * wide, 0.1)
			flame.part.Transparency = if burning then layer.clear else 1
			flame.part.Size = Vector3.new(width, length, width)
			-- The upper end of the ellipsoid stays inside the bell.
			flame.part.CFrame = at * CFrame.new(0, length * 0.42, 0)
		end
		for index, diamond in nozzle.diamonds do
			local width = radius * (1 - index * 0.14) * wide * (0.85 + boost * 0.3)
			local height = radius * 0.62 * (1 + math.noise(time * 21, index * 5) * 0.5)
			local shown = power > 0.45
			diamond.Transparency = if shown then 0.05 + index * 0.13 else 1
			diamond.Size = Vector3.new(width, height, width)
			diamond.CFrame = at
				* CFrame.new(0, radius * (0.6 + index * 1.35) * math.max(long, 0.3), 0)
		end
		local glow, glowEnd = nozzle.glow, nozzle.glowEnd
		if glow and glowEnd then
			glow.Enabled = burning
			glow.Width0 = radius * 6 * wide
			glow.Width1 = radius * 7 * wide
			glowEnd.CFrame = nozzle.offset
				* CFrame.new(0, math.max(radius * 14 * long, radius * 2), 0)
		end
	end
end

function RocketJet.destroy(jet: Jet)
	jet.folder:Destroy()
end

return RocketJet
