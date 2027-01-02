--!strict
-- Guns six to ten: each one is built around one big idea.

local Kit = require(script.Parent.Kit)

type Builder = Kit.Builder

local Middle = {}

local AXIS = Kit.AXIS
local NEON, GLASS = Enum.Material.Neon, Enum.Material.Glass
local FIELD = Enum.Material.ForceField
local INK, NAVY, STEEL, SILVER = Kit.INK, Kit.NAVY, Kit.STEEL, Kit.SILVER
local GOLD, COPPER, WHITE = Kit.GOLD, Kit.COPPER, Kit.WHITE
local BLACK = Color3.fromRGB(12, 12, 18)

-- Quantum breaker: two claws hold an atom with a black core. Stock and barrel are broken into
-- slices that float in the light.
function Middle.quantum(b: Builder)
	local violet = Color3.fromRGB(120, 60, 230)
	local cyan = Color3.fromRGB(70, 225, 255)
	Kit.grip(b, violet)
	Kit.hull(b, 0.6, 0.7, 0.72, 0.5, -0.62, Color3.fromRGB(58, 42, 110), 0.15)
	Kit.slab(b, 0.48, 0.16, 0.36, 0.45, -0.7, INK)
	Kit.slab(b, 0.64, 0.08, 0.84, 0.4, -0.5, cyan, NEON)
	Kit.slab(b, 0.64, 0.08, 0.6, 0.25, -0.55, b.glow, NEON)
	-- Sliced stock.
	b.tube(0.45, 1.35, 0.2, b.glow, NEON)
	for i = 0, 2 do
		local z = 0.6 + i * 0.28
		local shift = if i == 1 then 0.1 else -0.05
		local color = if i == 1 then violet else INK
		Kit.slab(b, 0.5 - i * 0.04, 0.62 - i * 0.06, 0.7 + shift, z, z + 0.17, color)
	end
	-- Crest.
	Kit.blade(b, 0.94, -0.3, 56, 0.16, 1.35, 0.62, violet)
	Kit.blade(b, 0.94, -0.42, 56, 0.1, 1.3, 0.62, b.glow, NEON)
	Kit.blade(b, 0.94, 0.18, 66, 0.2, 0.8, 0.5, INK)
	-- Collar.
	b.tube(-0.58, -0.84, 0.92, INK)
	b.tube(-0.82, -0.9, 0.7, b.glow, NEON)
	-- The atom.
	local core = CFrame.new(0, AXIS, -1.62)
	b.ball(0.58, core, BLACK)
	b.ball(0.78, core, b.glow, FIELD)
	for index, lean in { 38, -38 } do
		local orbit = core
			* CFrame.Angles(math.rad(lean), 0, 0)
			* Kit.SIDE
			* CFrame.Angles(math.rad(64), 0, 0)
		local color = if index == 1 then b.glow else cyan
		Kit.hoop(b, orbit, 0.66, 0.08, 0.08, 12, color, NEON)
		b.ball(0.2, orbit * CFrame.new(0.66, 0, 0), WHITE, NEON)
	end
	for _, side in { -1, 1 } do
		Kit.curve(b, {
			Vector3.new(0, AXIS + side * 0.3, -0.75),
			Vector3.new(0, AXIS + side * 0.82, -1.12),
			Vector3.new(0, AXIS + side * 0.92, -1.68),
			Vector3.new(0, AXIS + side * 0.72, -2.14),
			Vector3.new(0, AXIS + side * 0.34, -2.44),
		}, 0.3, 0.17, violet)
		b.disc(0.34, 0.36, CFrame.new(0, AXIS + side * 0.82, -1.12), GOLD)
		b.disc(0.18, 0.42, CFrame.new(0, AXIS + side * 0.82, -1.12), cyan, NEON)
		b.ball(0.26, CFrame.new(0, AXIS + side * 0.3, -2.46), cyan, NEON)
	end
	-- Floating slices of the barrel, every one turned a little further.
	b.tube(-1.85, b.tip + 0.05, 0.14, WHITE, NEON)
	for i = 0, 3 do
		local size = 0.72 - i * 0.1
		local z = -2.72 - i * 0.38
		local slice = Kit.turned(0, AXIS, z, 0, 0, 45 + i * 15)
		local color = if i % 2 == 0 then violet else INK
		b.block(Vector3.new(size, size, 0.17), slice, color)
		local rim = if i % 2 == 0 then cyan else b.glow
		b.block(Vector3.new(size + 0.07, size + 0.07, 0.05), slice, rim, NEON)
	end
	for i = 0, 5 do
		local chip = Kit.around(i * 2.4 + 0.5, 0.56 - i * 0.03, -2.6 - i * 0.27)
			* CFrame.Angles(i, i * 1.7, 0)
		local color = if i % 2 == 0 then cyan else violet
		b.block(Vector3.one * (0.17 - i * 0.012), chip, color, if i % 2 == 0 then NEON else nil)
	end
	b.ball(0.26, CFrame.new(0, AXIS, b.tip + 0.08), b.glow, NEON)
end

-- Sound breaker: loudspeaker on the side, equalizer on top, a horn and waves in front of it.
function Middle.sonic(b: Builder)
	local pink = Color3.fromRGB(255, 70, 165)
	local teal = Color3.fromRGB(30, 125, 140)
	Kit.grip(b, pink)
	Kit.hull(b, 0.68, 0.74, 0.72, 0.7, -0.9, teal, 0.15)
	Kit.slab(b, 0.52, 0.16, 0.34, 0.65, -0.95, INK)
	-- Loudspeakers.
	Kit.medal(b, 0.74, 0.76, -0.24, {
		{ width = 0.96, color = INK },
		{ width = 0.82, color = pink, material = NEON },
		{ width = 0.68, color = NAVY },
		{ width = 0.3, color = b.glow, material = NEON },
	})
	Kit.medal(b, 0.74, 0.76, 0.42, {
		{ width = 0.42, color = INK },
		{ width = 0.24, color = b.glow, material = NEON },
	})
	-- Equalizer.
	Kit.slab(b, 0.36, 0.14, 1.12, 0.66, -0.86, INK)
	for i, height in { 0.24, 0.46, 0.32, 0.66, 0.4, 0.54, 0.22 } do
		local at = CFrame.new(0, 1.16 + height / 2, 0.78 - i * 0.215)
		local color = if i % 2 == 0 then pink else b.glow
		b.block(Vector3.new(0.24, height, 0.14), at, color, NEON)
	end
	-- Tuning fork as the stock.
	b.tube(0.65, 0.95, 0.4, INK)
	Kit.slab(b, 0.2, 0.8, AXIS, 0.84, 1.02, SILVER)
	for _, side in { -1, 1 } do
		Kit.slab(b, 0.18, 0.17, AXIS + side * 0.33, 0.95, 1.55, SILVER)
		Kit.slab(b, 0.22, 0.22, AXIS + side * 0.33, 1.42, 1.56, pink, NEON)
	end
	-- Horn.
	local from = -0.85
	for i, width in { 0.46, 0.52, 0.62, 0.78, 1.02, 1.34 } do
		local color = if i % 2 == 0 then Kit.light(teal, 0.25) else teal
		b.tube(from, from - 0.36, width, color)
		if i > 1 then
			local rim = if i % 2 == 0 then pink else b.glow
			b.tube(from + 0.03, from - 0.05, width + 0.06, rim, NEON)
		end
		from -= 0.36
	end
	b.tube(from + 0.04, from - 0.14, 1.66, GOLD)
	b.tube(from - 0.1, from - 0.17, 1.48, INK)
	b.tube(from - 0.1, from - 0.2, 1.14, b.glow, NEON)
	b.ball(0.62, CFrame.new(0, AXIS, from - 0.16), pink, NEON)
	-- Waves: bows that float away.
	for i = 0, 2 do
		local radius = 0.5 + i * 0.3
		local middle = CFrame.new(0, AXIS, from - 0.08 + i * 0.06)
		local color = if i == 1 then pink else b.glow
		for step = -2, 2 do
			local angle = step * 0.3
			local long = radius * 0.31
			local at = middle * CFrame.Angles(angle, 0, 0) * CFrame.new(0, 0, -radius)
			b.block(Vector3.new(0.3, long, 0.1), at, color, NEON)
		end
	end
end

-- Crystal lance: a giant crystal in golden claws, smaller ones break out around it and at the
-- stock.
function Middle.crystal(b: Builder)
	local pale = Kit.light(b.glow, 0.5)
	local deep = Color3.fromRGB(140, 60, 215)
	Kit.grip(b, GOLD)
	Kit.hull(b, 0.62, 0.7, 0.72, 0.6, -0.86, Color3.fromRGB(92, 56, 145), 0.15)
	Kit.slab(b, 0.5, 0.15, 0.35, 0.55, -0.9, GOLD)
	Kit.slab(b, 0.3, 0.12, 1.09, 0.5, -0.8, GOLD)
	-- Gem on the side.
	local gem = Kit.turned(0, 0.74, -0.15, 45, 0, 0)
	b.block(Vector3.new(0.68, 0.52, 0.52), gem, GOLD)
	b.block(Vector3.new(0.76, 0.38, 0.38), gem, b.glow, NEON)
	b.block(Vector3.new(0.82, 0.16, 0.16), gem, WHITE, NEON)
	-- Collar.
	b.tube(-0.8, -1.02, 1, GOLD)
	b.tube(-1, -1.1, 0.84, b.glow, NEON)
	-- The lance, thickest a bit in front of its foot.
	local belly = -1.95
	local long = belly - b.tip
	for turn = 0, 1 do
		local roll = CFrame.Angles(0, turn * math.pi / 2, 0)
		local front = Kit.turned(0, AXIS, belly + turn * 0.02, -90, 0, 0) * roll
		local back = Kit.turned(0, AXIS, belly, 90, 0, 0) * roll
		local color = if turn == 0 then pale else b.glow
		-- Two steps, so that the tip is thin from every side.
		Kit.spike(b, front, 0.46, long * 0.72, 1.06, color, GLASS)
		Kit.spike(b, front * CFrame.new(0, -0.04, 0), 0.24, long * 0.88, 0.8, color, GLASS)
		Kit.spike(b, front * CFrame.new(0, -0.08, 0), 0.1, long + 0.08, 0.5, b.glow, NEON)
		Kit.spike(b, back, 0.46, 1.3, 1.06, color, GLASS)
	end
	-- Golden claws.
	for i = 0, 3 do
		local angle = math.pi / 4 + i * math.pi / 2
		Kit.curve(b, {
			Kit.around(angle, 0.4, -0.9).Position,
			Kit.around(angle, 0.66, -1.35).Position,
			Kit.around(angle, 0.42, -2).Position,
		}, 0.18, 0.13, GOLD)
	end
	-- Crystals around the foot.
	for i = 0, 5 do
		local shard = Kit.around(i * math.pi / 3, 0.3, -0.98) * CFrame.Angles(math.rad(-50), 0, 0)
		local color = if i % 2 == 0 then deep else pale
		Kit.spike(b, shard, 0.18, 1.3 - i % 2 * 0.3, 0.38, color, GLASS)
	end
	-- Splinters float around the point.
	for i = 0, 3 do
		local splinter = Kit.around(i * math.pi / 2, 0.52 - i * 0.05, -2.7 - i * 0.24)
			* CFrame.Angles(math.rad(-82), 0, 0)
		Kit.spike(b, splinter, 0.11, 0.5, 0.2, b.glow, NEON)
	end
	-- Crest and stock.
	for i = 0, 2 do
		local color = if i == 1 then pale else deep
		Kit.blade(
			b,
			1.05,
			-0.05 + i * 0.26,
			22 + i * 16,
			0.18 + i * 0.03,
			1.0 - i * 0.1,
			0.38,
			color,
			GLASS
		)
	end
	b.tube(0.55, 0.72, 0.6, GOLD)
	Kit.blade(b, 0.8, 0.55, 78, 0.24, 1.0, 0.42, b.glow, NEON)
	Kit.blade(b, 0.58, 0.55, 98, 0.28, 0.9, 0.42, deep, GLASS)
end

-- Twin thunder: two coil barrels above each other, lightning jumps between them and joins in
-- front.
function Middle.twin(b: Builder)
	local blue = Color3.fromRGB(70, 170, 255)
	local royal = Color3.fromRGB(50, 78, 165)
	Kit.grip(b, GOLD)
	Kit.hull(b, 0.78, 1, 0.8, 0.6, -0.85, royal, 0.18)
	Kit.slab(b, 0.56, 0.16, 0.28, 0.5, -0.8, GOLD)
	b.disc(0.86, 0.84, CFrame.new(0, 0.8, -0.14), GOLD)
	b.disc(0.72, 0.9, CFrame.new(0, 0.8, -0.14), INK)
	Kit.boltSign(b, 0.96, 0.8, -0.14, 0.62, b.glow)
	-- Capacitors on the back.
	for _, side in { -1, 1 } do
		b.tube(0.42, -0.5, 0.32, blue, NEON, side * 0.22, 0.7)
		b.tube(0.52, 0.34, 0.4, INK, nil, side * 0.22, 0.7)
		b.tube(-0.44, -0.62, 0.4, INK, nil, side * 0.22, 0.7)
	end
	b.tube(0.02, -0.1, 0.38, GOLD, nil, 0.22, 0.7)
	b.tube(0.02, -0.1, 0.38, GOLD, nil, -0.22, 0.7)
	-- Stock in the shape of a lightning bolt.
	Kit.slab(b, 0.44, 0.6, 0.76, 0.55, 0.78, INK)
	b.bar(Vector3.new(0, 0.66, 0.72), Vector3.new(0, 1.04, 1.16), 0.3, b.glow, NEON)
	b.bar(Vector3.new(0, 1.04, 1.1), Vector3.new(0, 0.7, 1.16), 0.2, b.glow, NEON)
	Kit.blade(b, 0.66, 1.04, 54, 0.24, 0.78, 0.34, b.glow, NEON)
	-- Barrels.
	b.tube(-0.8, -1, 0.5, INK)
	for _, side in { -1, 1 } do
		local y = side * 0.46
		b.tube(-0.75, b.tip + 0.4, 0.3, STEEL, nil, 0, y)
		b.tube(-0.8, -1.02, 0.62, INK, nil, 0, y)
		for i = 0, 3 do
			local z = -1.12 - i * 0.56
			local width = 0.6 - i * 0.03
			b.tube(z, z - 0.3, width, if i % 2 == 0 then royal else COPPER, nil, 0, y)
			b.tube(z - 0.27, z - 0.38, width - 0.1, b.glow, NEON, 0, y)
		end
		b.tube(b.tip + 1, b.tip + 0.62, 0.5, INK, nil, 0, y)
		b.tube(b.tip + 0.66, b.tip + 0.42, 0.66, GOLD, nil, 0, y)
		b.ball(0.46, CFrame.new(0, AXIS + y, b.tip + 0.38), blue, NEON)
		-- From the muzzle to the middle.
		Kit.curve(b, {
			Vector3.new(0, AXIS + y, b.tip + 0.3),
			Vector3.new(0, AXIS + y * 0.5, b.tip + 0.34),
			Vector3.new(0, AXIS + y * 0.56, b.tip + 0.1),
			Vector3.new(0, AXIS, b.tip + 0.12),
		}, 0.1, 0.08, WHITE, NEON)
	end
	b.ball(0.24, CFrame.new(0, AXIS, b.tip + 0.1), WHITE, NEON)
	for i = 0, 2 do
		local z = -1.3 - i * 0.66
		Kit.curve(b, {
			Vector3.new(0, AXIS + 0.3, z),
			Vector3.new(0, AXIS + 0.02, z + 0.1),
			Vector3.new(0, AXIS + 0.05, z - 0.14),
			Vector3.new(0, AXIS - 0.3, z - 0.02),
		}, 0.08, 0.08, WHITE, NEON)
	end
end

-- Phoenix wing: burning wings swept back, a long tail and a golden beak with fire inside.
function Middle.phoenix(b: Builder)
	local ember = Color3.fromRGB(255, 205, 60)
	local red = Color3.fromRGB(200, 40, 32)
	Kit.grip(b, GOLD)
	Kit.hull(b, 0.56, 0.68, 0.72, 0.6, -0.88, red, 0.14)
	Kit.ramp(b, 0.4, 0.26, 0.4, -0.3, -1.3, "front", true, GOLD)
	-- Wings: long feathers, short golden ones above them.
	for _, side in { -1, 1 } do
		for i = 0, 4 do
			local feather = CFrame.new(side * 0.27, 0.78, -0.62 + i * 0.2)
				* CFrame.Angles(math.rad(24 + i * 15), 0, 0)
				* CFrame.Angles(0, 0, math.rad(side * (-26 + i * 3)))
			local long = 1.75 - math.abs(i - 1.5) * 0.18
			local color = if i % 2 == 0 then red else b.glow
			Kit.spike(b, feather, 0.09, long, 0.5, color, if i % 2 == 0 then nil else NEON)
		end
		for i = 0, 2 do
			local feather = CFrame.new(side * 0.33, 0.74, -0.6 + i * 0.24)
				* CFrame.Angles(math.rad(30 + i * 18), 0, 0)
				* CFrame.Angles(0, 0, math.rad(side * (-25 + i * 3)))
			Kit.spike(b, feather, 0.12, 0.95 - i * 0.08, 0.42, ember, NEON)
		end
		b.disc(0.44, 0.14, CFrame.new(side * 0.3, 0.74, -0.42), GOLD)
	end
	-- Tail.
	for i = -1, 1 do
		local lean = 86 - i * 16
		local color = if i == 0 then ember else b.glow
		Kit.blade(
			b,
			0.72 + i * 0.14,
			0.5,
			lean,
			0.13 + i * 0.03,
			1.25 - math.abs(i) * 0.15,
			0.34,
			color,
			NEON
		)
	end
	-- Neck of scales with fire between them.
	b.tube(-0.8, b.tip + 1.2, 0.36, ember, NEON)
	for i = 0, 3 do
		local z = -0.84 - i * 0.48
		local width = 0.72 - i * 0.04
		b.tube(z, z - 0.14, width, GOLD)
		b.tube(z - 0.12, z - 0.36, width - 0.12, red)
	end
	-- Head.
	local head = b.tip + 1.14
	Kit.hull(b, 0.6, 0.62, AXIS + 0.1, head + 0.36, head - 0.3, red, 0.15)
	b.disc(0.3, 0.66, CFrame.new(0, AXIS + 0.18, head - 0.06), INK)
	b.disc(0.2, 0.7, CFrame.new(0, AXIS + 0.18, head - 0.06), ember, NEON)
	Kit.ramp(b, 0.46, 0.36, AXIS + 0.08, head - 0.26, b.tip - 0.06, "front", false, GOLD)
	Kit.slab(b, 0.42, 0.1, AXIS + 0.06, head - 0.26, b.tip + 0.06, GOLD)
	Kit.ramp(b, 0.16, 0.22, AXIS + 0.04, b.tip + 0.2, b.tip - 0.04, "back", true, GOLD)
	b.wedge(Vector3.new(0.36, 0.2, 0.66), Kit.turned(0, AXIS - 0.24, head - 0.5, -8, 0, 180), GOLD)
	b.ball(0.3, CFrame.new(0, AXIS - 0.06, head - 0.34), b.glow, NEON)
	for i = 0, 2 do
		local color = if i == 1 then ember else b.glow
		Kit.blade(
			b,
			AXIS + 0.32,
			head - 0.12 + i * 0.2,
			42 + i * 14,
			0.12 + i * 0.03,
			0.95,
			0.28,
			color,
			NEON
		)
	end
end

return Middle
