--!strict
-- Places that everybody runs to on the dinosaur planet: an empty egg as large as a house, the camp of
-- the first hunters, their lookouts and an outpost on a dead giant tree, with a bridge of ropes.
-- Everything looks along -Z of its frame; the parts here are only the
-- simple shape, see Kit.look.

local DetailKit = require(script.Parent.DetailKit)
local DinoShapes = require(script.Parent.DinoShapes)
local Kit = require(script.Parent.Kit)

local DinoRelics = {}

local V, C = Vector3.new, CFrame.new
local rgb = Color3.fromRGB
local CREAM, CLAY, BONE = DinoShapes.CREAM, DinoShapes.CLAY, DinoShapes.BONE
local BASALT, ASH, HOLE = DinoShapes.BASALT, DinoShapes.ASH, DinoShapes.HOLE
local LAVA, HOT, AMBER = DinoShapes.LAVA, DinoShapes.HOT, DinoShapes.AMBER
local HIDE, WOOD = rgb(164, 100, 60), rgb(138, 90, 58)
local BREATH, SMOKE = rgb(236, 240, 236), rgb(120, 110, 108)

local STONE, TIMBER = Enum.Material.Sandstone, Enum.Material.Wood

-- Players can walk into it, its front is open.
function DinoRelics.shell(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "dino_shell_giant", frame), frame)
	for k = 1, 8 do
		local turn = CFrame.Angles(0, -(k + 0.5) * math.pi / 5, 0)
		pen.solid(V(7, 24, 1.4), turn * C(0, 11.4, -10), CREAM)
	end
	for _, spot in { V(12.4, 5, 5), V(-11.5, 4.6, 7.2) } do
		pen.solid(V(5, 9, 5), C(spot), CLAY)
	end
	-- What is left in it is still warm.
	local warm = pen.glow(V(8, 0.4, 8), C(0, 1.4, 0), AMBER)
	warm.Transparency = 1
	Kit.light(warm, AMBER, 34, 2.4)
	DetailKit.sparkle(warm, AMBER, CREAM, 0.6, 5, 3, 0.4, 50)
end

function DinoRelics.camp(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "dino_camp", frame), frame)
	-- Hut, narrower at its top.
	pen.solid(V(13, 6, 12), C(0, 3, 7), HIDE)
	pen.solid(V(8, 6, 8), C(0, 9, 7), HIDE)
	pen.block(V(4, 6, 1), C(0, 3, 0.8), HOLE)
	pen.solid(
		V(9.4, 11.6, 3),
		C(12, 5.5, -1) * CFrame.Angles(0, math.rad(32), 0) * C(0, 0, 1.4),
		CLAY,
		STONE
	)
	pen.solid(V(2, 8.4, 8.4), C(-11.6, 4, -1) * CFrame.Angles(0, math.rad(-28), 0), ASH, STONE)
	pen.solid(V(7, 2.8, 2.8), C(-7.4, 1.3, -11) * CFrame.Angles(0, math.rad(30), 0), WOOD, TIMBER)
	pen.solid(V(3, 2.2, 3), C(7.4, 1, -10.6), WOOD, TIMBER)
	for _, side in { -1, 1 } do
		pen.bar(V(side * 5, 0, -6), V(side * 5, 7, -6), 0.8, WOOD, TIMBER)
	end
	pen.bar(V(-6.4, 6.8, -6), V(6.4, 6.8, -6), 0.9, BONE)
	pen.block(V(5, 4, 4), C(0, 6.6, -6), CLAY)
	pen.solid(V(6, 0.8, 6), C(0, 0.3, -6), BASALT)
	local fire = pen.block(V(1.6, 0.4, 1.6), C(0, 1, -6), LAVA)
	fire.Transparency = 1
	Kit.light(fire, HOT, 30, 2.4)
	Kit.emitter(fire, {
		Name = "Flame",
		Texture = Kit.FIRE,
		Rate = 14,
		Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(4, 6),
		SpreadAngle = Vector2.new(12, 12),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(2.6, 0.3),
		Color = ColorSequence.new(HOT, LAVA),
	})
	DetailKit.smoke(fire, SMOKE, BREATH, 1.2, 2, 5, 3)
end

-- Hut on a dead giant tree and a rock with a flag; steps lead up the rock, the bridge is 20 high.
function DinoRelics.outpost(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "dino_outpost", frame), frame)
	local tree = frame * C(-13, 0, 1)
	Kit.disc(pen.root, 7, 19, (tree * C(0, 9.5, 0)).Position, WOOD, TIMBER)
	pen.solid(V(20.6, 1, 18), C(-13, 19.5, 1), WOOD, TIMBER)
	pen.solid(V(11, 8, 10), C(-14, 24, 2.6), HIDE)
	pen.solid(V(13, 1, 5), C(2.5, 19, 1), WOOD, TIMBER)
	pen.solid(V(15.4, 20, 15.4), C(15, 10, 1), CLAY, STONE)
	for _, step in
		{
			V(10.4, 3.4, -7.4),
			V(10.8, 6.8, -0.6),
			V(10.8, 10.2, 6),
			V(5, 13.6, 10.4),
			V(-2, 17, 10.4),
		}
	do
		pen.solid(V(6.6, step.Y, 6.6), C(15 + step.X, step.Y / 2, 1 + step.Z), CLAY, STONE)
	end
	Kit.light(pen.glow(V(1.2, 1.7, 1.2), C(-14, 27.2, -3.8), AMBER), HOT, 30, 1.8)
end

-- The hunters watch the herds from here.
function DinoRelics.lookout(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "dino_lookout", frame), frame)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local foot, head = V(x * 5.2, 0, z * 5.2), V(x * 3.3, 16, z * 3.3)
			Kit.beam(pen.root, frame * foot, frame * head, 1.6, BONE)
		end
	end
	pen.solid(V(12, 4, 12), C(0, 17.8, 0), WOOD, TIMBER)
	pen.solid(V(12, 5, 12), C(0, 23.6, 0), HIDE)
	Kit.light(pen.glow(V(1.2, 1.7, 1.2), C(3.4, 21.4, -5), AMBER), HOT, 30, 1.8)
end

-- The gap is 15 wide and 16 high.
function DinoRelics.arch(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "dino_arch", frame), frame)
	for _, side in { -1, 1 } do
		pen.solid(V(11, 18, 11), C(side * 13, 9, 0), CLAY, STONE)
	end
	pen.solid(V(34, 6, 9), C(0, 20.6, 0), CREAM, STONE)
	pen.solid(V(24, 3, 9), C(0, 24.6, 0), CLAY, STONE)
end

return table.freeze(DinoRelics)
