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
	size = V(4.2, 9.86, 12.8),
	body = {
		mesh("compy_body", V(2.6, 4.59, 5.4), V(0, 0.085, -1.5)),
		mesh("compy_head", V(2.213, 3.591, 3.823), V(0, 3.157, -4.51), "head", V(0, 1.755, -3.5)),
		mesh(
			"compy_left_arm",
			V(1.417, 1.892, 2.631),
			V(-1.2, -0.911, -3.32),
			"clawL",
			V(-1, -0.445, -2.5)
		),
		mesh(
			"compy_right_arm",
			V(1.425, 1.904, 2.647),
			V(1.4, -0.899, -3.33),
			"clawR",
			V(1, -0.445, -2.5)
		),
		mesh(
			"compy_left_leg",
			V(1.843, 4.7, 3.482),
			V(-1, -2.587, -1.14),
			"strideA",
			V(-1, -1.445, -0.7)
		),
		mesh(
			"compy_right_leg",
			V(1.854, 4.728, 3.502),
			V(1, -2.575, -1.15),
			"strideB",
			V(1, -1.445, -0.7)
		),
		mesh("compy_tail", V(1.865, 2.994, 6.838), V(0, -0.013, 3.04), "tail", V(0, -0.645, 0.7)),
	},
}

DinoBodies.egg_hatchling = {
	size = V(6.6, 9.01, 9),
	body = {
		mesh("egg_hatchling_body", V(5, 4.25, 5), V(0, -1.53, -0.8)),
		mesh(
			"egg_hatchling_head",
			V(3.823, 3.249, 4.225),
			V(0, 1.712, -2.21),
			"head",
			V(0, 0.33, -1.58)
		),
		mesh(
			"egg_hatchling_cap",
			V(3.441, 1.548, 3.441),
			V(0, 3.764, -1.62),
			"head",
			V(0, 0.33, -1.58)
		),
		mesh(
			"egg_hatchling_frill",
			V(3.461, 2.942, 2.647),
			V(0, 1.566, 0.37),
			"head",
			V(0, 0.9, -0.44)
		),
		mesh(
			"egg_hatchling_left_arm",
			V(2.253, 1.567, 3.072),
			V(-2.2, -0.802, -3.04),
			"strideB",
			V(-1.71, -0.62, -2.34)
		),
		mesh(
			"egg_hatchling_right_arm",
			V(2.266, 1.576, 3.09),
			V(2.2, -0.79, -3.05),
			"strideA",
			V(1.71, -0.62, -2.34)
		),
		mesh(
			"egg_hatchling_left_leg",
			V(1.865, 2.642, 3.108),
			V(-1.2, -3.158, -2.06),
			"strideA",
			V(-1.14, -3.28, -1.2)
		),
		mesh(
			"egg_hatchling_right_leg",
			V(1.876, 2.657, 3.126),
			V(1.2, -3.146, -2.07),
			"strideB",
			V(1.14, -3.28, -1.2)
		),
		mesh(
			"egg_hatchling_tail",
			V(1.886, 2.316, 4.402),
			V(0, -2.454, 2.32),
			"tail",
			V(0, -2.71, 1.08)
		),
	},
}

DinoBodies.dilophosaurus = {
	size = V(7.8, 11.73, 13.8),
	body = {
		mesh("dilophosaurus_body", V(2.6, 5.95, 5.8), V(0, 0, -1.4)),
		mesh(
			"dilophosaurus_frill",
			V(7.847, 7.354, 1.408),
			V(0, 2.222, -3.41),
			"head",
			V(0, 1.764, -3.408)
		),
		mesh(
			"dilophosaurus_head",
			V(2.226, 3.957, 3.846),
			V(0, 3.424, -5.02),
			"head",
			V(0, 1.764, -3.408)
		),
		mesh(
			"dilophosaurus_left_arm",
			V(1.832, 2.25, 3.054),
			V(-1.4, -1.494, -3.63),
			"clawL",
			V(-1.104, -0.812, -2.672)
		),
		mesh(
			"dilophosaurus_right_arm",
			V(1.843, 2.263, 3.072),
			V(1.6, -1.482, -3.64),
			"clawR",
			V(1.104, -0.812, -2.672)
		),
		mesh(
			"dilophosaurus_left_leg",
			V(2.266, 5.078, 3.914),
			V(-1, -3.34, -0.85),
			"strideA",
			V(-1.104, -2.1, -0.464)
		),
		mesh(
			"dilophosaurus_right_leg",
			V(2.279, 5.107, 3.937),
			V(1.2, -3.328, -0.86),
			"strideB",
			V(1.104, -2.1, -0.464)
		),
		mesh(
			"dilophosaurus_tail",
			V(2.292, 2.303, 7.294),
			V(0, -1.276, 3.33),
			"tail",
			V(0, -1.548, 1.008)
		),
	},
}

DinoBodies.pachycephalosaurus = {
	size = V(5, 10.2, 13.6),
	body = {
		mesh("pachycephalosaurus_body", V(3, 4.59, 5.8), V(0, 0.085, -1.7)),
		mesh(
			"pachycephalosaurus_head",
			V(2.616, 2.565, 3.823),
			V(0, 1.967, -4.91),
			"head",
			V(0, 1.425, -3.692)
		),
		mesh(
			"pachycephalosaurus_dome",
			V(5.06, 3.613, 3.846),
			V(0, 3.339, -3.92),
			"head",
			V(0, 1.425, -3.692)
		),
		mesh(
			"pachycephalosaurus_left_arm",
			V(1.832, 2.942, 2.647),
			V(-1.4, -0.899, -3.53),
			"strideB",
			V(-1.288, -0.231, -2.772)
		),
		mesh(
			"pachycephalosaurus_right_arm",
			V(1.843, 2.959, 2.662),
			V(1.6, -0.887, -3.54),
			"strideA",
			V(1.288, -0.231, -2.772)
		),
		mesh(
			"pachycephalosaurus_left_leg",
			V(2.678, 5.078, 4.326),
			V(-1.2, -2.575, -1.15),
			"strideA",
			V(-1.214, -1.335, -0.564)
		),
		mesh(
			"pachycephalosaurus_right_leg",
			V(2.694, 5.107, 4.351),
			V(1.2, -2.563, -1.16),
			"strideB",
			V(1.214, -1.335, -0.564)
		),
		mesh(
			"pachycephalosaurus_tail",
			V(2.292, 3.011, 7.294),
			V(0, -0.851, 3.23),
			"tail",
			V(0, -0.783, 0.908)
		),
	},
}

DinoBodies.parasaur = {
	size = V(4.6, 12.58, 15.2),
	body = {
		mesh("parasaur_body", V(3.8, 5.95, 7.8), V(0, -0.425, -1.3)),
		mesh(
			"parasaur_head",
			V(2.213, 2.223, 3.823),
			V(0, 2.137, -5.71),
			"head",
			V(0, 1.525, -4.492)
		),
		mesh(
			"parasaur_crest",
			V(1.417, 4.645, 6.679),
			V(0, 4.019, -3.12),
			"head",
			V(0, 2.029, -4.66)
		),
		mesh(
			"parasaur_front_left_leg",
			V(1.425, 4.673, 2.24),
			V(-1, -3.789, -2.53),
			"strideA",
			V(-1.075, -2.843, -2.308)
		),
		mesh(
			"parasaur_front_right_leg",
			V(1.434, 4.7, 2.253),
			V(1.2, -3.777, -2.54),
			"strideB",
			V(1.075, -2.843, -2.308)
		),
		mesh(
			"parasaur_hind_left_leg",
			V(2.266, 5.778, 3.09),
			V(-1.2, -3.425, 0.25),
			"strideB",
			V(-1.176, -2.541, 0.38)
		),
		mesh(
			"parasaur_hind_right_leg",
			V(2.279, 5.812, 3.108),
			V(1.2, -3.413, 0.24),
			"strideA",
			V(1.176, -2.541, 0.38)
		),
		mesh(
			"parasaur_tail",
			V(2.709, 3.011, 7.711),
			V(0, -1.191, 3.83),
			"tail",
			V(0, -1.499, 1.724)
		),
	},
}

DinoBodies.pterodactyl = {
	size = V(22.6, 8.84, 14.2),
	body = {
		mesh("pterodactyl_body", V(2.2, 3.91, 5), V(0, -0.255, 0)),
		mesh(
			"pterodactyl_head",
			V(1.811, 1.881, 2.213),
			V(0, 1.627, -2.41),
			"head",
			V(0, 1.055, -2)
		),
		mesh(
			"pterodactyl_beak",
			V(1.012, 3.613, 9.918),
			V(0, 2.659, -2.22),
			"head",
			V(0, 1.055, -2)
		),
		mesh(
			"pterodactyl_left_wing",
			V(11.198, 2.596, 7.94),
			V(-5.6, 0.631, 0.57),
			"wingL",
			V(-0.96, -0.385, 0.56)
		),
		mesh(
			"pterodactyl_right_wing",
			V(11.264, 2.611, 7.987),
			V(5.8, 0.643, 0.56),
			"wingR",
			V(0.96, -0.385, 0.56)
		),
		mesh(
			"pterodactyl_left_leg",
			V(1.442, 3.327, 1.442),
			V(-0.8, -2.745, 1.95),
			"strideA",
			V(-0.64, -1.985, 1.68)
		),
		mesh(
			"pterodactyl_right_leg",
			V(1.45, 3.346, 1.45),
			V(1, -2.733, 1.94),
			"strideB",
			V(0.64, -1.985, 1.68)
		),
		mesh(
			"pterodactyl_tail",
			V(1.459, 1.24, 5.627),
			V(0, -1.021, 4.33),
			"tail",
			V(0, -1.185, 2.32)
		),
	},
}

DinoBodies.raptor = {
	size = V(5.8, 11.56, 17.6),
	body = {
		mesh("raptor_body", V(2.6, 5.27, 7), V(0, 0.425, -2.1)),
		mesh(
			"raptor_head",
			V(2.616, 3.933, 5.835),
			V(0, 3.837, -5.91),
			"head",
			V(0, 2.217, -4.768)
		),
		mesh(
			"raptor_left_arm",
			V(2.226, 3.957, 5.465),
			V(-1.6, -1.421, -3.52),
			"clawL",
			V(-1.204, -0.191, -3.392)
		),
		mesh(
			"raptor_right_arm",
			V(2.24, 3.98, 5.497),
			V(1.8, -1.409, -3.53),
			"clawR",
			V(1.204, -0.191, -3.392)
		),
		mesh(
			"raptor_left_leg",
			V(2.662, 5.745, 4.71),
			V(-1.2, -2.927, -1.54),
			"strideA",
			V(-1.204, -1.395, -0.812)
		),
		mesh(
			"raptor_right_leg",
			V(2.678, 5.778, 4.738),
			V(1.4, -2.915, -1.55),
			"strideB",
			V(1.204, -1.395, -0.812)
		),
		mesh("raptor_tail", V(2.694, 3.699, 9.324), V(0, 0.327, 4.24), "tail", V(0, -0.707, 0.908)),
	},
}

DinoBodies.triceratops = {
	size = V(8.2, 9.86, 16.8),
	body = {
		mesh("triceratops_body", V(4.6, 4.93, 5.8), V(0, -0.085, 1.1)),
		mesh(
			"triceratops_frill",
			V(8.249, 5.644, 1.408),
			V(0, 2.137, -1.51),
			"head",
			V(0, 0.175, -1.684)
		),
		mesh(
			"triceratops_head",
			V(3.036, 3.613, 5.06),
			V(0, -0.231, -4.32),
			"head",
			V(0, 0.175, -1.996)
		),
		mesh(
			"triceratops_horns",
			V(4.683, 6.057, 5.904),
			V(0, 1.651, -5.53),
			"head",
			V(0, 0.175, -1.996)
		),
		mesh(
			"triceratops_front_left_leg",
			V(1.843, 4.352, 3.072),
			V(-1.4, -2.757, -0.94),
			"strideA",
			V(-1.466, -2.165, -0.592)
		),
		mesh(
			"triceratops_front_right_leg",
			V(1.854, 4.378, 3.09),
			V(1.4, -2.745, -0.95),
			"strideB",
			V(1.466, -2.165, -0.592)
		),
		mesh(
			"triceratops_hind_left_leg",
			V(2.279, 4.755, 3.108),
			V(-1.4, -2.563, 2.44),
			"strideB",
			V(-1.466, -2.056, 2.84)
		),
		mesh(
			"triceratops_hind_right_leg",
			V(2.292, 4.783, 3.126),
			V(1.6, -2.551, 2.43),
			"strideA",
			V(1.466, -2.056, 2.84)
		),
		mesh(
			"triceratops_tail",
			V(2.725, 4.098, 6.498),
			V(0, -0.839, 5.22),
			"tail",
			V(0, -0.761, 3.776)
		),
	},
}

DinoBodies.stegosaurus = {
	size = V(5, 9.52, 16),
	body = {
		mesh("stegosaurus_body", V(3.8, 4.25, 8.6), V(0, -0.085, -2.1)),
		mesh("stegosaurus_left_plates", V(1.408, 5.986, 7.444), V(-0.8, 1.797, -1.51)),
		mesh("stegosaurus_right_plates", V(1.417, 5.677, 7.084), V(1, 1.639, -0.92)),
		mesh(
			"stegosaurus_head",
			V(1.832, 1.558, 2.647),
			V(0, -1.579, -6.73),
			"head",
			V(0, -1.599, -5.652)
		),
		mesh(
			"stegosaurus_front_left_leg",
			V(1.843, 3.656, 2.662),
			V(-1.2, -2.757, -3.34),
			"strideA",
			V(-1.216, -2.283, -2.916)
		),
		mesh(
			"stegosaurus_front_right_leg",
			V(1.854, 3.677, 2.678),
			V(1.4, -2.745, -3.35),
			"strideB",
			V(1.216, -2.283, -2.916)
		),
		mesh(
			"stegosaurus_hind_left_leg",
			V(2.279, 5.107, 3.108),
			V(-1.2, -2.223, 0.04),
			"strideB",
			V(-1.216, -1.523, 0.276)
		),
		mesh(
			"stegosaurus_hind_right_leg",
			V(2.292, 5.137, 3.126),
			V(1.2, -2.211, 0.03),
			"strideA",
			V(1.216, -1.523, 0.276)
		),
		mesh(
			"stegosaurus_tail",
			V(5.24, 4.454, 8.174),
			V(0, 0.521, 4.02),
			"tail",
			V(0, -0.231, 1.644)
		),
	},
}

DinoBodies.ankylosaurus = {
	size = V(8.2, 5.61, 16.2),
	body = {
		mesh("ankylosaurus_body", V(8.2, 4.25, 6.6), V(0, 0.68, -1.8)),
		mesh(
			"ankylosaurus_head",
			V(5.432, 2.907, 3.42),
			V(0, 0.692, -6.41),
			"head",
			V(0, 0.17, -5)
		),
		mesh(
			"ankylosaurus_front_left_leg",
			V(2.226, 3.269, 3.846),
			V(-1.8, -1.166, -4.62),
			"strideA",
			V(-1.92, -1.062, -3.88)
		),
		mesh(
			"ankylosaurus_front_right_leg",
			V(2.24, 3.288, 3.868),
			V(2, -1.154, -4.63),
			"strideB",
			V(1.92, -1.062, -3.88)
		),
		mesh(
			"ankylosaurus_hind_left_leg",
			V(2.253, 3.308, 3.891),
			V(-1.8, -1.142, -0.84),
			"strideB",
			V(-1.92, -1.094, -0.2)
		),
		mesh(
			"ankylosaurus_hind_right_leg",
			V(2.266, 3.327, 3.914),
			V(2, -1.13, -0.85),
			"strideA",
			V(1.92, -1.094, -0.2)
		),
		mesh(
			"ankylosaurus_tail",
			V(6.009, 3.699, 8.495),
			V(0, 1.092, 3.94),
			"tail",
			V(0, 0.33, 0.92)
		),
	},
}

DinoBodies.spinosaurus = {
	size = V(6.2, 12.75, 18.2),
	body = {
		mesh("spinosaurus_body", V(3.4, 5.27, 8.2), V(0, -0.17, -1.2)),
		mesh("spinosaurus_sail", V(0.201, 6.328, 6.237), V(0, 3.242, 0.19)),
		mesh(
			"spinosaurus_head",
			V(2.226, 3.269, 5.06),
			V(0, 2.744, -6.62),
			"head",
			V(0, 1.58, -4.52)
		),
		mesh(
			"spinosaurus_jaws",
			V(1.832, 1.558, 3.868),
			V(0, 1.056, -7.23),
			"head",
			V(0, 1.3, -4.52)
		),
		mesh(
			"spinosaurus_left_arm",
			V(2.253, 4.352, 4.301),
			V(-2, -1.652, -3.84),
			"clawL",
			V(-1.4, -0.24, -2.56)
		),
		mesh(
			"spinosaurus_right_arm",
			V(2.266, 4.378, 4.326),
			V(2, -1.64, -3.85),
			"clawR",
			V(1.4, -0.24, -2.56)
		),
		mesh(
			"spinosaurus_left_leg",
			V(2.694, 6.164, 4.766),
			V(-1.4, -3.328, -0.26),
			"strideA",
			V(-1.4, -1.64, 0.38)
		),
		mesh(
			"spinosaurus_right_leg",
			V(2.709, 6.2, 4.793),
			V(1.4, -3.316, -0.27),
			"strideB",
			V(1.4, -1.64, 0.38)
		),
		mesh(
			"spinosaurus_tail",
			V(2.725, 4.454, 8.594),
			V(0, -0.414, 4.92),
			"tail",
			V(0, -1.08, 2.2)
		),
	},
}

DinoBodies.brachiosaurus = {
	size = V(5, 14.28, 17),
	body = {
		mesh("brachiosaurus_body", V(4.6, 6.63, 6.2), V(0, -0.595, -1.2)),
		mesh(
			"brachiosaurus_neck",
			V(2.616, 8.722, 5.03),
			V(0, 2.817, -4.21),
			"head",
			V(0, -0.187, -3.568)
		),
		mesh(
			"brachiosaurus_head",
			V(1.822, 0.516, 3.036),
			V(0, 6.739, -7.02),
			"head",
			V(0, 6.885, -6.152)
		),
		mesh(
			"brachiosaurus_front_left_leg",
			V(1.832, 6.057, 2.647),
			V(-1.2, -4.129, -3.03),
			"strideA",
			V(-1.224, -2.54, -2.752)
		),
		mesh(
			"brachiosaurus_front_right_leg",
			V(1.843, 6.093, 2.662),
			V(1.2, -4.117, -3.04),
			"strideB",
			V(1.224, -2.54, -2.752)
		),
		mesh(
			"brachiosaurus_hind_left_leg",
			V(2.266, 5.778, 3.09),
			V(-1.2, -4.275, 0.35),
			"strideB",
			V(-1.278, -3.274, 0.648)
		),
		mesh(
			"brachiosaurus_hind_right_leg",
			V(2.279, 5.812, 3.108),
			V(1.4, -4.263, 0.34),
			"strideA",
			V(1.278, -3.274, 0.648)
		),
		mesh(
			"brachiosaurus_tail",
			V(3.96, 4.074, 8.544),
			V(0.6, -2.381, 4.33),
			"tail",
			V(0, -2.091, 1.736)
		),
	},
}

DinoBodies.t_rex = {
	size = V(7, 12.58, 17.8),
	body = {
		mesh("t_rex_body", V(3.8, 7.31, 8.2), V(0, 1.615, -1)),
		mesh("t_rex_head", V(3.823, 3.933, 5.432), V(0, 4.347, -5.81), "head", V(0, 3.095, -3.68)),
		mesh("t_rex_jaws", V(3.036, 2.581, 5.06), V(0, 1.979, -6.42), "head", V(0, 2.535, -3.68)),
		mesh(
			"t_rex_left_arm",
			V(1.425, 2.596, 2.647),
			V(-1.8, 0.291, -3.43),
			"clawL",
			V(-1.54, 0.995, -2.56)
		),
		mesh(
			"t_rex_right_arm",
			V(1.434, 2.611, 2.662),
			V(1.8, 0.303, -3.44),
			"clawR",
			V(1.54, 0.995, -2.56)
		),
		mesh(
			"t_rex_left_leg",
			V(3.502, 7.529, 5.562),
			V(-1.6, -2.575, -0.05),
			"strideA",
			V(-1.68, -0.685, 0.52)
		),
		mesh(
			"t_rex_right_leg",
			V(3.522, 7.573, 5.594),
			V(1.8, -2.563, -0.06),
			"strideB",
			V(1.68, -0.685, 0.52)
		),
		mesh("t_rex_tail", V(3.126, 3.72, 8.544), V(0, 0.169, 4.73), "tail", V(0, -0.265, 2.34)),
	},
}

DinoBodies.mosasaurus = {
	size = V(13.4, 7.82, 19.6),
	body = {
		mesh("mosasaurus_body", V(3.8, 5.27, 9), V(0, -0.935, -0.7)),
		mesh(
			"mosasaurus_head",
			V(4.628, 2.907, 6.237),
			V(0, -0.583, -6.71),
			"head",
			V(0, -1.513, -4.292)
		),
		mesh(
			"mosasaurus_jaws",
			V(2.631, 2.237, 5.06),
			V(0, -2.271, -7.32),
			"head",
			V(0, -2.057, -4.292)
		),
		mesh(
			"mosasaurus_left_fin",
			V(5.497, 1.904, 5.09),
			V(-3.8, -2.939, -0.93),
			"wingL",
			V(-1.632, -2.329, -2.116)
		),
		mesh(
			"mosasaurus_right_fin",
			V(5.53, 1.915, 5.12),
			V(4, -2.927, -0.94),
			"wingR",
			V(1.632, -2.329, -2.116)
		),
		mesh(
			"mosasaurus_left_rear_fin",
			V(3.914, 1.576, 3.502),
			V(-2.6, -2.915, 2.85),
			"wingL",
			V(-1.088, -2.465, 1.964)
		),
		mesh(
			"mosasaurus_right_rear_fin",
			V(3.937, 1.585, 3.522),
			V(2.8, -2.903, 2.84),
			"wingR",
			V(1.088, -2.465, 1.964)
		),
		mesh(
			"mosasaurus_tail",
			V(2.709, 7.971, 8.961),
			V(0, 0.169, 5.43),
			"tail",
			V(0, -2.057, 2.78)
		),
	},
}

DinoBodies.bone_rex = {
	size = V(6.6, 13.77, 18.4),
	body = {
		mesh("bone_rex_body", V(4.2, 7.65, 7), V(0, 0.17, -1.1)),
		mesh("bone_rex_head", V(6.64, 5.302, 5.432), V(0, 4.262, -6.51), "head", V(0, 2.16, -4.3)),
		mesh("bone_rex_jaws", V(3.036, 2.581, 4.655), V(0, 1.214, -6.92), "head", V(0, 1.6, -4.58)),
		mesh(
			"bone_rex_left_arm",
			V(1.425, 2.942, 3.054),
			V(-2, -0.814, -4.33),
			"clawL",
			V(-1.4, 0.34, -3.18)
		),
		mesh(
			"bone_rex_right_arm",
			V(1.434, 2.959, 3.072),
			V(2.2, -0.802, -4.34),
			"clawR",
			V(1.4, 0.34, -3.18)
		),
		mesh(
			"bone_rex_left_leg",
			V(2.678, 6.829, 4.738),
			V(-1.8, -3.51, -0.75),
			"strideA",
			V(-1.54, -1.2, 0.74)
		),
		mesh(
			"bone_rex_right_leg",
			V(2.694, 6.869, 4.766),
			V(2, -3.498, -0.76),
			"strideB",
			V(1.54, -1.2, 0.74)
		),
		mesh(
			"bone_rex_tail",
			V(3.126, 3.366, 8.128),
			V(0.4, -0.426, 5.23),
			"tail",
			V(0, -0.78, 1.86)
		),
	},
}

DinoBodies.meteor_dragon = {
	size = V(17.4, 13.43, 15.6),
	body = {
		mesh("meteor_dragon_body", V(3.4, 7.31, 6.6), V(0, -0.85, -1.9)),
		mesh(
			"meteor_dragon_head",
			V(5.432, 5.644, 4.628),
			V(0, 3.922, -5.51),
			"head",
			V(0, 1.94, -4.388)
		),
		mesh(
			"meteor_dragon_jaws",
			V(2.226, 1.548, 3.036),
			V(0, 1.214, -6.32),
			"head",
			V(0, 1.492, -4.388)
		),
		mesh(
			"meteor_dragon_left_wing",
			V(8.348, 9.172, 1.832),
			V(-4.6, 0.886, -1.53),
			"wingL",
			V(-1.232, -1.084, -1.364)
		),
		mesh(
			"meteor_dragon_right_wing",
			V(8.397, 9.226, 1.843),
			V(4.6, 0.898, -1.54),
			"wingR",
			V(1.232, -1.084, -1.364)
		),
		mesh(
			"meteor_dragon_left_arm",
			V(2.266, 3.677, 3.502),
			V(-1.8, -2.32, -3.95),
			"clawL",
			V(-1.344, -1.308, -2.82)
		),
		mesh(
			"meteor_dragon_right_arm",
			V(2.279, 3.699, 3.522),
			V(2, -2.308, -3.96),
			"clawR",
			V(1.344, -1.308, -2.82)
		),
		mesh(
			"meteor_dragon_left_leg",
			V(2.709, 5.491, 4.793),
			V(-1.4, -3.996, -0.97),
			"strideA",
			V(-1.456, -2.876, -0.58)
		),
		mesh(
			"meteor_dragon_right_leg",
			V(2.725, 5.523, 4.821),
			V(1.4, -3.984, -0.98),
			"strideB",
			V(1.456, -2.876, -0.58)
		),
		mesh(
			"meteor_dragon_tail",
			V(4.848, 4.48, 8.643),
			V(1, -2.612, 3.61),
			"tail",
			V(0, -2.876, 0.764)
		),
		mesh(
			"meteor_dragon_meteors",
			V(9.964, 2.343, 9.964),
			V(0.2, -4.13, -1.6),
			"orbit",
			V(0, -0.86, -1.7)
		),
	},
}

DinoBodies.primeval_god = {
	size = V(11.4, 13.94, 14),
	body = {
		mesh("primeval_god_body", V(9, 7.99, 4.2), V(0, -0.765, -1.5)),
		mesh("primeval_god_plates", V(3.018, 8.38, 3.823), V(0, -0.243, 1.29)),
		mesh(
			"primeval_god_head",
			V(2.631, 4.989, 5.87),
			V(0, 1.809, -3.52),
			"head",
			V(0, 1.035, -2.4)
		),
		mesh(
			"primeval_god_crown",
			V(8.755, 5.019, 2.647),
			V(0, 4.541, -2.73),
			"head",
			V(0, 1.035, -2.4)
		),
		mesh(
			"primeval_god_jaws",
			V(2.662, 2.263, 3.072),
			V(0, 0.473, -5.14),
			"head",
			V(0, 1.255, -2.62)
		),
		mesh(
			"primeval_god_left_arm",
			V(2.678, 4.728, 4.738),
			V(-3, -1.215, -3.15),
			"strideB",
			V(-2.2, -0.065, -1.74)
		),
		mesh(
			"primeval_god_right_arm",
			V(2.694, 4.755, 4.766),
			V(3, -1.203, -3.16),
			"strideA",
			V(2.2, -0.065, -1.74)
		),
		mesh(
			"primeval_god_left_leg",
			V(2.709, 5.137, 4.793),
			V(-1.4, -4.421, -1.57),
			"strideA",
			V(-1.43, -3.365, -0.75)
		),
		mesh(
			"primeval_god_right_leg",
			V(2.725, 5.167, 4.821),
			V(1.6, -4.409, -1.58),
			"strideB",
			V(1.43, -3.365, -0.75)
		),
		mesh(
			"primeval_god_tail",
			V(6.535, 4.838, 8.221),
			V(-1.8, -3.887, 3.01),
			"tail",
			V(0, -3.145, 0.46)
		),
		mesh(
			"primeval_god_halo",
			V(12.084, 1.982, 12.084),
			V(0, -4.045, -1.4),
			"orbit",
			V(0, -0.285, -1.3)
		),
	},
}

DinoBodies.pangaea_titan = {
	size = V(10.2, 10.37, 16.4),
	body = {
		mesh("pangaea_titan_body", V(6.6, 4.93, 8.6), V(0, -0.85, -0.5)),
		mesh("pangaea_titan_continent", V(5.835, 6.67, 6.64), V(0, 1.542, 0.89)),
		mesh(
			"pangaea_titan_snout",
			V(7.084, 5.677, 5.87),
			V(0, 2.404, -5.32),
			"head",
			V(0, 0.66, -3.444)
		),
		mesh(
			"pangaea_titan_head",
			V(2.647, 2.596, 2.647),
			V(0, 1.906, -4.53),
			"head",
			V(0, 0.66, -3.444)
		),
		mesh(
			"pangaea_titan_jaws",
			V(2.253, 1.915, 3.072),
			V(0, -0.632, -5.54),
			"head",
			V(0, 0.516, -4.164)
		),
		mesh(
			"pangaea_titan_left_front_leg",
			V(2.266, 4.378, 3.09),
			V(-1.8, -3, -1.55),
			"strideA",
			V(-1.512, -1.932, -1.14)
		),
		mesh(
			"pangaea_titan_right_front_leg",
			V(2.279, 4.403, 3.108),
			V(2, -2.988, -1.56),
			"strideB",
			V(1.512, -1.932, -1.14)
		),
		mesh(
			"pangaea_titan_left_back_leg",
			V(2.292, 4.429, 3.126),
			V(-1.8, -2.976, 2.43),
			"strideB",
			V(-1.512, -1.932, 2.748)
		),
		mesh(
			"pangaea_titan_right_back_leg",
			V(2.306, 4.454, 3.144),
			V(1.8, -2.964, 2.42),
			"strideA",
			V(1.512, -1.932, 2.748)
		),
		mesh(
			"pangaea_titan_tail",
			V(6.956, 5.196, 6.956),
			V(1.8, -0.742, 4.81),
			"tail",
			V(0, -1.5, 3.324)
		),
		mesh(
			"pangaea_titan_fossils",
			V(8.268, 3.063, 7.844),
			V(0, -2.09, 0.2),
			"orbit",
			V(0, -2.22, 0.3)
		),
	},
}

return DinoBodies
