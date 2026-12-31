--!strict
-- The creatures of the magma planet, put together from the pieces in Plates. The first piece is
-- always the trunk. Made by the workshop.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local MagmaBodies: { [string]: Sculpted } = {}

MagmaBodies.spark_hedgehog = {
	size = V(7.4, 7.31, 11),
	body = {
		mesh("spark_hedgehog_body", V(7.4, 6.29, 7.8), V(0, 0.51, 1.6)),
		mesh(
			"spark_hedgehog_head",
			V(3.018, 3.249, 4.225),
			V(0, -0.668, -3.41),
			"head",
			V(0, -0.6, -2)
		),
		mesh(
			"spark_hedgehog_ears",
			V(3.846, 1.204, 0.607),
			V(0, 0.874, -2.62),
			"head",
			V(0, -0.6, -2)
		),
		mesh(
			"spark_hedgehog_front_left_leg",
			V(1.425, 2.25, 2.24),
			V(-1.2, -2.514, -2.03),
			"strideA",
			V(-1.32, -1.8, -1.8)
		),
		mesh(
			"spark_hedgehog_front_right_leg",
			V(1.434, 2.263, 2.253),
			V(1.4, -2.502, -2.04),
			"strideB",
			V(1.32, -1.8, -1.8)
		),
		mesh(
			"spark_hedgehog_hind_left_leg",
			V(1.442, 2.627, 2.678),
			V(-1.4, -2.32, 1.15),
			"strideB",
			V(-1.4, -1.6, 1.4)
		),
		mesh(
			"spark_hedgehog_hind_right_leg",
			V(1.45, 2.642, 2.694),
			V(1.4, -2.308, 1.14),
			"strideA",
			V(1.4, -1.6, 1.4)
		),
	},
}

MagmaBodies.ash_rat = {
	size = V(5.4, 7.99, 15.2),
	body = {
		mesh("ash_rat_body", V(4.2, 5.27, 7.4), V(0, -0.34, -0.9)),
		mesh("ash_rat_head", V(2.616, 2.907, 4.628), V(0, 0.692, -5.31), "head", V(0, 0.29, -3.5)),
		mesh("ash_rat_ears", V(5.465, 2.925, 0.607), V(0, 2.574, -3.92), "head", V(0, 0.29, -3.5)),
		mesh(
			"ash_rat_front_left_leg",
			V(1.018, 3.288, 1.832),
			V(-1.2, -2.344, -3.33),
			"strideA",
			V(-1.2, -1.31, -3.1)
		),
		mesh(
			"ash_rat_front_right_leg",
			V(1.024, 3.308, 1.843),
			V(1.2, -2.332, -3.34),
			"strideB",
			V(1.2, -1.31, -3.1)
		),
		mesh(
			"ash_rat_hind_left_leg",
			V(1.854, 3.677, 2.678),
			V(-1.4, -2.15, 0.45),
			"strideB",
			V(-1.48, -0.91, 0.7)
		),
		mesh(
			"ash_rat_hind_right_leg",
			V(1.865, 3.699, 2.694),
			V(1.6, -2.138, 0.44),
			"strideA",
			V(1.48, -0.91, 0.7)
		),
		mesh(
			"ash_rat_tail",
			V(2.292, 4.783, 6.044),
			V(0.2, -0.426, 4.63),
			"tail",
			V(0, -1.51, 2.3)
		),
	},
}

MagmaBodies.cinder_bat = {
	size = V(16.2, 10.88, 7.4),
	body = {
		mesh("cinder_bat_body", V(3.4, 4.93, 3.8), V(0, -1.445, -1.4)),
		mesh(
			"cinder_bat_head",
			V(3.42, 2.907, 3.823),
			V(0, 1.287, -1.81),
			"head",
			V(0, -0.155, -1.2)
		),
		mesh(
			"cinder_bat_ears",
			V(5.465, 3.613, 1.012),
			V(0, 3.679, -1.42),
			"head",
			V(0, -0.155, -1.2)
		),
		mesh(
			"cinder_bat_left_wing",
			V(7.533, 7.788, 1.018),
			V(-4.4, 0.801, -0.83),
			"wingL",
			V(-1.2, -0.555, -0.8)
		),
		mesh(
			"cinder_bat_right_wing",
			V(7.578, 7.834, 1.024),
			V(4.4, 0.813, -0.84),
			"wingR",
			V(1.2, -0.555, -0.8)
		),
		mesh(
			"cinder_bat_left_foot",
			V(1.442, 2.627, 1.854),
			V(-0.8, -4.105, -1.65),
			"strideA",
			V(-0.8, -3.555, -1.2)
		),
		mesh(
			"cinder_bat_right_foot",
			V(1.45, 2.642, 1.865),
			V(1, -4.093, -1.66),
			"strideB",
			V(0.8, -3.555, -1.2)
		),
		mesh(
			"cinder_bat_tail",
			V(1.459, 1.949, 4.376),
			V(0, -3.231, 1.53),
			"tail",
			V(0, -2.955, 0)
		),
	},
}

MagmaBodies.lava_toad = {
	size = V(8.6, 5.95, 7.8),
	body = {
		mesh("lava_toad_body", V(6.2, 5.27, 5.4), V(0, 0.34, 0.4)),
		mesh("lava_toad_head", V(5.03, 3.933, 3.018), V(0, 0.862, -2.41), "head", V(0, 0.08, -1.4)),
		mesh(
			"lava_toad_front_left_leg",
			V(1.822, 3.269, 2.631),
			V(-2.4, -1.336, -1.62),
			"strideA",
			V(-2.4, -0.32, -1.4)
		),
		mesh(
			"lava_toad_front_right_leg",
			V(1.832, 3.288, 2.647),
			V(2.4, -1.324, -1.63),
			"strideB",
			V(2.4, -0.32, -1.4)
		),
		mesh(
			"lava_toad_hind_left_leg",
			V(2.662, 4.352, 5.12),
			V(-2.8, -0.632, 1.36),
			"strideB",
			V(-2.4, -0.32, 1.8)
		),
		mesh(
			"lava_toad_hind_right_leg",
			V(2.678, 4.378, 5.15),
			V(3, -0.62, 1.35),
			"strideA",
			V(2.4, -0.32, 1.8)
		),
	},
}

MagmaBodies.volcano_turtle = {
	size = V(9.4, 7.14, 14.6),
	body = {
		mesh("volcano_turtle_body", V(9.4, 5.61, 10.2), V(0, 0.765, 0.6)),
		mesh(
			"volcano_turtle_head",
			V(3.018, 3.591, 5.835),
			V(0, -0.243, -4.41),
			"head",
			V(0, -0.915, -3)
		),
		mesh(
			"volcano_turtle_horns",
			V(3.441, 1.548, 0.607),
			V(0, 1.639, -4.62),
			"head",
			V(0, -0.915, -3)
		),
		mesh(
			"volcano_turtle_front_left_leg",
			V(2.24, 3.288, 3.461),
			V(-2.6, -1.919, -2.23),
			"strideA",
			V(-2.6, -0.815, -2)
		),
		mesh(
			"volcano_turtle_front_right_leg",
			V(2.253, 3.308, 3.482),
			V(2.6, -1.907, -2.24),
			"strideB",
			V(2.6, -0.815, -2)
		),
		mesh(
			"volcano_turtle_hind_left_leg",
			V(2.266, 3.327, 3.502),
			V(-2.4, -1.895, 2.95),
			"strideB",
			V(-2.52, -0.915, 3.2)
		),
		mesh(
			"volcano_turtle_hind_right_leg",
			V(2.279, 3.346, 3.522),
			V(2.6, -1.883, 2.94),
			"strideA",
			V(2.52, -0.915, 3.2)
		),
		mesh(
			"volcano_turtle_tail",
			V(1.459, 1.949, 3.96),
			V(0, -1.361, 5.33),
			"tail",
			V(0, -1.515, 4.4)
		),
	},
}

MagmaBodies.magma_crab = {
	size = V(12.2, 6.97, 11.4),
	body = {
		mesh("magma_crab_body", V(6.2, 4.59, 4.2), V(0, 0.17, 2.6)),
		mesh("magma_crab_head", V(3.42, 2.223, 1.811), V(0, -0.158, 0.79), "head", V(0, -0.6, 1)),
		mesh("magma_crab_stalks", V(4.25, 3.269, 1.417), V(0, 1.894, 0.38), "head", V(0, -0.6, 1)),
		mesh(
			"magma_crab_front_left_leg",
			V(3.461, 5.019, 2.24),
			V(-4, -0.984, 1.37),
			"skitterA",
			V(-2.8, -1, 2)
		),
		mesh(
			"magma_crab_front_right_leg",
			V(3.482, 5.048, 2.253),
			V(4, -0.972, 1.36),
			"skitterB",
			V(2.8, -1, 2)
		),
		mesh(
			"magma_crab_second_left_leg",
			V(3.914, 5.078, 1.03),
			V(-4.2, -0.96, 2.95),
			"skitterB",
			V(-2.8, -1, 3)
		),
		mesh(
			"magma_crab_second_right_leg",
			V(3.937, 5.107, 1.036),
			V(4.2, -0.948, 2.94),
			"skitterA",
			V(2.8, -1, 3)
		),
		mesh(
			"magma_crab_third_left_leg",
			V(3.543, 5.137, 2.292),
			V(-4, -0.936, 4.53),
			"skitterA",
			V(-2.8, -1, 4)
		),
		mesh(
			"magma_crab_third_right_leg",
			V(3.563, 5.167, 2.306),
			V(4, -0.924, 4.52),
			"skitterB",
			V(2.8, -1, 4)
		),
		mesh(
			"magma_crab_left_claw",
			V(4.427, 4.838, 8.221),
			V(-4, 0.788, -1.89),
			"clawL",
			V(-2.6, -0.8, 1.2)
		),
		mesh(
			"magma_crab_right_claw",
			V(4.452, 4.865, 8.268),
			V(4, 0.8, -1.9),
			"clawR",
			V(2.6, -0.8, 1.2)
		),
	},
}

MagmaBodies.smoke_vulture = {
	size = V(18.2, 11.05, 13),
	body = {
		mesh("smoke_vulture_body", V(4.6, 5.61, 6.2), V(0, -0.51, 0.4)),
		mesh(
			"smoke_vulture_head",
			V(2.213, 4.618, 5.835),
			V(0, 2.052, -3.61),
			"head",
			V(0, 0.51, -1.62)
		),
		mesh(
			"smoke_vulture_crest",
			V(2.226, 1.892, 1.822),
			V(0, 4.614, -3.02),
			"head",
			V(0, 0.51, -1.62)
		),
		mesh(
			"smoke_vulture_left_wing",
			V(8.348, 7.442, 1.018),
			V(-4.8, 1.056, -0.03),
			"wingL",
			V(-1.44, -0.39, 0)
		),
		mesh(
			"smoke_vulture_right_wing",
			V(8.397, 7.485, 1.024),
			V(5, 1.068, -0.04),
			"wingR",
			V(1.44, -0.39, 0)
		),
		mesh(
			"smoke_vulture_left_leg",
			V(1.854, 4.027, 3.09),
			V(-0.8, -3.51, -0.05),
			"strideA",
			V(-0.9, -2.55, 0.54)
		),
		mesh(
			"smoke_vulture_right_leg",
			V(1.865, 4.051, 3.108),
			V(1, -3.498, -0.06),
			"strideB",
			V(0.9, -2.55, 0.54)
		),
		mesh(
			"smoke_vulture_tail",
			V(3.126, 0.531, 3.96),
			V(0, -2.466, 4.53),
			"tail",
			V(0, -2.01, 2.88)
		),
	},
}

MagmaBodies.ember_scorpion = {
	size = V(11.4, 11.9, 18),
	body = {
		mesh("ember_scorpion_body", V(4.2, 2.55, 7.4), V(0, -3.315, 1.7)),
		mesh(
			"ember_scorpion_head",
			V(3.823, 3.591, 3.018),
			V(0, -2.623, -2.31),
			"head",
			V(0, -3.395, -1.58)
		),
		mesh(
			"ember_scorpion_tail",
			V(2.226, 10.15, 9.918),
			V(0, 0.959, 4.08),
			"sting",
			V(0, -3.395, 4.5)
		),
		mesh(
			"ember_scorpion_front_left_leg",
			V(3.461, 4.673, 3.461),
			V(-3.2, -3.619, -1.93),
			"skitterA",
			V(-1.9, -3.585, -0.82)
		),
		mesh(
			"ember_scorpion_front_right_leg",
			V(3.482, 4.7, 3.482),
			V(3.2, -3.607, -1.94),
			"skitterB",
			V(1.9, -3.585, -0.82)
		),
		mesh(
			"ember_scorpion_second_left_leg",
			V(4.326, 5.078, 1.854),
			V(-3.4, -3.425, -0.15),
			"skitterB",
			V(-1.9, -3.585, 0.13)
		),
		mesh(
			"ember_scorpion_second_right_leg",
			V(4.351, 5.107, 1.865),
			V(3.6, -3.413, -0.16),
			"skitterA",
			V(1.9, -3.585, 0.13)
		),
		mesh(
			"ember_scorpion_third_left_leg",
			V(4.376, 5.137, 1.876),
			V(-3.4, -3.401, 1.63),
			"skitterA",
			V(-1.9, -3.585, 1.27)
		),
		mesh(
			"ember_scorpion_third_right_leg",
			V(4.402, 5.167, 1.886),
			V(3.6, -3.389, 1.62),
			"skitterB",
			V(1.9, -3.585, 1.27)
		),
		mesh(
			"ember_scorpion_rear_left_leg",
			V(4.005, 4.838, 3.584),
			V(-3.2, -3.547, 3.61),
			"skitterB",
			V(-1.9, -3.585, 2.41)
		),
		mesh(
			"ember_scorpion_rear_right_leg",
			V(4.028, 4.865, 3.604),
			V(3.4, -3.535, 3.6),
			"skitterA",
			V(1.9, -3.585, 2.41)
		),
		mesh(
			"ember_scorpion_left_claw",
			V(4.051, 2.718, 8.741),
			V(-3.2, -2.843, -5.01),
			"clawL",
			V(-1.9, -3.395, -1.39)
		),
		mesh(
			"ember_scorpion_right_claw",
			V(4.074, 2.734, 8.79),
			V(3.2, -2.831, -5.02),
			"clawR",
			V(1.9, -3.395, -1.39)
		),
	},
}

MagmaBodies.coal_wolf = {
	size = V(5, 11.22, 15.2),
	body = {
		mesh("coal_wolf_body", V(5, 5.27, 9), V(0, 0.085, -0.1)),
		mesh(
			"coal_wolf_head",
			V(3.018, 3.249, 4.628),
			V(0, 2.307, -5.31),
			"head",
			V(0, 1.283, -3.244)
		),
		mesh(
			"coal_wolf_ears",
			V(3.441, 2.581, 1.012),
			V(0, 4.359, -3.72),
			"head",
			V(0, 1.283, -3.244)
		),
		mesh(
			"coal_wolf_front_left_leg",
			V(1.832, 5.711, 2.647),
			V(-1.2, -2.769, -2.73),
			"strideA",
			V(-1.362, -0.925, -2.508)
		),
		mesh(
			"coal_wolf_front_right_leg",
			V(1.843, 5.745, 2.662),
			V(1.4, -2.757, -2.74),
			"strideB",
			V(1.362, -0.925, -2.508)
		),
		mesh(
			"coal_wolf_hind_left_leg",
			V(1.854, 5.778, 3.09),
			V(-1.2, -2.745, 1.85),
			"strideB",
			V(-1.288, -0.741, 2.092)
		),
		mesh(
			"coal_wolf_hind_right_leg",
			V(1.865, 5.812, 3.108),
			V(1.2, -2.733, 1.84),
			"strideA",
			V(1.288, -0.741, 2.092)
		),
		mesh("coal_wolf_tail", V(2.292, 6.2, 5.21), V(0, 2.549, 5.03), "tail", V(0, -0.005, 3.012)),
	},
}

MagmaBodies.ember_cerberus = {
	size = V(7, 9.86, 12.6),
	body = {
		mesh("ember_cerberus_body", V(5.8, 5.27, 7.8), V(0, -0.255, -0.2)),
		mesh(
			"ember_cerberus_left_head",
			V(2.213, 2.223, 3.42),
			V(-2.2, 1.287, -4.21),
			"head",
			V(0, -0.133, -2.184)
		),
		mesh(
			"ember_cerberus_left_neck",
			V(3.846, 4.989, 3.441),
			V(-1.4, 1.129, -2.02),
			"head",
			V(0, -0.133, -2.184)
		),
		mesh(
			"ember_cerberus_middle_head",
			V(1.832, 2.25, 3.461),
			V(0, 2.671, -4.63),
			"head",
			V(0, -0.133, -2.184)
		),
		mesh(
			"ember_cerberus_middle_neck",
			V(2.253, 6.441, 3.891),
			V(0, 1.833, -2.24),
			"head",
			V(0, -0.133, -2.184)
		),
		mesh(
			"ember_cerberus_right_head",
			V(2.266, 2.276, 3.502),
			V(2.4, 1.335, -4.25),
			"head",
			V(0, -0.133, -2.184)
		),
		mesh(
			"ember_cerberus_right_neck",
			V(3.937, 5.107, 3.522),
			V(1.6, 1.177, -2.06),
			"head",
			V(0, -0.133, -2.184)
		),
		mesh(
			"ember_cerberus_front_left_leg",
			V(1.876, 4.429, 2.709),
			V(-1.2, -2.721, -2.07),
			"strideA",
			V(-1.364, -1.249, -1.812)
		),
		mesh(
			"ember_cerberus_front_right_leg",
			V(1.886, 4.454, 2.725),
			V(1.4, -2.709, -2.08),
			"strideB",
			V(1.364, -1.249, -1.812)
		),
		mesh(
			"ember_cerberus_hind_left_leg",
			V(1.897, 4.838, 3.162),
			V(-1.2, -2.527, 1.31),
			"strideB",
			V(-1.24, -1.125, 1.784)
		),
		mesh(
			"ember_cerberus_hind_right_leg",
			V(1.908, 4.865, 3.18),
			V(1.2, -2.515, 1.3),
			"strideA",
			V(1.24, -1.125, 1.784)
		),
		mesh(
			"ember_cerberus_tail",
			V(1.919, 5.98, 4.904),
			V(0, 1.747, 3.89),
			"tail",
			V(0, -0.629, 2.28)
		),
	},
}

MagmaBodies.slag_golem = {
	size = V(13.4, 12.92, 5.8),
	body = {
		mesh("slag_golem_body", V(8.6, 9.69, 5), V(0, 1.615, 0.4)),
		mesh(
			"slag_golem_left_arm",
			V(4.628, 10.432, 4.628),
			V(-4.2, 0.097, -0.61),
			"strideB",
			V(-3.309, 1.944, 0.2)
		),
		mesh(
			"slag_golem_right_arm",
			V(4.655, 10.494, 4.655),
			V(4.4, 0.109, -0.62),
			"strideA",
			V(3.309, 1.944, 0.2)
		),
		mesh(
			"slag_golem_left_leg",
			V(3.054, 5.711, 3.868),
			V(-1.4, -3.619, -0.43),
			"strideA",
			V(-1.316, -2.253, 0.2)
		),
		mesh(
			"slag_golem_right_leg",
			V(3.072, 5.745, 3.891),
			V(1.6, -3.607, -0.44),
			"strideB",
			V(1.316, -2.253, 0.2)
		),
		mesh(
			"slag_golem_head",
			V(3.09, 2.977, 3.09),
			V(0, 4.055, -1.05),
			"head",
			V(0, 3.079, -0.316)
		),
	},
}

MagmaBodies.obsidian_spider = {
	size = V(16.2, 9.18, 13.6),
	body = {
		mesh("obsidian_spider_body", V(5, 6.63, 9), V(0, 1.275, 2.3)),
		mesh(
			"obsidian_spider_head",
			V(2.616, 3.933, 3.42),
			V(0, -1.263, -3.11),
			"head",
			V(0, -0.721, -1.936)
		),
		mesh(
			"obsidian_spider_brow",
			V(3.036, 2.581, 1.822),
			V(0, 1.469, -2.52),
			"head",
			V(0, -0.721, -1.936)
		),
		mesh(
			"obsidian_spider_front_left_leg",
			V(6.719, 9.172, 5.904),
			V(-3.8, -0.049, -3.93),
			"skitterA",
			V(-1.204, -0.721, -1.592)
		),
		mesh(
			"obsidian_spider_front_right_leg",
			V(6.758, 9.226, 5.939),
			V(4, -0.037, -3.94),
			"skitterB",
			V(1.204, -0.721, -1.592)
		),
		mesh(
			"obsidian_spider_second_left_leg",
			V(7.622, 9.28, 2.678),
			V(-4.2, -0.025, -1.55),
			"skitterB",
			V(-1.204, -0.721, -0.904)
		),
		mesh(
			"obsidian_spider_second_right_leg",
			V(7.666, 9.334, 2.694),
			V(4.4, -0.013, -1.56),
			"skitterA",
			V(1.204, -0.721, -0.904)
		),
		mesh(
			"obsidian_spider_third_left_leg",
			V(7.711, 9.388, 2.709),
			V(-4.2, -0.001, 0.43),
			"skitterA",
			V(-1.204, -0.721, -0.216)
		),
		mesh(
			"obsidian_spider_third_right_leg",
			V(7.755, 9.442, 2.725),
			V(4.4, 0.011, 0.42),
			"skitterB",
			V(1.204, -0.721, -0.216)
		),
		mesh(
			"obsidian_spider_rear_left_leg",
			V(6.956, 9.138, 6.113),
			V(-3.8, -0.147, 2.81),
			"skitterB",
			V(-1.204, -0.721, 0.472)
		),
		mesh(
			"obsidian_spider_rear_right_leg",
			V(6.996, 9.19, 6.148),
			V(4, -0.135, 2.8),
			"skitterA",
			V(1.204, -0.721, 0.472)
		),
	},
}

MagmaBodies.ember_cobra = {
	size = V(8.6, 13.26, 10),
	body = {
		mesh("ember_cobra_body", V(8.6, 10.03, 8.6), V(0, -1.615, 0.7)),
		mesh(
			"ember_cobra_hood",
			V(6.237, 5.986, 1.408),
			V(0, 2.137, -0.31),
			"head",
			V(0, 0.825, 0.02)
		),
		mesh(
			"ember_cobra_head",
			V(2.631, 2.925, 5.465),
			V(0, 3.169, -2.32),
			"head",
			V(0, 2.585, -0.3)
		),
		mesh(
			"ember_cobra_crown",
			V(3.461, 2.596, 1.832),
			V(0, 5.391, -0.33),
			"head",
			V(0, 2.585, -0.3)
		),
	},
}

MagmaBodies.inferno_shark = {
	size = V(12.2, 9.52, 17.4),
	body = {
		mesh("inferno_shark_body", V(4.2, 7.65, 12.6), V(0, 0.935, 0.2)),
		mesh(
			"inferno_shark_head",
			V(3.823, 3.249, 5.03),
			V(0, -0.753, -6.21),
			"head",
			V(0, -0.875, -4)
		),
		mesh(
			"inferno_shark_left_fin",
			V(4.655, 0.86, 4.655),
			V(-3.8, -1.761, -0.42),
			"wingL",
			V(-1.6, -1.675, -2.08)
		),
		mesh(
			"inferno_shark_right_fin",
			V(4.683, 0.865, 4.683),
			V(3.8, -1.749, -0.43),
			"wingR",
			V(1.6, -1.675, -2.08)
		),
		mesh(
			"inferno_shark_tail",
			V(0.614, 8.53, 3.482),
			V(0, -0.547, 6.96),
			"tail",
			V(0, -0.971, 5.6)
		),
	},
}

MagmaBodies.magma_bull = {
	size = V(10.6, 11.39, 14.4),
	body = {
		mesh("magma_bull_body", V(4.6, 7.65, 9), V(0, 0.51, 0.3)),
		mesh(
			"magma_bull_head",
			V(3.42, 4.618, 4.225),
			V(0, 0.352, -5.11),
			"head",
			V(0, 0.756, -3.284)
		),
		mesh(
			"magma_bull_horns",
			V(10.727, 5.333, 3.441),
			V(0, 3.084, -4.72),
			"head",
			V(0, 0.756, -3.284)
		),
		mesh(
			"magma_bull_front_left_leg",
			V(2.24, 5.019, 2.647),
			V(-1.6, -3.194, -1.93),
			"strideA",
			V(-1.72, -1.48, -1.908)
		),
		mesh(
			"magma_bull_front_right_leg",
			V(2.253, 5.048, 2.662),
			V(1.8, -3.182, -1.94),
			"strideB",
			V(1.72, -1.48, -1.908)
		),
		mesh(
			"magma_bull_hind_left_leg",
			V(1.854, 5.078, 2.678),
			V(-1.6, -3.17, 3.25),
			"strideB",
			V(-1.548, -1.308, 3.08)
		),
		mesh(
			"magma_bull_hind_right_leg",
			V(1.865, 5.107, 2.694),
			V(1.6, -3.158, 3.24),
			"strideA",
			V(1.548, -1.308, 3.08)
		),
		mesh(
			"magma_bull_tail",
			V(1.459, 4.783, 3.543),
			V(0, -0.936, 5.43),
			"tail",
			V(0, 0.756, 4.112)
		),
	},
}

MagmaBodies.comet_lion = {
	size = V(7.8, 12.24, 14.4),
	body = {
		mesh("comet_lion_body", V(3.8, 4.93, 7.4), V(0, -0.765, -0.1)),
		mesh(
			"comet_lion_mane",
			V(7.847, 7.012, 4.225),
			V(0, 1.967, -2.51),
			"head",
			V(0, 0.365, -3.18)
		),
		mesh(
			"comet_lion_head",
			V(3.036, 3.269, 3.846),
			V(0, 1.299, -5.32),
			"head",
			V(0, 0.365, -3.18)
		),
		mesh(
			"comet_lion_ears",
			V(4.276, 1.558, 0.611),
			V(0, 3.181, -4.53),
			"head",
			V(0, 0.365, -3.18)
		),
		mesh(
			"comet_lion_front_left_leg",
			V(1.843, 5.396, 3.072),
			V(-1.4, -3.437, -2.54),
			"strideA",
			V(-1.376, -1.715, -2.22)
		),
		mesh(
			"comet_lion_front_right_leg",
			V(1.854, 5.428, 3.09),
			V(1.4, -3.425, -2.55),
			"strideB",
			V(1.376, -1.715, -2.22)
		),
		mesh(
			"comet_lion_hind_left_leg",
			V(2.279, 5.46, 3.108),
			V(-1.2, -3.413, 1.64),
			"strideB",
			V(-1.312, -1.715, 2.1)
		),
		mesh(
			"comet_lion_hind_right_leg",
			V(2.292, 5.491, 3.126),
			V(1.4, -3.401, 1.63),
			"strideA",
			V(1.312, -1.715, 2.1)
		),
		mesh(
			"comet_lion_tail",
			V(3.982, 7.305, 4.821),
			V(0, 2.731, 4.82),
			"tail",
			V(0, -0.275, 3.06)
		),
	},
}

MagmaBodies.lava_mantis = {
	size = V(11, 12.24, 14.2),
	body = {
		mesh("lava_mantis_body", V(4.6, 4.59, 9.8), V(0, -1.275, 2.2)),
		mesh(
			"lava_mantis_head",
			V(4.225, 2.565, 1.811),
			V(0, 2.137, -3.01),
			"head",
			V(0, 0.845, -2.32)
		),
		mesh(
			"lava_mantis_feelers",
			V(5.87, 3.613, 1.417),
			V(0, 4.359, -2.82),
			"head",
			V(0, 0.845, -2.32)
		),
		mesh(
			"lava_mantis_left_claw",
			V(3.461, 8.48, 5.904),
			V(-1.6, 0.291, -4.23),
			"clawL",
			V(-0.64, 0.365, -2)
		),
		mesh(
			"lava_mantis_right_claw",
			V(3.482, 8.53, 5.939),
			V(1.8, 0.303, -4.24),
			"clawR",
			V(0.64, 0.365, -2)
		),
		mesh(
			"lava_mantis_front_left_leg",
			V(4.326, 7.529, 2.678),
			V(-2.6, -2.405, -0.85),
			"skitterA",
			V(-0.8, -1.715, 0.08)
		),
		mesh(
			"lava_mantis_front_right_leg",
			V(4.351, 7.573, 2.694),
			V(2.6, -2.393, -0.86),
			"skitterB",
			V(0.8, -1.715, 0.08)
		),
		mesh(
			"lava_mantis_second_left_leg",
			V(5.21, 7.263, 2.709),
			V(-2.8, -2.551, 2.13),
			"skitterB",
			V(-0.8, -1.715, 1.36)
		),
		mesh(
			"lava_mantis_second_right_leg",
			V(5.24, 7.305, 2.725),
			V(3, -2.539, 2.12),
			"skitterA",
			V(0.8, -1.715, 1.36)
		),
	},
}

MagmaBodies.hell_horse = {
	size = V(4.2, 12.75, 15.8),
	body = {
		mesh("hell_horse_body", V(3.4, 5.95, 8.6), V(0, 0.51, -1)),
		mesh(
			"hell_horse_head",
			V(1.811, 3.591, 4.225),
			V(0, 2.902, -5.81),
			"head",
			V(0, 2.432, -4.232)
		),
		mesh(
			"hell_horse_ears",
			V(1.822, 1.204, 0.607),
			V(0, 4.614, -4.22),
			"head",
			V(0, 2.432, -4.232)
		),
		mesh(
			"hell_horse_mane",
			V(1.832, 6.749, 5.497),
			V(0, 3.096, -2.23),
			"head",
			V(0, 2.432, -3.92)
		),
		mesh(
			"hell_horse_front_left_leg",
			V(1.434, 6.441, 1.843),
			V(-1, -3.182, -2.84),
			"strideA",
			V(-0.998, -1, -2.828)
		),
		mesh(
			"hell_horse_front_right_leg",
			V(1.442, 6.479, 1.854),
			V(1, -3.17, -2.85),
			"strideB",
			V(0.998, -1, -2.828)
		),
		mesh(
			"hell_horse_hind_left_leg",
			V(1.865, 6.516, 2.694),
			V(-1, -3.158, 1.94),
			"strideB",
			V(-1.092, -0.844, 1.696)
		),
		mesh(
			"hell_horse_hind_right_leg",
			V(1.876, 6.554, 2.709),
			V(1.2, -3.146, 1.93),
			"strideA",
			V(1.092, -0.844, 1.696)
		),
		mesh(
			"hell_horse_tail",
			V(3.144, 6.236, 6.078),
			V(0.2, -0.754, 4.92),
			"tail",
			V(0, 0.56, 2.788)
		),
	},
}

MagmaBodies.fire_phoenix = {
	size = V(18.2, 12.07, 11.8),
	body = {
		mesh("fire_phoenix_body", V(2.6, 3.57, 5), V(0, -0.85, -1.4)),
		mesh(
			"fire_phoenix_head",
			V(1.811, 3.591, 3.823),
			V(0, 1.372, -4.01),
			"head",
			V(0, 0.426, -2.84)
		),
		mesh(
			"fire_phoenix_crest",
			V(1.012, 3.613, 4.655),
			V(0, 3.424, -2.22),
			"head",
			V(0, 0.426, -2.84)
		),
		mesh(
			"fire_phoenix_left_wing",
			V(8.755, 8.826, 1.018),
			V(-4.8, 1.736, -1.43),
			"wingL",
			V(-1.008, -0.15, -1.4)
		),
		mesh(
			"fire_phoenix_right_wing",
			V(8.806, 8.878, 1.024),
			V(4.8, 1.748, -1.44),
			"wingR",
			V(1.008, -0.15, -1.4)
		),
		mesh(
			"fire_phoenix_left_leg",
			V(1.442, 3.327, 2.266),
			V(-0.6, -2.83, -1.45),
			"strideA",
			V(-0.634, -1.878, -0.968)
		),
		mesh(
			"fire_phoenix_right_leg",
			V(1.45, 3.346, 2.279),
			V(0.8, -2.818, -1.46),
			"strideB",
			V(0.634, -1.878, -0.968)
		),
		mesh(
			"fire_phoenix_tail",
			V(8.961, 4.783, 6.46),
			V(0, -3.656, 2.73),
			"tail",
			V(0, -1.734, 0.328)
		),
	},
}

MagmaBodies.volcano_dragon = {
	size = V(17, 13.26, 17.6),
	body = {
		mesh("volcano_dragon_body", V(3.8, 6.63, 9), V(0, -0.935, -1.7)),
		mesh(
			"volcano_dragon_head",
			V(2.213, 2.565, 3.823),
			V(0, 1.967, -6.91),
			"head",
			V(0, 1.375, -5.332)
		),
		mesh(
			"volcano_dragon_horns",
			V(5.06, 6.021, 1.822),
			V(0, 3.679, -5.32),
			"head",
			V(0, 1.375, -5.332)
		),
		mesh(
			"volcano_dragon_left_wing",
			V(7.533, 8.826, 1.018),
			V(-4.8, 0.971, -2.33),
			"wingL",
			V(-1.452, -0.473, -2.296)
		),
		mesh(
			"volcano_dragon_right_wing",
			V(7.578, 8.878, 1.024),
			V(4.8, 0.983, -2.34),
			"wingR",
			V(1.452, -0.473, -2.296)
		),
		mesh(
			"volcano_dragon_front_left_leg",
			V(1.854, 4.728, 3.09),
			V(-1.4, -4.275, -3.95),
			"strideA",
			V(-1.452, -2.717, -3.616)
		),
		mesh(
			"volcano_dragon_front_right_leg",
			V(1.865, 4.755, 3.108),
			V(1.4, -4.263, -3.96),
			"strideB",
			V(1.452, -2.717, -3.616)
		),
		mesh(
			"volcano_dragon_hind_left_leg",
			V(2.292, 5.137, 3.543),
			V(-1.4, -4.081, -0.37),
			"strideB",
			V(-1.452, -2.585, 0.08)
		),
		mesh(
			"volcano_dragon_hind_right_leg",
			V(2.306, 5.167, 3.563),
			V(1.6, -4.069, -0.38),
			"strideA",
			V(1.452, -2.585, 0.08)
		),
		mesh(
			"volcano_dragon_tail",
			V(3.162, 5.196, 9.486),
			V(0.4, -2.527, 4.21),
			"tail",
			V(0, -2.189, 1.268)
		),
	},
}

MagmaBodies.magma_titan = {
	size = V(11, 14.28, 5),
	body = {
		mesh("magma_titan_body", V(5.4, 7.99, 3.8), V(0, -0.085, 0.6)),
		mesh(
			"magma_titan_left_arm",
			V(3.823, 9.064, 4.628),
			V(-3.6, -1.603, -0.21),
			"strideB",
			V(-3.077, 0.674, 0.6)
		),
		mesh(
			"magma_titan_right_arm",
			V(3.846, 9.118, 4.655),
			V(3.6, -1.591, -0.22),
			"strideA",
			V(3.077, 0.674, 0.6)
		),
		mesh(
			"magma_titan_left_leg",
			V(2.647, 5.365, 3.868),
			V(-1.4, -4.469, -0.03),
			"strideA",
			V(-1.21, -3.089, 0.6)
		),
		mesh(
			"magma_titan_right_leg",
			V(2.662, 5.396, 3.891),
			V(1.4, -4.457, -0.04),
			"strideB",
			V(1.21, -3.089, 0.6)
		),
		mesh(
			"magma_titan_head",
			V(3.09, 2.977, 2.678),
			V(0, 2.865, -0.65),
			"head",
			V(0, 1.775, 0.088)
		),
		mesh(
			"magma_titan_horns",
			V(6.838, 4.403, 2.694),
			V(0, 5.087, -0.46),
			"head",
			V(0, 1.775, 0.088)
		),
	},
}

MagmaBodies.lava_hydra = {
	size = V(14.2, 13.26, 16),
	body = {
		mesh("lava_hydra_body", V(3.4, 5.27, 6.2), V(0, -2.125, -1.1)),
		mesh(
			"lava_hydra_left_head",
			V(1.811, 1.881, 3.018),
			V(-2.6, 2.477, -6.51),
			"head",
			V(0, -1.745, -3.34)
		),
		mesh(
			"lava_hydra_left_neck",
			V(5.06, 8.086, 3.441),
			V(-2, 1.129, -4.32),
			"head",
			V(0, -1.745, -3.34)
		),
		mesh(
			"lava_hydra_middle_head",
			V(1.832, 1.904, 3.054),
			V(0, 4.031, -6.13),
			"head",
			V(0, -1.745, -3.34)
		),
		mesh(
			"lava_hydra_middle_neck",
			V(3.482, 9.574, 3.891),
			V(0, 2.003, -3.94),
			"head",
			V(0, -1.745, -3.34)
		),
		mesh(
			"lava_hydra_right_head",
			V(1.854, 1.926, 3.09),
			V(2.8, 2.525, -6.55),
			"head",
			V(0, -1.745, -3.34)
		),
		mesh(
			"lava_hydra_right_neck",
			V(5.18, 8.278, 3.522),
			V(2.2, 1.177, -4.36),
			"head",
			V(0, -1.745, -3.34)
		),
		mesh(
			"lava_hydra_left_wing",
			V(6.46, 7.263, 1.042),
			V(-3.8, -0.171, -1.37),
			"wingL",
			V(-1.32, -1.505, -1.42)
		),
		mesh(
			"lava_hydra_right_wing",
			V(6.498, 7.305, 1.048),
			V(4, -0.159, -1.38),
			"wingR",
			V(1.32, -1.505, -1.42)
		),
		mesh(
			"lava_hydra_front_left_leg",
			V(1.897, 4.121, 3.162),
			V(-1.4, -4.567, -3.39),
			"strideA",
			V(-1.44, -3.425, -3.1)
		),
		mesh(
			"lava_hydra_front_right_leg",
			V(1.908, 4.145, 3.18),
			V(1.6, -4.555, -3.4),
			"strideB",
			V(1.44, -3.425, -3.1)
		),
		mesh(
			"lava_hydra_hind_left_leg",
			V(1.919, 4.168, 3.624),
			V(-1.4, -4.543, -0.21),
			"strideB",
			V(-1.44, -3.305, 0.14)
		),
		mesh(
			"lava_hydra_hind_right_leg",
			V(1.93, 4.192, 3.645),
			V(1.4, -4.531, -0.22),
			"strideA",
			V(1.44, -3.305, 0.14)
		),
		mesh(
			"lava_hydra_tail",
			V(2.803, 4.948, 8.408),
			V(0, -3.329, 3.97),
			"tail",
			V(0, -2.945, 1.22)
		),
	},
}

MagmaBodies.inferno_demon = {
	size = V(15.4, 13.6, 7.8),
	body = {
		mesh("inferno_demon_body", V(5.8, 8.33, 2.6), V(0, -1.105, -1.8)),
		mesh(
			"inferno_demon_left_arm",
			V(2.616, 6.67, 3.42),
			V(-2.6, -1.433, -2.21),
			"strideB",
			V(-2.191, 0.354, -1.6)
		),
		mesh(
			"inferno_demon_right_arm",
			V(2.631, 6.71, 3.441),
			V(2.6, -1.421, -2.22),
			"strideA",
			V(2.191, 0.354, -1.6)
		),
		mesh(
			"inferno_demon_left_leg",
			V(2.24, 5.019, 3.054),
			V(-1, -4.299, -2.03),
			"strideA",
			V(-0.857, -2.737, -1.6)
		),
		mesh(
			"inferno_demon_right_leg",
			V(2.253, 5.048, 3.072),
			V(1, -4.287, -2.04),
			"strideB",
			V(0.857, -2.737, -1.6)
		),
		mesh(
			"inferno_demon_head",
			V(1.854, 3.327, 2.266),
			V(0, 1.675, -2.45),
			"head",
			V(0, 1.295, -1.936)
		),
		mesh(
			"inferno_demon_horns",
			V(6.838, 4.755, 2.694),
			V(0, 4.577, -2.66),
			"head",
			V(0, 1.295, -1.936)
		),
		mesh(
			"inferno_demon_left_wing",
			V(7.294, 8.326, 0.625),
			V(-4.2, 2.039, -0.67),
			"wingL",
			V(-1.12, 0.623, -0.592)
		),
		mesh(
			"inferno_demon_right_wing",
			V(7.336, 8.374, 0.629),
			V(4.2, 2.051, -0.68),
			"wingR",
			V(1.12, 0.623, -0.592)
		),
		mesh(
			"inferno_demon_tail",
			V(3.162, 3.404, 5.27),
			V(1, -3.717, 1.31),
			"tail",
			V(0, -2.737, -0.704)
		),
	},
}

MagmaBodies.ember_leviathan = {
	size = V(9.8, 13.6, 11.2),
	body = {
		mesh("ember_leviathan_body", V(9.4, 10.03, 10.2), V(0.2, -1.785, 0.5)),
		mesh(
			"ember_leviathan_head",
			V(2.213, 2.223, 3.42),
			V(0, 2.647, -3.91),
			"head",
			V(0, 2.019, -2.218)
		),
		mesh(
			"ember_leviathan_crest",
			V(5.87, 5.333, 2.631),
			V(0, 4.189, -2.12),
			"head",
			V(0, 2.019, -2.218)
		),
		mesh(
			"ember_leviathan_left_fin",
			V(3.868, 3.634, 0.611),
			V(-2.4, -0.389, -1.33),
			"wingL",
			V(-0.848, -0.737, -1.582)
		),
		mesh(
			"ember_leviathan_right_fin",
			V(3.891, 3.656, 0.614),
			V(2.6, -0.377, -1.34),
			"wingR",
			V(0.848, -0.737, -1.582)
		),
	},
}

MagmaBodies.sun_devourer = {
	size = V(8.6, 13.43, 4.4),
	body = {
		mesh("sun_devourer_body", V(8.2, 9.01, 3), V(0, -1.02, -0.1)),
		mesh(
			"sun_devourer_left_arm",
			V(3.018, 7.012, 3.42),
			V(-2.8, -1.348, -0.51),
			"strideB",
			V(-2.404, 0.55, 0.1)
		),
		mesh(
			"sun_devourer_right_arm",
			V(3.036, 7.054, 3.441),
			V(2.8, -1.336, -0.52),
			"strideA",
			V(2.404, 0.55, 0.1)
		),
		mesh(
			"sun_devourer_left_leg",
			V(2.647, 5.019, 3.054),
			V(-1, -4.214, -0.33),
			"strideA",
			V(-0.945, -2.89, 0.1)
		),
		mesh(
			"sun_devourer_right_leg",
			V(2.662, 5.048, 3.072),
			V(1.2, -4.202, -0.34),
			"strideB",
			V(0.945, -2.89, 0.1)
		),
		mesh("sun_devourer_sun", V(8.858, 8.58, 1.442), V(0, 2.61, 1.45), "rider", V(0, 1.51, 1.3)),
		mesh(
			"sun_devourer_head",
			V(2.279, 2.642, 2.694),
			V(0, 2.622, -0.96),
			"head",
			V(0, 1.51, -0.2)
		),
		mesh(
			"sun_devourer_crown",
			V(3.96, 1.949, 1.042),
			V(0, 3.994, -0.77),
			"head",
			V(0, 1.51, -0.2)
		),
	},
}

return MagmaBodies
