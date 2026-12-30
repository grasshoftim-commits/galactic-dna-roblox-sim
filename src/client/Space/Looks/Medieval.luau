--!strict
-- How the medieval planet looks from space: green land with forests and rivers, castles with
-- coloured roofs stand on it, and its ring is a wall with battlements.

local GlobeKit = require(script.Parent.Parent.GlobeKit)

local GRASS = Enum.Material.Grass
local SLATE = Enum.Material.Slate
local COBBLE = Enum.Material.Cobblestone
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local rgb = Color3.fromRGB
local MEADOW, FOREST = rgb(104, 164, 72), rgb(48, 104, 58)
local FIELD = rgb(222, 180, 84)
local STONE = rgb(172, 170, 178)
local RED, BLUE = rgb(208, 48, 54), rgb(52, 92, 210)
local WARM = rgb(255, 190, 80)

local V = Vector3.new
local add, ground = GlobeKit.add, GlobeKit.ground

-- Round tower with a pointed roof made of drums.
local function tower(
	globe: GlobeKit.Globe,
	place: CFrame,
	radius: number,
	height: number,
	roof: Color3
)
	local up = CFrame.Angles(0, 0, math.rad(90))
	local cylinder = Enum.PartType.Cylinder
	local function drum(low: number, high: number, wide: number, color: Color3)
		local at = place * CFrame.new(0, (low + high) / 2, 0) * up
		add(globe, V(high - low, wide * 2, wide * 2), at, color, COBBLE, cylinder)
	end
	drum(-0.1, height, radius, STONE)
	drum(height, height + radius * 0.4, radius * 1.25, STONE:Lerp(WHITE, 0.3))
	for i = 0, 3 do
		local low = height + radius * (0.4 + i * 0.62)
		drum(low, low + radius * 0.64, radius * (1.15 - i * 0.3), roof:Lerp(BLACK, i % 2 * 0.12))
	end
	local window = place * CFrame.new(0, height * 0.6, radius * 0.95)
	add(globe, V(radius * 0.5, radius * 0.9, radius * 0.2), window, WARM, NEON)
end

local function castle(globe: GlobeKit.Globe, direction: Vector3, size: number, roof: Color3)
	local place = ground(direction, 0.97)
	GlobeKit.drum(globe, direction, 0.9, 1.05, 0.5 * size, rgb(120, 116, 124), SLATE)
	for i = 0, 3 do
		local corner = place * CFrame.Angles(0, i * math.pi / 2, 0)
		local foot = corner * CFrame.new(0.27 * size, 0, 0.27 * size) * corner.Rotation:Inverse()
		tower(globe, foot * corner.Rotation, 0.085 * size, 0.36 * size, roof)
		local wall = corner * CFrame.new(0, 0.14 * size, 0.27 * size)
		add(globe, V(0.5, 0.3, 0.07) * size, wall, STONE, COBBLE)
		for k = -1, 1 do
			local tooth = wall * CFrame.new(k * 0.13 * size, 0.18 * size, 0)
			add(globe, V(0.07, 0.07, 0.07) * size, tooth, STONE:Lerp(WHITE, 0.3), COBBLE)
		end
	end
	tower(globe, place, 0.15 * size, 0.58 * size, if roof == RED then BLUE else RED)
end

local function grove(globe: GlobeKit.Globe, direction: Vector3)
	local random = globe.random
	for _ = 1, 4 do
		local at = (direction + random:NextUnitVector() * 0.17).Unit
		local size = random:NextNumber(0.75, 1.15)
		for i = 0, 2 do
			local low = 1 + i * 0.05 * size
			local tint = FOREST:Lerp(MEADOW, i * 0.2)
			GlobeKit.drum(
				globe,
				at,
				low,
				low + 0.055 * size,
				(0.075 - i * 0.021) * size,
				tint,
				GRASS
			)
		end
	end
end

local function build(globe: GlobeKit.Globe, color: Color3, accent: Color3, ring: boolean)
	GlobeKit.core(globe, color:Lerp(MEADOW, 0.7), GRASS, accent)
	GlobeKit.patches(globe, 18, 0.38, { FOREST, FIELD, rgb(130, 126, 130), FOREST }, SLATE)
	GlobeKit.veins(globe, 4, rgb(70, 160, 255), 0.5)
	castle(globe, V(0.12, 0.62, 0.78).Unit, 0.95, RED)
	castle(globe, V(-0.95, 0.15, 0.3).Unit, 0.6, BLUE)
	castle(globe, V(0.75, -0.35, 0.55).Unit, 0.5, BLUE)
	castle(globe, V(0.3, 0.2, -1).Unit, 0.8, RED)
	local count = 6 * globe.detail
	for i = 1, count do
		grove(globe, GlobeKit.spread(count, i))
	end
	GlobeKit.clouds(globe, 6, WHITE)
	if ring then
		local tilt = CFrame.Angles(0.3, 0, -0.22)
		GlobeKit.hoop(globe, tilt, 1.45, 48, 0.1, function(i)
			if i % 8 == 0 then
				return if i % 16 == 0 then RED else BLUE, SMOOTH, 0.26
			end
			return STONE:Lerp(BLACK, i % 2 * 0.12), COBBLE, if i % 2 == 0 then 0.17 else 0.1
		end)
		GlobeKit.hoop(globe, tilt, 1.52, 48, 0.03, function(i)
			if i % 8 == 4 then
				return accent, NEON, 0.06
			end
			return nil, SMOOTH, 0
		end)
	end
end

return build :: GlobeKit.Look
