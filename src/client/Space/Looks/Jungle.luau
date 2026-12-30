--!strict
-- How the jungle planet looks from space: green all over, giant trees stand out of it, a river glows.

local GlobeKit = require(script.Parent.Parent.GlobeKit)

local GRASS = Enum.Material.Grass
local SLATE = Enum.Material.Slate
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local WOOD = Color3.fromRGB(112, 72, 44)
local STONE = Color3.fromRGB(150, 152, 130)
local WATER = Color3.fromRGB(60, 225, 255)
local BLOSSOM = Color3.fromRGB(255, 95, 185)

local add, ground = GlobeKit.add, GlobeKit.ground

-- Trunk with three flat crowns.
local function tree(globe: GlobeKit.Globe, direction: Vector3, size: number, leaf: Color3)
	local place = ground(direction, 0.97) * CFrame.Angles(0, direction.X * 5, 0)
	local trunk = Vector3.new(0.13, 0.7, 0.13) * size
	add(globe, trunk, place * CFrame.new(0, 0.35 * size, 0), WOOD, SMOOTH)
	for i = 0, 2 do
		local wide = (0.72 - i * 0.2) * size
		local at = place * CFrame.new(0, (0.6 + i * 0.17) * size, 0) * CFrame.Angles(0, i * 0.7, 0)
		add(globe, Vector3.new(wide, 0.18 * size, wide), at, leaf:Lerp(WHITE, i * 0.13), GRASS)
	end
end

local function temple(globe: GlobeKit.Globe, direction: Vector3, size: number, shine: Color3)
	local place = ground(direction, 0.96)
	for i = 0, 4 do
		local wide = (1 - i * 0.18) * size
		local at = place * CFrame.new(0, (i + 0.5) * 0.15 * size, 0)
		add(globe, Vector3.new(wide, 0.15 * size, wide), at, STONE:Lerp(BLACK, i % 2 * 0.22), SLATE)
	end
	local top = place * CFrame.new(0, 0.84 * size, 0)
	add(globe, Vector3.one * 0.2 * size, top, shine, NEON)
	local fall = place * CFrame.new(0, 0.36 * size, 0.34 * size) * CFrame.Angles(-0.72, 0, 0)
	add(globe, Vector3.new(0.16, 0.95, 0.1) * size, fall, WATER, NEON)
end

local function build(globe: GlobeKit.Globe, color: Color3, accent: Color3, ring: boolean)
	GlobeKit.core(globe, color, GRASS, accent)
	local tones = { color:Lerp(BLACK, 0.4), color:Lerp(accent, 0.35), Color3.fromRGB(28, 112, 84) }
	GlobeKit.patches(globe, 18, 0.38, tones, GRASS)
	GlobeKit.veins(globe, 6, WATER, 0.6)
	GlobeKit.patches(globe, 6, 0.1, { BLOSSOM, accent }, NEON)
	local count = 11 * globe.detail
	for i = 1, count do
		local leaf = if i % 3 == 0 then color:Lerp(accent, 0.45) else color:Lerp(WHITE, 0.08)
		tree(globe, GlobeKit.spread(count, i), (0.34 + i % 3 * 0.05) / globe.detail ^ 0.4, leaf)
	end
	temple(globe, Vector3.new(0.32, 0.42, 0.9).Unit, 0.48, accent)
	GlobeKit.clouds(globe, 6, Color3.fromRGB(230, 255, 235))
	if ring then
		-- A liana with leaves and blossoms winds around the planet.
		GlobeKit.hoop(globe, CFrame.Angles(0.34, 0, 0.26), 1.38, 48, 0.07, function(i)
			if i % 8 == 0 then
				return BLOSSOM, NEON, 0.13
			elseif i % 4 == 2 then
				return accent, NEON, 0.05
			end
			return color:Lerp(BLACK, i % 2 * 0.3), GRASS, if i % 2 == 0 then 0.12 else 0.05
		end)
	end
end

return build :: GlobeKit.Look
