--!strict
-- The creatures of the electro planet, put together from the pieces in Plates. The first piece is
-- always the trunk. Made by the workshop.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local ElectroBodies: { [string]: Sculpted } = {}

ElectroBodies.spark_mouse = {
	size = V(4.634, 11.168, 13.64),
	body = {
		mesh("spark_mouse_body", V(3.32, 3.556, 6.486), V(0, -1.612, 0.319)),
		mesh(
			"spark_mouse_head",
			V(4.5, 3.937, 6.287),
			V(0, -0.231, -3.677),
			"head",
			V(0, -1.009, -1.477)
		),
		mesh(
			"spark_mouse_jaws",
			V(1.505, 1.153, 2.621),
			V(0, -1.25, -4.784),
			"head",
			V(0, 0.116, -2.075)
		),
		mesh(
			"spark_mouse_front_left_leg",
			V(1.874, 3.585, 3.174),
			V(-1.38, -3.778, -1.685),
			"strideA",
			V(-1.38, -2.484, -1.309)
		),
		mesh(
			"spark_mouse_front_right_leg",
			V(1.874, 3.585, 3.174),
			V(1.38, -3.778, -1.685),
			"strideB",
			V(1.38, -2.484, -1.309)
		),
		mesh(
			"spark_mouse_hind_left_leg",
			V(1.874, 3.782, 2.928),
			V(-1.38, -3.679, 2.42),
			"strideB",
			V(-1.38, -2.484, 2.555)
		),
		mesh(
			"spark_mouse_hind_right_leg",
			V(1.874, 3.782, 2.928),
			V(1.38, -3.679, 2.42),
			"strideA",
			V(1.38, -2.484, 2.555)
		),
		mesh(
			"spark_mouse_tail",
			V(2.342, 7.358, 3.715),
			V(0.069, 1.905, 4.963),
			"tail",
			V(0, -1.384, 3.307)
		),
		mesh(
			"spark_mouse_ears",
			V(3.066, 4.176, 1.145),
			V(0, 3.328, -3.003),
			"head",
			V(0, 0.116, -3.593)
		),
	},
}

ElectroBodies.volt_beetle = {
	size = V(11.8, 8.8, 11.941),
	body = {
		mesh("volt_beetle_body", V(5.379, 4.709, 6.792), V(0, 0.045, 2.574)),
		mesh(
			"volt_beetle_head",
			V(3.954, 2.556, 2.785),
			V(0, -0.753, -1.675),
			"head",
			V(0, -1, -0.57)
		),
		mesh(
			"volt_beetle_horns",
			V(5.64, 6.356, 4.747),
			V(0, 1.222, -3.597),
			"head",
			V(0, -1, -0.57)
		),
		mesh(
			"volt_beetle_front_left_leg",
			V(3.842, 5.556, 2.44),
			V(-3.511, -1.622, -0.35),
			"skitterA",
			V(-2, -1.4, 0.43)
		),
		mesh(
			"volt_beetle_front_right_leg",
			V(3.842, 5.556, 2.44),
			V(3.511, -1.622, -0.35),
			"skitterB",
			V(2, -1.4, 0.43)
		),
		mesh(
			"volt_beetle_second_left_leg",
			V(4.248, 5.556, 1.012),
			V(-3.776, -1.622, 1.98),
			"skitterB",
			V(-2, -1.4, 1.98)
		),
		mesh(
			"volt_beetle_second_right_leg",
			V(4.248, 5.556, 1.012),
			V(3.776, -1.622, 1.98),
			"skitterA",
			V(2, -1.4, 1.98)
		),
		mesh(
			"volt_beetle_third_left_leg",
			V(3.842, 5.556, 2.44),
			V(-3.511, -1.622, 4.309),
			"skitterA",
			V(-2, -1.4, 3.53)
		),
		mesh(
			"volt_beetle_third_right_leg",
			V(3.842, 5.556, 2.44),
			V(3.511, -1.622, 4.309),
			"skitterB",
			V(2, -1.4, 3.53)
		),
	},
}

ElectroBodies.shock_eel = {
	size = V(10, 8.52, 20.074),
	body = {
		mesh("shock_eel_body", V(3.245, 6.292, 15.897), V(0, -0.766, 2.088)),
		mesh(
			"shock_eel_head",
			V(4.772, 3.775, 4.725),
			V(0, -1.027, -7.674),
			"head",
			V(0, -1.06, -5.599)
		),
		mesh(
			"shock_eel_jaws",
			V(2.826, 1.457, 2.746),
			V(0, -2.191, -8.045),
			"head",
			V(0, -0.86, -5.312)
		),
		mesh(
			"shock_eel_feelers",
			V(7.346, 4.004, 2.762),
			V(0, 2.258, -7.391),
			"head",
			V(0, -1.06, -5.599)
		),
		mesh(
			"shock_eel_left_fin",
			V(4.366, 0.814, 3.227),
			V(-2.817, -1.653, -3.313),
			"wingL",
			V(-1.4, -1.46, -4.099)
		),
		mesh(
			"shock_eel_right_fin",
			V(4.366, 0.814, 3.227),
			V(2.817, -1.653, -3.313),
			"wingR",
			V(1.4, -1.46, -4.099)
		),
	},
}

ElectroBodies.spark_gecko = {
	size = V(7.251, 10.419, 18.127),
	body = {
		mesh("spark_gecko_body", V(3.456, 4.56, 7.679), V(0, -0.935, -0.587)),
		mesh(
			"spark_gecko_head",
			V(4.636, 3.821, 6.868),
			V(0, -0.846, -5.63),
			"head",
			V(0, -1.389, -3.004)
		),
		mesh(
			"spark_gecko_jaws",
			V(2.746, 1.203, 2.95),
			V(0, -2.112, -6.985),
			"head",
			V(0, -0.607, -4.066)
		),
		mesh(
			"spark_gecko_front_left_leg",
			V(2.661, 3.624, 3.443),
			V(-2.295, -3.397, -3.313),
			"strideA",
			V(-1.7, -2.207, -2.806)
		),
		mesh(
			"spark_gecko_front_right_leg",
			V(2.661, 3.624, 3.443),
			V(2.295, -3.397, -3.313),
			"strideB",
			V(1.7, -2.207, -2.806)
		),
		mesh(
			"spark_gecko_hind_left_leg",
			V(2.661, 3.795, 3.239),
			V(-2.295, -3.312, 1.493),
			"strideB",
			V(-1.7, -2.207, 1.748)
		),
		mesh(
			"spark_gecko_hind_right_leg",
			V(2.661, 3.795, 3.239),
			V(2.295, -3.312, 1.493),
			"strideA",
			V(1.7, -2.207, 1.748)
		),
		mesh(
			"spark_gecko_tail",
			V(2.106, 8.42, 7.014),
			V(0.053, 1, 5.557),
			"tail",
			V(0, -1.907, 2.57)
		),
		mesh(
			"spark_gecko_frill",
			V(6.568, 4.525, 1.13),
			V(0, 0.431, -3.995),
			"head",
			V(0, -1.207, -3.83)
		),
	},
}

ElectroBodies.plasma_jelly = {
	size = V(8.4, 14.6, 7.771),
	body = {
		mesh("plasma_jelly_body", V(6.8, 8.1, 7.771), V(0, 3.25, 0), "head", V(0, 1.4, 0.586)),
		mesh(
			"plasma_jelly_front_left_arm",
			V(2.416, 7.153, 1.898),
			V(-2.692, -3.724, -1.578),
			"skitterA",
			V(-2.2, -0.5, -1.314)
		),
		mesh(
			"plasma_jelly_front_right_arm",
			V(2.416, 7.153, 1.898),
			V(2.692, -3.724, -1.578),
			"skitterB",
			V(2.2, -0.5, -1.314)
		),
		mesh(
			"plasma_jelly_second_left_arm",
			V(2.416, 7.114, 1.36),
			V(-2.992, -3.743, 0.586),
			"skitterB",
			V(-2.5, -0.5, 0.586)
		),
		mesh(
			"plasma_jelly_second_right_arm",
			V(2.416, 7.114, 1.36),
			V(2.992, -3.743, 0.586),
			"skitterA",
			V(2.5, -0.5, 0.586)
		),
		mesh(
			"plasma_jelly_third_left_arm",
			V(2.416, 7.153, 1.898),
			V(-2.692, -3.724, 2.749),
			"skitterA",
			V(-2.2, -0.5, 2.486)
		),
		mesh(
			"plasma_jelly_third_right_arm",
			V(2.416, 7.153, 1.898),
			V(2.692, -3.724, 2.749),
			"skitterB",
			V(2.2, -0.5, 2.486)
		),
		mesh(
			"plasma_jelly_frills",
			V(2.687, 4.627, 2.687),
			V(0, -2.786, 0.586),
			"rider",
			V(0, -0.6, 0.586)
		),
	},
}

ElectroBodies.chrome_fox = {
	size = V(5, 14.321, 16.334),
	body = {
		mesh("chrome_fox_body", V(2.9, 3.98, 7.394), V(0, -0.971, 0.236)),
		mesh(
			"chrome_fox_head",
			V(3.954, 4.426, 7.146),
			V(0, 0.351, -4.594),
			"head",
			V(0, -0.876, -1.98)
		),
		mesh(
			"chrome_fox_jaws",
			V(1.378, 1.05, 3.015),
			V(0, -0.051, -6.016),
			"head",
			V(0, 1.139, -3.272)
		),
		mesh(
			"chrome_fox_front_left_leg",
			V(1.93, 6.221, 3.392),
			V(-1.196, -4.036, -2.105),
			"strideA",
			V(-1.196, -1.746, -1.782)
		),
		mesh(
			"chrome_fox_front_right_leg",
			V(1.93, 6.221, 3.392),
			V(1.196, -4.036, -2.105),
			"strideB",
			V(1.196, -1.746, -1.782)
		),
		mesh(
			"chrome_fox_hind_left_leg",
			V(1.93, 6.381, 2.94),
			V(-1.196, -3.956, 2.754),
			"strideB",
			V(-1.196, -1.746, 2.772)
		),
		mesh(
			"chrome_fox_hind_right_leg",
			V(1.93, 6.381, 2.94),
			V(1.196, -3.956, 2.754),
			"strideA",
			V(1.196, -1.746, 2.772)
		),
		mesh(
			"chrome_fox_tail",
			V(3.363, 8.901, 4.913),
			V(0, 2.71, 5.711),
			"tail",
			V(0, -1.261, 3.594)
		),
		mesh(
			"chrome_fox_ears",
			V(3.089, 2.705, 0.863),
			V(0, 3.289, -4.081),
			"head",
			V(0, 1.139, -4.606)
		),
		mesh(
			"chrome_fox_cheeks",
			V(5, 2.419, 1.331),
			V(0, 0.749, -3.972),
			"head",
			V(0, 1.139, -4.606)
		),
	},
}

ElectroBodies.storm_raven = {
	size = V(19.491, 11.702, 11.312),
	body = {
		mesh("storm_raven_body", V(3.024, 4.152, 4.772), V(0, -1.029, 0.394)),
		mesh(
			"storm_raven_head",
			V(3.409, 4.574, 6.203),
			V(0, 1.493, -2.554),
			"head",
			V(0, 0.141, -0.468)
		),
		mesh(
			"storm_raven_jaws",
			V(1, 0.377, 1.697),
			V(0, 1.895, -3.643),
			"head",
			V(0, 2.551, -1.175)
		),
		mesh(
			"storm_raven_left_wing",
			V(7.893, 3.815, 2.527),
			V(-4.649, 0.994, 1.007),
			"wingL",
			V(-1.19, -0.249, 0.3)
		),
		mesh(
			"storm_raven_right_wing",
			V(7.893, 3.815, 2.527),
			V(4.649, 0.994, 1.007),
			"wingR",
			V(1.19, -0.249, 0.3)
		),
		mesh(
			"storm_raven_left_leg",
			V(1.976, 4.413, 2.375),
			V(-0.8, -3.645, 0.457),
			"strideA",
			V(-0.8, -1.929, 0.85)
		),
		mesh(
			"storm_raven_right_leg",
			V(1.976, 4.413, 2.375),
			V(0.8, -3.645, 0.457),
			"strideB",
			V(0.8, -1.929, 0.85)
		),
		mesh(
			"storm_raven_tail",
			V(3.114, 2.617, 4.211),
			V(0, -2.67, 3.55),
			"tail",
			V(0, -1.924, 1.993)
		),
		mesh(
			"storm_raven_crest",
			V(0.6, 2.697, 4.175),
			V(0, 4.503, -1.087),
			"head",
			V(0, 2.551, -2.3)
		),
	},
}

ElectroBodies.thunder_ram = {
	size = V(5.919, 11.432, 14.269),
	body = {
		mesh("thunder_ram_body", V(5.007, 4.323, 8.307), V(0, 0.323, 1.227)),
		mesh(
			"thunder_ram_head",
			V(4.091, 3.979, 6.856),
			V(0, 1.269, -3.706),
			"head",
			V(0, 0.749, -1.249)
		),
		mesh(
			"thunder_ram_jaws",
			V(1.938, 1.066, 2.676),
			V(0, 0.367, -5.353),
			"head",
			V(0, 1.784, -2.739)
		),
		mesh(
			"thunder_ram_front_left_leg",
			V(2.323, 6.251, 3.207),
			V(-1.564, -2.59, -1.084),
			"strideA",
			V(-1.564, -0.301, -1.039)
		),
		mesh(
			"thunder_ram_front_right_leg",
			V(2.323, 6.251, 3.207),
			V(1.564, -2.59, -1.084),
			"strideB",
			V(1.564, -0.301, -1.039)
		),
		mesh(
			"thunder_ram_hind_left_leg",
			V(2.323, 6.465, 3.329),
			V(-1.564, -2.484, 3.811),
			"strideB",
			V(-1.564, -0.301, 3.791)
		),
		mesh(
			"thunder_ram_hind_right_leg",
			V(2.323, 6.465, 3.329),
			V(1.564, -2.484, 3.811),
			"strideA",
			V(1.564, -0.301, 3.791)
		),
		mesh(
			"thunder_ram_tail",
			V(2.004, 5.32, 2.494),
			V(0.059, 3.056, 5.887),
			"tail",
			V(0, 0.684, 4.881)
		),
		mesh(
			"thunder_ram_wool",
			V(2.8, 1.2, 1.4),
			V(0, 3.184, -4.119),
			"head",
			V(0, 1.784, -4.119)
		),
		mesh(
			"thunder_ram_horns",
			V(5.919, 4.934, 3.216),
			V(0, 3.117, -3.159),
			"head",
			V(0, 1.784, -4.119)
		),
	},
}

ElectroBodies.neon_viper = {
	size = V(6.6, 10.821, 23.013),
	body = {
		mesh("neon_viper_body", V(2.3, 2.813, 16.764), V(0, -4.004, 3.125)),
		mesh(
			"neon_viper_neck",
			V(2.254, 7.697, 4.112),
			V(0, -1.282, -5.639),
			"head",
			V(0, -4.527, -4.607)
		),
		mesh(
			"neon_viper_head",
			V(3.954, 3.493, 5.378),
			V(0, 2.089, -8.818),
			"head",
			V(0, 1.109, -6.56)
		),
		mesh(
			"neon_viper_jaws",
			V(2.149, 1.516, 2.799),
			V(0, 1.368, -8.807),
			"head",
			V(0, 2.41, -6.129)
		),
		mesh(
			"neon_viper_crown",
			V(6.6, 3.979, 1.736),
			V(0, 3.421, -6.875),
			"head",
			V(0, 2.41, -7.507)
		),
	},
}

ElectroBodies.thunder_panther = {
	size = V(5.4, 14.048, 15.75),
	body = {
		mesh("thunder_panther_body", V(3.635, 3.937, 8.609), V(0, -0.997, 0.192)),
		mesh(
			"thunder_panther_head",
			V(4.091, 4.406, 6.534),
			V(0, 0.047, -4.608),
			"head",
			V(0, -0.917, -2.481)
		),
		mesh(
			"thunder_panther_jaws",
			V(1.881, 1.25, 2.383),
			V(0, -0.515, -6.021),
			"head",
			V(0, 0.776, -3.559)
		),
		mesh(
			"thunder_panther_front_left_leg",
			V(2.328, 6.017, 4.324),
			V(-1.288, -3.996, -2.83),
			"strideA",
			V(-1.288, -1.799, -2.247)
		),
		mesh(
			"thunder_panther_front_right_leg",
			V(2.328, 6.017, 4.324),
			V(1.288, -3.996, -2.83),
			"strideB",
			V(1.288, -1.799, -2.247)
		),
		mesh(
			"thunder_panther_hind_left_leg",
			V(2.328, 6.243, 3.917),
			V(-1.288, -3.883, 2.892),
			"strideB",
			V(-1.288, -1.799, 3.135)
		),
		mesh(
			"thunder_panther_hind_right_leg",
			V(2.328, 6.243, 3.917),
			V(1.288, -3.883, 2.892),
			"strideA",
			V(1.288, -1.799, 3.135)
		),
		mesh(
			"thunder_panther_tail",
			V(1.92, 8.559, 3.946),
			V(0.056, 2.745, 5.902),
			"tail",
			V(0, -1.124, 4.161)
		),
		mesh(
			"thunder_panther_ears",
			V(3.16, 1.651, 0.654),
			V(0, 2.549, -4.802),
			"head",
			V(0, 0.776, -4.939)
		),
		mesh(
			"thunder_panther_whiskers",
			V(5.4, 1, 0.3),
			V(0, 0.176, -6.767),
			"head",
			V(0, 0.776, -4.939)
		),
	},
}

ElectroBodies.tesla_spider = {
	size = V(12.776, 11.85, 11.5),
	body = {
		mesh("tesla_spider_body", V(6.142, 8.958, 7.023), V(0, 1.446, 1.624)),
		mesh(
			"tesla_spider_head",
			V(3.381, 5.5, 2.497),
			V(0, -1.675, -2.723),
			"head",
			V(0, -1.925, -1.65)
		),
		mesh(
			"tesla_spider_front_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, -1.645, -3.359),
			"skitterA",
			V(-1.3, -2.025, -1.35)
		),
		mesh(
			"tesla_spider_front_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, -1.645, -3.359),
			"skitterB",
			V(1.3, -2.025, -1.35)
		),
		mesh(
			"tesla_spider_second_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, -1.645, -0.992),
			"skitterB",
			V(-1.3, -2.025, -0.45)
		),
		mesh(
			"tesla_spider_second_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, -1.645, -0.992),
			"skitterA",
			V(1.3, -2.025, -0.45)
		),
		mesh(
			"tesla_spider_third_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, -1.645, 0.992),
			"skitterA",
			V(-1.3, -2.025, 0.45)
		),
		mesh(
			"tesla_spider_third_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, -1.645, 0.992),
			"skitterB",
			V(1.3, -2.025, 0.45)
		),
		mesh(
			"tesla_spider_rear_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, -1.645, 3.359),
			"skitterB",
			V(-1.3, -2.025, 1.35)
		),
		mesh(
			"tesla_spider_rear_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, -1.645, 3.359),
			"skitterA",
			V(1.3, -2.025, 1.35)
		),
	},
}

ElectroBodies.cyber_rhino = {
	size = V(7.654, 12.608, 15.844),
	body = {
		mesh("cyber_rhino_body", V(4.5, 5.64, 9.232), V(0, -0.018, 1.515)),
		mesh(
			"cyber_rhino_head",
			V(4.5, 4.015, 7.687),
			V(0, -0.285, -3.839),
			"head",
			V(0, 0.059, -1.216)
		),
		mesh(
			"cyber_rhino_jaws",
			V(2.257, 1.185, 3.187),
			V(0, -1.95, -5.599),
			"head",
			V(0, -0.296, -2.6)
		),
		mesh(
			"cyber_rhino_front_left_leg",
			V(3.974, 6.081, 4.462),
			V(-1.84, -3.264, -1.188),
			"strideA",
			V(-1.84, -1.071, -0.97)
		),
		mesh(
			"cyber_rhino_front_right_leg",
			V(3.974, 6.081, 4.462),
			V(1.84, -3.264, -1.188),
			"strideB",
			V(1.84, -1.071, -0.97)
		),
		mesh(
			"cyber_rhino_hind_left_leg",
			V(3.974, 6.432, 4.443),
			V(-1.84, -3.088, 4.897),
			"strideB",
			V(-1.84, -1.071, 4.688)
		),
		mesh(
			"cyber_rhino_hind_right_leg",
			V(3.974, 6.432, 4.443),
			V(1.84, -3.088, 4.897),
			"strideA",
			V(1.84, -1.071, 4.688)
		),
		mesh(
			"cyber_rhino_tail",
			V(1.14, 3.493, 2.254),
			V(0, -1.415, 6.795),
			"tail",
			V(0, 0.104, 5.882)
		),
		mesh(
			"cyber_rhino_horn",
			V(1.1, 6.797, 2.56),
			V(0, 2.905, -6.642),
			"head",
			V(0, -0.296, -4.118)
		),
		mesh(
			"cyber_rhino_ears",
			V(3.462, 1.563, 0.717),
			V(0, 1.509, -3.967),
			"head",
			V(0, -0.296, -4.118)
		),
	},
}

ElectroBodies.tesla_colossus = {
	size = V(10.895, 13.638, 4.786),
	body = {
		mesh("tesla_colossus_body", V(8.149, 9.87, 3.989), V(0, 1.884, 0.399)),
		mesh(
			"tesla_colossus_head",
			V(3.682, 3.076, 3.158),
			V(0, 2.768, -0.453),
			"head",
			V(0, 1.899, 0.578)
		),
		mesh(
			"tesla_colossus_left_arm",
			V(3.05, 9.04, 4.664),
			V(-3.922, -0.769, -0.061),
			"strideB",
			V(-3.45, 1.584, 0.578)
		),
		mesh(
			"tesla_colossus_right_arm",
			V(3.05, 9.04, 4.664),
			V(3.922, -0.769, -0.061),
			"strideA",
			V(3.45, 1.584, 0.578)
		),
		mesh(
			"tesla_colossus_left_leg",
			V(3.194, 4.584, 3.637),
			V(-1.512, -4.527, 0.278),
			"strideA",
			V(-1.4, -2.601, 0.578)
		),
		mesh(
			"tesla_colossus_right_leg",
			V(3.194, 4.584, 3.637),
			V(1.512, -4.527, 0.278),
			"strideB",
			V(1.4, -2.601, 0.578)
		),
		mesh(
			"tesla_colossus_antenna",
			V(4.2, 3.6, 1.05),
			V(0, 4.379, -0.147),
			"head",
			V(0, 2.979, -0.222)
		),
	},
}

ElectroBodies.robo_rex = {
	size = V(5.59, 14.4, 19.356),
	body = {
		mesh("robo_rex_body", V(3.24, 4.815, 6.754), V(0, -0.373, -0.067)),
		mesh(
			"robo_rex_head",
			V(4.5, 5.334, 8.41),
			V(0, 1.355, -5.473),
			"head",
			V(0, -0.148, -2.455)
		),
		mesh(
			"robo_rex_jaws",
			V(2.571, 1.388, 3.844),
			V(0, 0.875, -7.169),
			"head",
			V(0, 2.4, -3.837)
		),
		mesh(
			"robo_rex_left_arm",
			V(1.07, 2.226, 2.699),
			V(-1.549, -1.727, -3.145),
			"clawL",
			V(-1.425, -1.1, -2.215)
		),
		mesh(
			"robo_rex_right_arm",
			V(1.07, 2.226, 2.699),
			V(1.549, -1.727, -3.145),
			"clawR",
			V(1.425, -1.1, -2.215)
		),
		mesh(
			"robo_rex_left_leg",
			V(2.683, 7.189, 4.735),
			V(-1.454, -3.582, -0.386),
			"strideA",
			V(-1.425, -1.124, 0.245)
		),
		mesh(
			"robo_rex_right_leg",
			V(2.683, 7.189, 4.735),
			V(1.454, -3.582, -0.386),
			"strideB",
			V(1.425, -1.124, 0.245)
		),
		mesh("robo_rex_tail", V(2.3, 9.362, 8.031), V(0, 2.519, 5.663), "tail", V(0, -1, 2.145)),
		mesh(
			"robo_rex_plates",
			V(4.3, 4.293, 1.405),
			V(0, 3.654, -5.046),
			"head",
			V(0, 2.4, -5.355)
		),
	},
}

ElectroBodies.storm_mammoth = {
	size = V(8.019, 13.608, 18.389),
	body = {
		mesh("storm_mammoth_body", V(4.971, 6.814, 8.932), V(0, -0.089, 2.928)),
		mesh(
			"storm_mammoth_head",
			V(5.045, 7.952, 6.161),
			V(0, 2.828, -1.342),
			"head",
			V(0, 0.649, 0.378)
		),
		mesh(
			"storm_mammoth_front_left_leg",
			V(4.155, 7.168, 4.7),
			V(-1.932, -3.22, 0.406),
			"strideA",
			V(-1.932, -0.621, 0.612)
		),
		mesh(
			"storm_mammoth_front_right_leg",
			V(4.155, 7.168, 4.7),
			V(1.932, -3.22, 0.406),
			"strideB",
			V(1.932, -0.621, 0.612)
		),
		mesh(
			"storm_mammoth_hind_left_leg",
			V(4.155, 7.523, 4.795),
			V(-1.932, -3.042, 6.198),
			"strideB",
			V(-1.932, -0.621, 5.994)
		),
		mesh(
			"storm_mammoth_hind_right_leg",
			V(4.155, 7.523, 4.795),
			V(1.932, -3.042, 6.198),
			"strideA",
			V(1.932, -0.621, 5.994)
		),
		mesh(
			"storm_mammoth_tail",
			V(0.917, 1.975, 2.095),
			V(0, -0.559, 8.147),
			"tail",
			V(0, 0.204, 7.32)
		),
		mesh(
			"storm_mammoth_trunk",
			V(1.56, 5.226, 5.463),
			V(0, -1.018, -5.632),
			"head",
			V(0, 1.804, -1.98)
		),
		mesh(
			"storm_mammoth_tusks",
			V(5.995, 3.141, 6.162),
			V(0, -0.847, -6.114),
			"head",
			V(0, 1.804, -1.98)
		),
		mesh(
			"storm_mammoth_ears",
			V(7.841, 3.552, 1.493),
			V(0, 1.986, -0.739),
			"head",
			V(0, 1.804, -1.98)
		),
	},
}

ElectroBodies.volt_griffin = {
	size = V(19.761, 12.3, 15.95),
	body = {
		mesh("volt_griffin_body", V(3.32, 3.408, 7.976), V(0, -0.653, 0.419)),
		mesh(
			"volt_griffin_head",
			V(4.119, 5.43, 7.325),
			V(-0.082, 1.56, -4.313),
			"head",
			V(0, 0.025, -1.969)
		),
		mesh(
			"volt_griffin_jaws",
			V(1.16, 0.435, 1.752),
			V(0, 2.089, -5.988),
			"head",
			V(0, 2.85, -3.234)
		),
		mesh(
			"volt_griffin_front_left_leg",
			V(2.129, 6.011, 3.99),
			V(-1.38, -3.127, -2.283),
			"strideA",
			V(-1.38, -0.925, -1.759)
		),
		mesh(
			"volt_griffin_front_right_leg",
			V(2.129, 6.011, 3.99),
			V(1.38, -3.127, -2.283),
			"strideB",
			V(1.38, -0.925, -1.759)
		),
		mesh(
			"volt_griffin_hind_left_leg",
			V(2.129, 6.206, 3.557),
			V(-1.38, -3.03, 2.874),
			"strideB",
			V(-1.38, -0.925, 3.071)
		),
		mesh(
			"volt_griffin_hind_right_leg",
			V(2.129, 6.206, 3.557),
			V(1.38, -3.03, 2.874),
			"strideA",
			V(1.38, -0.925, 3.071)
		),
		mesh(
			"volt_griffin_tail",
			V(1.92, 6.136, 4.079),
			V(0.056, 2.43, 5.936),
			"tail",
			V(0, -0.25, 4.061)
		),
		mesh(
			"volt_griffin_crest",
			V(2.6, 2.348, 1.517),
			V(0, 4.976, -3.797),
			"head",
			V(0, 2.85, -4.539)
		),
		mesh(
			"volt_griffin_left_wing",
			V(8.113, 4.437, 2.574),
			V(-4.644, 2.373, 0.193),
			"wingL",
			V(-1.1, 0.85, -0.539)
		),
		mesh(
			"volt_griffin_right_wing",
			V(8.113, 4.437, 2.574),
			V(4.644, 2.373, 0.193),
			"wingR",
			V(1.1, 0.85, -0.539)
		),
	},
}

ElectroBodies.storm_dragon = {
	size = V(19.137, 15.4, 21.017),
	body = {
		mesh("storm_dragon_body", V(3.564, 5.454, 9.064), V(0, -1.394, -0.713)),
		mesh(
			"storm_dragon_head",
			V(5.44, 6.032, 8.309),
			V(0, 0.257, -6.354),
			"head",
			V(0, -1.58, -3.518)
		),
		mesh(
			"storm_dragon_jaws",
			V(2.31, 1.261, 3.564),
			V(0, 0.244, -8.153),
			"head",
			V(0, 1.7, -5.004)
		),
		mesh(
			"storm_dragon_front_left_leg",
			V(2.782, 5.924, 5.083),
			V(-1.518, -4.714, -4.004),
			"strideA",
			V(-1.518, -2.57, -3.284)
		),
		mesh(
			"storm_dragon_front_right_leg",
			V(2.782, 5.924, 5.083),
			V(1.518, -4.714, -4.004),
			"strideB",
			V(1.518, -2.57, -3.284)
		),
		mesh(
			"storm_dragon_hind_left_leg",
			V(2.782, 6.223, 4.747),
			V(-1.518, -4.564, 1.745),
			"strideB",
			V(-1.518, -2.57, 2.098)
		),
		mesh(
			"storm_dragon_hind_right_leg",
			V(2.782, 6.223, 4.747),
			V(1.518, -4.564, 1.745),
			"strideA",
			V(1.518, -2.57, 2.098)
		),
		mesh(
			"storm_dragon_tail",
			V(2.184, 4.274, 8.167),
			V(0, -2.023, 6.425),
			"tail",
			V(0, -2.3, 3.024)
		),
		mesh(
			"storm_dragon_left_wing",
			V(8.719, 5.531, 2.762),
			V(-4.979, 1.257, -1.44),
			"wingL",
			V(-1.155, -0.78, -2.231)
		),
		mesh(
			"storm_dragon_right_wing",
			V(8.719, 5.531, 2.762),
			V(4.979, 1.257, -1.44),
			"wingR",
			V(1.155, -0.78, -2.231)
		),
		mesh(
			"storm_dragon_horns",
			V(6.8, 5.891, 2.78),
			V(0, 4.755, -5.266),
			"head",
			V(0, 1.7, -6.476)
		),
	},
}

ElectroBodies.storm_kraken = {
	size = V(16.976, 13.529, 16.93),
	body = {
		mesh(
			"storm_kraken_body",
			V(10.8, 10.9, 6.496),
			V(0, 1.315, -0.319),
			"head",
			V(0, -1.736, 0.029)
		),
		mesh(
			"storm_kraken_front_left_arm",
			V(4.082, 4.729, 7.894),
			V(-1.666, -4.4, -4.518),
			"skitterA",
			V(-0.599, -3.336, -1.455)
		),
		mesh(
			"storm_kraken_front_right_arm",
			V(4.082, 4.729, 7.894),
			V(1.666, -4.4, -4.518),
			"skitterB",
			V(0.599, -3.336, -1.455)
		),
		mesh(
			"storm_kraken_second_left_arm",
			V(7.713, 4.584, 4.423),
			V(-4.574, -4.327, -1.614),
			"skitterB",
			V(-1.473, -3.336, -0.596)
		),
		mesh(
			"storm_kraken_second_right_arm",
			V(7.713, 4.584, 4.423),
			V(4.574, -4.327, -1.614),
			"skitterA",
			V(1.473, -3.336, -0.596)
		),
		mesh(
			"storm_kraken_third_left_arm",
			V(7.756, 4.729, 4.318),
			V(-4.61, -4.4, 1.593),
			"skitterA",
			V(-1.483, -3.336, 0.628)
		),
		mesh(
			"storm_kraken_third_right_arm",
			V(7.756, 4.729, 4.318),
			V(4.61, -4.4, 1.593),
			"skitterB",
			V(1.483, -3.336, 0.628)
		),
		mesh(
			"storm_kraken_rear_left_arm",
			V(4.192, 4.556, 7.855),
			V(-1.75, -4.314, 4.537),
			"skitterB",
			V(-0.625, -3.336, 1.502)
		),
		mesh(
			"storm_kraken_rear_right_arm",
			V(4.192, 4.556, 7.855),
			V(1.75, -4.314, 4.537),
			"skitterA",
			V(0.625, -3.336, 1.502)
		),
	},
}

ElectroBodies.mecha_gorilla = {
	size = V(12.151, 11.595, 7.733),
	body = {
		mesh("mecha_gorilla_body", V(5.684, 8.26, 5.306), V(0, 1.668, 0.625)),
		mesh(
			"mecha_gorilla_head",
			V(4.091, 3.53, 4.076),
			V(0, 2.528, -1.829),
			"head",
			V(0, 2.293, -0.132)
		),
		mesh(
			"mecha_gorilla_jaws",
			V(2.28, 1.397, 1.951),
			V(0, 1.61, -2.491),
			"head",
			V(0, 2.818, -0.252)
		),
		mesh(
			"mecha_gorilla_left_arm",
			V(3.823, 10.543, 5.584),
			V(-4.164, -0.526, 1.075),
			"strideA",
			V(-3.56, 2.013, 1.746)
		),
		mesh(
			"mecha_gorilla_right_arm",
			V(3.823, 10.543, 5.584),
			V(4.164, -0.526, 1.075),
			"strideB",
			V(3.56, 2.013, 1.746)
		),
		mesh(
			"mecha_gorilla_left_leg",
			V(3.048, 4.27, 3.472),
			V(-1.62, -3.489, 1.465),
			"strideB",
			V(-1.5, -1.707, 1.746)
		),
		mesh(
			"mecha_gorilla_right_leg",
			V(3.048, 4.27, 3.472),
			V(1.62, -3.489, 1.465),
			"strideA",
			V(1.5, -1.707, 1.746)
		),
		mesh(
			"mecha_gorilla_crest",
			V(4, 3.354, 3.222),
			V(0, 4.041, -1.143),
			"head",
			V(0, 2.818, -1.632)
		),
	},
}

ElectroBodies.volt_wyvern = {
	size = V(20.215, 13.763, 19.269),
	body = {
		mesh("volt_wyvern_body", V(3.24, 5.002, 6.675), V(0, 0.291, -0.457)),
		mesh(
			"volt_wyvern_head",
			V(4.091, 5.685, 8.03),
			V(0, 1.951, -5.62),
			"head",
			V(0, 0.244, -2.819)
		),
		mesh(
			"volt_wyvern_jaws",
			V(2.109, 1.222, 3.416),
			V(0, 1.973, -7.389),
			"head",
			V(0, 3.319, -4.399)
		),
		mesh(
			"volt_wyvern_left_leg",
			V(2.623, 7.277, 4.636),
			V(-1.454, -3.22, -0.892),
			"strideA",
			V(-1.425, -0.707, -0.279)
		),
		mesh(
			"volt_wyvern_right_leg",
			V(2.623, 7.277, 4.636),
			V(1.454, -3.22, -0.892),
			"strideB",
			V(1.425, -0.707, -0.279)
		),
		mesh(
			"volt_wyvern_horns",
			V(3.932, 2.777, 4.693),
			V(0, 5.493, -3.251),
			"head",
			V(0, 3.319, -5.779)
		),
		mesh(
			"volt_wyvern_tail",
			V(2.2, 7.148, 8.72),
			V(0, 1.793, 5.274),
			"tail",
			V(0, -0.581, 1.421)
		),
		mesh(
			"volt_wyvern_left_wing",
			V(9.353, 6.266, 2.945),
			V(-5.191, 2.854, -0.526),
			"wingL",
			V(-1.1, 0.519, -1.379)
		),
		mesh(
			"volt_wyvern_right_wing",
			V(9.353, 6.266, 2.945),
			V(5.191, 2.854, -0.526),
			"wingR",
			V(1.1, 0.519, -1.379)
		),
	},
}

ElectroBodies.thunder_reaper = {
	size = V(9.499, 13.475, 9.935),
	body = {
		mesh("thunder_reaper_body", V(4.382, 9.4, 4.168), V(0, -2.038, 2.643)),
		mesh(
			"thunder_reaper_head",
			V(3.409, 3.103, 2.826),
			V(0, 3.615, 1.83),
			"head",
			V(0, 2.563, 2.443)
		),
		mesh(
			"thunder_reaper_left_arm",
			V(2.121, 5.715, 4.617),
			V(-2.931, 0.882, 1.286),
			"strideB",
			V(-2.574, 2.29, 2.443)
		),
		mesh(
			"thunder_reaper_right_arm",
			V(2.723, 6.677, 4.071),
			V(3.248, 0.401, 1.559),
			"strideA",
			V(2.574, 2.29, 2.443)
		),
		mesh(
			"thunder_reaper_cowl",
			V(4.4, 4.925, 4.75),
			V(0, 4.275, 2.593),
			"head",
			V(0, 3.938, 2.093)
		),
	},
}

ElectroBodies.omega_guard = {
	size = V(11.483, 13.796, 8.261),
	body = {
		mesh("omega_guard_body", V(9.2, 7.85, 5.027), V(0, 1.393, 1.617)),
		mesh(
			"omega_guard_head",
			V(2.678, 2.983, 2.574),
			V(0, 3.158, 0.539),
			"head",
			V(0, 2.218, 1.13)
		),
		mesh(
			"omega_guard_left_arm",
			V(3.208, 7.048, 5.848),
			V(-3.705, 0.687, -0.004),
			"strideB",
			V(-3.195, 1.917, 1.13)
		),
		mesh(
			"omega_guard_right_arm",
			V(3.208, 7.467, 5.81),
			V(3.705, 0.477, 0.014),
			"strideA",
			V(3.195, 1.917, 1.13)
		),
		mesh(
			"omega_guard_left_leg",
			V(2.903, 5.191, 3.306),
			V(-1.35, -4.302, 0.868),
			"strideA",
			V(-1.25, -2.082, 1.13)
		),
		mesh(
			"omega_guard_right_leg",
			V(2.903, 5.191, 3.306),
			V(1.35, -4.302, 0.868),
			"strideB",
			V(1.25, -2.082, 1.13)
		),
		mesh(
			"omega_guard_helm",
			V(4.94, 4.55, 4.032),
			V(0, 4.623, 1.085),
			"head",
			V(0, 3.518, 0.63)
		),
	},
}

ElectroBodies.galaxy_serpent = {
	size = V(17.958, 11.767, 24.921),
	body = {
		mesh("galaxy_serpent_body", V(3.463, 6.83, 19.48), V(0, 1.68, 2.72)),
		mesh(
			"galaxy_serpent_head",
			V(5.045, 4.301, 6.687),
			V(0, 1.685, -9.117),
			"head",
			V(0, 1.117, -6.676)
		),
		mesh(
			"galaxy_serpent_jaws",
			V(2.742, 1.648, 3.859),
			V(0, 0.43, -9.881),
			"head",
			V(0, 2.017, -6.374)
		),
		mesh(
			"galaxy_serpent_crest",
			V(7.8, 5.504, 5.098),
			V(0, 3.131, -5.334),
			"head",
			V(0, 2.017, -8.076)
		),
		mesh(
			"galaxy_serpent_left_fin",
			V(5.457, 3.3, 6.276),
			V(-3.471, 1.467, -1.614),
			"wingL",
			V(-1.5, 1.417, -3.376)
		),
		mesh(
			"galaxy_serpent_right_fin",
			V(5.457, 3.3, 6.276),
			V(3.471, 1.467, -1.614),
			"wingR",
			V(1.5, 1.417, -3.376)
		),
		mesh(
			"galaxy_serpent_planets",
			V(17.939, 2.7, 15.961),
			V(-0.009, 3.517, -1.637),
			"orbit",
			V(0, 3.117, -3.776)
		),
	},
}

ElectroBodies.storm_god = {
	size = V(13.787, 14.342, 12.6),
	body = {
		mesh("storm_god_body", V(10, 11.1, 3.576), V(0, 0.096, -0.222)),
		mesh("storm_god_head", V(3.682, 3.38, 3.052), V(0, 3.636, -0.634), "head", V(0, 2.446, 0)),
		mesh(
			"storm_god_left_arm",
			V(3.583, 7.399, 6.346),
			V(-4.019, 0.981, -1.185),
			"strideB",
			V(-3.45, 2.124, 0)
		),
		mesh(
			"storm_god_right_arm",
			V(3.823, 7.939, 6.313),
			V(4.139, 0.711, -1.169),
			"strideA",
			V(3.45, 2.124, 0)
		),
		mesh(
			"storm_god_left_leg",
			V(3.048, 5.407, 3.472),
			V(-1.404, -4.468, -0.281),
			"strideA",
			V(-1.3, -2.154, 0)
		),
		mesh(
			"storm_god_right_leg",
			V(3.048, 5.407, 3.472),
			V(1.404, -4.468, -0.281),
			"strideB",
			V(1.3, -2.154, 0)
		),
		mesh(
			"storm_god_beard",
			V(2.374, 4.02, 1.006),
			V(0, 1.722, -1.555),
			"head",
			V(0, 3.998, -0.35)
		),
		mesh(
			"storm_god_crown",
			V(3.29, 2.214, 3.174),
			V(0, 6.064, -0.466),
			"head",
			V(0, 3.998, -0.35)
		),
		mesh("storm_god_cape", V(6.852, 9.104, 1.9), V(0, -2.102, 2.4), "tail", V(0, 2.346, 1.6)),
		mesh("storm_god_storm", V(12.6, 3.6, 12.6), V(0, -3.354, 0), "orbit", V(0, -3.754, 0)),
	},
}

return ElectroBodies
