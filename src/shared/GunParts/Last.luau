--!strict
-- The last six guns. They are allowed to be completely over the top.

local Kit = require(script.Parent.Kit)

type Builder = Kit.Builder

local Last = {}

local AXIS = Kit.AXIS
local NEON, GLASS = Enum.Material.Neon, Enum.Material.Glass
local FIELD = Enum.Material.ForceField
local INK, STEEL, SILVER = Kit.INK, Kit.STEEL, Kit.SILVER
local GOLD, COPPER, WHITE = Kit.GOLD, Kit.COPPER, Kit.WHITE
local BLACK = Color3.fromRGB(10, 10, 16)

-- Gravity thrower: the barrel floats in pieces, two arms hold a whole planet with its ring.
function Last.gravity(b: Builder)
	local sand = Color3.fromRGB(255, 180, 105)
	local royal = Color3.fromRGB(52, 70, 150)
	Kit.grip(b, SILVER)
	Kit.hull(b, 0.72, 0.8, 0.74, 0.62, -0.84, royal, 0.17)
	Kit.slab(b, 0.56, 0.16, 0.34, 0.56, -0.9, SILVER)
	-- Emblem: a little planet with its path.
	Kit.medal(b, 0.78, 0.78, -0.14, {
		{ width = 0.74, color = SILVER },
		{ width = 0.6, color = INK },
		{ width = 0.3, color = sand },
	})
	b.block(Vector3.new(0.98, 0.08, 0.66), Kit.turned(0, 0.78, -0.14, 24, 0, 0), b.glow, NEON)
	-- Gyroscope on the back.
	Kit.pole(b, 0, 0.02, 1.08, 1.24, 0.5, SILVER)
	local gyro = CFrame.new(0, 1.58, 0.02)
	b.ball(0.32, gyro, b.glow, NEON)
	Kit.hoop(b, gyro * Kit.SIDE, 0.38, 0.08, 0.14, 10, SILVER)
	-- Stock with a magnet.
	b.tube(0.6, 0.86, 0.46, INK)
	Kit.slab(b, 0.34, 0.86, AXIS, 0.82, 1.06, royal)
	for _, side in { -1, 1 } do
		Kit.slab(b, 0.34, 0.26, AXIS + side * 0.32, 1, 1.38, royal)
		Kit.slab(b, 0.36, 0.28, AXIS + side * 0.32, 1.3, 1.52, SILVER)
	end
	-- Floating barrel.
	b.tube(-0.8, -1, 0.94, SILVER)
	b.tube(-0.98, -1.06, 0.76, b.glow, NEON)
	local centre = b.tip + 0.68
	b.tube(-1, centre, 0.16, b.glow, NEON)
	for i = 0, 3 do
		local size = 0.74 - i * 0.09
		local z = -1.36 - i * 0.4
		local cube = Kit.turned(0, AXIS, z, 0, 0, i * 22)
		b.block(Vector3.new(size, size, 0.2), cube, if i % 2 == 0 then royal else SILVER)
		b.block(Vector3.new(size * 0.8, size * 0.8, 0.27), cube, b.glow, NEON)
	end
	-- Arms.
	for _, side in { -1, 1 } do
		local function at(height: number, z: number): Vector3
			return Vector3.new(0, AXIS + side * height, z)
		end
		Kit.curve(
			b,
			{ at(0.36, -0.86), at(0.72, -1.3), at(0.8, -2.2), at(0.92, centre + 0.62) },
			0.28,
			0.22,
			royal
		)
		Kit.curve(
			b,
			{ at(0.92, centre + 0.62), at(0.96, centre + 0.1), at(0.72, centre - 0.34) },
			0.2,
			0.15,
			SILVER
		)
		for _, joint in { at(0.74, -1.3), at(0.92, centre + 0.62) } do
			b.disc(0.36, 0.34, CFrame.new(joint), SILVER)
			b.disc(0.2, 0.4, CFrame.new(joint), b.glow, NEON)
		end
		b.ball(0.24, CFrame.new(at(0.68, centre - 0.38)), b.glow, NEON)
	end
	-- The planet.
	local planet = CFrame.new(0, AXIS, centre) * CFrame.Angles(math.rad(16), 0, 0)
	b.ball(1.06, planet, sand)
	for _, band in { { 0.16, 1.03, 0.13 }, { -0.1, 1.06, 0.09 }, { -0.3, 0.89, 0.12 } } do
		local at = planet * CFrame.new(0, band[1], 0) * CFrame.Angles(0, 0, math.pi / 2)
		b.disc(band[2], band[3], at, COPPER)
	end
	local flat = planet * CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, math.rad(14), 0)
	Kit.hoop(b, flat, 0.74, 0.18, 0.05, 14, b.glow, NEON)
	for i = 0, 2 do
		local moon = Kit.around(1.2 + i * 2.1, 0.66, -1.5 - i * 0.5)
		b.ball(0.26 - i * 0.03, moon, if i == 1 then sand else SILVER)
	end
end

-- Dragon's maw: a dragon from the tail to the teeth, with wings, horns and a throat full of fire.
function Last.dragon(b: Builder)
	local bone = Color3.fromRGB(245, 232, 198)
	local belly = Color3.fromRGB(225, 180, 75)
	local green = Color3.fromRGB(36, 130, 72)
	local scale = Kit.dark(green, 0.3)
	local head = b.tip + 1
	Kit.grip(b, belly)
	Kit.hull(b, 0.66, 0.78, 0.74, 0.62, -0.9, green, 0.17)
	Kit.slab(b, 0.5, 0.18, 0.34, 0.58, -0.95, belly)
	for i = 0, 2 do
		local plate = Kit.turned(0, 0.74, 0.34 - i * 0.42, 45, 0, 0)
		b.block(Vector3.new(0.72, 0.3, 0.3), plate, scale)
	end
	-- Tail.
	Kit.curve(b, {
		Vector3.new(0, 0.74, 0.5),
		Vector3.new(0, 0.56, 0.86),
		Vector3.new(0, 0.66, 1.16),
		Vector3.new(0, 1, 1.36),
	}, 0.48, 0.24, green)
	Kit.blade(b, 1, 1.36, 12, 0.14, 0.62, 0.5, b.glow, NEON)
	-- Neck.
	for i = 0, 3 do
		local z = -0.86 - i * 0.58
		b.tube(z, z - 0.38, 0.8 - i * 0.04, if i % 2 == 0 then green else Kit.light(green, 0.14))
		b.tube(z - 0.34, z - 0.62, 0.64 - i * 0.03, belly)
	end
	for i = 0, 4 do
		local long = 0.64 - math.abs(i - 1.5) * 0.07
		local color = if i % 2 == 0 then b.glow else bone
		local material = if i % 2 == 0 then NEON else nil
		Kit.blade(b, 1, 0.48 - i * 0.66, 34, 0.12, long, 0.4, color, material)
	end
	-- Folded wings.
	for _, side in { -1, 1 } do
		local root = CFrame.new(side * 0.32, 0.84, -0.5) * CFrame.Angles(0, 0, math.rad(side * -24))
		b.bar(root.Position, (root * CFrame.new(0, 1.24, 0.3)).Position, 0.19, scale)
		local tip = (root * CFrame.new(0, 0.74, 1.2)).Position
		b.bar((root * CFrame.new(0, 1.24, 0.3)).Position, tip, 0.14, scale)
		for i = 0, 1 do
			local skin = root
				* CFrame.new(0, 0.1, 0.06 + i * 0.08)
				* CFrame.Angles(math.rad(28 + i * 26), 0, 0)
			local color = if i == 1 then belly else b.glow
			Kit.spike(b, skin, 0.05 + i * 0.03, 1.36 - i * 0.06, 0.62, color, NEON)
		end
	end
	-- Skull, snout and nostrils.
	Kit.hull(b, 0.84, 0.66, AXIS + 0.24, head + 0.62, head - 0.16, green, 0.17)
	Kit.slab(b, 0.66, 0.22, AXIS + 0.12, head - 0.1, b.tip + 0.02, green)
	Kit.ramp(b, 0.6, 0.3, AXIS + 0.22, head - 0.12, b.tip + 0.1, "front", false, scale)
	b.disc(0.2, 0.62, CFrame.new(0, AXIS + 0.25, b.tip + 0.18), INK)
	-- Lower jaw and fire.
	local jaw = Kit.turned(0, AXIS - 0.44, head - 0.28, -16, 0, 0)
	b.block(Vector3.new(0.6, 0.18, 1.3), jaw, green)
	b.block(Vector3.new(0.5, 0.12, 1.1), jaw * CFrame.new(0, -0.13, 0.04), belly)
	b.ball(0.58, CFrame.new(0, AXIS - 0.14, head - 0.05), b.glow, NEON)
	b.ball(0.34, CFrame.new(0, AXIS - 0.16, head - 0.34), WHITE, NEON)
	-- Eyes through the whole skull.
	b.block(Vector3.new(0.88, 0.2, 0.34), Kit.turned(0, AXIS + 0.34, head + 0.16, -16, 0, 0), INK)
	b.block(
		Vector3.new(0.92, 0.12, 0.24),
		Kit.turned(0, AXIS + 0.34, head + 0.15, -16, 0, 0),
		b.glow,
		NEON
	)
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			local long = if i == 2 then 0.34 else 0.24
			local tooth = Kit.turned(side * 0.27, AXIS + 0.04, head - 0.32 - i * 0.25, 180, 0, 0)
			Kit.spike(b, tooth, 0.1, long, 0.17, bone)
		end
		local lower = jaw * CFrame.new(side * 0.24, 0.06, -0.52)
		Kit.spike(b, lower, 0.1, 0.26, 0.16, bone)
		-- Horns swing back and up.
		Kit.curve(b, {
			Vector3.new(side * 0.28, AXIS + 0.48, head + 0.4),
			Vector3.new(side * 0.44, AXIS + 0.84, head + 0.72),
			Vector3.new(side * 0.5, AXIS + 1.04, head + 1.12),
			Vector3.new(side * 0.48, AXIS + 1.36, head + 1.42),
		}, 0.24, 0.1, bone)
	end
end

-- Sun forge: a small sun burns in a golden wheel, chimneys spit fire, a crown guards the muzzle.
function Last.sun(b: Builder)
	local fire = Color3.fromRGB(255, 110, 25)
	local bronze = Color3.fromRGB(165, 72, 38)
	Kit.grip(b, GOLD)
	Kit.hull(b, 0.72, 0.82, 0.74, 0.66, -0.7, bronze, 0.17)
	Kit.slab(b, 0.56, 0.18, 0.34, 0.6, -0.76, GOLD)
	-- Oven door with a grille.
	Kit.slab(b, 0.78, 0.52, 0.78, 0.44, -0.36, GOLD)
	Kit.slab(b, 0.84, 0.36, 0.78, 0.36, -0.28, fire, NEON)
	for i = 0, 2 do
		local z = 0.22 - i * 0.18
		Kit.slab(b, 0.9, 0.4, 0.78, z, z - 0.06, INK)
	end
	-- Chimneys.
	for i = 0, 1 do
		local z = 0.42 - i * 0.4
		local top = 1.72 - i * 0.16
		Kit.pole(b, 0, z, 1.05, top, 0.3, INK)
		Kit.pole(b, 0, z, top - 0.14, top + 0.02, 0.4, GOLD)
		Kit.blade(b, top, z, 12, 0.2, 0.42, 0.26, if i == 0 then fire else b.glow, NEON)
	end
	-- Stock in the shape of an anvil.
	Kit.slab(b, 0.4, 0.4, 0.66, 0.62, 1, INK)
	Kit.slab(b, 0.5, 0.2, 0.9, 0.7, 1.4, STEEL)
	Kit.ramp(b, 0.44, 0.34, 0.8, 1.38, 0.98, "back", true, STEEL)
	Kit.slab(b, 0.5, 0.16, 0.42, 0.7, 1.16, STEEL)
	-- The sun in its wheel.
	b.tube(-0.66, -0.92, 0.9, GOLD)
	local star = CFrame.new(0, AXIS, -1.78)
	b.ball(1.16, star, b.glow, NEON)
	b.ball(1.36, star, fire, FIELD)
	Kit.hoop(b, star * Kit.SIDE, 0.84, 0.16, 0.34, 14, GOLD)
	for i = 0, 9 do
		local long = if i % 2 == 0 then 0.72 else 0.46
		local ray = star * CFrame.Angles(i * math.pi / 5, 0, 0) * CFrame.new(0, 0.88, 0)
		-- No ray where the hull and the barrel are.
		if i ~= 5 and i ~= 2 and i ~= 3 and i ~= 7 and i ~= 8 then
			Kit.spike(b, ray, 0.18, long, 0.4, if i % 2 == 0 then b.glow else fire, NEON)
		end
	end
	Kit.spike(
		b,
		star * CFrame.new(0, -0.88, 0) * CFrame.Angles(math.pi, 0, 0),
		0.18,
		0.5,
		0.4,
		fire,
		NEON
	)
	-- Barrel of light with golden rails and rings.
	b.tube(-2.5, b.tip + 0.3, 0.34, fire, NEON)
	for _, side in { -1, 1 } do
		b.bar(
			Vector3.new(0, AXIS + side * 0.44, -2.42),
			Vector3.new(0, AXIS + side * 0.34, b.tip + 0.6),
			0.16,
			GOLD
		)
	end
	for i = 0, 2 do
		local z = -2.72 - i * 0.44
		b.tube(z, z - 0.14, 0.84 - i * 0.05, if i == 1 then bronze else GOLD)
		b.tube(z - 0.04, z - 0.1, 0.92 - i * 0.05, b.glow, NEON)
	end
	b.tube(b.tip + 0.78, b.tip + 0.44, 0.86, GOLD)
	b.tube(b.tip + 0.66, b.tip + 0.56, 0.94, bronze)
	b.tube(b.tip + 0.45, b.tip + 0.38, 0.7, fire, NEON)
	for i = 0, 5 do
		local point = Kit.around(i * math.pi / 3, 0.36, b.tip + 0.5)
			* CFrame.Angles(math.rad(-82), 0, 0)
		Kit.spike(b, point, 0.24, 0.52, 0.16, GOLD)
	end
	b.ball(0.5, CFrame.new(0, AXIS, b.tip + 0.26), WHITE, NEON)
end

-- Black hole thrower: the hole bends the barrel, pulls the spines forward and eats the rubble.
function Last.hole(b: Builder)
	local hot = Color3.fromRGB(255, 165, 60)
	local ash = Color3.fromRGB(92, 84, 122)
	local night = Color3.fromRGB(52, 42, 78)
	Kit.grip(b, b.glow)
	Kit.hull(b, 0.74, 0.86, 0.76, 0.66, -0.84, night, 0.18)
	Kit.slab(b, 0.58, 0.18, 0.34, 0.6, -0.9, ash)
	-- Cracks with light inside.
	for i, crack in
		{ { 0.42, 0.9, 34 }, { 0.14, 0.72, -28 }, { -0.16, 0.86, 30 }, { -0.46, 0.7, -24 } }
	do
		local at = Kit.turned(0, crack[2], crack[1], crack[3], 0, 0)
		b.block(Vector3.new(0.77 + i * 0.01, 0.09, 0.42), at, b.glow, NEON)
	end
	-- Spines, all of them pulled to the hole.
	for i = 0, 3 do
		local z = 0.52 - i * 0.36
		Kit.blade(b, 1.1, z, -48 - i * 6, 0.16 + i * 0.02, 0.95 - i * 0.08, 0.36, ash)
	end
	Kit.slab(b, 0.28, 0.1, 1.2, 0.56, -0.7, hot, NEON)
	-- Stock.
	Kit.hull(b, 0.48, 0.58, 0.72, 1.22, 0.6, ash, 0.12)
	b.tube(1.2, 1.34, 0.52, INK)
	b.tube(1.32, 1.38, 0.36, hot, NEON)
	-- Collar.
	b.tube(-0.8, -1.06, 1.02, INK)
	b.tube(-0.9, -0.98, 1.1, b.glow, NEON)
	b.tube(-1.04, -1.12, 0.82, hot, NEON)
	-- Ribs instead of a barrel.
	local z = b.tip + 1
	for i = 0, 3 do
		local angle = math.pi / 4 + i * math.pi / 2
		Kit.curve(b, {
			Kit.around(angle, 0.42, -0.95).Position,
			Kit.around(angle, 0.72, -1.5).Position,
			Kit.around(angle + 0.12, 0.74, -2.15).Position,
			Kit.around(angle + 0.3, 0.52, -2.72).Position,
		}, 0.26, 0.15, if i % 2 == 0 then night else ash)
	end
	-- The stream that falls into the hole.
	b.tube(-1.1, z + 0.4, 0.14, WHITE, NEON)
	for i = 0, 2 do
		b.tube(-1.1 - i * 0.55, -1.65 - i * 0.55, 0.4 - i * 0.07, b.glow, GLASS).Transparency = 0.45
	end
	-- The hole with a flat disc and the light bent around it.
	local centre = CFrame.new(0, AXIS, z)
	b.ball(1.2, centre, BLACK)
	Kit.hoop(b, centre * Kit.SIDE, 0.73, 0.2, 0.14, 12, hot, NEON)
	local disc = centre
		* CFrame.Angles(math.rad(12), 0, math.rad(16))
		* CFrame.Angles(math.pi / 2, 0, 0)
	Kit.hoop(b, disc, 0.94, 0.3, 0.08, 12, b.glow, NEON)
	-- Rubble, smaller the closer it gets.
	for i = 0, 6 do
		local piece = Kit.around(i * 2.2 + 0.4, 0.98 - i * 0.05, -1.35 - i * 0.27)
			* CFrame.Angles(i * 0.9, i * 1.3, 0)
		b.block(Vector3.one * (0.27 - i * 0.02), piece, if i % 3 == 1 then hot else ash)
	end
end

-- Galaxy storm: a spiral galaxy turns around the barrel, a comet rides on top, a star in front.
function Last.galaxy(b: Builder)
	local rose = Color3.fromRGB(255, 100, 215)
	local cyan = Color3.fromRGB(80, 220, 255)
	local indigo = Color3.fromRGB(72, 54, 175)
	Kit.grip(b, rose)
	Kit.hull(b, 0.7, 0.82, 0.74, 0.62, -0.86, indigo, 0.17)
	Kit.slab(b, 0.56, 0.18, 0.34, 0.56, -0.92, GOLD)
	-- Window to the stars.
	Kit.slab(b, 0.76, 0.5, 0.78, 0.42, -0.62, GOLD)
	Kit.slab(b, 0.8, 0.38, 0.78, 0.36, -0.56, INK)
	for i, star in
		{ { 0.24, 0.88 }, { 0.06, 0.7 }, { -0.14, 0.86 }, { -0.32, 0.72 }, { -0.46, 0.88 } }
	do
		local size = 0.11 - i % 2 * 0.03
		local at = Kit.turned(0, star[2], star[1], 45, 0, 0)
		b.block(Vector3.new(0.84, size, size), at, if i % 2 == 0 then cyan else WHITE, NEON)
	end
	-- Comet.
	b.ball(0.4, CFrame.new(0, 1.3, -0.52), WHITE, NEON)
	Kit.blade(b, 1.3, -0.46, 72, 0.3, 1.5, 0.4, cyan, NEON)
	Kit.blade(b, 1.26, -0.42, 84, 0.22, 1.25, 0.36, rose, NEON)
	-- Crescent moon as the stock.
	b.tube(0.58, 0.8, 0.5, INK)
	for i = 0, 8 do
		local angle = math.rad(-20 - i * 27.5)
		local wide = 0.34 - math.abs(i - 4) * 0.06
		local piece = CFrame.new(0, 0.74, 1.3)
			* CFrame.Angles(angle, 0, 0)
			* CFrame.new(0, 0.5 - wide * 0.3, 0)
		b.block(Vector3.new(0.3, wide, 0.3), piece, GOLD)
	end
	b.ball(0.24, CFrame.new(0, 0.74, 1.4), b.glow, NEON)
	-- Barrel of glass with light inside.
	b.tube(-0.82, -1.06, 0.94, GOLD)
	b.tube(-1.04, -1.12, 0.76, cyan, NEON)
	b.tube(-1, b.tip + 0.8, 0.5, b.glow, GLASS).Transparency = 0.55
	b.tube(-1, b.tip + 0.6, 0.22, WHITE, NEON)
	-- The galaxy: three arms from rose to cyan.
	local heart = CFrame.new(0, AXIS, -2.2)
	b.ball(0.86, heart, b.glow, NEON)
	b.disc(0.5, 0.92, heart, WHITE, NEON)
	for arm = 0, 2 do
		local function at(step: number): Vector3
			local angle = arm * math.pi * 2 / 3 + step * 0.52
			local radius = 0.38 + step * 0.17
			return (heart * CFrame.Angles(angle, 0, 0) * CFrame.new(0, radius, 0)).Position
		end
		for step = 0, 4 do
			local color = rose:Lerp(cyan, step / 4)
			b.bar(at(step), at(step + 1), 0.36 - step * 0.055, color, NEON)
		end
		b.ball(0.2, CFrame.new(at(5.5)), WHITE, NEON)
	end
	-- Rings and a little planet.
	for i = 0, 1 do
		local z = -3.42 - i * 0.62
		b.tube(z, z - 0.2, 0.74 - i * 0.08, indigo)
		b.tube(z - 0.07, z - 0.13, 0.82 - i * 0.08, rose, NEON)
	end
	local planet = CFrame.new(0, AXIS + 0.72, -3.82)
	b.ball(0.36, planet, GOLD)
	b.disc(0.62, 0.05, planet * CFrame.Angles(math.rad(20), 0, math.pi / 2), cyan, NEON)
	-- Star in front.
	local star = CFrame.new(0, AXIS, b.tip + 0.72)
	b.tube(b.tip + 0.95, b.tip + 0.7, 0.62, GOLD)
	for i = 0, 3 do
		local point = star * CFrame.Angles(0, 0, i * math.pi / 2)
		Kit.spike(b, point, 0.2, 0.95, 0.44, WHITE, NEON)
	end
	Kit.spike(b, star * CFrame.Angles(math.rad(-90), 0, 0), 0.3, 0.9, 0.42, WHITE, NEON)
	for _, side in { -1, 1 } do
		Kit.blade(b, AXIS, b.tip + 0.72, 90 - side * 45 - 90, 0.12, 0.55, 0.26, b.glow, NEON)
	end
end

-- Big bang: the beginning of everything, held still in a golden cage, with wings, a halo and all
-- colours running into the muzzle.
function Last.bang(b: Builder)
	local pearl = Color3.fromRGB(232, 234, 248)
	local function rainbow(share: number): Color3
		return Color3.fromHSV(share, 0.85, 1)
	end
	Kit.grip(b, GOLD)
	Kit.hull(b, 0.72, 0.84, 0.76, 0.7, -0.8, pearl, 0.18)
	Kit.slab(b, 0.58, 0.2, 0.34, 0.64, -0.86, GOLD)
	Kit.medal(b, 0.78, 0.78, 0.02, {
		{ width = 0.76, color = GOLD },
		{ width = 0.58, color = INK },
		{ width = 0.36, color = WHITE, material = NEON },
	})
	-- Wings of light.
	for _, side in { -1, 1 } do
		for i = 0, 3 do
			local feather = CFrame.new(side * 0.36, 0.84 + i * 0.03, -0.4 + i * 0.24)
				* CFrame.Angles(math.rad(26 + i * 17), 0, 0)
				* CFrame.Angles(0, 0, math.rad(side * (-22 + i * 3)))
			local color = if i % 2 == 0 then WHITE else GOLD
			Kit.spike(b, feather, 0.1, 1.95 - i * 0.16, 0.56, color, NEON)
		end
	end
	-- Halo and stock.
	Kit.hoop(b, Kit.turned(0, 1.78, 0.5, 74, 0, 0), 0.44, 0.1, 0.1, 8, GOLD, NEON)
	b.tube(0.66, 0.86, 0.6, GOLD)
	Kit.blade(b, 0.78, 0.76, 80, 0.3, 0.9, 0.46, pearl)
	Kit.blade(b, 0.56, 0.76, 100, 0.24, 0.7, 0.4, GOLD)
	-- The explosion.
	b.tube(-0.76, -1.02, 1, GOLD)
	b.tube(-1, -1.4, 0.56, WHITE, NEON)
	local core = CFrame.new(0, AXIS, -2)
	b.ball(1.16, core, WHITE, NEON)
	b.ball(1.5, core, b.glow, FIELD)
	for i = 0, 7 do
		-- Shards fly off in all colours, upwards and downwards.
		local lean = (i % 4 - 1.5) * 30 + (if i < 4 then 0 else 180)
		local shard = core * CFrame.Angles(math.rad(lean), 0, 0) * CFrame.new(0, 0.66, 0)
		local long = if i % 4 == 1 or i % 4 == 2 then 0.85 else 0.62
		Kit.spike(b, shard, 0.2, long, 0.32, rainbow(i / 8), NEON)
	end
	-- Every colour runs along the barrel into the muzzle.
	for i = 0, 5 do
		local angle = (i + 0.5) * math.pi / 3
		b.bar(
			Kit.around(angle, 0.5, -2.2).Position,
			Kit.around(angle, 0.27, b.tip + 0.7).Position,
			0.15,
			rainbow(i / 6),
			NEON
		)
	end
	b.tube(-3.3, -3.5, 0.98, GOLD)
	-- Crown.
	b.tube(b.tip + 0.95, b.tip + 0.5, 0.92, GOLD)
	b.tube(b.tip + 0.8, b.tip + 0.66, 1.02, pearl)
	b.tube(b.tip + 0.51, b.tip + 0.44, 0.74, b.glow, NEON)
	for i = 0, 5 do
		local point = Kit.around(i * math.pi / 3, 0.4, b.tip + 0.6)
			* CFrame.Angles(math.rad(-66), 0, 0)
		Kit.spike(b, point, 0.26, 0.66, 0.18, GOLD)
	end
	b.ball(0.58, CFrame.new(0, AXIS, b.tip + 0.3), WHITE, NEON)
end

return Last
