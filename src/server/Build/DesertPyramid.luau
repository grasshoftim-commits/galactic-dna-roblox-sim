--!strict
-- The colossal pyramid at the far end of the pyramid planet: weathered steps with glowing seams,
-- stairs up to a shining gate, and a turquoise tip that floats above everything.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertMap = require(ReplicatedStorage.Shared.Util.DesertMap)
local DesertShapes = require(script.Parent.DesertShapes)
local Kit = require(script.Parent.Kit)

local DesertPyramid = {}

local SANDSTONE = DesertShapes.SANDSTONE
local PALE = DesertShapes.PALE
local TERRACOTTA = DesertShapes.TERRACOTTA
local GOLD = DesertShapes.GOLD
local TURQUOISE = DesertShapes.TURQUOISE

local STONE = Enum.Material.Sandstone
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local LAYERS = 14
local LAYER_HEIGHT = 12
local GATE_LAYER = 3 -- the stairs end on top of it
local STEPS = 18

local part, ghost = Kit.part, DesertShapes.ghost

-- Half the width of a layer; the lowest one is number 1.
local function halfOf(layer: number): number
	return DesertMap.PYRAMID.half * (1 - (layer - 1) / (LAYERS + 1.2))
end

local function buildBody(root: Instance, base: CFrame, rng: Random)
	-- Reaches down beside the plateau, so that nobody sees below it.
	local width = DesertMap.PYRAMID.half * 2
	part(root, Vector3.new(width, 40, width), base * CFrame.new(0, -20.2, 0), TERRACOTTA, STONE)
	for layer = 1, LAYERS do
		local half = halfOf(layer)
		local y = (layer - 0.5) * LAYER_HEIGHT
		local tint = SANDSTONE:Lerp(PALE, layer / LAYERS)
		if layer % 4 == 0 then
			tint = TERRACOTTA:Lerp(SANDSTONE, 0.45)
		end
		local size = Vector3.new(half * 2, LAYER_HEIGHT, half * 2)
		part(root, size, base * CFrame.new(0, y, 0), tint, STONE)
		-- Every layer has an edge, some of them glow.
		local glows = layer % 3 == 0
		local edge = Vector3.new(half * 2 + 1.2, if glows then 0.8 else 1.6, half * 2 + 1.2)
		local at = base * CFrame.new(0, layer * LAYER_HEIGHT - 1.4, 0)
		ghost(
			part(root, edge, at, if glows then TURQUOISE else PALE, if glows then NEON else STONE)
		)
		-- Blocks that have slipped break up the straight lines. Only on the sides people see.
		if layer < LAYERS - 2 then
			for i = 1, 3 do
				local bulk = rng:NextNumber(4, 8)
				local along = rng:NextNumber(0.3, 0.92) * half * (if i % 2 == 0 then 1 else -1)
				local spot = if i <= 2
					then CFrame.new(along, 0, half + 1)
					else CFrame.new(
						half * (if layer % 2 == 0 then 1 else -1),
						0,
						math.abs(along)
					)
				local block = base
					* spot
					* CFrame.new(0, (layer - 1) * LAYER_HEIGHT + bulk * 0.4, 0)
					* CFrame.Angles(0, rng:NextNumber(-0.3, 0.3), 0)
				local shade = SANDSTONE:Lerp(TERRACOTTA, rng:NextNumber(0, 0.6))
				part(root, Vector3.new(bulk * 1.3, bulk, bulk), block, shade, STONE)
			end
		end
	end
	-- Lines of light run up the front edges to the tip.
	for _, side in { -1, 1 } do
		for layer = 1, LAYERS do
			local half = halfOf(layer)
			local size = Vector3.new(1.4, LAYER_HEIGHT, 1.4)
			local at = base * CFrame.new(side * half, (layer - 0.5) * LAYER_HEIGHT, half)
			ghost(part(root, size, at, if layer % 2 == 0 then GOLD else TURQUOISE, NEON))
		end
	end
end

local function buildStairs(root: Instance, origin: Vector3, landing: Vector3)
	local stairs = DesertMap.STAIRS
	local bottom = Vector3.new(0, 0, stairs.front)
	local run = stairs.front - landing.Z
	local rise = landing.Y
	-- Players walk on a smooth ramp, the steps are only for the eye.
	local ramp = CFrame.new(origin + (bottom + landing) / 2) * CFrame.Angles(0, math.pi, 0)
	Kit.wedge(root, Vector3.new(stairs.half * 2, rise, run), ramp, SANDSTONE, STONE)
	for i = 1, STEPS do
		local share = (i - 0.5) / STEPS
		local at = origin + bottom:Lerp(landing, share) + Vector3.new(0, -0.15, 0)
		local size = Vector3.new(stairs.half * 2, 1.7, run / STEPS)
		local tint = if i % 2 == 0 then PALE else SANDSTONE
		ghost(part(root, size, CFrame.new(at), tint, STONE))
	end
	for _, side in { -1, 1 } do
		local shift = origin + Vector3.new(side * (stairs.half + 1.5), 0, 0)
		local a, b = shift + bottom, shift + landing
		Kit.beam(root, a, b, 6, TERRACOTTA, STONE)
		local lift = Vector3.new(0, 3.7, 0)
		Kit.beam(root, a + lift, b + lift, 0.9, TURQUOISE, NEON)
		local post = CFrame.new(a + Vector3.new(0, 4, 0))
		part(root, Vector3.new(7, 8, 7), post, PALE, STONE)
		DesertShapes.pyramid(root, post * CFrame.new(0, 4, 0), 7, 5, GOLD, STEEL)
	end
end

-- Two mighty towers with a glowing gate between them; `frame` looks along -Z out of the gate.
local function buildGate(root: Instance, frame: CFrame)
	local tall = 46
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			local size = Vector3.new(17 - i * 1.6, tall / 3, 13 - i * 1.6)
			local at = frame * CFrame.new(side * 19, tall * (i + 0.5) / 3, 0)
			part(root, size, at, if i == 1 then PALE else SANDSTONE, STONE)
		end
		local top = frame * CFrame.new(side * 19, tall + 1, 0)
		part(root, Vector3.new(17, 2.4, 13), top, GOLD, STEEL)
		DesertShapes.glyphs(root, frame * CFrame.new(side * 19, 5, -6.6), 3, 4, 5)
		DesertShapes.glyphs(root, frame * CFrame.new(side * 19, 20, -5.9), 3, 4, 5)
		-- Banner.
		local cloth = frame * CFrame.new(side * 25.4, 24, -7.2)
		ghost(part(root, Vector3.new(3, 30, 0.4), cloth, TERRACOTTA, Enum.Material.Fabric))
		part(root, Vector3.new(4, 34, 6), frame * CFrame.new(side * 9.6, 17, -1), TERRACOTTA, STONE)
	end
	part(root, Vector3.new(23, 7, 9), frame * CFrame.new(0, 34, 0), PALE, STONE)
	ghost(part(root, Vector3.new(23.4, 0.7, 9.4), frame * CFrame.new(0, 31, 0), TURQUOISE, NEON))
	-- Winged sun above the gate.
	local sun = frame * CFrame.new(0, 40.5, -3) * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.tube(root, 1.6, 4.4, sun, GOLD, NEON))
	for _, side in { -1, 1 } do
		for i = 1, 3 do
			local wing = frame
				* CFrame.new(side * (3 + i * 2.4), 41.6 - i * 0.9, -2.6)
				* CFrame.Angles(0, 0, side * (0.25 - i * 0.12))
			ghost(
				part(
					root,
					Vector3.new(7, 1.5, 0.8),
					wing,
					if i == 2 then TURQUOISE else GOLD,
					STEEL
				)
			)
		end
	end
	-- The gate: light in several layers, brighter towards the middle.
	for i = 0, 2 do
		local size = Vector3.new(15.4 - i * 3.6, 30.5 - i * 4, 0.4)
		local veil = frame * CFrame.new(0, size.Y / 2, -0.6 - i * 0.6)
		local light = TURQUOISE:Lerp(Color3.new(1, 1, 1), i * 0.3)
		local p = ghost(part(root, size, veil, light, NEON))
		p.Transparency = 0.1 + i * 0.2
		if i == 0 then
			Kit.light(p, TURQUOISE, 60, 3)
			Kit.emitter(p, {
				Name = "Dust",
				Texture = Kit.SPARKLE,
				Rate = 16,
				Lifetime = NumberRange.new(2, 4),
				Speed = NumberRange.new(4, 9),
				SpreadAngle = Vector2.new(25, 25),
				EmissionDirection = Enum.NormalId.Front,
				LightEmission = 1,
				LightInfluence = 0,
				Size = NumberSequence.new(1.1, 0),
				Color = ColorSequence.new(TURQUOISE, GOLD),
			})
		end
	end
end

-- The floating tip with rings and a beam of light into the sky.
local function buildTip(root: Instance, base: CFrame)
	local y = LAYERS * LAYER_HEIGHT
	local half = halfOf(LAYERS)
	part(
		root,
		Vector3.new(half * 2 - 3, 2, half * 2 - 3),
		base * CFrame.new(0, y + 1, 0),
		GOLD,
		STEEL
	)
	local float = base * CFrame.new(0, y + 7, 0)
	local parts = DesertShapes.pyramid(root, float, half * 2 + 2, 28, TURQUOISE, NEON)
	for _, p in parts do
		ghost(p)
	end
	local under = float * CFrame.Angles(math.pi, 0, 0)
	for _, p in DesertShapes.pyramid(root, under, half * 2 + 2, 5, GOLD, STEEL) do
		ghost(p)
	end
	Kit.ring(root, float * Vector3.new(0, 3, 0), half + 12, 24, 0.9, 1.6, GOLD, NEON)
	Kit.ring(root, float * Vector3.new(0, 9, 0), half + 7, 18, 0.6, 1, TURQUOISE, NEON)
	for i = 0, 1 do
		local at = float * Vector3.new(0, 200, 0)
		local beam = ghost(Kit.disc(root, 1.6 + i * 2.6, 380, at, TURQUOISE, NEON))
		beam.Transparency = 0.55 + i * 0.3
	end
	Kit.light(parts[1], TURQUOISE, 60, 4)
end

function DesertPyramid.build(root: Instance)
	local origin, pyramid = DesertMap.ORIGIN, DesertMap.PYRAMID
	local base = CFrame.new(origin + pyramid.at)
	buildBody(root, base, Random.new(5))
	local top = GATE_LAYER * LAYER_HEIGHT
	local edge = pyramid.at.Z + halfOf(GATE_LAYER)
	buildStairs(root, origin, Vector3.new(0, top, edge))
	-- The gate leans against the next layer and looks towards the landing zone.
	local wall = pyramid.at.Z + halfOf(GATE_LAYER + 1)
	local gate = CFrame.new(origin + Vector3.new(0, top, wall + 0.5)) * CFrame.Angles(0, math.pi, 0)
	buildGate(root, gate)
	buildTip(root, base)
end

return DesertPyramid
