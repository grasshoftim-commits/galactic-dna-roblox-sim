--!strict
-- The shapes that all planets are put together from, see Globe. All lengths in here are shares of
-- the radius, the middle of the planet is the origin and its best side looks to +Z.

local Bolt = require(script.Parent.Parent.Bolt)

export type Globe = {
	model: Model,
	random: Random,
	radius: number,
	detail: number, -- 1 for a small picture, 2 when it fills the screen
	world: boolean, -- false in a ViewportFrame: no shimmer of air, and neon keeps its colour
}
-- Colours and materials of the pieces of a ring; nil is a gap.
export type Paint = (index: number) -> (Color3?, Enum.Material, number)
-- Builds one planet: its colours, and whether it has a ring.
export type Look = (globe: Globe, color: Color3, accent: Color3, ring: boolean) -> ()

local NEON = Enum.Material.Neon
local SLATE = Enum.Material.Slate
local SMOOTH = Enum.Material.SmoothPlastic
local BALL, CYLINDER = Enum.PartType.Ball, Enum.PartType.Cylinder
local BLACK = Color3.new()

local GlobeKit = {}

local function add(
	globe: Globe,
	size: Vector3,
	at: CFrame,
	color: Color3,
	stuff: Enum.Material,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Shape = shape or Enum.PartType.Block
	part.Size = size * globe.radius
	part.CFrame = CFrame.new(at.Position * globe.radius) * at.Rotation
	part.Color = if stuff == NEON and globe.world then Bolt.deep(color) else color
	part.Material = stuff
	part.Parent = globe.model
	return part
end

local function ball(
	globe: Globe,
	at: Vector3,
	radius: number,
	color: Color3,
	stuff: Enum.Material
): Part
	return add(globe, Vector3.one * radius * 2, CFrame.new(at), color, stuff, BALL)
end

-- Frame on the surface, +Y points outwards.
local function ground(direction: Vector3, height: number): CFrame
	local side = if math.abs(direction.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
	local right = direction:Cross(side).Unit
	return CFrame.fromMatrix(direction * height, right, direction)
end

local function core(globe: Globe, color: Color3, stuff: Enum.Material, air: Color3)
	globe.model.PrimaryPart = ball(globe, Vector3.zero, 1, color, stuff)
	if globe.world then
		ball(globe, Vector3.zero, 1.05, air, Enum.Material.ForceField).Transparency = 0.45
	end
end

-- Balls that stick out of the surface a little, in groups of three.
local function patches(
	globe: Globe,
	count: number,
	size: number,
	colors: { Color3 },
	stuff: Enum.Material
)
	local random = globe.random
	local direction = random:NextUnitVector()
	for i = 1, count * globe.detail do
		direction = if i % 3 == 1
			then random:NextUnitVector()
			else (direction + random:NextUnitVector() * 0.4).Unit
		local radius = size * random:NextNumber(0.7, 1.2)
		local at = direction * (random:NextNumber(1.015, 1.03) - radius)
		ball(globe, at, radius, colors[(i - 1) // 3 % #colors + 1], stuff)
	end
end

local function clouds(globe: Globe, count: number, color: Color3)
	local random = globe.random
	local direction, along = Vector3.xAxis, Vector3.zAxis
	for i = 1, count * globe.detail do
		if i % 4 == 1 then
			direction = (random:NextUnitVector() * Vector3.new(1, 0.7, 1)).Unit
			along = direction:Cross(Vector3.yAxis).Unit
		else
			direction = (direction + along * 0.2).Unit
		end
		local radius = random:NextNumber(0.13, 0.21)
		ball(globe, direction * (1.05 - radius), radius, color, SMOOTH).Transparency = 0.35
	end
end

-- Straight bar between two places.
local function bar(globe: Globe, from: Vector3, to: Vector3, thick: number, color: Color3)
	local size = Vector3.new(thick, thick, (to - from).Magnitude + thick * 0.5)
	add(globe, size, CFrame.lookAt((from + to) / 2, to), color, NEON)
end

-- Glowing zigzag lines across the surface.
local function veins(globe: Globe, count: number, color: Color3, jump: number)
	local random = globe.random
	local wide = 0.07 / globe.detail
	for _ = 1, count * globe.detail do
		local direction = random:NextUnitVector()
		local way = direction:Cross(random:NextUnitVector()).Unit
		for step = 1, 4 do
			local aside = direction:Cross(way) * (if step % 2 == 0 then jump else -jump)
			local coming = (direction + (way + aside) * 0.22).Unit
			bar(globe, direction * 1.01, coming * 1.01, wide * (1.1 - step * 0.18), color)
			direction = coming
		end
	end
end

-- Cylinder around `direction` between two distances from the middle.
local function drum(
	globe: Globe,
	direction: Vector3,
	low: number,
	high: number,
	radius: number,
	color: Color3,
	stuff: Enum.Material
)
	local at = ground(direction, (low + high) / 2) * CFrame.Angles(0, 0, math.rad(90))
	add(globe, Vector3.new(high - low, radius * 2, radius * 2), at, color, stuff, CYLINDER)
end

-- Stripe around the whole planet; `low` and `high` have the same sign.
local function band(globe: Globe, low: number, high: number, color: Color3, stuff: Enum.Material)
	local nearest = math.min(math.abs(low), math.abs(high))
	drum(globe, Vector3.yAxis, low, high, math.sqrt(1 - nearest * nearest) * 1.01, color, stuff)
end

-- Ring; `paint` gives colour, material and height of every piece, nil is a gap.
local function hoop(
	globe: Globe,
	tilt: CFrame,
	distance: number,
	count: number,
	width: number,
	paint: Paint
)
	local length = 2 * math.pi * distance / count * 1.04
	for i = 1, count do
		local color, stuff, height = paint(i)
		if color then
			local at = tilt
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, 0, -distance)
			add(globe, Vector3.new(length, height, width), at, color, stuff)
		end
	end
end

local function moon(globe: Globe, at: Vector3, radius: number, color: Color3)
	ball(globe, at, radius, color, SLATE)
	for i = 1, 5 do
		local dent = radius * (0.5 - i * 0.05)
		local direction = globe.random:NextUnitVector()
		ball(globe, at + direction * (radius * 1.03 - dent), dent, color:Lerp(BLACK, 0.3), SLATE)
	end
end

-- Directions that are spread evenly around the axis, away from the poles.
local function spread(count: number, index: number): Vector3
	local turn = index * 2.4
	local height = -0.45 + 1.25 * (index - 0.5) / count
	local flat = math.sqrt(1 - height * height)
	return Vector3.new(math.cos(turn) * flat, height, math.sin(turn) * flat)
end

GlobeKit.add = add
GlobeKit.ball = ball
GlobeKit.ground = ground
GlobeKit.core = core
GlobeKit.patches = patches
GlobeKit.clouds = clouds
GlobeKit.bar = bar
GlobeKit.veins = veins
GlobeKit.drum = drum
GlobeKit.band = band
GlobeKit.hoop = hoop
GlobeKit.moon = moon
GlobeKit.spread = spread

return table.freeze(GlobeKit)
