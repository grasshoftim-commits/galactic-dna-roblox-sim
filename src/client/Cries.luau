--!strict
-- The voices of the creatures that make a signature gesture. Only heard close by, and never many at
-- a time: whoever comes too late stays silent.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Sounds = require(ReplicatedStorage:WaitForChild("Shared").Sounds)

local RANGE = 70
local ROLLOFF: { [number]: number } = {
	[0] = 1,
	[18] = 0.75,
	[42] = 0.25,
	[RANGE] = 0,
}
local PAUSE, PEN_PAUSE = 4, 11 -- seconds between two voices; it is quieter at home in the lab
local SAME_PAUSE = 14 -- between two of the same kind
local PEN_VOLUME = 0.55
local FADE = 0.5
local FULL_REGION = 60 -- longer than any recording

local Cries = {}

local nextCry = 0
local nextSame: { [string]: number } = {}

-- `weight`: 0 for the smallest to 1 for giants, who sound deeper.
function Cries.play(name: string, core: BasePart, weight: number, inPen: boolean)
	local cry = Sounds.GESTURES[name]
	local camera = Workspace.CurrentCamera
	local time = os.clock()
	if not cry or not camera or time < nextCry or time < (nextSame[name] or 0) then
		return
	end
	if (camera.CFrame.Position - core.Position).Magnitude > RANGE then
		return
	end
	nextCry = time + (if inPen then PEN_PAUSE else PAUSE)
	nextSame[name] = time + SAME_PAUSE

	local emitter = Instance.new("AudioEmitter")
	emitter.Name = "Cry"
	emitter:SetDistanceAttenuation(ROLLOFF)
	local player = Instance.new("AudioPlayer")
	player.Asset = cry.asset
	player.Volume = cry.volume * (if inPen then PEN_VOLUME else 1)
	player.PlaybackSpeed = cry.speed * (1.12 - weight * 0.32) * (0.95 + math.random() * 0.1)
	player.PlaybackRegion = NumberRange.new(cry.start, FULL_REGION)
	player.TimePosition = cry.start
	player.Parent = emitter
	local wire = Instance.new("Wire")
	wire.SourceInstance = player
	wire.TargetInstance = emitter
	wire.Parent = player
	emitter.Parent = core
	player:Play()

	local linear, out = Enum.EasingStyle.Linear, Enum.EasingDirection.Out
	local fade = TweenInfo.new(FADE, linear, out, 0, false, cry.seconds)
	TweenService:Create(player, fade, { Volume = 0 }):Play()
	Debris:AddItem(emitter, cry.seconds + FADE + 0.1)
end

return Cries
