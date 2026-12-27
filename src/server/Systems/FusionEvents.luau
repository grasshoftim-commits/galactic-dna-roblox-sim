--!strict
-- Fusion events: for a while one extra mutation is much more likely in every fusion machine.
-- The timetable only depends on the server time, so all servers have the same event. Clients read
-- the attributes of Workspace.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local Types = require(ReplicatedStorage.Shared.Types)

local FusionEvents = {}

local forced: Types.FusionEvent? = nil -- from the test panel
local forcedUntil = 0
local nextForced = 0

-- The running event, and when it ends or the next one starts.
function FusionEvents.current(): (Types.FusionEvent?, number)
	local now = Workspace:GetServerTimeNow()
	if forced and now < forcedUntil then
		return forced, forcedUntil
	end
	return MutationLogic.eventAt(now)
end

local function publish()
	local event, changesAt = FusionEvents.current()
	Workspace:SetAttribute(Contract.EVENT_ID, if event then event.id else nil)
	Workspace:SetAttribute(Contract.EVENT_CHANGES_AT, changesAt)
end

-- For the test panel: starts the events one after the other.
function FusionEvents.force()
	nextForced = nextForced % #Config.FUSION_EVENTS + 1
	forced = Config.FUSION_EVENTS[nextForced]
	forcedUntil = Workspace:GetServerTimeNow() + Config.FUSION_EVENT_SECONDS
	publish()
end

function FusionEvents.start()
	while true do
		publish()
		task.wait(0.5)
	end
end

return FusionEvents
