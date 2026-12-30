--!strict
-- Jungle lab: an old temple that a giant tree has swallowed. Roots grip the walls, lianas hang down
-- to the entrance, and water falls from the roof.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local WOOD, GRASS, STONE = Enum.Material.Wood, Enum.Material.Grass, Enum.Material.Cobblestone
local NEON = Enum.Material.Neon
local BARK, ROOT = Color3.fromRGB(104, 68, 40), Color3.fromRGB(78, 50, 32)
local LEAF, MOSS = Color3.fromRGB(54, 150, 52), Color3.fromRGB(30, 100, 44)
local LIME, FLOWER = Color3.fromRGB(165, 255, 60), Color3.fromRGB(255, 70, 160)
local RUIN, WATER = Color3.fromRGB(122, 126, 104), Color3.fromRGB(70, 210, 255)
local TREE = v(0, 0, -5)

local function path(b: K.Brush, points: { Vector3 }, from: number, to: number, tint: Color3)
	for i = 1, #points - 1 do
		local share = (i - 1) / math.max(#points - 2, 1)
		W.bar(b, points[i], points[i + 1], from + (to - from) * share, tint, WOOD)
	end
end

-- Cloud of leaves out of flat blocks.
local function crown(b: K.Brush, at: Vector3, size: number, shift: number)
	local place = CFrame.new(at) * turn(0, shift * 31, 0)
	W.box(b, v(size, size * 0.3, size * 0.9), place, MOSS, GRASS)
	W.box(
		b,
		v(size * 0.8, size * 0.28, size * 0.95),
		place * c(0, size * 0.22, 0) * turn(0, 24, 0),
		LEAF,
		GRASS
	)
	W.box(
		b,
		v(size * 0.5, size * 0.25, size * 0.5),
		place * c(0, size * 0.43, 0),
		LEAF:Lerp(LIME, 0.3),
		GRASS
	)
end

local function liana(b: K.Brush, from: Vector3, long: number, blossom: Color3)
	local last = from
	for i = 1, 3 do
		local point = from
			+ v(math.sin(i * 1.9 + from.X) * 0.7, -long * i / 3, math.cos(i * 2.3) * 0.3)
		W.bar(b, last, point, 0.35, if i % 2 == 0 then LEAF else MOSS, GRASS)
		last = point
	end
	W.box(
		b,
		v(1.3, 0.3, 1.3),
		CFrame.new(from - v(0, long * 0.5, 0)) * turn(20, 30, 0),
		LEAF,
		GRASS
	)
	W.ball(b, 0.9, last, blossom)
end

local function tree(b: K.Brush)
	path(b, {
		TREE + v(0, 19, 0),
		TREE + v(1.4, 28, 0.5),
		TREE + v(-1, 37, -0.5),
		TREE + v(0.5, 46, 0),
	}, 9.5, 6, BARK)
	W.bar(b, TREE + v(2.6, 19, -2), TREE + v(0, 40, -2.4), 4.4, ROOT, WOOD)
	-- Branches with their own crowns.
	local tips = { v(-15, 45, -11), v(14, 48, -13), v(-13, 50, 8), v(15, 44, 6), v(0, 53, -16) }
	for i, tip in tips do
		path(b, { TREE + v(0, 38, 0), (TREE + v(0, 42, 0)):Lerp(tip, 0.5), tip }, 3.4, 2.2, BARK)
		crown(b, tip + v(0, 2.4, 0), 17 - i % 3 * 2, i)
	end
	crown(b, TREE + v(0, 53, 0), 23, 1)
	-- Glowing knothole, home of the fireflies.
	W.drum(b, 1.9, 0.6, CFrame.new(TREE + v(0, 29, -5.2)) * turn(90, 0, 0), K.BLACK, WOOD)
	W.drum(b, 1.3, 0.8, CFrame.new(TREE + v(0, 29, -5.2)) * turn(90, 0, 0), LIME, NEON)
	K.emit(b, TREE + v(0, 42, -8), {
		Name = "Fireflies",
		Texture = Kit.SPARKLE,
		Rate = 14,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1,
		Size = NumberSequence.new(0, 1.1),
		Color = ColorSequence.new(LIME, Color3.fromRGB(255, 240, 120)),
	})
	K.light(b, TREE + v(0, 38, -14), 60, 1.6, LIME)
end

-- Stone face of an old god above the sign.
local function mask(b: K.Brush, at: CFrame)
	W.box(b, v(9, 8, 2.4), at, RUIN, STONE)
	W.box(b, v(10.4, 1.8, 3), at * c(0, 4.4, 0), RUIN:Lerp(K.WHITE, 0.12), STONE)
	W.box(b, v(8.2, 0.9, 1.2), at * c(0, 2.2, -1.5), RUIN:Lerp(K.BLACK, 0.2), STONE)
	W.box(b, v(1.7, 2.6, 1.4), at * c(0, 0.6, -1.5), RUIN:Lerp(K.WHITE, 0.1), STONE)
	W.box(b, v(5.4, 1.7, 0.5), at * c(0, -2.3, -1.2), K.BLACK, STONE)
	for i = -2, 2 do
		W.box(b, v(0.7, 0.8, 0.5), at * c(i * 1.05, -1.8, -1.4), RUIN, STONE)
	end
	K.both(function(side)
		W.box(b, v(2.3, 1.3, 0.4), at * c(side * 2.4, 1, -1.2), K.BLACK, STONE)
		W.glow(b, v(1.3, 0.9, 0.5), at * c(side * 2.4, 1, -1.3), LIME)
		W.box(b, v(1.6, 4.4, 2), at * c(side * 5.1, 0.4, 0), RUIN:Lerp(K.BLACK, 0.15), STONE)
	end)
	W.box(b, v(6, 0.7, 2.8), at * c(-1.6, 5.4, 0), LEAF, GRASS)
end

local function build(b: K.Brush)
	K.clad(b, { RUIN, RUIN:Lerp(MOSS, 0.45), RUIN:Lerp(K.WHITE, 0.14) }, STONE, 5)
	W.box(b, v(40, 5, 32), c(0, 20, -8), RUIN, STONE)
	W.box(b, v(29, 4, 24), c(0, 24, -7), RUIN:Lerp(MOSS, 0.3), STONE)
	W.box(b, v(32, 0.8, 25), c(0, 22.6, -8), LEAF, GRASS)
	mask(b, c(0, 26.4, -32.4))
	tree(b)
	K.both(function(side)
		-- Roots over the roof and down the walls.
		path(b, {
			TREE + v(side * 3, 24, -3),
			v(side * 12, 25.5, -19),
			v(side * 20, K.roofAt(20) + 2, -30),
			v(side * 23.6, 14, -34.6),
			v(side * 22.4, 6, -34.4),
			v(side * 25.4, 0, -35),
		}, 4, 1.5, ROOT)
		path(b, {
			TREE + v(side * 3, 24, 2),
			v(side * 17, 24, 3),
			v(side * 27, 18.5, 6),
			v(side * 27.6, 8, 10),
			v(side * 27.2, 0, 13),
		}, 3.6, 1.4, BARK)
		path(b, {
			v(side * 27, 17.5, 8),
			v(side * 26.6, 18.6, 26),
			v(side * 26.8, 17.6, 44),
			v(side * 26.6, 19, 59),
		}, 2.4, 1.2, ROOT)
		for i = 0, 4 do
			crown(b, v(side * 27, 18.6 + i % 2, 16 + i * 10.5), 5.5 + i % 2 * 1.5, i)
		end
		-- Waterfall beside the entrance.
		local x = side * 17.4
		for i = -1, 1 do
			local fall = W.box(
				b,
				v(1.3, 17 - math.abs(i) * 0.7, 0.4),
				c(x + i * 1.25, 8.6, -34 - math.abs(i) * 0.12),
				if i == 0 then K.WHITE:Lerp(WATER, 0.4) else WATER,
				if i == 0 then NEON else Enum.Material.Glass
			)
			fall.Transparency = if i == 0 then 0.45 else 0.25
		end
		W.drum(b, 2.3, 0.3, c(x, 0.2, -34.4), WATER, NEON)
		W.particles(b, v(x, 0.6, -34.4), Kit.SMOKE, 6, 2, 3, WATER)
		W.box(b, v(5, 1.4, 2.4), c(x, 17.6, -33.6), MOSS, GRASS)
		-- Big leaves of ferns at the foot.
		for i = 0, 4 do
			W.box(
				b,
				v(1.1, 4.6, 0.25),
				c(side * 25, 0.2, -35.4) * turn(0, i * 72, 0) * turn(-42, 0, 0) * c(0, 2.3, 0),
				if i % 2 == 0 then LEAF else MOSS,
				GRASS
			)
		end
	end)
	for i = -4, 4 do
		local x = i * 3.1
		liana(b, v(x, 21.4, -34), 2.4 + math.abs(i) * 1.15, if i % 2 == 0 then FLOWER else LIME)
	end
	-- Stepping stones in moss.
	for i = 0, 4 do
		W.box(
			b,
			v(4.6, 0.06, 2.4),
			c(math.sin(i * 2) * 0.8, 0.5, -30 + i * 2.9) * turn(0, i * 23, 0),
			if i % 2 == 0 then MOSS else LEAF,
			GRASS
		)
	end
	K.panels(b, function(p, index)
		W.box(
			p,
			v(4.6, 4, 0.4),
			CFrame.identity,
			if index % 2 == 0 then RUIN else MOSS,
			if index % 2 == 0 then STONE else GRASS
		)
		local height = if index % 3 == 0 then 3 else 2
		W.box(p, v(4.8, 0.7, 0.8), c(0, 2, -0.3), LEAF, GRASS)
		W.box(p, v(0.6, height, 0.5), c(-1.2, 2 - height / 2, -0.35), LEAF, GRASS)
		W.ball(p, 0.7, v(1.1, 0.4 - index % 2, -0.4), if index % 2 == 0 then FLOWER else LIME)
	end)
end

return {
	dark = Color3.fromRGB(44, 58, 40),
	light = Color3.fromRGB(168, 172, 136),
	wall = STONE,
	plate = Enum.Material.WoodPlanks,
	glow = LIME,
	accent = FLOWER,
	theme = K.theme(BARK, ROOT, LIME, FLOWER, WOOD),
	build = build,
} :: K.Look
