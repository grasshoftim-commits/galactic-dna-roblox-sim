--!strict
-- How the horror planet looks from space: dark blue-green ground with a sick green light in its
-- cracks, giant carved pumpkins, a crooked mansion on top, dead trees and tombstones, and a ring of
-- pumpkins and bats.

local GlobeKit = require(script.Parent.Parent.GlobeKit)

local GRASS = Enum.Material.Grass
local SLATE = Enum.Material.Slate
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local rgb = Color3.fromRGB
local GROUND, MOSS = rgb(40, 92, 86), rgb(78, 132, 84)
local NIGHT = rgb(26, 36, 48)
local PLANK, ROOF = rgb(80, 110, 114), rgb(42, 50, 70)
local STONE = rgb(130, 152, 146)
local BARK = rgb(74, 62, 60)
local PUMPKIN, PUMPKIN_DARK = rgb(255, 124, 26), rgb(216, 86, 16)
local GLOW = rgb(150, 255, 70)
local WINDOW = rgb(255, 196, 70)
local MIST = rgb(160, 214, 184)
local FACE = Vector3.new(0.3, 0.16, 0.94).Unit -- of the largest pumpkin

local V = Vector3.new
local add, ground = GlobeKit.add, GlobeKit.ground

-- The face looks away from the pole, towards whoever comes close; the small ones have none.
local function pumpkin(globe: GlobeKit.Globe, direction: Vector3, size: number, grin: boolean)
	local place = ground(direction, 1) * CFrame.new(0, 0.2 * size, 0) * CFrame.Angles(0, math.pi, 0)
	for i = 0, 3 do
		local turn = place * CFrame.Angles(0, i * math.pi / 4, 0)
		local tint = if i % 2 == 0 then PUMPKIN else PUMPKIN_DARK
		add(globe, V(0.4, 0.66 + i * 0.01, 0.98) * size, turn, tint, SMOOTH)
	end
	local stem = place * CFrame.new(0, 0.42 * size, 0) * CFrame.Angles(0.2, 0, 0.3)
	add(globe, V(0.13, 0.26, 0.13) * size, stem, MOSS, SMOOTH)
	if grin then
		for _, side in { -1, 1 } do
			local eye = place
				* CFrame.new(side * 0.13 * size, 0.12 * size, 0.5 * size)
				* CFrame.Angles(0, 0, side * 0.45)
			add(globe, V(0.17, 0.1, 0.05) * size, eye, WINDOW, NEON)
		end
		for i = -1, 1 do
			local tooth = place * CFrame.new(i * 0.13 * size, -0.1 * size, 0.5 * size)
			add(globe, V(0.12, if i == 0 then 0.07 else 0.13, 0.05) * size, tooth, WINDOW, NEON)
		end
	end
end

-- Face carved into the ground itself, seen from space like the eye of a storm.
local function carving(globe: GlobeKit.Globe, direction: Vector3, size: number)
	GlobeKit.drum(globe, direction, 0.94, 1.05, 0.6 * size, PUMPKIN_DARK, SMOOTH)
	GlobeKit.drum(globe, direction, 0.94, 1.075, 0.52 * size, PUMPKIN, SMOOTH)
	-- +Y points out of the ground and +Z to the pole, where the top of the face is.
	local out = ground(direction, 1.08)
	local function stroke(x: number, y: number, wide: number, long: number, turn: number)
		local at = out * CFrame.new(x * size, 0, y * size) * CFrame.Angles(0, turn, 0)
		add(globe, V(wide, 0.03, long) * V(size, 1, size), at, WINDOW, NEON)
	end
	for _, side in { -1, 1 } do
		stroke(side * 0.2, 0.15, 0.22, 0.12, -side * 0.5)
		stroke(side * 0.3, -0.1, 0.12, 0.16, 0)
	end
	for i = -1, 1 do
		stroke(i * 0.14, -0.2 + i % 2 * 0.03, 0.12, 0.13, 0)
	end
end

local function mansion(globe: GlobeKit.Globe, direction: Vector3, size: number)
	local place = ground(direction, 1)
	GlobeKit.drum(globe, direction, 0.92, 1 + 0.12 * size, 0.5 * size, NIGHT, SLATE)
	GlobeKit.drum(globe, direction, 0.92, 1 + 0.2 * size, 0.38 * size, MOSS, GRASS)
	local function tower(x: number, z: number, wide: number, tall: number, lean: number)
		local foot = place * CFrame.new(x * size, 0.18 * size, z * size) * CFrame.Angles(0, 0, lean)
		local body = foot * CFrame.new(0, tall / 2 * size, 0)
		add(globe, V(wide, tall, wide) * size, body, PLANK, SMOOTH)
		add(globe, V(0.5, 0.2, 1.06) * wide * size, body, WINDOW, NEON)
		add(globe, V(1.06, 0.2, 0.5) * wide * size, body, GLOW, NEON)
		for i = 0, 2 do
			local step = foot * CFrame.new(0, (tall + 0.05 + i * 0.09) * size, 0)
			local span = wide * (1.36 - i * 0.44)
			add(globe, V(span, 0.1, span) * size, step, if i == 1 then NIGHT else ROOF, SMOOTH)
		end
	end
	tower(0, 0, 0.3, 0.3, 0.04)
	tower(-0.2, 0.04, 0.15, 0.5, 0.1)
	tower(0.2, -0.02, 0.14, 0.38, -0.12)
end

local function tree(globe: GlobeKit.Globe, direction: Vector3, size: number)
	local place = ground(direction, 0.98) * CFrame.Angles(0, direction.X * 5, 0)
	for i = 0, 1 do
		local long = 0.4 * size
		local wide = (0.11 - i * 0.03) * size
		add(globe, V(wide, long, wide), place * CFrame.new(0, long / 2, 0), BARK, SMOOTH)
		place = place * CFrame.new(0, long * 0.92, 0) * CFrame.Angles(0.35, 0, 0.2)
	end
	for _, side in { -1, 1 } do
		local arm = place * CFrame.Angles(0, 0, side * 0.9) * CFrame.new(0, 0.14 * size, 0)
		add(globe, V(0.05, 0.34, 0.05) * size, arm, BARK, SMOOTH)
	end
end

local function tomb(globe: GlobeKit.Globe, direction: Vector3, size: number)
	local place = ground(direction, 0.98) * CFrame.Angles(0.12, direction.Z * 2, 0.16)
	add(globe, V(0.26, 0.4, 0.1) * size, place * CFrame.new(0, 0.2 * size, 0), STONE, SLATE)
	add(globe, V(0.17, 0.09, 0.1) * size, place * CFrame.new(0, 0.44 * size, 0), STONE, SLATE)
end

local function build(globe: GlobeKit.Globe, color: Color3, accent: Color3, ring: boolean)
	GlobeKit.core(globe, color:Lerp(GROUND, 0.6), GRASS, GLOW)
	GlobeKit.patches(globe, 14, 0.4, { NIGHT:Lerp(GROUND, 0.5), MOSS, GROUND }, GRASS)
	GlobeKit.veins(globe, 6, GLOW, 0.8)
	carving(globe, FACE, 0.72)
	carving(globe, V(-0.4, 0.1, -0.9).Unit, 0.6)
	mansion(globe, V(-0.1, 0.96, 0.26).Unit, 0.95)
	pumpkin(globe, V(-0.62, 0.42, 0.66).Unit, 0.42, true)
	pumpkin(globe, V(0.92, 0.38, 0.1).Unit, 0.44, true)
	pumpkin(globe, V(-0.9, 0.1, -0.4).Unit, 0.4, false)
	local count = 12 * globe.detail
	for i = 1, count do
		local direction = GlobeKit.spread(count, i)
		if direction:Dot(FACE) < 0.88 then
			if i % 2 == 0 then
				tree(globe, direction, 0.4)
			else
				tomb(globe, direction, 0.46)
			end
		end
	end
	GlobeKit.clouds(globe, 6, MIST)
	if ring then
		GlobeKit.hoop(globe, CFrame.Angles(0.32, 0, -0.26), 1.46, 48, 0.08, function(i)
			if i % 6 == 0 then
				return accent, NEON, 0.12
			elseif i % 6 == 3 then
				return GLOW, NEON, 0.04
			elseif i % 16 > 12 then
				return nil, SLATE, 0
			end
			return if i % 2 == 0 then NIGHT else ROOF, SLATE, 0.05
		end)
	end
end

return build :: GlobeKit.Look
