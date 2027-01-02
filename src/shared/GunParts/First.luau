--!strict
-- The first five guns: small and cute at the start, a real cannon at the end.

local Kit = require(script.Parent.Kit)

type Builder = Kit.Builder

local First = {}

local AXIS = Kit.AXIS
local NEON, GLASS = Enum.Material.Neon, Enum.Material.Glass
local INK, NAVY, STEEL, SILVER = Kit.INK, Kit.NAVY, Kit.STEEL, Kit.SILVER
local GOLD, COPPER, WHITE = Kit.GOLD, Kit.COPPER, Kit.WHITE

-- Retro ray gun: round belly with a porthole, rocket fins, cooling discs and a spark at the tip.
function First.spark(b: Builder)
	local blue = Color3.fromRGB(70, 125, 190)
	Kit.grip(b, COPPER)
	b.ball(1.24, CFrame.new(0, AXIS + 0.04, -0.05), blue)
	b.tube(0.03, -0.13, 1.31, COPPER, nil, 0, 0.04)
	Kit.medal(b, 1.33, AXIS + 0.04, -0.05, {
		{ width = 0.78, color = COPPER },
		{ width = 0.58, color = INK },
		{ width = 0.44, color = b.glow, material = NEON },
	})
	-- Rocket engine at the back.
	b.tube(0.4, 0.74, 0.62, COPPER)
	b.tube(0.74, 0.86, 0.46, INK)
	b.ball(0.4, CFrame.new(0, AXIS, 0.92), b.glow, NEON)
	Kit.blade(b, 1.1, 0.34, 48, 0.14, 0.85, 0.62, COPPER)
	for _, side in { -1, 1 } do
		local fin = Kit.around(side * math.pi / 2, 0.4, 0.3) * CFrame.Angles(math.rad(50), 0, 0)
		Kit.spike(b, fin, 0.1, 0.62, 0.44, COPPER)
	end
	-- Aerial with a spark.
	b.bar(Vector3.new(0, 1.22, -0.24), Vector3.new(0, 1.66, -0.5), 0.09, STEEL)
	b.ball(0.26, CFrame.new(0, 1.7, -0.52), b.glow, NEON)
	-- Barrel: glowing core between discs that get smaller.
	b.tube(-0.5, -1.6, 0.44, b.glow, NEON)
	for i = 0, 2 do
		local z = -0.66 - i * 0.34
		b.tube(z, z - 0.15, 1.06 - i * 0.2, if i == 1 then blue else COPPER)
		b.tube(z - 0.13, z - 0.2, 0.86 - i * 0.2, INK)
	end
	b.tube(-1.55, b.tip + 0.3, 0.3, SILVER)
	b.tube(b.tip + 0.48, b.tip + 0.3, 0.5, COPPER)
	b.ball(0.46, CFrame.new(0, AXIS, b.tip + 0.14), b.glow, NEON)
end

-- Tesla pistol: a coil tower, a battery as the stock and a fork with lightning between its tips.
function First.volt(b: Builder)
	Kit.grip(b, INK)
	Kit.hull(b, 0.6, 0.68, 0.72, 0.45, -0.8, b.body, 0.13)
	Kit.slab(b, 0.5, 0.2, 0.37, 0.4, -0.9, INK)
	Kit.ramp(b, 0.4, 0.2, 1.05, -0.2, -0.78, "front", false, INK)
	b.disc(0.72, 0.66, CFrame.new(0, 0.74, -0.18), INK)
	Kit.boltSign(b, 0.72, 0.74, -0.18, 0.56, b.glow)
	-- Battery.
	b.tube(0.4, 0.56, 0.6, INK)
	b.tube(0.5, 1, 0.48, b.glow, NEON)
	b.tube(0.72, 0.8, 0.54, INK)
	b.tube(0.95, 1.1, 0.6, COPPER)
	b.tube(1.1, 1.2, 0.26, SILVER)
	-- Coil tower.
	Kit.pole(b, 0, 0.16, 1, 1.56, 0.28, INK)
	for i = 0, 2 do
		local y = 1.1 + i * 0.15
		Kit.pole(b, 0, 0.16, y, y + 0.09, 0.56 - i * 0.07, COPPER)
	end
	Kit.pole(b, 0, 0.16, 1.5, 1.62, 0.64, SILVER)
	b.ball(0.42, CFrame.new(0, 1.7, 0.16), b.glow, NEON)
	-- Fork.
	b.tube(-0.75, -1.02, 0.78, INK)
	b.tube(-1, -1.1, 0.58, b.glow, NEON)
	local z = b.tip + 0.16
	for _, side in { -1, 1 } do
		local y = AXIS + side * 0.42
		Kit.curve(b, {
			Vector3.new(0, AXIS + side * 0.24, -0.95),
			Vector3.new(0, y, -1.22),
			Vector3.new(0, y, z + 0.3),
			Vector3.new(0, AXIS + side * 0.3, z),
		}, 0.17, 0.15, SILVER)
		for i = 0, 2 do
			local from = -1.32 - i * 0.26
			local color = if i == 1 then COPPER else WHITE
			b.tube(from, from - 0.14, 0.4 - i * 0.04, color, nil, 0, side * 0.42)
		end
		b.ball(0.32, CFrame.new(0, AXIS + side * 0.28, z), b.glow, NEON)
	end
	-- The lightning: down the middle and from tip to tip.
	Kit.curve(b, {
		Vector3.new(0, AXIS, -1.05),
		Vector3.new(0, AXIS + 0.13, -1.38),
		Vector3.new(0, AXIS - 0.12, -1.52),
		Vector3.new(0, AXIS + 0.12, -1.86),
		Vector3.new(0, AXIS - 0.12, -2),
		Vector3.new(0, AXIS + 0.02, -2.3),
	}, 0.1, 0.07, WHITE, NEON)
	Kit.curve(b, {
		Vector3.new(0, AXIS + 0.28, z),
		Vector3.new(0, AXIS + 0.04, z + 0.12),
		Vector3.new(0, AXIS - 0.02, z - 0.12),
		Vector3.new(0, AXIS - 0.28, z),
	}, 0.08, 0.08, WHITE, NEON)
end

-- Sniper rifle grown over with ice: crystals on the barrel, icicles below, a blade of ice in front.
function First.frost(b: Builder)
	local ice = Kit.light(b.glow, 0.45)
	local deep = Color3.fromRGB(45, 105, 190)
	Kit.grip(b, deep)
	Kit.hull(b, 0.54, 0.64, 0.74, 0.55, -1.05, b.body, 0.12)
	Kit.slab(b, 0.44, 0.2, 0.4, 0.5, -1.3, deep)
	Kit.ramp(b, 0.34, 0.26, 0.32, -0.86, -1.5, "front", true, deep)
	-- Snowflake.
	b.disc(0.62, 0.58, CFrame.new(0, 0.74, -0.2), deep)
	for i = 0, 2 do
		local arm = Kit.turned(0, 0.74, -0.2, i * 60, 0, 0)
		b.block(Vector3.new(0.62 + i * 0.01, 0.52, 0.08), arm, b.glow, NEON)
	end
	Kit.slab(b, 0.58, 0.07, 0.74, -0.62, -1, b.glow, NEON)
	-- Skeleton stock.
	b.bar(Vector3.new(0, 0.88, 0.5), Vector3.new(0, 0.8, 1.3), 0.22, b.body)
	b.bar(Vector3.new(0, 0.5, 0.45), Vector3.new(0, 0.18, 1.28), 0.18, deep)
	b.block(Vector3.new(0.3, 0.98, 0.2), Kit.turned(0, 0.48, 1.36, -6, 0, 0), INK)
	b.block(Vector3.new(0.24, 0.8, 0.12), Kit.turned(0, 0.48, 1.49, -6, 0, 0), deep)
	-- Scope.
	for _, z in { 0.12, -0.55 } do
		Kit.slab(b, 0.14, 0.3, 1.14, z, z - 0.16, INK)
	end
	b.tube(0.4, -0.85, 0.34, NAVY, nil, 0, 0.66)
	b.tube(0.5, 0.3, 0.44, INK, nil, 0, 0.66)
	b.tube(0.53, 0.45, 0.32, b.glow, NEON, 0, 0.66)
	b.tube(-0.75, -1.08, 0.54, deep, nil, 0, 0.66)
	b.tube(-1.04, -1.11, 0.42, b.glow, NEON, 0, 0.66)
	Kit.pole(b, 0, -0.2, 1.48, 1.64, 0.2, INK)
	-- Barrel with a glowing core in clear ice.
	b.tube(-1, b.tip + 0.3, 0.2, b.glow, NEON)
	b.tube(-1.05, b.tip + 0.5, 0.48, ice, GLASS).Transparency = 0.5
	for i = 0, 2 do
		local z = -1.1 - i * 0.78
		b.tube(z, z - 0.16, 0.6 - i * 0.03, if i == 1 then deep else b.body)
	end
	b.tube(b.tip + 0.58, b.tip + 0.06, 0.44, deep)
	b.tube(b.tip + 0.4, b.tip + 0.26, 0.54, b.body)
	b.tube(b.tip + 0.1, b.tip, 0.3, WHITE, NEON)
	-- Crystals.
	for i = 0, 3 do
		local long = 0.95 - i * 0.17
		local foot = Kit.turned(
			0,
			AXIS + 0.14,
			-1.36 - i * 0.34,
			-24 - i * 4,
			0,
			if i % 2 == 0 then 9 else -9
		)
		local tone = if i % 2 == 0 then ice else b.glow
		Kit.spike(b, foot, 0.2, long, 0.34 - i * 0.04, tone, GLASS)
	end
	for _, side in { -1, 1 } do
		local foot = Kit.turned(0, AXIS + 0.1, -1.4, -30, 0, side * -50)
		Kit.spike(b, foot, 0.14, 0.78, 0.26, ice, GLASS)
	end
	for i = 0, 2 do
		Kit.blade(b, AXIS - 0.16, -1.72 - i * 0.24, 180, 0.12, 0.5 - i * 0.1, 0.2, ice, GLASS)
	end
	Kit.blade(b, AXIS - 0.3, b.tip + 0.95, -90, 0.12, 1.3, 0.3, b.glow, GLASS)
end

-- Plasma thrower: a ball of bubbling slime on top, thick hoses and a wide bell that drips.
function First.plasma(b: Builder)
	local moss = Color3.fromRGB(70, 110, 78)
	local rust = Color3.fromRGB(205, 130, 60)
	local pale = Kit.light(b.glow, 0.6)
	Kit.grip(b, rust)
	Kit.hull(b, 0.74, 0.68, 0.7, 0.6, -0.95, moss, 0.15)
	Kit.slab(b, 0.56, 0.18, 0.36, 0.55, -1, INK)
	for i = 0, 3 do
		local slit = Kit.turned(0, 0.7, 0.38 - i * 0.22, 24, 0, 0)
		b.block(Vector3.new(0.8, 0.36, 0.09), slit, b.glow, NEON)
	end
	-- Stock with a small bottle.
	Kit.ramp(b, 0.46, 0.5, 0.42, 1.3, 0.55, "back", false, INK)
	b.tube(0.58, 1.12, 0.36, b.glow, NEON, 0, 0.2)
	b.tube(0.54, 0.68, 0.46, rust, nil, 0, 0.2)
	b.tube(1.06, 1.2, 0.46, rust, nil, 0, 0.2)
	-- The tank: slime in a glass ball with two iron hoops.
	local tank = CFrame.new(0, 1.5, -0.22)
	Kit.pole(b, 0, -0.22, 0.95, 1.1, 0.9, INK)
	b.ball(1.3, tank, b.glow, GLASS).Transparency = 0.6
	b.ball(1.08, tank * CFrame.new(0, -0.06, 0), b.glow, NEON)
	b.tube(-0.15, -0.29, 1.38, rust, nil, 0, 0.8)
	Kit.pole(b, 0, -0.22, 2.06, 2.2, 0.5, rust)
	Kit.pole(b, 0, -0.22, 2.18, 2.28, 0.26, INK)
	for _, side in { -1, 1 } do
		b.ball(0.24, tank * CFrame.new(side * 0.5, 0.16, -0.26), pale, NEON)
		b.ball(0.17, tank * CFrame.new(side * 0.52, -0.08, 0.28), pale, NEON)
		-- Hoses.
		Kit.curve(b, {
			Vector3.new(side * 0.3, 1.5, -0.7),
			Vector3.new(side * 0.42, 1.5, -1.16),
			Vector3.new(side * 0.42, 1.16, -1.5),
			Vector3.new(side * 0.26, 0.82, -1.66),
		}, 0.2, 0.2, b.glow, NEON)
	end
	-- Barrel and bell.
	b.tube(-0.9, -1.22, 0.9, INK)
	b.tube(-1.2, b.tip + 0.7, 0.58, STEEL)
	b.tube(-1.56, -1.78, 0.82, rust)
	b.tube(-1.9, -1.98, 0.68, b.glow, NEON)
	b.tube(-2.08, -2.16, 0.68, b.glow, NEON)
	b.tube(b.tip + 0.95, b.tip + 0.66, 0.78, moss)
	b.tube(b.tip + 0.68, b.tip + 0.34, 1, Kit.light(moss))
	b.tube(b.tip + 0.38, b.tip + 0.04, 1.24, INK)
	b.tube(b.tip + 0.26, b.tip + 0.14, 1.34, rust)
	b.tube(b.tip + 0.06, b.tip, 1.06, b.glow, NEON)
	-- Slime runs out of the bell.
	Kit.pole(b, 0, b.tip + 0.04, -0.16, 0.3, 0.2, b.glow, NEON)
	b.ball(0.3, CFrame.new(0, -0.18, b.tip + 0.04), b.glow, NEON)
	Kit.pole(b, 0.24, b.tip + 0.04, 0.04, 0.4, 0.14, b.glow, NEON)
	b.ball(0.2, CFrame.new(0.24, 0.02, b.tip + 0.04), b.glow, NEON)
	-- Second handle.
	b.block(Vector3.new(0.26, 0.62, 0.34), Kit.turned(0, 0.14, -1.42, -12, 0, 0), INK)
	b.block(Vector3.new(0.32, 0.12, 0.42), Kit.turned(0, -0.18, -1.49, -12, 0, 0), rust)
end

-- Photon cannon: red racing armour, a reactor wheel and an open light beam between two rails.
function First.photon(b: Builder)
	local red = Color3.fromRGB(190, 40, 52)
	Kit.grip(b, GOLD)
	Kit.hull(b, 0.68, 0.78, 0.72, 0.65, -0.9, red, 0.16)
	Kit.slab(b, 0.54, 0.16, 0.32, 0.6, -0.95, GOLD)
	Kit.ramp(b, 0.42, 0.34, 1.08, 0.1, -0.86, "front", false, GOLD)
	Kit.ramp(b, 0.28, 0.36, 1.1, 0.16, -0.7, "front", false, INK)
	-- Reactor wheel with teeth.
	for i = 0, 2 do
		local teeth = Kit.turned(0, 0.72, -0.1, i * 60 + 30, 0, 0)
		b.block(Vector3.new(0.74 + i * 0.01, 0.94, 0.17), teeth, GOLD)
	end
	Kit.medal(b, 0.8, 0.72, -0.1, {
		{ width = 0.78, color = GOLD },
		{ width = 0.6, color = INK },
		{ width = 0.46, color = b.glow, material = NEON },
		{ width = 0.18, color = WHITE, material = NEON },
	})
	-- Stock with exhausts and a spoiler.
	Kit.hull(b, 0.5, 0.56, 0.68, 1.25, 0.6, NAVY, 0.1)
	for _, side in { -1, 1 } do
		b.tube(1, 1.4, 0.3, GOLD, nil, side * 0.17, 0.02)
		b.tube(1.36, 1.43, 0.2, b.glow, NEON, side * 0.17, 0.02)
	end
	for i = 0, 2 do
		local fin = Kit.turned(0, 1.12 + i * 0.05, 0.62 + i * 0.26, 38, 0, 0)
		b.block(Vector3.new(0.46, 0.62, 0.11), fin, if i == 1 then GOLD else red)
	end
	-- The beam between the rails.
	b.tube(-0.85, b.tip + 0.15, 0.36, b.glow, GLASS).Transparency = 0.45
	b.tube(-0.85, b.tip + 0.05, 0.18, WHITE, NEON)
	b.tube(-0.85, -1.06, 0.9, INK)
	b.tube(-1.04, -1.12, 0.72, b.glow, NEON)
	local front = b.tip + 0.3
	for _, side in { -1, 1 } do
		local up = side > 0
		Kit.slab(b, 0.38, 0.2, AXIS + side * 0.46, -0.95, front, red)
		Kit.slab(b, 0.2, 0.14, AXIS + side * 0.59, -1.05, front + 0.14, GOLD)
		Kit.ramp(b, 0.34, 0.3, AXIS + side * 0.35, front + 0.02, b.tip - 0.3, "front", not up, GOLD)
		for i = 0, 2 do
			Kit.blade(
				b,
				AXIS + side * 0.6,
				-1.42 - i * 0.62,
				if up then 42 else 138,
				0.12,
				0.44 - i * 0.06,
				0.34,
				if i == 1 then GOLD else red
			)
		end
	end
	for i = 0, 3 do
		local z = -1.3 - i * 0.66
		b.tube(z, z - 0.16, 0.78, INK)
		b.tube(z - 0.04, z - 0.12, 0.84, b.glow, NEON)
	end
end

return First
