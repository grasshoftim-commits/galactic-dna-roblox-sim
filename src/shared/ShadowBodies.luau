--!strict
-- The creatures of the planet Shadow. They were sculpted out of bricks by the workshop, there are no smooth
-- meshes for them. The first piece is always the trunk.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local V = Vector3.new
local mesh = Body.mesh

local ShadowBodies: { [string]: Sculpted } = {}

ShadowBodies.shadow_imp = {
	size = V(9.73, 10.13, 7.987),
	body = {
		mesh("shadow_imp_body", V(3.136, 3.25, 2.569), V(0, -1.03, -1.059)),
		mesh(
			"shadow_imp_head",
			V(5.454, 4.125, 4.521),
			V(0, 1.998, -1.733),
			"head",
			V(0, 0.495, -0.962)
		),
		mesh(
			"shadow_imp_left_arm",
			V(1.88, 6.385, 2.741),
			V(-2.242, -1.872, -1.511),
			"strideB",
			V(-1.941, 0.306, -0.962)
		),
		mesh(
			"shadow_imp_right_arm",
			V(1.88, 6.385, 2.741),
			V(2.242, -1.872, -1.511),
			"strideA",
			V(1.941, 0.306, -0.962)
		),
		mesh(
			"shadow_imp_left_leg",
			V(2.214, 3.053, 3.458),
			V(-1.026, -3.461, -1.65),
			"strideA",
			V(-0.95, -2.205, -0.962)
		),
		mesh(
			"shadow_imp_right_leg",
			V(2.214, 3.053, 3.458),
			V(1.026, -3.461, -1.65),
			"strideB",
			V(0.95, -2.205, -0.962)
		),
		mesh(
			"shadow_imp_horns",
			V(5.324, 2.13, 1.833),
			V(0, 4, -1.109),
			"head",
			V(0, 2.095, -1.312)
		),
		mesh(
			"shadow_imp_ears",
			V(6.46, 1.191, 0.975),
			V(0, 2.925, -0.8),
			"head",
			V(0, 2.095, -1.312)
		),
		mesh(
			"shadow_imp_left_wing",
			V(3.988, 3.099, 1.368),
			V(-2.717, 1.181, 0.154),
			"wingL",
			V(-1, -0.005, -0.162)
		),
		mesh(
			"shadow_imp_right_wing",
			V(3.988, 3.099, 1.368),
			V(2.717, 1.181, 0.154),
			"wingR",
			V(1, -0.005, -0.162)
		),
		mesh(
			"shadow_imp_tail",
			V(0.912, 3.107, 4.157),
			V(0, -1.687, 1.915),
			"tail",
			V(0, -2.105, 0.038)
		),
	},
}

ShadowBodies.eye_bat = {
	size = V(15.883, 9.107, 7.892),
	body = {
		mesh("eye_bat_body", V(4.3, 5.9, 4.174), V(0, 0.796, -1.859)),
		mesh(
			"eye_bat_left_wing",
			V(6.458, 4.466, 2.104),
			V(-4.515, 2.321, -0.909),
			"wingL",
			V(-1.7, 0.646, -1.472)
		),
		mesh(
			"eye_bat_right_wing",
			V(6.458, 4.466, 2.104),
			V(4.515, 2.321, -0.909),
			"wingR",
			V(1.7, 0.646, -1.472)
		),
		mesh(
			"eye_bat_left_leg",
			V(2.016, 2.425, 2.424),
			V(-0.95, -2.443, -1.973),
			"strideA",
			V(-0.9, -1.554, -1.372)
		),
		mesh(
			"eye_bat_right_leg",
			V(2.016, 2.425, 2.424),
			V(0.95, -2.443, -1.973),
			"strideB",
			V(0.9, -1.554, -1.372)
		),
		mesh(
			"eye_bat_tail",
			V(0.836, 2.296, 4.155),
			V(0, -0.328, 1.869),
			"tail",
			V(0, -0.354, 0.028)
		),
	},
}

ShadowBodies.night_cat = {
	size = V(7.445, 11.556, 13.453),
	body = {
		mesh("night_cat_body", V(3.17, 2.884, 6.997), V(0, -0.723, 0.248)),
		mesh(
			"night_cat_head",
			V(5.27, 4.318, 5.942),
			V(0, 0.936, -3.755),
			"head",
			V(0, -0.193, -1.814)
		),
		mesh(
			"night_cat_jaws",
			V(1.824, 1.159, 2.153),
			V(0, 0.178, -4.95),
			"head",
			V(0, 1.522, -2.524)
		),
		mesh(
			"night_cat_front_left_leg",
			V(1.93, 5.464, 3.355),
			V(-1.242, -3.031, -1.97),
			"strideA",
			V(-1.242, -1.028, -1.628)
		),
		mesh(
			"night_cat_front_right_leg",
			V(1.93, 5.464, 3.355),
			V(1.242, -3.031, -1.97),
			"strideB",
			V(1.242, -1.028, -1.628)
		),
		mesh(
			"night_cat_hind_left_leg",
			V(1.93, 5.637, 2.944),
			V(-1.242, -2.945, 2.606),
			"strideB",
			V(-1.242, -1.028, 2.65)
		),
		mesh(
			"night_cat_hind_right_leg",
			V(1.93, 5.637, 2.944),
			V(1.242, -2.945, 2.606),
			"strideA",
			V(1.242, -1.028, 2.65)
		),
		mesh(
			"night_cat_ears",
			V(3.379, 2.01, 0.698),
			V(0, 3.553, -3.85),
			"head",
			V(0, 1.522, -3.996)
		),
		mesh(
			"night_cat_tail",
			V(3.279, 6.376, 2.604),
			V(-1.755, 2.59, 4.42),
			"tail",
			V(-0.5, -0.278, 3.404)
		),
		mesh(
			"night_cat_second_tail",
			V(3.609, 5.76, 3.591),
			V(1.918, 2.245, 4.931),
			"tail",
			V(0.5, -0.278, 3.404)
		),
	},
}

ShadowBodies.lantern_ghost = {
	size = V(9.111, 12.995, 10.924),
	body = {
		mesh("lantern_ghost_body", V(5.3, 7.4, 4.603), V(0, -2.798, -0.638)),
		mesh(
			"lantern_ghost_head",
			V(5.181, 6.336, 5.397),
			V(0, 3.33, -0.987),
			"head",
			V(0, 0.703, -0.838)
		),
		mesh(
			"lantern_ghost_left_arm",
			V(1.888, 4.216, 5.048),
			V(-2.547, -0.473, -2.449),
			"strideB",
			V(-2.241, 0.5, -0.838)
		),
		mesh(
			"lantern_ghost_right_arm",
			V(2.885, 4.644, 4.228),
			V(3.113, -0.687, -2.039),
			"strideA",
			V(2.241, 0.5, -0.838)
		),
		mesh(
			"lantern_ghost_tail",
			V(3, 2.317, 5.137),
			V(0, -3.956, 2.894),
			"tail",
			V(0, -3.998, 0.762)
		),
		mesh(
			"lantern_ghost_wisps",
			V(8.461, 2.72, 7.389),
			V(0, -1.258, 0.277),
			"orbit",
			V(0, -2.198, -0.838)
		),
	},
}

ShadowBodies.plague_crow = {
	size = V(15.8, 12.177, 10.617),
	body = {
		mesh("plague_crow_body", V(3.456, 4.801, 4.778), V(0, -1.457, 1.152)),
		mesh(
			"plague_crow_head",
			V(4.073, 4.652, 6.805),
			V(0, 1.277, -1.906),
			"head",
			V(0, -0.094, 0.285)
		),
		mesh(
			"plague_crow_jaws",
			V(1.16, 0.438, 2.185),
			V(0, 1.353, -2.625),
			"head",
			V(0, 2.114, 0.346)
		),
		mesh(
			"plague_crow_left_wing",
			V(6.9, 3.626, 3.487),
			V(-4.45, -0.473, 2.198),
			"wingL",
			V(-1.36, -0.586, 0.941)
		),
		mesh(
			"plague_crow_right_wing",
			V(6.9, 3.626, 3.487),
			V(4.45, -0.473, 2.198),
			"wingR",
			V(1.36, -0.586, 0.941)
		),
		mesh(
			"plague_crow_left_leg",
			V(2.399, 4.109, 2.884),
			V(-0.9, -4.034, 1.014),
			"strideA",
			V(-0.9, -2.506, 1.491)
		),
		mesh(
			"plague_crow_right_leg",
			V(2.399, 4.109, 2.884),
			V(0.9, -4.034, 1.014),
			"strideB",
			V(0.9, -2.506, 1.491)
		),
		mesh(
			"plague_crow_tail",
			V(2.903, 2.625, 3.348),
			V(0, -3.28, 3.634),
			"tail",
			V(0, -2.581, 2.568)
		),
		mesh(
			"plague_crow_hat",
			V(5.075, 2.931, 4.821),
			V(0, 4.623, -0.959),
			"head",
			V(0, 0.914, -0.359)
		),
	},
}

ShadowBodies.bone_hound = {
	size = V(4.261, 11.844, 14.341),
	body = {
		mesh("bone_hound_body", V(4.2, 3.848, 7.846), V(0, 0.102, 1.292)),
		mesh(
			"bone_hound_head",
			V(3.954, 5.288, 7.566),
			V(0, 2.534, -3.388),
			"head",
			V(0, 0.593, -1.313)
		),
		mesh(
			"bone_hound_jaws",
			V(1.838, 1.18, 3.159),
			V(0, 0.431, -5.188),
			"head",
			V(0, 1.678, -2.371)
		),
		mesh(
			"bone_hound_front_left_leg",
			V(1.561, 6.877, 2.857),
			V(-1.35, -2.473, -1.321),
			"strideA",
			V(-1.35, 0.078, -1.097)
		),
		mesh(
			"bone_hound_front_right_leg",
			V(1.561, 6.877, 2.857),
			V(1.35, -2.473, -1.321),
			"strideB",
			V(1.35, 0.078, -1.097)
		),
		mesh(
			"bone_hound_hind_left_leg",
			V(1.561, 6.967, 2.615),
			V(-1.35, -2.428, 3.788),
			"strideB",
			V(-1.35, 0.078, 3.871)
		),
		mesh(
			"bone_hound_hind_right_leg",
			V(1.561, 6.967, 2.615),
			V(1.35, -2.428, 3.788),
			"strideA",
			V(1.35, 0.078, 3.871)
		),
		mesh(
			"bone_hound_tail",
			V(1.6, 5.613, 2.423),
			V(0, 3.116, 5.959),
			"tail",
			V(0, 0.578, 4.995)
		),
		mesh(
			"bone_hound_ears",
			V(3.054, 1.596, 0.632),
			V(0, 3.392, -3.573),
			"head",
			V(0, 1.678, -3.705)
		),
	},
}

ShadowBodies.shade_weaver = {
	size = V(12.776, 8.56, 13.62),
	body = {
		mesh("shade_weaver_body", V(4.56, 5.108, 7.137), V(0, 1.166, 0.622)),
		mesh(
			"shade_weaver_head",
			V(3.8, 5.6, 3.116),
			V(0, -0.08, -3.908),
			"head",
			V(0, -0.28, -2.71)
		),
		mesh(
			"shade_weaver_front_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, 0, -4.419),
			"skitterA",
			V(-1.3, -0.38, -2.41)
		),
		mesh(
			"shade_weaver_front_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, 0, -4.419),
			"skitterB",
			V(1.3, -0.38, -2.41)
		),
		mesh(
			"shade_weaver_second_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, 0, -2.052),
			"skitterB",
			V(-1.3, -0.38, -1.51)
		),
		mesh(
			"shade_weaver_second_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, 0, -2.052),
			"skitterA",
			V(1.3, -0.38, -1.51)
		),
		mesh(
			"shade_weaver_third_left_leg",
			V(5.469, 8.56, 1.971),
			V(-3.653, 0, -0.068),
			"skitterA",
			V(-1.3, -0.38, -0.61)
		),
		mesh(
			"shade_weaver_third_right_leg",
			V(5.469, 8.56, 1.971),
			V(3.653, 0, -0.068),
			"skitterB",
			V(1.3, -0.38, -0.61)
		),
		mesh(
			"shade_weaver_rear_left_leg",
			V(5.092, 8.56, 4.781),
			V(-3.418, 0, 2.299),
			"skitterB",
			V(-1.3, -0.38, 0.29)
		),
		mesh(
			"shade_weaver_rear_right_leg",
			V(5.092, 8.56, 4.781),
			V(3.418, 0, 2.299),
			"skitterA",
			V(1.3, -0.38, 0.29)
		),
		mesh(
			"shade_weaver_threads",
			V(3.24, 4.072, 3.076),
			V(0, -1.544, 5.272),
			"tail",
			V(0, 0.42, 3.79)
		),
	},
}

ShadowBodies.wraith = {
	size = V(10.132, 12.4, 14.451),
	body = {
		mesh("wraith_body", V(5.313, 8.6, 5.014), V(0, -1.9, -0.557)),
		mesh("wraith_head", V(4.263, 4.88, 5.7), V(0, 3.76, -0.525), "head", V(0, 2.3, -0.675)),
		mesh(
			"wraith_left_arm",
			V(2.53, 6.466, 7.876),
			V(-2.865, 0.502, -3.287),
			"strideB",
			V(-2.396, 2.055, -0.675)
		),
		mesh(
			"wraith_right_arm",
			V(2.53, 6.466, 7.876),
			V(2.865, 0.502, -3.287),
			"strideA",
			V(2.396, 2.055, -0.675)
		),
		mesh("wraith_tail", V(3.2, 2.211, 6.833), V(0, -3.308, 3.809), "tail", V(0, -3.3, 0.825)),
		mesh(
			"wraith_souls",
			V(10.132, 3.008, 10.132),
			V(0, 0.321, -0.675),
			"orbit",
			V(0, -0.7, -0.675)
		),
	},
}

ShadowBodies.shadow_stag = {
	size = V(6.24, 17.55, 14.125),
	body = {
		mesh("shadow_stag_body", V(2.808, 3.783, 8.213), V(0, -1.371, 0.656)),
		mesh(
			"shadow_stag_head",
			V(3.72, 5.408, 6.243),
			V(0, 0.503, -3.941),
			"head",
			V(0, -1.29, -1.859)
		),
		mesh(
			"shadow_stag_jaws",
			V(1.414, 0.867, 2.436),
			V(0, 0.319, -5.31),
			"head",
			V(0, 1.425, -3.069)
		),
		mesh(
			"shadow_stag_front_left_leg",
			V(1.626, 7.686, 2.444),
			V(-1.196, -4.932, -1.599),
			"strideA",
			V(-1.196, -2.075, -1.637)
		),
		mesh(
			"shadow_stag_front_right_leg",
			V(1.626, 7.686, 2.444),
			V(1.196, -4.932, -1.599),
			"strideB",
			V(1.196, -2.075, -1.637)
		),
		mesh(
			"shadow_stag_hind_left_leg",
			V(1.626, 7.767, 2.78),
			V(-1.196, -4.892, 3.37),
			"strideB",
			V(-1.196, -2.075, 3.469)
		),
		mesh(
			"shadow_stag_hind_right_leg",
			V(1.626, 7.767, 2.78),
			V(1.196, -4.892, 3.37),
			"strideA",
			V(1.196, -2.075, 3.469)
		),
		mesh(
			"shadow_stag_tail",
			V(1.6, 2.33, 2.786),
			V(0, -0.272, 5.67),
			"tail",
			V(0, -1.175, 4.527)
		),
		mesh(
			"shadow_stag_antlers",
			V(6.24, 6.544, 1.116),
			V(0, 5.503, -3.915),
			"head",
			V(0, 1.425, -4.173)
		),
		mesh(
			"shadow_stag_ears",
			V(4.104, 0.716, 0.586),
			V(0, 1.923, -3.866),
			"head",
			V(0, 1.425, -4.173)
		),
	},
}

ShadowBodies.mirror_knight = {
	size = V(10.893, 13.743, 13.447),
	body = {
		mesh("mirror_knight_body", V(4.312, 5.48, 3.647), V(0, -1.196, 1.168)),
		mesh(
			"mirror_knight_head",
			V(5.906, 5.931, 3.556),
			V(0, 3.906, 0.778),
			"head",
			V(0, 1.444, 1.261)
		),
		mesh(
			"mirror_knight_left_arm",
			V(2.948, 8.107, 4.686),
			V(-3.11, -0.658, 0.568),
			"strideB",
			V(-2.64, 1.178, 1.261)
		),
		mesh(
			"mirror_knight_right_arm",
			V(2.948, 6.932, 5.704),
			V(3.11, -0.07, 0.058),
			"strideA",
			V(2.64, 1.178, 1.261)
		),
		mesh(
			"mirror_knight_left_leg",
			V(2.758, 4.87, 3.141),
			V(-1.188, -4.436, 1.017),
			"strideA",
			V(-1.1, -2.356, 1.261)
		),
		mesh(
			"mirror_knight_right_leg",
			V(2.758, 4.87, 3.141),
			V(1.188, -4.436, 1.017),
			"strideB",
			V(1.1, -2.356, 1.261)
		),
		mesh(
			"mirror_knight_shards",
			V(10.389, 2.726, 9.962),
			V(0.042, 0.199, 1.742),
			"orbit",
			V(0, -0.856, 1.261)
		),
	},
}

ShadowBodies.void_worm = {
	size = V(10.504, 12.387, 21.732),
	body = {
		mesh("void_worm_body", V(5.775, 4.785, 17.662), V(0, -3.801, 2.035)),
		mesh(
			"void_worm_neck",
			V(5.8, 8.455, 4.835),
			V(0, -1.418, -6.828),
			"head",
			V(0, -4.544, -6.034)
		),
		mesh(
			"void_worm_maw",
			V(7.206, 7.049, 4.207),
			V(0, 2.669, -8.763),
			"head",
			V(0, 1.956, -7.534)
		),
		mesh(
			"void_worm_stones",
			V(10.504, 1.95, 9.99),
			V(0, 0.931, -3.696),
			"orbit",
			V(0, 0.456, -4.134)
		),
	},
}

ShadowBodies.nightmare = {
	size = V(4.921, 13.305, 16.493),
	body = {
		mesh("nightmare_body", V(4.921, 3.659, 8.629), V(0, 0.582, -0.165)),
		mesh(
			"nightmare_head",
			V(3.136, 4.878, 6.618),
			V(0, 2.239, -4.938),
			"head",
			V(0, 0.878, -2.83)
		),
		mesh(
			"nightmare_jaws",
			V(1.573, 0.846, 2.789),
			V(0, 2.458, -6.508),
			"head",
			V(0, 3.548, -4.13)
		),
		mesh(
			"nightmare_front_left_leg",
			V(1.916, 7.584, 2.787),
			V(-1.334, -2.861, -2.58),
			"strideA",
			V(-1.334, -0.053, -2.596)
		),
		mesh(
			"nightmare_front_right_leg",
			V(1.916, 7.584, 2.787),
			V(1.334, -2.861, -2.58),
			"strideB",
			V(1.334, -0.053, -2.596)
		),
		mesh(
			"nightmare_hind_left_leg",
			V(1.916, 7.711, 3.066),
			V(-1.334, -2.797, 2.712),
			"strideB",
			V(-1.334, -0.053, 2.786)
		),
		mesh(
			"nightmare_hind_right_leg",
			V(1.916, 7.711, 3.066),
			V(1.334, -2.797, 2.712),
			"strideA",
			V(1.334, -0.053, 2.786)
		),
		mesh(
			"nightmare_tail",
			V(2.4, 3.494, 4.438),
			V(0, -0.112, 6.028),
			"tail",
			V(0, 0.748, 4.012)
		),
		mesh(
			"nightmare_ears",
			V(2.426, 1.355, 0.502),
			V(0, 4.957, -5.083),
			"head",
			V(0, 3.548, -5.188)
		),
		mesh("nightmare_mane", V(0.7, 5.235, 6.8), V(0, 3.33, -3.688), "head", V(0, 1.148, -2.988)),
		mesh(
			"nightmare_horn",
			V(0.506, 2.434, 1.759),
			V(0, 5.435, -6.608),
			"head",
			V(0, 3.548, -5.188)
		),
	},
}

ShadowBodies.shadow_demon = {
	size = V(14.515, 13.446, 10.466),
	body = {
		mesh("shadow_demon_body", V(5.488, 5.24, 3.847), V(0, -0.013, -1.81)),
		mesh(
			"shadow_demon_head",
			V(4.091, 5.008, 3.906),
			V(0, 4.148, -3.28),
			"head",
			V(0, 2.377, -1.923)
		),
		mesh(
			"shadow_demon_jaws",
			V(2.223, 1.32, 2.019),
			V(0, 2.434, -3.817),
			"head",
			V(0, 3.652, -1.543)
		),
		mesh(
			"shadow_demon_left_arm",
			V(3.304, 10.561, 4.832),
			V(-3.874, -0.857, -2.028),
			"strideB",
			V(-3.35, 2.062, -1.453)
		),
		mesh(
			"shadow_demon_right_arm",
			V(3.304, 10.561, 4.832),
			V(3.874, -0.857, -2.028),
			"strideA",
			V(3.35, 2.062, -1.453)
		),
		mesh(
			"shadow_demon_left_leg",
			V(2.981, 4.946, 4.669),
			V(-1.35, -4.224, -2.405),
			"strideA",
			V(-1.25, -2.123, -1.453)
		),
		mesh(
			"shadow_demon_right_leg",
			V(2.981, 4.946, 4.669),
			V(1.35, -4.224, -2.405),
			"strideB",
			V(1.25, -2.123, -1.453)
		),
		mesh(
			"shadow_demon_horns",
			V(7.747, 2.736, 1.672),
			V(0, 5.355, -2.912),
			"head",
			V(0, 3.652, -2.923)
		),
		mesh(
			"shadow_demon_left_wing",
			V(6.295, 5.073, 2.085),
			V(-3.906, 3.409, 0.28),
			"wingL",
			V(-1.2, 1.477, -0.253)
		),
		mesh(
			"shadow_demon_right_wing",
			V(6.295, 5.073, 2.085),
			V(3.906, 3.409, 0.28),
			"wingR",
			V(1.2, 1.477, -0.253)
		),
		mesh(
			"shadow_demon_tail",
			V(1.33, 3.05, 5.822),
			V(0, -2.448, 2.322),
			"tail",
			V(0, -2.123, -0.253)
		),
	},
}

ShadowBodies.rune_gargoyle = {
	size = V(15.188, 12.367, 16.644),
	body = {
		mesh("rune_gargoyle_body", V(3.98, 4.766, 7.972), V(0, -0.268, -0.538)),
		mesh(
			"rune_gargoyle_head",
			V(4.227, 5.404, 6.896),
			V(0, 1.238, -4.874),
			"head",
			V(0, -0.141, -2.831)
		),
		mesh(
			"rune_gargoyle_jaws",
			V(2.297, 1.371, 2.39),
			V(0, 1.093, -6.583),
			"head",
			V(0, 2.417, -4.075)
		),
		mesh(
			"rune_gargoyle_front_left_leg",
			V(2.839, 5.818, 5.173),
			V(-1.61, -3.249, -3.361),
			"strideA",
			V(-1.61, -1.148, -2.621)
		),
		mesh(
			"rune_gargoyle_front_right_leg",
			V(2.839, 5.818, 5.173),
			V(1.61, -3.249, -3.361),
			"strideB",
			V(1.61, -1.148, -2.621)
		),
		mesh(
			"rune_gargoyle_hind_left_leg",
			V(2.839, 6.129, 4.854),
			V(-1.61, -3.094, 1.838),
			"strideB",
			V(-1.61, -1.148, 2.209)
		),
		mesh(
			"rune_gargoyle_hind_right_leg",
			V(2.839, 6.129, 4.854),
			V(1.61, -3.094, 1.838),
			"strideA",
			V(1.61, -1.148, 2.209)
		),
		mesh(
			"rune_gargoyle_tail",
			V(1.33, 2.913, 5.579),
			V(0, -0.766, 5.533),
			"tail",
			V(0, -0.783, 3.099)
		),
		mesh(
			"rune_gargoyle_horns",
			V(4.13, 2.967, 1.459),
			V(0, 4.7, -5.363),
			"head",
			V(0, 2.417, -5.501)
		),
		mesh(
			"rune_gargoyle_ears",
			V(5.007, 0.923, 0.755),
			V(0, 3.06, -5.104),
			"head",
			V(0, 2.417, -5.501)
		),
		mesh(
			"rune_gargoyle_left_wing",
			V(6.572, 5.661, 2.267),
			V(-4.069, 2.743, -0.479),
			"wingL",
			V(-1.3, 0.617, -1.001)
		),
		mesh(
			"rune_gargoyle_right_wing",
			V(6.572, 5.661, 2.267),
			V(4.069, 2.743, -0.479),
			"wingR",
			V(1.3, 0.617, -1.001)
		),
	},
}

ShadowBodies.soul_reaper = {
	size = V(11.447, 14.855, 14.623),
	body = {
		mesh("soul_reaper_body", V(7, 11.3, 5.482), V(0, -1.777, 1.733)),
		mesh(
			"soul_reaper_head",
			V(4.415, 4.425, 5.51),
			V(0, 3.242, 1.668),
			"head",
			V(0, 1.973, 1.588)
		),
		mesh(
			"soul_reaper_left_arm",
			V(2.654, 4.814, 7.845),
			V(-3.037, 1.185, -0.843),
			"strideB",
			V(-2.613, 1.693, 1.588)
		),
		mesh(
			"soul_reaper_right_arm",
			V(3.069, 4.489, 8.139),
			V(3.244, 1.348, -0.99),
			"strideA",
			V(2.613, 1.693, 1.588)
		),
		mesh(
			"soul_reaper_crown",
			V(3.534, 2.088, 3.409),
			V(0, 5.931, 0.964),
			"head",
			V(0, 3.495, 1.088)
		),
		mesh(
			"soul_reaper_cape",
			V(4.856, 7.605, 1.898),
			V(0, -1.825, 3.689),
			"tail",
			V(0, 1.873, 2.888)
		),
		mesh(
			"soul_reaper_souls",
			V(11.447, 3.296, 11.447),
			V(0, -0.825, 1.588),
			"orbit",
			V(0, -1.927, 1.588)
		),
	},
}

ShadowBodies.void_dragon = {
	size = V(19.137, 12.44, 21.688),
	body = {
		mesh("void_dragon_body", V(3.564, 5.046, 8.711), V(0, -0.018, -1.125)),
		mesh(
			"void_dragon_head",
			V(5.44, 7.235, 8.395),
			V(0, 2.419, -6.646),
			"head",
			V(0, 0, -3.754)
		),
		mesh(
			"void_dragon_jaws",
			V(2.31, 1.344, 3.568),
			V(0, 1.765, -8.491),
			"head",
			V(0, 3.18, -5.34)
		),
		mesh(
			"void_dragon_front_left_leg",
			V(2.782, 6.032, 5.088),
			V(-1.518, -3.18, -4.237),
			"strideA",
			V(-1.518, -0.995, -3.52)
		),
		mesh(
			"void_dragon_front_right_leg",
			V(2.782, 6.032, 5.088),
			V(1.518, -3.18, -4.237),
			"strideB",
			V(1.518, -0.995, -3.52)
		),
		mesh(
			"void_dragon_hind_left_leg",
			V(2.782, 6.33, 4.742),
			V(-1.518, -3.031, 1.515),
			"strideB",
			V(-1.518, -0.995, 1.862)
		),
		mesh(
			"void_dragon_hind_right_leg",
			V(2.782, 6.33, 4.742),
			V(1.518, -3.031, 1.515),
			"strideA",
			V(1.518, -0.995, 1.862)
		),
		mesh(
			"void_dragon_tail",
			V(2, 3.753, 8.682),
			V(0, -0.91, 6.503),
			"tail",
			V(0, -0.72, 2.788)
		),
		mesh(
			"void_dragon_horns",
			V(4.193, 2.284, 3.956),
			V(0, 5.078, -4.63),
			"head",
			V(0, 3.18, -6.812)
		),
		mesh(
			"void_dragon_left_wing",
			V(8.719, 5.531, 2.762),
			V(-4.979, 2.837, -1.676),
			"wingL",
			V(-1.155, 0.8, -2.467)
		),
		mesh(
			"void_dragon_right_wing",
			V(8.719, 5.531, 2.762),
			V(4.979, 2.837, -1.676),
			"wingR",
			V(1.155, 0.8, -2.467)
		),
	},
}

ShadowBodies.shadow_king = {
	size = V(12.171, 16, 12.566),
	body = {
		mesh("shadow_king_body", V(6.085, 9.1, 5.884), V(0, -3.45, -0.033)),
		mesh(
			"shadow_king_head",
			V(4.184, 3.559, 3.585),
			V(0, 2.248, -0.661),
			"head",
			V(0, 1, -0.063)
		),
		mesh(
			"shadow_king_left_arm",
			V(3.249, 6.534, 6.151),
			V(-3.467, -0.246, -1.328),
			"strideB",
			V(-2.951, 0.699, -0.063)
		),
		mesh(
			"shadow_king_right_arm",
			V(3.249, 4.866, 7.297),
			V(3.467, 0.589, -1.901),
			"strideA",
			V(2.951, 0.699, -0.063)
		),
		mesh(
			"shadow_king_crown",
			V(3.57, 2.668, 3.464),
			V(0, 5.031, -0.56),
			"head",
			V(0, 2.45, -0.463)
		),
		mesh("shadow_king_eclipse", V(9.699, 11.2, 1.217), V(0, 2.4, 1.478)),
		mesh(
			"shadow_king_cape",
			V(5.996, 8.104, 1.899),
			V(0, -3.048, 2.137),
			"tail",
			V(0, 0.9, 1.337)
		),
		mesh(
			"shadow_king_shards",
			V(12.071, 3.076, 11.576),
			V(0.05, -0.826, 0.495),
			"orbit",
			V(0, -2, -0.063)
		),
	},
}

ShadowBodies.abyss_lord = {
	size = V(15.284, 15.518, 12.851),
	body = {
		mesh("abyss_lord_body", V(5.096, 6.191, 4.267), V(0, -1.155, -0.149)),
		mesh(
			"abyss_lord_head",
			V(4.772, 4.37, 4.218),
			V(0, 2.864, -1.3),
			"head",
			V(0, 1.841, -0.101)
		),
		mesh(
			"abyss_lord_jaws",
			V(3.059, 1.902, 2.298),
			V(0, 2.055, -1.815),
			"head",
			V(0, 3.329, 0.809)
		),
		mesh(
			"abyss_lord_left_arm",
			V(3.331, 7.002, 7.449),
			V(-3.623, 0.427, -1.97),
			"strideB",
			V(-3.095, 1.547, -0.101)
		),
		mesh(
			"abyss_lord_right_arm",
			V(3.331, 6.438, 8.18),
			V(3.623, 0.709, -2.336),
			"strideA",
			V(3.095, 1.547, -0.101)
		),
		mesh(
			"abyss_lord_crown",
			V(4.161, 2.52, 4.115),
			V(0, 5.831, -0.951),
			"head",
			V(0, 3.329, -0.801)
		),
		mesh(
			"abyss_lord_lure",
			V(1.2, 3.03, 4.093),
			V(0, 6.244, -2.174),
			"head",
			V(0, 3.329, -0.801)
		),
		mesh(
			"abyss_lord_fins",
			V(7.508, 1.52, 0.734),
			V(0, 3.881, -0.556),
			"head",
			V(0, 3.329, -0.801)
		),
		mesh(
			"abyss_lord_front_left_tentacle",
			V(5.255, 5.25, 6.086),
			V(-3.076, -5.098, -3.285),
			"strideA",
			V(-1.3, -3.459, -1.201)
		),
		mesh(
			"abyss_lord_front_right_tentacle",
			V(5.255, 5.25, 6.086),
			V(3.076, -5.098, -3.285),
			"strideB",
			V(1.3, -3.459, -1.201)
		),
		mesh(
			"abyss_lord_side_left_tentacle",
			V(6.466, 5.062, 2.115),
			V(-4.409, -5.155, 0.148),
			"skitterB",
			V(-1.9, -3.459, 0.099)
		),
		mesh(
			"abyss_lord_side_right_tentacle",
			V(6.466, 5.062, 2.115),
			V(4.409, -5.155, 0.148),
			"skitterA",
			V(1.9, -3.459, 0.099)
		),
		mesh(
			"abyss_lord_hind_left_tentacle",
			V(4.999, 5.233, 6.073),
			V(-2.936, -5.101, 3.389),
			"strideB",
			V(-1.3, -3.459, 1.299)
		),
		mesh(
			"abyss_lord_hind_right_tentacle",
			V(4.999, 5.233, 6.073),
			V(2.936, -5.101, 3.389),
			"strideA",
			V(1.3, -3.459, 1.299)
		),
		mesh(
			"abyss_lord_mantle",
			V(6, 6.921, 1.796),
			V(0, -0.328, 1.736),
			"tail",
			V(0, 1.241, 1.099)
		),
		mesh(
			"abyss_lord_pearls",
			V(11.592, 2, 10.039),
			V(0, -0.359, 1.399),
			"orbit",
			V(0, -0.759, -0.101)
		),
	},
}

return ShadowBodies
