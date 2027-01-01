--!strict
-- Shapes for the Greek gods planet: clouds, columns, temples, trees, vases and golden things. The
-- figures are in OlympusFigures. What looks somewhere looks along -Z of its frame. Most of them are
-- only what players bump into, they see the things of tools/worlds/olympus.py, see Kit.look.

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local Kit = require(script.Parent.Kit)

local OlympusShapes = {}

local WHITE = Color3.fromRGB(250, 248, 244)
local MARBLE = Color3.fromRGB(240, 234, 226)
local SHADE = Color3.fromRGB(196, 200, 226)
local GOLD = Color3.fromRGB(255, 192, 56)
local AMBER = Color3.fromRGB(255, 206, 96) -- glows
local SKY = Color3.fromRGB(90, 190, 255)
local ROSE = Color3.fromRGB(255, 206, 214)
local TERRACOTTA = Color3.fromRGB(206, 98, 58)
local INK = Color3.fromRGB(44, 40, 66)
local ROYAL = Color3.fromRGB(66, 92, 214)
local LEAF = Color3.fromRGB(126, 160, 84)
local LEAF_PALE = Color3.fromRGB(172, 196, 130)
local BARK = Color3.fromRGB(122, 92, 70)
local WOOD = Color3.fromRGB(164, 108, 62)
local WOOD_DARK = Color3.fromRGB(112, 68, 42)

local STONE = Enum.Material.Marble
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local SMOOTH = Enum.Material.SmoothPlastic
local PLANKS = Enum.Material.WoodPlanks

OlympusShapes.WHITE = WHITE
OlympusShapes.MARBLE = MARBLE
OlympusShapes.SHADE = SHADE
OlympusShapes.GOLD = GOLD
OlympusShapes.AMBER = AMBER
OlympusShapes.SKY = SKY
OlympusShapes.ROSE = ROSE
OlympusShapes.ROYAL = ROYAL
OlympusShapes.INK = INK

local part, disc, beam = Kit.part, Kit.disc, Kit.beam
local ghost, up = DesertShapes.ghost, DesertShapes.up

local function around(angle: number, distance: number): Vector3
	return Vector3.new(math.sin(angle), 0, math.cos(angle)) * distance
end

-- Puffs of a cloud around `at`; `size` is that of the whole cloud. Nobody bumps into it.
function OlympusShapes.cloud(
	parent: Instance,
	at: CFrame,
	size: Vector3,
	puffs: number,
	tint: Color3,
	rng: Random
)
	local name = if tint == ROSE then "olympus_cloud2" else "olympus_cloud1"
	local root = Kit.look(parent, name, at, size / Vector3.new(21, 9.4, 11))
	local core = Vector3.new(size.X * 0.62, size.Y, size.Z * 0.8)
	ghost(Kit.ellipsoid(root, core, at, tint, SMOOTH))
	for i = 1, puffs do
		local side = if i % 2 == 0 then 1 else -1
		local out = (0.2 + 0.24 * math.ceil(i / 2) / math.ceil(puffs / 2)) * size.X * side
		local bulk = size.Y * rng:NextNumber(0.55, 0.82)
		local spot = at
			* CFrame.new(
				out,
				-size.Y * rng:NextNumber(0.08, 0.2),
				rng:NextNumber(-0.2, 0.2) * size.Z
			)
		local puff = Vector3.new(bulk * 1.5, bulk, math.min(bulk * 1.4, size.Z))
		local shade = if i % 3 == 0 then tint:Lerp(SHADE, 0.35) else tint
		ghost(Kit.ellipsoid(root, puff, spot, shade, SMOOTH))
	end
end

-- Column; a broken one ends in a slanted stump and has no capital.
function OlympusShapes.column(
	root: Instance,
	foot: Vector3,
	height: number,
	radius: number,
	broken: boolean,
	plain: boolean? -- far away or one of many: fewer details
)
	local base = CFrame.new(foot)
	part(
		root,
		Vector3.new(radius * 3, 1.4, radius * 3),
		base * CFrame.new(0, 0.7, 0),
		MARBLE,
		STONE
	)
	local top = if broken then height - radius * 1.6 else height - 2.6
	disc(root, radius, top - 1.4, up(foot, (top + 1.4) / 2), WHITE, STONE)
	if not plain then
		ghost(disc(root, radius * 1.28, 0.8, up(foot, 1.7), GOLD, STEEL))
		-- Grooves.
		local groove = base * CFrame.new(0, (top + 3) / 2, 0) * CFrame.Angles(0, math.pi / 8, 0)
		local wide = radius * 2.03
		ghost(part(root, Vector3.new(wide, top - 4, radius * 0.3), groove, SHADE, STONE))
		ghost(part(root, Vector3.new(radius * 0.3, top - 4, wide), groove, SHADE, STONE))
	end
	if broken then
		local stump = CFrame.new(up(foot, top)) * CFrame.Angles(0.35, foot.X, 0.3)
		part(root, Vector3.new(radius * 1.5, radius * 2, radius * 1.3), stump, MARBLE, STONE)
	else
		if not plain then
			ghost(disc(root, radius * 1.25, 1, up(foot, height - 2.2), GOLD, STEEL))
		end
		local cap = base * CFrame.new(0, height - 0.9, 0)
		part(root, Vector3.new(radius * 3, 1.8, radius * 3), cap, MARBLE, STONE)
	end
end

-- Lying piece of a column.
function OlympusShapes.drum(
	root: Instance,
	at: Vector3,
	radius: number,
	length: number,
	turn: number
)
	local frame = CFrame.new(up(at, radius * 0.8)) * CFrame.Angles(0, turn, 0)
	Kit.tube(root, length, radius, frame, WHITE, STONE)
	ghost(Kit.tube(root, length + 0.3, radius * 0.72, frame, SHADE, STONE))
end

-- Roof with two slopes; its ridge runs along Z of `frame`, which is the middle of its bottom.
function OlympusShapes.gable(
	root: Instance,
	frame: CFrame,
	width: number,
	height: number,
	depth: number,
	color: Color3,
	material: Enum.Material
)
	for _, side in { -1, 1 } do
		local at = frame
			* CFrame.new(side * width / 4, height / 2, 0)
			* CFrame.Angles(0, -side * math.pi / 2, 0)
		Kit.wedge(root, Vector3.new(depth, height, width / 2), at, color, material)
	end
end

-- Temple; `count` columns stand in the front row. Seen from its front (-Z) and its sides.
function OlympusShapes.temple(
	root: Instance,
	frame: CFrame,
	width: number,
	depth: number,
	height: number,
	count: number,
	plain: boolean? -- small and far away: fewer details
)
	local step = height * 0.05
	for i = 0, 2 do
		local grow = (3 - i) * step * 1.6
		local size = Vector3.new(width + grow, step, depth + grow)
		local tint = if i % 2 == 0 then MARBLE else WHITE
		part(root, size, frame * CFrame.new(0, step * (i + 0.5), 0), tint, STONE)
	end
	local floor = step * 3
	local tall = height * 0.52
	local radius = math.min(width / count * 0.24, height * 0.07)
	local function pillar(x: number, z: number)
		local foot = frame * Vector3.new(x, floor, z)
		disc(root, radius, tall, up(foot, tall / 2), WHITE, STONE)
		if plain then
			return
		end
		local wide = radius * 2.7
		for _, y in { 0.03, 0.97 } do
			local at = CFrame.new(up(foot, tall * y)) * frame.Rotation
			ghost(part(root, Vector3.new(wide, tall * 0.06, wide), at, GOLD, STEEL))
		end
	end
	for i = 0, count - 1 do
		local x = (i / (count - 1) - 0.5) * (width - radius * 3)
		pillar(x, -depth / 2 + radius * 1.6)
	end
	for _, side in { -1, 1 } do
		for i = 1, if plain then 1 else 2 do
			pillar(side * (width / 2 - radius * 1.6), -depth / 2 + depth * i / 2.4)
		end
	end
	-- Hall with a door full of light.
	local hall = Vector3.new(width * 0.74, tall, depth * 0.62)
	part(root, hall, frame * CFrame.new(0, floor + tall / 2, depth * 0.12), SHADE, STONE)
	local front = depth * 0.12 - hall.Z / 2
	local door = frame * CFrame.new(0, floor + tall * 0.4, front)
	ghost(part(root, Vector3.new(width * 0.2, tall * 0.8, 1), door, AMBER, NEON))
	ghost(part(root, Vector3.new(width * 0.26, tall * 0.88, 0.6), door, GOLD, STEEL))
	-- Beam, frieze and roof.
	local y = floor + tall
	local lintel = frame * CFrame.new(0, y + height * 0.045, 0)
	part(root, Vector3.new(width, height * 0.09, depth), lintel, MARBLE, STONE)
	local frieze = Vector3.new(width + 0.6, height * 0.03, depth + 0.6)
	ghost(part(root, frieze, lintel * CFrame.new(0, height * 0.03, 0), ROYAL, SMOOTH))
	local roof = frame * CFrame.new(0, y + height * 0.09, 0)
	local rise = height * 0.24
	OlympusShapes.gable(root, roof, width * 1.08, rise, depth * 1.06, WHITE, STONE)
	local face = roof * CFrame.new(0, rise * 0.14, -depth * 0.53)
	OlympusShapes.gable(root, face, width * 0.78, rise * 0.68, 1, ROYAL, SMOOTH)
	local sun = face * CFrame.new(0, rise * 0.24, -0.5) * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.tube(root, 0.8, rise * 0.2, sun, AMBER, NEON))
	-- Golden edges and tips.
	for _, side in { -1, 1 } do
		local low = roof * Vector3.new(side * width * 0.54, 0.4, -depth * 0.535)
		local high = roof * Vector3.new(0, rise + 0.4, -depth * 0.535)
		ghost(beam(root, low, high, height * 0.028, GOLD, STEEL))
		if not plain then
			local tip = roof * CFrame.new(side * width * 0.52, 0, -depth * 0.5)
			DesertShapes.pyramid(root, tip, height * 0.07, height * 0.15, GOLD, STEEL)
		end
	end
	if not plain then
		local crown = roof * CFrame.new(0, rise, -depth * 0.5)
		DesertShapes.pyramid(root, crown, height * 0.08, height * 0.2, GOLD, STEEL)
	end
end

-- Golden flame.
function OlympusShapes.fire(root: Instance, at: Vector3, radius: number, range: number)
	local fire = ghost(disc(root, radius, 0.3, at, AMBER, NEON))
	Kit.emitter(fire, {
		Name = "Flame",
		Texture = Kit.FIRE,
		Rate = 16,
		Lifetime = NumberRange.new(0.5, 1),
		Speed = NumberRange.new(5, 9),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Right,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(radius * 1.7, 0.3),
		Color = ColorSequence.new(Color3.fromRGB(255, 240, 170), Color3.fromRGB(255, 150, 40)),
	})
	Kit.light(fire, AMBER, range, 1.6)
end

-- Round temple with a golden dome and a holy fire.
function OlympusShapes.tholos(parent: Instance, foot: Vector3, radius: number, height: number)
	local scale = Vector3.new(radius / 17, height / 36, radius / 17)
	local root = Kit.look(parent, "olympus_tholos", CFrame.new(foot), scale)
	for i = 0, 2 do
		local tint = if i % 2 == 0 then MARBLE else WHITE
		disc(root, radius - i * 1.6, 1.1, up(foot, 0.55 + i * 1.1), tint, STONE)
	end
	local ring, tall = radius - 5.6, height * 0.56
	for i = 1, 6 do
		local at = foot + around(i / 6 * math.pi * 2 + 0.39, ring) + Vector3.new(0, 3.3, 0)
		disc(root, 1.3, tall, up(at, tall / 2), WHITE, STONE)
		ghost(disc(root, 1.8, 0.9, up(at, tall - 0.45), GOLD, STEEL))
	end
	local y = 3.3 + tall
	disc(root, ring + 2.6, 2, up(foot, y + 1), MARBLE, STONE)
	ghost(disc(root, ring + 2.8, 0.7, up(foot, y + 1.2), ROYAL, SMOOTH))
	local dome = height - y - 5
	for i = 0, 3 do
		local share = i / 4
		local wide = (ring + 1.4) * math.sqrt(1 - share * share)
		local tint = if i % 2 == 0 then GOLD else AMBER
		disc(root, wide, dome / 4, up(foot, y + 2 + dome * (share + 0.125)), tint, STEEL)
	end
	DesertShapes.pyramid(root, CFrame.new(up(foot, y + 2 + dome)), 2.4, 5, GOLD, STEEL)
	disc(root, 2.2, 3, up(foot, 4.8), MARBLE, STONE)
	OlympusShapes.fire(root, up(foot, 6.4), 1.8, 24)
end

function OlympusShapes.brazier(parent: Instance, foot: Vector3, height: number)
	local scale = Vector3.new(1, height / 17, 1)
	local root = Kit.look(parent, "olympus_brazier", CFrame.new(foot), scale)
	OlympusShapes.column(root, foot, height - 3, 1.7, false, true)
	disc(root, 2.6, 1.2, up(foot, height - 2.4), GOLD, STEEL)
	disc(root, 3.8, 1.6, up(foot, height - 1), GOLD, STEEL)
	OlympusShapes.fire(root, up(foot, height - 0.1), 3.2, 38)
end

-- Columns in a half circle, some still carry their beams; `frame` looks at the open side.
function OlympusShapes.ruin(parent: Instance, frame: CFrame, radius: number, height: number)
	local scale = Vector3.new(radius / 18, height / 32, radius / 18)
	local root = Kit.look(parent, "olympus_ruin", frame, scale)
	local foot = frame.Position
	disc(root, radius, 0.8, up(foot, 0.2), SHADE, STONE)
	disc(root, radius - 2, 0.8, up(foot, 0.5), MARBLE, STONE)
	local ring = radius - 4
	local shares = { 0.34, 1, 1, 0.62, 1, 1 }
	local last: Vector3? = nil
	for i, share in shares do
		local angle = (i - 3.5) * 0.66
		local at = up((frame * CFrame.new(around(angle, ring))).Position, 0.9)
		OlympusShapes.column(root, at, height * share, 1.7, share < 1, true)
		local top = up(at, height + 0.9)
		if share == 1 and last then
			beam(root, last, top, 3, MARBLE, STONE)
			local lift = Vector3.new(0, 2, 0)
			ghost(beam(root, last + lift, top + lift, 1.6, GOLD, STEEL))
		end
		last = if share == 1 then top else nil
	end
	OlympusShapes.drum(root, frame * Vector3.new(-5, 0.6, -4), 1.7, 8, 0.5)
	OlympusShapes.drum(root, frame * Vector3.new(6, 0.6, -7), 1.7, 5, 2.2)
	local slab = frame * CFrame.new(1, 1.6, 3) * CFrame.Angles(0.24, 0.5, 0.1)
	part(root, Vector3.new(8, 2.4, 3.4), slab, MARBLE, STONE)
end

function OlympusShapes.tree(
	root: Instance,
	foot: Vector3,
	height: number,
	turn: number,
	small: boolean?
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local bends = {
		Vector3.new(0, -0.02, 0),
		Vector3.new(0.07, 0.2, 0),
		Vector3.new(-0.03, 0.4, 0.04),
		Vector3.new(0.05, 0.62, 0),
	}
	for i = 2, #bends do
		local thick = height * (0.15 - i * 0.022)
		local a, b = frame * (bends[i - 1] * height), frame * (bends[i] * height)
		beam(root, a, b, thick, BARK, Enum.Material.Wood)
	end
	local crown = {
		{ 0, 0.8, 0, 0.46 },
		{ 0.27, 0.66, 0.08, 0.33 },
		{ -0.25, 0.7, -0.08, 0.36 },
		{ 0.03, 0.66, -0.27, 0.32 },
		{ -0.04, 0.68, 0.27, 0.3 },
	}
	for i, spot in crown do
		if small and i > 3 then
			break
		end
		local at = frame
			* CFrame.new(spot[1] * height, spot[2] * height, spot[3] * height)
			* CFrame.Angles(0.25 * i, i, 0.2)
		local size = Vector3.new(1, 0.72, 1) * spot[4] * height
		local tint = if i % 2 == 0 then LEAF_PALE else LEAF
		local leaves = part(root, size, at, tint, Enum.Material.Grass)
		leaves.CanCollide = false
		leaves.CastShadow = i == 1
	end
end

-- Vase out of rings, painted like the old ones; `frame` is the middle of its bottom.
function OlympusShapes.amphora(root: Instance, frame: CFrame, height: number, painted: Color3)
	-- Radius and thickness of every ring as shares of the height.
	local rings = {
		{ 0.14, 0.05 },
		{ 0.1, 0.05 },
		{ 0.2, 0.12 },
		{ 0.28, 0.13 },
		{ 0.31, 0.15 },
		{ 0.27, 0.12 },
		{ 0.17, 0.07 },
		{ 0.1, 0.17 },
		{ 0.16, 0.05 },
	}
	local upright = CFrame.Angles(0, 0, math.pi / 2)
	local y = 0
	for i, ring in rings do
		local tall = ring[2] * height
		local at = frame * CFrame.new(0, y + tall / 2, 0) * upright
		local tint = if i == 5 then painted elseif i % 2 == 0 then TERRACOTTA else INK
		local p = Kit.tube(root, tall, ring[1] * height, at, tint, SMOOTH)
		p.CastShadow = i == 5
		y += tall
		if i == 5 then
			local line = frame * CFrame.new(0, y, 0) * upright
			ghost(Kit.tube(root, height * 0.03, ring[1] * height + 0.15, line, GOLD, STEEL))
		end
	end
	for _, side in { -1, 1 } do
		local a = frame * Vector3.new(side * 0.1 * height, height * 0.86, 0)
		local b = frame * Vector3.new(side * 0.27 * height, height * 0.8, 0)
		local c = frame * Vector3.new(side * 0.24 * height, height * 0.58, 0)
		ghost(beam(root, a, b, height * 0.045, INK, SMOOTH))
		ghost(beam(root, b, c, height * 0.045, INK, SMOOTH))
	end
end

-- Two vases, one has fallen over and spills its gold.
function OlympusShapes.vases(parent: Instance, frame: CFrame, radius: number, height: number)
	local root = Kit.look(parent, "olympus_amphora", frame, Vector3.one * height / 26)
	OlympusShapes.amphora(root, frame * CFrame.new(radius * 0.25, 0, radius * 0.2), height, ROYAL)
	local lying = height * 0.62
	local at = frame
		* CFrame.new(radius * 0.5, lying * 0.3, -radius * 0.55)
		* CFrame.Angles(0, 0.3, 0)
		* CFrame.Angles(0, 0, math.rad(86))
	OlympusShapes.amphora(root, at, lying, WHITE)
	for i = 1, 9 do
		local out = Vector3.new(0.4 + i % 3 * 0.18, 0, 0.3 + i * 0.06) * -radius
		local spot = frame
			* CFrame.new(out.X, 0.3 + i % 2 * 0.4, out.Z)
			* CFrame.Angles(0.2 * i, i, math.pi / 2)
		ghost(Kit.tube(root, 0.5, 1.5, spot, if i % 3 == 0 then AMBER else GOLD, STEEL))
	end
end

-- Lyre as tall as a house, its strings glow.
function OlympusShapes.harp(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "olympus_harp", frame, Vector3.one * height / 38)
	local foot = frame.Position
	disc(root, height * 0.23, 1.6, up(foot, 0.8), MARBLE, STONE)
	disc(root, height * 0.19, 1.4, up(foot, 2.3), WHITE, STONE)
	local h = height
	local body = frame * CFrame.new(0, 3 + h * 0.13, 0)
	part(root, Vector3.new(h * 0.34, h * 0.2, h * 0.1), body, GOLD, STEEL)
	ghost(part(root, Vector3.new(h * 0.2, h * 0.12, h * 0.11), body, ROYAL, SMOOTH))
	for _, side in { -1, 1 } do
		local points = {
			Vector3.new(side * 0.14, 0.22, 0),
			Vector3.new(side * 0.29, 0.38, 0),
			Vector3.new(side * 0.27, 0.58, 0),
			Vector3.new(side * 0.17, 0.76, 0),
			Vector3.new(side * 0.24, 0.94, 0),
		}
		for i = 2, #points do
			local a, b = frame * (points[i - 1] * h), frame * (points[i] * h)
			local reach = (b - a).Unit * h * 0.01
			beam(root, a - reach, b + reach, h * (0.085 - i * 0.008), GOLD, STEEL)
		end
		local curl = frame * CFrame.new(points[5] * h) * CFrame.Angles(0, math.pi / 2, 0)
		ghost(Kit.tube(root, h * 0.07, h * 0.065, curl, AMBER, STEEL))
	end
	local bar = frame * CFrame.new(0, h * 0.78, 0)
	part(root, Vector3.new(h * 0.46, h * 0.045, h * 0.06), bar, GOLD, STEEL)
	for i = -3, 3 do
		local low = frame * Vector3.new(i * h * 0.026, h * 0.24, -0.2)
		local high = frame * Vector3.new(i * h * 0.036, h * 0.78, -0.2)
		ghost(beam(root, low, high, h * 0.011, if i % 2 == 0 then SKY else AMBER, NEON))
	end
end

-- Basins on top of each other below the golden trident of Poseidon.
function OlympusShapes.fountain(parent: Instance, foot: Vector3, radius: number, height: number)
	local scale = Vector3.new(radius / 17, height / 32, radius / 17)
	local root = Kit.look(parent, "olympus_fountain", CFrame.new(foot), scale)
	disc(root, radius, 2.4, up(foot, 1.2), MARBLE, STONE)
	ghost(disc(root, radius + 0.3, 0.7, up(foot, 1.7), GOLD, STEEL))
	ghost(disc(root, radius - 1.6, 0.3, up(foot, 2.5), SKY, NEON))
	local levels = { { 0.56, 0.28 }, { 0.32, 0.5 } }
	disc(root, radius * 0.14, height * 0.5, up(foot, height * 0.25), WHITE, STONE)
	for index, level in levels do
		local wide, y = radius * level[1], height * level[2]
		disc(root, wide, 1.4, up(foot, y), WHITE, STONE)
		ghost(disc(root, wide - 0.8, 0.3, up(foot, y + 0.75), SKY, NEON))
		local before = if index == 1 then 2.5 else height * levels[1][2]
		for i = 1, 6 do
			local angle = (i + index * 0.5) / 6 * math.pi * 2
			local a = up(foot, y + 0.5) + around(angle, wide)
			local b = up(foot, before) + around(angle, wide + 1.2)
			local water = ghost(beam(root, a, b, 1.1, SKY:Lerp(WHITE, 0.6), Enum.Material.Glass))
			water.Transparency = 0.35
			water:SetAttribute("Keep", true)
		end
	end
	-- Trident.
	local low, high = up(foot, height * 0.5), up(foot, height * 0.98)
	beam(root, low, high, height * 0.03, GOLD, STEEL)
	local fork = height * 0.78
	local wide = height * 0.13
	ghost(part(root, Vector3.new(wide * 2, 1, 1), CFrame.new(up(foot, fork)), GOLD, STEEL))
	for _, x in { -wide, 0, wide } do
		local prong = CFrame.new(up(foot, fork) + Vector3.new(x, 0, 0))
		DesertShapes.pyramid(root, prong, 2, height * (if x == 0 then 0.24 else 0.2), AMBER, STEEL)
	end
	local spray = ghost(part(root, Vector3.one, CFrame.new(up(foot, height * 0.55)), SKY))
	spray.Transparency = 1
	Kit.emitter(spray, {
		Name = "Spray",
		Texture = Kit.SPARKLE,
		Rate = 14,
		Lifetime = NumberRange.new(0.9, 1.5),
		Speed = NumberRange.new(10, 16),
		SpreadAngle = Vector2.new(35, 35),
		Acceleration = Vector3.new(0, -26, 0),
		LightEmission = 0.7,
		LightInfluence = 0,
		Size = NumberSequence.new(0.9, 0.2),
		Color = ColorSequence.new(WHITE, SKY),
	})
	Kit.light(spray, SKY, 34, 1.2)
end

-- Rock that floats on nothing, with a temple on it and maybe water that falls down to the ground.
function OlympusShapes.island(parent: Instance, frame: CFrame, radius: number, water: boolean)
	local root = Kit.look(parent, "olympus_island", frame, Vector3.one * radius / 24)
	local rock = SHADE:Lerp(ROYAL, 0.16)
	local flip = frame * CFrame.Angles(math.pi, 0, 0)
	DesertShapes.pyramid(root, flip, radius * 1.7, radius * 1.7, rock, Enum.Material.Slate)
	local base = frame.Position
	disc(root, radius, 3.4, up(base, 0.6), MARBLE, STONE)
	disc(root, radius * 0.97, 1.2, up(base, 2.6), LEAF, Enum.Material.Grass)
	ghost(disc(root, radius + 0.4, 0.8, up(base, 1), GOLD, STEEL))
	local ground = frame * CFrame.new(0, 3.2, radius * 0.16)
	OlympusShapes.temple(root, ground, radius * 1.05, radius * 0.9, radius * 1.05, 4, true)
	local spot = frame * Vector3.new(-radius * 0.7, 3.2, -radius * 0.3)
	OlympusShapes.tree(root, spot, radius * 0.62, 1, true)
	if water then
		local drop = base.Y
		local at = frame * CFrame.new(radius * 0.6, 3 - drop / 2, -radius * 0.84)
		local size = Vector3.new(radius * 0.36, drop + 1, 1)
		local fall = ghost(part(root, size, at, SKY:Lerp(WHITE, 0.55), Enum.Material.Glass))
		fall.Transparency = 0.3
		fall:SetAttribute("Keep", true)
		local core = Vector3.new(radius * 0.1, drop + 1, 1.3)
		local bright = ghost(part(root, core, at, SKY, NEON))
		bright.Transparency = 0.3
		bright:SetAttribute("Keep", true)
	end
end

-- Horse of Troy: planks, wheels and a hatch from which light shines.
function OlympusShapes.horse(parent: Instance, frame: CFrame, height: number)
	local s = height / 46
	local root = Kit.look(parent, "olympus_horse", frame, Vector3.one * s)
	local function box(
		x: number,
		y: number,
		z: number,
		size: Vector3,
		tint: Color3,
		turn: number?,
		material: Enum.Material?
	): BasePart
		local at = frame * CFrame.new(Vector3.new(x, y, z) * s) * CFrame.Angles(turn or 0, 0, 0)
		return part(root, size * s, at, tint, material or PLANKS)
	end
	box(0, 4.6, 0, Vector3.new(15, 2, 27), WOOD_DARK)
	for _, x in { -8, 8 } do
		for _, z in { -9, 9 } do
			local hub = frame * CFrame.new(Vector3.new(x, 3.2, z) * s)
			Kit.tube(root, 1.8 * s, 3.4 * s, hub, WOOD, Enum.Material.Wood)
			ghost(Kit.tube(root, 2.3 * s, 1.2 * s, hub, GOLD, STEEL))
		end
	end
	for _, x in { -4.4, 4.4 } do
		for _, z in { -7.4, 7.4 } do
			box(x, 11.4, z, Vector3.new(3.4, 13, 3.8), WOOD)
			ghost(box(x, 7, z, Vector3.new(4, 2, 4.4), GOLD, 0, STEEL))
		end
	end
	box(0, 22, 0, Vector3.new(13, 11, 23), WOOD)
	for _, z in { -8, 0, 8 } do
		ghost(box(0, 22, z, Vector3.new(13.6, 11.6, 1.2), WOOD_DARK))
	end
	for _, side in { -1, 1 } do
		ghost(box(side * 6.6, 21.6, 4, Vector3.new(0.5, 5.4, 5), AMBER, 0, NEON))
	end
	box(0, 31, -11, Vector3.new(7, 17, 8), WOOD, -0.45)
	box(0, 39.6, -17, Vector3.new(6.4, 6.6, 12), WOOD, -0.32)
	ghost(box(0, 37.6, -22.6, Vector3.new(6.8, 1.6, 1.8), GOLD, -0.32, STEEL))
	for i = 0, 4 do
		box(0, 43.6 - i * 4.2, -12.8 + i * 1.9, Vector3.new(2, 4.6, 4), WOOD_DARK, 0.4)
	end
	for _, side in { -1, 1 } do
		box(side * 2.2, 44.6, -13.6, Vector3.new(1.6, 4, 1.6), WOOD_DARK)
		ghost(box(side * 3.3, 41.2, -17.6, Vector3.new(0.5, 1.7, 1.9), SKY, 0, NEON))
	end
	box(0, 20, 14, Vector3.new(2.4, 13, 2.6), WOOD_DARK, -0.3)
end

-- Chariot of the sun, the sun itself rides in it.
function OlympusShapes.chariot(parent: Instance, frame: CFrame, radius: number)
	local s = radius / 14
	local root = Kit.look(parent, "olympus_chariot", frame, Vector3.one * s)
	local function box(x: number, y: number, z: number, size: Vector3, tint: Color3, turn: number?)
		local at = frame * CFrame.new(Vector3.new(x, y, z) * s) * CFrame.Angles(turn or 0, 0, 0)
		return part(root, size * s, at, tint, STEEL)
	end
	for _, side in { -1, 1 } do
		local hub = frame * CFrame.new(Vector3.new(side * 7.4, 5, 3) * s)
		Kit.tube(root, 1.2 * s, 5 * s, hub, GOLD, STEEL)
		ghost(Kit.tube(root, 1.4 * s, 3.9 * s, hub, INK, STEEL))
		for i = 0, 3 do
			local spoke = hub * CFrame.Angles(i * math.pi / 4, 0, 0)
			ghost(part(root, Vector3.new(1.7, 9, 0.8) * s, spoke, GOLD, STEEL))
		end
		box(side * 5.4, 9.4, 3, Vector3.new(1, 6, 10), WHITE)
		ghost(box(side * 5.6, 12.6, 3, Vector3.new(1.4, 1, 11), GOLD))
		-- Wings at the sides.
		for i = 0, 2 do
			local size = Vector3.new(0.7, 2, 8 - i * 1.6)
			local tint = if i == 1 then GOLD else WHITE
			ghost(box(side * 6.4, 10.4 + i * 1.9, 9 - i * 0.5, size, tint, 0.35 + i * 0.12))
		end
	end
	box(0, 6, 3, Vector3.new(11, 1.2, 10), GOLD)
	box(0, 9.6, -2, Vector3.new(11, 7, 1.2), ROYAL)
	ghost(box(0, 13.2, -2, Vector3.new(12, 1, 1.8), GOLD))
	box(0, 5.4, -7.6, Vector3.new(1, 1, 11), GOLD, -0.1)
	box(0, 5, -12.8, Vector3.new(8, 0.9, 0.9), GOLD)
	-- The sun with its rays.
	local middle = frame * CFrame.new(Vector3.new(0, 14.6, 3) * s)
	local core = ghost(part(root, Vector3.new(6, 6, 6) * s, middle, AMBER, NEON))
	ghost(part(root, Vector3.new(6, 6, 6) * s, middle * CFrame.Angles(0, 0, 0.785), AMBER, NEON))
	for i = 1, 8 do
		local ray = middle * CFrame.Angles(0, 0, i * math.pi / 4) * CFrame.new(0, 6.6 * s, 0)
		local long = if i % 2 == 0 then 4 else 2.6
		ghost(part(root, Vector3.new(1.1, long, 1.1) * s, ray, GOLD, STEEL))
	end
	Kit.light(core, AMBER, 40, 1.8)
end

-- Golden gate with a gable; `frame` is the middle between its pillars on the ground.
function OlympusShapes.gate(
	parent: Instance,
	frame: CFrame,
	span: number,
	height: number,
	thick: number,
	open: boolean? -- nothing between the pillars, so that it does not hide what is behind it
)
	local top = height * 0.74
	local whole = Vector3.new(span / 50, height / 38, 1)
	local root: Instance = if open then parent else Kit.look(parent, "olympus_gate", frame, whole)
	for _, side in { -1, 1 } do
		local foot = frame * CFrame.new(side * span / 2, 0, 0)
		if open then
			root = Kit.look(parent, "olympus_gatepost", foot, Vector3.new(1, height / 58, 1))
		end
		local wide = thick * 1.35
		part(root, Vector3.new(wide + 3, 3, wide + 3), foot * CFrame.new(0, 1.5, 0), MARBLE, STONE)
		part(root, Vector3.new(wide, top, wide), foot * CFrame.new(0, top / 2, 0), WHITE, STONE)
		for _, y in { 0.09, 0.5, 0.96 } do
			local band = Vector3.new(wide + 1, top * 0.035, wide + 1)
			ghost(part(root, band, foot * CFrame.new(0, top * y, 0), GOLD, STEEL))
		end
		-- Inlay that glows, on both fronts.
		for _, face in { -1, 1 } do
			for i, y in { 0.28, 0.72 } do
				local at = foot * CFrame.new(0, top * y, face * wide / 2)
				local tint = if i == 1 then SKY else AMBER
				ghost(part(root, Vector3.new(wide * 0.24, top * 0.3, 0.5), at, tint, NEON))
			end
		end
		-- Wing of the door: golden bars, wide open.
		local hinge = foot
			* CFrame.new(-side * wide / 2, 0, 0)
			* CFrame.Angles(0, -side * math.rad(118), 0)
		local reach = span * 0.2
		for i = 0, 3 do
			local bar = hinge * CFrame.new(-side * reach * i / 3, top * 0.36, 0)
			local tall = top * (0.72 - (i % 2) * 0.08)
			ghost(part(root, Vector3.new(0.9, tall, 0.9), bar, GOLD, STEEL))
		end
		for _, y in { 0.12, 0.6 } do
			local rail = hinge * CFrame.new(-side * reach / 2, top * y, 0)
			ghost(part(root, Vector3.new(reach, 1.2, 0.8), rail, GOLD, STEEL))
		end
		if open then
			local head = foot * CFrame.new(0, top, 0)
			local size = Vector3.new(thick * 2, 3, thick * 2)
			part(root, size, head * CFrame.new(0, 1.5, 0), MARBLE, STONE)
			local roof = head * CFrame.new(0, 3, 0)
			OlympusShapes.gable(root, roof, thick * 2.2, 5, thick * 2.2, ROYAL, SMOOTH)
			disc(root, thick * 0.8, 3, up(head.Position, 9), GOLD, STEEL)
			OlympusShapes.fire(root, up(head.Position, 10.8), thick * 0.7, 40)
		end
	end
	if open then
		return
	end
	local wide = span + thick * 2.6
	local lintel = frame * CFrame.new(0, top + height * 0.045, 0)
	part(root, Vector3.new(wide, height * 0.09, thick * 1.7), lintel, MARBLE, STONE)
	local strip = Vector3.new(wide + 0.6, height * 0.025, thick * 1.7 + 0.8)
	ghost(part(root, strip, lintel, ROYAL, SMOOTH))
	local roof = frame * CFrame.new(0, top + height * 0.09, 0)
	local rise = height * 0.17
	OlympusShapes.gable(root, roof, wide + 3, rise, thick * 1.8, WHITE, STONE)
	for _, face in { -1, 1 } do
		local z = face * thick * 0.93
		for _, side in { -1, 1 } do
			local low = roof * Vector3.new(side * (wide / 2 + 1.5), 0.5, z)
			ghost(beam(root, low, roof * Vector3.new(0, rise + 0.6, z), 1.5, GOLD, STEEL))
		end
		local sun = roof * CFrame.new(0, rise * 0.45, z) * CFrame.Angles(0, math.pi / 2, 0)
		ghost(Kit.tube(root, 0.9, rise * 0.3, sun, AMBER, NEON))
	end
	for _, x in { -0.5, 0, 0.5 } do
		local tip = roof * CFrame.new(x * (wide + 1), if x == 0 then rise else 0, 0)
		DesertShapes.pyramid(root, tip, thick * 0.6, height * 0.13, GOLD, STEEL)
	end
end

return table.freeze(OlympusShapes)
