--!strict
-- What makes the jungle dense: ferns, plants with huge leaves, bananas, orchids, slim trees, lianas
-- from tree to tree, light falling through the leaves and the green wall at the rim.
-- Except for trunks nobody can bump into any of it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JungleMap = require(ReplicatedStorage.Shared.Util.JungleMap)
local JungleShapes = require(script.Parent.JungleShapes)
local JungleThings = require(ReplicatedStorage.Shared.Util.JungleThings)
local Kit = require(script.Parent.Kit)
local WildShapes = require(script.Parent.WildShapes)

local JungleGreens = {}

local rgb = Color3.fromRGB
local V = Vector3.new

local EMERALD, LEAF, LIME = JungleShapes.EMERALD, JungleShapes.LEAF, JungleShapes.LIME
local TEAL, MOSS = JungleShapes.TEAL, JungleShapes.MOSS
local BARK, BARK_DARK = JungleShapes.BARK, JungleShapes.BARK_DARK
local PINK, VIOLET, ORANGE = JungleShapes.PINK, JungleShapes.VIOLET, JungleShapes.ORANGE
local GOLD, CYAN = JungleShapes.GOLD, JungleShapes.CYAN
local DEEP = rgb(20, 88, 58)
local SUN = rgb(255, 244, 170)

local WOOD, GRASS, NEON = Enum.Material.Wood, Enum.Material.LeafyGrass, Enum.Material.Neon

local RIM_STEPS = 28

local part, disc, tube = Kit.part, Kit.disc, Kit.tube
local ghost, up, blade = WildShapes.ghost, WildShapes.up, WildShapes.blade

-- Shaggy bush: a wide block, a tall one across it and a bright top.
function JungleGreens.bush(
	parent: Instance,
	foot: Vector3,
	size: number,
	turn: number,
	tint: Color3
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "jungle_bush", frame, Vector3.one * size / 9)
	local low = frame * CFrame.new(0, size * 0.24, 0) * CFrame.Angles(0.1, 0, 0.12)
	ghost(part(root, V(size, size * 0.62, size * 0.74), low, tint:Lerp(DEEP, 0.45), GRASS))
	local tall = frame * CFrame.new(size * 0.14, size * 0.4, size * 0.08)
	local turned = tall * CFrame.Angles(-0.14, 0.8, 0.1)
	ghost(part(root, V(size * 0.62, size * 0.8, size * 0.6), turned, tint, GRASS))
	local top = turned * CFrame.new(0, size * 0.4, 0) * CFrame.Angles(0.16, 0.5, 0)
	ghost(part(root, V(size * 0.46, size * 0.2, size * 0.5), top, tint:Lerp(LIME, 0.45), GRASS))
end

function JungleGreens.fern(
	parent: Instance,
	foot: Vector3,
	size: number,
	turn: number,
	count: number,
	tints: { Color3 }
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "jungle_fern", frame, Vector3.one * size / 2.4)
	WildShapes.fern(root, foot, size, turn, count, tints)
end

-- Leaves as wide as a door on thin stalks.
function JungleGreens.bigLeaf(
	parent: Instance,
	foot: Vector3,
	size: number,
	turn: number,
	count: number,
	tints: { Color3 }
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "jungle_bigleaf", frame, Vector3.one * size / 9.5)
	for i = 1, count do
		local out = CFrame.new(foot) * CFrame.Angles(0, turn + i / count * math.pi * 2, 0)
		local high = size * (0.6 + i % 3 * 0.26)
		local neck = out * V(0, high, -size * 0.34)
		local tip = out * V(0, high - size * 0.3, -size * 1.12)
		blade(root, foot, neck, 0.6, 0.6, EMERALD)
		blade(root, neck, tip, size * 0.62, 0.4, tints[i % #tints + 1])
	end
end

-- A thick stem with a bunch of bananas; stands in a circle of 3 studs.
function JungleGreens.banana(parent: Instance, foot: Vector3, height: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "jungle_banana", frame, Vector3.one * height / 18)
	disc(root, 1.5, height * 0.62, up(foot, height * 0.31), rgb(146, 168, 74), WOOD)
	local crown = up(foot, height * 0.6)
	for i = 1, 4 do
		local out = CFrame.new(crown) * CFrame.Angles(0, turn + i / 4 * math.pi * 2, 0)
		local bend = out * V(0, height * (0.32 + i % 2 * 0.12), -height * 0.26)
		local tip = out * V(0, height * (0.02 + i % 2 * 0.1), -height * 0.68)
		local tint = if i % 2 == 0 then LIME else LEAF
		blade(root, crown, bend, height * 0.1, 0.5, LEAF)
		blade(root, bend, tip, height * 0.22, 0.4, tint)
	end
	local bunch = CFrame.new(crown) * CFrame.Angles(0, turn, 0) * CFrame.new(0, -1.4, -2.2)
	ghost(part(root, V(2.4, 2.6, 2), bunch * CFrame.Angles(0.3, 0, 0), GOLD))
	ghost(part(root, V(1.1, 1.8, 1.1), bunch * CFrame.new(0, -2, 0.4), rgb(150, 40, 100)))
end

-- Two blossoms with a glowing middle on a bent stalk.
function JungleGreens.orchid(parent: Instance, frame: CFrame, tint: Color3)
	local root = Kit.look(parent, "jungle_orchid", frame)
	local neck = frame * V(0, 3, -1.8)
	blade(root, frame.Position, neck, 0.35, 0.35, LEAF)
	local bloom = CFrame.new(neck) * frame.Rotation * CFrame.Angles(-0.5, 0, 0)
	ghost(part(root, V(2.8, 1.2, 0.4), bloom, tint))
	ghost(part(root, V(1.2, 2.6, 0.45), bloom, tint:Lerp(Color3.new(1, 1, 1), 0.35)))
	ghost(part(root, V(0.7, 0.7, 0.8), bloom * CFrame.new(0, -0.2, -0.2), GOLD, NEON))
end

-- Slim tree on three roots like walls, with a crown in steps.
function JungleGreens.slimTree(
	parent: Instance,
	foot: Vector3,
	height: number,
	index: number,
	roots: number
)
	local wide = (height / 50 + 1) / 2
	local root = Kit.look(
		parent,
		"jungle_slim",
		CFrame.new(foot) * CFrame.Angles(0, index * 1.7, 0),
		V(wide, height / 50, wide)
	)
	local bark = if index % 3 == 0 then rgb(150, 128, 98) else BARK:Lerp(BARK_DARK, index % 2)
	disc(root, 1.8, height, up(foot, height / 2), bark, WOOD)
	for i = 1, roots do
		local high = height * (0.16 + i % 2 * 0.07)
		local at = CFrame.new(foot)
			* CFrame.Angles(0, i / roots * math.pi * 2 + index, 0)
			* CFrame.new(0, high / 2 - 0.3, -3.2)
		ghost(Kit.wedge(root, V(1.1, high, 3.6), at, bark, WOOD))
	end
	local low = if index % 2 == 0 then EMERALD else TEAL
	local high = if index % 5 == 2 then PINK elseif index % 3 == 0 then LIME else LEAF
	JungleShapes.pad(root, up(foot, height), height * (0.3 + index % 3 * 0.04), 2, low, high)
	if roots > 0 then
		local side = CFrame.Angles(0, index * 1.7, 0).LookVector
		JungleShapes.pad(root, up(foot + side * 6, height * 0.72), height * 0.19, 1, low, high)
	end
end

-- Hangs from tree to tree, moss and blossoms hang from it.
function JungleGreens.liana(parent: Instance, a: Vector3, b: Vector3, sag: number, index: number)
	local frame = CFrame.lookAt((a + b) / 2, b)
	local root = Kit.look(parent, "jungle_liana", frame, V(1, sag / 12, (b - a).Magnitude / 120))
	local pieces = 5
	local last = a
	for i = 1, pieces do
		local share = i / pieces
		local point = up(a:Lerp(b, share), -sag * 4 * share * (1 - share))
		ghost(
			Kit.beam(root, last, point, 1.3, if (i + index) % 2 == 0 then BARK_DARK else MOSS, WOOD)
		)
		if i == 2 or i == 3 then
			local bloom = if i == 2 then nil elseif index % 2 == 0 then PINK else ORANGE
			JungleShapes.vine(root, point, 8 + (index * 5 + i) % 9, LEAF, bloom)
		end
		last = point
	end
end

-- Sun through a hole in the leaves.
function JungleGreens.shaft(root: Instance, foot: Vector3, radius: number)
	local top = foot + V(-30, 78, -16)
	local frame = CFrame.lookAt((foot + top) / 2, top) * CFrame.Angles(0, math.pi / 2, 0)
	local ray = ghost(tube(root, (top - foot).Magnitude, radius, frame, SUN, NEON))
	ray.Transparency = 0.93
end

-- Small rotten trunk with mushrooms.
function JungleGreens.deadLog(parent: Instance, foot: Vector3, long: number, turn: number)
	local stand = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "jungle_deadlog", stand, Vector3.one * long / 12)
	local frame = CFrame.new(up(foot, 1.1)) * CFrame.Angles(0, turn, 0.05)
	ghost(tube(root, long, 1.6, frame, BARK_DARK, WOOD))
	ghost(tube(root, long + 0.2, 1.05, frame, rgb(204, 156, 100), WOOD))
	local moss = frame * CFrame.new(long * 0.1, 1.3, 0)
	ghost(part(root, V(long * 0.6, 0.8, 2.4), moss, MOSS, GRASS))
	for i = 1, 2 do
		local at = frame * V(long * (0.62 - i * 0.42), 1.9 + i * 0.4, 0.5)
		ghost(disc(root, 0.35, 1.6, at, rgb(240, 226, 200)))
		ghost(disc(root, 1.2, 0.6, up(at, 0.9), if i == 1 then ORANGE else CYAN, NEON))
	end
end

-- Plants between the roots of a giant tree, inside of the circle that is blocked anyway.
local function skirt(root: Instance, tree: JungleThings.Tree, index: number)
	local foot = JungleMap.ORIGIN + tree.at
	local function around(angle: number, distance: number): Vector3
		return foot + CFrame.Angles(0, angle + index, 0).LookVector * distance
	end
	local tint = if index % 3 == 0 then TEAL elseif index % 3 == 1 then EMERALD else MOSS
	JungleGreens.bush(root, around(4.4, 7.5), 9 + index % 3 * 1.5, index, tint)
	if tree.style == "palm" then
		return
	end
	if index % 2 == 0 then
		JungleGreens.bigLeaf(root, around(2.7, 6.5), 9, index, 3, { LIME, LEAF, TEAL })
	else
		JungleGreens.fern(root, around(0.6, 7), 11, index, 5, { LIME, LEAF, EMERALD })
	end
	if index % 3 ~= 2 then
		local flower = if index % 3 == 0 then VIOLET else PINK
		local angle = math.rad(tree.look) + 0.5
		local frame = CFrame.new(up(foot, tree.branch * 0.5))
			* CFrame.Angles(0, angle, 0)
			* CFrame.new(0, 0, -3.8)
		JungleGreens.orchid(root, frame, flower)
	end
end

-- Hedges, ferns, huge leaves and flowers in front of the cliffs, behind the last creature.
local function buildRim(root: Instance, rng: Random)
	local radius = JungleMap.RADIUS
	for i = 1, RIM_STEPS do
		local angle = i / RIM_STEPS * math.pi * 2
		local out = V(-math.sin(angle), 0, -math.cos(angle))
		local at = JungleMap.ORIGIN + out * (radius - 17)
		local open = (out * radius - JungleMap.LANDMARK.at).Magnitude > JungleMap.LANDMARK.radius
		if not open or JungleMap.isSafe(out * (radius - 17), 14) then
			continue
		end
		local turn = CFrame.new(at) * CFrame.Angles(0, angle, 0)
		local hedge = Kit.look(root, "jungle_hedge", turn * CFrame.Angles(0, math.pi, 0))
		for k = 0, 3 do
			-- Shaggy blocks of all heights, the front ones lower and brighter.
			local front = k % 2
			local high = if front == 1 then rng:NextNumber(6, 11) else rng:NextNumber(13, 22)
			local frame = turn
				* CFrame.new(k * 17 - 26 + rng:NextNumber(-4, 4), high * 0.42, front * 4 - 4)
				* CFrame.Angles(0.14, rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.16, 0.16))
			local tint = if (i + k) % 3 == 0 then TEAL else EMERALD
			tint = tint:Lerp(if front == 1 then LEAF else DEEP, rng:NextNumber(0.2, 0.8))
			ghost(part(hedge, V(rng:NextNumber(17, 24), high, 11), frame, tint, GRASS))
		end
		local place, size = turn * V(rng:NextNumber(-14, 14), 0, 6), rng:NextNumber(12, 16)
		if i % 2 == 0 then
			continue
		elseif i % 5 <= 1 then
			JungleGreens.bigLeaf(root, place, size, angle, 4, { LIME, LEAF, EMERALD })
		elseif i % 5 == 2 then
			JungleGreens.banana(root, place, size * 1.3, i)
		else
			JungleGreens.fern(root, place, size, i, 6, { ORANGE, PINK, LIME })
		end
	end
	for index, tree in JungleThings.RIM_TREES do
		JungleGreens.slimTree(root, JungleMap.ORIGIN + tree.at, tree.height, index, 0)
	end
end

function JungleGreens.build(root: Instance, rng: Random)
	local origin = JungleMap.ORIGIN
	buildRim(root, rng)
	for index, tree in JungleThings.TREES do
		skirt(root, tree, index)
	end
	for index, pair in JungleThings.LIANAS do
		local a, b = JungleThings.TREES[pair[1]], JungleThings.TREES[pair[2]]
		local from = up(origin + a.at, a.height * 0.86)
		local to = up(origin + b.at, b.height * 0.86)
		JungleGreens.liana(root, from, to, 9 + index % 3 * 3, index)
	end
	for index, at in JungleThings.SHAFTS do
		JungleGreens.shaft(root, origin + at, 5 + index % 3 * 1.5)
	end
end

return table.freeze(JungleGreens)
