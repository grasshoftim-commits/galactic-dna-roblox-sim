--!strict
-- The planets of the game as seen from the lobby: one row in the southern sky, every next planet is
-- further away and higher. Those in Planets.LIST look like small versions of themselves, the rest
-- are dark and unknown. Parts named "Planet" are turned by clients, see SkyFx.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local Planets = require(ReplicatedStorage.Shared.Planets)

local PlanetRow = {}

local COUNT = 10
-- The row passes the roofs of the labs on the right and ends above the news screen. It ends before
-- the nebula and the stars of SkyFx (1500 and 1700 studs away), which would cover the last planets.
local FIRST = Vector3.new(-269, 114, 261)
local LAST = Vector3.new(40, 808, 1118)
local BUNCHED = 2.1 -- above 1 the near planets are closer together, so the row looks even
local SMALLEST, LARGEST = 23, 32 -- radius
local RANGE = 2200 -- the labels must not show up on the real planets

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local SLATE = Enum.Material.Slate
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local MYSTERY = Color3.fromRGB(30, 27, 54)
local MIST = Color3.fromRGB(120, 95, 215)
local LAVA = Color3.fromRGB(255, 95, 25)
local HOT = Color3.fromRGB(255, 190, 70)

type Globe = { sky: Model, centre: Vector3, radius: number, random: Random }

local function turning(globe: Globe, p: Part): Part
	p.Name = "Planet"
	p:SetAttribute("Centre", globe.centre)
	return p
end

local function ball(globe: Globe, at: Vector3, radius: number, color: Color3, stuff: Enum.Material)
	local p = Kit.trim(globe.sky, Vector3.one * radius * 2, CFrame.new(at), color, stuff)
	p.Shape = Enum.PartType.Ball
	turning(globe, p)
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

-- Cylinder that stands on the surface; `low` and `high` are shares of the radius of the planet.
local function drum(
	globe: Globe,
	direction: Vector3,
	low: number,
	high: number,
	radius: number,
	color: Color3,
	stuff: Enum.Material
)
	local size = Vector3.new(high - low, radius * 2, radius * 2) * globe.radius
	local middle = globe.centre + direction * globe.radius * (low + high) / 2
	local frame = CFrame.lookAt(middle, middle + direction, Vector3.xAxis)
		* CFrame.Angles(0, math.rad(90), 0)
	local p = Kit.trim(globe.sky, size, frame, color, stuff)
	p.Shape = Enum.PartType.Cylinder
	turning(globe, p)
end

local function buildMagma(globe: Globe)
	local rock = Color3.fromRGB(72, 50, 52)
	ball(globe, globe.centre, globe.radius, rock, SLATE)
	patches(globe, 12, 0.4, { rock:Lerp(BLACK, 0.4), rock:Lerp(WHITE, 0.14) }, SLATE)
	patches(globe, 12, 0.24, { LAVA, HOT, LAVA }, NEON)
	veins(globe, 9, LAVA, 0.5)
	-- Volcano close to the axis, so that it never turns out of sight.
	local up = Vector3.new(0.6, 1, -0.45).Unit
	for i = 0, 4 do
		local low = 0.86 + i * 0.08
		drum(globe, up, low, low + 0.09, 0.46 - i * 0.075, rock:Lerp(BLACK, i % 2 * 0.25), SLATE)
	end
	drum(globe, up, 1.2, 1.28, 0.11, HOT, NEON)
	local side = up:Cross(Vector3.zAxis).Unit
	for i = 0, 2 do
		local out = CFrame.fromAxisAngle(up, i * math.pi * 2 / 3) * side
		local from = globe.centre + (up * 1.26 + out * 0.12) * globe.radius
		local to = globe.centre + (up * 0.93 + out * 0.47) * globe.radius
		local stream = Kit.beam(globe.sky, from, to, globe.radius * 0.08, LAVA, NEON)
		stream.CanQuery = false
		stream.CanTouch = false
		turning(globe, stream)
	end
end

local function buildElectro(globe: Globe, color: Color3, spark: Color3)
	ball(globe, globe.centre, globe.radius, color, SLATE)
	patches(globe, 12, 0.4, { color:Lerp(BLACK, 0.4), color:Lerp(WHITE, 0.2) }, SLATE)
	patches(globe, 6, 0.2, { spark, Kit.VIOLET }, NEON)
	veins(globe, 9, spark, 0.9)
	-- Tesla coils.
	for i = 1, 5 do
		local turn = i / 5 * math.pi * 2
		local direction = Vector3.new(math.cos(turn), 0.75, math.sin(turn)).Unit
		drum(globe, direction, 0.95, 1.24, 0.05, Color3.fromRGB(190, 110, 60), METAL)
		drum(globe, direction, 1.12, 1.16, 0.12, spark, NEON)
		local tip = globe.centre + direction * globe.radius * 1.27
		ball(globe, tip, globe.radius * 0.09, spark, NEON)
	end
	-- Ring; it looks the same from everywhere, so it does not have to turn.
	local plane = CFrame.new(globe.centre) * CFrame.Angles(math.rad(20), 0, math.rad(-16))
	local count, distance = 40, globe.radius * 1.42
	local length = 2 * math.pi * distance / count + 0.6
	for i = 1, count do
		local place = plane * CFrame.Angles(0, i / count * math.pi * 2, 0)
		local lit = i % 4 ~= 0
		local size = Vector3.new(length, 0.7, globe.radius * (if lit then 0.08 else 0.14))
		local p = Kit.trim(
			globe.sky,
			size,
			place * CFrame.new(0, 0, -distance),
			if lit then spark else Kit.METAL,
			if lit then NEON else METAL
		)
		p.Name = "Ring"
	end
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

	for _, layer in { { 1.22, 0.82 }, { 1.09, 0.55 } } do
		local width = radius * 2 * layer[1]
		local halo = Instance.new("Frame")
		halo.Size = UDim2.fromScale(1, 1)
		halo.BorderSizePixel = 0
		halo.BackgroundColor3 = color
		halo.BackgroundTransparency = layer[2]
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = halo
		halo.Parent = billboard(anchor, UDim2.fromScale(width, width), Vector3.zero)
	end

	-- The row climbs to the left, so there is always room at the upper right. A few pixels on top of
	-- the size in studs keep the names readable on phones.
	local distance = globe.centre.Magnitude
	local size = UDim2.new(distance * 0.17, 60, distance * 0.021, 7)
	local plate = billboard(anchor, size, Vector3.new(radius * 0.6, radius * 1.05, radius))
	plate.SizeOffset = Vector2.new(0.5, 0.5)
	write(plate, name or "???", color:Lerp(WHITE, 0.45)).TextXAlignment = Enum.TextXAlignment.Left
	if not name then
		local mark = UDim2.fromScale(radius * 1.4, radius * 1.4)
		write(billboard(anchor, mark, Vector3.new(0, 0, radius * 1.15)), "?", MIST)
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
			ball(globe, centre, globe.radius, MYSTERY, SLATE)
			patches(globe, 6, 0.42, { MYSTERY:Lerp(BLACK, 0.45), MYSTERY:Lerp(MIST, 0.12) }, SLATE)
			buildSigns(globe, nil, MIST)
			continue
		end
		if planet.id == "magma" then
			buildMagma(globe)
		elseif planet.id == "electro" then
			buildElectro(globe, planet.color, planet.accent)
		else
			ball(globe, centre, globe.radius, planet.color, SLATE)
			patches(globe, 15, 0.4, { planet.accent, planet.color:Lerp(BLACK, 0.35) }, SLATE)
		end
		buildSigns(globe, planet.name, planet.accent)
	end
end

return PlanetRow
