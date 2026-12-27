--!strict
-- The creatures of the electric planet, put together from the sculpted meshes in CreatureMeshes.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new
local mesh, place = Body.mesh, Body.place

local ElectroBodies: { [string]: { BodyPart } } = {}

-- The tails were sculpted pointing forwards.
local function backwards(tilt: number): CFrame
	return CFrame.Angles(math.rad(-tilt), math.pi, 0)
end

ElectroBodies.spark_mouse = place(0.85, 0.95, {
	mesh("mouse_body", V(3.79, 4.35, 6.77), V(0.01, 0.75, 0.08)),
	mesh("mouse_head", V(3.74, 3.54, 1.2), V(0.01, 1.23, -2.88), "head", V(0, 0.8, -2)),
	mesh("mouse_leg_l", V(2.09, 4.39, 2.77), V(-1.27, -0.81, -1.51), "strideA", V(-1.1, 0.8, -1.3)),
	mesh("mouse_leg_r", V(2.09, 4.37, 2.76), V(1.27, -0.81, -1.51), "strideB", V(1.1, 0.8, -1.3)),
	mesh("mouse_legs_hind", V(4.33, 3.57, 2.58), V(0.01, -1.2, 2.2), "hind", V(0, 0.2, 2.2)),
	mesh("mouse_tail", V(1.94, 2.45, 6), V(0, 2.1, 5.5), "tail", V(0, 0.8, 3), backwards(25)),
})

ElectroBodies.shock_eel = place(1.3, 0.4, {
	mesh("eel_body", V(1.96, 3.42, 3.32), V(0.01, 0.35, -1.12)),
	mesh("eel_head", V(1.97, 2.59, 1.71), V(0.01, -0.36, -2.05), "head", V(0, -0.2, -1.4)),
	mesh("eel_tail", V(2.54, 3.68, 3.23), V(0, 0.66, 1.29), "tail", V(0, -0.2, -0.1)),
	mesh("eel_fin_l", V(2.03, 2.01, 2.43), V(-1.58, -1.49, -1.4), "wingL", V(-0.7, -0.6, -1.8)),
	mesh("eel_fin_r", V(2.02, 2.01, 2.44), V(1.59, -1.49, -1.4), "wingR", V(0.7, -0.6, -1.8)),
})

ElectroBodies.thunder_ram = place(0.95, 1, {
	mesh("ram_body", V(5.42, 5.94, 8.52), V(0.01, 0.84, -0.07)),
	mesh("ram_head", V(6.4, 3.04, 1.77), V(0, 2.44, -3.62), "head", V(0, 1.6, -2.8)),
	mesh("ram_tail", V(1.3, 1.1, 3.6), V(0, 1.3, 5.2), "tail", V(0, 1.1, 3.8), backwards(10)),
	mesh("ram_leg_l", V(1.96, 5.1, 3.02), V(-1.74, -1.41, -2.5), "strideA", V(-1.6, 0.4, -2.3)),
	mesh("ram_leg_r", V(2.02, 5.1, 2.97), V(1.72, -1.41, -2.51), "strideB", V(1.6, 0.4, -2.3)),
	mesh("ram_legs_hind", V(4.8, 4.71, 3.15), V(-0.02, -1.6, 2.92), "hind", V(0, 0.2, 2.8)),
})

-- Walks upright: every arm swings with the leg of the other side.
ElectroBodies.tesla_colossus = place(1, 0.75, {
	mesh("colossus_body", V(4.63, 7.09, 3.88), V(-0.01, 2.21, 0.46)),
	mesh("colossus_head", V(2, 2.7, 2.2), V(0, 4.9, 0.1), "head", V(0, 3.9, 0.4)),
	mesh("colossus_arm_l", V(3.65, 7.76, 3.86), V(-3.67, 1.03, 0.08), "strideA", V(-3, 3.4, 0.3)),
	mesh("colossus_arm_r", V(3.66, 7.74, 3.84), V(3.67, 1.02, 0.09), "strideB", V(3, 3.4, 0.3)),
	mesh("colossus_leg_l", V(3.4, 6.63, 4.28), V(-2.01, -2.43, -0.26), "strideB", V(-1.4, 0, 0.2)),
	mesh("colossus_leg_r", V(3.38, 6.64, 4.27), V(1.99, -2.43, -0.26), "strideA", V(1.4, 0, 0.2)),
})

ElectroBodies.storm_dragon = place(0.95, 2.7, {
	mesh("storm_body", V(3.77, 6.65, 6.28), V(0, -0.08, -2.78)),
	mesh("storm_head", V(2.47, 3.1, 3.51), V(0, 2.99, -4.99), "head", V(0, 2.2, -4.2)),
	mesh("storm_wing_l", V(6.56, 9.47, 7.37), V(-3.75, 1.23, -1.75), "wingL", V(-1, 0.2, -2.6)),
	mesh("storm_wing_r", V(6.54, 9.53, 7.4), V(3.76, 1.23, -1.74), "wingR", V(1, 0.2, -2.6)),
	mesh("storm_tail", V(2.2, 2, 8.4), V(0, -1.4, 3.7), "tail", V(0, -1.4, 0), backwards(0)),
	mesh("storm_leg_l", V(3.1, 5.59, 3.55), V(-1.81, -3.21, -4.96), "strideA", V(-1.4, -1.4, -4.4)),
	mesh("storm_leg_r", V(3.07, 5.58, 3.59), V(1.83, -3.21, -4.95), "strideB", V(1.4, -1.4, -4.4)),
	mesh("storm_legs_hind", V(6.34, 4.84, 3), V(0.01, -2.86, -1.15), "hind", V(0, -1.4, -1)),
})

return ElectroBodies
