--!strict
-- Furniture and decoration of a lab. Purely visual: everything stands at the walls, in corners or
-- under the ceiling, so that the ways between door, machines, shelf and corridor stay free.
-- Uses the local space of the lab: the entrance is at -Z, the corridor at +Z.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local Reactor = require(script.Parent.Reactor)

local Decor = {}

local STEEL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL, PANEL = Kit.DARK, Kit.METAL, Kit.PANEL

local SCREEN = Color3.fromRGB(12, 18, 40)
local WHITE = Color3.new(1, 1, 1)

local GROUND = 0.4 -- top of the floor
local SPIN_RANGE = 90
local PIPE_Y = 14.4 -- where the pipes on the walls of the reactor run

local part, neon, disc = Kit.part, Kit.neon, Kit.disc

-- Decoration that nobody can bump into.
local function ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- Model that clients turn around `pivot`; parts away from the pivot fly in a circle.
function Decor.spinning(
	parent: Instance,
	name: string,
	pivot: CFrame,
	speed: number,
	build: (Model) -> ()
)
	local holder = Kit.taggedModel(parent, name, Contract.TAG_SPINNER)
	holder:SetAttribute("Range", SPIN_RANGE)
	holder:SetAttribute("Speed", speed)
	local model = Instance.new("Model")
	model.Name = name
	build(model)
	model.WorldPivot = pivot
	model.Parent = holder
end

-- Glowing ring that may be tilted, unlike Kit.ring.
local function halo(parent: Instance, at: CFrame, radius: number, width: number, color: Color3)
	local count = if radius > 5 then 36 else 20
	local length = 2 * math.pi * radius / count + 0.05
	for i = 1, count do
		local segment = at
			* CFrame.Angles(0, i / count * math.pi * 2, 0)
			* CFrame.new(0, 0, -radius)
		neon(parent, Vector3.new(length, width, width), segment, color)
	end
end

-- Round table that projects a planet with rings.
local function holoTable(folder: Instance, at: CFrame, color: Color3)
	local tones = Kit.tones(color)
	local foot = at.Position
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	disc(folder, 1.5, 2, up(1), DARK, STEEL)
	disc(folder, 2.6, 0.6, up(2.3), METAL, STEEL)
	disc(folder, 2.65, 0.15, up(2.3), color, NEON)
	disc(folder, 1.9, 0.1, up(2.62), tones.light, NEON)
	local light = ghost(disc(folder, 1.8, 4.6, up(4.9), tones.light, NEON))
	light.Transparency = 0.93

	local centre = at * CFrame.new(0, 5.4, 0)
	Decor.spinning(folder, "HoloPlanet", centre, 0.6, function(model)
		Kit.ellipsoid(model, Vector3.one * 2.4, centre, tones.deep, NEON)
		-- Continents that show how it turns.
		for i = 0, 5 do
			local spot = centre
				* CFrame.Angles(0, i * 1.05, math.rad(if i % 2 == 0 then 24 else -28))
				* CFrame.new(1, 0, 0)
			Kit.ellipsoid(model, Vector3.new(0.6, 0.8, 1), spot, tones.light, NEON)
		end
		halo(model, centre * CFrame.Angles(math.rad(22), 0, 0), 2.1, 0.14, tones.cool)
		halo(model, centre * CFrame.Angles(math.rad(22), 0, 0), 2.6, 0.08, tones.warm)
		local moon = centre * CFrame.Angles(math.rad(22), 0, 0) * CFrame.new(2.6, 0, 0)
		Kit.ellipsoid(model, Vector3.one * 0.55, moon, PANEL)
	end)
end

-- Tank with bubbling liquid and a sleeping alien in it.
local function specimen(folder: Instance, at: CFrame, liquid: Color3, skin: Color3)
	local foot = at.Position
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	disc(folder, 1.8, 1.4, up(0.7), DARK, STEEL)
	disc(folder, 1.85, 0.2, up(1.2), liquid, NEON)
	local glass = disc(folder, 1.5, 6.6, up(4.7), liquid, GLASS)
	glass.Transparency = 0.72
	glass.CastShadow = false
	disc(folder, 1.8, 1.1, up(8.5), DARK, STEEL)
	disc(folder, 1.85, 0.2, up(8.2), liquid, NEON)
	Kit.beam(folder, up(9), up(PIPE_Y - GROUND), 0.5, METAL, STEEL)

	local body = at * CFrame.new(0, 4.3, 0)
	Decor.spinning(folder, "Specimen", body, 0.4, function(model)
		Kit.ellipsoid(model, Vector3.new(1, 1.5, 0.9), body, skin)
		Kit.ellipsoid(model, Vector3.new(1.5, 1.3, 1.3), body * CFrame.new(0, 1.2, 0), skin)
		for _, side in { -1, 1 } do
			local eye = body * CFrame.new(side * 0.36, 1.2, -0.56)
			Kit.ellipsoid(model, Vector3.new(0.36, 0.46, 0.2), eye, liquid, NEON)
			local arm = body
				* CFrame.new(side * 0.55, 0.1, -0.1)
				* CFrame.Angles(0, 0, side * math.rad(25))
			Kit.ellipsoid(model, Vector3.new(0.3, 1, 0.3), arm, skin)
			local leg = body * CFrame.new(side * 0.25, -0.9, 0)
			Kit.ellipsoid(model, Vector3.new(0.36, 0.9, 0.36), leg, skin)
			local feeler = body * CFrame.new(side * 0.4, 2, 0)
			Kit.ellipsoid(model, Vector3.one * 0.26, feeler, liquid, NEON)
			local stalk = body * Vector3.new(side * 0.25, 1.6, 0)
			Kit.beam(model, stalk, feeler.Position, 0.1, skin).CanCollide = false
		end
	end)

	local bottom = ghost(part(folder, Vector3.new(1.6, 0.2, 1.6), CFrame.new(up(1.6)), liquid))
	bottom.Transparency = 1
	Kit.emitter(bottom, {
		Name = "Bubbles",
		Texture = Kit.SPARKLE,
		Rate = 6,
		Lifetime = NumberRange.new(2.6, 3.2),
		Speed = NumberRange.new(1.8, 2),
		SpreadAngle = Vector2.new(0, 0),
		LightEmission = 1,
		Size = NumberSequence.new(0.35),
		Color = ColorSequence.new(liquid, WHITE),
	})
end

-- Screen with a title and a bar chart; the picture is on its -Z side.
local function chartScreen(
	folder: Instance,
	at: CFrame,
	size: Vector2,
	title: string,
	color: Color3,
	bars: { number }
)
	part(folder, Vector3.new(size.X + 0.4, size.Y + 0.4, 0.3), at, DARK, STEEL)
	ghost(part(folder, Vector3.new(size.X, size.Y, 0.1), at * CFrame.new(0, 0, -0.16), SCREEN))
	for _, side in { -1, 1 } do
		local edge = at * CFrame.new(0, side * (size.Y / 2 + 0.2), -0.1)
		neon(folder, Vector3.new(size.X + 0.4, 0.12, 0.3), edge, color)
	end
	local header = at * CFrame.new(0, size.Y * 0.34, -0.24)
	local plate =
		ghost(part(folder, Vector3.new(size.X * 0.9, size.Y * 0.24, 0.05), header, SCREEN))
	Kit.text(plate, title, color:Lerp(WHITE, 0.4))
	local step = size.X * 0.86 / #bars
	for i, value in bars do
		local height = size.Y * 0.52 * value
		local x = size.X * 0.43 - (i - 0.5) * step -- seen from -Z, +X is on the left
		local bar = at * CFrame.new(x, -size.Y * 0.42 + height / 2, -0.24)
		neon(folder, Vector3.new(step * 0.6, height, 0.06), bar, color:Lerp(WHITE, i / #bars * 0.4))
	end
end

-- Alien plant with glowing blossoms in a lit pot.
function Decor.plant(folder: Instance, at: CFrame, color: Color3, size: number)
	local foot = at.Position
	disc(folder, 1.1 * size, 1.4 * size, foot + Vector3.new(0, 0.7 * size, 0), DARK, STEEL)
	disc(folder, 1.15 * size, 0.18, foot + Vector3.new(0, 1.1 * size, 0), color, NEON)
	local crown = at * CFrame.new(0, 1.4 * size, 0)
	for i = 0, 6 do
		local leaf = crown
			* CFrame.Angles(0, i * math.pi * 2 / 7, 0)
			* CFrame.Angles(math.rad(-28 - i % 2 * 20), 0, 0)
			* CFrame.new(0, 1.2 * size, 0)
		local tint = Color3.fromRGB(30, 120 + i % 3 * 25, 105)
		Kit.ellipsoid(folder, Vector3.new(0.7, 2.7, 0.22) * size, leaf, tint)
	end
	for i = 0, 2 do
		local angle = i * 2.1
		local tip = crown * Vector3.new(math.cos(angle) * 0.7, 2.5 + i * 0.5, math.sin(angle) * 0.7)
		local stem = Kit.beam(folder, crown.Position, tip, 0.12, Color3.fromRGB(40, 110, 90))
		stem.CanCollide = false
		Kit.ellipsoid(folder, Vector3.one * 0.6 * size, CFrame.new(tip), color, NEON)
	end
end

-- Little helper robot that circles around `centre`.
local function drone(folder: Instance, centre: CFrame, radius: number, color: Color3)
	local tones = Kit.tones(color)
	Decor.spinning(folder, "Drone", centre, 0.55, function(model)
		local at = centre * CFrame.new(radius, 0, 0) -- flies towards -Z
		Kit.ellipsoid(model, Vector3.new(1.7, 1.4, 1.7), at, PANEL)
		Kit.ellipsoid(model, Vector3.new(1.3, 0.8, 0.6), at * CFrame.new(0, 0.1, -0.65), DARK)
		for _, side in { -1, 1 } do
			local eye = at * CFrame.new(side * 0.28, 0.12, -0.92)
			Kit.ellipsoid(model, Vector3.new(0.26, 0.36, 0.16), eye, tones.light, NEON)
			ghost(part(model, Vector3.new(0.9, 0.14, 0.2), at * CFrame.new(side, 0.3, 0), METAL))
			halo(model, at * CFrame.new(side * 1.6, 0.4, 0), 0.5, 0.1, color)
		end
		Kit.ellipsoid(model, Vector3.new(0.7, 0.3, 0.7), at * CFrame.new(0, -0.7, 0), color, NEON)
		ghost(part(model, Vector3.new(0.08, 0.7, 0.08), at * CFrame.new(0, 0.95, 0), METAL))
		Kit.ellipsoid(model, Vector3.one * 0.24, at * CFrame.new(0, 1.35, 0), tones.cool, NEON)
	end)
end

-- Entrance hall with the machine as the heart of the reactor. `machineAt` is in the space of the
-- lab.
function Decor.hall(parent: Instance, origin: CFrame, machineAt: CFrame, color: Color3)
	local tones = Kit.tones(color)
	local folder = Instance.new("Folder")
	folder.Name = "Decor"
	local ground = origin * CFrame.new(0, GROUND, 0)

	-- Octagon of warning stripes around the machine, and a line that leads to the shelf.
	local machine = origin * machineAt
	for i = 1, 8 do
		local turn = machine * CFrame.Angles(0, i * math.pi / 4, 0)
		Reactor.hazard(
			folder,
			turn * CFrame.new(0, 0, -11.4) * CFrame.Angles(0, math.rad(90), 0),
			9.2
		)
	end
	halo(folder, machine * CFrame.new(0, 0.03, 0), 10.5, 0.12, color)
	neon(folder, Vector3.new(9, 0.12, 0.2), machine * CFrame.new(16.6, 0.03, 0), color)

	-- Pipes carry the liquid from two big tanks over the hall into the lid of the machine.
	for _, side in { -1, 1 } do
		local lid = Reactor.tank(folder, ground * Vector3.new(side * 21.4, 0, 9.9), color)
		local function point(x: number, y: number, z: number): Vector3
			return machine * Vector3.new(side * x, y, z)
		end
		local route = {
			point(2.2, 13.8, 0),
			point(2.2, 18.4, 0),
			point(8.5, 18.4, 3),
			point(15.5, 16.4, 9),
			lid + Vector3.new(0, 3, 0),
			lid,
		}
		Reactor.pipeline(folder, route, { false, true, true, false, false }, 1, color)
		disc(folder, 1.6, 0.9, route[1] + Vector3.new(0, 0.5, 0), METAL, STEEL)
		Reactor.steam(folder, point(10, 0.3, 9)) -- not in front of the control panel
		Reactor.steam(folder, point(20.5, 12, 6))
		Reactor.sparks(folder, point(12.5, 0.4, 9.5))
	end

	holoTable(folder, ground * CFrame.new(-18.5, 0, -20.3), color)
	chartScreen(
		folder,
		origin * CFrame.new(-25, 6.6, -21) * CFrame.Angles(0, math.rad(-90), 0),
		Vector2.new(9, 5),
		"MUTANTEN-FORSCHUNG",
		color,
		{ 0.3, 0.55, 0.4, 0.75, 0.6, 0.9, 0.7, 1 }
	)

	-- Along the left wall, beside the machine.
	specimen(folder, ground * CFrame.new(-23, 0, -8.5), tones.cool, Color3.fromRGB(120, 190, 130))
	specimen(folder, ground * CFrame.new(-23, 0, -2.2), color, Color3.fromRGB(190, 130, 200))
	specimen(folder, ground * CFrame.new(-23, 0, 4.1), tones.warm, Color3.fromRGB(130, 170, 215))

	Decor.plant(folder, ground * CFrame.new(-24, 0, -14.6), tones.light, 0.8)

	-- Chandelier: a lying DNA ring, the drone flies around it.
	local lamp = origin * CFrame.new(0, 15.2, -23.5)
	Decor.spinning(folder, "Chandelier", lamp, 0.35, function(model)
		local count = 18
		for i = 0, count - 1 do
			local angle = i / count * math.pi * 2
			local spoke = lamp * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -2.4)
			local swing = CFrame.Angles(0, 0, angle * 3) -- three full twists around the ring
			local a, b =
				spoke * swing * CFrame.new(0, 0.8, 0), spoke * swing * CFrame.new(0, -0.8, 0)
			Kit.ellipsoid(model, Vector3.one * 0.62, a, tones.light, NEON)
			Kit.ellipsoid(model, Vector3.one * 0.62, b, color, NEON)
			ghost(Kit.beam(model, a.Position, b.Position, 0.14, PANEL))
		end
	end)
	drone(folder, origin * CFrame.new(0, 12.4, -23.5), 5, color)

	folder.Parent = parent
end

-- Free space in front of the back wall.
function Decor.back(parent: Instance, at: CFrame, length: number, color: Color3)
	local tones = Kit.tones(color)
	local ground = at * CFrame.new(0, GROUND, 0)
	halo(parent, ground * CFrame.new(0, 0.03, 3.4), 2.6, 0.12, color)
	halo(parent, ground * CFrame.new(0, 0.03, 3.4), 1.7, 0.12, tones.light)
	for _, side in { -1, 1 } do
		Decor.plant(parent, ground * CFrame.new(side * 23, 0, 5), tones.cool, 1.1)
		Reactor.barrel(parent, ground * Vector3.new(side * 18.6, 0, 5.6), color)
		Reactor.barrel(parent, ground * Vector3.new(side * 20.2, 0, 3.6), color)
		Reactor.sparks(parent, ground * Vector3.new(side * 6, 5, length - 1.4))
		Decor.plant(parent, ground * CFrame.new(side * 8, 0, 5.6), tones.warm, 0.9)
		-- Bench between the plants.
		local bench = ground * CFrame.new(side * 13.4, 0, 5.6)
		part(parent, Vector3.new(6, 0.5, 2), bench * CFrame.new(0, 1.7, 0), PANEL)
		part(parent, Vector3.new(5, 1.45, 1.2), bench * CFrame.new(0, 0.73, 0), DARK, STEEL)
		neon(parent, Vector3.new(6.05, 0.12, 0.1), bench * CFrame.new(0, 1.7, -1), color)
	end
end

return Decor
