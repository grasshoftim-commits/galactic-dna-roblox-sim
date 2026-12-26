--!strict
-- Background music: one track for the station, one for every planet, and a button to mute them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Sounds = require(Shared.Sounds)
local Ui = require(script.Parent.Parent.Ui)

local FADE = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local QUICK_FADE = TweenInfo.new(0.4)

local Music = {}

local players: { [string]: AudioPlayer } = {}
local current: string? = nil -- key of Sounds.MUSIC
local muted = false
local button: TextButton

local function fade(info: TweenInfo)
	for name, player in players do
		local target = if name == current and not muted then Sounds.MUSIC[name].volume else 0
		if target > 0 and not player.IsPlaying then
			player:Play()
		end
		TweenService:Create(player, info, { Volume = target }):Play()
	end
end

local function toggle()
	muted = not muted
	button.Text = if muted then "♪ Musik aus" else "♪ Musik an"
	button.BackgroundColor3 = if muted then Ui.COLORS.disabled else Ui.COLORS.raised
	fade(QUICK_FADE)
end

function Music.init()
	local output = Instance.new("AudioDeviceOutput")
	output.Name = "MusicOutput"
	output.Parent = SoundService
	for name, track in Sounds.MUSIC do
		local player = Instance.new("AudioPlayer")
		player.Name = `Music{name}`
		player.Asset = track.asset
		player.Looping = true
		player.Volume = 0
		player.Parent = SoundService
		players[name] = player

		local wire = Instance.new("Wire")
		wire.SourceInstance = player
		wire.TargetInstance = output
		wire.Parent = player
	end

	local gui = Ui.screen("Music", 5)
	button = Ui.button("♪ Musik an", Ui.COLORS.raised, {
		Name = "MusicToggle",
		Size = UDim2.fromOffset(110, 36),
		Parent = gui,
	}, toggle)
	Ui.pinLeft(button, 164)
end

function Music.start()
	ClientState.observe(function(snapshot)
		local place = if snapshot.location == "Planet" then snapshot.planet else snapshot.location
		if place and place ~= current and Sounds.MUSIC[place] then
			current = place
			fade(FADE)
		end
	end)
end

return Music
