--!strict
-- Building blocks shared by everything that constructs the world from code.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)

local Kit = {}

Kit.METAL = Color3.fromRGB(84, 98, 164)
Kit.PANEL = Color3.fromRGB(225, 232, 245)
Kit.FLOOR = Color3.fromRGB(104, 108, 150)
Kit.DARK = Color3.fromRGB(36, 42, 86)
Kit.CYAN = Color3.fromRGB(70, 225, 255)
Kit.VIOLET = Color3.fromRGB(165, 95, 255)
Kit.GOLD = Color3.fromRGB(255, 200, 70)

Kit.FIRE = "rbxasset://textures/particles/fire_main.dds"
Kit.SMOKE = "rbxasset://textures/particles/smoke_main.dds"
Kit.SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local GLOW = 0.6 -- of all neon parts
local LIGHT = 0.8 -- of all lamps

-- Neon is drawn much brighter than its colour, which turns orange into yellow and violet into
-- pink. Darker, purer colours come out as intended.
function Kit.neonColor(color: Color3): Color3
	local function channel(value: number): number
		return value ^ 1.6 * GLOW
	end
	return Color3.new(channel(color.R), channel(color.G), channel(color.B))
end

export type Tones = { light: Color3, deep: Color3, cool: Color3, warm: Color3 }

-- Shades of one colour, so that everything in a lab matches without looking flat.
function Kit.tones(color: Color3): Tones
	local hue, saturation, value = color:ToHSV()
	return {
		light = color:Lerp(Color3.new(1, 1, 1), 0.4),
		deep = Color3.fromHSV(hue, saturation, value * 0.65),
		cool = Color3.fromHSV((hue + 0.045) % 1, saturation, value),
		warm = Color3.fromHSV((hue - 0.045) % 1, saturation, value),
	}
end

-- Folder for the simple parts of one thing. On the clients the thing `name` out of Shared.WorldPlates
-- takes their place, with its foot at `frame`; players still bump into the parts. Parts that shall
-- stay visible get the attribute Keep.
function Kit.look(parent: Instance, name: string, frame: CFrame, scale: Vector3?): Model
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("Look", name)
	model:SetAttribute("Frame", frame)
	model:SetAttribute("Scale", scale or Vector3.one)
	CollectionService:AddTag(model, Contract.TAG_LOOK)
	model.Parent = parent
	return model
end

-- The same for the lobby, where many parts shine in the colour of a lab: neon, glass and everything
-- with writing on it stays visible. Names begin with "lobby_".
function Kit.skin(parent: Instance, name: string, frame: CFrame, scale: Vector3?): Model
	local model = Kit.look(parent, `lobby_{name}`, frame, scale)
	model:SetAttribute("KeepLight", true)
	return model
end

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
	p.Color = if material == Enum.Material.Neon then Kit.neonColor(color) else color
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

-- Small decoration: never in the way of players, shots or the camera, and without a shadow.
function Kit.trim(
	parent: Instance,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local p = Kit.part(parent, size, cframe, color, material)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- Cylinder along the X axis of `cframe`.
function Kit.tube(
	parent: Instance,
	length: number,
	radius: number,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(length, radius * 2, radius * 2)
	local p = Kit.part(parent, size, cframe, color, material)
	p.Shape = Enum.PartType.Cylinder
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

-- Straight bar between two points.
function Kit.beam(
	parent: Instance,
	from: Vector3,
	to: Vector3,
	thickness: number,
	color: Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(thickness, thickness, (to - from).Magnitude)
	-- lookAt needs another up vector for upright bars.
	local up = if math.abs((to - from).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	local p = Kit.part(parent, size, CFrame.lookAt((from + to) / 2, to, up), color, material)
	if material == Enum.Material.Neon then
		p.CanCollide = false
		p.CastShadow = false
	end
	return p
end

-- Cable that hangs down by `sag` in its middle, glowing in every second piece.
function Kit.cable(
	parent: Instance,
	from: Vector3,
	to: Vector3,
	sag: number,
	thickness: number,
	pieces: number,
	glow: Color3
)
	local last = from
	for i = 1, pieces do
		local share = i / pieces
		local point = from:Lerp(to, share) - Vector3.new(0, sag * 4 * share * (1 - share), 0)
		local lit = i % 2 == 0
		local color = if lit then glow else Kit.DARK
		local material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
		local p = Kit.beam(parent, last, point, thickness, color, material)
		p.CanCollide = false
		p.CastShadow = false
		last = point
	end
end

-- Railing with posts and a glowing handrail; `from` and `to` lie on the floor.
function Kit.rail(parent: Instance, from: Vector3, to: Vector3, color: Color3)
	local up = Vector3.yAxis
	local count = math.max(1, math.round((to - from).Magnitude / 12))
	for i = 0, count do
		local foot = from:Lerp(to, i / count)
		Kit.beam(parent, foot, foot + up * 3, 0.5, Kit.DARK, Enum.Material.SmoothPlastic)
	end
	Kit.beam(parent, from + up * 3, to + up * 3, 0.3, color, Enum.Material.Neon)
	Kit.beam(parent, from + up * 1.6, to + up * 1.6, 0.25, Kit.METAL, Enum.Material.SmoothPlastic)
	local barrier = Kit.beam(parent, from + up * 1.7, to + up * 1.7, 0.4, Kit.METAL)
	barrier.Size = Vector3.new(0.4, 3.4, barrier.Size.Z)
	barrier.Transparency = 1
	barrier.CanQuery = false
end

-- Flat ring made of straight pieces.
function Kit.ring(
	parent: Instance,
	centre: Vector3,
	radius: number,
	segments: number,
	height: number,
	depth: number,
	color: Color3,
	material: Enum.Material
)
	local width = 2 * math.pi * (radius + depth / 2) / segments + 0.1
	for i = 1, segments do
		local at = CFrame.new(centre)
			* CFrame.Angles(0, i / segments * math.pi * 2, 0)
			* CFrame.new(0, 0, -radius)
		local p = Kit.part(parent, Vector3.new(width, height, depth), at, color, material)
		p.CanCollide = false
		p.CastShadow = false
	end
end

-- Upright DNA double helix standing on `base`.
function Kit.helix(
	parent: Instance,
	base: Vector3,
	height: number,
	radius: number,
	steps: number,
	thickness: number,
	colorA: Color3,
	colorB: Color3
)
	local function point(i: number, side: number): Vector3
		local angle = i * 0.45
		local x, z = math.cos(angle) * radius * side, math.sin(angle) * radius * side
		return base + Vector3.new(x, height * i / steps, z)
	end
	for i = 0, steps do
		if i > 0 then
			Kit.beam(parent, point(i - 1, 1), point(i, 1), thickness, colorA, Enum.Material.Neon)
			Kit.beam(parent, point(i - 1, -1), point(i, -1), thickness, colorB, Enum.Material.Neon)
		end
		if i % 2 == 0 then
			local a, b = point(i, 1), point(i, -1)
			Kit.beam(parent, a, b, thickness * 0.5, Kit.PANEL).CanCollide = false
		end
	end
end

function Kit.light(parent: Instance, color: Color3, range: number, brightness: number): PointLight
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness * LIGHT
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
