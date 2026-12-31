--!strict
-- The creatures of the planet Medieval. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local MedievalBodies: { [string]: Sculpted } = {}

MedievalBodies.battle_rooster = {
	size = V(8.6, 11.05, 12.6),
	body = {
		mesh("battle_rooster_body", V(4.6, 4.59, 5.8), V(0, -1.53, -0.6)),
		mesh(
			"battle_rooster_face",
			V(3.42, 7.012, 5.03),
			V(0, 2.052, -3.21),
			"head",
			V(0, -0.12, -2.13)
		),
		mesh(
			"battle_rooster_left_wing",
			V(3.036, 3.269, 7.894),
			V(-2.8, -1.336, -2.42),
			"wingL",
			V(-1.9, -0.88, -0.8)
		),
		mesh(
			"battle_rooster_right_wing",
			V(2.647, 2.942, 5.09),
			V(2.8, -1.494, -1.03),
			"wingR",
			V(1.9, -0.88, -0.8)
		),
		mesh(
			"battle_rooster_tail",
			V(3.482, 5.396, 5.53),
			V(0, 0.218, 3.56),
			"tail",
			V(0, -1.07, 1.67)
		),
		mesh(
			"battle_rooster_left_leg",
			V(2.266, 2.977, 3.502),
			V(-0.8, -4.02, -0.85),
			"strideA",
			V(-0.95, -3.35, -0.42)
		),
		mesh(
			"battle_rooster_right_leg",
			V(2.279, 2.994, 3.522),
			V(1, -4.008, -0.86),
			"strideB",
			V(0.95, -3.35, -0.42)
		),
	},
}

MedievalBodies.squire_pig = {
	size = V(5.8, 8.33, 10),
	body = {
		mesh("squire_pig_body", V(5.8, 5.61, 5.4), V(0, 0, 0.7)),
		mesh(
			"squire_pig_face",
			V(5.835, 5.644, 4.628),
			V(0, 1.372, -2.71),
			"head",
			V(0, -0.09, -1.58)
		),
		mesh("squire_pig_tail", V(1.822, 1.892, 2.226), V(0, 0.534, 3.88), "tail", V(0, 0.1, 3.17)),
		mesh(
			"squire_pig_left_front_leg",
			V(1.832, 3.288, 2.24),
			V(-1.2, -2.514, -0.93),
			"strideA",
			V(-1.216, -1.99, -0.82)
		),
		mesh(
			"squire_pig_right_front_leg",
			V(1.843, 3.308, 2.253),
			V(1.2, -2.502, -0.94),
			"strideB",
			V(1.216, -1.99, -0.82)
		),
		mesh(
			"squire_pig_left_back_leg",
			V(1.854, 3.327, 2.266),
			V(-1.2, -2.49, 2.25),
			"strideB",
			V(-1.216, -1.99, 2.41)
		),
		mesh(
			"squire_pig_right_back_leg",
			V(1.865, 3.346, 2.279),
			V(1.2, -2.478, 2.24),
			"strideA",
			V(1.216, -1.99, 2.41)
		),
	},
}

MedievalBodies.dungeon_rat = {
	size = V(7.4, 8.84, 10.8),
	body = {
		mesh("dungeon_rat_body", V(3.8, 4.59, 4.2), V(0, -1.105, -1.3)),
		mesh(
			"dungeon_rat_face",
			V(5.432, 4.276, 4.628),
			V(0, 2.307, -3.11),
			"head",
			V(0, 0.653, -2.016)
		),
		mesh("dungeon_rat_cheese", V(3.036, 2.925, 3.441), V(0, 0.109, 1.68)),
		mesh(
			"dungeon_rat_left_arm",
			V(2.647, 6.057, 3.461),
			V(-2.4, 0.801, -2.53),
			"strideB",
			V(-1.72, -0.207, -1.5)
		),
		mesh(
			"dungeon_rat_right_arm",
			V(2.662, 5.048, 2.662),
			V(2.4, -1.907, -2.14),
			"strideA",
			V(1.72, -0.207, -1.5)
		),
		mesh(
			"dungeon_rat_left_leg",
			V(1.854, 2.627, 3.09),
			V(-1, -2.915, -1.55),
			"strideA",
			V(-0.963, -2.787, -1.156)
		),
		mesh(
			"dungeon_rat_right_leg",
			V(1.865, 2.642, 3.108),
			V(1.2, -2.903, -1.56),
			"strideB",
			V(0.963, -2.787, -1.156)
		),
		mesh(
			"dungeon_rat_tail",
			V(1.876, 2.303, 5.627),
			V(0, -2.891, 2.63),
			"tail",
			V(0, -2.787, 0.564)
		),
	},
}

MedievalBodies.jester_frog = {
	size = V(11, 11.05, 5.6),
	body = {
		mesh("jester_frog_body", V(4.2, 3.91, 3.8), V(0, -2.72, 0.3)),
		mesh("jester_frog_ruff", V(5.835, 1.197, 5.432), V(0.2, -1.008, 0.09)),
		mesh(
			"jester_frog_face",
			V(11.132, 6.71, 4.655),
			V(0, 2.234, 0.08),
			"head",
			V(0, -1.046, -0.076)
		),
		mesh(
			"jester_frog_left_arm",
			V(2.647, 1.558, 2.647),
			V(-2.6, -2.344, -1.13),
			"wingL",
			V(-1.936, -2.278, -0.428)
		),
		mesh(
			"jester_frog_right_arm",
			V(8.806, 6.093, 3.072),
			V(0.8, -0.462, -1.34),
			"wingR",
			V(1.936, -2.278, -0.428)
		),
		mesh(
			"jester_frog_left_leg",
			V(2.266, 3.327, 5.562),
			V(-2, -3.85, -0.15),
			"strideA",
			V(-1.584, -3.686, 0.804)
		),
		mesh(
			"jester_frog_right_leg",
			V(2.279, 3.346, 5.594),
			V(2.2, -3.838, -0.16),
			"strideB",
			V(1.584, -3.686, 0.804)
		),
	},
}

MedievalBodies.armored_warhorse = {
	size = V(4.6, 12.92, 13.2),
	body = {
		mesh("armored_warhorse_body", V(4.6, 4.93, 7), V(0, -0.765, 0.9)),
		mesh(
			"armored_warhorse_face",
			V(3.018, 8.722, 7.042),
			V(0, 2.137, -3.11),
			"head",
			V(0, -0.455, -1.92)
		),
		mesh(
			"armored_warhorse_tail",
			V(1.417, 4.989, 3.441),
			V(0, -2.101, 4.88),
			"tail",
			V(0, -0.751, 3.852)
		),
		mesh(
			"armored_warhorse_left_front_leg",
			V(1.832, 5.019, 1.832),
			V(-1, -3.959, -1.33),
			"strideA",
			V(-1.036, -2.527, -1.18)
		),
		mesh(
			"armored_warhorse_right_front_leg",
			V(1.843, 5.048, 1.843),
			V(1.2, -3.947, -1.34),
			"strideB",
			V(1.036, -2.527, -1.18)
		),
		mesh(
			"armored_warhorse_left_back_leg",
			V(1.854, 5.078, 1.854),
			V(-1, -3.935, 2.65),
			"strideB",
			V(-1.036, -2.527, 2.816)
		),
		mesh(
			"armored_warhorse_right_back_leg",
			V(1.865, 5.107, 1.865),
			V(1.2, -3.923, 2.64),
			"strideA",
			V(1.036, -2.527, 2.816)
		),
	},
}

MedievalBodies.goblin_archer = {
	size = V(9.4, 10.88, 9.8),
	body = {
		mesh("goblin_archer_body", V(4.2, 6.63, 4.2), V(-0.4, 0.085, 2)),
		mesh(
			"goblin_archer_face",
			V(9.456, 5.302, 7.042),
			V(0, 2.817, 1.39),
			"head",
			V(0, 0.149, 1.4)
		),
		mesh(
			"goblin_archer_left_arm",
			V(2.631, 8.43, 7.084),
			V(-2.2, -0.231, -1.42),
			"strideB",
			V(-1.548, -0.367, 1.4)
		),
		mesh(
			"goblin_archer_right_arm",
			V(2.647, 2.942, 2.647),
			V(2.2, -1.069, 0.97),
			"strideA",
			V(1.548, -0.367, 1.4)
		),
		mesh(
			"goblin_archer_left_leg",
			V(1.434, 3.308, 3.072),
			V(-0.8, -3.777, 0.56),
			"strideA",
			V(-0.86, -2.775, 1.4)
		),
		mesh(
			"goblin_archer_right_leg",
			V(1.442, 3.327, 3.09),
			V(1, -3.765, 0.55),
			"strideB",
			V(0.86, -2.775, 1.4)
		),
	},
}

MedievalBodies.silver_knight = {
	size = V(10.2, 12.75, 7.2),
	body = {
		mesh("silver_knight_body", V(3.8, 4.59, 3.4), V(0, -1.36, -0.1)),
		mesh(
			"silver_knight_face",
			V(3.823, 5.644, 5.432),
			V(0, 3.582, 0.89),
			"head",
			V(0, 0.836, -0.1)
		),
		mesh(
			"silver_knight_left_arm",
			V(3.846, 6.021, 3.846),
			V(-3.2, -1.506, -0.92),
			"strideB",
			V(-2.128, 0.228, -0.1)
		),
		mesh(
			"silver_knight_right_arm",
			V(3.868, 8.826, 4.683),
			V(3.2, 2.076, -1.33),
			"strideA",
			V(2.128, 0.228, -0.1)
		),
		mesh(
			"silver_knight_left_leg",
			V(1.843, 4.352, 2.662),
			V(-0.8, -4.202, -0.54),
			"strideA",
			V(-0.912, -2.964, -0.1)
		),
		mesh(
			"silver_knight_right_leg",
			V(1.854, 4.378, 2.678),
			V(1, -4.19, -0.55),
			"strideB",
			V(0.912, -2.964, -0.1)
		),
	},
}

MedievalBodies.club_ogre = {
	size = V(14.2, 12.92, 6.6),
	body = {
		mesh("club_ogre_body", V(5.8, 5.95, 5), V(0, -1.615, 0.8)),
		mesh(
			"club_ogre_face",
			V(5.432, 4.276, 3.018),
			V(0, 2.477, -0.21),
			"head",
			V(0, 0.855, 0.408)
		),
		mesh(
			"club_ogre_left_arm",
			V(3.441, 6.021, 3.441),
			V(-3.2, -1.421, 0.58),
			"strideB",
			V(-2.664, 0.263, 1)
		),
		mesh(
			"club_ogre_right_arm",
			V(5.497, 9.172, 5.497),
			V(4.4, 1.991, -0.63),
			"strideA",
			V(2.664, 0.263, 1)
		),
		mesh(
			"club_ogre_left_leg",
			V(4.301, 3.656, 3.482),
			V(-0.4, -4.627, 0.56),
			"strideA",
			V(-1.332, -3.881, 1)
		),
		mesh(
			"club_ogre_right_leg",
			V(4.326, 3.677, 3.502),
			V(0.4, -4.615, 0.55),
			"strideB",
			V(1.332, -3.881, 1)
		),
	},
}

MedievalBodies.stone_gargoyle = {
	size = V(14.2, 11.56, 9.8),
	body = {
		mesh("stone_gargoyle_body", V(4.2, 4.59, 3.4), V(0, -1.445, -1.2)),
		mesh(
			"stone_gargoyle_face",
			V(5.03, 4.96, 3.42),
			V(0, 2.817, -3.01),
			"head",
			V(0, 0.641, -2.264)
		),
		mesh(
			"stone_gargoyle_left_wing",
			V(6.679, 7.398, 1.012),
			V(-3.8, 2.149, -0.02),
			"wingL",
			V(-1.152, 0.353, -0.248)
		),
		mesh(
			"stone_gargoyle_right_wing",
			V(6.719, 7.442, 1.018),
			V(3.8, 2.161, -0.03),
			"wingR",
			V(1.152, 0.353, -0.248)
		),
		mesh(
			"stone_gargoyle_left_arm",
			V(2.253, 6.093, 4.301),
			V(-2.2, -2.077, -2.84),
			"strideB",
			V(-1.728, -0.079, -1.688)
		),
		mesh(
			"stone_gargoyle_right_arm",
			V(2.266, 6.129, 4.326),
			V(2.2, -2.065, -2.85),
			"strideA",
			V(1.728, -0.079, -1.688)
		),
		mesh(
			"stone_gargoyle_left_leg",
			V(1.865, 4.051, 3.937),
			V(-1.8, -3.753, -1.26),
			"strideA",
			V(-1.152, -3.103, -0.68)
		),
		mesh(
			"stone_gargoyle_right_leg",
			V(1.876, 4.074, 3.96),
			V(1.8, -3.741, -1.27),
			"strideB",
			V(1.152, -3.103, -0.68)
		),
		mesh(
			"stone_gargoyle_tail",
			V(3.563, 3.385, 5.659),
			V(1.2, -3.729, 2.12),
			"tail",
			V(0, -3.391, 0.04)
		),
	},
}

MedievalBodies.rune_wizard = {
	size = V(10.6, 13.77, 6.4),
	body = {
		mesh("rune_wizard_body", V(5.4, 6.63, 5.4), V(0, -3.57, 0.3)),
		mesh(
			"rune_wizard_face",
			V(5.432, 11.116, 5.432),
			V(0, 1.372, 0.49),
			"head",
			V(0, -0.346, 0.5)
		),
		mesh(
			"rune_wizard_left_arm",
			V(3.036, 2.925, 3.441),
			V(-2.6, -1.676, -0.32),
			"strideB",
			V(-1.728, -1.21, 0.5)
		),
		mesh(
			"rune_wizard_orb",
			V(3.054, 2.596, 2.647),
			V(-3.4, -0.304, -1.93),
			"orbit",
			V(-3.456, -0.346, -1.948)
		),
		mesh(
			"rune_wizard_right_arm",
			V(4.301, 13.056, 3.482),
			V(3.2, -0.462, -0.34),
			"strideA",
			V(1.728, -1.21, 0.5)
		),
	},
}

MedievalBodies.royal_unicorn = {
	size = V(13.8, 13.09, 12.2),
	body = {
		mesh("royal_unicorn_body", V(3.4, 3.57, 6.2), V(0, -1.19, -0.6)),
		mesh(
			"royal_unicorn_face",
			V(2.616, 8.722, 6.237),
			V(0, 2.222, -3.01),
			"head",
			V(0, -0.44, -2.62)
		),
		mesh(
			"royal_unicorn_tail",
			V(3.036, 6.71, 4.655),
			V(0, -2.016, 3.78),
			"tail",
			V(0, -0.58, 2)
		),
		mesh(
			"royal_unicorn_left_front_leg",
			V(1.425, 5.365, 1.832),
			V(-0.8, -3.874, -2.43),
			"strideA",
			V(-0.84, -2.12, -2.2)
		),
		mesh(
			"royal_unicorn_right_front_leg",
			V(1.434, 5.396, 1.843),
			V(0.8, -3.862, -2.44),
			"strideB",
			V(0.84, -2.12, -2.2)
		),
		mesh(
			"royal_unicorn_left_back_leg",
			V(1.854, 5.778, 1.854),
			V(-0.8, -3.68, 1.55),
			"strideB",
			V(-0.84, -2.12, 1.44)
		),
		mesh(
			"royal_unicorn_right_back_leg",
			V(1.865, 5.812, 1.865),
			V(1, -3.668, 1.54),
			"strideA",
			V(0.84, -2.12, 1.44)
		),
		mesh(
			"royal_unicorn_left_wing",
			V(6.46, 4.783, 5.21),
			V(-3.8, 0.424, 0.53),
			"wingL",
			V(-1.26, -0.44, -1.22)
		),
		mesh(
			"royal_unicorn_right_wing",
			V(6.498, 4.81, 5.24),
			V(3.8, 0.436, 0.52),
			"wingR",
			V(1.26, -0.44, -1.22)
		),
	},
}

MedievalBodies.black_knight = {
	size = V(11, 12.75, 8),
	body = {
		mesh("black_knight_body", V(4.2, 5.27, 3), V(0, -1.7, 0.3)),
		mesh(
			"black_knight_cape",
			V(5.835, 6.328, 2.213),
			V(0, -2.538, 2.29),
			"tail",
			V(0, 0.34, 1.524)
		),
		mesh(
			"black_knight_face",
			V(7.084, 5.677, 5.87),
			V(0, 3.594, 1.08),
			"head",
			V(0, 0.748, 0.3)
		),
		mesh(
			"black_knight_left_arm",
			V(4.276, 6.749, 5.09),
			V(-3.2, -0.644, -0.93),
			"strideB",
			V(-2.176, 0.204, 0.3)
		),
		mesh(
			"black_knight_right_arm",
			V(4.301, 8.53, 5.939),
			V(3.4, 1.408, -1.14),
			"strideA",
			V(2.176, 0.204, 0.3)
		),
		mesh(
			"black_knight_left_leg",
			V(1.442, 4.027, 2.266),
			V(-0.8, -4.36, -0.15),
			"strideA",
			V(-0.816, -3.332, 0.3)
		),
		mesh(
			"black_knight_right_leg",
			V(1.45, 4.051, 2.279),
			V(0.8, -4.348, -0.16),
			"strideB",
			V(0.816, -3.332, 0.3)
		),
	},
}

MedievalBodies.moss_wyvern = {
	size = V(17.4, 12.07, 14.8),
	body = {
		mesh("moss_wyvern_body", V(3, 5.27, 5.4), V(0, -0.85, -1.1)),
		mesh(
			"moss_wyvern_face",
			V(5.432, 7.696, 5.432),
			V(0, 2.222, -4.71),
			"head",
			V(0, -0.168, -3.388)
		),
		mesh(
			"moss_wyvern_left_wing",
			V(8.298, 8.774, 1.012),
			V(-4.6, 1.384, -1.72),
			"wingL",
			V(-1.24, -0.416, -2.148)
		),
		mesh(
			"moss_wyvern_right_wing",
			V(8.348, 8.826, 1.018),
			V(4.6, 1.396, -1.73),
			"wingR",
			V(1.24, -0.416, -2.148)
		),
		mesh(
			"moss_wyvern_left_leg",
			V(1.843, 5.048, 3.891),
			V(-1.4, -3.522, -1.94),
			"strideA",
			V(-1.116, -2.152, -1.156)
		),
		mesh(
			"moss_wyvern_right_leg",
			V(1.854, 5.078, 3.914),
			V(1.4, -3.51, -1.95),
			"strideB",
			V(1.116, -2.152, -1.156)
		),
		mesh(
			"moss_wyvern_tail",
			V(2.694, 4.403, 7.666),
			V(-0.2, -3.328, 3.64),
			"tail",
			V(0, -2.896, 1.076)
		),
	},
}

MedievalBodies.siege_bear = {
	size = V(7, 12.92, 9.8),
	body = {
		mesh("siege_bear_body", V(6.6, 4.93, 6.2), V(0, -1.785, 1)),
		mesh("siege_bear_turret", V(3.42, 6.328, 4.628), V(0, 3.327, 2.59)),
		mesh(
			"siege_bear_face",
			V(7.084, 4.645, 3.846),
			V(0, 0.619, -3.02),
			"head",
			V(0, -0.717, -1.728)
		),
		mesh(
			"siege_bear_left_front_leg",
			V(2.24, 5.019, 3.054),
			V(-1.6, -3.959, -1.23),
			"strideA",
			V(-1.488, -2.825, -0.736)
		),
		mesh(
			"siege_bear_right_front_leg",
			V(2.253, 5.048, 3.072),
			V(1.6, -3.947, -1.24),
			"strideB",
			V(1.488, -2.825, -0.736)
		),
		mesh(
			"siege_bear_left_back_leg",
			V(2.266, 5.078, 3.09),
			V(-1.6, -3.935, 2.35),
			"strideB",
			V(-1.488, -2.825, 2.86)
		),
		mesh(
			"siege_bear_right_back_leg",
			V(2.279, 5.107, 3.108),
			V(1.6, -3.923, 2.34),
			"strideA",
			V(1.488, -2.825, 2.86)
		),
	},
}

MedievalBodies.castle_golem = {
	size = V(11.8, 13.77, 4.2),
	body = {
		mesh("castle_golem_body", V(5.8, 5.95, 4.2), V(0, -1.19, 0)),
		mesh("castle_golem_face", V(3.42, 5.644, 3.42), V(0, 4.092, -0.01), "head", V(0, 0.95, 0)),
		mesh(
			"castle_golem_left_arm",
			V(3.846, 11.871, 3.846),
			V(-4, 0.364, -0.22),
			"strideB",
			V(-2.88, 0.23, 0)
		),
		mesh(
			"castle_golem_right_arm",
			V(3.868, 11.941, 3.868),
			V(4, 0.376, -0.23),
			"strideA",
			V(2.88, 0.23, 0)
		),
		mesh(
			"castle_golem_left_leg",
			V(3.072, 4.352, 3.482),
			V(-1.2, -4.712, -0.44),
			"strideA",
			V(-1.2, -3.97, 0)
		),
		mesh(
			"castle_golem_right_leg",
			V(3.09, 4.378, 3.502),
			V(1.4, -4.7, -0.45),
			"strideB",
			V(1.2, -3.97, 0)
		),
	},
}

MedievalBodies.crown_dragon = {
	size = V(17, 11.39, 16.4),
	body = {
		mesh("crown_dragon_body", V(3.4, 4.93, 5.4), V(0, -1.19, -0.9)),
		mesh(
			"crown_dragon_face",
			V(4.225, 7.696, 7.042),
			V(0, 1.882, -4.71),
			"head",
			V(0, -0.39, -2.9)
		),
		mesh(
			"crown_dragon_left_wing",
			V(7.894, 8.086, 1.012),
			V(-4.4, 1.214, -0.52),
			"wingL",
			V(-1.35, -0.57, -0.92)
		),
		mesh(
			"crown_dragon_right_wing",
			V(7.94, 8.134, 1.018),
			V(4.6, 1.226, -0.53),
			"wingR",
			V(1.35, -0.57, -0.92)
		),
		mesh(
			"crown_dragon_left_front_leg",
			V(1.843, 4.352, 2.662),
			V(-1.6, -3.352, -2.94),
			"strideA",
			V(-1.35, -2.55, -2.36)
		),
		mesh(
			"crown_dragon_right_front_leg",
			V(1.854, 4.378, 2.678),
			V(1.6, -3.34, -2.95),
			"strideB",
			V(1.35, -2.55, -2.36)
		),
		mesh(
			"crown_dragon_left_back_leg",
			V(2.279, 4.403, 3.108),
			V(-1.4, -3.498, 0.24),
			"strideB",
			V(-1.35, -2.55, 0.7)
		),
		mesh(
			"crown_dragon_right_back_leg",
			V(2.292, 4.429, 3.126),
			V(1.6, -3.486, 0.23),
			"strideA",
			V(1.35, -2.55, 0.7)
		),
		mesh(
			"crown_dragon_tail",
			V(4.402, 4.098, 8.594),
			V(-0.6, -3.134, 4.02),
			"tail",
			V(0, -2.37, 1.42)
		),
	},
}

MedievalBodies.dragon_king = {
	size = V(15, 11.39, 8.2),
	body = {
		mesh("dragon_king_body", V(3.4, 5.95, 3.4), V(0, -2.04, -0.4)),
		mesh(
			"dragon_king_cape",
			V(6.237, 6.328, 2.616),
			V(0, -2.198, 1.99),
			"tail",
			V(0, 0.51, 0.79)
		),
		mesh(
			"dragon_king_face",
			V(5.87, 6.021, 3.441),
			V(0, 2.744, -1.02),
			"head",
			V(0, 0.87, -0.38)
		),
		mesh(
			"dragon_king_left_wing",
			V(6.719, 7.442, 1.018),
			V(-4.2, 1.736, 0.77),
			"wingL",
			V(-1.26, 0.33, 0.88)
		),
		mesh(
			"dragon_king_right_wing",
			V(6.758, 7.485, 1.024),
			V(4.2, 1.748, 0.76),
			"wingR",
			V(1.26, 0.33, 0.88)
		),
		mesh(
			"dragon_king_left_arm",
			V(2.678, 5.078, 3.502),
			V(-2.4, -0.11, -0.85),
			"strideB",
			V(-1.89, 0.15, -0.2)
		),
		mesh(
			"dragon_king_right_arm",
			V(3.522, 7.925, 5.18),
			V(3, 1.262, -1.66),
			"strideA",
			V(1.89, 0.15, -0.2)
		),
		mesh(
			"dragon_king_left_leg",
			V(1.876, 3.72, 3.126),
			V(-0.8, -3.826, -1.07),
			"strideA",
			V(-0.864, -2.82, -0.2)
		),
		mesh(
			"dragon_king_right_leg",
			V(1.886, 3.741, 3.144),
			V(1, -3.814, -1.08),
			"strideB",
			V(0.864, -2.82, -0.2)
		),
		mesh(
			"dragon_king_tail",
			V(6.113, 3.404, 4.427),
			V(2.2, -3.632, 1.91),
			"tail",
			V(0, -3.09, 0.7)
		),
	},
}

MedievalBodies.high_king = {
	size = V(12.2, 12.75, 8.2),
	body = {
		mesh("high_king_body", V(6.6, 9.01, 6.2), V(0, 0.68, -1)),
		mesh(
			"high_king_head",
			V(1.811, 1.881, 1.811),
			V(0, 2.732, -1.21),
			"head",
			V(0, 1.662, -0.992)
		),
		mesh(
			"high_king_chin",
			V(1.822, 1.204, 1.822),
			V(0, 2.234, -1.02),
			"head",
			V(0, 1.662, -0.992)
		),
		mesh(
			"high_king_beard",
			V(3.461, 4.673, 3.054),
			V(0, 1.566, -1.23),
			"head",
			V(0, 1.796, -0.896)
		),
		mesh(
			"high_king_crown",
			V(3.482, 2.611, 3.482),
			V(0, 4.638, -1.04),
			"head",
			V(0, 1.796, -0.896)
		),
		mesh(
			"high_king_right_arm",
			V(5.15, 6.829, 3.09),
			V(3.6, 3.12, -1.45),
			"strideA",
			V(1.728, 0.932, -0.8)
		),
		mesh(
			"high_king_left_arm",
			V(3.108, 7.573, 3.937),
			V(-2.4, 1.772, -1.66),
			"strideB",
			V(-1.728, 0.932, -0.8)
		),
		mesh(
			"high_king_cape",
			V(6.46, 8.326, 2.709),
			V(0, -1.446, 2.73),
			"tail",
			V(0, 1.988, 1.888)
		),
		mesh("high_king_swords", V(11.528, 6.236, 0.629), V(0, 3.326, 2.12)),
		mesh(
			"high_king_left_banner",
			V(2.74, 8.78, 0.632),
			V(-4.6, 0.278, 0.91),
			"wingL",
			V(-3.456, 3.14, 1.12)
		),
		mesh(
			"high_king_right_banner",
			V(2.756, 8.83, 0.636),
			V(4.6, 0.29, 0.9),
			"wingR",
			V(3.456, 3.14, 1.12)
		),
		mesh(
			"high_king_left_front_leg",
			V(1.919, 4.531, 3.198),
			V(-2.4, -4.118, -2.51),
			"strideA",
			V(-2.208, -2.812, -1.952)
		),
		mesh(
			"high_king_right_front_leg",
			V(1.93, 4.556, 3.216),
			V(2.4, -4.106, -2.52),
			"strideB",
			V(2.208, -2.812, -1.952)
		),
		mesh(
			"high_king_left_back_leg",
			V(1.94, 4.582, 3.234),
			V(-2.4, -4.094, 0.47),
			"strideB",
			V(-2.208, -2.812, 1.12)
		),
		mesh(
			"high_king_right_back_leg",
			V(1.951, 4.607, 3.252),
			V(2.4, -4.082, 0.46),
			"strideA",
			V(2.208, -2.812, 1.12)
		),
	},
}

return MedievalBodies
