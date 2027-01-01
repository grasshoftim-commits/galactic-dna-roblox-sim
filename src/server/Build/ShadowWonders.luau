--!strict
-- Riddles of the shadow planet: tentacles of something huge that lives below the world, stairs to
-- a door in the air, books that read themselves, a game of chess that nobody has finished, masks,
-- cages with captured lights, a cube that has burst, a whale that swims through the air and a
-- cursed hourglass. ShadowMap says where the solid ones are.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DetailKit = require(script.Parent.DetailKit)
local Kit = require(script.Parent.Kit)
local ShadowMap = require(ReplicatedStorage.Shared.Util.ShadowMap)
local ShadowShapes = require(script.Parent.ShadowShapes)

local ShadowWonders = {}

type Pen = DetailKit.Pen

local NIGHT, ROCK, STONE = ShadowShapes.NIGHT, ShadowShapes.ROCK, ShadowShapes.STONE
local PALE = ShadowShapes.PALE
local VIOLET, MAGENTA = ShadowShapes.VIOLET, ShadowShapes.MAGENTA
local GHOST, AMBER = ShadowShapes.GHOST, ShadowShapes.AMBER
local SKIN = Color3.fromRGB(82, 34, 122)
local SKIN_LIGHT = Color3.fromRGB(128, 58, 168)
local IRON = Color3.fromRGB(104, 96, 132)
local IVORY = Color3.fromRGB(232, 222, 250)
local WINE = Color3.fromRGB(150, 40, 96)
local TEAL = Color3.fromRGB(30, 122, 130)

local BASALT = Enum.Material.Basalt
local SLATE = Enum.Material.Slate
local STEEL = Enum.Material.Metal
local SMOOTH = Enum.Material.SmoothPlastic
local MARBLE = Enum.Material.Marble
local NEON = Enum.Material.Neon

local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles

-- Rises, bends to the front and rolls up at its tip; suckers glow on the inside.
local function buildTentacle(
	pen: Pen,
	long: number,
	thick: number,
	pieces: number,
	curl: number,
	solid: boolean
)
	local last = V(0, -thick * 0.4, 0)
	local step = long / pieces
	for i = 1, pieces do
		local share = i / pieces
		local bend = -0.32 + curl * share ^ 2.2 -- 0 is straight up
		local sway = math.sin(share * 5) * 0.16
		local way = V(sway, math.cos(bend), -math.sin(bend)).Unit
		local point = last + way * step * (1.25 - share * 0.5)
		local wide = thick * (1.06 - share * 0.84)
		local skin = if i % 2 == 0 then SKIN else SKIN_LIGHT
		local body =
			pen.bar(last - way * wide * 0.16, point + way * wide * 0.16, wide, skin, SMOOTH)
		body.CanCollide = solid and i <= pieces // 2
		-- Towards the inside of the bend.
		local inside = V(0, -math.sin(bend), -math.cos(bend))
		if i > 1 then
			local middle = (last + point) / 2 + inside * wide * 0.52
			local sucker = CFrame.lookAt(middle, middle + inside, way)
			pen.wheel(
				wide * 0.34,
				wide * 0.16,
				sucker,
				if i % 3 == 0 then VIOLET else MAGENTA,
				NEON
			)
		end
		if i % 3 == 2 then
			-- Fin on its back.
			local back = (last + point) / 2 - inside * wide * 0.62
			local fin = CFrame.lookAt(back, back + inside, way)
			pen.wedge(V(wide * 0.2, wide * 0.8, wide * 0.6), fin, NIGHT, BASALT)
		end
		last = point
	end
end

-- One has broken through the ground close to the way.
local function buildBreach(pen: Pen, radius: number, height: number)
	pen.drum(radius * 0.9, 0.3, C(0, 0.1, 0), MAGENTA, NEON)
	pen.drum(radius * 0.7, 0.4, C(0, 0.12, 0), NIGHT, BASALT)
	buildTentacle(pen, height * 1.35, radius * 0.95, 8, 4, true)
	for i = 1, 6 do
		local slab = turn(0, i * 1.05, 0) * C(0, 1, -radius * 0.86) * turn(0.75, 0.2, 0)
		local tint = if i % 2 == 0 then ROCK else STONE
		pen.solid(V(radius * 0.8, 1.6, radius * 0.56), slab, tint, SLATE)
	end
end

-- Winds around a broken column up to a door that stands in the air.
local function buildStairs(pen: Pen, radius: number, height: number)
	pen.drum(radius * 0.96, 1.2, C(0, 0.6, 0), ROCK, BASALT).CanCollide = true
	pen.drum(radius * 0.7, 0.3, C(0, 1.3, 0), VIOLET, NEON)
	local column = height * 0.4
	pen.drum(2.6, column, C(0, column / 2, 0), NIGHT, BASALT).CanCollide = true
	pen.drum(2.8, 0.8, C(0, column * 0.6, 0), GHOST, NEON)
	pen.spike(5, 6, C(0, column, 0) * turn(0, 0.4, 0.1), ROCK, BASALT)
	local steps = 13
	for i = 1, steps do
		local share = i / steps
		local at = turn(0, -i * 0.5, 0) * C(0, 1 + share * height * 0.62, -radius * 0.62)
		local loose = if i % 5 == 0 then turn(0.12, 0, 0.16) else CFrame.identity
		local slab = V(3.4, 1, radius * 0.7)
		-- The first ones can be climbed.
		local tread = pen.solid(slab, at * loose, if i % 2 == 0 then STONE else ROCK, SLATE)
		tread.CanCollide = i < 6
		if i % 2 == 0 then
			pen.glow(V(3.5, 0.3, 0.4), at * loose * C(0, 0.2, -radius * 0.35), VIOLET)
		end
	end
	local door = turn(0, -(steps + 1.2) * 0.5, 0) * C(0, height * 0.66, -radius * 0.5)
	pen.block(V(9, 1.4, 5), door, STONE, SLATE)
	for _, side in { -1, 1 } do
		pen.block(V(1.4, 12, 1.8), door * C(side * 3.4, 6.4, 0), NIGHT, BASALT)
		pen.block(
			V(5, 1.4, 1.8),
			door * C(side * 1.8, 13.4, 0) * turn(0, 0, side * -0.5),
			NIGHT,
			BASALT
		)
	end
	local light = pen.glow(V(5.4, 11.4, 0.5), door * C(0, 6.4, 0.2), GHOST)
	light.Transparency = 0.15
	pen.glow(V(3, 8.6, 0.8), door * C(0, 5.4, 0.2), IVORY)
	pen.block(V(3, 11, 0.5), door * C(-4.6, 6.2, -1.6) * turn(0, 0.9, 0), WINE, SLATE)
	Kit.light(light, GHOST, 40, 2.4)
	local dust = pen.glow(V(7, 0.3, 3), door * C(0, 1, 0), GHOST)
	DetailKit.sparkle(dust, IVORY, GHOST, 1.2, 8, 6, -1, 40)
end

-- Pile of giant books, an open one floats above it.
local function buildBooks(pen: Pen, index: number)
	local covers = { WINE, TEAL, SKIN_LIGHT, NIGHT }
	local y = 0
	for i = 1, 4 do
		local wide, tall = 11.5 - i * 1.2, 2.2 + i % 2 * 0.7
		local at = C(i % 2 - 0.5, y + tall / 2, 0) * turn(0, i * 1.1, 0)
		pen.solid(V(wide, tall, wide * 0.74), at, covers[(i + index) % 4 + 1], SMOOTH)
		-- Pages show on three sides.
		pen.block(V(wide - 0.4, tall * 0.62, wide * 0.76), at * C(0.6, 0, 0), IVORY, SMOOTH)
		pen.block(V(0.8, tall + 0.1, wide * 0.77), at * C(-wide * 0.36, 0, 0), AMBER, STEEL)
		y += tall
	end
	local open = C(0, y + 5.4, 0) * turn(-0.5, 0, 0.08)
	for _, side in { -1, 1 } do
		local leaf = open * C(side * 3.2, 0.4, 0) * turn(0, 0, side * 0.24)
		pen.block(V(6.6, 0.5, 8.6), leaf * C(0, -0.5, 0), WINE, SMOOTH)
		pen.block(V(6.2, 0.7, 8), leaf, IVORY, SMOOTH)
		for i = 0, 2 do
			local line = leaf * C(0, 0.4, -2 + i * 1.8)
			pen.glow(
				V(if i == 2 then 2.6 else 4.4, 0.2, 0.5),
				line,
				if side < 0 then MAGENTA else VIOLET
			)
		end
		-- Pages have come loose.
		local page = open * C(side * 5.4, 4 - side, 2) * turn(0.6, side, side * 0.8)
		pen.block(V(3, 0.15, 4), page, IVORY, SMOOTH)
	end
	local glow = pen.glow(V(5, 0.2, 5), open * C(0, 1, 0), MAGENTA)
	glow.Transparency = 0.7
	Kit.light(glow, MAGENTA, 30, 2)
	DetailKit.sparkle(glow, IVORY, MAGENTA, 1, 8, 7, -2, 30)
	for i = 0, 1 do
		-- Candles.
		local at = C(6.4, 0, -3 + i * 2.6)
		pen.drum(0.7, 3 + i * 1.6, at * C(0, 1.5 + i * 0.8, 0), IVORY, SMOOTH)
		pen.glow(V(0.6, 1.2, 0.6), at * C(0, 3.7 + i * 1.6, 0) * turn(0, 0.7, 0), AMBER)
	end
end

-- Ivory rook and knight against a dark king who has already fallen.
local function buildChess(pen: Pen)
	for x = -1, 1 do
		for z = -1, 1 do
			local light = (x + z) % 2 == 0
			local tile = C(x * 7, 0.2 + (x * z) * 0.06, z * 7) * turn(0, x * z * 0.03, 0)
			pen.block(V(6.7, 0.5, 6.7), tile, if light then PALE else NIGHT, MARBLE)
		end
	end
	local function foot(at: CFrame, tint: Color3, glow: Color3)
		pen.drum(3, 1.4, at * C(0, 0.9, 0), tint, MARBLE).CanCollide = true
		pen.drum(2.5, 0.5, at * C(0, 1.8, 0), glow, NEON)
		pen.drum(2.3, 1, at * C(0, 2.4, 0), tint, MARBLE)
	end
	local rook = C(-7, 0, 0)
	foot(rook, IVORY, GHOST)
	pen.drum(1.7, 9, rook * C(0, 7, 0), IVORY, MARBLE).CanCollide = true
	pen.drum(2.6, 2, rook * C(0, 12, 0), IVORY, MARBLE)
	for i = 1, 5 do
		local tooth = rook * turn(0, i * math.pi * 0.4, 0) * C(0, 13.8, -2)
		pen.block(V(1.4, 1.8, 1), tooth, IVORY, MARBLE)
	end
	local knight = C(7, 0, -7) * turn(0, 0.5, 0)
	foot(knight, IVORY, GHOST)
	pen.solid(V(2.6, 8, 3.4), knight * C(0, 6.4, 0.4) * turn(0.2, 0, 0), IVORY, MARBLE)
	pen.block(V(2.4, 3.4, 5.6), knight * C(0, 10.6, -1.8) * turn(0.35, 0, 0), IVORY, MARBLE)
	pen.block(V(2, 2.4, 2.4), knight * C(0, 9, -4.6) * turn(0.35, 0, 0), PALE, MARBLE)
	pen.block(V(0.9, 9, 1.4), knight * C(0, 8.4, 2.8) * turn(0.2, 0, 0), WINE, SMOOTH)
	for _, side in { -1, 1 } do
		pen.glow(V(0.3, 0.8, 0.9), knight * C(side * 1.3, 11.2, -2.4), GHOST)
		pen.wedge(V(0.7, 2, 1), knight * C(side * 0.8, 13.2, -0.2), IVORY, MARBLE)
	end
	local king = C(1, 2.6, 6) * turn(0, 0.4, 0) * turn(0, 0, math.pi / 2 - 0.08)
	foot(king * C(0, -8, 0), NIGHT, MAGENTA)
	pen.drum(1.7, 9, king * C(0, -1.4, 0), NIGHT, MARBLE).CanCollide = true
	pen.drum(2.5, 1.2, king * C(0, 3.4, 0), NIGHT, MARBLE)
	pen.drum(2.1, 2.6, king * C(0, 5.2, 0), NIGHT, MARBLE)
	pen.glow(V(0.8, 4, 0.8), king * C(0, 8.4, 0), MAGENTA)
	pen.glow(V(2.6, 0.8, 0.8), king * C(0, 8.8, 0), MAGENTA)
end

-- Mask of an old theatre, half of it smiles and half of it is dark.
local function buildMask(pen: Pen, height: number)
	local s = height / 17
	local face = C(0, 7.4 * s, 0) * turn(-0.24, 0, -0.16)
	local function at(x: number, y: number, z: number): CFrame
		return face * C(V(x, y, z) * s)
	end
	for _, side in { -1, 1 } do
		local tint = if side < 0 then IVORY else NIGHT
		local glow = if side < 0 then MAGENTA else GHOST
		pen.solid(
			V(5.6, 12, 2.6) * s,
			at(side * 2.8, 1.6, 0) * turn(0, side * 0.28, 0),
			tint,
			MARBLE
		)
		local cheek = at(side * 2.2, -5.4, 0) * turn(0, side * 0.28, side * 0.42)
		pen.block(V(4.8, 5, 2.4) * s, cheek, tint, MARBLE)
		-- Eye like a crescent, brow, and half of the mouth.
		pen.glow(
			V(3, 1.1, 0.6) * s,
			at(side * 2.9, 2.8, -1.5) * turn(0, side * 0.28, side * -0.3),
			glow
		)
		local brow = at(side * 3, 5, -1.6)
			* turn(0, side * 0.28, side * (if side < 0 then 0.3 else -0.4))
		pen.block(V(4, 0.9, 0.9) * s, brow, if side < 0 then WINE else VIOLET, SMOOTH)
		local lip = at(side * 1.7, -3.8, -1.8)
			* turn(0, side * 0.28, side * (if side < 0 then 0.45 else -0.45))
		pen.glow(V(3.6, 1, 0.6) * s, lip, glow)
		-- Feathers.
		for i = 0, 2 do
			local plume = at(side * (1.4 + i * 1.9), 7.6, 0.6) * turn(0, 0, side * (-0.1 - i * 0.3))
			local size = V(1.6, 6.4 - i, 0.6) * s
			pen.block(size, plume * C(0, size.Y / 2, 0), if i == 1 then AMBER else WINE, SMOOTH)
		end
	end
	pen.wedge(V(1.4, 4.4, 1.6) * s, at(0, 0, -2) * turn(0, math.pi, 0), PALE, MARBLE)
	pen.block(V(2, 2, 1) * s, at(0, 7.6, -1.6) * turn(0, 0, 0.785), VIOLET, NEON)
	for i = 1, 4 do
		local rock = C((i - 2.5) * 4 * s, 0.6, (i % 2 * 2 - 1) * 1.6) * turn(0.4, i, 0.2)
		pen.block(V(5, 2.6, 4) * s, rock, if i % 2 == 0 then ROCK else NIGHT, BASALT)
	end
end

-- Cage on a bent post; the light in it wants to get out.
local function buildCage(pen: Pen, height: number)
	pen.solid(V(5, 1.4, 5), C(0, 0.7, 0), ROCK, BASALT)
	pen.solid(V(1.4, height * 0.9, 1.4), C(1.6, height * 0.45, 0), NIGHT, STEEL)
	pen.bar(V(1.6, height * 0.88, 0), V(-0.4, height, 0), 1.2, NIGHT, STEEL)
	pen.bar(V(-0.4, height, 0), V(-3, height * 0.94, 0), 0.9, NIGHT, STEEL)
	local top = V(-3, height * 0.94, 0)
	pen.bar(top, top - V(0, 2.4, 0), 0.4, IRON, STEEL)
	local cage = C(top - V(0, 6, 0)) * turn(0.06, 0.4, 0.1)
	pen.drum(2.6, 0.7, cage * C(0, -3.2, 0), IRON, STEEL)
	pen.drum(2.6, 0.5, cage * C(0, 2.8, 0), IRON, STEEL)
	pen.spike(4.2, 2.4, cage * C(0, 3, 0), NIGHT, STEEL)
	for i = 1, 6 do
		local bar = cage * turn(0, i / 6 * math.pi * 2, 0) * C(0, -0.2, -2.3)
		pen.block(V(0.35, 6, 0.35), bar, IRON, STEEL)
	end
	local soul = pen.ball(V(2.4, 3, 2.4), cage * C(0, -0.4, 0), GHOST, NEON)
	for _, side in { -1, 1 } do
		pen.block(V(0.4, 0.7, 0.3), cage * C(side * 0.5, -0.1, -1.15), NIGHT, SMOOTH)
	end
	Kit.light(soul, GHOST, 30, 1.8)
	DetailKit.sparkle(soul, IVORY, GHOST, 0.7, 5, 4, -1, 180)
end

-- A riddle as large as a house: a cube that has burst and floats on its corner. One can walk below.
local function buildCube(pen: Pen)
	pen.drum(11.2, 1.9, C(0, 0.95, 0), ROCK, BASALT).CanCollide = true
	for i = 0, 2 do
		-- Thorns around it.
		pen.solid(
			V(2.6, 8, 2.6),
			turn(0, -math.rad(i * 120 + 30), 0) * C(0, 4, -10.4),
			NIGHT,
			BASALT
		)
	end
	local cube = C(0, 23, 0) * turn(math.pi / 4, 0, 0) * turn(0, 0, 0.6155)
	pen.solid(V(16, 16, 16), cube, NIGHT, BASALT)
	local core = pen.glow(V(9, 9, 9), cube, MAGENTA)
	Kit.light(core, MAGENTA, 46, 2.2)
	DetailKit.sparkle(core, IVORY, MAGENTA, 1.2, 9, 8, -1, 180)
end

-- A whale swims through the air and carries a tower. Floating stones lead up to its back.
local function buildWhale(pen: Pen)
	local body = C(0, 20, 0) * turn(-0.105, 0, 0)
	pen.solid(V(14, 11, 20), body * C(0, 0, -7), ROCK, SMOOTH)
	pen.solid(V(9, 8, 10), body * C(0, 1.8, 8), ROCK, SMOOTH)
	pen.solid(V(4, 4, 9), body * C(0, 3.6, 17), NIGHT, SMOOTH)
	pen.solid(V(4, 7, 4), body * C(0, 9.6, -3.4), NIGHT, BASALT)
	local steps =
		{ V(11, 2, -7), V(13.4, 6.4, -1), V(12.6, 11, 5), V(10.4, 16, 10), V(8, 20.6, 14) }
	for _, step in steps do
		pen.drum(2.8, 1.2, C(step), STONE, SLATE).CanCollide = true
	end
	local belly = pen.glow(V(6, 0.6, 10), body * C(0, -6.8, -7), VIOLET)
	Kit.light(belly, VIOLET, 40, 2)
	DetailKit.sparkle(belly, IVORY, GHOST, 1, 7, 5, -1, 60)
end

-- Cursed hourglass: its sand runs upwards.
local function buildHourglass(pen: Pen)
	for _, y in { 1.9, 40.1 } do
		pen.drum(9.2, 3.8, C(0, y, 0), ROCK, BASALT).CanCollide = true
	end
	for i = 0, 2 do
		local side = turn(0, -math.rad(i * 120 + 10), 0)
		pen.solid(V(2.4, 17, 2.4), side * C(0, 12, -8.4), NIGHT, BASALT)
	end
	pen.drum(5, 34, C(0, 21, 0), SKIN, SMOOTH).CanCollide = true
	for _, y in { 12.2, 29.8 } do
		local glass = pen.ball(V(13, 18, 13), C(0, y, 0), PALE, Enum.Material.Glass)
		glass.Transparency = 0.78
		glass:SetAttribute("Keep", true)
	end
	local stream = pen.glow(V(1, 15, 1), C(0, 19, 0), MAGENTA)
	Kit.light(stream, MAGENTA, 38, 2)
	DetailKit.sparkle(stream, IVORY, MAGENTA, 0.8, 8, 6, -1, 20)
end

-- Throne of a king whom nobody has ever seen; his crown floats over the seat.
local function buildThrone(pen: Pen)
	pen.solid(V(22, 2.4, 21), C(0, 1.2, 0), ROCK, BASALT)
	pen.solid(V(17, 4, 16), C(0, 4.4, 1), STONE, SLATE)
	pen.solid(V(10, 6, 8), C(0, 9, 1.4), NIGHT, BASALT)
	pen.solid(V(11, 20, 2.6), C(0, 20, 5.4), ROCK, BASALT)
	pen.glow(V(6, 1.2, 6), C(0, 22.4, -0.6), AMBER)
end

-- Model of a sky that is gone: its sun has burnt out, the planets still wait on broken rings.
local function buildOrrery(pen: Pen)
	pen.drum(10.6, 2.4, C(0, 1.2, 0), ROCK, BASALT).CanCollide = true
	pen.drum(7.6, 2, C(0, 3.3, 0), STONE, SLATE).CanCollide = true
	pen.drum(3, 20, C(0, 14, 0), NIGHT, BASALT).CanCollide = true
	local sun = pen.ball(V(9, 9, 9), C(0, 29, 0), NIGHT, SMOOTH)
	Kit.light(sun, MAGENTA, 40, 2)
	DetailKit.sparkle(sun, MAGENTA, AMBER, 0.8, 6, 9, 0, 180)
end

-- Giant moth that drinks the light out of a crystal.
local function buildMoth(pen: Pen)
	pen.drum(4, 20, C(0, 10, 0), ROCK, BASALT).CanCollide = true
	pen.drum(8, 5, C(0, 2.5, 0), STONE, SLATE).CanCollide = true
	local drop = pen.ball(V(4, 5, 4), C(0, 22.4, -3.4), GHOST, NEON)
	Kit.light(drop, GHOST, 36, 2)
	DetailKit.sparkle(drop, GHOST, IVORY, 0.7, 6, 5, -1, 60)
	for _, side in { -1, 1 } do
		pen.block(V(16, 0.8, 16), C(side * 10, 28, 1) * turn(-0.66, 0, side * 0.35), SKIN, SMOOTH)
	end
end

-- Kinds of ShadowMap that are built here.
local BUILDERS: { [string]: (pen: Pen, thing: ShadowMap.Thing, index: number) -> () } = {
	tentacle = function(pen, thing)
		buildBreach(pen, thing.radius, thing.height)
	end,
	stairs = function(pen, thing)
		buildStairs(pen, thing.radius, thing.height)
	end,
	books = function(pen, _, index)
		buildBooks(pen, index)
	end,
	chess = buildChess,
	mask = function(pen, thing)
		buildMask(pen, thing.height)
	end,
	cage = function(pen, thing)
		buildCage(pen, thing.height)
	end,
	cube = buildCube,
	whale = buildWhale,
	hourglass = buildHourglass,
	throne = buildThrone,
	orrery = buildOrrery,
	moth = buildMoth,
}

-- The largest tentacles rise behind the cliffs, far outside.
local function buildHorizon(root: Instance)
	local origin, radius = ShadowMap.map.ORIGIN, ShadowMap.map.RADIUS
	local arms = {
		{ angle = 35, long = 370, thick = 48, curl = 4.2 },
		{ angle = -33, long = 330, thick = 43, curl = 3.8 },
		{ angle = 62, long = 270, thick = 37, curl = 4.6 },
		{ angle = -64, long = 320, thick = 42, curl = 4.4 },
	}
	for _, arm in arms do
		-- Every one bends towards the middle of the planet.
		local at = turn(0, math.rad(arm.angle), 0)
			* C(0, -10, -(radius + 70))
			* turn(0, math.pi + math.rad(arm.angle * 0.4), 0)
		local frame = C(origin) * at
		local size = V(arm.thick / 48, arm.long / 370, arm.long / 370)
		local pen = DetailKit.pen(Kit.look(root, "shadow_arm", frame, size), frame)
		buildTentacle(pen, arm.long, arm.thick, 11, arm.curl, false)
	end
end

function ShadowWonders.build(root: Instance)
	buildHorizon(root)
end

-- How tall the things out of Shared.WorldPlates are; the others keep their size.
local HEIGHTS: { [string]: number } = {
	tentacle = 46,
	mask = 17,
	cage = 20,
	throne = 41,
	orrery = 40,
	moth = 35,
}

-- Returns whether it knows this kind of thing.
function ShadowWonders.thing(
	root: Instance,
	frame: CFrame,
	thing: ShadowMap.Thing,
	index: number
): boolean
	local build = BUILDERS[thing.kind]
	if not build then
		return false
	end
	local scale = thing.height / (HEIGHTS[thing.kind] or thing.height)
	local look = Kit.look(root, `shadow_{thing.kind}`, frame, Vector3.one * scale)
	build(DetailKit.pen(look, frame), thing, index)
	return true
end

return table.freeze(ShadowWonders)
