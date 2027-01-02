--!strict
-- The creatures of the planet Jungle. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local JungleBodies: { [string]: Sculpted } = {}

JungleBodies.poison_frog = {
	size = V(8.233, 6.35, 8.567),
	body = {
		mesh("poison_frog_body", V(4.104, 3.492, 6.047), V(0, 0.079, 0.827)),
		mesh(
			"poison_frog_head",
			V(5.071, 4.038, 4.496),
			V(0, 0.866, -2.036),
			"head",
			V(0, 0.555, -0.833)
		),
		mesh(
			"poison_frog_front_left_leg",
			V(2.563, 3.543, 3.415),
			V(-2.835, -1.402, -1.174),
			"strideA",
			V(-2.1, -0.275, -0.677)
		),
		mesh(
			"poison_frog_front_right_leg",
			V(2.563, 3.543, 3.415),
			V(2.835, -1.402, -1.174),
			"strideB",
			V(2.1, -0.275, -0.677)
		),
		mesh(
			"poison_frog_hind_left_leg",
			V(2.563, 3.716, 3.231),
			V(-2.835, -1.316, 2.668),
			"strideB",
			V(-2.1, -0.275, 2.911)
		),
		mesh(
			"poison_frog_hind_right_leg",
			V(2.563, 3.716, 3.231),
			V(2.835, -1.316, 2.668),
			"strideA",
			V(2.1, -0.275, 2.911)
		),
		mesh(
			"poison_frog_bulbs",
			V(3.963, 1.6, 2.131),
			V(0, 2.375, -1.97),
			"head",
			V(0, 0.725, -2.005)
		),
	},
}

JungleBodies.rainbow_toucan = {
	size = V(14.999, 9.967, 10.165),
	body = {
		mesh("rainbow_toucan_body", V(3.132, 4.346, 4.213), V(0, -0.635, 1.679)),
		mesh(
			"rainbow_toucan_head",
			V(3.682, 5.19, 8.1),
			V(0, 2.389, -1.032),
			"head",
			V(0, 0.672, 1.045)
		),
		mesh(
			"rainbow_toucan_jaws",
			V(1.08, 0.406, 1.766),
			V(0, 1.71, -1.207),
			"head",
			V(0, 2.419, 1.371)
		),
		mesh(
			"rainbow_toucan_left_wing",
			V(5.836, 2.743, 1.954),
			V(-3.776, 0.992, 1.974),
			"wingL",
			V(-1.233, 0.144, 1.483)
		),
		mesh(
			"rainbow_toucan_right_wing",
			V(5.836, 2.743, 1.954),
			V(3.776, 0.992, 1.974),
			"wingR",
			V(1.233, 0.144, 1.483)
		),
		mesh(
			"rainbow_toucan_left_leg",
			V(2.258, 3.909, 2.715),
			V(-0.75, -3.029, 1.583),
			"strideA",
			V(-0.75, -1.596, 2.033)
		),
		mesh(
			"rainbow_toucan_right_leg",
			V(2.258, 3.909, 2.715),
			V(0.75, -3.029, 1.583),
			"strideB",
			V(0.75, -1.596, 2.033)
		),
		mesh(
			"rainbow_toucan_tail",
			V(2.64, 2.586, 2.787),
			V(0, -2.507, 3.689),
			"tail",
			V(0, -1.781, 2.863)
		),
	},
}

JungleBodies.jungle_chameleon = {
	size = V(4.603, 9.593, 18.112),
	body = {
		mesh("jungle_chameleon_body", V(2.84, 5.11, 7.504), V(0, 0.596, 1.612)),
		mesh(
			"jungle_chameleon_head",
			V(4.52, 4.931, 5.986),
			V(0, 1.538, -2.772),
			"head",
			V(0, 0.501, -0.608)
		),
		mesh(
			"jungle_chameleon_jaws",
			V(2.259, 1.034, 2.658),
			V(0, -0.236, -3.919),
			"head",
			V(0, 1.104, -1.356)
		),
		mesh(
			"jungle_chameleon_front_left_leg",
			V(1.703, 4.604, 2.963),
			V(-1.45, -2.483, -0.734),
			"strideA",
			V(-1.45, -0.796, -0.422)
		),
		mesh(
			"jungle_chameleon_front_right_leg",
			V(1.703, 4.604, 2.963),
			V(1.45, -2.483, -0.734),
			"strideB",
			V(1.45, -0.796, -0.422)
		),
		mesh(
			"jungle_chameleon_hind_left_leg",
			V(1.703, 4.756, 2.6),
			V(-1.45, -2.406, 3.802),
			"strideB",
			V(-1.45, -0.796, 3.856)
		),
		mesh(
			"jungle_chameleon_hind_right_leg",
			V(1.703, 4.756, 2.6),
			V(1.45, -2.406, 3.802),
			"strideA",
			V(1.45, -0.796, 3.856)
		),
		mesh(
			"jungle_chameleon_tail",
			V(1.5, 5.643, 4.609),
			V(0, 1.975, 6.752),
			"tail",
			V(0, -0.096, 4.71)
		),
		mesh(
			"jungle_chameleon_tongue",
			V(1.074, 1.28, 5.074),
			V(0, 0.217, -6.519),
			"head",
			V(0, 0.234, -3.85)
		),
	},
}

JungleBodies.moss_sloth = {
	size = V(9.529, 11.508, 6.451),
	body = {
		mesh("moss_sloth_body", V(4.216, 5.87, 4.891), V(0, 0.339, 0.78)),
		mesh(
			"moss_sloth_head",
			V(4.194, 4.671, 4.123),
			V(0, 3.419, -1.164),
			"head",
			V(0, 1.754, 0.126)
		),
		mesh(
			"moss_sloth_jaws",
			V(1.885, 1.077, 2.076),
			V(0, 1.603, -1.488),
			"head",
			V(0, 3.034, 0.898)
		),
		mesh(
			"moss_sloth_left_arm",
			V(3.068, 8.759, 3.794),
			V(-3.231, -1.374, -0.564),
			"strideB",
			V(-2.551, 1.481, 0.126)
		),
		mesh(
			"moss_sloth_right_arm",
			V(3.068, 8.759, 3.794),
			V(3.231, -1.374, -0.564),
			"strideA",
			V(2.551, 1.481, 0.126)
		),
		mesh(
			"moss_sloth_left_leg",
			V(2.697, 3.287, 4.22),
			V(-1.35, -3.479, -0.729),
			"strideA",
			V(-1.25, -2.146, 0.126)
		),
		mesh(
			"moss_sloth_right_leg",
			V(2.697, 3.287, 4.22),
			V(1.35, -3.479, -0.729),
			"strideB",
			V(1.25, -2.146, 0.126)
		),
	},
}

JungleBodies.thorn_boar = {
	size = V(5.78, 9.8, 15.335),
	body = {
		mesh("thorn_boar_body", V(5.1, 6.833, 8.645), V(0, 1.484, 1.568)),
		mesh(
			"thorn_boar_head",
			V(4.5, 5.082, 8.085),
			V(0, 0.794, -3.625),
			"head",
			V(0, 0.81, -1.017)
		),
		mesh(
			"thorn_boar_jaws",
			V(2.069, 1.192, 3.35),
			V(0, -1.403, -5.073),
			"head",
			V(0, 0.2, -1.991)
		),
		mesh(
			"thorn_boar_front_left_leg",
			V(2.468, 4.648, 3.302),
			V(-1.656, -2.576, -0.896),
			"strideA",
			V(-1.656, -0.9, -0.801)
		),
		mesh(
			"thorn_boar_front_right_leg",
			V(2.468, 4.648, 3.302),
			V(1.656, -2.576, -0.896),
			"strideB",
			V(1.656, -0.9, -0.801)
		),
		mesh(
			"thorn_boar_hind_left_leg",
			V(2.468, 4.912, 3.277),
			V(-1.656, -2.444, 4.257),
			"strideB",
			V(-1.656, -0.9, 4.167)
		),
		mesh(
			"thorn_boar_hind_right_leg",
			V(2.468, 4.912, 3.277),
			V(1.656, -2.444, 4.257),
			"strideA",
			V(1.656, -0.9, 4.167)
		),
		mesh(
			"thorn_boar_tail",
			V(0.611, 1.105, 2.531),
			V(0, 1.091, 6.402),
			"tail",
			V(0, 0.7, 5.291)
		),
		mesh(
			"thorn_boar_ears",
			V(3.484, 2.073, 0.72),
			V(0, 2.294, -3.359),
			"head",
			V(0, 0.2, -3.509)
		),
		mesh(
			"thorn_boar_tusks",
			V(5.267, 2.75, 1.742),
			V(0, -0.102, -6.594),
			"head",
			V(0, 0.2, -3.509)
		),
	},
}

JungleBodies.snap_plant = {
	size = V(9.2, 11.72, 8.049),
	body = {
		mesh("snap_plant_body", V(7.391, 5.576, 7.391), V(0, -1.54, 0.329)),
		mesh(
			"snap_plant_petals",
			V(7.133, 6.963, 1.109),
			V(0, 2.371, 1.174),
			"head",
			V(0, 0.74, 0.429)
		),
		mesh(
			"snap_plant_head",
			V(5.081, 6.118, 5.073),
			V(0, 2.801, -1.488),
			"head",
			V(0, 0.74, 0.429)
		),
		mesh(
			"snap_plant_maw",
			V(3.43, 1.791, 3.205),
			V(0, 0.516, -1.916),
			"head",
			V(0, 2.44, 1.049)
		),
		mesh(
			"snap_plant_front_left_leg",
			V(3.577, 3.98, 2.429),
			V(-2.379, -3.87, -1.557),
			"skitterA",
			V(-1, -3.96, -0.771)
		),
		mesh(
			"snap_plant_front_right_leg",
			V(3.577, 3.98, 2.429),
			V(2.379, -3.87, -1.557),
			"skitterB",
			V(1, -3.96, -0.771)
		),
		mesh(
			"snap_plant_second_left_leg",
			V(3.933, 3.98, 1.035),
			V(-2.634, -3.87, 0.329),
			"skitterB",
			V(-1, -3.96, 0.329)
		),
		mesh(
			"snap_plant_second_right_leg",
			V(3.933, 3.98, 1.035),
			V(2.634, -3.87, 0.329),
			"skitterA",
			V(1, -3.96, 0.329)
		),
		mesh(
			"snap_plant_third_left_leg",
			V(3.577, 3.98, 2.429),
			V(-2.379, -3.87, 2.214),
			"skitterA",
			V(-1, -3.96, 1.429)
		),
		mesh(
			"snap_plant_third_right_leg",
			V(3.577, 3.98, 2.429),
			V(2.379, -3.87, 2.214),
			"skitterB",
			V(1, -3.96, 1.429)
		),
	},
}

JungleBodies.jungle_jaguar = {
	size = V(5.173, 12.6, 15.762),
	body = {
		mesh("jungle_jaguar_body", V(3.6, 3.9, 8.897), V(0, -0.5, 0.58)),
		mesh(
			"jungle_jaguar_head",
			V(4.363, 7.557, 6.975),
			V(0, 2.262, -4.394),
			"head",
			V(0, -0.148, -2.128)
		),
		mesh(
			"jungle_jaguar_jaws",
			V(2.128, 1.669, 2.803),
			V(0, 0.156, -5.797),
			"head",
			V(0, 1.4, -3.036)
		),
		mesh(
			"jungle_jaguar_front_left_leg",
			V(2.413, 6.02, 4.125),
			V(-1.38, -3.27, -2.325),
			"strideA",
			V(-1.38, -1.075, -1.888)
		),
		mesh(
			"jungle_jaguar_front_right_leg",
			V(2.413, 6.02, 4.125),
			V(1.38, -3.27, -2.325),
			"strideB",
			V(1.38, -1.075, -1.888)
		),
		mesh(
			"jungle_jaguar_hind_left_leg",
			V(2.413, 6.259, 3.729),
			V(-1.38, -3.15, 3.541),
			"strideB",
			V(-1.38, -1.075, 3.632)
		),
		mesh(
			"jungle_jaguar_hind_right_leg",
			V(2.413, 6.259, 3.729),
			V(1.38, -3.15, 3.541),
			"strideA",
			V(1.38, -1.075, 3.632)
		),
		mesh(
			"jungle_jaguar_tail",
			V(1.1, 6.978, 3.268),
			V(0, 2.811, 6.247),
			"tail",
			V(0, -0.3, 4.792)
		),
		mesh(
			"jungle_jaguar_ears",
			V(3.866, 1.344, 0.624),
			V(0, 3.032, -4.344),
			"head",
			V(0, 1.4, -4.508)
		),
	},
}

JungleBodies.orchid_spider = {
	size = V(12.776, 9.695, 11.813),
	body = {
		mesh("orchid_spider_body", V(4.4, 5.108, 7.137), V(0, 0.599, 1.525)),
		mesh(
			"orchid_spider_head",
			V(3.381, 3.878, 2.497),
			V(0, -1.409, -2.88),
			"head",
			V(0, -0.848, -1.807)
		),
		mesh(
			"orchid_spider_front_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, -0.568, -3.516),
			"skitterA",
			V(-1.3, -0.948, -1.507)
		),
		mesh(
			"orchid_spider_front_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, -0.568, -3.516),
			"skitterB",
			V(1.3, -0.948, -1.507)
		),
		mesh(
			"orchid_spider_second_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, -0.568, -1.149),
			"skitterB",
			V(-1.3, -0.948, -0.607)
		),
		mesh(
			"orchid_spider_second_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, -0.568, -1.149),
			"skitterA",
			V(1.3, -0.948, -0.607)
		),
		mesh(
			"orchid_spider_third_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, -0.568, 0.835),
			"skitterA",
			V(-1.3, -0.948, 0.293)
		),
		mesh(
			"orchid_spider_third_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, -0.568, 0.835),
			"skitterB",
			V(1.3, -0.948, 0.293)
		),
		mesh(
			"orchid_spider_rear_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, -0.568, 3.203),
			"skitterB",
			V(-1.3, -0.948, 1.193)
		),
		mesh(
			"orchid_spider_rear_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, -0.568, 3.203),
			"skitterA",
			V(1.3, -0.948, 1.193)
		),
		mesh(
			"orchid_spider_orchid",
			V(7.799, 3.569, 7.438),
			V(0, 3.063, 2.188),
			"tail",
			V(0, 1.552, 2.493)
		),
	},
}

JungleBodies.silverback = {
	size = V(11.581, 12.001, 6.872),
	body = {
		mesh("silverback_body", V(10.433, 8.32, 4.914), V(0, 0.96, 0.979)),
		mesh(
			"silverback_head",
			V(5.12, 5.507, 4.385),
			V(0, 3.247, -1.244),
			"head",
			V(0, 1.92, 0.528)
		),
		mesh(
			"silverback_jaws",
			V(2.371, 1.408, 2.153),
			V(0, 1.277, -1.926),
			"head",
			V(0, 2.64, 0.5)
		),
		mesh(
			"silverback_left_arm",
			V(3.375, 9.773, 5.378),
			V(-4.103, -1.114, 0.621),
			"strideB",
			V(-3.633, 1.605, 1.617)
		),
		mesh(
			"silverback_left_leg",
			V(2.981, 3.61, 4.246),
			V(-1.566, -4.048, 0.876),
			"strideA",
			V(-1.45, -2.58, 1.617)
		),
		mesh(
			"silverback_right_leg",
			V(2.981, 3.61, 4.246),
			V(1.566, -4.048, 0.876),
			"strideB",
			V(1.45, -2.58, 1.617)
		),
		mesh(
			"silverback_right_arm",
			V(3.375, 9.773, 5.378),
			V(4.103, -1.114, 0.621),
			"strideA",
			V(3.633, 1.605, 1.617)
		),
	},
}

JungleBodies.swamp_lurker = {
	size = V(7.835, 10.844, 21.38),
	body = {
		mesh("swamp_lurker_body", V(5.898, 8.437, 8.629), V(0.217, 1.203, -0.688)),
		mesh(
			"swamp_lurker_head",
			V(4.091, 4.508, 8.464),
			V(0, -1.026, -6.458),
			"head",
			V(0, -0.792, -3.352)
		),
		mesh(
			"swamp_lurker_jaws",
			V(2.223, 1.164, 4.53),
			V(0, -2.313, -7.883),
			"head",
			V(0, -1.022, -4.33)
		),
		mesh(
			"swamp_lurker_front_left_leg",
			V(2.555, 3.96, 4.605),
			V(-2.64, -3.42, -3.819),
			"strideA",
			V(-2.2, -2.122, -3.118)
		),
		mesh(
			"swamp_lurker_front_right_leg",
			V(2.555, 3.96, 4.605),
			V(2.64, -3.42, -3.819),
			"strideB",
			V(2.2, -2.122, -3.118)
		),
		mesh(
			"swamp_lurker_hind_left_leg",
			V(2.564, 4.243, 4.458),
			V(-2.636, -3.279, 1.87),
			"strideB",
			V(-2.2, -2.122, 2.264)
		),
		mesh(
			"swamp_lurker_hind_right_leg",
			V(2.564, 4.243, 4.458),
			V(2.636, -3.279, 1.87),
			"strideA",
			V(2.2, -2.122, 2.264)
		),
		mesh(
			"swamp_lurker_tail",
			V(2.3, 3.898, 8.045),
			V(0, -1.171, 6.668),
			"tail",
			V(0, -1.322, 3.29)
		),
	},
}

JungleBodies.giant_anaconda = {
	size = V(6.84, 12.849, 27.1),
	body = {
		mesh("giant_anaconda_body", V(3.48, 2.635, 19.66), V(0, -5.107, 3.72)),
		mesh(
			"giant_anaconda_neck",
			V(3.136, 9.387, 6.957),
			V(0, -1.345, -5.829),
			"head",
			V(0, -5.195, -5.45)
		),
		mesh(
			"giant_anaconda_head",
			V(4.909, 4.581, 6.41),
			V(0, 2.483, -10.345),
			"head",
			V(0, 1.497, -7.767)
		),
		mesh(
			"giant_anaconda_jaws",
			V(2.873, 2.071, 3.667),
			V(0, 1.732, -10.562),
			"head",
			V(0, 3.005, -7.14)
		),
		mesh(
			"giant_anaconda_horns",
			V(6.84, 4.562, 3.518),
			V(0, 4.143, -8.089),
			"head",
			V(0, 3.005, -8.85)
		),
	},
}

JungleBodies.paradise_peacock = {
	size = V(14.181, 11.768, 6.858),
	body = {
		mesh("paradise_peacock_body", V(2.916, 4.122, 4.243), V(0, -1.012, 1)),
		mesh(
			"paradise_peacock_head",
			V(2.863, 4.705, 4.673),
			V(0, 1.798, -1.092),
			"head",
			V(0, 0.217, 0.322)
		),
		mesh(
			"paradise_peacock_jaws",
			V(0.84, 0.314, 1.165),
			V(0, 2.567, -2.158),
			"head",
			V(0, 3.118, -0.216)
		),
		mesh(
			"paradise_peacock_left_wing",
			V(4.613, 2.102, 1.652),
			V(-3.138, 0.268, 1.19),
			"wingL",
			V(-1.148, -0.307, 0.839)
		),
		mesh(
			"paradise_peacock_right_wing",
			V(4.613, 2.102, 1.652),
			V(3.138, 0.268, 1.19),
			"wingR",
			V(1.148, -0.307, 0.839)
		),
		mesh(
			"paradise_peacock_left_leg",
			V(2.117, 4.456, 2.545),
			V(-0.7, -3.656, 0.968),
			"strideA",
			V(-0.7, -1.927, 1.389)
		),
		mesh(
			"paradise_peacock_right_leg",
			V(2.117, 4.456, 2.545),
			V(0.7, -3.656, 0.968),
			"strideB",
			V(0.7, -1.927, 1.389)
		),
		mesh(
			"paradise_peacock_fan",
			V(14.181, 8.705, 0.95),
			V(0, 1.531, 2.954),
			"tail",
			V(0, -0.882, 2.339)
		),
		mesh(
			"paradise_peacock_crown",
			V(2.96, 1.75, 0.556),
			V(0, 4.843, -0.866),
			"head",
			V(0, 1.118, -0.261)
		),
	},
}

JungleBodies.temple_golem = {
	size = V(12.287, 14.408, 6.424),
	body = {
		mesh("temple_golem_body", V(11.193, 10.95, 5.25), V(0, 1.729, 0.587)),
		mesh(
			"temple_golem_head",
			V(5.425, 5.438, 4.12),
			V(0, 2.702, -0.755),
			"head",
			V(0, 1.004, 0.012)
		),
		mesh(
			"temple_golem_jaws",
			V(3.224, 1.541, 2.595),
			V(0, 1.241, -1.639),
			"head",
			V(0, 1.702, -0.36)
		),
		mesh(
			"temple_golem_left_arm",
			V(3.816, 9.783, 5.341),
			V(-4.235, -1.462, -0.542),
			"strideB",
			V(-3.633, 0.703, 0.012)
		),
		mesh(
			"temple_golem_right_arm",
			V(3.816, 9.783, 5.341),
			V(4.235, -1.462, -0.542),
			"strideA",
			V(3.633, 0.703, 0.012)
		),
		mesh(
			"temple_golem_left_leg",
			V(4.155, 4.272, 4.533),
			V(-1.512, -5.068, -0.077),
			"strideA",
			V(-1.4, -3.296, 0.012)
		),
		mesh(
			"temple_golem_right_leg",
			V(4.155, 4.272, 4.533),
			V(1.512, -5.068, -0.077),
			"strideB",
			V(1.4, -3.296, 0.012)
		),
	},
}

JungleBodies.ancient_treant = {
	size = V(10.811, 15.984, 6.01),
	body = {
		mesh("ancient_treant_body", V(10.4, 10.1, 4.061), V(0, -2.842, 0.974)),
		mesh(
			"ancient_treant_head",
			V(4.974, 5.573, 3.776),
			V(0, 0.635, -0.411),
			"head",
			V(0, 0.408, 0.605)
		),
		mesh(
			"ancient_treant_jaws",
			V(2.189, 1.321, 1.999),
			V(0, 0.509, -0.869),
			"head",
			V(0, 1.848, 1.477)
		),
		mesh(
			"ancient_treant_left_arm",
			V(3.285, 9.766, 4.397),
			V(-3.763, -2.813, -0.055),
			"strideB",
			V(-3.123, 0.107, 0.605)
		),
		mesh(
			"ancient_treant_right_arm",
			V(3.285, 9.766, 4.397),
			V(3.763, -2.813, -0.055),
			"strideA",
			V(3.123, 0.107, 0.605)
		),
		mesh(
			"ancient_treant_left_leg",
			V(3.265, 4.439, 5.117),
			V(-1.458, -5.742, -0.446),
			"strideA",
			V(-1.35, -3.892, 0.605)
		),
		mesh(
			"ancient_treant_right_leg",
			V(3.265, 4.439, 5.117),
			V(1.458, -5.742, -0.446),
			"strideB",
			V(1.35, -3.892, 0.605)
		),
		mesh(
			"ancient_treant_crown",
			V(9.652, 5.256, 4.656),
			V(0, 5.364, 0.572),
			"head",
			V(0, 0.408, 0.605)
		),
	},
}

JungleBodies.feathered_serpent = {
	size = V(21.618, 12.125, 27.658),
	body = {
		mesh("feathered_serpent_body", V(5.957, 4.553, 21.584), V(0, 1.184, 3.037)),
		mesh(
			"feathered_serpent_collar",
			V(7.447, 6.773, 3.241),
			V(0.197, 2.071, -6.842),
			"head",
			V(0, 0.538, -7.071)
		),
		mesh(
			"feathered_serpent_head",
			V(5.61, 6.789, 7.661),
			V(0, 2.668, -9.999),
			"head",
			V(0, 0.538, -7.071)
		),
		mesh(
			"feathered_serpent_jaws",
			V(2.383, 1.472, 3.687),
			V(0, 0.522, -11.406),
			"head",
			V(0, 1.938, -8.153)
		),
		mesh(
			"feathered_serpent_left_wing",
			V(8.902, 3.892, 2.816),
			V(-5.025, 2.365, -4.058),
			"wingL",
			V(-1.1, 1.138, -4.871)
		),
		mesh(
			"feathered_serpent_right_wing",
			V(8.902, 3.892, 2.816),
			V(5.025, 2.365, -4.058),
			"wingR",
			V(1.1, 1.138, -4.871)
		),
	},
}

JungleBodies.monkey_god = {
	size = V(10.271, 16.592, 9.605),
	body = {
		mesh("monkey_god_body", V(5, 7.3, 3.377), V(0, -2.154, -1.018)),
		mesh(
			"monkey_god_head",
			V(4.363, 3.797, 3.776),
			V(0, 2.67, -1.895),
			"head",
			V(0, 1.396, -0.979)
		),
		mesh(
			"monkey_god_jaws",
			V(2.25, 1.487, 2.003),
			V(0, 1.676, -2.355),
			"head",
			V(0, 2.996, -0.007)
		),
		mesh(
			"monkey_god_left_arm",
			V(2.579, 6.812, 5.263),
			V(-3.367, -0.473, -2.171),
			"strideB",
			V(-2.968, 1.102, -0.979)
		),
		mesh(
			"monkey_god_right_arm",
			V(2.977, 7.758, 4.543),
			V(3.568, -0.946, -1.811),
			"strideA",
			V(2.968, 1.102, -0.979)
		),
		mesh(
			"monkey_god_left_leg",
			V(2.555, 4.828, 3.635),
			V(-1.188, -4.869, -1.602),
			"strideA",
			V(-1.1, -2.804, -0.979)
		),
		mesh(
			"monkey_god_right_leg",
			V(2.555, 4.828, 3.635),
			V(1.188, -4.869, -1.602),
			"strideB",
			V(1.1, -2.804, -0.979)
		),
		mesh("monkey_god_halo", V(10.271, 10, 1.152), V(0, 3.296, 0.595)),
		mesh(
			"monkey_god_crown",
			V(8, 3.825, 3.762),
			V(0, 6.045, -1.616),
			"head",
			V(0, 2.996, -1.479)
		),
		mesh(
			"monkey_god_ears",
			V(3.99, 1.478, 0.624),
			V(0, 4.791, -1.315),
			"head",
			V(0, 2.996, -1.479)
		),
		mesh(
			"monkey_god_tail",
			V(0.877, 5.993, 4.793),
			V(0, -0.451, 2.406),
			"tail",
			V(0, -2.504, 0.221)
		),
	},
}

JungleBodies.jungle_titan = {
	size = V(9.88, 14.629, 22.573),
	body = {
		mesh("jungle_titan_body", V(7.369, 10.781, 9.91), V(0, 1.269, -1.111)),
		mesh(
			"jungle_titan_head",
			V(6.286, 4.827, 8.201),
			V(0, -0.209, -7.186),
			"head",
			V(0, -0.361, -4.039)
		),
		mesh(
			"jungle_titan_jaws",
			V(2.816, 1.786, 3.407),
			V(0, -1.559, -8.677),
			"head",
			V(0, 0.094, -5.359)
		),
		mesh(
			"jungle_titan_front_left_leg",
			V(4.516, 6.076, 5.013),
			V(-2.3, -4.276, -4.038),
			"strideA",
			V(-2.3, -2.106, -3.775)
		),
		mesh(
			"jungle_titan_front_right_leg",
			V(4.516, 6.076, 5.013),
			V(2.3, -4.276, -4.038),
			"strideB",
			V(2.3, -2.106, -3.775)
		),
		mesh(
			"jungle_titan_hind_left_leg",
			V(4.516, 6.495, 4.974),
			V(-2.3, -4.067, 2.51),
			"strideB",
			V(-2.3, -2.106, 2.297)
		),
		mesh(
			"jungle_titan_hind_right_leg",
			V(4.516, 6.495, 4.974),
			V(2.3, -4.067, 2.51),
			"strideA",
			V(2.3, -2.106, 2.297)
		),
		mesh(
			"jungle_titan_tail",
			V(5.2, 3.69, 8.382),
			V(0, -1.251, 7.096),
			"tail",
			V(0, -1.306, 3.593)
		),
		mesh(
			"jungle_titan_antlers",
			V(9.88, 5.989, 2.052),
			V(0, 4.32, -6.841),
			"head",
			V(0, 0.094, -7.107)
		),
	},
}

JungleBodies.jungle_god = {
	size = V(16.162, 16.579, 14.974),
	body = {
		mesh("jungle_god_body", V(10, 9.2, 3.623), V(0, -1.873, -1.675)),
		mesh(
			"jungle_god_head",
			V(4.348, 3.753, 4.461),
			V(0, 2.125, -3.017),
			"head",
			V(0, 0.927, -1.613)
		),
		mesh(
			"jungle_god_jaws",
			V(2.238, 1.533, 2.48),
			V(0, 1.233, -3.341),
			"head",
			V(0, 2.477, -0.787)
		),
		mesh(
			"jungle_god_left_leg",
			V(3.048, 5.094, 3.472),
			V(-1.404, -5.743, -1.894),
			"strideA",
			V(-1.3, -3.573, -1.613)
		),
		mesh(
			"jungle_god_right_leg",
			V(3.048, 5.094, 3.472),
			V(1.404, -5.743, -1.894),
			"strideB",
			V(1.3, -3.573, -1.613)
		),
		mesh(
			"jungle_god_left_arm",
			V(2.837, 4.436, 4.871),
			V(-3.346, -2.444, -3.126),
			"strideB",
			V(-2.818, -0.876, -1.613)
		),
		mesh(
			"jungle_god_right_arm",
			V(2.837, 4.436, 4.871),
			V(3.346, -2.444, -3.126),
			"strideA",
			V(2.818, -0.876, -1.613)
		),
		mesh(
			"jungle_god_upper_left_arm",
			V(4.362, 4.672, 7.623),
			V(-4.385, 1.321, -3.676),
			"clawL",
			V(-3.273, 0.705, -1.613)
		),
		mesh(
			"jungle_god_upper_right_arm",
			V(4.362, 4.672, 7.623),
			V(4.385, 1.321, -3.676),
			"clawR",
			V(3.273, 0.705, -1.613)
		),
		mesh(
			"jungle_god_crown",
			V(12.024, 5.506, 3.76),
			V(0, 5.537, -2.357),
			"head",
			V(0, 0.927, -1.613)
		),
		mesh(
			"jungle_god_tail",
			V(1.2, 6.629, 5.881),
			V(0, -1.387, 2.235),
			"tail",
			V(0, -3.373, -0.413)
		),
		mesh(
			"jungle_god_birds",
			V(15.762, 1.762, 14.432),
			V(0.2, 1.846, 0.271),
			"orbit",
			V(0, 1.227, -1.613)
		),
	},
}

return JungleBodies
