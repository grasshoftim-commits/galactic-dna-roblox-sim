--!strict
-- Sounds without a place in the world: clicks, the treadmill game and the own rocket.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = require(ReplicatedStorage:WaitForChild("Shared").Sounds)

local FULL_REGION = 100 -- longer than any recording

local Sfx = {}

local output: AudioDeviceOutput? = nil

local function outputOf(): AudioDeviceOutput
	local known = output
	if known then
		return known
	end
	local created = Instance.new("AudioDeviceOutput")
	created.Name = "SfxOutput"
	created.Parent = SoundService
	output = created
	return created
end

-- `speed` changes the pitch. Returns the players for `stop`; short sounds remove themselves.
function Sfx.play(name: string, speed: number?): { AudioPlayer }
	local effect = Sounds.UI[name]
	local players: { AudioPlayer } = {}
	for _, layer in effect.layers do
		local player = Instance.new("AudioPlayer")
		player.Name = `Sfx{name}`
		player.Asset = layer.asset
		player.Volume = layer.volume
		player.PlaybackSpeed = layer.speed * (speed or 1)
		player.PlaybackRegion = NumberRange.new(layer.start, FULL_REGION)
		player.TimePosition = layer.start
		player.Looping = effect.seconds == nil
		local wire = Instance.new("Wire")
		wire.SourceInstance = player
		wire.TargetInstance = outputOf()
		wire.Parent = player
		player.Parent = SoundService
		player:Play()
		table.insert(players, player)
	end
	local seconds = effect.seconds
	if seconds then
		task.delay(seconds, Sfx.stop, players, 0.12)
	end
	return players
end

function Sfx.stop(players: { AudioPlayer }, fadeSeconds: number)
	for _, player in players do
		if player.Parent then
			TweenService:Create(player, TweenInfo.new(fadeSeconds), { Volume = 0 }):Play()
			task.delay(fadeSeconds + 0.05, player.Destroy, player)
		end
	end
end

return Sfx
