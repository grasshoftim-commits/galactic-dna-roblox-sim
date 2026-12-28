--!strict
-- The creatures of the desert planet. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local DesertBodies: { [string]: Sculpted } = {}

DesertBodies.scarab = {
	size = V(7.8, 6.12, 7.8),
	body = {
		mesh("scarab_body", V(4.2, 3.57, 5.4), V(0, -0.935, 0.6)),
		mesh(
			"scarab_head",
			V(3.018, 2.223, 2.616),
			V(0, -0.923, -2.61),
			"head",
			V(0, -1.175, -1.6)
		),
		mesh("scarab_sun", V(4.25, 3.957, 1.417), V(0, 1.129, -2.22), "head", V(0, -1.175, -1.6)),
		mesh(
			"scarab_left_legs",
			V(2.647, 2.596, 6.719),
			V(-2.6, -1.749, 0.57),
			"skitterA",
			V(-1.62, -1.715, 0.2)
		),
		mesh(
			"scarab_right_legs",
			V(2.662, 2.611, 6.758),
			V(2.6, -1.737, 0.56),
			"skitterB",
			V(1.62, -1.715, 0.2)
		),
	},
}

DesertBodies.jerboa = {
	size = V(7, 11.22, 9.4),
	body = {
		mesh("jerboa_body", V(3, 3.57, 4.2), V(0, -2.125, -2)),
		mesh("jerboa_head", V(4.225, 2.565, 3.42), V(0, 0.437, -3.01), "head", V(0, -0.725, -2.2)),
		mesh("jerboa_ears", V(7.084, 4.645, 1.012), V(0, 3.339, -2.02), "head", V(0, -0.725, -2.2)),
		mesh(
			"jerboa_left_leg",
			V(1.425, 3.98, 4.276),
			V(-1.4, -3.619, -1.83),
			"strideA",
			V(-1.2, -2.725, -1.2)
		),
		mesh(
			"jerboa_right_leg",
			V(1.434, 4.004, 4.301),
			V(1.4, -3.607, -1.84),
			"strideB",
			V(1.2, -2.725, -1.2)
		),
		mesh("jerboa_tail", V(1.442, 8.23, 5.562), V(0, -0.365, 1.95), "tail", V(0, -2.925, -0.2)),
	},
}

DesertBodies.sand_cobra = {
	size = V(10.6, 10.88, 9.4),
	body = {
		mesh("sand_cobra_body", V(7, 8.67, 7), V(0, -1.105, 1.2)),
		mesh(
			"sand_cobra_hood",
			V(6.237, 6.328, 1.006),
			V(0, 2.137, 0.19),
			"head",
			V(0, 0.901, -0.016)
		),
		mesh(
			"sand_cobra_head",
			V(2.631, 2.925, 5.06),
			V(0, 4.019, -2.22),
			"head",
			V(0, 0.901, -0.016)
		),
		mesh(
			"sand_cobra_tail",
			V(4.276, 4.327, 2.24),
			V(3.2, -3.109, 2.77),
			"tail",
			V(2.208, -4.435, 2.744)
		),
	},
}

DesertBodies.desert_camel = {
	size = V(3.8, 10.88, 10.6),
	body = {
		mesh("desert_camel_body", V(3.8, 5.27, 5.4), V(0, 0.595, 1.8)),
		mesh(
			"desert_camel_neck_head",
			V(1.811, 2.223, 3.018),
			V(0, 4.007, -3.81),
			"head",
			V(0, -0.195, -0.836)
		),
		mesh(
			"desert_camel_neck",
			V(3.441, 7.742, 5.06),
			V(0, 1.639, -1.42),
			"head",
			V(0, -0.195, -0.836)
		),
		mesh(
			"desert_camel_front_left_leg",
			V(1.425, 5.365, 1.832),
			V(-0.8, -2.769, -0.03),
			"strideA",
			V(-0.86, -1.175, 0.196)
		),
		mesh(
			"desert_camel_front_right_leg",
			V(1.434, 5.396, 1.843),
			V(1, -2.757, -0.04),
			"strideB",
			V(0.86, -1.175, 0.196)
		),
		mesh(
			"desert_camel_hind_left_leg",
			V(1.854, 5.778, 2.266),
			V(-0.8, -2.575, 3.35),
			"strideB",
			V(-0.929, -1.089, 3.464)
		),
		mesh(
			"desert_camel_hind_right_leg",
			V(1.865, 5.812, 2.279),
			V(1, -2.563, 3.34),
			"strideA",
			V(0.929, -1.089, 3.464)
		),
		mesh(
			"desert_camel_tail",
			V(0.625, 4.074, 1.459),
			V(0, -1.021, 4.53),
			"tail",
			V(0, 0.321, 4.152)
		),
	},
}

DesertBodies.tomb_scorpion = {
	size = V(11.4, 8.67, 13.4),
	body = {
		mesh("tomb_scorpion_body", V(3.4, 2.21, 4.2), V(0, -2.72, 1)),
		mesh(
			"tomb_scorpion_head",
			V(2.616, 2.223, 2.213),
			V(0, -2.708, -1.61),
			"head",
			V(0, -2.74, -0.68)
		),
		mesh(
			"tomb_scorpion_tail",
			V(1.822, 8.086, 7.894),
			V(0, 0.364, 2.78),
			"sting",
			V(0, -2.74, 2.848)
		),
		mesh(
			"tomb_scorpion_left_claw",
			V(4.683, 1.904, 7.126),
			V(-3.2, -2.514, -3.23),
			"clawL",
			V(-1.512, -2.908, -0.512)
		),
		mesh(
			"tomb_scorpion_right_claw",
			V(4.71, 1.915, 7.168),
			V(3.4, -2.502, -3.24),
			"clawR",
			V(1.512, -2.908, -0.512)
		),
		mesh(
			"tomb_scorpion_left_legs",
			V(3.914, 2.977, 6.798),
			V(-2.6, -2.83, 1.55),
			"skitterA",
			V(-1.344, -2.908, 1.336)
		),
		mesh(
			"tomb_scorpion_right_legs",
			V(3.937, 2.994, 6.838),
			V(2.8, -2.818, 1.54),
			"skitterB",
			V(1.344, -2.908, 1.336)
		),
	},
}

DesertBodies.desert_jackal = {
	size = V(3.8, 12.41, 13.4),
	body = {
		mesh("desert_jackal_body", V(3, 3.57, 7), V(0, -1.19, 0.2)),
		mesh(
			"desert_jackal_head",
			V(2.616, 3.933, 5.835),
			V(0, 0.862, -3.81),
			"head",
			V(0, 0.08, -2)
		),
		mesh(
			"desert_jackal_ears",
			V(3.441, 3.957, 1.012),
			V(0, 4.274, -2.42),
			"head",
			V(0, 0.08, -2)
		),
		mesh(
			"desert_jackal_front_left_leg",
			V(1.425, 5.711, 1.832),
			V(-0.8, -3.364, -1.43),
			"strideA",
			V(-0.84, -1.84, -1.2)
		),
		mesh(
			"desert_jackal_front_right_leg",
			V(1.434, 5.745, 1.843),
			V(1, -3.352, -1.44),
			"strideB",
			V(0.84, -1.84, -1.2)
		),
		mesh(
			"desert_jackal_hind_left_leg",
			V(1.854, 6.129, 2.266),
			V(-0.8, -3.17, 2.75),
			"strideB",
			V(-0.88, -1.76, 2.8)
		),
		mesh(
			"desert_jackal_hind_right_leg",
			V(1.865, 6.164, 2.279),
			V(1, -3.158, 2.74),
			"strideA",
			V(0.88, -1.76, 2.8)
		),
		mesh(
			"desert_jackal_tail",
			V(1.459, 4.783, 3.96),
			V(0, -3.146, 4.73),
			"tail",
			V(0, -1.12, 3.4)
		),
	},
}

DesertBodies.mummy_warrior = {
	size = V(8.6, 10.2, 8),
	body = {
		mesh("mummy_warrior_body", V(4.2, 7.31, 5.8), V(0, -0.765, 1.1)),
		mesh(
			"mummy_warrior_head",
			V(3.42, 2.907, 4.628),
			V(0.4, 3.667, 0.29),
			"head",
			V(0, 2.381, -0.5)
		),
		mesh(
			"mummy_warrior_left_arm",
			V(3.036, 6.021, 4.25),
			V(-2.8, -0.401, -1.52),
			"strideB",
			V(-2.064, 1.865, -0.5)
		),
		mesh(
			"mummy_warrior_right_arm",
			V(2.647, 8.826, 4.683),
			V(2.8, 0.461, -1.73),
			"strideA",
			V(2.064, 1.865, -0.5)
		),
		mesh(
			"mummy_warrior_left_leg",
			V(1.843, 4.004, 2.662),
			V(-0.8, -3.097, -0.94),
			"strideA",
			V(-0.86, -2.263, -0.5)
		),
		mesh(
			"mummy_warrior_right_leg",
			V(1.854, 4.027, 2.678),
			V(1, -3.085, -0.95),
			"strideB",
			V(0.86, -2.263, -0.5)
		),
	},
}

DesertBodies.sand_worm = {
	size = V(7, 12.58, 15),
	body = {
		mesh("sand_worm_body", V(6.2, 10.37, 9), V(0, -1.105, 0)),
		mesh(
			"sand_worm_maw",
			V(7.042, 6.67, 6.64),
			V(0, 2.987, -4.21),
			"head",
			V(0, 1.699, -2.116)
		),
		mesh(
			"sand_worm_tail",
			V(2.226, 3.269, 5.06),
			V(0, -4.141, 4.98),
			"tail",
			V(0, -4.665, 3.388)
		),
	},
}

DesertBodies.nile_crocodile = {
	size = V(5.8, 4.93, 17.6),
	body = {
		mesh("nile_crocodile_body", V(4.2, 3.23, 6.2), V(0, 0, -0.5)),
		mesh(
			"nile_crocodile_skull",
			V(3.018, 2.907, 5.432),
			V(0, 1.032, -5.91),
			"head",
			V(0, -0.248, -3.252)
		),
		mesh(
			"nile_crocodile_jaws",
			V(2.226, 2.925, 5.06),
			V(0, 0.364, -6.32),
			"head",
			V(0, -0.248, -3.252)
		),
		mesh(
			"nile_crocodile_front_left_leg",
			V(1.425, 2.942, 3.054),
			V(-2, -0.984, -2.53),
			"strideA",
			V(-1.968, -0.756, -1.776)
		),
		mesh(
			"nile_crocodile_front_right_leg",
			V(1.434, 2.959, 3.072),
			V(2, -0.972, -2.54),
			"strideB",
			V(1.968, -0.756, -1.776)
		),
		mesh(
			"nile_crocodile_hind_left_leg",
			V(1.854, 2.977, 3.502),
			V(-1.8, -0.96, 0.65),
			"strideB",
			V(-1.968, -0.806, 1.176)
		),
		mesh(
			"nile_crocodile_hind_right_leg",
			V(1.865, 2.994, 3.522),
			V(2, -0.948, 0.64),
			"strideA",
			V(1.968, -0.806, 1.176)
		),
		mesh(
			"nile_crocodile_tail",
			V(3.96, 3.72, 8.544),
			V(0.6, 0.084, 4.63),
			"tail",
			V(0, -0.412, 1.996)
		),
	},
}

DesertBodies.temple_lion = {
	size = V(7.4, 9.86, 11.4),
	body = {
		mesh("temple_lion_body", V(3.8, 3.57, 5.8), V(0, -0.425, 0)),
		mesh(
			"temple_lion_mane",
			V(7.444, 7.696, 1.006),
			V(0, 1.117, -2.61),
			"head",
			V(0, 0.365, -2.184)
		),
		mesh(
			"temple_lion_head",
			V(3.846, 5.333, 3.441),
			V(0, 0.449, -4.02),
			"head",
			V(0, 0.365, -2.184)
		),
		mesh(
			"temple_lion_front_left_leg",
			V(1.832, 4.327, 2.647),
			V(-1, -2.769, -2.03),
			"strideA",
			V(-1.075, -1.886, -1.68)
		),
		mesh(
			"temple_lion_front_right_leg",
			V(1.843, 4.352, 2.662),
			V(1.2, -2.757, -2.04),
			"strideB",
			V(1.075, -1.886, -1.68)
		),
		mesh(
			"temple_lion_hind_left_leg",
			V(1.854, 4.728, 2.678),
			V(-1, -2.575, 1.75),
			"strideB",
			V(-1.008, -1.769, 2.016)
		),
		mesh(
			"temple_lion_hind_right_leg",
			V(1.865, 4.755, 2.694),
			V(1, -2.563, 1.74),
			"strideA",
			V(1.008, -1.769, 2.016)
		),
		mesh(
			"temple_lion_tail",
			V(1.459, 5.137, 3.543),
			V(0, 1.699, 3.93),
			"tail",
			V(0, 0.029, 2.688)
		),
	},
}

DesertBodies.sandstone_golem = {
	size = V(10.6, 12.07, 4.2),
	body = {
		mesh("sandstone_golem_body", V(5.4, 5.27, 3.4), V(0, -1.02, 0.4)),
		mesh(
			"sandstone_golem_head",
			V(3.018, 2.223, 3.018),
			V(0, 2.392, -0.61),
			"head",
			V(0, 1.538, -0.068)
		),
		mesh(
			"sandstone_golem_capstone",
			V(3.036, 2.581, 3.036),
			V(0, 4.784, -0.42),
			"head",
			V(0, 1.538, -0.068)
		),
		mesh(
			"sandstone_golem_left_arm",
			V(3.054, 8.826, 3.461),
			V(-3.6, -0.814, 0.17),
			"strideB",
			V(-2.964, 0.758, 0.4)
		),
		mesh(
			"sandstone_golem_right_arm",
			V(3.072, 8.878, 3.482),
			V(3.8, -0.802, 0.16),
			"strideA",
			V(2.964, 0.758, 0.4)
		),
		mesh(
			"sandstone_golem_left_leg",
			V(2.678, 2.977, 3.09),
			V(-1.2, -4.53, 0.15),
			"strideA",
			V(-1.248, -3.298, 0.4)
		),
		mesh(
			"sandstone_golem_right_leg",
			V(2.694, 2.994, 3.108),
			V(1.4, -4.518, 0.14),
			"strideB",
			V(1.248, -3.298, 0.4)
		),
	},
}

DesertBodies.sphinx = {
	size = V(7.4, 10.37, 14),
	body = {
		mesh("sphinx_body", V(5.8, 6.29, 9), V(0, -2.04, 0.9)),
		mesh(
			"sphinx_left_wing",
			V(2.213, 6.67, 5.835),
			V(-2.6, 1.372, 2.89),
			"wingL",
			V(-1.76, -0.62, 0.94)
		),
		mesh(
			"sphinx_right_wing",
			V(2.226, 6.71, 5.87),
			V(2.6, 1.384, 2.88),
			"wingR",
			V(1.76, -0.62, 0.94)
		),
		mesh("sphinx_head", V(2.647, 4.327, 3.054), V(0, 1.736, -2.33), "head", V(0, 0.98, -1.46)),
		mesh("sphinx_nemes", V(5.12, 5.745, 3.891), V(0, 2.428, -1.94), "head", V(0, 0.98, -1.46)),
		mesh(
			"sphinx_front_left_leg",
			V(1.854, 1.576, 6.386),
			V(-1.2, -3.51, -3.95),
			"strideA",
			V(-1.12, -3.82, -1.94)
		),
		mesh(
			"sphinx_front_right_leg",
			V(1.865, 1.585, 6.423),
			V(1.2, -3.498, -3.96),
			"strideB",
			V(1.12, -3.82, -1.94)
		),
		mesh(
			"sphinx_tail",
			V(2.709, 5.846, 2.709),
			V(0.8, -1.106, 5.63),
			"tail",
			V(0, -2.86, 4.78)
		),
	},
}

DesertBodies.anubis_guard = {
	size = V(9, 12.75, 5.4),
	body = {
		mesh("anubis_guard_body", V(4.6, 7.65, 3.8), V(0, -2.21, 0.8)),
		mesh(
			"anubis_guard_head",
			V(2.616, 3.591, 4.225),
			V(0, 2.222, -0.61),
			"head",
			V(0, 1.23, 0.64)
		),
		mesh(
			"anubis_guard_ears",
			V(3.036, 5.677, 1.417),
			V(0, 3.594, 0.98),
			"head",
			V(0, 1.23, 0.64)
		),
		mesh(
			"anubis_guard_left_arm",
			V(2.24, 5.019, 3.461),
			V(-2.6, -0.984, 0.17),
			"strideB",
			V(-2.08, 0.75, 0.8)
		),
		mesh(
			"anubis_guard_right_arm",
			V(3.072, 12.012, 3.482),
			V(3, -0.462, 0.16),
			"strideA",
			V(2.08, 0.75, 0.8)
		),
		mesh(
			"anubis_guard_left_leg",
			V(1.854, 4.027, 2.266),
			V(-0.8, -4.36, 0.35),
			"strideA",
			V(-0.8, -3.25, 0.8)
		),
		mesh(
			"anubis_guard_right_leg",
			V(1.865, 4.051, 2.279),
			V(1, -4.348, 0.34),
			"strideB",
			V(0.8, -3.25, 0.8)
		),
	},
}

DesertBodies.horus_falcon = {
	size = V(21.4, 11.05, 7.4),
	body = {
		mesh("horus_falcon_body", V(3.4, 4.59, 3.4), V(0, -1.7, -1)),
		mesh(
			"horus_falcon_head",
			V(2.616, 3.249, 3.42),
			V(0, 1.032, -2.01),
			"head",
			V(0, 0.31, -1.16)
		),
		mesh(
			"horus_falcon_sun",
			V(4.655, 3.613, 2.226),
			V(0, 3.764, -1.62),
			"head",
			V(0, 0.31, -1.16)
		),
		mesh(
			"horus_falcon_left_wing",
			V(10.384, 6.403, 1.018),
			V(-5.4, -1.324, -0.43),
			"wingL",
			V(-1.28, -0.33, -0.52)
		),
		mesh(
			"horus_falcon_right_wing",
			V(10.445, 6.441, 1.024),
			V(5.6, -1.312, -0.44),
			"wingR",
			V(1.28, -0.33, -0.52)
		),
		mesh(
			"horus_falcon_left_leg",
			V(1.442, 2.977, 2.678),
			V(-0.8, -4.02, -1.25),
			"strideA",
			V(-0.704, -3.37, -0.84)
		),
		mesh(
			"horus_falcon_right_leg",
			V(1.45, 2.994, 2.694),
			V(0.8, -4.008, -1.26),
			"strideB",
			V(0.704, -3.37, -0.84)
		),
		mesh(
			"horus_falcon_tail",
			V(3.96, 1.949, 3.96),
			V(0, -3.826, 1.73),
			"tail",
			V(0, -3.05, 0.44)
		),
	},
}

DesertBodies.storm_djinn = {
	size = V(10.6, 12.92, 7.2),
	body = {
		mesh("storm_djinn_body", V(4.6, 4.93, 3.4), V(0, 0.255, 0.7)),
		mesh(
			"storm_djinn_whirl",
			V(5.835, 4.96, 5.03),
			V(0, -3.983, 1.09),
			"orbit",
			V(0, -4.135, 1.02)
		),
		mesh(
			"storm_djinn_head",
			V(3.846, 3.613, 2.631),
			V(0, 2.659, -0.12),
			"head",
			V(0, 2.265, 0.38)
		),
		mesh(
			"storm_djinn_turban",
			V(3.461, 2.942, 3.461),
			V(0, 5.051, 0.07),
			"head",
			V(0, 2.265, 0.38)
		),
		mesh(
			"storm_djinn_left_arm",
			V(3.482, 4.352, 5.53),
			V(-3.4, 0.813, -0.94),
			"strideB",
			V(-2.4, 1.945, 0.7)
		),
		mesh(
			"storm_djinn_right_arm",
			V(3.502, 4.378, 5.562),
			V(3.6, 0.825, -0.95),
			"strideA",
			V(2.4, 1.945, 0.7)
		),
	},
}

DesertBodies.pharaoh_titan = {
	size = V(12.6, 13.43, 6.8),
	body = {
		mesh("pharaoh_titan_body", V(8.2, 10.37, 3.8), V(0, -1.36, -0.3)),
		mesh(
			"pharaoh_titan_cape",
			V(5.835, 8.038, 2.213),
			V(0, -2.198, 2.29),
			"tail",
			V(0, 1.658, 1.032)
		),
		mesh(
			"pharaoh_titan_head",
			V(2.631, 4.301, 2.631),
			V(0, 2.234, -1.12),
			"head",
			V(0, 1.954, -0.448)
		),
		mesh(
			"pharaoh_titan_nemes",
			V(4.683, 6.749, 3.868),
			V(0, 3.436, -0.73),
			"head",
			V(0, 1.954, -0.448)
		),
		mesh(
			"pharaoh_titan_left_arm",
			V(2.662, 8.878, 4.301),
			V(-3.6, -0.462, -1.34),
			"strideB",
			V(-2.664, 1.066, -0.3)
		),
		mesh(
			"pharaoh_titan_right_arm",
			V(3.914, 7.529, 4.326),
			V(4.4, -1.13, -1.35),
			"strideA",
			V(2.664, 1.066, -0.3)
		),
		mesh(
			"pharaoh_titan_left_leg",
			V(2.279, 4.403, 2.694),
			V(-1, -4.518, -0.76),
			"strideA",
			V(-1.036, -3.522, -0.3)
		),
		mesh(
			"pharaoh_titan_right_leg",
			V(2.292, 4.429, 2.709),
			V(1.2, -4.506, -0.77),
			"strideB",
			V(1.036, -3.522, -0.3)
		),
	},
}

DesertBodies.sun_god_ra = {
	size = V(11, 13.94, 5.2),
	body = {
		mesh("sun_god_ra_body", V(5.4, 7.99, 3.8), V(0, -2.805, 0.5)),
		mesh("sun_god_ra_sun_disc", V(11.066, 11.458, 0.604), V(0, 1.287, 2.29)),
		mesh(
			"sun_god_ra_head",
			V(2.631, 2.581, 3.441),
			V(0, 2.149, -0.52),
			"head",
			V(0, 0.955, 0.36)
		),
		mesh(
			"sun_god_ra_crown",
			V(4.276, 6.057, 2.647),
			V(0, 2.671, -0.33),
			"head",
			V(0, 0.955, 0.36)
		),
		mesh(
			"sun_god_ra_left_arm",
			V(3.072, 5.048, 4.301),
			V(-3, -1.057, -0.54),
			"strideB",
			V(-2.38, 0.395, 0.5)
		),
		mesh(
			"sun_god_ra_right_arm",
			V(3.914, 12.432, 3.914),
			V(3.2, -0.875, -0.35),
			"strideA",
			V(2.38, 0.395, 0.5)
		),
		mesh(
			"sun_god_ra_left_leg",
			V(1.865, 4.051, 2.694),
			V(-0.8, -4.943, 0.24),
			"strideA",
			V(-0.924, -4.085, 0.5)
		),
		mesh(
			"sun_god_ra_right_leg",
			V(1.876, 4.074, 2.709),
			V(1, -4.931, 0.23),
			"strideB",
			V(0.924, -4.085, 0.5)
		),
	},
}

return DesertBodies
