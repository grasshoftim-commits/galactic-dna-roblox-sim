--!strict
-- The creatures of the electric planet, put together from the meshes in CreatureMeshes.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new
local mesh, place = Body.mesh, Body.place
local SIDEWAYS = CFrame.Angles(0, math.rad(-90), 0) -- for tails that were modelled from left to right

local ElectroBodies: { [string]: { BodyPart } } = {}

ElectroBodies.spark_mouse = place(0.8, 0.502, {
	mesh("mouse_body", V(2.369, 3.892, 4.221), V(0, -0.044, 0.399)),
	mesh("mouse_head", V(5.953, 3.594, 2.929), V(0, 0.83, -1.535), "head", V(0, 0.291, -0.071)),
	mesh("mouse_tail", V(0.883, 3.616, 1.7), V(0, 1.627, 2.88), "tail", V(0, 0, 2.2)),
	mesh("mouse_leg_fl", V(1.364, 2.395, 1.961), V(-1.027, -1.43, -1.11), "legA"),
	mesh("mouse_leg_fr", V(1.365, 2.397, 1.974), V(1.02, -1.428, -1.109), "legB"),
	mesh("mouse_leg_hl", V(1.423, 2.337, 2.409), V(-1.113, -1.454, 1.369), "legB"),
	mesh("mouse_leg_hr", V(1.433, 2.352, 2.402), V(1.117, -1.447, 1.365), "legA"),
})

ElectroBodies.shock_eel = place(1.1, 0.4, {
	mesh("eel_body", V(3.434, 3.751, 5.568), V(0, 0.282, 0.644)),
	mesh("eel_head", V(3.416, 3.386, 1.94), V(0, -0.773, -2.623), "head", V(0, -1.281, -1.653)),
	mesh("eel_fin_l", V(1.678, 2.298, 0.776), V(-2.161, -0.024, -1.735), "wingL", V(-1.4, 0, -1.7)),
	mesh("eel_fin_r", V(1.672, 2.297, 0.771), V(2.164, -0.022, -1.738), "wingR", V(1.4, 0, -1.7)),
	mesh("eel_tail", V(2.341, 2.626, 0.876), V(0, 0.982, 3.1), "tail", V(0, -0.2, 3.1), SIDEWAYS),
})

ElectroBodies.thunder_ram = place(1.1, 0.401, {
	mesh("ram_body", V(4.234, 4.456, 5.707), V(0, 0.083, 0.4)),
	mesh("ram_head", V(7, 4.349, 3.469), V(0, 0.69, -1.599), "head", V(0, 0.037, 0.135)),
	mesh("ram_leg_fl", V(1.713, 2.367, 2.014), V(-1.049, -1.677, -1.213), "strideA"),
	mesh("ram_leg_fr", V(1.726, 2.367, 2.01), V(1.058, -1.681, -1.216), "strideB"),
	mesh("ram_leg_hl", V(1.816, 2.743, 2.301), V(-1.063, -1.488, 2.08), "strideB"),
	mesh("ram_leg_hr", V(1.821, 2.736, 2.294), V(1.078, -1.49, 2.083), "strideA"),
	mesh(
		"crest_bolt",
		V(1.481, 2.7, 0.427),
		V(0, 1.131, 3.681),
		"tail",
		V(0, 0.2, 2.9),
		CFrame.Angles(math.rad(40), 0, 0) * SIDEWAYS
	),
})

ElectroBodies.tesla_colossus = place(1.15, 0.149, {
	mesh("colossus_body", V(6.977, 6.869, 4.825), V(0, 1.043, 0)),
	mesh("colossus_head", V(3.242, 2.498, 2.902), V(0, 2.888, -0.486), "head", V(0, 1.8, -0.2)),
	mesh(
		"colossus_arm_r",
		V(2.861, 5.719, 3.945),
		V(3.569, -0.623, -0.21),
		"strideB",
		V(3, 1.6, 0)
	),
	mesh(
		"colossus_arm_l",
		V(2.869, 5.713, 3.932),
		V(-3.565, -0.628, -0.201),
		"strideA",
		V(-3, 1.6, 0)
	),
	mesh("colossus_leg_l", V(2.479, 3.489, 4.201), V(-1.359, -2.733, -0.244), "strideB"),
	mesh("colossus_leg_r", V(2.479, 3.479, 4.22), V(1.371, -2.734, -0.24), "strideA"),
})

ElectroBodies.storm_dragon = place(1.05, 2.25, {
	mesh("storm_body", V(3.896, 4.44, 7.58), V(0, -1.634, -0.192)),
	mesh("storm_head", V(4.429, 7.336, 4.808), V(0, 1.332, -2.889), "head", V(0, -0.8, -1.8)),
	mesh("storm_wing_l", V(3.892, 4.038, 5.715), V(-3.435, 1.999, 0.835), "wingL", V(-1.3, 0, 0)),
	mesh("storm_wing_r", V(4.487, 4.474, 5.701), V(3.138, 1.759, 0.829), "wingR", V(1.3, 0, 0)),
	mesh("storm_tail", V(4.067, 3.893, 4.32), V(0, -0.61, 4.86), "tail", V(0, -1.7, 2.7)),
	mesh("storm_leg_l", V(2.176, 3.745, 3.1), V(-1.743, -3.122, -2.695), "strideA"),
	mesh("storm_leg_r", V(2.178, 3.756, 3.093), V(1.761, -3.122, -2.687), "strideB"),
	mesh("storm_legs_hind", V(5.34, 4.015, 3.675), V(0, -2.85, 1.33), "hind", V(0, -1.4, 1.2)),
})

return ElectroBodies
