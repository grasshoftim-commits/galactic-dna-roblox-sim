--!strict
-- What every scene over the whole screen needs: an empty sky far away, the camera, and everything of the
-- running game out of the way until the scene is over.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Air = require(script.Parent.Parent.Air)
local Kit = require(script.Parent.Kit)
local Ui = require(script.Parent.Parent.Ui)

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local ROOM = 450 -- not farther: on weak devices Roblox leaves out what is more than about 500 away
local AMBIENT = Color3.fromRGB(150, 140, 155) -- so that rocks in space are not just black
local STARS = { WHITE, WHITE, Color3.fromRGB(170, 205, 255), Color3.fromRGB(255, 220, 170) }
local KEEP_GUIS = { FusionShow = true, Story = true, MutationResult = true, Toasts = true }

local Screen = {}

Screen.FIELD_OF_VIEW = 60
Screen.BAR = "Bar" -- black bars of the cinema

-- Six walls that take the colour of the sky, and stars. Returns the walls.
function Screen.room(folder: Folder, sky: Color3): { Part }
	local walls: { Part } = {}
	for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, side in { -1, 1 } do
			local size = Vector3.one * ROOM * 2 - axis * (ROOM * 2 - 1)
			local wall = Kit.part(folder, size, BLACK)
			wall.Color = sky
			wall.CFrame = BASE * CFrame.new(axis * ROOM * side)
			table.insert(walls, wall)
		end
	end
	local random = Random.new(7)
	for _ = 1, 260 do
		local bright = random:NextNumber(0.25, 1)
		local tint = STARS[random:NextInteger(1, #STARS)]
		local star = Kit.part(folder, Vector3.one * bright * 4.2, BLACK:Lerp(tint, bright), true)
		star.CFrame = BASE * CFrame.new(random:NextUnitVector() * ROOM * 0.95)
	end
	return walls
end

local function setControls(enabled: boolean)
	local scripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local module = scripts and scripts:FindFirstChild("PlayerModule")
	if module and module:IsA("ModuleScript") then
		local controls = (require :: any)(module):GetControls()
		if enabled then
			controls:Enable()
		else
			controls:Disable()
		end
	end
end

-- Hides every other screen; returns what brings them back. `keep`: one more that stays.
function Screen.hideOthers(keep: string?): () -> ()
	local hidden: { ScreenGui } = {}
	for _, screen in Players.LocalPlayer:WaitForChild("PlayerGui"):GetChildren() do
		if
			screen:IsA("ScreenGui")
			and screen.Enabled
			and not KEEP_GUIS[screen.Name]
			and screen.Name ~= keep
		then
			screen.Enabled = false
			table.insert(hidden, screen)
		end
	end
	return function()
		for _, screen in hidden do
			screen.Enabled = true
		end
	end
end

-- The ships and comets of the real sky would fly through the show.
local function hideSky(): () -> ()
	local sky = Workspace:FindFirstChild("SkyFx")
	if sky then
		sky.Parent = nil
	end
	return function()
		if sky then
			sky.Parent = Workspace
		end
	end
end

-- Remembers the camera; returns what gives it back.
local function takeCamera(): () -> ()
	local camera = Workspace.CurrentCamera
	local kind, frame, focus, view =
		camera.CameraType, camera.CFrame, camera.Focus, camera.FieldOfView
	return function()
		local current = Workspace.CurrentCamera
		current.CFrame, current.Focus = frame, focus
		current.FieldOfView = view
		current.CameraType = kind
	end
end

-- Black bars above and below, as in the cinema.
function Screen.bars(root: Frame)
	for _, edge in { 0, 1 } do
		local bar = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, edge),
			BackgroundColor3 = BLACK,
			BorderSizePixel = 0,
			Name = Screen.BAR,
			Position = UDim2.fromScale(0, edge),
			Size = UDim2.fromScale(1, 0),
			ZIndex = 4,
			Parent = root,
		})
		TweenService:Create(
			bar,
			TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(1, 0.075) }
		):Play()
	end
end

-- Takes the camera and stops everything of the game that would disturb; returns what gives it back.
function Screen.take(): () -> ()
	local showSky, showGuis, giveCamera = hideSky(), Screen.hideOthers(), takeCamera()
	local releaseAir = Air.hold()
	local ambient = Lighting.Ambient
	Lighting.Ambient = AMBIENT
	ProximityPromptService.Enabled = false
	setControls(false)
	return function()
		showSky()
		showGuis()
		giveCamera()
		Lighting.Ambient = ambient
		releaseAir()
		ProximityPromptService.Enabled = true
		setControls(true)
	end
end

-- A place in the world for the scene, with a wide glow around everything that shines; the one of the
-- game is much weaker. Returns what removes all of it.
function Screen.home(name: string): (Folder, ColorCorrectionEffect, BloomEffect, () -> ())
	local home = Instance.new("Folder")
	home.Name = name
	home.Parent = Workspace
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = `{name}Tone`
	tone.Parent = Workspace.CurrentCamera
	local bloom = Instance.new("BloomEffect")
	bloom.Name = `{name}Bloom`
	bloom.Intensity, bloom.Size, bloom.Threshold = 0.9, 30, 1.1
	bloom.Parent = Workspace.CurrentCamera
	return home, tone, bloom, function()
		home:Destroy()
		tone:Destroy()
		bloom:Destroy()
	end
end

function Screen.stage(
	home: Folder,
	root: Frame,
	tone: ColorCorrectionEffect,
	themes: { Kit.Theme }
): Kit.Stage
	return {
		home = home,
		folder = home,
		root = root,
		flash = Ui.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3,
			Parent = root,
		}),
		tone = tone,
		themes = themes,
		color = themes[1].glow,
		shards = {},
		push = 0,
		orbit = 0,
		zoom = 0,
		tremble = 0,
		joltAt = 0,
		jolt = 0,
		view = BASE,
		lift = 0,
		roll = 0,
		look = Vector3.zero,
		lens = Screen.FIELD_OF_VIEW,
		calm = false,
		mirror = math.random() < 0.5,
		sky = BLACK,
		glow = 0.9,
		ready = false,
		hurry = false,
		fresh = false,
		ground = nil,
		backdrop = nil,
	}
end

return Screen
