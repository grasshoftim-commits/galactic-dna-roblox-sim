--!strict
-- The creatures of the magma planet, put together from the meshes in CreatureMeshes.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new
local mesh, place = Body.mesh, Body.place
local SIDEWAYS = CFrame.Angles(0, math.rad(-90), 0) -- for tails that were modelled from left to right

local LavaBodies: { [string]: { BodyPart } } = {}

LavaBodies.spark_hedgehog = place(0.95, 0.375, {
	mesh("hedgehog_body", V(4.899, 4.453, 5.269), V(0, 0.273, 0.025)),
	mesh(
		"hedgehog_head",
		V(3.203, 2.407, 1.707),
		V(0, -0.355, -1.806),
		"head",
		V(0, -0.717, -0.953)
	),
	mesh("hedgehog_leg_fl", V(1.269, 1.3, 1.202), V(-1.044, -1.85, -1.006), "legA"),
	mesh("hedgehog_leg_fr", V(1.257, 1.293, 1.194), V(1.037, -1.852, -1.011), "legB"),
	mesh("hedgehog_leg_hl", V(1.232, 1.443, 1.334), V(-0.994, -1.757, 1.392), "legB"),
	mesh("hedgehog_leg_hr", V(1.206, 1.451, 1.334), V(1.005, -1.751, 1.392), "legA"),
})

LavaBodies.volcano_turtle = place(1.2, 0.6, {
	mesh("turtle_body", V(6.435, 5.293, 5.431), V(0, 0.354, 0.884)),
	mesh("turtle_head", V(3.274, 2.631, 2.562), V(0, 0.232, -2.325), "head", V(0, -0.163, -1.044)),
	mesh("turtle_leg_fl", V(1.954, 2.47, 2.067), V(-1.666, -1.765, -1.25), "strideA"),
	mesh("turtle_leg_fr", V(1.973, 2.472, 2.069), V(1.659, -1.764, -1.248), "strideB"),
	mesh("turtle_leg_hl", V(1.868, 2.468, 2.118), V(-1.704, -1.765, 2.544), "strideB"),
	mesh("turtle_leg_hr", V(1.886, 2.471, 2.12), V(1.706, -1.764, 2.547), "strideA"),
})

LavaBodies.ember_scorpion = place(1, 1.5, {
	mesh("scorpion_body", V(4.06, 5.198, 6.301), V(0, -0.901, -0.404)),
	mesh(
		"scorpion_claw_l",
		V(2.566, 2.919, 2.678),
		V(-2.527, -1.882, -2.506),
		"clawL",
		V(-1.7, -1.7, -1.4)
	),
	mesh(
		"scorpion_claw_r",
		V(2.566, 2.906, 2.676),
		V(2.526, -1.879, -2.5),
		"clawR",
		V(1.7, -1.7, -1.4)
	),
	mesh("scorpion_tail", V(2.42, 4.434, 5.646), V(0, 1.283, 1.022), "sting", V(0, -0.6, 2.6)),
	mesh(
		"scorpion_legs_l",
		V(2.514, 2.891, 5.046),
		V(-2.15, -1.999, 0.506),
		"skitterA",
		V(-1.4, -1.2, 0.5)
	),
	mesh(
		"scorpion_legs_r",
		V(2.455, 2.894, 5.051),
		V(2.176, -1.996, 0.505),
		"skitterB",
		V(1.4, -1.2, 0.5)
	),
})

LavaBodies.inferno_shark = place(1.2, 1.05, {
	mesh("shark_body", V(3.746, 5.486, 6.694), V(0, 0.177, 0.137)),
	mesh("shark_head", V(3.537, 2.794, 2.45), V(0, -0.357, -2.275), "head", V(0, -0.776, -1.05)),
	mesh(
		"shark_fin_l",
		V(2.619, 1.915, 1.874),
		V(-2.191, -1.957, 1.059),
		"wingL",
		V(-1.2, -1.4, 0.8)
	),
	mesh("shark_fin_r", V(2.613, 1.918, 1.87), V(2.194, -1.962, 1.056), "wingR", V(1.2, -1.4, 0.8)),
	mesh("shark_tail", V(2.911, 3.1, 3.027), V(0, 0.758, 4.414), "tail", V(0, 0.2, 2.9)),
})

LavaBodies.comet_lion = place(1.15, -0.196, {
	mesh("lion_body", V(2.796, 2.688, 4.819), V(0, -0.478, 0.337)),
	mesh("lion_head", V(6.261, 5.677, 3.382), V(0, 0.469, -1.795), "head", V(0, -0.383, -0.104)),
	mesh(
		"lion_tail",
		V(3.6, 2.855, 2.462),
		V(0, 1.692, 3.609),
		"tail",
		V(0, 0.1, 2.45),
		CFrame.Angles(math.rad(-30), 0, 0) * SIDEWAYS
	),
	mesh("lion_leg_l", V(1.726, 2.746, 2.045), V(-1.382, -1.935, -1.882), "strideA"),
	mesh("lion_leg_r", V(1.743, 2.746, 2.064), V(1.361, -1.934, -1.888), "strideB"),
	mesh("lion_legs_hind", V(4.939, 3.133, 2.861), V(0, -1.689, 1.413), "hind", V(0, -0.7, 1.4)),
})

LavaBodies.volcano_dragon = place(1.25, 1.679, {
	mesh("dragon_body", V(4.357, 6.063, 8.286), V(0, -0.817, -1.106)),
	mesh("dragon_head", V(5.861, 6.37, 3.625), V(0, 1.34, -4.063), "head", V(0, 0.385, -2.25)),
	mesh("dragon_wing_l", V(5.14, 5.108, 2.257), V(-3.43, 2.386, -1.367), "wingL", V(-1, 0, -1.4)),
	mesh("dragon_wing_r", V(5.132, 5.1, 2.28), V(3.434, 2.393, -1.358), "wingR", V(1, 0, -1.4)),
	mesh("dragon_tail", V(4.389, 3.157, 5.1), V(0, -1.169, 4.45), "tail", V(0, -1.8, 1.9)),
	mesh("dragon_leg_l", V(3.351, 4.575, 3.688), V(-1.985, -2.62, -2.76), "strideA"),
	mesh("dragon_leg_r", V(3.33, 4.557, 3.689), V(1.983, -2.631, -2.77), "strideB"),
	mesh("dragon_legs_hind", V(7.321, 3.912, 3.29), V(0, -2.987, 1.223), "hind", V(0, -1.6, 1.2)),
})

LavaBodies.ember_cerberus = place(1.1, 0.659, {
	mesh("cerberus_body", V(6.895, 3.969, 6.945), V(0, -0.374, 0.321)),
	mesh(
		"cerberus_head_l",
		V(3.238, 5.461, 3.43),
		V(-2.387, 1.05, -2.572),
		"head",
		V(0, 0.4, -0.6)
	),
	mesh("cerberus_head_m", V(3.301, 5.195, 3.588), V(0, 1.125, -2.644), "head", V(0, 0.4, -0.6)),
	mesh(
		"cerberus_head_r",
		V(3.242, 5.443, 3.467),
		V(2.385, 1.056, -2.59),
		"head",
		V(0, 0.4, -0.6)
	),
	mesh("cerberus_tail", V(2.405, 3.431, 3.5), V(0, 1.632, 5.05), "tail", V(0, 0.5, 3.3)),
	mesh(
		"cerberus_legs_front",
		V(7.578, 4.431, 3.477),
		V(0, -1.565, -2.761),
		"strideA",
		V(0, 0, -2.7)
	),
	mesh(
		"cerberus_legs_hind",
		V(7.805, 3.008, 2.158),
		V(0, -2.261, 2.468),
		"strideB",
		V(0, -1.2, 2.4)
	),
})

return LavaBodies
