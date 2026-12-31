--!strict
-- The creatures of the planet Olympus. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local OlympusBodies: { [string]: Sculpted } = {}

OlympusBodies.winged_sandal = {
	size = V(12.2, 6.97, 9.6),
	body = {
		mesh("winged_sandal_body", V(3, 4.93, 5.8), V(0, -1.02, 0.1)),
		mesh(
			"winged_sandal_head",
			V(2.616, 4.276, 3.42),
			V(0, 0.862, -3.11),
			"head",
			V(0, -0.6, -1.9)
		),
		mesh(
			"winged_sandal_left_wing",
			V(5.465, 5.333, 1.012),
			V(-3.4, 0.874, 1.28),
			"wingL",
			V(-1.2, -0.2, 1.3)
		),
		mesh(
			"winged_sandal_right_wing",
			V(5.497, 5.365, 1.018),
			V(3.4, 0.886, 1.27),
			"wingR",
			V(1.2, -0.2, 1.3)
		),
		mesh(
			"winged_sandal_left_leg",
			V(1.434, 1.915, 2.253),
			V(-0.8, -2.332, -0.34),
			"strideA",
			V(-0.72, -2, 0.1)
		),
		mesh(
			"winged_sandal_right_leg",
			V(1.442, 1.926, 2.266),
			V(0.8, -2.32, -0.35),
			"strideB",
			V(0.72, -2, 0.1)
		),
		mesh(
			"winged_sandal_tail",
			V(2.279, 1.937, 2.694),
			V(0, -0.098, 3.44),
			"tail",
			V(0, -0.6, 2.5)
		),
	},
}

OlympusBodies.amphora_crab = {
	size = V(9.4, 8.16, 10.4),
	body = {
		mesh("amphora_crab_body", V(5.8, 7.65, 6.2), V(0, 0.255, 2.1)),
		mesh(
			"amphora_crab_head",
			V(4.628, 3.249, 3.823),
			V(0, -1.773, -1.91),
			"head",
			V(0, -2.455, -0.42)
		),
		mesh(
			"amphora_crab_left_claw",
			V(3.846, 2.237, 5.465),
			V(-2.8, -2.101, -2.52),
			"clawL",
			V(-1.71, -2.645, -0.04)
		),
		mesh(
			"amphora_crab_right_claw",
			V(3.868, 2.25, 5.497),
			V(2.8, -2.089, -2.53),
			"clawR",
			V(1.71, -2.645, -0.04)
		),
		mesh(
			"amphora_crab_left_legs",
			V(3.072, 2.611, 5.939),
			V(-2.4, -2.757, 1.66),
			"skitterA",
			V(-1.52, -2.835, 1.48)
		),
		mesh(
			"amphora_crab_right_legs",
			V(3.09, 2.627, 5.974),
			V(2.4, -2.745, 1.65),
			"skitterB",
			V(1.52, -2.835, 1.48)
		),
	},
}

OlympusBodies.wisdom_owl = {
	size = V(7.8, 11.73, 6.8),
	body = {
		mesh("wisdom_owl_body", V(4.2, 4.93, 4.6), V(0, -2.38, -1.1)),
		mesh(
			"wisdom_owl_head",
			V(4.225, 3.249, 4.225),
			V(0, 1.202, -1.31),
			"head",
			V(0, -0.25, -0.9)
		),
		mesh(
			"wisdom_owl_helmet",
			V(4.655, 4.989, 5.465),
			V(0, 3.424, -0.72),
			"head",
			V(0, -0.25, -0.9)
		),
		mesh(
			"wisdom_owl_left_wing",
			V(1.832, 4.673, 3.054),
			V(-2.8, -2.174, -0.33),
			"wingL",
			V(-1.71, -0.63, -0.52)
		),
		mesh(
			"wisdom_owl_right_wing",
			V(1.843, 4.7, 3.072),
			V(3, -2.162, -0.34),
			"wingR",
			V(1.71, -0.63, -0.52)
		),
		mesh(
			"wisdom_owl_left_leg",
			V(1.854, 2.276, 2.266),
			V(-0.8, -4.7, -1.35),
			"strideA",
			V(-0.874, -4.43, -0.71)
		),
		mesh(
			"wisdom_owl_right_leg",
			V(3.522, 2.29, 3.108),
			V(1, -4.688, -1.56),
			"strideB",
			V(0.874, -4.43, -0.71)
		),
		mesh("wisdom_owl_tail", V(3.126, 1.594, 3.126), V(0, -4.506, 1.83), "tail", V(0, -4.05, 1)),
	},
}

OlympusBodies.satyr = {
	size = V(6.6, 11.73, 5.2),
	body = {
		mesh("satyr_body", V(3, 4.59, 2.6), V(0, -0.51, 0.3)),
		mesh("satyr_head", V(5.03, 4.276, 3.42), V(0, 2.052, 0.09), "head", V(0, 1.288, 0.114)),
		mesh("satyr_horns", V(4.25, 2.925, 3.846), V(0, 4.444, 0.68), "head", V(0, 1.288, 0.114)),
		mesh(
			"satyr_left_arm",
			V(3.054, 2.596, 3.054),
			V(-1.6, 0.036, -0.73),
			"strideB",
			V(-1.674, 0.73, 0.3)
		),
		mesh(
			"satyr_right_arm",
			V(4.71, 2.959, 3.482),
			V(1, 0.048, -0.94),
			"strideA",
			V(1.674, 0.73, 0.3)
		),
		mesh(
			"satyr_left_leg",
			V(1.854, 4.728, 2.266),
			V(-0.8, -3.51, 0.05),
			"strideA",
			V(-0.818, -2.246, 0.3)
		),
		mesh(
			"satyr_right_leg",
			V(1.865, 4.755, 2.279),
			V(0.8, -3.498, 0.04),
			"strideB",
			V(0.818, -2.246, 0.3)
		),
		mesh("satyr_tail", V(1.042, 2.303, 1.876), V(0, -1.106, 1.63), "tail", V(0, -1.688, 1.416)),
	},
}

OlympusBodies.golden_ram = {
	size = V(6.6, 7.99, 9),
	body = {
		mesh("golden_ram_body", V(5, 4.25, 5.8), V(0, 0.68, 1)),
		mesh(
			"golden_ram_head",
			V(4.628, 3.249, 3.823),
			V(0, 1.542, -2.61),
			"head",
			V(0, 1.018, -1.312)
		),
		mesh(
			"golden_ram_horns",
			V(6.679, 4.301, 3.441),
			V(0, 1.894, -1.42),
			"head",
			V(0, 1.018, -1.312)
		),
		mesh(
			"golden_ram_front_left_leg",
			V(1.425, 3.98, 1.832),
			V(-0.8, -2.004, -0.63),
			"strideA",
			V(-0.95, -1.059, -0.432)
		),
		mesh(
			"golden_ram_front_right_leg",
			V(1.434, 4.004, 1.843),
			V(1, -1.992, -0.64),
			"strideB",
			V(0.95, -1.059, -0.432)
		),
		mesh(
			"golden_ram_hind_left_leg",
			V(1.442, 4.378, 2.266),
			V(-1, -1.81, 2.55),
			"strideB",
			V(-0.95, -1.112, 2.56)
		),
		mesh(
			"golden_ram_hind_right_leg",
			V(1.45, 4.403, 2.279),
			V(1, -1.798, 2.54),
			"strideA",
			V(0.95, -1.112, 2.56)
		),
		mesh(
			"golden_ram_tail",
			V(1.042, 1.949, 1.459),
			V(0, 0.764, 3.73),
			"tail",
			V(0, 0.842, 3.264)
		),
	},
}

OlympusBodies.harpy = {
	size = V(16.2, 11.22, 6),
	body = {
		mesh("harpy_body", V(3, 4.59, 3), V(0, -0.935, -1.3)),
		mesh("harpy_head", V(4.225, 6.328, 3.018), V(0, 2.477, -1.31), "head", V(0, 0.993, -1.5)),
		mesh(
			"harpy_left_wing",
			V(7.489, 7.054, 1.012),
			V(-4.2, 1.639, -1.32),
			"wingL",
			V(-1.232, 0.289, -1.324)
		),
		mesh(
			"harpy_right_wing",
			V(7.533, 7.095, 1.018),
			V(4.4, 1.651, -1.33),
			"wingR",
			V(1.232, 0.289, -1.324)
		),
		mesh(
			"harpy_left_leg",
			V(1.843, 4.004, 3.072),
			V(-0.8, -3.607, -1.54),
			"strideA",
			V(-0.774, -2.703, -1.324)
		),
		mesh(
			"harpy_right_leg",
			V(1.854, 4.027, 3.09),
			V(0.8, -3.595, -1.55),
			"strideB",
			V(0.774, -2.703, -1.324)
		),
		mesh(
			"harpy_tail",
			V(3.937, 1.585, 3.522),
			V(0, -2.563, 1.24),
			"tail",
			V(0, -2.175, -0.092)
		),
	},
}

OlympusBodies.centaur = {
	size = V(7.4, 11.39, 13.2),
	body = {
		mesh("centaur_body", V(3.8, 7.31, 7), V(0.4, 0.68, 0.5)),
		mesh("centaur_head", V(4.225, 3.249, 3.823), V(0, 3.752, -1.51), "head", V(0, 3.03, -1.58)),
		mesh(
			"centaur_left_arm",
			V(2.226, 7.742, 5.87),
			V(-2.4, 1.894, -3.72),
			"strideB",
			V(-1.76, 2.39, -1.58)
		),
		mesh(
			"centaur_right_arm",
			V(2.647, 1.904, 2.24),
			V(2.4, 2.076, -1.53),
			"strideA",
			V(1.76, 2.39, -1.58)
		),
		mesh(
			"centaur_front_left_leg",
			V(1.434, 5.048, 2.253),
			V(-0.8, -3.182, -0.94),
			"strideA",
			V(-0.864, -2.138, -0.94)
		),
		mesh(
			"centaur_front_right_leg",
			V(1.442, 5.078, 2.266),
			V(0.8, -3.17, -0.95),
			"strideB",
			V(0.864, -2.138, -0.94)
		),
		mesh(
			"centaur_hind_left_leg",
			V(2.279, 5.107, 2.279),
			V(-0.8, -3.158, 2.64),
			"strideB",
			V(-0.896, -2.234, 2.74)
		),
		mesh(
			"centaur_hind_right_leg",
			V(2.292, 5.137, 2.292),
			V(1, -3.146, 2.63),
			"strideA",
			V(0.896, -2.234, 2.74)
		),
		mesh("centaur_tail", V(1.467, 5.167, 3.563), V(0, -2.284, 4.82), "tail", V(0, -0.81, 3.86)),
	},
}

OlympusBodies.minotaur = {
	size = V(9, 12.24, 10),
	body = {
		mesh("minotaur_body", V(7, 7.65, 3.4), V(0, -0.765, 0.3)),
		mesh("minotaur_head", V(5.03, 3.591, 3.42), V(0, 1.797, -1.71), "head", V(0, 1.325, -0.5)),
		mesh(
			"minotaur_horns",
			V(8.703, 3.957, 2.226),
			V(0, 4.189, -1.32),
			"head",
			V(0, 1.325, -0.5)
		),
		mesh(
			"minotaur_left_arm",
			V(2.647, 5.365, 3.461),
			V(-3.2, -0.899, -0.53),
			"strideB",
			V(-2.56, 0.845, 0.3)
		),
		mesh(
			"minotaur_right_arm",
			V(2.662, 11.315, 6.349),
			V(3.2, -0.377, -1.94),
			"strideA",
			V(2.56, 0.845, 0.3)
		),
		mesh(
			"minotaur_left_leg",
			V(2.266, 4.027, 2.678),
			V(-1, -4.105, 0.25),
			"strideA",
			V(-1.12, -3.155, 0.3)
		),
		mesh(
			"minotaur_right_leg",
			V(2.279, 4.051, 2.694),
			V(1.2, -4.093, 0.24),
			"strideB",
			V(1.12, -3.155, 0.3)
		),
		mesh(
			"minotaur_tail",
			V(1.042, 3.366, 3.96),
			V(0, -3.571, 3.03),
			"tail",
			V(0, -2.195, 1.58)
		),
	},
}

OlympusBodies.medusa = {
	size = V(9.8, 12.92, 7.8),
	body = {
		mesh("medusa_body", V(6.6, 6.97, 7), V(-0.2, -2.975, 0.4)),
		mesh("medusa_head", V(2.616, 2.565, 2.616), V(0, 1.627, -1.01), "head", V(0, 0.325, -0.96)),
		mesh(
			"medusa_snakes",
			V(8.703, 7.054, 3.846),
			V(0, 2.999, -1.62),
			"head",
			V(0, 0.325, -0.96)
		),
		mesh(
			"medusa_left_arm",
			V(2.647, 2.25, 3.868),
			V(-2.2, -0.899, -2.03),
			"strideB",
			V(-1.6, -0.315, -0.8)
		),
		mesh(
			"medusa_right_arm",
			V(2.662, 2.263, 3.891),
			V(2.4, -0.887, -2.04),
			"strideA",
			V(1.6, -0.315, -0.8)
		),
		mesh(
			"medusa_tail",
			V(4.326, 3.677, 1.854),
			V(2.8, -4.615, 2.95),
			"tail",
			V(1.12, -5.915, 3.04)
		),
	},
}

OlympusBodies.pegasus = {
	size = V(11, 11.56, 12.8),
	body = {
		mesh("pegasus_body", V(3, 4.59, 7), V(0, 0.085, -0.7)),
		mesh(
			"pegasus_head",
			V(1.811, 3.591, 3.823),
			V(0, 2.817, -4.51),
			"head",
			V(0, 1.665, -3.34)
		),
		mesh("pegasus_mane", V(0.607, 4.645, 4.25), V(0, 2.659, -2.12), "head", V(0, 1.665, -3.34)),
		mesh(
			"pegasus_left_wing",
			V(4.683, 6.749, 7.94),
			V(-3, 2.501, 2.47),
			"wingL",
			V(-1.28, 0.225, 0.02)
		),
		mesh(
			"pegasus_right_wing",
			V(4.71, 6.789, 7.987),
			V(3.2, 2.513, 2.46),
			"wingR",
			V(1.28, 0.225, 0.02)
		),
		mesh(
			"pegasus_front_left_leg",
			V(1.442, 5.778, 1.854),
			V(-0.8, -2.915, -2.15),
			"strideA",
			V(-0.8, -1.391, -1.9)
		),
		mesh(
			"pegasus_front_right_leg",
			V(1.45, 5.812, 1.865),
			V(0.8, -2.903, -2.16),
			"strideB",
			V(0.8, -1.391, -1.9)
		),
		mesh(
			"pegasus_hind_left_leg",
			V(1.876, 5.846, 2.292),
			V(-0.8, -2.891, 1.63),
			"strideB",
			V(-0.832, -1.487, 1.62)
		),
		mesh(
			"pegasus_hind_right_leg",
			V(1.886, 5.879, 2.306),
			V(0.8, -2.879, 1.62),
			"strideA",
			V(0.832, -1.487, 1.62)
		),
		mesh(
			"pegasus_tail",
			V(1.476, 5.913, 4.427),
			V(0, -1.507, 4.21),
			"tail",
			V(0, -0.255, 2.74)
		),
	},
}

OlympusBodies.chimera = {
	size = V(5.8, 10.88, 11.6),
	body = {
		mesh("chimera_body", V(3.8, 3.57, 6.6), V(0, -1.105, -0.1)),
		mesh(
			"chimera_mane",
			V(5.835, 5.644, 1.811),
			V(0, -0.073, -2.71),
			"head",
			V(0, -0.505, -2.84)
		),
		mesh(
			"chimera_head",
			V(3.441, 3.613, 3.036),
			V(0, 0.279, -4.32),
			"head",
			V(0, -0.505, -2.84)
		),
		mesh(
			"chimera_goat",
			V(3.461, 6.403, 4.683),
			V(0, 2.331, -0.53),
			"head",
			V(0, 0.119, -0.188)
		),
		mesh(
			"chimera_front_left_leg",
			V(1.843, 4.352, 2.662),
			V(-1, -3.267, -2.34),
			"strideA",
			V(-1.154, -2.486, -2.06)
		),
		mesh(
			"chimera_front_right_leg",
			V(1.854, 4.378, 2.678),
			V(1.2, -3.255, -2.35),
			"strideB",
			V(1.154, -2.486, -2.06)
		),
		mesh(
			"chimera_hind_left_leg",
			V(1.865, 4.755, 2.694),
			V(-1, -3.073, 1.24),
			"strideB",
			V(-0.998, -2.361, 1.528)
		),
		mesh(
			"chimera_hind_right_leg",
			V(1.876, 4.783, 2.709),
			V(1, -3.061, 1.23),
			"strideA",
			V(0.998, -2.361, 1.528)
		),
		mesh(
			"chimera_tail",
			V(2.725, 6.592, 6.917),
			V(-0.2, 1.541, 2.42),
			"tail",
			V(0, -0.973, 2.62)
		),
	},
}

OlympusBodies.cyclops = {
	size = V(12.6, 11.9, 11.2),
	body = {
		mesh("cyclops_body", V(5, 6.63, 4.2), V(0, -1.785, 3.5)),
		mesh("cyclops_skull", V(5.03, 5.302, 3.42), V(0, 3.327, 2.49), "head", V(0, 1.311, 3.032)),
		mesh(
			"cyclops_left_arm",
			V(3.846, 6.365, 3.846),
			V(-3.8, -1.421, 2.68),
			"strideB",
			V(-2.652, 0.687, 3.5)
		),
		mesh(
			"cyclops_right_arm",
			V(4.683, 6.403, 10.384),
			V(4, -1.409, -0.53),
			"strideA",
			V(2.652, 0.687, 3.5)
		),
		mesh(
			"cyclops_left_leg",
			V(2.662, 3.656, 3.891),
			V(-1.2, -4.117, 3.06),
			"strideA",
			V(-1.248, -3.681, 3.656)
		),
		mesh(
			"cyclops_right_leg",
			V(2.678, 3.677, 3.914),
			V(1.4, -4.105, 3.05),
			"strideB",
			V(1.248, -3.681, 3.656)
		),
	},
}

OlympusBodies.hippocampus = {
	size = V(14.6, 12.24, 13),
	body = {
		mesh("hippocampus_body", V(3, 8.67, 7), V(0, -0.765, -0.8)),
		mesh(
			"hippocampus_head",
			V(5.432, 3.591, 3.823),
			V(0, 3.667, -4.61),
			"head",
			V(0, 2.701, -3.408)
		),
		mesh(
			"hippocampus_mane",
			V(0.607, 5.677, 4.655),
			V(0, 3.339, -2.22),
			"head",
			V(0, 2.701, -3.408)
		),
		mesh(
			"hippocampus_left_fin",
			V(6.312, 2.596, 5.497),
			V(-4, 0.291, -0.83),
			"wingL",
			V(-1.404, -0.731, -0.912)
		),
		mesh(
			"hippocampus_right_fin",
			V(6.349, 2.611, 5.53),
			V(4.2, 0.303, -0.84),
			"wingR",
			V(1.404, -0.731, -0.912)
		),
		mesh(
			"hippocampus_front_left_leg",
			V(1.854, 4.728, 2.678),
			V(-1, -2.745, -3.05),
			"strideA",
			V(-0.936, -1.355, -2.472)
		),
		mesh(
			"hippocampus_front_right_leg",
			V(1.865, 4.755, 2.694),
			V(1.2, -2.733, -3.06),
			"strideB",
			V(0.936, -1.355, -2.472)
		),
		mesh(
			"hippocampus_tail",
			V(8.128, 9.388, 6.46),
			V(0, -1.531, 3.33),
			"tail",
			V(0, -3.851, 1.428)
		),
		mesh(
			"hippocampus_foam",
			V(7.755, 1.247, 6.917),
			V(0.2, -5.259, 0.32),
			"orbit",
			V(0, -5.099, 0.336)
		),
	},
}

OlympusBodies.bronze_talos = {
	size = V(11, 12.92, 11.6),
	body = {
		mesh("bronze_talos_body", V(10.2, 8.33, 3.4), V(0, -0.765, 3.3)),
		mesh(
			"bronze_talos_head",
			V(3.018, 3.249, 3.018),
			V(0, 2.647, 3.09),
			"head",
			V(0, 1.377, 3.148)
		),
		mesh(
			"bronze_talos_crest",
			V(0.607, 4.301, 4.655),
			V(0, 4.359, 3.48),
			"head",
			V(0, 1.377, 3.148)
		),
		mesh(
			"bronze_talos_left_arm",
			V(3.461, 6.403, 5.09),
			V(-3.8, -1.919, 1.87),
			"strideB",
			V(-2.888, 0.465, 3.3)
		),
		mesh(
			"bronze_talos_right_arm",
			V(2.662, 6.441, 10.445),
			V(3.6, -1.907, -0.74),
			"strideA",
			V(2.888, 0.465, 3.3)
		),
		mesh(
			"bronze_talos_left_leg",
			V(2.266, 4.027, 3.09),
			V(-1.2, -4.445, 2.85),
			"strideA",
			V(-1.064, -3.639, 3.3)
		),
		mesh(
			"bronze_talos_right_leg",
			V(2.279, 4.051, 3.108),
			V(1.2, -4.433, 2.84),
			"strideB",
			V(1.064, -3.639, 3.3)
		),
	},
}

OlympusBodies.ares_warlord = {
	size = V(12.6, 14.11, 7.8),
	body = {
		mesh("ares_warlord_body", V(10.2, 9.01, 3.8), V(0, -1.19, 0.2)),
		mesh(
			"ares_warlord_cape",
			V(7.042, 8.038, 3.018),
			V(0, -2.708, 2.39),
			"tail",
			V(0, 0.748, 1.384)
		),
		mesh(
			"ares_warlord_head",
			V(6.679, 4.645, 3.036),
			V(0, 2.744, -0.02),
			"head",
			V(0, 1.044, 0.052)
		),
		mesh(
			"ares_warlord_crest",
			V(0.611, 6.749, 5.904),
			V(0, 3.436, 0.57),
			"head",
			V(0, 1.044, 0.052)
		),
		mesh(
			"ares_warlord_left_arm",
			V(5.12, 6.789, 5.12),
			V(-3.6, -2.332, -1.44),
			"strideB",
			V(-2.664, 0.008, 0.2)
		),
		mesh(
			"ares_warlord_right_arm",
			V(4.326, 14.533, 3.914),
			V(4.2, 0.06, -0.65),
			"strideA",
			V(2.664, 0.008, 0.2)
		),
		mesh(
			"ares_warlord_left_leg",
			V(1.865, 4.403, 3.108),
			V(-1, -4.858, -0.26),
			"strideA",
			V(-1.036, -3.692, 0.2)
		),
		mesh(
			"ares_warlord_right_leg",
			V(1.876, 4.429, 3.126),
			V(1, -4.846, -0.27),
			"strideB",
			V(1.036, -3.692, 0.2)
		),
	},
}

OlympusBodies.poseidon = {
	size = V(11.4, 13.6, 8.6),
	body = {
		mesh("poseidon_body", V(9, 5.95, 3), V(0, 0.085, -0.2)),
		mesh(
			"poseidon_wave",
			V(8.652, 4.276, 8.652),
			V(0, -4.663, -0.01),
			"orbit",
			V(0, -4.725, 0.06)
		),
		mesh(
			"poseidon_head",
			V(5.06, 4.645, 3.846),
			V(0, 1.469, -0.62),
			"head",
			V(0, 1.385, -0.33)
		),
		mesh(
			"poseidon_crown",
			V(3.868, 2.25, 3.054),
			V(0, 4.201, -0.63),
			"head",
			V(0, 1.385, -0.33)
		),
		mesh(
			"poseidon_left_arm",
			V(3.891, 4.352, 4.301),
			V(-3.4, 0.813, -1.44),
			"strideB",
			V(-2.21, 0.475, -0.2)
		),
		mesh(
			"poseidon_right_arm",
			V(5.974, 13.833, 3.502),
			V(2.8, 0.145, -1.25),
			"strideA",
			V(2.21, 0.475, -0.2)
		),
		mesh(
			"poseidon_cape",
			V(5.594, 4.755, 2.279),
			V(0, -1.033, 1.54),
			"tail",
			V(0, 0.735, 0.84)
		),
	},
}

OlympusBodies.kronos_titan = {
	size = V(12.6, 13.77, 11.8),
	body = {
		mesh("kronos_titan_body", V(10.6, 9.01, 3.8), V(0, -1.36, 1)),
		mesh("kronos_titan_clock", V(12.676, 12.827, 0.604), V(0, 0.522, 2.99)),
		mesh(
			"kronos_titan_head",
			V(5.465, 4.645, 3.846),
			V(0, 0.874, 0.78),
			"head",
			V(0, 0.764, 1.076)
		),
		mesh(
			"kronos_titan_crown",
			V(4.276, 2.942, 3.461),
			V(0, 3.946, 0.77),
			"head",
			V(0, 0.764, 1.076)
		),
		mesh(
			"kronos_titan_left_arm",
			V(2.662, 3.656, 4.301),
			V(-3.4, -0.462, -0.04),
			"strideB",
			V(-2.604, -0.104, 1.2)
		),
		mesh(
			"kronos_titan_right_arm",
			V(2.678, 12.782, 8.034),
			V(3.4, -0.45, -2.05),
			"strideA",
			V(2.604, -0.104, 1.2)
		),
		mesh(
			"kronos_titan_left_leg",
			V(1.865, 4.051, 2.694),
			V(-1, -4.858, 0.74),
			"strideA",
			V(-0.992, -4.072, 1.2)
		),
		mesh(
			"kronos_titan_right_leg",
			V(1.876, 4.074, 2.709),
			V(1, -4.846, 0.73),
			"strideB",
			V(0.992, -4.072, 1.2)
		),
		mesh(
			"kronos_titan_moons",
			V(9.851, 2.316, 9.432),
			V(1, -3.474, 1.32),
			"orbit",
			V(0, -2.584, 1.2)
		),
	},
}

OlympusBodies.zeus = {
	size = V(13.8, 13.94, 12),
	body = {
		mesh("zeus_body", V(7, 7.65, 4.6), V(0, -1.105, 1.7)),
		mesh("zeus_cloud", V(9.054, 3.591, 8.652), V(0, -5.173, 1.69), "orbit", V(0, -5.429, 1.7)),
		mesh("zeus_storm", V(12.346, 8.086, 1.822), V(0, 2.999, 3.88)),
		mesh("zeus_head", V(2.24, 2.25, 2.24), V(0, 2.161, 1.07), "head", V(0, 0.915, 1.492)),
		mesh("zeus_beard", V(5.939, 5.745, 3.891), V(0, 0.813, 1.06), "head", V(0, 0.915, 1.492)),
		mesh("zeus_crown", V(4.738, 2.977, 3.502), V(0, 4.565, 1.05), "head", V(0, 0.915, 1.492)),
		mesh(
			"zeus_left_arm",
			V(5.18, 9.334, 3.108),
			V(-4.4, 2.367, 0.84),
			"strideB",
			V(-2.496, 0.291, 1.7)
		),
		mesh(
			"zeus_right_arm",
			V(5.21, 9.388, 3.126),
			V(4.4, 2.379, 0.83),
			"strideA",
			V(2.496, 0.291, 1.7)
		),
		mesh(
			"zeus_eagle",
			V(4.402, 1.96, 5.659),
			V(0.6, -1.689, -3.38),
			"orbit",
			V(0, -2.101, 1.7)
		),
	},
}

OlympusBodies.hades = {
	size = V(11, 13.43, 9),
	body = {
		mesh("hades_body", V(8.2, 9.69, 5.8), V(0, -1.53, 0)),
		mesh("hades_throne", V(6.64, 10.432, 0.604), V(0, 1.542, 1.79)),
		mesh("hades_head", V(3.441, 3.613, 2.631), V(0, 1.724, -0.62), "head", V(0, 1.012, -0.248)),
		mesh(
			"hades_flames",
			V(4.276, 3.98, 3.461),
			V(0, 4.286, -0.23),
			"head",
			V(0, 2.872, -0.248)
		),
		mesh(
			"hades_left_arm",
			V(3.072, 5.048, 4.301),
			V(-3.4, 0.728, -1.24),
			"strideB",
			V(-2.604, 0.392, 0)
		),
		mesh(
			"hades_right_arm",
			V(3.502, 13.833, 3.914),
			V(3.8, 0.06, -1.25),
			"strideA",
			V(2.604, 0.392, 0)
		),
		mesh("hades_souls", V(10.567, 3.699, 9.324), V(0, -2.988, -0.06), "orbit", V(0, -3.08, 0)),
	},
}

OlympusBodies.hermes = {
	size = V(14.2, 13.94, 8),
	body = {
		mesh("hermes_body", V(5, 5.61, 3.4), V(0.4, -0.765, -1.1)),
		mesh("hermes_cape", V(4.628, 4.276, 6.237), V(0, -0.753, 0.89), "tail", V(0, 0.959, -0.36)),
		mesh(
			"hermes_head",
			V(2.226, 2.581, 2.226),
			V(0, 2.489, -1.52),
			"head",
			V(0, 1.196, -1.248)
		),
		mesh("hermes_chin", V(2.24, 1.211, 1.832), V(0, 1.821, -1.53), "head", V(0, 1.196, -1.248)),
		mesh(
			"hermes_hair",
			V(3.072, 2.611, 2.253),
			V(0, 2.683, -1.14),
			"head",
			V(0, 1.403, -1.248)
		),
		mesh(
			"hermes_helmet",
			V(3.502, 2.276, 3.914),
			V(0, 4.395, -1.35),
			"head",
			V(0, 1.403, -1.248)
		),
		mesh(
			"hermes_left_wing",
			V(3.522, 4.755, 0.622),
			V(-2.8, 4.747, -0.96),
			"wingL",
			V(-1.184, 3.919, -0.952)
		),
		mesh(
			"hermes_right_wing",
			V(3.543, 4.783, 0.625),
			V(2.8, 4.759, -0.97),
			"wingR",
			V(1.184, 3.919, -0.952)
		),
		mesh(
			"hermes_left_arm",
			V(2.725, 2.316, 3.563),
			V(-2.2, 0.521, -2.38),
			"strideB",
			V(-1.332, 0.515, -1.1)
		),
		mesh(
			"hermes_right_arm",
			V(6.535, 9.138, 3.584),
			V(4, -2.527, -2.19),
			"strideA",
			V(1.332, 0.515, -1.1)
		),
		mesh(
			"hermes_left_leg",
			V(3.18, 4.505, 3.18),
			V(-1.4, -4.385, -1.8),
			"strideA",
			V(-0.681, -3.185, -1.1)
		),
		mesh(
			"hermes_right_leg",
			V(3.198, 4.531, 3.198),
			V(1.6, -4.203, -0.41),
			"strideB",
			V(0.681, -3.185, -1.1)
		),
	},
}

OlympusBodies.athena = {
	size = V(11, 13.94, 6.8),
	body = {
		mesh("athena_body", V(5.8, 9.69, 5), V(0, -2.125, -0.7)),
		mesh("athena_cape", V(6.64, 8.038, 3.42), V(0, -2.283, 1.69), "tail", V(0, 1.275, 0.252)),
		mesh(
			"athena_head",
			V(2.226, 2.237, 2.226),
			V(0, 2.999, -1.12),
			"head",
			V(0, 1.792, -0.836)
		),
		mesh("athena_chin", V(2.24, 1.211, 1.832), V(0, 2.501, -1.13), "head", V(0, 1.792, -0.836)),
		mesh(
			"athena_hair",
			V(3.891, 4.352, 1.434),
			V(0, 2.173, -0.14),
			"head",
			V(0, 1.955, -0.836)
		),
		mesh(
			"athena_helmet",
			V(3.502, 6.129, 5.562),
			V(0, 4.055, -0.35),
			"head",
			V(0, 1.955, -0.836)
		),
		mesh(
			"athena_left_arm",
			V(5.18, 6.164, 3.522),
			V(-3, -1.203, -1.76),
			"strideB",
			V(-1.768, 1.139, -0.7)
		),
		mesh(
			"athena_right_arm",
			V(3.96, 14.348, 3.543),
			V(3.2, 0.169, -1.77),
			"strideA",
			V(1.768, 1.139, -0.7)
		),
		mesh("athena_owl", V(2.725, 4.81, 2.725), V(-2.8, 4.601, -0.78)),
	},
}

OlympusBodies.artemis = {
	size = V(14.2, 13.26, 6.2),
	body = {
		mesh("artemis_body", V(4.6, 6.29, 3.8), V(0.2, 0.255, 0.2)),
		mesh("artemis_moon", V(9.456, 8.722, 1.006), V(0, 0.607, 2.19)),
		mesh(
			"artemis_head",
			V(1.822, 2.237, 2.226),
			V(0, 3.169, -0.22),
			"head",
			V(0, 2.023, 0.064)
		),
		mesh(
			"artemis_chin",
			V(1.832, 1.211, 1.832),
			V(0, 2.671, -0.03),
			"head",
			V(0, 2.023, 0.064)
		),
		mesh(
			"artemis_hood",
			V(3.072, 4.004, 2.662),
			V(0, 3.533, -0.04),
			"head",
			V(0, 2.159, 0.064)
		),
		mesh(
			"artemis_hair",
			V(1.854, 5.428, 2.678),
			V(0.4, 2.525, 1.75),
			"tail",
			V(0, 4.063, 1.016)
		),
		mesh(
			"artemis_left_arm",
			V(6.423, 11.8, 3.522),
			V(-4, 1.007, -0.86),
			"strideB",
			V(-1.36, 1.343, 0.2)
		),
		mesh(
			"artemis_right_arm",
			V(2.292, 3.011, 2.292),
			V(2.2, 0.509, -0.47),
			"strideA",
			V(1.36, 1.343, 0.2)
		),
		mesh(
			"artemis_left_leg",
			V(1.467, 4.81, 1.886),
			V(-0.6, -4.239, -0.08),
			"strideA",
			V(-0.68, -2.737, 0.2)
		),
		mesh(
			"artemis_right_leg",
			V(1.476, 4.838, 1.897),
			V(0.8, -4.227, -0.09),
			"strideB",
			V(0.68, -2.737, 0.2)
		),
		mesh("artemis_deer", V(4.028, 9.911, 6.572), V(3.6, -1.835, -0.1)),
	},
}

return OlympusBodies
