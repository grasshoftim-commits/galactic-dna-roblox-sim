--!strict
-- The open roof above the enclosure, so that even the largest mutants have room: the roof is folded
-- out to both sides like a flower, curved claws of steel and light rise between its wings, a crest
-- stands on the back wall, and high above float two rings of energy.
-- Local space: `at` is the middle of the floor where the open part begins; it runs to +Z.
-- Nobody can bump into anything here, and nothing hangs above the middle.

local Decor = require(script.Parent.Decor)
local Kit = require(script.Parent.Kit)
local Reactor = require(script.Parent.Reactor)

local LabCrown = {}

local STEEL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, GOLD = Kit.DARK, Kit.GOLD
local HULL = Color3.fromRGB(74, 86, 152)
local HALF, WALL, ROOF = Reactor.HALF_WIDTH, Reactor.WALL_HEIGHT, Reactor.ROOF_HEIGHT
local SIDES = { -1, 1 }
local TAU = math.pi * 2

local CLAWS = 9 -- on each side
local CLAW_STEPS = 4
local WING, WING_ANGLE = 9, math.rad(36) -- length of a folded out piece of the roof
local RING_HEIGHT, RING_RADIUS = 72, 22

local trim = Kit.trim

local function beam(
	parent: Instance,
	from: Vector3,
	to: Vector3,
	thickness: number,
	color: Color3,
	material: Enum.Material
)
	local p = Kit.beam(parent, from, to, thickness, color, material)
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
end

local function gem(parent: Instance, at: CFrame, size: number, color: Color3)
	local turned = at * CFrame.Angles(math.rad(45), 0, math.rad(45))
	trim(parent, Vector3.one * size, turned, color, NEON)
end

-- Turns the things of Blender, which look to +X, to one side.
local function outwards(side: number): CFrame
	return CFrame.Angles(0, if side < 0 then math.pi else 0, 0)
end

-- Bends outwards first and comes back at its tip. The farther back, the higher.
local function claw(
	parent: Instance,
	at: CFrame,
	side: number,
	z: number,
	height: number,
	tones: Kit.Tones,
	color: Color3
)
	local function point(share: number, inwards: number): Vector3
		local x = HALF + 7.5 * math.sin(share * math.pi * 0.8) - 5.4 * share ^ 2
		return at * Vector3.new(side * (x - inwards), WALL + height * share, z)
	end
	local foot = at * CFrame.new(side * HALF, WALL, z) * outwards(side)
	local skin = Kit.skin(parent, "claw", foot, Vector3.new(1, height / 16, 1))
	trim(skin, Vector3.new(3, 2.4, 3), at * CFrame.new(side * HALF, WALL + 0.4, z), DARK, STEEL)
	for step = 1, CLAW_STEPS do
		local from, to = (step - 1) / CLAW_STEPS, step / CLAW_STEPS
		local thick = 2.5 - step * 0.4
		beam(skin, point(from, 0), point(to, 0), thick, if step % 2 == 0 then HULL else DARK, STEEL)
		local inside = thick / 2 + 0.05
		local tint = if step % 2 == 0 then tones.light else color
		beam(parent, point(from, inside), point(to, inside), 0.4, tint, NEON)
	end
	gem(parent, CFrame.new(point(1, 0) + Vector3.new(0, 0.6, 0)), 1.7, tones.light)
end

-- Piece of the roof that is folded out, held by a strut.
local function wing(
	parent: Instance,
	at: CFrame,
	side: number,
	z: number,
	width: number,
	color: Color3
)
	local hinge = at
		* CFrame.new(side * (HALF + 0.7), WALL + 0.4, z)
		* CFrame.Angles(0, 0, side * WING_ANGLE)
	local function out(x: number): CFrame
		return hinge * CFrame.new(side * x, 0, 0)
	end
	local glass = trim(parent, Vector3.new(WING - 1, 0.3, width), out(WING / 2), color, GLASS)
	glass.Transparency = 0.55
	local skin = Kit.skin(parent, "wing", hinge * outwards(side), Vector3.new(1, 1, width / 10))
	trim(skin, Vector3.new(1.2, 1, width), out(0.4), DARK, STEEL)
	trim(skin, Vector3.new(1.4, 0.9, width), out(WING - 0.5), HULL, STEEL)
	trim(parent, Vector3.new(0.35, 0.5, width), out(WING + 0.3), color, NEON)
	for _, edge in SIDES do
		local bar = out(WING / 2) * CFrame.new(0, 0, edge * (width / 2 - 0.4))
		trim(skin, Vector3.new(WING, 0.8, 0.8), bar, HULL, STEEL)
	end
	local foot = at * Vector3.new(side * (HALF + 0.5), WALL - 5, z)
	beam(parent, foot, out(WING * 0.55).Position, 0.6, DARK, STEEL)
end

-- Tall spikes on the back wall, the one in the middle is the highest.
local function crest(parent: Instance, wall: CFrame, tones: Kit.Tones, color: Color3)
	local skin = Kit.skin(parent, "crest", wall * CFrame.new(0, WALL, 0))
	for i = -3, 3 do
		local height = 15 - math.abs(i) * 3
		local foot = wall * CFrame.new(i * 7, WALL, 0)
		local low, high = height * 0.55, height * 0.45
		trim(skin, Vector3.new(3, low, 1.6), foot * CFrame.new(0, low / 2, 0), DARK, STEEL)
		trim(
			skin,
			Vector3.new(1.9, high, 1.2),
			foot * CFrame.new(0, low + high / 2, 0),
			HULL,
			STEEL
		)
		local line = foot * CFrame.new(0, height * 0.48, -0.85)
		trim(
			parent,
			Vector3.new(0.6, height * 0.84, 0.3),
			line,
			if i % 2 == 0 then color else tones.light,
			NEON
		)
		gem(
			parent,
			foot * CFrame.new(0, height + 0.9, 0),
			if i == 0 then 2.4 else 1.5,
			if i == 0 then GOLD else color
		)
	end
end

local function rings(parent: Instance, centre: CFrame, tones: Kit.Tones, color: Color3)
	Decor.spinning(parent, "EnergyRing", centre, 0.16, function(model)
		local count = 20
		local long = TAU * RING_RADIUS / count
		for i = 1, count do
			local spot = centre
				* CFrame.Angles(0, i / count * TAU, 0)
				* CFrame.new(0, 0, -RING_RADIUS)
			trim(
				model,
				Vector3.new(long * 0.74, 1.5, 1.1),
				spot,
				if i % 5 == 0 then GOLD else DARK,
				STEEL
			)
			trim(
				model,
				Vector3.new(long * 1.03, 0.5, 1.4),
				spot,
				if i % 2 == 0 then color else tones.light,
				NEON
			)
		end
	end)
	local upper = centre * CFrame.new(0, 5, 0) * CFrame.Angles(math.rad(9), 0, 0)
	Decor.spinning(parent, "EnergyRingHigh", upper, -0.3, function(model)
		local count, radius = 16, RING_RADIUS - 3
		for i = 1, count do
			local spot = upper * CFrame.Angles(0, i / count * TAU, 0) * CFrame.new(0, 0, -radius)
			local long = if i % 4 == 0 then 2 else 5
			trim(
				model,
				Vector3.new(long, 0.5, 0.5),
				spot,
				if i % 4 == 0 then GOLD else tones.cool,
				NEON
			)
		end
	end)
end

-- `middle`: how far behind `at` the middle of the enclosure is.
function LabCrown.build(parent: Instance, at: CFrame, length: number, middle: number, color: Color3)
	local tones = Kit.tones(color)
	local gap = (length - 3) / (CLAWS - 1)
	for _, side in SIDES do
		for i = 1, CLAWS do
			local z = 1.5 + (i - 1) * gap
			claw(parent, at, side, z, 13 + (i - 1) / (CLAWS - 1) * 8, tones, color)
			if i < CLAWS then
				wing(parent, at, side, z + gap / 2, gap - 3.4, color)
			end
		end
		-- Edge of the roof that still covers the front half of the lab.
		local low, high =
			at * Vector3.new(side * HALF, WALL + 0.3, 0), at * Vector3.new(side * 8, ROOF + 0.3, 0)
		beam(parent, low, high, 1.2, DARK, STEEL)
		beam(parent, low + at.LookVector * -0.6, high + at.LookVector * -0.6, 0.4, color, NEON)
	end
	trim(parent, Vector3.new(16.6, 1.2, 1.2), at * CFrame.new(0, ROOF + 0.3, 0), DARK, STEEL)
	trim(parent, Vector3.new(16, 0.4, 0.4), at * CFrame.new(0, ROOF + 0.3, 0.6), color, NEON)
	crest(parent, at * CFrame.new(0, 0, length), tones, color)
	rings(parent, at * CFrame.new(0, RING_HEIGHT, middle), tones, color)

	-- The lamps of the old roof: three on the walls light the enclosure at night.
	for index, z in { 0.2, 0.5, 0.8 } do
		local side = if index % 2 == 0 then 1 else -1
		local lamp = at * CFrame.new(side * (HALF - 1.2), WALL - 0.6, length * z)
		local shade = trim(parent, Vector3.new(0.8, 0.5, 5), lamp, tones.light, NEON)
		Kit.light(shade, tones.light, 50, 1.1)
	end
end

return LabCrown
