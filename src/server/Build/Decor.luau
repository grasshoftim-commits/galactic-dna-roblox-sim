--!strict
-- Furniture and decoration of a lab. Purely visual: everything stands at the walls, in corners or
-- under the ceiling, so that the ways between door, machines, shelf and corridor stay free.
-- Uses the local space of the lab: the entrance is at -Z, the corridor at +Z.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)

local Decor = {}

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL, PANEL = Kit.DARK, Kit.METAL, Kit.PANEL
local CYAN, VIOLET, GOLD = Kit.CYAN, Kit.VIOLET, Kit.GOLD

local PINK = Color3.fromRGB(255, 70, 200)
local GREEN = Color3.fromRGB(90, 255, 120)
local ORANGE = Color3.fromRGB(255, 140, 40)
local SCREEN = Color3.fromRGB(12, 18, 40)
local WHITE = Color3.new(1, 1, 1)

local GROUND = 0.4 -- top of the floor
local SPIN_RANGE = 90
local PIPE_X, PIPE_Y = 19.6, 12.9

local part, neon, disc = Kit.part, Kit.neon, Kit.disc

-- Decoration that nobody can bump into.
local function ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- Model that clients turn around `pivot`; parts away from the pivot fly in a circle.
local function spinning(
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
	local foot = at.Position
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	disc(folder, 1.5, 2, up(1), DARK, STEEL)
	disc(folder, 2.6, 0.6, up(2.3), METAL, STEEL)
	disc(folder, 2.65, 0.15, up(2.3), color, NEON)
	disc(folder, 1.9, 0.1, up(2.62), CYAN, NEON)
	local light = ghost(disc(folder, 1.8, 4.6, up(4.9), CYAN, NEON))
	light.Transparency = 0.93

	local centre = at * CFrame.new(0, 5.4, 0)
	spinning(folder, "HoloPlanet", centre, 0.6, function(model)
		Kit.ellipsoid(model, Vector3.one * 2.4, centre, Color3.fromRGB(60, 140, 255), NEON)
		-- Continents that show how it turns.
		for i = 0, 5 do
			local spot = centre
				* CFrame.Angles(0, i * 1.05, math.rad(if i % 2 == 0 then 24 else -28))
				* CFrame.new(1, 0, 0)
			Kit.ellipsoid(model, Vector3.new(0.6, 0.8, 1), spot, GREEN, NEON)
		end
		halo(model, centre * CFrame.Angles(math.rad(22), 0, 0), 2.1, 0.14, PINK)
		halo(model, centre * CFrame.Angles(math.rad(22), 0, 0), 2.6, 0.08, GOLD)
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
	spinning(folder, "Specimen", body, 0.4, function(model)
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
		neon(folder, Vector3.new(step * 0.6, height, 0.06), bar, color:Lerp(CYAN, i / #bars * 0.7))
	end
end

-- Desk with three screens, keyboard, chair and a mug. The user sits at -Z and looks to +Z.
local function desk(folder: Instance, at: CFrame, color: Color3)
	part(folder, Vector3.new(8, 0.35, 2.4), at * CFrame.new(0, 3, 0), PANEL)
	neon(folder, Vector3.new(8.05, 0.12, 0.1), at * CFrame.new(0, 3, -1.22), color)
	for _, side in { -1, 1 } do
		part(folder, Vector3.new(0.5, 2.8, 2.2), at * CFrame.new(side * 3.6, 1.4, 0), DARK, STEEL)
	end
	local screens: { { title: string, tint: Color3, bars: { number } } } = {
		{ title = "ENERGIE", tint = GREEN, bars = { 0.35, 0.5, 0.45, 0.7, 0.85, 1 } },
		{ title = "DNA-SCAN", tint = PINK, bars = { 0.6, 0.9, 0.4, 1, 0.55, 0.8, 0.3 } },
		{ title = "PLANETEN", tint = ORANGE, bars = { 1, 0.65, 0.8, 0.4, 0.55 } },
	}
	for i, screen in screens do
		local turn = i - 2
		local frame = at
			* CFrame.new(turn * 2.75, 4.9, 0.7 - math.abs(turn) * 0.4)
			* CFrame.Angles(0, math.rad(-18 * turn), 0)
		chartScreen(folder, frame, Vector2.new(2.4, 1.9), screen.title, screen.tint, screen.bars)
		local foot = frame * CFrame.new(0, -1.35, 0.1)
		part(folder, Vector3.new(0.3, 0.9, 0.3), foot, DARK, STEEL)
	end
	part(folder, Vector3.new(2.4, 0.12, 0.8), at * CFrame.new(0, 3.24, -0.6), DARK)
	for row = 0, 2 do
		local keys = at * CFrame.new(0, 3.32, -0.82 + row * 0.22)
		neon(folder, Vector3.new(2.1, 0.05, 0.1), keys, if row == 1 then PINK else CYAN)
	end
	disc(folder, 0.24, 0.55, at * Vector3.new(2.4, 3.45, -0.6), ORANGE)

	local seat = at * CFrame.new(0, 0, -2.6)
	disc(folder, 0.9, 0.2, seat * Vector3.new(0, 0.1, 0), DARK, STEEL)
	disc(folder, 0.18, 1.6, seat * Vector3.new(0, 1, 0), METAL, STEEL)
	part(folder, Vector3.new(1.8, 0.4, 1.8), seat * CFrame.new(0, 1.9, 0), color)
	part(folder, Vector3.new(1.8, 2.4, 0.35), seat * CFrame.new(0, 3.2, -0.8), color)
end

-- Alien plant with glowing blossoms in a lit pot.
local function plant(folder: Instance, at: CFrame, color: Color3, size: number)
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

local function crate(folder: Instance, at: CFrame, size: number, color: Color3)
	local middle = at * CFrame.new(0, size / 2, 0)
	part(folder, Vector3.one * size, middle, METAL, STEEL)
	for _, y in { -0.36, 0.36 } do
		local band = Vector3.new(size + 0.08, 0.14, size + 0.08)
		neon(folder, band, middle * CFrame.new(0, y * size, 0), color)
	end
end

-- Little helper robot that circles around `centre`.
local function drone(folder: Instance, centre: CFrame, radius: number, color: Color3)
	spinning(folder, "Drone", centre, 0.55, function(model)
		local at = centre * CFrame.new(radius, 0, 0) -- flies towards -Z
		Kit.ellipsoid(model, Vector3.new(1.7, 1.4, 1.7), at, PANEL)
		Kit.ellipsoid(model, Vector3.new(1.3, 0.8, 0.6), at * CFrame.new(0, 0.1, -0.65), DARK)
		for _, side in { -1, 1 } do
			local eye = at * CFrame.new(side * 0.28, 0.12, -0.92)
			Kit.ellipsoid(model, Vector3.new(0.26, 0.36, 0.16), eye, CYAN, NEON)
			ghost(part(model, Vector3.new(0.9, 0.14, 0.2), at * CFrame.new(side, 0.3, 0), METAL))
			halo(model, at * CFrame.new(side * 1.6, 0.4, 0), 0.5, 0.1, color)
		end
		Kit.ellipsoid(model, Vector3.new(0.7, 0.3, 0.7), at * CFrame.new(0, -0.7, 0), color, NEON)
		ghost(part(model, Vector3.new(0.08, 0.7, 0.08), at * CFrame.new(0, 0.95, 0), METAL))
		Kit.ellipsoid(model, Vector3.one * 0.24, at * CFrame.new(0, 1.35, 0), PINK, NEON)
	end)
end

-- Two coloured pipes along each wall, right below the ceiling beams.
local function pipes(folder: Instance, at: CFrame, length: number, color: Color3)
	for _, side in { -1, 1 } do
		for i, tint in { color, METAL } do
			local from = at * Vector3.new(side * (PIPE_X - (i - 1) * 0.9), PIPE_Y, 0)
			local pipe = Kit.beam(folder, from, from + at.LookVector * -length, 0.55, tint, STEEL)
			ghost(pipe)
		end
	end
end

-- Hexagonal lamp hanging from the ridge bar under the ceiling.
local function hexLamp(folder: Instance, at: CFrame, color: Color3)
	Kit.ring(folder, at.Position, 2.5, 6, 0.3, 0.35, color, NEON)
	Kit.ring(folder, at.Position, 1.5, 6, 0.2, 0.25, CYAN, NEON)
	for _, z in { -2.5, 2.5 } do
		local foot = at * Vector3.new(0, 0, z)
		ghost(Kit.beam(folder, foot, foot + Vector3.new(0, 1.9, 0), 0.12, DARK, STEEL))
	end
end

local function ridge(folder: Instance, at: CFrame, length: number)
	local bar = Vector3.new(0.6, 0.4, length)
	ghost(part(folder, bar, at * CFrame.new(0, 14.2, length / 2), DARK, STEEL))
end

-- Entrance hall; `front` and `back` are the Z where it begins and ends.
function Decor.hall(parent: Instance, origin: CFrame, front: number, back: number, color: Color3)
	local folder = Instance.new("Folder")
	folder.Name = "Decor"
	local ground = origin * CFrame.new(0, GROUND, 0)

	-- Light rings around the machine and lines that lead to the other stations.
	local machine = ground * CFrame.new(-8, 0.03, -4)
	halo(folder, machine, 11.2, 0.12, color)
	halo(folder, machine, 11.8, 0.08, CYAN)
	neon(folder, Vector3.new(13.2, 0.12, 0.2), ground * CFrame.new(10.4, 0.03, -4), CYAN)
	neon(folder, Vector3.new(0.2, 0.12, 9.5), ground * CFrame.new(6, 0.03, -11.2), color)

	pipes(folder, origin * CFrame.new(0, 0, front), back - front, color)

	holoTable(folder, ground * CFrame.new(14.5, 0, -25), color)
	chartScreen(
		folder,
		origin * CFrame.new(21.2, 6.6, -25) * CFrame.Angles(0, math.rad(90), 0),
		Vector2.new(9, 5),
		"MUTANTEN-FORSCHUNG",
		color,
		{ 0.3, 0.55, 0.4, 0.75, 0.6, 0.9, 0.7, 1 }
	)

	-- Along the left wall, behind the machine.
	specimen(folder, ground * CFrame.new(-19.4, 0, -11.5), GREEN, Color3.fromRGB(120, 190, 130))
	specimen(folder, ground * CFrame.new(-19.4, 0, -4), PINK, Color3.fromRGB(190, 130, 200))
	specimen(folder, ground * CFrame.new(-19.4, 0, 3.5), CYAN, Color3.fromRGB(130, 170, 215))

	desk(folder, ground * CFrame.new(12, 0, 7.4), color)
	crate(folder, ground * CFrame.new(19.4, 0, 7), 2.4, ORANGE)
	crate(folder, ground * CFrame.new(19.3, 2.4, 7.1) * CFrame.Angles(0, 0.4, 0), 1.6, GREEN)

	plant(folder, ground * CFrame.new(19.6, 0, -17.5), PINK, 1)
	plant(folder, ground * CFrame.new(-10, 0, 8), VIOLET, 0.8)

	-- Chandelier: a lying DNA ring, the drone flies around it.
	local lamp = origin * CFrame.new(9.5, 11.4, -4.5)
	spinning(folder, "Chandelier", lamp, 0.35, function(model)
		local count = 18
		for i = 0, count - 1 do
			local angle = i / count * math.pi * 2
			local spoke = lamp * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -2.4)
			local swing = CFrame.Angles(0, 0, angle * 3) -- three full twists around the ring
			local a, b =
				spoke * swing * CFrame.new(0, 0.8, 0), spoke * swing * CFrame.new(0, -0.8, 0)
			Kit.ellipsoid(model, Vector3.one * 0.62, a, CYAN, NEON)
			Kit.ellipsoid(model, Vector3.one * 0.62, b, PINK, NEON)
			ghost(Kit.beam(model, a.Position, b.Position, 0.14, PANEL))
		end
	end)
	drone(folder, origin * CFrame.new(9.5, 8.4, -4.5), 5, color)

	folder.Parent = parent
end

-- Floor arrows, pipes and lamp of one corridor row; `at` is its start.
function Decor.row(parent: Instance, at: CFrame, length: number, color: Color3)
	pipes(parent, at, length, color)
	ridge(parent, at, length)
	hexLamp(parent, at * CFrame.new(0, 12.3, 0.9), color)
	for i = 0, 2 do
		local tip = at * CFrame.new(0, GROUND + 0.03, length / 2 + i * 1.3)
		for _, side in { -1, 1 } do
			local bar = tip * CFrame.Angles(0, math.rad(side * 45), 0) * CFrame.new(0, 0, -1.1)
			neon(parent, Vector3.new(0.35, 0.1, 2.4), bar, if i == 1 then CYAN else color)
		end
	end
end

-- Free space in front of the back wall.
function Decor.back(parent: Instance, at: CFrame, length: number, color: Color3)
	pipes(parent, at, length, color)
	ridge(parent, at, length)
	local ground = at * CFrame.new(0, GROUND, 0)
	halo(parent, ground * CFrame.new(0, 0.03, 3.4), 2.6, 0.12, color)
	halo(parent, ground * CFrame.new(0, 0.03, 3.4), 1.7, 0.12, CYAN)
	for _, side in { -1, 1 } do
		plant(parent, ground * CFrame.new(side * 19, 0, 5), PINK, 1.2)
		plant(parent, ground * CFrame.new(side * 8, 0, 5.6), GREEN, 0.9)
		-- Bench between the plants.
		local bench = ground * CFrame.new(side * 13.4, 0, 5.6)
		part(parent, Vector3.new(6, 0.5, 2), bench * CFrame.new(0, 1.7, 0), PANEL)
		part(parent, Vector3.new(5, 1.45, 1.2), bench * CFrame.new(0, 0.73, 0), DARK, STEEL)
		neon(parent, Vector3.new(6.05, 0.12, 0.1), bench * CFrame.new(0, 1.7, -1), color)
	end
end

return Decor
