--!strict
-- The mutant reactor look of the labs: heavy walls, a roof with a skylight, pipes full of glowing
-- liquid in the colour of the lab, tanks, warning stripes, steam and sparks.
-- Uses the local space of the lab. Pieces that repeat start at `at` and run to +Z.

local Kit = require(script.Parent.Kit)

local Reactor = {}

Reactor.HALF_WIDTH = 26 -- middle of the side walls
Reactor.WALL_HEIGHT = 17
Reactor.ROOF_HEIGHT = 22 -- of the flat glass in the middle

local HALF, WALL, ROOF = Reactor.HALF_WIDTH, Reactor.WALL_HEIGHT, Reactor.ROOF_HEIGHT
local SKYLIGHT = 8 -- half width of the glass in the roof
local WINDOW_FROM, WINDOW_TO = 3, 8.5
local RIB_STEP = 7
local STRIPE_STEP = 1.5

local STEEL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DIAMOND = Enum.Material.SmoothPlastic
local DARK = Kit.DARK
local PLATE = Color3.fromRGB(106, 122, 200)
local HULL = Color3.fromRGB(74, 86, 152) -- walls and roof
local BLACK = Color3.fromRGB(18, 19, 24)
local YELLOW = Color3.fromRGB(240, 180, 25)
local WHITE = Color3.new(1, 1, 1)
local LAMP = Color3.fromRGB(235, 255, 225)

local part, neon, disc = Kit.part, Kit.neon, Kit.disc

-- Nobody bumps into it, and it throws no shadow.
local function ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- Solid, but lets the light of the sun into the lab.
local function shell(p: BasePart): BasePart
	p.CastShadow = false
	return p
end

-- Round pipe between two points.
function Reactor.pipe(
	parent: Instance,
	from: Vector3,
	to: Vector3,
	radius: number,
	color: Color3,
	material: Enum.Material
): BasePart
	local up = if math.abs((to - from).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	local frame = CFrame.lookAt((from + to) / 2, to, up) * CFrame.Angles(0, math.rad(90), 0)
	local size = Vector3.new((to - from).Magnitude, radius * 2, radius * 2)
	local p = part(parent, size, frame, color, material)
	p.Shape = Enum.PartType.Cylinder
	return ghost(p)
end

-- Glass pipe filled with glowing liquid, held by a dark collar at both ends.
local function liquidPipe(
	parent: Instance,
	from: Vector3,
	to: Vector3,
	radius: number,
	color: Color3
)
	Reactor.pipe(parent, from, to, radius * 0.72, color, NEON)
	Reactor.pipe(parent, from, to, radius, color, GLASS).Transparency = 0.7
	local direction = (to - from).Unit
	for _, foot in { from, to - direction * 0.7 } do
		Reactor.pipe(parent, foot, foot + direction * 0.7, radius * 1.22, DARK, STEEL)
	end
end

-- Pipe around corners; the pieces are metal or, where `liquid` says so, full of liquid.
function Reactor.pipeline(
	parent: Instance,
	points: { Vector3 },
	liquid: { boolean },
	radius: number,
	color: Color3
)
	for i = 1, #points - 1 do
		if liquid[i] then
			liquidPipe(parent, points[i], points[i + 1], radius, color)
		else
			Reactor.pipe(parent, points[i], points[i + 1], radius, DARK, STEEL)
		end
		if i > 1 then
			local joint = CFrame.new(points[i])
			Kit.ellipsoid(parent, Vector3.one * radius * 2.4, joint, DARK, STEEL).CanQuery = false
		end
	end
end

-- Flat strip with black and yellow stripes; `at` is its middle, it runs along Z and faces +Y.
function Reactor.hazard(parent: Instance, at: CFrame, length: number)
	ghost(part(parent, Vector3.new(1, 0.08, length), at * CFrame.new(0, 0.04, 0), YELLOW))
	local count = math.max(1, math.floor((length - 1) / STRIPE_STEP))
	for i = 1, count do
		local z = (i - (count + 1) / 2) * STRIPE_STEP
		local stripe = at * CFrame.new(0, 0.05, z) * CFrame.Angles(0, math.rad(45), 0)
		ghost(part(parent, Vector3.new(1.45, 0.08, 0.6), stripe, BLACK))
	end
	-- The rails hide the ends of the stripes.
	for _, side in { -1, 1 } do
		local rail = at * CFrame.new(side * 0.62, 0.07, 0)
		ghost(part(parent, Vector3.new(0.34, 0.14, length), rail, DARK, STEEL))
	end
end

function Reactor.steam(parent: Instance, position: Vector3)
	local source = ghost(part(parent, Vector3.new(1, 0.2, 1), CFrame.new(position), WHITE))
	source.Transparency = 1
	Kit.emitter(source, {
		Name = "Steam",
		Texture = Kit.SMOKE,
		Rate = 2.5,
		Lifetime = NumberRange.new(2.5, 4),
		Speed = NumberRange.new(1.2, 2.4),
		SpreadAngle = Vector2.new(16, 16),
		RotSpeed = NumberRange.new(-20, 20),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(0.8, 4),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.68),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(215, 235, 215)),
	})
end

function Reactor.sparks(parent: Instance, position: Vector3)
	local source = ghost(part(parent, Vector3.new(0.4, 0.2, 0.4), CFrame.new(position), WHITE))
	source.Transparency = 1
	Kit.emitter(source, {
		Name = "Sparks",
		Texture = Kit.SPARKLE,
		Rate = 3,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(3, 7),
		SpreadAngle = Vector2.new(50, 50),
		Acceleration = Vector3.new(0, -14, 0),
		LightEmission = 1,
		Size = NumberSequence.new(0.35, 0),
		Color = ColorSequence.new(Color3.fromRGB(255, 150, 40)),
	})
end

-- Both side walls: steel with a band of windows, ribs and pipes on the inside. `skin` holds what the
-- blocks of Lab.buildWalls replace.
function Reactor.walls(parent: Instance, skin: Instance, at: CFrame, length: number, color: Color3)
	local middle = at * CFrame.new(0, 0, length / 2)
	local ribs = math.max(1, math.round(length / RIB_STEP))
	local step = length / ribs
	for _, side in { -1, 1 } do
		local wall = middle * CFrame.new(side * HALF, 0, 0)
		local inside = -side
		local function slab(thickness: number, from: number, to: number, tint: Color3): BasePart
			local size = Vector3.new(thickness, to - from, length)
			return shell(part(skin, size, wall * CFrame.new(0, (from + to) / 2, 0), tint, STEEL))
		end
		slab(1.4, 0, WINDOW_FROM, HULL)
		slab(1, WINDOW_TO, WALL, HULL)
		local pane = Vector3.new(0.4, WINDOW_TO - WINDOW_FROM, length)
		local window = wall * CFrame.new(0, (WINDOW_FROM + WINDOW_TO) / 2, 0)
		shell(part(parent, pane, window, color, GLASS)).Transparency = 0.7

		-- Light lines in the colour of the lab.
		for _, line in { Vector2.new(0.75, 0.6), Vector2.new(0.6, WINDOW_TO + 0.2) } do
			local strip = wall * CFrame.new(inside * line.X, line.Y, 0)
			neon(parent, Vector3.new(0.2, 0.25, length), strip, color)
		end
		neon(parent, Vector3.new(1.3, 0.4, length), wall * CFrame.new(0, WALL, 0), color)
		local edge = wall * CFrame.new(inside * 0.72, WINDOW_FROM - 0.15, 0)
		ghost(part(parent, Vector3.new(0.12, 0.3, length), edge, YELLOW))

		for i = 1, ribs do
			local z = -length / 2 + (i - 0.5) * step
			local rib = Vector3.new(1.9, WALL, 1)
			shell(part(skin, rib, wall * CFrame.new(0, WALL / 2, z - step / 2 + 0.5), DARK, STEEL))
			local sheet = wall * CFrame.new(inside * 0.55, 11.4, z + 0.5)
			ghost(part(skin, Vector3.new(0.15, 4, step - 2), sheet, PLATE, DIAMOND))
		end

		-- Thick pipe with a piece of liquid, and a thin one below it.
		local function along(z: number): Vector3
			return wall * Vector3.new(inside * 1.9, 14.8, z - length / 2)
		end
		local a, b = length * 0.3, length * 0.7
		Reactor.pipeline(
			parent,
			{ along(0), along(a), along(b), along(length) },
			{ false, true, false },
			0.75,
			color
		)
		local lower = Vector3.new(inside * 1.4, 13.4, -length / 2)
		local from = wall * lower
		local to = wall * (lower + Vector3.new(0, 0, length))
		Reactor.pipe(parent, from, to, 0.3, PLATE, STEEL)
	end
end

-- Roof: slanted steel on both sides, glass in the middle. `glassSide` (-1 or 1) makes a slope of
-- glass, too.
function Reactor.roof(
	parent: Instance,
	at: CFrame,
	length: number,
	color: Color3,
	glassSide: number?
)
	local middle = at * CFrame.new(0, 0, length / 2)
	local run, rise = HALF + 0.6 - SKYLIGHT, ROOF - WALL
	local slope = math.atan2(rise, run)
	local size = Vector3.new(math.sqrt(run * run + rise * rise) + 0.3, 0.6, length)
	for _, side in { -1, 1 } do
		local frame = middle
			* CFrame.new(side * (SKYLIGHT + run / 2), WALL + rise / 2 + 0.2, 0)
			* CFrame.Angles(0, 0, -side * slope)
		if side == glassSide then
			shell(part(parent, size, frame, color, GLASS)).Transparency = 0.8
		else
			local skin = Kit.skin(parent, "roof", frame, Vector3.new(1, 1, length / 24))
			shell(part(skin, size, frame, HULL, STEEL))
		end
		local frameBar = middle * CFrame.new(side * SKYLIGHT, ROOF, 0)
		shell(part(parent, Vector3.new(0.9, 1, length), frameBar, DARK, STEEL))
		local line = middle * CFrame.new(side * (SKYLIGHT - 0.5), ROOF - 0.45, 0)
		neon(parent, Vector3.new(0.2, 0.2, length), line, color)
	end
	local glass = Vector3.new(SKYLIGHT * 2, 0.3, length)
	shell(part(parent, glass, middle * CFrame.new(0, ROOF + 0.2, 0), color, GLASS)).Transparency =
		0.85
	local bars = math.max(1, math.round(length / RIB_STEP))
	for i = 1, bars do
		local bar = at * CFrame.new(0, ROOF, (i - 0.5) * length / bars)
		ghost(part(parent, Vector3.new(SKYLIGHT * 2, 0.5, 0.5), bar, DARK, STEEL))
	end
end

-- Closes the triangle between the walls and the roof at one end.
function Reactor.gable(parent: Instance, at: CFrame)
	local rise, run = ROOF - WALL, HALF - SKYLIGHT
	local y = WALL + rise / 2
	shell(part(parent, Vector3.new(SKYLIGHT * 2, rise, 1), at * CFrame.new(0, y, 0), HULL, STEEL))
	for _, side in { -1, 1 } do
		local frame = at
			* CFrame.new(side * (SKYLIGHT + run / 2), y, 0)
			* CFrame.Angles(0, math.rad(-90 * side), 0) -- the low end points outwards
		shell(Kit.wedge(parent, Vector3.new(1, rise, run), frame, HULL, STEEL))
	end
end

-- Lamp with a wide shade, hanging on a cable from `top`.
local function hangingLamp(parent: Instance, top: Vector3, drop: number)
	local foot = top - Vector3.new(0, drop, 0)
	Reactor.pipe(parent, foot, top, 0.08, BLACK, STEEL)
	ghost(disc(parent, 0.5, 0.7, foot, DARK, STEEL))
	ghost(disc(parent, 1.4, 0.35, foot - Vector3.new(0, 0.5, 0), DARK, STEEL))
	ghost(disc(parent, 1.1, 0.12, foot - Vector3.new(0, 0.72, 0), LAMP, NEON))
end

-- Crossbeam with a light strip in the colour of the lab and two work lamps.
function Reactor.crossbeam(parent: Instance, at: CFrame, color: Color3)
	local beam = Vector3.new(HALF * 2, 1, 1.4)
	shell(part(parent, beam, at * CFrame.new(0, WALL - 0.2, 0), DARK, STEEL))
	local strip = neon(parent, Vector3.new(24, 0.25, 0.6), at * CFrame.new(0, WALL - 0.8, 0), color)
	Kit.light(strip, color:Lerp(LAMP, 0.7), 46, 1.1)
	for _, side in { -1, 1 } do
		hangingLamp(parent, at * Vector3.new(side * 15, WALL - 0.7, 0), 1.6)
		local sheath = at * CFrame.new(side * 21, WALL - 0.2, 0)
		ghost(part(parent, Vector3.new(1.2, 1.1, 1.5), sheath, YELLOW))
	end
end

-- Big tank of bubbling liquid. Returns the point on its lid where a pipe can arrive.
function Reactor.tank(parent: Instance, foot: Vector3, color: Color3): Vector3
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	disc(parent, 2.9, 1.8, up(0.9), DARK, STEEL)
	disc(parent, 2.95, 0.3, up(1.5), YELLOW, STEEL)
	ghost(disc(parent, 2.2, 8, up(5.8), color, NEON))
	local glass = disc(parent, 2.5, 8, up(5.8), color, GLASS)
	glass.Transparency = 0.8
	glass.CastShadow = false
	for _, y in { 4.2, 7.4 } do
		ghost(disc(parent, 2.65, 0.3, up(y), DARK, STEEL))
	end
	disc(parent, 2.9, 1.6, up(10.6), DARK, STEEL)
	disc(parent, 1.6, 1, up(11.8), PLATE, STEEL)
	Kit.light(glass, color, 18, 0.8)

	local bottom = ghost(part(parent, Vector3.new(4.2, 0.2, 4.2), CFrame.new(up(2)), color))
	bottom.Transparency = 1
	Kit.emitter(bottom, {
		Name = "Bubbles",
		Texture = Kit.SPARKLE,
		Rate = 9,
		Lifetime = NumberRange.new(2.6, 3.4),
		Speed = NumberRange.new(2, 2.3),
		SpreadAngle = Vector2.new(0, 0),
		LightEmission = 1,
		ZOffset = 1.5,
		Size = NumberSequence.new(0.6),
		Color = ColorSequence.new(WHITE, color),
	})
	return up(12.2)
end

-- Barrel with leaking toxic waste.
function Reactor.barrel(parent: Instance, foot: Vector3, color: Color3)
	disc(parent, 1, 2.6, foot + Vector3.new(0, 1.3, 0), YELLOW, STEEL)
	for _, y in { 0.7, 1.9 } do
		ghost(disc(parent, 1.06, 0.18, foot + Vector3.new(0, y, 0), BLACK, STEEL))
	end
	ghost(disc(parent, 0.8, 0.1, foot + Vector3.new(0, 2.62, 0), color, NEON))
	ghost(disc(parent, 1.7, 0.05, foot + Vector3.new(0, 0.04, 0), color, NEON))
end

-- Round window into the core of the reactor, facing -Z.
function Reactor.window(parent: Instance, at: CFrame, radius: number, color: Color3)
	local axis = at * CFrame.Angles(0, math.rad(90), 0)
	local function round(r: number, thickness: number, tint: Color3, material: Enum.Material)
		local size = Vector3.new(thickness, r * 2, r * 2)
		local p = part(parent, size, axis, tint, material)
		p.Shape = Enum.PartType.Cylinder
		ghost(p)
	end
	round(radius + 0.8, 0.6, YELLOW, STEEL)
	round(radius + 0.5, 0.9, DARK, STEEL)
	round(radius, 1.1, color, NEON)
	for i = 0, 2 do
		local bar = at * CFrame.Angles(0, 0, i * math.pi / 3)
		ghost(part(parent, Vector3.new(0.35, radius * 2, 1.3), bar, DARK, STEEL))
	end
end

return Reactor
