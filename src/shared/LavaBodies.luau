--!strict
-- The six creatures of the magma planet, put together from the sculpted meshes in CreatureMeshes.
-- "Mesh:<name>" is a shape like "Block"; the slot "skin" keeps the texture of the mesh.

local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new

local LavaBodies: { [string]: { BodyPart } } = {}

local function mesh(
	name: string,
	size: Vector3,
	offset: Vector3,
	motion: string?,
	joint: Vector3?,
	turn: CFrame?
): BodyPart
	return { `Mesh:{name}`, size, offset, "skin", turn or 0, motion, joint }
end

-- The meshes are measured from their common middle; `lift` puts the feet on the bottom of the hitbox.
local function place(scale: number, lift: number, parts: { BodyPart }): { BodyPart }
	local up = V(0, lift, 0)
	local body: { BodyPart } = {}
	for _, part in parts do
		local joint = part[7] :: Vector3?
		table.insert(body, {
			part[1],
			(part[2] :: Vector3) * scale,
			(part[3] :: Vector3) * scale + up,
			part[4],
			part[5],
			part[6],
			if joint then joint * scale + up else nil,
		})
	end
	return body
end

LavaBodies.spark_hedgehog = place(1.1, 0.2, {
	mesh("hedgehog_body", V(4.073, 3.96, 3.585), V(0, 0.02, 0.09)),
	mesh("hedgehog_face", V(1.346, 0.566, 0.394), V(0, 0, -1.68)),
	mesh("hedgehog_arm", V(0.415, 0.955, 0.678), V(-0.97, -0.64, -1.28)),
	mesh("hedgehog_leg_l", V(0.64, 0.606, 0.764), V(-0.58, -1.69, -0.5), "legA"),
	mesh("hedgehog_leg_r", V(0.645, 0.61, 0.762), V(0.58, -1.69, -0.51), "legB"),
})

LavaBodies.volcano_turtle = place(1.2, 0.6, {
	mesh("turtle_body", V(5.594, 4.983, 5.488), V(0, 0.51, 0.66)),
	mesh("turtle_head", V(1.305, 2.528, 2.594), V(0.01, 0.33, -2.1), "head", V(0, -0.3, -0.9)),
	mesh("turtle_tail", V(0.28, 0.748, 0.585), V(0, -0.37, 3.04), "tail"),
	mesh("turtle_leg_fl", V(1.543, 2.536, 1.439), V(-1.87, -1.73, -1.59), "strideA"),
	mesh("turtle_leg_fr", V(1.534, 2.535, 1.442), V(1.87, -1.73, -1.58), "strideB"),
	mesh("turtle_leg_hl", V(1.879, 2.541, 1.692), V(-1.7, -1.72, 2.45), "strideB"),
	mesh("turtle_leg_hr", V(1.897, 2.538, 1.694), V(1.7, -1.73, 2.46), "strideA"),
})

LavaBodies.ember_scorpion = place(1.05, 1.67, {
	mesh("scorpion_front", V(3.284, 3.06, 4.758), V(0, -0.82, 0.47)),
	mesh("scorpion_rear", V(2.159, 3.296, 3.662), V(0, -0.38, 2.81)),
	mesh(
		"scorpion_claw_l",
		V(3.097, 2.608, 3.636),
		V(-2.61, -1.88, -2.84),
		"clawL",
		V(-1.1, -1.4, -1.2)
	),
	mesh(
		"scorpion_claw_r",
		V(3.101, 2.617, 3.639),
		V(2.61, -1.88, -2.84),
		"clawR",
		V(1.1, -1.4, -1.2)
	),
	mesh(
		"scorpion_legs_l",
		V(3.208, 3.315, 3.378),
		V(-2.49, -1.84, 1.52),
		"skitterA",
		V(-0.9, -1.4, 1.2)
	),
	mesh(
		"scorpion_legs_r",
		V(3.187, 3.319, 3.411),
		V(2.49, -1.84, 1.52),
		"skitterB",
		V(0.9, -1.4, 1.2)
	),
	mesh("scorpion_tail", V(1.243, 3.511, 3.718), V(0, 1.74, 2.8), "sting", V(0, 0.4, 4)),
})

LavaBodies.inferno_shark = place(1.05, 0.68, {
	mesh("shark_body", V(3.053, 5.897, 8.391), V(0.01, 0.55, 0.66)),
	mesh("shark_head", V(2.851, 3.586, 3.738), V(0, -0.95, -4.26), "head", V(0, -0.6, -2.8)),
	mesh("shark_fin_l", V(3.733, 2.413, 2.936), V(-2.61, -2.29, -1.24), "wingL", V(-1, -1.4, -1.6)),
	mesh("shark_fin_r", V(3.725, 2.421, 2.92), V(2.61, -2.29, -1.24), "wingR", V(1, -1.4, -1.6)),
	-- A crescent standing upright, its tips point backwards.
	mesh(
		"shark_tail",
		V(6, 2.8, 1.2),
		V(0, -0.35, 5.9),
		"tail",
		V(0, -0.35, 3.6),
		CFrame.fromMatrix(Vector3.zero, Vector3.yAxis, Vector3.zAxis, Vector3.xAxis)
	),
})

LavaBodies.comet_lion = place(1.05, 1.25, {
	mesh("lion_body", V(3.546, 3.928, 7.541), V(0, -0.95, -0.58)),
	mesh("lion_head", V(4.752, 4.254, 4.528), V(0, 1.25, -2.81), "head", V(0, 0.4, -1.4)),
	mesh(
		"lion_wing_l",
		V(4.123, 5.804, 2.084),
		V(-3.11, 2.09, -0.66),
		"wingL",
		V(-1.2, -0.3, -0.7)
	),
	mesh("lion_wing_r", V(4.136, 5.827, 2.12), V(3.1, 2.09, -0.66), "wingR", V(1.2, -0.3, -0.7)),
	-- Sculpted to one side; the turn makes it point backwards.
	mesh(
		"lion_tail",
		V(3.643, 1.26, 2.2),
		V(0, -1.75, 4.9),
		"tail",
		V(0, -1.6, 2.9),
		CFrame.Angles(0, math.rad(58.5), 0)
	),
	mesh("lion_leg_l", V(2.308, 5.797, 3.159), V(-1.04, -2.1, -3.02), "strideA", V(-1, -0.8, -2.9)),
	mesh("lion_leg_r", V(2.318, 5.8, 3.156), V(1.05, -2.09, -3.02), "strideB", V(1, -0.8, -2.9)),
	mesh("lion_legs_hind", V(4.457, 4.486, 3.733), V(0.01, -2.75, 2.16), "hind", V(0, -1.4, 2.2)),
})

LavaBodies.volcano_dragon = place(1.1, 4.15, {
	mesh("dragon_body", V(6.272, 10.477, 14.833), V(-0.01, -0.35, -1.27)),
	mesh("dragon_head", V(5.613, 4.584, 3.817), V(0.01, 5.21, -7.87), "head", V(0, 3.9, -6.6)),
	mesh(
		"dragon_wing_l",
		V(8.919, 10.604, 11.032),
		V(-5.54, 2.54, 0.32),
		"wingL",
		V(-1.6, -0.6, -1)
	),
	mesh("dragon_wing_r", V(8.891, 10.668, 11.072), V(5.55, 2.53, 0.31), "wingR", V(1.6, -0.6, -1)),
	mesh(
		"dragon_tail",
		V(4.056, 4.017, 12),
		V(0, -3.1, 10.2),
		"tail",
		V(0, -3.1, 5),
		CFrame.Angles(0, math.pi, 0)
	),
	mesh(
		"dragon_leg_l",
		V(5.121, 7.096, 5.173),
		V(-2.69, -4.32, -5.11),
		"strideA",
		V(-2.2, -2.2, -4.6)
	),
	mesh("dragon_leg_r", V(5.131, 7.061, 5.155), V(2.7, -4.3, -5.1), "strideB", V(2.2, -2.2, -4.6)),
	mesh("dragon_legs_hind", V(5.478, 5.385, 3.995), V(0, -4.67, 2.9), "hind", V(0, -3, 3.2)),
})

return LavaBodies
