--!strict
-- The one big thing on top of a treadmill or a fusion machine. Every function gets a brush in the
-- middle of it, looking to -Z, and a size: all measures grow with it, so that `fit` can fill the
-- space there is. At most about forty parts.

local Kit = require(script.Parent.Kit)
local Workshop = require(script.Parent.Workshop)

type Brush = Workshop.Brush

local W = Workshop
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local SLATE = Enum.Material.Slate
local PLASTIC = Enum.Material.SmoothPlastic
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.fromRGB(12, 10, 18)
local SIDES = { -1, 1 }

local function v(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end
local function at(p: Vector3): CFrame
	return CFrame.new(p)
end
local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local FACE = turn(90, 0, 0) -- drums and rings that look to -Z

local Crowns = {}

function Crowns.dumbbell(b: Brush, s: number)
	local bar = turn(0, 0, 90)
	W.drum(b, 0.1 * s, 2.2 * s, bar, Color3.fromRGB(200, 205, 215))
	for _, side in SIDES do
		W.drum(b, 0.5 * s, 0.25 * s, bar * at(v(0, side * 0.75, 0) * s))
		W.drum(b, 0.36 * s, 0.25 * s, bar * at(v(0, side * 0.98, 0) * s), b.theme.color, NEON)
	end
end

-- Charge indicator with growing bars.
function Crowns.gauge(b: Brush, s: number)
	W.box(b, v(2.2, 1.3, 0.3) * s, CFrame.identity, b.theme.second)
	W.box(b, v(0.25, 0.6, 0.3) * s, at(v(1.2, 0, 0) * s))
	for i = 1, 5 do
		local tall = 0.3 + i * 0.15
		local tint = if i > 3 then b.theme.accent else b.theme.color
		local place = at(v(-1.15 + i * 0.38, -0.5 + tall / 2, 0) * s)
		W.glow(b, v(0.26, tall, 0.36) * s, place, tint)
	end
end

function Crowns.propeller(b: Brush, s: number)
	W.ring(b, FACE, 1.05 * s, 12, 0.18 * s)
	W.ring(b, FACE, 0.92 * s, 12, 0.08 * s, b.theme.color, NEON)
	W.spin(b, turn(-90, 0, 0), 7, function(inner)
		for i = 0, 2 do
			local blade = turn(0, i * 60, 0) * turn(14, 0, 0)
			W.glow(inner, v(1.7, 0.06, 0.28) * s, blade, b.theme.accent)
		end
		W.ball(inner, 0.4 * s, Vector3.zero)
	end)
end

function Crowns.disco(b: Brush, s: number)
	W.bar(b, v(0, 0.8, 0) * s, v(0, 1.3, 0) * s, 0.1 * s)
	W.spin(b, CFrame.identity, 1.2, function(inner)
		W.ball(inner, 1.7 * s, Vector3.zero, Color3.fromRGB(215, 220, 240), Enum.Material.Metal)
		for row = -1, 1 do
			for i = 1, 6 do
				local place = turn(0, i * 60 + row * 30, 0) * turn(row * 38, 0, 0)
				local tint = if (i + row) % 2 == 0 then b.theme.color else b.theme.accent
				W.glow(inner, v(0.3, 0.3, 0.1) * s, place * at(v(0, 0, -0.83) * s), tint)
			end
		end
	end)
end

function Crowns.leaves(b: Brush, s: number)
	for i = -2, 2 do
		local tint = if i % 2 == 0
			then Color3.fromRGB(50, 170, 60)
			else Color3.fromRGB(110, 210, 70)
		local leaf = turn(0, 0, -i * 36)
		local grass = Enum.Material.Grass
		W.box(b, v(0.42, 1, 0.16) * s, leaf * at(v(0, 0.6, 0) * s), tint, grass)
		W.spike(b, 0.42 * s, 0.4 * s, leaf * at(v(0, 1.1, 0) * s), tint, grass)
	end
	for i = 0, 4 do
		local petal = turn(0, 0, i * 72) * at(v(0, 0.32, -0.25) * s)
		W.glow(b, v(0.3, 0.4, 0.12) * s, petal, b.theme.accent)
	end
	W.ball(b, 0.42 * s, v(0, 0, -0.3) * s)
end

-- Fan of ice.
function Crowns.shards(b: Brush, s: number)
	for i = -3, 3 do
		local tall = 1.5 - math.abs(i) * 0.2
		local tint = if i % 2 == 0 then b.theme.color else b.theme.accent
		W.crystal(b, 0.32 * s, tall * s, turn(0, 0, -i * 24) * at(v(0, 0.12, 0) * s), tint)
	end
	W.ball(b, 0.55 * s, v(0, 0, -0.1) * s, WHITE)
end

function Crowns.gears(b: Brush, s: number)
	local function gear(place: Vector3, radius: number, speed: number, tint: Color3)
		W.spin(b, at(place * s) * turn(-90, 0, 0), speed, function(inner)
			W.drum(inner, radius * 0.8 * s, 0.2 * s, CFrame.identity, tint)
			for i = 0, 3 do
				local size = v(radius * 2.05, 0.18, radius * 0.3) * s
				W.box(inner, size, turn(0, i * 45, 0), tint)
			end
			W.drum(inner, radius * 0.45 * s, 0.26 * s, CFrame.identity, b.theme.color, NEON)
		end)
	end
	gear(v(-0.45, 0, 0), 0.85, 1.2, b.theme.metal)
	gear(v(0.85, 0.45, 0.05), 0.55, -1.9, b.theme.accent)
	gear(v(0.7, -0.6, 0.05), 0.4, -2.6, b.theme.second)
end

-- Conical flask, boiling over.
function Crowns.flask(b: Brush, s: number)
	for i = 0, 2 do
		local radius = 0.85 - i * 0.22
		local place = at(v(0, -0.6 + i * 0.4, 0) * s)
		W.drum(b, radius * s, 0.4 * s, place, b.theme.color:Lerp(WHITE, 0.4), GLASS).Transparency =
			0.55
		W.drum(b, radius * 0.86 * s, 0.4 * s, place, if i == 1 then b.theme.accent else nil, NEON)
	end
	W.drum(b, 0.24 * s, 0.7 * s, at(v(0, 0.7, 0) * s), WHITE, GLASS).Transparency = 0.4
	W.drum(b, 0.36 * s, 0.12 * s, at(v(0, 1.05, 0) * s))
	for i = 1, 3 do
		W.ball(b, (0.34 - i * 0.06) * s, v(math.sin(i * 2) * 0.3, 1.05 + i * 0.27, 0) * s)
	end
end

-- Flash of lightning.
function Crowns.bolt(b: Brush, s: number)
	local points = { v(0.45, 1.2, 0), v(-0.4, 0.1, 0), v(0.35, 0.15, 0), v(-0.35, -1.2, 0) }
	for i = 1, 3 do
		local from, to = points[i] * s, points[i + 1] * s
		W.bar(b, from, to, (0.42 - i * 0.05) * s, b.theme.accent, NEON)
		local back = v(0, 0, 0.16) * s
		W.bar(b, from + back, to + back, (0.62 - i * 0.05) * s, b.theme.second)
	end
	W.ring(b, FACE, 1.2 * s, 10, 0.12 * s, b.theme.color, NEON)
end

function Crowns.helix(b: Brush, s: number)
	W.spin(b, CFrame.identity, 1, function(inner)
		for i = -4, 4 do
			local rung = turn(0, i * 32, 0) * CFrame.new(0, 0, 0)
			local y = i * 0.27
			for _, side in SIDES do
				local place = (rung * (v(side * 0.62, 0, 0) * s)) + v(0, y * s, 0)
				local tint = if side < 0 then b.theme.color else b.theme.accent
				W.ball(inner, 0.34 * s, place, tint)
			end
			local bar = CFrame.new(0, y * s, 0) * rung
			W.box(inner, v(1.2, 0.08, 0.08) * s, bar, WHITE, PLASTIC)
		end
	end)
end

function Crowns.volcano(b: Brush, s: number)
	for i = 0, 2 do
		local width = 2 - i * 0.5
		local place = at(v(0, -0.6 + i * 0.45, 0) * s) * turn(0, i * 25, 0)
		W.box(b, v(width, 0.5, width * 0.8) * s, place, nil, SLATE)
	end
	W.glow(b, v(0.7, 0.2, 0.6) * s, at(v(0, 0.6, 0) * s), b.theme.accent)
	for i = -1, 1 do
		local from, to = v(i * 0.25, 0.62, -0.38) * s, v(i * 0.7, -0.75, -0.85) * s
		W.bar(b, from, to, 0.17 * s, if i == 0 then b.theme.accent else nil, NEON)
	end
	for i = 1, 4 do
		local place = v(math.sin(i * 2.4) * 0.7, 0.8 + i * 0.13, math.cos(i * 2.4) * 0.4)
		W.ball(b, 0.22 * s, place * s, b.theme.accent)
	end
end

-- Shark mouth: the runner looks between the teeth.
function Crowns.jaws(b: Brush, s: number)
	W.box(b, v(2.4, 0.5, 1.1) * s, at(v(0, 0.75, 0) * s), nil, PLASTIC)
	W.box(b, v(1.7, 0.4, 0.9) * s, at(v(0, 1.15, 0.1) * s), nil, PLASTIC)
	W.box(b, v(2.2, 0.3, 1) * s, at(v(0, -0.75, 0) * s), b.theme.second, PLASTIC)
	W.glow(b, v(2, 1.1, 0.1) * s, at(v(0, 0, 0.4) * s), b.theme.accent)
	for i = -2, 2 do
		local x = i * 0.44
		local upper = at(v(x, 0.52, -0.4) * s) * turn(180, 0, 0)
		W.spike(b, 0.36 * s, 0.55 * s, upper, WHITE, PLASTIC)
		if math.abs(i) < 2 then
			W.spike(b, 0.32 * s, 0.4 * s, at(v(x + 0.2, -0.62, -0.4) * s), WHITE, PLASTIC)
		end
	end
	for _, side in SIDES do
		W.ball(b, 0.34 * s, v(side * 0.85, 1.05, -0.4) * s)
	end
	W.spike(b, 0.7 * s, 0.8 * s, at(v(0, 1.3, 0.2) * s), nil, PLASTIC)
end

function Crowns.reactor(b: Brush, s: number)
	local ball = W.ball(b, 1.2 * s, Vector3.zero, b.theme.accent)
	Kit.light(ball, b.theme.accent, 18, 1)
	W.ring(b, FACE, 0.85 * s, 10, 0.3 * s)
	W.ring(b, FACE * at(v(0, -0.12, 0) * s), 0.85 * s, 10, 0.12 * s, b.theme.color, NEON)
	for i = 0, 3 do
		local block = turn(0, 0, 45 + i * 90) * at(v(0, 1.1, 0) * s)
		W.box(b, v(0.5, 0.3, 0.5) * s, block, b.theme.second)
	end
end

-- Temple gate.
function Crowns.torii(b: Brush, s: number)
	for _, side in SIDES do
		W.box(b, v(0.22, 1.9, 0.22) * s, at(v(side * 0.8, -0.3, 0) * s))
		W.box(b, v(0.5, 0.16, 0.4) * s, at(v(side * 1.3, 0.92, 0) * s) * turn(0, 0, side * 18))
	end
	W.box(b, v(2.5, 0.2, 0.36) * s, at(v(0, 0.82, 0) * s))
	W.box(b, v(2.3, 0.12, 0.4) * s, at(v(0, 0.98, 0) * s), b.theme.second)
	W.box(b, v(2, 0.16, 0.24) * s, at(v(0, 0.35, 0) * s))
	W.glow(b, v(2.4, 0.06, 0.42) * s, at(v(0, 0.7, 0) * s))
	W.drum(b, 0.5 * s, 0.08 * s, at(v(0, -0.35, 0) * s) * FACE, b.theme.accent, NEON)
end

function Crowns.skull(b: Brush, s: number)
	W.skull(b, 2 * s, CFrame.identity)
	for i = -1, 1 do
		local flame = at(v(i * 0.55, 1.05, 0) * s) * turn(0, 0, -i * 14)
		W.spike(b, 0.4 * s, (0.8 - math.abs(i) * 0.25) * s, flame, b.theme.color, NEON)
	end
end

-- Eye that looks around.
function Crowns.eye(b: Brush, s: number)
	W.ball(b, 1.8 * s, Vector3.zero, Color3.fromRGB(240, 236, 225), PLASTIC)
	W.drum(b, 0.55 * s, 0.1 * s, at(v(0, 0, -0.74) * s) * FACE, b.theme.color, NEON)
	W.drum(b, 0.36 * s, 0.1 * s, at(v(0, 0, -0.8) * s) * FACE, b.theme.accent, NEON)
	W.box(b, v(0.14, 0.6, 0.1) * s, at(v(0, 0, -0.86) * s), BLACK, PLASTIC)
	for _, side in SIDES do
		local lid = at(v(0, side * 0.62, -0.25) * s) * turn(side * -28, 0, 0)
		W.box(b, v(1.5, 0.3, 1.3) * s, lid, nil, PLASTIC)
	end
	for i = -2, 2 do
		local lash = turn(0, 0, -i * 26) * at(v(0, 0.8, 0) * s)
		W.spike(b, 0.2 * s, 0.5 * s, lash, b.theme.color, NEON)
	end
end

function Crowns.nose(b: Brush, s: number)
	local widths = { 0.62, 0.55, 0.42, 0.26, 0.12 }
	for i, radius in widths do
		local tint = if i > 3 then b.theme.color else nil
		W.drum(b, radius * s, 0.45 * s, at(v(0, -0.95 + i * 0.42, 0) * s), tint)
	end
	W.drum(b, 0.64 * s, 0.12 * s, at(v(0, -0.42, 0) * s), b.theme.accent, NEON)
	W.ball(b, 0.4 * s, v(0, 0.05, -0.42) * s, b.theme.accent)
	for i = 0, 3 do
		local fin = turn(0, 45 + i * 90, 0) * at(v(0, -0.7, -0.75) * s) * turn(30, 0, 0)
		W.box(b, v(0.1, 0.7, 0.45) * s, fin, b.theme.color)
	end
end

local function rays(b: Brush, s: number, count: number, length: number)
	for i = 1, count do
		local long = if i % 2 == 0 then length else length * 0.72
		local ray = turn(0, 0, i * 360 / count) * at(v(0, 0.5, 0) * s)
		local tint = if i % 2 == 0 then b.theme.color else b.theme.accent
		W.spike(b, 0.24 * s, long * s, ray, tint, NEON)
	end
end

-- Exploding star.
function Crowns.burst(b: Brush, s: number)
	local ball = W.ball(b, 1.2 * s, Vector3.zero, b.theme.accent)
	Kit.light(ball, b.theme.color, 20, 1)
	rays(b, s, 10, 0.9)
end

-- Burst inside two turning rings.
function Crowns.nova(b: Brush, s: number)
	Crowns.burst(b, s * 0.8)
	for i = 0, 1 do
		W.spin(b, turn(20 - i * 40, 0, i * 25), 1.3 - i * 2.8, function(inner)
			local tint = if i == 0 then b.theme.metal else b.theme.color
			local stuff = if i == 0 then nil else NEON
			W.ring(inner, CFrame.identity, (1.35 + i * 0.25) * s, 12, 0.13 * s, tint, stuff)
		end)
	end
end

-- Pyramid with an eye.
function Crowns.pyramid(b: Brush, s: number)
	for i = 0, 3 do
		local width = 2 - i * 0.45
		W.box(b, v(width, 0.32, width * 0.8) * s, at(v(0, -0.8 + i * 0.34, 0) * s))
		W.glow(b, v(width + 0.04, 0.06, width * 0.8 + 0.04) * s, at(v(0, -0.95 + i * 0.34, 0) * s))
	end
	W.spike(b, 0.6 * s, 0.6 * s, at(v(0, 0.55, 0) * s), b.theme.accent, NEON)
	W.ball(b, 0.4 * s, v(0, -0.1, -0.52) * s, b.theme.accent)
	for i = -2, 2 do
		local ray = turn(0, 0, -i * 24) * at(v(0, 1.05, 0.1) * s)
		W.glow(b, v(0.07, 0.5, 0.07) * s, ray)
	end
end

-- Cubes that nothing holds.
function Crowns.cloud(b: Brush, s: number)
	W.box(b, Vector3.one * 0.7 * s, turn(35, 45, 0))
	W.glow(b, v(0.76, 0.2, 0.76) * s, turn(35, 45, 0))
	for layer = 0, 1 do
		local tilt = turn(18 - layer * 36, 0, 0)
		W.spin(b, tilt, 1.1 - layer * 2, function(inner)
			for i = 1, 7 do
				local place = turn(0, i * 51.4, 0)
					* at(v(0, math.sin(i * 2.1) * 0.35, -0.9 - layer * 0.35) * s)
					* turn(i * 50, i * 80, 0)
				local size = Vector3.one * (0.2 + i % 3 * 0.07) * s
				if i % 2 == 0 then
					W.box(inner, size, place)
				else
					W.glow(inner, size, place, if layer == 0 then b.theme.accent else nil)
				end
			end
		end)
	end
end

-- Dragon head with horns and spread wings.
function Crowns.dragon(b: Brush, s: number)
	local t = b.theme
	W.box(b, v(0.9, 0.7, 1) * s, at(v(0, 0.3, 0) * s), nil, PLASTIC)
	W.box(b, v(0.7, 0.35, 0.9) * s, at(v(0, 0.2, -0.8) * s), nil, PLASTIC)
	W.box(b, v(0.62, 0.18, 0.9) * s, at(v(0, -0.18, -0.65) * s) * turn(16, 0, 0), t.second)
	W.glow(b, v(0.4, 0.14, 0.7) * s, at(v(0, 0, -0.7) * s), t.accent)
	for _, side in SIDES do
		W.glow(b, v(0.1, 0.18, 0.32) * s, at(v(side * 0.45, 0.45, -0.3) * s), t.accent)
		W.spike(b, 0.14 * s, 0.25 * s, at(v(side * 0.22, 0.02, -1.1) * s) * turn(180, 0, 0), WHITE)
		local root = v(side * 0.35, 0.6, 0.2) * s
		W.bar(b, root, v(side * 0.65, 1.15, 0.6) * s, 0.2 * s, t.second)
		-- Bony wing with glowing skin.
		local joint = v(side * 1.1, 0.95, 0.5) * s
		W.bar(b, v(side * 0.4, 0, 0.5) * s, joint, 0.16 * s)
		for i = 0, 2 do
			local tip = v(side * (2 - i * 0.35), 0.9 - i * 0.55, 0.6) * s
			W.bar(b, joint, tip, 0.12 * s)
			local skin = W.bar(b, joint, tip - v(0, 0.2, 0) * s, 0.1 * s, t.color, NEON)
			skin.Size = Vector3.new(0.05 * s, 0.34 * s, skin.Size.Z)
		end
	end
end

-- Gate to another world.
function Crowns.portal(b: Brush, s: number)
	W.ring(b, FACE, 1.15 * s, 12, 0.24 * s)
	W.ring(b, FACE * at(v(0, -0.1, 0) * s), 1.02 * s, 12, 0.1 * s, b.theme.color, NEON)
	W.drum(b, 1 * s, 0.06 * s, FACE, BLACK, PLASTIC)
	W.drum(b, 1 * s, 0.1 * s, FACE, b.theme.color, GLASS).Transparency = 0.5
	W.spin(b, at(v(0, 0, -0.1) * s) * turn(-90, 0, 0), 2.4, function(inner)
		for i = 1, 9 do
			local share = i / 9
			local place = turn(0, i * 55, 0) * at(v(0, 0, -0.92 * share) * s)
			local tint = if i % 2 == 0 then b.theme.accent else b.theme.color
			W.glow(inner, v(0.55 * share + 0.1, 0.05, 0.12) * s, place, tint)
		end
	end)
end

-- Crown of a king.
function Crowns.royal(b: Brush, s: number)
	W.ring(b, at(v(0, -0.4, 0) * s), 0.95 * s, 10, 0.3 * s)
	W.ring(b, at(v(0, -0.62, 0) * s), 0.98 * s, 10, 0.12 * s, b.theme.color, NEON)
	for i = 1, 5 do
		local place = turn(0, i * 72, 0) * at(v(0, -0.3, -0.95) * s) * turn(14, 0, 0)
		W.spike(b, 0.5 * s, 1.1 * s, place)
		W.ball(b, 0.24 * s, place * (v(0, 1.15, 0) * s), b.theme.accent)
	end
	W.ball(b, 0.8 * s, v(0, -0.2, 0) * s)
end

-- Horns of a demon with burning eyes.
function Crowns.horns(b: Brush, s: number)
	local t = b.theme
	W.box(b, v(1.3, 0.7, 0.7) * s, at(v(0, -0.6, 0) * s), nil, SLATE)
	W.spike(b, 0.5 * s, 0.5 * s, at(v(0, -0.9, -0.1) * s) * turn(180, 0, 0), nil, SLATE)
	for _, side in SIDES do
		local eye = at(v(side * 0.33, -0.55, -0.36) * s) * turn(0, 0, side * 22)
		W.glow(b, v(0.4, 0.16, 0.08) * s, eye, t.accent)
		local points = {
			v(side * 0.6, -0.45, 0) * s,
			v(side * 1.4, -0.1, 0) * s,
			v(side * 1.55, 0.6, 0) * s,
			v(side * 1.1, 1.25, 0) * s,
		}
		W.limb(b, points, 0.42 * s)
	end
	for i = -1, 1 do
		local flame = at(v(i * 0.35, -0.25, 0.1) * s)
		W.spike(b, 0.3 * s, (0.9 - math.abs(i) * 0.3) * s, flame, t.color, NEON)
	end
end

-- Halo above two shining wings.
function Crowns.halo(b: Brush, s: number)
	local t = b.theme
	W.spin(b, at(v(0, 1, 0) * s) * turn(12, 0, 0), 0.8, function(inner)
		W.ring(inner, CFrame.identity, 0.75 * s, 12, 0.14 * s, t.accent, NEON)
	end)
	W.ball(b, 0.7 * s, Vector3.zero, t.color)
	for _, side in SIDES do
		for i = 0, 3 do
			local root = v(side * 0.25, 0.1 - i * 0.1, 0) * s
			local tip = v(side * (1.9 - i * 0.26), 1 - i * 0.5, 0.3) * s
			local feather = W.bar(b, root, tip, 0.14 * s, WHITE, PLASTIC)
			feather.Size = Vector3.new(0.08 * s, 0.32 * s, feather.Size.Z)
			W.bar(b, root + v(0, 0.17, 0) * s, tip + v(0, 0.17, 0) * s, 0.07 * s, t.accent, NEON)
		end
	end
end

-- Three rings that turn around each other.
function Crowns.gyroscope(b: Brush, s: number)
	W.ball(b, 0.75 * s, Vector3.zero, b.theme.accent)
	for i = 1, 3 do
		W.spin(b, turn(i * 38, 0, i * 52), 0.8 + i * 0.5, function(inner)
			local radius = (0.45 + i * 0.27) * s
			local tint = if i == 2 then b.theme.color else nil
			W.ring(inner, CFrame.identity, radius, 12, 0.14 * s, tint, if i == 2 then NEON else nil)
			W.ball(inner, 0.26 * s, v(0, 0, -radius), b.theme.accent)
		end)
	end
end

-- Spiral of stars.
function Crowns.galaxy(b: Brush, s: number)
	W.spin(b, turn(24, 0, 10), 0.8, function(inner)
		W.ball(inner, 0.75 * s, Vector3.zero, Color3.fromRGB(255, 235, 190))
		for arm = 0, 2 do
			for i = 1, 11 do
				local share = i / 11
				local angle = arm * math.pi * 2 / 3 + share * 3.4
				local radius = 0.35 + share * 1.35
				local place =
					v(math.sin(angle) * radius, (i % 3 - 1) * 0.06, math.cos(angle) * radius)
				local tint = WHITE:Lerp(b.theme.accent, math.min(share * 2, 1))
					:Lerp(b.theme.color, share)
				W.ball(inner, (0.42 - share * 0.24) * s, place * s, tint)
			end
		end
	end)
end

-- Black hole with its glowing disc.
function Crowns.hole(b: Brush, s: number)
	W.ball(b, 1.15 * s, Vector3.zero, BLACK, PLASTIC)
	W.ring(b, FACE, 0.66 * s, 12, 0.07 * s, WHITE, NEON)
	local tints = { b.theme.accent, b.theme.color, b.theme.color:Lerp(BLACK, 0.4) }
	for i, tint in tints do
		W.spin(b, turn(16, 0, 8), 3.6 - i * 0.8, function(inner)
			local radius = (0.68 + i * 0.27) * s
			W.ring(inner, CFrame.identity, radius, 10, (0.2 - i * 0.03) * s, tint, NEON)
		end)
	end
end

-- Lying eight of light around a star.
function Crowns.infinity(b: Brush, s: number)
	local function point(i: number): Vector3
		local angle = i / 20 * math.pi * 2
		return v(math.sin(angle) * 1.7, math.sin(angle * 2) * 0.75, math.cos(angle) * 0.25) * s
	end
	for i = 1, 20 do
		local tint = Color3.fromHSV(i / 20, 0.75, 1)
		W.bar(b, point(i - 1), point(i), 0.3 * s, tint, NEON)
	end
	rays(b, s * 0.8, 8, 0.8)
	local star = W.ball(b, 0.9 * s, Vector3.zero, WHITE)
	Kit.light(star, b.theme.color, 24, 1.2)
end

local BUILDERS = Crowns :: { [string]: (Brush, number) -> () }
local PLAIN: Workshop.Theme = { metal = BLACK, second = BLACK, color = WHITE, accent = WHITE }

local known: { [string]: Workshop.Extent } = {}

-- Extent of a crown of size 1.
local function extentOf(kind: string): Workshop.Extent
	local extent = known[kind]
	if not extent then
		local sample = Workshop.new("Sample", CFrame.identity, PLAIN)
		BUILDERS[kind](sample, 1)
		extent = Workshop.measure(sample.skin, CFrame.identity)
		sample.skin:Destroy()
		known[kind] = extent
	end
	return extent
end

local Fitted = {}

-- Builds a crown as big as possible between two heights; its top is always at `top`. Returns its
-- lowest point.
function Fitted.fit(b: Brush, kind: string, bottom: number, top: number, radius: number): number
	local unit = extentOf(kind)
	local tall = unit.top - unit.bottom
	local size = math.min((top - bottom) / tall, radius / unit.radius)
	BUILDERS[kind](W.move(b, CFrame.new(0, top - unit.top * size, 0)), size)
	return top - tall * size
end

-- Builds a crown of a given radius around something that is already there: what would hide the
-- middle is left out.
function Fitted.around(b: Brush, kind: string, radius: number)
	local heart = Instance.new("Model")
	heart.Name = "Heart"
	heart.Parent = b.parent
	local inner = { skin = b.skin, parent = heart, at = b.at, theme = b.theme }
	BUILDERS[kind](inner, radius / extentOf(kind).radius)
	for _, piece in heart:GetDescendants() do
		if piece:IsA("Part") and piece.Shape == Enum.PartType.Ball then
			if (piece.Position - b.at.Position).Magnitude < 0.2 then
				piece:Destroy()
			end
		end
	end
end

return Fitted
