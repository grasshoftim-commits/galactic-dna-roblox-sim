--!strict
-- Sound of the fusion show. It goes straight to the ears, however far the camera flies away.
-- Rising sounds are started so that their loudest moment falls exactly on the hit they announce.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Sounds = require(ReplicatedStorage:WaitForChild("Shared").Sounds)

local FULL_REGION = 400 -- longer than any recording
local FULL = 0.8 -- volume of everything together
local LONGEST = 16 -- seconds that a sound without its own end may take

-- While this attribute of the player is set, the music of the game is silent.
local QUIET = "ShowOn"

local Score = {}

local input: AudioFader? = nil
local playing: { [AudioPlayer]: number } = {} -- their volume
local beds: { AudioPlayer } = {}
local muted = false
local round = 0 -- counts the shows, so that late sounds of an old one stay silent

local function wire(from: Instance, to: Instance)
	local cable = Instance.new("Wire")
	cable.SourceInstance = from
	cable.TargetInstance = to
	cable.Parent = to
end

-- Many loud sounds at once: they are pressed together instead of crackling.
local function inputOf(): AudioFader
	local known = input
	if known then
		return known
	end
	local fader = Instance.new("AudioFader")
	fader.Name = "ShowMix"
	fader.Volume = FULL
	fader.Parent = SoundService
	local press = Instance.new("AudioCompressor")
	press.Threshold = -16
	press.Ratio = 5
	press.Attack = 0.004
	press.Release = 0.16
	press.MakeupGain = 3
	press.Parent = fader
	local output = Instance.new("AudioDeviceOutput")
	output.Parent = fader
	wire(fader, press)
	wire(press, output)
	input = fader
	return fader
end

local function drop(player: AudioPlayer, seconds: number)
	if not playing[player] then
		return
	end
	playing[player] = nil
	TweenService:Create(player, TweenInfo.new(seconds), { Volume = 0 }):Play()
	task.delay(seconds + 0.05, player.Destroy, player)
end

-- `from`: where in the recording it starts; without it at its own beginning.
local function start(layer: Sounds.Layer, volume: number, speed: number, from: number?): AudioPlayer
	local player = Instance.new("AudioPlayer")
	local begin = math.max(from or layer.start, 0)
	player.Name = "Show"
	player.Asset = layer.asset
	player.Volume = layer.volume * volume
	player.PlaybackSpeed = layer.speed * speed
	player.PlaybackRegion = NumberRange.new(begin, FULL_REGION)
	player.TimePosition = begin
	player.Parent = SoundService
	wire(player, inputOf())
	playing[player] = player.Volume
	player:Play()
	return player
end

-- One hit: all layers of it at the same time, or one of them if they are only variants.
function Score.play(cue: string, volume: number?, speed: number?)
	if muted then
		return
	end
	local entry = Sounds.SHOW[cue]
	local layers = if entry.variants
		then { entry.layers[math.random(#entry.layers)] }
		else entry.layers
	local jitter = (speed or 1) * (1 + (math.random() * 2 - 1) * 0.03)
	for _, layer in layers do
		-- Recordings with a slow start begin shortly before their loudest moment.
		local player = start(layer, volume or 1, jitter)
		task.delay(entry.seconds or LONGEST, drop, player, 0.25)
	end
end

-- Something builds up and is over `seconds` from now, at its loudest moment. A recording that is
-- too long is entered in the middle, one that is too short starts later.
function Score.rise(cue: string, seconds: number, volume: number?)
	if muted then
		return
	end
	local mine = round
	local entry = Sounds.SHOW[cue]
	for _, layer in entry.layers do
		local peak = (layer.peak or 0) - layer.start
		local lead = peak / layer.speed
		local function go(from: number)
			if mine ~= round then
				return
			end
			local player = start(layer, volume or 1, 1, from)
			local loud = player.Volume
			player.Volume = 0
			TweenService:Create(player, TweenInfo.new(0.25), { Volume = loud }):Play()
			task.delay(math.min(lead, seconds), drop, player, 0.07)
		end
		if lead > seconds then
			go((layer.peak or 0) - seconds * layer.speed)
		else
			task.delay(seconds - lead, go, layer.start)
		end
	end
end

-- The quiet floor under a whole scene; replaces the one before.
function Score.bed(cue: string, volume: number?)
	if muted then
		return
	end
	for _, player in beds do
		drop(player, 0.6)
	end
	table.clear(beds)
	for _, layer in Sounds.SHOW[cue].layers do
		local player = start(layer, 0, 1)
		player.Looping = true
		TweenService:Create(player, TweenInfo.new(0.8), { Volume = layer.volume * (volume or 1) })
			:Play()
		table.insert(beds, player)
	end
end

-- Dead silence, e.g. in the moment before the big bang.
function Score.hush(seconds: number)
	if muted then
		return
	end
	for player in table.clone(playing) do
		drop(player, seconds)
	end
	table.clear(beds)
end

-- While something is told that is over already, only its traces are needed.
function Score.mute(on: boolean)
	muted = on
end

-- How loud a whole scene is, 1 at the climax: the show rises in one arc.
function Score.level(share: number)
	TweenService:Create(inputOf(), TweenInfo.new(0.3), { Volume = FULL * share }):Play()
end

function Score.open()
	round += 1
	muted = false
	Score.level(1)
	Players.LocalPlayer:SetAttribute(QUIET, true)
end

function Score.close()
	round += 1
	Score.hush(0.7)
	Players.LocalPlayer:SetAttribute(QUIET, nil)
end

-- When the scenes are skipped nothing that was planned may still be heard.
function Score.skip()
	round += 1
	Score.hush(0.1)
end

return Score
