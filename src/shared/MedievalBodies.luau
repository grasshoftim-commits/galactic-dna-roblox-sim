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
	size = V(11.673, 10.643, 13.074),
	body = {
		mesh("battle_rooster_body", V(3.5, 4.634, 4.469), V(0, -0.955, -0.573)),
		mesh(
			"battle_rooster_head",
			V(3.818, 5.842, 5.527),
			V(0, 2.4, -2.816),
			"head",
			V(0, 0.415, -1.244)
		),
		mesh(
			"battle_rooster_jaws",
			V(1.12, 0.42, 1.657),
			V(0, 1.646, -3.716),
			"head",
			V(0, 2.381, -1.131)
		),
		mesh(
			"battle_rooster_left_wing",
			V(4.186, 1.705, 1.551),
			V(-3.174, 0.363, -0.458),
			"wingL",
			V(-1.36, -0.019, -0.763)
		),
		mesh(
			"battle_rooster_right_wing",
			V(4.186, 1.705, 1.551),
			V(3.174, 0.363, -0.458),
			"wingR",
			V(1.36, -0.019, -0.763)
		),
		mesh(
			"battle_rooster_left_leg",
			V(2.54, 3.924, 3.054),
			V(-0.8, -3.359, -0.718),
			"strideA",
			V(-0.8, -1.939, -0.213)
		),
		mesh(
			"battle_rooster_right_leg",
			V(2.54, 3.924, 3.054),
			V(0.8, -3.359, -0.718),
			"strideB",
			V(0.8, -1.939, -0.213)
		),
		mesh(
			"battle_rooster_tail",
			V(4.6, 4.649, 6.024),
			V(0, 0.557, 3.525),
			"tail",
			V(0, -1.319, 0.837)
		),
	},
}

MedievalBodies.squire_pig = {
	size = V(5.969, 8.98, 13.359),
	body = {
		mesh("squire_pig_body", V(5.7, 6.113, 7.206), V(0, 0.933, 0.928)),
		mesh(
			"squire_pig_head",
			V(4.636, 4.01, 6.873),
			V(0, 0.246, -3.243),
			"head",
			V(0, 0.62, -1.048)
		),
		mesh(
			"squire_pig_jaws",
			V(2.003, 1.325, 2.535),
			V(0, -1.181, -4.472),
			"head",
			V(0, 0.41, -1.766)
		),
		mesh(
			"squire_pig_front_left_leg",
			V(2.381, 3.736, 3.152),
			V(-1.794, -2.622, -0.973),
			"strideA",
			V(-1.794, -1.29, -0.862)
		),
		mesh(
			"squire_pig_front_right_leg",
			V(2.381, 3.736, 3.152),
			V(1.794, -2.622, -0.973),
			"strideB",
			V(1.794, -1.29, -0.862)
		),
		mesh(
			"squire_pig_hind_left_leg",
			V(2.381, 4.003, 3.164),
			V(-1.794, -2.488, 3.476),
			"strideB",
			V(-1.794, -1.29, 3.416)
		),
		mesh(
			"squire_pig_hind_right_leg",
			V(2.381, 4.003, 3.164),
			V(1.794, -2.488, 3.476),
			"strideA",
			V(1.794, -1.29, 3.416)
		),
		mesh("squire_pig_tail", V(0.5, 1.261, 2.469), V(0, 0.881, 5.445), "tail", V(0, 0.41, 4.37)),
		mesh(
			"squire_pig_ears",
			V(4.651, 1.006, 0.815),
			V(0, 1.116, -2.888),
			"head",
			V(0, 0.41, -3.33)
		),
		mesh(
			"squire_pig_helmet",
			V(3.978, 3.481, 3.603),
			V(0, 2.75, -3.342),
			"head",
			V(0, 0.41, -3.33)
		),
	},
}

MedievalBodies.dungeon_rat = {
	size = V(7.855, 10.257, 10.931),
	body = {
		mesh("dungeon_rat_body", V(3.528, 4.166, 3.163), V(0, -0.661, -0.612)),
		mesh(
			"dungeon_rat_head",
			V(3.954, 3.402, 5.041),
			V(0, 2.274, -2.694),
			"head",
			V(0, 1.171, -0.908)
		),
		mesh(
			"dungeon_rat_jaws",
			V(1.515, 1.142, 3.158),
			V(0, 1.36, -2.991),
			"head",
			V(0, 2.549, -0.174)
		),
		mesh(
			"dungeon_rat_left_arm",
			V(1.911, 5.965, 3.611),
			V(-2.458, -0.794, -1.236),
			"strideB",
			V(-2.141, 0.933, -0.434)
		),
		mesh(
			"dungeon_rat_right_arm",
			V(2.264, 4.014, 4.463),
			V(2.644, 0.182, -1.661),
			"strideA",
			V(2.141, 0.933, -0.434)
		),
		mesh(
			"dungeon_rat_left_leg",
			V(2.044, 3.147, 2.899),
			V(-1.026, -3.539, -0.917),
			"strideA",
			V(-0.95, -2.229, -0.434)
		),
		mesh(
			"dungeon_rat_right_leg",
			V(2.044, 3.147, 2.899),
			V(1.026, -3.539, -0.917),
			"strideB",
			V(0.95, -2.229, -0.434)
		),
		mesh(
			"dungeon_rat_ears",
			V(4.685, 1.824, 0.538),
			V(0, 4.216, -1.272),
			"head",
			V(0, 2.549, -1.508)
		),
		mesh("dungeon_rat_cheese", V(4.58, 3.4, 3.9), V(0, 0.071, 2.316)),
		mesh(
			"dungeon_rat_tail",
			V(0.9, 3.6, 5.099),
			V(0, -2.328, 2.916),
			"tail",
			V(0, -2.229, 0.666)
		),
	},
}

MedievalBodies.jester_frog = {
	size = V(10.52, 12.466, 10.52),
	body = {
		mesh("jester_frog_body", V(5.516, 3.588, 5.8), V(0, -1.889, 0)),
		mesh(
			"jester_frog_head",
			V(4.817, 3.721, 3.723),
			V(0, 0.965, -0.88),
			"head",
			V(0, -0.233, 0)
		),
		mesh(
			"jester_frog_left_arm",
			V(3.032, 4.538, 4.199),
			V(-3.05, -1.441, -1.083),
			"strideB",
			V(-2.13, -0.443, 0)
		),
		mesh(
			"jester_frog_right_arm",
			V(3.032, 4.538, 4.199),
			V(3.05, -1.441, -1.083),
			"strideA",
			V(2.13, -0.443, 0)
		),
		mesh(
			"jester_frog_left_leg",
			V(3.106, 3.281, 3.519),
			V(-1.242, -4.591, -0.692),
			"strideA",
			V(-1.15, -3.233, 0)
		),
		mesh(
			"jester_frog_right_leg",
			V(3.106, 3.281, 3.519),
			V(1.242, -4.591, -0.692),
			"strideB",
			V(1.15, -3.233, 0)
		),
		mesh("jester_frog_hat", V(10.463, 4.547, 5.86), V(0, 3.96, 0.815), "head", V(0, -0.233, 0)),
		mesh("jester_frog_balls", V(10.52, 2.04, 10.52), V(0, 1.367, 0), "orbit", V(0, 0.967, 0)),
	},
}

MedievalBodies.armored_warhorse = {
	size = V(4.584, 13.88, 15.898),
	body = {
		mesh("armored_warhorse_body", V(3.647, 5.447, 8.796), V(0, 0.383, 0.049)),
		mesh(
			"armored_warhorse_head",
			V(3.136, 4.878, 6.618),
			V(0, 1.952, -4.64),
			"head",
			V(0, 0.59, -2.532)
		),
		mesh(
			"armored_warhorse_jaws",
			V(1.573, 0.846, 2.789),
			V(0, 2.17, -6.21),
			"head",
			V(0, 3.26, -3.832)
		),
		mesh(
			"armored_warhorse_front_left_leg",
			V(1.916, 7.584, 2.787),
			V(-1.334, -3.148, -2.282),
			"strideA",
			V(-1.334, -0.34, -2.298)
		),
		mesh(
			"armored_warhorse_front_right_leg",
			V(1.916, 7.584, 2.787),
			V(1.334, -3.148, -2.282),
			"strideB",
			V(1.334, -0.34, -2.298)
		),
		mesh(
			"armored_warhorse_hind_left_leg",
			V(1.916, 7.711, 3.066),
			V(-1.334, -3.084, 3.01),
			"strideB",
			V(-1.334, -0.34, 3.084)
		),
		mesh(
			"armored_warhorse_hind_right_leg",
			V(1.916, 7.711, 3.066),
			V(1.334, -3.084, 3.01),
			"strideA",
			V(1.334, -0.34, 3.084)
		),
		mesh(
			"armored_warhorse_tail",
			V(1.917, 2.812, 3.842),
			V(0, -0.059, 6.028),
			"tail",
			V(0, 0.46, 4.31)
		),
		mesh(
			"armored_warhorse_ears",
			V(2.426, 1.355, 0.502),
			V(0, 4.67, -4.785),
			"head",
			V(0, 3.26, -4.89)
		),
		mesh(
			"armored_warhorse_mane",
			V(0.7, 5.235, 6.8),
			V(0, 3.043, -3.39),
			"head",
			V(0, 0.86, -2.69)
		),
		mesh(
			"armored_warhorse_armor",
			V(2.72, 6.843, 5.741),
			V(0, 3.519, -4.754),
			"head",
			V(0, 0.86, -2.69)
		),
	},
}

MedievalBodies.goblin_archer = {
	size = V(8.667, 12.091, 11.567),
	body = {
		mesh("goblin_archer_body", V(3.417, 5.85, 3.435), V(-0.092, -0.259, 3.266)),
		mesh(
			"goblin_archer_head",
			V(4.363, 3.601, 4.608),
			V(0, 1.658, 1.687),
			"head",
			V(0, 0.366, 2.883)
		),
		mesh(
			"goblin_archer_left_arm",
			V(2.208, 3.726, 4.527),
			V(-2.489, -0.601, 1.517),
			"strideB",
			V(-1.969, 0.149, 2.883)
		),
		mesh(
			"goblin_archer_right_arm",
			V(2.914, 2.918, 6.143),
			V(2.877, -0.197, 0.709),
			"strideA",
			V(1.969, 0.149, 2.883)
		),
		mesh(
			"goblin_archer_left_leg",
			V(2.032, 3.585, 2.315),
			V(-1.026, -4.253, 2.729),
			"strideA",
			V(-0.95, -2.734, 2.883)
		),
		mesh(
			"goblin_archer_right_leg",
			V(2.032, 3.585, 2.315),
			V(1.026, -4.253, 2.729),
			"strideB",
			V(0.95, -2.734, 2.883)
		),
		mesh(
			"goblin_archer_ears",
			V(6.992, 0.957, 0.786),
			V(0, 2.55, 2.99),
			"head",
			V(0, 1.886, 2.583)
		),
		mesh(
			"goblin_archer_hat",
			V(4.56, 3.008, 5.2),
			V(0.12, 4.542, 3.183),
			"head",
			V(0, 0.366, 2.883)
		),
	},
}

MedievalBodies.silver_knight = {
	size = V(9.597, 12.971, 8.9),
	body = {
		mesh("silver_knight_body", V(8.8, 8, 4.55), V(0, -0.272, 2.175)),
		mesh(
			"silver_knight_head",
			V(3.293, 5.16, 5.261),
			V(0, 3.905, 1.331),
			"head",
			V(0, 1.828, 1.45)
		),
		mesh(
			"silver_knight_left_arm",
			V(2.654, 7.228, 4.76),
			V(-3.037, -0.16, 0.561),
			"strideB",
			V(-2.613, 1.555, 1.45)
		),
		mesh(
			"silver_knight_right_arm",
			V(2.654, 6.552, 5.038),
			V(3.037, 0.179, 0.422),
			"strideA",
			V(2.613, 1.555, 1.45)
		),
		mesh(
			"silver_knight_left_leg",
			V(2.468, 4.752, 2.81),
			V(-1.134, -4.109, 1.241),
			"strideA",
			V(-1.05, -2.072, 1.45)
		),
		mesh(
			"silver_knight_right_leg",
			V(2.468, 4.752, 2.81),
			V(1.134, -4.109, 1.241),
			"strideB",
			V(1.05, -2.072, 1.45)
		),
	},
}

MedievalBodies.club_ogre = {
	size = V(13.718, 12.294, 8.888),
	body = {
		mesh("club_ogre_body", V(5.488, 5.965, 4.494), V(0, -0.664, 2.197)),
		mesh("club_ogre_head", V(4.59, 4.973, 3.797), V(0, 3.558, 1.222), "head", V(0, 1.853, 2.5)),
		mesh(
			"club_ogre_left_arm",
			V(3.773, 5.906, 6.238),
			V(-4.157, 0.878, 1.159),
			"strideB",
			V(-3.378, 1.552, 2.5)
		),
		mesh(
			"club_ogre_right_arm",
			V(3.208, 9.142, 5.122),
			V(3.874, -0.74, 1.717),
			"strideA",
			V(3.378, 1.552, 2.5)
		),
		mesh(
			"club_ogre_left_leg",
			V(3.123, 4.023, 4.449),
			V(-1.458, -4.107, 1.72),
			"strideA",
			V(-1.35, -2.447, 2.5)
		),
		mesh(
			"club_ogre_right_leg",
			V(3.123, 4.023, 4.449),
			V(1.458, -4.107, 1.72),
			"strideB",
			V(1.35, -2.447, 2.5)
		),
	},
}

MedievalBodies.stone_gargoyle = {
	size = V(15.724, 12.707, 11.673),
	body = {
		mesh("stone_gargoyle_body", V(4.508, 5.696, 4.69), V(0, -0.161, -0.915)),
		mesh(
			"stone_gargoyle_head",
			V(3.954, 3.342, 4.394),
			V(0, 2.388, -3.639),
			"head",
			V(0, 1.547, -1.952)
		),
		mesh(
			"stone_gargoyle_jaws",
			V(2.039, 1.284, 2.379),
			V(0, 1.424, -4.138),
			"head",
			V(0, 2.634, -1.718)
		),
		mesh(
			"stone_gargoyle_left_arm",
			V(2.931, 8.013, 5.042),
			V(-3.343, -0.992, -2.265),
			"strideB",
			V(-2.768, 1.267, -1.121)
		),
		mesh(
			"stone_gargoyle_right_arm",
			V(2.931, 8.013, 5.042),
			V(3.343, -0.992, -2.265),
			"strideA",
			V(2.768, 1.267, -1.121)
		),
		mesh(
			"stone_gargoyle_left_leg",
			V(2.697, 4.211, 4.221),
			V(-1.35, -4.224, -1.975),
			"strideA",
			V(-1.25, -2.453, -1.121)
		),
		mesh(
			"stone_gargoyle_right_leg",
			V(2.697, 4.211, 4.221),
			V(1.35, -4.224, -1.975),
			"strideB",
			V(1.25, -2.453, -1.121)
		),
		mesh(
			"stone_gargoyle_horns",
			V(3.867, 2.953, 1.358),
			V(0, 4.877, -2.919),
			"head",
			V(0, 2.634, -3.052)
		),
		mesh(
			"stone_gargoyle_ears",
			V(4.133, 0.86, 0.699),
			V(0, 3.236, -2.677),
			"head",
			V(0, 2.634, -3.052)
		),
		mesh(
			"stone_gargoyle_left_wing",
			V(6.924, 5.273, 2.304),
			V(-4.176, 3.025, 0.063),
			"wingL",
			V(-1.2, 1.047, -0.521)
		),
		mesh(
			"stone_gargoyle_right_wing",
			V(6.924, 5.273, 2.304),
			V(4.176, 3.025, 0.063),
			"wingR",
			V(1.2, 1.047, -0.521)
		),
		mesh(
			"stone_gargoyle_tail",
			V(1.33, 2.719, 6.19),
			V(0, -3.066, 2.741),
			"tail",
			V(0, -2.553, -0.021)
		),
	},
}

MedievalBodies.rune_wizard = {
	size = V(8.915, 14.608, 9.003),
	body = {
		mesh("rune_wizard_body", V(4.985, 8, 4.6), V(-0.001, -3.304, -0.139)),
		mesh(
			"rune_wizard_head",
			V(3.954, 5.924, 3.877),
			V(0, 0.513, -0.644),
			"head",
			V(0, 0.596, -0.339)
		),
		mesh(
			"rune_wizard_left_arm",
			V(2.564, 5.547, 4.575),
			V(-2.836, -0.96, -1.46),
			"strideB",
			V(-2.296, 0.344, -0.339)
		),
		mesh(
			"rune_wizard_right_arm",
			V(2.748, 4.282, 4.988),
			V(2.937, -0.327, -1.666),
			"strideA",
			V(2.296, 0.344, -0.339)
		),
		mesh(
			"rune_wizard_hat",
			V(5.8, 4.156, 5.658),
			V(0, 5.226, -0.568),
			"head",
			V(0, 0.596, -0.339)
		),
		mesh(
			"rune_wizard_runes",
			V(8.915, 2.7, 7.822),
			V(0, -1.704, 0.591),
			"orbit",
			V(0, -2.104, -0.339)
		),
	},
}

MedievalBodies.royal_unicorn = {
	size = V(18.563, 15.168, 16.493),
	body = {
		mesh("royal_unicorn_body", V(3.4, 3.31, 8.696), V(0, -0.604, -0.199)),
		mesh(
			"royal_unicorn_head",
			V(3.136, 4.878, 6.618),
			V(0, 1.308, -4.938),
			"head",
			V(0, -0.054, -2.83)
		),
		mesh(
			"royal_unicorn_jaws",
			V(1.573, 0.846, 2.789),
			V(0, 1.526, -6.508),
			"head",
			V(0, 2.616, -4.13)
		),
		mesh(
			"royal_unicorn_front_left_leg",
			V(1.916, 7.584, 2.787),
			V(-1.334, -3.792, -2.58),
			"strideA",
			V(-1.334, -0.984, -2.596)
		),
		mesh(
			"royal_unicorn_front_right_leg",
			V(1.916, 7.584, 2.787),
			V(1.334, -3.792, -2.58),
			"strideB",
			V(1.334, -0.984, -2.596)
		),
		mesh(
			"royal_unicorn_hind_left_leg",
			V(1.916, 7.711, 3.066),
			V(-1.334, -3.728, 2.712),
			"strideB",
			V(-1.334, -0.984, 2.786)
		),
		mesh(
			"royal_unicorn_hind_right_leg",
			V(1.916, 7.711, 3.066),
			V(1.334, -3.728, 2.712),
			"strideA",
			V(1.334, -0.984, 2.786)
		),
		mesh(
			"royal_unicorn_tail",
			V(2.4, 3.494, 4.438),
			V(0, -1.044, 6.028),
			"tail",
			V(0, -0.184, 4.012)
		),
		mesh(
			"royal_unicorn_ears",
			V(2.426, 1.355, 0.502),
			V(0, 4.026, -5.083),
			"head",
			V(0, 2.616, -5.188)
		),
		mesh(
			"royal_unicorn_mane",
			V(0.7, 5.235, 6.8),
			V(0, 2.399, -3.688),
			"head",
			V(0, 0.216, -2.988)
		),
		mesh(
			"royal_unicorn_horn",
			V(0.506, 4.266, 1.802),
			V(0, 5.451, -6.587),
			"head",
			V(0, 2.616, -5.188)
		),
		mesh(
			"royal_unicorn_left_wing",
			V(7.487, 3.962, 2.389),
			V(-4.473, 1.861, -0.717),
			"wingL",
			V(-1.2, 0.516, -1.388)
		),
		mesh(
			"royal_unicorn_right_wing",
			V(7.487, 3.962, 2.389),
			V(4.473, 1.861, -0.717),
			"wingR",
			V(1.2, 0.516, -1.388)
		),
	},
}

MedievalBodies.black_knight = {
	size = V(11.33, 13.433, 9.815),
	body = {
		mesh("black_knight_body", V(10.6, 9.8, 3.064), V(0, -0.201, 1.53)),
		mesh(
			"black_knight_head",
			V(3.407, 5.323, 5.442),
			V(0, 4.055, 1.546),
			"head",
			V(0, 1.899, 1.658)
		),
		mesh(
			"black_knight_left_arm",
			V(3.256, 7.787, 5.481),
			V(-3.484, 0.046, 0.732),
			"strideB",
			V(-2.968, 1.612, 1.658)
		),
		mesh(
			"black_knight_right_arm",
			V(3.256, 7.308, 5.638),
			V(3.484, 0.285, 0.653),
			"strideA",
			V(2.968, 1.612, 1.658)
		),
		mesh(
			"black_knight_left_leg",
			V(2.758, 4.871, 3.141),
			V(-1.242, -4.281, 1.413),
			"strideA",
			V(-1.15, -2.201, 1.658)
		),
		mesh(
			"black_knight_right_leg",
			V(2.758, 4.871, 3.141),
			V(1.242, -4.281, 1.413),
			"strideB",
			V(1.15, -2.201, 1.658)
		),
		mesh(
			"black_knight_horns",
			V(6.422, 2.15, 1.654),
			V(0, 4.735, 1.36),
			"head",
			V(0, 3.324, 1.358)
		),
		mesh(
			"black_knight_cape",
			V(5.426, 7.704, 1.899),
			V(0, -2.049, 3.958),
			"tail",
			V(0, 1.699, 3.158)
		),
	},
}

MedievalBodies.moss_wyvern = {
	size = V(18.459, 12.755, 18.978),
	body = {
		mesh("moss_wyvern_body", V(3.865, 4.274, 5.53), V(0, -0.369, -0.767)),
		mesh(
			"moss_wyvern_head",
			V(3.954, 6.205, 8.554),
			V(0, 1.945, -5.212),
			"head",
			V(0, -0.235, -2.915)
		),
		mesh(
			"moss_wyvern_jaws",
			V(2.094, 1.218, 3.234),
			V(0, 2.341, -7.357),
			"head",
			V(0, 3.623, -4.501)
		),
		mesh(
			"moss_wyvern_left_leg",
			V(2.534, 6.358, 4.44),
			V(-1.308, -3.177, -1.144),
			"strideA",
			V(-1.283, -1.086, -0.535)
		),
		mesh(
			"moss_wyvern_right_leg",
			V(2.534, 6.358, 4.44),
			V(1.308, -3.177, -1.144),
			"strideB",
			V(1.283, -1.086, -0.535)
		),
		mesh(
			"moss_wyvern_tail",
			V(2, 4.449, 8.893),
			V(0, 0.342, 5.043),
			"tail",
			V(0, -0.878, 0.985)
		),
		mesh(
			"moss_wyvern_horns",
			V(3.8, 2.055, 3.569),
			V(0, 5.35, -3.85),
			"head",
			V(0, 3.623, -5.835)
		),
		mesh(
			"moss_wyvern_frill",
			V(5.655, 1.249, 0.607),
			V(0, 4.086, -5.631),
			"head",
			V(0, 3.623, -5.835)
		),
		mesh(
			"moss_wyvern_left_wing",
			V(8.544, 5.832, 2.744),
			V(-4.719, 2.385, -0.675),
			"wingL",
			V(-1, 0.223, -1.435)
		),
		mesh(
			"moss_wyvern_right_wing",
			V(8.544, 5.832, 2.744),
			V(4.719, 2.385, -0.675),
			"wingR",
			V(1, 0.223, -1.435)
		),
	},
}

MedievalBodies.siege_bear = {
	size = V(8.6, 15.43, 14.482),
	body = {
		mesh("siege_bear_body", V(8.6, 4.798, 9.057), V(0, -1.814, 1.89)),
		mesh(
			"siege_bear_head",
			V(4.909, 4.185, 7.476),
			V(0, -1.338, -3.503),
			"head",
			V(0, -1.238, -0.757)
		),
		mesh(
			"siege_bear_jaws",
			V(2.12, 1.596, 3.042),
			V(0, -2.554, -4.93),
			"head",
			V(0, -1.015, -1.881)
		),
		mesh(
			"siege_bear_front_left_leg",
			V(3.123, 5.45, 5.188),
			V(-2.024, -4.962, -1.127),
			"strideA",
			V(-2.024, -3.015, -0.517)
		),
		mesh(
			"siege_bear_front_right_leg",
			V(3.123, 5.45, 5.188),
			V(2.024, -4.962, -1.127),
			"strideB",
			V(2.024, -3.015, -0.517)
		),
		mesh(
			"siege_bear_hind_left_leg",
			V(3.123, 5.812, 4.943),
			V(-2.024, -4.781, 4.769),
			"strideB",
			V(-2.024, -3.015, 5.003)
		),
		mesh(
			"siege_bear_hind_right_leg",
			V(3.123, 5.812, 4.943),
			V(2.024, -4.781, 4.769),
			"strideA",
			V(2.024, -3.015, 5.003)
		),
		mesh(
			"siege_bear_ears",
			V(4.139, 1.285, 0.702),
			V(0, 0.546, -3.352),
			"head",
			V(0, -1.015, -3.537)
		),
		mesh("siege_bear_turret", V(4.168, 7.63, 4.694), V(0, 3.9, 2.726)),
		mesh(
			"siege_bear_helmet",
			V(7.956, 2.912, 3.611),
			V(0, 1.129, -3.626),
			"head",
			V(0, -1.015, -3.537)
		),
	},
}

MedievalBodies.castle_golem = {
	size = V(11.5, 14.631, 5.534),
	body = {
		mesh("castle_golem_body", V(5.88, 5.05, 4.186), V(0, -1.132, 0.242)),
		mesh(
			"castle_golem_head",
			V(4.184, 6.581, 4.253),
			V(0, 4.025, 0.065),
			"head",
			V(0, 1.293, 0.499)
		),
		mesh(
			"castle_golem_jaws",
			V(3.432, 1.278, 2.762),
			V(0, 1.529, -0.807),
			"head",
			V(0, 2.2, 0.555)
		),
		mesh(
			"castle_golem_left_arm",
			V(3.6, 12.661, 5.117),
			V(-3.95, 0.063, -0.209),
			"strideB",
			V(-3.633, 0.978, 0.499)
		),
		mesh(
			"castle_golem_right_arm",
			V(3.6, 12.661, 5.117),
			V(3.95, 0.063, -0.209),
			"strideA",
			V(3.633, 0.978, 0.499)
		),
		mesh(
			"castle_golem_left_leg",
			V(4.335, 4.487, 4.731),
			V(-1.62, -5.072, 0.402),
			"strideA",
			V(-1.5, -3.207, 0.499)
		),
		mesh(
			"castle_golem_right_leg",
			V(4.335, 4.487, 4.731),
			V(1.62, -5.072, 0.402),
			"strideB",
			V(1.5, -3.207, 0.499)
		),
	},
}

MedievalBodies.crown_dragon = {
	size = V(19.277, 13.048, 21.048),
	body = {
		mesh("crown_dragon_body", V(4.513, 5.228, 9.021), V(0, -0.344, -0.745)),
		mesh(
			"crown_dragon_head",
			V(5.61, 6.092, 8.429),
			V(0, 1.552, -6.309),
			"head",
			V(0, -0.259, -3.469)
		),
		mesh(
			"crown_dragon_jaws",
			V(2.383, 1.472, 3.606),
			V(0, 1.561, -8.142),
			"head",
			V(0, 2.976, -4.931)
		),
		mesh(
			"crown_dragon_front_left_leg",
			V(2.839, 6.034, 5.184),
			V(-1.61, -3.482, -3.963),
			"strideA",
			V(-1.61, -1.299, -3.229)
		),
		mesh(
			"crown_dragon_front_right_leg",
			V(2.839, 6.034, 5.184),
			V(1.61, -3.482, -3.963),
			"strideB",
			V(1.61, -1.299, -3.229)
		),
		mesh(
			"crown_dragon_hind_left_leg",
			V(2.839, 6.341, 4.845),
			V(-1.61, -3.328, 1.932),
			"strideB",
			V(-1.61, -1.299, 2.291)
		),
		mesh(
			"crown_dragon_hind_right_leg",
			V(2.839, 6.341, 4.845),
			V(1.61, -3.328, 1.932),
			"strideA",
			V(1.61, -1.299, 2.291)
		),
		mesh(
			"crown_dragon_tail",
			V(2.2, 3.181, 7.979),
			V(0, -1.534, 6.535),
			"tail",
			V(0, -1.024, 3.251)
		),
		mesh(
			"crown_dragon_horns",
			V(4.325, 2.36, 4.085),
			V(0, 4.931, -4.201),
			"head",
			V(0, 2.976, -6.449)
		),
		mesh(
			"crown_dragon_left_wing",
			V(8.719, 5.531, 2.762),
			V(-5.049, 2.628, -1.357),
			"wingL",
			V(-1.225, 0.591, -2.149)
		),
		mesh(
			"crown_dragon_right_wing",
			V(8.719, 5.531, 2.762),
			V(5.049, 2.628, -1.357),
			"wingR",
			V(1.225, 0.591, -2.149)
		),
		mesh(
			"crown_dragon_crown",
			V(4.022, 2.376, 3.88),
			V(0, 5.336, -6.59),
			"head",
			V(0, 2.976, -6.449)
		),
	},
}

MedievalBodies.dragon_king = {
	size = V(17.26, 13.332, 14.681),
	body = {
		mesh("dragon_king_body", V(4.9, 7.2, 3.168), V(0, -1.366, -0.896)),
		mesh(
			"dragon_king_head",
			V(3.954, 3.533, 4.408),
			V(0, 3.316, -2.24),
			"head",
			V(0, 2.134, -0.77)
		),
		mesh(
			"dragon_king_jaws",
			V(2.039, 1.288, 2.666),
			V(0, 2.444, -2.602),
			"head",
			V(0, 3.657, -0.036)
		),
		mesh(
			"dragon_king_left_arm",
			V(3.014, 7.53, 5.54),
			V(-3.464, 0.23, -1.856),
			"strideB",
			V(-2.984, 1.84, -0.77)
		),
		mesh(
			"dragon_king_right_arm",
			V(3.174, 6.896, 5.674),
			V(3.544, 0.547, -1.923),
			"strideA",
			V(2.984, 1.84, -0.77)
		),
		mesh(
			"dragon_king_left_leg",
			V(2.782, 4.939, 4.356),
			V(-1.296, -4.172, -1.654),
			"strideA",
			V(-1.2, -2.066, -0.77)
		),
		mesh(
			"dragon_king_right_leg",
			V(2.782, 4.939, 4.356),
			V(1.296, -4.172, -1.654),
			"strideB",
			V(1.2, -2.066, -0.77)
		),
		mesh(
			"dragon_king_horns",
			V(3.8, 1.934, 3.374),
			V(0, 5.307, 0.524),
			"head",
			V(0, 3.657, -1.37)
		),
		mesh(
			"dragon_king_crown",
			V(3.448, 1.943, 3.409),
			V(0, 5.658, -1.494),
			"head",
			V(0, 3.657, -1.37)
		),
		mesh(
			"dragon_king_left_wing",
			V(7.716, 5.617, 2.472),
			V(-4.555, 3.857, 1.016),
			"wingL",
			V(-1.2, 1.734, 0.33)
		),
		mesh(
			"dragon_king_right_wing",
			V(7.716, 5.617, 2.472),
			V(4.555, 3.857, 1.016),
			"wingR",
			V(1.2, 1.734, 0.33)
		),
		mesh(
			"dragon_king_cape",
			V(4.285, 6.905, 1.897),
			V(0, -1.713, 1.531),
			"tail",
			V(0, 1.634, 0.73)
		),
		mesh(
			"dragon_king_tail",
			V(1.368, 2.975, 6.611),
			V(0, -3.553, 4.035),
			"tail",
			V(0, -2.466, 1.13)
		),
	},
}

MedievalBodies.high_king = {
	size = V(12.42, 14.6, 15.031),
	body = {
		mesh("high_king_body", V(4.312, 6.8, 7.895), V(0, -1.2, 0.241)),
		mesh(
			"high_king_front_left_leg",
			V(2.468, 5.216, 3.33),
			V(-1.564, -4.692, -1.957),
			"strideA",
			V(-1.564, -2.8, -1.877)
		),
		mesh(
			"high_king_front_right_leg",
			V(2.468, 5.216, 3.33),
			V(1.564, -4.692, -1.957),
			"strideB",
			V(1.564, -2.8, -1.877)
		),
		mesh(
			"high_king_hind_left_leg",
			V(2.468, 5.47, 3.345),
			V(-1.564, -4.565, 3.028),
			"strideB",
			V(-1.564, -2.8, 2.953)
		),
		mesh(
			"high_king_hind_right_leg",
			V(2.468, 5.47, 3.345),
			V(1.564, -4.565, 3.028),
			"strideA",
			V(1.564, -2.8, 2.953)
		),
		mesh(
			"high_king_tail",
			V(1.789, 4.012, 3.817),
			V(0, -3.23, 5.607),
			"tail",
			V(0, -1.7, 3.943)
		),
		mesh(
			"high_king_head",
			V(3.818, 4.051, 3.75),
			V(0, 2.851, -1.959),
			"head",
			V(0, 2.1, -1.757)
		),
		mesh(
			"high_king_left_arm",
			V(2.763, 6.511, 4.85),
			V(-3.092, 0.505, -2.691),
			"strideB",
			V(-2.613, 1.862, -1.757)
		),
		mesh(
			"high_king_right_arm",
			V(2.763, 6.033, 4.954),
			V(3.092, 0.745, -2.743),
			"strideA",
			V(2.613, 1.862, -1.757)
		),
		mesh(
			"high_king_beard",
			V(2.461, 3.731, 1.04),
			V(0, 1.358, -3.208),
			"head",
			V(0, 2.1, -1.757)
		),
		mesh(
			"high_king_crown",
			V(3.329, 2.086, 3.292),
			V(0, 5.537, -2.077),
			"head",
			V(0, 3.5, -1.957)
		),
		mesh("high_king_swords", V(12.42, 7.6, 1.7), V(0, 3.5, -0.057)),
		mesh(
			"high_king_left_banner",
			V(3.931, 7.244, 0.928),
			V(-3.435, 2.078, 3.358),
			"wingL",
			V(-1.7, -0.9, 3.043)
		),
		mesh(
			"high_king_right_banner",
			V(3.931, 7.244, 0.928),
			V(3.435, 2.078, 3.358),
			"wingR",
			V(1.7, -0.9, 3.043)
		),
	},
}

return MedievalBodies
