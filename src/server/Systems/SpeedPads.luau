--!strict
-- Players run faster on the lanes between the gun trader and the leaderboard.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyMap = require(ReplicatedStorage.Shared.Util.LobbyMap)
local PlayerState = require(script.Parent.PlayerState)
local Training = require(script.Parent.Training)

local FACTOR = 1.8
local INTERVAL = 0.1

local SpeedPads = {}

local boosted: { [Player]: number } = {} -- when the player was last seen on a lane

local function isOnPad(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return humanoid ~= nil
		and humanoid.Health > 0
		and root ~= nil
		and root:IsA("BasePart")
		and LobbyMap.onSpeedPad(root.Position)
end

function SpeedPads.start()
	while true do
		task.wait(INTERVAL)
		local now = os.clock()
		local profiles = PlayerState.all()
		for player, profile in profiles do
			local free = profile.location == "Lab"
				and not profile.trainingSince
				and not profile.atComputer
			local last = boosted[player]
			if free and isOnPad(player) then
				boosted[player] = now
				if not last then
					Training.setBoost(player, FACTOR)
				end
			elseif last and (not free or now - last > LobbyMap.PAD_HOLD) then
				boosted[player] = nil
				Training.setBoost(player, 1)
			end
		end
		for player in boosted do
			if not profiles[player] then
				boosted[player] = nil
			end
		end
	end
end

return SpeedPads
