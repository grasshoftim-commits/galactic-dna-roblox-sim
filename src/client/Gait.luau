--!strict
-- How legs, wings, tails and heads of the creatures move, in the game and in the fusion show.

local Gait = {}

export type Pose = {
	phase: number, -- of the steps
	time: number,
	moving: number, -- 0 stands, 1 runs
	awake: number, -- 0 is stunned
	roar: number, -- 1 is the loudest moment
	floats: boolean,
}

-- Turn of every kind of limb.
function Gait.angles(pose: Pose): { [string]: CFrame }
	local t, moving, awake, roar = pose.time, pose.moving, pose.awake, pose.roar
	local swing = math.sin(pose.phase) * moving * awake
	-- Mixed creatures may have wings without flying; they move them slowly.
	local flap = (if pose.floats then math.sin(pose.phase * 2.5) else math.sin(t * 3) * 0.4) * awake
	local snap = math.sin(t * 2.3) * awake
	local strike = math.max(0, math.sin(t * 1.1)) ^ 8 * awake
	return {
		legA = CFrame.Angles(swing * 0.6, 0, 0),
		legB = CFrame.Angles(-swing * 0.6, 0, 0),
		crawlA = CFrame.Angles(0, swing * 0.45, math.abs(swing) * 0.15),
		crawlB = CFrame.Angles(0, -swing * 0.45, math.abs(swing) * 0.15),
		wingL = CFrame.Angles(0, 0, -flap * 0.5 - 0.05 - roar * 0.3),
		wingR = CFrame.Angles(0, 0, flap * 0.5 + 0.05 + roar * 0.3),
		tail = CFrame.Angles(
			math.sin(t * 1.7) * 0.12,
			math.sin(t * (2.5 + 5 * moving)) * 0.3 * awake,
			0
		),
		ear = CFrame.Angles((0.12 + 0.45 * moving) * awake + math.sin(t * 3.1) * 0.05, 0, 0),
		head = CFrame.Angles(
			math.sin(t * 1.4) * 0.05 * awake + roar * 0.15,
			math.sin(t * 0.7) * 0.14 * awake,
			0
		),
		strideA = CFrame.Angles(swing * 0.35, 0, 0),
		strideB = CFrame.Angles(-swing * 0.35, 0, 0),
		hind = CFrame.Angles(swing * 0.22, 0, 0),
		skitterA = CFrame.Angles(0, swing * 0.25, math.abs(swing) * 0.08),
		skitterB = CFrame.Angles(0, swing * 0.25, -math.abs(swing) * 0.08),
		-- Pincers that open and close, and a tail that strikes.
		clawL = CFrame.Angles(0, snap * 0.22, 0),
		clawR = CFrame.Angles(0, -snap * 0.22, 0),
		sting = CFrame.Angles(
			-strike * 0.35 + math.sin(t * 1.7) * 0.05,
			math.sin(t * 1.3) * 0.12,
			0
		),
		orbit = CFrame.Angles(0, t * 1.3 % (math.pi * 2), 0),
	}
end

return Gait
