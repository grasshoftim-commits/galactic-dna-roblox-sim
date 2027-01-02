--!strict
-- Runs the news show on the monitor above the leaderboards: picks the story of the moment, builds
-- its scene and moves it. Nothing exists while the player is far away, e.g. on a planet.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local NewsFolder = script.Parent.Parent:WaitForChild("News")
local NewsStories = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NewsStories"))
local Reporter = require(NewsFolder:WaitForChild("Reporter"))
local Scenes = require(NewsFolder:WaitForChild("Scenes"))
local Screen = require(NewsFolder:WaitForChild("Screen"))
local Stage = require(NewsFolder:WaitForChild("Stage"))

local LOAD_DISTANCE, UNLOAD_DISTANCE = 520, 620
local PIXEL_DISTANCE = 95
-- Pictures per second up to a distance; the ticker always runs smoothly.
local RATES = { { 130, 20 }, { 240, 15 }, { math.huge, 8 } }
local STUDIO = CFrame.new(0, 400, 0) -- place of the opening in the small world
local REPORTER = CFrame.new(-3.35, 0.72, -9) -- from the camera

-- Eye and target of the camera; every sentence has another one. All of them show the event on the
-- right, next to the reporter.
local SHOTS = {
	{ Vector3.new(-7.5, 10, 35), Vector3.new(-7.5, 6.6, -10) },
	{ Vector3.new(-1, 8, 27), Vector3.new(-4.5, 6, -10) },
	{ Vector3.new(-14, 13, 36), Vector3.new(-7, 6, -10) },
}

type Show = {
	screen: Screen.Screen,
	stage: Stage.Stage, -- of the reporter and the opening
	reporter: Reporter.Reporter,
	intro: (time: number) -> (),
	number: number, -- of the slot that is shown
	scene: Scenes.Scene?,
	sceneStage: Stage.Stage,
	line: number?,
	nextFrame: number,
}

local News = {}

local shows: { [BasePart]: Show } = {}

local function open(part: BasePart): Show
	local screen = Screen.new(part, Players.LocalPlayer:WaitForChild("PlayerGui"))
	local stage = Stage.new(screen.view)
	local show: Show = {
		screen = screen,
		stage = stage,
		reporter = Reporter.build(stage),
		intro = Scenes.intro(stage, STUDIO),
		number = -1,
		scene = nil,
		-- Shares the world, but its things can be thrown away on their own.
		sceneStage = { world = stage.world, groups = {}, flash = 0 },
		line = nil,
		nextFrame = 0,
	}
	return show
end

local function clearScene(show: Show)
	show.scene = nil
	for _, group in show.sceneStage.groups do
		for _, part in group.parts do
			part:Destroy()
		end
	end
	-- A new table: a scene that is still being built keeps filling the old one.
	show.sceneStage = { world = show.stage.world, groups = {}, flash = 0 }
end

local function startStory(show: Show, slot: NewsStories.Slot)
	clearScene(show)
	show.number = slot.number
	show.line = nil
	local story = NewsStories.LIST[slot.index]
	show.screen.setStory(story, slot.number)
	show.screen.setClock()
	local stage = show.sceneStage
	task.spawn(function()
		local ok, result = pcall(Scenes.build, stage, story)
		if show.sceneStage ~= stage or not show.screen.gui.Parent then
			for _, group in stage.groups do
				for _, part in group.parts do
					part:Destroy()
				end
			end
		elseif ok then
			show.scene = result
		else
			warn(`[News] no scene for "{story.headline}": {result}`)
		end
	end)
end

local function draw(show: Show, slot: NewsStories.Slot)
	local story = NewsStories.LIST[slot.index]
	local time = slot.time
	local screen, scene = show.screen, show.scene
	local index, since = NewsStories.lineAt(story, time)
	if index ~= show.line then
		show.line = index
		screen.setLine(if index then story.lines[index] else "")
		screen.setClock()
	end

	local live = index ~= nil and scene ~= nil
	local view: CFrame
	if live and scene then
		local shot = SHOTS[((index :: number) + slot.number) % #SHOTS + 1]
		-- Slowly comes closer during every sentence.
		local eye = shot[1]:Lerp(shot[2], since / NewsStories.LINE_SECONDS * 0.1)
		view = CFrame.lookAt(eye, shot[2])
		scene.update(time)
		screen.setSky(scene.sky)
		screen.setFlash(show.sceneStage.flash)
	else
		view = STUDIO * CFrame.new(-8.5, 2.6, 41)
		show.intro(time)
		screen.setSky({ Color3.fromRGB(6, 10, 50), Color3.fromRGB(40, 70, 200) })
		screen.setFlash(0)
	end
	screen.camera.CFrame = view
	Reporter.pose(
		show.reporter,
		view * REPORTER * CFrame.Angles(0, 0.16, 0),
		time,
		if index then since else nil,
		(index or 0) + slot.number
	)
	screen.setIntro(time)
	Stage.flush(show.stage)
	Stage.flush(show.sceneStage)
end

local function close(part: BasePart)
	local show = shows[part]
	if show then
		shows[part] = nil
		clearScene(show)
		show.screen.gui:Destroy()
	end
end

local function update()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame
	for _, instance in CollectionService:GetTagged(NewsStories.TAG_SCREEN) do
		if not instance:IsA("BasePart") then
			continue
		end
		local part: BasePart = instance
		local distance = (part.Position - eye.Position).Magnitude
		local show = shows[part]
		if not show then
			if distance < LOAD_DISTANCE then
				shows[part] = open(part)
			end
			continue
		elseif distance > UNLOAD_DISTANCE then
			close(part)
			continue
		end

		-- Only the front, and only when it can be in the picture.
		local front = part.CFrame:PointToObjectSpace(eye.Position).Z < 0
		local ahead = eye:PointToObjectSpace(part.Position)
		if not front or ahead.Z > part.Size.X / 2 then
			continue
		end
		local slot = NewsStories.at(Workspace:GetServerTimeNow())
		if slot.number ~= show.number then
			startStory(show, slot)
		end
		show.screen.moveTicker(slot.time)
		local now = os.clock()
		if now >= show.nextFrame then
			local rate = 1
			for _, entry in RATES do
				if distance <= entry[1] then
					rate = entry[2]
					break
				end
			end
			show.nextFrame = now + 1 / rate
			show.screen.setNear(distance < PIXEL_DISTANCE)
			draw(show, slot)
		end
	end
end

function News.start()
	CollectionService:GetInstanceRemovedSignal(NewsStories.TAG_SCREEN):Connect(function(instance)
		if instance:IsA("BasePart") then
			close(instance)
		end
	end)
	RunService.PreRender:Connect(update)
end

return News
