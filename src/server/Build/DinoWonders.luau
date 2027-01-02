--!strict
-- What makes the dinosaur planet rich: needles of rock behind the cliffs, waterfalls with lagoons,
-- giant mushrooms, a dig, mud springs and old logs.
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
local LIME = DinoShapes.LIME
local LAVA, AMBER = DinoShapes.LAVA, DinoShapes.AMBER
local WOOD, WOOD_DARK = rgb(150, 104, 62), rgb(92, 60, 44)
local WATER, FOAM = rgb(70, 180, 226), rgb(226, 248, 255)

local CHALK, STONE = Enum.Material.Limestone, Enum.Material.Sandstone
local SLATE, SOIL = Enum.Material.Slate, Enum.Material.Ground
local GRASS, TIMBER = Enum.Material.LeafyGrass, Enum.Material.Wood
local PLANKS, NEON = Enum.Material.WoodPlanks, Enum.Material.Neon
local GLASS = Enum.Material.Glass

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, up = WildShapes.ghost, WildShapes.up

local function buildHorizon(root: Instance)
	local origin = DinoMap.ORIGIN
	local edge = DinoMap.RADIUS
	-- Needles of rock with their own waterfalls, left and right of the volcano.
	for i, place in { { 40, 104, 1.25 }, { 75, 96, 1.05 }, { -43, 106, 1.1 }, { -77, 98, 1.3 } } do
		local at = WonderShapes.outside(origin, place[1], edge + place[2])
		local s = place[3]
		local needle = Kit.look(root, "dino_needle", at, Vector3.one * s)
		for k, rock in { V(0, 150, 46), V(-36, 104, 34), V(34, 122, 36) } do
			local size = V(rock.Z, rock.Y, rock.Z * 0.9) * s
			local foot = at * CFrame.new(rock.X * s, size.Y / 2 - 6, (k - 1) * 8 * s)
			trim(needle, size, foot, if (i + k) % 2 == 0 then RUST else CLAY, STONE)
		end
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

-- Two steps of water between mossy rocks, 58 wide and 70 high, with a lagoon in front. `frame`
-- stands on the ground in the face of the high wall and looks outwards.
function DinoWonders.waterfall(root: Instance, frame: CFrame)
	frame *= CFrame.Angles(0, math.pi, 0)
	root = Kit.look(root, "dino_falls", frame)
	for _, side in { -1, 1 } do
		part(root, V(19, 37, 19), frame * CFrame.new(side * 20.5, 17, -9.5), CLAY, STONE)
		part(root, V(17, 35, 12), frame * CFrame.new(side * 21, 52, -5.5), RUST, STONE)
	end
	part(root, V(26, 39, 15), frame * CFrame.new(0, 18.5, -7.6), BASALT, SLATE)
	trim(root, V(15, 33, 1.4), frame * CFrame.new(0, 54, -10.4), WATER, GLASS)
	trim(root, V(20, 38, 1.4), frame * CFrame.new(0, 19, -18), WATER, GLASS)
	ghost(disc(root, 22, 0.3, frame * V(0, 0.12, -37), WATER, GLASS))
	for i, y in { 1, 40 } do
		local mist = trim(root, V(18, 0.4, 5), frame * CFrame.new(0, y, 9 * i - 31), FOAM)
		mist.Transparency = 1
		DinoShapes.smoke(mist, 7 - i * 2, 7 - i * 2, FOAM, 6)
	end
end

-- Mushrooms as high as trees; they shine a little from below.
function DinoWonders.shroom(root: Instance, frame: CFrame, radius: number)
	local s = radius / 13
	root = Kit.look(root, "dino_shroom", frame, Vector3.one * s)
	for i, cap in
		{
			{ at = V(1, 20, 1), radius = 9, tint = rgb(210, 64, 46) },
			{ at = V(-9.4, 11.4, -3.4), radius = 5.6, tint = rgb(232, 112, 44) },
			{ at = V(8, 7.4, -5), radius = 4.4, tint = rgb(140, 74, 168) },
		}
	do
		local top = frame * (cap.at * s)
		local tall = cap.at.Y * s
		disc(root, cap.radius * 0.2 * s, tall, top - V(0, tall / 2, 0), CREAM)
		local hat = disc(
			root,
			cap.radius * 0.9 * s,
			cap.radius * 0.6 * s,
			up(top, cap.radius * 0.25 * s),
			cap.tint
		)
		hat.CastShadow = false
		if i == 1 then
			Kit.light(hat, AMBER, 30, 1.4)
		end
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

-- Hollow trunk with moss and mushrooms.
function DinoWonders.log(root: Instance, frame: CFrame, height: number)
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
end

function DinoWonders.build(root: Instance)
	buildHorizon(root)
end

return table.freeze(DinoWonders)
