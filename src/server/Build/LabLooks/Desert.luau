--!strict
-- Pharaoh lab: a temple with two gate towers, sphinx heads, and a pyramid whose golden tip floats.

local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local STONE, METAL, NEON = Enum.Material.Sandstone, Enum.Material.Metal, Enum.Material.Neon
local PLASTIC = Enum.Material.SmoothPlastic
local SAND, DUNE = Color3.fromRGB(226, 184, 112), Color3.fromRGB(190, 142, 78)
local GOLD, LAPIS = Color3.fromRGB(255, 196, 50), Color3.fromRGB(32, 78, 190)
local RUNE = Color3.fromRGB(40, 235, 215)

-- Head of a pharaoh with the striped cloth, looking to -Z.
local function pharaoh(b: K.Brush, at: CFrame, s: number)
	local function box(
		x: number,
		y: number,
		z: number,
		place: CFrame,
		tint: Color3,
		stuff: Enum.Material?
	)
		W.box(
			b,
			v(x, y, z) * s,
			at * CFrame.new(place.Position * s) * place.Rotation,
			tint,
			stuff or STONE
		)
	end
	box(3, 3.6, 2.6, c(0, 2, 0), SAND)
	box(3.8, 1.3, 3.2, c(0, 4.1, 0.2), GOLD, METAL)
	box(3.2, 0.8, 2.8, c(0, 5, 0.3), LAPIS, PLASTIC)
	for _, side in { -1, 1 } do
		for i = 0, 3 do
			local wide = 1.2 + i * 0.22
			box(
				wide,
				1,
				2.4,
				c(side * (1.9 + i * 0.16), 3.4 - i * 1.02, 0.4),
				if i % 2 == 0 then LAPIS else GOLD,
				PLASTIC
			)
		end
		box(0.95, 0.4, 0.2, c(side * 0.75, 2.6, -1.35), K.BLACK, PLASTIC)
		box(0.6, 0.22, 0.24, c(side * 0.72, 2.6, -1.42), RUNE, NEON)
	end
	box(0.5, 1, 0.5, c(0, 2, -1.45), DUNE)
	box(1.3, 0.25, 0.2, c(0, 1.1, -1.35), DUNE:Lerp(K.BLACK, 0.4), PLASTIC)
	box(0.6, 1.8, 0.6, c(0, -0.2, -1.2), LAPIS, PLASTIC)
	box(0.5, 1.5, 0.5, c(0, 4.9, -1.5), GOLD, METAL)
end

local function gateTower(b: K.Brush, side: number)
	for i = 0, 4 do
		local wide = 12.5 - i * 0.9
		local y = 17 + i * 3.4
		W.box(
			b,
			v(wide, 3.4, 6 - i * 0.4),
			c(side * 20.4, y + 1.7, -30.4),
			if i % 2 == 0 then SAND else DUNE,
			STONE
		)
		for sign = -1, 1 do
			local tall = if (i + sign) % 2 == 0 then 1.7 else 0.7
			W.glow(
				b,
				v(0.7, tall, 0.3),
				c(side * 20.4 + sign * 2.6, y + 1.7, -33.5 + i * 0.2),
				RUNE
			)
		end
	end
	W.box(b, v(11, 1.3, 6.4), c(side * 20.4, 34.6, -30.4), GOLD, METAL)
	W.box(b, v(11.6, 0.8, 7), c(side * 20.4, 35.6, -30.4), LAPIS, PLASTIC)
	K.flame(b, v(side * 20.4, 36.4, -30.4), 3.6, GOLD)
end

local function build(b: K.Brush)
	K.clad(b, { SAND, DUNE, Color3.fromRGB(240, 206, 142) }, STONE, 5)
	K.pyramid(b, c(0, 18, -6), 36, 27, 9, SAND, STONE)
	-- Stairs of light up to the top.
	for i = 0, 7 do
		W.glow(b, v(3.4 - i * 0.25, 0.3, 1.2), c(0, 21 + i * 3, -24 + i * 2), RUNE)
	end
	W.spin(b, c(0, 47, -6), 0.45, function(inner)
		K.pyramid(inner, CFrame.identity, 9, 7, 5, GOLD, METAL)
		W.glow(inner, v(9.3, 0.4, 9.3), c(0, 0.2, 0), RUNE)
		for i = 0, 3 do
			local face = turn(0, i * 90, 0) * c(0, 2.2, -3.7) * turn(-32, 0, 0)
			W.box(inner, v(3, 1.4, 0.2), face, K.BLACK, PLASTIC)
			W.glow(inner, v(1, 1, 0.3), face, RUNE)
		end
	end)
	W.drum(b, 1.4, 6, c(0, 45, -6), RUNE, NEON).Transparency = 0.4
	K.light(b, v(0, 46, -12), 60, 2, GOLD)

	-- Sun with wings above the entrance.
	W.drum(b, 3.3, 1, c(0, 25, -33.6) * turn(90, 0, 0), GOLD, METAL)
	W.drum(b, 2.5, 1.2, c(0, 25, -33.6) * turn(90, 0, 0), Color3.fromRGB(255, 120, 30), NEON)
	K.both(function(side)
		for i = 0, 3 do
			local long = 9.5 - i * 1.7
			W.box(
				b,
				v(long, 1.1, 0.8),
				c(side * (3 + long / 2), 26.2 - i * 1.15, -33.4 + i * 0.1) * turn(0, 0, side * 7),
				if i % 2 == 0 then GOLD else LAPIS,
				if i % 2 == 0 then METAL else PLASTIC
			)
		end
		gateTower(b, side)
		-- Sphinx heads look down from the towers' feet.
		pharaoh(b, c(side * 20.4, 12.6, K.FRONT - 1.8), 1.75)
		-- Columns with lotus tops.
		for _, x in { 15.4, 25.6 } do
			W.drum(b, 0.95, 11, c(side * x, 5.5, -34.6), SAND, STONE)
			W.drum(b, 1.25, 0.7, c(side * x, 1, -34.6), LAPIS, PLASTIC)
			W.drum(b, 1.05, 0.6, c(side * x, 7.5, -34.6), GOLD, METAL)
			W.drum(b, 1.5, 1.3, c(side * x, 11.4, -34.6), GOLD, METAL)
		end
		-- Obelisks stand on the walls around the enclosure.
		for i = 0, 3 do
			local foot = c(side * 26.2, 17, 17 + i * 14)
			W.box(b, v(2.6, 1.2, 2.6), foot * c(0, 0.6, 0), GOLD, METAL)
			W.box(b, v(1.8, 8, 1.8), foot * c(0, 5, 0), SAND, STONE)
			W.glow(b, v(1.9, 0.5, 0.6), foot * c(0, 4, 0), RUNE)
			W.glow(b, v(1.9, 1.6, 0.4), foot * c(0, 6.4, 0), RUNE)
			W.spike(b, 1.8, 2, foot * c(0, 9, 0), GOLD, METAL)
		end
	end)
	-- Carpet of lapis and gold up to the machine.
	for i = 0, 5 do
		W.box(
			b,
			v(6, 0.07, 2.2),
			c(0, 0.5, -30 + i * 2.5),
			if i % 2 == 0 then LAPIS else GOLD,
			PLASTIC
		)
	end
	K.panels(b, function(p, index)
		W.box(p, v(4.6, 4, 0.4), CFrame.identity, SAND, STONE)
		local kind = index % 3
		if kind == 0 then -- the eye
			W.box(p, v(2.6, 0.9, 0.3), c(0, 0.3, -0.2), K.BLACK, PLASTIC)
			W.glow(p, v(0.8, 0.8, 0.4), c(0, 0.3, -0.25), RUNE)
			W.box(p, v(0.4, 1.4, 0.3), c(0.5, -0.8, -0.2) * turn(0, 0, 20), LAPIS, PLASTIC)
		elseif kind == 1 then -- the key of life
			W.box(p, v(0.5, 2.2, 0.3), c(0, -0.7, -0.2), GOLD, METAL)
			W.box(p, v(1.9, 0.5, 0.3), c(0, 0.2, -0.2), GOLD, METAL)
			W.drum(p, 0.7, 0.3, c(0, 1.1, -0.2) * turn(90, 0, 0), GOLD, METAL)
		else -- signs
			for i = -1, 1 do
				W.glow(p, v(if i == 0 then 2.6 else 1.2, 0.4, 0.3), c(i * 0.6, i * 1.1, -0.2), RUNE)
			end
		end
	end)
end

return {
	dark = Color3.fromRGB(116, 76, 42),
	light = Color3.fromRGB(250, 220, 160),
	wall = STONE,
	plate = Enum.Material.Limestone,
	glow = RUNE,
	accent = GOLD,
	theme = K.theme(SAND, DUNE, RUNE, GOLD, STONE),
	build = build,
} :: K.Look
