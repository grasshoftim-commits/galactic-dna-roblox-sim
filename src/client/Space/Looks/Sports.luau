--!strict
-- How the sports planet looks from space: striped lawn with painted pitches, shining stadiums, a
-- golden cup on top, and a running track instead of a ring.

local GlobeKit = require(script.Parent.Parent.GlobeKit)

local GRASS = Enum.Material.Grass
local SMOOTH = Enum.Material.SmoothPlastic
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local WHITE = Color3.new(1, 1, 1)
local rgb = Color3.fromRGB
local LAWN, LAWN_LIGHT = rgb(46, 158, 62), rgb(86, 196, 76)
local TRACK = rgb(214, 74, 44)
local ORANGE = rgb(240, 130, 40)
local GOLD = rgb(255, 196, 46)
local DARK = rgb(44, 48, 70)
local LAMP = rgb(255, 240, 170)
local SEATS = { rgb(48, 110, 230), rgb(230, 60, 60), rgb(255, 205, 60), WHITE }

local V = Vector3.new
local add, ball, ground = GlobeKit.add, GlobeKit.ball, GlobeKit.ground

-- Flat pitch with white lines.
local function pitch(globe: GlobeKit.Globe, direction: Vector3, size: number, color: Color3)
	local place = ground(direction, 1) * CFrame.Angles(0, direction.Y * 3, 0)
	local function paint(width: number, length: number, x: number, z: number, height: number)
		local at = place * CFrame.new(x * size, 0, z * size)
		add(globe, V(width * size, height, length * size), at, WHITE, SMOOTH)
	end
	add(globe, V(0.66 * size, 0.05, size), place, color, SMOOTH)
	paint(0.6, 0.035, 0, 0, 0.07)
	paint(0.6, 0.035, 0, 0.46, 0.07)
	paint(0.6, 0.035, 0, -0.46, 0.07)
	paint(0.035, 0.94, 0.3, 0, 0.07)
	paint(0.035, 0.94, -0.3, 0, 0.07)
	GlobeKit.drum(globe, direction, 1.02, 1.04, 0.13 * size, WHITE, SMOOTH)
	GlobeKit.drum(globe, direction, 1.02, 1.045, 0.095 * size, color, SMOOTH)
end

-- Bowl with colourful seats and four light masts.
local function stadium(globe: GlobeKit.Globe, direction: Vector3, size: number, glow: Color3)
	local place = ground(direction, 1)
	for i = 0, 11 do
		local turn = place * CFrame.Angles(0, i * math.pi / 6, 0)
		local wall = turn * CFrame.new(0, 0.1 * size, 0.4 * size) * CFrame.Angles(-0.3, 0, 0)
		add(globe, V(0.23, 0.26, 0.07) * size, wall, SEATS[i % #SEATS + 1], SMOOTH)
		local edge = turn * CFrame.new(0, 0.24 * size, 0.45 * size)
		add(globe, V(0.25, 0.04, 0.07) * size, edge, if i % 2 == 0 then glow else WHITE, NEON)
		if i % 3 == 0 then
			local mast = turn * CFrame.new(0, 0.28 * size, 0.55 * size)
			add(globe, V(0.04, 0.62, 0.04) * size, mast, DARK, METAL)
			local lamp = mast * CFrame.new(0, 0.34 * size, -0.02 * size)
			add(globe, V(0.2, 0.13, 0.05) * size, lamp, LAMP, NEON)
		end
	end
	GlobeKit.drum(globe, direction, 0.98, 1.03, 0.36 * size, LAWN_LIGHT, SMOOTH)
end

local function cup(globe: GlobeKit.Globe, direction: Vector3, size: number, glow: Color3)
	local function layer(low: number, high: number, radius: number, color: Color3)
		GlobeKit.drum(
			globe,
			direction,
			1 + low * size,
			1 + high * size,
			radius * size,
			color,
			METAL
		)
	end
	layer(-0.1, 0.1, 0.3, DARK)
	layer(0.1, 0.16, 0.22, GOLD)
	layer(0.16, 0.34, 0.07, GOLD)
	layer(0.34, 0.44, 0.2, GOLD)
	layer(0.44, 0.76, 0.29, GOLD)
	layer(0.76, 0.82, 0.34, GOLD)
	local place = ground(direction, 1)
	for _, side in { -1, 1 } do
		local grip = place * CFrame.new(side * 0.42 * size, 0.6 * size, 0)
		add(globe, V(0.06, 0.26, 0.08) * size, grip, GOLD, METAL)
		for _, up in { -0.1, 0.1 } do
			local arm = grip * CFrame.new(side * -0.07 * size, up * size, 0)
			add(globe, V(0.18, 0.06, 0.08) * size, arm, GOLD, METAL)
		end
	end
	ball(globe, direction * (1 + 0.86 * size), 0.13 * size, glow, NEON)
end

local function build(globe: GlobeKit.Globe, color: Color3, accent: Color3, ring: boolean)
	GlobeKit.core(globe, color:Lerp(LAWN, 0.75), GRASS, accent)
	for i = -3, 3, 2 do
		GlobeKit.band(globe, i * 0.22 - 0.1, i * 0.22 + 0.1, LAWN_LIGHT, GRASS)
	end
	local colors = { LAWN, ORANGE, SEATS[1], TRACK }
	local count = 5 * globe.detail
	for i = 1, count do
		pitch(globe, GlobeKit.spread(count, i), 0.46, colors[i % #colors + 1])
	end
	pitch(globe, V(0.42, -0.12, 0.9).Unit, 0.7, ORANGE)
	stadium(globe, V(-0.5, 0.2, 0.84).Unit, 0.75, accent)
	stadium(globe, V(0.95, 0.3, -0.1).Unit, 0.55, accent)
	stadium(globe, V(-0.3, 0, -1).Unit, 0.7, accent)
	cup(globe, V(0.18, 0.93, 0.32).Unit, 0.75, accent)
	GlobeKit.clouds(globe, 4, WHITE)
	if ring then
		-- Two lanes with white lines, and lamps along them.
		local tilt = CFrame.Angles(0.34, 0, 0.24)
		GlobeKit.hoop(globe, tilt, 1.4, 48, 0.12, function(i)
			return if i % 12 == 0 then WHITE else TRACK, SMOOTH, 0.03
		end)
		GlobeKit.hoop(globe, tilt, 1.475, 48, 0.02, function()
			return WHITE, SMOOTH, 0.035
		end)
		GlobeKit.hoop(globe, tilt, 1.55, 48, 0.12, function(i)
			if i % 8 == 0 then
				return accent, NEON, 0.08
			end
			return TRACK, SMOOTH, 0.03
		end)
	end
end

return build :: GlobeKit.Look
