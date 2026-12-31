--!strict
-- The danger of the horror planet: again and again the church bell tolls, then the ghost hour begins
-- and shadows reach out of the ground for everybody who does not stand in the light of a lantern.
-- When it is only depends on the server time, so server and clients agree without any messages.

local HorrorMap = require(script.Parent.HorrorMap)

export type Phase = "Calm" | "Bell" | "Dark"

local GhostHour = {}

GhostHour.PERIOD = 50
GhostHour.BELL = 7 -- seconds of warning
GhostHour.DARK = 7

-- What time it is, and how many seconds are left of it.
function GhostHour.at(time: number): (Phase, number)
	local clock = time % GhostHour.PERIOD
	if clock < GhostHour.BELL then
		return "Bell", GhostHour.BELL - clock
	elseif clock < GhostHour.BELL + GhostHour.DARK then
		return "Dark", GhostHour.BELL + GhostHour.DARK - clock
	end
	return "Calm", GhostHour.PERIOD - clock
end

-- `offset` from the middle of the planet. The rockets are always safe.
function GhostHour.inLight(offset: Vector3): boolean
	if HorrorMap.isSafe(offset, 2) then
		return true
	end
	local flat = Vector3.new(offset.X, 0, offset.Z)
	for _, light in HorrorMap.LIGHTS do
		if (flat - light.at).Magnitude <= light.radius then
			return true
		end
	end
	return false
end

-- The lantern to run to.
function GhostHour.nearest(offset: Vector3): (Vector3, number)
	local flat = Vector3.new(offset.X, 0, offset.Z)
	local best, gap = HorrorMap.LIGHTS[1].at, math.huge
	for _, light in HorrorMap.LIGHTS do
		local distance = (flat - light.at).Magnitude
		if distance < gap then
			best, gap = light.at, distance
		end
	end
	return best, gap
end

function GhostHour.hurts(offset: Vector3, time: number): boolean
	return GhostHour.at(time) == "Dark" and not GhostHour.inLight(offset)
end

return table.freeze(GhostHour)
