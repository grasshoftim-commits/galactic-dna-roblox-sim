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
	size = V(4.612, 12.6, 9.494),
	body = {
		mesh("snow_hare_body", V(3.991, 4.947, 5.561), V(0, -2.375, 0.328)),
		mesh(
			"snow_hare_head",
			V(4.363, 4.333, 4.981),
			V(0, -0.694, -2.256),
			"head",
			V(0, -2.08, -1.079)
		),
		mesh(
			"snow_hare_jaws",
			V(1.672, 1.076, 2.153),
			V(0, -1.438, -3.139),
			"head",
			V(0, -0.1, -0.713)
		),
		mesh(
			"snow_hare_front_left_leg",
			V(1.76, 3.354, 2.988),
			V(-1.426, -4.61, -1.296),
			"strideA",
			V(-1.426, -3.4, -0.941)
		),
		mesh(
			"snow_hare_front_right_leg",
			V(1.76, 3.354, 2.988),
			V(1.426, -4.61, -1.296),
			"strideB",
			V(1.426, -3.4, -0.941)
		),
		mesh(
			"snow_hare_hind_left_leg",
			V(1.76, 3.537, 2.748),
			V(-1.426, -4.519, 2.104),
			"strideB",
			V(-1.426, -3.4, 2.233)
		),
		mesh(
			"snow_hare_hind_right_leg",
			V(1.76, 3.537, 2.748),
			V(1.426, -4.519, 2.104),
			"strideA",
			V(1.426, -3.4, 2.233)
		),
		mesh(
			"snow_hare_ears",
			V(3.044, 5.302, 1.236),
			V(0, 3.649, -1.551),
			"head",
			V(0, -0.1, -2.185)
		),
		mesh("snow_hare_tail", V(1.755, 1.9, 1.663), V(0, -2, 3.915), "tail", V(0, -2.3, 3.415)),
	},
}

IceBodies.ice_penguin = {
	size = V(8.768, 11.3, 6.488),
	body = {
		mesh("ice_penguin_body", V(4.7, 5.351, 4.186), V(0, -1.926, -0.085)),
		mesh(
			"ice_penguin_head",
			V(5.8, 3.392, 4.496),
			V(0, 2.154, -0.996),
			"head",
			V(0, 0.55, 0.044)
		),
		mesh(
			"ice_penguin_jaws",
			V(1.28, 0.477, 1.616),
			V(0, 1.01, -1.563),
			"head",
			V(0, 1.85, 1.252)
		),
		mesh(
			"ice_penguin_crest",
			V(3.4, 2.623, 0.983),
			V(0, 4.339, 0.118),
			"head",
			V(0, 1.85, -0.156)
		),
		mesh(
			"ice_penguin_left_flipper",
			V(3.256, 4.623, 0.752),
			V(-2.756, -2.019, 0.009),
			"wingL",
			V(-2, -0.25, 0.044)
		),
		mesh(
			"ice_penguin_right_flipper",
			V(3.256, 4.623, 0.752),
			V(2.756, -2.019, 0.009),
			"wingR",
			V(2, -0.25, 0.044)
		),
		mesh(
			"ice_penguin_left_leg",
			V(2.796, 1.998, 3.046),
			V(-1, -4.649, -0.829),
			"strideA",
			V(-1, -3.95, 0.044)
		),
		mesh(
			"ice_penguin_right_leg",
			V(2.796, 1.998, 3.046),
			V(1, -4.649, -0.829),
			"strideB",
			V(1, -3.95, 0.044)
		),
		mesh(
			"ice_penguin_tail",
			V(2, 1.416, 2.13),
			V(0, -4.242, 2.179),
			"tail",
			V(0, -3.95, 1.444)
		),
	},
}

IceBodies.polar_fox = {
	size = V(4.642, 13.6, 15.415),
	body = {
		mesh("polar_fox_body", V(4.014, 4.657, 6.997), V(0, -1.747, 0.37)),
		mesh(
			"polar_fox_head",
			V(4.642, 5.775, 6.979),
			V(0, -0.163, -4.218),
			"head",
			V(0, -1.215, -1.692)
		),
		mesh(
			"polar_fox_jaws",
			V(1.425, 1.08, 2.971),
			V(0, -0.533, -5.558),
			"head",
			V(0, 0.7, -2.794)
		),
		mesh(
			"polar_fox_front_left_leg",
			V(1.874, 5.549, 3.663),
			V(-1.196, -4.012, -1.637),
			"strideA",
			V(-1.196, -2.05, -1.506)
		),
		mesh(
			"polar_fox_front_right_leg",
			V(1.874, 5.549, 3.663),
			V(1.196, -4.012, -1.637),
			"strideB",
			V(1.196, -2.05, -1.506)
		),
		mesh(
			"polar_fox_hind_left_leg",
			V(1.874, 5.626, 3.46),
			V(-1.196, -3.973, 3.042),
			"strideB",
			V(-1.196, -2.05, 2.772)
		),
		mesh(
			"polar_fox_hind_right_leg",
			V(1.874, 5.626, 3.46),
			V(1.196, -3.973, 3.042),
			"strideA",
			V(1.196, -2.05, 2.772)
		),
		mesh(
			"polar_fox_tail",
			V(3.067, 8.793, 4.508),
			V(0, 2.404, 5.454),
			"tail",
			V(0, -1.5, 3.526)
		),
		mesh(
			"polar_fox_ears",
			V(3.196, 2.798, 0.893),
			V(0, 2.923, -3.631),
			"head",
			V(0, 0.7, -4.174)
		),
	},
}

IceBodies.ice_seal = {
	size = V(9.583, 6.671, 14.618),
	body = {
		mesh("ice_seal_body", V(4.4, 6.139, 7.886), V(0, -0.005, 0.188)),
		mesh(
			"ice_seal_head",
			V(5.8, 4.538, 5.666),
			V(0, 1.066, -4.476),
			"head",
			V(0, -0.136, -3.191)
		),
		mesh(
			"ice_seal_jaws",
			V(2.423, 1.145, 2.206),
			V(0, -0.009, -5.462),
			"head",
			V(0, 1.664, -2.927)
		),
		mesh(
			"ice_seal_tusks",
			V(2.189, 3.11, 0.64),
			V(0, -0.88, -6.761),
			"head",
			V(0, 1.664, -4.491)
		),
		mesh(
			"ice_seal_left_flipper",
			V(3.474, 2.087, 2.127),
			V(-3.054, -2.218, -2.695),
			"skitterA",
			V(-1.7, -1.636, -2.491)
		),
		mesh(
			"ice_seal_right_flipper",
			V(3.474, 2.087, 2.127),
			V(3.054, -2.218, -2.695),
			"skitterB",
			V(1.7, -1.636, -2.491)
		),
		mesh(
			"ice_seal_tail",
			V(5.2, 1.368, 4.012),
			V(0, -2.133, 5.303),
			"tail",
			V(0, -2.036, 3.609)
		),
	},
}

IceBodies.snow_owl = {
	size = V(19.09, 11.903, 6.805),
	body = {
		mesh("snow_owl_body", V(3.78, 4.894, 4.533), V(0, -1.514, -0.035)),
		mesh(
			"snow_owl_head",
			V(4.687, 4.816, 4.666),
			V(0, 1.558, -1.069),
			"head",
			V(0, 0.04, -0.236)
		),
		mesh(
			"snow_owl_jaws",
			V(1.4, 0.516, 1.422),
			V(0, 1.232, -2.024),
			"head",
			V(0, 2.151, 0.319)
		),
		mesh(
			"snow_owl_left_wing",
			V(7.441, 3.105, 2.358),
			V(-4.78, 0.396, 0.537),
			"wingL",
			V(-1.488, -0.574, -0.141)
		),
		mesh(
			"snow_owl_right_wing",
			V(7.441, 3.105, 2.358),
			V(4.78, 0.396, 0.537),
			"wingR",
			V(1.488, -0.574, -0.141)
		),
		mesh(
			"snow_owl_left_leg",
			V(2.399, 3.812, 2.884),
			V(-0.9, -4.045, -0.068),
			"strideA",
			V(-0.9, -2.674, 0.409)
		),
		mesh(
			"snow_owl_right_leg",
			V(2.399, 3.812, 2.884),
			V(0.9, -4.045, -0.068),
			"strideB",
			V(0.9, -2.674, 0.409)
		),
		mesh(
			"snow_owl_tail",
			V(2.668, 2.762, 2.146),
			V(0, -3.732, 1.328),
			"tail",
			V(0, -2.95, 0.957)
		),
		mesh(
			"snow_owl_tufts",
			V(4.6, 2.897, 0.847),
			V(0, 4.503, -0.765),
			"head",
			V(0, 2.151, -0.941)
		),
	},
}

IceBodies.frost_wolf = {
	size = V(5.088, 12.482, 18.293),
	body = {
		mesh("frost_wolf_body", V(4.57, 6.429, 8.849), V(0, -0.064, 0.118)),
		mesh(
			"frost_wolf_head",
			V(4.961, 7.04, 7.795),
			V(0, 1.219, -5.249),
			"head",
			V(0, -0.088, -2.615)
		),
		mesh(
			"frost_wolf_jaws",
			V(2.028, 1.156, 3.248),
			V(0, 0.412, -6.811),
			"head",
			V(0, 1.859, -3.823)
		),
		mesh(
			"frost_wolf_front_left_leg",
			V(2.328, 6.038, 4.115),
			V(-1.38, -3.203, -2.732),
			"strideA",
			V(-1.38, -1.016, -2.375)
		),
		mesh(
			"frost_wolf_front_right_leg",
			V(2.328, 6.038, 4.115),
			V(1.38, -3.203, -2.732),
			"strideB",
			V(1.38, -1.016, -2.375)
		),
		mesh(
			"frost_wolf_hind_left_leg",
			V(2.328, 6.243, 3.871),
			V(-1.38, -3.1, 3.21),
			"strideB",
			V(-1.38, -1.016, 3.145)
		),
		mesh(
			"frost_wolf_hind_right_leg",
			V(2.328, 6.243, 3.871),
			V(1.38, -3.1, 3.21),
			"strideA",
			V(1.38, -1.016, 3.145)
		),
		mesh(
			"frost_wolf_tail",
			V(2.751, 7.114, 5.419),
			V(0, 2.684, 6.437),
			"tail",
			V(0, -0.341, 4.105)
		),
		mesh(
			"frost_wolf_ears",
			V(3.408, 2.808, 0.951),
			V(0, 4.135, -4.716),
			"head",
			V(0, 1.859, -5.295)
		),
	},
}

IceBodies.saber_tiger = {
	size = V(6.002, 9.142, 15.911),
	body = {
		mesh("saber_tiger_body", V(4.025, 5.567, 8.314), V(0, 1.392, 0.635)),
		mesh(
			"saber_tiger_head",
			V(4.772, 4.61, 7.365),
			V(0, 1.844, -4.273),
			"head",
			V(0, 1.149, -1.839)
		),
		mesh(
			"saber_tiger_jaws",
			V(2.461, 1.457, 2.996),
			V(0, 0.497, -5.701),
			"head",
			V(0, 2.429, -2.743)
		),
		mesh(
			"saber_tiger_front_left_leg",
			V(2.782, 5.492, 5.097),
			V(-1.61, -1.801, -2.33),
			"strideA",
			V(-1.61, 0.179, -1.617)
		),
		mesh(
			"saber_tiger_front_right_leg",
			V(2.782, 5.492, 5.097),
			V(1.61, -1.801, -2.33),
			"strideB",
			V(1.61, 0.179, -1.617)
		),
		mesh(
			"saber_tiger_hind_left_leg",
			V(2.782, 5.799, 4.765),
			V(-1.61, -1.647, 3.113),
			"strideB",
			V(-1.61, 0.179, 3.489)
		),
		mesh(
			"saber_tiger_hind_right_leg",
			V(2.782, 5.799, 4.765),
			V(1.61, -1.647, 3.113),
			"strideA",
			V(1.61, 0.179, 3.489)
		),
		mesh(
			"saber_tiger_tail",
			V(1.681, 3.481, 3.766),
			V(0, 2.201, 6.073),
			"tail",
			V(0, 0.929, 4.447)
		),
		mesh(
			"saber_tiger_ears",
			V(4.024, 1.25, 0.683),
			V(0, 3.946, -4.174),
			"head",
			V(0, 2.429, -4.353)
		),
		mesh(
			"saber_tiger_fangs",
			V(2.29, 3.184, 0.768),
			V(0, -0.079, -6.991),
			"head",
			V(0, 2.429, -4.353)
		),
	},
}

IceBodies.polar_bear = {
	size = V(11.176, 11.458, 7.167),
	body = {
		mesh("polar_bear_body", V(9.83, 7.835, 4.436), V(0, 1.438, 1.135)),
		mesh(
			"polar_bear_head",
			V(4.363, 3.579, 4.764),
			V(0, 3.554, -0.681),
			"head",
			V(0, 2.571, 0.929)
		),
		mesh(
			"polar_bear_jaws",
			V(1.824, 1.335, 2.698),
			V(0, 2.425, -1.006),
			"head",
			V(0, 3.771, 1.701)
		),
		mesh(
			"polar_bear_left_arm",
			V(3.424, 8.567, 6.213),
			V(-3.876, 0.142, -0.477),
			"strideB",
			V(-3.278, 2.249, 0.929)
		),
		mesh(
			"polar_bear_right_arm",
			V(3.424, 8.567, 6.213),
			V(3.876, 0.142, -0.477),
			"strideA",
			V(3.278, 2.249, 0.929)
		),
		mesh(
			"polar_bear_left_leg",
			V(3.265, 4.029, 5.117),
			V(-1.512, -3.685, -0.122),
			"strideA",
			V(-1.4, -2.029, 0.929)
		),
		mesh(
			"polar_bear_right_leg",
			V(3.265, 4.029, 5.117),
			V(1.512, -3.685, -0.122),
			"strideB",
			V(1.4, -2.029, 0.929)
		),
		mesh(
			"polar_bear_ears",
			V(3.679, 1.142, 0.624),
			V(0, 5.158, 0.393),
			"head",
			V(0, 3.771, 0.229)
		),
		mesh(
			"polar_bear_tail",
			V(1.201, 1.3, 1.109),
			V(0, -1.729, 3.029),
			"tail",
			V(0, -1.829, 2.529)
		),
	},
}

IceBodies.woolly_rhino = {
	size = V(7.658, 12.007, 15.797),
	body = {
		mesh("woolly_rhino_body", V(5.5, 7.5, 9.729), V(0, -0.146, 1.987)),
		mesh(
			"woolly_rhino_head",
			V(4.5, 4.323, 7.913),
			V(0, -0.531, -3.566),
			"head",
			V(0, -0.019, -0.996)
		),
		mesh(
			"woolly_rhino_jaws",
			V(2.257, 1.188, 3.268),
			V(0, -2.35, -5.398),
			"head",
			V(0, -0.696, -2.358)
		),
		mesh(
			"woolly_rhino_front_left_leg",
			V(3.794, 5.137, 4.231),
			V(-1.932, -3.435, -0.983),
			"strideA",
			V(-1.932, -1.596, -0.756)
		),
		mesh(
			"woolly_rhino_front_right_leg",
			V(3.794, 5.137, 4.231),
			V(1.932, -3.435, -0.983),
			"strideB",
			V(1.932, -1.596, -0.756)
		),
		mesh(
			"woolly_rhino_hind_left_leg",
			V(3.794, 5.483, 4.189),
			V(-1.932, -3.262, 4.94),
			"strideB",
			V(-1.932, -1.596, 4.764)
		),
		mesh(
			"woolly_rhino_hind_right_leg",
			V(3.794, 5.483, 4.189),
			V(1.932, -3.262, 4.94),
			"strideA",
			V(1.932, -1.596, 4.764)
		),
		mesh(
			"woolly_rhino_tail",
			V(0.917, 1.975, 2.095),
			V(0, -0.859, 6.851),
			"tail",
			V(0, -0.096, 6.024)
		),
		mesh(
			"woolly_rhino_horns",
			V(1.24, 6.845, 3.212),
			V(0, 2.581, -6.293),
			"head",
			V(0, -0.696, -3.876)
		),
		mesh(
			"woolly_rhino_ears",
			V(3.452, 1.439, 0.715),
			V(0, 1.034, -3.725),
			"head",
			V(0, -0.696, -3.876)
		),
	},
}

IceBodies.yeti = {
	size = V(12.9, 12.798, 6.005),
	body = {
		mesh("yeti_body", V(6.24, 5.432, 4.6), V(0, -0.375, 0.703)),
		mesh("yeti_head", V(5.2, 4.929, 3.704), V(0, 3.077, -1.151), "head", V(0, 1.912, 0.152)),
		mesh("yeti_jaws", V(2.356, 1.519, 1.871), V(0, 1.604, -1.66), "head", V(0, 2.842, 0.578)),
		mesh(
			"yeti_left_arm",
			V(4.114, 8.92, 5.311),
			V(-4.393, -1.939, -0.284),
			"strideB",
			V(-3.505, 1.604, 1.216)
		),
		mesh(
			"yeti_right_arm",
			V(4.114, 8.92, 5.311),
			V(4.393, -1.939, -0.284),
			"strideA",
			V(3.505, 1.604, 1.216)
		),
		mesh(
			"yeti_left_leg",
			V(2.981, 4.223, 4.246),
			V(-1.458, -4.25, 0.476),
			"strideA",
			V(-1.35, -2.488, 1.216)
		),
		mesh(
			"yeti_right_leg",
			V(2.981, 4.223, 4.246),
			V(1.458, -4.25, 0.476),
			"strideB",
			V(1.35, -2.488, 1.216)
		),
		mesh("yeti_horns", V(4.128, 2.786, 1.461), V(0, 5.006, -0.71), "head", V(0, 2.842, -0.848)),
	},
}

IceBodies.giant_mammoth = {
	size = V(8.383, 11.973, 18.661),
	body = {
		mesh("giant_mammoth_body", V(5.8, 9.275, 9.645), V(0, 1.059, 3.205)),
		mesh(
			"giant_mammoth_head",
			V(5.181, 6.129, 6.248),
			V(0, 2.922, -1.306),
			"head",
			V(0, 1.612, 0.359)
		),
		mesh(
			"giant_mammoth_front_left_leg",
			V(4.335, 7.283, 4.889),
			V(-2.024, -2.345, 0.381),
			"strideA",
			V(-2.024, 0.292, 0.599)
		),
		mesh(
			"giant_mammoth_front_right_leg",
			V(4.335, 7.283, 4.889),
			V(2.024, -2.345, 0.381),
			"strideB",
			V(2.024, 0.292, 0.599)
		),
		mesh(
			"giant_mammoth_hind_left_leg",
			V(4.335, 7.659, 4.971),
			V(-2.024, -2.157, 6.334),
			"strideB",
			V(-2.024, 0.292, 6.119)
		),
		mesh(
			"giant_mammoth_hind_right_leg",
			V(4.335, 7.659, 4.971),
			V(2.024, -2.157, 6.334),
			"strideA",
			V(2.024, 0.292, 6.119)
		),
		mesh(
			"giant_mammoth_tail",
			V(0.917, 2.194, 2.076),
			V(0, 0.345, 8.293),
			"tail",
			V(0, 1.222, 7.479)
		),
		mesh(
			"giant_mammoth_trunk",
			V(1.638, 5.481, 5.728),
			V(0, -0.025, -5.718),
			"head",
			V(0, 2.922, -1.921)
		),
		mesh(
			"giant_mammoth_tusks",
			V(6.167, 3.235, 6.341),
			V(0, 0.199, -6.16),
			"head",
			V(0, 2.922, -1.921)
		),
		mesh(
			"giant_mammoth_ears",
			V(8.053, 3.65, 1.529),
			V(0, 3.108, -0.646),
			"head",
			V(0, 2.922, -1.921)
		),
	},
}

IceBodies.crystal_stag = {
	size = V(6.5, 16.206, 13.678),
	body = {
		mesh("crystal_stag_body", V(3.024, 4.492, 8.344), V(0, -0.552, 0.777)),
		mesh(
			"crystal_stag_head",
			V(3.409, 5.127, 6.657),
			V(0, 0.862, -3.51),
			"head",
			V(0, -0.673, -1.322)
		),
		mesh(
			"crystal_stag_jaws",
			V(1.425, 0.833, 2.476),
			V(0, 1.011, -5.045),
			"head",
			V(0, 2.197, -2.742)
		),
		mesh(
			"crystal_stag_front_left_leg",
			V(1.8, 7.465, 2.642),
			V(-1.288, -4.37, -1.091),
			"strideA",
			V(-1.288, -1.603, -1.112)
		),
		mesh(
			"crystal_stag_front_right_leg",
			V(1.8, 7.465, 2.642),
			V(1.288, -4.37, -1.091),
			"strideB",
			V(1.288, -1.603, -1.112)
		),
		mesh(
			"crystal_stag_hind_left_leg",
			V(1.8, 7.576, 2.921),
			V(-1.288, -4.315, 3.636),
			"strideB",
			V(-1.288, -1.603, 3.718)
		),
		mesh(
			"crystal_stag_hind_right_leg",
			V(1.8, 7.576, 2.921),
			V(1.288, -4.315, 3.636),
			"strideA",
			V(1.288, -1.603, 3.718)
		),
		mesh(
			"crystal_stag_tail",
			V(1.278, 1.761, 2.325),
			V(0, -0.135, 5.677),
			"tail",
			V(0, -0.703, 4.808)
		),
		mesh(
			"crystal_stag_ears",
			V(4.513, 0.746, 0.612),
			V(0, 2.716, -3.573),
			"head",
			V(0, 2.197, -3.892)
		),
		mesh(
			"crystal_stag_antlers",
			V(6.5, 5.08, 1.163),
			V(0, 5.563, -3.623),
			"head",
			V(0, 2.197, -3.892)
		),
	},
}

IceBodies.ice_dragon = {
	size = V(18.748, 12.7, 21.007),
	body = {
		mesh("ice_dragon_body", V(3.564, 5.871, 8.949), V(0, 0.065, -0.845)),
		mesh(
			"ice_dragon_head",
			V(6.4, 7.865, 8.203),
			V(0, 2.417, -6.402),
			"head",
			V(0, -0.33, -3.615)
		),
		mesh(
			"ice_dragon_jaws",
			V(2.31, 1.261, 3.485),
			V(0, 1.394, -8.188),
			"head",
			V(0, 2.85, -5.079)
		),
		mesh(
			"ice_dragon_front_left_leg",
			V(2.782, 5.815, 5.077),
			V(-1.518, -3.418, -4.11),
			"strideA",
			V(-1.518, -1.315, -3.387)
		),
		mesh(
			"ice_dragon_front_right_leg",
			V(2.782, 5.815, 5.077),
			V(1.518, -3.418, -4.11),
			"strideB",
			V(1.518, -1.315, -3.387)
		),
		mesh(
			"ice_dragon_hind_left_leg",
			V(2.782, 6.117, 4.751),
			V(-1.518, -3.267, 1.498),
			"strideB",
			V(-1.518, -1.315, 1.857)
		),
		mesh(
			"ice_dragon_hind_right_leg",
			V(2.782, 6.117, 4.751),
			V(1.518, -3.267, 1.498),
			"strideA",
			V(1.518, -1.315, 1.857)
		),
		mesh(
			"ice_dragon_tail",
			V(2.1, 3.682, 8.426),
			V(0, -1.248, 6.29),
			"tail",
			V(0, -1.05, 2.749)
		),
		mesh(
			"ice_dragon_horns",
			V(4.193, 2.284, 3.956),
			V(0, 4.748, -4.369),
			"head",
			V(0, 2.85, -6.551)
		),
		mesh(
			"ice_dragon_left_wing",
			V(8.517, 5.447, 2.712),
			V(-4.885, 2.475, -1.593),
			"wingL",
			V(-1.155, 0.47, -2.361)
		),
		mesh(
			"ice_dragon_right_wing",
			V(8.517, 5.447, 2.712),
			V(4.885, 2.475, -1.593),
			"wingR",
			V(1.155, 0.47, -2.361)
		),
	},
}

IceBodies.glacier_kraken = {
	size = V(16.976, 15.829, 16.93),
	body = {
		mesh(
			"glacier_kraken_body",
			V(8.2, 8.154, 6.23),
			V(0, -1.209, -0.451),
			"head",
			V(0, -2.886, 0.029)
		),
		mesh(
			"glacier_kraken_crown",
			V(5.909, 5.81, 5.625),
			V(0, 5.01, 0.341),
			"head",
			V(0, 0.115, 0.029)
		),
		mesh(
			"glacier_kraken_front_left_arm",
			V(4.082, 4.729, 7.894),
			V(-1.666, -5.55, -4.518),
			"skitterA",
			V(-0.599, -4.486, -1.455)
		),
		mesh(
			"glacier_kraken_front_right_arm",
			V(4.082, 4.729, 7.894),
			V(1.666, -5.55, -4.518),
			"skitterB",
			V(0.599, -4.486, -1.455)
		),
		mesh(
			"glacier_kraken_second_left_arm",
			V(7.713, 4.584, 4.423),
			V(-4.574, -5.477, -1.614),
			"skitterB",
			V(-1.473, -4.486, -0.596)
		),
		mesh(
			"glacier_kraken_second_right_arm",
			V(7.713, 4.584, 4.423),
			V(4.574, -5.477, -1.614),
			"skitterA",
			V(1.473, -4.486, -0.596)
		),
		mesh(
			"glacier_kraken_third_left_arm",
			V(7.756, 4.729, 4.318),
			V(-4.61, -5.55, 1.593),
			"skitterA",
			V(-1.483, -4.486, 0.628)
		),
		mesh(
			"glacier_kraken_third_right_arm",
			V(7.756, 4.729, 4.318),
			V(4.61, -5.55, 1.593),
			"skitterB",
			V(1.483, -4.486, 0.628)
		),
		mesh(
			"glacier_kraken_rear_left_arm",
			V(4.192, 4.556, 7.855),
			V(-1.75, -5.464, 4.537),
			"skitterB",
			V(-0.625, -4.486, 1.502)
		),
		mesh(
			"glacier_kraken_rear_right_arm",
			V(4.192, 4.556, 7.855),
			V(1.75, -5.464, 4.537),
			"skitterA",
			V(0.625, -4.486, 1.502)
		),
	},
}

IceBodies.ice_king = {
	size = V(11.116, 14.917, 8.673),
	body = {
		mesh("ice_king_body", V(10.23, 10.589, 3.932), V(0, -0.447, 0.943)),
		mesh(
			"ice_king_head",
			V(3.818, 5.121, 3.165),
			V(0, 2.214, 0.392),
			"head",
			V(0, 1.858, 0.987)
		),
		mesh(
			"ice_king_left_arm",
			V(3.369, 7.309, 6.074),
			V(-3.873, 0.297, -0.174),
			"strideB",
			V(-3.339, 1.543, 0.987)
		),
		mesh(
			"ice_king_right_arm",
			V(3.369, 8.782, 5.292),
			V(3.873, -0.439, 0.216),
			"strideA",
			V(3.339, 1.543, 0.987)
		),
		mesh(
			"ice_king_left_leg",
			V(3.048, 5.198, 3.472),
			V(-1.404, -4.859, 0.706),
			"strideA",
			V(-1.3, -2.642, 0.987)
		),
		mesh(
			"ice_king_right_leg",
			V(3.048, 5.198, 3.472),
			V(1.404, -4.859, 0.706),
			"strideB",
			V(1.3, -2.642, 0.987)
		),
		mesh("ice_king_crown", V(4.06, 3.01, 3.92), V(0, 5.953, 0.687), "head", V(0, 3.398, 0.687)),
		mesh("ice_king_cape", V(7.136, 8.904, 1.9), V(0, -2.49, 3.387), "tail", V(0, 1.858, 2.587)),
	},
}

IceBodies.aurora_leviathan = {
	size = V(14.8, 9.966, 27.131),
	body = {
		mesh("aurora_leviathan_body", V(10, 7.214, 21.396), V(0, 1.376, 2.868)),
		mesh(
			"aurora_leviathan_head",
			V(10, 7.236, 7.331),
			V(0, 1.299, -9.9),
			"head",
			V(0, 0.017, -7.435)
		),
		mesh(
			"aurora_leviathan_jaws",
			V(3.933, 1.802, 4.059),
			V(0, -1.541, -10.903),
			"head",
			V(0, 0.317, -7.08)
		),
		mesh(
			"aurora_leviathan_left_fin",
			V(6.207, 1.4, 5.663),
			V(-4.296, -0.183, -3.266),
			"wingL",
			V(-2.2, -0.483, -5.035)
		),
		mesh(
			"aurora_leviathan_right_fin",
			V(6.207, 1.4, 5.663),
			V(4.296, -0.183, -3.266),
			"wingR",
			V(2.2, -0.483, -5.035)
		),
		mesh(
			"aurora_leviathan_left_ribbon",
			V(5.061, 2.958, 7.66),
			V(-3.67, 1.138, 3.136),
			"wingL",
			V(-1.9, 0.317, -0.235)
		),
		mesh(
			"aurora_leviathan_right_ribbon",
			V(5.061, 2.958, 7.66),
			V(3.67, 1.138, 3.136),
			"wingR",
			V(1.9, 0.317, -0.235)
		),
	},
}

return IceBodies
