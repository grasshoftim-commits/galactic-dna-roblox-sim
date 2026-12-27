--!strict
-- Lava on the planet: crust drifts down the rivers, streaks run down the falls, the volcano
-- throws glowing rocks, and the screen glows red while the player stands in lava. Only runs while
-- the player is on the planet.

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
local STREAM_SPEED = 26 -- down the slope of the volcano
local CRUST_GAP = 13 -- studs of river per piece of crust
local STREAKS = 7 -- per waterfall
local STREAM_GAP = 34
local BOMBS = 9
local BOMB_SECONDS = 5.2
local BOMB_FALL = 34
local CRUST = Color3.fromRGB(105, 32, 14)
local HOT = Color3.fromRGB(255, 125, 25)

type Drift = {
	part: BasePart,
	river: PlanetMap.River,
	start: number,
	side: number,
	turn: number,
	speed: number,
}
type Bomb = { part: BasePart, start: number, seed: number }
type Streak = { part: BasePart, fall: PlanetMap.Fall, start: number, x: number }

local LavaFx = {}

local drifts: { Drift } = {}
local streaks: { Streak } = {}
local bombs: { Bomb } = {}
-- Everything that moves, in the order of drifts, streaks and bombs.
local parts: { BasePart } = {}
local frames: { CFrame } = {}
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
	table.insert(parts, part)
	table.insert(frames, CFrame.identity)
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
				speed = FLOW_SPEED,
			})
		end
	end
	for _, stream in PlanetMap.STREAMS do
		for i = 1, math.floor(stream.length / STREAM_GAP) do
			local size = Vector3.new(rng:NextNumber(3, 6), 5.4, rng:NextNumber(5, 12))
			table.insert(drifts, {
				part = piece(size, if i % 3 == 0 then CRUST else HOT, Enum.Material.Neon),
				river = stream,
				start = i * STREAM_GAP,
				side = rng:NextNumber(-2.5, 2.5),
				turn = 0,
				speed = STREAM_SPEED,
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
	for i = 1, BOMBS do
		local size = Vector3.one * rng:NextNumber(3, 7)
		table.insert(bombs, {
			part = piece(size, HOT, Enum.Material.Neon),
			start = i / BOMBS * BOMB_SECONDS,
			seed = i * 97,
		})
	end
end

-- Where a rock is on its way out of the crater; every throw goes in another direction.
local function bombFrame(bomb: Bomb, time: number): CFrame
	local volcano = PlanetMap.VOLCANO
	local total = time + bomb.start
	local age = total % BOMB_SECONDS
	local throw = Random.new(bomb.seed + total // BOMB_SECONDS)
	local angle = throw:NextNumber(0, math.pi * 2)
	local reach, lift = throw:NextNumber(8, 24), throw:NextNumber(55, 80)
	local offset = Vector3.new(
		math.sin(angle) * reach * age,
		volcano.lava + lift * age - BOMB_FALL / 2 * age * age,
		math.cos(angle) * reach * age
	)
	return CFrame.new(PlanetMap.ORIGIN + volcano.at + offset) * CFrame.Angles(age * 3, angle, 0)
end

local function flow(time: number)
	local lift = Vector3.new(0, PlanetMap.LAVA_TOP + 0.06, 0) + PlanetMap.ORIGIN
	local index = 0
	for _, drift in drifts do
		index += 1
		local distance = (drift.start + time * drift.speed) % drift.river.length
		local at, direction = PlanetMap.along(drift.river, distance)
		local side = direction:Cross(Vector3.yAxis) * drift.side
		if drift.speed == STREAM_SPEED then
			local centre = PlanetMap.ORIGIN + at + side
			-- Sinks into the lake at the end instead of standing out of it.
			local low = math.min(at.Y - 3, 0)
			frames[index] = CFrame.lookAt(centre, centre + direction) + Vector3.new(0, low, 0)
		else
			frames[index] = CFrame.new(at + side + lift)
				* CFrame.Angles(0, drift.turn + time * 0.1, 0)
		end
	end
	for _, streak in streaks do
		index += 1
		local fall = streak.fall
		local room = fall.height - streak.part.Size.Y
		local y = fall.height - streak.part.Size.Y / 2 - (streak.start + time * FALL_SPEED) % room
		frames[index] = (fall.foot + PlanetMap.ORIGIN) * CFrame.new(streak.x, y, -0.55)
	end
	for _, bomb in bombs do
		index += 1
		frames[index] = bombFrame(bomb, time)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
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
