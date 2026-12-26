--!strict
-- Plays the sound of a gun at a place in the world.

local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sounds = require(Shared.Sounds)

local MAX_SECONDS = 6
local PITCH_JITTER = 0.05 -- so that shots in a row do not sound identical
local FULL_SPEED_REGION = 60 -- longer than any recording
local ROLLOFF: { [number]: number } = {
	[0] = 1,
	[25] = 0.85,
	[80] = 0.35,
	[180] = 0.08,
	[300] = 0,
}

local ShotSound = {}

local function wire(from: Instance, to: Instance)
	local cable = Instance.new("Wire")
	cable.SourceInstance = from
	cable.TargetInstance = to
	cable.Parent = to
end

-- `source` is an invisible part at the muzzle; it is destroyed when the sound is over.
function ShotSound.play(source: BasePart, gunId: string)
	Debris:AddItem(source, MAX_SECONDS)
	local layers = Sounds.SHOTS[gunId]
	if not layers then
		return
	end
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation(ROLLOFF)
	emitter.Parent = source
	local jitter = 1 + (math.random() * 2 - 1) * PITCH_JITTER
	for _, layer in layers do
		local player = Instance.new("AudioPlayer")
		player.Asset = layer.asset
		player.Volume = layer.volume
		player.PlaybackSpeed = layer.speed * jitter
		player.PlaybackRegion = NumberRange.new(layer.start, FULL_SPEED_REGION)
		player.TimePosition = layer.start
		player.Parent = source
		wire(player, emitter)
		player:Play()
	end
end

-- Loads every recording. The players stay: Roblox drops a recording that nobody holds, and the
-- next shot would come a third of a second late.
function ShotSound.preload()
	local folder = Instance.new("Folder")
	folder.Name = "ShotRecordings"
	folder.Parent = SoundService
	local players: { Instance } = {}
	for _, layers in Sounds.SHOTS do
		for _, layer in layers do
			local player = Instance.new("AudioPlayer")
			player.Asset = layer.asset
			player.Parent = folder
			table.insert(players, player)
		end
	end
	ContentProvider:PreloadAsync(players)
end

return ShotSound
