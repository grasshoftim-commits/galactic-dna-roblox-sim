--!strict
-- Latest server snapshot for this player, plus change notifications for controllers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Types = require(Shared.Types)

type Snapshot = Types.Snapshot
type Listener = (snapshot: Snapshot, previous: Snapshot?) -> ()

local ClientState = {}

local current: Snapshot? = nil
local listeners: { Listener } = {}

function ClientState.get(): Snapshot?
	return current
end

-- Runs the listener now if a snapshot exists, then on every update.
function ClientState.observe(listener: Listener)
	table.insert(listeners, listener)
	if current then
		task.spawn(listener, current, nil)
	end
end

Net.event("State").OnClientEvent:Connect(function(snapshot: Snapshot)
	local previous = current
	current = snapshot
	for _, listener in listeners do
		task.spawn(listener, snapshot, previous)
	end
end)

return ClientState
