--!strict
-- Background music: one track for the station, one for every planet, and a button to mute them.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local Sounds = require(Shared.Sounds)
local Ui = require(script.Parent.Parent.Ui)

local FADE = TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local QUICK_FADE = TweenInfo.new(0.8)
local CHASE_FADE = TweenInfo.new(0.15)

local Music = {}

local players: { [string]: AudioPlayer } = {}
local current: string? = nil -- key of Sounds.MUSIC
local place: string? = nil -- the same without the chase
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
	button.Text = if muted then "🔇" else "🎵"
	button.BackgroundColor3 = if muted then Ui.COLORS.disabled else Ui.COLORS.blue
	fade(QUICK_FADE)
end

-- Is a creature awake and after the player?
local function isHunted(): boolean
	for _, creature in CollectionService:GetTagged(Contract.TAG_CREATURE) do
		if
			creature:GetAttribute(Contract.THIEF) == Players.LocalPlayer.UserId
			and creature:GetAttribute("State") == "Chase"
		then
			return true
		end
	end
	return false
end

local function update()
	local snapshot = ClientState.get()
	-- From the theft on until the DNA is safe; the creature wakes up a moment later.
	local stolen = snapshot ~= nil and snapshot.carrying ~= nil
	local hunted = stolen and isHunted()
	local flying = Players.LocalPlayer:GetAttribute("Flying") == true
	local shown = Players.LocalPlayer:GetAttribute("ShowOn") -- the fusion show has its own sound
	local wanted: string? = place
	if shown then
		wanted = nil
	elseif flying then
		wanted = "Flight"
	elseif stolen then
		wanted = if hunted then "Chase" else "Heist"
	end
	if wanted == current then
		return
	end
	local chaseEnds = current == "Chase" or current == "Heist"
	current = wanted
	-- Action starts at once and always from its beginning.
	local action = wanted == "Chase" or wanted == "Heist" or wanted == "Flight"
	if wanted and action then
		players[wanted].TimePosition = 0
	end
	fade(if action then CHASE_FADE elseif chaseEnds then QUICK_FADE else FADE)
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
	button = Ui.button("🎵", Ui.COLORS.blue, {
		Name = "MusicToggle",
		Size = UDim2.fromOffset(50, 50),
		Parent = gui,
	}, toggle)
	Ui.pinLeft(button, 183 + Ui.GIFT_ROOM)
end

function Music.start()
	ClientState.observe(function(snapshot)
		local now = if snapshot.location == "Planet" then snapshot.planet else snapshot.location
		if now and Sounds.MUSIC[now] then
			place = now
		end
		update()
	end)
	while true do
		task.wait(0.15)
		update()
	end
end

return Music
