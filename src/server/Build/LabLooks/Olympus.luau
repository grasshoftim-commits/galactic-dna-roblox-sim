--!strict
-- Olympus lab: a marble temple on golden clouds with a round shrine, in which the bolt of Zeus turns.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local MARBLE, METAL, NEON = Enum.Material.Marble, Enum.Material.Metal, Enum.Material.Neon
local WHITE, SHADE = Color3.fromRGB(246, 243, 236), Color3.fromRGB(214, 212, 220)
local GOLD, SUN = Color3.fromRGB(255, 200, 70), Color3.fromRGB(255, 226, 120)
local SKY = Color3.fromRGB(90, 170, 255)
local MIDDLE = -9

local function column(b: K.Brush, foot: Vector3, height: number, radius: number)
	local base = CFrame.new(foot)
	W.box(b, v(radius * 2.8, 0.8, radius * 2.8), base * c(0, 0.4, 0), GOLD, METAL)
	W.drum(b, radius, height - 2, base * c(0, height / 2, 0), WHITE, MARBLE)
	W.drum(b, radius * 1.3, 0.7, base * c(0, height - 1.2, 0), GOLD, METAL)
	W.box(b, v(radius * 3, 0.8, radius * 2.8), base * c(0, height - 0.4, 0), WHITE, MARBLE)
end

local function cloud(b: K.Brush, at: Vector3, size: number, golden: boolean)
	local tint = if golden then Color3.fromRGB(255, 226, 160) else Color3.fromRGB(252, 252, 255)
	for i, puff in { v(0, 0, 0), v(0.75, -0.12, 0.1), v(-0.75, -0.15, -0.1), v(0.2, 0.3, -0.2) } do
		local wide = size * (1 - (i - 1) * 0.13)
		local p = Kit.ellipsoid(
			b.parent,
			v(wide, wide * 0.55, wide * 0.75),
			b.at * CFrame.new(at + puff * size * 0.6),
			tint:Lerp(K.WHITE, i % 2 * 0.3)
		)
		p.CanTouch, p.CanQuery, p.CastShadow = false, false, false
	end
end

local function bolt(b: K.Brush, at: CFrame, s: number)
	local points = { v(1.3, 5, 0), v(-1.2, 0.5, 0), v(1, 0.9, 0), v(-1.3, -5, 0) }
	for i = 1, 3 do
		W.bar(b, at * (points[i] * s), at * (points[i + 1] * s), (1.7 - i * 0.3) * s, SUN, NEON)
	end
end

local function build(b: K.Brush)
	K.clad(b, { WHITE, SHADE, WHITE }, MARBLE, 5)
	-- Columns in front, and a pediment that covers the old gable.
	K.both(function(side)
		column(b, v(side * 15.6, 0, -34.7), 17, 1)
		column(b, v(side * 25.8, 0, -34.7), 17, 1.1)
		for i = 0, 3 do
			W.box(
				b,
				v(0.5, 13, 0.4),
				c(side * (17.7 + i * 2), 8, K.FRONT - 0.6),
				if i % 2 == 0 then GOLD else SHADE,
				if i % 2 == 0 then METAL else MARBLE
			)
		end
	end)
	W.box(b, v(56, 2, 5), c(0, 20, -33.4), WHITE, MARBLE)
	W.box(b, v(57, 0.6, 5.4), c(0, 21.2, -33.4), GOLD, METAL)
	for i = 1, 5 do
		W.box(
			b,
			v(54 - i * 9, 1.8, 3.6),
			c(0, 20.7 + i * 1.8, -33),
			if i % 2 == 0 then SHADE else WHITE,
			MARBLE
		)
	end
	K.both(function(side)
		W.bar(b, v(side * 28, 21.8, -34), v(0, 32.6, -34), 1.3, GOLD, METAL)
		W.bar(b, v(0, 25.6, -35), v(side * 5.5, 23.6, -35), 0.7, GOLD, METAL)
	end)
	W.drum(b, 2.6, 0.8, c(0, 26, -35) * turn(90, 0, 0), GOLD, METAL)
	W.drum(b, 2, 1, c(0, 26, -35) * turn(90, 0, 0), SKY, NEON)
	bolt(b, c(0, 26, -35.8), 0.33)

	-- Steps and the round shrine on the roof.
	W.drum(b, 21, 3, c(0, 21.5, MIDDLE), SHADE, MARBLE)
	W.drum(b, 18.5, 2, c(0, 23.8, MIDDLE), WHITE, MARBLE)
	W.drum(b, 18.7, 0.5, c(0, 24.2, MIDDLE), GOLD, METAL)
	W.drum(b, 16, 2, c(0, 25.6, MIDDLE), WHITE, MARBLE)
	for i = 0, 9 do
		local out = turn(0, i * 36 + 18, 0) * v(0, 0, -13)
		column(b, v(out.X, 26.6, MIDDLE + out.Z), 15, 1.15)
	end
	W.drum(b, 15.4, 2, c(0, 42.4, MIDDLE), WHITE, MARBLE)
	W.drum(b, 15.7, 0.7, c(0, 43.2, MIDDLE), GOLD, METAL)
	-- Golden dome with an opening for the light.
	for i = 0, 4 do
		local angle = i / 5 * math.pi / 2
		W.drum(
			b,
			13.6 * math.cos(angle),
			2.1,
			c(0, 44.4 + 9 * math.sin(angle), MIDDLE),
			if i % 2 == 0 then GOLD else WHITE,
			if i % 2 == 0 then METAL else MARBLE
		)
	end
	W.drum(b, 3, 1, c(0, 54, MIDDLE), SUN, NEON)
	W.drum(b, 1.6, 24, c(0, 64, MIDDLE), SUN, NEON).Transparency = 0.82
	K.light(b, v(0, 34, MIDDLE), 60, 2.2, SUN)
	W.spin(b, c(0, 34.5, MIDDLE), 0.9, function(inner)
		bolt(inner, CFrame.identity, 1.25)
		W.ring(inner, CFrame.identity, 7, 14, 0.5, GOLD, METAL)
	end)
	K.emit(b, v(0, 30, MIDDLE), {
		Name = "Glitter",
		Texture = Kit.SPARKLE,
		Rate = 24,
		Lifetime = NumberRange.new(1.5, 3),
		Speed = NumberRange.new(4, 9),
		SpreadAngle = Vector2.new(50, 50),
		LightEmission = 1,
		Size = NumberSequence.new(1.2, 0),
		Color = ColorSequence.new(K.WHITE, GOLD),
	})

	-- The whole temple floats on clouds.
	K.both(function(side)
		cloud(b, v(side * 23, 19.5, -25), 11, true)
		cloud(b, v(side * 24, 20, -10), 13, false)
		cloud(b, v(side * 23.5, 19.5, 6), 11, true)
		for i = 0, 3 do
			cloud(b, v(side * 28, 18, 18 + i * 13), 7 + i % 2 * 2, i % 2 == 0)
		end
		-- Bowls of fire and laurel on the walls around the enclosure.
		for i = 0, 2 do
			local z = 24 + i * 13
			column(b, v(side * 26, 17, z), 7, 0.7)
			W.drum(b, 1.6, 0.8, c(side * 26, 24.4, z), GOLD, METAL)
			K.flame(b, v(side * 26, 25, z), 2.6, SUN)
		end
	end)
	-- Golden carpet of rays.
	W.box(b, v(5.4, 0.06, 14), c(0, 0.49, -24), SKY, Enum.Material.Fabric)
	for _, x in { -2.8, 2.8 } do
		W.box(b, v(0.5, 0.08, 14), c(x, 0.5, -24), GOLD, METAL)
	end
	K.panels(b, function(p, index)
		W.box(p, v(4.6, 4, 0.4), CFrame.identity, WHITE, MARBLE)
		if index % 2 == 0 then
			-- Greek key.
			for i, at in
				{ v(-1.3, 0, 0), v(1.3, 0, 0), v(0, 1.2, 0), v(0.4, -1.2, 0), v(-0.4, 0, 0) }
			do
				local tall = i <= 2
				W.box(
					p,
					if tall then v(0.45, 2.8, 0.3) else v(if i == 5 then 1.4 else 2.4, 0.45, 0.3),
					CFrame.new(at + v(0, 0, -0.2)),
					GOLD,
					METAL
				)
			end
		else
			bolt(p, CFrame.new(0, 0, -0.4), 0.34)
		end
	end)
end

return {
	dark = Color3.fromRGB(120, 124, 150),
	light = Color3.fromRGB(252, 249, 240),
	wall = MARBLE,
	plate = MARBLE,
	glow = GOLD,
	accent = SKY,
	theme = K.theme(WHITE, SHADE, GOLD, SKY, MARBLE),
	build = build,
} :: K.Look
