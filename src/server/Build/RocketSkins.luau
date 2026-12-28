--!strict
-- What the rocket of a level is made of. All of them share the plan: a slim hull with layered
-- panels, a cockpit, four boosters on the diagonals and three swept fins between them. The hatch
-- side stays free. Every level adds parts of its own.
-- Nothing reaches further out than 9.5 studs, and on the diagonals not further than 6 studs above
-- the ground: there are the arms of the service tower.

local Kit = require(script.Parent.Kit)

export type Yard = {
	model: Model,
	frame: CFrame, -- middle of the pad on the ground, the hatch looks to -Z
	color: Color3, -- of the lab
}

export type Skin = {
	name: string,
	hull: Color3,
	shine: number, -- reflectance of the hull
	build: (Yard) -> (),
}

type Paint = {
	hull: Color3,
	panel: Color3,
	stuff: Enum.Material, -- of the panels
	nose: Color3,
	fin: Color3,
	plate: Color3, -- second layer on the fins
	metal: Color3,
	glow: Color3, -- rings of the boosters and edges of the fins
	line: Color3, -- lines on the hull, always the colour of the lab
	flame: Color3?, -- fire without
}

local RocketSkins = {}

RocketSkins.RADIUS = 3.4
RocketSkins.SOLID = "Solid" -- name of the parts that players bump into

local RADIUS = RocketSkins.RADIUS
local TOP = 20 -- where the nose begins
local WHITE = Color3.fromRGB(238, 241, 248)
local STEEL = Color3.fromRGB(135, 142, 160)
local SOOT = Color3.fromRGB(38, 40, 50)
local BLACK = Color3.new()
local PLASMA = Color3.fromRGB(90, 210, 255)
local ICE = Color3.fromRGB(175, 240, 255)
local TURQUOISE = Color3.fromRGB(60, 235, 215)
local LAPIS = Color3.fromRGB(28, 62, 160)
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

-- Bell-shaped engine whose exhaust leaves at `bottom`; `tint` colours the flames, fire by default.
local function engine(
	model: Model,
	bottom: Vector3,
	radius: number,
	strength: number,
	rings: number,
	tint: Color3?
)
	local function flame(fire: ColorSequence): ColorSequence
		return if tint then ColorSequence.new(tint:Lerp(WHITE, 0.6), tint) else fire
	end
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
	local outlet = Kit.disc(
		model,
		radius * 0.75,
		0.1,
		bottom + Vector3.new(0, 0.04, 0),
		tint or Color3.fromRGB(255, 140, 60),
		NEON
	)

	local attachment = Instance.new("Attachment")
	attachment.Name = "Exhaust"
	attachment.Parent = outlet
	-- The world's down direction, whatever the orientation of the cylinder.
	attachment.WorldCFrame = CFrame.new(bottom) * CFrame.Angles(math.pi, 0, 0)

	-- Hot core, wide fire, sparks and the smoke trail.
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.FIRE,
		Rate = 110 * strength,
		Lifetime = NumberRange.new(0.25, 0.45),
		Speed = NumberRange.new(34, 46),
		SpreadAngle = Vector2.new(5, 5),
		Rotation = NumberRange.new(0, 360),
		LightEmission = 1,
		LightInfluence = 0,
		ZOffset = 1,
		Size = NumberSequence.new(radius * 2.2, radius * 0.6),
		Transparency = NumberSequence.new(0, 1),
		Color = flame(
			ColorSequence.new(Color3.fromRGB(255, 250, 215), Color3.fromRGB(255, 190, 70))
		),
	})
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.FIRE,
		Rate = 130 * strength,
		Lifetime = NumberRange.new(0.5, 0.95),
		Speed = NumberRange.new(24, 38),
		SpreadAngle = Vector2.new(14, 14),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-160, 160),
		LightEmission = 0.75,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, radius * 2),
			NumberSequenceKeypoint.new(0.4, radius * 3.4),
			NumberSequenceKeypoint.new(1, radius * 0.8),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.6, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = flame(ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 225, 120)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 130, 30)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 35, 10)),
		})),
	})
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.SMOKE,
		Rate = 26 * strength,
		Lifetime = NumberRange.new(1.6, 2.6),
		Speed = NumberRange.new(10, 18),
		Drag = 1.5,
		SpreadAngle = Vector2.new(22, 22),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		LightInfluence = 0.4,
		ZOffset = -2,
		Size = NumberSequence.new(radius * 2, radius * 7),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.2, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(235, 205, 180), Color3.fromRGB(120, 120, 130)),
	})
	if strength >= 1 then
		Kit.emitter(attachment, {
			Name = "Flame",
			Enabled = false,
			Texture = Kit.SPARKLE,
			Rate = 60,
			Lifetime = NumberRange.new(0.5, 1.1),
			Speed = NumberRange.new(30, 60),
			Acceleration = Vector3.new(0, -30, 0),
			SpreadAngle = Vector2.new(28, 28),
			LightEmission = 1,
			LightInfluence = 0,
			Size = NumberSequence.new(0.7, 0),
			Color = flame(
				ColorSequence.new(Color3.fromRGB(255, 220, 130), Color3.fromRGB(255, 90, 20))
			),
		})
	end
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
		Kit.disc(model, 1.2, 9, up(7), paint.hull, METAL).Name = RocketSkins.SOLID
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
		engine(model, up(1.1), 1.05, 0.5, 2, paint.flame)
	end
	engine(model, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4, paint.flame)
end

-- Three big swept fins that carry the rocket: 6 parts each.
local function fins(yard: Yard, paint: Paint)
	local model = yard.model
	for turn = 90, 270, 90 do
		-- The slope of a wedge rises towards +Z, i.e. towards the hull.
		local upper =
			Kit.wedge(model, Vector3.new(0.5, 8.6, 5.4), out(yard, turn, 6, 8.9), paint.fin, METAL)
		upper.Name = RocketSkins.SOLID
		local lower = out(yard, turn, 6, 2.5) * CFrame.Angles(math.pi, 0, 0)
		Kit.wedge(model, Vector3.new(0.5, 4.2, 5.4), lower, paint.fin, METAL).Name =
			RocketSkins.SOLID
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
-- Level 1: white racer in the colour of the lab

local function buildMagma(yard: Yard)
	local color = yard.color
	local paint: Paint = {
		hull = WHITE,
		panel = Color3.fromRGB(196, 203, 220),
		stuff = METAL,
		nose = color,
		fin = color,
		plate = color:Lerp(BLACK, 0.45),
		metal = STEEL,
		glow = color,
		line = color,
	}
	chassis(yard, paint, Color3.fromRGB(70, 170, 235), color, METAL)
	canards(yard, paint)
	-- Antenna with a dish and a red lamp.
	disc(yard, 28.9, 0.13, 3.2, STEEL, METAL)
	disc(yard, 28.7, 0.75, 0.14, STEEL, METAL)
	orb(yard, yard.frame * CFrame.new(0, 30.7, 0), 0.8, Color3.fromRGB(255, 70, 60))
end

---------------------------------------------------------------------------
-- Level 2: midnight blue with plasma rings, lightning and engines on the fins

local function buildPlasma(yard: Yard)
	local model = yard.model
	local paint: Paint = {
		hull = Color3.fromRGB(38, 42, 84),
		panel = Color3.fromRGB(74, 58, 150),
		stuff = METAL,
		nose = Color3.fromRGB(52, 48, 120),
		fin = Color3.fromRGB(46, 50, 104),
		plate = Kit.VIOLET:Lerp(BLACK, 0.3),
		metal = Color3.fromRGB(120, 130, 175),
		glow = PLASMA,
		line = yard.color,
		flame = PLASMA,
	}
	chassis(yard, paint, PLASMA, Kit.VIOLET, METAL)
	canards(yard, paint)
	-- Plasma ring on four spokes.
	halo(yard, 23.5, 5.3, 16, Vector2.new(0.4, 0.5), function(i)
		return if i % 4 == 0 then Kit.VIOLET else PLASMA
	end)
	for i = 0, 3 do
		local spoke = out(yard, 45 + 90 * i, 4.1, 23.5)
		Kit.part(model, Vector3.new(0.35, 0.35, 2.2), spoke, Kit.GOLD, METAL)
	end
	-- Lightning on both sides of the cockpit.
	for _, side in { -1, 1 } do
		local last: Vector3? = nil
		for i = 0, 4 do
			local turn = side * (if i % 2 == 0 then 24 else 38)
			local to = out(yard, turn, 3.85, 10.8 + i * 2.1).Position
			if last then
				Kit.beam(model, last, to, 0.36, PLASMA, NEON)
			end
			last = to
		end
	end
	-- An engine at the end of every fin.
	for turn = 90, 270, 90 do
		local axis = out(yard, turn, 8.2, 0)
		Kit.disc(model, 0.85, 5.6, axis * Vector3.new(0, 5.2, 0), paint.hull, METAL)
		Kit.ellipsoid(model, Vector3.new(1.7, 4, 1.7), axis * CFrame.new(0, 8, 0), PLASMA, NEON)
		Kit.disc(model, 1, 0.3, axis * Vector3.new(0, 7.2, 0), Kit.VIOLET, NEON)
		engine(model, axis * Vector3.new(0, 1.5, 0), 0.9, 0.35, 2, PLASMA)
	end
	Kit.light(orb(yard, yard.frame * CFrame.new(0, 28.4, 0), 1.7, PLASMA), PLASMA, 26, 1.6)
end

---------------------------------------------------------------------------
-- Level 3: chrome that ice crystals grow out of, under northern lights

local AURORA = {
	Color3.fromRGB(70, 255, 160),
	Color3.fromRGB(80, 235, 255),
	Color3.fromRGB(150, 130, 255),
}

local function buildIce(yard: Yard)
	local chrome = Color3.fromRGB(205, 222, 240)
	local paint: Paint = {
		hull = chrome,
		panel = Color3.fromRGB(110, 185, 235),
		stuff = Enum.Material.Ice,
		nose = Color3.fromRGB(150, 215, 250),
		fin = Color3.fromRGB(120, 195, 240),
		plate = Color3.fromRGB(235, 248, 255),
		metal = chrome,
		glow = ICE,
		line = yard.color,
		flame = Color3.fromRGB(110, 225, 255),
	}
	chassis(yard, paint, Color3.fromRGB(40, 110, 200), ICE, Enum.Material.Ice)
	canards(yard, paint)
	-- Crown of crystals around the nose; the cockpit stays free.
	for i = 0, 5 do
		local root = out(yard, 55 + 50 * i, 3.1, 20.4) * CFrame.Angles(math.rad(-20), 0, 0)
		crystal(yard, root, if i % 2 == 0 then 6 else 4.4, 1, ICE)
	end
	-- Shards on the slopes of the fins.
	for turn = 90, 270, 90 do
		crystal(yard, out(yard, turn, 5.2, 9.6) * CFrame.Angles(math.rad(-24), 0, 0), 4.6, 0.9, ICE)
		crystal(yard, out(yard, turn, 7.3, 6.2) * CFrame.Angles(math.rad(-16), 0, 0), 3.4, 0.7, ICE)
	end
	halo(yard, 24.6, 5.5, 18, Vector2.new(0.16, 1.1), function(i)
		return AURORA[(i - 1) // 2 % #AURORA + 1]
	end)
	-- The tip is one large crystal.
	crystal(yard, yard.frame * CFrame.new(0, 26.4, 0), 5.6, 1.3, ICE)
	Kit.light(orb(yard, yard.frame * CFrame.new(0, 27.4, 0), 1.6, ICE), ICE, 28, 1.6)
end

---------------------------------------------------------------------------
-- Level 4: golden ship of a pharaoh with sun disc, wings and glowing runes

local function buildPharaoh(yard: Yard)
	local model, frame = yard.model, yard.frame
	local gold = Color3.fromRGB(240, 184, 62)
	local paint: Paint = {
		hull = gold,
		panel = LAPIS,
		stuff = METAL,
		nose = gold,
		fin = gold,
		plate = LAPIS,
		metal = Color3.fromRGB(255, 222, 130),
		glow = TURQUOISE,
		line = yard.color,
		flame = Color3.fromRGB(90, 240, 220),
	}
	chassis(yard, paint, Color3.fromRGB(20, 120, 140), LAPIS, METAL)
	-- Blue stripes on the nose, like the headdress of a pharaoh.
	for _, y in { 21.2, 22.3, 24.6 } do
		local width = RADIUS * math.sqrt(1 - ((y - TOP) / 7.5) ^ 2)
		disc(yard, y, width + 0.1, 0.5, LAPIS, METAL)
	end
	-- The sun between two horns, behind the tip.
	local sun = frame * CFrame.new(0, 28.6, 1.3) * CFrame.Angles(0, math.rad(90), 0)
	Kit.tube(model, 0.4, 3, sun, TURQUOISE, NEON)
	Kit.tube(model, 0.6, 2.6, sun, gold, METAL).Reflectance = 0.2
	for _, side in { -1, 1 } do
		local low = frame * Vector3.new(side * 1.6, 24.6, 1.3)
		local middle = frame * Vector3.new(side * 4, 28, 1.3)
		Kit.beam(model, low, middle, 0.6, paint.metal, METAL)
		Kit.beam(model, middle, frame * Vector3.new(side * 3.7, 32, 1.3), 0.4, paint.metal, METAL)
	end
	-- Cobra above the cockpit.
	Kit.beam(
		model,
		out(yard, 0, 2.8, 22).Position,
		out(yard, 0, 4, 23.6).Position,
		0.5,
		gold,
		METAL
	)
	Kit.ellipsoid(model, Vector3.new(1.8, 2.2, 0.6), out(yard, 0, 4, 24.4), LAPIS, METAL)
	Kit.ellipsoid(model, Vector3.new(0.8, 0.8, 1.2), out(yard, 0, 4.3, 25.4), gold, METAL)
	orb(yard, out(yard, 0, 4.4, 24.3), 0.5, Color3.fromRGB(255, 60, 60))
	-- Wings of three feathers on both sides.
	for turn = 90, 270, 180 do
		for i = 0, 2 do
			local from = out(yard, turn, 3.3, 13.6 + i * 1.5).Position
			local to = out(yard, turn, 9 - i * 1.1, 16.4 + i * 2.6).Position
			blade(yard, from, to, 1.5, if i == 1 then LAPIS else gold)
			orb(yard, CFrame.new(to), 0.8, TURQUOISE)
		end
	end
	-- Runes on the plates, every one a little different.
	for i = 1, 7 do
		local plate = out(yard, 45 * i, 3.62, 15.4)
		Kit.neon(model, Vector3.new(0.24, 3, 0.12), plate, TURQUOISE)
		local y = 0.9 - i % 3 * 0.8
		local lean = CFrame.Angles(0, 0, math.rad((i % 2) * 45))
		Kit.neon(model, Vector3.new(1.1, 0.24, 0.12), plate * CFrame.new(0, y, 0) * lean, TURQUOISE)
	end
	-- Lights on the boosters.
	for i = 0, 3 do
		orb(yard, out(yard, 45 + 90 * i, 4.35, 14.4), 0.8, TURQUOISE)
	end
	local heart = orb(yard, frame * CFrame.new(0, 28.6, 0.9), 1.6, Color3.fromRGB(255, 225, 120))
	Kit.light(heart, Color3.fromRGB(255, 205, 100), 30, 1.8)
end

-- One row per level; a further level just needs another row.
RocketSkins.LIST = {
	{ name = "MAGMA-FLIEGER", hull = WHITE, shine = 0.08, build = buildMagma },
	{
		name = "PLASMA-KREUZER",
		hull = Color3.fromRGB(38, 42, 84),
		shine = 0.1,
		build = buildPlasma,
	},
	{
		name = "EISKRISTALL-JÄGER",
		hull = Color3.fromRGB(205, 222, 240),
		shine = 0.3,
		build = buildIce,
	},
	{
		name = "PHARAONEN-KREUZER",
		hull = Color3.fromRGB(240, 184, 62),
		shine = 0.2,
		build = buildPharaoh,
	},
} :: { Skin }

return RocketSkins
