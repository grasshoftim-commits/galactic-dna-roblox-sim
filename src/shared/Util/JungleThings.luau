--!strict
-- Where the large things of the jungle planet are, see JungleMap and JunglePlanet. All positions are
-- offsets from the middle of the planet, the landing zone lies towards +Z.

local WorldSize = require(script.Parent.WorldSize)

local v = function(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

local JungleThings = {}

local RADIUS = WorldSize.radius("jungle")

export type Style = "kapok" | "fig" | "palm"
-- Giant tree with a monkey on a branch. `branch` is the height of the branch, `turn` its direction
-- and `look` that of the monkey: 0 is away from the landing zone, 180 towards it, 90 to the left.
export type Tree = {
	at: Vector3,
	radius: number,
	height: number,
	branch: number,
	turn: number,
	look: number,
	style: Style,
}
export type Kind =
	"flower"
	| "shrooms"
	| "ruin"
	| "totem"
	| "rocks"
	| "trap"
	| "bamboo"
	| "slim"
	| "banana"
	| "facegate"
	| "serpent"
	| "plane"
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- Fallen trunk on two rocks; `span` lies between their middles, `radius` is the size of a rock.
export type Log = { at: Vector3, span: number, height: number, radius: number, turn: number }

JungleThings.PERCH = 11.5 -- from the middle of the trunk to the monkey
-- The coconut in the raised hand, seen from where the monkey sits; it looks along -Z.
JungleThings.HAND = Vector3.new(4, 8.4, -0.9)

-- The first two stand left and right of the way to the temple.
JungleThings.TREES = {
	{
		at = v(-76, 192),
		radius = 10,
		height = 60,
		branch = 21,
		turn = -90,
		look = 170,
		style = "kapok",
	},
	{
		at = v(76, 192),
		radius = 10,
		height = 64,
		branch = 24,
		turn = 90,
		look = 190,
		style = "fig",
	},
	{
		at = v(-198, 196),
		radius = 10,
		height = 52,
		branch = 19,
		turn = -70,
		look = 200,
		style = "palm",
	},
	{
		at = v(198, 196),
		radius = 10,
		height = 54,
		branch = 22,
		turn = 70,
		look = 160,
		style = "kapok",
	},
	{
		at = v(-148, 98),
		radius = 10,
		height = 62,
		branch = 23,
		turn = -100,
		look = 190,
		style = "fig",
	},
	{
		at = v(148, 98),
		radius = 10,
		height = 54,
		branch = 20,
		turn = 100,
		look = 170,
		style = "palm",
	},
	{
		at = v(-276, 86),
		radius = 10,
		height = 56,
		branch = 18,
		turn = -80,
		look = 200,
		style = "kapok",
	},
	{
		at = v(272, 84),
		radius = 10,
		height = 60,
		branch = 24,
		turn = 80,
		look = 160,
		style = "fig",
	},
	{
		at = v(44, 58),
		radius = 10,
		height = 50,
		branch = 19,
		turn = 90,
		look = 180,
		style = "palm",
	},
	{
		at = v(-84, -14),
		radius = 10,
		height = 60,
		branch = 22,
		turn = -90,
		look = 175,
		style = "kapok",
	},
	{
		at = v(204, -14),
		radius = 10,
		height = 62,
		branch = 21,
		turn = 110,
		look = 180,
		style = "kapok",
	},
	{
		at = v(-210, -16),
		radius = 10,
		height = 54,
		branch = 24,
		turn = -110,
		look = 190,
		style = "palm",
	},
	{
		at = v(92, -66),
		radius = 10,
		height = 62,
		branch = 23,
		turn = 80,
		look = 180,
		style = "fig",
	},
	{
		at = v(-40, -132),
		radius = 10,
		height = 46,
		branch = 18,
		turn = 90,
		look = 180,
		style = "palm",
	},
	{
		at = v(-150, -128),
		radius = 10,
		height = 64,
		branch = 22,
		turn = -80,
		look = 185,
		style = "fig",
	},
	{
		at = v(178, -144),
		radius = 10,
		height = 58,
		branch = 24,
		turn = 90,
		look = 180,
		style = "palm",
	},
	{
		at = v(-262, -132),
		radius = 10,
		height = 58,
		branch = 20,
		turn = -100,
		look = 200,
		style = "kapok",
	},
	{
		at = v(276, -106),
		radius = 10,
		height = 56,
		branch = 19,
		turn = 95,
		look = 160,
		style = "fig",
	},
	{
		at = v(72, -196),
		radius = 10,
		height = 52,
		branch = 21,
		turn = -90,
		look = 180,
		style = "kapok",
	},
	{
		at = v(-168, -224),
		radius = 10,
		height = 56,
		branch = 19,
		turn = -90,
		look = 180,
		style = "palm",
	},
} :: { Tree }

JungleThings.OBSTACLES = {
	-- Over the way to the temple; everybody walks through its mouth.
	{ kind = "facegate", at = v(3, -126), radius = 18, height = 40, turn = 180 },
	{ kind = "serpent", at = v(50, -158), radius = 20, height = 40, turn = 140 },
	{ kind = "plane", at = v(-38, 196), radius = 18, height = 20, turn = -60 },
	{ kind = "flower", at = v(-46, 144), radius = 4, height = 17, turn = 150 },
	{ kind = "flower", at = v(116, 156), radius = 4, height = 19, turn = 200 },
	{ kind = "flower", at = v(-244, 6), radius = 4, height = 16, turn = 160 },
	{ kind = "flower", at = v(232, -62), radius = 4, height = 18, turn = 215 },
	{ kind = "flower", at = v(-100, -190), radius = 4, height = 18, turn = 170 },
	{ kind = "shrooms", at = v(-124, 224), radius = 9, height = 15, turn = 20 },
	{ kind = "shrooms", at = v(238, 24), radius = 10, height = 20, turn = 70 },
	{ kind = "shrooms", at = v(-196, -78), radius = 10, height = 18, turn = 130 },
	{ kind = "shrooms", at = v(30, -72), radius = 9, height = 16, turn = 200 },
	{ kind = "ruin", at = v(-108, 40), radius = 13, height = 18, turn = 160 },
	{ kind = "ruin", at = v(196, 60), radius = 13, height = 20, turn = 215 },
	{ kind = "ruin", at = v(128, -190), radius = 13, height = 20, turn = 190 },
	{ kind = "ruin", at = v(-292, -56), radius = 13, height = 18, turn = 110 },
	{ kind = "totem", at = v(-34, 100), radius = 5, height = 24, turn = 180 },
	{ kind = "totem", at = v(128, 28), radius = 5, height = 26, turn = 200 },
	{ kind = "totem", at = v(-46, -206), radius = 5, height = 28, turn = 180 },
	{ kind = "totem", at = v(46, -224), radius = 5, height = 28, turn = 180 },
	{ kind = "rocks", at = v(136, 226), radius = 11, height = 15, turn = 40 },
	{ kind = "rocks", at = v(-210, 130), radius = 12, height = 18, turn = 100 },
	{ kind = "rocks", at = v(290, -20), radius = 12, height = 20, turn = 10 },
	{ kind = "trap", at = v(-138, -52), radius = 7, height = 19, turn = 150 },
	{ kind = "trap", at = v(146, -24), radius = 7, height = 20, turn = 200 },
	{ kind = "trap", at = v(244, 150), radius = 7, height = 18, turn = 220 },
	{ kind = "bamboo", at = v(-264, 136), radius = 9, height = 34, turn = 0 },
	{ kind = "bamboo", at = v(-224, -186), radius = 9, height = 36, turn = 60 },
	{ kind = "bamboo", at = v(226, -186), radius = 9, height = 38, turn = 30 },
	{ kind = "bamboo", at = v(86, 246), radius = 9, height = 36, turn = 0 },
	{ kind = "bamboo", at = v(-84, 246), radius = 9, height = 38, turn = 40 },
	{ kind = "bamboo", at = v(-128, -92), radius = 8, height = 40, turn = 80 },
	{ kind = "bamboo", at = v(270, 40), radius = 9, height = 36, turn = 10 },
	{ kind = "slim", at = v(-166, 156), radius = 5, height = 46, turn = 0 },
	{ kind = "slim", at = v(112, 66), radius = 5, height = 44, turn = 0 },
	{ kind = "slim", at = v(-66, -168), radius = 5, height = 42, turn = 0 },
	{ kind = "slim", at = v(182, -196), radius = 5, height = 48, turn = 0 },
	{ kind = "slim", at = v(-46, -54), radius = 5, height = 44, turn = 0 },
	{ kind = "slim", at = v(-252, -34), radius = 5, height = 46, turn = 0 },
	{ kind = "slim", at = v(174, -56), radius = 5, height = 50, turn = 0 },
	{ kind = "slim", at = v(194, 242), radius = 5, height = 44, turn = 0 },
	{ kind = "slim", at = v(-128, -218), radius = 5, height = 46, turn = 0 },
	{ kind = "slim", at = v(222, 146), radius = 5, height = 62, turn = 0 },
	{ kind = "slim", at = v(-128, 68), radius = 5, height = 67, turn = 0 },
	{ kind = "slim", at = v(-284, 18), radius = 5, height = 72, turn = 0 },
	{ kind = "slim", at = v(-160, -54), radius = 5, height = 69, turn = 0 },
	{ kind = "slim", at = v(166, 26), radius = 5, height = 61, turn = 0 },
	{ kind = "slim", at = v(-228, -92), radius = 5, height = 66, turn = 0 },
	{ kind = "slim", at = v(222, -82), radius = 5, height = 71, turn = 0 },
	{ kind = "slim", at = v(-116, -116), radius = 5, height = 63, turn = 0 },
	{ kind = "slim", at = v(150, -122), radius = 5, height = 68, turn = 0 },
	{ kind = "slim", at = v(-196, -214), radius = 5, height = 60, turn = 0 },
	{ kind = "slim", at = v(264, -148), radius = 5, height = 65, turn = 0 },
	{ kind = "banana", at = v(-32, -96), radius = 3, height = 17, turn = 0 },
	{ kind = "banana", at = v(66, 92), radius = 3, height = 18, turn = 30 },
	{ kind = "banana", at = v(-196, 92), radius = 3, height = 19, turn = 60 },
	{ kind = "banana", at = v(-126, -22), radius = 3, height = 17, turn = 90 },
	{ kind = "banana", at = v(252, -56), radius = 3, height = 18, turn = 10 },
	{ kind = "banana", at = v(44, -36), radius = 3, height = 17, turn = 50 },
	-- Around the forecourt of the temple, the landing zone and the large pond.
	{ kind = "ruin", at = v(102, -236), radius = 13, height = 17, turn = 150 },
	{ kind = "shrooms", at = v(-84, -236), radius = 9, height = 17, turn = 200 },
	{ kind = "totem", at = v(-18, 164), radius = 5, height = 26, turn = 180 },
	{ kind = "totem", at = v(32, 168), radius = 5, height = 26, turn = 180 },
	{ kind = "flower", at = v(34, 212), radius = 4, height = 18, turn = 160 },
	{ kind = "bamboo", at = v(190, 128), radius = 9, height = 36, turn = 50 },
	{ kind = "trap", at = v(154, 196), radius = 7, height = 18, turn = 190 },
	{ kind = "banana", at = v(30, -192), radius = 3, height = 18, turn = 20 },
} :: { Thing }

JungleThings.LOGS = {
	{ at = v(-22, 6), span = 66, height = 17, radius = 7, turn = 24 },
	{ at = v(-228, 48), span = 50, height = 15, radius = 6, turn = -28 },
	{ at = v(142, -98), span = 52, height = 16, radius = 6, turn = -14 },
} :: { Log }

-- Corners of the path from the rockets to the temple.
JungleThings.PATH = {
	v(0, 232),
	v(6, 150),
	v(24, 100),
	v(22, 24),
	v(-4, -60),
	v(4, -140),
	v(0, -198),
}

-- Small murky ponds full of piranhas; `radius` is that of the water.
JungleThings.PONDS = {
	{ at = v(48, 136), radius = 9 },
	{ at = v(-78, 86), radius = 10 },
	{ at = v(-234, 178), radius = 11 },
	{ at = v(-104, -148), radius = 9 },
	{ at = v(76, -114), radius = 10 },
	{ at = v(-160, -180), radius = 13 },
}

-- Slim trees in front of the cliffs; none at the temple and behind the rockets.
JungleThings.RIM_TREES = {} :: { { at: Vector3, height: number } }
for i = 1, 22 do
	local angle = math.rad(i * 15 + i % 3 * 3 + 8)
	local at = v(-math.sin(angle), -math.cos(angle)) * (RADIUS - 18 + i % 2 * 3)
	if at.Z > -240 and (at.Z < 250 or math.abs(at.X) > 110) then
		table.insert(JungleThings.RIM_TREES, { at = at, height = 40 + i * 7 % 17 })
	end
end

-- Pairs of trees with a liana between them, by their index.
JungleThings.LIANAS = {
	{ 1, 3 },
	{ 2, 4 },
	{ 6, 11 },
	{ 10, 12 },
	{ 13, 16 },
	{ 14, 15 },
	{ 14, 19 },
	{ 16, 18 },
}

-- Where the sun reaches the ground.
JungleThings.SHAFTS = {
	v(-30, 176),
	v(100, 170),
	v(-120, 130),
	v(30, 24),
	v(-200, 60),
	v(210, 30),
	v(-40, -90),
	v(120, -40),
	v(-190, -110),
	v(40, -160),
}

-- Middles of the two rocks under a trunk.
function JungleThings.logFeet(log: Log): (Vector3, Vector3)
	local side = CFrame.Angles(0, math.rad(log.turn), 0).RightVector * log.span / 2
	return log.at - side, log.at + side
end

-- Where the monkey of a tree sits.
function JungleThings.perch(tree: Tree): CFrame
	local out = CFrame.Angles(0, math.rad(tree.turn), 0).LookVector * JungleThings.PERCH
	return CFrame.new(tree.at + out + Vector3.new(0, tree.branch, 0))
		* CFrame.Angles(0, math.rad(tree.look), 0)
end

return table.freeze(JungleThings)
