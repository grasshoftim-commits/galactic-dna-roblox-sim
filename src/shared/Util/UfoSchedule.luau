--!strict
-- Timetable of the UFO event. It only depends on the server time, so all servers have it together.

local Config = require(script.Parent.Parent.Config)

local UfoSchedule = {}

-- When the running event began, nil without one; and when it ends or the next one starts.
function UfoSchedule.at(now: number): (number?, number)
	local start = now // Config.UFO_PERIOD * Config.UFO_PERIOD
	if now - start < Config.UFO_SECONDS then
		return start, start + Config.UFO_SECONDS
	end
	return nil, start + Config.UFO_PERIOD
end

return UfoSchedule
