--!strict
-- Shadow lab: a citadel of dark crystal that has grown out of the roof, with a watching eye, floating
-- shards, violet runes and claws around the entrance.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local SLATE, GLASS, NEON = Enum.Material.Slate, Enum.Material.Glass, Enum.Material.Neon
local PLASTIC = Enum.Material.SmoothPlastic
local NIGHT, DUSK = Color3.fromRGB(26, 18, 42), Color3.fromRGB(54, 36, 88)
local VIOLET, PINK = Color3.fromRGB(165, 60, 255), Color3.fromRGB(255, 80, 220)

-- Dark crystal with a burning edge.
local function shard(b: K.Brush, foot: CFrame, width: number, height: number, tint: Color3?)
	local low = height * 0.62
	W.box(b, v(width, low, width), foot * c(0, low / 2, 0), NIGHT, PLASTIC).Reflectance = 0.12
	W.box(
		b,
		v(width * 0.8, low * 1.04, width * 0.8),
		foot * c(0, low / 2, 0) * turn(0, 45, 0),
		DUSK,
		GLASS
	)
	W.spike(b, width, height - low, foot * c(0, low, 0), NIGHT, PLASTIC)
	W.glow(
		b,
		v(width * 0.16, height * 0.8, width * 0.16),
		foot * c(0, height * 0.42, -width * 0.52),
		tint or VIOLET
	)
end

-- One of six signs that nobody can read.
local RUNES: { { { number } } } = {
	{ { 0, 0, 0.3, 2.4, 0 }, { 0.5, 0.5, 0.3, 1.2, -40 }, { -0.5, -0.3, 0.3, 1.2, -40 } },
	{ { -0.6, 0, 0.3, 2.4, 0 }, { 0.6, 0, 0.3, 2.4, 0 }, { 0, 0, 0.3, 1.7, 50 } },
	{ { 0, 0.6, 0.3, 1.5, 45 }, { 0, 0.6, 0.3, 1.5, -45 }, { 0, -0.6, 0.3, 1.5, 0 } },
	{ { 0, 0.9, 1.6, 0.3, 0 }, { 0, -0.9, 1.6, 0.3, 0 }, { 0, 0, 0.3, 2, 30 } },
	{ { -0.4, 0, 0.3, 2.4, 0 }, { 0.3, 0.7, 0.3, 1.3, 55 }, { 0.3, -0.1, 0.3, 1.3, 55 } },
	{ { 0, 0, 0.3, 2.5, 25 }, { 0, 0, 0.3, 2.5, -25 }, { 0, -0.7, 1.4, 0.3, 0 } },
}
local function rune(b: K.Brush, at: CFrame, s: number, index: number, tint: Color3?)
	for _, line in RUNES[index % #RUNES + 1] do
		W.glow(
			b,
			v(line[3] * s, line[4] * s, 0.25 * s),
			at * c(line[1] * s, line[2] * s, 0) * turn(0, 0, line[5]),
			tint
		)
	end
end

local function build(b: K.Brush)
	K.clad(b, { NIGHT, DUSK, Color3.fromRGB(36, 26, 60) }, SLATE, 5)
	-- The citadel: a tall needle, a ring of leaning ones, small ones between them.
	W.drum(b, 19, 4, c(0, 20.5, -9), NIGHT, SLATE)
	W.drum(b, 19.2, 0.5, c(0, 21.8, -9), VIOLET, NEON)
	shard(b, c(0, 20, -6) * turn(0, 45, 0), 10, 48, PINK)
	for i = 0, 5 do
		local place = c(0, 19, -8) * turn(0, i * 60 + 30, 0) * c(0, 0, -11) * turn(-17, 0, 0)
		shard(b, place, 6 - i % 2 * 1.3, 29 - i % 3 * 5, if i % 2 == 0 then VIOLET else PINK)
	end
	for i = 0, 5 do
		local place = c(0, 19, -8) * turn(0, i * 60, 0) * c(0, 0, -16) * turn(-32, 0, 0)
		shard(b, place, 3, 12 + i % 2 * 4)
	end
	K.light(b, v(0, 34, -26), 60, 2.4, VIOLET)

	-- The eye never sleeps.
	local eye = c(0, 27.4, -27)
	for i = 0, 11 do
		local angle = i / 12 * math.pi * 2
		local x, y = math.cos(angle), math.sin(angle)
		W.box(
			b,
			v(3.6, 1.6, 2),
			eye * c(x * 7, y * 3.8, 0) * turn(0, 0, math.deg(math.atan2(x * 3.8, -y * 7))),
			NIGHT,
			SLATE
		)
	end
	Kit.ellipsoid(b.parent, v(12.6, 6.6, 2), b.at * eye, VIOLET, NEON).CanQuery = false
	W.drum(b, 2.8, 2.6, eye * turn(90, 0, 0), PINK, NEON)
	W.box(b, v(1.1, 5, 3), eye, K.BLACK, PLASTIC)

	-- Ring of runes and shards that float around the needle.
	W.spin(b, c(0, 45, -7), 0.35, function(inner)
		for i = 0, 7 do
			local place = turn(0, i * 45, 0) * c(0, math.sin(i * 1.7) * 1.5, -13)
			if i % 2 == 0 then
				W.box(inner, v(3.4, 4.6, 0.8), place, NIGHT, SLATE)
				rune(inner, place * c(0, 0, -0.5), 1.3, i, PINK)
			else
				W.spike(inner, 1.6, 3.4, place, DUSK, GLASS)
				W.spike(inner, 1.6, 3.4, place * turn(180, 0, 0), VIOLET, NEON)
			end
		end
	end)
	W.spin(b, c(0, 57, -6) * turn(14, 0, 0), -0.6, function(inner)
		W.ring(inner, CFrame.identity, 7.5, 14, 0.6, VIOLET, NEON)
	end)

	K.both(function(side)
		-- Claws reach over the entrance.
		local points = {
			v(side * 25, 0, -35.4),
			v(side * 27, 11, -37),
			v(side * 23, 21, -37.4),
			v(side * 14, 25, -36),
		}
		W.limb(b, points, 3, NIGHT, VIOLET)
		W.spike(
			b,
			1.6,
			6,
			CFrame.lookAt(points[4], points[4] + v(-side * 4, -2.4, 0)) * turn(-90, 0, 0),
			PINK,
			NEON
		)
		for i = 0, 2 do
			rune(
				b,
				c(side * 20.8, 13.6 - i * 4.4, K.FRONT - 0.8),
				1.5,
				i + (if side > 0 then 3 else 0),
				if i == 1 then PINK else VIOLET
			)
		end
		K.flame(b, v(side * 16.2, 13, -34.6), 2.2, VIOLET)
		W.box(b, v(2.2, 1.2, 2.2), c(side * 16.2, 12.2, -34.6), NIGHT, SLATE)
		-- Crystals break out of the walls around the enclosure.
		for i = 0, 3 do
			local z = 18 + i * 13
			shard(
				b,
				c(side * 26.6, 16, z) * turn(0, i * 30, 0) * turn(0, 0, 0),
				2.4,
				9 + i % 3 * 3,
				if i % 2 == 0 then VIOLET else PINK
			)
		end
	end)
	K.emit(b, v(0, 24, -20), {
		Name = "Fog",
		Texture = Kit.SMOKE,
		Rate = 7,
		Lifetime = NumberRange.new(4, 6),
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(90, 90),
		RotSpeed = NumberRange.new(-15, 15),
		Size = NumberSequence.new(5, 13),
		Transparency = NumberSequence.new(0.6, 1),
		Color = ColorSequence.new(VIOLET, NIGHT),
	})
	-- Magic circle in front of the machine.
	W.ring(b, c(0, 0.46, -23.5), 5, 16, 0.22, VIOLET, NEON)
	for i = 0, 2 do
		local place = c(0, 0.47, -23.5) * turn(0, i * 120, 0)
		W.glow(b, v(8.4, 0.1, 0.25), place * c(0, 0, 2.45), PINK)
	end
	K.panels(b, function(p, index)
		W.box(p, v(4.6, 4, 0.4), CFrame.identity, NIGHT, SLATE)
		rune(p, c(0, 0, -0.3), 1.3, index, if index % 2 == 0 then VIOLET else PINK)
	end)
end

return {
	dark = Color3.fromRGB(14, 10, 24),
	light = Color3.fromRGB(96, 74, 140),
	wall = SLATE,
	plate = Enum.Material.Basalt,
	glow = VIOLET,
	accent = PINK,
	theme = K.theme(NIGHT, DUSK, VIOLET, PINK, SLATE),
	build = build,
} :: K.Look
