--!strict
-- Brush for everything that looks different on every level: treadmills and fusion machines.
-- All places are local to the frame of the brush. Nothing painted here is solid.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)

export type Theme = {
	metal: Color3, -- big shapes
	second: Color3, -- caps, joints
	color: Color3, -- main light
	accent: Color3, -- second light
	material: Enum.Material?, -- of the big shapes, metal by default
}

export type Brush = {
	skin: Model, -- the whole look
	parent: Instance, -- where new pieces go
	at: CFrame,
	theme: Theme,
}

local Workshop = {}

Workshop.BONE = Color3.fromRGB(240, 232, 205)

local NEON = Enum.Material.Neon
local WHITE = Color3.new(1, 1, 1)
local SPIN_RANGE = 90
local SHADOW_VOLUME = 8 -- smaller pieces throw no shadow
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- turns a cylinder along Y

function Workshop.new(name: string, at: CFrame, theme: Theme): Brush
	local skin = Instance.new("Model")
	skin.Name = name
	-- Holds the lightning; clients look for it by its name.
	local anchor = Kit.trim(skin, Vector3.one * 0.2, at * CFrame.new(0, 3, 0), theme.color)
	anchor.Name = "Anchor"
	anchor.Transparency = 1
	return { skin = skin, parent = skin, at = at, theme = theme }
end

-- The same brush at another place.
function Workshop.move(b: Brush, frame: CFrame): Brush
	return { skin = b.skin, parent = b.parent, at = b.at * frame, theme = b.theme }
end

local function put(
	b: Brush,
	size: Vector3,
	frame: CFrame,
	tint: Color3?,
	material: Enum.Material?
): Part
	local stuff = material or b.theme.material or Enum.Material.Metal
	local p = Kit.trim(b.parent, size, b.at * frame, tint or b.theme.metal, stuff)
	p.CastShadow = stuff ~= NEON and size.X * size.Y * size.Z > SHADOW_VOLUME
	return p
end

Workshop.box = put

function Workshop.glow(b: Brush, size: Vector3, frame: CFrame, tint: Color3?): Part
	return put(b, size, frame, tint or b.theme.color, NEON)
end

function Workshop.ball(
	b: Brush,
	size: number,
	at: Vector3,
	tint: Color3?,
	material: Enum.Material?
): Part
	local color = tint or b.theme.color
	local ball = put(b, Vector3.one * size, CFrame.new(at), color, material or NEON)
	ball.Shape = Enum.PartType.Ball
	return ball
end

-- Cylinder along the Y axis of `frame`.
function Workshop.drum(
	b: Brush,
	radius: number,
	height: number,
	frame: CFrame,
	tint: Color3?,
	material: Enum.Material?
): Part
	local size = Vector3.new(height, radius * 2, radius * 2)
	local drum = put(b, size, frame * UPRIGHT, tint, material)
	drum.Shape = Enum.PartType.Cylinder
	return drum
end

-- Glass drum with glowing content.
function Workshop.tube(b: Brush, radius: number, height: number, frame: CFrame, tint: Color3?)
	local color = tint or b.theme.color
	Workshop.drum(b, radius, height, frame, color, Enum.Material.Glass).Transparency = 0.6
	Workshop.drum(b, radius * 0.55, height * 0.98, frame, color, NEON)
end

-- Pointed tip standing on `frame`.
function Workshop.spike(
	b: Brush,
	width: number,
	height: number,
	frame: CFrame,
	tint: Color3?,
	material: Enum.Material?
)
	local stuff = material or b.theme.material or Enum.Material.Metal
	local plain = tint or b.theme.metal
	local color = if stuff == NEON then Kit.neonColor(plain) else plain
	for side = 0, 1 do
		local place = b.at
			* frame
			* CFrame.Angles(0, side * math.pi, 0)
			* CFrame.new(0, height / 2, -width / 4)
		local wedge =
			Kit.wedge(b.parent, Vector3.new(width, height, width / 2), place, color, stuff)
		wedge.CanCollide = false
		wedge.CanQuery = false
		wedge.CanTouch = false
		wedge.CastShadow = false
	end
end

-- Pointed crystal, glowing inside.
function Workshop.crystal(b: Brush, width: number, height: number, frame: CFrame, tint: Color3?)
	local color = tint or b.theme.color
	local trunk = height * 0.7
	local middle = frame * CFrame.new(0, trunk / 2, 0)
	local shell = put(
		b,
		Vector3.new(width, trunk, width),
		middle,
		color:Lerp(WHITE, 0.2),
		Enum.Material.Glass
	)
	shell.Transparency = 0.35
	Workshop.glow(b, Vector3.new(width * 0.5, trunk * 0.96, width * 0.5), middle, color)
	Workshop.spike(b, width, height - trunk, frame * CFrame.new(0, trunk, 0), color, NEON)
end

function Workshop.bar(
	b: Brush,
	from: Vector3,
	to: Vector3,
	thickness: number,
	tint: Color3?,
	material: Enum.Material?
): Part
	local up = if math.abs((to - from).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	local size = Vector3.new(thickness, thickness, (to - from).Magnitude + thickness * 0.3)
	return put(b, size, CFrame.lookAt((from + to) / 2, to, up), tint, material)
end

-- Bent beam with a strip of light on its outer side; every piece is a bit thinner.
function Workshop.limb(
	b: Brush,
	points: { Vector3 },
	thickness: number,
	tint: Color3?,
	glow: Color3?
)
	for i = 1, #points - 1 do
		local from, to = points[i], points[i + 1]
		local thick = thickness * (1 - (i - 1) * 0.22)
		Workshop.bar(b, from, to, thick, tint)
		local out = Vector3.new(0, 0, -thick * 0.42)
		Workshop.bar(b, from + out, to + out, thick * 0.4, glow or b.theme.color, NEON)
	end
end

-- Ring around the Y axis of `frame`.
function Workshop.ring(
	b: Brush,
	frame: CFrame,
	radius: number,
	pieces: number,
	thickness: number,
	tint: Color3?,
	material: Enum.Material?
)
	local width = 2 * math.tan(math.pi / pieces) * (radius + thickness / 2)
	for i = 1, pieces do
		local place = frame
			* CFrame.Angles(0, i / pieces * math.pi * 2, 0)
			* CFrame.new(0, 0, -radius)
		put(b, Vector3.new(width, thickness, thickness), place, tint, material)
	end
end

-- Skull of blocks that looks to -Z.
function Workshop.skull(b: Brush, size: number, frame: CFrame)
	local plastic = Enum.Material.SmoothPlastic
	local bone = Workshop.BONE
	local black = Color3.fromRGB(16, 15, 24)
	local function piece(x: number, y: number, z: number): Vector3
		return Vector3.new(x, y, z) * size
	end
	put(b, piece(1, 0.75, 0.9), frame * CFrame.new(piece(0, 0.2, 0)), bone, plastic)
	put(b, piece(0.62, 0.35, 0.6), frame * CFrame.new(piece(0, -0.32, -0.1)), bone, plastic)
	for _, side in { -1, 1 } do
		local eye = frame * CFrame.new(piece(side * 0.24, 0.14, -0.44))
		local slant = CFrame.Angles(0, 0, math.rad(side * 14))
		put(b, piece(0.28, 0.26, 0.08), eye * slant, b.theme.color, NEON)
	end
	put(b, piece(0.12, 0.14, 0.06), frame * CFrame.new(piece(0, -0.08, -0.45)), black, plastic)
	put(b, piece(0.5, 0.05, 0.05), frame * CFrame.new(piece(0, -0.32, -0.4)), black, plastic)
end

-- Something that clients turn around the Y axis of `frame`.
function Workshop.spin(b: Brush, frame: CFrame, speed: number, fill: (Brush) -> ())
	local holder = Kit.taggedModel(b.parent, "Spinner", Contract.TAG_SPINNER)
	holder:SetAttribute("Range", SPIN_RANGE)
	holder:SetAttribute("Speed", speed)
	local model = Instance.new("Model")
	model.WorldPivot = b.at * frame
	fill({ skin = b.skin, parent = model, at = b.at * frame, theme = b.theme })
	model.Parent = holder
end

-- Lightning; clients make every beam named "Arc" jump around.
function Workshop.arc(b: Brush, from: Vector3, to: Vector3, tint: Color3?)
	local anchor = b.skin:FindFirstChild("Anchor") :: BasePart
	local function attach(place: Vector3): Attachment
		local attachment = Instance.new("Attachment")
		attachment.Parent = anchor
		attachment.WorldCFrame = CFrame.new(b.at * place) * UPRIGHT
		return attachment
	end
	local beam = Instance.new("Beam")
	beam.Name = "Arc"
	beam.Attachment0, beam.Attachment1 = attach(from), attach(to)
	beam.Width0, beam.Width1 = 0.3, 0.3
	beam.FaceCamera = true
	beam.Segments = 12
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Color = ColorSequence.new((tint or b.theme.color):Lerp(WHITE, 0.45))
	beam.Transparency = NumberSequence.new(0.05)
	beam.Parent = anchor
end

function Workshop.particles(
	b: Brush,
	at: Vector3,
	texture: string,
	rate: number,
	size: number,
	speed: number,
	tint: Color3?
)
	local color = tint or b.theme.color
	local source = Instance.new("Attachment")
	source.Parent = b.skin:FindFirstChild("Anchor")
	source.WorldCFrame = CFrame.new(b.at * at)
	Kit.emitter(source, {
		Texture = texture,
		Rate = rate,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(speed * 0.5, speed),
		SpreadAngle = Vector2.new(20, 20),
		EmissionDirection = Enum.NormalId.Top,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(size, 0),
		Color = ColorSequence.new(color:Lerp(WHITE, 0.5), color),
	})
end

export type Extent = { top: number, bottom: number, radius: number, parts: number }

-- Size of a look, seen from `at`.
function Workshop.measure(skin: Instance, at: CFrame): Extent
	local extent = { top = -math.huge, bottom = math.huge, radius = 0, parts = 0 }
	for _, piece in skin:GetDescendants() do
		if piece:IsA("BasePart") and piece.Name ~= "Anchor" then
			local place = at:ToObjectSpace(piece.CFrame)
			local half = piece.Size / 2
			if piece:IsA("Part") and piece.Shape == Enum.PartType.Ball then
				place = CFrame.new(place.Position) -- a turned ball is not bigger
			end
			local x, y, z = place.XVector, place.YVector, place.ZVector
			local height = math.abs(x.Y) * half.X + math.abs(y.Y) * half.Y + math.abs(z.Y) * half.Z
			extent.top = math.max(extent.top, place.Y + height)
			extent.bottom = math.min(extent.bottom, place.Y - height)
			extent.radius = math.max(extent.radius, Vector2.new(place.X, place.Z).Magnitude)
			extent.parts += 1
		end
	end
	return extent
end

return Workshop
