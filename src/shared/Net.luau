--!strict
-- The only place where remotes are created and looked up.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

export type RemoteName =
	"State"
	| "Notify"
	| "Flight"
	| "Shot"
	| "MutationResult"
	| "Shoot"
	| "Mutate"
	| "ReleaseCreature"
	| "Storage"
	| "EquipCreature"
	| "StoreCreature"
	| "EquipBest"
	| "SellCreatures"
	| "SellDna"
	| "SelectGun"
	| "Teleport"
	| "Launch"
	| "SkipFlight"
	| "Lightning"
	| "Strike"
	| "Knock"
	| "TrainPress"
	| "TrainStop"
	| "BuyResearch"
	| "LeaveComputer"
	| "Rebirth"
	| "TrainGain"
	| "SetPace"
	| "RareSpawn"
	| "SelectSkin"
	| "WheelDone"
	| "ClaimReward"
	| "HoldCreature"
	| "GiveCreature"
	| "StoryDone"
	| "Cheat"

local NAMES: { RemoteName } = {
	-- server -> client
	"State",
	"Storage",
	"Notify",
	"Flight",
	"Shot",
	"MutationResult",
	"Lightning",
	"Strike",
	"Knock",
	"TrainGain",
	"RareSpawn",
	-- client -> server
	"Shoot",
	"Mutate",
	"ReleaseCreature",
	"EquipCreature",
	"StoreCreature",
	"EquipBest",
	"SellCreatures",
	"SellDna",
	"SelectGun",
	"Teleport",
	"Launch",
	"SkipFlight",
	"TrainPress",
	"TrainStop",
	"BuyResearch",
	"LeaveComputer",
	"Rebirth",
	"SetPace",
	"SelectSkin",
	"WheelDone",
	"ClaimReward",
	"HoldCreature",
	"GiveCreature",
	"StoryDone",
	"Cheat",
}

local FOLDER_NAME = "Remotes"

local Net = {}

local folder: Instance
if RunService:IsServer() then
	folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in NAMES do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
end

function Net.event(name: RemoteName): RemoteEvent
	return folder:WaitForChild(name) :: RemoteEvent
end

type Bucket = { tokens: number, last: number }
local buckets: { [Player]: { [string]: Bucket } } = {}

local function allow(player: Player, key: string, rate: number, burst: number): boolean
	local playerBuckets = buckets[player]
	if not playerBuckets then
		playerBuckets = {}
		buckets[player] = playerBuckets
	end
	local now = os.clock()
	local bucket = playerBuckets[key]
	if not bucket then
		bucket = { tokens = burst, last = now }
		playerBuckets[key] = bucket
	end
	bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.last) * rate)
	bucket.last = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

-- Server only: rate-limited handler. Arguments are untrusted, handlers must validate them.
function Net.handle(
	name: RemoteName,
	ratePerSecond: number,
	burst: number,
	handler: (player: Player, ...unknown) -> ()
)
	Net.event(name).OnServerEvent:Connect(function(player: Player, ...: unknown)
		if player.Parent == Players and allow(player, name, ratePerSecond, burst) then
			handler(player, ...)
		end
	end)
end

if RunService:IsServer() then
	Players.PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)
end

return Net
