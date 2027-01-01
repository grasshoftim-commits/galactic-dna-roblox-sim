--!strict
-- The glacier fortress at the far end of the ice age planet: rings of ice towers that rise to a
-- huge spire, and a cave like an open jaw in which a giant mammoth sleeps in a block of ice.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IceMap = require(ReplicatedStorage.Shared.Util.IceMap)
local IceShapes = require(script.Parent.IceShapes)
local Kit = require(script.Parent.Kit)

local IceFortress = {}

local SNOW, PALE, ICE = IceShapes.SNOW, IceShapes.PALE, IceShapes.ICE
local DEEP, CYAN, VIOLET = IceShapes.DEEP, IceShapes.CYAN, IceShapes.VIOLET

local GLACIER = Enum.Material.Glacier
local CLEAR = Enum.Material.Ice
local POWDER = Enum.Material.Snow
local NEON = Enum.Material.Neon

local part, ghost = Kit.part, IceShapes.ghost

-- Rings of towers around the middle. Degrees count from the landing zone; `gap` leaves room for
-- the cave.
type Ring = { radius: number, gap: number, step: number, count: number, low: number, high: number }
local RINGS: { Ring } = {
	{ radius = 110, gap = 33, step = 17, count = 4, low = 40, high = 66 },
	{ radius = 82, gap = 42, step = 22, count = 3, low = 84, high = 112 },
	{ radius = 46, gap = 20, step = 42, count = 3, low = 128, high = 150 },
}

-- Tower with a sharp roof and lights in its front; `frame` stands on the ground. Returns the group
-- of its parts. `look` is its finished shape, 30 wide and 100 high unless it is the spire.
local function buildTower(
	parent: Instance,
	look: string,
	frame: CFrame,
	width: number,
	height: number,
	index: number
): Model
	local wide = width / 30
	local size = if look == "ice_spire" then Vector3.one else Vector3.new(wide, height / 100, wide)
	local root = Kit.look(parent, look, frame, size)
	local tint = if index % 3 == 0 then DEEP elseif index % 3 == 1 then ICE else PALE
	local body = CFrame.new(0, height / 2 - 3, 0)
	part(root, Vector3.new(width, height + 6, width * 0.84), frame * body, tint, GLACIER)
	local top = frame * CFrame.new(0, height, 0)
	ghost(part(root, Vector3.new(width + 2, 3, width * 0.84 + 2), top, SNOW, POWDER))
	local roof = if index % 2 == 0 then PALE else ICE
	IceShapes.spike(root, top, width * 0.82, height * 0.62, roof, CLEAR)
	local glow = if index % 4 == 0 then VIOLET else CYAN
	local front = -width * 0.42 - 0.1
	for i = -1, 1, 2 do
		local tall = height * (if i < 0 then 0.34 else 0.22)
		local slit = frame * CFrame.new(i * width * 0.2, height * 0.66, front)
		ghost(part(root, Vector3.new(1.8, tall, 0.5), slit, glow, NEON))
	end
	return root
end

local function buildRings(parent: Instance, middle: Vector3, rng: Random)
	local index = 0
	for _, ring in RINGS do
		local width = 2 * ring.radius * math.tan(math.rad(ring.step) / 2) + 4
		for _, side in { -1, 1 } do
			for i = 0, ring.count - 1 do
				index += 1
				local angle = side * math.rad(ring.gap + i * ring.step)
				-- Turned by half a circle, because the landing zone lies towards +Z.
				local frame = CFrame.new(middle)
					* CFrame.Angles(0, math.pi + angle, 0)
					* CFrame.new(0, 0, -ring.radius)
				buildTower(
					parent,
					if index % 2 == 0 then "ice_tower2" else "ice_tower1",
					frame,
					math.min(width, 38),
					rng:NextNumber(ring.low, ring.high),
					index
				)
			end
		end
	end
	-- The spire, with a crystal floating above it.
	local look = CFrame.new(middle) * CFrame.Angles(0, math.pi, 0)
	local root = buildTower(parent, "ice_spire", look, 50, 158, 2)
	for i = 1, 4 do
		local corner = look
			* CFrame.Angles(0, (i + 0.5) * math.pi / 2, 0)
			* CFrame.new(0, 150, -30)
			* CFrame.Angles(-0.1, 0, 0)
		IceShapes.spike(root, corner, 14, 62, DEEP, GLACIER)
	end
	local heart = look * CFrame.new(0, 282, 0)
	local upper = IceShapes.spike(root, heart, 15, 22, CYAN, NEON)
	local lower = IceShapes.spike(root, heart * CFrame.Angles(math.pi, 0, 0), 15, 14, VIOLET, NEON)
	for _, list in { upper, lower } do
		for _, p in list do
			ghost(p)
		end
	end
	Kit.ring(root, heart.Position, 19, 20, 0.8, 1.4, PALE, NEON)
	Kit.light(upper[1], CYAN, 60, 4)
end

-- Rib of ice around the cave at a depth `z`; `wide` and `tall` are its inner size.
local function buildRib(
	root: Instance,
	z: number,
	wide: number,
	tall: number,
	thick: number,
	tint: Color3
)
	local origin = IceMap.ORIGIN + Vector3.new(0, 0, z)
	local pieces = 8
	local function point(i: number): Vector3
		local angle = math.pi * i / pieces
		local x, y = -math.cos(angle) * (wide + thick / 2), math.sin(angle) * (tall + thick / 2)
		return origin + Vector3.new(x, y, 0)
	end
	for i = 1, pieces do
		local a, b = point(i - 1), point(i)
		local reach = (b - a).Unit * thick * 0.2
		local rib = Kit.beam(root, a - reach, b + reach, thick, tint, GLACIER)
		rib.Size = Vector3.new(16, thick, rib.Size.Z)
	end
end

-- On the clients it is the mouth of a frost giant with a helmet.
local function buildCave(parent: Instance, rng: Random)
	local cave, origin = IceMap.CAVE, IceMap.ORIGIN
	local front = CFrame.new(origin + Vector3.new(0, 0, cave.front)) * CFrame.Angles(0, math.pi, 0)
	local root = Kit.look(parent, "ice_cave", front)
	local depth = cave.front - cave.back
	local centre = (cave.front + cave.back) / 2
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new(origin + Vector3.new(x, y, z))
	end
	for i = 0, 3 do
		local z = cave.front - 8 - i * 15
		local tint = if i % 2 == 0 then ICE else DEEP
		buildRib(root, z, cave.half - i, cave.height - i * 2, 13 - i, tint)
		-- Light between the ribs.
		if i > 0 then
			for _, side in { -1, 1 } do
				local vein = at(side * (cave.half - 0.6), 9, z + 7.6)
				local glow = if i == 2 then VIOLET else CYAN
				ghost(part(root, Vector3.new(1, 18, 1.2), vein, glow, NEON))
			end
		end
	end
	-- Mass around the ribs: sides, top and back.
	for _, side in { -1, 1 } do
		part(root, Vector3.new(16, 60, depth - 6), at(side * 47, 27, centre - 3), DEEP, GLACIER)
		local shoulder = at(side * 41, 0, cave.front - 14)
			* CFrame.Angles(0, side * 0.3, side * -0.06)
		IceShapes.spike(root, shoulder, 24, 104, PALE, CLEAR)
	end
	part(root, Vector3.new(106, 34, depth - 8), at(0, 82, centre - 4), ICE, GLACIER)
	part(root, Vector3.new(80, 72, 8), at(0, 33, cave.back - 3), DEEP, GLACIER)
	ghost(part(root, Vector3.new(110, 5, depth - 4), at(0, 100, centre - 4), SNOW, POWDER))
	for i = -2, 2 do
		local tall = 58 - math.abs(i) * 11
		IceShapes.spike(
			root,
			at(i * 19, 99, cave.front - 20),
			20,
			tall,
			if i % 2 == 0 then PALE else ICE,
			CLEAR
		)
	end
	-- Icicles like teeth.
	for i = -4, 4 do
		local x = i * 6
		local y = cave.height * math.sqrt(1 - (x / (cave.half + 1)) ^ 2) + 2
		local length = 13 - math.abs(i) * 1.6 + rng:NextNumber(0, 4)
		IceShapes.icicle(root, origin + Vector3.new(x, y, cave.front - 3), length, 3.4, i)
	end
	ghost(part(parent, Vector3.new(cave.half * 2, 0.2, depth), at(0, 0.04, centre), ICE, CLEAR))

	-- The sleeping giant, its tusks have already broken through the ice.
	local bed = at(0, 0, cave.back + 23) * CFrame.Angles(0, math.pi, 0)
	IceShapes.mammoth(parent, bed * CFrame.new(0, 2, 0), 1.5)
	local size = Vector3.new(30, 38, 37)
	local block = part(parent, size, bed * CFrame.new(0, 18, 0), ICE, Enum.Material.Glass)
	block.Transparency = 0.62
	block.Reflectance = 0.06
	block.CastShadow = false
	for i = 0, 1 do
		local glow = ghost(
			part(root, Vector3.new(30, 1, 0.6), at(0, 2 + i * 36, cave.back + 1.6), CYAN, NEON)
		)
		if i == 1 then
			Kit.light(glow, CYAN, 60, 3)
		end
	end
	local lamp = ghost(part(root, Vector3.one, at(0, 30, cave.front - 16), CYAN))
	lamp.Transparency = 1
	Kit.light(lamp, VIOLET, 60, 2.4)
	Kit.emitter(lamp, {
		Name = "Frost",
		Texture = Kit.SPARKLE,
		Rate = 12,
		Lifetime = NumberRange.new(3, 6),
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, -1.5, 0),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(0.9, 0),
		Color = ColorSequence.new(SNOW, CYAN),
	})
end

function IceFortress.build(root: Instance)
	local rng = Random.new(8)
	buildRings(root, IceMap.ORIGIN + IceMap.FORTRESS.at, rng)
	buildCave(root, rng)
end

return IceFortress
