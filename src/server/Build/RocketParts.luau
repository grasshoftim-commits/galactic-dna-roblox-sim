--!strict
-- Building blocks of the rockets. The body, a slim cylinder with hatch and ladder, belongs to
-- Rocket; everything around it is a look. The hatch side stays free up to its frame.
-- Nothing reaches further out than REACH, and below ARM_HEIGHT on the diagonals not further than
-- ARM_REACH: there are the arms of the service tower, and the rocket rises past them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RocketFire = require(ReplicatedStorage.Shared.RocketFire)
local Kit = require(script.Parent.Kit)

export type Yard = {
	model: Model,
	frame: CFrame, -- middle of the pad on the ground, the hatch looks to -Z
	color: Color3, -- of the lab
	fire: RocketFire.Fire,
}

export type Skin = {
	name: string,
	hull: Color3,
	shine: number, -- reflectance of the hull
	stuff: Enum.Material?, -- of the hull, metal by default
	build: (Yard) -> (),
}

export type Paint = {
	hull: Color3,
	panel: Color3,
	stuff: Enum.Material, -- of the panels
	nose: Color3,
	fin: Color3,
	plate: Color3, -- second layer on the fins
	metal: Color3,
	glow: Color3, -- rings of the boosters and edges of the fins
	line: Color3, -- lines on the hull, always the colour of the lab
}

local RocketParts = {}

RocketParts.RADIUS = 3.4
RocketParts.SOLID = "Solid" -- name of the parts that players bump into
RocketParts.REACH = 9.5
RocketParts.ARM_REACH = 6.1
RocketParts.ARM_HEIGHT = 20.6
RocketParts.TOP = 40
RocketParts.MAX_PARTS = 235

local RADIUS = RocketParts.RADIUS
local TOP = 20 -- where the nose begins
local STEEL = Color3.fromRGB(135, 142, 160)
local SOOT = Color3.fromRGB(38, 40, 50)
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local BALL = Enum.PartType.Ball

-- Place `radius` studs away from the axis; -Z looks away from the rocket. 0 degrees is the hatch.
local function out(yard: Yard, turn: number, radius: number, y: number): CFrame
	return yard.frame * CFrame.Angles(0, math.rad(turn), 0) * CFrame.new(0, y, -radius)
end

local function disc(
	yard: Yard,
	y: number,
	radius: number,
	height: number,
	color: Color3,
	stuff: Enum.Material
)
	Kit.disc(yard.model, radius, height, yard.frame * Vector3.new(0, y, 0), color, stuff)
end

local function orb(yard: Yard, at: CFrame, size: number, color: Color3): Part
	local p = Kit.neon(yard.model, Vector3.one * size, at, color)
	p.Shape = BALL
	return p
end

-- Bell-shaped engine whose exhaust leaves at `bottom`. The clients hang a jet on "Exhaust".
local function engine(yard: Yard, bottom: Vector3, radius: number, strength: number, rings: number)
	local model, fire = yard.model, yard.fire
	for i = 0, rings - 1 do
		Kit.disc(
			model,
			radius * (1 - i * 0.15),
			0.5,
			bottom + Vector3.new(0, 0.25 + i * 0.45, 0),
			if i == 0 then STEEL else SOOT,
			METAL
		)
	end
	local rim = bottom + Vector3.new(0, 0.04, 0)
	local outlet = Kit.disc(model, radius * 0.75, 0.1, rim, fire.middle, NEON)

	local attachment = Instance.new("Attachment")
	attachment.Name = "Exhaust"
	attachment:SetAttribute("Radius", radius)
	attachment:SetAttribute("Strength", strength)
	attachment.Parent = outlet
	-- The world's down direction, whatever the orientation of the cylinder.
	attachment.WorldCFrame = CFrame.new(bottom) * CFrame.Angles(math.pi, 0, 0)

	-- The jet itself consists of meshes; these are its rough edge, sparks and the smoke.
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.FIRE,
		Rate = 14 + 46 * strength,
		Lifetime = NumberRange.new(0.3, 0.7),
		Speed = NumberRange.new(30, 52),
		SpreadAngle = Vector2.new(9, 9),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-160, 160),
		LightEmission = 0.9,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, radius * 1.5),
			NumberSequenceKeypoint.new(0.35, radius * 2.7),
			NumberSequenceKeypoint.new(1, radius * 0.6),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.6, 0.4),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fire.core),
			ColorSequenceKeypoint.new(0.3, fire.middle),
			ColorSequenceKeypoint.new(1, fire.outer),
		}),
	})
	if strength < 0.5 then
		return
	end
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.SPARKLE,
		Rate = 34 * strength,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(28, 62),
		Acceleration = Vector3.new(0, -30, 0),
		SpreadAngle = Vector2.new(26, 26),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(0.5 + strength * 0.4, 0),
		Color = ColorSequence.new(fire.flecks[1], fire.flecks[2]),
	})
	if strength < 1 then
		return
	end
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.SMOKE,
		Rate = 20,
		Lifetime = NumberRange.new(1.4, 2.4),
		Speed = NumberRange.new(10, 18),
		Drag = 1.5,
		SpreadAngle = Vector2.new(24, 24),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		LightInfluence = 0.4,
		ZOffset = -2,
		Size = NumberSequence.new(radius * 2, radius * 6),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.2, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(fire.smoke[1], fire.smoke[2]),
	})
end

-- Nose, collar, engine section, panels and lines: 25 parts.
local function shell(yard: Yard, paint: Paint)
	local model, frame = yard.model, yard.frame
	-- The upper half of a long ellipsoid makes a smooth tip, a second one is the cap.
	local width = RADIUS * 2
	Kit.ellipsoid(
		model,
		Vector3.new(width, 15, width),
		frame * CFrame.new(0, TOP, 0),
		paint.nose,
		METAL
	)
	Kit.ellipsoid(
		model,
		Vector3.new(4.2, 4.6, 4.2),
		frame * CFrame.new(0, 25.4, 0),
		paint.metal,
		METAL
	)
	disc(yard, 23.5, 3.1, 0.22, paint.line, NEON)
	disc(yard, TOP, RADIUS + 0.12, 0.8, paint.metal, METAL)
	disc(yard, 19.35, RADIUS + 0.2, 0.28, paint.line, NEON)
	disc(yard, 18.5, RADIUS + 0.08, 1.1, paint.panel, paint.stuff)

	disc(yard, 4.3, 3.1, 1.4, SOOT, METAL)
	disc(yard, 4.6, 3.24, 0.26, paint.glow, NEON)
	disc(yard, 3.4, 2.7, 0.6, paint.metal, METAL)

	-- Plates on the hull; the lower ones only where no booster hides them.
	for turn = 45, 315, 45 do
		Kit.part(
			model,
			Vector3.new(1.9, 5, 0.5),
			out(yard, turn, 3.32, 15.4),
			paint.panel,
			paint.stuff
		)
	end
	for turn = 90, 270, 90 do
		Kit.part(model, Vector3.new(2.2, 6, 0.5), out(yard, turn, 3.3, 9), paint.panel, paint.stuff)
	end
	-- Lines of light between them.
	for i = 0, 5 do
		local line = out(yard, 67.5 + i * 45, RADIUS, 11.8)
		Kit.neon(model, Vector3.new(0.22, 12.4, 0.22), line, paint.line)
	end
end

-- Cockpit over the hatch and a round window: 7 parts.
local function cockpit(yard: Yard, paint: Paint, glass: Color3)
	local model = yard.model
	Kit.ellipsoid(model, Vector3.new(4.2, 7, 2.6), out(yard, 0, 2.55, 18.6), paint.metal, METAL)
	local canopy = Kit.ellipsoid(
		model,
		Vector3.new(3.5, 6.2, 3),
		out(yard, 0, 2.75, 18.6),
		glass,
		Enum.Material.Glass
	)
	canopy.Reflectance = 0.25
	Kit.part(model, Vector3.new(3.5, 0.2, 0.7), out(yard, 0, 3.75, 18), paint.metal, METAL)
	Kit.ellipsoid(
		model,
		Vector3.new(0.6, 1.8, 0.2),
		out(yard, 0, 4.12, 19.7) * CFrame.new(-0.7, 0, 0) * CFrame.Angles(0, 0, math.rad(12)),
		Color3.new(1, 1, 1),
		NEON
	)

	local axis = CFrame.Angles(0, math.rad(90), 0)
	Kit.tube(model, 0.5, 1.2, out(yard, 0, RADIUS, 12.6) * axis, paint.metal, METAL)
	Kit.tube(model, 0.6, 0.9, out(yard, 0, RADIUS + 0.06, 12.6) * axis, glass, NEON)
	Kit.ellipsoid(
		model,
		Vector3.new(0.45, 0.28, 0.1),
		out(yard, 0, RADIUS + 0.4, 12.6) * CFrame.new(-0.3, 0.35, 0),
		Color3.new(1, 1, 1),
		NEON
	)
end

-- Four boosters with rings of light: 11 parts each.
local function boosters(yard: Yard, paint: Paint, cap: Color3, capStuff: Enum.Material)
	local model = yard.model
	for i = 0, 3 do
		local axis = out(yard, 45 + 90 * i, 4.35, 0)
		local function up(y: number): Vector3
			return axis * Vector3.new(0, y, 0)
		end
		Kit.disc(model, 1.2, 9, up(7), paint.hull, METAL).Name = RocketParts.SOLID
		Kit.ellipsoid(
			model,
			Vector3.new(2.4, 5.4, 2.4),
			axis * CFrame.new(0, 11.5, 0),
			cap,
			capStuff
		)
		for _, y in { 4.2, 10.2 } do
			Kit.disc(model, 1.27, 1.1, up(y), SOOT, METAL)
			Kit.disc(model, 1.4, 0.3, up(y), paint.glow, NEON)
		end
		Kit.disc(model, 1.26, 0.22, up(7.2), paint.line, NEON)
		Kit.part(
			model,
			Vector3.new(0.7, 0.7, 1.4),
			axis * CFrame.new(0, 8.6, 1.1),
			paint.metal,
			METAL
		)
		engine(yard, up(1.1), 1.05, 0.5, 2)
	end
	engine(yard, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4)
end

-- Three big swept fins that carry the rocket: 6 parts each.
local function fins(yard: Yard, paint: Paint)
	local model = yard.model
	for turn = 90, 270, 90 do
		-- The slope of a wedge rises towards +Z, i.e. towards the hull.
		local upper =
			Kit.wedge(model, Vector3.new(0.5, 8.6, 5.4), out(yard, turn, 6, 8.9), paint.fin, METAL)
		upper.Name = RocketParts.SOLID
		local lower = out(yard, turn, 6, 2.5) * CFrame.Angles(math.pi, 0, 0)
		Kit.wedge(model, Vector3.new(0.5, 4.2, 5.4), lower, paint.fin, METAL).Name =
			RocketParts.SOLID
		Kit.wedge(model, Vector3.new(0.85, 5, 3.2), out(yard, turn, 4.9, 7.1), paint.plate, METAL)
		local corner = out(yard, turn, 8.75, 4.6).Position
		Kit.beam(model, out(yard, turn, 3.3, 13.3).Position, corner, 0.3, paint.glow, NEON)
		Kit.beam(model, corner, out(yard, turn, 8.75, 0.9).Position, 0.3, paint.glow, NEON)
		Kit.disc(model, 0.8, 0.4, out(yard, turn, 8.2, 0.72).Position, SOOT, METAL)
	end
end

-- Small wings on both sides of the cockpit: 4 parts.
local function canards(yard: Yard, paint: Paint)
	for turn = 90, 270, 180 do
		local at = out(yard, turn, 4.7, 17.6)
		Kit.wedge(yard.model, Vector3.new(0.35, 2.8, 2.8), at, paint.fin, METAL)
		local from, to = at * Vector3.new(0, 1.45, 1.4), at * Vector3.new(0, -1.4, -1.45)
		Kit.beam(yard.model, from, to, 0.22, paint.glow, NEON)
	end
end

-- Everything that all levels have: 99 parts, with the canards 103.
local function chassis(
	yard: Yard,
	paint: Paint,
	glass: Color3,
	cap: Color3,
	capStuff: Enum.Material
)
	shell(yard, paint)
	cockpit(yard, paint, glass)
	boosters(yard, paint, cap, capStuff)
	fins(yard, paint)
end

-- Ring of light that floats around the nose.
local function halo(
	yard: Yard,
	y: number,
	radius: number,
	count: number,
	size: Vector2,
	color: (index: number) -> Color3
)
	local length = 2 * math.pi * radius / count + 0.12
	for i = 1, count do
		local at = out(yard, 360 / count * i, radius, y)
		Kit.neon(yard.model, Vector3.new(length, size.Y, size.X), at, color(i))
	end
end

-- Pointed crystal that grows out of `root` along its Y axis: 2 parts.
local function crystal(yard: Yard, root: CFrame, length: number, thick: number, color: Color3)
	local turned = root * CFrame.Angles(0, math.rad(45), 0)
	local low, high = length * 0.68, length * 0.42
	Kit.part(
		yard.model,
		Vector3.new(thick, low, thick),
		turned * CFrame.new(0, low / 2, 0),
		color,
		Enum.Material.Ice
	)
	Kit.neon(
		yard.model,
		Vector3.new(thick * 0.55, high, thick * 0.55),
		turned * CFrame.new(0, length - high / 2, 0),
		color
	)
end

-- Flat blade between two places, upright like a feather of a wing.
local function blade(yard: Yard, from: Vector3, to: Vector3, width: number, color: Color3)
	local size = Vector3.new(0.35, width, (to - from).Magnitude)
	Kit.part(yard.model, size, CFrame.lookAt((from + to) / 2, to), color, METAL)
end

---------------------------------------------------------------------------
-- Brushes for the looks that share nothing but the body

-- Triangle that stands on `root` along its Y axis: `thick` along X, `width` along Z.
local function fang(
	yard: Yard,
	root: CFrame,
	thick: number,
	width: number,
	height: number,
	color: Color3,
	stuff: Enum.Material?
)
	local size = Vector3.new(thick, height, width / 2)
	local tint = if stuff == NEON then Kit.neonColor(color) else color
	for side = 0, 1 do
		local at = root
			* CFrame.Angles(0, side * math.pi, 0)
			* CFrame.new(0, height / 2, -width / 4)
		Kit.wedge(yard.model, size, at, tint, stuff or METAL)
	end
end

-- Pointed tower roof of shrinking drums.
local function cone(
	yard: Yard,
	root: CFrame,
	radius: number,
	height: number,
	tiers: number,
	color: Color3,
	stuff: Enum.Material?
)
	local step = height / tiers
	for i = 0, tiers - 1 do
		local wide = radius * (1 - i / tiers) + 0.08
		local at = root * CFrame.new(0, step * (i + 0.5), 0) * CFrame.Angles(0, 0, math.rad(90))
		Kit.tube(yard.model, step + 0.04, wide, at, color, stuff or METAL)
	end
end

-- Stepped point of a crystal: 3 parts.
local function point(
	yard: Yard,
	root: CFrame,
	width: number,
	height: number,
	color: Color3,
	stuff: Enum.Material
)
	for i, share in { 0.78, 0.5, 0.24 } do
		local size = Vector3.new(width * share, height / 3 + 0.04, width * share)
		Kit.part(yard.model, size, root * CFrame.new(0, height / 3 * (i - 0.5), 0), color, stuff)
	end
end

-- Bent pole that gets thinner from `thick` to `thin`.
local function horn(
	yard: Yard,
	points: { Vector3 },
	thick: number,
	thin: number,
	color: Color3,
	stuff: Enum.Material?
)
	local count = #points - 1
	for i = 1, count do
		local wide = thick + (thin - thick) * (i - 1) / math.max(count - 1, 1)
		local from, to = points[i], points[i + 1]
		local over = (to - from).Unit * wide * 0.25
		Kit.beam(yard.model, from - over, to + over, wide, color, stuff or METAL)
	end
end

-- Flat triangle between three places: sails, webs, banners. 2 parts.
local function web(
	yard: Yard,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	thick: number,
	color: Color3,
	stuff: Enum.Material?
)
	-- The longest side has to lie between b and c.
	local ab, ac, bc = (b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude
	if ab > ac and ab > bc then
		a, c = c, a
	elseif ac > ab and ac > bc then
		a, b = b, a
	end
	local toB, toC, along = b - a, c - a, c - b
	local right = toC:Cross(toB).Unit
	local up = along:Cross(right).Unit
	local back = along.Unit
	local height = math.abs(toB:Dot(up))
	local tint = if stuff == NEON then Kit.neonColor(color) else color
	Kit.wedge(
		yard.model,
		Vector3.new(thick, height, math.abs(toB:Dot(back))),
		CFrame.fromMatrix((a + b) / 2, right, up, back),
		tint,
		stuff or METAL
	)
	Kit.wedge(
		yard.model,
		Vector3.new(thick, height, math.abs(toC:Dot(back))),
		CFrame.fromMatrix((a + c) / 2, -right, up, -back),
		tint,
		stuff or METAL
	)
end

-- The part of the rocket that no look hides: engine section below the body, 3 parts.
local function skirt(yard: Yard, color: Color3, glow: Color3, stuff: Enum.Material?)
	disc(yard, 4.3, 3.1, 1.4, SOOT, METAL)
	disc(yard, 4.75, 3.3, 0.3, glow, NEON)
	disc(yard, 3.4, 2.75, 0.7, color, stuff or METAL)
end

-- How far a part reaches from the axis of the frame in a flat direction.
function RocketParts.reach(piece: BasePart, frame: CFrame, direction: Vector3): number
	local at = frame:ToObjectSpace(piece.CFrame)
	local half = piece.Size / 2
	if piece:IsA("WedgePart") then
		-- Only the back is as high as the whole part.
		local tall, long = at.YVector:Dot(direction) * half.Y, at.ZVector:Dot(direction) * half.Z
		return at.Position:Dot(direction)
			+ math.abs(at.XVector:Dot(direction)) * half.X
			+ math.max(math.abs(long) - tall, tall + long)
	end
	local x = math.abs(at.XVector:Dot(direction)) * half.X
	local y = math.abs(at.YVector:Dot(direction)) * half.Y
	local z = math.abs(at.ZVector:Dot(direction)) * half.Z
	local middle = at.Position:Dot(direction)
	if piece:FindFirstChildOfClass("SpecialMesh") then
		return middle + math.sqrt(x * x + y * y + z * z)
	elseif piece:IsA("Part") and piece.Shape == BALL then
		return middle + half.X
	elseif piece:IsA("Part") and piece.Shape == Enum.PartType.Cylinder then
		return middle + x + math.sqrt(y * y + z * z)
	end
	return middle + x + y + z
end

RocketParts.out = out
RocketParts.disc = disc
RocketParts.orb = orb
RocketParts.engine = engine
RocketParts.cockpit = cockpit
RocketParts.boosters = boosters
RocketParts.canards = canards
RocketParts.chassis = chassis
RocketParts.halo = halo
RocketParts.crystal = crystal
RocketParts.blade = blade
RocketParts.fang = fang
RocketParts.cone = cone
RocketParts.horn = horn
RocketParts.web = web
RocketParts.point = point
RocketParts.skirt = skirt

return RocketParts
