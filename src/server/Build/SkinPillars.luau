--!strict
-- Things that stand beside a treadmill or at the corners of a fusion machine. Every function gets
-- a brush at the foot, looking outwards along -Z, and the height; it returns the tip, where
-- lightning may start. At most twelve parts, and nothing sticks out farther than two studs.

local Kit = require(script.Parent.Kit)
local Workshop = require(script.Parent.Workshop)

type Brush = Workshop.Brush

local W = Workshop
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local SLATE = Enum.Material.Slate
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.fromRGB(16, 15, 24)
local BONE = Workshop.BONE

local function v(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end
local function c(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end
local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- Round foot with a light ring.
local function foot(b: Brush, radius: number)
	W.drum(b, radius, 0.9, c(0, 0.45, 0), b.theme.second)
	W.drum(b, radius + 0.06, 0.22, c(0, 0.65, 0), b.theme.accent, NEON)
end

local Pillars = {}

-- Rack with a barbell.
function Pillars.weights(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2.4, 0.6, 1.6), c(0, 0.3, 0))
	W.box(b, v(0.5, h * 0.75, 0.5), c(0, h * 0.375, 0))
	local bar = c(0, h * 0.75, -0.3) * turn(0, 0, 90)
	W.drum(b, 0.16, 3.4, bar, Color3.fromRGB(200, 205, 215))
	for _, side in { -1, 1 } do
		W.drum(b, h * 0.2, 0.4, bar * c(0, side * 1.05, 0), t.second)
		W.drum(b, h * 0.14, 0.4, bar * c(0, side * 1.4, 0), t.color, NEON)
	end
	return v(0, h * 0.75, 0)
end

-- Glass battery with glowing charge.
function Pillars.cell(b: Brush, h: number): Vector3
	foot(b, 1.4)
	W.tube(b, 0.95, h - 2, c(0, h / 2, 0))
	for i = 1, 2 do
		W.drum(b, 1.05, 0.3, c(0, 0.9 + (h - 2) * i / 3, 0), b.theme.second)
	end
	W.drum(b, 1.25, 0.8, c(0, h - 0.6, 0))
	W.drum(b, 0.5, 0.5, c(0, h - 0.1, 0), b.theme.accent, NEON)
	return v(0, h, 0)
end

-- Wind turbine that looks to the side.
function Pillars.fan(b: Brush, h: number): Vector3
	local t = b.theme
	local radius = math.min(h * 0.28, 1.95)
	local y = h - radius
	W.box(b, v(0.8, y, 0.8), c(0, y / 2, 0.5))
	local face = c(0, y, -0.2) * turn(90, 0, 0)
	W.drum(b, radius, 0.5, face, t.second)
	W.drum(b, radius + 0.06, 0.16, face, t.color, NEON)
	W.drum(b, radius * 0.85, 0.6, face, BLACK)
	W.spin(b, c(0, y, -0.6) * turn(-90, 0, 0), 9, function(inner)
		for i = 0, 2 do
			local blade = turn(0, i * 60, 0) * turn(12, 0, 0)
			W.glow(inner, v(radius * 1.5, 0.12, 0.45), blade)
		end
		W.ball(inner, 0.6, Vector3.zero, t.accent)
	end)
	return v(0, h, 0)
end

-- Tower of loudspeakers.
function Pillars.speaker(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2.2, h, 1.7), c(0, h / 2, 0))
	for i = 1, 3 do
		local y = h * (i - 0.5) / 3
		local face = c(0, y, -0.9) * turn(90, 0, 0)
		local radius = math.min(h / 7, 0.95)
		W.drum(b, radius, 0.25, face, if i == 2 then t.accent else t.color, NEON)
		W.drum(b, radius * 0.6, 0.4, face, BLACK)
	end
	W.glow(b, v(2.3, 0.2, 1.8), c(0, h + 0.05, 0), t.accent)
	return v(0, h, 0)
end

-- Jungle tree in square blocks with glowing fruit.
function Pillars.tree(b: Brush, h: number): Vector3
	local wood, leaf = Color3.fromRGB(110, 70, 40), Color3.fromRGB(50, 165, 60)
	local grass = Enum.Material.Grass
	W.box(b, v(0.9, h * 0.5, 0.9), c(0, h * 0.25, 0), wood, Enum.Material.Wood)
	W.box(b, v(0.8, h * 0.4, 0.8), c(0, h * 0.6, 0.2) * turn(-8, 0, 0), wood, Enum.Material.Wood)
	W.box(b, v(3.2, 0.9, 2.8), c(0, h * 0.68, 0.2), leaf, grass)
	W.box(b, v(2.4, 0.9, 2.2), c(0.1, h * 0.68 + 0.8, 0.3), leaf:Lerp(WHITE, 0.15), grass)
	W.box(b, v(1.4, 0.8, 1.3), c(0, h * 0.68 + 1.6, 0.3), leaf, grass)
	for i, x in { -1.2, 0.2, 1.2 } do
		local tint = if i == 2 then b.theme.accent else b.theme.color
		W.ball(b, 0.7, v(x, h * 0.68 - 0.7, -0.9 + i * 0.2), tint)
	end
	return v(0, h * 0.68 + 1.8, 0.3)
end

-- Big crystal with two small ones at its foot.
function Pillars.crystal(b: Brush, h: number): Vector3
	local t = b.theme
	W.drum(b, 1.6, 0.6, c(0, 0.3, 0), t.second)
	W.crystal(b, 1.5, h - 0.4, c(0, 0.4, 0) * turn(0, 45, 0))
	W.crystal(b, 0.9, h * 0.5, c(0.9, 0.3, -0.3) * turn(-8, 0, -18), t.accent)
	W.crystal(b, 0.8, h * 0.36, c(-0.9, 0.3, 0.2) * turn(0, 0, 22))
	return v(0, h, 0)
end

-- Riveted chimney that smokes, with a turning cog.
function Pillars.chimney(b: Brush, h: number): Vector3
	local t = b.theme
	foot(b, 1.5)
	W.drum(b, 0.95, h - 1, c(0, h / 2, 0))
	for i = 1, 2 do
		W.drum(b, 1.08, 0.35, c(0, h * i / 3 + 0.4, 0), t.second)
	end
	W.drum(b, 1.3, 0.7, c(0, h - 0.35, 0), t.second)
	W.drum(b, 0.8, 0.75, c(0, h - 0.33, 0), t.color, NEON)
	W.spin(b, c(0, h * 0.45, -1.1) * turn(-90, 0, 0), 1.5, function(inner)
		W.drum(inner, 0.7, 0.25, CFrame.identity, t.accent)
		for i = 0, 2 do
			W.box(inner, v(2, 0.25, 0.4), turn(0, i * 60, 0), t.accent)
		end
	end)
	W.particles(b, v(0, h, 0), Kit.SMOKE, 5, 1.6, 4, Color3.fromRGB(210, 205, 200))
	return v(0, h, 0)
end

-- Round flask full of bubbling liquid.
function Pillars.vat(b: Brush, h: number): Vector3
	local t = b.theme
	foot(b, 1.5)
	local size = math.min(h * 0.45, 3.2)
	local y = 0.9 + size * 0.48
	W.ball(b, size, v(0, y, 0), t.color:Lerp(WHITE, 0.3), GLASS).Transparency = 0.55
	W.ball(b, size * 0.78, v(0, y - size * 0.06, 0))
	local neck = h - y - size * 0.4
	W.tube(b, 0.5, neck, c(0, h - neck / 2, 0), t.accent)
	W.drum(b, 0.75, 0.35, c(0, h, 0), t.second)
	W.bar(b, v(0, h - 0.4, 0), v(0, 1, 1.4), 0.3, t.second)
	W.particles(b, v(0, h, 0), Kit.SPARKLE, 8, 0.5, 4)
	return v(0, h, 0)
end

-- Tesla coil.
function Pillars.coil(b: Brush, h: number): Vector3
	local t = b.theme
	foot(b, 1.4)
	W.drum(b, 0.6, h - 1.2, c(0, h / 2, 0), t.second)
	for i = 1, 5 do
		local radius = 1.25 - i * 0.1
		W.drum(b, radius, 0.4, c(0, 0.9 + (h - 2.6) * i / 5, 0), t.color, NEON)
	end
	W.drum(b, 1.35, 0.4, c(0, h - 0.9, 0))
	W.ball(b, 1.5, v(0, h, 0), t.accent)
	return v(0, h, 0)
end

-- Projector with a hologram above its cone of light.
function Pillars.projector(b: Brush, h: number): Vector3
	local t = b.theme
	foot(b, 1.5)
	W.drum(b, 0.7, 0.5, c(0, 1.1, 0), t.color, NEON)
	for i = 1, 3 do
		local radius = 0.5 + i * 0.35
		local y = 1.3 + (h - 3) * (i - 0.5) / 3
		W.drum(b, radius, (h - 3) / 3, c(0, y, 0), t.color, GLASS).Transparency = 0.72
	end
	W.spin(b, c(0, h - 0.9, 0), 1.6, function(inner)
		for i = 0, 1 do
			local place = turn(35 + i * 45, i * 45, 45)
			local cube = W.glow(inner, v(1.3, 1.3, 1.3), place, if i == 0 then t.accent else nil)
			cube.Transparency = 0.35
		end
	end)
	return v(0, h - 0.9, 0)
end

-- Stack of rocks with glowing cracks and fire on top.
function Pillars.rock(b: Brush, h: number): Vector3
	local t = b.theme
	local widths = { 2.7, 2.1, 1.4 }
	for i, width in widths do
		local y = h * (i - 0.5) / 3
		local place = c(0, y, (i - 1) * 0.2) * turn(i * 5 - 9, i * 27, 6 - i * 4)
		W.box(b, v(width, h / 3 + 0.3, width), place, if i == 2 then t.second else nil, SLATE)
		W.glow(b, v(width + 0.12, 0.28, width + 0.12), place * turn(14, 0, i * 9 - 14))
	end
	W.glow(b, v(1, 0.5, 1), c(0, h, 0.4) * turn(0, 20, 0), t.accent)
	W.particles(b, v(0, h, 0.4), Kit.FIRE, 16, 1.7, 6)
	return v(0, h, 0.4)
end

-- Fang that bends towards the middle.
function Pillars.fang(b: Brush, h: number): Vector3
	local t = b.theme
	W.drum(b, 1.5, 1.3, c(0, 0.65, 0))
	W.drum(b, 1.56, 0.25, c(0, 1.1, 0), t.color, NEON)
	local points = { v(0, 1, -0.3), v(0, h * 0.45, -0.9), v(0, h * 0.8, -0.3), v(0, h, 1) }
	local thick = { 1.6, 1.15, 0.6 }
	for i, width in thick do
		W.bar(b, points[i], points[i + 1], width, BONE, Enum.Material.SmoothPlastic)
	end
	W.bar(b, points[1] - v(0, 0, 0.7), points[2] - v(0, 0, 0.55), 0.3, t.accent, NEON)
	return points[4]
end

-- Laser tower: a bright ray between two clamps.
function Pillars.laser(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2.2, 1.4, 2.2), c(0, 0.7, 0))
	W.glow(b, v(2.3, 0.2, 2.3), c(0, 1.1, 0), t.accent)
	W.box(b, v(1.8, 1.2, 1.8), c(0, h - 0.6, 0))
	W.glow(b, v(1.9, 0.2, 1.9), c(0, h - 0.9, 0), t.accent)
	W.drum(b, 0.32, h - 2.4, c(0, h / 2, 0), t.color, NEON)
	W.drum(b, 0.65, h - 2.4, c(0, h / 2, 0), t.color, GLASS).Transparency = 0.7
	W.box(b, v(0.5, h - 1, 0.4), c(0, h / 2, 1), t.second)
	return v(0, h, 0)
end

-- Giant sword stuck in a stone.
function Pillars.sword(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2.2, 1.1, 2), c(0, 0.55, 0) * turn(0, 14, 0), t.second, SLATE)
	local blade = h * 0.62
	W.box(b, v(1.3, blade, 0.3), c(0, 0.8 + blade / 2, 0), Color3.fromRGB(205, 215, 230))
	W.glow(b, v(0.35, blade, 0.42), c(0, 0.8 + blade / 2, 0))
	for _, side in { -1, 1 } do
		W.glow(b, v(0.12, blade, 0.34), c(side * 0.68, 0.8 + blade / 2, 0), t.accent)
	end
	W.box(b, v(2.8, 0.5, 0.7), c(0, 1 + blade, 0))
	W.box(b, v(0.5, h - blade - 1.6, 0.5), c(0, (h + blade + 0.4) / 2, 0), t.second)
	W.ball(b, 0.9, v(0, h - 0.1, 0), t.accent)
	return v(0, h, 0)
end

-- Crooked lamp post with a ghost light.
function Pillars.lantern(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(1.6, 0.8, 1.6), c(0, 0.4, 0), t.second, SLATE)
	W.bar(b, v(0, 0.6, 0), v(0, h, 0.4), 0.45)
	W.bar(b, v(0, h, 0.6), v(0, h, -1.5), 0.4)
	W.bar(b, v(0, h - 1.4, 0.3), v(0, h, -0.9), 0.25)
	local place = c(0, h - 1.8, -1.3)
	W.box(b, v(1.5, 0.3, 1.5), place * c(0, 1, 0), t.second)
	W.box(b, v(1.2, 1.7, 1.2), place, t.color:Lerp(WHITE, 0.3), GLASS).Transparency = 0.5
	W.glow(b, v(0.7, 1.2, 0.7), place)
	W.box(b, v(1.5, 0.3, 1.5), place * c(0, -1, 0), t.second)
	W.particles(b, place.Position, Kit.FIRE, 8, 1, 3)
	return place.Position
end

-- Tentacle with glowing suckers.
function Pillars.tentacle(b: Brush, h: number): Vector3
	local t = b.theme
	W.drum(b, 1.6, 0.7, c(0, 0.35, 0), t.second)
	local last = v(0, 0.4, 0)
	for i = 1, 5 do
		local share = i / 5
		local point = v(math.sin(share * 4.5) * 0.9, h * share, math.sin(share * 5.4) * 1.1)
		W.bar(b, last, point, 1.5 - i * 0.2, nil, Enum.Material.SmoothPlastic)
		W.ball(b, 1 - i * 0.12, last:Lerp(point, 0.5) - v(0, 0, 0.75 - i * 0.09))
		last = point
	end
	return last
end

-- Rocket booster burning on its stand.
function Pillars.engine(b: Brush, h: number): Vector3
	local t = b.theme
	W.drum(b, 1.5, 0.5, c(0, 0.25, 0), t.second)
	W.drum(b, 0.8, 0.8, c(0, 1.5, 0), BLACK)
	W.drum(b, 0.65, 0.3, c(0, 1.05, 0), t.accent, NEON)
	W.drum(b, 1.1, h - 4.2, c(0, 1.9 + (h - 4.2) / 2, 0))
	for i = 1, 2 do
		W.drum(b, 1.16, 0.35, c(0, 1.9 + (h - 4.2) * i / 3, 0), t.color, NEON)
	end
	W.drum(b, 0.8, 1, c(0, h - 1.8, 0), t.color)
	W.drum(b, 0.45, 1.3, c(0, h - 0.7, 0), t.color)
	for _, side in { -1, 1 } do
		W.box(b, v(1.3, 1.8, 0.25), c(side * 1.2, 2.6, 0) * turn(0, 0, side * 25), t.color)
	end
	W.particles(b, v(0, 0.8, 0), Kit.FIRE, 18, 1.6, 4, t.accent)
	return v(0, h, 0)
end

-- Heavy claw reaching inwards over the middle.
function Pillars.claw(b: Brush, h: number): Vector3
	foot(b, 1.6)
	local points = { v(0, 0.6, 0), v(0, h * 0.55, -1.2), v(0, h * 0.86, -0.5), v(0, h, 1.4) }
	W.limb(b, points, 1.5)
	W.ball(b, 1.3, points[4], b.theme.accent)
	return points[4]
end

-- Obelisk with glowing signs.
function Pillars.obelisk(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2.6, 0.8, 2.6), c(0, 0.4, 0), t.second)
	W.box(b, v(1.9, h * 0.45, 1.9), c(0, 0.8 + h * 0.22, 0))
	W.box(b, v(1.5, h * 0.4, 1.5), c(0, h * 0.62, 0))
	W.spike(b, 1.5, h * 0.18, c(0, h * 0.82, 0), t.color, NEON)
	for i = 1, 4 do
		local width = if i % 2 == 0 then 0.9 else 0.45
		local y = 1 + h * 0.17 * i
		W.glow(b, v(width, 0.3, 2.02 - i * 0.02), c(0, y, 0), t.accent)
	end
	return v(0, h, 0)
end

-- Cubes that float above each other and turn.
function Pillars.cubes(b: Brush, h: number): Vector3
	local t = b.theme
	foot(b, 1.4)
	for i = 1, 4 do
		local size = 2 - i * 0.28
		local y = 0.4 + (h - 1) * (i - 0.3) / 4
		W.spin(b, c(0, y, 0), if i % 2 == 0 then 1.4 else -1, function(inner)
			local tilt = turn(i * 20, i * 31, 0)
			local color = if i % 2 == 0 then t.accent else t.color
			W.box(inner, Vector3.one * size, tilt)
			W.glow(inner, v(size + 0.1, 0.22, size + 0.1), tilt, color)
		end)
	end
	return v(0, h - 0.6, 0)
end

-- Neck and head of a snake dragon that looks outwards.
function Pillars.serpent(b: Brush, h: number): Vector3
	local t = b.theme
	W.drum(b, 1.6, 0.8, c(0, 0.4, 0), t.second)
	local points = { v(0, 0.5, 0.2), v(0, h * 0.35, 0.9), v(0, h * 0.7, 0), v(0, h - 0.8, 0.6) }
	W.limb(b, points, 1.5)
	local head = c(0, h - 0.6, -0.3)
	W.box(b, v(1.5, 0.9, 2.2), head)
	W.box(b, v(1.2, 0.3, 1.8), head * c(0, -0.8, 0) * turn(18, 0, 0), t.second)
	for _, side in { -1, 1 } do
		W.glow(b, v(0.35, 0.3, 0.5), head * c(side * 0.65, 0.3, -0.5), t.accent)
	end
	W.particles(b, v(0, h - 0.9, -1.4), Kit.FIRE, 12, 1.1, 3, t.accent)
	return v(0, h, 0)
end

-- Post that carries a ring with a shimmering surface.
function Pillars.gate(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2, 1, 1.6), c(0, 0.5, 0), t.second)
	W.box(b, v(0.8, h - 3.6, 0.8), c(0, (h - 2.6) / 2 + 0.4, 0))
	local face = c(0, h - 1.7, 0) * turn(90, 0, 0)
	W.drum(b, 1.7, 0.6, face)
	W.drum(b, 1.5, 0.7, face, t.color, NEON)
	W.drum(b, 1.2, 0.76, face, BLACK)
	W.spin(b, c(0, h - 1.7, -0.42) * turn(-90, 0, 0), 3, function(inner)
		for i = 0, 1 do
			W.glow(inner, v(2 - i * 0.5, 0.1, 0.3), turn(0, i * 90, 0), t.accent)
		end
	end)
	return v(0, h, 0)
end

-- Classic column with a bowl of fire.
function Pillars.column(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2.6, 0.7, 2.6), c(0, 0.35, 0), t.second)
	W.drum(b, 0.95, h - 2, c(0, h / 2 - 0.2, 0))
	W.drum(b, 1.2, 0.4, c(0, 1, 0), t.accent, NEON)
	W.drum(b, 1.2, 0.4, c(0, h - 1.5, 0), t.accent, NEON)
	W.box(b, v(2.4, 0.6, 2.4), c(0, h - 1, 0), t.second)
	W.drum(b, 1, 0.6, c(0, h - 0.4, 0), t.second)
	W.drum(b, 0.8, 0.3, c(0, h, 0), t.color, NEON)
	W.particles(b, v(0, h, 0), Kit.FIRE, 18, 1.8, 6)
	return v(0, h, 0)
end

-- Skull on a spiked post.
function Pillars.totem(b: Brush, h: number): Vector3
	local t = b.theme
	W.box(b, v(2, 0.8, 2), c(0, 0.4, 0) * turn(0, 45, 0), t.second, SLATE)
	W.bar(b, v(0, 0.5, 0), v(0, h - 2, 0), 0.7)
	for i = 1, 2 do
		local y = h * i / 3.6
		W.bar(b, v(-1.3, y + 0.5, 0), v(1.3, y - 0.2, 0), 0.3, t.color, NEON)
	end
	W.skull(b, 2.1, c(0, h - 1.2, 0))
	W.particles(b, v(0, h - 0.4, 0), Kit.FIRE, 18, 1.7, 5)
	return v(0, h, 0)
end

-- Wing of glowing feathers on a slim pillar.
function Pillars.wing(b: Brush, h: number): Vector3
	local t = b.theme
	foot(b, 1.3)
	W.drum(b, 0.55, h * 0.6, c(0, h * 0.3, 0))
	W.ball(b, 1.3, v(0, h * 0.6, 0), t.accent)
	for i = 1, 4 do
		local root = v(0, h * 0.6 - i * 0.25, -0.2)
		local tip = v(0, h * (1.08 - i * 0.15), -2.1 + i * 0.1)
		W.bar(b, root, tip, 0.65 - i * 0.06)
		local lift = v(0, 0.35, 0)
		W.bar(b, root + lift, tip + lift, 0.22, t.color, NEON)
	end
	return v(0, h * 0.6, 0)
end

-- Pillar with its own planet.
function Pillars.planet(b: Brush, h: number): Vector3
	local t = b.theme
	foot(b, 1.5)
	W.drum(b, 0.7, h - 3, c(0, h / 2 - 0.8, 0))
	for i = 1, 2 do
		W.drum(b, 0.95, 0.3, c(0, (h - 2.4) * i / 3 + 0.5, 0), t.color, NEON)
	end
	W.drum(b, 1.1, 0.5, c(0, h - 2.6, 0), t.second)
	local y = h - 1.1
	W.ball(b, 2.2, v(0, y, 0), t.accent, SLATE)
	local tilt = c(0, y, 0) * turn(22, 0, 12)
	W.drum(b, 1.95, 0.1, tilt, t.color, NEON).Transparency = 0.25
	W.ball(b, 0.6, v(1.4, y + 0.9, -0.6), t.color)
	return v(0, h, 0)
end

export type Pillar = (Brush, number) -> Vector3

return Pillars
