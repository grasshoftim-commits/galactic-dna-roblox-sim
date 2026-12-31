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
	size = V(11, 5.44, 7.6),
	body = {
		mesh("poison_frog_body", V(4.6, 3.57, 5), V(0, -0.255, 1.1)),
		mesh(
			"poison_frog_head",
			V(4.628, 3.591, 3.42),
			V(0, -0.073, -2.11),
			"head",
			V(0, -0.059, -0.804)
		),
		mesh(
			"poison_frog_bulbs",
			V(5.06, 1.892, 2.226),
			V(0, 1.809, -2.12),
			"head",
			V(0, -0.059, -0.804)
		),
		mesh(
			"poison_frog_front_left_leg",
			V(3.054, 2.596, 3.868),
			V(-2.8, -1.409, -1.93),
			"strideA",
			V(-1.84, -0.795, -0.804)
		),
		mesh(
			"poison_frog_front_right_leg",
			V(3.072, 2.611, 3.891),
			V(2.8, -1.397, -1.94),
			"strideB",
			V(1.84, -0.795, -0.804)
		),
		mesh(
			"poison_frog_hind_left_leg",
			V(4.738, 4.378, 4.326),
			V(-3.2, -0.535, 1.65),
			"strideB",
			V(-2.024, -0.979, 2.324)
		),
		mesh(
			"poison_frog_hind_right_leg",
			V(4.766, 4.403, 4.351),
			V(3.2, -0.523, 1.64),
			"strideA",
			V(2.024, -0.979, 2.324)
		),
	},
}

JungleBodies.rainbow_toucan = {
	size = V(15.4, 9.69, 13.8),
	body = {
		mesh("rainbow_toucan_body", V(3.4, 4.59, 3.8), V(0, -1.53, 1.2)),
		mesh(
			"rainbow_toucan_head",
			V(3.823, 4.618, 4.225),
			V(0, 2.562, 0.59),
			"head",
			V(0, 0.47, 0.4)
		),
		mesh(
			"rainbow_toucan_beak",
			V(1.417, 3.613, 7.084),
			V(0, 1.554, -3.42),
			"head",
			V(0, 0.47, 0.4)
		),
		mesh(
			"rainbow_toucan_left_wing",
			V(6.312, 5.019, 0.611),
			V(-4.4, -0.474, 1.37),
			"wingL",
			V(-1.6, -0.13, 1.2)
		),
		mesh(
			"rainbow_toucan_right_wing",
			V(6.349, 5.048, 0.614),
			V(4.6, -0.462, 1.36),
			"wingR",
			V(1.6, -0.13, 1.2)
		),
		mesh(
			"rainbow_toucan_tail",
			V(2.678, 1.926, 4.738),
			V(0, -2.83, 4.55),
			"tail",
			V(0, -2.13, 2.6)
		),
		mesh(
			"rainbow_toucan_left_leg",
			V(1.45, 2.29, 2.694),
			V(-0.8, -3.668, 0.74),
			"strideA",
			V(-0.8, -3.33, 1.2)
		),
		mesh(
			"rainbow_toucan_right_leg",
			V(1.459, 2.303, 2.709),
			V(0.8, -3.656, 0.73),
			"strideB",
			V(0.8, -3.33, 1.2)
		),
	},
}

JungleBodies.jungle_chameleon = {
	size = V(6.2, 7.48, 17),
	body = {
		mesh("jungle_chameleon_body", V(2.6, 4.93, 5.8), V(0, 0.255, 0.8)),
		mesh(
			"jungle_chameleon_head",
			V(2.616, 4.276, 3.823),
			V(0, 1.627, -2.61),
			"head",
			V(0, 0.223, -1.712)
		),
		mesh(
			"jungle_chameleon_eyes",
			V(4.655, 1.892, 1.822),
			V(0, 1.129, -3.22),
			"head",
			V(0, 0.223, -1.712)
		),
		mesh(
			"jungle_chameleon_tongue",
			V(1.018, 1.211, 4.683),
			V(0, 0.121, -6.23),
			"head",
			V(0, 0.047, -3.824)
		),
		mesh(
			"jungle_chameleon_front_left_leg",
			V(2.662, 3.656, 2.253),
			V(-1.6, -1.907, -1.44),
			"strideA",
			V(-1.056, -0.833, -1.008)
		),
		mesh(
			"jungle_chameleon_front_right_leg",
			V(2.678, 3.677, 2.266),
			V(1.8, -1.895, -1.45),
			"strideB",
			V(1.056, -0.833, -1.008)
		),
		mesh(
			"jungle_chameleon_hind_left_leg",
			V(2.694, 3.699, 2.279),
			V(-1.6, -1.883, 1.74),
			"strideB",
			V(-1.056, -0.833, 2.336)
		),
		mesh(
			"jungle_chameleon_hind_right_leg",
			V(2.709, 3.72, 2.292),
			V(1.8, -1.871, 1.73),
			"strideA",
			V(1.056, -0.833, 2.336)
		),
		mesh(
			"jungle_chameleon_tail",
			V(1.467, 4.81, 6.498),
			V(0, -0.669, 5.32),
			"tail",
			V(0, -0.305, 3.216)
		),
	},
}

JungleBodies.moss_sloth = {
	size = V(8.6, 9.69, 6.8),
	body = {
		mesh("moss_sloth_body", V(4.2, 6.29, 3.8), V(0, -0.85, 1.5)),
		mesh("moss_sloth_head", V(3.42, 4.276, 3.42), V(0, 2.732, -0.51), "head", V(0, 0.82, 0.36)),
		mesh(
			"moss_sloth_left_arm",
			V(3.036, 5.677, 5.465),
			V(-2.8, -1.846, -0.72),
			"strideB",
			V(-1.98, 0.1, 0.9)
		),
		mesh(
			"moss_sloth_right_arm",
			V(3.054, 5.711, 5.497),
			V(2.8, -1.834, -0.73),
			"strideA",
			V(1.98, 0.1, 0.9)
		),
		mesh(
			"moss_sloth_left_leg",
			V(2.253, 2.959, 4.71),
			V(-1.6, -3.352, 0.46),
			"strideA",
			V(-1.26, -3.32, 1.44)
		),
		mesh(
			"moss_sloth_right_leg",
			V(2.266, 2.977, 4.738),
			V(1.6, -3.34, 0.45),
			"strideB",
			V(1.26, -3.32, 1.44)
		),
	},
}

JungleBodies.thorn_boar = {
	size = V(5, 7.99, 12.8),
	body = {
		mesh("thorn_boar_body", V(5, 6.29, 7), V(0, 0.85, 2.1)),
		mesh(
			"thorn_boar_head",
			V(5.03, 4.96, 5.03),
			V(0, 0.352, -3.51),
			"head",
			V(0, -0.39, -1.316)
		),
		mesh(
			"thorn_boar_tusks",
			V(5.06, 2.925, 3.036),
			V(0, -0.656, -4.92),
			"head",
			V(0, -0.39, -1.316)
		),
		mesh(
			"thorn_boar_front_left_leg",
			V(1.832, 3.288, 2.24),
			V(-1, -2.344, -0.13),
			"strideA",
			V(-1.126, -2.009, 0.092)
		),
		mesh(
			"thorn_boar_front_right_leg",
			V(1.843, 3.308, 2.253),
			V(1.2, -2.332, -0.14),
			"strideB",
			V(1.126, -2.009, 0.092)
		),
		mesh(
			"thorn_boar_hind_left_leg",
			V(1.854, 3.677, 2.678),
			V(-1, -2.15, 3.45),
			"strideB",
			V(-1.056, -1.868, 3.612)
		),
		mesh(
			"thorn_boar_hind_right_leg",
			V(1.865, 3.699, 2.694),
			V(1.2, -2.138, 3.44),
			"strideA",
			V(1.056, -1.868, 3.612)
		),
		mesh(
			"thorn_boar_tail",
			V(1.042, 3.366, 1.876),
			V(0, 1.274, 5.43),
			"tail",
			V(0, -0.038, 4.844)
		),
	},
}

JungleBodies.snap_plant = {
	size = V(9.8, 11.05, 10),
	body = {
		mesh("snap_plant_body", V(6.2, 6.97, 5), V(0, -2.04, 1.5)),
		mesh(
			"snap_plant_head",
			V(5.03, 2.907, 5.03),
			V(0, 2.052, -1.71),
			"head",
			V(0, 0.606, -0.004)
		),
		mesh(
			"snap_plant_maw",
			V(4.655, 2.925, 5.87),
			V(0, -0.316, -2.12),
			"head",
			V(0, 0.438, 0.164)
		),
		mesh(
			"snap_plant_petals",
			V(7.94, 5.711, 1.425),
			V(0, 2.756, 1.27),
			"head",
			V(0, 0.606, -0.004)
		),
		mesh(
			"snap_plant_left_roots",
			V(4.71, 1.915, 7.987),
			V(-2.4, -4.542, 1.06),
			"skitterA",
			V(-1.008, -4.434, 0.836)
		),
		mesh(
			"snap_plant_right_roots",
			V(4.738, 1.926, 8.034),
			V(2.6, -4.53, 1.05),
			"skitterB",
			V(1.008, -4.434, 0.836)
		),
	},
}

JungleBodies.jungle_jaguar = {
	size = V(4.6, 11.05, 13.4),
	body = {
		mesh("jungle_jaguar_body", V(4.2, 4.25, 7.4), V(0, -1.19, -0.6)),
		mesh(
			"jungle_jaguar_head",
			V(3.018, 3.933, 3.42),
			V(0, -0.668, -5.01),
			"head",
			V(0, -0.95, -3.48)
		),
		mesh(
			"jungle_jaguar_ears",
			V(3.846, 4.989, 2.631),
			V(0, 3.084, -3.82),
			"head",
			V(0, -0.95, -3.48)
		),
		mesh(
			"jungle_jaguar_front_left_leg",
			V(1.832, 4.673, 2.647),
			V(-1, -3.194, -2.63),
			"strideA",
			V(-1.152, -2.264, -2.4)
		),
		mesh(
			"jungle_jaguar_front_right_leg",
			V(1.843, 4.7, 2.662),
			V(1.2, -3.182, -2.64),
			"strideB",
			V(1.152, -2.264, -2.4)
		),
		mesh(
			"jungle_jaguar_hind_left_leg",
			V(2.266, 4.728, 2.678),
			V(-1, -3, 1.35),
			"strideB",
			V(-1.08, -2.354, 1.56)
		),
		mesh(
			"jungle_jaguar_hind_right_leg",
			V(2.279, 4.755, 2.694),
			V(1.2, -2.988, 1.34),
			"strideA",
			V(1.08, -2.354, 1.56)
		),
		mesh(
			"jungle_jaguar_tail",
			V(1.042, 5.846, 4.793),
			V(0, 0.254, 4.33),
			"tail",
			V(0, -1.67, 2.82)
		),
	},
}

JungleBodies.orchid_spider = {
	size = V(11.4, 8.67, 11.4),
	body = {
		mesh("orchid_spider_body", V(4.2, 3.91, 7), V(0, -1.02, 0.8)),
		mesh(
			"orchid_spider_orchid",
			V(7.042, 3.591, 7.847),
			V(0, 2.562, 1.79),
			"tail",
			V(0, 0.38, 1.84)
		),
		mesh(
			"orchid_spider_head",
			V(2.631, 3.957, 2.631),
			V(0, -2.186, -3.62),
			"head",
			V(0, -1.86, -2.48)
		),
		mesh(
			"orchid_spider_left_legs",
			V(5.09, 5.711, 10.384),
			V(-3, -1.494, -0.63),
			"skitterA",
			V(-1.28, -1.86, -1.04)
		),
		mesh(
			"orchid_spider_right_legs",
			V(5.12, 5.745, 10.445),
			V(3.2, -1.482, -0.64),
			"skitterB",
			V(1.28, -1.86, -1.04)
		),
	},
}

JungleBodies.silverback = {
	size = V(10.6, 10.37, 7.2),
	body = {
		mesh("silverback_body", V(9, 7.65, 5), V(0, 0.17, 1.1)),
		mesh("silverback_head", V(3.018, 4.618, 3.42), V(0, 2.902, -1.91), "head", V(0, 1.3, -0.9)),
		mesh(
			"silverback_left_arm",
			V(3.441, 7.398, 5.06),
			V(-3.6, -1.336, -0.92),
			"strideB",
			V(-2.88, 0.98, 0.06)
		),
		mesh(
			"silverback_right_arm",
			V(3.461, 7.442, 5.09),
			V(3.6, -1.324, -0.93),
			"strideA",
			V(2.88, 0.98, 0.06)
		),
		mesh(
			"silverback_left_leg",
			V(2.662, 4.004, 3.482),
			V(-1.4, -3.182, 1.66),
			"strideA",
			V(-1.28, -2.54, 2.3)
		),
		mesh(
			"silverback_right_leg",
			V(2.678, 4.027, 3.502),
			V(1.6, -3.17, 1.65),
			"strideB",
			V(1.28, -2.54, 2.3)
		),
	},
}

JungleBodies.swamp_lurker = {
	size = V(6.6, 9.01, 15.8),
	body = {
		mesh("swamp_lurker_body", V(5, 7.99, 5.8), V(0, 0.51, -0.2)),
		mesh(
			"swamp_lurker_skull_head",
			V(3.42, 2.907, 5.432),
			V(0, -0.838, -5.21),
			"head",
			V(0, -1.85, -3.04)
		),
		mesh(
			"swamp_lurker_jaws",
			V(3.036, 2.925, 4.25),
			V(0, -3.036, -5.62),
			"head",
			V(0, -2.33, -3.04)
		),
		mesh(
			"swamp_lurker_front_left_leg",
			V(1.832, 2.942, 3.461),
			V(-2.4, -2.854, -2.83),
			"strideA",
			V(-2.4, -2.73, -2.08)
		),
		mesh(
			"swamp_lurker_front_right_leg",
			V(1.843, 2.959, 3.482),
			V(2.4, -2.842, -2.84),
			"strideB",
			V(2.4, -2.73, -2.08)
		),
		mesh(
			"swamp_lurker_hind_left_leg",
			V(1.854, 2.977, 3.914),
			V(-2.4, -2.83, 0.95),
			"strideB",
			V(-2.4, -2.762, 1.6)
		),
		mesh(
			"swamp_lurker_hind_right_leg",
			V(1.865, 2.994, 3.937),
			V(2.4, -2.818, 0.94),
			"strideA",
			V(2.4, -2.762, 1.6)
		),
		mesh(
			"swamp_lurker_tail",
			V(3.126, 3.72, 6.877),
			V(0.4, -1.786, 4.53),
			"tail",
			V(0, -2.33, 2.4)
		),
	},
}

JungleBodies.giant_anaconda = {
	size = V(9.4, 9.86, 13),
	body = {
		mesh("giant_anaconda_body", V(9, 4.59, 7.8), V(0.2, -2.465, 1.2)),
		mesh(
			"giant_anaconda_neck",
			V(5.03, 7.696, 6.64),
			V(0, 1.117, 0.99),
			"head",
			V(0, -1.101, 1.528)
		),
		mesh(
			"giant_anaconda_head",
			V(5.06, 2.581, 4.655),
			V(0, 3.679, -2.62),
			"head",
			V(0, 2.931, -1.352)
		),
		mesh(
			"giant_anaconda_jaws",
			V(2.24, 1.904, 5.09),
			V(0, 2.161, -4.03),
			"head",
			V(0, 2.787, -1.352)
		),
		mesh(
			"giant_anaconda_tail",
			V(5.12, 2.263, 5.12),
			V(2, -3.777, 3.96),
			"tail",
			V(3.744, -3.837, 1.816)
		),
	},
}

JungleBodies.paradise_peacock = {
	size = V(18.6, 12.58, 9),
	body = {
		mesh("paradise_peacock_body", V(2.6, 5.95, 5), V(0, -1.615, -0.8)),
		mesh(
			"paradise_peacock_head",
			V(2.213, 1.881, 3.018),
			V(0, 1.627, -3.01),
			"head",
			V(0, 0.681, -2.216)
		),
		mesh(
			"paradise_peacock_crown",
			V(3.441, 2.581, 0.607),
			V(0, 3.509, -2.02),
			"head",
			V(0, 0.681, -2.216)
		),
		mesh(
			"paradise_peacock_fan",
			V(18.935, 10.903, 3.054),
			V(0, 0.971, 2.97),
			"tail",
			V(0, -2.919, 1.384)
		),
		mesh(
			"paradise_peacock_left_wing",
			V(3.891, 3.656, 0.614),
			V(-2.8, -2.417, -0.04),
			"wingL",
			V(-1.296, -2.343, -0.488)
		),
		mesh(
			"paradise_peacock_right_wing",
			V(3.914, 3.677, 0.618),
			V(3, -2.405, -0.05),
			"wingR",
			V(1.296, -2.343, -0.488)
		),
		mesh(
			"paradise_peacock_left_leg",
			V(1.45, 2.994, 2.279),
			V(-0.8, -4.773, -0.46),
			"strideA",
			V(-0.662, -4.071, -0.056)
		),
		mesh(
			"paradise_peacock_right_leg",
			V(1.459, 3.011, 2.292),
			V(0.8, -4.761, -0.47),
			"strideB",
			V(0.662, -4.071, -0.056)
		),
	},
}

JungleBodies.temple_golem = {
	size = V(11, 12.41, 6.4),
	body = {
		mesh("temple_golem_body", V(5.8, 10.03, 4.6), V(0, 1.19, 0.9)),
		mesh(
			"temple_golem_head",
			V(3.823, 5.302, 3.018),
			V(0, 2.392, -1.71),
			"head",
			V(0, 0.88, -0.5)
		),
		mesh(
			"temple_golem_left_arm",
			V(3.036, 8.086, 3.441),
			V(-4, -1.336, 0.48),
			"strideB",
			V(-3.08, 0.88, 0.9)
		),
		mesh(
			"temple_golem_right_arm",
			V(3.054, 8.134, 3.461),
			V(4, -1.324, 0.47),
			"strideA",
			V(3.08, 0.88, 0.9)
		),
		mesh(
			"temple_golem_left_leg",
			V(2.662, 2.959, 3.072),
			V(-1.4, -4.712, 0.66),
			"strideA",
			V(-1.316, -3.46, 0.9)
		),
		mesh(
			"temple_golem_right_leg",
			V(2.678, 2.977, 3.09),
			V(1.4, -4.7, 0.65),
			"strideB",
			V(1.316, -3.46, 0.9)
		),
	},
}

JungleBodies.ancient_treant = {
	size = V(11, 12.24, 6.6),
	body = {
		mesh("ancient_treant_body", V(6.2, 7.99, 4.2), V(0, -1.105, 0.4)),
		mesh(
			"ancient_treant_head",
			V(2.616, 4.276, 3.018),
			V(0, 0.437, -1.81),
			"head",
			V(0, 1.169, -0.192)
		),
		mesh(
			"ancient_treant_crown",
			V(10.322, 4.989, 3.846),
			V(0, 3.679, 1.38),
			"head",
			V(0, 2.225, 0.6)
		),
		mesh(
			"ancient_treant_left_arm",
			V(4.683, 7.095, 4.276),
			V(-3, -1.919, -0.43),
			"strideB",
			V(-1.848, 0.377, 0.6)
		),
		mesh(
			"ancient_treant_right_arm",
			V(4.71, 7.137, 4.301),
			V(3.2, -1.907, -0.44),
			"strideA",
			V(1.848, 0.377, 0.6)
		),
		mesh(
			"ancient_treant_left_leg",
			V(3.502, 4.027, 3.914),
			V(-1.4, -4.105, 0.35),
			"strideA",
			V(-0.924, -3.451, 0.864)
		),
		mesh(
			"ancient_treant_right_leg",
			V(3.522, 4.051, 3.937),
			V(1.6, -4.093, 0.34),
			"strideB",
			V(0.924, -3.451, 0.864)
		),
	},
}

JungleBodies.feathered_serpent = {
	size = V(22.6, 9.86, 15),
	body = {
		mesh("feathered_serpent_body", V(6.2, 6.97, 11), V(-0.4, -1.445, 2)),
		mesh(
			"feathered_serpent_head",
			V(3.823, 4.276, 5.03),
			V(0, 0.777, -4.41),
			"head",
			V(0, 0.433, -2.656)
		),
		mesh(
			"feathered_serpent_jaws",
			V(2.226, 1.548, 4.655),
			V(0, -0.231, -5.22),
			"head",
			V(0, 0.137, -2.656)
		),
		mesh(
			"feathered_serpent_collar",
			V(10.791, 9.172, 1.832),
			V(0, 0.461, -1.03),
			"head",
			V(0, 0.433, -2.36)
		),
		mesh(
			"feathered_serpent_left_wing",
			V(11.264, 7.485, 1.024),
			V(-5.6, -0.717, 1.16),
			"wingL",
			V(-1.184, -1.935, 0.896)
		),
		mesh(
			"feathered_serpent_right_wing",
			V(11.33, 7.529, 1.03),
			V(5.8, -0.705, 1.15),
			"wingR",
			V(1.184, -1.935, 0.896)
		),
		mesh(
			"feathered_serpent_tail",
			V(6.009, 6.516, 2.694),
			V(-2.2, -0.523, 4.54),
			"tail",
			V(-2.96, -3.119, 5.04)
		),
	},
}

JungleBodies.monkey_god = {
	size = V(11.8, 13.94, 9.6),
	body = {
		mesh("monkey_god_body", V(7.8, 9.69, 3.8), V(0, -1.955, -0.3)),
		mesh(
			"monkey_god_head",
			V(4.225, 3.933, 3.018),
			V(0, 1.627, -0.91),
			"head",
			V(0, 1.035, -0.244)
		),
		mesh(
			"monkey_god_crown",
			V(11.942, 2.925, 5.87),
			V(0, 4.529, 0.68),
			"head",
			V(0, 1.035, -0.244)
		),
		mesh("monkey_god_halo", V(12.012, 11.249, 0.611), V(0, 1.481, 1.87)),
		mesh(
			"monkey_god_left_arm",
			V(3.482, 3.656, 5.939),
			V(-3.6, -0.547, -1.94),
			"strideB",
			V(-2.448, 0.315, -0.1)
		),
		mesh(
			"monkey_god_right_arm",
			V(3.09, 13.833, 4.326),
			V(3.4, -0.195, -1.35),
			"strideA",
			V(2.448, 0.315, -0.1)
		),
		mesh(
			"monkey_god_left_leg",
			V(2.279, 4.051, 3.108),
			V(-1.2, -4.943, -0.36),
			"strideA",
			V(-1.008, -4.005, -0.1)
		),
		mesh(
			"monkey_god_right_leg",
			V(2.292, 4.074, 3.126),
			V(1.2, -4.931, -0.37),
			"strideB",
			V(1.008, -4.005, -0.1)
		),
		mesh(
			"monkey_god_tail",
			V(5.659, 4.81, 4.402),
			V(-2, -3.049, 2.62),
			"tail",
			V(0, -3.717, 1.196)
		),
	},
}

JungleBodies.jungle_titan = {
	size = V(12.6, 11.56, 16.8),
	body = {
		mesh("jungle_titan_body", V(6.6, 8.33, 6.6), V(0, 0.085, -0.1)),
		mesh(
			"jungle_titan_head",
			V(4.225, 5.986, 5.432),
			V(0, -1.093, -5.71),
			"head",
			V(0, -1.375, -3.1)
		),
		mesh(
			"jungle_titan_antlers",
			V(12.751, 6.021, 3.846),
			V(0, 2.829, -4.52),
			"head",
			V(0, 0.305, -4.06)
		),
		mesh(
			"jungle_titan_front_left_leg",
			V(2.647, 4.327, 3.461),
			V(-1.8, -3.619, -2.73),
			"strideA",
			V(-1.56, -2.575, -2.26)
		),
		mesh(
			"jungle_titan_front_right_leg",
			V(2.662, 4.352, 3.482),
			V(2, -3.607, -2.74),
			"strideB",
			V(1.56, -2.575, -2.26)
		),
		mesh(
			"jungle_titan_hind_left_leg",
			V(2.678, 4.378, 3.502),
			V(-1.8, -3.595, 1.25),
			"strideB",
			V(-1.56, -2.575, 1.82)
		),
		mesh(
			"jungle_titan_hind_right_leg",
			V(2.694, 4.403, 3.522),
			V(2, -3.583, 1.24),
			"strideA",
			V(1.56, -2.575, 1.82)
		),
		mesh(
			"jungle_titan_tail",
			V(3.96, 4.783, 6.877),
			V(0.8, -2.041, 5.03),
			"tail",
			V(0, -2.335, 3.02)
		),
	},
}

JungleBodies.jungle_god = {
	size = V(12.6, 13.77, 9.6),
	body = {
		mesh("jungle_god_body", V(5.8, 7.31, 3.8), V(0, -1.87, -1.1)),
		mesh(
			"jungle_god_head",
			V(3.823, 2.907, 2.616),
			V(0, 1.882, -2.31),
			"head",
			V(0, 0.768, -1.78)
		),
		mesh(
			"jungle_god_crown",
			V(8.298, 4.989, 1.822),
			V(0, 4.444, -1.92),
			"head",
			V(0, 0.768, -1.78)
		),
		mesh(
			"jungle_god_upper_left_arm",
			V(3.868, 6.057, 3.054),
			V(-3.4, 2.246, -1.53),
			"clawL",
			V(-2.112, 0.416, -0.724)
		),
		mesh(
			"jungle_god_upper_right_arm",
			V(3.891, 6.093, 3.072),
			V(3.4, 2.258, -1.54),
			"clawR",
			V(2.112, 0.416, -0.724)
		),
		mesh(
			"jungle_god_lower_left_arm",
			V(3.502, 4.728, 3.914),
			V(-3, -2.49, -2.35),
			"strideB",
			V(-1.76, -1.168, -1.076)
		),
		mesh(
			"jungle_god_lower_right_arm",
			V(3.937, 7.573, 3.522),
			V(3.2, -2.138, -2.16),
			"strideA",
			V(1.76, -1.168, -1.076)
		),
		mesh(
			"jungle_god_left_leg",
			V(2.709, 4.783, 3.543),
			V(-1.4, -4.506, -1.17),
			"strideA",
			V(-0.968, -3.28, -0.9)
		),
		mesh(
			"jungle_god_right_leg",
			V(2.725, 4.81, 3.563),
			V(1.4, -4.494, -1.18),
			"strideB",
			V(0.968, -3.28, -0.9)
		),
		mesh(
			"jungle_god_tail",
			V(3.162, 4.838, 5.27),
			V(-0.2, -2.442, 2.21),
			"tail",
			V(0, -3.104, 0.332)
		),
		mesh(
			"jungle_god_birds",
			V(13.356, 6.667, 8.692),
			V(0, 1.14, -0.8),
			"orbit",
			V(0, 0.24, -0.9)
		),
	},
}

return JungleBodies
