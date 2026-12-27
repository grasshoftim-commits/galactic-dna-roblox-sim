--!strict
-- The UFO event: now and then a mothership visits the lobby and most new creatures have the UFO
-- trait. Clients draw it on their own from the attributes of Workspace.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local UfoSchedule = require(ReplicatedStorage.Shared.Util.UfoSchedule)

local FORCED_REST = 25 -- the second press in the test panel leaves only the end

local UfoEvent = {}

local forcedAt: number? = nil -- from the test panel

-- When the running event began, nil without one; and when it ends or the next one starts.
function UfoEvent.current(): (number?, number)
	local now = Workspace:GetServerTimeNow()
	local forced = forcedAt
	if forced then
		if now < forced + Config.UFO_SECONDS then
			return forced, forced + Config.UFO_SECONDS
		end
		forcedAt = nil
	end
	return UfoSchedule.at(now)
end

function UfoEvent.isRunning(): boolean
	return UfoEvent.current() ~= nil
end

local function publish()
	local started, changesAt = UfoEvent.current()
	Workspace:SetAttribute(Contract.UFO_STARTED, started)
	Workspace:SetAttribute(Contract.UFO_CHANGES_AT, changesAt)
end

-- For the test panel: starts the event, or jumps close to its end.
function UfoEvent.force()
	local now = Workspace:GetServerTimeNow()
	forcedAt = if UfoEvent.isRunning() then now - Config.UFO_SECONDS + FORCED_REST else now
	publish()
end

function UfoEvent.start()
	while true do
		publish()
		task.wait(0.5)
	end
end

return UfoEvent
