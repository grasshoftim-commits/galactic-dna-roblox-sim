--!strict
-- Small helpers to build the UFOs: parts that touch nothing, discs, beams of light.

local Pieces = {}

Pieces.UP = CFrame.Angles(0, 0, math.rad(90)) -- the axis of a cylinder is X, this makes it Y

function Pieces.part(
	parent: Instance,
	size: Vector3,
	at: CFrame,
	color: Color3,
	material: Enum.Material?
): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.Material = material or Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.CFrame = at
	part.Parent = parent
	return part
end

function Pieces.disc(
	parent: Instance,
	radius: number,
	height: number,
	y: number,
	color: Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(height, radius * 2, radius * 2)
	local part = Pieces.part(parent, size, CFrame.new(0, y, 0) * Pieces.UP, color, material)
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- Invisible part at the origin; its attachments have world positions.
function Pieces.holder(parent: Instance): Part
	local part = Pieces.part(parent, Vector3.one, CFrame.identity, Color3.new())
	part.Transparency = 1
	return part
end

function Pieces.light(
	holder: BasePart,
	from: Attachment,
	to: Attachment,
	color: Color3,
	order: number
): Beam
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = from, to
	beam.Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.35), color)
	beam.FaceCamera = true
	beam.Segments = 1
	beam.LightEmission = 0.8
	beam.LightInfluence = 0
	beam.ZOffset = order
	beam.Parent = holder
	return beam
end

function Pieces.point(holder: BasePart): Attachment
	local point = Instance.new("Attachment")
	point.Parent = holder
	return point
end

return Pieces
