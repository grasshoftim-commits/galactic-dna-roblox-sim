--!strict
-- The creatures of the magma planet: blocky toys put together from the meshes in CreatureMeshes.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new
local mesh, place = Body.mesh, Body.place

local LavaBodies: { [string]: { BodyPart } } = {}

LavaBodies.spark_hedgehog = place(0.92, 0.25, {
	mesh("hedgehog_body", V(5, 4.203, 4.459), V(0, 0.34, 0.58)),
	mesh("hedgehog_head", V(3.366, 3.093, 1.606), V(0, -0.05, -2.01), "head", V(0, -0.4, -1.2)),
	mesh("hedgehog_leg_fl", V(0.792, 0.892, 0.971), V(-1.2, -2, -0.63), "legA"),
	mesh("hedgehog_leg_fr", V(0.784, 0.89, 0.966), V(1.2, -2, -0.63), "legB"),
	mesh("hedgehog_leg_hl", V(0.786, 0.887, 1.017), V(-1.2, -1.99, 1.8), "legB"),
	mesh("hedgehog_leg_hr", V(0.784, 0.885, 1.014), V(1.2, -1.99, 1.8), "legA"),
})

LavaBodies.volcano_turtle = place(1.2, 0.05, {
	mesh("turtle_body", V(4.948, 4.058, 5.151), V(0, 0.51, 0.92)),
	mesh("turtle_head", V(3.034, 2.381, 2.128), V(0, -0.2, -2.44), "head", V(0, -0.4, -1.4)),
	mesh("turtle_leg_fl", V(1.298, 1.534, 1.404), V(-1.58, -1.77, -1.01), "strideA"),
	mesh("turtle_leg_fr", V(1.286, 1.535, 1.412), V(1.58, -1.77, -1.01), "strideB"),
	mesh("turtle_leg_hl", V(1.3, 1.535, 1.335), V(-1.58, -1.77, 2.6), "strideB"),
	mesh("turtle_leg_hr", V(1.298, 1.532, 1.336), V(1.58, -1.77, 2.6), "strideA"),
})

LavaBodies.ember_scorpion = place(1, 1.07, {
	mesh("scorpion_body", V(3.253, 2.511, 5.907), V(0, -0.93, -0.02)),
	mesh("scorpion_eyes", V(2.525, 0.928, 0.322), V(0, -0.75, -2.85)),
	mesh(
		"scorpion_claw_l",
		V(2.048, 2.376, 2.596),
		V(-2.52, -1.88, -2.7),
		"clawL",
		V(-1.5, -1.7, -1.7)
	),
	mesh(
		"scorpion_claw_r",
		V(2.037, 2.365, 2.597),
		V(2.53, -1.88, -2.7),
		"clawR",
		V(1.5, -1.7, -1.7)
	),
	mesh("scorpion_tail", V(1.788, 3.966, 5.135), V(0, 1.08, 1.43), "sting", V(0, -0.6, 2.6)),
	mesh(
		"scorpion_legs_l",
		V(1.845, 1.739, 3.992),
		V(-2.05, -1.66, 0.93),
		"skitterA",
		V(-1.4, -1.2, 0.9)
	),
	mesh(
		"scorpion_legs_r",
		V(1.847, 1.736, 3.992),
		V(2.04, -1.67, 0.93),
		"skitterB",
		V(1.4, -1.2, 0.9)
	),
})

LavaBodies.inferno_shark = place(1.2, 1.07, {
	mesh("shark_body", V(4.086, 6.776, 5.385), V(0, 0, 0.74)),
	mesh("shark_head", V(4.185, 4.009, 3.32), V(0, -0.51, -2.34), "head", V(0, -0.5, -0.9)),
	mesh(
		"shark_fin_l",
		V(2.947, 1.65, 1.515),
		V(-2.53, -1.73, -1.48),
		"wingL",
		V(-1.6, -1.3, -1.5)
	),
	mesh("shark_fin_r", V(2.611, 1.619, 1.509), V(2.69, -1.74, -1.48), "wingR", V(1.6, -1.3, -1.5)),
	mesh("shark_tail", V(4.989, 3.935, 1.014), V(0, -0.08, 3.49), "tail", V(0, -0.3, 2.9)),
})

LavaBodies.comet_lion = place(1.1, 0.12, {
	mesh("lion_body", V(2.803, 2.794, 5.131), V(0, -1.37, 0.77)),
	mesh("lion_head", V(7, 6.395, 3.092), V(0, 0.55, -2.5), "head", V(0, -0.6, -1.2)),
	mesh("lion_tail", V(5.956, 3.158, 1.761), V(0, 0.3, 3.16), "tail", V(0, -0.9, 2.6)),
	mesh("lion_leg_l", V(1.632, 2.342, 1.884), V(-1.02, -2.57, -1.55), "strideA"),
	mesh("lion_leg_r", V(1.668, 2.34, 1.893), V(1.02, -2.57, -1.55), "strideB"),
	mesh("lion_legs_hind", V(3.584, 2.044, 1.841), V(0, -2.7, 2.59), "hind", V(0, -1.8, 2.6)),
})

LavaBodies.volcano_dragon = place(1.25, 1.75, {
	mesh("dragon_body", V(3.456, 4.815, 8.295), V(0, -1.72, -0.34)),
	mesh("dragon_head", V(7.439, 5.079, 3.646), V(0, 1.4, -4.16), "head", V(0, -0.4, -2.8)),
	mesh(
		"dragon_wing_l",
		V(5.78, 5.773, 4.715),
		V(-3.11, 2.11, -0.55),
		"wingL",
		V(-0.8, -0.4, -0.6)
	),
	mesh(
		"dragon_wing_r",
		V(5.761, 5.781, 4.711),
		V(3.11, 2.11, -0.55),
		"wingR",
		V(0.8, -0.4, -0.6)
	),
	mesh("dragon_tail", V(6.857, 3.311, 4.779), V(0, -2.23, 3.6), "tail", V(0, -2.4, 2)),
	mesh("dragon_leg_l", V(2.188, 3.323, 2.497), V(-1.85, -3.33, -2.76), "strideA"),
	mesh("dragon_leg_r", V(2.169, 3.329, 2.492), V(1.85, -3.33, -2.76), "strideB"),
	mesh("dragon_legs_hind", V(5.823, 3.39, 2.399), V(0, -3.3, 0.83), "hind", V(0, -2, 0.8)),
})

LavaBodies.ember_cerberus = place(1.1, 0.06, {
	mesh("cerberus_body", V(6.986, 4.869, 3.906), V(0, 0.8, 1.97)),
	mesh("cerberus_head_l", V(2.866, 4.553, 3.995), V(-3.05, 0.86, -1.96), "head", V(0, 0.4, 0)),
	mesh("cerberus_head_m", V(3.269, 3.942, 3.996), V(0, 1.18, -1.97), "head", V(0, 0.4, 0)),
	mesh("cerberus_head_r", V(2.941, 4.538, 3.983), V(3.05, 0.87, -1.97), "head", V(0, 0.4, 0)),
	mesh("cerberus_tail", V(6.452, 2.014, 1.831), V(0, 1.99, 3.05), "tail", V(0, 1.6, 3)),
	mesh(
		"cerberus_legs_front",
		V(7.53, 2.449, 1.843),
		V(0, -1.99, -1.32),
		"strideA",
		V(0, -0.9, -1.3)
	),
	mesh(
		"cerberus_legs_hind",
		V(7.496, 3.168, 1.731),
		V(0, -1.65, 2.69),
		"strideB",
		V(0, -0.3, 2.7)
	),
})

return LavaBodies
