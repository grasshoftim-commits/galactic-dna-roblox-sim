--!strict
-- The creatures of the ice age planet, sculpted out of bricks by the workshop. There are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local IceBodies: { [string]: Sculpted } = {}

IceBodies.snow_hare = {
	size = V(5, 10.71, 6.8),
	body = {
		mesh("snow_hare_body", V(3.4, 4.93, 5), V(0, -2.38, 0.5)),
		mesh(
			"snow_hare_head",
			V(3.42, 2.907, 3.018),
			V(0, -0.498, -1.91),
			"head",
			V(0, -1.67, -0.9)
		),
		mesh(
			"snow_hare_ears",
			V(4.655, 5.333, 2.631),
			V(0, 2.744, -0.52),
			"head",
			V(0, -1.67, -0.9)
		),
		mesh(
			"snow_hare_front_left_leg",
			V(1.425, 3.288, 2.647),
			V(-1, -3.704, -1.93),
			"strideA",
			V(-1, -2.87, -1.7)
		),
		mesh(
			"snow_hare_front_right_leg",
			V(1.434, 3.308, 2.662),
			V(1, -3.692, -1.94),
			"strideB",
			V(1, -2.87, -1.7)
		),
		mesh(
			"snow_hare_hind_left_leg",
			V(1.854, 3.327, 4.738),
			V(-1.6, -3.68, -0.15),
			"strideB",
			V(-1.6, -3.27, 0.5)
		),
		mesh(
			"snow_hare_hind_right_leg",
			V(1.865, 3.346, 4.766),
			V(1.6, -3.668, -0.16),
			"strideA",
			V(1.6, -3.27, 0.5)
		),
		mesh(
			"snow_hare_tail",
			V(1.876, 1.949, 1.876),
			V(0, -3.146, 2.43),
			"tail",
			V(0, -3.47, 1.9)
		),
	},
}

IceBodies.ice_penguin = {
	size = V(9, 10.2, 6),
	body = {
		mesh("ice_penguin_body", V(4.2, 5.95, 3.8), V(0, -1.785, 0.1)),
		mesh(
			"ice_penguin_head",
			V(3.42, 3.591, 4.628),
			V(0, 2.137, -0.71),
			"head",
			V(0, 0.585, 0.1)
		),
		mesh(
			"ice_penguin_crest",
			V(5.87, 2.581, 2.631),
			V(0, 3.849, -0.12),
			"head",
			V(0, 0.585, 0.1)
		),
		mesh(
			"ice_penguin_left_flipper",
			V(2.24, 4.327, 1.832),
			V(-3.2, -1.409, 0.07),
			"wingL",
			V(-1.8, -0.015, 0.1)
		),
		mesh(
			"ice_penguin_right_flipper",
			V(2.253, 4.352, 1.843),
			V(3.4, -1.397, 0.06),
			"wingR",
			V(1.8, -0.015, 0.1)
		),
		mesh(
			"ice_penguin_left_leg",
			V(1.442, 1.926, 3.502),
			V(-1, -4.105, -1.15),
			"strideA",
			V(-1, -4.015, 0.1)
		),
		mesh(
			"ice_penguin_right_leg",
			V(1.45, 1.937, 3.522),
			V(1, -4.093, -1.16),
			"strideB",
			V(1, -4.015, 0.1)
		),
		mesh(
			"ice_penguin_tail",
			V(1.459, 1.949, 2.292),
			V(0, -3.741, 1.83),
			"tail",
			V(0, -4.015, 1.7)
		),
	},
}

IceBodies.polar_fox = {
	size = V(4.6, 11.73, 13.8),
	body = {
		mesh("polar_fox_body", V(2.6, 4.25, 6.6), V(0, -2.89, -0.8)),
		mesh(
			"polar_fox_head",
			V(4.628, 2.907, 4.225),
			V(0, -0.498, -4.81),
			"head",
			V(0, -1.58, -2.8)
		),
		mesh(
			"polar_fox_ears",
			V(4.25, 2.581, 0.607),
			V(0, 1.554, -3.42),
			"head",
			V(0, -1.58, -2.8)
		),
		mesh(
			"polar_fox_front_left_leg",
			V(1.018, 3.98, 1.832),
			V(-0.8, -3.874, -2.83),
			"strideA",
			V(-0.8, -3.06, -2.6)
		),
		mesh(
			"polar_fox_front_right_leg",
			V(1.024, 4.004, 1.843),
			V(0.8, -3.862, -2.84),
			"strideB",
			V(0.8, -3.06, -2.6)
		),
		mesh(
			"polar_fox_hind_left_leg",
			V(1.854, 4.378, 2.266),
			V(-0.8, -3.68, 1.15),
			"strideB",
			V(-0.88, -2.96, 1.2)
		),
		mesh(
			"polar_fox_hind_right_leg",
			V(1.865, 4.403, 2.279),
			V(1, -3.668, 1.14),
			"strideA",
			V(0.88, -2.96, 1.2)
		),
		mesh("polar_fox_tail", V(3.126, 9.034, 5.627), V(0, 1.614, 4.13), "tail", V(0, -1.98, 2)),
	},
}

IceBodies.ice_seal = {
	size = V(9.4, 7.99, 13),
	body = {
		mesh("ice_seal_body", V(4.2, 6.29, 9), V(0, -0.51, -0.4)),
		mesh("ice_seal_head", V(3.42, 3.249, 4.225), V(0, 2.392, -4.41), "head", V(0, 0.83, -3.6)),
		mesh("ice_seal_tusks", V(5.87, 3.613, 1.012), V(0, 0.534, -5.62), "head", V(0, 0.83, -3.6)),
		mesh(
			"ice_seal_left_flipper",
			V(3.868, 1.558, 3.054),
			V(-2.6, -3.194, -2.83),
			"skitterA",
			V(-1.6, -1.97, -2.4)
		),
		mesh(
			"ice_seal_right_flipper",
			V(3.891, 1.567, 3.072),
			V(2.8, -3.182, -2.84),
			"skitterB",
			V(1.6, -1.97, -2.4)
		),
		mesh("ice_seal_tail", V(5.562, 0.525, 3.502), V(0, -2.49, 4.75), "tail", V(0, -2.57, 3.4)),
	},
}

IceBodies.snow_owl = {
	size = V(16.2, 10.54, 7),
	body = {
		mesh("snow_owl_body", V(3.4, 4.93, 3.4), V(0, -1.785, -0.4)),
		mesh(
			"snow_owl_head",
			V(4.225, 3.591, 4.225),
			V(0, 1.797, -1.41),
			"head",
			V(0, 0.245, -0.8)
		),
		mesh(
			"snow_owl_tufts",
			V(6.274, 3.269, 1.822),
			V(0, 3.679, -1.42),
			"head",
			V(0, 0.245, -0.8)
		),
		mesh(
			"snow_owl_left_wing",
			V(7.533, 7.442, 1.018),
			V(-4.4, 0.461, -0.03),
			"wingL",
			V(-1.6, -0.355, -0.2)
		),
		mesh(
			"snow_owl_right_wing",
			V(7.578, 7.485, 1.024),
			V(4.4, 0.473, -0.04),
			"wingR",
			V(1.6, -0.355, -0.2)
		),
		mesh(
			"snow_owl_left_leg",
			V(1.854, 2.627, 2.678),
			V(-0.8, -3.935, -1.05),
			"strideA",
			V(-0.9, -3.555, -0.4)
		),
		mesh(
			"snow_owl_right_leg",
			V(1.865, 2.642, 2.694),
			V(1, -3.923, -1.06),
			"strideB",
			V(0.9, -3.555, -0.4)
		),
		mesh("snow_owl_tail", V(3.543, 1.949, 3.126), V(0, -3.911, 1.93), "tail", V(0, -3.355, 1)),
	},
}

IceBodies.frost_wolf = {
	size = V(6.6, 9.01, 15.6),
	body = {
		mesh("frost_wolf_body", V(3.4, 3.91, 6.6), V(0, -0.34, -0.5)),
		mesh("frost_wolf_mane", V(6.64, 5.986, 5.03), V(0, 0.522, -0.71)),
		mesh("frost_wolf_head", V(5.06, 3.269, 5.06), V(0, 1.384, -5.32), "head", V(0, 0.38, -3.3)),
		mesh(
			"frost_wolf_ears",
			V(3.461, 2.25, 1.832),
			V(0, 3.436, -4.53),
			"head",
			V(0, 0.38, -3.3)
		),
		mesh(
			"frost_wolf_front_left_leg",
			V(1.843, 4.7, 2.662),
			V(-1, -2.162, -2.94),
			"strideA",
			V(-1.1, -1.2, -2.7)
		),
		mesh(
			"frost_wolf_front_right_leg",
			V(1.854, 4.728, 2.678),
			V(1.2, -2.15, -2.95),
			"strideB",
			V(1.1, -1.2, -2.7)
		),
		mesh(
			"frost_wolf_hind_left_leg",
			V(1.865, 5.46, 2.694),
			V(-1, -1.798, 1.44),
			"strideB",
			V(-1.04, -0.9, 1.5)
		),
		mesh(
			"frost_wolf_hind_right_leg",
			V(1.876, 5.491, 2.709),
			V(1, -1.786, 1.43),
			"strideA",
			V(1.04, -0.9, 1.5)
		),
		mesh(
			"frost_wolf_tail",
			V(2.306, 4.454, 6.498),
			V(0, 1.286, 4.62),
			"tail",
			V(0, -0.22, 2.1)
		),
	},
}

IceBodies.saber_tiger = {
	size = V(5, 8.33, 12.8),
	body = {
		mesh("saber_tiger_body", V(3.8, 5.95, 7), V(0, 1.19, 0.3)),
		mesh(
			"saber_tiger_head",
			V(5.03, 4.276, 3.823),
			V(0, 1.202, -4.31),
			"head",
			V(0, 0.554, -2.676)
		),
		mesh(
			"saber_tiger_ears",
			V(4.25, 1.548, 1.012),
			V(0, 3.254, -3.32),
			"head",
			V(0, 0.554, -2.676)
		),
		mesh(
			"saber_tiger_fangs",
			V(2.647, 4.327, 1.425),
			V(0, -1.154, -5.73),
			"head",
			V(0, 0.554, -2.676)
		),
		mesh(
			"saber_tiger_front_left_leg",
			V(2.253, 5.396, 3.072),
			V(-1.4, -1.482, -2.14),
			"strideA",
			V(-1.395, -0.711, -1.746)
		),
		mesh(
			"saber_tiger_front_right_leg",
			V(2.266, 5.428, 3.09),
			V(1.4, -1.47, -2.15),
			"strideB",
			V(1.395, -0.711, -1.746)
		),
		mesh(
			"saber_tiger_hind_left_leg",
			V(2.279, 5.107, 3.108),
			V(-1.2, -1.628, 2.04),
			"strideB",
			V(-1.228, -0.915, 2.346)
		),
		mesh(
			"saber_tiger_hind_right_leg",
			V(2.292, 5.137, 3.126),
			V(1.2, -1.616, 2.03),
			"strideA",
			V(1.228, -0.915, 2.346)
		),
		mesh(
			"saber_tiger_tail",
			V(1.048, 2.672, 3.563),
			V(0, 0.606, 4.62),
			"tail",
			V(0, -0.19, 3.648)
		),
	},
}

IceBodies.polar_bear = {
	size = V(10.2, 10.2, 7.6),
	body = {
		mesh("polar_bear_body", V(10.2, 8.33, 4.6), V(0, 0.425, 0.7)),
		mesh(
			"polar_bear_head",
			V(3.018, 3.249, 3.823),
			V(0, 2.817, -1.11),
			"head",
			V(0, 1.875, -0.172)
		),
		mesh(
			"polar_bear_ears",
			V(3.846, 1.548, 1.012),
			V(0, 4.359, -0.32),
			"head",
			V(0, 1.875, -0.172)
		),
		mesh(
			"polar_bear_left_arm",
			V(3.054, 5.711, 5.497),
			V(-3.2, -0.729, -1.13),
			"strideB",
			V(-2.688, 1.203, 0.5)
		),
		mesh(
			"polar_bear_right_arm",
			V(3.072, 5.745, 5.53),
			V(3.4, -0.717, -1.14),
			"strideA",
			V(2.688, 1.203, 0.5)
		),
		mesh(
			"polar_bear_left_leg",
			V(2.678, 4.027, 4.326),
			V(-1.4, -3.085, -0.15),
			"strideA",
			V(-1.344, -2.493, 0.668)
		),
		mesh(
			"polar_bear_right_leg",
			V(2.694, 4.051, 4.351),
			V(1.6, -3.073, -0.16),
			"strideB",
			V(1.344, -2.493, 0.668)
		),
		mesh(
			"polar_bear_tail",
			V(1.042, 1.24, 1.459),
			V(0, -2.381, 3.03),
			"tail",
			V(0, -2.493, 2.684)
		),
	},
}

IceBodies.woolly_rhino = {
	size = V(5, 9.35, 13),
	body = {
		mesh("woolly_rhino_body", V(4.6, 6.63, 7), V(0, -0.34, 1.8)),
		mesh(
			"woolly_rhino_head",
			V(3.018, 4.276, 5.432),
			V(0, -0.668, -2.41),
			"head",
			V(0, -0.29, -1.28)
		),
		mesh(
			"woolly_rhino_horns",
			V(4.655, 6.71, 5.06),
			V(0, 1.384, -4.02),
			"head",
			V(0, -0.29, -1.28)
		),
		mesh(
			"woolly_rhino_front_left_leg",
			V(2.24, 4.327, 3.461),
			V(-1.2, -2.514, -0.43),
			"strideA",
			V(-1.26, -2.216, -0.02)
		),
		mesh(
			"woolly_rhino_front_right_leg",
			V(2.253, 4.352, 3.482),
			V(1.4, -2.502, -0.44),
			"strideB",
			V(1.26, -2.216, -0.02)
		),
		mesh(
			"woolly_rhino_hind_left_leg",
			V(2.266, 4.378, 3.502),
			V(-1.2, -2.49, 3.35),
			"strideB",
			V(-1.26, -2.234, 3.76)
		),
		mesh(
			"woolly_rhino_hind_right_leg",
			V(2.279, 4.403, 3.522),
			V(1.4, -2.478, 3.34),
			"strideA",
			V(1.26, -2.234, 3.76)
		),
		mesh(
			"woolly_rhino_tail",
			V(1.042, 3.72, 1.876),
			V(0, -1.106, 5.53),
			"tail",
			V(0, 0.07, 5.2)
		),
	},
}

IceBodies.yeti = {
	size = V(11, 9.86, 10.4),
	body = {
		mesh("yeti_body", V(5.4, 5.95, 4.2), V(0, -0.255, 3.1)),
		mesh("yeti_head", V(3.018, 4.96, 3.42), V(0, 2.477, 1.29), "head", V(0, 1.785, 1.85)),
		mesh(
			"yeti_left_arm",
			V(3.441, 7.054, 4.25),
			V(-3.6, -0.741, 2.28),
			"strideB",
			V(-2.72, 1.785, 3.04)
		),
		mesh(
			"yeti_right_arm",
			V(3.461, 7.788, 9.569),
			V(3.8, -1.069, -0.53),
			"strideA",
			V(2.72, 1.785, 3.04)
		),
		mesh(
			"yeti_left_leg",
			V(2.253, 3.656, 4.301),
			V(-1.4, -2.587, 2.26),
			"strideA",
			V(-1.19, -1.955, 3.04)
		),
		mesh(
			"yeti_right_leg",
			V(2.266, 3.677, 4.326),
			V(1.4, -2.575, 2.25),
			"strideB",
			V(1.19, -1.955, 3.04)
		),
	},
}

IceBodies.giant_mammoth = {
	size = V(6.6, 9.86, 14.8),
	body = {
		mesh("giant_mammoth_body", V(4.6, 7.99, 6.6), V(0, 0.425, 3.1)),
		mesh(
			"giant_mammoth_head",
			V(3.42, 4.96, 3.018),
			V(0, 2.477, -0.71),
			"head",
			V(0, 1.281, 0.316)
		),
		mesh(
			"giant_mammoth_trunk",
			V(6.274, 7.054, 5.87),
			V(0, -0.231, -1.92),
			"head",
			V(0, 1.281, 0.316)
		),
		mesh(
			"giant_mammoth_tusks",
			V(6.719, 4.327, 6.719),
			V(0, -1.069, -4.13),
			"head",
			V(0, 1.281, 0.316)
		),
		mesh(
			"giant_mammoth_front_left_leg",
			V(2.253, 5.048, 3.482),
			V(-1.4, -2.417, 0.66),
			"strideA",
			V(-1.326, -1.73, 1.252)
		),
		mesh(
			"giant_mammoth_front_right_leg",
			V(2.266, 5.078, 3.502),
			V(1.4, -2.405, 0.65),
			"strideB",
			V(1.326, -1.73, 1.252)
		),
		mesh(
			"giant_mammoth_hind_left_leg",
			V(2.279, 4.755, 3.937),
			V(-1.2, -2.563, 4.44),
			"strideB",
			V(-1.248, -2.042, 4.84)
		),
		mesh(
			"giant_mammoth_hind_right_leg",
			V(2.292, 4.783, 3.96),
			V(1.4, -2.551, 4.43),
			"strideA",
			V(1.248, -2.042, 4.84)
		),
		mesh(
			"giant_mammoth_tail",
			V(1.048, 4.098, 1.886),
			V(0, -1.349, 6.42),
			"tail",
			V(0, 0.033, 6.088)
		),
	},
}

IceBodies.crystal_stag = {
	size = V(11, 13.77, 12.8),
	body = {
		mesh("crystal_stag_body", V(3.8, 5.27, 8.2), V(0, 0, 0.9)),
		mesh(
			"crystal_stag_head",
			V(5.835, 3.933, 4.628),
			V(0, 2.902, -4.11),
			"head",
			V(0, 1.6, -2.5)
		),
		mesh(
			"crystal_stag_antlers",
			V(11.132, 3.957, 3.441),
			V(0, 4.954, -2.52),
			"head",
			V(0, 1.6, -2.5)
		),
		mesh(
			"crystal_stag_front_left_leg",
			V(1.832, 6.749, 2.24),
			V(-0.8, -3.534, -0.73),
			"strideA",
			V(-0.92, -1.58, -0.7)
		),
		mesh(
			"crystal_stag_front_right_leg",
			V(1.843, 6.789, 2.253),
			V(1, -3.522, -0.74),
			"strideB",
			V(0.92, -1.58, -0.7)
		),
		mesh(
			"crystal_stag_hind_left_leg",
			V(2.266, 7.179, 2.266),
			V(-0.8, -3.34, 3.65),
			"strideB",
			V(-0.96, -1.7, 3.7)
		),
		mesh(
			"crystal_stag_hind_right_leg",
			V(2.279, 7.221, 2.279),
			V(1, -3.328, 3.64),
			"strideA",
			V(0.96, -1.7, 3.7)
		),
		mesh(
			"crystal_stag_tail",
			V(1.459, 2.657, 2.292),
			V(0, 0.254, 5.23),
			"tail",
			V(0, -0.4, 4.7)
		),
	},
}

IceBodies.ice_dragon = {
	size = V(15.8, 11.39, 16.2),
	body = {
		mesh("ice_dragon_body", V(3, 6.97, 6.6), V(0, -0.34, -2)),
		mesh(
			"ice_dragon_head",
			V(5.03, 3.591, 5.03),
			V(0, 2.732, -5.61),
			"head",
			V(0, 2.302, -4.524)
		),
		mesh(
			"ice_dragon_left_wing",
			V(7.489, 8.774, 1.012),
			V(-4.2, 1.384, -0.82),
			"wingL",
			V(-1.204, -0.622, -1.084)
		),
		mesh(
			"ice_dragon_right_wing",
			V(7.533, 8.826, 1.018),
			V(4.2, 1.396, -0.83),
			"wingR",
			V(1.204, -0.622, -1.084)
		),
		mesh(
			"ice_dragon_front_left_leg",
			V(1.434, 4.004, 3.072),
			V(-1.2, -3.692, -3.24),
			"strideA",
			V(-1.204, -2.858, -2.46)
		),
		mesh(
			"ice_dragon_front_right_leg",
			V(1.442, 4.027, 3.09),
			V(1.2, -3.68, -3.25),
			"strideB",
			V(1.204, -2.858, -2.46)
		),
		mesh(
			"ice_dragon_hind_left_leg",
			V(2.279, 4.755, 3.937),
			V(-1.4, -3.328, -0.66),
			"strideB",
			V(-1.376, -2.686, -0.052)
		),
		mesh(
			"ice_dragon_hind_right_leg",
			V(2.292, 4.783, 3.96),
			V(1.4, -3.316, -0.67),
			"strideA",
			V(1.376, -2.686, -0.052)
		),
		mesh(
			"ice_dragon_tail",
			V(3.982, 4.81, 9.013),
			V(0.8, -2.284, 3.72),
			"tail",
			V(0, -2.342, 0.808)
		),
	},
}

IceBodies.glacier_kraken = {
	size = V(14.2, 10.71, 13.4),
	body = {
		mesh("glacier_kraken_head", V(4.6, 6.63, 5.4), V(0, 0, 0), "head", V(0, -3.03, 0.08)),
		mesh(
			"glacier_kraken_crown",
			V(7.847, 4.276, 4.225),
			V(0, 3.242, 0.39),
			"head",
			V(0, -3.03, 0.08)
		),
		mesh(
			"glacier_kraken_left_tentacles",
			V(7.084, 3.613, 13.561),
			V(-3.6, -3.546, -0.02),
			"skitterA",
			V(-1.28, -3.03, -0.4)
		),
		mesh(
			"glacier_kraken_right_tentacles",
			V(7.126, 3.634, 13.641),
			V(3.6, -3.534, -0.03),
			"skitterB",
			V(1.28, -3.03, -0.4)
		),
	},
}

IceBodies.ice_king = {
	size = V(9, 11.22, 12.4),
	body = {
		mesh("ice_king_body", V(9, 9.69, 3.4), V(0, -0.595, 2.3)),
		mesh(
			"ice_king_cape",
			V(5.835, 7.354, 3.018),
			V(0, -1.433, 4.69),
			"tail",
			V(0, 1.447, 3.828)
		),
		mesh(
			"ice_king_head",
			V(3.441, 4.645, 3.441),
			V(0, 2.149, 1.88),
			"head",
			V(0, 1.945, 2.334)
		),
		mesh(
			"ice_king_crown",
			V(3.868, 1.904, 4.276),
			V(0, 4.711, 2.27),
			"head",
			V(0, 1.945, 2.334)
		),
		mesh(
			"ice_king_left_arm",
			V(2.253, 5.396, 3.482),
			V(-3.2, -0.717, 1.86),
			"strideB",
			V(-2.49, 1.281, 2.5)
		),
		mesh(
			"ice_king_right_arm",
			V(2.266, 5.778, 10.094),
			V(3.2, -1.045, -1.35),
			"strideA",
			V(2.49, 1.281, 2.5)
		),
		mesh(
			"ice_king_left_leg",
			V(2.279, 3.699, 3.108),
			V(-1, -3.753, 2.04),
			"strideA",
			V(-0.996, -2.869, 2.5)
		),
		mesh(
			"ice_king_right_leg",
			V(2.292, 3.72, 3.126),
			V(1.2, -3.741, 2.03),
			"strideB",
			V(0.996, -2.869, 2.5)
		),
	},
}

IceBodies.aurora_leviathan = {
	size = V(18.2, 7.82, 19.8),
	body = {
		mesh("aurora_leviathan_body", V(5, 4.93, 10.2), V(0, -1.445, -2)),
		mesh(
			"aurora_leviathan_head",
			V(4.225, 4.276, 4.628),
			V(0, -1.433, -7.61),
			"head",
			V(0, -1.555, -5.92)
		),
		mesh(
			"aurora_leviathan_left_fin",
			V(7.894, 2.925, 6.274),
			V(-5.2, -0.571, -2.62),
			"wingL",
			V(-1.92, -1.555, -3.68)
		),
		mesh(
			"aurora_leviathan_right_fin",
			V(7.94, 2.942, 6.312),
			V(5.2, -0.559, -2.63),
			"wingR",
			V(1.92, -1.555, -3.68)
		),
		mesh(
			"aurora_leviathan_left_ribbon",
			V(5.12, 2.611, 3.891),
			V(-3.8, -0.207, 0.96),
			"wingL",
			V(-1.44, -1.235, -0.16)
		),
		mesh(
			"aurora_leviathan_right_ribbon",
			V(5.15, 2.627, 3.914),
			V(3.8, -0.195, 0.95),
			"wingR",
			V(1.44, -1.235, -0.16)
		),
		mesh("aurora_leviathan_sail", V(0.622, 4.403, 7.252), V(0, 1.857, -1.26)),
		mesh(
			"aurora_leviathan_tail",
			V(9.378, 6.2, 9.795),
			V(0, 0.509, 5.13),
			"tail",
			V(0, -1.235, 2.08)
		),
	},
}

return IceBodies
