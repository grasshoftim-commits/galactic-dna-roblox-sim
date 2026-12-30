--!strict
-- Stadium lab: stands full of seats around a pitch on the roof, four floodlights, a turning video
-- cube, a scoreboard, a hoop with a basketball and a huge trophy.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local PLASTIC, METAL, NEON = Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Neon
local BLUE, ORANGE = Color3.fromRGB(30, 105, 225), Color3.fromRGB(255, 130, 30)
local WHITE, GREEN = Color3.fromRGB(240, 244, 250), Color3.fromRGB(56, 168, 66)
local STEEL, GOLD = Color3.fromRGB(150, 160, 178), Color3.fromRGB(255, 196, 50)
local LED = Color3.fromRGB(255, 220, 90)
local MIDDLE = -10

local function floodlight(b: K.Brush, foot: Vector3, height: number)
	local top = foot + v(0, height, 0)
	for _, x in { -0.8, 0.8 } do
		W.bar(b, foot + v(x * 1.6, 0, 0), top + v(x * 0.6, 0, 0), 0.6, STEEL, METAL)
	end
	for i = 1, 4 do
		local y = height * i / 5
		W.bar(b, foot + v(-1.1, y, 0), foot + v(1.1, y - 2, 0), 0.35, STEEL, METAL)
	end
	-- Turned to the pitch and a bit down.
	local face = CFrame.lookAt(top + v(0, 2.6, 0), v(0, 24, MIDDLE))
	W.box(b, v(8.4, 6.4, 1), face, K.BLACK, METAL)
	for row = -1, 1, 2 do
		for column = -1, 1 do
			W.drum(
				b,
				0.95,
				0.4,
				face * c(column * 2.6, row * 1.5, -0.6) * turn(90, 0, 0),
				K.WHITE,
				NEON
			)
		end
	end
	K.light(b, (face * c(0, 0, -5)).Position, 50, 1.2, K.WHITE)
end

local function screen(b: K.Brush, place: CFrame, size: Vector3, text: string, tint: Color3)
	Kit.text(W.box(b, size, place, K.BLACK, PLASTIC), text, tint)
end

-- Rows of seats that rise outwards from the pitch.
local function stand(b: K.Brush, at: CFrame, long: number, rows: number)
	for i = 1, rows do
		local place = at * c(0, i * 2 - 1, i * 2.4)
		W.box(b, v(long, 2, 2.5), place, STEEL, Enum.Material.Concrete)
		local blocks = math.max(2, math.round(long / 9))
		for j = 1, blocks do
			local x = (j - (blocks + 1) / 2) * long / blocks
			local tint = if (i + j) % 3 == 0 then WHITE elseif (i + j) % 3 == 1 then BLUE else ORANGE
			W.box(b, v(long / blocks - 0.7, 0.9, 1.1), place * c(x, 1.4, 0.4), tint, PLASTIC)
		end
	end
end

local function trophy(b: K.Brush, at: CFrame, s: number)
	local function drum(radius: number, tall: number, y: number, tint: Color3)
		W.drum(b, radius * s, tall * s, at * c(0, y * s, 0), tint, METAL)
	end
	drum(1.7, 1, 0.5, K.BLACK)
	drum(1.3, 0.5, 1.25, GOLD)
	drum(0.45, 1.8, 2.2, GOLD)
	drum(1.1, 0.7, 3.2, GOLD)
	drum(1.7, 1, 4, GOLD)
	drum(2, 1.6, 5.2, GOLD)
	drum(2.2, 0.35, 6.1, WHITE)
	for _, side in { -1, 1 } do
		local points = {
			v(side * 1.8, 5.8, 0),
			v(side * 3.2, 5.6, 0),
			v(side * 3, 4.2, 0),
			v(side * 1.5, 3.7, 0),
		}
		for i = 1, 3 do
			W.bar(b, at * (points[i] * s), at * (points[i + 1] * s), 0.4 * s, GOLD, METAL)
		end
	end
end

local function hoop(b: K.Brush, at: CFrame, s: number)
	W.box(b, v(7, 5, 0.5) * s, at, WHITE, PLASTIC)
	for _, x in { -1, 1 } do
		W.box(b, v(0.3, 2, 0.6) * s, at * CFrame.new(v(x * 1.3, -0.8, 0) * s), ORANGE, PLASTIC)
	end
	W.box(b, v(2.9, 0.3, 0.6) * s, at * CFrame.new(v(0, 0.2, 0) * s), ORANGE, PLASTIC)
	local ring = at * CFrame.new(v(0, -1.9, -2) * s)
	W.ring(b, ring, 1.5 * s, 12, 0.28 * s, ORANGE, NEON)
	for i = 0, 5 do
		local a = turn(0, i * 60, 0) * v(0, 0, -1.4 * s)
		local z = turn(0, i * 60 + 30, 0) * v(0, -2 * s, -0.9 * s)
		W.bar(b, ring * a, ring * z, 0.13 * s, K.WHITE, PLASTIC)
	end
end

local function basketball(b: K.Brush, at: CFrame, size: number)
	W.ball(b, size, at.Position, ORANGE, PLASTIC)
	for i = 0, 1 do
		W.drum(b, size / 2 + 0.05, 0.16, at * turn(90 * i, 0, 0), K.BLACK, PLASTIC)
	end
	W.drum(b, size / 2 + 0.05, 0.16, at * turn(0, 0, 90), K.BLACK, PLASTIC)
end

local function build(b: K.Brush)
	K.clad(b, { WHITE, BLUE, WHITE }, PLASTIC, 5)
	-- The bowl: pitch, stands on three sides, the front stays open to the avenue.
	W.box(b, v(44, 3, 42), c(0, 21, MIDDLE - 1), STEEL, Enum.Material.Concrete)
	W.box(b, v(26, 0.4, 32), c(0, 22.7, MIDDLE - 4), GREEN, Enum.Material.Grass)
	for i = 0, 2 do
		W.box(
			b,
			v(26, 0.42, 4),
			c(0, 22.72, -26 + i * 10.6),
			GREEN:Lerp(K.WHITE, 0.18),
			Enum.Material.Grass
		)
	end
	W.box(b, v(26, 0.1, 0.5), c(0, 23, MIDDLE - 4), K.WHITE, PLASTIC)
	W.ring(b, c(0, 22.95, MIDDLE - 4), 4.5, 14, 0.4, K.WHITE, PLASTIC)
	stand(b, c(0, 22, 0.5), 30, 5)
	stand(b, c(-12.5, 22, MIDDLE - 3) * turn(0, -90, 0), 30, 4)
	stand(b, c(12.5, 22, MIDDLE - 3) * turn(0, 90, 0), 30, 4)
	for _, x in { -23, 23 } do
		floodlight(b, v(x, 18, -29), 26)
		floodlight(b, v(x, 18, 10), 30)
	end
	trophy(b, c(0, 22.9, -27), 1.5)

	-- Scoreboard on top of the rear stand, the video cube turns over the pitch.
	W.box(b, v(26, 11, 1.2), c(0, 40.4, 12.6), K.BLACK, METAL)
	screen(b, c(0, 42.4, 11.8), v(24, 4, 0.4), "HEIM  3 : 2  GAST", LED)
	screen(b, c(0, 37.6, 11.8), v(24, 3, 0.4), "TOOOR!", Color3.fromRGB(90, 255, 130))
	for _, y in { 35, 46.2 } do
		W.glow(b, v(26.6, 0.5, 1.6), c(0, y, 12.4), ORANGE)
	end
	for _, x in { -9, 9 } do
		W.box(b, v(1.4, 6, 1.2), c(x, 33, 12.8), STEEL, METAL)
	end
	W.spin(b, c(0, 35.5, MIDDLE - 3), 0.4, function(inner)
		W.box(inner, v(7, 5, 7), CFrame.identity, K.BLACK, METAL)
		for i = 0, 3 do
			local face = turn(0, i * 90, 0) * c(0, 0, -3.6)
			screen(inner, face, v(6.4, 4.2, 0.2), if i % 2 == 0 then "TOR!" else "3 : 2", LED)
		end
		for _, y in { -2.7, 2.7 } do
			W.glow(inner, v(7.6, 0.4, 7.6), c(0, y, 0), BLUE)
		end
	end)
	for _, x in { -1, 1 } do
		W.bar(b, v(x * 2, 38, MIDDLE - 3), v(x * 21, 45, MIDDLE - 3), 0.2, STEEL, METAL)
	end

	K.both(function(side)
		-- Corner flags and light strips.
		for _, z in { -29.5, 1 } do
			W.drum(b, 0.12, 4, c(side * 12.6, 24.6, z), WHITE)
			W.box(b, v(2, 1.2, 0.1), c(side * 13.6, 26, z), ORANGE, Enum.Material.Fabric)
		end
		-- Pennants around the enclosure.
		for i = 0, 7 do
			local z = 16 + i * 6.4
			local tint = if i % 3 == 0 then ORANGE elseif i % 3 == 1 then BLUE else WHITE
			W.box(b, v(0.2, 4.4, 3.2), c(side * 26.4, 20.6, z), tint, Enum.Material.Fabric)
			W.drum(b, 0.18, 7, c(side * 26.4, 20.5, z - 1.8), STEEL)
		end
		-- Chequered finish line around the entrance.
		for i = 0, 5 do
			W.box(
				b,
				v(0.9, 2, 0.5),
				c(side * 14.6, 1 + i * 2, K.FRONT - 0.6),
				if i % 2 == 0 then K.BLACK else K.WHITE,
				PLASTIC
			)
			W.box(
				b,
				v(0.9, 2, 0.5),
				c(side * 15.5, 1 + i * 2, K.FRONT - 0.6),
				if i % 2 == 1 then K.BLACK else K.WHITE,
				PLASTIC
			)
		end
	end)
	-- Left the hoop, right the target of the penalty shots.
	hoop(b, c(-20.8, 11.6, K.FRONT - 0.9), 1.15)
	basketball(b, c(-22.4, 1.7, -35.4) * turn(20, 30, 0), 3.4)
	W.box(b, v(8.6, 8.6, 0.3), c(20.8, 9, K.FRONT - 0.6), K.WHITE, PLASTIC)
	for i, tint in { ORANGE, K.WHITE, BLUE } do
		W.drum(
			b,
			4 - i * 0.95,
			0.3 + i * 0.12,
			c(20.8, 9, K.FRONT - 0.8) * turn(90, 0, 0),
			tint,
			if i == 1 then NEON else PLASTIC
		)
	end
	W.ball(b, 2.6, v(19.2, 10, K.FRONT - 1.6), K.WHITE, PLASTIC)

	-- Running lanes to the machine.
	for i = -1, 1 do
		W.box(
			b,
			v(1.9, 0.06, 14),
			c(i * 2, 0.49, -24),
			if i == 0 then ORANGE else ORANGE:Lerp(K.BLACK, 0.18),
			PLASTIC
		)
	end
	for _, x in { -3, -1, 1, 3 } do
		W.box(b, v(0.14, 0.08, 14), c(x, 0.5, -24), K.WHITE, PLASTIC)
	end
	-- Lockers, targets and jerseys on the walls.
	K.panels(b, function(p, index)
		local tint = if index % 2 == 0 then BLUE else ORANGE
		if index % 3 == 0 then
			W.box(p, v(4.6, 4, 0.3), CFrame.identity, GREEN, PLASTIC)
			W.box(p, v(4, 0.14, 0.4), CFrame.identity, K.WHITE, PLASTIC)
			W.drum(p, 0.9, 0.4, turn(90, 0, 0), K.WHITE, PLASTIC)
			W.drum(p, 0.75, 0.45, turn(90, 0, 0), GREEN, PLASTIC)
		else -- jersey with a number
			W.box(p, v(4.6, 4, 0.3), CFrame.identity, WHITE, PLASTIC)
			local shirt = W.box(p, v(1.9, 2.7, 0.3), c(0, -0.2, -0.2), tint, Enum.Material.Fabric)
			Kit.text(shirt, tostring(index), K.WHITE)
			W.box(p, v(3.4, 0.9, 0.28), c(0, 0.7, -0.2), tint, Enum.Material.Fabric)
		end
	end)
end

return {
	dark = Color3.fromRGB(26, 48, 92),
	light = Color3.fromRGB(236, 240, 248),
	wall = PLASTIC,
	plate = Enum.Material.Concrete,
	glow = ORANGE,
	accent = Color3.fromRGB(70, 160, 255),
	theme = K.theme(STEEL, BLUE, ORANGE, LED, METAL),
	build = build,
} :: K.Look
