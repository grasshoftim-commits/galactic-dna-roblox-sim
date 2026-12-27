--!strict
-- The newer creatures of both planets, put together from the meshes in CreatureMeshes. The first piece
-- is always the trunk. Made by the workshop.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Wild = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local WildBodies: { [string]: Wild } = {}

WildBodies.robo_rex = {
	size = V(6.89, 12.00, 12.90),
	body = {
		mesh("robo_rex_body", V(5.139, 8.042, 6.744), V(0.016, 1.672, -0.513)),
		mesh(
			"robo_rex_head",
			V(2.874, 4.918, 4.117),
			V(0.008, 3.541, -4.393),
			"head",
			V(0, 2.066, -2.953)
		),
		mesh(
			"robo_rex_left_leg",
			V(1.922, 6.365, 3.332),
			V(-2.484, -2.812, 0.38),
			"strideA",
			V(-2.484, -0.138, 0.38)
		),
		mesh(
			"robo_rex_right_leg",
			V(1.924, 6.371, 3.342),
			V(2.484, -2.815, 0.382),
			"strideB",
			V(2.484, -0.139, 0.382)
		),
		mesh(
			"robo_rex_tail",
			V(2.054, 2.157, 3.991),
			V(0.007, -0.409, 4.457),
			"tail",
			V(0.007, -0.409, 2.461)
		),
	},
}

WildBodies.storm_god = {
	size = V(10.06, 17.00, 3.94),
	body = {
		mesh("storm_god_body", V(9.696, 12.207, 3.94), V(-0.004, 0.205, 0)),
		mesh(
			"storm_god_head",
			V(5.189, 3.277, 3.277),
			V(0.006, 6.862, 0.051),
			"head",
			V(0, 5.878, 1.198)
		),
		mesh(
			"storm_god_left_arm",
			V(4.153, 7.356, 2.099),
			V(-2.955, 0.023, 0.676),
			"strideB",
			V(-1.917, 2.229, 0.676)
		),
		mesh(
			"storm_god_right_arm",
			V(4.122, 7.348, 2.086),
			V(2.97, 0.019, 0.674),
			"strideA",
			V(1.94, 2.223, 0.674)
		),
		mesh(
			"storm_god_left_leg",
			V(2.181, 7.083, 3.235),
			V(-1.771, -4.958, -0.209),
			"strideA",
			V(-1.771, -1.984, -0.209)
		),
		mesh(
			"storm_god_right_leg",
			V(2.187, 7.082, 3.241),
			V(1.774, -4.958, -0.216),
			"strideB",
			V(1.774, -1.984, -0.216)
		),
	},
}

WildBodies.obsidian_spider = {
	size = V(8.62, 7.00, 8.35),
	body = {
		mesh("obsidian_spider_body", V(2.221, 3.117, 6.247), V(0, -0.489, 1.053)),
		mesh(
			"obsidian_spider_head",
			V(2.148, 2.347, 2.368),
			V(0.007, -0.017, -0.193),
			"head",
			V(0, -0.721, 0.636)
		),
		mesh(
			"obsidian_spider_left_legs",
			V(4.009, 6.989, 7.685),
			V(2.307, 0.003, -0.332),
			"skitterB",
			V(0.302, 0.003, -0.332)
		),
		mesh(
			"obsidian_spider_right_legs",
			V(3.994, 7, 7.684),
			V(-2.314, 0, -0.334),
			"skitterA",
			V(-0.317, 0, -0.334)
		),
	},
}

WildBodies.inferno_demon = {
	size = V(11.20, 14.36, 7.50),
	body = {
		mesh("inferno_demon_body", V(3.911, 8.186, 7.499), V(0, -1.853, 0)),
		mesh(
			"inferno_demon_head",
			V(5.486, 5.14, 2.933),
			V(-0.009, 4.609, -1.685),
			"head",
			V(0, 3.067, -0.658)
		),
		mesh(
			"inferno_demon_left_arm",
			V(3.575, 6.624, 2.049),
			V(-3.299, -1.449, -1.508),
			"strideB",
			V(-2.405, 0.538, -1.508)
		),
		mesh(
			"inferno_demon_right_arm",
			V(3.572, 6.632, 2.047),
			V(3.303, -1.448, -1.51),
			"strideA",
			V(2.41, 0.542, -1.51)
		),
		mesh(
			"inferno_demon_left_leg",
			V(1.936, 4.777, 2.791),
			V(-1.819, -4.791, -1.397),
			"strideA",
			V(-1.819, -2.784, -1.397)
		),
		mesh(
			"inferno_demon_right_leg",
			V(1.932, 4.775, 2.793),
			V(1.817, -4.791, -1.397),
			"strideB",
			V(1.817, -2.785, -1.397)
		),
		mesh(
			"inferno_demon_left_wing",
			V(6.107, 5.785, 1.633),
			V(-4.946, 2.565, -1.131),
			"wingL",
			V(-1.892, 1.408, -1.131)
		),
		mesh(
			"inferno_demon_right_wing",
			V(6.093, 5.802, 1.648),
			V(4.953, 2.561, -1.134),
			"wingR",
			V(1.906, 1.401, -1.134)
		),
	},
}

WildBodies.storm_kraken = {
	size = V(14.00, 10.66, 13.84),
	body = {
		mesh(
			"storm_kraken_head",
			V(5.017, 9.397, 9.951),
			V(-0.016, 0.629, 0.187),
			"head",
			V(0, -2.19, 3.67)
		),
		mesh(
			"storm_kraken_left_tentacles",
			V(6.63, 4.014, 13.82),
			V(-3.685, -3.321, -0.008),
			"skitterA",
			V(-0.37, -3.321, -0.008)
		),
		mesh(
			"storm_kraken_right_tentacles",
			V(7.439, 4.022, 13.837),
			V(3.281, -3.316, 0),
			"skitterB",
			V(-0.439, -3.316, 0)
		),
	},
}

WildBodies.lava_hydra = {
	size = V(9.42, 12.00, 13.12),
	body = {
		mesh("lava_hydra_body", V(9.416, 10.415, 10.207), V(0, -0.792, 0.948)),
		mesh(
			"lava_hydra_left_head",
			V(2.668, 3.708, 4.14),
			V(-1.95, 4.146, -4.489),
			"head",
			V(0, 3.033, -3.04)
		),
		mesh(
			"lava_hydra_middle_head",
			V(1.653, 3.702, 2.099),
			V(1.854, 3, -2.815),
			"head",
			V(0, 3.033, -3.04)
		),
		mesh(
			"lava_hydra_right_head",
			V(2.697, 3.712, 4.147),
			V(1.909, 4.143, -4.483),
			"head",
			V(0, 3.033, -3.04)
		),
		mesh("lava_hydra_front_left_leg", V(1.229, 3.841, 2.09), V(-1.895, -4.066, -2.25)),
		mesh("lava_hydra_front_right_leg", V(1.238, 3.842, 2.089), V(1.848, -4.071, -2.239)),
		mesh("lava_hydra_hind_legs", V(4.976, 3.84, 2.077), V(-0.02, -4.07, -2.237)),
		mesh(
			"lava_hydra_tail",
			V(5.698, 2.215, 1.469),
			V(-0.002, -2.074, 5.825),
			"tail",
			V(-0.002, -2.074, 5.09)
		),
	},
}

WildBodies.cinder_bat = {
	size = V(4.83, 6.00, 2.10),
	body = {
		mesh("cinder_bat_body", V(3.843, 3.667, 1.835), V(0.005, -1.167, -0.022)),
		mesh(
			"cinder_bat_head",
			V(2.695, 2.824, 1.962),
			V(0.002, 1.588, -0.069),
			"head",
			V(0, 0.741, 0.618)
		),
		mesh(
			"cinder_bat_left_wing",
			V(2.579, 1.795, 1.28),
			V(-2.159, 0.216, 0.41),
			"wingL",
			V(-0.869, -0.143, 0.41)
		),
		mesh(
			"cinder_bat_right_wing",
			V(2.578, 1.802, 1.277),
			V(2.159, 0.215, 0.409),
			"wingR",
			V(0.87, -0.145, 0.409)
		),
	},
}

WildBodies.ember_cobra = {
	size = V(7.89, 11.00, 8.49),
	body = {
		mesh("ember_cobra_body", V(7.891, 10.017, 5.831), V(0, -0.491, -0.859)),
		mesh(
			"ember_cobra_head",
			V(2.862, 4.061, 5.533),
			V(0.004, 3.47, -1.481),
			"head",
			V(0, 2.252, 0.456)
		),
		mesh("ember_cobra_tail", V(3.612, 1.717, 2.281), V(-0.001, -4.642, 3.107)),
	},
}

WildBodies.magma_crab = {
	size = V(8.43, 6.00, 5.69),
	body = {
		mesh("magma_crab_body", V(5.936, 4.455, 3.53), V(0, 0.773, -0.245)),
		mesh(
			"magma_crab_left_claw",
			V(2.255, 2.097, 1.363),
			V(-1.919, -1.945, -2.161),
			"clawL",
			V(-1.919, -1.945, -1.479)
		),
		mesh(
			"magma_crab_right_claw",
			V(2.24, 2.114, 1.356),
			V(1.904, -1.943, -2.166),
			"clawR",
			V(1.904, -1.943, -1.488)
		),
		mesh(
			"magma_crab_left_legs",
			V(3.06, 2.399, 5.213),
			V(-2.687, -1.323, 0.237),
			"skitterA",
			V(-1.157, -1.323, 0.237)
		),
		mesh(
			"magma_crab_right_legs",
			V(3.054, 2.405, 5.219),
			V(2.69, -1.324, 0.232),
			"skitterB",
			V(1.163, -1.324, 0.232)
		),
	},
}

WildBodies.smoke_vulture = {
	size = V(5.00, 6.71, 7.00),
	body = {
		mesh("smoke_vulture_body", V(3.913, 4.852, 5.501), V(0.003, -0.376, 0.749)),
		mesh(
			"smoke_vulture_head",
			V(1.441, 1.694, 2.862),
			V(0.013, 2.507, -2.069),
			"head",
			V(0, 1.999, -1.067)
		),
		mesh(
			"smoke_vulture_left_wing",
			V(2.044, 2.523, 2.738),
			V(-2.551, 0.125, -0.068),
			"wingL",
			V(-1.529, -0.38, -0.068)
		),
		mesh(
			"smoke_vulture_right_wing",
			V(2.68, 2.534, 2.741),
			V(2.233, 0.121, -0.065),
			"wingR",
			V(0.893, -0.386, -0.065)
		),
		mesh(
			"smoke_vulture_left_leg",
			V(1.106, 2.237, 1.656),
			V(-0.891, -2.23, -0.444),
			"strideA",
			V(-0.891, -1.29, -0.444)
		),
		mesh(
			"smoke_vulture_right_leg",
			V(1.104, 2.242, 1.653),
			V(0.912, -2.233, -0.443),
			"strideB",
			V(0.912, -1.291, -0.443)
		),
	},
}

WildBodies.ash_rat = {
	size = V(3.44, 5.00, 5.62),
	body = {
		mesh("ash_rat_body", V(2.666, 3.501, 2.482), V(-0.002, -0.208, 0.639)),
		mesh(
			"ash_rat_head",
			V(2.712, 2.334, 2.63),
			V(0.001, 1.333, -1.494),
			"head",
			V(0, 0.633, -0.574)
		),
		mesh(
			"ash_rat_front_left_leg",
			V(1.206, 1.964, 1.214),
			V(-1.11, -0.307, -0.283),
			"legA",
			V(-1.11, 0.518, -0.283)
		),
		mesh(
			"ash_rat_front_right_leg",
			V(1.211, 3.107, 1.213),
			V(1.113, -0.878, -0.284),
			"legB",
			V(1.113, 0.427, -0.284)
		),
		mesh(
			"ash_rat_hind_left_leg",
			V(1.098, 1.845, 1.791),
			V(-1.169, -1.577, 0.181),
			"legB",
			V(-1.169, -0.802, 0.181)
		),
		mesh(
			"ash_rat_hind_right_leg",
			V(1.09, 1.847, 1.794),
			V(1.168, -1.577, 0.18),
			"legA",
			V(1.168, -0.801, 0.18)
		),
		mesh(
			"ash_rat_tail",
			V(2.879, 0.749, 1.337),
			V(-0.001, -1.479, 2.141),
			"tail",
			V(-0.001, -1.479, 1.472)
		),
	},
}

WildBodies.magma_bull = {
	size = V(6.61, 9.00, 8.99),
	body = {
		mesh("magma_bull_body", V(3.047, 3.631, 5.333), V(0.004, -0.688, 0.994)),
		mesh(
			"magma_bull_head",
			V(6.607, 6.614, 3.254),
			V(0, 1.193, -2.866),
			"head",
			V(0, -0.791, -1.727)
		),
		mesh(
			"magma_bull_front_left_leg",
			V(1.268, 4.921, 1.354),
			V(-1.226, -2.039, -0.789),
			"legA",
			V(-1.226, 0.028, -0.789)
		),
		mesh(
			"magma_bull_front_right_leg",
			V(1.262, 4.922, 1.36),
			V(1.23, -2.039, -0.789),
			"legB",
			V(1.23, 0.028, -0.789)
		),
		mesh(
			"magma_bull_hind_left_leg",
			V(1.262, 4.922, 1.408),
			V(-1.222, -2.039, 2.939),
			"legB",
			V(-1.222, 0.028, 2.939)
		),
		mesh(
			"magma_bull_hind_right_leg",
			V(1.263, 4.917, 1.427),
			V(1.228, -2.041, 2.944),
			"legA",
			V(1.228, 0.024, 2.944)
		),
		mesh(
			"magma_bull_tail",
			V(3.054, 3.529, 0.885),
			V(-0.001, -1.034, 4.051),
			"tail",
			V(-0.001, -1.034, 3.608)
		),
	},
}

WildBodies.coal_wolf = {
	size = V(3.85, 8.00, 8.76),
	body = {
		mesh("coal_wolf_body", V(2.742, 4.432, 5.197), V(-0.007, 0.417, 0.071)),
		mesh(
			"coal_wolf_head",
			V(3.847, 4.015, 3.424),
			V(0, 1.992, -2.669),
			"head",
			V(0, 0.788, -1.471)
		),
		mesh(
			"coal_wolf_front_left_leg",
			V(0.876, 3.863, 1.518),
			V(-0.975, -2.069, -1.611),
			"legA",
			V(-0.975, -0.446, -1.611)
		),
		mesh(
			"coal_wolf_front_right_leg",
			V(0.875, 3.863, 1.53),
			V(0.98, -2.067, -1.606),
			"legB",
			V(0.98, -0.444, -1.606)
		),
		mesh(
			"coal_wolf_hind_left_leg",
			V(0.869, 4.284, 1.619),
			V(-0.976, -1.857, 1.975),
			"legB",
			V(-0.976, -0.057, 1.975)
		),
		mesh(
			"coal_wolf_hind_right_leg",
			V(0.875, 4.286, 1.627),
			V(0.973, -1.856, 1.977),
			"legA",
			V(0.973, -0.055, 1.977)
		),
		mesh(
			"coal_wolf_tail",
			V(3.063, 2.843, 2.135),
			V(0.004, -1.225, 3.314),
			"tail",
			V(0.004, -1.225, 2.246)
		),
	},
}

WildBodies.lava_toad = {
	size = V(5.74, 5.75, 7.00),
	body = {
		mesh("lava_toad_body", V(5.309, 4.818, 5.936), V(-0.008, -0.409, 0.532)),
		mesh(
			"lava_toad_head",
			V(5.142, 3.241, 3.431),
			V(-0.005, 1.254, -1.784),
			"head",
			V(0, 0.282, -0.583)
		),
		mesh(
			"lava_toad_front_left_leg",
			V(1.535, 2.773, 2.067),
			V(-1.93, -1.485, -1.666),
			"legA",
			V(-1.93, -0.32, -1.666)
		),
		mesh(
			"lava_toad_front_right_leg",
			V(1.518, 2.774, 2.07),
			V(1.924, -1.487, -1.663),
			"legB",
			V(1.924, -0.322, -1.663)
		),
		mesh(
			"lava_toad_hind_left_leg",
			V(1.491, 2.37, 1.819),
			V(-2.125, -1.688, 1.374),
			"legB",
			V(-2.125, -0.693, 1.374)
		),
		mesh(
			"lava_toad_hind_right_leg",
			V(1.636, 2.371, 1.822),
			V(2.053, -1.689, 1.371),
			"legA",
			V(2.053, -0.693, 1.371)
		),
	},
}

WildBodies.lava_mantis = {
	size = V(7.55, 11.36, 13.00),
	body = {
		mesh("lava_mantis_body", V(2.383, 7.759, 6.92), V(0.01, -0.934, 3.04)),
		mesh(
			"lava_mantis_head",
			V(5.317, 3.106, 1.767),
			V(0.005, 3.476, -0.708),
			"head",
			V(0, 2.544, -0.09)
		),
		mesh("lava_mantis_left_claw", V(1.803, 6.126, 3.69), V(0.013, 2.617, -4.655)),
		mesh(
			"lava_mantis_right_claw",
			V(3.687, 3.528, 2.779),
			V(1.932, -3.914, 2.795),
			"legB",
			V(1.932, -2.432, 2.795)
		),
		mesh(
			"lava_mantis_left_legs",
			V(3.704, 3.516, 2.787),
			V(-1.923, -3.921, 2.793),
			"legA",
			V(-1.923, -2.444, 2.793)
		),
		mesh(
			"lava_mantis_right_legs",
			V(0.947, 7.342, 3.742),
			V(0.009, -2.009, -1.141),
			"hind",
			V(0.009, 1.075, -1.141)
		),
	},
}

WildBodies.fire_phoenix = {
	size = V(8.04, 11.00, 5.78),
	body = {
		mesh("fire_phoenix_body", V(1.52, 7.943, 3.321), V(-0.005, -1.528, -1.002)),
		mesh(
			"fire_phoenix_head",
			V(1.204, 1.72, 1.823),
			V(0.002, 2.482, -1.979),
			"head",
			V(0, 1.966, -1.341)
		),
		mesh(
			"fire_phoenix_left_wing",
			V(5.233, 6.177, 2.504),
			V(-3.123, 2.405, -0.53),
			"wingL",
			V(-0.507, 1.17, -0.53)
		),
		mesh(
			"fire_phoenix_right_wing",
			V(5.267, 6.183, 2.505),
			V(3.106, 2.409, -0.523),
			"wingR",
			V(0.472, 1.172, -0.523)
		),
		mesh(
			"fire_phoenix_tail",
			V(5.391, 2.925, 3.01),
			V(0.003, -2.744, 1.385),
			"tail",
			V(0.003, -2.744, -0.12)
		),
		mesh(
			"fire_phoenix_left_leg",
			V(0.766, 1.412, 1.028),
			V(-0.462, -1.89, -0.485),
			"strideA",
			V(-0.462, -1.297, -0.485)
		),
		mesh(
			"fire_phoenix_right_leg",
			V(0.77, 1.64, 1.02),
			V(0.459, -2.001, -0.486),
			"strideB",
			V(0.459, -1.313, -0.486)
		),
	},
}

WildBodies.magma_titan = {
	size = V(12.01, 15.00, 4.74),
	body = {
		mesh("magma_titan_body", V(4.921, 5.929, 4.695), V(-0.003, 0.151, 0.023)),
		mesh(
			"magma_titan_head",
			V(3.627, 4.51, 4.059),
			V(0.001, 5.245, 0.115),
			"head",
			V(0, 3.892, 1.536)
		),
		mesh(
			"magma_titan_left_arm",
			V(4.09, 7.986, 3.252),
			V(-3.962, -0.028, 0.277),
			"strideB",
			V(-2.94, 2.368, 0.277)
		),
		mesh(
			"magma_titan_right_arm",
			V(4.09, 7.989, 3.266),
			V(3.962, -0.029, 0.275),
			"strideA",
			V(2.94, 2.368, 0.275)
		),
		mesh(
			"magma_titan_left_leg",
			V(2.379, 5.739, 3.721),
			V(-2.003, -4.625, -0.51),
			"strideA",
			V(-2.003, -2.215, -0.51)
		),
		mesh(
			"magma_titan_right_leg",
			V(2.375, 5.742, 3.695),
			V(2.002, -4.629, -0.504),
			"strideB",
			V(2.002, -2.217, -0.504)
		),
	},
}

WildBodies.slag_golem = {
	size = V(10.39, 11.00, 4.27),
	body = {
		mesh("slag_golem_body", V(4.784, 6.112, 4.273), V(-0.017, 0.997, 0)),
		mesh(
			"slag_golem_head",
			V(1.929, 1.966, 2.519),
			V(-0.015, 4.342, -0.04),
			"head",
			V(0, 3.752, 0.842)
		),
		mesh(
			"slag_golem_left_arm",
			V(3.264, 8.812, 2.436),
			V(-3.564, 1.094, 0.143),
			"strideB",
			V(-2.748, 3.738, 0.143)
		),
		mesh(
			"slag_golem_right_arm",
			V(3.267, 8.804, 2.426),
			V(3.563, 1.09, 0.143),
			"strideA",
			V(2.746, 3.731, 0.143)
		),
		mesh(
			"slag_golem_left_leg",
			V(1.731, 4.499, 2.638),
			V(-1.484, -3.25, -0.062),
			"strideA",
			V(-1.484, -1.36, -0.062)
		),
		mesh(
			"slag_golem_right_leg",
			V(1.736, 4.503, 2.639),
			V(1.461, -3.249, -0.061),
			"strideB",
			V(1.461, -1.357, -0.061)
		),
	},
}

WildBodies.hell_horse = {
	size = V(4.21, 13.00, 12.81),
	body = {
		mesh("hell_horse_body", V(4.095, 3.949, 7.738), V(0.001, -0.502, 0.441)),
		mesh(
			"hell_horse_head",
			V(3.284, 5.731, 6.534),
			V(-0.002, 3.635, -3.138),
			"head",
			V(0, 1.915, -0.851)
		),
		mesh(
			"hell_horse_front_left_leg",
			V(1.57, 4.997, 1.462),
			V(-1.32, -4.001, -2.464),
			"legA",
			V(-1.32, -1.903, -2.464)
		),
		mesh(
			"hell_horse_front_right_leg",
			V(1.569, 4.998, 1.459),
			V(1.32, -4.001, -2.471),
			"legB",
			V(1.32, -1.902, -2.471)
		),
		mesh(
			"hell_horse_hind_left_leg",
			V(1.569, 4.995, 1.504),
			V(-1.313, -4, 3.067),
			"legB",
			V(-1.313, -1.902, 3.067)
		),
		mesh(
			"hell_horse_hind_right_leg",
			V(1.572, 4.997, 1.501),
			V(1.318, -4.001, 3.066),
			"legA",
			V(1.318, -1.903, 3.066)
		),
		mesh(
			"hell_horse_tail",
			V(1.631, 3.987, 2.511),
			V(-0.001, -1.533, 5.149),
			"tail",
			V(-0.001, -1.533, 3.894)
		),
	},
}

WildBodies.ember_leviathan = {
	size = V(11.00, 11.38, 10.23),
	body = {
		mesh("ember_leviathan_body", V(6.054, 9.905, 5.279), V(-0.011, -0.738, -1.887)),
		mesh(
			"ember_leviathan_head",
			V(4.037, 3.677, 4.694),
			V(-0.004, 3.852, -2.766),
			"head",
			V(0, 2.749, -1.123)
		),
		mesh("ember_leviathan_tail", V(7.256, 2.401, 7.418), V(-0.016, -4.49, 1.404)),
		mesh(
			"ember_leviathan_left_fin",
			V(4.772, 3.793, 1.245),
			V(-3.114, 1.184, -0.715),
			"wingL",
			V(-0.728, 0.425, -0.715)
		),
		mesh(
			"ember_leviathan_right_fin",
			V(4.774, 3.794, 1.271),
			V(3.113, 1.184, -0.707),
			"wingR",
			V(0.726, 0.425, -0.707)
		),
	},
}

WildBodies.plasma_jelly = {
	size = V(6.07, 9.00, 6.08),
	body = {
		mesh(
			"plasma_jelly_head",
			V(6.071, 3.665, 6.08),
			V(0, 2.668, 0),
			"head",
			V(0, 1.568, 2.128)
		),
		mesh(
			"plasma_jelly_tentacles",
			V(5.829, 5.948, 5.783),
			V(-0.009, -1.526, 0.019),
			"hind",
			V(-0.009, 0.972, 0.019)
		),
	},
}

WildBodies.volt_beetle = {
	size = V(4.09, 4.00, 4.10),
	body = {
		mesh("volt_beetle_body", V(2.334, 1.678, 3.04), V(0.002, -0.527, 0.402)),
		mesh(
			"volt_beetle_head",
			V(3.3, 3.21, 2.1),
			V(0.003, 0.395, -0.175),
			"head",
			V(0, -0.568, 0.56)
		),
		mesh(
			"volt_beetle_left_legs",
			V(1.729, 1.082, 4.104),
			V(-1.182, -1.458, 0),
			"skitterA",
			V(-0.318, -1.458, 0)
		),
		mesh(
			"volt_beetle_right_legs",
			V(1.721, 1.083, 4.095),
			V(1.187, -1.459, 0.001),
			"skitterB",
			V(0.326, -1.459, 0.001)
		),
	},
}

WildBodies.storm_raven = {
	size = V(5.95, 7.00, 6.59),
	body = {
		mesh("storm_raven_body", V(1.975, 1.949, 2.373), V(0.001, -0.842, -0.49)),
		mesh(
			"storm_raven_head",
			V(1.458, 1.445, 2.614),
			V(-0.001, 0.503, -1.987),
			"head",
			V(0, 0.07, -1.072)
		),
		mesh(
			"storm_raven_left_wing",
			V(3.98, 4.202, 1.18),
			V(-2.26, 1.399, -0.308),
			"wingL",
			V(-0.27, 0.559, -0.308)
		),
		mesh(
			"storm_raven_right_wing",
			V(3.98, 4.198, 1.172),
			V(2.26, 1.396, -0.305),
			"wingR",
			V(0.27, 0.557, -0.305)
		),
		mesh(
			"storm_raven_tail",
			V(2.069, 2.246, 2.911),
			V(-0.001, -2.054, 1.838),
			"tail",
			V(-0.001, -2.054, 0.383)
		),
		mesh(
			"storm_raven_left_leg",
			V(0.741, 2.246, 2.027),
			V(-0.771, -2.375, -0.239),
			"strideA",
			V(-0.771, -1.431, -0.239)
		),
		mesh(
			"storm_raven_right_leg",
			V(0.732, 2.245, 2.032),
			V(0.771, -2.378, -0.237),
			"strideB",
			V(0.771, -1.435, -0.237)
		),
	},
}

WildBodies.chrome_fox = {
	size = V(2.96, 7.00, 8.10),
	body = {
		mesh("chrome_fox_body", V(1.288, 2.041, 4.41), V(0, 0.028, -1.01)),
		mesh(
			"chrome_fox_head",
			V(2.946, 2.556, 2.002),
			V(-0.003, 2.222, -3.051),
			"head",
			V(0, 1.455, -2.35)
		),
		mesh(
			"chrome_fox_front_left_leg",
			V(0.963, 3.753, 1.943),
			V(-0.995, -1.622, -2.122),
			"legA",
			V(-0.995, -0.045, -2.122)
		),
		mesh(
			"chrome_fox_front_right_leg",
			V(0.971, 3.756, 1.944),
			V(0.993, -1.621, -2.122),
			"legB",
			V(0.993, -0.043, -2.122)
		),
		mesh(
			"chrome_fox_hind_left_leg",
			V(0.962, 3.761, 1.459),
			V(-0.998, -1.62, 0.403),
			"legB",
			V(-0.998, -0.04, 0.403)
		),
		mesh(
			"chrome_fox_hind_right_leg",
			V(0.963, 3.759, 1.476),
			V(0.996, -1.62, 0.4),
			"legA",
			V(0.996, -0.041, 0.4)
		),
		mesh(
			"chrome_fox_tail",
			V(2.275, 3.746, 2.804),
			V(0.004, 1.237, 2.65),
			"tail",
			V(0.004, 1.237, 1.248)
		),
	},
}

WildBodies.spark_gecko = {
	size = V(3.03, 4.00, 5.61),
	body = {
		mesh("spark_gecko_body", V(1.25, 2.505, 3.853), V(0, -0.606, 0.268)),
		mesh(
			"spark_gecko_head",
			V(2.109, 1.865, 1.92),
			V(-0.003, 1.067, -1.846),
			"head",
			V(0, 0.508, -1.174)
		),
		mesh(
			"spark_gecko_front_left_leg",
			V(1.058, 2.278, 1.517),
			V(-0.968, -0.82, -1.401),
			"legA",
			V(-0.968, 0.137, -1.401)
		),
		mesh(
			"spark_gecko_front_right_leg",
			V(1.047, 2.278, 1.517),
			V(0.968, -0.821, -1.4),
			"legB",
			V(0.968, 0.136, -1.4)
		),
		mesh(
			"spark_gecko_hind_left_leg",
			V(0.861, 1.291, 0.873),
			V(-1.082, -1.312, 0.18),
			"legB",
			V(-1.082, -0.769, 0.18)
		),
		mesh(
			"spark_gecko_hind_right_leg",
			V(0.863, 1.292, 0.869),
			V(1.081, -1.31, 0.18),
			"legA",
			V(1.081, -0.768, 0.18)
		),
		mesh(
			"spark_gecko_tail",
			V(2.798, 1.471, 1.351),
			V(-0.002, -1.264, 2.13),
			"tail",
			V(-0.002, -1.264, 1.455)
		),
	},
}

WildBodies.tesla_spider = {
	size = V(11.50, 9.00, 10.69),
	body = {
		mesh("tesla_spider_body", V(2.605, 4.367, 7.263), V(-0.016, -0.166, 0.517)),
		mesh("tesla_spider_head", V(2.566, 6.006, 6.793), V(-0.022, 1.497, -0.187)),
		mesh(
			"tesla_spider_left_legs",
			V(4.903, 4.294, 10.672),
			V(3.296, -2.353, 0.008),
			"skitterB",
			V(0.845, -2.353, 0.008)
		),
		mesh(
			"tesla_spider_right_legs",
			V(4.87, 4.295, 10.67),
			V(-3.313, -2.344, -0.009),
			"skitterA",
			V(-0.878, -2.344, -0.009)
		),
	},
}

WildBodies.neon_viper = {
	size = V(8.50, 10.13, 10.00),
	body = {
		mesh("neon_viper_body", V(8.502, 10.127, 9.552), V(0, 0, 0.193)),
		mesh(
			"neon_viper_head",
			V(2.766, 2.703, 4.92),
			V(0.061, 3.689, -2.54),
			"head",
			V(0, 2.878, -0.818)
		),
		mesh("neon_viper_tail", V(6.881, 1.59, 2.628), V(0.038, -3.105, 3.686)),
	},
}

WildBodies.storm_mammoth = {
	size = V(7.15, 13.00, 14.91),
	body = {
		mesh("storm_mammoth_body", V(7.152, 7.543, 11.835), V(0, 1.302, 1.396)),
		mesh(
			"storm_mammoth_head",
			V(5.278, 8.297, 7.184),
			V(0.018, 2.352, -3.861),
			"head",
			V(0, -0.137, -1.347)
		),
		mesh(
			"storm_mammoth_front_left_leg",
			V(2.73, 5.918, 3.057),
			V(-1.977, -3.539, -0.545),
			"legA",
			V(-1.977, -1.053, -0.545)
		),
		mesh(
			"storm_mammoth_front_right_leg",
			V(2.732, 5.933, 3.052),
			V(2.005, -3.534, -0.552),
			"legB",
			V(2.005, -1.042, -0.552)
		),
		mesh(
			"storm_mammoth_hind_left_leg",
			V(2.808, 6.149, 3.636),
			V(-1.931, -3.423, 5.635),
			"legB",
			V(-1.931, -0.84, 5.635)
		),
		mesh(
			"storm_mammoth_hind_right_leg",
			V(2.789, 6.145, 3.629),
			V(1.944, -3.422, 5.637),
			"legA",
			V(1.944, -0.841, 5.637)
		),
		mesh(
			"storm_mammoth_tail",
			V(1.717, 8.828, 2.953),
			V(0.006, -0.332, -4.577),
			"head",
			V(0, -0.137, -1.347)
		),
	},
}

WildBodies.volt_griffin = {
	size = V(8.29, 12.00, 9.40),
	body = {
		mesh("volt_griffin_body", V(5.142, 5.458, 7.578), V(-0.009, -3.263, 0.912)),
		mesh(
			"volt_griffin_head",
			V(2.702, 3.368, 4.692),
			V(-0.004, 0.039, -2.355),
			"head",
			V(0, -0.972, -0.713)
		),
		mesh(
			"volt_griffin_left_wing",
			V(5.42, 7.383, 3.534),
			V(-3.213, 2.309, 1.483),
			"wingL",
			V(-0.503, 0.832, 1.483)
		),
		mesh(
			"volt_griffin_right_wing",
			V(5.453, 7.351, 3.534),
			V(3.196, 2.298, 1.477),
			"wingR",
			V(0.47, 0.827, 1.477)
		),
		mesh("volt_griffin_front_left_leg", V(2.216, 1.685, 1.768), V(2.479, -3.259, 3.238)),
		mesh("volt_griffin_front_right_leg", V(0.859, 1.729, 1.91), V(-1.189, -3.279, 3.305)),
		mesh("volt_griffin_hind_legs", V(9.524, 1.828, 2.614), V(-0.011, -3.533, 3.379)),
		mesh("volt_griffin_tail", V(1.706, 2.903, 3.454), V(-0.014, -4.548, -2.681)),
	},
}

WildBodies.cyber_rhino = {
	size = V(6.03, 9.00, 9.88),
	body = {
		mesh("cyber_rhino_body", V(3.922, 5.426, 7.237), V(-0.007, 0.551, 0.688)),
		mesh(
			"cyber_rhino_head",
			V(3.661, 4.035, 4.406),
			V(-0.003, 1.677, -1.698),
			"head",
			V(0, 0.467, -0.156)
		),
		mesh(
			"cyber_rhino_front_left_leg",
			V(2.115, 6.354, 2.343),
			V(-1.954, -1.32, -0.259),
			"legA",
			V(-1.954, 1.349, -0.259)
		),
		mesh(
			"cyber_rhino_front_right_leg",
			V(2.096, 6.358, 2.35),
			V(1.96, -1.321, -0.256),
			"legB",
			V(1.96, 1.35, -0.256)
		),
		mesh(
			"cyber_rhino_hind_left_leg",
			V(2.111, 6.774, 2.146),
			V(-1.962, -1.11, 3.863),
			"legB",
			V(-1.962, 1.735, 3.863)
		),
		mesh(
			"cyber_rhino_hind_right_leg",
			V(2.116, 6.778, 2.15),
			V(1.959, -1.11, 3.866),
			"legA",
			V(1.959, 1.737, 3.866)
		),
		mesh(
			"cyber_rhino_tail",
			V(1.514, 4.335, 2.767),
			V(0.002, 2.332, -3.558),
			"head",
			V(0, 0.467, -0.156)
		),
	},
}

WildBodies.sun_devourer = {
	size = V(10.31, 16.00, 5.13),
	body = {
		mesh("sun_devourer_body", V(4.402, 5.954, 5.135), V(0.007, 0.358, 0)),
		mesh(
			"sun_devourer_head",
			V(7.122, 5.07, 2.259),
			V(0.001, 5.465, -0.099),
			"head",
			V(0, 3.944, 0.692)
		),
		mesh(
			"sun_devourer_left_arm",
			V(3.388, 6.911, 2.656),
			V(-3.461, 0.36, -0.152),
			"strideB",
			V(-2.614, 2.433, -0.152)
		),
		mesh(
			"sun_devourer_right_arm",
			V(3.406, 6.907, 2.647),
			V(3.452, 0.366, -0.151),
			"strideA",
			V(2.6, 2.438, -0.151)
		),
		mesh(
			"sun_devourer_left_leg",
			V(2.959, 6.755, 3.358),
			V(-2.028, -4.622, -0.413),
			"strideA",
			V(-2.028, -1.785, -0.413)
		),
		mesh(
			"sun_devourer_right_leg",
			V(2.953, 6.756, 3.369),
			V(2.038, -4.622, -0.412),
			"strideB",
			V(2.038, -1.784, -0.412)
		),
	},
}

WildBodies.thunder_panther = {
	size = V(4.86, 8.00, 10.94),
	body = {
		mesh("thunder_panther_body", V(4.746, 4.521, 6.648), V(0.016, 1.147, 0.343)),
		mesh(
			"thunder_panther_head",
			V(2.712, 2.906, 2.557),
			V(0.008, 0.901, -4.192),
			"head",
			V(0, 0.029, -3.297)
		),
		mesh(
			"thunder_panther_front_left_leg",
			V(1.371, 5.87, 2.73),
			V(-1.468, -1.065, -1.752),
			"legA",
			V(-1.468, 1.4, -1.752)
		),
		mesh(
			"thunder_panther_front_right_leg",
			V(1.372, 5.865, 2.735),
			V(1.486, -1.062, -1.749),
			"legB",
			V(1.486, 1.401, -1.749)
		),
		mesh(
			"thunder_panther_hind_left_leg",
			V(1.869, 5.669, 4.194),
			V(-1.497, -1.133, 3.373),
			"legB",
			V(-1.497, 1.248, 3.373)
		),
		mesh(
			"thunder_panther_hind_right_leg",
			V(1.864, 5.676, 4.177),
			V(1.499, -1.14, 3.376),
			"legA",
			V(1.499, 1.244, 3.376)
		),
		mesh("thunder_panther_tail", V(0.706, 1.995, 2.024), V(0.014, 3.003, -0.032)),
	},
}

WildBodies.thunder_reaper = {
	size = V(14.00, 13.09, 6.30),
	body = {
		mesh("thunder_reaper_body", V(9.109, 11.788, 5.478), V(0.01, -0.652, 0.412)),
		mesh(
			"thunder_reaper_head",
			V(3.291, 3.954, 4.512),
			V(0.013, 4.166, -0.896),
			"head",
			V(0, 2.98, 0.684)
		),
		mesh(
			"thunder_reaper_left_arm",
			V(5.282, 10.029, 2.391),
			V(-4.359, 1.527, -0.224),
			"strideB",
			V(-3.038, 4.536, -0.224)
		),
		mesh(
			"thunder_reaper_right_arm",
			V(5.262, 10.032, 2.402),
			V(4.369, 1.53, -0.22),
			"strideA",
			V(3.053, 4.54, -0.22)
		),
	},
}

WildBodies.volt_wyvern = {
	size = V(9.79, 12.00, 13.96),
	body = {
		mesh("volt_wyvern_body", V(2.985, 8.71, 6.448), V(0.007, 0.244, -1.084)),
		mesh(
			"volt_wyvern_head",
			V(4.961, 3.868, 4.517),
			V(0.002, 4.066, -4.723),
			"head",
			V(0, 2.906, -3.142)
		),
		mesh(
			"volt_wyvern_left_wing",
			V(6.74, 5.151, 3.221),
			V(-3.625, 2.988, -0.251),
			"wingL",
			V(-0.255, 1.958, -0.251)
		),
		mesh(
			"volt_wyvern_right_wing",
			V(6.711, 5.144, 3.222),
			V(3.639, 2.989, -0.25),
			"wingR",
			V(0.284, 1.96, -0.25)
		),
		mesh("volt_wyvern_legs", V(7.011, 6.71, 4.242), V(0.008, -2.645, -1.25)),
		mesh(
			"volt_wyvern_tail",
			V(3.372, 2.49, 6.295),
			V(-0.001, -3.033, 3.834),
			"tail",
			V(-0.001, -3.033, 0.687)
		),
	},
}

WildBodies.galaxy_serpent = {
	size = V(11.58, 14.00, 13.91),
	body = {
		mesh("galaxy_serpent_body", V(11.577, 11.389, 12.576), V(0, -1.306, 0.145)),
		mesh(
			"galaxy_serpent_head",
			V(7.009, 5.62, 7.251),
			V(0.015, 4.19, -3.329),
			"head",
			V(0, 2.504, -0.791)
		),
		mesh(
			"galaxy_serpent_left_fin",
			V(2.201, 0.983, 2.714),
			V(-2.833, 3.232, -1.267),
			"wingL",
			V(-1.733, 3.036, -1.267)
		),
		mesh(
			"galaxy_serpent_right_fin",
			V(2.228, 0.979, 2.71),
			V(2.861, 3.23, -1.265),
			"wingR",
			V(1.747, 3.034, -1.265)
		),
		mesh("galaxy_serpent_tail", V(3.004, 3.612, 4.299), V(2.026, -3.203, 4.805)),
	},
}

WildBodies.omega_guard = {
	size = V(12.89, 17.00, 6.28),
	body = {
		mesh("omega_guard_body", V(8.142, 11.428, 5.999), V(-0.018, 2.786, 0.141)),
		mesh(
			"omega_guard_head",
			V(2.981, 2.698, 3.608),
			V(-0.002, 6.336, -1.025),
			"head",
			V(0, 5.526, 0.238)
		),
		mesh(
			"omega_guard_left_arm",
			V(4.103, 9.837, 4.908),
			V(-4.395, 1.004, 0.079),
			"strideB",
			V(-3.369, 3.955, 0.079)
		),
		mesh(
			"omega_guard_right_arm",
			V(4.124, 9.837, 4.883),
			V(4.385, 0.996, 0.088),
			"strideA",
			V(3.354, 3.947, 0.088)
		),
		mesh(
			"omega_guard_left_leg",
			V(3.63, 8.295, 4.852),
			V(-2.711, -4.352, -0.714),
			"strideA",
			V(-2.711, -0.868, -0.714)
		),
		mesh(
			"omega_guard_right_leg",
			V(3.67, 8.287, 4.835),
			V(2.694, -4.356, -0.719),
			"strideB",
			V(2.694, -0.876, -0.719)
		),
	},
}

WildBodies.mecha_gorilla = {
	size = V(12.22, 13.00, 8.25),
	body = {
		mesh("mecha_gorilla_body", V(6.078, 9.661, 5.925), V(0.014, 0.98, 1.16)),
		mesh(
			"mecha_gorilla_head",
			V(2.518, 4.807, 3.918),
			V(0.013, 4.096, -2.164),
			"head",
			V(0, 2.654, -0.792)
		),
		mesh(
			"mecha_gorilla_left_arm",
			V(4.312, 8.556, 3.979),
			V(-3.952, -0.717, 0.179),
			"strideB",
			V(-2.874, 1.85, 0.179)
		),
		mesh(
			"mecha_gorilla_right_arm",
			V(4.321, 8.56, 3.977),
			V(3.947, -0.714, 0.18),
			"strideA",
			V(2.867, 1.854, 0.18)
		),
		mesh(
			"mecha_gorilla_left_leg",
			V(2.249, 4.792, 3.711),
			V(-2.513, -4.103, 0.537),
			"strideA",
			V(-2.513, -2.09, 0.537)
		),
		mesh(
			"mecha_gorilla_right_leg",
			V(2.261, 4.793, 3.716),
			V(2.516, -4.104, 0.541),
			"strideB",
			V(2.516, -2.09, 0.541)
		),
	},
}

return WildBodies
