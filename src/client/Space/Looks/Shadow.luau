--!strict
-- How the shadow planet looks from space: black rock that has burst, violet light comes out of the
-- cracks, thorns stand on it and a huge eye looks at whoever comes close.

local GlobeKit = require(script.Parent.Parent.GlobeKit)

local SLATE = Enum.Material.Slate
local BASALT = Enum.Material.Basalt
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local BLACK = Color3.new()
local NIGHT = Color3.fromRGB(38, 28, 60)
local ROCK = Color3.fromRGB(78, 62, 116)
local MAGENTA = Color3.fromRGB(255, 84, 214)
local AMBER = Color3.fromRGB(255, 196, 60)
local PALE = Color3.fromRGB(226, 214, 250)
local MIST = Color3.fromRGB(116, 60, 190)

local add, ball, ground = GlobeKit.add, GlobeKit.ball, GlobeKit.ground
local V = Vector3.new

-- Thorn of three blocks that bends and glows at its tip.
local function thorn(globe: GlobeKit.Globe, direction: Vector3, size: number, glow: Color3)
	local place = ground(direction, 0.96) * CFrame.Angles(0, direction.X * 5, 0)
	for i = 0, 2 do
		local wide = (0.24 - i * 0.07) * size
		local long = 0.36 * size
		local at = place * CFrame.new(0, long / 2, 0)
		local tint = if i == 2 then glow else NIGHT:Lerp(ROCK, i * 0.5)
		add(globe, V(wide, long * 1.1, wide), at, tint, if i == 2 then NEON else BASALT)
		place = place * CFrame.new(0, long, 0) * CFrame.Angles(0.42, 0, 0)
	end
end

local function eye(globe: GlobeKit.Globe, direction: Vector3, size: number)
	GlobeKit.drum(globe, direction, 0.96, 1.05, 0.5 * size, NIGHT, BASALT)
	GlobeKit.drum(globe, direction, 1, 1.08, 0.4 * size, PALE, SMOOTH)
	GlobeKit.drum(globe, direction, 1, 1.1, 0.27 * size, AMBER, NEON)
	local place = ground(direction, 1.1)
	add(globe, V(0.1, 0.05, 0.46) * size, place, BLACK, SMOOTH)
	for _, side in { -1, 1 } do
		for i = -1, 1 do
			local lid = place
				* CFrame.new(i * 0.28 * size, 0.01, side * (0.4 - math.abs(i) * 0.1) * size)
				* CFrame.Angles(0, side * i * 0.45, 0)
			add(globe, V(0.34, 0.14, 0.16) * size, lid, ROCK, SLATE)
		end
	end
end

local function build(globe: GlobeKit.Globe, color: Color3, accent: Color3, ring: boolean)
	GlobeKit.core(globe, color:Lerp(NIGHT, 0.5), SLATE, accent)
	GlobeKit.patches(globe, 20, 0.42, { NIGHT, ROCK, color:Lerp(BLACK, 0.4), NIGHT }, BASALT)
	GlobeKit.patches(globe, 8, 0.12, { accent, MAGENTA }, NEON)
	GlobeKit.veins(globe, 9, accent, 0.7)
	eye(globe, V(0.28, 0.3, 0.92).Unit, 0.85)
	eye(globe, V(-0.5, 0.1, -0.9).Unit, 0.6)
	local count = 10 * globe.detail
	for i = 1, count do
		local direction = GlobeKit.spread(count, i)
		if direction:Dot(V(0.28, 0.3, 0.92).Unit) < 0.8 then
			thorn(globe, direction, 0.62, if i % 3 == 0 then MAGENTA else accent)
		end
	end
	-- Shards that have broken off drift above the ground.
	local random = globe.random
	for i = 1, 12 do
		local at = GlobeKit.spread(12, i) * random:NextNumber(1.24, 1.42)
		local turn = CFrame.Angles(i, i * 1.7, i * 0.6)
		local size = random:NextNumber(0.06, 0.13)
		add(globe, V(size * 1.5, size, size), CFrame.new(at) * turn, ROCK, BASALT)
		if i % 3 == 0 then
			ball(globe, at * 1.06, 0.035, accent, NEON)
		end
	end
	GlobeKit.clouds(globe, 6, MIST)
	if ring then
		-- Broken chain around the planet, every link stands across the last one.
		GlobeKit.hoop(globe, CFrame.Angles(0.3, 0, -0.3), 1.5, 46, 0.07, function(i)
			if i % 23 > 18 then
				return nil, SLATE, 0
			elseif i % 6 == 0 then
				return accent, NEON, 0.1
			end
			return ROCK:Lerp(NIGHT, i % 2 * 0.8), SLATE, if i % 2 == 0 then 0.13 else 0.05
		end)
	end
end

return build :: GlobeKit.Look
