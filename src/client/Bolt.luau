--!strict
-- Electric arcs and lightning made of short glowing bars that flicker and fade. The bars are
-- reused, because a thunderstorm needs hundreds of them.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

export type Look = {
	width: number,
	color: Color3,
	seconds: number,
	jitter: number?, -- sideways, share of the length of one piece
	pieces: number?,
	branches: number?,
	halo: boolean?, -- wider transparent bars around the core
	pale: number?, -- how white the core is, else like lightning
}

-- What a shot of a gun looks like, on top of the plain tracer.
type Shot = {
	arcs: number, -- bolts from the muzzle to the target
	width: number,
	jitter: number?, -- of the arcs, else they are straight
	branches: number?,
	halo: boolean?,
	spirals: number?, -- threads winding around the path
	turns: number?,
	radius: number?, -- of spirals and rings
	rings: number?, -- hexagons that the shot passes through
	accent: Color3?, -- of spirals and rings, else the colour of the gun
}

type Bar = { part: Part, base: number }
type Active = { bars: { Bar }, born: number, seconds: number }

local MAX_FREE = 400
local PARKED = CFrame.new(0, -5000, 0)
local WHITE = Color3.new(1, 1, 1)

local SHOT_SECONDS = 0.28
local SPIRAL_PIECES = 18
local RING_SIDES = 6

-- By gun id.
local SHOTS: { [string]: Shot } = {
	spark = { arcs = 1, width = 0.08, jitter = 0.2 },
	volt = { arcs = 2, width = 0.08, jitter = 0.4 },
	frost = { arcs = 0, width = 0.07, rings = 2, radius = 0.5 },
	plasma = { arcs = 0, width = 0.14, spirals = 1, turns = 3, radius = 0.4 },
	photon = { arcs = 1, width = 0.16, halo = true },
	quantum = { arcs = 0, width = 0.1, spirals = 2, turns = 3, radius = 0.5 },
	sonic = { arcs = 0, width = 0.12, rings = 5, radius = 1 },
	crystal = {
		arcs = 1,
		width = 0.12,
		jitter = 0.12,
		branches = 3,
		rings = 2,
		radius = 0.6,
		accent = Color3.fromRGB(190, 120, 255),
	},
	twin = { arcs = 3, width = 0.13, jitter = 0.45, branches = 2 },
	phoenix = {
		arcs = 0,
		width = 0.2,
		spirals = 3,
		turns = 2,
		radius = 0.7,
		accent = Color3.fromRGB(255, 190, 50),
	},
	gravity = {
		arcs = 1,
		width = 0.12,
		halo = true,
		rings = 4,
		radius = 1.3,
		accent = Color3.fromRGB(255, 190, 120),
	},
	dragon = {
		arcs = 2,
		width = 0.2,
		jitter = 0.25,
		halo = true,
		spirals = 1,
		turns = 5,
		radius = 0.8,
		accent = Color3.fromRGB(255, 210, 60),
	},
	sun = {
		arcs = 1,
		width = 0.32,
		halo = true,
		rings = 3,
		radius = 1.1,
		accent = Color3.fromRGB(255, 120, 30),
	},
	hole = {
		arcs = 1,
		width = 0.2,
		jitter = 0.1,
		halo = true,
		spirals = 2,
		turns = 6,
		radius = 1.2,
		accent = Color3.fromRGB(60, 20, 90),
	},
	galaxy = {
		arcs = 1,
		width = 0.2,
		halo = true,
		spirals = 3,
		turns = 4,
		radius = 1.2,
		accent = Color3.fromRGB(255, 120, 220),
	},
	bang = {
		arcs = 3,
		width = 0.26,
		jitter = 0.3,
		branches = 3,
		halo = true,
		spirals = 2,
		turns = 4,
		rings = 4,
		radius = 1.5,
		accent = Color3.fromRGB(255, 195, 70),
	},
}

local Bolt = {}

local folder: Folder? = nil
local free: { Part } = {}
local active: { Active } = {}

local function takePart(): Part
	local part = table.remove(free)
	if not part then
		part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Parent = folder
	end
	return part :: Part
end

local function update()
	local time = os.clock()
	for index = #active, 1, -1 do
		local bolt = active[index]
		local age = (time - bolt.born) / bolt.seconds
		if age >= 1 then
			active[index] = active[#active]
			active[#active] = nil
			for _, bar in bolt.bars do
				if #free < MAX_FREE then
					bar.part.CFrame = PARKED
					table.insert(free, bar.part)
				else
					bar.part:Destroy()
				end
			end
		else
			-- Two flashes, then it dies away.
			local flicker = if age < 0.5 and math.random() < 0.3 then 0.55 else 0
			local gone = math.clamp(age * age + flicker, 0, 1)
			for _, bar in bolt.bars do
				bar.part.Transparency = bar.base + (1 - bar.base) * gone
			end
		end
	end
end

local function bar(
	list: { Bar },
	a: Vector3,
	b: Vector3,
	width: number,
	color: Color3,
	base: number
)
	local part = takePart()
	local length = (b - a).Magnitude
	part.Size = Vector3.new(width, width, length + width * 0.6)
	part.Color = color
	part.Transparency = base
	local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	part.CFrame = CFrame.lookAt((a + b) / 2, b, up)
	table.insert(list, { part = part, base = base })
end

local function trace(list: { Bar }, from: Vector3, to: Vector3, look: Look, width: number)
	local length = (to - from).Magnitude
	if length < 0.5 then
		return
	end
	local pieces = look.pieces or math.clamp(math.round(length / 6), 3, 14)
	local sway = length / pieces * (look.jitter or 0.45)
	local last = from
	for i = 1, pieces do
		local point = from:Lerp(to, i / pieces)
		if i < pieces then
			point += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2 * sway
		end
		bar(list, last, point, width, look.color:Lerp(WHITE, look.pale or 0.55), 0)
		if look.halo then
			bar(list, last, point, width * 3, look.color, 0.65)
		end
		last = point
	end
end

local function prepare()
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "Bolts"
		created.Parent = Workspace
		folder = created
		RunService.PreRender:Connect(update)
	end
end

function Bolt.draw(from: Vector3, to: Vector3, look: Look)
	prepare()
	local bars: { Bar } = {}
	trace(bars, from, to, look, look.width)
	local way = to - from
	for _ = 1, look.branches or 0 do
		local start = from + way * (0.2 + math.random() * 0.5)
		local side = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
		local tip = start + way * (0.12 + math.random() * 0.16) + side * way.Magnitude * 0.35
		trace(bars, start, tip, {
			width = look.width,
			color = look.color,
			seconds = look.seconds,
			jitter = look.jitter,
			pieces = 4,
			pale = look.pale,
		}, look.width * 0.5)
	end
	table.insert(active, { bars = bars, born = os.clock(), seconds = look.seconds })
end

-- Neon is drawn brighter than its colour; darker, purer colours do not turn white.
function Bolt.deep(color: Color3): Color3
	local function channel(value: number): number
		return value ^ 1.6 * 0.82
	end
	return Color3.new(channel(color.R), channel(color.G), channel(color.B))
end

-- The shot of a gun; `color` is the one of the tracer.
function Bolt.shot(from: Vector3, to: Vector3, gunId: string, color: Color3)
	local shot = SHOTS[gunId]
	local length = (to - from).Magnitude
	if not shot or length < 0.5 then
		return
	end
	for index = 1, shot.arcs do
		Bolt.draw(from, to, {
			width = shot.width,
			color = color,
			seconds = SHOT_SECONDS,
			jitter = shot.jitter or 0,
			branches = if index == 1 then shot.branches else 0,
			halo = shot.halo and index == 1,
			pale = 0.06, -- the colour of the gun matters
		})
	end

	prepare()
	local bars: { Bar } = {}
	local up = if math.abs((to - from).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	local path = CFrame.lookAt(from, to, up)
	local radius = shot.radius or 0.5
	local accent = if shot.accent then Bolt.deep(shot.accent) else color
	local spirals = shot.spirals or 0
	for index = 1, spirals do
		local last = from
		for i = 1, SPIRAL_PIECES do
			local share = i / SPIRAL_PIECES
			local angle = (index / spirals + share * (shot.turns or 3)) * math.pi * 2
			-- Starts and ends on the path itself.
			local out = radius * math.sin(share * math.pi)
			local point = path
				* Vector3.new(math.cos(angle) * out, math.sin(angle) * out, -share * length)
			bar(bars, last, point, shot.width, if index % 2 == 1 then accent else color, 0)
			last = point
		end
	end
	local rings = shot.rings or 0
	for index = 1, rings do
		local share = index / (rings + 1)
		local size = radius * (0.5 + share * 0.5)
		for i = 1, RING_SIDES do
			local a = (i - 1) / RING_SIDES * math.pi * 2
			local c = i / RING_SIDES * math.pi * 2
			bar(
				bars,
				path * Vector3.new(math.cos(a) * size, math.sin(a) * size, -share * length),
				path * Vector3.new(math.cos(c) * size, math.sin(c) * size, -share * length),
				shot.width,
				accent,
				0
			)
		end
	end
	if #bars > 0 then
		table.insert(active, { bars = bars, born = os.clock(), seconds = SHOT_SECONDS })
	end
end

return Bolt
