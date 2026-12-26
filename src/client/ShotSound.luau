--!strict
-- Plays the sound of a gun, of thunder or of an eruption at a place in the world.

local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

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

local BOOM_SECONDS = 11
local BOOM_ROLLOFF: { [number]: number } = {
	[0] = 1,
	[70] = 0.75,
	[200] = 0.3,
	[450] = 0.08,
	[700] = 0,
}

local ShotSound = {}
local start: (
	source: BasePart,
	layers: { Sounds.Layer },
	rolloff: { [number]: number },
	volume: number?
) -> ()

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
	if layers then
		start(source, layers, ROLLOFF)
	end
end

-- Thunder and eruptions: heard over the whole planet.
function ShotSound.boom(position: Vector3, effect: string, volume: number)
	local layers = Sounds.EFFECTS[effect]
	local source = Instance.new("Part")
	source.Anchored = true
	source.CanCollide = false
	source.CanQuery = false
	source.CanTouch = false
	source.Transparency = 1
	source.Size = Vector3.one
	source.Position = position
	source.Parent = Workspace
	Debris:AddItem(source, BOOM_SECONDS)
	-- One recording at random, so that a storm does not repeat itself.
	start(source, { layers[math.random(#layers)] }, BOOM_ROLLOFF, volume)
end

function start(
	source: BasePart,
	layers: { Sounds.Layer },
	rolloff: { [number]: number },
	volume: number?
)
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation(rolloff)
	emitter.Parent = source
	local jitter = 1 + (math.random() * 2 - 1) * PITCH_JITTER
	for _, layer in layers do
		local player = Instance.new("AudioPlayer")
		player.Asset = layer.asset
		player.Volume = layer.volume * (volume or 1)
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
	for _, group in { Sounds.SHOTS, Sounds.EFFECTS } do
		for _, layers in group do
			for _, layer in layers do
				local player = Instance.new("AudioPlayer")
				player.Asset = layer.asset
				player.Parent = folder
				table.insert(players, player)
			end
		end
	end
	ContentProvider:PreloadAsync(players)
end

return ShotSound
