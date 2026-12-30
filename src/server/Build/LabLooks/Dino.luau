--!strict
-- Dino lab: the skeleton of a giant saurian lies over the lab. Its skull bites over the entrance, the
-- ribs arch over the roof and stand around the enclosure, the tail rises behind it. Nests with
-- glowing eggs, ferns and amber lie at its feet.

local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local PLASTIC, ROCK, GRASS = Enum.Material.SmoothPlastic, Enum.Material.Rock, Enum.Material.Grass
local MUD = Enum.Material.Mud
local BONE, OLD = Color3.fromRGB(240, 230, 200), Color3.fromRGB(208, 190, 148)
local EARTH, CLAY = Color3.fromRGB(112, 84, 56), Color3.fromRGB(146, 112, 74)
local FERN, MOSS = Color3.fromRGB(78, 160, 58), Color3.fromRGB(46, 112, 48)
local FOOTPRINT = Color3.fromRGB(40, 27, 18)
local AMBER, EMBER = Color3.fromRGB(255, 160, 30), Color3.fromRGB(255, 84, 30)

local function bone(b: K.Brush, points: { Vector3 }, from: number, to: number)
	for i = 1, #points - 1 do
		local share = (i - 1) / math.max(#points - 2, 1)
		W.bar(
			b,
			points[i],
			points[i + 1],
			from + (to - from) * share,
			if i % 2 == 0 then OLD else BONE,
			PLASTIC
		)
	end
end

local function fern(b: K.Brush, foot: CFrame, size: number)
	for i = 0, 3 do
		local leaf = foot * turn(0, i * 90, 0) * turn(-38 - i % 2 * 18, 0, 0)
		W.box(
			b,
			v(0.9, 3.4, 0.2) * size,
			leaf * CFrame.new(v(0, 1.7, 0) * size),
			if i % 2 == 0 then FERN else MOSS,
			GRASS
		)
	end
end

local function nest(b: K.Brush, foot: CFrame, size: number)
	for i = 0, 5 do
		W.box(
			b,
			v(1.9, 0.7, 0.8) * size,
			foot * turn(0, i * 60, 0) * CFrame.new(v(0, 0.35, -1.5) * size) * turn(0, 20, 14),
			if i % 2 == 0 then EARTH else CLAY,
			Enum.Material.Wood
		)
	end
	for i = 0, 2 do
		local egg = foot * turn(0, i * 120, 0) * CFrame.new(v(0, 1, -0.65) * size) * turn(-12, 0, 0)
		W.drum(b, 0.62 * size, 1 * size, egg, BONE, PLASTIC)
		W.drum(b, 0.42 * size, 1.55 * size, egg, OLD, PLASTIC)
		W.glow(
			b,
			v(0.16, 0.9, 0.16) * size,
			egg * CFrame.new(v(0.2, 0, -0.55) * size) * turn(0, 0, 30),
			if i % 2 == 0 then AMBER else EMBER
		)
	end
end

local function skull(b: K.Brush, at: CFrame)
	local function box(size: Vector3, place: CFrame, tint: Color3)
		W.box(b, size, at * place, tint, PLASTIC)
	end
	box(v(12, 7, 10), c(0, 3.5, 3), BONE)
	box(v(13, 2.2, 7), c(0, 7.2, 3.6) * turn(8, 0, 0), OLD)
	box(v(9.4, 5, 9), c(0, 2.4, -5.4), BONE)
	box(v(8, 1.4, 8.4), c(0, 5.2, -4.6) * turn(-12, 0, 0), OLD)
	box(v(7.4, 1.6, 2), c(0, 3.6, -9.4), OLD)
	K.both(function(side)
		-- Eye sockets with embers in them, holes behind them and in the nose.
		box(v(0.8, 3.2, 3.4), c(side * 5.9, 4.4, 0.6), K.BLACK)
		box(v(3.2, 2.6, 0.8), c(side * 3.7, 4.5, -2), K.BLACK)
		W.glow(b, v(1.5, 1.3, 1), at * c(side * 3.7, 4.5, -2.2), EMBER)
		W.glow(b, v(1, 1.3, 1.5), at * c(side * 6, 4.5, 0.6), EMBER)
		box(v(1.2, 1, 0.6), c(side * 1.7, 4.2, -10.3), K.BLACK)
		box(v(1.6, 2.4, 6), c(side * 5.6, 6.8, 1) * turn(0, 0, side * 14), OLD)
		for i = 0, 4 do
			local long = 2.6 - i % 2 * 0.8
			W.spike(
				b,
				1.2,
				long,
				at * c(side * 4.2, 0.1, -9 + i * 2.6) * turn(180, 0, 0),
				K.WHITE,
				PLASTIC
			)
		end
		-- Lower jaw left and right of the sign.
		W.bar(b, at * v(side * 7, 3, 6), at * v(side * 14.4, -9, 3), 2, OLD, PLASTIC)
	end)
	for i = -1, 1 do
		W.spike(b, 1.2, 2.2, at * c(i * 2, 0.1, -9.6) * turn(180, 0, 0), K.WHITE, PLASTIC)
	end
end

local function build(b: K.Brush)
	K.clad(b, { EARTH, CLAY, Color3.fromRGB(90, 70, 50) }, ROCK, 4)
	-- Hill of earth on the roof that carries the skeleton.
	W.box(b, v(40, 4, 42), c(0, 19, -9), EARTH, ROCK)
	W.box(b, v(28, 3, 36), c(0, 22, -8), CLAY, MUD)
	W.box(b, v(24, 0.7, 30), c(0, 23.6, -8), MOSS, GRASS)
	skull(b, c(0, 24, -27))

	-- Spine from the neck to the hips; the ribs come out of it.
	local spine = { v(0, 31, -21), v(0, 38, -14), v(0, 42, -6), v(0, 41, 3), v(0, 37, 11) }
	bone(b, spine, 3, 3)
	for i, point in spine do
		W.box(b, v(5, 1.6, 2.2), CFrame.new(point), OLD, PLASTIC)
		W.spike(b, 2, 4.4, CFrame.new(point + v(0, 1, 0)) * turn(14, 0, 0), BONE, PLASTIC)
		if i > 1 then
			K.both(function(side)
				local wide = 17 + (if i == 3 then 3 else 0)
				bone(b, {
					point,
					point + v(side * wide * 0.65, 1.4, 0),
					v(side * wide, point.Y - 7, point.Z - 1),
					v(side * (wide + 1), 25, point.Z - 2),
					v(side * wide * 0.75, 21, point.Z - 2.5),
				}, 2, 1)
			end)
		end
	end
	-- Arms with claws rest on the edge of the roof.
	K.both(function(side)
		bone(b, { v(side * 14, 34, -14), v(side * 24, 28, -18), v(side * 21, 20.5, -31) }, 2.6, 1.8)
		for i = -1, 1 do
			W.spike(
				b,
				1.1,
				3.4,
				c(side * 21 + i * 1.5, 19.6, -34) * turn(200, 0, i * 12),
				K.WHITE,
				PLASTIC
			)
		end
		-- Ribs of the tail end lean around the open enclosure, never over it.
		for i = 0, 3 do
			local z = 19 + i * 12
			local tall = 15 - i * 2
			bone(b, {
				v(side * 27.3, 0.5, z),
				v(side * 28.4, 10, z),
				v(side * 28.8, 17 + tall * 0.5, z),
				v(side * 26.4, 17 + tall, z),
			}, 1.9, 1.1)
		end
		W.box(b, v(2.2, 1, 46), c(side * 26.2, 17.5, 37), MOSS, GRASS)
		nest(b, c(side * 24.8, 0, -35.3), 1.05)
		fern(b, c(side * 24.8, 17.4, -31), 1.6)
		fern(b, c(side * 18, 20.8, -29), 1.3)
		fern(b, c(side * 15, 23.4, 6), 1.5)
		-- Amber with something in it.
		W.crystal(b, 3, 9, c(side * 20.8, 0.2, K.FRONT - 0.4) * turn(0, 45, 0), AMBER)
		W.crystal(b, 2, 5.4, c(side * 18.4, 0.2, K.FRONT - 0.6) * turn(0, 20, side * 14), EMBER)
	end)
	nest(b, c(-10, 23.8, -16), 1.9)
	nest(b, c(10, 23.8, -11), 1.7)
	-- Tail: stands up behind the back wall.
	bone(b, {
		v(-14, 17, 62.4),
		v(-6, 25, 62.6),
		v(2, 30, 62.8),
		v(9, 37, 62.8),
		v(13, 46, 62.6),
		v(14, 54, 62.4),
	}, 3.2, 1)
	K.light(b, v(0, 30, -30), 50, 1.8, AMBER)

	-- Trail of footprints to the machine.
	for i = 0, 4 do
		local place = c(if i % 2 == 0 then -1.6 else 1.6, 0.48, -30 + i * 3)
			* turn(0, if i % 2 == 0 then 8 else -8, 0)
		W.box(b, v(1.4, 0.06, 1.3), place * c(0, 0, 0.5), FOOTPRINT, MUD)
		for toe = -1, 1 do
			W.box(
				b,
				v(0.5, 0.06, 1.5),
				place * turn(0, -toe * 30, 0) * c(0, 0, -0.9),
				FOOTPRINT,
				MUD
			)
		end
	end
	K.panels(b, function(p, index)
		W.box(p, v(4.6, 4, 0.4), CFrame.identity, if index % 2 == 0 then EARTH else CLAY, ROCK)
		if index % 3 == 0 then -- ammonite
			for i = 0, 2 do
				W.drum(
					p,
					1.5 - i * 0.45,
					0.2 + i * 0.16,
					c(i * 0.2, 0, -0.2) * turn(90, 0, 0),
					if i % 2 == 0 then BONE else EARTH,
					PLASTIC
				)
			end
		elseif index % 3 == 1 then -- fish bones
			W.box(p, v(3.4, 0.25, 0.3), c(0, 0, -0.2), BONE, PLASTIC)
			for i = 0, 2 do
				W.box(
					p,
					v(0.22, 2.2 - i * 0.5, 0.3),
					c(-0.6 + i * 0.75, 0, -0.2) * turn(0, 0, 14),
					BONE,
					PLASTIC
				)
			end
		else
			W.glow(p, v(1.3, 1.7, 0.4), c(0, 0, -0.2) * turn(0, 0, 20), AMBER)
			W.box(p, v(0.4, 0.7, 0.5), c(0, 0, -0.2), K.BLACK, PLASTIC)
		end
	end)
end

return {
	dark = Color3.fromRGB(64, 46, 32),
	light = Color3.fromRGB(206, 178, 126),
	wall = ROCK,
	plate = MUD,
	glow = AMBER,
	accent = EMBER,
	theme = K.theme(BONE, OLD, AMBER, EMBER, PLASTIC),
	build = build,
} :: K.Look
