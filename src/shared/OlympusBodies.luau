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
	size = V(17.009, 9.01, 11.279),
	body = {
		mesh("winged_sandal_body", V(3.68, 4.34, 6.6), V(0, -0.745, 0.228)),
		mesh(
			"winged_sandal_head",
			V(4.408, 3.489, 4.002),
			V(0, -0.189, -3.639),
			"head",
			V(0, -0.695, -1.872)
		),
		mesh(
			"winged_sandal_jaws",
			V(1.984, 1.018, 2.374),
			V(0, -1.639, -4.055),
			"head",
			V(0, -0.295, -1.638)
		),
		mesh(
			"winged_sandal_left_leg",
			V(1.8, 2.01, 2.05),
			V(-0.95, -3.5, 0.503),
			"strideA",
			V(-0.95, -2.695, 0.728)
		),
		mesh(
			"winged_sandal_right_leg",
			V(1.8, 2.01, 2.05),
			V(0.95, -3.5, 0.503),
			"strideB",
			V(0.95, -2.695, 0.728)
		),
		mesh(
			"winged_sandal_left_wing",
			V(6.709, 3.971, 2.22),
			V(-4.188, 1.458, 2.898),
			"wingL",
			V(-1.3, 0.105, 2.328)
		),
		mesh(
			"winged_sandal_right_wing",
			V(6.709, 3.971, 2.22),
			V(4.188, 1.458, 2.898),
			"wingR",
			V(1.3, 0.105, 2.328)
		),
		mesh(
			"winged_sandal_tail",
			V(0.8, 4.057, 1.81),
			V(0, 2.476, 3.976),
			"tail",
			V(0, 0.705, 3.328)
		),
	},
}

OlympusBodies.amphora_crab = {
	size = V(12.8, 9.56, 11.252),
	body = {
		mesh("amphora_crab_body", V(6.319, 7.853, 4.85), V(0, 0.853, 2.599)),
		mesh(
			"amphora_crab_head",
			V(3.457, 2.434, 2.593),
			V(0, -1.47, 0.315),
			"head",
			V(0, -1.48, 0.499)
		),
		mesh(
			"amphora_crab_front_left_leg",
			V(3.894, 5.308, 2.16),
			V(-3.973, -2.126, 1.252),
			"skitterA",
			V(-2.4, -2.08, 1.899)
		),
		mesh(
			"amphora_crab_front_right_leg",
			V(3.894, 5.308, 2.16),
			V(3.973, -2.126, 1.252),
			"skitterB",
			V(2.4, -2.08, 1.899)
		),
		mesh(
			"amphora_crab_second_left_leg",
			V(4.33, 5.308, 0.966),
			V(-4.235, -2.126, 2.899),
			"skitterB",
			V(-2.4, -2.08, 2.899)
		),
		mesh(
			"amphora_crab_second_right_leg",
			V(4.33, 5.308, 0.966),
			V(4.235, -2.126, 2.899),
			"skitterA",
			V(2.4, -2.08, 2.899)
		),
		mesh(
			"amphora_crab_third_left_leg",
			V(3.894, 5.308, 2.16),
			V(-3.973, -2.126, 4.546),
			"skitterA",
			V(-2.4, -2.08, 3.899)
		),
		mesh(
			"amphora_crab_third_right_leg",
			V(3.894, 5.308, 2.16),
			V(3.973, -2.126, 4.546),
			"skitterB",
			V(2.4, -2.08, 3.899)
		),
		mesh(
			"amphora_crab_left_claw",
			V(3.307, 2.103, 7.123),
			V(-3.596, -1.151, -2.064),
			"clawL",
			V(-2.3, -1.58, 0.899)
		),
		mesh(
			"amphora_crab_right_claw",
			V(3.307, 2.103, 7.123),
			V(3.596, -1.151, -2.064),
			"clawR",
			V(2.3, -1.58, 0.899)
		),
	},
}

OlympusBodies.wisdom_owl = {
	size = V(14.751, 11.705, 6.253),
	body = {
		mesh("wisdom_owl_body", V(3.78, 4.968, 4.793), V(0, -1.636, 0.112)),
		mesh(
			"wisdom_owl_head",
			V(5, 4.837, 4.965),
			V(0, 1.432, -0.631),
			"head",
			V(0, 0.028, 0.388)
		),
		mesh(
			"wisdom_owl_jaws",
			V(1.4, 0.519, 1.552),
			V(0, 0.632, -1.624),
			"head",
			V(0, 1.551, 1.065)
		),
		mesh(
			"wisdom_owl_left_wing",
			V(5.445, 2.22, 2.001),
			V(-3.842, -0.279, 0.668),
			"wingL",
			V(-1.488, -0.774, 0.265)
		),
		mesh(
			"wisdom_owl_right_wing",
			V(5.445, 2.22, 2.001),
			V(3.842, -0.279, 0.668),
			"wingR",
			V(1.488, -0.774, 0.265)
		),
		mesh(
			"wisdom_owl_left_leg",
			V(2.964, 3.567, 3.563),
			V(-0.9, -4.069, 0.226),
			"strideA",
			V(-0.9, -2.874, 0.815)
		),
		mesh(
			"wisdom_owl_right_leg",
			V(2.964, 3.567, 3.563),
			V(0.9, -4.069, 0.226),
			"strideB",
			V(0.9, -2.874, 0.815)
		),
		mesh(
			"wisdom_owl_tail",
			V(2.505, 2.557, 1.606),
			V(0, -4.164, 1.225),
			"tail",
			V(0, -3.428, 1.143)
		),
		mesh(
			"wisdom_owl_helmet",
			V(4.305, 6.039, 6.253),
			V(0, 2.833, 0),
			"head",
			V(0, 1.651, -0.335)
		),
	},
}

OlympusBodies.satyr = {
	size = V(7.238, 12.726, 9.191),
	body = {
		mesh("satyr_body", V(3.742, 5.227, 2.88), V(0, -0.95, 0.482)),
		mesh("satyr_head", V(4.684, 4.604, 3.987), V(0, 2.705, 0.309), "head", V(0, 1.237, 0.61)),
		mesh(
			"satyr_left_arm",
			V(2.099, 5.768, 3.793),
			V(-2.57, -1.395, -0.549),
			"strideB",
			V(-2.224, 0.999, 0.61)
		),
		mesh(
			"satyr_right_arm",
			V(1.932, 3.132, 5.636),
			V(1.959, 0.077, -1.565),
			"strideA",
			V(2.224, 0.999, 0.61)
		),
		mesh(
			"satyr_left_leg",
			V(2.758, 4.54, 3.065),
			V(-1.026, -4.093, 0.404),
			"strideA",
			V(-0.95, -2.163, 0.61)
		),
		mesh(
			"satyr_right_leg",
			V(2.758, 4.54, 3.065),
			V(1.026, -4.093, 0.404),
			"strideB",
			V(0.95, -2.163, 0.61)
		),
		mesh("satyr_horns", V(3.801, 2.419, 4.149), V(0, 5.153, 2.521), "head", V(0, 3.195, 0.26)),
		mesh("satyr_tail", V(0.8, 2.162, 1.903), V(0, -0.94, 2.361), "tail", V(0, -1.763, 1.61)),
	},
}

OlympusBodies.golden_ram = {
	size = V(5.722, 9.329, 13.045),
	body = {
		mesh("golden_ram_body", V(5.2, 5, 7.412), V(0, 0.436, 0.972)),
		mesh(
			"golden_ram_head",
			V(3.954, 4.51, 6.537),
			V(0, 1.881, -3.254),
			"head",
			V(0, 1.123, -1.126)
		),
		mesh(
			"golden_ram_jaws",
			V(1.818, 1.03, 2.587),
			V(0, 0.995, -4.8),
			"head",
			V(0, 2.336, -2.274)
		),
		mesh(
			"golden_ram_front_left_leg",
			V(2.09, 5.486, 2.891),
			V(-1.748, -1.921, -0.988),
			"strideA",
			V(-1.748, 0.086, -0.94)
		),
		mesh(
			"golden_ram_front_right_leg",
			V(2.09, 5.486, 2.891),
			V(1.748, -1.921, -0.988),
			"strideB",
			V(1.748, 0.086, -0.94)
		),
		mesh(
			"golden_ram_hind_left_leg",
			V(2.09, 5.677, 2.965),
			V(-1.748, -1.826, 3.361),
			"strideB",
			V(-1.748, 0.086, 3.338)
		),
		mesh(
			"golden_ram_hind_right_leg",
			V(2.09, 5.677, 2.965),
			V(1.748, -1.826, 3.361),
			"strideA",
			V(1.748, 0.086, 3.338)
		),
		mesh(
			"golden_ram_tail",
			V(1.533, 1.405, 2.692),
			V(0, 1.372, 5.177),
			"tail",
			V(0, 1.136, 4.092)
		),
		mesh(
			"golden_ram_horns",
			V(5.722, 3.425, 2.988),
			V(0, 2.952, -2.622),
			"head",
			V(0, 2.336, -3.608)
		),
		mesh(
			"golden_ram_ears",
			V(4.408, 0.862, 0.704),
			V(0, 2.937, -3.235),
			"head",
			V(0, 2.336, -3.608)
		),
	},
}

OlympusBodies.harpy = {
	size = V(20.274, 11.503, 7.144),
	body = {
		mesh("harpy_body", V(3.043, 4.331, 3.925), V(0, -0.57, -0.667)),
		mesh("harpy_head", V(3.749, 7.12, 4.734), V(0, 2.191, -1.205), "head", V(0, 0.759, -0.68)),
		mesh(
			"harpy_left_wing",
			V(8.314, 4.075, 2.662),
			V(-4.743, 1.331, 0.107),
			"wingL",
			V(-1.105, 0.001, -0.638)
		),
		mesh(
			"harpy_right_wing",
			V(8.314, 4.075, 2.662),
			V(4.743, 1.331, 0.107),
			"wingR",
			V(1.105, 0.001, -0.638)
		),
		mesh(
			"harpy_left_leg",
			V(2.54, 4.712, 3.054),
			V(-0.75, -3.395, -0.593),
			"strideA",
			V(-0.75, -1.559, -0.088)
		),
		mesh(
			"harpy_right_leg",
			V(2.54, 4.712, 3.054),
			V(0.75, -3.395, -0.593),
			"strideB",
			V(0.75, -1.559, -0.088)
		),
		mesh(
			"harpy_tail",
			V(2.711, 3.458, 2.233),
			V(0, -3.348, 0.887),
			"tail",
			V(0, -2.124, 0.319)
		),
	},
}

OlympusBodies.centaur = {
	size = V(7.156, 13.185, 17.952),
	body = {
		mesh("centaur_body", V(3.456, 7.648, 8.011), V(0, 0.583, 1.811)),
		mesh(
			"centaur_front_left_leg",
			V(2.177, 5.38, 2.99),
			V(-1.472, -3.903, -0.302),
			"strideA",
			V(-1.472, -1.938, -0.246)
		),
		mesh(
			"centaur_front_right_leg",
			V(2.177, 5.38, 2.99),
			V(1.472, -3.903, -0.302),
			"strideB",
			V(1.472, -1.938, -0.246)
		),
		mesh(
			"centaur_hind_left_leg",
			V(2.177, 5.586, 3.046),
			V(-1.472, -3.8, 4.621),
			"strideB",
			V(-1.472, -1.938, 4.584)
		),
		mesh(
			"centaur_hind_right_leg",
			V(2.177, 5.586, 3.046),
			V(1.472, -3.8, 4.621),
			"strideA",
			V(1.472, -1.938, 4.584)
		),
		mesh(
			"centaur_tail",
			V(1.789, 2.807, 3.48),
			V(0, -1.775, 7.236),
			"tail",
			V(0, -1.093, 5.674)
		),
		mesh(
			"centaur_head",
			V(3.848, 4.708, 3.607),
			V(0, 4.238, -0.941),
			"head",
			V(0, 2.408, -0.626)
		),
		mesh(
			"centaur_left_arm",
			V(2.123, 2.577, 6.15),
			V(-2.516, 1.909, -2.879),
			"strideB",
			V(-2.091, 2.184, -0.626)
		),
		mesh(
			"centaur_right_arm",
			V(2.021, 3.056, 5.792),
			V(2.02, 1.67, -2.7),
			"strideA",
			V(2.091, 2.184, -0.626)
		),
	},
}

OlympusBodies.minotaur = {
	size = V(15.362, 13.143, 12.362),
	body = {
		mesh("minotaur_body", V(5.292, 8.022, 4.381), V(0, 0.411, 1.262)),
		mesh(
			"minotaur_head",
			V(4.091, 4.237, 4.87),
			V(0, 3.335, -0.273),
			"head",
			V(0, 1.929, 1.262)
		),
		mesh(
			"minotaur_jaws",
			V(2.052, 1.252, 2.53),
			V(0, 2.002, -0.896),
			"head",
			V(0, 3.354, 1.642)
		),
		mesh(
			"minotaur_left_arm",
			V(2.809, 8.553, 4.376),
			V(-3.628, -0.679, 0.613),
			"strideB",
			V(-3.223, 1.635, 1.262)
		),
		mesh(
			"minotaur_right_arm",
			V(3.705, 7.244, 6.288),
			V(4.092, -0.025, -0.344),
			"strideA",
			V(3.223, 1.635, 1.262)
		),
		mesh(
			"minotaur_left_leg",
			V(3.194, 4.667, 3.548),
			V(-1.35, -4.238, 1.007),
			"strideA",
			V(-1.25, -2.271, 1.262)
		),
		mesh(
			"minotaur_right_leg",
			V(3.194, 4.667, 3.548),
			V(1.35, -4.238, 1.007),
			"strideB",
			V(1.25, -2.271, 1.262)
		),
		mesh(
			"minotaur_horns",
			V(8.078, 2.882, 1.674),
			V(0, 5.13, 0.274),
			"head",
			V(0, 3.354, 0.262)
		),
		mesh(
			"minotaur_tail",
			V(0.795, 1.795, 3.778),
			V(0, -1.653, 4.292),
			"tail",
			V(0, -1.771, 2.562)
		),
	},
}

OlympusBodies.medusa = {
	size = V(8.46, 13.864, 16.518),
	body = {
		mesh("medusa_body", V(3.5, 7.617, 3.601), V(0, -3.124, -4.611)),
		mesh(
			"medusa_head",
			V(3.954, 3.971, 3.466),
			V(0, 2.079, -5.349),
			"head",
			V(0, 0.585, -4.788)
		),
		mesh(
			"medusa_left_arm",
			V(2.744, 2.596, 7.107),
			V(-2.858, 0.138, -7.458),
			"strideB",
			V(-2.08, 0.34, -4.788)
		),
		mesh(
			"medusa_right_arm",
			V(2.744, 2.596, 7.107),
			V(2.858, 0.138, -7.458),
			"strideA",
			V(2.08, 0.34, -4.788)
		),
		mesh(
			"medusa_tail",
			V(3.1, 3.912, 15.133),
			V(0, -4.88, 3.445),
			"tail",
			V(0, -5.565, -3.988)
		),
		mesh(
			"medusa_snakes",
			V(8.16, 4.67, 2.973),
			V(-0.031, 4.597, -5.352),
			"head",
			V(0, 2.542, -5.138)
		),
	},
}

OlympusBodies.pegasus = {
	size = V(21.115, 13.1, 16.493),
	body = {
		mesh("pegasus_body", V(4.725, 3.32, 8.629), V(0, 0.45, -0.165)),
		mesh(
			"pegasus_head",
			V(3.136, 4.878, 6.618),
			V(0, 2.342, -4.938),
			"head",
			V(0, 0.98, -2.83)
		),
		mesh("pegasus_jaws", V(1.573, 0.846, 2.789), V(0, 2.56, -6.508), "head", V(0, 3.65, -4.13)),
		mesh(
			"pegasus_front_left_leg",
			V(1.916, 7.584, 2.787),
			V(-1.334, -2.758, -2.58),
			"strideA",
			V(-1.334, 0.05, -2.596)
		),
		mesh(
			"pegasus_front_right_leg",
			V(1.916, 7.584, 2.787),
			V(1.334, -2.758, -2.58),
			"strideB",
			V(1.334, 0.05, -2.596)
		),
		mesh(
			"pegasus_hind_left_leg",
			V(1.916, 7.711, 3.066),
			V(-1.334, -2.694, 2.712),
			"strideB",
			V(-1.334, 0.05, 2.786)
		),
		mesh(
			"pegasus_hind_right_leg",
			V(1.916, 7.711, 3.066),
			V(1.334, -2.694, 2.712),
			"strideA",
			V(1.334, 0.05, 2.786)
		),
		mesh("pegasus_tail", V(2.4, 3.494, 4.438), V(0, -0.01, 6.028), "tail", V(0, 0.85, 4.012)),
		mesh(
			"pegasus_ears",
			V(2.426, 1.355, 0.502),
			V(0, 5.06, -5.083),
			"head",
			V(0, 3.65, -5.188)
		),
		mesh("pegasus_mane", V(0.7, 5.735, 8.2), V(0, 3.683, -2.988), "head", V(0, 1.25, -2.988)),
		mesh(
			"pegasus_left_wing",
			V(8.534, 4.699, 2.708),
			V(-5.023, 3.259, -0.018),
			"wingL",
			V(-1.3, 1.65, -0.788)
		),
		mesh(
			"pegasus_right_wing",
			V(8.534, 4.699, 2.708),
			V(5.023, 3.259, -0.018),
			"wingR",
			V(1.3, 1.65, -0.788)
		),
	},
}

OlympusBodies.chimera = {
	size = V(6.844, 12.634, 15.738),
	body = {
		mesh("chimera_body", V(3.672, 4.222, 8.094), V(0, -0.769, 0.88)),
		mesh(
			"chimera_head",
			V(4.363, 4.468, 7.532),
			V(0, 0.422, -4.103),
			"head",
			V(0, -0.419, -1.525)
		),
		mesh(
			"chimera_jaws",
			V(2.028, 1.342, 3.251),
			V(0, -0.271, -5.535),
			"head",
			V(0, 1.083, -2.545)
		),
		mesh(
			"chimera_front_left_leg",
			V(2.612, 5.703, 4.786),
			V(-1.564, -3.443, -1.984),
			"strideA",
			V(-1.564, -1.377, -1.309)
		),
		mesh(
			"chimera_front_right_leg",
			V(2.612, 5.703, 4.786),
			V(1.564, -3.443, -1.984),
			"strideB",
			V(1.564, -1.377, -1.309)
		),
		mesh(
			"chimera_hind_left_leg",
			V(2.612, 5.979, 4.447),
			V(-1.564, -3.305, 3.334),
			"strideB",
			V(-1.564, -1.377, 3.659)
		),
		mesh(
			"chimera_hind_right_leg",
			V(2.612, 5.979, 4.447),
			V(1.564, -3.305, 3.334),
			"strideA",
			V(1.564, -1.377, 3.659)
		),
		mesh(
			"chimera_mane",
			V(6.523, 6.643, 2.163),
			V(-0.161, 0.88, -3.084),
			"head",
			V(0, 0.483, -2.117)
		),
		mesh(
			"chimera_goat_neck",
			V(2.752, 6.369, 5.303),
			V(0, 2.893, -0.666),
			"head",
			V(0, 0.083, 0.083)
		),
		mesh(
			"chimera_goat_head",
			V(2.863, 1.946, 3.024),
			V(0, 3.942, -1.563),
			"head",
			V(0, 0.083, 0.083)
		),
		mesh(
			"chimera_goat_jaws",
			V(1.237, 0.677, 1.822),
			V(0, 2.92, -1.854),
			"head",
			V(0, 3.883, -0.051)
		),
		mesh(
			"chimera_tail",
			V(2.591, 7.684, 4.886),
			V(0, 2.475, 5.426),
			"tail",
			V(0, -0.717, 4.483)
		),
	},
}

OlympusBodies.cyclops = {
	size = V(17.755, 13.178, 9.258),
	body = {
		mesh("cyclops_body", V(5.782, 8.028, 4.823), V(0, 0.189, 2.217)),
		mesh(
			"cyclops_head",
			V(3.399, 4.335, 3.824),
			V(0, 3.004, 1.035),
			"head",
			V(0, 1.711, 2.217)
		),
		mesh("cyclops_jaws", V(2.351, 1.532, 1.985), V(0, 1.77, 0.556), "head", V(0, 3.031, 2.935)),
		mesh(
			"cyclops_left_arm",
			V(3.2, 9.115, 4.714),
			V(-3.993, -1.192, 1.399),
			"strideB",
			V(-3.555, 1.403, 2.217)
		),
		mesh(
			"cyclops_right_arm",
			V(4.162, 7.742, 6.752),
			V(4.482, -0.505, 0.38),
			"strideA",
			V(3.555, 1.403, 2.217)
		),
		mesh(
			"cyclops_left_leg",
			V(3.406, 4.239, 4.857),
			V(-1.512, -4.437, 1.358),
			"strideA",
			V(-1.4, -2.689, 2.217)
		),
		mesh(
			"cyclops_right_leg",
			V(3.406, 4.239, 4.857),
			V(1.512, -4.437, 1.358),
			"strideB",
			V(1.4, -2.689, 2.217)
		),
		mesh(
			"cyclops_horns",
			V(0.726, 2.314, 2.483),
			V(0, 5.432, -0.341),
			"head",
			V(0, 3.381, 1.717)
		),
	},
}

OlympusBodies.hippocampus = {
	size = V(13.2, 12.9, 17.944),
	body = {
		mesh("hippocampus_body", V(3.348, 3.4, 5.498), V(0, -0.155, -3.187)),
		mesh(
			"hippocampus_head",
			V(3.409, 5.452, 7.26),
			V(0, 2.053, -6.925),
			"head",
			V(0, 0.525, -4.599)
		),
		mesh(
			"hippocampus_jaws",
			V(1.71, 0.912, 2.784),
			V(0, 2.388, -8.715),
			"head",
			V(0, 3.55, -6.255)
		),
		mesh(
			"hippocampus_front_left_leg",
			V(2.561, 6.903, 3.816),
			V(-1.719, -2.999, -3.813),
			"strideA",
			V(-1.426, -0.45, -4.305)
		),
		mesh(
			"hippocampus_front_right_leg",
			V(2.561, 6.903, 3.816),
			V(1.719, -2.999, -3.813),
			"strideB",
			V(1.426, -0.45, -4.305)
		),
		mesh(
			"hippocampus_tail",
			V(3, 5.961, 11.838),
			V(0, -0.49, 4.636),
			"tail",
			V(0, -0.25, -1.105)
		),
		mesh(
			"hippocampus_mane",
			V(0.56, 5.97, 5.489),
			V(0, 3.465, -4.65),
			"head",
			V(0, 1.05, -5.005)
		),
		mesh(
			"hippocampus_fins",
			V(5.85, 1.093, 0.525),
			V(0, 3.941, -7.23),
			"head",
			V(0, 3.55, -7.405)
		),
		mesh(
			"hippocampus_left_fin",
			V(5.864, 3.3, 6.129),
			V(-3.668, 1.3, -0.77),
			"wingL",
			V(-1.4, 0.75, -3.105)
		),
		mesh(
			"hippocampus_right_fin",
			V(5.864, 3.3, 6.129),
			V(3.668, 1.3, -0.77),
			"wingR",
			V(1.4, 0.75, -3.105)
		),
		mesh(
			"hippocampus_foam",
			V(7.38, 1.7, 8.066),
			V(0, -4.45, -2.805),
			"orbit",
			V(0, -4.85, -2.805)
		),
	},
}

OlympusBodies.bronze_talos = {
	size = V(14.646, 14.391, 8.859),
	body = {
		mesh("bronze_talos_body", V(9.8, 8.435, 4.831), V(0, 0.019, 1.725)),
		mesh(
			"bronze_talos_head",
			V(4.091, 3.502, 3.391),
			V(0, 2.885, 0.81),
			"head",
			V(0, 1.736, 1.725)
		),
		mesh(
			"bronze_talos_left_arm",
			V(3.475, 9.543, 5.016),
			V(-4.078, -0.874, 1.15),
			"strideB",
			V(-3.528, 1.414, 1.725)
		),
		mesh(
			"bronze_talos_right_arm",
			V(3.877, 7.94, 7.111),
			V(4.279, -0.073, 0.102),
			"strideA",
			V(3.528, 1.414, 1.725)
		),
		mesh(
			"bronze_talos_left_leg",
			V(3.339, 4.694, 3.802),
			V(-1.458, -4.835, 1.408),
			"strideA",
			V(-1.35, -2.864, 1.725)
		),
		mesh(
			"bronze_talos_right_leg",
			V(3.339, 4.694, 3.802),
			V(1.458, -4.835, 1.408),
			"strideB",
			V(1.35, -2.864, 1.725)
		),
		mesh(
			"bronze_talos_helmet",
			V(3.69, 5.609, 6.002),
			V(0, 4.391, 1.429),
			"head",
			V(0, 3.161, 1.125)
		),
	},
}

OlympusBodies.ares_warlord = {
	size = V(14.331, 15.19, 7.759),
	body = {
		mesh("ares_warlord_body", V(11, 8.833, 4.825), V(0, 0.006, 0.63)),
		mesh(
			"ares_warlord_head",
			V(3.878, 3.894, 3.205),
			V(0, 2.6, -0.168),
			"head",
			V(0, 1.723, 0.63)
		),
		mesh(
			"ares_warlord_left_arm",
			V(3.44, 9.426, 4.906),
			V(-3.995, -0.853, 0.091),
			"strideB",
			V(-3.45, 1.401, 0.63)
		),
		mesh(
			"ares_warlord_right_arm",
			V(4.049, 8.912, 6.046),
			V(4.3, -0.597, -0.479),
			"strideA",
			V(3.45, 1.401, 0.63)
		),
		mesh(
			"ares_warlord_left_leg",
			V(3.194, 5.101, 3.637),
			V(-1.404, -5.045, 0.331),
			"strideA",
			V(-1.3, -2.877, 0.63)
		),
		mesh(
			"ares_warlord_right_leg",
			V(3.194, 5.101, 3.637),
			V(1.404, -5.045, 0.331),
			"strideB",
			V(1.3, -2.877, 0.63)
		),
		mesh(
			"ares_warlord_crest",
			V(3.567, 5.945, 6.578),
			V(0, 4.623, 0.443),
			"head",
			V(0, 3.173, 0.13)
		),
		mesh(
			"ares_warlord_horns",
			V(4.925, 1.584, 1.589),
			V(0, 4.656, 0.127),
			"head",
			V(0, 3.573, 0.13)
		),
		mesh(
			"ares_warlord_cape",
			V(5.996, 8.304, 1.899),
			V(0, -2.425, 2.93),
			"tail",
			V(0, 1.623, 2.13)
		),
	},
}

OlympusBodies.poseidon = {
	size = V(13.86, 14.7, 13.735),
	body = {
		mesh("poseidon_body", V(7.878, 9.731, 7.371), V(0, -2.485, 1.482)),
		mesh(
			"poseidon_head",
			V(4.017, 5.753, 3.965),
			V(0, 2.201, 0.884),
			"head",
			V(0, 1.95, 1.367)
		),
		mesh(
			"poseidon_left_arm",
			V(3.387, 3.836, 8.248),
			V(-3.817, 1.687, -1.218),
			"strideB",
			V(-3.123, 1.642, 1.367)
		),
		mesh(
			"poseidon_right_arm",
			V(3.843, 7.84, 5.886),
			V(4.068, -0.315, -0.037),
			"strideA",
			V(3.123, 1.642, 1.367)
		),
		mesh(
			"poseidon_crown",
			V(3.656, 2.76, 3.527),
			V(0, 5.97, 0.739),
			"head",
			V(0, 3.525, 0.867)
		),
		mesh(
			"poseidon_wave",
			V(11.018, 3.45, 10.479),
			V(0, -5.075, 1.628),
			"orbit",
			V(0, -5.75, 1.367)
		),
		mesh(
			"poseidon_cape",
			V(5.71, 7.704, 1.899),
			V(0, -2.098, 3.668),
			"tail",
			V(0, 1.65, 2.867)
		),
	},
}

OlympusBodies.kronos_titan = {
	size = V(23.388, 16.619, 15.4),
	body = {
		mesh("kronos_titan_body", V(5.978, 6.829, 4.889), V(0, -1.905, 0)),
		mesh(
			"kronos_titan_head",
			V(4.091, 5.753, 3.98),
			V(0, 1.586, -0.591),
			"head",
			V(0, 1.41, 0)
		),
		mesh(
			"kronos_titan_left_arm",
			V(3.946, 5.375, 9.429),
			V(-4.278, 1.205, -2.528),
			"strideB",
			V(-3.655, 1.074, 0)
		),
		mesh(
			"kronos_titan_right_arm",
			V(4.699, 9.629, 6.649),
			V(4.654, -0.922, -1.138),
			"strideA",
			V(3.655, 1.074, 0)
		),
		mesh(
			"kronos_titan_left_leg",
			V(3.484, 5.323, 3.968),
			V(-1.512, -5.648, -0.335),
			"strideA",
			V(-1.4, -3.39, 0)
		),
		mesh(
			"kronos_titan_right_leg",
			V(3.484, 5.323, 3.968),
			V(1.512, -5.648, -0.335),
			"strideB",
			V(1.4, -3.39, 0)
		),
		mesh(
			"kronos_titan_crown",
			V(3.48, 3.21, 3.692),
			V(0, 5.58, -0.646),
			"head",
			V(0, 2.91, -0.6)
		),
		mesh("kronos_titan_clock", V(14, 14, 1.64), V(0, 1.31, 1.72), "rider", V(0, 1.31, 2.2)),
		mesh("kronos_titan_moons", V(2.252, 2.4, 15.4), V(0, -5.29, 0), "orbit", V(0, -5.69, 0)),
	},
}

OlympusBodies.zeus = {
	size = V(18.836, 20.073, 17.362),
	body = {
		mesh("zeus_body", V(9.549, 10.53, 8.688), V(0, -4.772, -1.13)),
		mesh("zeus_head", V(4.285, 6.736, 4.229), V(0, 0.105, -1.701), "head", V(0, 0.056, -1.219)),
		mesh(
			"zeus_left_arm",
			V(3.923, 4.676, 8.676),
			V(-4.283, -0.325, -3.779),
			"strideB",
			V(-3.428, -0.266, -1.219)
		),
		mesh(
			"zeus_right_arm",
			V(4.93, 7.18, 7.016),
			V(4.805, 1.993, -2.949),
			"strideA",
			V(3.428, -0.266, -1.219)
		),
		mesh("zeus_crown", V(4, 2.944, 3.938), V(0, 4.424, -1.768), "head", V(0, 1.816, -1.719)),
		mesh(
			"zeus_storm",
			V(14.175, 11.26, 1.979),
			V(-0.039, 2.386, 0.691),
			"rider",
			V(0, 1.256, 1.181)
		),
		mesh("zeus_eagle", V(4.6, 2.1, 5.8), V(0, -1.994, 5.781), "orbit", V(0, -2.544, -1.219)),
	},
}

OlympusBodies.hades = {
	size = V(14.032, 15.592, 13.209),
	body = {
		mesh("hades_body", V(11.8, 12.217, 6.8), V(0, -1.688, 0.396)),
		mesh("hades_head", V(4.011, 5.06, 3.315), V(0, 2.188, -0.411), "head", V(0, 1.721, 0.396)),
		mesh(
			"hades_left_arm",
			V(3.678, 4.227, 8.669),
			V(-3.974, 1.606, -2.134),
			"strideB",
			V(-3.239, 1.406, 0.396)
		),
		mesh(
			"hades_right_arm",
			V(4.042, 8.441, 6.103),
			V(4.156, -0.502, -0.851),
			"strideA",
			V(3.239, 1.406, 0.396)
		),
		mesh(
			"hades_crown",
			V(3.656, 2.16, 3.527),
			V(0, 5.441, -0.232),
			"head",
			V(0, 3.296, -0.104)
		),
		mesh("hades_flames", V(4.86, 3.342, 1.093), V(0, 6.125, 0.35), "head", V(0, 3.296, -0.104)),
		mesh(
			"hades_throne",
			V(7.6, 14.212, 1.588),
			V(0, 0.315, 2.771),
			"rider",
			V(0, 0.221, 2.696)
		),
		mesh(
			"hades_souls",
			V(12.416, 3.4, 12.416),
			V(0, -3.479, 0.396),
			"orbit",
			V(0, -4.579, 0.396)
		),
	},
}

OlympusBodies.hermes = {
	size = V(17.259, 14.835, 8.969),
	body = {
		mesh("hermes_body", V(3.993, 5.539, 3.646), V(0, -1.059, 0.073)),
		mesh("hermes_head", V(3.878, 3.535, 3.35), V(0, 2.551, -0.502), "head", V(0, 1.295, 0.073)),
		mesh(
			"hermes_left_arm",
			V(2.121, 6.524, 4.082),
			V(-2.681, -1.04, -1.017),
			"strideB",
			V(-2.324, 1.036, 0.073)
		),
		mesh(
			"hermes_right_arm",
			V(2.924, 5.169, 5.066),
			V(3.109, -0.363, -1.509),
			"strideA",
			V(2.324, 1.036, 0.073)
		),
		mesh(
			"hermes_left_leg",
			V(3.035, 5.373, 3.513),
			V(-1.382, -4.731, 0.316),
			"strideA",
			V(-0.95, -2.405, 0.073)
		),
		mesh(
			"hermes_right_leg",
			V(3.035, 5.373, 3.513),
			V(1.382, -4.731, 0.316),
			"strideB",
			V(0.95, -2.405, 0.073)
		),
		mesh(
			"hermes_helmet",
			V(7.2, 5.973, 3.991),
			V(0, 4.431, -0.173),
			"head",
			V(0, 2.968, -0.277)
		),
		mesh(
			"hermes_left_wing",
			V(6.907, 3.976, 2.271),
			V(-4.183, 1.947, 1.665),
			"wingL",
			V(-1.2, 0.595, 1.073)
		),
		mesh(
			"hermes_right_wing",
			V(6.907, 3.976, 2.271),
			V(4.183, 1.947, 1.665),
			"wingR",
			V(1.2, 0.595, 1.073)
		),
		mesh(
			"hermes_cape",
			V(4.284, 6.305, 1.896),
			V(0, -2.152, 2.024),
			"tail",
			V(0, 0.895, 1.223)
		),
	},
}

OlympusBodies.athena = {
	size = V(12.423, 15.17, 9.243),
	body = {
		mesh("athena_body", V(4.214, 7.015, 3.774), V(0, -1.979, 1.385)),
		mesh("athena_head", V(3.883, 5.561, 3.832), V(0, 1.672, 0.962), "head", V(0, 1.429, 1.345)),
		mesh(
			"athena_left_arm",
			V(2.311, 6.737, 5.331),
			V(-2.937, -0.686, -0.105),
			"strideB",
			V(-2.563, 1.149, 1.345)
		),
		mesh(
			"athena_right_arm",
			V(3.153, 6.968, 4.584),
			V(3.384, -0.801, 0.268),
			"strideA",
			V(2.563, 1.149, 1.345)
		),
		mesh(
			"athena_left_leg",
			V(2.468, 5.379, 2.81),
			V(-1.08, -4.895, 1.137),
			"strideA",
			V(-1, -2.571, 1.345)
		),
		mesh(
			"athena_right_leg",
			V(2.468, 5.379, 2.81),
			V(1.08, -4.895, 1.137),
			"strideB",
			V(1, -2.571, 1.345)
		),
		mesh(
			"athena_helmet",
			V(3.641, 6.068, 6.714),
			V(0, 4.551, 1.265),
			"head",
			V(0, 3.071, 0.945)
		),
		mesh("athena_owl", V(2, 3.7, 1.734), V(2.9, 3.879, 1.362), "rider", V(3, 2.329, 1.545)),
		mesh(
			"athena_cape",
			V(4.856, 7.704, 1.899),
			V(0, -2.519, 3.446),
			"tail",
			V(0, 1.229, 2.645)
		),
	},
}

OlympusBodies.artemis = {
	size = V(10.396, 13.235, 11.832),
	body = {
		mesh("artemis_body", V(3.9, 6.623, 3.949), V(0, -0.016, 3.78)),
		mesh(
			"artemis_head",
			V(3.883, 5.561, 3.832),
			V(0, 2.338, 3.232),
			"head",
			V(0, 2.095, 3.566)
		),
		mesh(
			"artemis_left_arm",
			V(2.4, 2.672, 6.845),
			V(-2.785, 1.649, 1.066),
			"strideB",
			V(-2.263, 1.836, 3.566)
		),
		mesh(
			"artemis_right_arm",
			V(2.224, 2.978, 6.558),
			V(2.214, 1.496, 1.21),
			"strideA",
			V(2.263, 1.836, 3.566)
		),
		mesh(
			"artemis_left_leg",
			V(2.323, 5.373, 2.645),
			V(-1.026, -3.931, 3.376),
			"strideA",
			V(-0.95, -1.605, 3.566)
		),
		mesh(
			"artemis_right_leg",
			V(2.323, 5.373, 2.645),
			V(1.026, -3.931, 3.376),
			"strideB",
			V(0.95, -1.605, 3.566)
		),
		mesh("artemis_crown", V(2.3, 1.95, 0.3), V(0, 5.643, 1.716), "head", V(0, 3.618, 3.216)),
		mesh(
			"artemis_moon",
			V(10.396, 6.979, 1.644),
			V(0, 0.284, 5.094),
			"rider",
			V(0, 1.995, 5.666)
		),
		mesh(
			"artemis_deer",
			V(2, 5.7, 4.325),
			V(3.9, -3.755, 3.653),
			"rider",
			V(3.9, -6.605, 4.166)
		),
	},
}

return OlympusBodies
