--!strict
-- Rocket launches as seen by everyone, plus camera, fade and lighting mood for the traveller.
-- Purely visual: the server anchors and teleports the character.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Air = require(script.Parent.Parent.Air)
local ClientState = require(script.Parent.Parent.ClientState)
local Sfx = require(script.Parent.Parent.Sfx)
local ShotSound = require(script.Parent.Parent.ShotSound)
local Config = require(Shared.Config)
local LaunchFx = require(script.Parent.Parent.LaunchFx)
local Moods = require(script.Parent.Parent.Moods)
local Net = require(Shared.Net)
local SkipHint = require(script.Parent.Parent.SkipHint)
local SpaceTrip = require(script.Parent.Parent.SpaceTrip)

local LIFT_HEIGHT = 300
local LIFT_POWER = 2.6 -- > 1 means the rocket accelerates
local FADE_LEAD = 0.75 -- the screen starts to darken this long before arrival
local FADE_OUT_SECONDS = 0.6
local FADE_IN_SECONDS = 0.7
local ARRIVAL_TIMEOUT = 4 -- give up waiting for the server after this
local CAMERA_BLEND = 0.6
-- In front of the hatch: the only side free of walls at both ends of the trip.
local CAMERA_OFFSET = Vector3.new(16, -5, -44)
local SHAKE = 0.75
local FIELD_OF_VIEW = 70
local BOOST_AT = 0.5 -- of the way up: the second stage fires
local FIRE_LIFT = 1200 -- nobody sees the engines above this height
local WATCH_RANGE = 700 -- farther launches of others have no effects
local LANDING_SECONDS = 1.4 -- of the last burn after an arrival
local LANDING_WAIT = 3 -- the rocket at the goal may arrive late
local LANDING_RANGE = 40
local ARRIVAL_ZOOM = 16
local NEAREST_ZOOM = 0.5
local MAX_PROGRESS = 2.6
local CUT_SECONDS = 0.1
local SKIP_FROM = 0.8 -- so that the key that started the rocket does not skip the flight
local SKIP_WORTH = 0.5 -- nothing to skip any more when less than this would be saved

local localPlayer = Players.LocalPlayer

type Flight = {
	userId: number,
	started: number,
	seconds: number,
	launch: number, -- until the rocket has left; the rest is the trip through space
	trip: SpaceTrip.Trip?, -- only for the traveller
	-- Rocket
	rocket: Model?,
	home: Instance?, -- holds the rockets of the lab
	parts: { BasePart },
	starts: { CFrame }, -- where they were
	moving: { CFrame }, -- where they are
	flames: { ParticleEmitter },
	origin: Vector3?,
	facing: Vector3,
	effects: LaunchFx.LaunchFx?,
	-- Traveller
	player: Player?,
	character: Model?,
	hidden: { [Instance]: boolean }, -- parts and decals
	hiddenConnection: RBXScriptConnection?,
	nameDisplay: Enum.HumanoidDisplayDistanceType?,
	sawAnchored: boolean,
	sawFlying: boolean,
	sounds: { AudioPlayer },
	cameraStart: CFrame?,
}

-- A rocket that has just arrived: the engines burn for a moment.
type Landing = {
	home: Instance,
	root: BasePart, -- of the traveller
	born: number,
	rocket: Model?,
	burning: number, -- when the burn began
	flames: { ParticleEmitter },
	effects: LaunchFx.LaunchFx?,
}

local Flight = {}

local FLYING = "Flying"

local flights: { [number]: Flight } = {} -- by user id
local landings: { Landing } = {}
local fade = 0 -- 0 clear, 1 black
local fadeGui: ScreenGui
local fadeFrame: Frame
local releaseAir: (() -> ())? = nil -- while the player sees space

local function humanoidOf(character: Model?): Humanoid?
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function restoreCamera(resetView: boolean)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	if resetView then
		-- The default camera keeps the current direction; face away from the rocket instead of
		-- staring up at it.
		ClientState.lookAhead()
	end
	camera.CameraType = Enum.CameraType.Custom
	-- The camera script takes over the distance it had in space, so it is told a normal one.
	if localPlayer.CameraMaxZoomDistance ~= ARRIVAL_ZOOM then
		local farthest = localPlayer.CameraMaxZoomDistance
		localPlayer.CameraMaxZoomDistance = ARRIVAL_ZOOM
		localPlayer.CameraMinZoomDistance = ARRIVAL_ZOOM
		task.delay(0.3, function()
			localPlayer.CameraMinZoomDistance = NEAREST_ZOOM
			localPlayer.CameraMaxZoomDistance = farthest
		end)
	end
	local humanoid = humanoidOf(localPlayer.Character)
	if humanoid then
		camera.CameraSubject = humanoid
	end
	camera.FieldOfView = FIELD_OF_VIEW
end

local function hide(flight: Flight, instance: Instance)
	if instance:IsA("BasePart") or instance:IsA("Decal") then
		flight.hidden[instance] = true
	end
end

local function applyHidden(flight: Flight, amount: number)
	for instance in flight.hidden do
		(instance :: any).LocalTransparencyModifier = amount
	end
end

local function switchFlames(flames: { ParticleEmitter }, on: boolean)
	for _, flame in flames do
		flame.Enabled = on
	end
end

local function flamesOf(rocket: Model): { ParticleEmitter }
	local flames: { ParticleEmitter } = {}
	for _, descendant in rocket:GetDescendants() do
		if descendant:IsA("ParticleEmitter") and descendant.Name == "Flame" then
			table.insert(flames, descendant)
		end
	end
	return flames
end

local function isWatched(position: Vector3): boolean
	local camera = Workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - position).Magnitude < WATCH_RANGE
end

local function padBelow(rocket: Model): Vector3?
	local height = rocket:GetAttribute("PadOffset")
	if typeof(height) ~= "number" then
		return nil
	end
	return rocket:GetPivot().Position - Vector3.new(0, height, 0)
end

-- The fire of the start is over: too high, already in space, or the flight has ended.
local function stopFire(flight: Flight)
	switchFlames(flight.flames, false)
	if flight.effects then
		LaunchFx.stop(flight.effects)
		flight.effects = nil
	end
end

local function dropLanding(index: number)
	local landing = landings[index]
	switchFlames(landing.flames, false)
	if landing.effects then
		LaunchFx.stop(landing.effects)
	end
	table.remove(landings, index)
end

local function updateLandings(now: number)
	for index = #landings, 1, -1 do
		local landing = landings[index]
		local effects = landing.effects
		if effects then
			local share = (now - landing.burning) / LANDING_SECONDS
			if share >= 1 or not landing.rocket or not landing.rocket.Parent then
				dropLanding(index)
			else
				if share > 0.5 then
					switchFlames(landing.flames, false)
				end
				LaunchFx.land(effects, share)
			end
			continue
		end
		if now - landing.born > LANDING_WAIT or not landing.root.Parent then
			dropLanding(index)
			continue
		end
		local rocket = landing.home:FindFirstChild("Rocket")
		if not rocket or not rocket:IsA("Model") or not rocket:FindFirstChild("Look") then
			continue
		end
		local pad = padBelow(rocket)
		-- The old rocket may still be there; only the one beside the traveller counts.
		if pad and (landing.root.Position - pad).Magnitude < LANDING_RANGE then
			landing.rocket = rocket
			landing.burning = now
			landing.flames = flamesOf(rocket)
			switchFlames(landing.flames, true)
			landing.effects = LaunchFx.create(rocket, pad)
		end
	end
end

local function finish(flight: Flight)
	if flights[flight.userId] ~= flight then
		return
	end
	flights[flight.userId] = nil
	if flight.userId == localPlayer.UserId then
		localPlayer:SetAttribute(FLYING, nil)
	end
	Sfx.stop(flight.sounds, 1.2)

	for index, part in flight.parts do
		part.CFrame = flight.starts[index]
	end
	stopFire(flight)
	if flight.trip then
		SpaceTrip.destroy(flight.trip)
		flight.trip = nil
		if releaseAir then
			releaseAir()
			releaseAir = nil
		end
	end

	if flight.hiddenConnection then
		flight.hiddenConnection:Disconnect()
	end
	applyHidden(flight, 0)
	local humanoid = humanoidOf(flight.character)
	if humanoid and flight.nameDisplay then
		humanoid.DisplayDistanceType = flight.nameDisplay
	end

	if flight.userId == localPlayer.UserId then
		restoreCamera(flight.cameraStart ~= nil)
	end

	-- Arrived in one piece: the rocket at the goal burns off.
	local root = if humanoid and humanoid.Health > 0 then humanoid.RootPart else nil
	local own = flight.userId == localPlayer.UserId
	if flight.home and root and root.Parent and (own or isWatched(root.Position)) then
		table.insert(landings, {
			home = flight.home,
			root = root,
			born = os.clock(),
			rocket = nil,
			burning = 0,
			flames = {},
			effects = nil,
		})
	end
end

-- `planetId` is the planet ahead, nil on the way home.
local function onFlight(userId: number, rocket: Model?, seconds: number, planetId: string?)
	local previous = flights[userId]
	if previous then
		finish(previous)
	end

	for index = #landings, 1, -1 do
		if landings[index].home == (rocket and rocket.Parent) then
			dropLanding(index)
		end
	end

	local flight: Flight = {
		userId = userId,
		started = os.clock(),
		seconds = math.max(seconds, 0.1),
		launch = math.clamp(seconds, 0.1, Config.FLIGHT_SECONDS),
		trip = nil,
		rocket = rocket,
		home = if rocket then rocket.Parent else nil,
		parts = {},
		starts = {},
		moving = {},
		flames = {},
		origin = nil,
		facing = Vector3.new(0, 0, -1),
		effects = nil,
		player = Players:GetPlayerByUserId(userId),
		character = nil,
		hidden = {},
		hiddenConnection = nil,
		nameDisplay = nil,
		sawAnchored = false,
		sawFlying = false,
		sounds = {},
		cameraStart = nil,
	}
	flights[userId] = flight
	if userId == localPlayer.UserId then
		localPlayer:SetAttribute(FLYING, true) -- for the music
		Sfx.play("launch")
		flight.sounds = Sfx.play("flight")
	elseif rocket then
		ShotSound.boom(rocket:GetPivot().Position, "eruption", 0.6)
	end

	if rocket then
		for _, descendant in rocket:GetDescendants() do
			if descendant:IsA("BasePart") then
				table.insert(flight.parts, descendant)
				table.insert(flight.starts, descendant.CFrame)
			end
		end
		if #flight.parts > 0 then
			local origin = rocket:GetPivot().Position
			local facing = rocket:GetAttribute("Facing")
			if typeof(facing) == "Vector3" then
				flight.facing = facing
			end
			flight.origin = origin
			local pad = padBelow(rocket)
			if pad and (userId == localPlayer.UserId or isWatched(origin)) then
				flight.effects = LaunchFx.create(rocket, pad)
				flight.flames = flamesOf(rocket)
			end
		end
	end

	local character = flight.player and flight.player.Character
	if character then
		flight.character = character
		for _, descendant in character:GetDescendants() do
			hide(flight, descendant)
		end
		flight.hiddenConnection = character.DescendantAdded:Connect(function(descendant)
			hide(flight, descendant)
		end)
		local humanoid = humanoidOf(character)
		if humanoid then
			flight.nameDisplay = humanoid.DisplayDistanceType
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end

	local camera = Workspace.CurrentCamera
	if userId == localPlayer.UserId and flight.origin and camera then
		flight.cameraStart = camera.CFrame
		camera.CameraType = Enum.CameraType.Scriptable
		if planetId and flight.seconds > flight.launch + 1 then
			local snapshot = ClientState.get()
			flight.trip =
				SpaceTrip.create(rocket, planetId, if snapshot then snapshot.rocketLevel else 1)
		end
	end
end

local function isOver(flight: Flight, elapsed: number): boolean
	if elapsed >= flight.seconds + ARRIVAL_TIMEOUT then
		return true
	end
	local player = flight.player
	if player and (player.Parent ~= Players or player.Character ~= flight.character) then
		return true -- left or respawned
	end
	local humanoid = humanoidOf(flight.character)
	if humanoid and humanoid.Health <= 0 then
		return true
	end

	if flight.userId == localPlayer.UserId then
		local snapshot = ClientState.get()
		if snapshot and snapshot.location == "Flying" then
			flight.sawFlying = true
			return false
		end
		return flight.sawFlying or elapsed >= flight.seconds
	end

	-- Other players: the server unanchors the character when it has been teleported.
	local root = flight.character and flight.character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		if root.Anchored then
			flight.sawAnchored = true
			return false
		end
		return flight.sawAnchored or elapsed >= flight.seconds
	end
	return elapsed >= flight.seconds
end

local function moveCamera(
	flight: Flight,
	origin: Vector3,
	lift: number,
	power: number,
	elapsed: number
)
	local start = flight.cameraStart
	local camera = Workspace.CurrentCamera
	if not start or not camera then
		return
	end
	-- The camera trails a little behind, so the rocket visibly pulls away.
	local turn = CFrame.lookAt(Vector3.zero, flight.facing)
	-- Higher up it steps back and shows the whole jet.
	local away = math.clamp(lift / 60, 0, 1)
	local eye = origin + turn * (CAMERA_OFFSET * (1 + away * 0.4)) + Vector3.new(0, lift * 0.85, 0)
	-- Follows the thrust, weaker with the distance to the ground; every pulse gives a kick.
	local pulse = if flight.effects then LaunchFx.pulse(flight.effects) else 0
	local shake = SHAKE * (power / (1 + lift / 45) + pulse * 0.9)
	local wobble = Vector3.new(
		math.noise(elapsed * 12, 1) + math.noise(elapsed * 31, 4) * 0.4,
		math.noise(elapsed * 12, 2) + math.noise(elapsed * 31, 5) * 0.4,
		0
	) * shake
	local goal = CFrame.lookAt(eye + wobble, origin + Vector3.new(0, lift + 2 - away * 10, 0))
		* CFrame.Angles(0, 0, math.noise(elapsed * 9, 7) * shake * 0.03)
	camera.FieldOfView = FIELD_OF_VIEW + pulse * 7
	local blend = math.clamp(elapsed / CAMERA_BLEND, 0, 1)
	blend = blend * blend * (3 - 2 * blend)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = start:Lerp(goal, blend)
	camera.Focus = CFrame.new(origin + Vector3.new(0, lift, 0))
end

-- Only the traveller to a planet can skip; the way home has no landing to jump to.
local function canSkip(flight: Flight?): boolean
	if not flight or not flight.trip then
		return false
	end
	local elapsed = os.clock() - flight.started
	return elapsed >= SKIP_FROM and elapsed < flight.seconds - Config.LANDING_SECONDS - SKIP_WORTH
end

local function skip()
	local flight = flights[localPlayer.UserId]
	if not flight or not canSkip(flight) then
		return
	end
	Net.event("SkipFlight"):FireServer()
	-- As if it had started earlier: the next picture is the approach.
	flight.started = os.clock() - (flight.seconds - Config.LANDING_SECONDS)
	fade = 1 -- hides the cut
	fadeFrame.BackgroundTransparency = 0
	fadeGui.Enabled = true
end

local function update(dt: number)
	Air.refresh()
	local now = os.clock()
	for _, flight in table.clone(flights) do
		local elapsed = now - flight.started
		if isOver(flight, elapsed) then
			finish(flight)
			continue
		end
		-- Engines burn first, then the rocket rises.
		local ignition = math.min(Config.IGNITION_SECONDS, flight.launch * 0.5)
		local power = LaunchFx.thrust(elapsed, ignition)
		-- On long flights it goes on rising, so that the others lose sight of it.
		local farthest = if flight.seconds > flight.launch then MAX_PROGRESS else 1
		local progress = math.clamp((elapsed - ignition) / (flight.launch - ignition), 0, farthest)
		local lift = LIFT_HEIGHT * progress ^ LIFT_POWER
		local rattle = 0.18 * power * math.max(1 - progress, 0)
		local offset = Vector3.new(
			math.noise(elapsed * 20, 5) * rattle,
			lift,
			math.noise(elapsed * 20, 8) * rattle
		)
		local inSpace = flight.trip ~= nil and elapsed >= flight.launch
		if inSpace or lift > FIRE_LIFT then
			stopFire(flight)
		end
		local effects = flight.effects
		if effects then
			local lit = effects.lit
			LaunchFx.update(effects, offset, power, progress >= BOOST_AT)
			if effects.lit and not lit then
				switchFlames(flight.flames, true)
			end
		end
		-- The server takes the rocket away at the end.
		if not inSpace and flight.rocket and flight.rocket:IsDescendantOf(Workspace) then
			for index, start in flight.starts do
				flight.moving[index] = start + offset
			end
			Workspace:BulkMoveTo(flight.parts, flight.moving, Enum.BulkMoveMode.FireCFrameChanged)
		end
		applyHidden(flight, 1)
		if flight.trip and elapsed >= flight.launch then
			if not releaseAir then
				releaseAir = Air.hold()
			end
			local length = flight.seconds - flight.launch
			local time = math.min(elapsed - flight.launch, length)
			SpaceTrip.update(flight.trip, time, length, Workspace.CurrentCamera)
		elseif flight.origin then
			moveCamera(flight, flight.origin, lift, power, elapsed)
		end
	end

	updateLandings(now)

	local own = flights[localPlayer.UserId]
	SkipHint.show(canSkip(own))
	-- Darkness only exists as long as a local flight does, so it can never get stuck.
	local dark = false
	if own then
		local elapsed = now - own.started
		local arriving = elapsed >= own.seconds - FADE_LEAD
		-- Cut from the launch pad to space.
		local cut = own.trip ~= nil
			and elapsed >= own.launch - FADE_LEAD
			and elapsed < own.launch + CUT_SECONDS
		dark = arriving or cut
		-- The trip ends in a flash of lightning or lava instead of darkness.
		local flash = if own.trip and arriving then Moods.FLASHES[own.trip.goal] else nil
		fadeFrame.BackgroundColor3 = flash or Color3.new(0, 0, 0)
	end
	local before = fade
	if dark then
		fade = math.min(1, fade + dt / FADE_OUT_SECONDS)
	else
		fade = math.max(0, fade - dt / FADE_IN_SECONDS)
	end
	if fade ~= before then
		fadeFrame.BackgroundTransparency = 1 - fade
		fadeGui.Enabled = fade > 0
	end
end

function Flight.init()
	fadeGui = Instance.new("ScreenGui")
	fadeGui.Name = "FlightFade"
	fadeGui.ScreenInsets = Enum.ScreenInsets.None -- also beside the notch of a phone
	fadeGui.ResetOnSpawn = false
	fadeGui.DisplayOrder = 1000
	fadeGui.Enabled = false
	fadeFrame = Instance.new("Frame")
	fadeFrame.Size = UDim2.fromScale(1, 1)
	fadeFrame.BackgroundColor3 = Color3.new(0, 0, 0)
	fadeFrame.BackgroundTransparency = 1
	fadeFrame.BorderSizePixel = 0
	fadeFrame.Parent = fadeGui
	fadeGui.Parent = localPlayer:WaitForChild("PlayerGui")

	SkipHint.init(skip)

	Air.init()
end

function Flight.start()
	ClientState.observe(function(snapshot)
		-- While flying the old mood stays until the screen is dark and the player has arrived.
		if snapshot.location == "Planet" and snapshot.planet then
			Air.apply(Moods.PLANETS[snapshot.planet] or Moods.LAB)
		elseif snapshot.location == "Lab" then
			Air.apply(Moods.LAB)
		end
	end)
	Net.event("Flight").OnClientEvent:Connect(onFlight)
	RunService.PreRender:Connect(update)
end

return Flight
