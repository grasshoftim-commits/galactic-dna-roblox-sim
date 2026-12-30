--!strict
-- How the dinosaur planet looks from space: old land with smoking volcanoes, giant ribs stand in it
-- and burning meteorites fall on it.

local GlobeKit = require(script.Parent.Parent.GlobeKit)

local GRASS = Enum.Material.Grass
local SLATE = Enum.Material.Slate
local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local FERN = Color3.fromRGB(96, 142, 52)
local ROCK = Color3.fromRGB(116, 62, 48)
local BONE = Color3.fromRGB(246, 234, 204)
local HOT = Color3.fromRGB(255, 205, 80)

local add, ball, ground = GlobeKit.add, GlobeKit.ball, GlobeKit.ground

local function volcano(globe: GlobeKit.Globe, direction: Vector3, size: number, lava: Color3)
	for i = 0, 4 do
		local low = 1 + (i * 0.1 - 0.12) * size
		local tint = ROCK:Lerp(BLACK, i % 2 * 0.25)
		GlobeKit.drum(
			globe,
			direction,
			low,
			low + 0.11 * size,
			(0.46 - i * 0.075) * size,
			tint,
			SLATE
		)
	end
	GlobeKit.drum(globe, direction, 1 + 0.3 * size, 1 + 0.4 * size, 0.12 * size, lava, NEON)
	for i = 1, 4 do
		local at = direction * (1 + (0.42 + i * 0.12) * size) + Vector3.new(i * 0.03 * size, 0, 0)
		ball(globe, at, (0.07 + i * 0.03) * size, WHITE:Lerp(ROCK, 0.45), SMOOTH).Transparency = 0.3
	end
end

-- Three pairs of ribs that bend towards each other.
local function ribs(globe: GlobeKit.Globe, direction: Vector3, size: number)
	local place = ground(direction, 0.97) * CFrame.Angles(0, direction.X * 4, 0)
	for row = -1, 1 do
		for _, side in { -1, 1 } do
			local low = place
				* CFrame.new(side * 0.32 * size, 0.2 * size, row * 0.26 * size)
				* CFrame.Angles(0, 0, side * -0.15)
			add(globe, Vector3.new(0.09, 0.5, 0.09) * size, low, BONE, SMOOTH)
			local high = low * CFrame.new(0, 0.24 * size, 0) * CFrame.Angles(0, 0, side * 0.75)
			local tip = high * CFrame.new(0, 0.14 * size, 0)
			add(globe, Vector3.new(0.075, 0.32, 0.075) * size, tip, BONE, SMOOTH)
		end
	end
end

-- Rock with a burning tail, on its way down.
local function meteorite(globe: GlobeKit.Globe, direction: Vector3, size: number, fire: Color3)
	local at = direction * 1.22
	local tail = (direction + Vector3.new(0.5, 0.6, 0)).Unit
	add(
		globe,
		Vector3.one * 0.12 * size,
		CFrame.new(at) * CFrame.Angles(0.6, 0.4, 0.8),
		ROCK,
		SLATE
	)
	GlobeKit.bar(globe, at + tail * 0.05 * size, at + tail * 0.3 * size, 0.09 * size, fire)
	GlobeKit.bar(globe, at + tail * 0.3 * size, at + tail * 0.55 * size, 0.045 * size, HOT)
end

local function build(globe: GlobeKit.Globe, color: Color3, accent: Color3, ring: boolean)
	GlobeKit.core(globe, color, GRASS, accent)
	GlobeKit.patches(globe, 18, 0.4, { FERN, ROCK, color:Lerp(BLACK, 0.35), FERN }, SLATE)
	GlobeKit.patches(globe, 8, 0.13, { accent, HOT }, NEON)
	GlobeKit.veins(globe, 5, accent, 0.5)
	volcano(globe, Vector3.new(0.3, 0.85, 0.55).Unit, 0.95, accent)
	volcano(globe, Vector3.new(-0.85, 0.25, 0.55).Unit, 0.65, accent)
	volcano(globe, Vector3.new(0.4, 0.1, -1).Unit, 0.7, accent)
	local count = 4 * globe.detail
	for i = 1, count do
		ribs(globe, GlobeKit.spread(count, i), 0.42)
	end
	ribs(globe, Vector3.new(0.45, 0.05, 0.9).Unit, 0.6)
	for i = 1, 4 do
		local side = i * 1.7
		meteorite(globe, Vector3.new(math.cos(side), 0.35, math.sin(side)).Unit, 1, accent)
	end
	GlobeKit.clouds(globe, 5, Color3.fromRGB(255, 226, 190))
	if ring then
		-- Belt of the rocks that fall on the planet, some of them glow.
		local random = globe.random
		GlobeKit.hoop(globe, CFrame.Angles(0.3, 0, -0.28), 1.42, 44, 0.08, function(i)
			if random:NextNumber() < 0.28 then
				return nil, SLATE, 0
			elseif i % 6 == 0 then
				return accent, NEON, 0.07
			end
			return ROCK:Lerp(BLACK, random:NextNumber(0, 0.4)), SLATE, random:NextNumber(0.04, 0.12)
		end)
	end
end

return build :: GlobeKit.Look
