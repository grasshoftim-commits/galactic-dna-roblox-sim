--!strict
-- The creatures of the planet Horror. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local HorrorBodies: { [string]: Sculpted } = {}

HorrorBodies.crawling_hand = {
	size = V(9, 7.48, 12),
	body = {
		mesh("crawling_hand_body", V(4.6, 4.59, 9.4), V(0, 0.255, 1.3)),
		mesh(
			"crawling_hand_eye",
			V(3.42, 4.618, 2.616),
			V(0, 1.457, -1.91),
			"head",
			V(0, 0.145, -1.5)
		),
		mesh(
			"crawling_hand_left_outer_finger",
			V(2.226, 4.645, 4.25),
			V(-1.8, -1.421, -3.92),
			"strideA",
			V(-1.6, -0.255, -2.7)
		),
		mesh(
			"crawling_hand_right_outer_finger",
			V(2.24, 4.673, 4.276),
			V(2, -1.409, -3.93),
			"strideB",
			V(1.6, -0.255, -2.7)
		),
		mesh(
			"crawling_hand_left_inner_finger",
			V(1.843, 4.7, 3.891),
			V(-0.6, -1.397, -4.14),
			"strideB",
			V(-0.56, -0.255, -2.7)
		),
		mesh(
			"crawling_hand_right_inner_finger",
			V(1.854, 4.728, 3.914),
			V(0.8, -1.385, -4.15),
			"strideA",
			V(0.56, -0.255, -2.7)
		),
		mesh(
			"crawling_hand_left_thumb",
			V(3.522, 4.051, 3.108),
			V(-2.6, -1.543, -0.56),
			"skitterA",
			V(-1.8, -0.855, 0.1)
		),
		mesh(
			"crawling_hand_right_thumb",
			V(3.543, 4.074, 3.126),
			V(2.8, -1.531, -0.57),
			"skitterB",
			V(1.8, -0.855, 0.1)
		),
	},
}

HorrorBodies.pumpkin_imp = {
	size = V(6.6, 9.52, 6),
	body = {
		mesh("pumpkin_imp_body", V(4.2, 2.89, 3.4), V(0, -2.125, -0.1)),
		mesh(
			"pumpkin_imp_skull",
			V(5.835, 5.986, 5.835),
			V(0, 1.797, -0.11),
			"head",
			V(0, -1.147, -0.1)
		),
		mesh(
			"pumpkin_imp_left_arm",
			V(2.631, 2.925, 2.226),
			V(-2, -2.271, -0.92),
			"strideB",
			V(-0.98, -1.539, -0.1)
		),
		mesh(
			"pumpkin_imp_right_arm",
			V(2.647, 2.942, 2.24),
			V(2, -2.259, -0.93),
			"strideA",
			V(0.98, -1.539, -0.1)
		),
		mesh(
			"pumpkin_imp_left_leg",
			V(1.434, 2.263, 2.662),
			V(-0.8, -3.607, -0.74),
			"strideA",
			V(-0.666, -3.107, -0.1)
		),
		mesh(
			"pumpkin_imp_right_leg",
			V(1.442, 2.276, 2.678),
			V(0.8, -3.595, -0.75),
			"strideB",
			V(0.666, -3.107, -0.1)
		),
		mesh(
			"pumpkin_imp_tail",
			V(1.865, 4.051, 2.694),
			V(0, -1.203, 1.64),
			"tail",
			V(0, -2.715, 0.684)
		),
	},
}

HorrorBodies.creepy_doll = {
	size = V(7, 11.22, 5),
	body = {
		mesh("creepy_doll_body", V(5.4, 4.25, 5), V(0, -1.105, 0)),
		mesh(
			"creepy_doll_skull",
			V(7.042, 5.986, 4.225),
			V(0, 2.647, 0.19),
			"head",
			V(0, 0.703, 0)
		),
		mesh(
			"creepy_doll_left_arm",
			V(2.226, 4.301, 2.631),
			V(-1.8, -1.421, -0.62),
			"strideB",
			V(-1.178, 0.041, 0)
		),
		mesh(
			"creepy_doll_right_arm",
			V(2.647, 6.403, 3.054),
			V(2.2, -2.429, -0.83),
			"strideA",
			V(1.178, 0.041, 0)
		),
		mesh(
			"creepy_doll_left_leg",
			V(1.434, 3.308, 1.843),
			V(-0.6, -3.607, -0.24),
			"strideA",
			V(-0.662, -2.793, 0)
		),
		mesh(
			"creepy_doll_right_leg",
			V(1.442, 3.327, 1.854),
			V(0.8, -3.595, -0.25),
			"strideB",
			V(0.662, -2.793, 0)
		),
	},
}

HorrorBodies.mimic_chest = {
	size = V(10.6, 8.84, 6),
	body = {
		mesh("mimic_chest_body", V(5.8, 4.25, 5.8), V(0, -1.445, -0.1)),
		mesh(
			"mimic_chest_lid",
			V(5.432, 5.302, 4.225),
			V(0, 1.797, 0.89),
			"head",
			V(0, -0.345, 2.41)
		),
		mesh(
			"mimic_chest_front_left_leg",
			V(1.417, 1.892, 2.226),
			V(-1.8, -3.461, -0.92),
			"strideA",
			V(-1.9, -3.005, -0.44)
		),
		mesh(
			"mimic_chest_front_right_leg",
			V(1.425, 1.904, 2.24),
			V(2, -3.449, -0.93),
			"strideB",
			V(1.9, -3.005, -0.44)
		),
		mesh(
			"mimic_chest_hind_left_leg",
			V(1.434, 1.915, 2.253),
			V(-1.8, -3.437, 1.26),
			"strideB",
			V(-1.9, -3.005, 1.84)
		),
		mesh(
			"mimic_chest_hind_right_leg",
			V(1.442, 1.926, 2.266),
			V(2, -3.425, 1.25),
			"strideA",
			V(1.9, -3.005, 1.84)
		),
		mesh(
			"mimic_chest_left_arm",
			V(3.108, 2.29, 3.937),
			V(-3.6, -1.373, -0.76),
			"skitterA",
			V(-2.66, -1.485, 0.7)
		),
		mesh(
			"mimic_chest_right_arm",
			V(3.126, 2.303, 3.96),
			V(3.8, -1.361, -0.77),
			"skitterB",
			V(2.66, -1.485, 0.7)
		),
	},
}

HorrorBodies.scarecrow = {
	size = V(14.6, 12.24, 5),
	body = {
		mesh("scarecrow_body", V(4.2, 7.99, 3.8), V(0, -1.955, 0)),
		mesh("scarecrow_skull", V(5.432, 6.67, 5.03), V(0, 2.817, -0.01), "head", V(0, 0.673, 0)),
		mesh(
			"scarecrow_left_arm",
			V(6.679, 3.613, 1.822),
			V(-3.8, -0.231, -0.22),
			"strideB",
			V(-1.376, -0.187, 0)
		),
		mesh(
			"scarecrow_right_arm",
			V(6.719, 3.634, 1.832),
			V(4, -0.219, -0.23),
			"strideA",
			V(1.376, -0.187, 0)
		),
		mesh(
			"scarecrow_left_leg",
			V(2.253, 3.656, 2.253),
			V(-0.8, -4.287, -0.24),
			"legA",
			V(-0.688, -3.283, 0)
		),
		mesh(
			"scarecrow_right_leg",
			V(2.266, 3.677, 2.266),
			V(1, -4.275, -0.25),
			"legB",
			V(0.688, -3.283, 0)
		),
		mesh(
			"scarecrow_crow",
			V(3.108, 1.233, 2.694),
			V(-3.2, 4.407, -0.66),
			"orbit",
			V(0, 3.941, 0)
		),
	},
}

HorrorBodies.zombie = {
	size = V(6.2, 11.22, 6.8),
	body = {
		mesh("zombie_body", V(5, 4.59, 3), V(0, -0.425, 1.9)),
		mesh("zombie_head", V(4.225, 3.933, 3.018), V(0, 3.667, 1.09), "head", V(0, 1.871, 1.384)),
		mesh(
			"zombie_left_arm",
			V(1.822, 2.581, 6.274),
			V(-2.2, 0.789, -0.32),
			"strideB",
			V(-1.892, 1.183, 1.9)
		),
		mesh(
			"zombie_right_arm",
			V(1.832, 2.596, 6.312),
			V(2.2, 0.801, -0.33),
			"strideA",
			V(1.892, 1.183, 1.9)
		),
		mesh(
			"zombie_left_leg",
			V(1.843, 4.352, 2.662),
			V(-1, -3.437, 1.86),
			"strideA",
			V(-0.791, -2.085, 1.9)
		),
		mesh(
			"zombie_right_leg",
			V(1.854, 4.378, 2.678),
			V(1, -3.425, 1.85),
			"strideB",
			V(0.791, -2.085, 1.9)
		),
	},
}

HorrorBodies.horror_clown = {
	size = V(10.2, 13.43, 5.4),
	body = {
		mesh("horror_clown_body", V(4.6, 4.93, 4.2), V(0, -1.7, 0.6)),
		mesh(
			"horror_clown_skull",
			V(8.249, 6.328, 3.823),
			V(0, 3.582, 0.39),
			"head",
			V(0, 0.41, 0.6)
		),
		mesh(
			"horror_clown_left_arm",
			V(3.036, 5.333, 3.441),
			V(-2.8, -2.526, -0.42),
			"strideB",
			V(-1.92, -0.71, 0.6)
		),
		mesh(
			"horror_clown_right_arm",
			V(3.868, 11.595, 4.276),
			V(3.2, 0.546, -0.63),
			"strideA",
			V(1.92, -0.71, 0.6)
		),
		mesh(
			"horror_clown_left_leg",
			V(1.843, 4.004, 3.072),
			V(-1, -4.712, -0.24),
			"strideA",
			V(-0.864, -3.75, 0.6)
		),
		mesh(
			"horror_clown_right_leg",
			V(1.854, 4.027, 3.09),
			V(1, -4.7, -0.25),
			"strideB",
			V(0.864, -3.75, 0.6)
		),
	},
}

HorrorBodies.weeping_lady = {
	size = V(7.8, 12.24, 7.8),
	body = {
		mesh("weeping_lady_body", V(5.4, 7.31, 5), V(0, -2.465, 0.6)),
		mesh(
			"weeping_lady_skull",
			V(5.432, 8.038, 4.628),
			V(0, 2.137, 0.79),
			"head",
			V(0, 0.805, 0.2)
		),
		mesh(
			"weeping_lady_veil",
			V(5.465, 8.774, 0.607),
			V(0, -0.741, 2.38),
			"tail",
			V(0, 2.565, 1.48)
		),
		mesh(
			"weeping_lady_left_arm",
			V(3.054, 5.019, 4.683),
			V(-2.2, -1.579, -1.63),
			"strideB",
			V(-1.44, 0.165, 0.2)
		),
		mesh(
			"weeping_lady_right_arm",
			V(3.072, 5.048, 4.71),
			V(2.4, -1.567, -1.64),
			"strideA",
			V(1.44, 0.165, 0.2)
		),
		mesh(
			"weeping_lady_tears",
			V(7.622, 4.027, 7.622),
			V(0, -1.895, 0.15),
			"orbit",
			V(0, -2.555, 0.2)
		),
	},
}

HorrorBodies.mothman = {
	size = V(15.8, 12.92, 5.2),
	body = {
		mesh("mothman_body", V(5, 6.29, 3.8), V(0, -0.935, 0.7)),
		mesh("mothman_skull", V(5.03, 5.644, 3.018), V(0, 3.667, 0.09), "head", V(0, 1.269, 0.388)),
		mesh(
			"mothman_left_wing",
			V(7.084, 9.806, 0.607),
			V(-4.2, -0.231, 1.68),
			"wingL",
			V(-1.092, 0.645, 1.48)
		),
		mesh(
			"mothman_right_wing",
			V(7.126, 9.864, 0.611),
			V(4.4, -0.219, 1.67),
			"wingR",
			V(1.092, 0.645, 1.48)
		),
		mesh(
			"mothman_left_arm",
			V(1.843, 4.004, 3.482),
			V(-1.8, -0.887, -0.94),
			"strideB",
			V(-1.404, 0.333, 0.232)
		),
		mesh(
			"mothman_right_arm",
			V(1.854, 4.027, 3.502),
			V(2, -0.875, -0.95),
			"strideA",
			V(1.404, 0.333, 0.232)
		),
		mesh(
			"mothman_left_leg",
			V(1.45, 4.403, 2.279),
			V(-0.8, -4.263, 0.44),
			"strideA",
			V(-0.686, -2.943, 1.012)
		),
		mesh(
			"mothman_right_leg",
			V(1.459, 4.429, 2.292),
			V(0.8, -4.251, 0.43),
			"strideB",
			V(0.686, -2.943, 1.012)
		),
	},
}

HorrorBodies.haunted_piano = {
	size = V(11.8, 12.75, 6.6),
	body = {
		mesh("haunted_piano_body", V(7, 3.57, 4.6), V(0, -2.04, 1)),
		mesh(
			"haunted_piano_jaw",
			V(6.237, 1.539, 3.018),
			V(0, -3.218, -1.81),
			"head",
			V(0, -3.17, -0.692)
		),
		mesh(
			"haunted_piano_lid",
			V(7.084, 4.989, 5.06),
			V(0, 0.874, 0.38),
			"head",
			V(0, -0.518, 2.584)
		),
		mesh(
			"haunted_piano_left_candle",
			V(2.24, 4.327, 1.018),
			V(-4, 0.886, -0.83),
			"wingL",
			V(-3.12, -0.986, -0.536)
		),
		mesh(
			"haunted_piano_right_candle",
			V(2.253, 4.352, 1.024),
			V(4, 0.898, -0.84),
			"wingR",
			V(3.12, -0.986, -0.536)
		),
		mesh(
			"haunted_piano_front_left_leg",
			V(1.442, 3.327, 2.266),
			V(-2.8, -4.7, -1.25),
			"strideA",
			V(-2.652, -3.794, -0.692)
		),
		mesh(
			"haunted_piano_front_right_leg",
			V(1.45, 3.346, 2.279),
			V(2.8, -4.688, -1.26),
			"strideB",
			V(2.652, -3.794, -0.692)
		),
		mesh(
			"haunted_piano_hind_left_leg",
			V(1.459, 3.366, 2.292),
			V(-2.8, -4.676, 1.93),
			"strideB",
			V(-2.652, -3.794, 2.428)
		),
		mesh(
			"haunted_piano_hind_right_leg",
			V(1.467, 3.385, 2.306),
			V(2.8, -4.664, 1.92),
			"strideA",
			V(2.652, -3.794, 2.428)
		),
		mesh(
			"haunted_piano_notes",
			V(11.594, 4.121, 5.692),
			V(0.4, 4.528, -0.29),
			"orbit",
			V(0, -0.05, 0.4)
		),
	},
}

HorrorBodies.werewolf = {
	size = V(9.4, 12.41, 9.6),
	body = {
		mesh("werewolf_body", V(7, 7.31, 5.8), V(0, 0.17, 0.5)),
		mesh(
			"werewolf_head",
			V(5.03, 4.96, 5.432),
			V(0, 3.752, -2.11),
			"head",
			V(0, 2.088, -1.524)
		),
		mesh(
			"werewolf_left_arm",
			V(3.036, 7.742, 5.06),
			V(-3.2, -1.336, -1.52),
			"strideB",
			V(-2.28, 1.48, -0.156)
		),
		mesh(
			"werewolf_right_arm",
			V(3.054, 7.788, 5.09),
			V(3.2, -1.324, -1.53),
			"strideA",
			V(2.28, 1.48, -0.156)
		),
		mesh(
			"werewolf_left_leg",
			V(2.253, 4.7, 3.482),
			V(-1, -3.862, -0.34),
			"strideA",
			V(-0.973, -2.472, 0.452)
		),
		mesh(
			"werewolf_right_leg",
			V(2.266, 4.728, 3.502),
			V(1.2, -3.85, -0.35),
			"strideB",
			V(0.973, -2.472, 0.452)
		),
		mesh(
			"werewolf_tail",
			V(1.45, 2.994, 3.937),
			V(0, -1.288, 2.84),
			"tail",
			V(0, -1.864, 1.516)
		),
	},
}

HorrorBodies.witch_hut = {
	size = V(8.2, 13.77, 6.6),
	body = {
		mesh("witch_hut_body", V(5.8, 5.27, 5.4), V(0, -1.36, -0.2)),
		mesh(
			"witch_hut_roof",
			V(7.444, 6.328, 5.835),
			V(0, 3.752, -0.41),
			"head",
			V(0, 1.104, -0.2)
		),
		mesh(
			"witch_hut_left_leg",
			V(3.036, 4.989, 3.846),
			V(-1.4, -4.396, -0.62),
			"strideA",
			V(-1.216, -2.696, -0.2)
		),
		mesh(
			"witch_hut_right_leg",
			V(3.054, 5.019, 3.868),
			V(1.6, -4.384, -0.63),
			"strideB",
			V(1.216, -2.696, -0.2)
		),
		mesh(
			"witch_hut_broom",
			V(3.482, 6.441, 1.843),
			V(2.4, 0.728, 2.36),
			"tail",
			V(2.128, -0.72, 1.928)
		),
	},
}

HorrorBodies.pumpkin_rider = {
	size = V(9, 12.24, 13),
	body = {
		mesh("pumpkin_rider_body", V(3.4, 5.95, 7.4), V(0, 0.085, -0.2)),
		mesh(
			"pumpkin_rider_horse_skull",
			V(1.811, 4.618, 3.823),
			V(0, 2.307, -4.61),
			"head",
			V(0, 0.825, -3.08)
		),
		mesh(
			"pumpkin_rider_rider",
			V(5.87, 8.774, 2.226),
			V(0, 1.469, 0.18),
			"rider",
			V(0, -0.015, 0.28)
		),
		mesh(
			"pumpkin_rider_cape",
			V(6.312, 6.057, 3.054),
			V(0, 0.461, 2.57),
			"tail",
			V(0, 2.925, 1.12)
		),
		mesh(
			"pumpkin_rider_left_arm",
			V(3.482, 5.396, 4.71),
			V(-2.8, 3.533, -1.64),
			"strideB",
			V(-1.68, 2.365, 0.14)
		),
		mesh(
			"pumpkin_rider_right_arm",
			V(2.678, 5.078, 7.21),
			V(2.6, 2.185, -2.85),
			"strideA",
			V(1.68, 2.365, 0.14)
		),
		mesh(
			"pumpkin_rider_front_left_leg",
			V(1.865, 5.46, 2.279),
			V(-0.8, -3.413, -1.46),
			"strideA",
			V(-0.784, -2.031, -1.54)
		),
		mesh(
			"pumpkin_rider_front_right_leg",
			V(1.876, 5.491, 2.292),
			V(1, -3.401, -1.47),
			"strideB",
			V(0.784, -2.031, -1.54)
		),
		mesh(
			"pumpkin_rider_hind_left_leg",
			V(1.886, 5.523, 2.306),
			V(-0.8, -3.389, 1.92),
			"strideB",
			V(-0.784, -2.115, 1.96)
		),
		mesh(
			"pumpkin_rider_hind_right_leg",
			V(1.897, 5.555, 2.319),
			V(0.8, -3.377, 1.91),
			"strideA",
			V(0.784, -2.115, 1.96)
		),
		mesh(
			"pumpkin_rider_horse_tail",
			V(1.484, 4.865, 4.452),
			V(0, -1.665, 4.3),
			"tail",
			V(0, -0.855, 2.94)
		),
	},
}

HorrorBodies.lighthouse_beast = {
	size = V(11.4, 13.77, 5.8),
	body = {
		mesh("lighthouse_beast_body", V(5.4, 8.67, 5.4), V(0, -1.7, 0.2)),
		mesh(
			"lighthouse_beast_lamp",
			V(5.03, 4.96, 4.225),
			V(0, 4.432, 0.19),
			"head",
			V(0, 1.88, 0.2)
		),
		mesh(
			"lighthouse_beast_beam",
			V(11.537, 2.237, 2.226),
			V(0, 3.764, 0.18),
			"orbit",
			V(0, 3.28, 0.2)
		),
		mesh(
			"lighthouse_beast_left_arm",
			V(4.276, 6.057, 3.868),
			V(-3.2, -2.174, -1.03),
			"strideB",
			V(-1.68, -0.08, 0.2)
		),
		mesh(
			"lighthouse_beast_right_arm",
			V(4.301, 6.093, 3.891),
			V(3.4, -2.162, -1.04),
			"strideA",
			V(1.68, -0.08, 0.2)
		),
		mesh(
			"lighthouse_beast_left_leg",
			V(2.266, 3.677, 3.502),
			V(-1.4, -5.04, -0.25),
			"strideA",
			V(-1.12, -4.42, 0.2)
		),
		mesh(
			"lighthouse_beast_right_leg",
			V(2.279, 3.699, 3.522),
			V(1.4, -5.028, -0.26),
			"strideB",
			V(1.12, -4.42, 0.2)
		),
	},
}

HorrorBodies.bogeyman = {
	size = V(13, 13.26, 11),
	body = {
		mesh("bogeyman_body", V(9, 11.39, 6.2), V(0, -0.765, -0.6)),
		mesh(
			"bogeyman_head",
			V(5.432, 5.302, 3.823),
			V(0, 4.007, -2.61),
			"head",
			V(0, 1.819, -2.56)
		),
		mesh(
			"bogeyman_left_arm",
			V(4.655, 9.118, 5.465),
			V(-4.2, -2.101, -2.82),
			"strideB",
			V(-2.584, 1.275, -1.2)
		),
		mesh(
			"bogeyman_right_arm",
			V(4.683, 9.172, 5.497),
			V(4.2, -2.089, -2.83),
			"strideA",
			V(2.584, 1.275, -1.2)
		),
		mesh(
			"bogeyman_eyes",
			V(11.674, 6.789, 9.216),
			V(0.2, -1.227, -0.64),
			"orbit",
			V(0, -1.445, -1.2)
		),
		mesh(
			"bogeyman_tail",
			V(2.266, 2.627, 5.562),
			V(0.2, -5.125, 2.75),
			"tail",
			V(0, -5.253, 0.704)
		),
	},
}

HorrorBodies.el_silbon = {
	size = V(9.8, 13.77, 8),
	body = {
		mesh("el_silbon_body", V(4.6, 5.61, 2.6), V(0, -0.51, -0.5)),
		mesh(
			"el_silbon_skull",
			V(6.237, 6.328, 5.835),
			V(0, 3.752, -1.11),
			"head",
			V(0, 1.52, -0.924)
		),
		mesh(
			"el_silbon_sack",
			V(3.846, 6.365, 3.846),
			V(0.4, 0.364, 2.08),
			"tail",
			V(0.624, 0.896, 0.532)
		),
		mesh(
			"el_silbon_left_arm",
			V(3.461, 8.134, 3.461),
			V(-2.2, -2.514, -1.53),
			"strideB",
			V(-1.144, 0.896, -0.3)
		),
		mesh(
			"el_silbon_right_arm",
			V(4.301, 8.182, 3.891),
			V(2.8, -2.502, -1.54),
			"strideA",
			V(1.144, 0.896, -0.3)
		),
		mesh(
			"el_silbon_left_leg",
			V(1.442, 5.428, 2.266),
			V(-0.8, -4.19, -0.75),
			"strideA",
			V(-0.52, -2.224, -0.3)
		),
		mesh(
			"el_silbon_right_leg",
			V(1.45, 5.46, 2.279),
			V(0.8, -4.178, -0.76),
			"strideB",
			V(0.52, -2.224, -0.3)
		),
		mesh(
			"el_silbon_notes",
			V(8.961, 9.034, 6.044),
			V(0.4, 0.424, -0.37),
			"orbit",
			V(0, -0.56, -0.3)
		),
	},
}

HorrorBodies.krampus = {
	size = V(13.8, 14.28, 11.4),
	body = {
		mesh("krampus_body", V(8.6, 8.33, 5.8), V(0, 0.255, 0)),
		mesh("krampus_head", V(5.03, 5.302, 3.42), V(0, 2.987, -2.21), "head", V(0, 2.639, -1.856)),
		mesh(
			"krampus_horns",
			V(7.894, 3.269, 3.036),
			V(0, 5.549, -1.82),
			"head",
			V(0, 2.639, -1.856)
		),
		mesh(
			"krampus_left_arm",
			V(3.868, 10.211, 5.09),
			V(-3.8, -2.089, -1.83),
			"strideB",
			V(-2.688, 1.967, -0.4)
		),
		mesh(
			"krampus_right_arm",
			V(5.12, 10.619, 5.53),
			V(4.4, -0.547, -2.04),
			"strideA",
			V(2.688, 1.967, -0.4)
		),
		mesh(
			"krampus_basket",
			V(4.738, 6.829, 5.15),
			V(0, 1.505, 3.15),
			"rider",
			V(0, 0.847, 1.392)
		),
		mesh(
			"krampus_left_leg",
			V(3.108, 5.46, 3.522),
			V(-1.6, -3.923, -0.86),
			"strideA",
			V(-1.12, -2.513, -0.4)
		),
		mesh(
			"krampus_right_leg",
			V(3.126, 5.491, 3.543),
			V(1.6, -3.911, -0.87),
			"strideB",
			V(1.12, -2.513, -0.4)
		),
		mesh(
			"krampus_tail",
			V(2.306, 5.167, 5.24),
			V(0.4, -1.859, 2.92),
			"tail",
			V(0, -2.065, 0.944)
		),
		mesh(
			"krampus_embers",
			V(12.016, 8.78, 11.172),
			V(0, 0.023, -0.49),
			"orbit",
			V(0, 0.175, -0.4)
		),
	},
}

HorrorBodies.teke_teke = {
	size = V(12.2, 10.88, 13.8),
	body = {
		mesh("teke_teke_body", V(4.6, 5.61, 7), V(0, -1.615, -2)),
		mesh(
			"teke_teke_skull",
			V(5.835, 9.748, 5.03),
			V(0, 0.607, -4.41),
			"head",
			V(0, 0.405, -4.2)
		),
		mesh(
			"teke_teke_back_hair",
			V(4.655, 3.269, 7.084),
			V(-0.2, 2.319, -1.02),
			"rider",
			V(0, 2.005, -3.56)
		),
		mesh(
			"teke_teke_left_arm",
			V(3.868, 7.095, 4.683),
			V(-2.8, -1.919, -4.63),
			"strideA",
			V(-1.44, -0.075, -3.56)
		),
		mesh(
			"teke_teke_right_arm",
			V(3.891, 7.137, 4.71),
			V(2.8, -1.907, -4.64),
			"strideB",
			V(1.44, -0.075, -3.56)
		),
		mesh(
			"teke_teke_mist",
			V(5.562, 6.129, 8.034),
			V(0, -2.235, 2.95),
			"tail",
			V(0, -2.155, 0.28)
		),
		mesh(
			"teke_teke_lights",
			V(10.153, 5.107, 9.324),
			V(1.2, 3.047, -1.26),
			"orbit",
			V(0, -0.555, -2.6)
		),
	},
}

HorrorBodies.skinwalker = {
	size = V(9, 13.77, 13),
	body = {
		mesh("skinwalker_body", V(3.4, 6.29, 7.4), V(0, 0.34, 0.4)),
		mesh(
			"skinwalker_skull",
			V(3.823, 4.618, 4.628),
			V(0, 2.902, -4.21),
			"head",
			V(0, 1.9, -2.616)
		),
		mesh(
			"skinwalker_antlers",
			V(9.108, 3.613, 1.822),
			V(0, 5.124, -3.02),
			"head",
			V(0, 1.9, -2.616)
		),
		mesh(
			"skinwalker_front_left_leg",
			V(2.647, 8.48, 5.497),
			V(-1.8, -2.684, -1.23),
			"strideA",
			V(-1.16, 0.624, -0.992)
		),
		mesh(
			"skinwalker_front_right_leg",
			V(2.662, 8.53, 5.53),
			V(2, -2.672, -1.24),
			"strideB",
			V(1.16, 0.624, -0.992)
		),
		mesh(
			"skinwalker_hind_left_leg",
			V(1.442, 7.529, 3.09),
			V(-1.2, -3.17, 2.75),
			"strideB",
			V(-0.812, -0.072, 2.952)
		),
		mesh(
			"skinwalker_hind_right_leg",
			V(1.45, 7.573, 3.108),
			V(1.2, -3.158, 2.74),
			"strideA",
			V(0.812, -0.072, 2.952)
		),
		mesh(
			"skinwalker_tail",
			V(1.459, 4.783, 3.126),
			V(0, -1.616, 4.93),
			"tail",
			V(0, 0.16, 3.764)
		),
	},
}

HorrorBodies.tall_stranger = {
	size = V(8.6, 13.94, 6.4),
	body = {
		mesh("tall_stranger_body", V(4.2, 9.01, 3.4), V(0, -1.105, 0.3)),
		mesh(
			"tall_stranger_skull",
			V(4.225, 4.96, 3.018),
			V(0.4, 4.517, 0.09),
			"head",
			V(0, 2.703, 0.312)
		),
		mesh(
			"tall_stranger_left_arm",
			V(2.226, 8.43, 2.226),
			V(-1.8, -1.931, 0.08),
			"strideB",
			V(-1.128, 1.763, 0.5)
		),
		mesh(
			"tall_stranger_right_arm",
			V(2.647, 6.403, 4.276),
			V(2.2, -0.899, -1.13),
			"strideA",
			V(1.128, 1.763, 0.5)
		),
		mesh(
			"tall_stranger_left_leg",
			V(1.024, 4.004, 2.253),
			V(-0.6, -4.967, -0.14),
			"strideA",
			V(-0.564, -3.877, 0.5)
		),
		mesh(
			"tall_stranger_right_leg",
			V(1.03, 4.027, 2.266),
			V(0.6, -4.955, -0.15),
			"strideB",
			V(0.564, -3.877, 0.5)
		),
		mesh(
			"tall_stranger_tail",
			V(3.937, 5.107, 1.865),
			V(0.2, -3.413, 2.24),
			"tail",
			V(0, -1.245, 1.346)
		),
		mesh(
			"tall_stranger_moths",
			V(8.544, 9.034, 4.376),
			V(0.2, 0.339, 0.03),
			"orbit",
			V(0, -0.305, 0.5)
		),
	},
}

HorrorBodies.nachtmahr = {
	size = V(13.8, 13.43, 14.6),
	body = {
		mesh("nachtmahr_body", V(3.4, 6.29, 8.2), V(0, -0.68, -0.6)),
		mesh(
			"nachtmahr_steed",
			V(1.811, 4.276, 3.823),
			V(0, 1.032, -5.41),
			"rider",
			V(0, 0.33, -3.828)
		),
		mesh(
			"nachtmahr_rider",
			V(7.894, 7.054, 3.036),
			V(0, 0.704, 0.18),
			"rider",
			V(0, -1.584, 0.348)
		),
		mesh("nachtmahr_head", V(3.461, 3.288, 2.24), V(0, 3.096, -0.43), "head", V(0, 2.418, 0)),
		mesh("nachtmahr_crown", V(6.349, 3.308, 3.482), V(0, 5.148, -0.24), "head", V(0, 2.418, 0)),
		mesh(
			"nachtmahr_left_arm",
			V(3.502, 4.728, 4.738),
			V(-3.2, 2.1, -1.25),
			"strideB",
			V(-1.74, 1.896, 0.261)
		),
		mesh(
			"nachtmahr_right_arm",
			V(5.594, 12.152, 3.522),
			V(4.2, 0.242, -0.86),
			"strideA",
			V(1.74, 1.896, 0.261)
		),
		mesh(
			"nachtmahr_cape",
			V(6.044, 5.846, 3.96),
			V(0.2, -0.256, 3.13),
			"tail",
			V(0, 2.07, 1.218)
		),
		mesh(
			"nachtmahr_front_left_leg",
			V(1.886, 5.167, 2.306),
			V(-1.2, -4.154, -1.68),
			"strideA",
			V(-0.818, -2.802, -1.914)
		),
		mesh(
			"nachtmahr_front_right_leg",
			V(1.897, 5.196, 2.319),
			V(1.2, -4.142, -1.69),
			"strideB",
			V(0.818, -2.802, -1.914)
		),
		mesh(
			"nachtmahr_hind_left_leg",
			V(1.908, 5.226, 2.332),
			V(-1.2, -4.13, 2.1),
			"strideB",
			V(-0.818, -2.802, 1.914)
		),
		mesh(
			"nachtmahr_hind_right_leg",
			V(1.919, 5.255, 2.345),
			V(1.2, -4.118, 2.09),
			"strideA",
			V(0.818, -2.802, 1.914)
		),
		mesh(
			"nachtmahr_horse_tail",
			V(1.93, 5.649, 4.931),
			V(0.2, -2.916, 4.88),
			"tail",
			V(0, -2.106, 3.132)
		),
		mesh(
			"nachtmahr_embers",
			V(10.133, 7.88, 12.289),
			V(0, -0.184, -0.13),
			"orbit",
			V(0, -1.41, 0)
		),
	},
}

return HorrorBodies
