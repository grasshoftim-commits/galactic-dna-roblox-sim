--!strict
-- Latest server snapshot for this player, plus change notifications for controllers.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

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
local storage: { Types.OwnedCreature } = {} -- comes on its own, right before a snapshot

function ClientState.get(): Snapshot?
	return current
end

local function near(tag: string, range: number): boolean
	local trader = CollectionService:GetTagged(tag)[1]
	local character = Players.LocalPlayer.Character
	if not trader or not trader:IsA("Model") or not character then
		return false
	end
	local distance = (character:GetPivot().Position - trader:GetPivot().Position).Magnitude
	return distance <= range
end

-- Close enough to the gun trader to buy something?
function ClientState.nearTrader(): boolean
	return near(Contract.TAG_TRADER, Config.SHOP_RANGE)
end

-- Close enough to the stand to sell creatures?
function ClientState.nearBuyer(): boolean
	return near(Contract.TAG_SELLER, Config.SELL_RANGE)
end

-- Turns the camera to where the character looks, e.g. after a teleport.
function ClientState.lookAhead()
	local camera = Workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	if camera and character then
		local look = character:GetPivot().LookVector
		local position = camera.CFrame.Position
		camera.CFrame = CFrame.lookAt(position, position + Vector3.new(look.X, -0.3, look.Z))
	end
end

-- The server time when the running UFO event began, nil without one, and the seconds until it ends or
-- the next one starts.
function ClientState.ufoEvent(): (number?, number)
	local started = Workspace:GetAttribute(Contract.UFO_STARTED)
	local changesAt = Workspace:GetAttribute(Contract.UFO_CHANGES_AT)
	local left = if typeof(changesAt) == "number"
		then changesAt - Workspace:GetServerTimeNow()
		else 0
	return if typeof(started) == "number" then started else nil, math.max(left, 0)
end

-- Runs the listener now if a snapshot exists, then on every update.
function ClientState.observe(listener: Listener)
	table.insert(listeners, listener)
	if current then
		task.spawn(listener, current, nil)
	end
end

Net.event("Storage").OnClientEvent:Connect(function(creatures: { Types.OwnedCreature })
	storage = creatures
end)

Net.event("State").OnClientEvent:Connect(function(snapshot: Snapshot)
	snapshot.storage = storage
	local previous = current
	current = snapshot
	for _, listener in listeners do
		task.spawn(listener, snapshot, previous)
	end
end)

return ClientState
