--!strict
-- The creatures of the planet Shadow. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local ShadowBodies: { [string]: Sculpted } = {}

ShadowBodies.shadow_imp = {
	size = V(9, 9.52, 5.4),
	body = {
		mesh("shadow_imp_body", V(2.6, 2.55, 2.2), V(0, -1.955, -0.8)),
		mesh(
			"shadow_imp_head",
			V(9.054, 3.591, 3.018),
			V(0, 0.777, -1.01),
			"head",
			V(0, -0.875, -1)
		),
		mesh(
			"shadow_imp_horns",
			V(3.846, 3.269, 1.822),
			V(0, 3.169, -1.22),
			"head",
			V(0, -0.875, -1)
		),
		mesh(
			"shadow_imp_left_arm",
			V(2.647, 3.634, 2.647),
			V(-2, -2.599, -1.43),
			"strideB",
			V(-1.2, -1.475, -0.8)
		),
		mesh(
			"shadow_imp_right_arm",
			V(2.662, 3.656, 2.662),
			V(2.2, -2.587, -1.44),
			"strideA",
			V(1.2, -1.475, -0.8)
		),
		mesh(
			"shadow_imp_left_wing",
			V(3.09, 2.977, 0.618),
			V(-2.4, -0.705, 0.35),
			"wingL",
			V(-1, -1.075, 0.2)
		),
		mesh(
			"shadow_imp_right_wing",
			V(3.108, 2.994, 0.622),
			V(2.4, -0.693, 0.34),
			"wingR",
			V(1, -1.075, 0.2)
		),
		mesh(
			"shadow_imp_left_leg",
			V(1.459, 2.657, 1.876),
			V(-0.6, -3.401, -1.27),
			"strideA",
			V(-0.68, -3.075, -0.8)
		),
		mesh(
			"shadow_imp_right_leg",
			V(1.467, 2.672, 1.886),
			V(0.8, -3.389, -1.28),
			"strideB",
			V(0.68, -3.075, -0.8)
		),
		mesh(
			"shadow_imp_tail",
			V(2.319, 5.196, 3.162),
			V(0.2, -0.827, 1.11),
			"tail",
			V(0, -2.675, 0)
		),
	},
}

ShadowBodies.eye_bat = {
	size = V(12.6, 7.31, 7),
	body = {
		mesh("eye_bat_body", V(4.6, 5.27, 4.2), V(0, 0.51, -1.4)),
		mesh(
			"eye_bat_left_wing",
			V(5.432, 4.96, 1.006),
			V(-3.4, 1.202, -0.41),
			"wingL",
			V(-1.33, -0.41, -0.43)
		),
		mesh(
			"eye_bat_right_wing",
			V(5.465, 4.989, 1.012),
			V(3.6, 1.214, -0.42),
			"wingR",
			V(1.33, -0.41, -0.43)
		),
		mesh(
			"eye_bat_left_leg",
			V(1.018, 2.25, 1.425),
			V(-0.8, -2.514, -1.03),
			"strideA",
			V(-0.76, -1.74, -0.62)
		),
		mesh(
			"eye_bat_right_leg",
			V(1.024, 2.263, 1.434),
			V(1, -2.502, -1.04),
			"strideB",
			V(0.76, -1.74, -0.62)
		),
		mesh("eye_bat_tail", V(1.442, 1.926, 3.502), V(0, -1.13, 1.75), "tail", V(0, -1.17, 0.52)),
	},
}

ShadowBodies.night_cat = {
	size = V(5.8, 10.37, 9.2),
	body = {
		mesh("night_cat_body", V(2.6, 2.89, 5.8), V(0, -1.7, -0.3)),
		mesh(
			"night_cat_head",
			V(4.628, 5.302, 3.42),
			V(0, 0.522, -2.91),
			"head",
			V(0, -0.868, -2.508)
		),
		mesh(
			"night_cat_front_left_leg",
			V(1.417, 3.957, 1.822),
			V(-0.8, -3.206, -2.12),
			"strideA",
			V(-0.81, -2.156, -1.956)
		),
		mesh(
			"night_cat_front_right_leg",
			V(1.425, 3.98, 1.832),
			V(1, -3.194, -2.13),
			"strideB",
			V(0.81, -2.156, -1.956)
		),
		mesh(
			"night_cat_hind_left_leg",
			V(1.843, 4.004, 1.843),
			V(-0.8, -3.182, 1.26),
			"strideB",
			V(-0.81, -2.156, 1.356)
		),
		mesh(
			"night_cat_hind_right_leg",
			V(1.854, 4.027, 1.854),
			V(1, -3.17, 1.25),
			"strideA",
			V(0.81, -2.156, 1.356)
		),
		mesh(
			"night_cat_tail",
			V(3.522, 7.221, 3.108),
			V(-1.2, 1.772, 3.04),
			"tail",
			V(0, -1.236, 2.276)
		),
		mesh(
			"night_cat_second_tail",
			V(3.543, 7.263, 3.126),
			V(1.2, 1.784, 3.03),
			"tail",
			V(0, -1.236, 2.276)
		),
	},
}

ShadowBodies.lantern_ghost = {
	size = V(9.4, 11.39, 8),
	body = {
		mesh("lantern_ghost_body", V(5, 5.61, 4.6), V(0.2, -2.55, 0.9)),
		mesh(
			"lantern_ghost_head",
			V(4.628, 5.986, 4.225),
			V(0, 2.732, 1.49),
			"head",
			V(0, -0.21, 0.9)
		),
		mesh(
			"lantern_ghost_left_arm",
			V(3.036, 3.269, 2.631),
			V(-2.6, -2.016, 0.28),
			"strideB",
			V(-1.71, -0.97, 0.9)
		),
		mesh(
			"lantern_ghost_right_arm",
			V(3.461, 6.057, 5.497),
			V(3, -0.644, -1.33),
			"strideA",
			V(1.71, -0.97, 0.9)
		),
		mesh(
			"lantern_ghost_tail",
			V(3.072, 3.308, 2.662),
			V(0.4, -4.032, 2.26),
			"tail",
			V(0, -3.63, 2.04)
		),
		mesh(
			"lantern_ghost_wisps",
			V(8.858, 4.027, 7.622),
			V(0.2, -3.68, 0.25),
			"orbit",
			V(0, -3.63, 0.9)
		),
	},
}

ShadowBodies.plague_crow = {
	size = V(11.4, 10.71, 10),
	body = {
		mesh("plague_crow_body", V(3.4, 4.25, 4.2), V(0, -1.53, 0.3)),
		mesh(
			"plague_crow_skull",
			V(5.03, 5.986, 7.042),
			V(0, 2.392, -1.51),
			"head",
			V(0, 0.016, -0.228)
		),
		mesh(
			"plague_crow_left_wing",
			V(4.655, 4.989, 0.607),
			V(-3.4, -0.146, 0.68),
			"wingL",
			V(-1.408, -0.336, 0.476)
		),
		mesh(
			"plague_crow_right_wing",
			V(4.683, 5.019, 0.611),
			V(3.4, -0.134, 0.67),
			"wingR",
			V(1.408, -0.336, 0.476)
		),
		mesh(
			"plague_crow_left_leg",
			V(1.434, 2.959, 2.253),
			V(-0.6, -3.862, 0.06),
			"strideA",
			V(-0.704, -3.328, 0.476)
		),
		mesh(
			"plague_crow_right_leg",
			V(1.442, 2.977, 2.266),
			V(0.8, -3.85, 0.05),
			"strideB",
			V(0.704, -3.328, 0.476)
		),
		mesh(
			"plague_crow_tail",
			V(2.694, 1.585, 3.522),
			V(0, -1.628, 3.24),
			"tail",
			V(0, -2.272, 1.884)
		),
	},
}

ShadowBodies.bone_hound = {
	size = V(3.8, 9.52, 11),
	body = {
		mesh("bone_hound_body", V(3.8, 3.91, 6.6), V(0, -0.935, 0.2)),
		mesh(
			"bone_hound_head",
			V(3.42, 5.302, 4.628),
			V(0, 2.137, -3.21),
			"head",
			V(0, 0.259, -2.416)
		),
		mesh(
			"bone_hound_front_left_leg",
			V(1.012, 3.957, 1.822),
			V(-1.2, -2.781, -1.62),
			"strideA",
			V(-1.056, -1.325, -1.36)
		),
		mesh(
			"bone_hound_front_right_leg",
			V(1.018, 3.98, 1.832),
			V(1.2, -2.769, -1.63),
			"strideB",
			V(1.056, -1.325, -1.36)
		),
		mesh(
			"bone_hound_hind_left_leg",
			V(1.024, 4.004, 2.253),
			V(-1.2, -2.757, 2.76),
			"strideB",
			V(-1.056, -1.325, 2.864)
		),
		mesh(
			"bone_hound_hind_right_leg",
			V(1.03, 4.027, 2.266),
			V(1.2, -2.745, 2.75),
			"strideA",
			V(1.056, -1.325, 2.864)
		),
		mesh(
			"bone_hound_tail",
			V(1.45, 4.755, 2.694),
			V(0, 1.177, 4.14),
			"tail",
			V(0, -0.621, 3.392)
		),
	},
}

ShadowBodies.shade_weaver = {
	size = V(11.4, 10.03, 9.8),
	body = {
		mesh("shade_weaver_body", V(3.4, 5.27, 5.8), V(0, 2.38, 1.6)),
		mesh(
			"shade_weaver_skull",
			V(2.616, 4.276, 1.811),
			V(0, 1.202, -1.61),
			"head",
			V(0, 0.81, -1.04)
		),
		mesh(
			"shade_weaver_left_legs",
			V(5.06, 9.462, 9.918),
			V(-3.2, -0.316, -0.02),
			"skitterA",
			V(-0.96, 0.81, 0.24)
		),
		mesh(
			"shade_weaver_right_legs",
			V(5.09, 9.518, 9.976),
			V(3.2, -0.304, -0.03),
			"skitterB",
			V(0.96, 0.81, 0.24)
		),
		mesh(
			"shade_weaver_threads",
			V(1.843, 4.7, 1.434),
			V(0.4, -1.482, 3.96),
			"tail",
			V(0, 0.49, 2.96)
		),
	},
}

ShadowBodies.wraith = {
	size = V(10.2, 11.05, 8),
	body = {
		mesh("wraith_body", V(6.6, 8.33, 5), V(0, -1.36, 0.3)),
		mesh("wraith_skull", V(3.42, 4.618, 4.225), V(0, 3.242, 0.49), "head", V(0, 1.25, -0.06)),
		mesh(
			"wraith_left_arm",
			V(3.441, 4.645, 4.655),
			V(-3.2, -0.826, -1.52),
			"strideB",
			V(-2.08, 0.61, 0.1)
		),
		mesh(
			"wraith_right_arm",
			V(3.461, 4.673, 4.683),
			V(3.4, -0.814, -1.53),
			"strideA",
			V(2.08, 0.61, 0.1)
		),
		mesh("wraith_tail", V(4.301, 4.004, 3.482), V(0, -2.672, 2.26), "tail", V(0, -2.11, 1.7)),
		mesh(
			"wraith_souls",
			V(8.858, 4.378, 7.21),
			V(0.2, -3.17, -0.55),
			"orbit",
			V(0, -3.39, 0.1)
		),
	},
}

ShadowBodies.shadow_stag = {
	size = V(10.6, 13.77, 10),
	body = {
		mesh("shadow_stag_body", V(3, 4.25, 7.4), V(0, -1.02, 0.1)),
		mesh(
			"shadow_stag_head",
			V(3.823, 2.565, 3.42),
			V(0, 1.032, -3.31),
			"head",
			V(0, 0.22, -2.308)
		),
		mesh(
			"shadow_stag_antlers",
			V(10.727, 5.333, 1.822),
			V(0, 4.274, -2.12),
			"head",
			V(0, 0.22, -2.308)
		),
		mesh(
			"shadow_stag_front_left_leg",
			V(1.425, 5.365, 1.425),
			V(-0.6, -4.214, -1.33),
			"strideA",
			V(-0.749, -2.557, -1.216)
		),
		mesh(
			"shadow_stag_front_right_leg",
			V(1.434, 5.396, 1.434),
			V(0.8, -4.202, -1.34),
			"strideB",
			V(0.749, -2.557, -1.216)
		),
		mesh(
			"shadow_stag_hind_left_leg",
			V(1.442, 5.778, 1.854),
			V(-0.8, -4.02, 2.25),
			"strideB",
			V(-0.78, -2.666, 2.372)
		),
		mesh(
			"shadow_stag_hind_right_leg",
			V(1.45, 5.812, 1.865),
			V(0.8, -4.008, 2.24),
			"strideA",
			V(0.78, -2.666, 2.372)
		),
		mesh(
			"shadow_stag_tail",
			V(1.459, 2.303, 2.292),
			V(0, -0.766, 3.83),
			"tail",
			V(0, -1.34, 3.308)
		),
	},
}

ShadowBodies.mirror_knight = {
	size = V(10.2, 12.92, 12.4),
	body = {
		mesh("mirror_knight_body", V(8.6, 9.01, 6.2), V(0, -0.595, 2.5)),
		mesh(
			"mirror_knight_skull",
			V(3.42, 5.644, 2.616),
			V(0, 3.667, 2.09),
			"head",
			V(0, 1.581, 2.344)
		),
		mesh(
			"mirror_knight_left_arm",
			V(4.25, 7.054, 4.25),
			V(-3, -2.101, 1.28),
			"strideB",
			V(-2.34, 0.801, 2.5)
		),
		mesh(
			"mirror_knight_right_arm",
			V(2.24, 5.019, 9.569),
			V(3.2, -1.069, -1.53),
			"strideA",
			V(2.34, 0.801, 2.5)
		),
		mesh(
			"mirror_knight_left_leg",
			V(1.434, 4.352, 2.662),
			V(-0.8, -4.287, 2.06),
			"strideA",
			V(-0.842, -3.099, 2.5)
		),
		mesh(
			"mirror_knight_right_leg",
			V(1.442, 4.378, 2.678),
			V(0.8, -4.275, 2.05),
			"strideB",
			V(0.842, -3.099, 2.5)
		),
		mesh(
			"mirror_knight_shards",
			V(9.738, 9.334, 2.694),
			V(0.2, -0.523, 4.84),
			"orbit",
			V(0, -1.071, 2.5)
		),
	},
}

ShadowBodies.void_worm = {
	size = V(9.4, 12.58, 9.4),
	body = {
		mesh("void_worm_body", V(7.8, 11.05, 8.2), V(-0.6, -0.765, 0.6)),
		mesh(
			"void_worm_maw",
			V(6.64, 7.696, 2.616),
			V(0.2, 2.477, -3.41),
			"head",
			V(0, 1.439, -2.248)
		),
		mesh(
			"void_worm_tail",
			V(2.226, 1.548, 1.417),
			V(0.8, -4.991, 3.98),
			"tail",
			V(0, -5.269, 3.68)
		),
		mesh(
			"void_worm_stones",
			V(9.162, 4.327, 6.312),
			V(0.2, -1.409, -0.03),
			"orbit",
			V(0, -4.957, -1)
		),
	},
}

ShadowBodies.nightmare = {
	size = V(5.8, 11.9, 14.2),
	body = {
		mesh("nightmare_body", V(5.8, 4.59, 7.4), V(0, -0.085, -0.8)),
		mesh(
			"nightmare_head",
			V(2.616, 4.96, 4.225),
			V(0, 2.987, -5.01),
			"head",
			V(0, 1.373, -3.634)
		),
		mesh(
			"nightmare_mane",
			V(0.607, 6.021, 5.465),
			V(0, 2.999, -1.62),
			"head",
			V(0, 1.373, -3.634)
		),
		mesh(
			"nightmare_front_left_leg",
			V(1.832, 5.711, 6.312),
			V(-1, -3.109, -0.03),
			"strideA",
			V(-0.832, -1.584, -2.094)
		),
		mesh(
			"nightmare_front_right_leg",
			V(1.843, 5.745, 6.349),
			V(1, -3.097, -0.04),
			"strideB",
			V(0.832, -1.584, -2.094)
		),
		mesh(
			"nightmare_hind_left_leg",
			V(2.266, 5.778, 2.678),
			V(-0.8, -3.085, 1.75),
			"strideB",
			V(-0.832, -1.692, 1.602)
		),
		mesh(
			"nightmare_hind_right_leg",
			V(2.279, 5.812, 2.694),
			V(1, -3.073, 1.74),
			"strideA",
			V(0.832, -1.692, 1.602)
		),
		mesh("nightmare_tail", V(1.459, 6.2, 5.21), V(0, -0.511, 4.53), "tail", V(0, -0.321, 2.68)),
	},
}

ShadowBodies.shadow_demon = {
	size = V(11.8, 13.77, 9.4),
	body = {
		mesh("shadow_demon_body", V(9, 8.67, 3.8), V(0, -1.36, -0.8)),
		mesh(
			"shadow_demon_head",
			V(5.835, 4.276, 3.42),
			V(0, 2.562, -1.61),
			"head",
			V(0, 0.896, -1.244)
		),
		mesh(
			"shadow_demon_horns",
			V(7.084, 4.989, 2.226),
			V(0, 4.444, -1.42),
			"head",
			V(0, 0.896, -1.244)
		),
		mesh(
			"shadow_demon_left_arm",
			V(3.868, 6.749, 5.09),
			V(-3.6, -2.514, -2.23),
			"strideB",
			V(-2.368, -0.14, -0.8)
		),
		mesh(
			"shadow_demon_right_arm",
			V(3.891, 6.789, 5.12),
			V(3.8, -2.502, -2.24),
			"strideA",
			V(2.368, -0.14, -0.8)
		),
		mesh(
			"shadow_demon_left_wing",
			V(5.15, 5.778, 1.03),
			V(-3.4, 1.76, 0.55),
			"wingL",
			V(-1.332, -0.288, 0.532)
		),
		mesh(
			"shadow_demon_right_wing",
			V(5.18, 5.812, 1.036),
			V(3.4, 1.772, 0.54),
			"wingR",
			V(1.332, -0.288, 0.532)
		),
		mesh(
			"shadow_demon_left_leg",
			V(2.292, 4.074, 3.126),
			V(-1, -4.846, -1.27),
			"strideA",
			V(-1.036, -3.988, -0.8)
		),
		mesh(
			"shadow_demon_right_leg",
			V(2.306, 4.098, 3.144),
			V(1.2, -4.834, -1.28),
			"strideB",
			V(1.036, -3.988, -0.8)
		),
		mesh(
			"shadow_demon_tail",
			V(2.74, 3.763, 5.27),
			V(0.8, -3.462, 2.11),
			"tail",
			V(0, -3.248, 0.384)
		),
	},
}

ShadowBodies.rune_gargoyle = {
	size = V(8.6, 12.24, 10.2),
	body = {
		mesh("rune_gargoyle_body", V(5.8, 6.29, 5.8), V(0, -0.595, -0.2)),
		mesh(
			"rune_gargoyle_skull",
			V(5.432, 5.986, 3.018),
			V(0, 2.307, -3.61),
			"head",
			V(0, 0.349, -2.576)
		),
		mesh(
			"rune_gargoyle_left_wing",
			V(3.441, 7.398, 5.465),
			V(-2.6, 2.489, 0.78),
			"wingL",
			V(-1.368, -0.259, 0.008)
		),
		mesh(
			"rune_gargoyle_right_wing",
			V(3.461, 7.442, 5.497),
			V(2.6, 2.501, 0.77),
			"wingR",
			V(1.368, -0.259, 0.008)
		),
		mesh(
			"rune_gargoyle_front_left_leg",
			V(2.253, 6.441, 3.891),
			V(-2.4, -2.927, -2.84),
			"strideA",
			V(-2.128, -0.867, -1.968)
		),
		mesh(
			"rune_gargoyle_front_right_leg",
			V(2.266, 6.479, 3.914),
			V(2.4, -2.915, -2.85),
			"strideB",
			V(2.128, -0.867, -1.968)
		),
		mesh(
			"rune_gargoyle_hind_left_leg",
			V(2.279, 4.051, 4.351),
			V(-1.6, -4.093, 0.34),
			"strideB",
			V(-1.52, -2.995, 1.224)
		),
		mesh(
			"rune_gargoyle_hind_right_leg",
			V(2.292, 4.074, 4.376),
			V(1.8, -4.081, 0.33),
			"strideA",
			V(1.52, -2.995, 1.224)
		),
		mesh(
			"rune_gargoyle_tail",
			V(5.24, 3.029, 3.982),
			V(1.8, -3.729, 3.12),
			"tail",
			V(0, -2.995, 2.136)
		),
	},
}

ShadowBodies.soul_reaper = {
	size = V(11.8, 13.09, 8.2),
	body = {
		mesh("soul_reaper_body", V(7, 9.35, 6.6), V(0, -1.87, 0.2)),
		mesh(
			"soul_reaper_skull",
			V(3.823, 4.96, 4.225),
			V(0, 2.732, 0.39),
			"head",
			V(0, 0.62, -0.28)
		),
		mesh(
			"soul_reaper_left_arm",
			V(3.036, 6.365, 4.655),
			V(-3.2, -0.656, -1.42),
			"strideB",
			V(-2.1, -0.08, 0)
		),
		mesh(
			"soul_reaper_right_arm",
			V(10.791, 13.326, 3.461),
			V(0.6, 0.036, -1.03),
			"strideA",
			V(2.1, -0.08, 0)
		),
		mesh(
			"soul_reaper_souls",
			V(8.397, 3.656, 8.397),
			V(0, -3.862, -0.04),
			"orbit",
			V(0, -4, 0)
		),
	},
}

ShadowBodies.void_dragon = {
	size = V(17.8, 12.75, 12.8),
	body = {
		mesh("void_dragon_body", V(3, 7.65, 7), V(0, -0.34, -0.5)),
		mesh(
			"void_dragon_skull",
			V(5.835, 5.644, 5.03),
			V(0, 3.582, -3.91),
			"head",
			V(0, 1.585, -3.225)
		),
		mesh(
			"void_dragon_left_wing",
			V(8.298, 9.118, 1.417),
			V(-4.6, 1.724, 0.28),
			"wingL",
			V(-1.25, -1.54, 0.15)
		),
		mesh(
			"void_dragon_right_wing",
			V(8.348, 9.172, 1.425),
			V(4.8, 1.736, 0.27),
			"wingR",
			V(1.25, -1.54, 0.15)
		),
		mesh(
			"void_dragon_front_left_leg",
			V(2.253, 4.352, 3.072),
			V(-1.4, -4.202, -1.94),
			"strideA",
			V(-1.125, -3.04, -1.35)
		),
		mesh(
			"void_dragon_front_right_leg",
			V(2.266, 4.378, 3.09),
			V(1.6, -4.19, -1.95),
			"strideB",
			V(1.125, -3.04, -1.35)
		),
		mesh(
			"void_dragon_hind_left_leg",
			V(1.865, 4.051, 3.522),
			V(-1.4, -4.178, 1.24),
			"strideB",
			V(-1.125, -3.29, 1.65)
		),
		mesh(
			"void_dragon_hind_right_leg",
			V(1.876, 4.074, 3.543),
			V(1.4, -4.166, 1.23),
			"strideA",
			V(1.125, -3.29, 1.65)
		),
		mesh(
			"void_dragon_tail",
			V(6.917, 4.81, 5.24),
			V(2.4, -3.134, 3.82),
			"tail",
			V(0, -3.04, 2.4)
		),
	},
}

ShadowBodies.shadow_king = {
	size = V(13.4, 13.77, 9.8),
	body = {
		mesh("shadow_king_body", V(10.6, 9.69, 6.2), V(0, -1.87, -1)),
		mesh(
			"shadow_king_head",
			V(3.823, 3.933, 2.616),
			V(0, 1.032, -1.81),
			"head",
			V(0, 0.764, -1.324)
		),
		mesh(
			"shadow_king_crown",
			V(7.489, 3.957, 3.441),
			V(0, 4.614, -1.62),
			"head",
			V(0, 0.764, -1.324)
		),
		mesh("shadow_king_eclipse", V(13.234, 12.287, 0.611), V(0.2, 0.886, 0.57)),
		mesh(
			"shadow_king_left_arm",
			V(3.072, 5.048, 4.71),
			V(-3.4, 0.388, -2.64),
			"strideB",
			V(-2.604, -0.104, -1.2)
		),
		mesh(
			"shadow_king_right_arm",
			V(3.502, 7.88, 3.914),
			V(3.8, -3, -2.25),
			"strideA",
			V(2.604, -0.104, -1.2)
		),
		mesh(
			"shadow_king_shards",
			V(11.396, 4.403, 5.18),
			V(0, -2.988, 2.34),
			"orbit",
			V(0, -3.08, -1.2)
		),
	},
}

ShadowBodies.abyss_lord = {
	size = V(13, 12.41, 9.6),
	body = {
		mesh("abyss_lord_body", V(8.6, 7.65, 4.6), V(0, -1.19, 0.7)),
		mesh(
			"abyss_lord_skull",
			V(7.042, 5.986, 5.432),
			V(0, 3.242, -2.11),
			"head",
			V(0, 0.76, -0.54)
		),
		mesh(
			"abyss_lord_crown",
			V(4.25, 2.925, 3.036),
			V(0, 3.254, -0.32),
			"head",
			V(0, 0.76, -0.54)
		),
		mesh(
			"abyss_lord_left_arm",
			V(3.868, 6.057, 3.868),
			V(-3.2, -2.004, -1.13),
			"strideB",
			V(-1.92, 0.12, 0.1)
		),
		mesh(
			"abyss_lord_right_arm",
			V(5.12, 7.485, 3.891),
			V(4, -2.332, -1.14),
			"strideA",
			V(1.92, 0.12, 0.1)
		),
		mesh(
			"abyss_lord_front_left_tentacle",
			V(2.678, 4.027, 4.738),
			V(-1.4, -4.19, -1.95),
			"strideA",
			V(-0.8, -3.08, -0.54)
		),
		mesh(
			"abyss_lord_front_right_tentacle",
			V(2.694, 4.051, 4.766),
			V(1.4, -4.178, -1.96),
			"strideB",
			V(0.8, -3.08, -0.54)
		),
		mesh(
			"abyss_lord_side_left_tentacle",
			V(4.793, 4.074, 3.126),
			V(-2.8, -4.166, -0.57),
			"skitterB",
			V(-1.2, -3.08, 0.26)
		),
		mesh(
			"abyss_lord_side_right_tentacle",
			V(4.821, 4.098, 3.144),
			V(2.8, -4.154, -0.58),
			"skitterA",
			V(1.2, -3.08, 0.26)
		),
		mesh(
			"abyss_lord_hind_left_tentacle",
			V(3.584, 4.121, 4.848),
			V(-1.6, -4.142, 2.41),
			"strideB",
			V(-0.8, -3.08, 1.06)
		),
		mesh(
			"abyss_lord_hind_right_tentacle",
			V(3.604, 4.145, 4.876),
			V(1.8, -4.13, 2.4),
			"strideA",
			V(0.8, -3.08, 1.06)
		),
		mesh(
			"abyss_lord_mantle",
			V(7.462, 6.705, 2.772),
			V(0, -1.908, 2.39),
			"tail",
			V(0, 0.6, 1.22)
		),
		mesh(
			"abyss_lord_pearls",
			V(10.934, 6.743, 10.077),
			V(0.2, -0.536, -0.02),
			"orbit",
			V(0, -0.52, 0.1)
		),
	},
}

return ShadowBodies
