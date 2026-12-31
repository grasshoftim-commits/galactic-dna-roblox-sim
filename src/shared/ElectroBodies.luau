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
	size = V(7.4, 10.2, 12.8),
	body = {
		mesh("spark_mouse_body", V(3.8, 3.91, 6.6), V(0, -1.785, -0.7)),
		mesh(
			"spark_mouse_head",
			V(3.823, 3.249, 4.225),
			V(0, -0.073, -4.31),
			"head",
			V(0, -1.015, -2.7)
		),
		mesh(
			"spark_mouse_ears",
			V(7.489, 4.301, 0.607),
			V(0, 2.999, -2.92),
			"head",
			V(0, -1.015, -2.7)
		),
		mesh(
			"spark_mouse_front_left_leg",
			V(1.425, 2.942, 1.832),
			V(-1, -3.619, -2.73),
			"strideA",
			V(-1.12, -2.615, -2.5)
		),
		mesh(
			"spark_mouse_front_right_leg",
			V(1.434, 2.959, 1.843),
			V(1.2, -3.607, -2.74),
			"strideB",
			V(1.12, -2.615, -2.5)
		),
		mesh(
			"spark_mouse_hind_left_leg",
			V(1.854, 3.677, 2.678),
			V(-1.4, -3.255, 0.25),
			"strideB",
			V(-1.4, -2.215, 0.5)
		),
		mesh(
			"spark_mouse_hind_right_leg",
			V(1.865, 3.699, 2.694),
			V(1.4, -3.243, 0.24),
			"strideA",
			V(1.4, -2.215, 0.5)
		),
		mesh(
			"spark_mouse_tail",
			V(0.625, 7.263, 4.793),
			V(0, 1.189, 4.03),
			"tail",
			V(0, -2.015, 2.3)
		),
	},
}

ElectroBodies.volt_beetle = {
	size = V(10.2, 7.99, 12.2),
	body = {
		mesh("volt_beetle_body", V(5, 5.61, 7), V(0, -0.51, 1.6)),
		mesh(
			"volt_beetle_head",
			V(3.018, 2.907, 2.213),
			V(0, -1.008, -2.21),
			"head",
			V(0, -1.11, -1.4)
		),
		mesh(
			"volt_beetle_horns",
			V(7.489, 4.989, 4.655),
			V(0, 1.554, -3.82),
			"head",
			V(0, -1.11, -1.4)
		),
		mesh(
			"volt_beetle_front_left_leg",
			V(3.461, 4.673, 3.054),
			V(-2.8, -1.664, -0.83),
			"skitterA",
			V(-1.8, -1.51, 0.2)
		),
		mesh(
			"volt_beetle_front_right_leg",
			V(3.482, 4.7, 3.072),
			V(3, -1.652, -0.84),
			"skitterB",
			V(1.8, -1.51, 0.2)
		),
		mesh(
			"volt_beetle_second_left_leg",
			V(3.914, 4.728, 1.03),
			V(-3, -1.64, 1.95),
			"skitterB",
			V(-1.8, -1.51, 2)
		),
		mesh(
			"volt_beetle_second_right_leg",
			V(3.937, 4.755, 1.036),
			V(3.2, -1.628, 1.94),
			"skitterA",
			V(1.8, -1.51, 2)
		),
		mesh(
			"volt_beetle_third_left_leg",
			V(3.543, 4.783, 3.126),
			V(-3, -1.616, 4.53),
			"skitterA",
			V(-1.8, -1.51, 3.6)
		),
		mesh(
			"volt_beetle_third_right_leg",
			V(3.563, 4.81, 3.144),
			V(3, -1.604, 4.52),
			"skitterB",
			V(1.8, -1.51, 3.6)
		),
	},
}

ElectroBodies.shock_eel = {
	size = V(11, 8.16, 18.6),
	body = {
		mesh("shock_eel_body", V(4.2, 5.95, 13), V(0.2, -1.105, 0)),
		mesh(
			"shock_eel_head",
			V(3.018, 3.249, 4.628),
			V(0, -0.923, -7.01),
			"head",
			V(0, -1.213, -4.64)
		),
		mesh(
			"shock_eel_feelers",
			V(7.894, 6.021, 2.631),
			V(0, 1.129, -6.02),
			"head",
			V(0, -1.213, -4.64)
		),
		mesh(
			"shock_eel_left_fin",
			V(4.276, 0.519, 3.868),
			V(-3.4, -2.599, -1.43),
			"wingL",
			V(-1.204, -2.245, -2.576)
		),
		mesh(
			"shock_eel_right_fin",
			V(4.301, 0.522, 3.891),
			V(3.4, -2.587, -1.44),
			"wingR",
			V(1.204, -2.245, -2.576)
		),
		mesh(
			"shock_eel_tail",
			V(0.618, 7.529, 3.914),
			V(-0.4, -0.195, 7.35),
			"tail",
			V(-0.516, -0.869, 5.68)
		),
	},
}

ElectroBodies.spark_gecko = {
	size = V(7.8, 7.48, 16.8),
	body = {
		mesh("spark_gecko_body", V(3.4, 5.27, 7.4), V(0, -0.085, -1.1)),
		mesh(
			"spark_gecko_head",
			V(3.823, 3.249, 4.628),
			V(0, -0.073, -6.11),
			"head",
			V(0, -0.455, -4.1)
		),
		mesh(
			"spark_gecko_frill",
			V(7.894, 4.301, 1.822),
			V(0, 1.299, -3.92),
			"head",
			V(0, -0.455, -4.1)
		),
		mesh(
			"spark_gecko_front_left_leg",
			V(1.018, 2.942, 1.832),
			V(-1.8, -2.259, -3.13),
			"strideA",
			V(-1.8, -1.455, -2.9)
		),
		mesh(
			"spark_gecko_front_right_leg",
			V(1.024, 2.959, 1.843),
			V(1.8, -2.247, -3.14),
			"strideB",
			V(1.8, -1.455, -2.9)
		),
		mesh(
			"spark_gecko_hind_left_leg",
			V(1.442, 2.977, 2.266),
			V(-1.8, -2.235, 0.25),
			"strideB",
			V(-1.8, -1.455, 0.5)
		),
		mesh(
			"spark_gecko_hind_right_leg",
			V(1.45, 2.994, 2.279),
			V(1.8, -2.223, 0.24),
			"strideA",
			V(1.8, -1.455, 0.5)
		),
		mesh(
			"spark_gecko_tail",
			V(3.96, 6.554, 8.128),
			V(0, 0.679, 4.43),
			"tail",
			V(0, -1.255, 1.7)
		),
	},
}

ElectroBodies.plasma_jelly = {
	size = V(7.4, 12.24, 7),
	body = {
		mesh("plasma_jelly_body_head", V(7.4, 7.31, 7), V(0, 2.465, 0), "head", V(0, 0.465, 0)),
		mesh(
			"plasma_jelly_front_left_arm",
			V(2.213, 6.67, 1.811),
			V(-2, -2.793, -1.41),
			"skitterA",
			V(-1.71, -0.485, -1.33)
		),
		mesh(
			"plasma_jelly_front_right_arm",
			V(2.226, 6.71, 1.822),
			V(2.2, -2.781, -1.42),
			"skitterB",
			V(1.71, -0.485, -1.33)
		),
		mesh(
			"plasma_jelly_second_left_arm",
			V(2.24, 6.749, 1.832),
			V(-2, -2.769, -0.03),
			"skitterB",
			V(-1.71, -0.485, 0.095)
		),
		mesh(
			"plasma_jelly_second_right_arm",
			V(2.253, 6.789, 1.843),
			V(2.2, -2.757, -0.04),
			"skitterA",
			V(1.71, -0.485, 0.095)
		),
		mesh(
			"plasma_jelly_third_left_arm",
			V(2.266, 6.829, 1.854),
			V(-2, -2.745, 1.35),
			"skitterA",
			V(-1.71, -0.485, 1.52)
		),
		mesh(
			"plasma_jelly_third_right_arm",
			V(2.279, 6.869, 1.865),
			V(2.2, -2.733, 1.34),
			"skitterB",
			V(1.71, -0.485, 1.52)
		),
		mesh(
			"plasma_jelly_frills",
			V(3.126, 7.263, 3.543),
			V(0.2, -2.551, 0.13),
			"rider",
			V(0, -0.485, 0)
		),
	},
}

ElectroBodies.chrome_fox = {
	size = V(5.4, 13.26, 15.2),
	body = {
		mesh("chrome_fox_body", V(3.8, 5.27, 7.8), V(0, -1.785, -1.1)),
		mesh(
			"chrome_fox_head",
			V(3.018, 2.907, 4.628),
			V(0, 1.117, -5.31),
			"head",
			V(0, 0.079, -3.276)
		),
		mesh(
			"chrome_fox_ears",
			V(3.441, 2.925, 1.012),
			V(0, 3.169, -3.92),
			"head",
			V(0, 0.079, -3.276)
		),
		mesh(
			"chrome_fox_cheeks",
			V(5.497, 2.596, 1.832),
			V(0, 0.461, -3.73),
			"head",
			V(0, 0.079, -3.276)
		),
		mesh(
			"chrome_fox_front_left_leg",
			V(1.434, 5.396, 1.843),
			V(-1, -3.947, -2.94),
			"strideA",
			V(-1.067, -2.129, -2.724)
		),
		mesh(
			"chrome_fox_front_right_leg",
			V(1.442, 5.428, 1.854),
			V(1.2, -3.935, -2.95),
			"strideB",
			V(1.067, -2.129, -2.724)
		),
		mesh(
			"chrome_fox_hind_left_leg",
			V(1.865, 5.812, 2.694),
			V(-1, -3.753, 1.24),
			"strideB",
			V(-1.104, -1.945, 1.508)
		),
		mesh(
			"chrome_fox_hind_right_leg",
			V(1.876, 5.846, 2.709),
			V(1.2, -3.741, 1.23),
			"strideA",
			V(1.104, -1.945, 1.508)
		),
		mesh(
			"chrome_fox_tail",
			V(3.563, 9.086, 6.078),
			V(0, 2.391, 4.62),
			"tail",
			V(0, -1.209, 2.244)
		),
	},
}

ElectroBodies.storm_raven = {
	size = V(18.6, 11.05, 12.6),
	body = {
		mesh("storm_raven_body", V(4.2, 3.91, 6.6), V(0, -1.02, -0.8)),
		mesh(
			"storm_raven_head",
			V(2.616, 2.565, 4.628),
			V(0, 1.882, -4.01),
			"head",
			V(0, 0.69, -2.22)
		),
		mesh(
			"storm_raven_crest",
			V(1.822, 3.269, 4.25),
			V(0, 3.084, -1.02),
			"head",
			V(0, 0.69, -2.22)
		),
		mesh(
			"storm_raven_left_wing",
			V(8.755, 8.134, 1.425),
			V(-4.8, 1.566, -0.43),
			"wingL",
			V(-1.26, -0.21, -0.42)
		),
		mesh(
			"storm_raven_right_wing",
			V(8.806, 8.182, 1.434),
			V(5, 1.578, -0.44),
			"wingR",
			V(1.26, -0.21, -0.42)
		),
		mesh(
			"storm_raven_left_leg",
			V(1.442, 4.027, 3.09),
			V(-0.8, -3.51, -0.65),
			"strideA",
			V(-0.828, -2.37, -0.06)
		),
		mesh(
			"storm_raven_right_leg",
			V(1.45, 4.051, 3.108),
			V(0.8, -3.498, -0.66),
			"strideB",
			V(0.828, -2.37, -0.06)
		),
		mesh(
			"storm_raven_tail",
			V(4.376, 0.531, 4.793),
			V(0, -2.296, 3.93),
			"tail",
			V(0, -1.83, 1.92)
		),
	},
}

ElectroBodies.thunder_ram = {
	size = V(10.2, 11.22, 14),
	body = {
		mesh("thunder_ram_body", V(5, 6.29, 7.4), V(0, 0.255, 0.9)),
		mesh(
			"thunder_ram_head",
			V(3.018, 3.591, 4.225),
			V(0, 1.117, -4.91),
			"head",
			V(0, 0.785, -2.56)
		),
		mesh(
			"thunder_ram_wool",
			V(3.441, 5.677, 3.036),
			V(0, 2.319, -3.32),
			"head",
			V(0, 0.785, -2.56)
		),
		mesh(
			"thunder_ram_horns",
			V(10.384, 6.057, 5.497),
			V(0, 1.481, -3.13),
			"head",
			V(0, 0.785, -2.56)
		),
		mesh(
			"thunder_ram_front_left_leg",
			V(1.843, 5.048, 1.843),
			V(-1.2, -3.097, -1.54),
			"strideA",
			V(-1.368, -1.375, -1.48)
		),
		mesh(
			"thunder_ram_front_right_leg",
			V(1.854, 5.078, 1.854),
			V(1.4, -3.085, -1.55),
			"strideB",
			V(1.368, -1.375, -1.48)
		),
		mesh(
			"thunder_ram_hind_left_leg",
			V(1.865, 5.107, 2.694),
			V(-1.4, -3.073, 2.84),
			"strideB",
			V(-1.368, -1.375, 2.66)
		),
		mesh(
			"thunder_ram_hind_right_leg",
			V(1.876, 5.137, 2.709),
			V(1.4, -3.061, 2.83),
			"strideA",
			V(1.368, -1.375, 2.66)
		),
		mesh(
			"thunder_ram_tail",
			V(1.048, 5.879, 3.982),
			V(0, 2.901, 5.02),
			"tail",
			V(0, 0.425, 3.74)
		),
	},
}

ElectroBodies.neon_viper = {
	size = V(9.8, 12.24, 12.2),
	body = {
		mesh("neon_viper_body", V(9.4, 10.03, 7.8), V(-0.2, -1.105, 0.6)),
		mesh(
			"neon_viper_head",
			V(4.225, 3.591, 4.628),
			V(0, 3.497, -2.41),
			"head",
			V(0, 2.821, -0.128)
		),
		mesh(
			"neon_viper_crown",
			V(4.25, 3.957, 7.489),
			V(0, 4.189, -2.42),
			"head",
			V(0, 2.821, -0.128)
		),
		mesh(
			"neon_viper_rattle",
			V(1.832, 2.596, 2.647),
			V(-2.8, -4.469, 4.77),
			"tail",
			V(-3.28, -5.543, 3.808)
		),
	},
}

ElectroBodies.thunder_panther = {
	size = V(5.4, 12.07, 15.2),
	body = {
		mesh("thunder_panther_body", V(4.2, 5.27, 8.2), V(0, -0.51, -0.5)),
		mesh(
			"thunder_panther_head",
			V(3.018, 2.907, 4.225),
			V(0, 1.202, -5.51),
			"head",
			V(0, 0.586, -3.74)
		),
		mesh(
			"thunder_panther_ears",
			V(3.036, 1.548, 0.607),
			V(0, 2.914, -4.52),
			"head",
			V(0, 0.586, -3.74)
		),
		mesh(
			"thunder_panther_whiskers",
			V(5.497, 2.942, 1.832),
			V(0, 0.716, -4.33),
			"head",
			V(0, 0.586, -3.74)
		),
		mesh(
			"thunder_panther_front_left_leg",
			V(1.434, 5.396, 2.662),
			V(-1.2, -3.352, -2.74),
			"strideA",
			V(-1.238, -1.65, -2.536)
		),
		mesh(
			"thunder_panther_front_right_leg",
			V(1.442, 5.428, 2.678),
			V(1.2, -3.34, -2.75),
			"strideB",
			V(1.238, -1.65, -2.536)
		),
		mesh(
			"thunder_panther_hind_left_leg",
			V(1.865, 5.46, 3.108),
			V(-1.2, -3.328, 1.84),
			"strideB",
			V(-1.204, -1.478, 2.108)
		),
		mesh(
			"thunder_panther_hind_right_leg",
			V(1.876, 5.491, 3.126),
			V(1.2, -3.316, 1.83),
			"strideA",
			V(1.204, -1.478, 2.108)
		),
		mesh(
			"thunder_panther_tail",
			V(2.725, 7.661, 5.24),
			V(0.4, 2.476, 5.02),
			"tail",
			V(0, -0.446, 3.14)
		),
	},
}

ElectroBodies.tesla_spider = {
	size = V(15.8, 12.24, 12.6),
	body = {
		mesh("tesla_spider_body", V(4.6, 9.35, 7.4), V(0, 1.445, 1.8)),
		mesh(
			"tesla_spider_head",
			V(3.018, 3.933, 3.018),
			V(0, -2.623, -3.01),
			"head",
			V(0, -2.003, -1.584)
		),
		mesh(
			"tesla_spider_brow",
			V(3.441, 2.237, 1.417),
			V(0, -0.061, -2.22),
			"head",
			V(0, -2.003, -1.584)
		),
		mesh(
			"tesla_spider_front_left_leg",
			V(6.312, 8.48, 5.904),
			V(-3.8, -1.919, -3.43),
			"skitterA",
			V(-1.344, -2.171, -1.248)
		),
		mesh(
			"tesla_spider_front_right_leg",
			V(6.349, 8.53, 5.939),
			V(4, -1.907, -3.44),
			"skitterB",
			V(1.344, -2.171, -1.248)
		),
		mesh(
			"tesla_spider_second_left_leg",
			V(7.21, 8.58, 2.678),
			V(-4.4, -1.895, -1.25),
			"skitterB",
			V(-1.344, -2.171, -0.576)
		),
		mesh(
			"tesla_spider_second_right_leg",
			V(7.252, 8.63, 2.694),
			V(4.4, -1.883, -1.26),
			"skitterA",
			V(1.344, -2.171, -0.576)
		),
		mesh(
			"tesla_spider_third_left_leg",
			V(7.294, 8.68, 2.709),
			V(-4.4, -1.871, 0.73),
			"skitterA",
			V(-1.344, -2.171, 0.096)
		),
		mesh(
			"tesla_spider_third_right_leg",
			V(7.336, 8.73, 2.725),
			V(4.4, -1.859, 0.72),
			"skitterB",
			V(1.344, -2.171, 0.096)
		),
		mesh(
			"tesla_spider_rear_left_leg",
			V(6.535, 9.138, 6.113),
			V(-4, -1.677, 3.31),
			"skitterB",
			V(-1.344, -2.171, 0.936)
		),
		mesh(
			"tesla_spider_rear_right_leg",
			V(6.572, 9.19, 6.148),
			V(4, -1.665, 3.3),
			"skitterA",
			V(1.344, -2.171, 0.936)
		),
	},
}

ElectroBodies.cyber_rhino = {
	size = V(6.6, 11.9, 16.4),
	body = {
		mesh("cyber_rhino_body", V(5.4, 7.31, 8.2), V(0, 0.425, 2.1)),
		mesh(
			"cyber_rhino_head",
			V(3.42, 3.933, 5.432),
			V(0, -0.413, -4.31),
			"head",
			V(0, -0.151, -1.492)
		),
		mesh(
			"cyber_rhino_horn",
			V(4.655, 7.054, 6.274),
			V(0, 2.489, -5.12),
			"head",
			V(0, -0.151, -1.492)
		),
		mesh(
			"cyber_rhino_front_left_leg",
			V(2.647, 5.019, 3.868),
			V(-1.8, -3.449, -0.93),
			"strideA",
			V(-1.848, -1.663, -0.484)
		),
		mesh(
			"cyber_rhino_front_right_leg",
			V(2.662, 5.048, 3.891),
			V(2, -3.437, -0.94),
			"strideB",
			V(1.848, -1.663, -0.484)
		),
		mesh(
			"cyber_rhino_hind_left_leg",
			V(2.678, 5.078, 4.326),
			V(-1.8, -3.425, 3.85),
			"strideB",
			V(-1.848, -1.663, 4.22)
		),
		mesh(
			"cyber_rhino_hind_right_leg",
			V(2.694, 5.107, 4.351),
			V(2, -3.413, 3.84),
			"strideA",
			V(1.848, -1.663, 4.22)
		),
		mesh(
			"cyber_rhino_tail",
			V(1.459, 4.783, 3.126),
			V(0, -1.701, 6.63),
			"tail",
			V(0, 0.017, 5.564)
		),
	},
}

ElectroBodies.tesla_colossus = {
	size = V(11, 14.28, 5),
	body = {
		mesh("tesla_colossus_body", V(9.8, 11.05, 4.2), V(0, 1.615, 0.4)),
		mesh(
			"tesla_colossus_left_arm",
			V(3.823, 9.406, 4.628),
			V(-3.6, -1.433, -0.21),
			"strideB",
			V(-3.123, 0.881, 0.6)
		),
		mesh(
			"tesla_colossus_right_arm",
			V(3.846, 9.462, 4.655),
			V(3.6, -1.421, -0.22),
			"strideA",
			V(3.123, 0.881, 0.6)
		),
		mesh(
			"tesla_colossus_left_leg",
			V(3.054, 5.365, 3.868),
			V(-1.4, -4.469, -0.03),
			"strideA",
			V(-1.224, -3.009, 0.6)
		),
		mesh(
			"tesla_colossus_right_leg",
			V(3.072, 5.396, 3.891),
			V(1.6, -4.457, -0.04),
			"strideB",
			V(1.224, -3.009, 0.6)
		),
		mesh(
			"tesla_colossus_head",
			V(3.502, 2.627, 2.678),
			V(0, 3.035, -0.45),
			"head",
			V(0, 2.023, 0.192)
		),
		mesh(
			"tesla_colossus_antenna",
			V(4.766, 2.994, 1.036),
			V(0, 4.747, -0.06),
			"head",
			V(0, 2.023, 0.192)
		),
	},
}

ElectroBodies.robo_rex = {
	size = V(5.8, 12.92, 17.4),
	body = {
		mesh("robo_rex_body", V(3.8, 6.97, 7.8), V(0, 0.935, -1.8)),
		mesh(
			"robo_rex_head",
			V(3.018, 2.565, 4.628),
			V(0, 3.837, -6.41),
			"head",
			V(0, 2.329, -4.576)
		),
		mesh(
			"robo_rex_jaw",
			V(2.226, 1.548, 4.25),
			V(0, 2.149, -6.42),
			"head",
			V(0, 2.329, -4.576)
		),
		mesh(
			"robo_rex_plates",
			V(4.276, 3.288, 2.24),
			V(0, 4.881, -5.23),
			"head",
			V(0, 2.329, -4.576)
		),
		mesh(
			"robo_rex_left_arm",
			V(1.434, 2.611, 3.482),
			V(-1.6, 0.303, -5.44),
			"clawL",
			V(-1.36, 0.969, -4.304)
		),
		mesh(
			"robo_rex_right_arm",
			V(1.442, 2.627, 3.502),
			V(1.8, 0.315, -5.45),
			"clawR",
			V(1.36, 0.969, -4.304)
		),
		mesh(
			"robo_rex_left_leg",
			V(2.279, 7.221, 4.351),
			V(-1.8, -2.903, -1.66),
			"strideA",
			V(-1.496, -0.663, -1.04)
		),
		mesh(
			"robo_rex_right_leg",
			V(2.292, 7.263, 4.376),
			V(1.8, -2.891, -1.67),
			"strideB",
			V(1.496, -0.663, -1.04)
		),
		mesh(
			"robo_rex_tail",
			V(2.725, 5.523, 9.851),
			V(0, 0.351, 3.92),
			"tail",
			V(0, -0.799, 0.864)
		),
	},
}

ElectroBodies.storm_mammoth = {
	size = V(7.4, 13.09, 17.6),
	body = {
		mesh("storm_mammoth_body", V(5.8, 8.67, 7.8), V(0, 0.51, 3.3)),
		mesh(
			"storm_mammoth_head",
			V(3.823, 3.933, 3.42),
			V(0, 1.882, -2.11),
			"head",
			V(0, 1.27, -0.38)
		),
		mesh(
			"storm_mammoth_skull_cap",
			V(7.489, 6.021, 2.631),
			V(0, 3.594, -1.92),
			"head",
			V(0, 1.27, -0.38)
		),
		mesh(
			"storm_mammoth_trunk",
			V(6.312, 6.749, 6.312),
			V(0, -1.494, -5.73),
			"head",
			V(0, 1.27, -0.38)
		),
		mesh(
			"storm_mammoth_front_left_leg",
			V(2.662, 5.396, 4.301),
			V(-1.8, -3.862, 0.46),
			"strideA",
			V(-1.82, -2.09, 0.88)
		),
		mesh(
			"storm_mammoth_front_right_leg",
			V(2.678, 5.428, 4.326),
			V(1.8, -3.85, 0.45),
			"strideB",
			V(1.82, -2.09, 0.88)
		),
		mesh(
			"storm_mammoth_hind_left_leg",
			V(2.694, 5.46, 4.351),
			V(-1.8, -3.838, 4.44),
			"strideB",
			V(-1.82, -2.09, 4.94)
		),
		mesh(
			"storm_mammoth_hind_right_leg",
			V(2.709, 5.491, 4.376),
			V(1.8, -3.826, 4.43),
			"strideA",
			V(1.82, -2.09, 4.94)
		),
		mesh(
			"storm_mammoth_tail",
			V(1.467, 4.81, 3.144),
			V(0, -1.434, 7.22),
			"tail",
			V(0, 0.15, 6.34)
		),
	},
}

ElectroBodies.volt_griffin = {
	size = V(19, 12.75, 15.2),
	body = {
		mesh("volt_griffin_body", V(4.2, 5.61, 8.2), V(0, -0.68, -1.1)),
		mesh(
			"volt_griffin_head",
			V(2.616, 2.565, 4.225),
			V(0, 2.392, -5.51),
			"head",
			V(0, 1.158, -4.092)
		),
		mesh(
			"volt_griffin_crest",
			V(3.441, 3.613, 4.25),
			V(0, 3.594, -2.52),
			"head",
			V(0, 1.158, -4.092)
		),
		mesh(
			"volt_griffin_left_wing",
			V(8.755, 9.172, 1.018),
			V(-5.2, 1.906, -1.53),
			"wingL",
			V(-1.368, 0.094, -1.508)
		),
		mesh(
			"volt_griffin_right_wing",
			V(8.806, 9.226, 1.024),
			V(5.2, 1.918, -1.54),
			"wingR",
			V(1.368, 0.094, -1.508)
		),
		mesh(
			"volt_griffin_front_left_leg",
			V(1.854, 5.778, 3.09),
			V(-1.2, -3.34, -3.15),
			"strideA",
			V(-1.216, -2.338, -2.724)
		),
		mesh(
			"volt_griffin_front_right_leg",
			V(1.865, 5.812, 3.108),
			V(1.2, -3.328, -3.16),
			"strideB",
			V(1.216, -2.338, -2.724)
		),
		mesh(
			"volt_griffin_hind_left_leg",
			V(1.876, 5.137, 3.126),
			V(-1.2, -3.826, 1.03),
			"strideB",
			V(-1.277, -2.186, 1.38)
		),
		mesh(
			"volt_griffin_hind_right_leg",
			V(1.886, 5.167, 3.144),
			V(1.2, -3.814, 1.02),
			"strideA",
			V(1.277, -2.186, 1.38)
		),
		mesh(
			"volt_griffin_tail",
			V(1.054, 6.271, 6.113),
			V(0.2, 1.638, 4.61),
			"tail",
			V(0, -0.818, 2.292)
		),
	},
}

ElectroBodies.storm_dragon = {
	size = V(17.4, 13.43, 18),
	body = {
		mesh("storm_dragon_body", V(3.4, 6.97, 8.6), V(0, -0.68, -2.1)),
		mesh(
			"storm_dragon_head",
			V(2.213, 2.565, 3.823),
			V(0, 2.052, -7.11),
			"head",
			V(0, 1.422, -5.6)
		),
		mesh(
			"storm_dragon_horns",
			V(6.274, 6.365, 3.441),
			V(0, 3.594, -4.72),
			"head",
			V(0, 1.422, -5.6)
		),
		mesh(
			"storm_dragon_left_wing",
			V(7.94, 9.172, 1.018),
			V(-4.6, 0.716, -2.73),
			"wingL",
			V(-1.32, -0.822, -2.696)
		),
		mesh(
			"storm_dragon_right_wing",
			V(7.987, 9.226, 1.024),
			V(4.8, 0.728, -2.74),
			"wingR",
			V(1.32, -0.822, -2.696)
		),
		mesh(
			"storm_dragon_front_left_leg",
			V(1.854, 4.728, 2.678),
			V(-1.2, -4.36, -4.35),
			"strideA",
			V(-1.32, -2.934, -4.016)
		),
		mesh(
			"storm_dragon_front_right_leg",
			V(1.865, 4.755, 2.694),
			V(1.4, -4.348, -4.36),
			"strideB",
			V(1.32, -2.934, -4.016)
		),
		mesh(
			"storm_dragon_hind_left_leg",
			V(1.876, 4.783, 3.126),
			V(-1.4, -4.336, -0.77),
			"strideB",
			V(-1.32, -2.802, -0.32)
		),
		mesh(
			"storm_dragon_hind_right_leg",
			V(1.886, 4.81, 3.144),
			V(1.4, -4.324, -0.78),
			"strideA",
			V(1.32, -2.802, -0.32)
		),
		mesh(
			"storm_dragon_tail",
			V(2.319, 6.63, 9.908),
			V(0, -1.592, 4.21),
			"tail",
			V(0, -2.406, 0.868)
		),
	},
}

ElectroBodies.storm_kraken = {
	size = V(14.6, 12.41, 13.2),
	body = {
		mesh(
			"storm_kraken_body_head",
			V(11.4, 9.35, 6.6),
			V(0, 1.53, 0.9),
			"head",
			V(0, -1.904, -0.1)
		),
		mesh(
			"storm_kraken_front_left_arm",
			V(4.225, 4.96, 6.64),
			V(-1.8, -3.728, -3.31),
			"skitterA",
			V(-0.699, -2.4, -1.304)
		),
		mesh(
			"storm_kraken_front_right_arm",
			V(4.25, 4.989, 6.679),
			V(1.8, -3.716, -3.32),
			"skitterB",
			V(0.699, -2.4, -1.304)
		),
		mesh(
			"storm_kraken_second_left_arm",
			V(7.126, 5.019, 3.461),
			V(-3.8, -3.704, -1.33),
			"skitterB",
			V(-1.398, -2.4, -0.567)
		),
		mesh(
			"storm_kraken_second_right_arm",
			V(7.168, 5.048, 3.482),
			V(3.8, -3.692, -1.34),
			"skitterA",
			V(1.398, -2.4, -0.567)
		),
		mesh(
			"storm_kraken_third_left_arm",
			V(7.21, 5.078, 3.914),
			V(-3.8, -3.68, 1.25),
			"skitterA",
			V(-1.38, -2.4, 0.411)
		),
		mesh(
			"storm_kraken_third_right_arm",
			V(7.252, 5.107, 3.937),
			V(3.8, -3.668, 1.24),
			"skitterB",
			V(1.38, -2.4, 0.411)
		),
		mesh(
			"storm_kraken_rear_left_arm",
			V(4.376, 5.137, 6.877),
			V(-1.6, -3.656, 3.23),
			"skitterB",
			V(-0.652, -2.4, 1.126)
		),
		mesh(
			"storm_kraken_rear_right_arm",
			V(4.402, 5.167, 6.917),
			V(1.8, -3.644, 3.22),
			"skitterA",
			V(0.652, -2.4, 1.126)
		),
	},
}

ElectroBodies.mecha_gorilla = {
	size = V(12.2, 12.24, 9.6),
	body = {
		mesh("mecha_gorilla_body", V(9.4, 9.35, 7.8), V(0, 1.275, 0.9)),
		mesh(
			"mecha_gorilla_head",
			V(2.616, 3.249, 3.018),
			V(0, 2.987, -3.31),
			"head",
			V(0, 2.149, -1.94)
		),
		mesh(
			"mecha_gorilla_crest",
			V(3.441, 3.613, 3.036),
			V(0, 4.359, -2.52),
			"head",
			V(0, 2.149, -1.94)
		),
		mesh(
			"mecha_gorilla_left_arm",
			V(3.868, 9.172, 4.276),
			V(-4, -1.579, -0.73),
			"strideA",
			V(-3.036, 1.885, -0.092)
		),
		mesh(
			"mecha_gorilla_right_arm",
			V(3.891, 9.226, 4.301),
			V(4.2, -1.567, -0.74),
			"strideB",
			V(3.036, 1.885, -0.092)
		),
		mesh(
			"mecha_gorilla_left_leg",
			V(2.678, 5.428, 3.502),
			V(-1.6, -3.425, 2.45),
			"strideB",
			V(-1.452, -2.075, 2.812)
		),
		mesh(
			"mecha_gorilla_right_leg",
			V(2.694, 5.46, 3.522),
			V(1.6, -3.413, 2.44),
			"strideA",
			V(1.452, -2.075, 2.812)
		),
	},
}

ElectroBodies.volt_wyvern = {
	size = V(19, 13.43, 17.4),
	body = {
		mesh("volt_wyvern_body", V(3.4, 7.31, 8.6), V(0, 0.51, -1.6)),
		mesh(
			"volt_wyvern_head",
			V(2.213, 2.223, 3.823),
			V(0, 3.412, -6.81),
			"head",
			V(0, 2.874, -5.104)
		),
		mesh(
			"volt_wyvern_horns",
			V(4.655, 3.957, 7.084),
			V(0, 4.614, -5.22),
			"head",
			V(0, 2.874, -5.104)
		),
		mesh(
			"volt_wyvern_left_wing",
			V(8.755, 9.864, 1.018),
			V(-5, 1.906, -2.43),
			"wingL",
			V(-1.32, 0.234, -2.464)
		),
		mesh(
			"volt_wyvern_right_wing",
			V(8.806, 9.923, 1.024),
			V(5.2, 1.918, -2.44),
			"wingR",
			V(1.32, 0.234, -2.464)
		),
		mesh(
			"volt_wyvern_left_leg",
			V(1.854, 6.129, 3.09),
			V(-1.2, -3.68, -1.65),
			"strideA",
			V(-1.188, -1.878, -1.144)
		),
		mesh(
			"volt_wyvern_right_leg",
			V(1.865, 6.164, 3.108),
			V(1.4, -3.668, -1.66),
			"strideB",
			V(1.188, -1.878, -1.144)
		),
		mesh(
			"volt_wyvern_tail",
			V(2.292, 6.2, 9.795),
			V(0.2, -1.446, 3.93),
			"tail",
			V(0, -2.142, 0.44)
		),
	},
}

ElectroBodies.thunder_reaper = {
	size = V(10.2, 12.75, 6),
	body = {
		mesh("thunder_reaper_body", V(9, 10.03, 4.6), V(0, -1.36, 0.7)),
		mesh(
			"thunder_reaper_head",
			V(1.811, 2.223, 1.811),
			V(0, 2.902, -0.11),
			"head",
			V(0, 1.74, 0.34)
		),
		mesh(
			"thunder_reaper_cowl",
			V(3.036, 4.989, 3.441),
			V(0, 3.764, 0.88),
			"head",
			V(0, 1.74, 0.34)
		),
		mesh(
			"thunder_reaper_left_arm",
			V(2.647, 5.019, 4.683),
			V(-3, -0.644, -0.73),
			"strideB",
			V(-2.16, 1.02, 0.7)
		),
		mesh(
			"thunder_reaper_right_arm",
			V(7.168, 13.056, 3.482),
			V(1.6, 0.048, -0.14),
			"strideA",
			V(2.16, 1.02, 0.7)
		),
	},
}

ElectroBodies.omega_guard = {
	size = V(10.2, 13.26, 9.4),
	body = {
		mesh("omega_guard_body", V(10.2, 9.69, 3.8), V(0, 0.425, 2.8)),
		mesh(
			"omega_guard_left_arm",
			V(3.823, 7.354, 3.823),
			V(-3.2, -0.413, 2.19),
			"strideB",
			V(-2.442, 1.577, 2.8)
		),
		mesh(
			"omega_guard_right_arm",
			V(3.036, 7.398, 8.703),
			V(2.8, -0.401, -0.42),
			"strideA",
			V(2.442, 1.577, 2.8)
		),
		mesh(
			"omega_guard_left_leg",
			V(2.647, 5.365, 3.461),
			V(-1, -3.959, 2.37),
			"strideA",
			V(-0.958, -2.343, 2.8)
		),
		mesh(
			"omega_guard_right_leg",
			V(2.662, 5.396, 3.482),
			V(1.2, -3.947, 2.36),
			"strideB",
			V(0.958, -2.343, 2.8)
		),
		mesh(
			"omega_guard_head",
			V(1.854, 2.276, 2.266),
			V(0, 3.545, 2.15),
			"head",
			V(0, 2.585, 2.576)
		),
		mesh(
			"omega_guard_helm",
			V(4.351, 2.994, 3.522),
			V(0, 5.257, 2.74),
			"head",
			V(0, 2.585, 2.576)
		),
	},
}

ElectroBodies.galaxy_serpent = {
	size = V(11.4, 13.43, 13),
	body = {
		mesh("galaxy_serpent_body", V(10.2, 10.71, 11), V(0.2, -1.36, 1)),
		mesh(
			"galaxy_serpent_head",
			V(1.811, 2.223, 3.42),
			V(0, 3.582, -3.41),
			"head",
			V(0, 2.834, -1.712)
		),
		mesh(
			"galaxy_serpent_crest",
			V(5.465, 4.301, 5.87),
			V(0, 4.614, -2.42),
			"head",
			V(0, 2.834, -1.712)
		),
		mesh(
			"galaxy_serpent_left_fin",
			V(4.276, 4.327, 0.611),
			V(-2.6, 0.546, -0.83),
			"wingL",
			V(-0.832, -0.182, -1.088)
		),
		mesh(
			"galaxy_serpent_right_fin",
			V(4.301, 4.352, 0.614),
			V(2.8, 0.558, -0.84),
			"wingR",
			V(0.832, -0.182, -1.088)
		),
		mesh(
			"galaxy_serpent_planets",
			V(9.27, 4.027, 10.506),
			V(1.2, 0.57, -1.45),
			"orbit",
			V(0, -0.39, -1.4)
		),
	},
}

ElectroBodies.storm_god = {
	size = V(9.8, 12.58, 8.6),
	body = {
		mesh("storm_god_body", V(9.4, 9.35, 3.4), V(0, -0.255, 0)),
		mesh(
			"storm_god_left_arm",
			V(3.018, 7.696, 4.628),
			V(-2.6, -0.753, -1.01),
			"strideB",
			V(-2.323, 1.261, 0)
		),
		mesh(
			"storm_god_right_arm",
			V(3.441, 8.086, 3.846),
			V(3, -1.081, -0.62),
			"strideA",
			V(2.323, 1.261, 0)
		),
		mesh(
			"storm_god_left_leg",
			V(2.24, 5.019, 3.461),
			V(-1, -3.789, -0.43),
			"strideA",
			V(-0.907, -2.387, 0)
		),
		mesh(
			"storm_god_right_leg",
			V(2.253, 5.048, 3.482),
			V(1, -3.777, -0.44),
			"strideB",
			V(0.907, -2.387, 0)
		),
		mesh("storm_god_cape", V(6.386, 7.88, 3.09), V(0, -1.385, 2.15), "tail", V(0, 2.221, 0.96)),
		mesh(
			"storm_god_head",
			V(1.865, 1.937, 1.865),
			V(0, 3.557, -0.66),
			"head",
			V(0, 2.413, -0.288)
		),
		mesh(
			"storm_god_beard",
			V(3.543, 4.074, 3.543),
			V(0, 3.229, -0.67),
			"head",
			V(0, 2.413, -0.288)
		),
		mesh(
			"storm_god_crown",
			V(3.982, 2.316, 2.725),
			V(0, 5.281, -0.28),
			"head",
			V(0, 2.413, -0.288)
		),
		mesh(
			"storm_god_storm",
			V(10.329, 4.838, 9.064),
			V(0, 1.383, -0.09),
			"orbit",
			V(0, -0.275, 0)
		),
	},
}

return ElectroBodies
