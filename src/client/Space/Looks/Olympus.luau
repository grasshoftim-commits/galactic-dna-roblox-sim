--!strict
-- How the planet of the gods looks from space: a ball of golden clouds, marble temples stand on it, a
-- white mountain rises above them and a halo with rays goes around it all.

local GlobeKit = require(script.Parent.Parent.GlobeKit)

local MARBLE = Enum.Material.Marble
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local WHITE = Color3.new(1, 1, 1)
local STONE = Color3.fromRGB(250, 246, 236)
local SHADE = Color3.fromRGB(206, 212, 240)
local GOLD = Color3.fromRGB(244, 178, 44)
local SKY = Color3.fromRGB(116, 190, 255)
local BOLT = Color3.fromRGB(255, 236, 110)

local add, ball, ground = GlobeKit.add, GlobeKit.ball, GlobeKit.ground
local V = Vector3.new

local function temple(globe: GlobeKit.Globe, place: CFrame, size: number)
	add(globe, V(1, 0.12, 0.7) * size, place * CFrame.new(0, 0.06 * size, 0), STONE, MARBLE)
	for _, x in { -0.4, -0.13, 0.13, 0.4 } do
		for _, z in { -0.24, 0.24 } do
			local at = place * CFrame.new(x * size, 0.34 * size, z * size)
			add(globe, V(0.1, 0.46, 0.1) * size, at, STONE, MARBLE)
		end
	end
	add(globe, V(1, 0.1, 0.7) * size, place * CFrame.new(0, 0.6 * size, 0), GOLD, SMOOTH)
	for _, side in { -1, 1 } do
		local roof = place
			* CFrame.new(side * 0.26 * size, 0.76 * size, 0)
			* CFrame.Angles(0, 0, side * -0.46)
		add(globe, V(0.6, 0.09, 0.76) * size, roof, SKY, SMOOTH)
	end
end

local function column(globe: GlobeKit.Globe, direction: Vector3, size: number)
	GlobeKit.drum(globe, direction, 0.98, 1 + 0.42 * size, 0.09 * size, STONE, MARBLE)
	GlobeKit.drum(globe, direction, 1 + 0.42 * size, 1 + 0.5 * size, 0.15 * size, GOLD, SMOOTH)
end

local function build(globe: GlobeKit.Globe, color: Color3, accent: Color3, ring: boolean)
	GlobeKit.core(globe, color:Lerp(WHITE, 0.4), SMOOTH, accent)
	GlobeKit.patches(globe, 20, 0.42, { STONE, SHADE, color, STONE }, SMOOTH)
	GlobeKit.patches(globe, 7, 0.12, { GOLD, SKY }, NEON)
	-- Clouds that stick out of the ground.
	local random = globe.random
	local puffs = 16 * globe.detail
	for i = 1, puffs do
		local at = GlobeKit.spread(puffs, i) * random:NextNumber(0.98, 1.04)
		ball(globe, at, random:NextNumber(0.13, 0.22), STONE:Lerp(SHADE, i % 3 * 0.4), SMOOTH)
	end
	-- Mount Olympus with the temple, lightning strikes next to it.
	local peak = V(0.25, 0.85, 0.5).Unit
	for i = 0, 4 do
		local tint = STONE:Lerp(SHADE, i % 2 * 0.7)
		GlobeKit.drum(globe, peak, 0.9 + i * 0.1, 1.02 + i * 0.1, 0.46 - i * 0.07, tint, MARBLE)
	end
	temple(globe, ground(peak, 1.41), 0.42)
	local start = ground(peak, 1.75) * CFrame.new(0.5, 0, 0)
	local points = { V(0, 0, 0), V(0.12, -0.24, 0), V(-0.06, -0.26, 0), V(0.1, -0.62, 0) }
	for i = 2, #points do
		GlobeKit.bar(globe, start * points[i - 1], start * points[i], 0.06, BOLT)
	end
	temple(globe, ground(V(-0.75, 0.2, 0.62).Unit, 1), 0.38)
	temple(globe, ground(V(0.7, -0.25, 0.66).Unit, 1), 0.34)
	temple(globe, ground(V(0.1, 0.1, -1).Unit, 1), 0.4)
	local count = 7 * globe.detail
	for i = 1, count do
		column(globe, GlobeKit.spread(count, i), 0.6)
	end
	GlobeKit.clouds(globe, 8, WHITE)
	if ring then
		-- Laurel wreath of gold.
		GlobeKit.hoop(globe, CFrame.Angles(0.36, 0, 0.24), 1.46, 48, 0.08, function(i)
			if i % 8 == 0 then
				return accent, NEON, 0.12
			end
			return GOLD:Lerp(WHITE, i % 2 * 0.35), SMOOTH, if i % 2 == 0 then 0.12 else 0.05
		end)
	end
end

return build :: GlobeKit.Look
