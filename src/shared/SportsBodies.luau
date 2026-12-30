--!strict
-- The creatures of the planet Sports. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local SportsBodies: { [string]: Sculpted } = {}

SportsBodies.sneaker_snail = {
	size = V(3.8, 7.65, 11.8),
	body = {
		mesh("sneaker_snail_body", V(2.6, 4.25, 9), V(0, -1.7, -1)),
		mesh("sneaker_snail_shoe", V(3.823, 4.96, 6.64), V(0, -0.158, -0.41)),
		mesh(
			"sneaker_snail_face",
			V(3.441, 4.989, 2.226),
			V(0, 1.384, -4.82),
			"head",
			V(0, -1.17, -4.4)
		),
		mesh(
			"sneaker_snail_tail",
			V(1.832, 1.558, 3.868),
			V(0, -2.854, 3.97),
			"tail",
			V(0, -2.77, 3.2)
		),
	},
}

SportsBodies.mascot_chick = {
	size = V(17.4, 11.56, 6.8),
	body = {
		mesh("mascot_chick_body", V(4.2, 4.93, 3.8), V(0, -1.955, -0.1)),
		mesh(
			"mascot_chick_face",
			V(4.225, 5.644, 5.03),
			V(0, 2.987, -0.91),
			"head",
			V(0, 0.195, -0.1)
		),
		mesh(
			"mascot_chick_left_wing",
			V(3.846, 3.957, 1.822),
			V(-3.4, -0.061, -0.12),
			"wingL",
			V(-2.09, -0.945, -0.1)
		),
		mesh(
			"mascot_chick_right_wing",
			V(7.126, 6.749, 1.832),
			V(5.2, 1.311, -0.13),
			"wingR",
			V(2.09, -0.945, -0.1)
		),
		mesh(
			"mascot_chick_left_leg",
			V(2.253, 2.263, 2.662),
			V(-1, -4.627, -0.94),
			"strideA",
			V(-0.95, -3.985, -0.1)
		),
		mesh(
			"mascot_chick_right_leg",
			V(2.266, 2.276, 2.678),
			V(1, -4.615, -0.95),
			"strideB",
			V(0.95, -3.985, -0.1)
		),
		mesh(
			"mascot_chick_tail",
			V(3.108, 2.642, 2.694),
			V(0, -1.713, 2.04),
			"tail",
			V(0, -2.655, 1.61)
		),
	},
}

SportsBodies.whistle_referee = {
	size = V(8.2, 13.94, 5.8),
	body = {
		mesh("whistle_referee_body", V(3.8, 5.61, 3), V(0, -1.105, 0.2)),
		mesh(
			"whistle_referee_face",
			V(4.628, 4.276, 4.628),
			V(0, 2.817, 0.59),
			"head",
			V(0, 0.683, 0.6)
		),
		mesh(
			"whistle_referee_left_arm",
			V(2.631, 3.957, 4.655),
			V(-2.6, -1.251, -0.62),
			"strideB",
			V(-2.024, -0.197, 0.6)
		),
		mesh(
			"whistle_referee_right_arm",
			V(2.647, 8.134, 2.24),
			V(2.8, 3.011, 0.37),
			"strideA",
			V(2.024, -0.197, 0.6)
		),
		mesh(
			"whistle_referee_left_leg",
			V(1.843, 4.7, 2.662),
			V(-1, -4.627, 0.16),
			"strideA",
			V(-0.95, -3.365, 0.6)
		),
		mesh(
			"whistle_referee_right_leg",
			V(1.854, 4.728, 2.678),
			V(1, -4.615, 0.15),
			"strideB",
			V(0.95, -3.365, 0.6)
		),
	},
}

SportsBodies.board_skater = {
	size = V(12.2, 11.9, 4.2),
	body = {
		mesh("board_skater_body", V(3.8, 5.61, 3), V(0, -0.255, 0.4)),
		mesh(
			"board_skater_face",
			V(5.03, 5.302, 4.225),
			V(0, 3.327, -0.01),
			"head",
			V(0, 1.531, 0.2)
		),
		mesh(
			"board_skater_left_arm",
			V(4.25, 2.581, 1.822),
			V(-3.6, 0.959, -0.02),
			"strideB",
			V(-1.978, 0.671, 0.2)
		),
		mesh(
			"board_skater_right_arm",
			V(4.683, 2.596, 2.24),
			V(3.8, 0.461, 0.57),
			"strideA",
			V(1.978, 0.671, 0.2)
		),
		mesh(
			"board_skater_left_leg",
			V(2.662, 4.004, 3.072),
			V(-1.2, -3.267, -0.24),
			"legA",
			V(-0.929, -2.425, 0.2)
		),
		mesh(
			"board_skater_right_leg",
			V(2.678, 4.027, 3.09),
			V(1.4, -3.255, -0.25),
			"legB",
			V(0.929, -2.425, 0.2)
		),
		mesh("board_skater_board", V(10.567, 1.937, 2.694), V(0, -4.943, -0.06)),
	},
}

SportsBodies.wave_swimmer = {
	size = V(12.6, 11.73, 9.4),
	body = {
		mesh("wave_swimmer_body", V(4.2, 5.61, 3), V(0, -0.17, -0.2)),
		mesh(
			"wave_swimmer_face",
			V(4.628, 4.276, 4.225),
			V(0, 3.582, -0.01),
			"head",
			V(0, 1.444, 0)
		),
		mesh(
			"wave_swimmer_left_arm",
			V(2.631, 6.021, 3.441),
			V(-2.6, 2.914, -1.02),
			"strideB",
			V(-1.932, 0.604, 0)
		),
		mesh(
			"wave_swimmer_right_arm",
			V(4.276, 3.98, 2.647),
			V(3.6, -0.304, -0.43),
			"strideA",
			V(1.932, 0.604, 0)
		),
		mesh(
			"wave_swimmer_wave",
			V(12.902, 5.745, 9.626),
			V(0, -3.012, -0.04),
			"orbit",
			V(0, -4.436, 0)
		),
	},
}

SportsBodies.racket_ace = {
	size = V(11.8, 13.43, 4.2),
	body = {
		mesh("racket_ace_body", V(3.4, 4.93, 2.2), V(0, -1.7, 0.2)),
		mesh(
			"racket_ace_face",
			V(3.823, 4.276, 3.823),
			V(0, 1.882, 0.19),
			"head",
			V(0, -0.266, 0.2)
		),
		mesh(
			"racket_ace_left_arm",
			V(2.631, 3.957, 3.036),
			V(-2.4, -2.016, -0.62),
			"strideB",
			V(-1.702, -1.006, 0.2)
		),
		mesh(
			"racket_ace_right_arm",
			V(4.683, 8.48, 2.647),
			V(3.6, 2.586, -0.23),
			"strideA",
			V(1.702, -1.006, 0.2)
		),
		mesh(
			"racket_ace_left_leg",
			V(1.434, 4.004, 2.253),
			V(-0.8, -4.712, -0.24),
			"strideA",
			V(-0.799, -3.67, 0.2)
		),
		mesh(
			"racket_ace_right_leg",
			V(1.442, 4.027, 2.266),
			V(0.8, -4.7, -0.25),
			"strideB",
			V(0.799, -3.67, 0.2)
		),
	},
}

SportsBodies.ring_boxer = {
	size = V(8.6, 11.22, 6.8),
	body = {
		mesh("ring_boxer_body", V(4.6, 5.95, 3), V(0, 0.085, 1.1)),
		mesh(
			"ring_boxer_face",
			V(4.628, 3.933, 4.225),
			V(0, 3.667, 1.29),
			"head",
			V(0, 1.699, 1.3)
		),
		mesh(
			"ring_boxer_left_arm",
			V(3.441, 3.269, 5.465),
			V(-2.4, 0.449, -0.72),
			"strideB",
			V(-1.932, 0.859, 1.3)
		),
		mesh(
			"ring_boxer_right_arm",
			V(3.054, 3.98, 5.09),
			V(2.8, 0.801, -0.33),
			"strideA",
			V(1.932, 0.859, 1.3)
		),
		mesh(
			"ring_boxer_left_leg",
			V(1.843, 4.352, 2.662),
			V(-0.8, -3.437, 0.86),
			"strideA",
			V(-0.907, -2.165, 1.3)
		),
		mesh(
			"ring_boxer_right_leg",
			V(1.854, 4.378, 2.678),
			V(1, -3.425, 0.85),
			"strideB",
			V(0.907, -2.165, 1.3)
		),
	},
}

SportsBodies.glove_keeper = {
	size = V(13.4, 13.94, 4.4),
	body = {
		mesh("glove_keeper_body", V(3.8, 5.27, 2.2), V(0, -1.445, 0.1)),
		mesh(
			"glove_keeper_face",
			V(4.225, 4.96, 4.225),
			V(0, 2.647, 0.09),
			"head",
			V(0, 0.167, 0.1)
		),
		mesh(
			"glove_keeper_left_arm",
			V(5.465, 8.43, 3.036),
			V(-3.8, 2.829, -0.72),
			"strideB",
			V(-1.886, -0.653, 0.1)
		),
		mesh(
			"glove_keeper_right_arm",
			V(5.497, 7.788, 3.054),
			V(4, 2.501, -0.73),
			"strideA",
			V(1.886, -0.653, 0.1)
		),
		mesh(
			"glove_keeper_left_leg",
			V(1.843, 4.352, 2.662),
			V(-0.8, -4.797, -0.34),
			"strideA",
			V(-0.886, -3.605, 0.1)
		),
		mesh(
			"glove_keeper_right_leg",
			V(1.854, 4.378, 2.678),
			V(1, -4.785, -0.35),
			"strideB",
			V(0.886, -3.605, 0.1)
		),
	},
}

SportsBodies.turbo_racer = {
	size = V(7.4, 7.65, 13),
	body = {
		mesh("turbo_racer_body", V(6.6, 3.91, 13), V(0, -1.36, 0)),
		mesh(
			"turbo_racer_driver",
			V(5.03, 2.565, 3.823),
			V(0, -0.668, 0.39),
			"head",
			V(0, -1.5, 1.16)
		),
		mesh(
			"turbo_racer_face",
			V(3.846, 3.613, 3.846),
			V(0, 2.064, 0.78),
			"head",
			V(0, 0.42, 1.16)
		),
		mesh(
			"turbo_racer_left_front_wheel",
			V(2.647, 2.596, 2.647),
			V(-2.2, -2.514, -3.03),
			"skitterA",
			V(-2.56, -2.62, -3.16)
		),
		mesh(
			"turbo_racer_right_front_wheel",
			V(2.662, 2.611, 2.662),
			V(2.2, -2.502, -3.04),
			"skitterB",
			V(2.56, -2.62, -3.16)
		),
		mesh(
			"turbo_racer_left_back_wheel",
			V(3.09, 2.977, 3.09),
			V(-2.2, -2.32, 4.75),
			"skitterB",
			V(-2.56, -2.396, 4.52)
		),
		mesh(
			"turbo_racer_right_back_wheel",
			V(3.108, 2.994, 3.108),
			V(2.2, -2.308, 4.74),
			"skitterA",
			V(2.56, -2.396, 4.52)
		),
	},
}

SportsBodies.bolt_sprinter = {
	size = V(16.2, 13.43, 4.2),
	body = {
		mesh("bolt_sprinter_body", V(3.4, 4.93, 2.2), V(0, -1.7, 0.4)),
		mesh(
			"bolt_sprinter_face",
			V(3.823, 3.591, 3.42),
			V(0, 1.542, 0.19),
			"head",
			V(0, -0.266, 0.4)
		),
		mesh(
			"bolt_sprinter_left_arm",
			V(7.084, 8.43, 1.822),
			V(-4.6, 2.574, 0.38),
			"strideB",
			V(-1.702, -1.006, 0.4)
		),
		mesh(
			"bolt_sprinter_right_arm",
			V(3.868, 2.942, 3.461),
			V(2, -0.134, -0.43),
			"strideA",
			V(1.702, -1.006, 0.4)
		),
		mesh(
			"bolt_sprinter_left_leg",
			V(1.434, 4.004, 2.253),
			V(-0.8, -4.712, -0.04),
			"strideA",
			V(-0.799, -3.67, 0.4)
		),
		mesh(
			"bolt_sprinter_right_leg",
			V(1.442, 4.027, 2.266),
			V(0.8, -4.7, -0.05),
			"strideB",
			V(0.799, -3.67, 0.4)
		),
		mesh(
			"bolt_sprinter_spark",
			V(6.009, 3.699, 0.622),
			V(0, -4.518, 1.74),
			"tail",
			V(0, -5.446, 1.584)
		),
	},
}

SportsBodies.stripe_dribbler = {
	size = V(9.4, 11.22, 7.6),
	body = {
		mesh("stripe_dribbler_body", V(3.4, 5.27, 2.2), V(0, -0.255, 1.7)),
		mesh(
			"stripe_dribbler_face",
			V(4.225, 4.276, 4.225),
			V(0, 3.497, 1.69),
			"head",
			V(0, 1.355, 1.7)
		),
		mesh(
			"stripe_dribbler_left_arm",
			V(3.441, 3.613, 2.631),
			V(-2.8, -0.401, 1.48),
			"strideB",
			V(-1.84, 0.555, 1.7)
		),
		mesh(
			"stripe_dribbler_right_arm",
			V(3.461, 2.596, 3.054),
			V(3, 0.121, 1.07),
			"strideA",
			V(1.84, 0.555, 1.7)
		),
		mesh(
			"stripe_dribbler_left_leg",
			V(1.843, 4.352, 2.253),
			V(-0.8, -3.437, 1.26),
			"strideA",
			V(-0.864, -2.325, 1.7)
		),
		mesh(
			"stripe_dribbler_right_leg",
			V(1.854, 4.378, 2.266),
			V(1, -3.425, 1.25),
			"strideB",
			V(0.864, -2.325, 1.7)
		),
		mesh(
			"stripe_dribbler_ball",
			V(4.766, 2.994, 4.766),
			V(0, -3.923, -1.56),
			"orbit",
			V(0, -4.085, -1.18)
		),
	},
}

SportsBodies.red_striker = {
	size = V(10.2, 11.9, 7.2),
	body = {
		mesh("red_striker_body", V(3.8, 5.27, 2.2), V(0, -0.595, 0.5)),
		mesh(
			"red_striker_face",
			V(4.225, 4.96, 3.823),
			V(0, 3.497, 0.29),
			"head",
			V(0, 1.015, 0.5)
		),
		mesh(
			"red_striker_left_arm",
			V(3.846, 4.301, 2.226),
			V(-3.2, -1.081, 0.88),
			"strideB",
			V(-1.84, 0.215, 0.5)
		),
		mesh(
			"red_striker_right_arm",
			V(3.868, 4.327, 2.24),
			V(3.2, -1.069, 0.87),
			"strideA",
			V(1.84, 0.215, 0.5)
		),
		mesh(
			"red_striker_left_leg",
			V(1.843, 4.352, 2.253),
			V(-0.8, -3.777, 0.06),
			"strideA",
			V(-0.864, -2.665, 0.5)
		),
		mesh(
			"red_striker_right_leg",
			V(1.854, 4.378, 2.266),
			V(1, -3.765, 0.05),
			"strideB",
			V(0.864, -2.665, 0.5)
		),
		mesh(
			"red_striker_cape",
			V(4.766, 5.107, 1.865),
			V(0, -0.183, 2.64),
			"tail",
			V(0, 0.215, 1.62)
		),
		mesh(
			"red_striker_ball",
			V(3.96, 3.72, 3.96),
			V(2.6, -3.911, -1.77),
			"orbit",
			V(0, -4.425, -2.38)
		),
	},
}

SportsBodies.hoop_king = {
	size = V(12.2, 13.94, 4.6),
	body = {
		mesh("hoop_king_body", V(3.8, 5.61, 3), V(0, -1.445, 0.2)),
		mesh("hoop_king_face", V(3.823, 5.644, 3.823), V(0, 3.497, 0.39), "head", V(0, 0.459, 0.4)),
		mesh(
			"hoop_king_left_arm",
			V(4.655, 8.086, 3.441),
			V(-3.8, 2.999, -0.62),
			"strideB",
			V(-2.016, -0.261, 0.4)
		),
		mesh(
			"hoop_king_right_arm",
			V(3.054, 5.019, 3.054),
			V(3, -1.749, -0.23),
			"strideA",
			V(2.016, -0.261, 0.4)
		),
		mesh(
			"hoop_king_left_leg",
			V(1.843, 4.352, 2.662),
			V(-0.8, -4.797, -0.04),
			"strideA",
			V(-0.864, -3.717, 0.4)
		),
		mesh(
			"hoop_king_right_leg",
			V(1.854, 4.378, 2.678),
			V(1, -4.785, -0.05),
			"strideB",
			V(0.864, -3.717, 0.4)
		),
	},
}

SportsBodies.iron_lifter = {
	size = V(16.6, 13.6, 5),
	body = {
		mesh("iron_lifter_body", V(4.6, 5.61, 3.8), V(0, -1.615, 0)),
		mesh("iron_lifter_face", V(3.823, 3.591, 3.42), V(0, 1.457, -0.41), "head", V(0, 0.053, 0)),
		mesh(
			"iron_lifter_left_arm",
			V(3.441, 6.365, 2.226),
			V(-3.2, 1.639, -0.02),
			"wingL",
			V(-2.448, -0.523, 0)
		),
		mesh(
			"iron_lifter_right_arm",
			V(3.461, 6.403, 2.24),
			V(3.4, 1.651, -0.03),
			"wingR",
			V(2.448, -0.523, 0)
		),
		mesh("iron_lifter_barbell", V(16.998, 5.048, 5.12), V(0, 4.383, -0.04)),
		mesh(
			"iron_lifter_left_leg",
			V(2.266, 4.378, 3.09),
			V(-1.2, -4.615, -0.25),
			"strideA",
			V(-1.152, -3.691, 0)
		),
		mesh(
			"iron_lifter_right_leg",
			V(2.279, 4.403, 3.108),
			V(1.2, -4.603, -0.26),
			"strideB",
			V(1.152, -3.691, 0)
		),
	},
}

SportsBodies.helmet_quarterback = {
	size = V(11, 13.26, 6.6),
	body = {
		mesh("helmet_quarterback_body", V(9.4, 7.31, 3), V(0, -0.255, -0.8)),
		mesh(
			"helmet_quarterback_face",
			V(8.249, 3.933, 4.225),
			V(0, 2.987, -1.01),
			"head",
			V(0, 0.847, -0.8)
		),
		mesh(
			"helmet_quarterback_left_arm",
			V(2.226, 4.645, 3.036),
			V(-3.2, -1.251, -1.42),
			"strideB",
			V(-2.64, 0.055, -0.8)
		),
		mesh(
			"helmet_quarterback_right_arm",
			V(3.461, 7.442, 6.719),
			V(3.8, 3.011, -0.03),
			"strideA",
			V(2.64, 0.055, -0.8)
		),
		mesh(
			"helmet_quarterback_left_leg",
			V(1.843, 4.352, 2.662),
			V(-1, -4.457, -1.04),
			"strideA",
			V(-0.924, -3.245, -0.8)
		),
		mesh(
			"helmet_quarterback_right_leg",
			V(1.854, 4.378, 2.678),
			V(1, -4.445, -1.05),
			"strideB",
			V(0.924, -3.245, -0.8)
		),
	},
}

SportsBodies.stadium_golem = {
	size = V(13, 13.94, 7),
	body = {
		mesh("stadium_golem_body", V(10.2, 6.97, 7), V(0, -0.765, 0)),
		mesh(
			"stadium_golem_face",
			V(3.018, 4.618, 3.018),
			V(0, 3.497, -0.41),
			"head",
			V(0, 1.051, 0)
		),
		mesh("stadium_golem_lights", V(13.156, 7.054, 2.631), V(0, 3.509, 0.98)),
		mesh(
			"stadium_golem_left_arm",
			V(3.461, 7.442, 3.868),
			V(-4.4, -2.429, -0.63),
			"strideB",
			V(-3.1, 0.059, 0)
		),
		mesh(
			"stadium_golem_right_arm",
			V(3.482, 7.485, 3.891),
			V(4.4, -2.417, -0.64),
			"strideA",
			V(3.1, 0.059, 0)
		),
		mesh(
			"stadium_golem_left_leg",
			V(2.678, 4.378, 3.502),
			V(-1.4, -4.785, -0.65),
			"strideA",
			V(-1.24, -3.785, 0)
		),
		mesh(
			"stadium_golem_right_leg",
			V(2.694, 4.403, 3.522),
			V(1.4, -4.773, -0.66),
			"strideB",
			V(1.24, -3.785, 0)
		),
	},
}

SportsBodies.golden_cup_titan = {
	size = V(12.6, 13.94, 5.6),
	body = {
		mesh("golden_cup_titan_body", V(6.2, 7.65, 4.6), V(0, -2.805, 0.5)),
		mesh("golden_cup_titan_laurel", V(9.054, 7.696, 1.408), V(-1.4, 3.157, 2.09)),
		mesh(
			"golden_cup_titan_face",
			V(7.084, 7.054, 4.25),
			V(0, 3.339, 0.48),
			"head",
			V(0, 0.771, 0.5)
		),
		mesh(
			"golden_cup_titan_left_arm",
			V(3.054, 5.019, 4.683),
			V(-3.8, -1.409, -0.53),
			"strideB",
			V(-3.016, 0.075, 0.5)
		),
		mesh(
			"golden_cup_titan_right_arm",
			V(3.891, 8.182, 3.072),
			V(4.4, 2.853, 0.26),
			"strideA",
			V(3.016, 0.075, 0.5)
		),
		mesh(
			"golden_cup_titan_left_leg",
			V(2.266, 4.378, 3.09),
			V(-1.2, -4.785, -0.15),
			"strideA",
			V(-1.044, -3.637, 0.5)
		),
		mesh(
			"golden_cup_titan_right_leg",
			V(2.279, 4.403, 3.108),
			V(1.2, -4.773, -0.16),
			"strideB",
			V(1.044, -3.637, 0.5)
		),
	},
}

return SportsBodies
