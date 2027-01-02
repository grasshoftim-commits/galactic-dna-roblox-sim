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
	size = V(10.6, 7.8, 8.597),
	body = {
		mesh("scarab_body", V(5, 3.52, 5.901), V(0, -0.34, 0.93)),
		mesh(
			"scarab_head",
			V(4.535, 5.588, 2.785),
			V(0, 1.106, -2.906),
			"head",
			V(0, -0.6, -1.801)
		),
		mesh("scarab_sun", V(2.473, 2.6, 0.6), V(0, 2, -2.601), "head", V(0, 0.4, -2.401)),
		mesh(
			"scarab_front_left_leg",
			V(3.322, 5.208, 2.598),
			V(-3.243, -1.296, -2.203),
			"skitterA",
			V(-2, -1.2, -1.301)
		),
		mesh(
			"scarab_front_right_leg",
			V(3.322, 5.208, 2.598),
			V(3.243, -1.296, -2.203),
			"skitterB",
			V(2, -1.2, -1.301)
		),
		mesh(
			"scarab_second_left_leg",
			V(3.636, 5.208, 0.966),
			V(-3.482, -1.296, 0.399),
			"skitterB",
			V(-2, -1.2, 0.399)
		),
		mesh(
			"scarab_second_right_leg",
			V(3.636, 5.208, 0.966),
			V(3.482, -1.296, 0.399),
			"skitterA",
			V(2, -1.2, 0.399)
		),
		mesh(
			"scarab_third_left_leg",
			V(3.322, 5.208, 2.598),
			V(-3.243, -1.296, 3),
			"skitterA",
			V(-2, -1.2, 2.099)
		),
		mesh(
			"scarab_third_right_leg",
			V(3.322, 5.208, 2.598),
			V(3.243, -1.296, 3),
			"skitterB",
			V(2, -1.2, 2.099)
		),
	},
}

DesertBodies.jerboa = {
	size = V(4.6, 12.6, 10.156),
	body = {
		mesh("jerboa_body", V(3, 3.821, 4.013), V(0, -2.103, -0.64)),
		mesh("jerboa_head", V(4.6, 3.483, 4.23), V(0, 0.433, -2.963), "head", V(0, -0.8, -1.669)),
		mesh(
			"jerboa_jaws",
			V(1.425, 1.402, 2.172),
			V(0, -0.391, -3.343),
			"head",
			V(0, 0.7, -0.989)
		),
		mesh("jerboa_ears", V(4.417, 4.661, 1.313), V(0, 3.97, -1.825), "head", V(0, 0.7, -2.369)),
		mesh(
			"jerboa_left_arm",
			V(0.811, 1.166, 1.77),
			V(-0.977, -1.757, -2.639),
			"clawL",
			V(-1.1, -1.4, -1.969)
		),
		mesh(
			"jerboa_right_arm",
			V(0.811, 1.166, 1.77),
			V(0.977, -1.757, -2.639),
			"clawR",
			V(1.1, -1.4, -1.969)
		),
		mesh(
			"jerboa_left_leg",
			V(1.433, 4.479, 3.97),
			V(-1.403, -4.033, -1.284),
			"strideA",
			V(-1.3, -2.9, 0.231)
		),
		mesh(
			"jerboa_right_leg",
			V(1.433, 4.479, 3.97),
			V(1.403, -4.033, -1.284),
			"strideB",
			V(1.3, -2.9, 0.231)
		),
		mesh("jerboa_tail", V(1.293, 7.768, 4.101), V(0, 0.216, 3.028), "tail", V(0, -3.1, 1.131)),
	},
}

DesertBodies.sand_cobra = {
	size = V(8.37, 9.72, 21.443),
	body = {
		mesh("sand_cobra_body", V(2.2, 1.811, 15.684), V(0, -3.954, 2.88)),
		mesh(
			"sand_cobra_neck",
			V(2.156, 7.264, 3.752),
			V(0, -0.954, -5.22),
			"head",
			V(0, -4.015, -4.322)
		),
		mesh(
			"sand_cobra_hood",
			V(8.37, 7.316, 1.124),
			V(0, 1.008, -5.669),
			"head",
			V(0, -4.015, -4.322)
		),
		mesh(
			"sand_cobra_head",
			V(3.682, 4.225, 5.083),
			V(0, 2.747, -8.18),
			"head",
			V(0, 1.318, -6.056)
		),
		mesh(
			"sand_cobra_jaws",
			V(2.001, 1.411, 2.606),
			V(0, 1.59, -8.132),
			"head",
			V(0, 2.56, -5.639)
		),
	},
}

DesertBodies.desert_camel = {
	size = V(5.237, 12.155, 14.211),
	body = {
		mesh("desert_camel_body", V(4.329, 5.333, 8.252), V(0, 1.294, 1.293)),
		mesh(
			"desert_camel_head",
			V(3.136, 2.965, 3.542),
			V(0, 4.595, -5.334),
			"head",
			V(0, 1.18, -1.207)
		),
		mesh(
			"desert_camel_jaws",
			V(1.573, 0.826, 2.221),
			V(0, 3.351, -5.654),
			"head",
			V(0, 4.527, -3.563)
		),
		mesh(
			"desert_camel_front_left_leg",
			V(2.385, 7.247, 2.902),
			V(-1.426, -2.454, -1.044),
			"strideA",
			V(-1.426, 0.227, -0.985)
		),
		mesh(
			"desert_camel_front_right_leg",
			V(2.385, 7.247, 2.902),
			V(1.426, -2.454, -1.044),
			"strideB",
			V(1.426, 0.227, -0.985)
		),
		mesh(
			"desert_camel_hind_left_leg",
			V(2.385, 7.38, 3.297),
			V(-1.426, -2.387, 4.199),
			"strideB",
			V(-1.426, 0.227, 4.121)
		),
		mesh(
			"desert_camel_hind_right_leg",
			V(2.385, 7.38, 3.297),
			V(1.426, -2.387, 4.199),
			"strideA",
			V(1.426, 0.227, 4.121)
		),
		mesh(
			"desert_camel_tail",
			V(0.856, 3.305, 1.976),
			V(0, -0.562, 6.117),
			"tail",
			V(0, 0.927, 5.279)
		),
		mesh(
			"desert_camel_neck",
			V(2.2, 6.2, 4.705),
			V(0, 1.227, -3.136),
			"head",
			V(0, 0.527, -1.521)
		),
		mesh(
			"desert_camel_ears",
			V(2.366, 0.756, 0.493),
			V(0, 5.573, -4.515),
			"head",
			V(0, 4.527, -4.621)
		),
	},
}

DesertBodies.tomb_scorpion = {
	size = V(11.28, 12.095, 15.501),
	body = {
		mesh("tomb_scorpion_body", V(4.3, 3.3, 5.458), V(0, -2.698, 1.779)),
		mesh(
			"tomb_scorpion_head",
			V(3.201, 2.166, 2.276),
			V(0, -2.802, -1.513),
			"head",
			V(0, -3.048, -0.751)
		),
		mesh(
			"tomb_scorpion_front_left_leg",
			V(3.838, 5.164, 2.733),
			V(-3.401, -3.466, -1.084),
			"skitterA",
			V(-1.8, -3.448, -0.051)
		),
		mesh(
			"tomb_scorpion_front_right_leg",
			V(3.838, 5.164, 2.733),
			V(3.401, -3.466, -1.084),
			"skitterB",
			V(1.8, -3.448, -0.051)
		),
		mesh(
			"tomb_scorpion_second_left_leg",
			V(4.121, 5.164, 1.388),
			V(-3.58, -3.466, 0.818),
			"skitterB",
			V(-1.8, -3.448, 1.116)
		),
		mesh(
			"tomb_scorpion_second_right_leg",
			V(4.121, 5.164, 1.388),
			V(3.58, -3.466, 0.818),
			"skitterA",
			V(1.8, -3.448, 1.116)
		),
		mesh(
			"tomb_scorpion_third_left_leg",
			V(4.121, 5.164, 1.388),
			V(-3.58, -3.466, 2.581),
			"skitterA",
			V(-1.8, -3.448, 2.283)
		),
		mesh(
			"tomb_scorpion_third_right_leg",
			V(4.121, 5.164, 1.388),
			V(3.58, -3.466, 2.581),
			"skitterB",
			V(1.8, -3.448, 2.283)
		),
		mesh(
			"tomb_scorpion_rear_left_leg",
			V(3.838, 5.164, 2.733),
			V(-3.401, -3.466, 4.483),
			"skitterB",
			V(-1.8, -3.448, 3.449)
		),
		mesh(
			"tomb_scorpion_rear_right_leg",
			V(3.838, 5.164, 2.733),
			V(3.401, -3.466, 4.483),
			"skitterA",
			V(1.8, -3.448, 3.449)
		),
		mesh(
			"tomb_scorpion_left_claw",
			V(3.544, 2.137, 7.641),
			V(-3.028, -2.571, -3.93),
			"clawL",
			V(-1.6, -3.048, -0.651)
		),
		mesh(
			"tomb_scorpion_right_claw",
			V(3.544, 2.137, 7.641),
			V(3.028, -2.571, -3.93),
			"clawR",
			V(1.6, -3.048, -0.651)
		),
		mesh(
			"tomb_scorpion_tail",
			V(1.755, 9.641, 8.101),
			V(0, 1.227, 3.7),
			"sting",
			V(0, -2.848, 4.149)
		),
	},
}

DesertBodies.desert_jackal = {
	size = V(4.414, 13.558, 16.724),
	body = {
		mesh("desert_jackal_body", V(2.916, 4.09, 8.247), V(0, 0.025, 0.373)),
		mesh(
			"desert_jackal_head",
			V(3.682, 4.45, 7.267),
			V(0, 1.223, -4.728),
			"head",
			V(0, 0.029, -2.127)
		),
		mesh(
			"desert_jackal_jaws",
			V(1.411, 0.991, 3.207),
			V(0, 0.976, -6.157),
			"head",
			V(0, 2.121, -3.399)
		),
		mesh(
			"desert_jackal_front_left_leg",
			V(1.93, 6.774, 3.42),
			V(-1.242, -3.377, -2.214),
			"strideA",
			V(-1.242, -0.879, -1.905)
		),
		mesh(
			"desert_jackal_front_right_leg",
			V(1.93, 6.774, 3.42),
			V(1.242, -3.377, -2.214),
			"strideB",
			V(1.242, -0.879, -1.905)
		),
		mesh(
			"desert_jackal_hind_left_leg",
			V(1.93, 6.924, 3.018),
			V(-1.242, -3.302, 3.163),
			"strideB",
			V(-1.242, -0.879, 3.201)
		),
		mesh(
			"desert_jackal_hind_right_leg",
			V(1.93, 6.924, 3.018),
			V(1.242, -3.302, 3.163),
			"strideA",
			V(1.242, -0.879, 3.201)
		),
		mesh(
			"desert_jackal_tail",
			V(1.529, 3.098, 4.296),
			V(0, -1.462, 6.214),
			"tail",
			V(0, -0.279, 4.259)
		),
		mesh(
			"desert_jackal_ears",
			V(2.284, 3.733, 0.823),
			V(0, 4.912, -4.216),
			"head",
			V(0, 2.121, -4.641)
		),
	},
}

DesertBodies.mummy_warrior = {
	size = V(9.682, 11.555, 9.822),
	body = {
		mesh("mummy_warrior_body", V(4.52, 4.55, 2.957), V(0, 0.262, 1.823)),
		mesh(
			"mummy_warrior_head",
			V(5.209, 3.945, 4.877),
			V(0.696, 3.805, 2.122),
			"head",
			V(0, 2.337, 1.911)
		),
		mesh(
			"mummy_warrior_left_arm",
			V(2.265, 6.848, 3.867),
			V(-2.965, -0.117, 0.971),
			"strideB",
			V(-2.613, 2.064, 1.911)
		),
		mesh(
			"mummy_warrior_right_arm",
			V(2.265, 6.656, 4.032),
			V(2.965, -0.022, 0.889),
			"strideA",
			V(2.613, 2.064, 1.911)
		),
		mesh(
			"mummy_warrior_left_leg",
			V(2.613, 4.551, 2.976),
			V(-1.134, -3.502, 1.684),
			"strideA",
			V(-1.05, -1.563, 1.911)
		),
		mesh(
			"mummy_warrior_right_leg",
			V(2.613, 4.551, 2.976),
			V(1.134, -3.502, 1.684),
			"strideB",
			V(1.05, -1.563, 1.911)
		),
		mesh(
			"mummy_warrior_rags",
			V(3.093, 4.44, 1.979),
			V(0, -0.143, 3.921),
			"tail",
			V(0, 1.837, 3.011)
		),
	},
}

DesertBodies.sand_worm = {
	size = V(7.608, 7.911, 21.602),
	body = {
		mesh("sand_worm_body", V(6.345, 6.031, 16.934), V(0, -0.94, 2.334)),
		mesh(
			"sand_worm_maw",
			V(7.608, 7.273, 6.292),
			V(0, 0.319, -7.655),
			"head",
			V(0, -1.567, -5.599)
		),
	},
}

DesertBodies.nile_crocodile = {
	size = V(7.271, 5.4, 23.83),
	body = {
		mesh("nile_crocodile_body", V(4.24, 3.352, 9.303), V(0, 0.724, -0.612)),
		mesh(
			"nile_crocodile_head",
			V(4.091, 3.107, 9.123),
			V(0, 0.796, -7.354),
			"head",
			V(0, 0.795, -3.639)
		),
		mesh(
			"nile_crocodile_jaws",
			V(2.052, 1.595, 5.609),
			V(0, -0.707, -8.58),
			"head",
			V(0, 0.8, -4.505)
		),
		mesh(
			"nile_crocodile_front_left_leg",
			V(2.319, 3.409, 4.101),
			V(-2.476, -0.977, -4.011),
			"strideA",
			V(-2, 0.1, -3.381)
		),
		mesh(
			"nile_crocodile_front_right_leg",
			V(2.319, 3.409, 4.101),
			V(2.476, -0.977, -4.011),
			"strideB",
			V(2, 0.1, -3.381)
		),
		mesh(
			"nile_crocodile_hind_left_leg",
			V(2.352, 3.649, 3.974),
			V(-2.459, -0.857, 2.197),
			"strideB",
			V(-2, 0.1, 2.553)
		),
		mesh(
			"nile_crocodile_hind_right_leg",
			V(2.352, 3.649, 3.974),
			V(2.459, -0.857, 2.197),
			"strideA",
			V(2, 0.1, 2.553)
		),
		mesh(
			"nile_crocodile_tail",
			V(2.6, 3.9, 8.955),
			V(0, 0.75, 7.438),
			"tail",
			V(0, 0.3, 3.515)
		),
	},
}

DesertBodies.temple_lion = {
	size = V(6.098, 12.6, 16.078),
	body = {
		mesh("temple_lion_body", V(3.9, 8.564, 11.235), V(0, 2.018, 2.401)),
		mesh(
			"temple_lion_head",
			V(4.5, 4.684, 7.735),
			V(0, 1.158, -4.171),
			"head",
			V(0, 0.198, -1.509)
		),
		mesh(
			"temple_lion_jaws",
			V(2.091, 1.192, 3.35),
			V(0, 0.308, -5.63),
			"head",
			V(0, 1.8, -2.549)
		),
		mesh(
			"temple_lion_front_left_leg",
			V(2.697, 6.353, 4.578),
			V(-1.518, -3.1, -1.767),
			"strideA",
			V(-1.518, -0.79, -1.275)
		),
		mesh(
			"temple_lion_front_right_leg",
			V(2.697, 6.353, 4.578),
			V(1.518, -3.1, -1.767),
			"strideB",
			V(1.518, -0.79, -1.275)
		),
		mesh(
			"temple_lion_hind_left_leg",
			V(2.697, 6.632, 4.191),
			V(-1.518, -2.96, 3.989),
			"strideB",
			V(-1.518, -0.79, 4.107)
		),
		mesh(
			"temple_lion_hind_right_leg",
			V(2.697, 6.632, 4.191),
			V(1.518, -2.96, 3.989),
			"strideA",
			V(1.518, -0.79, 4.107)
		),
		mesh(
			"temple_lion_tail",
			V(0.8, 4.457, 2.903),
			V(0, 1.803, 6.587),
			"tail",
			V(0, -0.1, 5.333)
		),
		mesh(
			"temple_lion_mane",
			V(6.098, 6.296, 2.742),
			V(0, 1.421, -2.242),
			"head",
			V(0, 1, -2.067)
		),
		mesh(
			"temple_lion_ears",
			V(3.794, 1.178, 0.644),
			V(0, 3.231, -3.897),
			"head",
			V(0, 1.8, -4.067)
		),
	},
}

DesertBodies.sandstone_golem = {
	size = V(11.017, 13.458, 5.289),
	body = {
		mesh("sandstone_golem_body", V(5.684, 5.15, 4.046), V(0, -0.796, 0.28)),
		mesh(
			"sandstone_golem_head",
			V(3.09, 3.265, 3.344),
			V(0, 2.701, -0.425),
			"head",
			V(0, 1.679, 0.467)
		),
		mesh(
			"sandstone_golem_jaws",
			V(3.12, 1.893, 2.7),
			V(0, 1.814, -1.051),
			"head",
			V(0, 2.579, 0.281)
		),
		mesh(
			"sandstone_golem_left_arm",
			V(3.659, 10.791, 4.812),
			V(-3.679, -0.117, -0.239),
			"strideB",
			V(-3.505, 1.357, 0.467)
		),
		mesh(
			"sandstone_golem_left_leg",
			V(4.155, 4.171, 4.533),
			V(-1.566, -4.644, 0.378),
			"strideA",
			V(-1.45, -2.921, 0.467)
		),
		mesh(
			"sandstone_golem_right_leg",
			V(4.155, 4.171, 4.533),
			V(1.566, -4.644, 0.378),
			"strideB",
			V(1.45, -2.921, 0.467)
		),
		mesh(
			"sandstone_golem_right_arm",
			V(3.659, 10.791, 4.812),
			V(3.679, -0.117, -0.239),
			"strideA",
			V(3.505, 1.357, 0.467)
		),
		mesh(
			"sandstone_golem_capstone",
			V(3.4, 2.6, 3.2),
			V(0, 5.429, -0.133),
			"head",
			V(0, 3.029, -0.133)
		),
	},
}

DesertBodies.sphinx = {
	size = V(18.763, 14.5, 14.803),
	body = {
		mesh("sphinx_body", V(3.888, 3.52, 9.356), V(0, -2.003, -0.12)),
		mesh(
			"sphinx_head",
			V(4.363, 9.343, 4.861),
			V(0, 2.579, -3.996),
			"head",
			V(0, -1.33, -2.957)
		),
		mesh(
			"sphinx_front_left_leg",
			V(2.839, 5.665, 4.762),
			V(-1.656, -4.393, -3.247),
			"strideA",
			V(-1.656, -2.35, -2.705)
		),
		mesh(
			"sphinx_front_right_leg",
			V(2.839, 5.665, 4.762),
			V(1.656, -4.393, -3.247),
			"strideB",
			V(1.656, -2.35, -2.705)
		),
		mesh(
			"sphinx_hind_left_leg",
			V(2.839, 5.978, 4.458),
			V(-1.656, -4.236, 2.913),
			"strideB",
			V(-1.656, -2.35, 3.091)
		),
		mesh(
			"sphinx_hind_right_leg",
			V(2.839, 5.978, 4.458),
			V(1.656, -4.236, 2.913),
			"strideA",
			V(1.656, -2.35, 3.091)
		),
		mesh("sphinx_tail", V(1.284, 5.31, 3.268), V(0, 0.632, 5.767), "tail", V(0, -1.65, 4.319)),
		mesh(
			"sphinx_nemes",
			V(5.32, 6.603, 5.158),
			V(0, 2.448, -4.823),
			"head",
			V(0, 2.95, -4.281)
		),
		mesh(
			"sphinx_left_wing",
			V(7.506, 4.595, 2.387),
			V(-4.565, 1.168, -0.609),
			"wingL",
			V(-1.3, -0.45, -1.281)
		),
		mesh(
			"sphinx_right_wing",
			V(7.506, 4.595, 2.387),
			V(4.565, 1.168, -0.609),
			"wingR",
			V(1.3, -0.45, -1.281)
		),
	},
}

DesertBodies.anubis_guard = {
	size = V(8.663, 16.353, 5.476),
	body = {
		mesh("anubis_guard_body", V(5.32, 6.387, 3.342), V(0, -1.365, 1.067)),
		mesh(
			"anubis_guard_head",
			V(3.682, 3.521, 4.693),
			V(0, 2.883, -0.392),
			"head",
			V(0, 1.629, 1.113)
		),
		mesh(
			"anubis_guard_jaws",
			V(1.411, 0.983, 2.94),
			V(0, 2.169, -0.668),
			"head",
			V(0, 3.316, 1.955)
		),
		mesh(
			"anubis_guard_left_arm",
			V(2.299, 7.047, 4.257),
			V(-3.182, -0.793, 0.089),
			"strideB",
			V(-2.813, 1.342, 1.113)
		),
		mesh(
			"anubis_guard_right_arm",
			V(2.299, 7.102, 3.984),
			V(3.182, -0.821, 0.226),
			"strideA",
			V(2.813, 1.342, 1.113)
		),
		mesh(
			"anubis_guard_left_leg",
			V(2.468, 5.38, 2.81),
			V(-1.134, -4.795, 0.905),
			"strideA",
			V(-1.05, -2.471, 1.113)
		),
		mesh(
			"anubis_guard_right_leg",
			V(2.468, 5.38, 2.81),
			V(1.134, -4.795, 0.905),
			"strideB",
			V(1.05, -2.471, 1.113)
		),
		mesh(
			"anubis_guard_ears",
			V(2.284, 3.934, 0.823),
			V(0, 6.209, 1.138),
			"head",
			V(0, 3.316, 0.713)
		),
		mesh(
			"anubis_guard_nemes",
			V(4.489, 5.015, 3.231),
			V(0, 2.615, 0.817),
			"head",
			V(0, 3.316, 0.713)
		),
	},
}

DesertBodies.horus_falcon = {
	size = V(21.377, 12.503, 9.409),
	body = {
		mesh("horus_falcon_body", V(3.132, 4.304, 4.619), V(0, -1.438, 0.112)),
		mesh(
			"horus_falcon_head",
			V(3.409, 4.355, 5.119),
			V(0, 1.102, -2.145),
			"head",
			V(0, -0.186, -0.639)
		),
		mesh(
			"horus_falcon_jaws",
			V(1, 0.374, 1.387),
			V(0, 1.395, -3.191),
			"head",
			V(0, 2.051, -0.88)
		),
		mesh(
			"horus_falcon_left_wing",
			V(8.689, 3.843, 2.73),
			V(-5.069, 0.609, 0.794),
			"wingL",
			V(-1.233, -0.624, -0.005)
		),
		mesh(
			"horus_falcon_right_wing",
			V(8.689, 3.843, 2.73),
			V(5.069, 0.609, 0.794),
			"wingR",
			V(1.233, -0.624, -0.005)
		),
		mesh(
			"horus_falcon_left_leg",
			V(2.399, 4.406, 2.884),
			V(-0.8, -4.048, 0.068),
			"strideA",
			V(-0.8, -2.364, 0.545)
		),
		mesh(
			"horus_falcon_right_leg",
			V(2.399, 4.406, 2.884),
			V(0.8, -4.048, 0.068),
			"strideB",
			V(0.8, -2.364, 0.545)
		),
		mesh(
			"horus_falcon_tail",
			V(2.976, 2.707, 3.706),
			V(0, -3.201, 2.852),
			"tail",
			V(0, -2.414, 1.565)
		),
		mesh(
			"horus_falcon_sun",
			V(3.588, 3.338, 0.59),
			V(0, 4.582, -1.85),
			"head",
			V(0, 2.051, -2.005)
		),
	},
}

DesertBodies.storm_djinn = {
	size = V(11.223, 14.74, 7.551),
	body = {
		mesh("storm_djinn_body", V(5.1, 4.407, 3.007), V(0, -0.217, 0.122)),
		mesh(
			"storm_djinn_head",
			V(3.818, 4.071, 3.165),
			V(0, 2.711, -0.369),
			"head",
			V(0, 1.83, 0.275)
		),
		mesh(
			"storm_djinn_left_arm",
			V(3.383, 7.01, 5.05),
			V(-3.92, -0.363, -0.991),
			"strideB",
			V(-3.223, 1.55, 0.275)
		),
		mesh(
			"storm_djinn_right_arm",
			V(3.383, 7.683, 4.6),
			V(3.92, -0.699, -0.766),
			"strideA",
			V(3.223, 1.55, 0.275)
		),
		mesh(
			"storm_djinn_whirl",
			V(6.788, 6.11, 6.68),
			V(0.214, -4.315, 0.435),
			"orbit",
			V(0, -4.37, 0.275)
		),
		mesh(
			"storm_djinn_turban",
			V(3.3, 3.2, 3.491),
			V(0, 5.77, -0.12),
			"head",
			V(0, 3.37, -0.075)
		),
	},
}

DesertBodies.pharaoh_titan = {
	size = V(12.78, 16.505, 7.739),
	body = {
		mesh("pharaoh_titan_body", V(5.92, 6.79, 3.9), V(0, -1.343, 0.619)),
		mesh(
			"pharaoh_titan_head",
			V(3.954, 7.118, 3.278),
			V(0, 4.261, -0.036),
			"head",
			V(0, 1.753, 0.619)
		),
		mesh(
			"pharaoh_titan_left_arm",
			V(2.962, 8.197, 5.404),
			V(-3.767, -0.543, -0.426),
			"strideB",
			V(-3.295, 1.438, 0.619)
		),
		mesh(
			"pharaoh_titan_right_arm",
			V(2.962, 8.436, 5.243),
			V(3.767, -0.662, -0.345),
			"strideA",
			V(3.295, 1.438, 0.619)
		),
		mesh(
			"pharaoh_titan_left_leg",
			V(2.903, 5.19, 3.306),
			V(-1.296, -4.968, 0.357),
			"strideA",
			V(-1.2, -2.748, 0.619)
		),
		mesh(
			"pharaoh_titan_right_leg",
			V(2.903, 5.19, 3.306),
			V(1.296, -4.968, 0.357),
			"strideB",
			V(1.2, -2.748, 0.619)
		),
		mesh(
			"pharaoh_titan_nemes",
			V(4.822, 5.387, 3.471),
			V(0, 2.667, 0.381),
			"head",
			V(0, 3.42, 0.269)
		),
		mesh(
			"pharaoh_titan_cape",
			V(4.857, 8.304, 1.899),
			V(0, -2.395, 2.92),
			"tail",
			V(0, 1.653, 2.119)
		),
	},
}

DesertBodies.sun_god_ra = {
	size = V(10.392, 16.615, 6.67),
	body = {
		mesh("sun_god_ra_body", V(5.72, 6.989, 3.793), V(0, -1.787, 1.058)),
		mesh(
			"sun_god_ra_head",
			V(3.954, 3.748, 4.437),
			V(0, 2.571, -0.179),
			"head",
			V(0, 1.208, 1.135)
		),
		mesh(
			"sun_god_ra_jaws",
			V(1.16, 0.434, 1.609),
			V(0, 2.259, -0.642),
			"head",
			V(0, 3.02, 2.04)
		),
		mesh(
			"sun_god_ra_left_arm",
			V(2.675, 8.255, 4.772),
			V(-3.595, -1.321, 0.251),
			"strideB",
			V(-3.168, 0.893, 1.135)
		),
		mesh(
			"sun_god_ra_right_arm",
			V(2.675, 7.027, 5.419),
			V(3.595, -0.707, -0.073),
			"strideA",
			V(3.168, 0.893, 1.135)
		),
		mesh(
			"sun_god_ra_left_leg",
			V(2.758, 5.392, 3.141),
			V(-1.242, -5.611, 0.89),
			"strideA",
			V(-1.15, -3.292, 1.135)
		),
		mesh(
			"sun_god_ra_right_leg",
			V(2.758, 5.392, 3.141),
			V(1.242, -5.611, 0.89),
			"strideB",
			V(1.15, -3.292, 1.135)
		),
		mesh(
			"sun_god_ra_nemes",
			V(4.822, 5.387, 3.471),
			V(0, 2.267, 0.846),
			"head",
			V(0, 3.02, 0.735)
		),
		mesh("sun_god_ra_crown", V(2.568, 2.75, 2), V(0, 5.695, 0.235), "head", V(0, 3.02, 0.735)),
	},
}

return DesertBodies
