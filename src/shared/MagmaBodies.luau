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
	size = V(6.766, 7.6, 12.086),
	body = {
		mesh("spark_hedgehog_body", V(6.766, 5.933, 8.107), V(0, 0.833, 1.99)),
		mesh(
			"spark_hedgehog_head",
			V(4.677, 4.37, 6.667),
			V(0, 0.615, -2.709),
			"head",
			V(0, 0.565, -0.519)
		),
		mesh(
			"spark_hedgehog_jaws",
			V(1.71, 1.073, 2.824),
			V(0, -1.259, -3.965),
			"head",
			V(0, 0.1, -1.277)
		),
		mesh(
			"spark_hedgehog_front_left_leg",
			V(1.93, 2.907, 3.228),
			V(-1.656, -2.332, -0.75),
			"strideA",
			V(-1.656, -1.3, -0.345)
		),
		mesh(
			"spark_hedgehog_front_right_leg",
			V(1.93, 2.907, 3.228),
			V(1.656, -2.332, -0.75),
			"strideB",
			V(1.656, -1.3, -0.345)
		),
		mesh(
			"spark_hedgehog_hind_left_leg",
			V(1.93, 3.125, 3.053),
			V(-1.656, -2.223, 3.477),
			"strideB",
			V(-1.656, -1.3, 3.657)
		),
		mesh(
			"spark_hedgehog_hind_right_leg",
			V(1.93, 3.125, 3.053),
			V(1.656, -2.223, 3.477),
			"strideA",
			V(1.656, -1.3, 3.657)
		),
	},
}

MagmaBodies.ash_rat = {
	size = V(4.612, 8.2, 16.09),
	body = {
		mesh("ash_rat_body", V(3.672, 4.31, 7.485), V(0, 0.194, -0.014)),
		mesh(
			"ash_rat_head",
			V(3.682, 2.888, 6.417),
			V(0, 0.683, -4.836),
			"head",
			V(0, 0.475, -2.2)
		),
		mesh(
			"ash_rat_jaws",
			V(1.411, 1.064, 3.007),
			V(0, -0.307, -5.941),
			"head",
			V(0, 0.8, -3.284)
		),
		mesh(
			"ash_rat_front_left_leg",
			V(1.76, 3.468, 2.994),
			V(-1.426, -2.354, -2.355),
			"strideA",
			V(-1.426, -1.1, -2.002)
		),
		mesh(
			"ash_rat_front_right_leg",
			V(1.76, 3.468, 2.994),
			V(1.426, -2.354, -2.355),
			"strideB",
			V(1.426, -1.1, -2.002)
		),
		mesh(
			"ash_rat_hind_left_leg",
			V(1.76, 3.649, 2.743),
			V(-1.426, -2.263, 2.428),
			"strideB",
			V(-1.426, -1.1, 2.552)
		),
		mesh(
			"ash_rat_hind_right_leg",
			V(1.76, 3.649, 2.743),
			V(1.426, -2.263, 2.428),
			"strideA",
			V(1.426, -1.1, 2.552)
		),
		mesh("ash_rat_tail", V(1, 5.083, 4.609), V(0, 1.559, 5.74), "tail", V(0, -0.2, 3.674)),
		mesh(
			"ash_rat_ears",
			V(4.541, 1.898, 0.501),
			V(0, 2.353, -4.307),
			"head",
			V(0, 0.8, -4.526)
		),
	},
}

MagmaBodies.cinder_bat = {
	size = V(14.219, 12.102, 5.253),
	body = {
		mesh("cinder_bat_body", V(2.7, 3.893, 3.464), V(0, -1.134, 0.049)),
		mesh(
			"cinder_bat_head",
			V(4.091, 3.737, 3.706),
			V(0, 1.157, -0.774),
			"head",
			V(0, 0.127, -0.216)
		),
		mesh(
			"cinder_bat_left_wing",
			V(6.247, 4.158, 2.054),
			V(-3.789, 1.012, 0.418),
			"wingL",
			V(-1.063, -0.524, -0.121)
		),
		mesh(
			"cinder_bat_right_wing",
			V(6.247, 4.158, 2.054),
			V(3.789, 1.012, 0.418),
			"wingR",
			V(1.063, -0.524, -0.121)
		),
		mesh(
			"cinder_bat_left_leg",
			V(2.117, 4.525, 2.545),
			V(-0.62, -3.789, 0.008),
			"strideA",
			V(-0.62, -2.024, 0.429)
		),
		mesh(
			"cinder_bat_right_leg",
			V(2.117, 4.525, 2.545),
			V(0.62, -3.789, 0.008),
			"strideB",
			V(0.62, -2.024, 0.429)
		),
		mesh(
			"cinder_bat_ears",
			V(2.535, 3.478, 0.914),
			V(0, 4.312, -0.248),
			"head",
			V(0, 1.551, -0.721)
		),
	},
}

MagmaBodies.lava_toad = {
	size = V(8.546, 6.21, 9.025),
	body = {
		mesh("lava_toad_body", V(4.752, 4.312, 6.309), V(0, 0.289, 0.856)),
		mesh(
			"lava_toad_head",
			V(5.666, 4.351, 4.766),
			V(0, 0.93, -2.13),
			"head",
			V(0, 0.592, -0.855)
		),
		mesh(
			"lava_toad_front_left_leg",
			V(2.796, 3.525, 3.698),
			V(-2.875, -1.341, -1.241),
			"strideA",
			V(-2.3, -0.205, -0.693)
		),
		mesh(
			"lava_toad_front_right_leg",
			V(2.796, 3.525, 3.698),
			V(2.875, -1.341, -1.241),
			"strideB",
			V(2.3, -0.205, -0.693)
		),
		mesh(
			"lava_toad_hind_left_leg",
			V(2.796, 3.724, 3.53),
			V(-2.875, -1.241, 2.747),
			"strideB",
			V(-2.3, -0.205, 3.033)
		),
		mesh(
			"lava_toad_hind_right_leg",
			V(2.796, 3.724, 3.53),
			V(2.875, -1.241, 2.747),
			"strideA",
			V(2.3, -0.205, 3.033)
		),
	},
}

MagmaBodies.volcano_turtle = {
	size = V(8.542, 7.706, 12.401),
	body = {
		mesh("volcano_turtle_body", V(7.769, 5.837, 8.879), V(0, 0.934, 1.601)),
		mesh(
			"volcano_turtle_head",
			V(3.954, 3.041, 6.007),
			V(0, 0.058, -3.197),
			"head",
			V(0, -0.397, -0.739)
		),
		mesh(
			"volcano_turtle_jaws",
			V(1.16, 0.429, 1.25),
			V(0, -0.608, -5.023),
			"head",
			V(0, 0.153, -2.465)
		),
		mesh(
			"volcano_turtle_front_left_leg",
			V(3.252, 3.29, 3.59),
			V(-2.645, -2.208, -0.787),
			"strideA",
			V(-2.3, -1.147, -0.559)
		),
		mesh(
			"volcano_turtle_front_right_leg",
			V(3.252, 3.29, 3.59),
			V(2.645, -2.208, -0.787),
			"strideB",
			V(2.3, -1.147, -0.559)
		),
		mesh(
			"volcano_turtle_hind_left_leg",
			V(3.252, 3.588, 3.579),
			V(-2.645, -2.059, 3.646),
			"strideB",
			V(-2.3, -1.147, 3.581)
		),
		mesh(
			"volcano_turtle_hind_right_leg",
			V(3.252, 3.588, 3.579),
			V(2.645, -2.059, 3.646),
			"strideA",
			V(2.3, -1.147, 3.581)
		),
		mesh(
			"volcano_turtle_tail",
			V(1, 0.992, 1.744),
			V(0, -1.045, 5.329),
			"tail",
			V(0, -1.047, 4.601)
		),
	},
}

MagmaBodies.magma_crab = {
	size = V(13.6, 6.1, 11.677),
	body = {
		mesh("magma_crab_body", V(5.6, 4.193, 4.214), V(0, 0.953, 2.477)),
		mesh(
			"magma_crab_head",
			V(3.457, 2.407, 2.458),
			V(0, 0.574, 0.583),
			"head",
			V(0, 0.65, 0.512)
		),
		mesh(
			"magma_crab_front_left_leg",
			V(4.153, 5.608, 2.163),
			V(-4.208, -0.246, 1.366),
			"skitterA",
			V(-2.5, -0.05, 2.012)
		),
		mesh(
			"magma_crab_front_right_leg",
			V(4.153, 5.608, 2.163),
			V(4.208, -0.246, 1.366),
			"skitterB",
			V(2.5, -0.05, 2.012)
		),
		mesh(
			"magma_crab_second_left_leg",
			V(4.625, 5.608, 0.966),
			V(-4.487, -0.246, 3.062),
			"skitterB",
			V(-2.5, -0.05, 3.062)
		),
		mesh(
			"magma_crab_second_right_leg",
			V(4.625, 5.608, 0.966),
			V(4.487, -0.246, 3.062),
			"skitterA",
			V(2.5, -0.05, 3.062)
		),
		mesh(
			"magma_crab_third_left_leg",
			V(4.153, 5.608, 2.163),
			V(-4.208, -0.246, 4.757),
			"skitterA",
			V(-2.5, -0.05, 4.112)
		),
		mesh(
			"magma_crab_third_right_leg",
			V(4.153, 5.608, 2.163),
			V(4.208, -0.246, 4.757),
			"skitterB",
			V(2.5, -0.05, 4.112)
		),
		mesh(
			"magma_crab_left_claw",
			V(3.56, 2.107, 7.484),
			V(-3.82, 0.937, -2.096),
			"clawL",
			V(-2.4, 0.55, 1.012)
		),
		mesh(
			"magma_crab_right_claw",
			V(3.56, 2.107, 7.484),
			V(3.82, 0.937, -2.096),
			"clawR",
			V(2.4, 0.55, 1.012)
		),
	},
}

MagmaBodies.smoke_vulture = {
	size = V(19.028, 10.902, 10.42),
	body = {
		mesh("smoke_vulture_body", V(3.132, 4.2, 4.51), V(0, -0.661, 0.862)),
		mesh(
			"smoke_vulture_head",
			V(3.428, 5.805, 5.86),
			V(-0.083, 2.548, -2.28),
			"head",
			V(0, 0.492, -0.219)
		),
		mesh(
			"smoke_vulture_jaws",
			V(0.84, 0.316, 1.373),
			V(0, 2.6, -3.603),
			"head",
			V(0, 3.151, -1.556)
		),
		mesh(
			"smoke_vulture_left_wing",
			V(7.648, 3.316, 2.408),
			V(-4.616, 1.238, 1.3),
			"wingL",
			V(-1.233, 0.176, 0.599)
		),
		mesh(
			"smoke_vulture_right_wing",
			V(7.648, 3.316, 2.408),
			V(4.616, 1.238, 1.3),
			"wingR",
			V(1.233, 0.176, 0.599)
		),
		mesh(
			"smoke_vulture_left_leg",
			V(1.976, 4.378, 2.375),
			V(-0.8, -3.262, 0.756),
			"strideA",
			V(-0.8, -1.564, 1.149)
		),
		mesh(
			"smoke_vulture_right_leg",
			V(1.976, 4.378, 2.375),
			V(0.8, -3.262, 0.756),
			"strideB",
			V(0.8, -1.564, 1.149)
		),
		mesh(
			"smoke_vulture_tail",
			V(2.723, 2.005, 3.422),
			V(0, -1.865, 3.499),
			"tail",
			V(0, -1.45, 2.341)
		),
	},
}

MagmaBodies.ember_scorpion = {
	size = V(11.28, 12.095, 15.376),
	body = {
		mesh("ember_scorpion_body", V(4, 3.33, 5.458), V(0, -2.633, 1.716)),
		mesh(
			"ember_scorpion_head",
			V(3.201, 2.166, 2.276),
			V(0, -2.802, -1.576),
			"head",
			V(0, -3.048, -0.813)
		),
		mesh(
			"ember_scorpion_front_left_leg",
			V(3.838, 5.164, 2.733),
			V(-3.401, -3.466, -1.147),
			"skitterA",
			V(-1.8, -3.448, -0.113)
		),
		mesh(
			"ember_scorpion_front_right_leg",
			V(3.838, 5.164, 2.733),
			V(3.401, -3.466, -1.147),
			"skitterB",
			V(1.8, -3.448, -0.113)
		),
		mesh(
			"ember_scorpion_second_left_leg",
			V(4.121, 5.164, 1.388),
			V(-3.58, -3.466, 0.756),
			"skitterB",
			V(-1.8, -3.448, 1.054)
		),
		mesh(
			"ember_scorpion_second_right_leg",
			V(4.121, 5.164, 1.388),
			V(3.58, -3.466, 0.756),
			"skitterA",
			V(1.8, -3.448, 1.054)
		),
		mesh(
			"ember_scorpion_third_left_leg",
			V(4.121, 5.164, 1.388),
			V(-3.58, -3.466, 2.518),
			"skitterA",
			V(-1.8, -3.448, 2.22)
		),
		mesh(
			"ember_scorpion_third_right_leg",
			V(4.121, 5.164, 1.388),
			V(3.58, -3.466, 2.518),
			"skitterB",
			V(1.8, -3.448, 2.22)
		),
		mesh(
			"ember_scorpion_rear_left_leg",
			V(3.838, 5.164, 2.733),
			V(-3.401, -3.466, 4.42),
			"skitterB",
			V(-1.8, -3.448, 3.387)
		),
		mesh(
			"ember_scorpion_rear_right_leg",
			V(3.838, 5.164, 2.733),
			V(3.401, -3.466, 4.42),
			"skitterA",
			V(1.8, -3.448, 3.387)
		),
		mesh(
			"ember_scorpion_left_claw",
			V(3.494, 2.137, 7.516),
			V(-3.003, -2.571, -3.93),
			"clawL",
			V(-1.6, -3.048, -0.713)
		),
		mesh(
			"ember_scorpion_right_claw",
			V(3.494, 2.137, 7.516),
			V(3.003, -2.571, -3.93),
			"clawR",
			V(1.6, -3.048, -0.713)
		),
		mesh(
			"ember_scorpion_tail",
			V(1.755, 9.641, 7.901),
			V(0, 1.227, 3.738),
			"sting",
			V(0, -2.848, 4.087)
		),
	},
}

MagmaBodies.coal_wolf = {
	size = V(5.088, 12.465, 16.856),
	body = {
		mesh("coal_wolf_body", V(4.57, 6.13, 8.849), V(0, -0.205, 0.907)),
		mesh(
			"coal_wolf_head",
			V(4.951, 6.16, 7.86),
			V(0, 0.977, -4.498),
			"head",
			V(0, -0.08, -1.826)
		),
		mesh(
			"coal_wolf_jaws",
			V(2.028, 1.156, 3.248),
			V(0, 0.45, -6.092),
			"head",
			V(0, 1.897, -3.104)
		),
		mesh(
			"coal_wolf_front_left_leg",
			V(2.328, 6.038, 4.115),
			V(-1.38, -3.195, -1.943),
			"strideA",
			V(-1.38, -1.008, -1.586)
		),
		mesh(
			"coal_wolf_front_right_leg",
			V(2.328, 6.038, 4.115),
			V(1.38, -3.195, -1.943),
			"strideB",
			V(1.38, -1.008, -1.586)
		),
		mesh(
			"coal_wolf_hind_left_leg",
			V(2.328, 6.243, 3.871),
			V(-1.38, -3.092, 3.998),
			"strideB",
			V(-1.38, -1.008, 3.934)
		),
		mesh(
			"coal_wolf_hind_right_leg",
			V(2.328, 6.243, 3.871),
			V(1.38, -3.092, 3.998),
			"strideA",
			V(1.38, -1.008, 3.934)
		),
		mesh(
			"coal_wolf_tail",
			V(3.04, 7.035, 3.959),
			V(0, 2.715, 6.448),
			"tail",
			V(0, -0.333, 4.894)
		),
		mesh(
			"coal_wolf_ears",
			V(3.408, 2.808, 0.951),
			V(0, 4.173, -3.997),
			"head",
			V(0, 1.897, -4.576)
		),
	},
}

MagmaBodies.ember_cerberus = {
	size = V(10.6, 12.695, 17.262),
	body = {
		mesh("ember_cerberus_body", V(5.986, 6.428, 9.15), V(0, -0.408, 0.187)),
		mesh(
			"ember_cerberus_front_left_leg",
			V(2.839, 6.252, 4.791),
			V(-1.84, -3.196, -2.86),
			"strideA",
			V(-1.84, -0.932, -2.333)
		),
		mesh(
			"ember_cerberus_front_right_leg",
			V(2.839, 6.252, 4.791),
			V(1.84, -3.196, -2.86),
			"strideB",
			V(1.84, -0.932, -2.333)
		),
		mesh(
			"ember_cerberus_hind_left_leg",
			V(2.839, 6.555, 4.433),
			V(-1.84, -3.045, 3.179),
			"strideB",
			V(-1.84, -0.932, 3.325)
		),
		mesh(
			"ember_cerberus_hind_right_leg",
			V(2.839, 6.555, 4.433),
			V(1.84, -3.045, 3.179),
			"strideA",
			V(1.84, -0.932, 3.325)
		),
		mesh(
			"ember_cerberus_tail",
			V(2.4, 5.088, 4.579),
			V(0, 1.755, 6.341),
			"tail",
			V(0, -0.347, 4.419)
		),
		mesh(
			"ember_cerberus_middle_neck",
			V(2.31, 4.87, 3.855),
			V(0, 1.521, -3.378),
			"head",
			V(0, -0.147, -2.581)
		),
		mesh(
			"ember_cerberus_middle_head",
			V(4, 4.297, 6.25),
			V(0, 4.199, -5.406),
			"head",
			V(0, -0.147, -2.581)
		),
		mesh(
			"ember_cerberus_middle_jaws",
			V(1.711, 0.975, 2.741),
			V(0, 2.332, -6.56),
			"head",
			V(0, 3.553, -4.039)
		),
		mesh(
			"ember_cerberus_left_neck",
			V(3.89, 3.774, 4.165),
			V(-1.991, 0.519, -3.323),
			"head",
			V(-1.1, -0.147, -2.581)
		),
		mesh(
			"ember_cerberus_left_head",
			V(4, 4.297, 6.25),
			V(-3.3, 2.299, -5.506),
			"head",
			V(-1.1, -0.147, -2.581)
		),
		mesh(
			"ember_cerberus_left_jaws",
			V(1.711, 0.975, 2.741),
			V(-3.3, 0.432, -6.66),
			"head",
			V(-3.3, 1.653, -4.139)
		),
		mesh(
			"ember_cerberus_right_neck",
			V(3.89, 3.774, 4.165),
			V(1.991, 0.519, -3.323),
			"head",
			V(1.1, -0.147, -2.581)
		),
		mesh(
			"ember_cerberus_right_head",
			V(4, 4.297, 6.25),
			V(3.3, 2.299, -5.506),
			"head",
			V(1.1, -0.147, -2.581)
		),
		mesh(
			"ember_cerberus_right_jaws",
			V(1.711, 0.975, 2.741),
			V(3.3, 0.432, -6.66),
			"head",
			V(3.3, 1.653, -4.139)
		),
	},
}

MagmaBodies.slag_golem = {
	size = V(10.65, 11.007, 5.026),
	body = {
		mesh("slag_golem_body", V(8.4, 7.55, 4.031), V(0, 1.729, 0.401)),
		mesh(
			"slag_golem_head",
			V(3.09, 3.306, 3.525),
			V(0, 3.636, -0.637),
			"head",
			V(0, 2.704, 0.516)
		),
		mesh(
			"slag_golem_jaws",
			V(3.12, 1.341, 2.511),
			V(0, 2.858, -1.258),
			"head",
			V(0, 3.529, -0.02)
		),
		mesh(
			"slag_golem_left_arm",
			V(2.928, 8.656, 4.475),
			V(-3.861, 0.047, -0.175),
			"strideB",
			V(-3.45, 2.403, 0.516)
		),
		mesh(
			"slag_golem_right_arm",
			V(2.928, 8.656, 4.475),
			V(3.861, 0.047, -0.175),
			"strideA",
			V(3.45, 2.403, 0.516)
		),
		mesh(
			"slag_golem_left_leg",
			V(3.794, 4.257, 4.139),
			V(-1.458, -3.375, 0.444),
			"strideA",
			V(-1.35, -1.596, 0.516)
		),
		mesh(
			"slag_golem_right_leg",
			V(3.794, 4.257, 4.139),
			V(1.458, -3.375, 0.444),
			"strideB",
			V(1.35, -1.596, 0.516)
		),
	},
}

MagmaBodies.obsidian_spider = {
	size = V(12.776, 8.56, 11.5),
	body = {
		mesh("obsidian_spider_body", V(4.4, 5.108, 7.137), V(0, 1.166, 1.682)),
		mesh(
			"obsidian_spider_head",
			V(3.381, 3.878, 2.497),
			V(0, -0.841, -2.723),
			"head",
			V(0, -0.28, -1.65)
		),
		mesh(
			"obsidian_spider_front_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, 0, -3.359),
			"skitterA",
			V(-1.3, -0.38, -1.35)
		),
		mesh(
			"obsidian_spider_front_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, 0, -3.359),
			"skitterB",
			V(1.3, -0.38, -1.35)
		),
		mesh(
			"obsidian_spider_second_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, 0, -0.992),
			"skitterB",
			V(-1.3, -0.38, -0.45)
		),
		mesh(
			"obsidian_spider_second_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, 0, -0.992),
			"skitterA",
			V(1.3, -0.38, -0.45)
		),
		mesh(
			"obsidian_spider_third_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, 0, 0.992),
			"skitterA",
			V(-1.3, -0.38, 0.45)
		),
		mesh(
			"obsidian_spider_third_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, 0, 0.992),
			"skitterB",
			V(1.3, -0.38, 0.45)
		),
		mesh(
			"obsidian_spider_rear_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, 0, 3.359),
			"skitterB",
			V(-1.3, -0.38, 1.35)
		),
		mesh(
			"obsidian_spider_rear_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, 0, 3.359),
			"skitterA",
			V(1.3, -0.38, 1.35)
		),
	},
}

MagmaBodies.ember_cobra = {
	size = V(8.37, 9.358, 21.4),
	body = {
		mesh("ember_cobra_body", V(2.2, 1.811, 15.641), V(0, -3.774, 2.88)),
		mesh(
			"ember_cobra_neck",
			V(2.156, 7.074, 3.748),
			V(0, -0.874, -5.197),
			"head",
			V(0, -3.834, -4.3)
		),
		mesh(
			"ember_cobra_hood",
			V(8.37, 7.316, 1.124),
			V(0, 1.021, -5.648),
			"head",
			V(0, -3.834, -4.3)
		),
		mesh(
			"ember_cobra_head",
			V(3.682, 3.252, 5.083),
			V(0, 2.242, -8.159),
			"head",
			V(0, 1.331, -6.035)
		),
		mesh(
			"ember_cobra_jaws",
			V(2.001, 1.411, 2.606),
			V(0, 1.57, -8.11),
			"head",
			V(0, 2.541, -5.618)
		),
	},
}

MagmaBodies.inferno_shark = {
	size = V(11.2, 9.6, 16.262),
	body = {
		mesh("inferno_shark_body", V(4.002, 9.27, 12.368), V(0, 0.165, 1.947)),
		mesh(
			"inferno_shark_head",
			V(4.418, 3.672, 4.678),
			V(0, -0.09, -5.792),
			"head",
			V(0, -0.2, -3.829)
		),
		mesh(
			"inferno_shark_jaws",
			V(2.941, 1.391, 2.951),
			V(0, -1.281, -6.183),
			"head",
			V(0, 0, -3.453)
		),
		mesh(
			"inferno_shark_left_fin",
			V(4.788, 1.445, 2.912),
			V(-3.206, -1.378, -1.685),
			"wingL",
			V(-1.5, -0.9, -2.329)
		),
		mesh(
			"inferno_shark_right_fin",
			V(4.788, 1.445, 2.912),
			V(3.206, -1.378, -1.685),
			"wingR",
			V(1.5, -0.9, -2.329)
		),
	},
}

MagmaBodies.magma_bull = {
	size = V(8.405, 9.715, 15.743),
	body = {
		mesh("magma_bull_body", V(4.37, 5.497, 9.033), V(0, 1.849, 1.232)),
		mesh(
			"magma_bull_head",
			V(4.636, 4.227, 7.817),
			V(0, 1.65, -3.963),
			"head",
			V(0, 1.998, -1.421)
		),
		mesh(
			"magma_bull_jaws",
			V(2.326, 1.203, 2.95),
			V(0, -0.115, -5.656),
			"head",
			V(0, 1.543, -2.737)
		),
		mesh(
			"magma_bull_front_left_leg",
			V(2.903, 6.601, 3.92),
			V(-1.748, -1.557, -1.257),
			"strideA",
			V(-1.748, 0.842, -1.181)
		),
		mesh(
			"magma_bull_front_right_leg",
			V(2.903, 6.601, 3.92),
			V(1.748, -1.557, -1.257),
			"strideB",
			V(1.748, 0.842, -1.181)
		),
		mesh(
			"magma_bull_hind_left_leg",
			V(2.903, 6.898, 4.021),
			V(-1.748, -1.409, 4.409),
			"strideB",
			V(-1.748, 0.842, 4.339)
		),
		mesh(
			"magma_bull_hind_right_leg",
			V(2.903, 6.898, 4.021),
			V(1.748, -1.409, 4.409),
			"strideA",
			V(1.748, 0.842, 4.339)
		),
		mesh(
			"magma_bull_tail",
			V(0.917, 3.637, 2.334),
			V(0, 0.355, 6.704),
			"tail",
			V(0, 1.943, 5.699)
		),
		mesh(
			"magma_bull_horns",
			V(8.405, 2.937, 1.897),
			V(0, 3.389, -4.288),
			"head",
			V(0, 1.543, -4.301)
		),
	},
}

MagmaBodies.comet_lion = {
	size = V(5.788, 11.861, 15.882),
	body = {
		mesh("comet_lion_body", V(3.24, 3.292, 8.849), V(0, -0.435, 1.003)),
		mesh(
			"comet_lion_head",
			V(4.227, 4.616, 7.464),
			V(0, 1.185, -4.209),
			"head",
			V(0, 0.222, -1.73)
		),
		mesh(
			"comet_lion_jaws",
			V(1.964, 1.119, 3.147),
			V(0, 0.567, -5.678),
			"head",
			V(0, 1.969, -2.784)
		),
		mesh(
			"comet_lion_front_left_leg",
			V(2.328, 6.017, 3.994),
			V(-1.38, -2.903, -1.907),
			"strideA",
			V(-1.38, -0.706, -1.49)
		),
		mesh(
			"comet_lion_front_right_leg",
			V(2.328, 6.017, 3.994),
			V(1.38, -2.903, -1.907),
			"strideB",
			V(1.38, -0.706, -1.49)
		),
		mesh(
			"comet_lion_hind_left_leg",
			V(2.328, 6.243, 3.587),
			V(-1.38, -2.79, 3.953),
			"strideB",
			V(-1.38, -0.706, 4.03)
		),
		mesh(
			"comet_lion_hind_right_leg",
			V(2.328, 6.243, 3.587),
			V(1.38, -2.79, 3.953),
			"strideA",
			V(1.38, -0.706, 4.03)
		),
		mesh(
			"comet_lion_tail",
			V(1.6, 6.155, 2.933),
			V(0, 2.853, 6.475),
			"tail",
			V(0, 0.069, 5.19)
		),
		mesh(
			"comet_lion_mane",
			V(5.788, 6.55, 3.193),
			V(0, 1.719, -1.866),
			"head",
			V(0, 1.069, -2.21)
		),
		mesh(
			"comet_lion_ears",
			V(3.564, 1.107, 0.605),
			V(0, 3.313, -4.05),
			"head",
			V(0, 1.969, -4.21)
		),
	},
}

MagmaBodies.lava_mantis = {
	size = V(9.064, 12.9, 14.3),
	body = {
		mesh("lava_mantis_body", V(2.72, 4.571, 8.259), V(0, -0.678, 2.255)),
		mesh(
			"lava_mantis_left_wing",
			V(2.436, 0.489, 6.546),
			V(-1.15, -0.335, 3.877),
			"wingL",
			V(-0.5, -0.45, 0.95)
		),
		mesh(
			"lava_mantis_right_wing",
			V(2.436, 0.489, 6.546),
			V(1.15, -0.335, 3.877),
			"wingR",
			V(0.5, -0.45, 0.95)
		),
		mesh(
			"lava_mantis_head",
			V(4.6, 5.712, 3.043),
			V(0, 3.594, -2.627),
			"head",
			V(0, 1.15, -1.55)
		),
		mesh(
			"lava_mantis_left_claw",
			V(2.336, 5.065, 6.217),
			V(-1.576, 0.682, -4.041),
			"clawL",
			V(-0.8, 0.75, -1.35)
		),
		mesh(
			"lava_mantis_right_claw",
			V(2.336, 5.065, 6.217),
			V(1.576, 0.682, -4.041),
			"clawR",
			V(0.8, 0.75, -1.35)
		),
		mesh(
			"lava_mantis_front_left_leg",
			V(3.76, 7.464, 2.546),
			V(-2.652, -2.718, -0.577),
			"skitterA",
			V(-1.1, -1.75, 0.35)
		),
		mesh(
			"lava_mantis_front_right_leg",
			V(3.76, 7.464, 2.546),
			V(2.652, -2.718, -0.577),
			"skitterB",
			V(1.1, -1.75, 0.35)
		),
		mesh(
			"lava_mantis_second_left_leg",
			V(3.76, 7.464, 2.546),
			V(-2.652, -2.718, 3.277),
			"skitterB",
			V(-1.1, -1.75, 2.35)
		),
		mesh(
			"lava_mantis_second_right_leg",
			V(3.76, 7.464, 2.546),
			V(2.652, -2.718, 3.277),
			"skitterA",
			V(1.1, -1.75, 2.35)
		),
	},
}

MagmaBodies.hell_horse = {
	size = V(4.725, 12.6, 16.493),
	body = {
		mesh("hell_horse_body", V(4.725, 3.082, 8.629), V(0, 0.646, -0.165)),
		mesh(
			"hell_horse_head",
			V(3.136, 4.878, 6.618),
			V(0, 2.592, -4.938),
			"head",
			V(0, 1.23, -2.83)
		),
		mesh(
			"hell_horse_jaws",
			V(1.573, 0.846, 2.789),
			V(0, 2.81, -6.508),
			"head",
			V(0, 3.9, -4.13)
		),
		mesh(
			"hell_horse_front_left_leg",
			V(1.916, 7.584, 2.787),
			V(-1.334, -2.508, -2.58),
			"strideA",
			V(-1.334, 0.3, -2.596)
		),
		mesh(
			"hell_horse_front_right_leg",
			V(1.916, 7.584, 2.787),
			V(1.334, -2.508, -2.58),
			"strideB",
			V(1.334, 0.3, -2.596)
		),
		mesh(
			"hell_horse_hind_left_leg",
			V(1.916, 7.711, 3.066),
			V(-1.334, -2.444, 2.712),
			"strideB",
			V(-1.334, 0.3, 2.786)
		),
		mesh(
			"hell_horse_hind_right_leg",
			V(1.916, 7.711, 3.066),
			V(1.334, -2.444, 2.712),
			"strideA",
			V(1.334, 0.3, 2.786)
		),
		mesh("hell_horse_tail", V(2.4, 3.494, 4.438), V(0, 0.24, 6.028), "tail", V(0, 1.1, 4.012)),
		mesh(
			"hell_horse_ears",
			V(2.426, 1.355, 0.502),
			V(0, 5.31, -5.083),
			"head",
			V(0, 3.9, -5.188)
		),
		mesh("hell_horse_mane", V(0.7, 5.235, 6.8), V(0, 3.683, -3.688), "head", V(0, 1.5, -2.988)),
	},
}

MagmaBodies.fire_phoenix = {
	size = V(20.725, 11.102, 13.576),
	body = {
		mesh("fire_phoenix_body", V(2.808, 4.023, 4.282), V(0, -0.663, -1.766)),
		mesh(
			"fire_phoenix_head",
			V(3, 5.902, 5.676),
			V(0, 2.6, -3.95),
			"head",
			V(0, 0.514, -2.694)
		),
		mesh(
			"fire_phoenix_jaws",
			V(0.88, 0.329, 1.22),
			V(0, 2.074, -5.456),
			"head",
			V(0, 2.651, -3.422)
		),
		mesh(
			"fire_phoenix_left_wing",
			V(9.226, 6.215, 4.987),
			V(-5.187, 0.459, -0.106),
			"wingL",
			V(-1.105, 0.001, -2.012)
		),
		mesh(
			"fire_phoenix_right_wing",
			V(9.226, 6.215, 4.987),
			V(5.187, 0.459, -0.106),
			"wingR",
			V(1.105, 0.001, -2.012)
		),
		mesh(
			"fire_phoenix_left_leg",
			V(1.976, 4.481, 2.375),
			V(-0.8, -3.31, -1.855),
			"strideA",
			V(-0.8, -1.559, -1.462)
		),
		mesh(
			"fire_phoenix_right_leg",
			V(1.976, 4.481, 2.375),
			V(0.8, -3.31, -1.855),
			"strideB",
			V(0.8, -1.559, -1.462)
		),
		mesh(
			"fire_phoenix_tail",
			V(4, 3.338, 7.725),
			V(0, -2.89, 2.925),
			"tail",
			V(0, -1.742, -0.41)
		),
	},
}

MagmaBodies.volcano_dragon = {
	size = V(18.288, 11.85, 21.01),
	body = {
		mesh("volcano_dragon_body", V(3.456, 4.918, 8.619), V(0, 0.07, -1.165)),
		mesh(
			"volcano_dragon_head",
			V(5.1, 5.629, 7.96),
			V(0, 1.735, -6.525),
			"head",
			V(0, 0.072, -3.789)
		),
		mesh(
			"volcano_dragon_jaws",
			V(2.138, 1.094, 3.341),
			V(0, 1.666, -8.297),
			"head",
			V(0, 3.075, -5.345)
		),
		mesh(
			"volcano_dragon_front_left_leg",
			V(2.697, 5.813, 4.934),
			V(-1.472, -2.995, -4.258),
			"strideA",
			V(-1.472, -0.89, -3.561)
		),
		mesh(
			"volcano_dragon_front_right_leg",
			V(2.697, 5.813, 4.934),
			V(1.472, -2.995, -4.258),
			"strideB",
			V(1.472, -0.89, -3.561)
		),
		mesh(
			"volcano_dragon_hind_left_leg",
			V(2.697, 6.101, 4.596),
			V(-1.472, -2.851, 1.344),
			"strideB",
			V(-1.472, -0.89, 1.683)
		),
		mesh(
			"volcano_dragon_hind_right_leg",
			V(2.697, 6.101, 4.596),
			V(1.472, -2.851, 1.344),
			"strideA",
			V(1.472, -0.89, 1.683)
		),
		mesh(
			"volcano_dragon_tail",
			V(2, 3.556, 8.566),
			V(0, -1.034, 6.222),
			"tail",
			V(0, -0.625, 2.575)
		),
		mesh(
			"volcano_dragon_horns",
			V(3.931, 2.131, 3.697),
			V(0, 4.859, -4.673),
			"head",
			V(0, 3.075, -6.725)
		),
		mesh(
			"volcano_dragon_left_wing",
			V(8.315, 5.364, 2.661),
			V(-4.757, 2.82, -1.79),
			"wingL",
			V(-1.12, 0.848, -2.535)
		),
		mesh(
			"volcano_dragon_right_wing",
			V(8.315, 5.364, 2.661),
			V(4.757, 2.82, -1.79),
			"wingR",
			V(1.12, 0.848, -2.535)
		),
	},
}

MagmaBodies.magma_titan = {
	size = V(11.73, 13.128, 5.282),
	body = {
		mesh("magma_titan_body", V(5.88, 5.15, 3.789), V(0, -0.031, 0.335)),
		mesh(
			"magma_titan_head",
			V(3.818, 4.797, 3.395),
			V(0, 4.166, -0.655),
			"head",
			V(0, 2.444, 0.464)
		),
		mesh(
			"magma_titan_jaws",
			V(1.915, 1.156, 1.749),
			V(0, 2.392, -1.101),
			"head",
			V(0, 3.564, 0.952)
		),
		mesh(
			"magma_titan_left_arm",
			V(3.475, 9.638, 5.037),
			V(-4.128, -0.214, -0.122),
			"strideB",
			V(-3.578, 2.122, 0.464)
		),
		mesh(
			"magma_titan_right_arm",
			V(3.475, 9.638, 5.037),
			V(4.128, -0.214, -0.122),
			"strideA",
			V(3.578, 2.122, 0.464)
		),
		mesh(
			"magma_titan_left_leg",
			V(4.155, 4.788, 4.533),
			V(-1.512, -4.17, 0.374),
			"strideA",
			V(-1.4, -2.156, 0.464)
		),
		mesh(
			"magma_titan_right_leg",
			V(4.155, 4.788, 4.533),
			V(1.512, -4.17, 0.374),
			"strideB",
			V(1.4, -2.156, 0.464)
		),
		mesh(
			"magma_titan_horns",
			V(6.922, 2.415, 1.555),
			V(0, 5.086, -0.329),
			"head",
			V(0, 3.564, -0.336)
		),
	},
}

MagmaBodies.lava_hydra = {
	size = V(16.651, 13.224, 18.473),
	body = {
		mesh("lava_hydra_body", V(4.32, 4.982, 8.186), V(0, -1.055, -1.206)),
		mesh(
			"lava_hydra_front_left_leg",
			V(2.839, 5.496, 5.157),
			V(-1.84, -3.839, -4.132),
			"strideA",
			V(-1.84, -1.862, -3.385)
		),
		mesh(
			"lava_hydra_front_right_leg",
			V(2.839, 5.496, 5.157),
			V(1.84, -3.839, -4.132),
			"strideB",
			V(1.84, -1.862, -3.385)
		),
		mesh(
			"lava_hydra_hind_left_leg",
			V(2.839, 5.812, 4.869),
			V(-1.84, -3.681, 1.195),
			"strideB",
			V(-1.84, -1.862, 1.584)
		),
		mesh(
			"lava_hydra_hind_right_leg",
			V(2.839, 5.812, 4.869),
			V(1.84, -3.681, 1.195),
			"strideA",
			V(1.84, -1.862, 1.584)
		),
		mesh(
			"lava_hydra_tail",
			V(2, 2.643, 7.349),
			V(0, -1.929, 5.562),
			"tail",
			V(0, -1.612, 2.508)
		),
		mesh(
			"lava_hydra_middle_neck",
			V(1.87, 6.338, 3.387),
			V(0, 2.108, -4.255),
			"head",
			V(0, -0.712, -3.493)
		),
		mesh(
			"lava_hydra_middle_head",
			V(3.273, 3.18, 5.34),
			V(0, 5.022, -5.667),
			"head",
			V(0, -0.712, -3.493)
		),
		mesh(
			"lava_hydra_middle_jaws",
			V(1.733, 0.869, 2.495),
			V(0, 3.683, -6.66),
			"head",
			V(0, 4.788, -4.389)
		),
		mesh(
			"lava_hydra_left_neck",
			V(3.877, 4.375, 4.271),
			V(-2.301, 0.643, -4.663),
			"head",
			V(-1.1, -0.712, -3.493)
		),
		mesh(
			"lava_hydra_left_head",
			V(3.273, 3.18, 5.34),
			V(-3.6, 2.422, -6.567),
			"head",
			V(-1.1, -0.712, -3.493)
		),
		mesh(
			"lava_hydra_left_jaws",
			V(1.733, 0.869, 2.495),
			V(-3.6, 1.083, -7.56),
			"head",
			V(-3.6, 2.188, -5.289)
		),
		mesh(
			"lava_hydra_right_neck",
			V(3.877, 4.375, 4.271),
			V(2.301, 0.643, -4.663),
			"head",
			V(1.1, -0.712, -3.493)
		),
		mesh(
			"lava_hydra_right_head",
			V(3.273, 3.18, 5.34),
			V(3.6, 2.422, -6.567),
			"head",
			V(1.1, -0.712, -3.493)
		),
		mesh(
			"lava_hydra_right_jaws",
			V(1.733, 0.869, 2.495),
			V(3.6, 1.083, -7.56),
			"head",
			V(3.6, 2.188, -5.289)
		),
		mesh(
			"lava_hydra_left_wing",
			V(7.066, 4.791, 2.255),
			V(-4.594, 1.592, -0.76),
			"wingL",
			V(-1.5, -0.212, -1.393)
		),
		mesh(
			"lava_hydra_right_wing",
			V(7.066, 4.791, 2.255),
			V(4.594, 1.592, -0.76),
			"wingR",
			V(1.5, -0.212, -1.393)
		),
	},
}

MagmaBodies.inferno_demon = {
	size = V(17.26, 14.621, 9.412),
	body = {
		mesh("inferno_demon_body", V(4.9, 7.5, 3.014), V(0, -1.761, -2.167)),
		mesh(
			"inferno_demon_head",
			V(3.545, 3.396, 3.221),
			V(0, 3.03, -3.055),
			"head",
			V(0, 1.89, -2.064)
		),
		mesh(
			"inferno_demon_jaws",
			V(1.729, 1.212, 1.755),
			V(0, 2.48, -3.442),
			"head",
			V(0, 3.45, -1.468)
		),
		mesh(
			"inferno_demon_left_arm",
			V(2.602, 9.162, 4.019),
			V(-3.379, -1.244, -2.697),
			"strideB",
			V(-2.968, 1.589, -2.064)
		),
		mesh(
			"inferno_demon_right_arm",
			V(2.602, 9.162, 4.019),
			V(3.379, -1.244, -2.697),
			"strideA",
			V(2.968, 1.589, -2.064)
		),
		mesh(
			"inferno_demon_left_leg",
			V(2.758, 5.27, 3.065),
			V(-1.026, -4.676, -2.27),
			"strideA",
			V(-0.95, -2.411, -2.064)
		),
		mesh(
			"inferno_demon_right_leg",
			V(2.758, 5.27, 3.065),
			V(1.026, -4.676, -2.27),
			"strideB",
			V(0.95, -2.411, -2.064)
		),
		mesh(
			"inferno_demon_horns",
			V(3.48, 3.152, 1.211),
			V(0, 5.734, -2.542),
			"head",
			V(0, 3.45, -2.664)
		),
		mesh(
			"inferno_demon_left_wing",
			V(7.709, 5.409, 2.473),
			V(-4.558, 3.122, -0.378),
			"wingL",
			V(-1.2, 1.09, -1.064)
		),
		mesh(
			"inferno_demon_right_wing",
			V(7.709, 5.409, 2.473),
			V(4.558, 3.122, -0.378),
			"wingR",
			V(1.2, 1.09, -1.064)
		),
		mesh(
			"inferno_demon_tail",
			V(1.14, 3.11, 6.019),
			V(0, -3.084, 1.697),
			"tail",
			V(0, -2.711, -1.064)
		),
	},
}

MagmaBodies.ember_leviathan = {
	size = V(9.2, 13.842, 28.54),
	body = {
		mesh("ember_leviathan_body", V(3, 4.842, 20.808), V(0, -4.5, 3.866)),
		mesh(
			"ember_leviathan_neck",
			V(9.2, 10.368, 6.084),
			V(0, -0.941, -7.012),
			"head",
			V(0, -5.346, -5.87)
		),
		mesh(
			"ember_leviathan_head",
			V(4.772, 3.95, 6.21),
			V(0, 3.674, -11.165),
			"head",
			V(0, 2.245, -8.478)
		),
		mesh(
			"ember_leviathan_jaws",
			V(2.66, 1.469, 3.729),
			V(0, 2.417, -11.418),
			"head",
			V(0, 3.929, -8.06)
		),
		mesh(
			"ember_leviathan_horns",
			V(4.586, 2.212, 3.868),
			V(0, 5.815, -7.509),
			"head",
			V(0, 3.929, -9.67)
		),
		mesh(
			"ember_leviathan_fins",
			V(8.873, 1.537, 0.736),
			V(0, 4.473, -9.426),
			"head",
			V(0, 3.929, -9.67)
		),
	},
}

MagmaBodies.sun_devourer = {
	size = V(11.918, 15.708, 5.915),
	body = {
		mesh("sun_devourer_body", V(5.88, 7.6, 3.811), V(0, -2.246, -0.03)),
		mesh(
			"sun_devourer_head",
			V(4.091, 3.599, 3.708),
			V(0, 2.629, -1.009),
			"head",
			V(0, 1.454, 0.147)
		),
		mesh(
			"sun_devourer_jaws",
			V(2.223, 1.398, 2.025),
			V(0, 1.775, -1.45),
			"head",
			V(0, 2.954, 0.827)
		),
		mesh(
			"sun_devourer_left_arm",
			V(3.618, 9.74, 5.115),
			V(-4.15, -1.16, -0.4),
			"strideB",
			V(-3.578, 1.125, 0.147)
		),
		mesh(
			"sun_devourer_right_arm",
			V(3.618, 9.74, 5.115),
			V(4.15, -1.16, -0.4),
			"strideA",
			V(3.578, 1.125, 0.147)
		),
		mesh(
			"sun_devourer_left_leg",
			V(4.155, 4.995, 4.533),
			V(-1.512, -5.357, 0.058),
			"strideA",
			V(-1.4, -3.246, 0.147)
		),
		mesh(
			"sun_devourer_right_leg",
			V(4.155, 4.995, 4.533),
			V(1.512, -5.357, 0.058),
			"strideB",
			V(1.4, -3.246, 0.147)
		),
		mesh(
			"sun_devourer_sun",
			V(9.353, 10.8, 0.5),
			V(0, 2.454, 2.047),
			"orbit",
			V(0, 2.654, 2.047)
		),
		mesh(
			"sun_devourer_horns",
			V(3.931, 1.879, 3.29),
			V(0, 4.58, 1.312),
			"head",
			V(0, 2.954, -0.553)
		),
	},
}

return MagmaBodies
