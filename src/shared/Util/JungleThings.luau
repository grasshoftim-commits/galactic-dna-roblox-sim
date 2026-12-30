--!strict
-- Where the large things of the jungle planet are, see JungleMap and JunglePlanet. All positions are
-- offsets from the middle of the planet, the landing zone lies towards +Z.

local v = function(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

local JungleThings = {}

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
export type Kind = "flower" | "shrooms" | "ruin" | "totem" | "rocks" | "trap" | "bamboo"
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
		at = v(276, 86),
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
	{ kind = "bamboo", at = v(-270, 138), radius = 9, height = 34, turn = 0 },
	{ kind = "bamboo", at = v(-224, -186), radius = 9, height = 36, turn = 60 },
	{ kind = "bamboo", at = v(226, -186), radius = 9, height = 38, turn = 30 },
} :: { Thing }

JungleThings.LOGS = {
	{ at = v(-22, 6), span = 66, height = 17, radius = 7, turn = 24 },
	{ at = v(-228, 48), span = 50, height = 15, radius = 6, turn = -28 },
	{ at = v(142, -98), span = 52, height = 16, radius = 6, turn = -14 },
} :: { Log }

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
