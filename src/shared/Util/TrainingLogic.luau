--!strict
-- The timing game on the treadmill. Client and server calculate the same marker and target from
-- the seconds since training began, so the server can check every press.

local Config = require(script.Parent.Parent.Config)

local TrainingLogic = {}

function TrainingLogic.sweep(seconds: number): number
	return math.floor(seconds / Config.TRAIN_SWEEP_SECONDS)
end

-- Marker position from 0 to 1; it runs back and forth.
function TrainingLogic.marker(seconds: number): number
	local progress = seconds / Config.TRAIN_SWEEP_SECONDS
	local fraction = progress % 1
	return if math.floor(progress) % 2 == 0 then fraction else 1 - fraction
end

-- Centre of the target for one sweep: looks random, but is the same everywhere.
function TrainingLogic.target(sweep: number): number
	local noise = math.sin((sweep + 1) * 12.9898) * 43758.5453
	return 0.25 + 0.5 * (noise - math.floor(noise))
end

function TrainingLogic.isHit(seconds: number): boolean
	local distance = TrainingLogic.marker(seconds)
		- TrainingLogic.target(TrainingLogic.sweep(seconds))
	return math.abs(distance) <= Config.TRAIN_TARGET_WIDTH / 2
end

return TrainingLogic
