--!strict
-- The creatures of the electric planet: blocky toys put together from the meshes in CreatureMeshes.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new
local mesh, place = Body.mesh, Body.place
local AROUND = CFrame.Angles(0, math.pi, 0) -- for pieces that were modelled looking backwards

local ElectroBodies: { [string]: { BodyPart } } = {}

ElectroBodies.spark_mouse = place(0.85, 0.47, {
	mesh("mouse_body", V(1.901, 1.664, 2.401), V(0, -1.03, 0.37)),
	mesh("mouse_head", V(5, 3.328, 2.15), V(0, 0.05, -1.57), "head", V(0, -0.8, -0.7)),
	mesh("mouse_tail", V(1.958, 3.538, 2.433), V(-1.31, 0.66, 1.43), "tail", V(-0.4, -0.9, 1.3)),
	mesh("mouse_leg_fl", V(0.778, 1.12, 0.853), V(-0.62, -1.87, -1.19), "legA"),
	mesh("mouse_leg_fr", V(0.759, 1.117, 0.852), V(0.62, -1.87, -1.19), "legB"),
	mesh("mouse_leg_hl", V(0.774, 1.124, 0.814), V(-0.61, -1.87, 0.83), "legB"),
	mesh("mouse_leg_hr", V(0.758, 1.12, 0.807), V(0.61, -1.87, 0.83), "legA"),
})

ElectroBodies.shock_eel = place(1.2, 0.4, {
	mesh("eel_body", V(4.835, 3.387, 5.508), V(0, 0.08, 0.97)),
	mesh("eel_head", V(3.142, 3.189, 2.046), V(0, -0.18, -2.74), "head", V(0, -0.2, -1.8)),
	mesh("eel_fin_l", V(0.916, 1.258, 0.35), V(-1.95, 0.33, -3.12), "head", V(0, -0.2, -1.8)),
	mesh("eel_fin_r", V(0.909, 1.254, 0.349), V(1.95, 0.33, -3.12), "head", V(0, -0.2, -1.8)),
	mesh("eel_tail", V(5, 1.987, 0.325), V(0, 0.75, 3.61), "tail", V(0, 0.2, 3.4)),
})

ElectroBodies.thunder_ram = place(1.15, 0.63, {
	mesh("ram_body", V(3.2, 4.959, 6.087), V(0, 0.46, 0.21)),
	mesh("ram_head", V(7, 4.179, 2.576), V(0, 0.66, -2.24), "head", V(0, 0, -1.2)),
	mesh("ram_tail", V(4.048, 1.546, 0.824), V(0, -0.32, 3.11), "tail", V(0, -0.4, 2.8)),
	mesh("ram_leg_fl", V(1.188, 1.65, 1.214), V(-1.05, -2.11, -0.8), "strideA"),
	mesh("ram_leg_fr", V(1.194, 1.653, 1.218), V(1.05, -2.11, -0.8), "strideB"),
	mesh("ram_leg_hl", V(1.183, 1.643, 1.232), V(-1.05, -2.12, 2.49), "strideB"),
	mesh("ram_leg_hr", V(1.196, 1.656, 1.219), V(1.05, -2.12, 2.49), "strideA"),
})

ElectroBodies.tesla_colossus = place(1.15, 0.06, {
	mesh("colossus_body", V(4.026, 3.716, 4.017), V(0, -0.03, 0), nil, nil, AROUND),
	mesh(
		"colossus_head",
		V(3.057, 2.599, 3.549),
		V(0, 3.1, -0.09),
		"head",
		V(0, 1.9, -0.1),
		AROUND
	),
	mesh(
		"colossus_arm_r",
		V(3.334, 7.382, 3.842),
		V(3.33, 0.22, -0.06),
		"strideB",
		V(2.4, 1.6, 0),
		AROUND
	),
	mesh(
		"colossus_arm_l",
		V(3.345, 7.371, 3.845),
		V(-3.33, 0.22, -0.06),
		"strideA",
		V(-2.4, 1.6, 0),
		AROUND
	),
	mesh("colossus_leg_r", V(1.894, 2.566, 2.136), V(1.3, -3.12, 0.21), "strideA", nil, AROUND),
	mesh("colossus_leg_l", V(1.888, 2.567, 2.146), V(-1.3, -3.12, 0.21), "strideB", nil, AROUND),
})

ElectroBodies.storm_dragon = place(1.05, 2.2, {
	mesh("storm_body", V(3.139, 3.709, 6.594), V(0, -2.05, -0.92)),
	mesh("storm_head", V(4.405, 6.443, 2.885), V(0, 1.7, -4.35), "head", V(0, -0.6, -3.2)),
	mesh(
		"storm_wing_l",
		V(5.713, 5.468, 2.485),
		V(-3.14, 1.3, -2.84),
		"wingL",
		V(-0.8, -0.9, -1.6)
	),
	mesh("storm_wing_r", V(5.695, 5.673, 4.373), V(3.15, 1.42, -0.55), "wingR", V(0.8, -0.9, -1.6)),
	mesh("storm_tail", V(6.834, 3.672, 4), V(0, -1.89, 3.8), "tail", V(0, -2.4, 2.3)),
	mesh("storm_leg_l", V(1.859, 3.929, 2.097), V(-1.36, -2.95, -3.1), "strideA"),
	mesh("storm_leg_r", V(1.873, 3.93, 2.107), V(1.36, -2.95, -3.1), "strideB"),
	mesh("storm_legs_hind", V(4.606, 3.874, 2.09), V(0, -2.98, 0.62), "hind", V(0, -1.6, 0.6)),
})

return ElectroBodies
