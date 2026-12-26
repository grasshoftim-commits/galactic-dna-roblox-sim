--!strict
-- Lava on the planet: crust drifts down the rivers, streaks run down the falls, and the screen
-- glows red while the player stands in it. Only runs while the player is on the planet.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local PlanetMap = require(Shared.Util.PlanetMap)
local Ui = require(script.Parent.Parent.Ui)

local FLOW_SPEED = 5
local FALL_SPEED = 20
local CRUST_GAP = 11 -- studs of river per piece of crust
local STREAKS = 7 -- per waterfall
local CRUST = Color3.fromRGB(105, 32, 14)
local HOT = Color3.fromRGB(255, 125, 25)

type Drift = { part: BasePart, river: PlanetMap.River, start: number, side: number, turn: number }
type Streak = { part: BasePart, fall: PlanetMap.Fall, start: number, x: number }

local LavaFx = {}

local drifts: { Drift } = {}
local streaks: { Streak } = {}
local folder: Folder
local overlay: Frame
local warning: TextLabel
local glow = 0

local function piece(size: Vector3, color: Color3, material: Enum.Material): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
	part.Material = material
	part.Parent = folder
	return part
end

local function buildFlow()
	local rng = Random.new(3)
	for _, river in PlanetMap.RIVERS do
		for i = 1, math.floor(river.length / CRUST_GAP) do
			local size = Vector3.new(rng:NextNumber(1.5, 4), 0.2, rng:NextNumber(2, 5))
			table.insert(drifts, {
				part = piece(size, CRUST, Enum.Material.CrackedLava),
				river = river,
				start = i * CRUST_GAP,
				side = rng:NextNumber(-1, 1) * (PlanetMap.RIVER_HALF - 2),
				turn = rng:NextNumber(0, 6),
			})
		end
	end
	for _, fall in PlanetMap.FALLS do
		for i = 1, STREAKS do
			local size = Vector3.new(rng:NextNumber(0.6, 1.6), rng:NextNumber(3, 6), 0.3)
			table.insert(streaks, {
				part = piece(size, HOT, Enum.Material.Neon),
				fall = fall,
				start = i / STREAKS * fall.height,
				x = rng:NextNumber(-0.42, 0.42) * fall.width,
			})
		end
	end
end

local function flow(time: number)
	local lift = Vector3.new(0, PlanetMap.LAVA_TOP + 0.06, 0) + PlanetMap.ORIGIN
	for _, drift in drifts do
		local distance = (drift.start + time * FLOW_SPEED) % drift.river.length
		local at, direction = PlanetMap.along(drift.river, distance)
		local side = direction:Cross(Vector3.yAxis) * drift.side
		drift.part.CFrame = CFrame.new(at + side + lift)
			* CFrame.Angles(0, drift.turn + time * 0.1, 0)
	end
	for _, streak in streaks do
		local fall = streak.fall
		local room = fall.height - streak.part.Size.Y
		local y = fall.height - streak.part.Size.Y / 2 - (streak.start + time * FALL_SPEED) % room
		streak.part.CFrame = (fall.foot + PlanetMap.ORIGIN) * CFrame.new(streak.x, y, -0.55)
	end
end

local function buildOverlay()
	local gui = Ui.screen("LavaWarning", 5)
	gui.IgnoreGuiInset = true
	overlay = Ui.new("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 60, 10),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	warning = Ui.label("LAVA! Lauf schnell heraus!", 32, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.new(0.8, 0, 0, 46),
		TextStrokeTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Parent = gui,
	})
end

function LavaFx.start()
	folder = Instance.new("Folder")
	folder.Name = "LavaFx"
	buildFlow()
	buildOverlay()

	RunService.PreRender:Connect(function(dt)
		local snapshot = ClientState.get()
		local onPlanet = snapshot ~= nil and snapshot.planet == "magma"
		folder.Parent = if onPlanet then Workspace else nil
		local time = os.clock()
		if onPlanet then
			flow(time)
		end

		local character = Players.LocalPlayer.Character
		local burning = character ~= nil and character:GetAttribute(Contract.IN_LAVA) == true
		warning.Visible = burning
		if burning or glow > 0.001 then
			glow += ((if burning then 1 else 0) - glow) * (1 - math.exp(-8 * dt))
			overlay.BackgroundTransparency = 1 - glow * (0.28 + 0.08 * math.sin(time * 9))
		end
	end)
end

return LavaFx
