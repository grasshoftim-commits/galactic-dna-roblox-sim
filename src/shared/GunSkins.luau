--!strict
-- The look of every gun. Each skin gets a builder and adds its parts around the grip: the barrel
-- points to -Z, its axis lies at AXIS above the grip and it ends at `tip`.

export type Builder = {
	glow: Color3,
	body: Color3,
	tip: number, -- Z of the muzzle
	-- All of them return the new part.
	block: (Vector3, CFrame, Color3, Enum.Material?) -> Part,
	wedge: (Vector3, CFrame, Color3, Enum.Material?) -> Part,
	ball: (number, CFrame, Color3, Enum.Material?) -> Part,
	-- Cylinder along the barrel from one Z to another; x and y are relative to the axis.
	tube: (number, number, number, Color3, Enum.Material?, number?, number?) -> Part,
	-- Bar between two points.
	bar: (Vector3, Vector3, number, Color3, Enum.Material?) -> Part,
}

local GunSkins = {}

local AXIS = 0.7
local METAL, NEON = Enum.Material.Metal, Enum.Material.Neon
local GLASS, PLATE = Enum.Material.Glass, Enum.Material.DiamondPlate
local SMOOTH = Enum.Material.SmoothPlastic

local DARK = Color3.fromRGB(32, 34, 44)
local BLACK = Color3.fromRGB(12, 12, 18)
local STEEL = Color3.fromRGB(150, 158, 175)
local BRASS = Color3.fromRGB(205, 140, 60)
local GOLD = Color3.fromRGB(255, 195, 70)
local WHITE = Color3.new(1, 1, 1)

local function turned(x: number, y: number, z: number, rx: number, ry: number, rz: number): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx), math.rad(ry), math.rad(rz))
end

-- Turned around the barrel: `angle` 0 is up.
local function around(angle: number, radius: number, z: number): CFrame
	return CFrame.new(0, AXIS, z) * CFrame.Angles(0, 0, angle) * CFrame.new(0, radius, 0)
end

-- Trigger with guard and a grip with grooves; every gun has them.
local function grip(b: Builder, accent: Color3)
	b.block(Vector3.new(0.1, 0.1, 0.62), CFrame.new(0, 0, -0.45), STEEL)
	b.block(Vector3.new(0.1, 0.34, 0.1), CFrame.new(0, 0.14, -0.74), STEEL)
	b.block(Vector3.new(0.08, 0.26, 0.1), turned(0, 0.18, -0.4, 20, 0, 0), accent)
	for i = 0, 2 do
		b.block(Vector3.new(0.37, 0.07, 0.45), CFrame.new(0, -0.3 + i * 0.2, 0), BLACK, SMOOTH)
	end
	b.block(Vector3.new(0.4, 0.1, 0.5), CFrame.new(0, -0.48, 0), accent)
end

-- Retro ray gun: round brass body, cooling discs that get smaller and a spark ball at the tip.
local function spark(b: Builder)
	grip(b, BRASS)
	b.ball(1.1, CFrame.new(0, AXIS, -0.1), b.body)
	b.tube(-0.06, -0.16, 1.18, BRASS)
	b.tube(0.5, 0.75, 0.5, BRASS)
	b.ball(0.36, CFrame.new(0, AXIS, 0.8), b.glow, NEON)
	for _, side in { -1, 1 } do
		b.ball(0.46, CFrame.new(side * 0.42, AXIS, -0.1), b.glow, NEON)
	end
	b.wedge(Vector3.new(0.12, 0.5, 0.8), turned(0, 1.36, 0.1, 0, 180, 0), BRASS)
	b.tube(-0.6, b.tip + 0.25, 0.24, STEEL)
	for i = 0, 3 do
		local z = -0.8 - i * 0.32
		b.tube(z, z - 0.1, 0.92 - i * 0.16, if i % 2 == 0 then BRASS else b.body)
		b.tube(z - 0.1, z - 0.15, 0.6 - i * 0.1, b.glow, NEON)
	end
	b.ball(0.42, CFrame.new(0, AXIS, b.tip + 0.12), b.glow, NEON)
end

-- Tesla pistol: two prongs with insulators, lightning jumps between their tips.
local function volt(b: Builder)
	grip(b, DARK)
	b.block(Vector3.new(0.56, 0.66, 1.4), CFrame.new(0, AXIS, -0.2), b.body)
	b.block(Vector3.new(0.6, 0.2, 1.2), CFrame.new(0, 0.42, -0.2), DARK, PLATE)
	b.wedge(Vector3.new(0.5, 0.4, 0.6), turned(0, 0.84, 0.75, 0, 180, 0), DARK)
	-- Warning stripes.
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			local stripe = turned(side * 0.285, 0.78, 0.2 - i * 0.34, 32, 0, 0)
			b.block(Vector3.new(0.02, 0.5, 0.13), stripe, BLACK, SMOOTH)
		end
	end
	-- Coil on top: a stack of copper windings.
	b.tube(0.35, -0.75, 0.2, DARK, METAL, 0, 0.5)
	for i = 0, 5 do
		local z = 0.25 - i * 0.18
		b.tube(
			z,
			z - 0.1,
			0.36,
			if i % 2 == 0 then b.glow else BRASS,
			if i % 2 == 0 then NEON else METAL,
			0,
			0.5
		)
	end
	b.tube(-0.9, -1.25, 0.6, DARK)
	b.tube(-1.25, -1.32, 0.5, b.glow, NEON)
	for _, side in { -1, 1 } do
		local x = side * 0.27
		b.tube(-1.2, b.tip + 0.3, 0.13, STEEL, METAL, x)
		for i = 0, 2 do
			local z = -1.45 - i * 0.24
			b.tube(z, z - 0.1, 0.3, Color3.fromRGB(235, 235, 240), SMOOTH, x)
		end
		b.ball(0.3, CFrame.new(x, AXIS, b.tip + 0.2), b.glow, NEON)
	end
	-- The lightning itself: a zigzag from tip to tip and one down the middle.
	local z = b.tip + 0.2
	local bolt = {
		Vector3.new(-0.27, AXIS, z),
		Vector3.new(-0.1, AXIS + 0.13, z + 0.05),
		Vector3.new(0.06, AXIS - 0.12, z - 0.05),
		Vector3.new(0.27, AXIS, z),
	}
	for i = 2, #bolt do
		b.bar(bolt[i - 1], bolt[i], 0.06, WHITE, NEON)
	end
	local last = Vector3.new(0, AXIS, -1.3)
	for i = 1, 4 do
		local side = if i % 2 == 0 then -1 else 1
		local point = Vector3.new(side * 0.1, AXIS + side * 0.06, -1.3 - i * 0.24)
		b.bar(last, point, 0.06, b.glow, NEON)
		last = point
	end
end

-- Sniper rifle grown over with ice crystals; the barrel lies in a clear ice sleeve.
local function frost(b: Builder)
	local ice = b.glow:Lerp(WHITE, 0.35)
	local deep = Color3.fromRGB(60, 130, 200)
	grip(b, deep)
	b.block(Vector3.new(0.46, 0.56, 1.7), CFrame.new(0, AXIS, -0.25), b.body)
	b.block(Vector3.new(0.5, 0.12, 1.5), CFrame.new(0, 0.62, -0.25), deep)
	for _, side in { -1, 1 } do
		b.block(Vector3.new(0.03, 0.07, 1.3), CFrame.new(side * 0.25, 0.78, -0.25), b.glow, NEON)
	end
	-- Skeleton stock.
	b.bar(Vector3.new(0, 0.85, 0.55), Vector3.new(0, 0.78, 1.35), 0.2, b.body)
	b.bar(Vector3.new(0, 0.45, 0.5), Vector3.new(0, 0.2, 1.3), 0.16, deep)
	b.block(Vector3.new(0.26, 0.85, 0.18), turned(0, 0.5, 1.4, -6, 0, 0), DARK)
	-- Scope with a glowing lens at both ends.
	b.block(Vector3.new(0.1, 0.24, 0.5), CFrame.new(0, 1.05, -0.25), DARK)
	b.tube(0.3, -0.85, 0.3, DARK, METAL, 0, 0.6)
	b.tube(-0.8, -1, 0.42, deep, METAL, 0, 0.6)
	b.tube(-1, -1.03, 0.34, b.glow, NEON, 0, 0.6)
	b.tube(0.33, 0.3, 0.22, b.glow, NEON, 0, 0.6)
	b.tube(-1, b.tip + 0.1, 0.18, b.glow, NEON)
	b.tube(-1.05, b.tip + 0.5, 0.46, ice, GLASS).Transparency = 0.55
	for i = 0, 3 do
		local z = -1.1 - i * (-b.tip - 1.6) / 3
		b.tube(z, z - 0.12, 0.54, b.body)
	end
	b.tube(b.tip + 0.32, b.tip + 0.02, 0.36, deep)
	b.tube(b.tip + 0.02, b.tip - 0.02, 0.22, WHITE, NEON)
	-- Crystals: four-sided spikes, longer towards the receiver.
	for i = 0, 7 do
		local z = -1.15 - (i // 2) * 0.42
		local side = if i % 2 == 0 then -1 else 1
		local length = 0.75 - (i // 2) * 0.12
		local lean = CFrame.new(0, AXIS + 0.12, z)
			* CFrame.Angles(math.rad(-28), 0, math.rad(side * -38))
		local spike = lean * CFrame.new(0, length / 2 + 0.1, 0)
		for half = 0, 1 do
			local face = spike * CFrame.Angles(0, half * math.pi, 0) * CFrame.new(0, 0, 0.06)
			local crystal = b.wedge(Vector3.new(0.14, length, 0.12), face, ice, GLASS)
			crystal.Transparency = 0.15
		end
	end
end

-- Plasma thrower: glass tank full of green plasma, three barrels, hoses and a wide muzzle.
local function plasma(b: Builder)
	local rust = Color3.fromRGB(110, 120, 80)
	grip(b, rust)
	b.block(Vector3.new(0.66, 0.6, 1.6), CFrame.new(0, AXIS, -0.2), b.body, PLATE)
	b.block(Vector3.new(0.72, 0.16, 1.7), CFrame.new(0, 0.42, -0.2), rust)
	b.wedge(Vector3.new(0.5, 0.5, 0.7), turned(0, 0.72, 0.92, 0, 180, 0), b.body)
	for _, side in { -1, 1 } do
		for i = 0, 3 do
			local slit = turned(side * 0.335, 0.72, 0.3 - i * 0.2, 25, 0, 0)
			b.block(Vector3.new(0.03, 0.32, 0.07), slit, b.glow, NEON)
		end
	end
	-- Tank lying on top.
	b.tube(0.5, 0.36, 0.72, DARK, METAL, 0, 0.62)
	b.tube(-0.75, -0.9, 0.72, DARK, METAL, 0, 0.62)
	b.tube(0.36, -0.75, 0.62, b.glow, GLASS, 0, 0.62).Transparency = 0.6
	b.tube(0.34, -0.73, 0.4, b.glow, NEON, 0, 0.58).Transparency = 0.15
	for i = 0, 4 do
		local bubble = CFrame.new(math.sin(i * 2.4) * 0.14, 1.36 + i % 2 * 0.14, 0.2 - i * 0.2)
		b.ball(0.12 + i % 3 * 0.03, bubble, b.glow:Lerp(WHITE, 0.6), NEON)
	end
	b.tube(-0.15, -0.23, 0.68, rust, METAL, 0, 0.62)
	-- Hoses from the tank into the barrels.
	for _, side in { -1, 1 } do
		local a = Vector3.new(side * 0.2, 1.32, -0.9)
		local c = Vector3.new(side * 0.42, 1.1, -1.2)
		local d = Vector3.new(side * 0.34, 0.8, -1.5)
		b.bar(a, c, 0.13, b.glow, NEON)
		b.bar(c, d, 0.13, b.glow, NEON)
	end
	b.tube(-1, -1.3, 0.78, DARK)
	for i = 0, 2 do
		local at = around(i * math.pi * 2 / 3, 0.2, 0)
		b.tube(-1.3, b.tip + 0.4, 0.26, STEEL, METAL, at.X, at.Y - AXIS)
	end
	b.tube(-1.75, -1.9, 0.8, rust)
	b.tube(-1.9, -1.96, 0.7, b.glow, NEON)
	-- Bell in three steps.
	b.tube(b.tip + 0.6, b.tip + 0.38, 0.72, b.body)
	b.tube(b.tip + 0.38, b.tip + 0.18, 0.86, rust)
	b.tube(b.tip + 0.18, b.tip, 1, DARK)
	b.tube(b.tip, b.tip - 0.03, 0.78, b.glow, NEON)
	-- Second handle below the barrels.
	b.block(Vector3.new(0.24, 0.6, 0.3), turned(0, 0.16, -1.4, -12, 0, 0), DARK)
end

-- Photon cannon: red armour with golden edges and an open light beam between two rails.
local function photon(b: Builder)
	grip(b, GOLD)
	b.block(Vector3.new(0.6, 0.7, 1.5), CFrame.new(0, AXIS, -0.1), b.body)
	b.wedge(Vector3.new(0.6, 0.35, 0.9), turned(0, 1.22, -0.35, 0, 0, 0), b.body)
	b.block(Vector3.new(0.64, 0.08, 1.54), CFrame.new(0, 0.98, -0.1), GOLD)
	b.block(Vector3.new(0.64, 0.08, 1.54), CFrame.new(0, 0.4, -0.1), GOLD)
	-- Reactor on both sides.
	for _, side in { -1, 1 } do
		local hub = turned(side * 0.32, AXIS, 0.1, 0, 0, 0)
		b.ball(0.5, hub, b.glow, NEON)
		for i = 0, 5 do
			local claw = hub
				* CFrame.Angles(i * math.pi / 3, 0, 0)
				* CFrame.new(side * 0.06, 0.29, 0)
			b.block(Vector3.new(0.14, 0.12, 0.2), claw, GOLD)
		end
	end
	-- Heavy stock with exhaust fins.
	b.block(Vector3.new(0.44, 0.5, 0.7), CFrame.new(0, 0.66, 0.95), DARK)
	for i = 0, 2 do
		local fin = turned(0, 1.02, 0.75 + i * 0.22, -35, 0, 0)
		b.block(Vector3.new(0.5, 0.42, 0.07), fin, if i == 1 then GOLD else b.body)
	end
	b.tube(1.3, 1.36, 0.34, b.glow, NEON)
	-- Beam between the rails, held by four gates.
	b.tube(-0.85, b.tip + 0.1, 0.24, b.glow, NEON)
	b.tube(-0.85, b.tip + 0.1, 0.12, WHITE, NEON)
	local length = -b.tip - 0.95
	local middle = b.tip + length / 2
	for _, side in { -1, 1 } do
		b.block(Vector3.new(0.34, 0.16, length), CFrame.new(0, AXIS + side * 0.36, middle), b.body)
		b.block(Vector3.new(0.1, 0.05, length), CFrame.new(0, AXIS + side * 0.46, middle), GOLD)
		-- Pointed ends like a beak.
		local beak = CFrame.new(0, AXIS + side * 0.36, b.tip - 0.15)
			* CFrame.Angles(0, 0, if side > 0 then 0 else math.pi)
		b.wedge(Vector3.new(0.34, 0.16, 0.32), beak, GOLD)
	end
	for i = 0, 3 do
		local z = -1.15 - i * (length - 0.5) / 3
		for _, side in { -1, 1 } do
			b.block(Vector3.new(0.1, 0.84, 0.14), CFrame.new(side * 0.24, AXIS, z), DARK)
			b.block(Vector3.new(0.04, 0.4, 0.08), CFrame.new(side * 0.3, AXIS, z), b.glow, NEON)
		end
	end
	b.block(Vector3.new(0.24, 0.55, 0.32), turned(0, 0.06, -1.6, -10, 0, 0), DARK)
end

-- Quantum breaker: claws hold a small black hole, everything in front of it floats.
local function quantum(b: Builder)
	local violet = Color3.fromRGB(120, 50, 230)
	local cyan = Color3.fromRGB(70, 225, 255)
	grip(b, violet)
	b.block(Vector3.new(0.52, 0.6, 1.3), CFrame.new(0, AXIS, 0), b.body)
	b.wedge(Vector3.new(0.4, 0.5, 1.1), turned(0, 1.22, 0.15, 0, 180, 0), BLACK)
	b.block(Vector3.new(0.42, 0.06, 1.14), turned(0, 1.24, 0.13, 24, 0, 0), b.glow, NEON)
	for _, side in { -1, 1 } do
		b.block(Vector3.new(0.04, 0.08, 1.1), CFrame.new(side * 0.27, 0.86, 0), cyan, NEON)
		b.block(Vector3.new(0.04, 0.08, 1.1), CFrame.new(side * 0.27, 0.56, 0), b.glow, NEON)
		-- Swept wings at the stock.
		b.wedge(
			Vector3.new(0.1, 0.36, 0.9),
			turned(side * 0.34, 0.86, 0.95, 0, 180, side * -28),
			violet
		)
	end
	b.block(Vector3.new(0.3, 0.44, 0.7), CFrame.new(0, 0.62, 0.95), BLACK)
	b.tube(-0.62, -0.85, 0.74, BLACK)
	b.tube(-0.85, -0.9, 0.6, b.glow, NEON)

	-- The black hole with its glowing disc.
	local hole = CFrame.new(0, AXIS, -1.45)
	b.ball(0.5, hole, BLACK, SMOOTH)
	b.ball(0.66, hole, b.glow, Enum.Material.ForceField)
	for index, ring in { { 0.5, 0.07 }, { 0.64, 0.05 } } do
		local tilt = hole * CFrame.Angles(math.rad(if index == 1 then 24 else -30), 0, math.rad(20))
		for i = 1, 14 do
			local segment = tilt
				* CFrame.Angles(0, i / 14 * math.pi * 2, 0)
				* CFrame.new(0, 0, -ring[1])
			local length = 2 * math.pi * ring[1] / 14 + 0.02
			b.block(
				Vector3.new(length, ring[2], ring[2]),
				segment,
				if index == 1 then b.glow else cyan,
				NEON
			)
		end
	end
	-- Four claws bend around it and end in points.
	for i = 0, 3 do
		local angle = math.pi / 4 + i * math.pi / 2
		local points = {
			around(angle, 0.3, -0.8).Position,
			around(angle, 0.82, -1.25).Position,
			around(angle, 0.78, -1.9).Position,
			around(angle, 0.36, -2.4).Position,
		}
		for step = 2, #points do
			b.bar(
				points[step - 1],
				points[step],
				0.17 - step * 0.015,
				if step == 3 then violet else BLACK
			)
		end
		b.ball(0.17, around(angle, 0.82, -1.25), GOLD)
		b.ball(0.15, around(angle, 0.34, -2.42), cyan, NEON)
	end
	-- Floating hexagons that get smaller towards the muzzle.
	b.tube(-1.75, b.tip + 0.05, 0.08, WHITE, NEON)
	for ring = 0, 3 do
		local z = -2.65 - ring * (-b.tip - 2.75) / 3
		local radius = 0.44 - ring * 0.07
		for i = 0, 5 do
			local side = around(i * math.pi / 3, radius, z)
			local size = Vector3.new(radius * 1.12, 0.09, 0.14)
			b.block(size, side, if ring % 2 == 0 then violet else BLACK)
			b.block(
				Vector3.new(radius, 0.03, 0.05),
				side * CFrame.new(0, 0.055, 0),
				if ring % 2 == 0 then cyan else b.glow,
				NEON
			)
		end
	end
	b.ball(0.2, CFrame.new(0, AXIS, b.tip), b.glow, NEON)
end

-- Pointed blade growing out of `base` along its Y axis.
local function spike(
	b: Builder,
	base: CFrame,
	thick: number,
	length: number,
	depth: number,
	color: Color3,
	material: Enum.Material?
)
	for half = 0, 1 do
		local at = base
			* CFrame.Angles(0, half * math.pi, 0)
			* CFrame.new(0, length / 2, -depth / 4)
		b.wedge(Vector3.new(thick, length, depth / 2), at, color, material)
	end
end

-- Closed ring of blocks in the XY plane of `at`; `height` is its width, seen from the front.
local function hoop(
	b: Builder,
	at: CFrame,
	radius: number,
	height: number,
	depth: number,
	pieces: number,
	color: Color3,
	material: Enum.Material?
)
	local side = 2 * (radius + height / 2) * math.tan(math.pi / pieces)
	for i = 1, pieces do
		local piece = at * CFrame.Angles(0, 0, i / pieces * math.pi * 2) * CFrame.new(0, radius, 0)
		b.block(Vector3.new(side, height, depth), piece, color, material)
	end
end

-- Sound breaker: a trumpet of ever wider bells, equalizer bars and a floating sound wave.
local function sonic(b: Builder)
	local pink = Color3.fromRGB(255, 80, 170)
	grip(b, pink)
	b.block(Vector3.new(0.56, 0.64, 1.5), CFrame.new(0, AXIS, -0.1), b.body)
	b.block(Vector3.new(0.3, 0.14, 1.3), CFrame.new(0, 1.08, -0.1), DARK)
	b.block(Vector3.new(0.36, 0.44, 0.6), CFrame.new(0, 0.62, 0.9), DARK)
	b.tube(1.2, 1.28, 0.6, pink)
	for _, side in { -1, 1 } do
		for i = 0, 4 do
			local height = 0.2 + math.abs(math.sin(i * 1.9 + 0.6)) * 0.36
			local at = CFrame.new(side * 0.29, AXIS, 0.4 - i * 0.22)
			b.block(Vector3.new(0.05, height, 0.13), at, b.glow, NEON)
		end
	end
	b.tube(-0.8, b.tip + 0.9, 0.3, STEEL)
	for i = 0, 5 do
		local z = -0.95 - i * 0.4
		local width = 0.44 + i * i * 0.032
		b.tube(z, z - 0.26, width, b.body)
		b.tube(z - 0.26, z - 0.32, width + 0.08, if i % 2 == 0 then b.glow else pink, NEON)
	end
	b.tube(-3.35, -3.5, 1.5, DARK)
	b.tube(-3.5, -3.53, 1.3, b.glow, NEON)
	b.ball(0.5, CFrame.new(0, AXIS, -3.5), pink, NEON)
	hoop(b, CFrame.new(0, AXIS, b.tip + 0.2), 0.52, 0.07, 0.07, 8, b.glow, NEON)
end

-- Crystal lance: one huge crystal as the barrel, smaller ones break out around its foot.
local function crystal(b: Builder)
	local pale = b.glow:Lerp(WHITE, 0.45)
	local deep = Color3.fromRGB(130, 50, 190)
	grip(b, GOLD)
	b.block(Vector3.new(0.5, 0.6, 1.5), CFrame.new(0, AXIS, -0.1), b.body)
	b.block(Vector3.new(0.54, 0.1, 1.4), CFrame.new(0, AXIS, -0.1), b.glow, NEON)
	b.tube(-0.85, -1.05, 0.95, GOLD)
	b.tube(-1.05, -1.15, 0.8, b.glow, NEON)
	-- The lance: two crossed blades.
	local foot = turned(0, AXIS, -1.1, -90, 0, 0)
	local length = -b.tip - 1.1
	spike(b, foot, 0.2, length, 0.64, pale, GLASS)
	spike(b, foot * CFrame.Angles(0, math.pi / 2, 0), 0.2, length, 0.64, b.glow, NEON)
	for i = 0, 5 do
		local shard = around(i * math.pi / 3, 0.28, -1.05) * CFrame.Angles(math.rad(-52), 0, 0)
		local long = 1.05 + i % 2 * 0.4
		spike(b, shard, 0.14, long, 0.3, if i % 2 == 0 then deep else pale, GLASS)
	end
	-- Splinters floating around the point.
	for i = 0, 3 do
		local shard = around(math.pi / 4 + i * math.pi / 2, 0.42, -2.5 - i * 0.22)
			* CFrame.Angles(math.rad(-75), 0, 0)
		spike(b, shard, 0.09, 0.55, 0.18, b.glow, NEON)
	end
	-- Crest on the stock.
	for i = 0, 2 do
		local crest = turned(0, 0.92, 0.1 + i * 0.28, 25 + i * 18, 0, 0)
		spike(b, crest, 0.16, 0.95 - i * 0.12, 0.3, if i == 1 then pale else deep, GLASS)
	end
end

-- Twin thunder: two coil barrels with arcs jumping between them.
local function twin(b: Builder)
	local blue = Color3.fromRGB(70, 170, 255)
	grip(b, GOLD)
	b.block(Vector3.new(1.1, 0.56, 1.3), CFrame.new(0, AXIS, -0.1), b.body)
	b.block(Vector3.new(1.16, 0.1, 1.34), CFrame.new(0, 0.5, -0.1), GOLD)
	b.wedge(Vector3.new(0.4, 0.4, 1.1), turned(0, 1.16, -0.2, 0, 0, 0), GOLD)
	b.wedge(Vector3.new(0.8, 0.5, 0.9), turned(0, 0.7, 0.98, 0, 180, 0), b.body)
	for _, side in { -1, 1 } do
		local x = side * 0.42
		b.tube(-0.7, b.tip + 0.2, 0.26, STEEL, METAL, x)
		for i = 0, 3 do
			local z = -0.95 - i * 0.62
			b.tube(z, z - 0.34, 0.5 - i * 0.03, if i % 2 == 0 then b.body else BRASS, METAL, x)
			b.tube(z - 0.34, z - 0.42, 0.58 - i * 0.03, b.glow, NEON, x)
		end
		b.tube(b.tip + 0.42, b.tip + 0.1, 0.52, GOLD, METAL, x)
		b.ball(0.36, CFrame.new(x, AXIS, b.tip + 0.1), blue, NEON)
		-- Capacitor on the receiver.
		b.tube(0.4, -0.5, 0.3, blue, NEON, side * 0.38, 0.38)
		b.tube(0.5, 0.36, 0.36, DARK, METAL, side * 0.38, 0.38)
	end
	for i = 0, 2 do
		local z = -1.45 - i * 1.15
		local kink = Vector3.new(0.05, AXIS + 0.18, z - 0.12)
		b.bar(Vector3.new(-0.32, AXIS, z), kink, 0.06, WHITE, NEON)
		b.bar(kink, Vector3.new(0.32, AXIS, z), 0.06, b.glow, NEON)
	end
end

-- Phoenix wing: burning feathers on both sides, a tail and a golden beak.
local function phoenix(b: Builder)
	local ember = Color3.fromRGB(255, 205, 60)
	grip(b, GOLD)
	b.block(Vector3.new(0.46, 0.6, 1.5), CFrame.new(0, AXIS, -0.1), b.body)
	for _, side in { -1, 1 } do
		for i = 0, 4 do
			local feather = CFrame.new(side * 0.2, 0.86, -0.75 + i * 0.2)
				* CFrame.Angles(math.rad(5 + i * 17), 0, 0)
				* CFrame.Angles(0, 0, math.rad(side * (-74 + i * 9)))
			local color = if i % 2 == 0 then b.glow else ember
			spike(b, feather, 0.06, 1.45 - i * 0.12, 0.52, color, NEON)
		end
		b.ball(0.16, CFrame.new(side * 0.22, AXIS + 0.12, b.tip + 0.95), ember, NEON)
	end
	for i = -1, 1 do
		local tail = turned(i * 0.12, 0.72, 0.6, 78, 0, i * -20)
		spike(b, tail, 0.07, 1.0, 0.24, if i == 0 then ember else b.glow, NEON)
	end
	-- Neck with fire inside, then the head.
	b.tube(-0.8, b.tip + 1.1, 0.26, ember, NEON)
	b.tube(-0.85, -1.05, 0.62, GOLD)
	b.tube(-1.05, -2, 0.44, b.body)
	b.block(Vector3.new(0.42, 0.44, 0.7), CFrame.new(0, AXIS + 0.04, b.tip + 1), b.body)
	b.wedge(Vector3.new(0.34, 0.26, 0.8), CFrame.new(0, AXIS + 0.13, b.tip + 0.3), GOLD)
	b.wedge(Vector3.new(0.3, 0.16, 0.6), turned(0, AXIS - 0.14, b.tip + 0.4, 0, 0, 180), GOLD)
	b.ball(0.2, CFrame.new(0, AXIS - 0.02, b.tip + 0.1), b.glow, NEON)
	spike(b, turned(0, AXIS + 0.2, b.tip + 1.1, 50, 0, 0), 0.08, 0.7, 0.24, b.glow, NEON)
end

-- Gravity thrower: the barrel floats in pieces and a ringed planet hangs in front of it.
local function gravity(b: Builder)
	local silver = Color3.fromRGB(205, 215, 235)
	local sand = Color3.fromRGB(255, 190, 120)
	grip(b, silver)
	b.block(Vector3.new(0.6, 0.64, 1.4), CFrame.new(0, AXIS, -0.05), b.body)
	b.block(Vector3.new(0.64, 0.08, 1.2), CFrame.new(0, 0.86, -0.05), b.glow, NEON)
	b.wedge(Vector3.new(0.44, 0.3, 1), turned(0, 1.16, 0.05, 0, 180, 0), silver)
	b.block(Vector3.new(0.36, 0.4, 0.6), CFrame.new(0, 0.64, 0.92), silver)
	b.tube(-0.75, b.tip + 0.8, 0.12, b.glow, NEON)
	for i = 0, 4 do
		local size = 0.66 - i * 0.07
		local cube = turned(0, AXIS, -1.02 - i * 0.42, 0, 0, 45 + i * 18)
		b.block(Vector3.new(size, size, 0.24), cube, if i % 2 == 0 then silver else b.body)
	end
	-- Two arms reach around the planet.
	local centre = b.tip + 0.45
	for _, side in { -1, 1 } do
		local root = Vector3.new(0, AXIS + side * 0.3, -0.7)
		local bend = Vector3.new(0, AXIS + side * 0.72, centre + 0.9)
		local claw = Vector3.new(0, AXIS + side * 0.6, centre - 0.15)
		b.bar(root, bend, 0.14, b.body)
		b.bar(bend, claw, 0.11, silver)
		b.ball(0.2, CFrame.new(claw), b.glow, NEON)
	end
	local planet = CFrame.new(0, AXIS, centre)
	b.ball(0.76, planet, sand, SMOOTH)
	b.ball(0.86, planet, b.glow, Enum.Material.ForceField)
	hoop(
		b,
		planet * CFrame.Angles(math.rad(72), math.rad(18), 0),
		0.66,
		0.2,
		0.04,
		12,
		b.glow,
		NEON
	)
	for i = 0, 2 do
		local moon = around(i * 2.1 + 0.8, 0.62, -1.3 - i * 0.55)
		b.ball(0.24 - i * 0.04, moon, if i == 1 then sand else silver, SMOOTH)
	end
end

-- Dragon's maw: scaly neck, horns, teeth and fire behind the tongue.
local function dragon(b: Builder)
	local bone = Color3.fromRGB(240, 228, 195)
	local belly = Color3.fromRGB(200, 165, 70)
	local head = b.tip + 0.75
	grip(b, belly)
	b.block(Vector3.new(0.54, 0.62, 1.5), CFrame.new(0, AXIS, -0.1), b.body)
	b.block(Vector3.new(0.4, 0.12, 1.4), CFrame.new(0, 0.36, -0.1), belly)
	-- Tail as a stock.
	local bend = Vector3.new(0, 0.45, 1.2)
	b.bar(Vector3.new(0, 0.7, 0.6), bend, 0.32, b.body)
	b.bar(bend, Vector3.new(0, 0.85, 1.6), 0.2, b.body)
	-- Neck.
	for i = 0, 4 do
		local z = -0.85 - i * 0.42
		b.tube(z, z - 0.38, 0.6 - i % 2 * 0.1, if i % 2 == 0 then b.body else belly)
	end
	for i = 0, 4 do
		local fin = turned(0, 1.12, 0.35 - i * 0.55, 0, 180, 0)
		b.wedge(Vector3.new(0.09, 0.42, 0.42), fin, b.glow, NEON)
	end
	-- Head: skull, snout and an open lower jaw.
	b.block(Vector3.new(0.76, 0.5, 0.75), CFrame.new(0, AXIS + 0.2, head + 0.3), b.body)
	b.wedge(Vector3.new(0.6, 0.38, 0.95), CFrame.new(0, AXIS + 0.24, head - 0.5), b.body)
	b.block(Vector3.new(0.58, 0.1, 0.95), CFrame.new(0, AXIS + 0.05, head - 0.5), b.body)
	b.block(Vector3.new(0.54, 0.14, 1.1), turned(0, AXIS - 0.42, head - 0.32, -18, 0, 0), belly)
	b.ball(0.42, CFrame.new(0, AXIS - 0.14, head - 0.1), b.glow, NEON)
	b.ball(0.24, CFrame.new(0, AXIS - 0.18, head - 0.5), WHITE, NEON)
	for _, side in { -1, 1 } do
		b.block(
			Vector3.new(0.06, 0.13, 0.26),
			turned(side * 0.38, 1.08, head + 0.12, -18, 0, 0),
			b.glow,
			NEON
		)
		for i = 0, 2 do
			local tooth = turned(side * 0.24, AXIS - 0.08, head - 0.35 - i * 0.26, 0, 0, 180)
			b.wedge(Vector3.new(0.08, 0.24, 0.12), tooth, bone, SMOOTH)
		end
		-- Horns swing back and up.
		local knee = Vector3.new(side * 0.5, 1.35, head + 0.9)
		b.bar(Vector3.new(side * 0.26, 1.08, head + 0.45), knee, 0.18, bone, SMOOTH)
		b.bar(knee, Vector3.new(side * 0.52, 1.75, head + 1.25), 0.11, bone, SMOOTH)
		-- Cheek fins.
		b.wedge(
			Vector3.new(0.07, 0.5, 0.6),
			turned(side * 0.5, 0.85, head + 0.85, 0, 180, side * -35),
			b.glow,
			NEON
		)
	end
end

-- Sun forge: a small star burns in a golden cage and sends out rays.
local function sun(b: Builder)
	local fire = Color3.fromRGB(255, 120, 30)
	grip(b, GOLD)
	b.block(Vector3.new(0.54, 0.62, 1.2), CFrame.new(0, AXIS, 0.05), b.body)
	b.wedge(Vector3.new(0.4, 0.5, 0.8), turned(0, 0.66, 1.02, 0, 180, 0), GOLD)
	b.tube(-0.45, -0.8, 0.8, GOLD)
	b.tube(-0.8, -1.2, 0.4, fire, NEON)
	local star = CFrame.new(0, AXIS, -1.4)
	b.ball(0.9, star, b.glow, NEON)
	b.ball(1.1, star, fire, Enum.Material.ForceField)
	hoop(b, star, 0.72, 0.13, 0.24, 10, GOLD)
	for i = 0, 7 do
		local ray = around(i * math.pi / 4, 0.76, -1.4)
		local long = if i % 2 == 0 then 0.62 else 0.38
		spike(b, ray, 0.1, long, 0.26, if i % 2 == 0 then b.glow else fire, NEON)
	end
	-- Three rails carry the light to the front.
	b.tube(-1.8, b.tip + 0.05, 0.2, b.glow, NEON)
	for i = 0, 2 do
		local angle = i * math.pi * 2 / 3
		local from = around(angle, 0.5, -1.7).Position
		b.bar(from, around(angle, 0.24, b.tip + 0.3).Position, 0.13, GOLD)
	end
	b.tube(b.tip + 0.5, b.tip + 0.25, 0.72, GOLD)
	b.tube(b.tip + 0.25, b.tip + 0.2, 0.6, fire, NEON)
	b.ball(0.34, CFrame.new(0, AXIS, b.tip + 0.05), WHITE, NEON)
end

-- Black hole thrower: the hole at the muzzle bends the barrel and swallows its pieces.
local function hole(b: Builder)
	local hot = Color3.fromRGB(255, 170, 70)
	local ash = Color3.fromRGB(62, 58, 78)
	grip(b, b.glow)
	b.block(Vector3.new(0.6, 0.7, 1.5), CFrame.new(0, AXIS, -0.05), b.body)
	b.wedge(Vector3.new(0.5, 0.4, 1.3), turned(0, 1.24, 0, 0, 180, 0), ash)
	b.block(Vector3.new(0.64, 0.07, 1.3), CFrame.new(0, 0.82, -0.05), b.glow, NEON)
	b.block(Vector3.new(0.4, 0.5, 0.6), CFrame.new(0, 0.62, 0.95), ash)
	b.tube(-0.8, -1.05, 0.86, ash)
	b.tube(-1.05, -1.1, 0.7, hot, NEON)
	local z = b.tip + 0.6
	local centre = CFrame.new(0, AXIS, z)
	b.ball(0.9, centre, BLACK, SMOOTH)
	-- Glowing disc and the light bent over the top.
	local disc = centre * CFrame.Angles(math.rad(78), math.rad(-16), 0)
	hoop(b, disc, 0.66, 0.24, 0.04, 12, hot, NEON)
	hoop(b, centre * CFrame.Angles(0, math.rad(70), 0), 0.54, 0.09, 0.09, 8, b.glow, NEON)
	-- Three ribs instead of a barrel.
	for i = 0, 2 do
		local angle = math.pi / 3 + i * math.pi * 2 / 3
		local bend = around(angle, 0.66, -2.1).Position
		b.bar(around(angle, 0.32, -1).Position, bend, 0.2, b.body)
		b.bar(bend, around(angle, 0.62, z + 0.5).Position, 0.13, ash)
	end
	b.tube(-1.1, z + 0.4, 0.1, b.glow, NEON)
	for i = 0, 3 do
		local at = around(i * 1.7, 0.4 - i * 0.05, -1.5 - i * 0.42)
			* CFrame.Angles(i * 0.9, i * 1.3, 0)
		b.block(Vector3.one * (0.24 - i * 0.035), at, if i % 2 == 0 then ash else hot)
	end
end

-- Galaxy storm: a spiral galaxy turns around the barrel, a smaller one follows it.
local function galaxy(b: Builder)
	local rose = Color3.fromRGB(255, 120, 220)
	local cyan = Color3.fromRGB(90, 225, 255)
	grip(b, rose)
	b.block(Vector3.new(0.52, 0.64, 1.4), CFrame.new(0, AXIS, 0.05), b.body)
	b.wedge(Vector3.new(0.52, 0.34, 1.2), CFrame.new(0, 1.18, 0.05), b.body)
	b.block(Vector3.new(0.56, 0.07, 1.3), CFrame.new(0, 0.94, 0.05), cyan, NEON)
	b.wedge(Vector3.new(0.4, 0.55, 0.9), turned(0, 0.64, 1.15, 0, 180, 0), rose)
	b.tube(-0.65, b.tip + 0.5, 0.42, b.glow, GLASS).Transparency = 0.6
	b.tube(-0.65, b.tip + 0.3, 0.16, WHITE, NEON)
	-- Big spiral with three arms.
	b.ball(0.74, CFrame.new(0, AXIS, -1.3), b.glow, NEON)
	for arm = 0, 2 do
		for i = 0, 4 do
			local angle = arm * math.pi * 2 / 3 + i * 0.42
			local at = around(angle, 0.46 + i * 0.19, -1.3 + i * 0.05)
			b.ball(0.34 - i * 0.045, at, cyan:Lerp(rose, i / 4), NEON)
		end
	end
	-- Small one with two arms.
	b.tube(-3, -3.12, 0.6, b.body)
	for arm = 0, 1 do
		for i = 0, 2 do
			local at = around(arm * math.pi - i * 0.55, 0.36 + i * 0.13, -3.06 + i * 0.03)
			b.ball(0.24 - i * 0.035, at, rose:Lerp(cyan, i / 2), NEON)
		end
	end
	-- Star at the muzzle, one long point forward.
	local star = CFrame.new(0, AXIS, b.tip + 0.5)
	for i = 0, 3 do
		local point = star * CFrame.Angles(0, 0, i * math.pi / 2) * CFrame.new(0, 0.33, 0)
		b.wedge(Vector3.new(0.12, 0.66, 0.2), point, WHITE, NEON)
	end
	spike(b, star * CFrame.Angles(math.rad(-90), 0, 0), 0.14, 0.6, 0.24, b.glow, NEON)
end

-- Big bang: the beginning of everything in a white and golden shell, with wings and a halo.
local function bang(b: Builder)
	grip(b, GOLD)
	b.block(Vector3.new(0.5, 0.66, 1.6), CFrame.new(0, AXIS, 0), b.body)
	b.block(Vector3.new(0.54, 0.12, 1.64), CFrame.new(0, AXIS, 0), GOLD)
	-- Six wings of light.
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			local wing = CFrame.new(side * 0.2, 0.8 + i * 0.08, -0.2 + i * 0.25)
				* CFrame.Angles(math.rad(35 + i * 8), 0, 0)
				* CFrame.Angles(0, 0, math.rad(side * (-80 + i * 26)))
			spike(b, wing, 0.07, 1.6 - i * 0.1, 0.56, if i == 1 then GOLD else WHITE, NEON)
		end
	end
	hoop(b, turned(0, 1.35, 0.75, -20, 0, 0), 0.5, 0.09, 0.09, 8, GOLD, NEON)
	-- The explosion, held still, with all colours around it.
	local core = CFrame.new(0, AXIS, -1.7)
	b.ball(0.95, core, WHITE, NEON)
	b.tube(-0.75, -1.4, 0.5, GOLD)
	for i = 0, 5 do
		local color = Color3.fromHSV(i / 6, 0.85, 1)
		local at = around(i * math.pi / 3, 0.82, -1.7)
		b.ball(0.32, at, color, NEON)
		-- Every colour runs along the barrel into the muzzle.
		b.bar(at.Position, around(i * math.pi / 3, 0.24, b.tip + 0.55).Position, 0.08, color, NEON)
	end
	b.tube(b.tip + 0.6, b.tip + 0.3, 0.8, GOLD)
	b.ball(0.46, CFrame.new(0, AXIS, b.tip + 0.15), b.glow, NEON)
end

GunSkins.BUILD = {
	spark = spark,
	volt = volt,
	frost = frost,
	plasma = plasma,
	photon = photon,
	quantum = quantum,
	sonic = sonic,
	crystal = crystal,
	twin = twin,
	phoenix = phoenix,
	gravity = gravity,
	dragon = dragon,
	sun = sun,
	hole = hole,
	galaxy = galaxy,
	bang = bang,
} :: { [string]: (Builder) -> () }

return GunSkins
