--!strict
-- The mutant enclosure: one big glass cage with a walk-in door in which all creatures of a lab
-- roam. They feed energy tanks through glowing tubes.
-- Energy is the income of the lab, so an empty cage has dark tanks and no flow.
-- Every level looks mightier than the one before and holds more creatures; the size never changes.
-- The cage is open at the top and nothing hangs above its middle, because the largest mutants are
-- much taller than the glass.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Kit = require(script.Parent.Kit)
local PenDecor = require(script.Parent.PenDecor)

export type Pen = {
	model: Model,
	area: CFrame, -- middle of the floor on which the creatures walk
	areaSize: Vector2,
	label: TextLabel,
	charges: { BasePart }, -- glowing content of the tanks
	flow: { Beam | ParticleEmitter },
}

local Pen = {}

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL, GOLD = Color3.fromRGB(30, 34, 50), Color3.fromRGB(66, 72, 108), Kit.GOLD

Pen.FRONT_SPACE = 5.5 -- free floor in front of the glass, the tanks stand there

Pen.LENGTH = 98 -- a colossus is longer than most labs
local WIDTH = 45
local BASE = 0.6 -- height of the platform
local HEIGHT = 10.5
local DOOR_WIDTH, DOOR_HEIGHT = 9, 8
local PILLAR_STEP = 11
local TANK_Z = -2.6
local TANK_X = { 11.5, -11.5, 18.5, -18.5 } -- in the order in which they are added
local YELLOW = Color3.fromRGB(240, 180, 25)
local WHITE = Color3.new(1, 1, 1)

-- Shows what all creatures deliver together and how many there are.
function Pen.show(pen: Pen, count: number, capacity: number, income: number)
	local running = count > 0
	pen.label.Text = `⚡ {Balance.formatIncome(income)} $/s   {count}/{capacity} Kreaturen`
	for _, charge in pen.charges do
		charge.Transparency = if running then 0.35 else 1
	end
	for _, effect in pen.flow do
		effect.Enabled = running
	end
end

-- Coil with a glowing ball on top: decorates the upper edge of the higher levels.
local function coil(parent: Instance, foot: Vector3, size: number, color: Color3)
	local energy = Kit.tones(color).light
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y * size, 0)
	end
	Kit.disc(parent, 0.9 * size, 0.5 * size, up(0.25), DARK, STEEL)
	Kit.disc(parent, 0.35 * size, 1.8 * size, up(1.2), METAL, STEEL)
	for i = 0, 3 do
		Kit.disc(parent, 0.55 * size, 0.14 * size, up(0.7 + i * 0.4), color, NEON)
	end
	Kit.ellipsoid(parent, Vector3.one * 1.1 * size, CFrame.new(up(2.4)), energy, NEON)
end

local function buildCage(model: Model, front: CFrame, level: number, color: Color3)
	local energy = Kit.tones(color).light
	local length = Pen.LENGTH
	local halfWidth = WIDTH / 2
	local function block(size: Vector3, x: number, y: number, z: number): Part
		return Kit.part(model, size, front * CFrame.new(x, y, z), DARK, STEEL)
	end
	local function strip(size: Vector3, x: number, y: number, z: number, tint: Color3): Part
		return Kit.neon(model, size, front * CFrame.new(x, y, z), tint)
	end

	-- Platform: diamond plate under a thin layer of light, with a grid that gets denser.
	local platform = front * CFrame.new(0, BASE / 2, length / 2)
	local plate = Enum.Material.DiamondPlate
	Kit.part(model, Vector3.new(WIDTH, BASE, length), platform, METAL, plate)
	local glowSize = Vector3.new(WIDTH - 1.6, 0.06, length - 1.6)
	local glow = Kit.part(model, glowSize, platform * CFrame.new(0, BASE / 2 + 0.03, 0), color)
	glow.Transparency = 0.65
	glow.CanCollide = false
	glow.CastShadow = false
	local lines = 2 + level
	for i = 1, lines do
		strip(Vector3.new(WIDTH - 2, 0.05, 0.16), 0, BASE + 0.07, length * i / (lines + 1), color)
	end
	for _, side in { -1, 1 } do
		strip(Vector3.new(0.16, 0.05, length - 2), side * 9, BASE + 0.07, length / 2, energy)
	end

	local function glass(size: Vector3, x: number, y: number, z: number)
		local pane = Kit.part(model, size, front * CFrame.new(x, y, z), color, GLASS)
		pane.Transparency = 0.86
		pane.CanQuery = false
		pane.CastShadow = false
	end
	local middle, top = BASE + HEIGHT / 2, BASE + HEIGHT
	-- Front: glass beside and above the door. The curtain only looks solid.
	local beside = halfWidth - DOOR_WIDTH / 2
	local above = HEIGHT - DOOR_HEIGHT
	for _, side in { -1, 1 } do
		glass(Vector3.new(beside, HEIGHT, 0.2), side * (halfWidth - beside / 2), middle, 0.4)
		block(
			Vector3.new(1, DOOR_HEIGHT, 1.1),
			side * (DOOR_WIDTH / 2 + 0.4),
			BASE + DOOR_HEIGHT / 2,
			0.4
		)
		strip(
			Vector3.new(0.25, DOOR_HEIGHT, 0.2),
			side * (DOOR_WIDTH / 2 + 0.4),
			BASE + DOOR_HEIGHT / 2,
			-0.2,
			energy
		)
	end
	glass(Vector3.new(DOOR_WIDTH, above, 0.2), 0, top - above / 2, 0.4)
	block(Vector3.new(DOOR_WIDTH + 1.8, 0.7, 1.1), 0, BASE + DOOR_HEIGHT + 0.3, 0.4)
	local curtainSize = Vector3.new(DOOR_WIDTH, DOOR_HEIGHT, 0.1)
	local curtain = strip(curtainSize, 0, BASE + DOOR_HEIGHT / 2, 0.4, color)
	curtain.Name = "Door"
	curtain.Transparency = 0.8
	curtain.CanQuery = false
	-- One step up to the platform.
	block(Vector3.new(DOOR_WIDTH, BASE / 2, 1.4), 0, BASE / 4, -0.7)
	glass(Vector3.new(WIDTH - 1, HEIGHT, 0.2), 0, middle, length - 0.4)

	-- Long sides: panes between pillars with light strips.
	local spans = math.round(length / PILLAR_STEP)
	for _, side in { -1, 1 } do
		local x = side * (halfWidth - 0.4)
		glass(Vector3.new(0.2, HEIGHT, length - 1), x, middle, length / 2)
		block(Vector3.new(1.1, 1, length), x, top + 0.5, length / 2)
		strip(
			Vector3.new(0.2, 0.25, length),
			side * (halfWidth + 0.2),
			top + 0.5,
			length / 2,
			color
		)
		for i = 0, spans do
			local z = 0.4 + (length - 0.8) * i / spans
			block(Vector3.new(1, HEIGHT, 1), x, middle, z)
			local inner = side * (halfWidth - 0.95)
			strip(
				Vector3.new(0.1, HEIGHT - 1, 0.3),
				inner,
				middle,
				z,
				if i % 2 == 0 then color else energy
			)
		end
	end
	for _, z in { 0.4, length - 0.4 } do
		block(Vector3.new(WIDTH, 1, 1.1), 0, top + 0.5, z)
	end
	local trim = front * CFrame.new(0, top + 0.2, -0.2)
	Kit.part(model, Vector3.new(WIDTH - 2, 0.25, 0.1), trim, YELLOW).CanCollide = false
	strip(Vector3.new(WIDTH, 0.2, 0.2), 0, BASE + 0.05, 0, color)
	for _, side in { -1, 1 } do
		strip(Vector3.new(1.7, 0.7, 0.9), side * (halfWidth - 0.4), top + 0.5, 0, color)
	end

	-- Level 2: fins of light lean outwards on the long sides. From level 4 on they are golden.
	if level >= 2 then
		for _, side in { -1, 1 } do
			for i = 1, spans * 2 - 1 do
				local tall = if i % 2 == 0 then 4.4 else 3
				local fin = front
					* CFrame.new(side * (halfWidth - 0.2), top + 1, length * i / (spans * 2))
					* CFrame.Angles(0, 0, -side * 0.3)
					* CFrame.new(0, tall / 2, 0)
				local tint = if level >= 4 then GOLD else DARK
				Kit.trim(model, Vector3.new(0.7, tall, 1.5), fin, tint, STEEL)
				local line = fin * CFrame.new(-side * 0.4, 0, 0)
				local shine = if i % 2 == 0 then color else energy
				Kit.trim(model, Vector3.new(0.2, tall - 0.6, 0.5), line, shine, NEON)
			end
		end
	end
	-- Level 3: coils on the front corners. Level 5: on every other pillar, too.
	if level >= 3 then
		for _, side in { -1, 1 } do
			local x = side * (halfWidth - 1.4)
			coil(model, front * Vector3.new(x, top + 1, 0.6), 1.2, color)
			if level >= 5 then
				for i = 2, spans, 2 do
					local z = 0.4 + (length - 0.8) * i / spans
					coil(model, front * Vector3.new(x, top + 1, z), 1, color)
				end
			end
		end
	end
	-- Level 4: golden arch around the door.
	if level >= 4 then
		for _, side in { -1, 1 } do
			local post = front * CFrame.new(side * (DOOR_WIDTH / 2 + 1.5), BASE + 4.6, -0.3)
			Kit.part(model, Vector3.new(1, 9.2, 1.4), post, GOLD, STEEL)
			local slope = post * CFrame.new(-side * 2.8, 5.2, 0) * CFrame.Angles(0, 0, -side * 0.28)
			Kit.part(model, Vector3.new(6.4, 0.8, 1.4), slope, GOLD, STEEL).CanCollide = false
		end
		local gem = front * CFrame.new(0, BASE + 11.7, -0.8) * CFrame.Angles(0, 0, math.rad(45))
		Kit.neon(model, Vector3.new(1.6, 1.6, 0.6), gem, energy)
	end
	-- Level 5: a reactor ring in the floor. Level 6: a core of energy glows in the middle of it.
	local heart = front * Vector3.new(0, BASE + 0.1, length / 2)
	if level >= 5 then
		Kit.ring(model, heart, 7, 28, 0.1, 0.7, GOLD, STEEL)
		Kit.ring(model, heart, 5.6, 24, 0.12, 0.4, energy, NEON)
	end
	if level >= 6 then
		local core = Kit.disc(model, 2.2, 0.12, heart + Vector3.new(0, 0.02, 0), energy, NEON)
		core.CanCollide = false
		core.CastShadow = false
		Kit.light(core, energy, 40, 1.6)
		Kit.ring(model, heart, 2.4, 16, 0.14, 0.4, GOLD, STEEL)
		Kit.ring(model, heart, 3.6, 20, 0.13, 0.3, color, NEON)
		local source = Instance.new("Attachment")
		source.Parent = core
		source.WorldCFrame = CFrame.new(heart + Vector3.new(0, 0.3, 0))
		Kit.emitter(source, {
			Name = "Core",
			Texture = Kit.SPARKLE,
			Rate = 14,
			Lifetime = NumberRange.new(0.8, 1.6),
			Speed = NumberRange.new(4, 9),
			SpreadAngle = Vector2.new(25, 25),
			LightEmission = 1,
			Size = NumberSequence.new(0.7, 0),
			Color = ColorSequence.new(WHITE, energy),
		})
		-- Golden crown along the front.
		for i = -4, 4 do
			local tall = 2.6 - math.abs(i) * 0.3
			local spike = front * CFrame.new(i * 3.4, top + 1 + tall / 2, 0.4)
			Kit.part(model, Vector3.new(0.7, tall, 0.7), spike, GOLD, STEEL).CanCollide = false
		end
	end
end

-- Returns the glowing content; everything that only runs while energy flows goes into `flow`.
local function buildTank(
	model: Model,
	front: CFrame,
	x: number,
	color: Color3,
	flow: { Beam | ParticleEmitter }
): BasePart
	local energy = Kit.tones(color).light
	local foot = front * Vector3.new(x, 0.4, TANK_Z)
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	Kit.disc(model, 1.7, 0.8, up(0.4), DARK, STEEL)
	Kit.disc(model, 1.75, 0.25, up(0.6), color, NEON)
	local glass = Kit.disc(model, 1.35, 6, up(3.8), color, GLASS)
	glass.Transparency = 0.75
	glass.CastShadow = false
	local charge = Kit.disc(model, 1.05, 5.8, up(3.8), color, Enum.Material.ForceField)
	charge.CanCollide = false
	charge.CastShadow = false
	Kit.helix(model, up(1.1), 5.4, 0.7, 5, 0.24, energy, color)
	Kit.disc(model, 1.7, 0.9, up(7.2), DARK, STEEL)
	Kit.disc(model, 1.75, 0.2, up(7), energy, NEON)
	-- Pipe from the lid back to the upper edge of the cage.
	local roofHeight = BASE + HEIGHT + 0.5 - 0.4
	local bend = up(roofHeight)
	Kit.beam(model, up(7.6), bend, 0.5, METAL, STEEL)
	Kit.beam(model, bend, front * Vector3.new(x, roofHeight + 0.4, 0), 0.5, METAL, STEEL)

	-- Energy tube: from a flange on the front glass in a bow to one on the tank.
	local inward = -math.sign(x)
	local outlet = front * CFrame.new(x + inward * 3.4, BASE + 2.4, 0.2)
	local inletAt = up(5.2)
	local inlet = CFrame.lookAt(inletAt, inletAt + front.RightVector * inward)
		* CFrame.new(0, 0, -1.3)
	for _, flange in { outlet, inlet } do
		local ring = flange * CFrame.Angles(0, math.rad(90), 0) -- cylinders lie along X
		Kit.neon(model, Vector3.new(0.3, 1.8, 1.8), ring, energy).Shape = Enum.PartType.Cylinder
	end
	local function attach(frame: CFrame): Attachment
		local attachment = Instance.new("Attachment")
		attachment.Parent = glass
		-- Beams leave along +X, both flanges look along -Z.
		attachment.WorldCFrame = frame * CFrame.Angles(0, math.rad(90), 0)
		return attachment
	end
	local from, to = attach(outlet), attach(inlet)
	to.WorldCFrame *= CFrame.Angles(0, math.rad(180), 0) -- arriving, not leaving
	local function tube(width: number, tint: Color3, transparency: number, texture: string?)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = from, to
		beam.CurveSize0, beam.CurveSize1 = 2, 1.2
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
	tube(1.3, energy, 0.55)
	tube(0.5, WHITE, 0.2)
	tube(1.2, WHITE, 0, Kit.SPARKLE)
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
			Color = ColorSequence.new(energy, color),
		})
	)
	return charge
end

-- `front` is the middle of the front glass on the ground; the cage reaches from there to +Z.
-- The six looks of the cage are spread over all levels; PenDecor adds something with every level.
function Pen.build(parent: Instance, front: CFrame, level: number, color: Color3): Pen
	local model = Instance.new("Model")
	model.Name = "Pen"
	local look = 1 + level // 2
	buildCage(model, front, look, color)
	local measures = { width = WIDTH, length = Pen.LENGTH, floor = BASE, top = BASE + HEIGHT }
	PenDecor.build(model, front, level, measures, color)

	local flow: { Beam | ParticleEmitter } = {}
	local charges: { BasePart } = {}
	local tanks = if look >= 5 then 4 elseif look >= 2 then 2 else 1
	for i = 1, tanks do
		table.insert(charges, buildTank(model, front, TANK_X[i], color, flow))
	end

	-- Above the door, in front of the arch of the higher levels.
	local plate = front * CFrame.new(0, BASE + DOOR_HEIGHT + 1.5, if look >= 4 then -1.3 else -0.35)
	local sign = Kit.part(model, Vector3.new(11.6, 1.5, 0.4), plate, DARK, STEEL)
	Kit.neon(model, Vector3.new(11.8, 0.12, 0.45), plate * CFrame.new(0, -0.8, 0), color)

	local length = Pen.LENGTH
	local pen: Pen = {
		model = model,
		area = front * CFrame.new(0, BASE, length / 2),
		areaSize = Vector2.new(WIDTH - 2, length - 2),
		label = Kit.text(sign, "", WHITE),
		charges = charges,
		flow = flow,
	}
	Pen.show(pen, 0, Balance.penCapacity(level), 0)
	model.Parent = parent
	return pen
end

return Pen
