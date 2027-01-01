--!strict
-- What lives on the dinosaur planet and who hunts it, and the places that everybody runs to: a baby
-- T-rex that looks out of its egg, the camp of the first hunters, and a stegosaurus that has slept
-- until grass grew on its back. Everything looks along -Z of its frame; the parts here are only the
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
local SKIN, SKIN_DARK = rgb(108, 184, 72), rgb(63, 138, 68)
local TEAL, TEAL_DARK = rgb(79, 143, 128), rgb(52, 100, 89)
local HIDE, WOOD = rgb(164, 100, 60), rgb(138, 90, 58)
local RED_BROWN, BLUE = rgb(184, 103, 74), rgb(75, 143, 176)
local BREATH, SMOKE = rgb(236, 240, 236), rgb(120, 110, 108)

local STONE, TIMBER = Enum.Material.Sandstone, Enum.Material.Wood

function DinoRelics.hatchling(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "dino_hatchling", frame), frame)
	Kit.disc(pen.root, 9, 10, (frame * C(0, 5, 0)).Position, CREAM)
	pen.solid(V(10, 7, 9), C(0, 11, 0.6), SKIN)
	pen.solid(V(12.6, 9, 10.6), C(0, 18.4, -0.4), SKIN)
	pen.solid(V(9.6, 7, 6), C(0, 16, -7.4), SKIN)
	pen.solid(V(9.4, 5, 9), C(1, 25, 0.8), CREAM)
	for _, side in { -1, 1 } do
		pen.block(V(2.4, 2.4, 6), C(side * 6, 11, -7), SKIN_DARK)
	end
	-- Its egg is still warm.
	local warm = pen.glow(V(12, 0.4, 2), C(0, 9, -9.4), AMBER)
	warm.Transparency = 1
	Kit.light(warm, AMBER, 26, 1.8)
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

-- Players can climb over its tail onto its back.
function DinoRelics.stego(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "dino_stego", frame), frame)
	pen.solid(V(15, 11.6, 23), C(0, 6, 1), TEAL)
	pen.solid(V(8, 2.6, 13), C(0, 12.8, 1), TEAL)
	pen.solid(V(5, 8, 20), C(0, 18, 1), CLAY)
	for _, side in { -1, 1 } do
		pen.solid(V(6, 9, 9.4), C(side * 8, 4.2, 7), TEAL_DARK)
		pen.solid(V(4.6, 7, 5), C(side * 7.6, 3.4, -6.4), TEAL_DARK)
	end
	local spine =
		{ V(0, 6, 11), V(2.4, 4.2, 17), V(7.4, 2.8, 21.4), V(13.6, 2, 21), V(18, 2, 17.4) }
	for i = 2, #spine do
		Kit.beam(pen.root, frame * spine[i - 1], frame * spine[i], 9.4 - i * 1.5, TEAL)
	end
	pen.solid(V(7, 6, 8), C(-1.4, 4.4, -13.4), TEAL)
	pen.solid(V(6.4, 5.4, 9.4), C(-3.8, 2.9, -20.8) * CFrame.Angles(0, math.rad(14), 0), TEAL)
	-- It breathes slowly.
	local nose = pen.block(V(3, 0.4, 1), C(-5.2, 3, -27.4), BREATH)
	nose.Transparency = 1
	DetailKit.smoke(nose, BREATH, BREATH, 0.8, 1, 2, 3)
end

-- Horned giant that still lives; `s` is less than 1 for a calf.
function DinoRelics.trike(root: Instance, frame: CFrame, s: number)
	local pen = DetailKit.pen(Kit.look(root, "dino_trike", frame, Vector3.one * s), frame)
	pen.solid(V(11, 13, 15) * s, C(V(0, 7, 3.6) * s), RED_BROWN)
	pen.solid(V(13, 12, 3) * s, C(V(0, 11, -5.4) * s), CLAY)
	pen.solid(V(7, 7, 11) * s, C(V(0, 7.6, -11) * s), RED_BROWN)
	pen.solid(V(3, 3, 8) * s, C(V(1, 6, 14) * s), RED_BROWN)
end

function DinoRelics.raptor(root: Instance, frame: CFrame, s: number)
	local pen = DetailKit.pen(Kit.look(root, "dino_raptor", frame, Vector3.one * s), frame)
	pen.solid(V(4, 7.4, 7) * s, C(V(0, 3.7, 0.4) * s), BLUE)
	pen.solid(V(2.8, 3.6, 6) * s, C(V(0, 8.8, -5) * s), BLUE)
	pen.block(V(1.8, 1.8, 7) * s, C(V(0, 6.6, 6.4) * s), BLUE)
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
