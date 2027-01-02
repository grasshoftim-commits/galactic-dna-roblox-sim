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
	size = V(11.105, 9.475, 13.521),
	body = {
		mesh("crawling_hand_body", V(5.4, 4.4, 9.551), V(0, 0.537, 1.985)),
		mesh(
			"crawling_hand_eye",
			V(4.2, 4.545, 3.392),
			V(0, 2.465, -1.275),
			"head",
			V(0, 0.437, -0.739)
		),
		mesh(
			"crawling_hand_left_outer_finger",
			V(2.082, 6.027, 4.24),
			V(-2.203, -1.654, -3.984),
			"skitterA",
			V(-2, -0.563, -2.439)
		),
		mesh(
			"crawling_hand_right_outer_finger",
			V(2.082, 6.027, 4.24),
			V(2.203, -1.654, -3.984),
			"skitterB",
			V(2, -0.563, -2.439)
		),
		mesh(
			"crawling_hand_left_inner_finger",
			V(1.77, 6.314, 4.911),
			V(-0.856, -1.515, -4.305),
			"skitterB",
			V(-0.75, -0.563, -2.439)
		),
		mesh(
			"crawling_hand_right_inner_finger",
			V(1.77, 6.314, 4.911),
			V(0.856, -1.515, -4.305),
			"skitterA",
			V(0.75, -0.563, -2.439)
		),
		mesh(
			"crawling_hand_left_thumb",
			V(4.05, 5.814, 3.301),
			V(-3.528, -1.83, 0.082),
			"skitterB",
			V(-2.2, -0.563, 0.861)
		),
		mesh(
			"crawling_hand_right_thumb",
			V(4.05, 5.814, 3.301),
			V(3.528, -1.83, 0.082),
			"skitterA",
			V(2.2, -0.563, 0.861)
		),
	},
}

HorrorBodies.pumpkin_imp = {
	size = V(5.76, 10.5, 6.967),
	body = {
		mesh("pumpkin_imp_body", V(3.348, 3.95, 3.076), V(0, -1.925, -0.621)),
		mesh(
			"pumpkin_imp_head",
			V(5.76, 5.18, 4.462),
			V(0, 2.66, -1.252),
			"head",
			V(0, -0.05, -0.621)
		),
		mesh(
			"pumpkin_imp_left_arm",
			V(1.678, 5.789, 2.461),
			V(-2.03, -2.228, -1.122),
			"strideB",
			V(-1.753, -0.225, -0.621)
		),
		mesh(
			"pumpkin_imp_right_arm",
			V(1.678, 5.789, 2.461),
			V(2.03, -2.228, -1.122),
			"strideA",
			V(1.753, -0.225, -0.621)
		),
		mesh(
			"pumpkin_imp_left_leg",
			V(1.987, 2.937, 3.099),
			V(-0.918, -3.766, -1.229),
			"strideA",
			V(-0.85, -2.55, -0.621)
		),
		mesh(
			"pumpkin_imp_right_leg",
			V(1.987, 2.937, 3.099),
			V(0.918, -3.766, -1.229),
			"strideB",
			V(0.85, -2.55, -0.621)
		),
		mesh(
			"pumpkin_imp_tail",
			V(0.68, 3.703, 3.387),
			V(0, -1.211, 1.79),
			"tail",
			V(0, -2.25, 0.279)
		),
	},
}

HorrorBodies.creepy_doll = {
	size = V(6.475, 11.644, 4.829),
	body = {
		mesh("creepy_doll_body", V(4.4, 4.83, 4.038), V(0, -1.727, 0.379)),
		mesh(
			"creepy_doll_head",
			V(4.687, 6.712, 4.829),
			V(0, 0.707, 0),
			"head",
			V(0, 0.588, 0.282)
		),
		mesh(
			"creepy_doll_left_arm",
			V(1.592, 5.525, 2.549),
			V(-2.013, -1.379, -0.182),
			"strideB",
			V(-1.725, 0.385, 0.282)
		),
		mesh(
			"creepy_doll_right_arm",
			V(1.592, 4.565, 3.479),
			V(2.013, -0.898, -0.647),
			"strideA",
			V(1.725, 0.385, 0.282)
		),
		mesh(
			"creepy_doll_left_leg",
			V(1.8, 3.779, 2.05),
			V(-0.864, -3.932, 0.157),
			"strideA",
			V(-0.8, -2.312, 0.282)
		),
		mesh(
			"creepy_doll_right_leg",
			V(1.8, 3.779, 2.05),
			V(0.864, -3.932, 0.157),
			"strideB",
			V(0.8, -2.312, 0.282)
		),
		mesh(
			"creepy_doll_bows",
			V(6.475, 2.394, 1.108),
			V(0, 4.625, 0.257),
			"head",
			V(0, 0.588, 0.282)
		),
	},
}

HorrorBodies.mimic_chest = {
	size = V(12.44, 10.852, 8.122),
	body = {
		mesh("mimic_chest_body", V(8.3, 5.8, 5.8), V(0, -1.226, 0.439)),
		mesh("mimic_chest_lid", V(8, 5.012, 5.959), V(0, 2.92, 1.082), "head", V(0, 0.474, 3.039)),
		mesh(
			"mimic_chest_front_left_leg",
			V(1.76, 2.683, 3.205),
			V(-2.8, -4.072, -1.058),
			"strideA",
			V(-2.8, -3.126, -0.561)
		),
		mesh(
			"mimic_chest_front_right_leg",
			V(1.76, 2.683, 3.205),
			V(2.8, -4.072, -1.058),
			"strideB",
			V(2.8, -3.126, -0.561)
		),
		mesh(
			"mimic_chest_hind_left_leg",
			V(1.76, 2.878, 3.031),
			V(-2.8, -3.974, 1.95),
			"strideB",
			V(-2.8, -3.126, 2.239)
		),
		mesh(
			"mimic_chest_hind_right_leg",
			V(1.76, 2.878, 3.031),
			V(2.8, -3.974, 1.95),
			"strideA",
			V(2.8, -3.126, 2.239)
		),
		mesh(
			"mimic_chest_left_arm",
			V(2.433, 1.795, 4.918),
			V(-5.004, -1.223, -1.602),
			"clawL",
			V(-4, -1.126, 0.339)
		),
		mesh(
			"mimic_chest_right_arm",
			V(2.433, 1.795, 4.918),
			V(5.004, -1.223, -1.602),
			"clawR",
			V(4, -1.126, 0.339)
		),
	},
}

HorrorBodies.scarecrow = {
	size = V(14.8, 13.524, 9.644),
	body = {
		mesh("scarecrow_body", V(3.705, 4.55, 3.332), V(0, -1.526, -2.078)),
		mesh(
			"scarecrow_head",
			V(4.6, 3.675, 3.331),
			V(0, 2.011, -2.644),
			"head",
			V(0, 0.649, -2.078)
		),
		mesh(
			"scarecrow_left_arm",
			V(6.019, 2.6, 1.7),
			V(-4.39, 0.549, -2.178),
			"strideB",
			V(-1.7, 0.149, -2.078)
		),
		mesh(
			"scarecrow_left_leg",
			V(2.395, 4.313, 2.509),
			V(-0.9, -4.605, -2.135),
			"strideA",
			V(-0.85, -2.751, -2.078)
		),
		mesh(
			"scarecrow_right_leg",
			V(2.395, 4.313, 2.509),
			V(0.9, -4.605, -2.135),
			"strideB",
			V(0.85, -2.751, -2.078)
		),
		mesh(
			"scarecrow_right_arm",
			V(6.019, 2.6, 1.7),
			V(4.39, 0.549, -2.178),
			"strideA",
			V(1.7, 0.149, -2.078)
		),
		mesh(
			"scarecrow_hat",
			V(5.25, 3.308, 4.988),
			V(0, 5.108, -2.328),
			"head",
			V(0, 0.649, -2.078)
		),
		mesh(
			"scarecrow_crow",
			V(3.9, 1.483, 4.6),
			V(0.05, 4.808, 2.522),
			"orbit",
			V(0, 4.449, -2.078)
		),
	},
}

HorrorBodies.zombie = {
	size = V(7.186, 12.144, 8.556),
	body = {
		mesh("zombie_body", V(3.92, 4.338, 2.877), V(0, 0.104, 2.839)),
		mesh("zombie_head", V(4.227, 4.659, 3.506), V(0, 3.743, 1.51), "head", V(0, 2.042, 2.535)),
		mesh("zombie_jaws", V(2.297, 1.031, 1.714), V(0, 2.271, 1.106), "head", V(0, 3.592, 3.261)),
		mesh(
			"zombie_left_arm",
			V(2.01, 2.752, 8.265),
			V(-2.477, 1.6, -0.145),
			"strideB",
			V(-2.374, 1.79, 3.036)
		),
		mesh(
			"zombie_right_arm",
			V(1.995, 3.788, 7.881),
			V(2.596, 1.082, 0.046),
			"strideA",
			V(2.374, 1.79, 3.036)
		),
		mesh(
			"zombie_left_leg",
			V(2.468, 4.856, 2.81),
			V(-1.026, -3.644, 2.827),
			"strideA",
			V(-0.95, -1.558, 3.036)
		),
		mesh(
			"zombie_right_leg",
			V(2.468, 4.856, 2.81),
			V(1.026, -3.644, 2.827),
			"strideB",
			V(0.95, -1.558, 3.036)
		),
	},
}

HorrorBodies.horror_clown = {
	size = V(8.707, 13.854, 6.719),
	body = {
		mesh("horror_clown_body", V(4.6, 4.563, 4.2), V(0, -0.581, 1.259)),
		mesh(
			"horror_clown_head",
			V(6.24, 5.93, 3.617),
			V(0, 3.962, 0.723),
			"head",
			V(0, 1.487, 1.359)
		),
		mesh(
			"horror_clown_left_arm",
			V(2.311, 5.785, 4.918),
			V(-2.887, -0.144, 0.115),
			"strideB",
			V(-2.513, 1.214, 1.359)
		),
		mesh(
			"horror_clown_right_arm",
			V(2.311, 7.565, 3.644),
			V(2.887, -1.034, 0.752),
			"strideA",
			V(2.513, 1.214, 1.359)
		),
		mesh(
			"horror_clown_left_leg",
			V(2.468, 4.856, 3.157),
			V(-1.08, -4.499, 0.978),
			"strideA",
			V(-1, -2.413, 1.359)
		),
		mesh(
			"horror_clown_right_leg",
			V(2.468, 4.856, 3.157),
			V(1.08, -4.499, 0.978),
			"strideB",
			V(1, -2.413, 1.359)
		),
	},
}

HorrorBodies.weeping_lady = {
	size = V(7.474, 12.385, 9.345),
	body = {
		mesh("weeping_lady_body", V(5.119, 8.3, 4.675), V(0, -2.043, 0.973)),
		mesh(
			"weeping_lady_head",
			V(4.022, 5.178, 3.607),
			V(0, 2.504, 0.468),
			"head",
			V(0, 2.008, 0.773)
		),
		mesh(
			"weeping_lady_left_arm",
			V(1.672, 3.874, 6.182),
			V(-2.103, 0.748, -1.582),
			"strideB",
			V(-1.775, 1.784, 0.773)
		),
		mesh(
			"weeping_lady_right_arm",
			V(1.672, 3.874, 6.182),
			V(2.103, 0.748, -1.582),
			"strideA",
			V(1.775, 1.784, 0.773)
		),
		mesh(
			"weeping_lady_tiara",
			V(3.29, 1.404, 3.174),
			V(0, 5.491, 0.357),
			"head",
			V(0, 3.695, 0.473)
		),
		mesh(
			"weeping_lady_veil",
			V(5.025, 8.455, 3.281),
			V(0, 0.923, 2.532),
			"tail",
			V(0, 4.595, 1.573)
		),
		mesh(
			"weeping_lady_tears",
			V(7.474, 2.12, 7.131),
			V(0, -0.553, 1.107),
			"orbit",
			V(0, -1.293, 0.773)
		),
	},
}

HorrorBodies.mothman = {
	size = V(15.262, 13.185, 6.532),
	body = {
		mesh("mothman_body", V(4.185, 5.206, 3.6), V(0, -0.139, -0.831)),
		mesh(
			"mothman_head",
			V(4.154, 3.894, 3.615),
			V(0, 2.634, -1.458),
			"head",
			V(0, 1.208, -0.631)
		),
		mesh(
			"mothman_left_arm",
			V(1.697, 6.513, 2.614),
			V(-2.305, -1.354, -1.172),
			"strideB",
			V(-1.986, 0.962, -0.631)
		),
		mesh(
			"mothman_right_arm",
			V(1.697, 6.513, 2.614),
			V(2.305, -1.354, -1.172),
			"strideA",
			V(1.986, 0.962, -0.631)
		),
		mesh(
			"mothman_left_leg",
			V(1.93, 4.599, 3.013),
			V(-1.026, -4.278, -1.218),
			"strideA",
			V(-0.95, -2.293, -0.631)
		),
		mesh(
			"mothman_right_leg",
			V(1.93, 4.599, 3.013),
			V(1.026, -4.278, -1.218),
			"strideB",
			V(0.95, -2.293, -0.631)
		),
		mesh(
			"mothman_feelers",
			V(4.5, 2.707, 0.489),
			V(0, 5.239, -1.396),
			"head",
			V(0, 1.908, -0.631)
		),
		mesh(
			"mothman_left_wing",
			V(6.874, 4.989, 2.203),
			V(-3.997, 2.708, 0.879),
			"wingL",
			V(-1, 0.808, 0.269)
		),
		mesh(
			"mothman_right_wing",
			V(6.874, 4.989, 2.203),
			V(3.997, 2.708, 0.879),
			"wingR",
			V(1, 0.808, 0.269)
		),
	},
}

HorrorBodies.haunted_piano = {
	size = V(11.72, 11.732, 11.72),
	body = {
		mesh("haunted_piano_body", V(9.14, 4.4, 5.7), V(0, -1.366, -0.35)),
		mesh(
			"haunted_piano_lid",
			V(11.293, 4.926, 4.109),
			V(0, 2.71, 0.706),
			"head",
			V(0, 0.734, 2)
		),
		mesh(
			"haunted_piano_left_candle",
			V(1.812, 3.942, 1.5),
			V(-4.844, 0.463, -3),
			"wingL",
			V(-3.9, -0.866, -2.6)
		),
		mesh(
			"haunted_piano_right_candle",
			V(1.812, 3.942, 1.5),
			V(4.844, 0.463, -3),
			"wingR",
			V(3.9, -0.866, -2.6)
		),
		mesh(
			"haunted_piano_front_left_leg",
			V(1.93, 3.259, 3.52),
			V(-3.1, -4.222, -2.133),
			"strideA",
			V(-3.1, -3.066, -1.6)
		),
		mesh(
			"haunted_piano_front_right_leg",
			V(1.93, 3.259, 3.52),
			V(3.1, -4.222, -2.133),
			"strideB",
			V(3.1, -3.066, -1.6)
		),
		mesh(
			"haunted_piano_hind_left_leg",
			V(1.93, 3.471, 3.317),
			V(-3.1, -4.116, 1.202),
			"strideB",
			V(-3.1, -3.066, 1.5)
		),
		mesh(
			"haunted_piano_hind_right_leg",
			V(1.93, 3.471, 3.317),
			V(3.1, -4.116, 1.202),
			"strideA",
			V(3.1, -3.066, 1.5)
		),
		mesh("haunted_piano_notes", V(11.72, 2.892, 11.72), V(0, 4.42, 0), "orbit", V(0, 3.334, 0)),
	},
}

HorrorBodies.werewolf = {
	size = V(9.606, 13.859, 12.011),
	body = {
		mesh("werewolf_body", V(4.9, 6.272, 4.828), V(0, 0.437, 0.176)),
		mesh(
			"werewolf_head",
			V(4.768, 5.421, 6.383),
			V(0, 2.611, -2.814),
			"head",
			V(0, 2.07, -0.774)
		),
		mesh(
			"werewolf_jaws",
			V(1.964, 1.219, 3.147),
			V(0, 2.191, -3.743),
			"head",
			V(0, 3.543, -0.848)
		),
		mesh(
			"werewolf_left_arm",
			V(2.741, 9.17, 5.553),
			V(-3.433, -0.911, -1.044),
			"strideB",
			V(-2.984, 1.776, 0.242)
		),
		mesh(
			"werewolf_right_arm",
			V(2.741, 9.734, 4.748),
			V(3.433, -1.192, -0.642),
			"strideA",
			V(2.984, 1.776, 0.242)
		),
		mesh(
			"werewolf_left_leg",
			V(2.697, 5.145, 4.222),
			V(-1.242, -4.334, -0.612),
			"strideA",
			V(-1.15, -2.13, 0.242)
		),
		mesh(
			"werewolf_right_leg",
			V(2.697, 5.145, 4.222),
			V(1.242, -4.334, -0.612),
			"strideB",
			V(1.15, -2.13, 0.242)
		),
		mesh(
			"werewolf_ears",
			V(3.3, 2.551, 0.92),
			V(0, 5.654, -1.713),
			"head",
			V(0, 3.543, -2.274)
		),
		mesh(
			"werewolf_tail",
			V(1.406, 3.322, 4.986),
			V(0, -1.273, 3.512),
			"tail",
			V(0, -1.93, 1.242)
		),
	},
}

HorrorBodies.witch_hut = {
	size = V(8.064, 14.523, 7.048),
	body = {
		mesh("witch_hut_body", V(6.551, 6.251, 5.38), V(0, -2.233, 0.136)),
		mesh(
			"witch_hut_roof",
			V(8.064, 7.436, 7.016),
			V(0, 3.544, -0.016),
			"head",
			V(0, 0.142, 0.476)
		),
		mesh(
			"witch_hut_left_leg",
			V(3.427, 3.932, 4.12),
			V(-1.45, -5.296, -0.006),
			"strideA",
			V(-1.4, -3.758, 0.476)
		),
		mesh(
			"witch_hut_right_leg",
			V(3.427, 3.932, 4.12),
			V(1.45, -5.296, -0.006),
			"strideB",
			V(1.4, -3.758, 0.476)
		),
		mesh(
			"witch_hut_broom",
			V(3.281, 6.636, 0.806),
			V(2.159, -2.94, 3.121),
			"tail",
			V(1.5, -2.258, 2.676)
		),
	},
}

HorrorBodies.pumpkin_rider = {
	size = V(11.395, 14.386, 16.493),
	body = {
		mesh("pumpkin_rider_body", V(5.233, 3.082, 8.629), V(0, -0.247, -0.165)),
		mesh(
			"pumpkin_rider_rider",
			V(4.769, 6.362, 3.008),
			V(0, 0.866, 0.602),
			"rider",
			V(0, 1.087, 1.112)
		),
		mesh(
			"pumpkin_rider_neck_flame",
			V(1.84, 2.96, 1.76),
			V(0, 5.127, 1.112),
			"head",
			V(0, 3.967, 1.112)
		),
		mesh(
			"pumpkin_rider_left_arm",
			V(1.672, 3.662, 4.396),
			V(-2.251, 3.062, -0.179),
			"strideB",
			V(-1.988, 3.765, 1.112)
		),
		mesh(
			"pumpkin_rider_right_arm",
			V(3.533, 1.919, 5.276),
			V(3.228, 3.942, -0.618),
			"strideA",
			V(1.988, 3.765, 1.112)
		),
		mesh(
			"pumpkin_rider_cape",
			V(3.425, 4.085, 1.512),
			V(0, 1.85, 2.797),
			"tail",
			V(0, 3.807, 2.152)
		),
		mesh(
			"pumpkin_rider_head",
			V(3.136, 4.878, 6.618),
			V(0, 1.699, -4.938),
			"head",
			V(0, 0.337, -2.83)
		),
		mesh(
			"pumpkin_rider_jaws",
			V(1.573, 0.846, 2.789),
			V(0, 1.917, -6.508),
			"head",
			V(0, 3.007, -4.13)
		),
		mesh(
			"pumpkin_rider_front_left_leg",
			V(1.916, 7.584, 2.787),
			V(-1.334, -3.401, -2.58),
			"strideA",
			V(-1.334, -0.593, -2.596)
		),
		mesh(
			"pumpkin_rider_front_right_leg",
			V(1.916, 7.584, 2.787),
			V(1.334, -3.401, -2.58),
			"strideB",
			V(1.334, -0.593, -2.596)
		),
		mesh(
			"pumpkin_rider_hind_left_leg",
			V(1.916, 7.711, 3.066),
			V(-1.334, -3.337, 2.712),
			"strideB",
			V(-1.334, -0.593, 2.786)
		),
		mesh(
			"pumpkin_rider_hind_right_leg",
			V(1.916, 7.711, 3.066),
			V(1.334, -3.337, 2.712),
			"strideA",
			V(1.334, -0.593, 2.786)
		),
		mesh(
			"pumpkin_rider_horse_tail",
			V(2.4, 3.494, 4.438),
			V(0, -0.653, 6.028),
			"tail",
			V(0, 0.207, 4.012)
		),
		mesh(
			"pumpkin_rider_ears",
			V(2.426, 1.355, 0.502),
			V(0, 4.417, -5.083),
			"head",
			V(0, 3.007, -5.188)
		),
		mesh(
			"pumpkin_rider_mane",
			V(0.7, 5.235, 6.8),
			V(0, 2.79, -3.688),
			"head",
			V(0, 0.607, -2.988)
		),
	},
}

HorrorBodies.lighthouse_beast = {
	size = V(10.4, 16.807, 5.472),
	body = {
		mesh("lighthouse_beast_body", V(5.164, 8.55, 5.472), V(0, -1.622, 0)),
		mesh("lighthouse_beast_lamp", V(5.2, 6, 4.4), V(0, 5.403, 0), "head", V(0, 2.403, 0)),
		mesh("lighthouse_beast_beam", V(10.4, 2.5, 1.8), V(0, 4.103, 0), "orbit", V(0, 4.103, 0)),
		mesh(
			"lighthouse_beast_left_arm",
			V(3.305, 7.95, 2.778),
			V(-3.075, -2.922, -0.511),
			"strideB",
			V(-1.9, 0.203, 0)
		),
		mesh(
			"lighthouse_beast_right_arm",
			V(3.305, 7.95, 2.778),
			V(3.075, -2.922, -0.511),
			"strideA",
			V(1.9, 0.203, 0)
		),
		mesh(
			"lighthouse_beast_left_leg",
			V(3.613, 3.561, 3.942),
			V(-1.35, -6.623, -0.165),
			"strideA",
			V(-1.2, -5.197, 0)
		),
		mesh(
			"lighthouse_beast_right_leg",
			V(3.613, 3.561, 3.942),
			V(1.35, -6.623, -0.165),
			"strideB",
			V(1.2, -5.197, 0)
		),
	},
}

HorrorBodies.bogeyman = {
	size = V(11.898, 14.588, 14.234),
	body = {
		mesh("bogeyman_body", V(6.085, 11.173, 6.658), V(0, -1.707, -0.789)),
		mesh(
			"bogeyman_head",
			V(5.329, 6.575, 6.65),
			V(0, 4.006, -2.251),
			"head",
			V(0, 2.206, -1.951)
		),
		mesh(
			"bogeyman_left_arm",
			V(3.585, 9.772, 6.635),
			V(-4.157, -0.591, -2.712),
			"strideB",
			V(-3.523, 1.87, -1.283)
		),
		mesh(
			"bogeyman_right_arm",
			V(3.585, 10.732, 5.384),
			V(4.157, -1.071, -2.086),
			"strideA",
			V(3.523, 1.87, -1.283)
		),
		mesh(
			"bogeyman_eyes",
			V(11.668, 1.305, 11.668),
			V(0, -0.271, -1.283),
			"orbit",
			V(0, -0.694, -1.283)
		),
		mesh("bogeyman_tail", V(4, 2.303, 6.525), V(0, -5.837, 3.855), "tail", V(0, -4.994, 1.117)),
	},
}

HorrorBodies.el_silbon = {
	size = V(9.772, 14.087, 11.452),
	body = {
		mesh("el_silbon_body", V(3.43, 4.445, 2.461), V(0, 0.31, 0.636)),
		mesh(
			"el_silbon_head",
			V(3.967, 3.863, 3.07),
			V(0, 3.773, -0.311),
			"head",
			V(0, 2.366, 0.509)
		),
		mesh(
			"el_silbon_left_arm",
			V(1.923, 8.454, 3.075),
			V(-2.468, -1.136, 0.107),
			"strideB",
			V(-2.036, 2.1, 0.84)
		),
		mesh(
			"el_silbon_right_arm",
			V(1.923, 4.09, 7.37),
			V(2.468, 1.046, -2.041),
			"strideA",
			V(2.036, 2.1, 0.84)
		),
		mesh(
			"el_silbon_left_leg",
			V(1.742, 5.981, 1.984),
			V(-0.918, -4.053, 0.723),
			"strideA",
			V(-0.85, -1.434, 0.84)
		),
		mesh(
			"el_silbon_right_leg",
			V(1.742, 5.981, 1.984),
			V(0.918, -4.053, 0.723),
			"strideB",
			V(0.85, -1.434, 0.84)
		),
		mesh(
			"el_silbon_hat",
			V(6.075, 2.155, 5.771),
			V(0, 5.966, 0.009),
			"head",
			V(0, 2.366, 0.84)
		),
		mesh("el_silbon_sack", V(3.9, 6.185, 3.149), V(0, 0.923, 3.066), "tail", V(0, 1.966, 1.84)),
		mesh(
			"el_silbon_notes",
			V(9.772, 3.101, 9.772),
			V(0, 2.621, 0.84),
			"orbit",
			V(0, 1.466, 0.84)
		),
	},
}

HorrorBodies.krampus = {
	size = V(10.937, 16.265, 11.38),
	body = {
		mesh("krampus_body", V(5.684, 6.961, 4.273), V(0, -1.872, -1.042)),
		mesh(
			"krampus_head",
			V(4.091, 6.538, 4.881),
			V(0, 2.499, -3.25),
			"head",
			V(0, 1.368, -1.437)
		),
		mesh(
			"krampus_jaws",
			V(2.052, 1.403, 2.246),
			V(0, 1.716, -3.449),
			"head",
			V(0, 2.868, -1.057)
		),
		mesh(
			"krampus_left_arm",
			V(3.007, 10.172, 4.538),
			V(-3.9, -2.068, -1.678),
			"strideB",
			V(-3.45, 1.046, -0.956)
		),
		mesh(
			"krampus_right_arm",
			V(3.007, 10.172, 4.538),
			V(3.9, -2.068, -1.678),
			"strideA",
			V(3.45, 1.046, -0.956)
		),
		mesh(
			"krampus_left_leg",
			V(3.048, 5.285, 3.387),
			V(-1.404, -5.49, -1.194),
			"strideA",
			V(-1.3, -3.233, -0.956)
		),
		mesh(
			"krampus_right_leg",
			V(3.048, 5.285, 3.387),
			V(1.404, -5.49, -1.194),
			"strideB",
			V(1.3, -3.233, -0.956)
		),
		mesh(
			"krampus_ears",
			V(5.415, 0.896, 0.734),
			V(0, 3.49, -2.054),
			"head",
			V(0, 2.868, -2.437)
		),
		mesh(
			"krampus_horns",
			V(5.919, 3.549, 3.094),
			V(0, 3.507, -1.415),
			"head",
			V(0, 2.868, -2.437)
		),
		mesh(
			"krampus_small_horns",
			V(4.028, 4.432, 1.403),
			V(0, 5.916, -2.298),
			"head",
			V(0, 2.868, -2.437)
		),
		mesh(
			"krampus_basket",
			V(4.1, 4.436, 3.1),
			V(0, 0.049, 1.744),
			"rider",
			V(0, -0.133, 0.644)
		),
		mesh(
			"krampus_tail",
			V(1.14, 2.45, 5.642),
			V(0, -3.829, 2.869),
			"tail",
			V(0, -3.133, 0.344)
		),
		mesh(
			"krampus_embers",
			V(10.937, 2.525, 10.402),
			V(0, -2.095, -0.407),
			"orbit",
			V(0, -3.133, -0.956)
		),
	},
}

HorrorBodies.teke_teke = {
	size = V(11.2, 9.8, 14.8),
	body = {
		mesh("teke_teke_body", V(3.7, 3.813, 6.28), V(0, -0.048, -1.76)),
		mesh(
			"teke_teke_head",
			V(4.786, 5.945, 4.226),
			V(0, 1.332, -5.196),
			"head",
			V(0, 1.1, -3.7)
		),
		mesh(
			"teke_teke_back_hair",
			V(4.4, 2.151, 5.997),
			V(0, 2.275, -0.798),
			"rider",
			V(0, 3.1, -3.3)
		),
		mesh(
			"teke_teke_left_arm",
			V(3.416, 6.925, 3.796),
			V(-3.072, -1.425, -4.402),
			"strideA",
			V(-1.8, 1, -3.4)
		),
		mesh(
			"teke_teke_right_arm",
			V(3.416, 6.925, 3.796),
			V(3.072, -1.425, -4.402),
			"strideB",
			V(1.8, 1, -3.4)
		),
		mesh("teke_teke_mist", V(3.2, 3.068, 6.862), V(0, -0.834, 3.969), "tail", V(0, -0.9, 0.7)),
		mesh("teke_teke_lights", V(11.2, 2.7, 11.2), V(0, 3.55, -1.8), "orbit", V(0, 2.6, -1.8)),
	},
}

HorrorBodies.skinwalker = {
	size = V(7.02, 15.306, 16.046),
	body = {
		mesh("skinwalker_body", V(4.292, 5.847, 8.629), V(0, -0.38, 0.871)),
		mesh(
			"skinwalker_head",
			V(4.163, 4.88, 7.189),
			V(0, 0.947, -4.429),
			"head",
			V(0, -0.223, -1.793)
		),
		mesh(
			"skinwalker_jaws",
			V(1.411, 1.066, 3.274),
			V(0, 0.571, -5.901),
			"head",
			V(0, 1.747, -3.109)
		),
		mesh(
			"skinwalker_front_left_leg",
			V(1.76, 7.567, 3.8),
			V(-1.288, -3.857, -1.759),
			"strideA",
			V(-1.288, -1.053, -1.559)
		),
		mesh(
			"skinwalker_front_right_leg",
			V(1.76, 7.567, 3.8),
			V(1.288, -3.857, -1.759),
			"strideB",
			V(1.288, -1.053, -1.559)
		),
		mesh(
			"skinwalker_hind_left_leg",
			V(1.76, 7.676, 3.555),
			V(-1.288, -3.803, 4.046),
			"strideB",
			V(-1.288, -1.053, 3.823)
		),
		mesh(
			"skinwalker_hind_right_leg",
			V(1.76, 7.676, 3.555),
			V(1.288, -3.803, 4.046),
			"strideA",
			V(1.288, -1.053, 3.823)
		),
		mesh(
			"skinwalker_tail",
			V(1.15, 3.697, 3.357),
			V(0, -1.962, 6.344),
			"tail",
			V(0, -0.453, 4.949)
		),
		mesh(
			"skinwalker_antlers",
			V(7.02, 5.019, 1.256),
			V(0, 5.144, -4.061),
			"head",
			V(0, 1.747, -4.351)
		),
	},
}

HorrorBodies.tall_stranger = {
	size = V(9.43, 16.929, 9.506),
	body = {
		mesh("tall_stranger_body", V(4.047, 8.96, 3.845), V(0, -1.635, 0.153)),
		mesh(
			"tall_stranger_head",
			V(2.86, 5.005, 2.925),
			V(0, 3.558, -0.244),
			"head",
			V(0, 2.745, 0.153)
		),
		mesh(
			"tall_stranger_left_arm",
			V(2.107, 7.477, 5.838),
			V(-2.544, -0.156, -1.834),
			"strideB",
			V(-2.053, 2.423, 0.153)
		),
		mesh(
			"tall_stranger_right_arm",
			V(2.107, 9.65, 3.466),
			V(2.544, -1.242, -0.649),
			"strideA",
			V(2.053, 2.423, 0.153)
		),
		mesh(
			"tall_stranger_left_leg",
			V(1.8, 7.038, 2.05),
			V(-0.918, -4.946, 0.028),
			"strideA",
			V(-0.85, -1.855, 0.153)
		),
		mesh(
			"tall_stranger_right_leg",
			V(1.8, 7.038, 2.05),
			V(0.918, -4.946, 0.028),
			"strideB",
			V(0.85, -1.855, 0.153)
		),
		mesh(
			"tall_stranger_hat",
			V(4.55, 2.833, 4.323),
			V(0, 7.048, -0.147),
			"head",
			V(0, 2.945, 0.153)
		),
		mesh(
			"tall_stranger_tail",
			V(3.817, 8.633, 1.53),
			V(0, -2.238, 1.788),
			"tail",
			V(0, 2.145, 1.153)
		),
		mesh(
			"tall_stranger_moths",
			V(9.43, 2.369, 8.968),
			V(0, 1.028, 0.269),
			"orbit",
			V(0, 0.545, 0.153)
		),
	},
}

HorrorBodies.nachtmahr = {
	size = V(11.518, 15.848, 16.493),
	body = {
		mesh("nachtmahr_body", V(5.558, 3.082, 8.629), V(0, -0.978, -0.165)),
		mesh(
			"nachtmahr_rider",
			V(4.869, 7.078, 3.25),
			V(0, 0.493, 0.723),
			"rider",
			V(0, 0.424, 1.112)
		),
		mesh(
			"nachtmahr_rider_head",
			V(3.24, 2.863, 2.744),
			V(0, 4.869, 0.305),
			"head",
			V(0, 3.944, 1.112)
		),
		mesh(
			"nachtmahr_rider_jaws",
			V(1.67, 0.979, 1.427),
			V(0, 4.163, -0.034),
			"head",
			V(0, 5.132, 1.677)
		),
		mesh(
			"nachtmahr_left_arm",
			V(2.484, 4.761, 5.39),
			V(-2.898, 3.095, -0.183),
			"strideB",
			V(-2.499, 3.698, 1.112)
		),
		mesh(
			"nachtmahr_right_arm",
			V(2.484, 3.791, 6.117),
			V(2.898, 3.58, -0.547),
			"strideA",
			V(2.499, 3.698, 1.112)
		),
		mesh(
			"nachtmahr_crown",
			V(2.825, 1.948, 2.793),
			V(0, 6.95, 0.483),
			"head",
			V(0, 5.132, 0.584)
		),
		mesh(
			"nachtmahr_cape",
			V(4.521, 5.373, 1.667),
			V(0, 1.175, 3.139),
			"tail",
			V(0, 3.768, 2.432)
		),
		mesh(
			"nachtmahr_head",
			V(3.136, 6.847, 6.618),
			V(0, 1.952, -4.938),
			"head",
			V(0, -0.394, -2.83)
		),
		mesh(
			"nachtmahr_jaws",
			V(1.573, 0.846, 2.789),
			V(0, 1.186, -6.508),
			"head",
			V(0, 2.276, -4.13)
		),
		mesh(
			"nachtmahr_front_left_leg",
			V(1.916, 7.584, 2.787),
			V(-1.334, -4.132, -2.58),
			"strideA",
			V(-1.334, -1.324, -2.596)
		),
		mesh(
			"nachtmahr_front_right_leg",
			V(1.916, 7.584, 2.787),
			V(1.334, -4.132, -2.58),
			"strideB",
			V(1.334, -1.324, -2.596)
		),
		mesh(
			"nachtmahr_hind_left_leg",
			V(1.916, 7.711, 3.066),
			V(-1.334, -4.068, 2.712),
			"strideB",
			V(-1.334, -1.324, 2.786)
		),
		mesh(
			"nachtmahr_hind_right_leg",
			V(1.916, 7.711, 3.066),
			V(1.334, -4.068, 2.712),
			"strideA",
			V(1.334, -1.324, 2.786)
		),
		mesh(
			"nachtmahr_horse_tail",
			V(2.4, 3.494, 4.438),
			V(0, -1.384, 6.028),
			"tail",
			V(0, -0.524, 4.012)
		),
		mesh(
			"nachtmahr_ears",
			V(2.426, 1.355, 0.502),
			V(0, 3.686, -5.083),
			"head",
			V(0, 2.276, -5.188)
		),
		mesh(
			"nachtmahr_mane",
			V(0.7, 5.235, 6.8),
			V(0, 2.059, -3.688),
			"head",
			V(0, -0.124, -2.988)
		),
		mesh(
			"nachtmahr_embers",
			V(11.518, 2.87, 10.14),
			V(0, 1.241, 1.793),
			"orbit",
			V(0, 0.076, 0.212)
		),
	},
}

return HorrorBodies
