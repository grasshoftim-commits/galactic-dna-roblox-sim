--!strict
-- The UFO event as seen in the lobby: the mothership comes, drops many small UFOs, and fetches them
-- again at the end. Nothing is stored between two frames that the clock could not tell, see
-- Ufo.Timeline. The green sky is in SkyFx and Flight, both ask Ufo.Glow.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(ReplicatedStorage:WaitForChild("Shared").Contract)
local Sfx = require(script.Parent.Parent.Sfx)
local Ufo = script.Parent.Parent.Ufo
local Lift = require(Ufo.Lift)
local Mothership = require(Ufo.Mothership)
local Swarm = require(Ufo.Swarm)
local Timeline = require(Ufo.Timeline)

local LOBBY_RANGE = 1100 -- further away nothing is drawn
local LATEST_CUE = 1.5 -- a sound that was missed by more than this stays silent
local LATEST_CALL = 4

-- Seconds since the beginning of a visit.
local CUES = {
	{ at = 0.1, sound = "ufoArrive" },
	{ at = Timeline.POP, sound = "ufoStop" },
	{ at = Timeline.ARRIVED, sound = "ufoHum" },
	{ at = Timeline.OPENS + 0.3, sound = "ufoHatch" },
	{ at = Timeline.TURNS - 0.2, sound = "ufoCharge" },
	{ at = Timeline.GOES, sound = "ufoLeave" },
}

local UfoFx = {}

local connection: RBXScriptConnection? = nil
local ship: Mothership.Mothership? = nil
local swarm: Swarm.Swarm? = nil
local lastVisit: number? = nil -- seconds of the visit in the frame before

local function removeShip()
	if ship then
		Mothership.destroy(ship)
		ship = nil
	end
end

local function playCues(visit: number?)
	local before = lastVisit or -1
	lastVisit = visit
	if not visit then
		return
	end
	if visit < before then
		before = -1 -- the event was started again
	end
	for _, cue in CUES do
		if before < cue.at and visit >= cue.at and visit - cue.at < LATEST_CUE then
			Sfx.play(cue.sound)
		end
	end
end

local function stop()
	if connection then
		connection:Disconnect()
		connection = nil
	end
	removeShip()
	if swarm then
		Swarm.destroy(swarm)
		swarm = nil
	end
	Lift.release()
	lastVisit = nil
end

local function update(dt: number)
	local started, left = ClientState.ufoEvent()
	local camera = Workspace.CurrentCamera
	if not started then
		stop()
		return
	end
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	if (eye - Timeline.HOME).Magnitude > LOBBY_RANGE then
		-- On a planet, in space or in the fusion show.
		Lift.release()
		lastVisit = nil
		return
	end

	local elapsed = Workspace:GetServerTimeNow() - started
	local visit = Timeline.visit(elapsed, left)
	playCues(visit)
	if visit then
		local current = ship or Mothership.create()
		ship = current
		Mothership.show(current, visit, eye)
	else
		removeShip()
	end
	local crafts = swarm or Swarm.create()
	swarm = crafts
	Lift.update(Swarm.show(crafts, elapsed, left), dt)
end

local function check()
	local started = ClientState.ufoEvent()
	if started and not connection then
		connection = RunService.PreRender:Connect(update)
		-- Everybody hears that it begins, but not who joins in the middle of it.
		if Workspace:GetServerTimeNow() - started < LATEST_CALL then
			Sfx.play("ufoCall")
		end
	end
end

function UfoFx.start()
	Workspace:GetAttributeChangedSignal(Contract.UFO_STARTED):Connect(check)
	check()
end

return UfoFx
