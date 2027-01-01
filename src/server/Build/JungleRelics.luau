--!strict
-- Three places in the jungle that everybody runs to: the face of a god that swallows the way, a
-- feathered snake of stone that dives through the ground, and the plane of a lost explorer.
-- Everything looks along -Z of its frame; the parts here are only the simple shape, see Kit.look.

local DetailKit = require(script.Parent.DetailKit)
local JungleShapes = require(script.Parent.JungleShapes)
local Kit = require(script.Parent.Kit)

local JungleRelics = {}

local V, C = Vector3.new, CFrame.new
local STONE, DARK, PALE = JungleShapes.STONE, JungleShapes.STONE_DARK, JungleShapes.STONE_PALE
local GOLD, GLOW, CYAN = JungleShapes.GOLD, JungleShapes.GLOW, JungleShapes.CYAN
local JADE = Color3.fromRGB(47, 174, 150)
local RED, CREAM = Color3.fromRGB(224, 82, 60), Color3.fromRGB(240, 226, 192)
local CRATE = Color3.fromRGB(168, 119, 72)
local SMOKE, SMOKE_THIN = Color3.fromRGB(70, 72, 76), Color3.fromRGB(150, 154, 156)

local COBBLE, WOOD = Enum.Material.Cobblestone, Enum.Material.Wood

-- The mouth is 10 wide and 15 high, the way leads through it.
function JungleRelics.faceGate(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "jungle_facegate", frame), frame)
	pen.solid(V(9.6, 0.5, 27), C(0, 0.3, -2), PALE, COBBLE)
	for _, side in { -1, 1 } do
		pen.solid(V(11.2, 16, 15), C(side * 10.9, 7.8, 0), STONE, COBBLE)
		pen.solid(V(6, 15, 9), C(side * 18.6, 20, 0), STONE, COBBLE)
		local eye = pen.glow(V(5, 5, 1), C(side * 7.4, 23.2, -8.4), GLOW)
		Kit.light(eye, GLOW, 30, 1.6)
	end
	pen.solid(V(33, 17, 15), C(0, 24, 0), STONE, COBBLE)
	pen.solid(V(35, 4.4, 17), C(0, 33.6, 0), GOLD, COBBLE)
	pen.solid(V(11, 11, 5), C(0, 37, -6.4), PALE, COBBLE)
	-- Fireflies live in its throat.
	local throat = pen.glow(V(9, 0.4, 14), C(0, 1, 0), CYAN)
	throat.Transparency = 1
	DetailKit.sparkle(throat, CYAN, GLOW, 0.6, 7, 3, -0.6, 40)
	Kit.light(throat, CYAN, 20, 1.6)
end

-- Arch of its body; the same curve as in tools/worlds/jungle.py.
local function arch(
	pen: DetailKit.Pen,
	a: Vector3,
	b: Vector3,
	high: number,
	n: number,
	wide: number
)
	local last = a
	for i = 1, n do
		local point = a:Lerp(b, i / n) + V(0, high * math.sin(i / n * math.pi), 0)
		local tint = if i % 2 == 0 then STONE else JADE
		Kit.beam(pen.root, pen.frame * last, pen.frame * point, wide, tint, COBBLE)
		last = point
	end
end

function JungleRelics.serpent(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "jungle_serpent", frame), frame)
	local neck = { V(0, -1, 7), V(-0.8, 7, 9), V(-0.4, 14, 7.4), V(0, 20, 2.4), V(0, 22.6, -3) }
	for i = 2, #neck do
		local tint = if i % 2 == 0 then JADE else STONE
		Kit.beam(pen.root, frame * neck[i - 1], frame * neck[i], 6.4, tint, COBBLE)
	end
	arch(pen, V(-4, -1.4, 8), V(-17, -1.4, 3), 13, 5, 5.4)
	arch(pen, V(6, -1.4, 10), V(17.4, -1.4, 4), 9, 4, 4.4)
	Kit.beam(pen.root, frame * V(13, -1, -7), frame * V(15, 5, -9), 3, JADE, COBBLE)
	Kit.beam(pen.root, frame * V(15, 5, -9), frame * V(14, 15, -12), 3, GOLD, COBBLE)
	pen.solid(V(9.6, 10, 16), C(0, 23, -9), JADE, COBBLE)
	local eyes = pen.glow(V(11, 2, 2), C(0, 26, -9.6), GLOW)
	Kit.light(eyes, GLOW, 34, 2)
end

function JungleRelics.plane(root: Instance, frame: CFrame)
	local pen = DetailKit.pen(Kit.look(root, "jungle_plane", frame), frame)
	-- Its nose is stuck in the ground.
	local hull = C(0, 5.6, 0)
		* CFrame.Angles(0, 0, math.rad(9))
		* CFrame.Angles(math.rad(-14), 0, 0)
	pen.solid(V(6.4, 6.4, 15), hull * C(0, 0, -2), RED)
	pen.solid(V(4.4, 4.4, 15), hull * C(0, 0.3, 12.4), RED)
	pen.solid(V(5, 3.4, 5.4), hull * C(0, 4, -2.6), CREAM)
	pen.solid(V(17, 1.1, 6.6), hull * C(11, 2, -3) * CFrame.Angles(0, 0, math.rad(3)), RED)
	pen.solid(V(0.8, 7, 4.4), hull * C(0, 4.4, 18.2), RED)
	pen.solid(V(16, 0.7, 3.8), hull * C(0, 1.4, 18), CREAM)
	local torn = C(-13, 2.4, 6)
		* CFrame.Angles(0, 0, math.rad(24))
		* CFrame.Angles(0, math.rad(35), 0)
		* CFrame.Angles(math.rad(8), 0, 0)
	pen.solid(V(14, 1.1, 6.6), torn, RED)
	for _, crate in { V(9, 3.6, -11), V(12.6, 2.8, -9), V(10.4, 2.4, -14.4) } do
		local size = crate.Y
		pen.solid(V(size, size, size), C(crate.X, size / 2 - 0.1, crate.Z), CRATE, WOOD)
	end
	-- The engine still smokes a little.
	local engine = pen.block(V(3, 0.4, 3), C(0, 5.4, -10), DARK)
	engine.Transparency = 1
	DetailKit.smoke(engine, SMOKE, SMOKE_THIN, 1.6, 4, 5, 3.4)
	Kit.light(pen.glow(V(3, 1, 0.4), hull * C(0, 4.2, -5.2), CYAN), CYAN, 18, 1.4)
end

return table.freeze(JungleRelics)
