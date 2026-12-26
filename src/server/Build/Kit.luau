--!strict
-- Building blocks shared by everything that constructs the world from code.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)

local Kit = {}

Kit.METAL = Color3.fromRGB(52, 60, 88)
Kit.PANEL = Color3.fromRGB(225, 232, 245)
Kit.FLOOR = Color3.fromRGB(120, 130, 160)
Kit.DARK = Color3.fromRGB(30, 34, 50)
Kit.CYAN = Color3.fromRGB(70, 225, 255)
Kit.VIOLET = Color3.fromRGB(165, 95, 255)
Kit.GOLD = Color3.fromRGB(255, 200, 70)

Kit.FIRE = "rbxasset://textures/particles/fire_main.dds"
Kit.SMOKE = "rbxasset://textures/particles/smoke_main.dds"
Kit.SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

function Kit.part(
	parent: Instance,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

function Kit.neon(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): Part
	local p = Kit.part(parent, size, cframe, color, Enum.Material.Neon)
	p.CanCollide = false
	p.CastShadow = false
	return p
end

-- Upright cylinder; `position` is its centre.
function Kit.disc(
	parent: Instance,
	radius: number,
	height: number,
	position: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Kit.part(
		parent,
		Vector3.new(height, radius * 2, radius * 2),
		CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		color,
		material
	)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Stretched sphere; Ball parts are always uniform, a sphere mesh follows the part size.
function Kit.ellipsoid(
	parent: Instance,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Kit.part(parent, size, cframe, color, material)
	p.CanCollide = false
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

function Kit.wedge(
	parent: Instance,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?
): WedgePart
	local p = Instance.new("WedgePart")
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

function Kit.light(parent: Instance, color: Color3, range: number, brightness: number): PointLight
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness
	light.Shadows = false
	light.Parent = parent
	return light
end

function Kit.emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	for key, value in props do
		(emitter :: any)[key] = value
	end
	emitter.Parent = parent
	return emitter
end

-- Text on the front (-Z) face of a part, optionally on its back too.
function Kit.text(target: BasePart, text: string, color: Color3, bothSides: boolean?): TextLabel
	local function face(normal: Enum.NormalId): TextLabel
		local surface = Instance.new("SurfaceGui")
		surface.Face = normal
		surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surface.PixelsPerStud = 30
		surface.LightInfluence = 0
		surface.Parent = target
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.TextColor3 = color
		label.Text = text
		label.Parent = surface
		return label
	end
	local front = face(Enum.NormalId.Front)
	if bothSides then
		local back = face(Enum.NormalId.Back)
		front:GetPropertyChangedSignal("Text"):Connect(function()
			back.Text = front.Text
		end)
	end
	return front
end

-- A model that clients animate as a whole, so it must never arrive in pieces.
function Kit.taggedModel(parent: Instance, name: string, tag: string): Model
	local model = Instance.new("Model")
	model.Name = name
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(model, tag)
	model.Parent = parent
	return model
end

-- Prompt that only the owner of the lab can see.
function Kit.ownedPrompt(
	parent: Instance,
	action: string,
	object: string,
	menu: string?
): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = 0
	p.MaxActivationDistance = 14
	p.RequiresLineOfSight = false
	p:SetAttribute("OwnerUserId", 0)
	if menu then
		p:SetAttribute("Menu", menu)
	end
	CollectionService:AddTag(p, Contract.TAG_PROMPT)
	p.Parent = parent
	return p
end

return Kit
