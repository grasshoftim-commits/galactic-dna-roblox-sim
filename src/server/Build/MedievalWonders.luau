--!strict
-- What makes the medieval planet rich: a castle on a crag behind the rim, far castles, torches
-- at the drawbridge, the round table, a camp, archery targets and racks full of arms.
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

local CRAG_ANGLE, CRAG_FAR = 40.9, MedievalMap.RADIUS + 66 -- MedievalPlanet leaves a gap there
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

-- Slim tower of a far castle, `high` studs up to its roof.
local function buildSpire(root: Instance, foot: CFrame, high: number, tint: Color3)
	local spire = Kit.look(root, "medieval_spire", foot, V(0.75, high / 80, 0.75))
	trim(spire, V(12, high, 12), foot * CFrame.new(0, high / 2, 0), STONE, COBBLE)
	WonderShapes.peak(spire, foot * CFrame.new(0, high, 0), 17, 26, tint, ROUGH)
end

-- Castle of the robber barons on a lonely rock, with the gold they have collected.
local function buildCrag(root: Instance)
	local frame = WonderShapes.outside(MedievalMap.ORIGIN, CRAG_ANGLE, CRAG_FAR)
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
	local top = look * CFrame.new(0, CRAG - 1, 0)
	for k = -1, 1 do
		local tower = top * CFrame.new(k * 21, 0, 6 - math.abs(k) * 6)
		buildSpire(root, tower, if k == 0 then 62 else 40, if k == 0 then RED else BLUE)
	end
	for i = 0, 4 do
		local at = top * CFrame.new(i * 9 - 18, 2.6, -31 + i % 2 * 3) * CFrame.Angles(0.2, i, 0.2)
		trim(crag, V(7, 4 + i % 3 * 1.6, 6), at, GOLD, METAL)
	end
	trim(crag, V(3, 3, 3), top * CFrame.new(-6, 6, -32) * CFrame.Angles(0.7, 0.6, 0), MAGIC, NEON)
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
				buildSpire(root, tower, high, if k == 0 then RED else BLUE)
			end
		end
	end
end

-- Two torches burn at both sides of the drawbridge.
local function buildTorches(root: Instance)
	for _, side in { -1, 1 } do
		local at = MedievalMap.ORIGIN + MedievalMap.CASTLE.at + V(side * 18, 0, 131)
		MedievalShapes.torch(root, CFrame.new(at), 11, true)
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

-- Helmet that a giant has lost; light still shines out of it.
function MedievalWonders.helm(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_helm", frame, V(1, height / 22, 1))
	disc(root, 11.5, height * 0.55, frame * V(0, height * 0.275, 0), IRON, METAL)
	disc(root, 8.5, height * 0.25, frame * V(0, height * 0.67, 0), IRON, METAL)
	local eyes = trim(root, V(8, 2, 1), frame * CFrame.new(0, height * 0.5, -11), MAGIC, NEON)
	Kit.light(eyes, MAGIC, 24, 1.4)
end

function MedievalWonders.build(root: Instance)
	buildCrag(root)
	buildHorizon(root)
	buildTorches(root)
	buildPennants(root)
end

return table.freeze(MedievalWonders)
