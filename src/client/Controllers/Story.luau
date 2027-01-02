--!strict
-- Shows the story to newcomers. Until the server has said who is one, the screen stays dark.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Net = require(Shared.Net)
local StoryShow = require(script.Parent.Parent.StoryShow)
local Ui = require(script.Parent.Parent.Ui)

local PATIENCE = 6 -- seconds; then the player comes in without the story

local Story = {}

local cover: ScreenGui
local open: (seconds: number) -> () -- takes away the darkness of the start

local function openCover(): (seconds: number) -> ()
	local dark = Ui.new("Frame", {
		BackgroundColor3 = Color3.fromRGB(8, 6, 26),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = cover,
	})
	Ui.tileLabel("🧬 Steal a DNA", 60, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromScale(0.8, 0.14),
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = dark,
	})
	dark.BackgroundTransparency = 0
	return function(seconds: number)
		dark:ClearAllChildren()
		TweenService:Create(dark, TweenInfo.new(seconds), { BackgroundTransparency = 1 }):Play()
		task.delay(seconds, dark.Destroy, dark)
	end
end

-- Yields until it runs.
local function show()
	local reveal = openCover()
	StoryShow.prepare()
	StoryShow.play(function()
		Net.event("StoryDone"):FireServer()
	end)
	reveal(0.8)
end

function Story.init()
	cover = Ui.screen("StoryCover", 960)
	cover.ScreenInsets = Enum.ScreenInsets.None -- also beside the notch of a phone
	open = openCover()
end

function Story.start()
	local latest = os.clock() + PATIENCE
	local newcomer = false
	while os.clock() < latest do
		local snapshot = ClientState.get()
		if snapshot and snapshot.visit then
			newcomer = snapshot.visit.newcomer
			break
		end
		task.wait()
	end
	if newcomer then
		show()
	end
	open(0.4)
	-- The test panel makes somebody a newcomer again.
	local was = false
	ClientState.observe(function(snapshot)
		local visit = snapshot.visit
		local now = visit ~= nil and visit.newcomer
		if visit and now and not was and not newcomer then
			task.spawn(show)
		end
		if visit and not now then
			newcomer = false
		end
		was = now
	end)
end

return Story
