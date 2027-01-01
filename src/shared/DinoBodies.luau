--!strict
-- The creatures of the planet Dino. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local DinoBodies: { [string]: Sculpted } = {}

DinoBodies.compy = {
	size = V(3.98, 11.2, 13.999),
	body = {
		mesh("compy_body", V(2.4, 3.888, 4.672), V(0, -0.017, -0.328)),
		mesh("compy_head", V(3.954, 6.336, 5.78), V(0, 2.432, -4.11), "head", V(0, 0.005, -2.151)),
		mesh("compy_jaws", V(1.929, 1.026, 2.516), V(0, 1.358, -5.226), "head", V(0, 2.7, -2.737)),
		mesh(
			"compy_left_arm",
			V(0.983, 2.043, 2.472),
			V(-1.158, -1.274, -2.836),
			"clawL",
			V(-1.045, -0.7, -1.983)
		),
		mesh(
			"compy_right_arm",
			V(0.983, 2.043, 2.472),
			V(1.158, -1.274, -2.836),
			"clawR",
			V(1.045, -0.7, -1.983)
		),
		mesh(
			"compy_left_leg",
			V(1.848, 5.789, 3.237),
			V(-1.066, -2.692, -0.602),
			"strideA",
			V(-1.045, -0.7, -0.171)
		),
		mesh(
			"compy_right_leg",
			V(1.848, 5.789, 3.237),
			V(1.066, -2.692, -0.602),
			"strideB",
			V(1.045, -0.7, -0.171)
		),
		mesh("compy_tail", V(1.7, 2.753, 6.337), V(0, 0.023, 3.831), "tail", V(0, -0.5, 1)),
	},
}

DinoBodies.egg_hatchling = {
	size = V(7.44, 10.05, 7.642),
	body = {
		mesh("egg_hatchling_body", V(4.9, 4.3, 4.416), V(0, -1.675, 0.225)),
		mesh(
			"egg_hatchling_head",
			V(5.318, 5.69, 4.856),
			V(0, 0.647, -1.393),
			"head",
			V(0, -1.2, -0.879)
		),
		mesh(
			"egg_hatchling_jaws",
			V(2.223, 1.313, 2.53),
			V(0, -0.111, -1.873),
			"head",
			V(0, 1.575, 1.035)
		),
		mesh(
			"egg_hatchling_left_leg",
			V(2.235, 3.972, 3.709),
			V(-1.454, -3.021, -0.095),
			"strideA",
			V(-1.425, -2.085, 0.541)
		),
		mesh(
			"egg_hatchling_right_leg",
			V(2.235, 3.972, 3.709),
			V(1.454, -3.021, -0.095),
			"strideB",
			V(1.425, -2.085, 0.541)
		),
		mesh(
			"egg_hatchling_tail",
			V(1.8, 1.785, 3.011),
			V(0, -1.937, 2.315),
			"tail",
			V(0, -1.925, 1.221)
		),
		mesh("egg_hatchling_cap", V(4.3, 2.7, 4), V(0, 3.675, -0.659), "head", V(0, 1.575, -0.759)),
		mesh(
			"egg_hatchling_frill",
			V(6.6, 2.457, 0.897),
			V(0, 1.947, -0.008),
			"head",
			V(0, 1.575, -0.759)
		),
		mesh(
			"egg_hatchling_left_arm",
			V(2.132, 1.358, 2.882),
			V(-2.654, -1.001, -1.518),
			"strideB",
			V(-2, -0.725, -0.459)
		),
		mesh(
			"egg_hatchling_right_arm",
			V(2.132, 1.358, 2.882),
			V(2.654, -1.001, -1.518),
			"strideA",
			V(2, -0.725, -0.459)
		),
	},
}

DinoBodies.dilophosaurus = {
	size = V(8.2, 12.9, 16.998),
	body = {
		mesh("dilophosaurus_body", V(2.916, 4.341, 6.179), V(0, 0.057, 0.068)),
		mesh(
			"dilophosaurus_head",
			V(3.818, 6.127, 7.164),
			V(0, 2.287, -4.917),
			"head",
			V(0, 0.22, -2.351)
		),
		mesh(
			"dilophosaurus_jaws",
			V(1.915, 1.026, 3.257),
			V(0, 1.136, -6.368),
			"head",
			V(0, 2.45, -3.543)
		),
		mesh(
			"dilophosaurus_left_arm",
			V(0.895, 1.859, 2.245),
			V(-1.384, -1.171, -2.897),
			"clawL",
			V(-1.283, -0.65, -2.119)
		),
		mesh(
			"dilophosaurus_right_arm",
			V(0.895, 1.859, 2.245),
			V(1.384, -1.171, -2.897),
			"clawR",
			V(1.283, -0.65, -2.119)
		),
		mesh(
			"dilophosaurus_left_leg",
			V(2.385, 6.823, 4.206),
			V(-1.308, -3.019, -0.288),
			"strideA",
			V(-1.283, -0.668, 0.269)
		),
		mesh(
			"dilophosaurus_right_leg",
			V(2.385, 6.823, 4.206),
			V(1.308, -3.019, -0.288),
			"strideB",
			V(1.283, -0.668, 0.269)
		),
		mesh(
			"dilophosaurus_tail",
			V(2.2, 3.157, 6.935),
			V(0, 0.021, 5.031),
			"tail",
			V(0, -0.45, 1.999)
		),
		mesh(
			"dilophosaurus_frill",
			V(8.2, 8.2, 0.61),
			V(0, 2.35, -3.836),
			"head",
			V(0, 0.95, -3.031)
		),
	},
}

DinoBodies.pachycephalosaurus = {
	size = V(5.932, 11.847, 15.879),
	body = {
		mesh("pachycephalosaurus_body", V(3.56, 4.502, 6.179), V(0, 0.265, -0.002)),
		mesh(
			"pachycephalosaurus_head",
			V(4.636, 4.822, 6.791),
			V(0, 1.737, -4.544),
			"head",
			V(0, 0.529, -2.411)
		),
		mesh(
			"pachycephalosaurus_jaws",
			V(2.326, 1.198, 2.867),
			V(0, 0.868, -5.903),
			"head",
			V(0, 2.476, -3.027)
		),
		mesh(
			"pachycephalosaurus_left_arm",
			V(0.983, 2.043, 2.472),
			V(-1.633, -0.997, -3.032),
			"clawL",
			V(-1.52, -0.424, -2.179)
		),
		mesh(
			"pachycephalosaurus_right_arm",
			V(0.983, 2.043, 2.472),
			V(1.633, -0.997, -3.032),
			"clawR",
			V(1.52, -0.424, -2.179)
		),
		mesh(
			"pachycephalosaurus_left_leg",
			V(2.832, 6.626, 4.967),
			V(-1.55, -2.586, -0.475),
			"strideA",
			V(-1.52, -0.436, 0.21)
		),
		mesh(
			"pachycephalosaurus_right_leg",
			V(2.832, 6.626, 4.967),
			V(1.55, -2.586, -0.475),
			"strideB",
			V(1.52, -0.436, 0.21)
		),
		mesh(
			"pachycephalosaurus_tail",
			V(2.4, 3.155, 6.48),
			V(0, 0.144, 4.699),
			"tail",
			V(0, -0.224, 1.94)
		),
		mesh(
			"pachycephalosaurus_dome",
			V(5.865, 2.412, 4.71),
			V(-0.001, 4.718, -4.151),
			"head",
			V(0, 2.476, -4.591)
		),
	},
}

DinoBodies.parasaur = {
	size = V(5.031, 14.765, 20.1),
	body = {
		mesh("parasaur_body", V(3.399, 4.875, 8.517), V(0, -0.966, -1.36)),
		mesh(
			"parasaur_head",
			V(3.682, 4.971, 7.128),
			V(0, 0.659, -6.486),
			"head",
			V(0, -0.863, -3.914)
		),
		mesh(
			"parasaur_jaws",
			V(2.001, 0.978, 2.807),
			V(0, 0.628, -8.163),
			"head",
			V(0, 1.817, -5.608)
		),
		mesh(
			"parasaur_front_left_leg",
			V(2.271, 6.34, 3.922),
			V(-1.38, -4.194, -4.083),
			"strideA",
			V(-1.38, -1.873, -3.686)
		),
		mesh(
			"parasaur_front_right_leg",
			V(2.271, 6.34, 3.922),
			V(1.38, -4.194, -4.083),
			"strideB",
			V(1.38, -1.873, -3.686)
		),
		mesh(
			"parasaur_hind_left_leg",
			V(2.271, 6.552, 3.478),
			V(-1.38, -4.088, 1.507),
			"strideB",
			V(-1.38, -1.873, 1.558)
		),
		mesh(
			"parasaur_hind_right_leg",
			V(2.271, 6.552, 3.478),
			V(1.38, -4.088, 1.507),
			"strideA",
			V(1.38, -1.873, 1.558)
		),
		mesh(
			"parasaur_tail",
			V(2.2, 3.991, 8.027),
			V(0, -0.578, 6.036),
			"tail",
			V(0, -1.483, 2.45)
		),
		mesh(
			"parasaur_crest",
			V(1.32, 5.234, 8.534),
			V(0, 4.765, -4.117),
			"head",
			V(0, 1.817, -6.85)
		),
	},
}

DinoBodies.pterodactyl = {
	size = V(21.054, 10.202, 15.257),
	body = {
		mesh("pterodactyl_body", V(2.592, 3.863, 4.504), V(0, 0.07, -0.465)),
		mesh(
			"pterodactyl_head",
			V(3.197, 5.317, 8.775),
			V(0, 2.443, -3.241),
			"head",
			V(0, 0.714, -1.825)
		),
		mesh(
			"pterodactyl_jaws",
			V(0.92, 0.349, 2.077),
			V(0, 1.597, -4.949),
			"head",
			V(0, 2.201, -2.419)
		),
		mesh(
			"pterodactyl_left_wing",
			V(9.73, 4.037, 2.938),
			V(-5.398, 1.902, 0.191),
			"wingL",
			V(-1.02, 0.501, -0.754)
		),
		mesh(
			"pterodactyl_right_wing",
			V(9.73, 4.037, 2.938),
			V(5.398, 1.902, 0.191),
			"wingR",
			V(1.02, 0.501, -0.754)
		),
		mesh(
			"pterodactyl_left_leg",
			V(2.117, 4.657, 2.545),
			V(-0.8, -2.773, -0.625),
			"strideA",
			V(-0.8, -0.939, -0.204)
		),
		mesh(
			"pterodactyl_right_leg",
			V(2.117, 4.657, 2.545),
			V(0.8, -2.773, -0.625),
			"strideB",
			V(0.8, -0.939, -0.204)
		),
		mesh(
			"pterodactyl_tail",
			V(0.9, 1.136, 6.47),
			V(0, -0.739, 4.394),
			"tail",
			V(0, -0.799, 1.346)
		),
	},
}

DinoBodies.raptor = {
	size = V(5, 11.9, 20.807),
	body = {
		mesh("raptor_body", V(2.7, 4.159, 6.323), V(0, 0.432, -1.115)),
		mesh(
			"raptor_head",
			V(3.682, 6.411, 7.781),
			V(0, 2.745, -6.513),
			"head",
			V(0, 0.565, -3.597)
		),
		mesh(
			"raptor_jaws",
			V(1.693, 1.051, 3.408),
			V(0, 1.666, -8.214),
			"head",
			V(0, 2.85, -5.355)
		),
		mesh(
			"raptor_left_arm",
			V(1.821, 2.79, 4.61),
			V(-1.59, -1.03, -3.902),
			"clawL",
			V(-1.188, -0.25, -3.357)
		),
		mesh(
			"raptor_right_arm",
			V(1.821, 2.79, 4.61),
			V(1.59, -1.03, -3.902),
			"clawR",
			V(1.188, -0.25, -3.357)
		),
		mesh(
			"raptor_left_leg",
			V(2.444, 6.735, 4.304),
			V(-1.211, -2.562, -1.472),
			"strideA",
			V(-1.188, -0.266, -0.896)
		),
		mesh(
			"raptor_right_leg",
			V(2.444, 6.735, 4.304),
			V(1.211, -2.562, -1.472),
			"strideB",
			V(1.188, -0.266, -0.896)
		),
		mesh("raptor_tail", V(4, 4.579, 9.869), V(0, 1.285, 5.469), "tail", V(0, -0.05, 0.904)),
	},
}

DinoBodies.triceratops = {
	size = V(8.863, 11.808, 21.6),
	body = {
		mesh("triceratops_body", V(4.536, 5.474, 9.273), V(0, 0.065, 0.516)),
		mesh(
			"triceratops_head",
			V(4.772, 4.082, 7.958),
			V(0, 0.231, -4.852),
			"head",
			V(0, 0.504, -2.198)
		),
		mesh(
			"triceratops_jaws",
			V(1.4, 0.523, 1.855),
			V(0, -0.815, -6.852),
			"head",
			V(0, 0.104, -3.59)
		),
		mesh(
			"triceratops_front_left_leg",
			V(4.155, 6.088, 4.646),
			V(-1.9, -2.86, -2.185),
			"strideA",
			V(-1.9, -0.671, -1.952)
		),
		mesh(
			"triceratops_front_right_leg",
			V(4.155, 6.088, 4.646),
			V(1.9, -2.86, -2.185),
			"strideB",
			V(1.9, -0.671, -1.952)
		),
		mesh(
			"triceratops_hind_left_leg",
			V(4.155, 6.462, 4.601),
			V(-1.9, -2.673, 3.927),
			"strideB",
			V(-1.9, -0.671, 3.706)
		),
		mesh(
			"triceratops_hind_right_leg",
			V(4.155, 6.462, 4.601),
			V(1.9, -2.673, 3.927),
			"strideA",
			V(1.9, -0.671, 3.706)
		),
		mesh(
			"triceratops_tail",
			V(2.6, 3.009, 6.774),
			V(0, -0.79, 7.413),
			"tail",
			V(0, -0.596, 4.8)
		),
		mesh(
			"triceratops_frill",
			V(8.863, 6.23, 1.38),
			V(0, 2.789, -3.613),
			"head",
			V(0, 0.404, -3.2)
		),
		mesh(
			"triceratops_horns",
			V(4.068, 3.671, 5.014),
			V(0, 1.868, -8.293),
			"head",
			V(0, 0.104, -5.2)
		),
	},
}

DinoBodies.stegosaurus = {
	size = V(7.014, 10.388, 19.756),
	body = {
		mesh("stegosaurus_body", V(4.038, 4.424, 9.437), V(0, 0.247, -1.391)),
		mesh(
			"stegosaurus_head",
			V(3.545, 4.295, 6.759),
			V(0, -0.108, -6.499),
			"head",
			V(0, 1.068, -4.203)
		),
		mesh(
			"stegosaurus_jaws",
			V(1.778, 0.936, 2.575),
			V(0, -1.985, -8.126),
			"head",
			V(0, -0.787, -5.731)
		),
		mesh(
			"stegosaurus_front_left_leg",
			V(3.794, 5.964, 4.272),
			V(-1.61, -2.212, -4.157),
			"strideA",
			V(-1.61, -0.057, -3.951)
		),
		mesh(
			"stegosaurus_front_right_leg",
			V(3.794, 5.964, 4.272),
			V(1.61, -2.212, -4.157),
			"strideB",
			V(1.61, -0.057, -3.951)
		),
		mesh(
			"stegosaurus_hind_left_leg",
			V(3.794, 6.295, 4.268),
			V(-1.61, -2.046, 2.044),
			"strideB",
			V(-1.61, -0.057, 1.845)
		),
		mesh(
			"stegosaurus_hind_right_leg",
			V(3.794, 6.295, 4.268),
			V(1.61, -2.046, 2.044),
			"strideA",
			V(1.61, -0.057, 1.845)
		),
		mesh(
			"stegosaurus_tail",
			V(2.6, 3.656, 7.501),
			V(0, 0.685, 6.127),
			"tail",
			V(0, 0.213, 2.973)
		),
		mesh("stegosaurus_left_plates", V(1.426, 4.118, 8.727), V(-1.063, 3.135, -1.135)),
		mesh("stegosaurus_right_plates", V(1.426, 4.118, 8.727), V(1.063, 3.135, -0.335)),
	},
}

DinoBodies.ankylosaurus = {
	size = V(8.765, 8.007, 22.132),
	body = {
		mesh("ankylosaurus_body", V(8.2, 6.036, 18.173), V(0, 0.985, 1.979)),
		mesh(
			"ankylosaurus_head",
			V(4.363, 3.98, 6.838),
			V(0, -0.583, -7.647),
			"head",
			V(0, 0.111, -5.432)
		),
		mesh(
			"ankylosaurus_jaws",
			V(2.432, 1.106, 2.386),
			V(0, -2.252, -9.309),
			"head",
			V(0, -0.797, -6.762)
		),
		mesh(
			"ankylosaurus_front_left_leg",
			V(3.613, 3.834, 3.984),
			V(-2.576, -2.086, -5.43),
			"strideA",
			V(-2.3, -0.797, -5.186)
		),
		mesh(
			"ankylosaurus_front_right_leg",
			V(3.613, 3.834, 3.984),
			V(2.576, -2.086, -5.43),
			"strideB",
			V(2.3, -0.797, -5.186)
		),
		mesh(
			"ankylosaurus_hind_left_leg",
			V(3.613, 4.175, 3.966),
			V(-2.576, -1.916, 0.567),
			"strideB",
			V(-2.3, -0.797, 0.472)
		),
		mesh(
			"ankylosaurus_hind_right_leg",
			V(3.613, 4.175, 3.966),
			V(2.576, -1.916, 0.567),
			"strideA",
			V(2.3, -0.797, 0.472)
		),
		mesh(
			"ankylosaurus_tail",
			V(2, 2.82, 6.298),
			V(0, -0.087, 4.365),
			"tail",
			V(0, -0.497, 1.566)
		),
		mesh(
			"ankylosaurus_horns",
			V(6, 2.67, 2.504),
			V(0, -0.631, -8.086),
			"head",
			V(0, -0.797, -8.234)
		),
	},
}

DinoBodies.spinosaurus = {
	size = V(5.642, 13.482, 20.297),
	body = {
		mesh("spinosaurus_body", V(3.132, 3.488, 6.942), V(0, -0.628, 0.256)),
		mesh(
			"spinosaurus_head",
			V(3.682, 5.82, 8.652),
			V(0, 1.949, -5.822),
			"head",
			V(0, 0.084, -2.452)
		),
		mesh(
			"spinosaurus_jaws",
			V(1.59, 1.087, 4.213),
			V(0, 1.089, -7.555),
			"head",
			V(0, 2.259, -4.29)
		),
		mesh(
			"spinosaurus_left_arm",
			V(1.419, 2.978, 3.608),
			V(-1.547, -1.672, -3.416),
			"clawL",
			V(-1.378, -0.841, -2.18)
		),
		mesh(
			"spinosaurus_right_arm",
			V(1.419, 2.978, 3.608),
			V(1.547, -1.672, -3.416),
			"clawR",
			V(1.378, -0.841, -2.18)
		),
		mesh(
			"spinosaurus_left_leg",
			V(2.832, 7.021, 4.986),
			V(-1.405, -3.206, -0.106),
			"strideA",
			V(-1.378, -0.861, 0.569)
		),
		mesh(
			"spinosaurus_right_leg",
			V(2.832, 7.021, 4.986),
			V(1.405, -3.206, -0.106),
			"strideB",
			V(1.378, -0.861, 0.569)
		),
		mesh(
			"spinosaurus_tail",
			V(2.4, 4.108, 7.968),
			V(0, 0.205, 6.164),
			"tail",
			V(0, -0.641, 2.649)
		),
		mesh("spinosaurus_sail", V(0.48, 6.882, 6.869), V(0, 3.3, 0.094)),
	},
}

DinoBodies.brachiosaurus = {
	size = V(7.755, 17.308, 22.462),
	body = {
		mesh("brachiosaurus_body", V(4.66, 7.74, 9.513), V(0, -0.566, -2.272)),
		mesh(
			"brachiosaurus_head",
			V(3.682, 3.626, 4.104),
			V(0, 6.841, -9.179),
			"head",
			V(0, -1.101, -5.045)
		),
		mesh(
			"brachiosaurus_jaws",
			V(2.052, 0.963, 2.475),
			V(0, 5.307, -9.513),
			"head",
			V(0, 6.554, -7.127)
		),
		mesh(
			"brachiosaurus_front_left_leg",
			V(4.155, 7.275, 4.705),
			V(-1.8, -5.016, -4.996),
			"strideA",
			V(-1.8, -2.376, -4.793)
		),
		mesh(
			"brachiosaurus_front_right_leg",
			V(4.155, 7.275, 4.705),
			V(1.8, -5.016, -4.996),
			"strideB",
			V(1.8, -2.376, -4.793)
		),
		mesh(
			"brachiosaurus_hind_left_leg",
			V(4.155, 7.628, 4.815),
			V(-1.8, -4.84, 1.205),
			"strideB",
			V(-1.8, -2.376, 1.003)
		),
		mesh(
			"brachiosaurus_hind_right_leg",
			V(4.155, 7.628, 4.815),
			V(1.8, -4.84, 1.205),
			"strideA",
			V(1.8, -2.376, 1.003)
		),
		mesh(
			"brachiosaurus_tail",
			V(2.6, 3.702, 9.941),
			V(0, -2.582, 6.26),
			"tail",
			V(0, -2.046, 2.031)
		),
		mesh(
			"brachiosaurus_neck",
			V(2.7, 9.355, 5.298),
			V(0, 1.904, -6.12),
			"head",
			V(0, -1.246, -4.969)
		),
	},
}

DinoBodies.t_rex = {
	size = V(7.4, 13, 19.725),
	body = {
		mesh("t_rex_body", V(3.889, 5.93, 6.994), V(0, 0.67, 0.481)),
		mesh("t_rex_head", V(7.4, 7.533, 9.108), V(0, 2.733, -5.308), "head", V(0, 0.463, -2.288)),
		mesh("t_rex_jaws", V(2.988, 1.801, 4.255), V(0, 0.943, -7.097), "head", V(0, 2.9, -3.406)),
		mesh(
			"t_rex_left_arm",
			V(0.851, 1.767, 2.131),
			V(-1.759, -1.094, -2.779),
			"clawL",
			V(-1.663, -0.6, -2.04)
		),
		mesh(
			"t_rex_right_arm",
			V(0.851, 1.767, 2.131),
			V(1.759, -1.094, -2.779),
			"clawR",
			V(1.663, -0.6, -2.04)
		),
		mesh(
			"t_rex_left_leg",
			V(3.428, 7.151, 6.021),
			V(-1.696, -2.892, -0.342),
			"strideA",
			V(-1.663, -0.62, 0.492)
		),
		mesh(
			"t_rex_right_leg",
			V(3.428, 7.151, 6.021),
			V(1.696, -2.892, -0.342),
			"strideB",
			V(1.663, -0.62, 0.492)
		),
		mesh("t_rex_tail", V(2.9, 4.445, 8.068), V(0, 0.36, 5.828), "tail", V(0, -0.4, 2.362)),
		mesh("t_rex_horns", V(3.515, 2.182, 0.887), V(0, 5.167, -5.691), "head", V(0, 2.9, -5.108)),
	},
}

DinoBodies.mosasaurus = {
	size = V(12.4, 8.1, 21.038),
	body = {
		mesh("mosasaurus_body", V(4.073, 8, 15.103), V(0, 0.05, 2.967)),
		mesh(
			"mosasaurus_head",
			V(4.772, 5.037, 7.138),
			V(0, 1.032, -6.95),
			"head",
			V(0, 0.55, -4.181)
		),
		mesh(
			"mosasaurus_jaws",
			V(2.594, 1.929, 4.87),
			V(0, -1.203, -7.475),
			"head",
			V(0, 0.75, -3.694)
		),
		mesh(
			"mosasaurus_left_fin",
			V(5.408, 1.81, 3.893),
			V(-3.496, -0.845, -1.528),
			"wingL",
			V(-1.6, -0.25, -2.581)
		),
		mesh(
			"mosasaurus_right_fin",
			V(5.408, 1.81, 3.893),
			V(3.496, -0.845, -1.528),
			"wingR",
			V(1.6, -0.25, -2.581)
		),
		mesh(
			"mosasaurus_left_rear_fin",
			V(3.772, 1.308, 2.774),
			V(-2.514, -0.596, 3.232),
			"wingL",
			V(-1.3, -0.15, 2.419)
		),
		mesh(
			"mosasaurus_right_rear_fin",
			V(3.772, 1.308, 2.774),
			V(2.514, -0.596, 3.232),
			"wingR",
			V(1.3, -0.15, 2.419)
		),
	},
}

DinoBodies.bone_rex = {
	size = V(7.493, 12.501, 20.464),
	body = {
		mesh("bone_rex_body", V(3.982, 5.7, 6.64), V(0, 0.8, -0.255)),
		mesh(
			"bone_rex_head",
			V(4.772, 4.673, 7.958),
			V(0, 3.063, -6.253),
			"head",
			V(0, 1.15, -3.335)
		),
		mesh(
			"bone_rex_jaws",
			V(2.826, 1.728, 4.025),
			V(0, 1.428, -7.613),
			"head",
			V(0, 3.35, -4.125)
		),
		mesh(
			"bone_rex_horns",
			V(7.493, 2.513, 1.939),
			V(0, 4.994, -5.728),
			"head",
			V(0, 3.35, -5.735)
		),
		mesh(
			"bone_rex_left_arm",
			V(0.843, 2.154, 2.652),
			V(-1.578, -1.273, -4.109),
			"clawL",
			V(-1.3, -0.45, -2.935)
		),
		mesh(
			"bone_rex_right_arm",
			V(0.843, 2.154, 2.652),
			V(1.578, -1.273, -4.109),
			"clawR",
			V(1.3, -0.45, -2.935)
		),
		mesh(
			"bone_rex_left_leg",
			V(2.271, 6.76, 3.564),
			V(-1.55, -2.852, 0.567),
			"strideA",
			V(-1.5, -0.05, 1.865)
		),
		mesh(
			"bone_rex_right_leg",
			V(2.271, 6.76, 3.564),
			V(1.55, -2.852, 0.567),
			"strideB",
			V(1.5, -0.05, 1.865)
		),
		mesh(
			"bone_rex_tail",
			V(1.344, 4.031, 7.598),
			V(0, 1.631, 6.433),
			"tail",
			V(0, 0.25, 2.665)
		),
	},
}

DinoBodies.meteor_dragon = {
	size = V(19.816, 14.736, 19.16),
	body = {
		mesh("meteor_dragon_body", V(3.79, 5.3, 6.496), V(0, -0.312, -1.061)),
		mesh(
			"meteor_dragon_head",
			V(5.6, 5.796, 7.814),
			V(0, 1.507, -5.673),
			"head",
			V(0, -0.206, -3.148)
		),
		mesh(
			"meteor_dragon_jaws",
			V(2.371, 1.427, 3.496),
			V(0, 1.427, -7.27),
			"head",
			V(0, 2.832, -4.156)
		),
		mesh(
			"meteor_dragon_left_arm",
			V(1.201, 2.507, 3.04),
			V(-1.756, -1.972, -3.961),
			"clawL",
			V(-1.615, -1.268, -2.916)
		),
		mesh(
			"meteor_dragon_right_arm",
			V(1.201, 2.507, 3.04),
			V(1.756, -1.972, -3.961),
			"clawR",
			V(1.615, -1.268, -2.916)
		),
		mesh(
			"meteor_dragon_left_leg",
			V(3.279, 7.315, 5.772),
			V(-1.647, -3.68, -1.318),
			"strideA",
			V(-1.615, -1.292, -0.528)
		),
		mesh(
			"meteor_dragon_right_leg",
			V(3.279, 7.315, 5.772),
			V(1.647, -3.68, -1.318),
			"strideB",
			V(1.615, -1.292, -0.528)
		),
		mesh(
			"meteor_dragon_tail",
			V(3.5, 5.785, 8.886),
			V(0, 0.515, 5.137),
			"tail",
			V(0, -1.068, 1.202)
		),
		mesh(
			"meteor_dragon_horns",
			V(4.278, 3.692, 1.504),
			V(0, 5.522, -5.484),
			"head",
			V(0, 2.832, -5.628)
		),
		mesh(
			"meteor_dragon_left_wing",
			V(8.932, 5.953, 2.81),
			V(-5.212, 2.755, -1.212),
			"wingL",
			V(-1.3, 0.532, -2.028)
		),
		mesh(
			"meteor_dragon_right_wing",
			V(8.932, 5.953, 2.81),
			V(5.212, 2.755, -1.212),
			"wingR",
			V(1.3, 0.532, -2.028)
		),
		mesh(
			"meteor_dragon_meteors",
			V(15.386, 2.5, 15.386),
			V(0, 1.682, -0.828),
			"orbit",
			V(0, 1.132, -0.828)
		),
	},
}

DinoBodies.primeval_god = {
	size = V(11.252, 16.74, 15.944),
	body = {
		mesh("primeval_god_body", V(5.684, 7.7, 3.855), V(0, -2.62, -2.325)),
		mesh(
			"primeval_god_head",
			V(4.363, 4.023, 4.946),
			V(0, 2.531, -3.771),
			"head",
			V(0, 1.13, -2.072)
		),
		mesh(
			"primeval_god_jaws",
			V(2.432, 1.506, 3.028),
			V(0, 1.593, -4.176),
			"head",
			V(0, 2.97, -1.3)
		),
		mesh(
			"primeval_god_left_arm",
			V(3.304, 9.048, 6.368),
			V(-3.974, -1.355, -3.415),
			"strideB",
			V(-3.45, 0.808, -2.072)
		),
		mesh(
			"primeval_god_right_arm",
			V(3.304, 9.384, 6.002),
			V(3.974, -1.522, -3.232),
			"strideA",
			V(3.45, 0.808, -2.072)
		),
		mesh(
			"primeval_god_left_leg",
			V(3.123, 5.263, 4.893),
			V(-1.458, -5.71, -3.074),
			"strideA",
			V(-1.35, -3.47, -2.072)
		),
		mesh(
			"primeval_god_right_leg",
			V(3.123, 5.263, 4.893),
			V(1.458, -5.71, -3.074),
			"strideB",
			V(1.35, -3.47, -2.072)
		),
		mesh("primeval_god_plates", V(7.71, 6.062, 1.498), V(0, 1.599, -0.167)),
		mesh(
			"primeval_god_crown",
			V(3.9, 2.464, 3.762),
			V(0, 5.338, -2.909),
			"head",
			V(0, 2.97, -2.772)
		),
		mesh(
			"primeval_god_horns",
			V(4.293, 4.526, 1.5),
			V(0, 6.107, -2.626),
			"head",
			V(0, 2.97, -2.772)
		),
		mesh(
			"primeval_god_tail",
			V(2.4, 4.467, 9.948),
			V(0, -4.284, 2.998),
			"tail",
			V(0, -3.17, -1.072)
		),
		mesh(
			"primeval_god_halo",
			V(10.219, 3.8, 11.8),
			V(0, -1.37, -2.072),
			"orbit",
			V(0, -1.77, -2.072)
		),
	},
}

DinoBodies.pangaea_titan = {
	size = V(15.112, 12.26, 24.648),
	body = {
		mesh("pangaea_titan_body", V(5.832, 4.748, 10.706), V(0, -0.536, -0.79)),
		mesh(
			"pangaea_titan_head",
			V(5.454, 6.5, 9.275),
			V(0, 1.23, -7.687),
			"head",
			V(0, 0.425, -4.028)
		),
		mesh(
			"pangaea_titan_jaws",
			V(3.23, 1.885, 4.082),
			V(0, -0.903, -9.59),
			"head",
			V(0, 0.88, -5.844)
		),
		mesh(
			"pangaea_titan_front_left_leg",
			V(5.058, 6.232, 5.573),
			V(-2.3, -3.014, -4.044),
			"strideA",
			V(-2.3, -0.8, -3.74)
		),
		mesh(
			"pangaea_titan_front_right_leg",
			V(5.058, 6.232, 5.573),
			V(2.3, -3.014, -4.044),
			"strideB",
			V(2.3, -0.8, -3.74)
		),
		mesh(
			"pangaea_titan_hind_left_leg",
			V(5.058, 6.716, 5.54),
			V(-2.3, -2.772, 3.094),
			"strideB",
			V(-2.3, -0.8, 2.884)
		),
		mesh(
			"pangaea_titan_hind_right_leg",
			V(5.058, 6.716, 5.54),
			V(2.3, -2.772, 3.094),
			"strideA",
			V(2.3, -0.8, 2.884)
		),
		mesh(
			"pangaea_titan_tail",
			V(3.12, 3.343, 8.818),
			V(0, -0.661, 7.915),
			"tail",
			V(0, -0.52, 4.316)
		),
		mesh("pangaea_titan_continent", V(8.2, 5.313, 9), V(0, 3.474, -0.284)),
		mesh(
			"pangaea_titan_horns",
			V(9.447, 3.265, 2.235),
			V(0, 2.952, -7.667),
			"head",
			V(0, 0.88, -7.684)
		),
		mesh(
			"pangaea_titan_fossils",
			V(15.112, 2.7, 13.097),
			V(0, -0.22, 1.427),
			"orbit",
			V(0, -0.62, -0.284)
		),
	},
}

return DinoBodies
