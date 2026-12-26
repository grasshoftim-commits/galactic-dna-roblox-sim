--!strict
-- Mutant enclosure: a glass cage whose creature feeds an energy tank through a glowing tube.
-- Energy is the income of the lab, so an empty cage has a dark tank and no flow.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Kit = require(script.Parent.Kit)

export type Pen = {
	floor: CFrame, -- where the creature stands, facing the lab entrance
	label: TextLabel,
	charge: BasePart, -- glowing content of the tank
	flow: { Beam | ParticleEmitter },
}

local Pen = {}

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL = Kit.DARK, Kit.METAL

local WIDTH, DEPTH, HEIGHT = 12.6, 11, 10
local TANK = Vector3.new(4.6, 0, -DEPTH / 2 - 2.3) -- in front of the cage, next to its middle
local ENERGY = Color3.fromRGB(90, 200, 255)

-- Shows what the creature delivers; nil means the cage is empty.
function Pen.showEnergy(pen: Pen, income: number?)
	pen.label.Text = if income then `⚡ Energie: {Balance.formatIncome(income)}/s` else "Leer"
	pen.label.TextTransparency = if income then 0 else 0.5
	pen.charge.Transparency = if income then 0.35 else 1
	for _, effect in pen.flow do
		effect.Enabled = income ~= nil
	end
end

local function buildCage(folder: Folder, floor: CFrame, height: number, color: Color3)
	local function block(size: Vector3, x: number, y: number, z: number): Part
		return Kit.part(folder, size, floor * CFrame.new(x, y, z), DARK, STEEL)
	end
	Kit.part(
		folder,
		Vector3.new(WIDTH, height, DEPTH),
		floor * CFrame.new(0, height / 2, 0),
		METAL,
		STEEL
	)
	local plate = Vector3.new(WIDTH - 1.4, 0.1, DEPTH - 1.4)
	local glow = Kit.part(folder, plate, floor * CFrame.new(0, height + 0.03, 0), color)
	glow.Transparency = 0.5
	glow.CanCollide = false

	local function glass(size: Vector3, x: number, z: number)
		local at = floor * CFrame.new(x, height + HEIGHT / 2, z)
		local pane = Kit.part(folder, size, at, color, GLASS)
		pane.Transparency = 0.86
		pane.CanQuery = false
		pane.CastShadow = false
	end
	local halfWidth, halfDepth = WIDTH / 2 - 0.4, DEPTH / 2 - 0.4
	glass(Vector3.new(WIDTH - 1, HEIGHT, 0.15), 0, -halfDepth)
	for _, side in { -1, 1 } do
		glass(Vector3.new(0.15, HEIGHT, DEPTH - 1), side * halfWidth, 0)
		-- Front pillar with a light strip and glowing blocks at both ends, plain one at the back.
		block(Vector3.new(0.9, HEIGHT, 0.9), side * halfWidth, height + HEIGHT / 2, -halfDepth)
		block(Vector3.new(0.7, HEIGHT, 0.7), side * halfWidth, height + HEIGHT / 2, halfDepth)
		local strip = floor * CFrame.new(side * halfWidth, height + HEIGHT / 2, -halfDepth - 0.45)
		Kit.neon(folder, Vector3.new(0.25, HEIGHT - 1, 0.1), strip, color)
		local corner = floor
			* CFrame.new(side * halfWidth, height + HEIGHT + 0.5, -halfDepth - 0.35)
		Kit.neon(folder, Vector3.new(1.5, 0.6, 0.7), corner, color)
		block(Vector3.new(1, 1, DEPTH), side * halfWidth, height + HEIGHT + 0.5, 0)
	end
	block(Vector3.new(WIDTH, 1, 1), 0, height + HEIGHT + 0.5, -halfDepth)
	block(Vector3.new(WIDTH, 1, 1), 0, height + HEIGHT + 0.5, halfDepth)
	local edge = floor * CFrame.new(0, height + 0.05, -DEPTH / 2)
	Kit.neon(folder, Vector3.new(WIDTH, 0.2, 0.2), edge, color)
end

-- Returns the glowing content and everything that only runs while energy flows.
local function buildTank(
	folder: Folder,
	floor: CFrame,
	height: number,
	color: Color3
): (BasePart, { Beam | ParticleEmitter })
	local foot = floor * TANK
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	Kit.disc(folder, 1.7, height, up(height / 2), DARK, STEEL)
	Kit.disc(folder, 1.75, 0.25, up(height - 0.3), color, NEON)
	local glass = Kit.disc(folder, 1.35, 6, up(height + 3), color, GLASS)
	glass.Transparency = 0.75
	glass.CastShadow = false
	local charge = Kit.disc(folder, 1.05, 5.8, up(height + 3), color, Enum.Material.ForceField)
	charge.CanCollide = false
	charge.CastShadow = false
	Kit.helix(folder, up(height + 0.3), 5.4, 0.7, 5, 0.24, ENERGY, color)
	Kit.disc(folder, 1.7, 0.9, up(height + 6.4), DARK, STEEL)
	Kit.disc(folder, 1.75, 0.2, up(height + 6.2), ENERGY, NEON)
	-- Pipe from the lid back to the roof of the cage.
	local lid, bend = up(height + 6.8), up(height + HEIGHT + 0.5)
	Kit.beam(folder, lid, bend, 0.5, METAL, STEEL)
	local roof = floor * Vector3.new(TANK.X, height + HEIGHT + 0.5, -DEPTH / 2)
	Kit.beam(folder, bend, roof, 0.5, METAL, STEEL)

	-- Energy tube: from a flange on the front glass in a bow to one on the tank.
	local outlet = floor * CFrame.new(-0.6, height + 2.4, -DEPTH / 2)
	local inlet = CFrame.lookAt(up(height + 4.4), up(height + 4.4) - floor.RightVector)
		* CFrame.new(0, 0, -1.3)
	for _, flange in { outlet, inlet } do
		local ring = flange * CFrame.Angles(0, math.rad(90), 0) -- cylinders lie along X
		Kit.neon(folder, Vector3.new(0.3, 1.8, 1.8), ring, ENERGY).Shape = Enum.PartType.Cylinder
	end
	local function attach(part: BasePart, frame: CFrame): Attachment
		local attachment = Instance.new("Attachment")
		attachment.Parent = part
		-- Beams leave along +X, both flanges look along -Z.
		attachment.WorldCFrame = frame * CFrame.Angles(0, math.rad(90), 0)
		return attachment
	end
	local from, to = attach(glass, outlet), attach(glass, inlet)
	to.WorldCFrame *= CFrame.Angles(0, math.rad(180), 0) -- arriving, not leaving
	local flow: { Beam | ParticleEmitter } = {}
	local function tube(width: number, tint: Color3, transparency: number, texture: string?)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = from, to
		beam.CurveSize0, beam.CurveSize1 = 2.6, 1.6
		beam.Width0, beam.Width1 = width, width
		beam.Color = ColorSequence.new(tint, color)
		beam.Transparency = NumberSequence.new(transparency)
		beam.FaceCamera = true
		beam.Segments = 14
		beam.LightEmission = 0.7
		beam.LightInfluence = 0
		if texture then
			beam.Texture = texture
			beam.TextureLength = 1.6
			beam.TextureSpeed = 1.5
		end
		beam.Parent = glass
		table.insert(flow, beam)
	end
	tube(1.3, ENERGY, 0.55)
	tube(0.5, Color3.new(1, 1, 1), 0.2)
	tube(1.2, Color3.new(1, 1, 1), 0, Kit.SPARKLE)
	table.insert(
		flow,
		Kit.emitter(charge, {
			Name = "Charge",
			Texture = Kit.SPARKLE,
			Rate = 5,
			Lifetime = NumberRange.new(0.8, 1.4),
			Speed = NumberRange.new(0.5, 1.5),
			LightEmission = 1,
			Size = NumberSequence.new(0.5, 0),
			Color = ColorSequence.new(ENERGY, color),
		})
	)
	return charge, flow
end

-- `floor` is the centre of the cage on the ground, the front looks to -Z.
function Pen.build(folder: Folder, floor: CFrame, height: number, color: Color3): Pen
	buildCage(folder, floor, height, color)
	local charge, flow = buildTank(folder, floor, height, color)

	local plate = floor * CFrame.new(-1.8, height - 0.9, -DEPTH / 2 - 0.25)
	local sign = Kit.part(folder, Vector3.new(7.6, 1.5, 0.4), plate, DARK, STEEL)
	Kit.neon(folder, Vector3.new(7.8, 0.12, 0.45), plate * CFrame.new(0, -0.8, 0), color)

	local pen: Pen = {
		floor = floor * CFrame.new(0, height, 0),
		label = Kit.text(sign, "", Color3.new(1, 1, 1)),
		charge = charge,
		flow = flow,
	}
	Pen.showEnergy(pen, nil)
	return pen
end

return Pen
