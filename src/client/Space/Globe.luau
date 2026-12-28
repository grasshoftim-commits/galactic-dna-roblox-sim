--!strict
-- Planets of any size around the origin, as models: for the cards of the travel menu and as the
-- goal of a flight through space. All lengths in here are shares of the radius.

local Bolt = require(script.Parent.Parent.Bolt)

export type Options = {
	radius: number,
	detail: number, -- 1 for a small picture, 2 when it fills the screen
	ring: boolean,
	world: boolean, -- false in a ViewportFrame: no shimmer of air, and neon keeps its colour
}

type Globe = {
	model: Model,
	random: Random,
	radius: number,
	detail: number,
	world: boolean,
}

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local SAND = Enum.Material.Sand
local ICE = Enum.Material.Ice
local SMOOTH = Enum.Material.SmoothPlastic
local BALL, CYLINDER = Enum.PartType.Ball, Enum.PartType.Cylinder
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local LAVA, HOT = Color3.fromRGB(255, 95, 25), Color3.fromRGB(255, 190, 70)
local VIOLET = Color3.fromRGB(165, 95, 255)
local TURQUOISE = Color3.fromRGB(60, 235, 215)
local GOLD = Color3.fromRGB(236, 182, 88)
local AURORA = {
	Color3.fromRGB(70, 255, 160),
	Color3.fromRGB(80, 235, 255),
	Color3.fromRGB(120, 150, 255),
	Color3.fromRGB(190, 110, 255),
	Color3.fromRGB(120, 150, 255),
	Color3.fromRGB(80, 235, 255),
}

local Globe = {}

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

type Paint = (index: number) -> (Color3?, Enum.Material, number)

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

---------------------------------------------------------------------------
-- Magma

local function volcano(globe: Globe, direction: Vector3, size: number, rock: Color3)
	for i = 0, 4 do
		local low = 1 + (i * 0.08 - 0.14) * size
		local tint = rock:Lerp(BLACK, i % 2 * 0.25)
		drum(globe, direction, low, low + 0.09 * size, (0.46 - i * 0.075) * size, tint, SLATE)
	end
	drum(globe, direction, 1 + 0.2 * size, 1 + 0.28 * size, 0.11 * size, HOT, NEON)
	local place = ground(direction, 1)
	for i = 1, 3 do
		local turned = place * CFrame.Angles(0, i * math.pi * 2 / 3, 0)
		local from = turned * Vector3.new(0, 0.26 * size, 0.12 * size)
		bar(globe, from, turned * Vector3.new(0, -0.07 * size, 0.47 * size), 0.08 * size, LAVA)
	end
end

local function buildMagma(globe: Globe, ring: boolean)
	local rock = Color3.fromRGB(88, 60, 62)
	core(globe, rock, SLATE, LAVA)
	patches(globe, 14, 0.4, { rock:Lerp(BLACK, 0.45), rock:Lerp(WHITE, 0.14) }, SLATE)
	patches(globe, 12, 0.24, { LAVA, HOT, LAVA }, NEON)
	veins(globe, 8, LAVA, 0.5)
	volcano(globe, Vector3.new(0.35, 0.9, 0.5).Unit, 1, rock)
	volcano(globe, Vector3.new(-0.9, 0.1, 0.5).Unit, 0.65, rock)
	volcano(globe, Vector3.new(0.4, -0.2, -1).Unit, 0.65, rock)
	if ring then
		local random = globe.random
		hoop(globe, CFrame.Angles(0.25, 0, -0.3), 1.36, 36, 0.07, function(i)
			if random:NextNumber() < 0.3 then
				return nil, SLATE, 0
			elseif i % 5 == 0 then
				return LAVA, NEON, 0.05
			end
			return rock:Lerp(BLACK, random:NextNumber(0, 0.4)), SLATE, random:NextNumber(0.03, 0.09)
		end)
	end
end

---------------------------------------------------------------------------
-- Electro

local function buildElectro(globe: Globe, color: Color3, spark: Color3, ring: boolean)
	core(globe, color, SLATE, spark)
	patches(globe, 14, 0.4, { color:Lerp(BLACK, 0.4), color:Lerp(VIOLET, 0.45) }, SLATE)
	patches(globe, 6, 0.2, { spark, VIOLET }, NEON)
	veins(globe, 9, spark, 0.9)
	clouds(globe, 8, Color3.fromRGB(170, 185, 245))
	for i = 1, 5 do
		local turn = i / 5 * math.pi * 2
		local direction = Vector3.new(math.cos(turn), 0.75, math.sin(turn)).Unit
		drum(globe, direction, 0.95, 1.24, 0.05, Color3.fromRGB(190, 110, 60), METAL)
		drum(globe, direction, 1.12, 1.16, 0.12, spark, NEON)
		ball(globe, direction * 1.27, 0.09, spark, NEON)
	end
	if ring then
		hoop(globe, CFrame.Angles(0.35, 0, -0.28), 1.42, 40, 0.09, function(i)
			if i % 4 == 0 then
				return Color3.fromRGB(110, 118, 165), METAL, 0.05
			end
			return spark, NEON, 0.025
		end)
	end
end

---------------------------------------------------------------------------
-- Ice

-- A long crystal between two that lean outwards.
local function crystals(globe: Globe, direction: Vector3, size: number, shine: Color3)
	for lean = -1, 1 do
		local long = size * (if lean == 0 then 1 else 0.65)
		local thick = size * (if lean == 0 then 0.26 else 0.19)
		local root = ground(direction, 0.965)
			* CFrame.Angles(0, direction.X * 5, 0)
			* CFrame.Angles(0, 0, lean * 0.45)
			* CFrame.Angles(0, math.rad(45), 0)
		local tint = if lean == 0 then shine else shine:Lerp(WHITE, 0.55)
		local stuff = if lean == 0 then NEON else ICE
		local low = root * CFrame.new(0, long * 0.38, 0)
		add(globe, Vector3.new(thick, long * 0.76, thick), low, tint, stuff)
		local tip = root * CFrame.new(0, long * 0.86, 0)
		local point = Vector3.new(thick * 0.55, long * 0.32, thick * 0.55)
		add(globe, point, tip, WHITE:Lerp(shine, 0.4), stuff)
	end
end

local function buildIce(globe: Globe, color: Color3, shine: Color3, ring: boolean)
	local snow = Color3.fromRGB(238, 248, 255)
	core(globe, color, ICE, shine)
	local glaciers = { snow, color:Lerp(snow, 0.55), Color3.fromRGB(70, 140, 215) }
	patches(globe, 18, 0.4, glaciers, SMOOTH)
	veins(globe, 8, Color3.fromRGB(60, 190, 255), 0.7)
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			local low, high = 0.8 + i * 0.07, 0.87 + i * 0.07
			local a, b = math.min(low * side, high * side), math.max(low * side, high * side)
			band(globe, a, b, snow:Lerp(shine, i % 2 * 0.3), SMOOTH)
		end
	end
	local count = 7 * globe.detail
	for i = 1, count do
		crystals(globe, spread(count, i), 0.32 / math.sqrt(globe.detail), shine)
	end
	crystals(globe, Vector3.new(0.38, 0.4, 0.9).Unit, 0.4, shine)
	clouds(globe, 6, snow)
	if ring then
		local pieces = 42 * globe.detail
		hoop(globe, CFrame.Angles(0.32, 0, -0.24), 1.34, pieces, 0.02, function(i)
			local share = i / pieces
			local tint = AURORA[math.floor(share * 5.99) % #AURORA + 1]
			return tint, NEON, 0.1 + 0.07 * math.sin(share * math.pi * 14)
		end)
	end
end

---------------------------------------------------------------------------
-- Desert

-- Steps of sandstone with a glowing tip.
local function pyramid(globe: Globe, direction: Vector3, width: number, stone: Color3)
	local steps = 3 + 2 * globe.detail
	local step = width * 0.68 / steps
	local place = ground(direction, 0.98) * CFrame.Angles(0, direction.X * 3, 0)
	for i = 0, steps - 1 do
		local wide = width * (1 - i / (steps + 0.6))
		local at = place * CFrame.new(0, step * (i + 0.5), 0)
		local tint = stone:Lerp(BLACK, i % 2 * 0.18)
		add(globe, Vector3.new(wide, step, wide), at, tint, Enum.Material.Sandstone)
	end
	local peak = width * 0.17
	local tip = place * CFrame.new(0, step * steps + peak * 0.4, 0)
	add(globe, Vector3.one * peak, tip, TURQUOISE, NEON)
end

local function buildDesert(globe: Globe, color: Color3, ring: boolean)
	local dark, pale = Color3.fromRGB(176, 112, 52), Color3.fromRGB(255, 222, 150)
	core(globe, color, SAND, GOLD)
	-- Dunes run around the planet in bands.
	local tones = { dark, pale, GOLD, color:Lerp(dark, 0.5), pale:Lerp(GOLD, 0.5) }
	for i = 0, 4 do
		for _, side in { -1, 1 } do
			local low, high = (0.05 + i * 0.18) * side, (0.14 + i * 0.18) * side
			local tint = tones[(i + side) % #tones + 1]
			band(globe, math.min(low, high), math.max(low, high), tint, SAND)
		end
	end
	band(globe, 0.015, 0.035, TURQUOISE, NEON)
	patches(globe, 10, 0.3, { pale, dark, GOLD }, SAND)
	patches(globe, 3, 0.14, { TURQUOISE }, NEON) -- oases
	local count = 5 * globe.detail
	for i = 1, count do
		pyramid(globe, spread(count, i), 0.3 + i % 3 * 0.05, pale)
	end
	pyramid(globe, Vector3.new(0.3, 0.42, 0.9).Unit, 0.55, pale)
	clouds(globe, 3, Color3.fromRGB(255, 232, 190))
	if ring then
		-- Broken, single stones drift in the gaps.
		hoop(globe, CFrame.Angles(0.36, 0, 0.22), 1.4, 44, 0.1, function(i)
			local place = i % 22
			if place > 15 then
				return if place % 3 == 0 then dark else nil, SLATE, 0.05
			elseif place % 5 == 0 then
				return TURQUOISE, NEON, 0.035
			end
			return GOLD, METAL, 0.045
		end)
	end
end

---------------------------------------------------------------------------

-- The model of a planet with its middle in the origin; the best side looks to +Z.
function Globe.build(id: string, color: Color3, accent: Color3, options: Options): Model
	local model = Instance.new("Model")
	model.Name = "Globe"
	local globe: Globe = {
		model = model,
		random = Random.new(17),
		radius = options.radius,
		detail = options.detail,
		world = options.world,
	}
	if id == "magma" then
		buildMagma(globe, options.ring)
	elseif id == "electro" then
		buildElectro(globe, color, accent, options.ring)
	elseif id == "ice" then
		buildIce(globe, color, accent, options.ring)
	elseif id == "desert" then
		buildDesert(globe, color, options.ring)
	else
		core(globe, color, SLATE, accent)
		patches(globe, 16, 0.4, { accent, color:Lerp(BLACK, 0.4) }, SLATE)
		clouds(globe, 8, accent:Lerp(WHITE, 0.6))
	end
	if options.ring then
		moon(
			globe,
			Vector3.new(-1.15, 0.95, 0.2),
			0.13,
			color:Lerp(Color3.fromRGB(170, 165, 185), 0.6)
		)
	end
	return model
end

return Globe
