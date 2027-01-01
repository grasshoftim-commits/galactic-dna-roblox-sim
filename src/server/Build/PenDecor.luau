--!strict
-- What every level adds to the enclosure, on top of the looks in Pen: each upgrade brings one thing
-- more, and everything from before stays.
-- `front` is the middle of the front glass on the ground, the cage reaches to +Z. Nothing here can
-- be bumped into, and large things stand at the edges, because the creatures roam everywhere else.
-- Nothing may hang above the middle: the largest creatures are much taller than the glass.

local Decor = require(script.Parent.Decor)
local Kit = require(script.Parent.Kit)

type Cage = {
	model: Model,
	front: CFrame,
	halfWidth: number,
	length: number,
	floor: number, -- height of the floor
	top: number, -- height of the glass
	color: Color3,
	tones: Kit.Tones,
}

local PenDecor = {}

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local SIDES = { -1, 1 }
local WHITE = Color3.new(1, 1, 1)
local MOSS = Color3.fromRGB(45, 130, 80)
local BARK = Color3.fromRGB(96, 70, 92)
local STONE = Color3.fromRGB(78, 80, 104)
local GOLD = Kit.GOLD

local function at(cage: Cage, x: number, y: number, z: number): CFrame
	return cage.front * CFrame.new(x, cage.floor + y, z)
end

-- Beds with alien plants in the four corners.
local function plants(cage: Cage)
	for index, side in SIDES do
		for row, z in { 3.6, cage.length - 3.6 } do
			local bed = at(cage, side * (cage.halfWidth - 3.4), 0, z)
			Kit.trim(cage.model, Vector3.new(4.6, 0.3, 4.6), bed * CFrame.new(0, 0.15, 0), MOSS)
			local tint = if (index + row) % 2 == 0 then cage.color else cage.tones.light
			Decor.plant(cage.model, bed, tint, 0.9)
		end
	end
end

-- Glowing crystals grow along the long sides.
local function crystals(cage: Cage)
	for _, side in SIDES do
		for index, share in { 0.2, 0.36, 0.64, 0.8 } do
			local foot = at(cage, side * (cage.halfWidth - 2.6), 0, cage.length * share)
			Kit.ellipsoid(cage.model, Vector3.new(3.4, 1.2, 4), foot, STONE)
			for i = -2, 2 do
				local height = 4.4 - math.abs(i) * 1.1
				local lean = CFrame.Angles(math.rad(i * 15), 0, math.rad(side * 10))
				local place = foot * CFrame.new(0, 0, i * 0.7) * lean * CFrame.new(0, height / 2, 0)
				local tint = if (i + index) % 2 == 0 then cage.color else cage.tones.cool
				local size = Vector3.new(0.75, height, 0.75)
				Kit.trim(cage.model, size, place * CFrame.Angles(0, 0.8, 0), tint, NEON)
			end
		end
	end
end

-- Long trough with glowing food at the back wall.
local function trough(cage: Cage)
	local middle = at(cage, 0, 0, cage.length - 2.6)
	Kit.trim(cage.model, Vector3.new(13, 1.1, 2.4), middle * CFrame.new(0, 0.55, 0), STONE, STEEL)
	Kit.trim(cage.model, Vector3.new(13.1, 0.16, 2.5), middle * CFrame.new(0, 0.9, 0), GOLD, STEEL)
	for i = -5, 5 do
		local ball = middle * CFrame.new(i * 1.1, 1.2, (i % 2 - 0.5) * 0.7)
		local tint = if i % 2 == 0 then cage.tones.light else cage.tones.warm
		Kit.ellipsoid(cage.model, Vector3.one * 0.9, ball, tint, NEON)
	end
	local sign = middle * CFrame.new(0, 3.4, 1.4)
	local plate = Kit.trim(cage.model, Vector3.new(6, 1.4, 0.2), sign, Kit.DARK, STEEL)
	Kit.text(plate, "🍖 FUTTER", WHITE)
end

-- Chains of lanterns along the long sides, outside the glass.
local function lanterns(cage: Cage)
	local tints = { cage.color, cage.tones.light, cage.tones.warm, cage.tones.cool }
	for row = 1, 4 do
		local side = if row % 2 == 0 then 1 else -1
		local from = if row > 2 then cage.length / 2 else 0
		local y = cage.top - cage.floor - 0.5
		local last: Vector3? = nil
		for i = 0, 8 do
			local share = i / 8
			local z = from + share * cage.length / 2
			local spot = at(cage, side * (cage.halfWidth + 0.9), y - 5.2 * share * (1 - share), z)
			if last then
				Kit.beam(cage.model, last, spot.Position, 0.1, Kit.DARK).CanCollide = false
			end
			last = spot.Position
			if i > 0 and i < 8 then
				local lamp = spot * CFrame.new(0, -0.45, 0)
				local tint = tints[(i + row) % #tints + 1]
				Kit.ellipsoid(cage.model, Vector3.new(0.7, 0.9, 0.7), lamp, tint, NEON)
			end
		end
	end
end

-- Trees with shining crowns in front of the rear corners.
local function trees(cage: Cage)
	for _, side in SIDES do
		local foot = at(cage, side * (cage.halfWidth - 3.6), 0, cage.length - 9)
		local top = foot * Vector3.new(-side * 0.8, 6, 0)
		Kit.beam(cage.model, foot.Position, top, 1, BARK).CanCollide = false
		for i = 0, 4 do
			local turn = CFrame.Angles(0, i * math.pi * 2 / 5, 0)
			local leaf = CFrame.new(top) * turn * CFrame.new(0, 0.4 + i % 2 * 0.7, -1.5)
			local tint = if i % 2 == 0 then MOSS else cage.tones.deep
			Kit.ellipsoid(cage.model, Vector3.new(2.9, 2, 2.9), leaf, tint)
			local fruit = leaf * CFrame.new(0, -1.1, -0.5)
			Kit.ellipsoid(cage.model, Vector3.one * 0.6, fruit, cage.tones.light, NEON)
		end
	end
end

-- Two flat ponds with a little fountain.
local function ponds(cage: Cage)
	for _, side in SIDES do
		local middle = at(cage, side * 13.5, 0, cage.length * 0.5).Position
		local rim = Kit.disc(cage.model, 3.9, 0.3, middle + Vector3.new(0, 0.15, 0), STONE)
		local water = Kit.disc(
			cage.model,
			3.4,
			0.3,
			middle + Vector3.new(0, 0.2, 0),
			Color3.fromRGB(60, 190, 255),
			NEON
		)
		for _, part in { rim, water } do
			part.CanCollide = false
			part.CastShadow = false
		end
		local spout = Instance.new("Attachment")
		spout.Parent = water
		spout.WorldCFrame = CFrame.new(middle + Vector3.new(0, 0.4, 0))
		Kit.emitter(spout, {
			Name = "Fountain",
			Texture = Kit.SPARKLE,
			Rate = 22,
			Lifetime = NumberRange.new(0.9, 1.1),
			Speed = NumberRange.new(10, 12),
			Acceleration = Vector3.new(0, -24, 0),
			SpreadAngle = Vector2.new(12, 12),
			LightEmission = 1,
			Size = NumberSequence.new(0.7, 0.2),
			Color = ColorSequence.new(WHITE, Color3.fromRGB(90, 200, 255)),
		})
	end
end

-- DNA columns inside, left and right of the door.
local function columns(cage: Cage)
	for _, side in SIDES do
		local foot = at(cage, side * 9.4, 0, 2.4).Position
		Kit.disc(cage.model, 1.5, 0.5, foot + Vector3.new(0, 0.25, 0), GOLD, STEEL).CanCollide =
			false
		local height = cage.top - cage.floor - 1.4
		local from = foot + Vector3.new(0, 0.5, 0)
		Kit.helix(cage.model, from, height, 0.9, 16, 0.26, cage.color, cage.tones.light)
	end
end

-- Diamonds that fly in a wide circle high around the enclosure.
local function diamonds(cage: Cage)
	local centre = at(cage, 0, cage.top - cage.floor + 9, cage.length / 2)
	Decor.spinning(cage.model, "Diamonds", centre, 0.25, function(model)
		local count = 14
		for i = 0, count - 1 do
			local turn = CFrame.Angles(0, i * math.pi * 2 / count, 0)
			local spot = centre * turn * CFrame.new(0, 0, 0.6 - cage.halfWidth)
			local turned = spot * CFrame.Angles(math.rad(45), 0, math.rad(45))
			local tint = if i % 2 == 0 then GOLD else cage.tones.light
			Kit.trim(model, Vector3.one * 1.3, turned, tint, NEON)
		end
	end)
end

-- Arches of light stand on both long sides.
local function arches(cage: Cage)
	local pieces = 8
	local wide = cage.length / 4
	for _, side in SIDES do
		for number = 0, 1 do
			local last: Vector3? = nil
			for i = 0, pieces do
				local angle = math.pi * i / pieces
				local z = wide * (1 + number * 2) - math.cos(angle) * (wide - 0.6)
				local y = cage.top - cage.floor + 1 + math.sin(angle) * 6.5
				local point = at(cage, side * (cage.halfWidth - 0.4), y, z).Position
				if last then
					local tint = if i % 2 == 0 then cage.color else GOLD
					local piece = Kit.beam(cage.model, last, point, 0.5, tint, NEON)
					piece.CanCollide = false
					piece.CanQuery = false
				end
				last = point
			end
		end
	end
end

-- The last level: a planet with rings shines above the entrance, framed by golden towers.
local function planet(cage: Cage)
	local centre = at(cage, 0, cage.top - cage.floor + 7, -3.2)
	Decor.spinning(cage.model, "Planet", centre, 0.7, function(model)
		Kit.ellipsoid(model, Vector3.one * 3.6, centre, cage.tones.deep, NEON)
		for i = 0, 5 do
			local tilt = math.rad(if i % 2 == 0 then 24 else -28)
			local spot = centre * CFrame.Angles(0, i * 1.05, tilt) * CFrame.new(1.5, 0, 0)
			Kit.ellipsoid(model, Vector3.new(0.9, 1.2, 1.5), spot, cage.tones.light, NEON)
		end
		local tilted = centre * CFrame.Angles(math.rad(20), 0, 0)
		for i = 0, 19 do
			local piece = tilted * CFrame.Angles(0, i * math.pi / 10, 0) * CFrame.new(0, 0, -3.2)
			Kit.trim(model, Vector3.new(1.1, 0.16, 0.5), piece, GOLD, NEON)
		end
	end)
	for _, side in SIDES do
		for _, z in { 0.4, cage.length - 0.4 } do
			local foot = at(cage, side * (cage.halfWidth - 0.6), cage.top - cage.floor + 1, z)
			Kit.trim(
				cage.model,
				Vector3.new(1.5, 3, 1.5),
				foot * CFrame.new(0, 1.5, 0),
				GOLD,
				STEEL
			)
			local gem = foot * CFrame.new(0, 3.9, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45))
			Kit.trim(cage.model, Vector3.one * 1.3, gem, cage.tones.light, GLASS)
			Kit.trim(cage.model, Vector3.one * 0.9, gem, cage.color, NEON)
		end
	end
end

-- In the order of the levels, beginning with level 2.
local STEPS = {
	plants,
	crystals,
	trough,
	lanterns,
	trees,
	ponds,
	columns,
	diamonds,
	arches,
	planet,
}

function PenDecor.build(
	model: Model,
	front: CFrame,
	level: number,
	measures: { width: number, length: number, floor: number, top: number },
	color: Color3
)
	local cage: Cage = {
		model = model,
		front = front,
		halfWidth = measures.width / 2,
		length = measures.length,
		floor = measures.floor,
		top = measures.top,
		color = color,
		tones = Kit.tones(color),
	}
	for index, step in STEPS do
		if level > index then
			step(cage)
		end
	end
end

return PenDecor
