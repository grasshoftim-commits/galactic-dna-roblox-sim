--!strict
-- Latest server snapshot for this player, plus change notifications for controllers.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Contract = require(Shared.Contract)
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

-- Close enough to the gun trader to buy something?
function ClientState.nearTrader(): boolean
	local trader = CollectionService:GetTagged(Contract.TAG_TRADER)[1]
	local character = Players.LocalPlayer.Character
	if not trader or not trader:IsA("Model") or not character then
		return false
	end
	local distance = (character:GetPivot().Position - trader:GetPivot().Position).Magnitude
	return distance <= Config.SHOP_RANGE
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
