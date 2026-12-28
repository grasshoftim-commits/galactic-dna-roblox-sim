--!strict
-- The planets of the game as seen from the lobby: one row in the southern sky, every next planet is
-- further away and higher. Those in Planets.LIST look like small versions of themselves, the rest
-- are dark and unknown. Parts named "Planet" are turned by clients, see SkyFx; everything that
-- looks the same from all sides (bands, rings, air) stays still.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local Planets = require(ReplicatedStorage.Shared.Planets)

local PlanetRow = {}

local COUNT = 10
-- The row passes the roofs of the labs on the right and ends above the news screen. It ends before
-- the nebula and the stars of SkyFx (1500 and 1700 studs away), which would cover the last planets.
local FIRST = Vector3.new(-430, 182, 418)
local LAST = Vector3.new(40, 808, 1118)
local BUNCHED = 1.45 -- above 1 the near planets are closer together, so the row looks even
local SMALLEST, LARGEST = 30, 31 -- radius
local RANGE = 2200 -- the labels must not show up on the real planets
local AXIS = Vector3.new(0.25, 1, 0.1).Unit -- SkyFx turns the planets around it

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local SAND = Enum.Material.Sand
local SMOOTH = Enum.Material.SmoothPlastic
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local MYSTERY = Color3.fromRGB(34, 30, 62)
local MIST = Color3.fromRGB(120, 95, 215)
local LAVA = Color3.fromRGB(255, 95, 25)
local HOT = Color3.fromRGB(255, 190, 70)
local GOLD = Color3.fromRGB(236, 182, 88)
local TURQUOISE = Color3.fromRGB(60, 235, 215)
local AURORA = {
	Color3.fromRGB(70, 255, 160),
	Color3.fromRGB(80, 235, 255),
	Color3.fromRGB(120, 150, 255),
	Color3.fromRGB(190, 110, 255),
	Color3.fromRGB(120, 150, 255),
	Color3.fromRGB(80, 235, 255),
}
-- The unknown planets only hint at a colour.
local HINTS = {
	Color3.fromRGB(150, 80, 255),
	Color3.fromRGB(60, 190, 170),
	Color3.fromRGB(230, 70, 150),
	Color3.fromRGB(80, 130, 255),
	Color3.fromRGB(120, 210, 90),
	Color3.fromRGB(240, 130, 60),
}

type Globe = { sky: Model, centre: Vector3, radius: number, random: Random }

local function turning(globe: Globe, p: Part): Part
	p.Name = "Planet"
	p:SetAttribute("Centre", globe.centre)
	return p
end

local function sphere(
	globe: Globe,
	at: Vector3,
	radius: number,
	color: Color3,
	stuff: Enum.Material
): Part
	local p = Kit.trim(globe.sky, Vector3.one * radius * 2, CFrame.new(at), color, stuff)
	p.Shape = Enum.PartType.Ball
	return p
end

local function ball(
	globe: Globe,
	at: Vector3,
	radius: number,
	color: Color3,
	stuff: Enum.Material
): Part
	return turning(globe, sphere(globe, at, radius, color, stuff))
end

-- The planet itself with a shimmer of air around it.
local function core(globe: Globe, color: Color3, stuff: Enum.Material, air: Color3)
	ball(globe, globe.centre, globe.radius, color, stuff)
	local shell = sphere(globe, globe.centre, globe.radius * 1.075, air, Enum.Material.ForceField)
	shell.Name = "Air"
	shell.Transparency = 0.45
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
	for i = 1, count do
		direction = if i % 3 == 1
			then random:NextUnitVector()
			else (direction + random:NextUnitVector() * 0.4).Unit
		local radius = globe.radius * size * random:NextNumber(0.7, 1.2)
		local out = globe.radius * random:NextNumber(1.02, 1.035) - radius
		local color = colors[(i - 1) // 3 % #colors + 1]
		ball(globe, globe.centre + direction * out, radius, color, stuff)
	end
end

-- Banks of thin clouds above the surface, longer than they are wide.
local function clouds(globe: Globe, count: number, color: Color3)
	local random = globe.random
	local direction = random:NextUnitVector()
	local along = direction:Cross(AXIS).Unit
	for i = 1, count do
		if i % 4 == 1 then
			direction = (random:NextUnitVector() * Vector3.new(1, 0.7, 1)).Unit
			along = direction:Cross(AXIS).Unit
		else
			direction = (direction + along * 0.2).Unit
		end
		local radius = globe.radius * random:NextNumber(0.13, 0.22)
		local at = globe.centre + direction * (globe.radius * 1.055 - radius)
		ball(globe, at, radius, color, SMOOTH).Transparency = 0.35
	end
end

-- Glowing zigzag lines across the surface: cracks or lightning.
local function veins(globe: Globe, count: number, color: Color3, jump: number)
	local random = globe.random
	for _ = 1, count do
		local direction = random:NextUnitVector()
		local way = direction:Cross(random:NextUnitVector()).Unit
		for step = 1, 4 do
			local aside = direction:Cross(way) * (if step % 2 == 0 then jump else -jump)
			local coming = (direction + (way + aside) * 0.24).Unit
			local reach = globe.radius * 1.012
			local from, to = globe.centre + direction * reach, globe.centre + coming * reach
			local thick = globe.radius * (0.075 - step * 0.012)
			local p = Kit.beam(globe.sky, from, to, thick, color, NEON)
			p.CanQuery = false
			p.CanTouch = false
			turning(globe, p)
			direction = coming
		end
	end
end

-- Cylinder around `direction`; all lengths are shares of the radius of the planet.
local function disc(
	globe: Globe,
	direction: Vector3,
	low: number,
	high: number,
	radius: number,
	color: Color3,
	stuff: Enum.Material
): Part
	local size = Vector3.new(high - low, radius * 2, radius * 2) * globe.radius
	local middle = globe.centre + direction * globe.radius * (low + high) / 2
	local frame = CFrame.lookAt(middle, middle + direction, Vector3.xAxis)
		* CFrame.Angles(0, math.rad(90), 0)
	local p = Kit.trim(globe.sky, size, frame, color, stuff)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function drum(
	globe: Globe,
	direction: Vector3,
	low: number,
	high: number,
	radius: number,
	color: Color3,
	stuff: Enum.Material
)
	turning(globe, disc(globe, direction, low, high, radius, color, stuff))
end

-- Stripe around the whole planet between two heights from -1 to 1.
local function band(globe: Globe, a: number, b: number, color: Color3, stuff: Enum.Material)
	local low, high = math.min(a, b), math.max(a, b)
	local nearest = if low * high < 0 then 0 else math.min(math.abs(low), math.abs(high))
	local radius = math.sqrt(1 - nearest * nearest) * 1.012
	disc(globe, AXIS, low, high, radius, color, stuff).Name = "Band"
end

-- Frame on the surface, -Z points outwards.
local function outwards(globe: Globe, direction: Vector3, height: number): CFrame
	local at = globe.centre + direction * globe.radius * height
	return CFrame.lookAt(at, at + direction, Vector3.xAxis)
end

type Paint = (index: number) -> (Color3?, Enum.Material, number)

-- Ring around the planet; `paint` gives colour, material and height of every piece, nil is a gap.
local function hoop(
	globe: Globe,
	tilt: CFrame,
	distance: number,
	count: number,
	width: number,
	paint: Paint
)
	local plane = CFrame.new(globe.centre) * tilt
	local reach = globe.radius * distance
	local length = 2 * math.pi * reach / count + 0.6
	for i = 1, count do
		local color, stuff, height = paint(i)
		if color then
			local place = plane * CFrame.Angles(0, i / count * math.pi * 2, 0)
			local size = Vector3.new(length, globe.radius * height, globe.radius * width)
			local at = place * CFrame.new(0, 0, -reach)
			Kit.trim(globe.sky, size, at, color, stuff).Name = "Ring"
		end
	end
end

-- Small moon with three craters.
local function moon(globe: Globe, offset: Vector3, size: number, color: Color3)
	local at = globe.centre + offset * globe.radius
	local radius = globe.radius * size
	sphere(globe, at, radius, color, SLATE).Name = "Moon"
	-- The craters lie on the side that the lobby sees.
	local seen = -globe.centre.Unit
	for i = 1, 3 do
		local direction = (seen + globe.random:NextUnitVector() * 0.7).Unit
		local dent = radius * (0.5 - i * 0.09)
		local place = at + direction * (radius * 1.03 - dent)
		sphere(globe, place, dent, color:Lerp(BLACK, 0.35), SLATE).Name = "Moon"
	end
end

-- Directions that are spread evenly around the axis, away from the poles.
local function spread(count: number, index: number): Vector3
	local turn = index * 2.4
	local height = -0.45 + 1.25 * (index - 0.5) / count
	local flat = math.sqrt(1 - height * height)
	return Vector3.new(math.cos(turn) * flat, height, math.sin(turn) * flat)
end

local function volcano(globe: Globe, up: Vector3, size: number, rock: Color3)
	for i = 0, 4 do
		local low = 1 + (i * 0.08 - 0.14) * size
		local color = rock:Lerp(BLACK, i % 2 * 0.25)
		drum(globe, up, low, low + 0.09 * size, (0.46 - i * 0.075) * size, color, SLATE)
	end
	drum(globe, up, 1 + 0.2 * size, 1 + 0.28 * size, 0.11 * size, HOT, NEON)
	local side = up:Cross(Vector3.zAxis).Unit
	for i = 0, 2 do
		local out = CFrame.fromAxisAngle(up, i * math.pi * 2 / 3) * side
		local from = globe.centre + (up * (1 + 0.26 * size) + out * 0.12 * size) * globe.radius
		local to = globe.centre + (up * (1 - 0.07 * size) + out * 0.47 * size) * globe.radius
		local stream = Kit.beam(globe.sky, from, to, globe.radius * 0.08 * size, LAVA, NEON)
		stream.CanQuery = false
		stream.CanTouch = false
		turning(globe, stream)
	end
end

local function buildMagma(globe: Globe)
	local rock = Color3.fromRGB(72, 50, 52)
	core(globe, rock, SLATE, LAVA)
	patches(globe, 15, 0.4, { rock:Lerp(BLACK, 0.45), rock:Lerp(WHITE, 0.14) }, SLATE)
	patches(globe, 12, 0.24, { LAVA, HOT, LAVA }, NEON)
	veins(globe, 11, LAVA, 0.5)
	-- The big volcano stands close to the axis, so that it never turns out of sight.
	volcano(globe, Vector3.new(0.6, 1, -0.45).Unit, 1, rock)
	volcano(globe, Vector3.new(-1, 0.25, -0.5).Unit, 0.6, rock)
	volcano(globe, Vector3.new(0.4, -0.3, 1).Unit, 0.6, rock)
	clouds(globe, 8, Color3.fromRGB(96, 60, 58))
	-- Broken rocks, some still glow.
	local random = globe.random
	hoop(globe, CFrame.Angles(math.rad(-14), 0, math.rad(18)), 1.33, 40, 0.07, function(i)
		if random:NextNumber() < 0.3 then
			return nil, SLATE, 0
		elseif i % 5 == 0 then
			return LAVA, NEON, 0.04
		end
		return rock:Lerp(BLACK, random:NextNumber(0, 0.4)), SLATE, random:NextNumber(0.03, 0.09)
	end)
	moon(globe, Vector3.new(1.05, 0.95, -0.4), 0.13, Color3.fromRGB(120, 84, 78))
end

local function buildElectro(globe: Globe, color: Color3, spark: Color3)
	core(globe, color, SLATE, spark)
	patches(globe, 15, 0.4, { color:Lerp(BLACK, 0.4), color:Lerp(Kit.VIOLET, 0.45) }, SLATE)
	patches(globe, 6, 0.2, { spark, Kit.VIOLET }, NEON)
	veins(globe, 11, spark, 0.9)
	clouds(globe, 12, Color3.fromRGB(150, 165, 235))
	-- Tesla coils.
	for i = 1, 5 do
		local turn = i / 5 * math.pi * 2
		local direction = Vector3.new(math.cos(turn), 0.75, math.sin(turn)).Unit
		drum(globe, direction, 0.95, 1.24, 0.05, Color3.fromRGB(190, 110, 60), METAL)
		drum(globe, direction, 1.12, 1.16, 0.12, spark, NEON)
		local tip = globe.centre + direction * globe.radius * 1.27
		ball(globe, tip, globe.radius * 0.09, spark, NEON)
	end
	-- Two rings, the inner one of light and metal.
	local tilt = CFrame.Angles(math.rad(20), 0, math.rad(-16))
	hoop(globe, tilt, 1.38, 40, 0.08, function(i)
		if i % 4 == 0 then
			return Kit.METAL, METAL, 0.05
		end
		return spark, NEON, 0.025
	end)
	hoop(globe, tilt, 1.24, 30, 0.04, function(i)
		return if i % 3 == 0 then nil else Kit.VIOLET, NEON, 0.02
	end)
	moon(globe, Vector3.new(-0.95, 1.05, -0.4), 0.11, Color3.fromRGB(130, 130, 190))
end

local function buildIce(globe: Globe, color: Color3, shine: Color3)
	local snow = Color3.fromRGB(238, 248, 255)
	core(globe, color, Enum.Material.Ice, shine)
	patches(globe, 18, 0.4, { snow, color:Lerp(snow, 0.55), Color3.fromRGB(70, 140, 215) }, SMOOTH)
	patches(globe, 6, 0.2, { shine }, NEON)
	veins(globe, 8, Color3.fromRGB(60, 190, 255), 0.7)
	-- White caps on both poles.
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			local low, high = 0.8 + i * 0.07, 0.87 + i * 0.07
			band(globe, low * side, high * side, snow:Lerp(shine, i % 2 * 0.3), SMOOTH)
		end
	end
	-- Groups of crystals: a long one between two that lean outwards.
	for i = 1, 8 do
		local place = outwards(globe, spread(8, i), 0.96)
		for lean = -1, 1 do
			local long = globe.radius * (if lean == 0 then 0.34 else 0.22)
			local thick = globe.radius * (if lean == 0 then 0.09 else 0.065)
			local frame = place
				* CFrame.Angles(0, lean * 0.5, i)
				* CFrame.new(0, 0, -long / 2)
				* CFrame.Angles(0, 0, math.rad(45))
			local tint = if lean == 0 then shine else snow
			local stuff = if lean == 0 then NEON else Enum.Material.Ice
			turning(globe, Kit.trim(globe.sky, Vector3.new(thick, thick, long), frame, tint, stuff))
			local tip = frame * CFrame.new(0, 0, -long * 0.62)
			local point = Vector3.new(thick * 0.55, thick * 0.55, long * 0.3)
			turning(globe, Kit.trim(globe.sky, point, tip, snow, stuff))
		end
	end
	clouds(globe, 8, snow)
	-- Curtain of northern lights.
	hoop(globe, CFrame.Angles(math.rad(-18), 0, math.rad(-14)), 1.3, 42, 0.02, function(i)
		return AURORA[(i - 1) // 7 % #AURORA + 1], NEON, 0.09 + 0.07 * math.sin(i * 0.9)
	end)
	moon(globe, Vector3.new(1, 0.95, -0.5), 0.12, Color3.fromRGB(175, 205, 230))
end

-- Steps of sandstone with a glowing tip.
local function pyramid(globe: Globe, direction: Vector3, width: number, stone: Color3)
	local steps = 4
	local step = globe.radius * width * 0.17
	local place = outwards(globe, direction, 0.985) * CFrame.Angles(0, 0, direction.X * 3)
	for i = 0, steps - 1 do
		local wide = globe.radius * width * (1 - i / (steps + 0.6))
		local size = Vector3.new(wide, wide, step)
		local at = place * CFrame.new(0, 0, -step * (i + 0.5))
		local tint = stone:Lerp(BLACK, i % 2 * 0.18)
		turning(globe, Kit.trim(globe.sky, size, at, tint, Enum.Material.Sandstone))
	end
	local tip = place * CFrame.new(0, 0, -step * (steps + 0.4))
	local size = Vector3.new(step, step, step * 0.9)
	turning(globe, Kit.trim(globe.sky, size, tip, TURQUOISE, NEON))
end

local function buildDesert(globe: Globe, color: Color3)
	local dark, pale = Color3.fromRGB(176, 112, 52), Color3.fromRGB(255, 222, 150)
	core(globe, color, SAND, GOLD)
	-- Dunes run around the planet in bands.
	local tones = { dark, pale, GOLD, color:Lerp(dark, 0.5), pale:Lerp(GOLD, 0.5) }
	for i = 0, 9 do
		local low = -0.86 + i * 0.175
		band(globe, low, low + 0.085, tones[i % #tones + 1], SAND)
	end
	band(globe, 0.06, 0.085, TURQUOISE, NEON)
	patches(globe, 12, 0.3, { pale, dark, GOLD }, SAND)
	patches(globe, 3, 0.15, { TURQUOISE }, NEON) -- oases
	pyramid(globe, Vector3.new(0.45, 1, -0.5).Unit, 0.5, pale)
	for i = 1, 7 do
		pyramid(globe, spread(7, i), 0.26 + i % 3 * 0.06, pale)
	end
	clouds(globe, 4, Color3.fromRGB(255, 232, 190))
	-- The ring is broken, single stones drift in the gaps.
	hoop(globe, CFrame.Angles(math.rad(22), 0, math.rad(12)), 1.36, 44, 0.1, function(i)
		local place = i % 22
		if place > 15 then
			return if place % 3 == 0 then dark else nil, SLATE, 0.05
		elseif place % 5 == 0 then
			return TURQUOISE, NEON, 0.035
		end
		return GOLD, METAL, 0.045
	end)
	moon(globe, Vector3.new(-1, 0.95, -0.4), 0.12, Color3.fromRGB(205, 160, 110))
end

-- Dark, only a faint light comes through the cracks. No two of them look the same.
local function buildUnknown(globe: Globe, index: number): Color3
	local hint = HINTS[(index - 1) % #HINTS + 1]
	local faint = MYSTERY:Lerp(hint, 0.55)
	core(globe, MYSTERY, SLATE, hint)
	local shades = { MYSTERY:Lerp(BLACK, 0.5), MYSTERY:Lerp(hint, 0.16) }
	patches(globe, 9, 0.42, shades, SLATE)
	veins(globe, 4, faint, if index % 2 == 0 then 0.8 else 0.4)
	if index % 3 == 0 then
		for i = 0, 3 do
			local low = -0.5 + i * 0.3
			band(globe, low, low + 0.1, MYSTERY:Lerp(hint, 0.1 + i % 2 * 0.12), SLATE)
		end
	elseif index % 3 == 1 then
		local tilt = CFrame.Angles(math.rad(16), 0, math.rad(if index % 2 == 0 then 20 else -20))
		hoop(globe, tilt, 1.3, 30, 0.06, function(i)
			return if i % 5 == 0 then nil else faint, NEON, 0.02
		end)
	else
		moon(globe, Vector3.new(-0.95, 0.9, -0.3), 0.13, MYSTERY:Lerp(hint, 0.3))
	end
	return hint
end

local function billboard(anchor: BasePart, size: UDim2, offset: Vector3): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Size = size
	gui.StudsOffset = offset
	gui.LightInfluence = 0
	gui.MaxDistance = RANGE
	gui.Parent = anchor
	return gui
end

local function write(gui: BillboardGui, words: string, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeColor3 = Color3.fromRGB(10, 8, 26)
	label.TextStrokeTransparency = 0.2
	label.Text = words
	label.Parent = gui
	return label
end

-- Glow behind the planet, name beside it and for unknown planets the question mark.
local function buildSigns(globe: Globe, name: string?, color: Color3)
	local radius = globe.radius
	local anchor = Kit.trim(globe.sky, Vector3.one, CFrame.new(globe.centre), color)
	anchor.Name = "Label"
	anchor.Transparency = 1

	-- Circles on top of each other: the glow gets weaker towards the outside.
	local widest = 1.5
	local width = radius * 2 * widest
	local glow = billboard(anchor, UDim2.fromScale(width, width), Vector3.zero)
	for _, layer in { { 1.5, 0.93 }, { 1.36, 0.9 }, { 1.24, 0.85 }, { 1.15, 0.76 }, { 1.08, 0.6 } } do
		local halo = Instance.new("Frame")
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.fromScale(0.5, 0.5)
		halo.Size = UDim2.fromScale(layer[1] / widest, layer[1] / widest)
		halo.BorderSizePixel = 0
		halo.BackgroundColor3 = color
		halo.BackgroundTransparency = if name then layer[2] else 1 - (1 - layer[2]) * 0.6
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = halo
		halo.Parent = glow
	end

	-- The row climbs to the left, so there is always room at the upper right. A few pixels on top of
	-- the size in studs keep the names readable on phones.
	local distance = globe.centre.Magnitude
	local size = UDim2.new(distance * 0.15, 60, distance * 0.0185, 7)
	local plate = billboard(anchor, size, Vector3.new(radius * 0.6, radius * 1.1, radius * 1.4))
	plate.SizeOffset = Vector2.new(0.5, 0.5)
	write(plate, name or "???", color:Lerp(WHITE, 0.45)).TextXAlignment = Enum.TextXAlignment.Left
	if not name then
		local mark = UDim2.fromScale(radius * 1.3, radius * 1.3)
		local sign = billboard(anchor, mark, Vector3.new(0, 0, radius * 1.4))
		write(sign, "?", color:Lerp(MIST, 0.4):Lerp(WHITE, 0.15))
	end
end

function PlanetRow.build(sky: Model)
	for index = 1, COUNT do
		local share = (index - 1) / (COUNT - 1)
		local centre = FIRST:Lerp(LAST, share / (share + (1 - share) * BUNCHED))
		local globe: Globe = {
			sky = sky,
			centre = centre,
			radius = SMALLEST + (LARGEST - SMALLEST) * share,
			random = Random.new(index * 31),
		}
		local planet = Planets.LIST[index]
		if not planet then
			buildSigns(globe, nil, buildUnknown(globe, index))
			continue
		end
		if planet.id == "magma" then
			buildMagma(globe)
		elseif planet.id == "electro" then
			buildElectro(globe, planet.color, planet.accent)
		elseif planet.id == "ice" then
			buildIce(globe, planet.color, planet.accent)
		elseif planet.id == "desert" then
			buildDesert(globe, planet.color)
		else
			core(globe, planet.color, SLATE, planet.accent)
			patches(globe, 15, 0.4, { planet.accent, planet.color:Lerp(BLACK, 0.35) }, SLATE)
			clouds(globe, 8, planet.accent:Lerp(WHITE, 0.6))
		end
		buildSigns(globe, planet.name, planet.accent)
	end
end

return PlanetRow
