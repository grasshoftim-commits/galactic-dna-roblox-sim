--!strict
-- What makes the dinosaur planet rich: living titans that look over the cliffs, flying lizards,
-- waterfalls, horsetails, ammonites, a dig, mud springs and old logs with giant dragonflies.
-- What looks somewhere looks along -Z of its frame; every frame stands on the ground.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DinoMap = require(ReplicatedStorage.Shared.Util.DinoMap)
local DinoShapes = require(script.Parent.DinoShapes)
local Kit = require(script.Parent.Kit)
local WildShapes = require(script.Parent.WildShapes)
local WonderShapes = require(script.Parent.WonderShapes)

local DinoWonders = {}

local rgb = Color3.fromRGB
local BONE, BONE_DARK = DinoShapes.BONE, DinoShapes.BONE_DARK
local RUST, CLAY, CREAM = DinoShapes.RUST, DinoShapes.CLAY, DinoShapes.CREAM
local BASALT, HOLE = DinoShapes.BASALT, DinoShapes.HOLE
local FERN, LIME, JADE = DinoShapes.FERN, DinoShapes.LIME, DinoShapes.JADE
local LAVA, AMBER = DinoShapes.LAVA, DinoShapes.AMBER
local WOOD, WOOD_DARK = rgb(150, 104, 62), rgb(92, 60, 44)
local WATER, FOAM = rgb(70, 180, 226), rgb(226, 248, 255)
local PEARL = rgb(120, 226, 220)

local CHALK, STONE = Enum.Material.Limestone, Enum.Material.Sandstone
local SLATE, SOIL = Enum.Material.Slate, Enum.Material.Ground
local GRASS, TIMBER = Enum.Material.LeafyGrass, Enum.Material.Wood
local PLANKS, NEON = Enum.Material.WoodPlanks, Enum.Material.Neon
local GLASS = Enum.Material.Glass

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, up = WildShapes.ghost, WildShapes.up

-- Living long-necked giant; its head is about 118 * `s` above the frame. `bend` moves the head
-- to one side.
local function titan(root: Instance, frame: CFrame, s: number, bend: number, skin: Color3)
	root = Kit.look(root, "dino_titan", frame, Vector3.one * s)
	local dark, pale = skin:Lerp(BASALT, 0.4), skin:Lerp(CREAM, 0.6)
	local function box(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?)
		trim(root, size * s, frame * (CFrame.new(at.Position * s) * at.Rotation), color, material)
	end
	local function limb(from: Vector3, to: Vector3, thick: number, color: Color3)
		ghost(Kit.beam(root, frame * (from * s), frame * (to * s), thick * s, color))
	end
	for _, x in { -9, 9 } do
		for _, z in { -12, 15 } do
			box(V(9, 40, 9), CFrame.new(x, 18, z), dark)
		end
	end
	box(V(28, 26, 44), CFrame.new(0, 46, 2), skin)
	box(V(24, 6, 38), CFrame.new(0, 32, 2), pale)
	box(V(20, 9, 30), CFrame.new(0, 61, 0), skin)
	for i = -1, 1 do
		-- Stripes over its back.
		box(V(20.6, 9.4, 4), CFrame.new(0, 61.2, i * 10), dark)
	end
	local neck = {
		V(0, 54, -16),
		V(bend * 0.2, 76, -30),
		V(bend * 0.6, 96, -36),
		V(bend, 112, -42),
	}
	for i = 2, #neck do
		local from, to = neck[i - 1], neck[i]
		limb(from, to + (to - from) * 0.12, 17 - i * 2.4, if i == 3 then dark else skin)
	end
	local head = CFrame.new(neck[4]) * CFrame.Angles(0, -bend * 0.02, 0)
	box(V(10, 9, 13), head * CFrame.new(0, 3, -4), skin)
	box(V(8, 5, 9), head * CFrame.new(0, 1, -13), pale)
	box(V(4, 5, 8), head * CFrame.new(0, 9, -3), dark)
	for _, side in { -1, 1 } do
		box(V(0.8, 2.6, 2.6), head * CFrame.new(side * 5, 4.4, -7), HOLE)
	end
	-- It eats.
	box(V(20, 1.2, 4), head * CFrame.new(3, -1.6, -16) * CFrame.Angles(0, 0.3, 0.2), LIME, GRASS)
	box(V(9, 1.4, 5), head * CFrame.new(-7, -2, -15) * CFrame.Angles(0, -0.5, 0.3), FERN, GRASS)
	limb(V(0, 48, 22), V(6, 34, 46), 12, skin)
	limb(V(6, 34, 46), V(18, 18, 70), 7, dark)
end

local function flyer(root: Instance, frame: CFrame, s: number, tint: Color3)
	root = Kit.look(root, "dino_flyer", frame, Vector3.one * s)
	local function box(size: Vector3, at: CFrame, color: Color3)
		trim(root, size * s, frame * (CFrame.new(at.Position * s) * at.Rotation), color)
	end
	box(V(4, 3.6, 12), CFrame.new(0, 0, 0), tint)
	box(V(2.4, 2.8, 7), CFrame.new(0, 1.4, -8) * CFrame.Angles(0.2, 0, 0), tint)
	box(V(1.2, 1.4, 9), CFrame.new(0, 2.2, -14.6) * CFrame.Angles(-0.1, 0, 0), AMBER)
	box(V(0.9, 2.4, 8), CFrame.new(0, 5, -5) * CFrame.Angles(-0.5, 0, 0), RUST)
	for _, side in { -1, 1 } do
		local function at(x: number, y: number, z: number): Vector3
			return frame * (V(side * x, y, z) * s)
		end
		local tip = at(30, 6, 5)
		WonderShapes.triangle(root, at(1.6, 0.6, -5), at(15, 7, -7), at(1.6, 0.4, 6), 0.7, RUST)
		WonderShapes.triangle(root, at(15, 7, -7), tip, at(1.6, 0.4, 6), 0.7, tint)
	end
end

local function buildHorizon(root: Instance)
	local origin = DinoMap.ORIGIN
	-- The herd behind the cliffs.
	local edge = DinoMap.RADIUS
	local function giant(degrees: number, far: number, turn: number): CFrame
		return WonderShapes.outside(origin, degrees, edge + far)
			* CFrame.Angles(0, math.rad(turn), 0)
	end
	titan(root, giant(56, 86, 12), 1.55, 14, rgb(92, 150, 128)) -- looks over the cliffs
	titan(root, giant(76, 90, 105), 1.15, -10, rgb(150, 128, 92)) -- walks along behind them
	titan(root, giant(-61, 88, -62), 1.45, -16, rgb(128, 112, 160)) -- has heard something

	for i, place in
		{
			{ at = V(-152, 122, -152), turn = 205, size = 1.5 },
			{ at = V(-107, 146, -203), turn = 190, size = 1.1 },
			{ at = V(190, 134, -76), turn = 140, size = 1.4 },
			{ at = V(122, 108, 76), turn = 120, size = 1 },
			{ at = V(-250, 138, 120), turn = 300, size = 1.3 },
			{ at = V(-216, 118, 160), turn = 285, size = 0.9 },
		}
	do
		local frame = CFrame.new(origin + place.at)
			* CFrame.Angles(0, math.rad(place.turn), 0)
			* CFrame.Angles(0.06, 0, if i % 2 == 0 then 0.2 else -0.16)
		flyer(root, frame, place.size, if i % 2 == 0 then CLAY else JADE)
	end

	-- Table mountains far away.
	for i, place in
		{
			{ 32, 190, 120 },
			{ 94, 150, 150 },
			{ 124, 140, 110 },
			{ 150, 160, 132 },
			{ -36, 190, 140 },
			{ -94, 150, 124 },
			{ -132, 150, 144 },
		}
	do
		local at = WonderShapes.outside(origin, place[1], edge + place[2])
		local height = place[3]
		local far = at * CFrame.Angles(0, i, 0)
		local mesa = Kit.look(root, "dino_mesa", far, V(1 - i % 2 * 0.1, height / 120, 1))
		for k = 0, 2 do
			local wide = 150 - k * 30 - i % 2 * 16
			local step = at
				* CFrame.new(k * 5, height * (k + 0.5) / 3 - 6, 0)
				* CFrame.Angles(0, i + k * 0.3, 0)
			local tint = ({ RUST, CLAY, CREAM })[k + 1]:Lerp(rgb(216, 160, 150), 0.45)
			trim(mesa, V(wide, height / 3 + 1, wide * 0.7), step, tint, STONE)
		end
	end
end

-- Water falls over both layers of the rim into a basin; `turn` looks from the middle outwards.
function DinoWonders.waterfall(
	root: Instance,
	turn: CFrame,
	radius: number,
	low: number,
	high: number
)
	local top = low + high - 3
	local upper = turn * CFrame.new(0, (low + top) / 2 - 2, -(radius - 7.4))
	trim(root, V(15, top - low + 2, 1.4), upper, WATER, GLASS)
	trim(root, V(5, top - low + 2, 1.8), upper * CFrame.new(-2, 0, 0), FOAM, NEON).Transparency =
		0.35
	local lower = turn * CFrame.new(0, low / 2 - 1, -(radius - 12.2))
	trim(root, V(18, low, 1.6), lower, WATER, GLASS)
	trim(root, V(6, low, 2), lower * CFrame.new(2.6, 0, 0), FOAM, NEON).Transparency = 0.35
	local pool = (turn * CFrame.new(0, 0, -(radius - 16))).Position
	ghost(disc(root, 13, 0.2, up(pool, 0.08), WATER, GLASS)).Reflectance = 0.15
	local spray = ghost(disc(root, 8, 0.2, up(pool, 0.2), FOAM, NEON))
	spray.Transparency = 0.5
	local mist = trim(root, V(10, 0.4, 6), CFrame.new(up(pool, 0.6)), FOAM)
	mist.Transparency = 1
	DinoShapes.smoke(mist, 5, 5, FOAM, 6)
end

-- Horsetails: jointed stalks with a cone on top.
function DinoWonders.horsetail(root: Instance, foot: Vector3, height: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_horsetail", frame, V(1, height / 34, 1))
	for i = 0, 3 do
		local out = if i == 0 then 0 else 4
		local angle = turn + i * 2.1
		local at = foot + V(math.sin(angle), 0, math.cos(angle)) * out
		local tall = height * (1 - i * 0.17)
		disc(root, 1.1, tall, up(at, tall / 2), if i % 2 == 0 then JADE else FERN, GRASS)
		for k = 1, 2 do
			local wide = 5.6 - k * 1.4 - i * 0.4
			ghost(disc(root, wide, 0.7, up(at, tall * (0.12 + k * 0.29)), LIME, GRASS))
		end
		local cone = CFrame.new(up(at, tall + 1.2)) * CFrame.Angles(0, i, 0)
		trim(root, V(2, 4, 2), cone, AMBER, if i == 0 then NEON else TIMBER)
	end
end

-- Giant snail shell of stone that stands on its edge; its chambers still shine.
function DinoWonders.ammonite(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "dino_ammonite", frame, Vector3.one * height / 20)
	part(
		root,
		V(13, 4, 9),
		frame * CFrame.new(0, 1.2, 0) * CFrame.Angles(0.1, 0.4, 0),
		BASALT,
		SLATE
	)
	local middle = frame * CFrame.new(0, height * 0.52, 0) * CFrame.Angles(0.12, 0, 0)
	local reach = height * 0.36
	for i = 0, 11 do
		-- Every piece is a little smaller and closer to the middle than the last one.
		local share = 0.86 ^ i
		local wide = height * 0.27 * share
		local at = middle * CFrame.Angles(0, 0, i * 0.68 + 0.6) * CFrame.new(0, reach * share, 0)
		local tint = if i % 2 == 0 then CREAM else CLAY
		part(root, V(wide * 1.25, wide, wide * 0.9 + 1), at, tint, CHALK)
	end
	for _, side in { -1, 1 } do
		local pearl = middle * CFrame.new(0, 0, side * 1.2) * CFrame.Angles(0, 0, 0.8)
		trim(root, V(3, 3, 1.4), pearl, PEARL, NEON)
	end
end

-- Researchers have dug here, half of a skeleton is still in the ground.
function DinoWonders.dig(root: Instance, frame: CFrame)
	root = Kit.look(root, "dino_dig", frame)
	trim(root, V(24, 0.2, 18), frame * CFrame.new(0, 0.02, 0), RUST:Lerp(BASALT, 0.4), SOIL)
	trim(root, V(20, 0.2, 14), frame * CFrame.new(0, 0.1, 0), CLAY, SOIL)
	for i = 0, 5 do
		local spine = frame * CFrame.new(i * 2.7 - 7, 0.7, math.sin(i * 0.8) * 1.2)
		trim(root, V(2, 1.5, 1.7), spine, BONE, CHALK)
		if i > 0 and i < 5 then
			trim(root, V(0.8, 0.8, 9 - i), spine, BONE_DARK, CHALK)
		end
	end
	local skull = frame * CFrame.new(-10.4, 1.4, 0.4) * CFrame.Angles(0, 0.3, 0.1)
	trim(root, V(5, 3, 4), skull, BONE, CHALK)
	trim(root, V(1.2, 1.2, 4.3), skull * CFrame.new(-0.4, 0.5, 0), HOLE)
	-- Posts with a rope around it, boxes, a lamp and a tent over the table.
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			trim(root, V(0.7, 4, 0.7), frame * CFrame.new(x * 12, 2, z * 9), WOOD_DARK, TIMBER)
		end
		trim(root, V(24, 0.3, 0.3), frame * CFrame.new(0, 3.4, x * 9), AMBER)
	end
	local bench = frame * CFrame.new(6, 0, 11.4)
	part(root, V(9, 0.8, 4), bench * CFrame.new(0, 3, 0), WOOD, PLANKS)
	for _, x in { -4, 4 } do
		part(root, V(0.8, 9, 3), bench * CFrame.new(x, 4.5, 0.4), WOOD_DARK, TIMBER)
	end
	local cloth = bench * CFrame.new(0, 9.4, 0) * CFrame.Angles(-0.16, 0, 0)
	trim(root, V(12, 0.5, 8), cloth, rgb(240, 236, 214), Enum.Material.Fabric)
	trim(root, V(12.2, 0.6, 2), cloth, RUST, Enum.Material.Fabric)
	trim(root, V(2.4, 1.2, 1.6), bench * CFrame.new(-2, 4, 0), BONE, CHALK)
	trim(root, V(1.2, 1.8, 1.2), bench * CFrame.new(2.6, 4.3, 0), AMBER, NEON)
	for i = 0, 1 do
		local crate = frame * CFrame.new(-6 + i * 4.6, 1.8, 12) * CFrame.Angles(0, i * 0.4, 0)
		part(root, V(4, 3.6, 3.6), crate, if i == 0 then WOOD else WOOD_DARK, PLANKS)
	end
end

-- Warm mud that bubbles between bright rings.
function DinoWonders.mudspring(root: Instance, foot: Vector3, radius: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_mudspring", frame, Vector3.one * radius / 9)
	ghost(disc(root, radius, 0.2, up(foot, 0.06), rgb(255, 176, 70), STONE))
	ghost(disc(root, radius * 0.84, 0.2, up(foot, 0.1), rgb(110, 200, 170), STONE))
	local mud = ghost(disc(root, radius * 0.66, 0.2, up(foot, 0.14), rgb(150, 96, 92), GLASS))
	for i = 1, 6 do
		local at = CFrame.new(foot)
			* CFrame.Angles(0, turn + i * 1.05, 0)
			* CFrame.new(0, 0.8, -radius * 0.86)
			* CFrame.Angles(0.2, i, 0.1)
		part(root, V(4, 1.8 + i % 3 * 0.8, 3), at, if i % 2 == 0 then CREAM else CLAY, STONE)
	end
	for i = 0, 1 do
		local size = 3.4 - i * 1.2
		local at = CFrame.new(up(foot, 0.3) + V(i * 4 - 2, 0, i * 2.4 - 1))
		ghost(Kit.ellipsoid(root, V(size, size * 0.8, size), at, rgb(176, 118, 110), GLASS))
	end
	Kit.emitter(mud, {
		Name = "Bubbles",
		Texture = Kit.SPARKLE,
		Rate = 4,
		Lifetime = NumberRange.new(0.8, 1.6),
		Speed = NumberRange.new(2, 5),
		EmissionDirection = Enum.NormalId.Right, -- discs lie on their side
		SpreadAngle = Vector2.new(25, 25),
		Size = NumberSequence.new(0.6, 1.8),
		Transparency = NumberSequence.new(0.2, 1),
		Color = ColorSequence.new(rgb(255, 214, 190)),
	})
	local steam = trim(root, V(6, 0.4, 6), CFrame.new(up(foot, 0.5)), CREAM)
	steam.Transparency = 1
	DinoShapes.smoke(steam, 3, 2, rgb(255, 240, 224), 5)
end

-- Hollow trunk with moss and mushrooms, and a dragonfly as large as a bird above it.
function DinoWonders.log(root: Instance, frame: CFrame, height: number, index: number)
	root = Kit.look(root, "dino_log", frame, Vector3.one * height / 12)
	local trunk = frame * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, 0.1, 0.04)
	Kit.tube(root, 16, 2.8, trunk, WOOD_DARK, TIMBER)
	ghost(Kit.tube(root, 16.2, 2, trunk, HOLE))
	trim(root, V(10, 1.2, 4), trunk * CFrame.new(1, 2.4, 0), LIME, GRASS)
	Kit.beam(root, trunk * V(3, 1, 0), trunk * V(6, 7, -2), 1.4, WOOD_DARK, TIMBER)
	for i = 0, 2 do
		local stem = trunk * CFrame.new(i * 2.4 - 6, 1 + i % 2, -3)
		trim(root, V(2.4, 0.7, 2.2), stem, if i == 1 then LAVA else AMBER, NEON)
	end
	local tint = if index % 2 == 0 then rgb(70, 225, 235) else rgb(190, 255, 90)
	local fly = frame * CFrame.new(-2, height, 0) * CFrame.Angles(0.15, 0.7, 0)
	trim(root, V(0.9, 0.9, 9), fly * CFrame.new(0, 0, 3), tint, NEON)
	trim(root, V(1.8, 1.8, 3), fly * CFrame.new(0, 0, -2), JADE)
	trim(root, V(2.4, 1.4, 1.2), fly * CFrame.new(0, 0.1, -4), RUST)
	for i = 0, 1 do
		local wing = fly * CFrame.new(0, 0.9, -2.6 + i * 2) * CFrame.Angles(0, i * 0.24 - 0.12, 0)
		trim(root, V(14 - i * 2, 0.2, 1.6), wing, FOAM, GLASS).Transparency = 0.4
	end
end

function DinoWonders.build(root: Instance)
	buildHorizon(root)
end

return table.freeze(DinoWonders)
