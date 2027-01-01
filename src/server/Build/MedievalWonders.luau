--!strict
-- What makes the medieval planet rich: a dragon on a crag behind the rim, far castles, golden lions
-- at the drawbridge, the round table, a camp, archery targets, racks full of arms and sheep.
-- What looks somewhere looks along -Z of its frame; every frame stands on the ground.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DetailKit = require(script.Parent.DetailKit)
local Kit = require(script.Parent.Kit)
local MedievalMap = require(ReplicatedStorage.Shared.Util.MedievalMap)
local MedievalShapes = require(script.Parent.MedievalShapes)
local WonderShapes = require(script.Parent.WonderShapes)

local MedievalWonders = {}

local rgb = Color3.fromRGB
local STONE, STONE_DARK = MedievalShapes.STONE, MedievalShapes.STONE_DARK
local STONE_PALE, IRON = MedievalShapes.STONE_PALE, MedievalShapes.IRON
local WOOD, WOOD_DARK = MedievalShapes.WOOD, MedievalShapes.WOOD_DARK
local RED, BLUE, GOLD = MedievalShapes.RED, MedievalShapes.BLUE, MedievalShapes.GOLD
local STRAW, WARM, MAGIC = MedievalShapes.STRAW, MedievalShapes.WARM, MedievalShapes.MAGIC
local GREEN = MedievalShapes.GREEN
local SCALES, SCALES_DARK = rgb(196, 40, 56), rgb(122, 26, 58)
local BELLY, WING = rgb(255, 178, 74), rgb(240, 104, 44)
local ROCK, FAR = rgb(112, 108, 120), rgb(126, 142, 172)
local WHITE = rgb(255, 250, 238)
local ROYAL, FEY = rgb(92, 50, 190), rgb(120, 255, 170)

local COBBLE = Enum.Material.Cobblestone
local PLANKS = Enum.Material.WoodPlanks
local TIMBER = Enum.Material.Wood
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local ROUGH = Enum.Material.Slate
local GRASS = Enum.Material.Grass

local DRAGON_ANGLE, DRAGON_FAR = 40.9, MedievalMap.RADIUS + 66 -- MedievalPlanet leaves a gap there
local CRAG = 98 -- height of its rock

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost = MedievalShapes.ghost

local function smoke(at: Instance, rate: number, size: number, speed: number, tint: Color3)
	Kit.emitter(at, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = rate,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(speed * 0.6, speed),
		SpreadAngle = Vector2.new(10, 10),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(size, size * 3.4),
		Transparency = NumberSequence.new(0.55, 1),
		Color = ColorSequence.new(tint),
		LightInfluence = 0.6,
	})
end
MedievalWonders.smoke = smoke

-- About 90 studs high with a span of 150; it sits on its hind legs and spreads its wings.
local function dragon(root: Instance, frame: CFrame)
	root = Kit.look(root, "medieval_dragon", frame)
	local function box(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?): Part
		return trim(root, size, frame * at, color, material)
	end
	local function limb(from: Vector3, to: Vector3, thick: number, color: Color3)
		ghost(Kit.beam(root, frame * from, frame * to, thick, color))
	end
	box(V(26, 20, 26), CFrame.new(0, 9, 14), SCALES_DARK)
	local chest = CFrame.new(0, 24, 1) * CFrame.Angles(0.7, 0, 0)
	box(V(21, 20, 32), chest, SCALES)
	for i = -1, 1 do
		-- Plates of its belly.
		box(V(15 - math.abs(i) * 2, 3, 8.6), chest * CFrame.new(0, -9.6, i * 9.4), BELLY)
	end
	local neck = { V(0, 32, -9), V(0, 48, -18), V(0, 62, -15), V(0, 73, -21) }
	for i = 2, #neck do
		limb(neck[i - 1], neck[i] + (neck[i] - neck[i - 1]) * 0.15, 13.5 - i * 1.8, SCALES)
	end
	-- Head with an open mouth.
	box(V(11, 9, 14), CFrame.new(0, 76, -28), SCALES)
	box(V(8, 5, 13), CFrame.new(0, 75, -40), SCALES)
	box(V(7, 2.4, 15), CFrame.new(0, 68, -37) * CFrame.Angles(-0.3, 0, 0), SCALES_DARK)
	local fire = box(V(5, 2.4, 11), CFrame.new(0, 71.4, -36), WARM, NEON)
	smoke(fire, 4, 4, 9, rgb(70, 60, 66))
	Kit.emitter(fire, {
		Name = "Embers",
		Texture = Kit.FIRE,
		Rate = 7,
		Lifetime = NumberRange.new(0.8, 1.6),
		Speed = NumberRange.new(10, 18),
		EmissionDirection = Enum.NormalId.Front,
		SpreadAngle = Vector2.new(14, 14),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(5, 0.6),
		Color = ColorSequence.new(rgb(255, 220, 120), rgb(255, 80, 20)),
	})
	-- Points along its back, larger towards the middle.
	for i, at in
		{ V(0, 74, -13), V(0, 62, -8), V(0, 50, -9), V(0, 40, 2), V(0, 30, 12), V(0, 20, 24) }
	do
		local size = 5 + math.min(i, 7 - i) * 0.9
		box(V(1.6, size, size), CFrame.new(at) * CFrame.Angles(0.8, 0, 0), BELLY)
	end
	for _, side in { -1, 1 } do
		box(V(1, 2.6, 4), CFrame.new(side * 5.4, 77.6, -31), rgb(255, 226, 90), NEON)
		limb(V(side * 4, 79, -24), V(side * 10, 91, -10), 2.6, WHITE)
		-- Legs with claws.
		limb(V(side * 9, 30, -8), V(side * 13, 14, -19), 6, SCALES)
		limb(V(side * 13, 16, -18), V(side * 11, 1, -22), 5, SCALES_DARK)
		box(V(8, 3, 9), CFrame.new(side * 11, 1.4, -25), BELLY)
		box(V(10, 5, 15), CFrame.new(side * 14, 2.4, 2), SCALES_DARK)
		-- Wing.
		local shoulder, elbow = V(side * 9, 34, 4), V(side * 30, 74, 10)
		local tips = { V(side * 76, 66, 4), V(side * 64, 34, 10), V(side * 42, 16, 16) }
		limb(shoulder, elbow, 4.6, SCALES_DARK)
		local last = V(side * 12, 16, 14)
		for i = #tips, 1, -1 do
			limb(elbow, tips[i], 2.2, SCALES_DARK)
			local tint = if i == 2 then WING:Lerp(SCALES, 0.35) else WING
			local a, b, c = frame * elbow, frame * tips[i], frame * last
			WonderShapes.triangle(root, a, b, c, 0.8, tint)
			last = tips[i]
		end
	end
	local tail = { V(0, 8, 24), V(16, 3, 36), V(34, -4, 30), V(44, -14, 12), V(45, -24, -8) }
	for i = 2, #tail do
		limb(tail[i - 1], tail[i], 11 - i * 1.7, if i % 2 == 0 then SCALES else SCALES_DARK)
	end
	box(V(2, 9, 9), CFrame.new(tail[#tail]) * CFrame.Angles(0.8, 0, 0), BELLY)
end

-- The dragon on its rock, with the gold it has collected.
local function buildDragon(root: Instance)
	local frame = WonderShapes.outside(MedievalMap.ORIGIN, DRAGON_ANGLE, DRAGON_FAR)
	-- It looks to the rockets.
	local target = MedievalMap.ORIGIN + MedievalMap.LANDING
	local look = CFrame.lookAt(frame.Position, V(target.X, frame.Position.Y, target.Z))
	local crag = Kit.look(root, "medieval_crag", look)
	for i = 0, 3 do
		local wide = 104 - i * 13
		local at = look * CFrame.new(i % 2 * 4 - 2, CRAG * (i + 0.5) / 4 - 6 + i * 2, 4)
		local turned = at * CFrame.Angles(0, i * 0.5, 0)
		part(crag, V(wide, CRAG / 4 + 4, wide * 0.8), turned, ROCK:Lerp(STONE, i * 0.16), ROUGH)
	end
	for _, side in { -1, 1 } do
		local slab = look * CFrame.new(side * 40, 34, -22) * CFrame.Angles(0.1, 0.5, side * 0.2)
		part(crag, V(24, 84, 22), slab, ROCK, ROUGH)
		MedievalShapes.pine(root, look * V(side * 48, 70, -20), 30, side)
	end
	local top = look * CFrame.new(0, CRAG, 0)
	dragon(root, top)
	for i = 0, 4 do
		local at = top * CFrame.new(i * 9 - 18, 1.6, -31 + i % 2 * 3) * CFrame.Angles(0.2, i, 0.2)
		trim(crag, V(7, 4 + i % 3 * 1.6, 6), at, GOLD, METAL)
	end
	trim(crag, V(3, 3, 3), top * CFrame.new(-6, 5, -32) * CFrame.Angles(0.7, 0.6, 0), MAGIC, NEON)
end

-- Blue mountains far away, some with a castle on them.
local function buildHorizon(root: Instance)
	for i, place in
		{
			{ 19, 170, 150 },
			{ 66, 150, 128 },
			{ 88, 140, 104 },
			{ 118, 130, 118 },
			{ -28, 170, 160 },
			{ -58, 150, 120 },
			{ -84, 140, 140 },
			{ -122, 130, 110 },
		}
	do
		local at = WonderShapes.outside(MedievalMap.ORIGIN, place[1], MedievalMap.RADIUS + place[2])
		local height = place[3]
		local foot = at * CFrame.new(0, -10, 0) * CFrame.Angles(0, i, 0)
		local tint = FAR:Lerp(ROCK, i % 3 * 0.25)
		local size = V(height * 1.3, height + 10, height * 1.3) / 100
		local mountain = Kit.look(root, "medieval_mountain", foot, size)
		WonderShapes.peak(mountain, foot, height * 1.3, height + 10, tint, ROUGH)
		if i % 3 == 0 then
			-- Towers in front of it.
			for k = -1, 1 do
				local high = height * (0.72 + (1 - math.abs(k)) * 0.3)
				local tower = at * CFrame.new(k * 17, 0, -46)
				local spire = Kit.look(root, "medieval_spire", tower, V(0.75, high / 80, 0.75))
				trim(spire, V(12, high, 12), tower * CFrame.new(0, high / 2, 0), STONE, COBBLE)
				local roof = tower * CFrame.new(0, high, 0)
				WonderShapes.peak(spire, roof, 17, 26, if k == 0 then RED else BLUE, ROUGH)
			end
		end
	end
end

-- Sitting lion of gold.
function MedievalWonders.lion(root: Instance, frame: CFrame)
	local lion = Kit.look(root, "medieval_lion", frame)
	part(lion, V(8, 6, 11), frame * CFrame.new(0, 3, 0), STONE_DARK, COBBLE)
	trim(lion, V(9, 1.2, 12), frame * CFrame.new(0, 6.2, 0), STONE_PALE, COBBLE)
	local body = frame * CFrame.new(0, 10.6, 0.8) * CFrame.Angles(0.5, 0, 0)
	trim(lion, V(5, 6, 8), body, GOLD, METAL)
	trim(lion, V(5.4, 5, 2), frame * CFrame.new(0, 8.6, -3.6), GOLD, METAL)
	trim(lion, V(7, 7.4, 4), frame * CFrame.new(0, 15.4, -2), rgb(226, 140, 40), METAL)
	trim(lion, V(4.4, 4.4, 4), frame * CFrame.new(0, 15.2, -4), GOLD, METAL)
	trim(lion, V(3.4, 0.8, 0.4), frame * CFrame.new(0, 16, -6.1), MAGIC, NEON)
end

-- Two of them sit at both sides of the drawbridge.
local function buildLions(root: Instance)
	for _, side in { -1, 1 } do
		local at = MedievalMap.ORIGIN + MedievalMap.CASTLE.at + V(side * 18, 0, 131)
		MedievalWonders.lion(root, CFrame.new(at) * CFrame.Angles(0, math.pi, 0))
	end
end

-- Pennants between the towers of the first gate.
local function buildPennants(root: Instance)
	local gate = MedievalMap.GATE
	local left = MedievalMap.ORIGIN + gate.at + V(-gate.half + 5, gate.height - 1, 3)
	local right = left + V(gate.half * 2 - 10, 0, 0)
	local tints = { RED, GOLD, BLUE, WHITE }
	local last = left
	for i = 1, 8 do
		local share = i / 8
		local point = left:Lerp(right, share) + V(0, 14 * share * (1 - share), 0)
		ghost(Kit.beam(root, last, point, 0.3, WOOD_DARK))
		local at = CFrame.new((last + point) / 2 - V(0, 1.2, 0)) * CFrame.Angles(0, 0, math.pi / 4)
		trim(root, V(3, 3, 0.2), at, tints[i % #tints + 1], Enum.Material.Fabric)
		last = point
	end
end

function MedievalWonders.roundTable(root: Instance, frame: CFrame)
	root = Kit.look(root, "medieval_table", frame)
	disc(root, 12, 0.6, frame * V(0, 0.2, 0), STONE_PALE, COBBLE)
	disc(root, 3, 4, frame * V(0, 2.4, 0), WOOD_DARK, TIMBER)
	disc(root, 7.6, 1.2, frame * V(0, 5, 0), WOOD, PLANKS)
	ghost(disc(root, 7.8, 0.5, frame * V(0, 5, 0), GOLD, METAL))
	ghost(disc(root, 2.8, 0.3, frame * V(0, 5.6, 0), MAGIC, NEON))
	for i = 0, 7 do
		local seat = frame * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 0, -10)
		-- One chair for the king.
		local high = if i == 0 then 9 else 5.4
		trim(root, V(3, 3, 2.6), seat * CFrame.new(0, 1.9, 0), WOOD_DARK, TIMBER)
		local tint = if i == 0 then GOLD elseif i % 2 == 0 then RED else BLUE
		trim(root, V(3, high, 0.6), seat * CFrame.new(0, high / 2 + 0.4, -1.4), tint)
		if i % 2 == 1 then
			local cup = seat * CFrame.new(0, 6.3, 4)
			trim(root, V(0.9, 1.5, 0.9), cup, GOLD, METAL)
		end
	end
end

function MedievalWonders.camp(root: Instance, frame: CFrame)
	root = Kit.look(root, "medieval_camp", frame)
	for i = 0, 5 do
		local stone = frame * CFrame.Angles(0, i * 1.05, 0) * CFrame.new(0, 0.6, -3)
		part(root, V(2, 1.6, 1.6), stone, STONE_DARK, ROUGH)
	end
	for i = 0, 1 do
		local log = frame * CFrame.new(0, 1, 0) * CFrame.Angles(0.2, i * 1.5, 0)
		trim(root, V(1, 1, 5), log, WOOD_DARK, TIMBER)
		local bench = frame * CFrame.Angles(0, i * 2.4 + 0.5, 0) * CFrame.new(0, 1, -6)
		Kit.tube(root, 6, 1, bench, WOOD, TIMBER)
	end
	MedievalShapes.fire(trim(root, V(1.6, 2.4, 1.6), frame * CFrame.new(0, 2.6, 0), WARM, NEON))
	for i = 0, 2 do
		-- Three poles carry the kettle.
		local foot = frame * CFrame.Angles(0, i * 2.1, 0) * V(0, 0, -3.8)
		ghost(Kit.beam(root, foot, frame * V(0, 10, 0), 0.5, WOOD_DARK, TIMBER))
	end
	trim(root, V(2.8, 2.4, 2.8), frame * CFrame.new(0, 5.6, 0), IRON, METAL)
	trim(root, V(2.3, 0.3, 2.3), frame * CFrame.new(0, 6.8, 0), GREEN, NEON)
end

-- Three targets of straw; somebody has already practised.
function MedievalWonders.targets(root: Instance, frame: CFrame)
	root = Kit.look(root, "medieval_targets", frame)
	for i = -1, 1 do
		local stand = frame * CFrame.new(i * 8, 0, math.abs(i) * 2) * CFrame.Angles(0, i * -0.25, 0)
		local plate = stand * CFrame.new(0, 5, 0) * CFrame.Angles(0.14, math.pi / 2, 0)
		Kit.tube(root, 1.4, 3.6, plate, STRAW, GRASS)
		for k, tint in { WHITE, BLUE, RED } do
			ghost(Kit.tube(root, 1.5 + k * 0.1, 3.4 - k * 0.8, plate, tint))
		end
		part(root, V(0.8, 6, 0.8), stand * CFrame.new(-2.4, 2.8, 1), WOOD_DARK, TIMBER)
		part(root, V(0.8, 6, 0.8), stand * CFrame.new(2.4, 2.8, 1), WOOD_DARK, TIMBER)
		local arrow = stand * CFrame.new(i * 0.9, 5.4 + i * 0.8, -2) * CFrame.Angles(0.1, 0.2, 0)
		trim(root, V(0.3, 0.3, 3.4), arrow, WOOD, TIMBER)
		trim(root, V(0.9, 0.9, 0.8), arrow * CFrame.new(0, 0, -1.6), RED)
	end
end

function MedievalWonders.rack(root: Instance, frame: CFrame)
	root = Kit.look(root, "medieval_rack", frame)
	for _, x in { -6, 6 } do
		part(root, V(1, 7, 1), frame * CFrame.new(x, 3.5, 0), WOOD_DARK, TIMBER)
	end
	for _, y in { 2, 6 } do
		part(root, V(13, 0.8, 1), frame * CFrame.new(0, y, 0), WOOD, TIMBER)
	end
	for i = -1, 1 do
		local shield = frame * CFrame.new(i * 4, 3.4, -1) * CFrame.Angles(0.16, 0, 0)
		trim(root, V(3, 3.6, 0.5), shield, if i == 0 then GOLD else if i < 0 then RED else BLUE)
		trim(root, V(1.1, 1.1, 0.8), shield, IRON, METAL)
		local spear = frame * CFrame.new(i * 4 + 2, 5, 0.9) * CFrame.Angles(-0.1, 0, 0)
		trim(root, V(0.4, 10, 0.4), spear, WOOD_DARK, TIMBER)
		trim(root, V(0.9, 1.8, 0.4), spear * CFrame.new(0, 5.6, 0), STONE_PALE, METAL)
	end
end

function MedievalWonders.sheep(root: Instance, frame: CFrame, index: number)
	root = Kit.look(root, "medieval_sheep", frame)
	local wool = if index % 4 == 0 then rgb(70, 62, 66) else WHITE
	trim(root, V(3.6, 3, 5), frame * CFrame.new(0, 3, 0), wool, Enum.Material.Fabric)
	-- Some of them eat.
	local head = frame * CFrame.new(0, if index % 2 == 0 then 1.6 else 4, -3.2)
	trim(root, V(1.6, 1.9, 2), head, rgb(62, 52, 56))
	trim(root, V(3, 0.6, 0.8), head * CFrame.new(0, 0.6, 0.4), rgb(62, 52, 56))
	for _, z in { -1.4, 1.4 } do
		trim(root, V(2.6, 1.6, 0.8), frame * CFrame.new(0, 0.8, z), rgb(62, 52, 56))
	end
end

-- Smoke over the roof of a house of this height, see MedievalShapes.house.
function MedievalWonders.chimney(root: Instance, frame: CFrame, height: number)
	local mouth = trim(root, V(2.4, 0.4, 2.4), frame * CFrame.new(5, height * 1.157, 5), Kit.DARK)
	smoke(mouth, 2, 2, 6, rgb(214, 210, 214))
end

-- Crooked tower of a wizard; crystals float around it.
function MedievalWonders.wizard(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_wizard", frame, V(1, height / 62, 1))
	disc(root, 9, height * 0.55, frame * V(0, height * 0.275, 0), STONE, COBBLE)
	part(root, V(18, height * 0.17, 18), frame * CFrame.new(-1, height * 0.63, 0), WHITE)
	disc(root, 11.6, height * 0.16, frame * V(-1.4, height * 0.79, 0), ROYAL)
	disc(root, 6, height * 0.2, frame * V(-1, height * 0.96, 0), ROYAL)
	local kettle = trim(root, V(3.6, 4, 3.6), frame * CFrame.new(-7.4, 3.6, -9), IRON, METAL)
	DetailKit.sparkle(kettle, FEY, WHITE, 1.2, 6, 5, -1, 20)
	Kit.light(kettle, FEY, 18, 1)
	for _, at in { V(-12.7, 23, -5), V(-11.3, 35, -8), V(13.9, 18, -7) } do
		local crystal = trim(root, V(2, 6, 2), frame * CFrame.new(at), MAGIC, NEON)
		DetailKit.sparkle(crystal, MAGIC, WHITE, 1, 3, 3, 1, 180)
	end
	local lamp = trim(root, Vector3.one, frame * CFrame.new(0, height * 0.64, -11), MAGIC)
	lamp.Transparency = 1
	Kit.light(lamp, MAGIC, 30, 1.4)
end

-- Helmet that a giant has lost; something still looks out of it.
function MedievalWonders.helm(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_helm", frame, V(1, height / 22, 1))
	disc(root, 11.5, height * 0.55, frame * V(0, height * 0.275, 0), IRON, METAL)
	disc(root, 8.5, height * 0.25, frame * V(0, height * 0.67, 0), IRON, METAL)
	local eyes = trim(root, V(8, 2, 1), frame * CFrame.new(0, height * 0.5, -11), MAGIC, NEON)
	Kit.light(eyes, MAGIC, 24, 1.4)
end

-- Treasure chest with teeth and a long tongue.
function MedievalWonders.mimic(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_mimic", frame, V(1, height / 18, 1))
	part(root, V(18, 8.4, 12), frame * CFrame.new(0, 4.2, 1), WOOD, PLANKS)
	local lid = frame * CFrame.new(0, 14.6, 2.4) * CFrame.Angles(0.63, 0, 0)
	part(root, V(18, 6, 12), lid, WOOD_DARK, PLANKS)
	trim(root, V(5, 2, 11), frame * CFrame.new(1.6, 2, -10), RED)
	local gold = trim(root, V(14, 1, 8), frame * CFrame.new(0, 9, 1), GOLD, METAL)
	DetailKit.sparkle(gold, GOLD, WHITE, 1.3, 7, 6, 2, 50)
	Kit.light(gold, WARM, 24, 1.4)
end

function MedievalWonders.build(root: Instance)
	buildDragon(root)
	buildHorizon(root)
	buildLions(root)
	buildPennants(root)
end

return table.freeze(MedievalWonders)
